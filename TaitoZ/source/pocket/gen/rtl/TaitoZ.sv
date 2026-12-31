import system_consts::*;

// Taito Z. This is an S.C.I. board (Special Criminal Investigation, Chase H.Q. 2), and what the other
// boards have different is selected with cfg, see game_board_config.sv. What the hardware does is in
// docs/discoveries.md.
//
// Missing: the motor board of the moving cabinets, and the network of Double Axle and Racing Beat. The boards that
// have no TC0370MSO also need their own sprite chips and buttons, and Space Gun an EEPROM.

module TaitoZ(
    input             clk,
    input             reset,

    input  game_t     game,

    output            ce_pixel,
    output            hsync,
    output            hblank,
    output            vsync,
    output            vblank,
    output      [7:0] red,
    output      [7:0] green,
    output      [7:0] blue,

    input       [9:0] joystick_p1,
    input       [9:0] joystick_p2,
    input       [9:0] joystick_p3,
    input       [9:0] joystick_p4,
    input       [3:0] start,
    input       [3:0] coin,

    input             analog_inc,
    input             analog_abs,
    input       [7:0] analog_p1,
    input       [7:0] analog_p2,

    // An analog stick for the games with a sight, positive is right and down
    input       [7:0] stick_x,
    input       [7:0] stick_y,

    input       [7:0] dswa,
    input       [7:0] dswb,

    // Pocket SRAM: the sound CPU ROM
    output     [16:0] sram_a,
    inout      [15:0] sram_dq,
    output            sram_oe_n,
    output            sram_we_n,
    output            sram_ub_n,
    output            sram_lb_n,

    output     [26:0] sdr_cpu_addr,
    input      [63:0] sdr_cpu_q,
    output            sdr_cpu_req,
    input             sdr_cpu_ack,

    output     [26:0] sdr_scn0_addr,
    input      [63:0] sdr_scn0_q,
    output            sdr_scn0_req,
    input             sdr_scn0_ack,

    output     [26:0] sdr_road_addr,
    input      [63:0] sdr_road_q,
    output            sdr_road_req,
    input             sdr_road_ack,

    output     [26:0] sdr_audio_addr,
    input      [15:0] sdr_audio_q,
    output            sdr_audio_req,
    input             sdr_audio_ack,

    ddr_if.to_host    ddr,

    input      [12:0] obj_debug_idx,

    output     [15:0] audio_out_left,
    output     [15:0] audio_out_right,
    input       [1:0] audio_filter_en,

    input             ss_do_save,
    input             ss_do_restore,
    input       [1:0] ss_index,
    output      [3:0] ss_state_out,

    input      [23:0] bram_addr,
    input       [7:0] bram_data,
    input             bram_wr,

    input             gear_hold,        // High gear only while the button is pressed, for a real shifter

    // The images of the gear indicator
    input             gear_wr,
    input      [10:0] gear_addr,
    input       [7:0] gear_data,

    input             sync_fix,

    input             pause
);

//////////////////////////////////
//// BOARD
hw_cfg_t cfg /* verilator public_flat */;

game_board_config game_board_config(
    .clk,
    .game,
    .cfg
);

//////////////////////////////////
//// VIDEO TIMING
wire ce_6m, ce_13m;
jtframe_frac_cen #(2) video_cen
(
    .clk(clk),
    .cen_in(1),
    .n(10'd1),
    .m(10'd4),
    .cen({ce_6m, ce_13m}),
    .cenb()
);

wire global_hblank, global_vblank;
wire [8:0] global_hcnt;
wire [8:0] global_vcnt;

video_timing video_timing(
    .clk,
    .ce_13m,
    .lines_224(cfg.lines_224),
    .sync_fix,

    .ce_pixel,
    .hcnt(global_hcnt),
    .vcnt(global_vcnt),
    .hsync,
    .vsync,
    .hblank(global_hblank),
    .vblank(global_vblank)
);

// The sync for the chips, 8 pixels before the video output's because the TC0150ROD needs that much more
// than the real one. Everything in a line that a CPU can notice is at a fixed pixel after it, see
// "Wait states" and "How the road RAM is read and shared".
localparam bit [8:0] CHIP_HSYNC = 9'd360;

wire [8:0] chip_pixel = global_hcnt >= CHIP_HSYNC ? global_hcnt - CHIP_HSYNC : global_hcnt + (9'd424 - CHIP_HSYNC);
wire       chip_hsync = chip_pixel < 9'd16;
wire [8:0] vblank_line = cfg.lines_224 ? 9'd231 : 9'd239;   // The last one of the picture, with the interrupt at its end
wire       chip_vsync = global_vcnt >= 9'd243 && global_vcnt < 9'd247;  // where a line of the chips starts

//////////////////////////////////
//// SAVE STATES
//
// Everything stops at the first line after the picture, like for pause. That is also where it continues,
// so the video timing is not saved. The registers of the 68000s are in their RAM, see savestate_m68k.sv.

ssbus_if ssbus();
ssbus_if ssb[SSIDX_COUNT]();

ssbus_mux #(.COUNT(SSIDX_COUNT)) ssmux(
    .clk,
    .slave(ssbus),
    .masters(ssb)
);

typedef enum bit [3:0] {
    SST_IDLE,

    SST_SAVE_WAIT_PAUSE,
    SST_SAVE_STOP,          // The CPUs put their registers in RAM, the game can still run a bit
    SST_SAVE_WRITE,         // Everything is stopped
    SST_SAVE_RETURN,        // The CPUs return to the game

    SST_RESTORE_WAIT_PAUSE,
    SST_RESTORE_RESET,      // Reset the CPUs, and let the chips finish what they were doing for them
    SST_RESTORE_READ,       // Everything is stopped, and the CPUs are still in reset
    SST_RESTORE_RETURN      // The CPUs take their registers from RAM and return to the game
} ss_state_t;

ss_state_t ss_state = SST_IDLE;
assign ss_state_out = ss_state;

reg  ss_write, ss_read;
wire ss_busy;
reg  [5:0] ss_reset_count;
reg  paused;

wire ss_stop = ss_state == SST_SAVE_STOP;
wire ss_resume = ss_state == SST_SAVE_RETURN;
wire ss_reset = ss_state == SST_RESTORE_RESET || ss_state == SST_RESTORE_READ;
wire ss_hold = ss_state == SST_RESTORE_READ;

// The CPUs, and the sound when the CPUs can run the game's code
wire ss_run = ss_stop | ss_resume | ss_state == SST_RESTORE_RESET | ss_state == SST_RESTORE_RETURN;
wire ss_run_sound = ss_run & ss_state != SST_RESTORE_RESET;

wire main_ss_ready, main_ss_done, sub_ss_ready, sub_ss_done;
wire obj_idle;           // The sprites that were read are drawn
wire ce_cpu_steady;

always_ff @(posedge clk) begin
    case (ss_state)
        SST_IDLE: begin
            ss_write <= 0;
            ss_read <= 0;
            ss_reset_count <= 6'd0;
            if (ss_do_save) ss_state <= SST_SAVE_WAIT_PAUSE;
            else if (ss_do_restore) ss_state <= SST_RESTORE_WAIT_PAUSE;
        end

        SST_SAVE_WAIT_PAUSE: if (paused) ss_state <= SST_SAVE_STOP;

        SST_SAVE_STOP: if (main_ss_ready & sub_ss_ready & obj_idle) begin
            ss_write <= 1;
            ss_state <= SST_SAVE_WRITE;
        end

        SST_SAVE_WRITE: begin
            if (ss_busy) ss_write <= 0;
            else if (~ss_write) ss_state <= SST_SAVE_RETURN;
        end

        SST_SAVE_RETURN: if (main_ss_done & sub_ss_done) ss_state <= SST_IDLE;

        SST_RESTORE_WAIT_PAUSE: if (paused) ss_state <= SST_RESTORE_RESET;

        SST_RESTORE_RESET: if (ce_cpu_steady) begin
            if (~&ss_reset_count) ss_reset_count <= ss_reset_count + 6'd1;
            if (&ss_reset_count & obj_idle) begin
                ss_read <= 1;
                ss_state <= SST_RESTORE_READ;
            end
        end

        SST_RESTORE_READ: begin
            if (ss_busy) ss_read <= 0;
            else if (~ss_read) ss_state <= SST_RESTORE_RETURN;
        end

        SST_RESTORE_RETURN: if (main_ss_done & sub_ss_done) ss_state <= SST_IDLE;

        default: ss_state <= SST_IDLE;
    endcase

    if (reset) begin
        ss_state <= SST_IDLE;
        ss_write <= 0;
        ss_read <= 0;
    end
end

ddr_if ddr_obj(), ddr_ss();

ddr_mux ddr_mux(
    .clk,
    .x(ddr),
    .a(ddr_obj),
    .b(ddr_ss)
);

save_state_data save_state_data(
    .clk,
    .reset,

    .ddr(ddr_ss),

    .index(ss_index),
    .read_start(ss_read),
    .write_start(ss_write),
    .busy(ss_busy),

    .ssbus
);

// Registers that are not in a chip
reg  [7:0] cpu_ctrl;     // S.C.I.: 400000. Bit 0: the sub CPU runs, 6 and 7: lamp and vibration
reg  [7:0] obj_ctrl;     // S.C.I.: c08000. Bits 1-0: sprite list, 2: only the TC0100SCN is shown
reg  [3:0] io_port;
reg  int_vblank, int6, sub_int_vblank;
reg  int6_frame;         // In the first of the two frames for a sprite list, from its level 6
reg  obj_buffer;         // The frame buffer that sprites are drawn to

wire [31:0] main_saved_ssp, sub_saved_ssp;
wire [31:0] ss_main_ssp, ss_sub_ssp;
wire [7:0]  ss_cpu_ctrl, ss_obj_ctrl;
wire [3:0]  ss_io_port;
wire [4:0]  ss_int;
wire        ss_regs_wr;

auto_save_adaptor #(.N_BITS(89), .SS_IDX(SSIDX_GLOBAL)) regs_ss(
    .clk,
    .ssbus(ssb[SSIDX_GLOBAL]),
    .bits_in({ main_saved_ssp, sub_saved_ssp, cpu_ctrl, obj_ctrl, io_port,
               int_vblank, int6, sub_int_vblank, int6_frame, obj_buffer }),
    .bits_out({ ss_main_ssp, ss_sub_ssp, ss_cpu_ctrl, ss_obj_ctrl, ss_io_port, ss_int }),
    .bits_wr(ss_regs_wr)
);

//////////////////////////////////
//// CPU CLOCKS
//
// Both CPUs have the same clock, because the TC0170ABT needs that. When a word of ROM is not there yet
// both of them stop, and catch up later. So they do not see that the ROM is slower than on the board.
//
// It was measured at 12 MHz on S.C.I. The boards of Double Axle and Racing Beat have a 32 MHz crystal and 68000s
// for 16 MHz.

always_ff @(posedge clk) begin
    if (reset) paused <= 0;
    else if (ce_pixel && global_vcnt == 9'd240 && global_hcnt == 0) paused <= pause | ss_state != SST_IDLE;
end

wire cpus_run = ~paused | ss_run;

wire ce_cpu_half;
jtframe_frac_cen #(2) cen_steady
(
    .clk(clk),
    .cen_in(cpus_run),
    .n(cfg.cpu_16mhz ? 10'd137 : 10'd172),
    .m(cfg.cpu_16mhz ? 10'd457 : 10'd765),
    .cen({ce_cpu_half, ce_cpu_steady}),
    .cenb()
);

reg [9:0] ce_steady_count;
reg [10:0] ce_cpu_count;
reg ce_cpu, ce_cpu_180;
wire main_rom_wait, sub_rom_wait;

always_ff @(posedge clk) begin
    if (ce_cpu_steady) begin
        ce_steady_count <= ce_steady_count + 10'd1;
    end

    ce_cpu <= 0;
    ce_cpu_180 <= 0;

    if (~main_rom_wait & ~sub_rom_wait & cpus_run) begin
        if (ce_cpu_count[10:1] != ce_steady_count) begin
            ce_cpu <= ~ce_cpu_count[0];
            ce_cpu_180 <= ce_cpu_count[0];
            ce_cpu_count <= ce_cpu_count + 11'd1;
        end
    end
end

wire ce_8m, ce_4m;
jtframe_frac_cen #(2) audio_cen
(
    .clk(clk),
    .cen_in(~paused | ss_run_sound),
    .n(10'd137),
    .m(10'd914),
    .cen({ce_4m, ce_8m}),
    .cenb()
);

//////////////////////////////////
//// MAIN CPU
wire        cpu_rw, cpu_as_n;
wire [1:0]  cpu_ds_n;
wire [2:0]  cpu_fc;
wire [15:0] cpu_data_out;
logic [15:0] cpu_data_in;
wire [22:0] cpu_addr;
wire [23:0] cpu_word_addr /* verilator public_flat */ = { cpu_addr, 1'b0 };
wire        cpu_iack = &cpu_fc;
wire        cpu_dtack_n;
wire [2:0]  cpu_ipl_n;

fx68k m68000(
    .clk(clk),
    .HALTn(1),
    .extReset(reset | ss_reset),
    .pwrUp(reset | ss_reset),
    .enPhi1(ce_cpu),
    .enPhi2(ce_cpu_180),

    .eRWn(cpu_rw), .ASn(cpu_as_n), .LDSn(cpu_ds_n[0]), .UDSn(cpu_ds_n[1]),
    .E(), .VMAn(),

    .FC0(cpu_fc[0]), .FC1(cpu_fc[1]), .FC2(cpu_fc[2]),
    .BGn(),
    .oRESETn(), .oHALTEDn(),
    .DTACKn(cpu_dtack_n), .VPAn(~(cpu_iack & ~cpu_as_n)),
    .BERRn(1),
    .BRn(1), .BGACKn(1),
    .IPL0n(cpu_ipl_n[0]), .IPL1n(cpu_ipl_n[1]), .IPL2n(cpu_ipl_n[2]),
    .iEdb(cpu_data_in), .oEdb(cpu_data_out),
    .eab(cpu_addr)
);

// Selects. For S.C.I. they are those of IC25 (C09-25) and IC22 (C09-24)
wire main_ss_sel, main_ss_irq, main_ss_dtack_n;
wire [15:0] main_ss_data;

wire main_as = ~cpu_as_n & ~cpu_iack & ~main_ss_sel;

wire ROMn, WORKn, SHAREDn, MAIN_IOn, CTRLn, MAIN_SOUNDn, ADCn, COLORn, SCREENn, OBJECTn, OBJCTRLn, MAIN_ROADn;
wire main_decoded;

address_translator main_address_translator(
    .map(cfg.main),
    .active(main_as),
    .rw(cpu_rw),
    .cpu_word_addr,

    .ROMn, .WORKn, .SHAREDn, .IOn(MAIN_IOn), .CTRLn, .SOUNDn(MAIN_SOUNDn), .YMn(), .VOLUMEn(), .ADCn,
    .COLORn, .SCREENn, .OBJECTn, .OBJCTRLn, .ROADn(MAIN_ROADn),
    .decoded(main_decoded)
);

// The chips have DTACK low when they are not selected
wire shared_main_dtack_n, scn0_dtack_n, scp_dtack_n, color_dtack_n, obj_dtack_n, rod_dtack_n;
assign cpu_dtack_n = main_ss_sel ? main_ss_dtack_n :
                     ~main_decoded | shared_main_dtack_n | scn0_dtack_n | scp_dtack_n | color_dtack_n | obj_dtack_n |
                     (~MAIN_ROADn & rod_dtack_n);

wire [15:0] rom_q, workram_q, shared_main_q, scn0_data_out, scp_data_out, color_data_out, objram_q, rod_data_out;
wire [7:0]  io_data_out, adc_data_out;
wire [3:0]  syt_cpu_dout;

always_comb begin
    cpu_data_in = main_ss_sel ? main_ss_data :
                  ~ROMn    ? rom_q :
                  ~WORKn   ? workram_q :
                  ~SHAREDn ? shared_main_q :
                  ~MAIN_IOn    ? { 8'hff, io_data_out } :
                  ~MAIN_SOUNDn ? { 12'hfff, syt_cpu_dout } :
                  ~ADCn    ? { 8'hff, adc_data_out } :
                  ~COLORn  ? color_data_out :
                  ~SCREENn ? (cfg.tilemap_480scp ? scp_data_out : scn0_data_out) :
                  ~OBJECTn ? objram_q :
                  ~MAIN_ROADn  ? rod_data_out :
                  16'hffff;
end

savestate_m68k main_ss(
    .clk,
    .cpu_reset(reset),

    .stop(ss_stop), .resume(ss_resume), .restore(ss_reset),
    .ready(main_ss_ready), .done(main_ss_done),
    .saved_ssp(main_saved_ssp), .restore_ssp(ss_main_ssp),

    .as_n(cpu_as_n), .ds_n(cpu_ds_n), .rw(cpu_rw), .fc(cpu_fc), .addr(cpu_addr), .data(cpu_data_out),

    .irq(main_ss_irq),
    .sel(main_ss_sel), .data_out(main_ss_data), .dtack_n(main_ss_dtack_n)
);

wire [14:0] work_ram_ss_addr;
wire [15:0] work_ram_ss_data;
wire work_ram_ss_lds_n, work_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(15), .SS_IDX(SSIDX_CPU_RAM)) work_ram_ss(
    .clk,

    .addr_in({ cpu_addr[14:13] & {2{cfg.work_64k}}, cpu_addr[12:0] }),
    .lds_n_in(WORKn | cpu_ds_n[0] | cpu_rw),
    .uds_n_in(WORKn | cpu_ds_n[1] | cpu_rw),
    .data_in(cpu_data_out),

    .q(workram_q),

    .addr_out(work_ram_ss_addr),
    .lds_n_out(work_ram_ss_lds_n),
    .uds_n_out(work_ram_ss_uds_n),
    .data_out(work_ram_ss_data),

    .ssbus(ssb[SSIDX_CPU_RAM])
);

// work RAM: below, with the shared RAM

// Control registers. They ignore the data strobes, a byte write has the byte on both halves of the bus.
// They change at the end of the write.
wire ctrl_write = ~CTRLn & ~cpu_rw & ~&cpu_ds_n;
wire obj_ctrl_write = ~OBJCTRLn & ~cpu_rw & ~&cpu_ds_n;
reg  ctrl_write_prev, obj_ctrl_write_prev;
reg  [7:0] write_latch;

always_ff @(posedge clk) begin
    ctrl_write_prev <= ctrl_write;
    obj_ctrl_write_prev <= obj_ctrl_write;
    if (ctrl_write | obj_ctrl_write) write_latch <= cpu_data_out[7:0];

    if (ctrl_write_prev & ~ctrl_write) cpu_ctrl <= write_latch;
    if (obj_ctrl_write_prev & ~obj_ctrl_write) obj_ctrl <= write_latch;

    if (ss_regs_wr) { cpu_ctrl, obj_ctrl } <= { ss_cpu_ctrl, ss_obj_ctrl };

    if (reset) begin
        cpu_ctrl <= 8'd0;
        obj_ctrl <= 8'd0;
    end
end

//////////////////////////////////
//// SUB CPU
wire        sub_rw, sub_as_n;
wire [1:0]  sub_ds_n;
wire [2:0]  sub_fc;
wire [15:0] sub_data_out;
logic [15:0] sub_data_in;
wire [22:0] sub_addr;
wire [23:0] sub_word_addr /* verilator public_flat */ = { sub_addr, 1'b0 };
wire        sub_iack = &sub_fc;
wire        sub_dtack_n;
wire [2:0]  sub_ipl_n;

wire sub_in_reset = reset | (~cpu_ctrl[0] & ~cfg.sub_always_runs);

fx68k m68000_sub(
    .clk(clk),
    .HALTn(1),
    .extReset(sub_in_reset | ss_reset),
    .pwrUp(reset | ss_reset),
    .enPhi1(ce_cpu),
    .enPhi2(ce_cpu_180),

    .eRWn(sub_rw), .ASn(sub_as_n), .LDSn(sub_ds_n[0]), .UDSn(sub_ds_n[1]),
    .E(), .VMAn(),

    .FC0(sub_fc[0]), .FC1(sub_fc[1]), .FC2(sub_fc[2]),
    .BGn(),
    .oRESETn(), .oHALTEDn(),
    .DTACKn(sub_dtack_n), .VPAn(~(sub_iack & ~sub_as_n)),
    .BERRn(1),
    .BRn(1), .BGACKn(1),
    .IPL0n(sub_ipl_n[0]), .IPL1n(sub_ipl_n[1]), .IPL2n(sub_ipl_n[2]),
    .iEdb(sub_data_in), .oEdb(sub_data_out),
    .eab(sub_addr)
);

// Selects. For S.C.I. they are those of IC2 (C09-21)
wire sub_ss_sel, sub_ss_irq, sub_ss_dtack_n;
wire [15:0] sub_ss_data;

wire sub_as = ~sub_as_n & ~sub_iack & ~sub_ss_sel;

wire SUB_ROMn, SUB_WORKn, SUB_SHAREDn, SUB_IOn, SUB_SOUNDn, SUB_YMn, SUB_VOLUMEn, SUB_ROADn;
wire sub_decoded;

address_translator sub_address_translator(
    .map(cfg.sub),
    .active(sub_as),
    .rw(sub_rw),
    .cpu_word_addr(sub_word_addr),

    .ROMn(SUB_ROMn), .WORKn(SUB_WORKn), .SHAREDn(SUB_SHAREDn), .IOn(SUB_IOn), .CTRLn(), .SOUNDn(SUB_SOUNDn),
    .YMn(SUB_YMn), .VOLUMEn(SUB_VOLUMEn), .ADCn(), .COLORn(), .SCREENn(), .OBJECTn(), .OBJCTRLn(), .ROADn(SUB_ROADn),
    .decoded(sub_decoded)
);

wire shared_sub_dtack_n;
assign sub_dtack_n = sub_ss_sel ? sub_ss_dtack_n :
                     ~sub_decoded | shared_sub_dtack_n | (~SUB_ROADn & rod_dtack_n);

wire [15:0] sub_rom_q, sub_workram_q, shared_sub_q;
wire [7:0] ym_dout;

always_comb begin
    sub_data_in = sub_ss_sel   ? sub_ss_data :
                  ~SUB_ROMn    ? sub_rom_q :
                  ~SUB_WORKn   ? sub_workram_q :
                  ~SUB_SHAREDn ? shared_sub_q :
                  ~SUB_ROADn   ? rod_data_out :
                  ~SUB_IOn     ? { 8'hff, io_data_out } :
                  ~SUB_SOUNDn  ? { 12'hfff, syt_cpu_dout } :
                  ~SUB_YMn     ? { 8'hff, ym_dout } :
                  16'hffff;
end

savestate_m68k sub_ss(
    .clk,
    .cpu_reset(sub_in_reset),

    .stop(ss_stop), .resume(ss_resume), .restore(ss_reset),
    .ready(sub_ss_ready), .done(sub_ss_done),
    .saved_ssp(sub_saved_ssp), .restore_ssp(ss_sub_ssp),

    .as_n(sub_as_n), .ds_n(sub_ds_n), .rw(sub_rw), .fc(sub_fc), .addr(sub_addr), .data(sub_data_out),

    .irq(sub_ss_irq),
    .sel(sub_ss_sel), .data_out(sub_ss_data), .dtack_n(sub_ss_dtack_n)
);

wire [12:0] sub_work_ram_ss_addr;
wire [15:0] sub_work_ram_ss_data;
wire sub_work_ram_ss_lds_n, sub_work_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(13), .SS_IDX(SSIDX_SUB_RAM)) sub_work_ram_ss(
    .clk,

    .addr_in(sub_addr[12:0]),
    .lds_n_in(SUB_WORKn | sub_ds_n[0] | sub_rw),
    .uds_n_in(SUB_WORKn | sub_ds_n[1] | sub_rw),
    .data_in(sub_data_out),

    .q(sub_workram_q),

    .addr_out(sub_work_ram_ss_addr),
    .lds_n_out(sub_work_ram_ss_lds_n),
    .uds_n_out(sub_work_ram_ss_uds_n),
    .data_out(sub_work_ram_ss_data),

    .ssbus(ssb[SSIDX_SUB_RAM])
);

m68k_ram #(.WIDTHAD(13)) sub_work_ram(
    .clock(clk),
    .address(sub_work_ram_ss_addr),
    .we_lds_n(sub_work_ram_ss_lds_n),
    .we_uds_n(sub_work_ram_ss_uds_n),
    .data(sub_work_ram_ss_data),
    .q(sub_workram_q)
);

//////////////////////////////////
//// CHIPS THAT ARE ON EITHER CPU
//
// Which one is different between the boards, but it is never both
wire IOn       = MAIN_IOn & SUB_IOn;
wire SOUNDn /* verilator public_flat */ = MAIN_SOUNDn & SUB_SOUNDn;
wire ROADn     = MAIN_ROADn & SUB_ROADn;

wire [3:0]  io_addr     = ~SUB_IOn ? sub_addr[3:0] : cpu_addr[3:0];
wire [7:0]  io_data     = ~SUB_IOn ? sub_data_out[7:0] : cpu_data_out[7:0];
wire        io_rw       = ~SUB_IOn ? sub_rw : cpu_rw;
wire        io_ds_n     = ~SUB_IOn ? sub_ds_n[0] : cpu_ds_n[0];

wire        sound_a1    = ~SUB_SOUNDn ? sub_addr[0] : cpu_addr[0];
wire [3:0]  sound_data  = ~SUB_SOUNDn ? sub_data_out[3:0] : cpu_data_out[3:0];
wire        sound_rw    = ~SUB_SOUNDn ? sub_rw : cpu_rw;
wire        sound_ds_n  = ~SUB_SOUNDn ? sub_ds_n[0] : cpu_ds_n[0];

wire [11:0] rod_addr    = ~MAIN_ROADn ? cpu_addr[11:0] : sub_addr[11:0];
wire [15:0] rod_data_in = ~MAIN_ROADn ? cpu_data_out : sub_data_out;
wire        rod_rw      = ~MAIN_ROADn ? cpu_rw : sub_rw;
wire [1:0]  rod_ds_n    = ~MAIN_ROADn ? cpu_ds_n : sub_ds_n;

//////////////////////////////////
//// SHARED RAM
wire [14:0] shared_ram_addr;
wire [15:0] shared_ram_data, shared_ram_q;
wire shared_ram_we_lo_n, shared_ram_we_up_n;

TC0170ABT #(.WIDTHAD(15)) tc0170abt(
    .clk,
    .ce_cpu,
    .ce_cpu_180,

    .sub_dtack_late(~cfg.sub_dtack_fast),

    .MCSn(SHAREDn),
    .MA({ cpu_addr[14:13] & {2{cfg.shared_64k}}, cpu_addr[12:0] }),
    .MDin(cpu_data_out),
    .MDout(shared_main_q),
    .MRWn(cpu_rw),
    .MUDSn(cpu_ds_n[1]),
    .MLDSn(cpu_ds_n[0]),
    .MDTACKn(shared_main_dtack_n),

    .SCSn(SUB_SHAREDn),
    .SA({ sub_addr[14:13] & {2{cfg.shared_64k}}, sub_addr[12:0] }),
    .SDin(sub_data_out),
    .SDout(shared_sub_q),
    .SRWn(sub_rw),
    .SUDSn(sub_ds_n[1]),
    .SLDSn(sub_ds_n[0]),
    .SDTACKn(shared_sub_dtack_n),

    .RA(shared_ram_addr),
    .RDin(shared_ram_q),
    .RDout(shared_ram_data),
    .RWELn(shared_ram_we_lo_n),
    .RWEHn(shared_ram_we_up_n)
);

wire [14:0] shared_ram_ss_addr;
wire [15:0] shared_ram_ss_data;
wire shared_ram_ss_lds_n, shared_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(15), .SS_IDX(SSIDX_SHARED_RAM)) shared_ram_ss(
    .clk,

    .addr_in(shared_ram_addr),
    .lds_n_in(shared_ram_we_lo_n),
    .uds_n_in(shared_ram_we_up_n),
    .data_in(shared_ram_data),

    .q(shared_ram_q),

    .addr_out(shared_ram_ss_addr),
    .lds_n_out(shared_ram_ss_lds_n),
    .uds_n_out(shared_ram_ss_uds_n),
    .data_out(shared_ram_ss_data),

    .ssbus(ssb[SSIDX_SHARED_RAM])
);

wire big_is_shared = cfg.shared_64k;
wire [15:0] big_ram_q, small_ram_q;
assign workram_q    = big_is_shared ? small_ram_q : big_ram_q;
assign shared_ram_q = big_is_shared ? big_ram_q : small_ram_q;

m68k_ram #(.WIDTHAD(15)) big_ram(
    .clock(clk),
    .address(big_is_shared == 1'b1 ? shared_ram_ss_addr[14:0] : work_ram_ss_addr[14:0]),
    .we_lds_n(big_is_shared == 1'b1 ? shared_ram_ss_lds_n : work_ram_ss_lds_n),
    .we_uds_n(big_is_shared == 1'b1 ? shared_ram_ss_uds_n : work_ram_ss_uds_n),
    .data(big_is_shared == 1'b1 ? shared_ram_ss_data : work_ram_ss_data),
    .q(big_ram_q)
);

m68k_ram #(.WIDTHAD(13)) small_ram(
    .clock(clk),
    .address(big_is_shared == 1'b0 ? shared_ram_ss_addr[12:0] : work_ram_ss_addr[12:0]),
    .we_lds_n(big_is_shared == 1'b0 ? shared_ram_ss_lds_n : work_ram_ss_lds_n),
    .we_uds_n(big_is_shared == 1'b0 ? shared_ram_ss_uds_n : work_ram_ss_uds_n),
    .data(big_is_shared == 1'b0 ? shared_ram_ss_data : work_ram_ss_data),
    .q(small_ram_q)
);

//////////////////////////////////
//// ROM
wire [26:0] main_sdr_addr, sub_sdr_addr;
wire [63:0] main_sdr_q, sub_sdr_q;
wire main_sdr_req, main_sdr_ack, sub_sdr_req, sub_sdr_ack;

rom_cache #(.SDR_BASE(CPU_ROM_SDR_BASE)) rom_cache(
    .clk,
    .reset,
    .sdr_addr(main_sdr_addr),
    .sdr_data(main_sdr_q),
    .sdr_req(main_sdr_req),
    .sdr_ack(main_sdr_ack),

    .cs_n(ROMn),
    .busy(main_rom_wait),
    .cpu_addr({ 5'd0, cpu_addr[17:0] }),
    .data(rom_q)
);

rom_cache #(.SDR_BASE(SUB_ROM_SDR_BASE)) sub_rom_cache(
    .clk,
    .reset,
    .sdr_addr(sub_sdr_addr),
    .sdr_data(sub_sdr_q),
    .sdr_req(sub_sdr_req),
    .sdr_ack(sub_sdr_ack),

    .cs_n(SUB_ROMn),
    .busy(sub_rom_wait),
    .cpu_addr({ 5'd0, sub_addr[17:16] & {2{~cfg.sub_rom_128k}}, sub_addr[15:0] }),
    .data(sub_rom_q)
);

sdr_share sdr_share(
    .clk,

    .sdr_addr(sdr_cpu_addr),
    .sdr_data(sdr_cpu_q),
    .sdr_req(sdr_cpu_req),
    .sdr_ack(sdr_cpu_ack),

    .a_addr(main_sdr_addr), .a_data(main_sdr_q), .a_req(main_sdr_req), .a_ack(main_sdr_ack),
    .b_addr(sub_sdr_addr),  .b_data(sub_sdr_q),  .b_req(sub_sdr_req),  .b_ack(sub_sdr_ack)
);

//////////////////////////////////
//// INTERRUPTS
//
// On S.C.I.: level 4 on both CPUs at the start of vertical blank, and level 6 on the main CPU 16 pixels
// later in every second frame. That it is the first line after the picture was not measured.

// On Battle Shark level 6 is the end of a conversion of the ADC instead.

wire int_adc;
wire int_line = ce_pixel & global_vcnt == vblank_line & ~paused;

assign cpu_ipl_n = main_ss_irq ? ~3'd7 : (int6 | int_adc) ? ~3'd6 : int_vblank ? ~cfg.vblank_level : ~3'd0;
assign sub_ipl_n = sub_ss_irq ? ~3'd7 : sub_int_vblank ? ~cfg.vblank_level : ~3'd0;

always_ff @(posedge clk) begin
    if (cpu_iack & ~cpu_as_n & cpu_rw & cpu_addr[2:0] == cfg.vblank_level) int_vblank <= 0;
    if (cpu_iack & ~cpu_as_n & cpu_rw & cpu_addr[2:0] == 3'd6) int6 <= 0;
    if (sub_iack & ~sub_as_n & sub_rw & sub_addr[2:0] == cfg.vblank_level) sub_int_vblank <= 0;

    if (int_line && chip_pixel == 9'd2) begin
        int_vblank <= 1;
        sub_int_vblank <= 1;
        int6_frame <= ~int6_frame;
        if (~int6_frame | cfg.obj_60hz) obj_buffer <= ~obj_buffer;
    end

    if (int_line && chip_pixel == 9'd18 && int6_frame && cfg.obj_level6) int6 <= 1;

    if (ss_regs_wr) { int_vblank, int6, sub_int_vblank, int6_frame, obj_buffer } <= ss_int;

    if (reset) begin
        int_vblank <= 0;
        int6 <= 0;
        sub_int_vblank <= 0;
        int6_frame <= 0;
        obj_buffer <= 0;
    end
end

//////////////////////////////////
//// INPUTS
//
// Buttons: accelerator, brake, nitro, gear (1 = high), gun, center of the steering wheel. Where they
// are connected is that of S.C.I.

// The shifter of the cabinet is a switch that stays closed in high gear. With a button every press shifts,
// as in MAME, and the game starts in low gear
reg  gear_button_prev, gear_shifted;
wire gear_high = gear_hold ? joystick_p1[7] : gear_shifted;

always_ff @(posedge clk) begin
    gear_button_prev <= joystick_p1[7];
    if (joystick_p1[7] & ~gear_button_prev) gear_shifted <= ~gear_shifted;
    if (reset) gear_shifted <= 0;
end

logic [7:0] IN0, IN1, IN2;

always_comb begin
    IN0 = { 2'b00, joystick_p1[5], 1'b0, coin[1:0] ^ {2{cfg.io_coin_high}}, joystick_p1[8], 1'b0 };
    IN1 = { 2'b00, joystick_p1[4], gear_high, start[0], joystick_p1[9], 1'b0, joystick_p1[6] };
    IN2 = 8'd0;

    // S.C.I. has its gun where this has the gear shift, and nothing where the reverse gear is
    if (cfg.io_gear_in0) begin
        IN0 = { joystick_p1[8], 1'b0, joystick_p1[5], 1'b0, coin[1:0], gear_high, 1'b0 };
        IN1 = { 2'b00, joystick_p1[4], 1'b0, start[0], joystick_p1[9], 1'b0, joystick_p1[6] };
    end

    // The directions are for the version of the game with a joystick, on the others they are only in its test
    if (cfg.io_shooter) begin
        IN0 = { 6'd0, coin[0], coin[1] };
        IN1 = 8'd0;
        IN2 = { joystick_p1[5:4], joystick_p1[1], joystick_p1[0], joystick_p1[2], joystick_p1[3], start[1:0] };
    end
end

// The analog stick, and the two knobs that adjust it in the center
wire [7:0] adc_x, adc_y;

stick_position stick_position(
    .clk,
    .reset,
    .frame(int_line && chip_pixel == 9'd2),

    .right(joystick_p1[0]), .left(joystick_p1[1]), .down(joystick_p1[2]), .up(joystick_p1[3]),
    .stick_x(stick_x), .stick_y(stick_y),

    .x(adc_x), .y(adc_y)
);

adc0809 #(.SS_IDX(SSIDX_ADC)) adc(
    .clk,
    .ce_4m,
    .reset,

    .CSn(ADCn | cpu_ds_n[0]),
    .RWn(cpu_rw),
    .A(cpu_addr[2:0]),
    .Dout(adc_data_out),

    .INT(int_adc),

    .in('{ adc_x, 8'h80, adc_y, 8'h80, 8'hff, 8'hff, 8'hff, 8'hff }),

    .ssbus(ssb[SSIDX_ADC])
);

// The TC0040IOC has the registers of the TC0220IOC behind two addresses: 1 selects the register that is
// at 0. Reading 1 is the watchdog
wire io_port_write = cfg.io_port & io_addr[0] & ~IOn & ~io_ds_n & ~io_rw;
always_ff @(posedge clk) begin
    if (io_port_write) io_port <= io_data[3:0];
    if (ss_regs_wr) io_port <= ss_io_port;
    if (reset) io_port <= 4'd0;
end

wire [3:0] io_reg = ~cfg.io_port ? { io_addr[3:1], io_addr[0] ^ cfg.io_swap } :
                    (cfg.io_steer_8 & io_port[3:1] == 3'b100) ? { 3'b110, io_port[0] } :
                    io_port;

TC0220IOC #(.SS_IDX(SSIDX_IOC)) tc0220ioc(
    .clk,

    .RES_CLK_IN(0),
    .RES_INn(1),
    .RES_OUTn(),

    .A(io_reg),
    .WEn(io_rw),
    .CSn(IOn | io_ds_n | (cfg.io_port & io_addr[0])),
    .OEn(0),

    .Din(io_data),
    .Dout(io_data_out),

    .COIN_LOCK_A(),
    .COIN_LOCK_B(),
    .COINMETER_A(),
    .COINMETER_B(),

    .INB(~IN2),
    .IN(~{IN1, IN0, dswb, dswa}),

    // The steering wheel
    .rotary_abs(analog_abs),
    .rotary_inc(analog_inc),
    .rotary_a(analog_p1),
    .rotary_b(8'd0),

    .ssbus(ssb[SSIDX_IOC])
);

//////////////////////////////////
//// SPRITES TC0370MSO
//
// SEL of the TC0370MSO decides who has the sprite RAM. The CPU gets it at the first falling edge of SEL after
// its request, until SEL is high again. That is also when the data of a read is latched, and DTACK comes.
//
// A list is drawn in two frames, from 5 lines after level 6 to a line before the next one, and it is shown
// in the two frames after that.

wire obj_sel;
wire [10:0] obj_list_addr;
wire [15:0] obj_ram_q;
reg  [15:0] obj_data_latch;
assign objram_q = obj_data_latch;

// DTACK is this many clocks later than obj_done. On the board it is 20 to 30 ns after SEL, but the 68000 there
// also needs setup time. With this an access is as long as on the board
localparam int OBJ_DTACK_DELAY = 3;

wire obj_request = ~OBJECTn & ~&cpu_ds_n;
reg  obj_slot, obj_done, obj_sel_prev;
reg  [OBJ_DTACK_DELAY-1:0] obj_done_delay;

assign obj_dtack_n = OBJECTn ? 1'b0 : ~obj_done_delay[OBJ_DTACK_DELAY-1];

always_ff @(posedge clk) begin
    obj_sel_prev <= obj_sel;
    obj_done_delay <= { obj_done_delay[OBJ_DTACK_DELAY-2:0], obj_done };

    if (ce_pixel & obj_sel & obj_request & ~obj_done) obj_slot <= 1;

    if (obj_sel & ~obj_sel_prev & obj_slot) begin
        obj_data_latch <= obj_ram_q;
        obj_slot <= 0;
        obj_done <= 1;
    end

    if (~obj_request) begin
        obj_slot <= 0;
        obj_done <= 0;
        obj_done_delay <= '0;
    end
end

wire [12:0] obj_ram_ss_addr;
wire [15:0] obj_ram_ss_data;
wire obj_ram_ss_lds_n, obj_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(13), .SS_IDX(SSIDX_OBJ_RAM)) obj_ram_ss(
    .clk,

    // The register has the upper bits of the address for the chip, at any time
    .addr_in(obj_sel ? { obj_ctrl[1:0], obj_list_addr } : cpu_addr[12:0]),
    .lds_n_in(obj_sel | ~obj_slot | cpu_ds_n[0] | cpu_rw),
    .uds_n_in(obj_sel | ~obj_slot | cpu_ds_n[1] | cpu_rw),
    .data_in(cpu_data_out),

    .q(obj_ram_q),

    .addr_out(obj_ram_ss_addr),
    .lds_n_out(obj_ram_ss_lds_n),
    .uds_n_out(obj_ram_ss_uds_n),
    .data_out(obj_ram_ss_data),

    .ssbus(ssb[SSIDX_OBJ_RAM])
);

m68k_ram #(.WIDTHAD(13)) obj_ram(
    .clock(clk),
    .address(obj_ram_ss_addr),
    .we_lds_n(obj_ram_ss_lds_n),
    .we_uds_n(obj_ram_ss_uds_n),
    .data(obj_ram_ss_data),
    .q(obj_ram_q)
);

wire        sprite_valid /* verilator public_flat */;
wire [63:0] sprite_data;
wire [6:0]  sprite_lines;

TC0370MSO #(.SS_IDX(SSIDX_MSO)) tc0370mso(
    .clk,
    .ce_pixel,
    .reset,

    .run(~paused),

    .pixel(chip_pixel),
    .start_line(global_vcnt == vblank_line + 9'd5 && (int6_frame | cfg.obj_60hz) && cfg.obj_mso),
    .stop_line(global_vcnt == vblank_line - 9'd1 && (~int6_frame | cfg.obj_60hz)),

    .SEL(obj_sel),
    .RA(obj_list_addr),
    .RDin(obj_ram_q),

    .sprite_valid,
    .sprite_data,
    .sprite_lines,

    .ssbus(ssb[SSIDX_MSO])
);

wire [11:0] obj_color;
wire        obj_behind;

sprite_draw #(.SS_IDX(SSIDX_OBJ_FB)) sprite_draw(
    .clk,
    .ce_pixel,
    .reset,

    .sprite_valid,
    .sprite_data,
    .sprite_lines,

    .draw_buffer(obj_buffer),
    .clear(~paused & (~int6_frame | cfg.obj_60hz)),     // Not in a pause, it shows the same frame many times

    .y_offset(cfg.obj_y),
    .rom_4m(cfg.obj_rom_4m),

    .idle(obj_idle),

    .hcnt(global_hcnt),
    .vcnt(global_vcnt),
    .color(obj_color),
    .behind(obj_behind),

    .ddr(ddr_obj),

    .ssbus(ssb[SSIDX_OBJ_FB])
);

//////////////////////////////////
//// SCREEN TC0100SCN or TC0480SCP
//
// Both have 64KB of RAM, a board has one of them
wire [14:0] scn0_ram_addr;
wire [15:0] scn0_ram_din;
wire [15:0] scn0_ram_dout;
wire scn0_ram_we_up_n, scn0_ram_we_lo_n;
wire scn0_ram_ce_0_n;

wire [14:0] scn0_dot_color;

wire [14:0] scp_ram_addr;
wire [15:0] scp_ram_dout;
wire scp_ram_we_up_n, scp_ram_we_lo_n;

wire [14:0] scn_ram_0_ss_addr;
wire [15:0] scn_ram_0_ss_data;
wire scn_ram_0_ss_lds_n, scn_ram_0_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(15), .SS_IDX(SSIDX_SCN_RAM_0)) scn_ram_0_ss(
    .clk,

    .addr_in(cfg.tilemap_480scp ? scp_ram_addr : scn0_ram_addr),
    .lds_n_in(cfg.tilemap_480scp ? scp_ram_we_lo_n : scn0_ram_ce_0_n | scn0_ram_we_lo_n),
    .uds_n_in(cfg.tilemap_480scp ? scp_ram_we_up_n : scn0_ram_ce_0_n | scn0_ram_we_up_n),
    .data_in(cfg.tilemap_480scp ? scp_ram_dout : scn0_ram_dout),

    .q(scn0_ram_din),

    .addr_out(scn_ram_0_ss_addr),
    .lds_n_out(scn_ram_0_ss_lds_n),
    .uds_n_out(scn_ram_0_ss_uds_n),
    .data_out(scn_ram_0_ss_data),

    .ssbus(ssb[SSIDX_SCN_RAM_0])
);

m68k_ram #(.WIDTHAD(15)) scn_ram_0(
    .clock(clk),
    .address(scn_ram_0_ss_addr),
    .we_lds_n(scn_ram_0_ss_lds_n),
    .we_uds_n(scn_ram_0_ss_uds_n),
    .data(scn_ram_0_ss_data),
    .q(scn0_ram_din)
);

localparam bit [8:0] SCN0_HOFS = 9'd399, SCN0_VOFS = 9'd253;

// It is only selected together with the data strobes, because it takes the data at once
wire scn0_chip_dtack_n;
wire SCN0n = SCREENn | cfg.tilemap_480scp;

wire [20:0] scn0_rom_address;
wire [22:0] scp_rom_address;
wire scn0_rom_req, scp_rom_req;
assign sdr_scn0_addr = SCN0_ROM_SDR_BASE[26:0] + (cfg.tilemap_480scp ? { 4'b0, scp_rom_address } : { 6'b0, scn0_rom_address });
assign sdr_scn0_req = cfg.tilemap_480scp ? scp_rom_req : scn0_rom_req;

TC0100SCN #(.SS_IDX(SSIDX_SCN_0)) scn0(
    .clk(clk),
    .ce_13m(ce_13m),
    .ce_pixel,

    .reset,

    // CPU interface
    .VA(cpu_word_addr[17:0]),
    .Din(cpu_data_out),
    .Dout(scn0_data_out),
    .LDSn(cpu_ds_n[0]),
    .UDSn(cpu_ds_n[1]),
    .SCCSn(SCN0n | &cpu_ds_n),
    .RW(cpu_rw),
    .DACKn(scn0_chip_dtack_n),

    // RAM interface
    .SA(scn0_ram_addr),
    .SDin(scn0_ram_din),
    .SDout(scn0_ram_dout),
    .WEUPn(scn0_ram_we_up_n),
    .WELOn(scn0_ram_we_lo_n),
    .SCE0n(scn0_ram_ce_0_n),
    .SCE1n(),

    // ROM interface
    .rom_address(scn0_rom_address),
    .rom_req(scn0_rom_req),
    .rom_ack(sdr_scn0_ack),
    .rom_data(sdr_scn0_q[31:0]),

    // Video interface
    .SC(scn0_dot_color),
    .HSYNn(),
    .HBLOn(),
    .VSYNn(),
    .VBLOn(),
    .OLDH(),
    .OLDV(),
    .IHLD(global_hcnt == SCN0_HOFS),
    .IVLD(global_vcnt == SCN0_VOFS),

    .ssbus(ssb[SSIDX_SCN_0])
);

assign scn0_dtack_n = ~SCN0n & (&cpu_ds_n | scn0_chip_dtack_n);

// Measured on a Double Axle board. The text is where MAME has it, and the backgrounds are one pixel left of MAME.
localparam bit [8:0] SCP_HOFS = 9'd357, SCP_VOFS = 9'd254;

wire SCPn = SCREENn | ~cfg.tilemap_480scp;
wire scp_chip_dtack_n;
wire [15:0] scp_dot_color;

TC0480SCP #(.SS_IDX(SSIDX_480SCP)) tc0480scp(
    .clk,
    .ce(ce_pixel),

    .reset,

    // CPU interface
    .VA(cpu_word_addr[17:0]),
    .VDin(cpu_data_out),
    .VDout(scp_data_out),
    .LDSn(cpu_ds_n[0]),
    .UDSn(cpu_ds_n[1]),
    .CSn(SCPn | &cpu_ds_n),
    .RW(cpu_rw),
    .VDTACKn(scp_chip_dtack_n),

    // RAM interface
    .RA(scp_ram_addr),
    .RADin(scn0_ram_din),
    .RADout(scp_ram_dout),
    .RWALn(scp_ram_we_lo_n),
    .RWAHn(scp_ram_we_up_n),
    .RADOEn(),

    // ROM interface
    .rom_address(scp_rom_address),
    .rom_data(sdr_scn0_q),
    .rom_req(scp_rom_req),
    .rom_ack(sdr_scn0_ack),

    .devils_bit(0),

    // Video interface
    .SD(scp_dot_color),
    .HSYNn(),
    .HBLNn(),
    .VSYNn(),
    .VBLNn(),
    .HLDn(),
    .VLDn(),
    .OUHLDn(global_hcnt != SCP_HOFS),
    .OUVLDn(global_vcnt != SCP_VOFS),

    .ssbus(ssb[SSIDX_480SCP])
);

assign scp_dtack_n = ~SCPn & (&cpu_ds_n | scp_chip_dtack_n);

//////////////////////////////////
//// ROAD TC0150ROD
wire [11:0] road_ram_addr;
wire [15:0] road_ram_din, road_ram_dout;
wire road_ram_we_up_n, road_ram_we_lo_n;

wire [11:0] road_ram_ss_addr;
wire [15:0] road_ram_ss_data;
wire road_ram_ss_lds_n, road_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(12), .SS_IDX(SSIDX_ROAD_RAM)) road_ram_ss(
    .clk,

    .addr_in(road_ram_addr),
    .lds_n_in(road_ram_we_lo_n),
    .uds_n_in(road_ram_we_up_n),
    .data_in(road_ram_dout),

    .q(road_ram_din),

    .addr_out(road_ram_ss_addr),
    .lds_n_out(road_ram_ss_lds_n),
    .uds_n_out(road_ram_ss_uds_n),
    .data_out(road_ram_ss_data),

    .ssbus(ssb[SSIDX_ROAD_RAM])
);

m68k_ram #(.WIDTHAD(12)) road_ram(
    .clock(clk),
    .address(road_ram_ss_addr),
    .we_lds_n(road_ram_ss_lds_n),
    .we_uds_n(road_ram_ss_uds_n),
    .data(road_ram_ss_data),
    .q(road_ram_din)
);

wire [15:0] road_rom_address;
assign sdr_road_addr = ROAD_ROM_SDR_BASE[26:0] + { 8'd0, road_rom_address, 3'd0 };

wire [10:0] road_color;

TC0150ROD #(.SS_IDX(SSIDX_ROAD)) tc0150rod(
    .clk,
    .ce_pixel,

    .reset,

    // CPU interface
    .CSn(ROADn),
    .A(rod_addr),
    .RWn(rod_rw),
    .UDSn(rod_ds_n[1]),
    .LDSn(rod_ds_n[0]),
    .Din(rod_data_in),
    .Dout(rod_data_out),
    .DTACKn(rod_dtack_n),

    // RAM interface
    .RA(road_ram_addr),
    .RDin(road_ram_din),
    .RDout(road_ram_dout),
    .RWELn(road_ram_we_lo_n),
    .RWEHn(road_ram_we_up_n),

    // ROM interface
    .rom_address(road_rom_address),
    .rom_data(sdr_road_q),
    .rom_req(sdr_road_req),
    .rom_ack(sdr_road_ack),

    // Video interface
    .HSYNC(chip_hsync),
    .VSYNC(chip_vsync),
    .RTB(road_color),

    .ssbus(ssb[SSIDX_ROAD])
);

//////////////////////////////////
//// PRIORITY
//
// A PROM selects the layer for every pixel, IC71 on S.C.I. (C09-20) and IC74 on Double Axle (C78-21). The wiring
// is from sheet 15 of Double Axle's schematics. S.C.I. does what its PROM has with the same wiring, that was measured.
//
//    A1       the sprite pixel is transparent
//    A2       priority bit of the sprite
//    A3       RTB10, there is no road
//    A4       RTB11 of the road. It is not known what that is, here it is always 0. Only the PROM of Racing Beat uses
//             it, to have the road in front of layer 4
//    A7-A5    SCB15-13. TC0100SCN: 01x is the text. TC0480SCP: 1 to 4 for the backgrounds from back to front, 5 is the text
//    A8       bit 2 of the sprite control register
//
//    Q2, Q1   0: tilemaps, 1: road, 2: sprites
//    Q3       bit 2 of the road's color. Bit 3 is 0, and bits 10 and 11 are 1

(* ramstyle = "MLAB, no_rw_check" *) reg [2:0] prio_prom[256] /* verilator public_flat */;
reg [2:0] prio_q;

wire [7:0] prio_addr = {
    obj_ctrl[2],
    cfg.tilemap_480scp ? scp_dot_color[15:13] : scn0_dot_color[14:12],
    1'b0,
    road_color[10] | cfg.no_road,
    obj_behind,
    obj_color[3:0] == 4'd0 | ~cfg.obj_mso
};

always_ff @(posedge clk) begin
    if (bram_wr & |(bram_addr & PRIO_PROM_BLOCK_BASE[23:0])) prio_prom[bram_addr[7:0]] <= bram_data[2:0];
    prio_q <= prio_prom[prio_addr];
end

wire show_obj = prio_q[1:0] == 2'd2;
wire show_road = prio_q[1:0] == 2'd1;

wire [1:0] road_bank = cfg.road_bank_ctrl ? cpu_ctrl[7:6] : cfg.road_bank;
wire       road_bit2 = cfg.road_alt_colors ? road_color[1:0] == 2'd0 : prio_q[2];

wire [11:0] tilemap_color = cfg.tilemap_480scp ? scp_dot_color[11:0] : scn0_dot_color[11:0];
wire [11:0] dot_color = show_obj ? obj_color :
                        show_road ? { road_bank, road_color[9:3], road_bit2, road_color[1:0] } : tilemap_color;

//////////////////////////////////
//// PALETTE TC0260DAR

// DTACK comes once in every pixel, and 1.3 to 2.3 pixels after the select and the data strobe
reg color_select1, color_select2;
wire color_request = ~COLORn & ~&cpu_ds_n & ~cfg.palette_110pcr;

always_ff @(posedge clk) begin
    if (ce_pixel) color_select1 <= color_request;
    if (ce_13m) color_select2 <= color_select1;
    if (~color_request) begin
        color_select1 <= 0;
        color_select2 <= 0;
    end
end

wire dar_chip_dtack_n, dar_dtack_n, pcr_chip_dtack_n, pcr_dtack_n;
wire [15:0] dar_data_out, pcr_data_out;
reg [1:0] dar_done_delay;
assign dar_dtack_n = ~COLORn & ~dar_done_delay[1];

assign color_dtack_n = cfg.palette_110pcr ? pcr_dtack_n : dar_dtack_n;
assign color_data_out = cfg.palette_110pcr ? pcr_data_out : dar_data_out;

always_ff @(posedge clk) begin
    dar_done_delay <= color_request ? { dar_done_delay[0], color_select2 & ~dar_chip_dtack_n } : 2'd0;
end

wire [15:0] color_ram_q, dar_ram_data, pcr_ram_data;
wire [13:0] dar_ram_addr;
wire [12:0] pcr_ram_addr;
wire dar_ram_we_lo_n, dar_ram_we_up_n, pcr_ram_we_lo_n, pcr_ram_we_up_n;

wire [11:0] color_ram_ss_addr;
wire [15:0] color_ram_ss_data;
wire color_ram_ss_lds_n, color_ram_ss_uds_n;

m68k_ram_ss_adaptor #(.WIDTHAD(12), .SS_IDX(SSIDX_COLOR_RAM)) color_ram_ss(
    .clk,

    .addr_in(cfg.palette_110pcr ? pcr_ram_addr[11:0] : dar_ram_addr[11:0]),
    .lds_n_in(cfg.palette_110pcr ? pcr_ram_we_lo_n : dar_ram_we_lo_n),
    .uds_n_in(cfg.palette_110pcr ? pcr_ram_we_up_n : dar_ram_we_up_n),
    .data_in(cfg.palette_110pcr ? pcr_ram_data : dar_ram_data),

    .q(color_ram_q),

    .addr_out(color_ram_ss_addr),
    .lds_n_out(color_ram_ss_lds_n),
    .uds_n_out(color_ram_ss_uds_n),
    .data_out(color_ram_ss_data),

    .ssbus(ssb[SSIDX_COLOR_RAM])
);

m68k_ram #(.WIDTHAD(12)) color_ram(
    .clock(clk),
    .address(color_ram_ss_addr),
    .we_lds_n(color_ram_ss_lds_n),
    .we_uds_n(color_ram_ss_uds_n),
    .data(color_ram_ss_data),
    .q(color_ram_q)
);

wire dar_hblank_n, dar_vblank_n;
reg  pcr_hblank, pcr_vblank;

always_ff @(posedge clk) if (ce_pixel) { pcr_hblank, pcr_vblank } <= { global_hblank, global_vblank };

wire picture_hblank = cfg.palette_110pcr ? pcr_hblank : ~dar_hblank_n;
wire picture_vblank = cfg.palette_110pcr ? pcr_vblank : ~dar_vblank_n;

// Named for a color with red in the high bits
wire [7:0] dar_red, dar_green, dar_blue;
wire [7:0] color_high = cfg.palette_110pcr ? { color_ram_q[14:10], color_ram_q[14:12] } : dar_red;
wire [7:0] color_low  = cfg.palette_110pcr ? { color_ram_q[4:0], color_ram_q[4:2] } : dar_blue;

wire [7:0] color_mid  = cfg.palette_110pcr ? { color_ram_q[9:5], color_ram_q[9:7] } : dar_green;

// The chips can not read their RAM while it is saved or restored, so the picture is black
wire ss_blank = ss_state == SST_SAVE_WRITE || ss_state == SST_RESTORE_READ;

wire [23:0] picture = ss_blank ? 24'd0 : cfg.color_xrgb ? { color_high, color_mid, color_low } : { color_low, color_mid, color_high };
wire [23:0] picture_out;

screen_mirror screen_mirror(
    .clk,
    .enable(cfg.mirror),

    .ce_pixel,
    .hblank_in(picture_hblank),
    .vblank_in(picture_vblank),
    .rgb_in(picture),

    .hblank,
    .vblank,
    .rgb(picture_out)
);

gear_indicator gear_indicator(
    .clk,

    .wr(gear_wr),
    .wr_addr(gear_addr),
    .wr_data(gear_data),

    .lines_224(cfg.lines_224),
    .gear_high,

    .ce_pixel,
    .hblank,
    .vblank,
    .red_in(picture_out[23:16]),
    .green_in(picture_out[15:8]),
    .blue_in(picture_out[7:0]),
    .red,
    .green,
    .blue
);

TC0110PR #(.SS_IDX(SSIDX_110PCR)) tc0110pcr(
    .clk,
    .ce_pixel,

    // CPU Interface
    .Din(cpu_data_out),
    .Dout(pcr_data_out),

    .VA(cpu_addr[1:0]),
    .RWn(cpu_rw),
    .UDSn(cpu_ds_n[1]),
    .LDSn(cpu_ds_n[0]),

    .SCEn(COLORn | &cpu_ds_n | ~cfg.palette_110pcr),
    .DACKn(pcr_chip_dtack_n),

    // Video Input
    .HSYn(1),
    .VSYn(1),

    .SC({ 3'b000, dot_color }),
    .OB(15'd0),

    // RAM Interface
    .CA(pcr_ram_addr),
    .CDin(color_ram_q),
    .CDout(pcr_ram_data),
    .WELn(pcr_ram_we_lo_n),
    .WEHn(pcr_ram_we_up_n),

    .ssbus(ssb[SSIDX_110PCR])
);

assign pcr_dtack_n = ~COLORn & (&cpu_ds_n | pcr_chip_dtack_n);

TC0260DAR tc0260dar(
    .clk,
    .ce_pixel,
    .ce_double(ce_13m),

    .bpp15(1),
    .bppmix(0),

    // CPU Interface
    .MDin(cpu_data_out),
    .MDout(dar_data_out),

    .MA({ 2'b00, cpu_addr[11:0] }),
    .RWn(cpu_rw),
    .UDSn(cpu_ds_n[1]),
    .LDSn(cpu_ds_n[0]),

    .CS(color_select2),
    .DTACKn(dar_chip_dtack_n),

    // The CPU does not wait for blanking on S.C.I. (measured), it does on Double Axle (pin 22 is grounded)
    .ACCMODE(~cfg.color_wait_blank),

    // Video Input
    .HBLANKn(~global_hblank),
    .VBLANKn(~global_vblank),
    .OHBLANKn(dar_hblank_n),
    .OVBLANKn(dar_vblank_n),

    .IM({ 2'b00, dot_color }),

    .VIDEOR(dar_red),
    .VIDEOG(dar_green),
    .VIDEOB(dar_blue),

    // RAM Interface
    .RA(dar_ram_addr),
    .RDin(color_ram_q),
    .RDout(dar_ram_data),
    .RWELn(dar_ram_we_lo_n),
    .RWEHn(dar_ram_we_up_n)
);

//////////////////////////////////
// AUDIO
//

// The S.C.I. board has no TC0060DCA, so the volumes that its program writes to E400-E403 do nothing. They are
// all the same. On the boards that have it they pan the channels of the YM2610.
wire [15:0] audio_left, audio_right;
wire [9:0] psg_snd;
wire audio_sample;

wire [15:0] SND_ADD;
wire SRAMn, SNWRn, SNRDn, ROMCS0n, ROMCS1n;
wire ROMA14, ROMA15;
wire SNRESn;
wire SNINTn;
wire SNMREQn;
wire OP_Tn;

wire [3:0] syt_z80_dout;
wire [7:0] z80_dout;
wire [7:0] sound_ram_q, sound_rom0_q;
wire [23:0] YAA, YBA;
wire [7:0] YAD, YBD;
wire AOEn, BOEn;

wire [7:0] z80_din = (~ROMCS0n | ~ROMCS1n) ? sound_rom0_q :
                        ~SRAMn ? sound_ram_q :
                        ~OP_Tn ? ym_dout :
                        { 4'd0, syt_z80_dout};


wire [12:0] sound_ram_ss_addr;
wire [7:0]  sound_ram_ss_data;
wire        sound_ram_ss_wren;

ram_ss_adaptor #(.WIDTH(8), .WIDTHAD(13), .SS_IDX(SSIDX_AUDIO_RAM)) sound_ram_ss(
    .clk,

    .wren_in(~SRAMn & ~SNWRn & ~ss_hold),
    .addr_in(SND_ADD[12:0]),
    .data_in(z80_dout),

    .q(sound_ram_q),

    .wren_out(sound_ram_ss_wren),
    .addr_out(sound_ram_ss_addr),
    .data_out(sound_ram_ss_data),

    .ssbus(ssb[SSIDX_AUDIO_RAM])
);

singleport_ram #(.WIDTH(8), .WIDTHAD(13)) sound_ram(
    .clock(clk),
    .wren(sound_ram_ss_wren),
    .address(sound_ram_ss_addr),
    .data(sound_ram_ss_data),
    .q(sound_ram_q)
);

wire sound_rom0_wr = bram_wr & |(bram_addr[23:0] & AUDIO_ROM_BLOCK_BASE[23:0]);

pocket_z80_rom sound_rom(
    .clock(clk),
    .wren(sound_rom0_wr),
    .address(sound_rom0_wr ? bram_addr[16:0] : {ROMCS0n, ROMA15, ROMA14, SND_ADD[13:0]}),
    .data(bram_data),
    .q(sound_rom0_q),
    .overrun(),
    .sram_a, .sram_dq, .sram_oe_n, .sram_we_n, .sram_ub_n, .sram_lb_n
);

// Boards without a sound CPU have the YM2610 on the sub CPU
wire no_z80 = cfg.sub.ym != NOT_THERE;
wire ym_sub_cs = ~SUB_YMn & ~sub_ds_n[0] & ~sub_addr[2];
wire sound_run = ~cfg.ctrl_sound_reset | cpu_ctrl[0];

wire [31:0] z80_ss_in, z80_ss_out;
wire z80_ss_wr, z80_ss_rd, z80_ss_ack;
wire [15:0] z80_ss_state_idx;
wire [7:0] z80_ss_device_idx;

auto_save_adaptor2 #(.SS_IDX(SSIDX_Z80)) z80_ss_adaptor(
    .clk,
    .ssbus(ssb[SSIDX_Z80]),
    .rd(z80_ss_rd),
    .wr(z80_ss_wr),
    .ack(z80_ss_ack),
    .device_idx(z80_ss_device_idx),
    .state_idx(z80_ss_state_idx),
    .wr_data(z80_ss_in),
    .rd_data(z80_ss_out)
);

tv80s z80(

`ifdef USE_AUTO_SS
    .auto_ss_rd(z80_ss_rd),
    .auto_ss_wr(z80_ss_wr),
    .auto_ss_device_idx(z80_ss_device_idx),
    .auto_ss_state_idx(z80_ss_state_idx),
    .auto_ss_base_device_idx(0),
    .auto_ss_data_in(z80_ss_in),
    .auto_ss_data_out(z80_ss_out),
    .auto_ss_ack(z80_ss_ack),
`endif

    .clk(clk),
    .cen(ce_4m),
    .reset_n(SNRESn & sound_run & ~no_z80),
    .wait_n(1),
    .int_n(SNINTn),
    .nmi_n(1),
    .busrq_n(1),
    .m1_n(),
    .mreq_n(SNMREQn),
    .iorq_n(),
    .rd_n(SNRDn),
    .wr_n(SNWRn),
    .rfsh_n(),
    .halt_n(),
    .busak_n(),
    .A(SND_ADD),
    .di(z80_din),
    .dout(z80_dout)
);


wire [31:0] ym_ss_in, ym_ss_out;
wire ym_ss_wr, ym_ss_rd, ym_ss_ack;
wire [15:0] ym_ss_state_idx;
wire [7:0] ym_ss_device_idx;

auto_save_adaptor2 #(.SS_IDX(SSIDX_YM)) ym_ss_adaptor(
    .clk,
    .ssbus(ssb[SSIDX_YM]),
    .rd(ym_ss_rd),
    .wr(ym_ss_wr),
    .ack(ym_ss_ack),
    .device_idx(ym_ss_device_idx),
    .state_idx(ym_ss_state_idx),
    .wr_data(ym_ss_in),
    .rd_data(ym_ss_out)
);

jt10 jt10(
`ifdef USE_AUTO_SS
    .auto_ss_rd(ym_ss_rd),
    .auto_ss_wr(ym_ss_wr),
    .auto_ss_device_idx(ym_ss_device_idx),
    .auto_ss_state_idx(ym_ss_state_idx),
    .auto_ss_base_device_idx(0),
    .auto_ss_data_in(ym_ss_in),
    .auto_ss_data_out(ym_ss_out),
    .auto_ss_ack(ym_ss_ack),
`endif

    .rst(no_z80 ? sub_in_reset : ~SNRESn),
    .clk(clk),
    .cen(ce_8m),
    .din(no_z80 ? sub_data_out[7:0] : z80_dout),
    .addr(no_z80 ? sub_addr[1:0] : SND_ADD[1:0]),
    .cs_n((no_z80 ? ~ym_sub_cs : OP_Tn) | ss_hold),
    .wr_n(no_z80 ? sub_rw : SNWRn),

    .dout(ym_dout),
    .irq_n(SNINTn),

    .adpcma_addr(YAA[19:0]),
    .adpcma_bank(YAA[23:20]),
    .adpcma_roe_n(AOEn),
    .adpcma_data(YAD),
    .adpcmb_addr(YBA[23:0]),
    .adpcmb_roe_n(BOEn),
    .adpcmb_data(YBD),

    .psg_A(),
    .psg_B(),
    .psg_C(),
    .fm_snd(),

    .psg_snd(psg_snd),
    .snd_right(audio_right),
    .snd_left(audio_left),
    .snd_sample(audio_sample),
    .ch_enable(6'b111111)
);

TC0140SYT #(.SS_IDX(SSIDX_SYT)) tc0140syt(
    .clk,
    .ce_12m(ce_cpu_steady),
    .ce_4m,

    .RESn(~reset), // FIXME

    .MDin(sound_data),
    .MDout(syt_cpu_dout),
    .MA1(sound_a1),
    .MCSn(SOUNDn | sound_ds_n),
    .MRDn(~sound_rw),
    .MWRn(sound_rw),

    .MREQn(SNMREQn),
    .RDn(SNRDn),
    .WRn(SNWRn),
    .A(SND_ADD),
    .Din(z80_dout[3:0]),
    .Dout(syt_z80_dout),

    .ROUTn(SNRESn),
    .ROMCS0n(ROMCS0n),
    .ROMCS1n(ROMCS1n),
    .RAMCSn(SRAMn),
    .ROMA14(ROMA14),
    .ROMA15(ROMA15),

    .OPXn(OP_Tn),
    .YAOEn(AOEn),
    .YBOEn(BOEn),
    .YAA(YAA),
    .YBA(YBA),
    .YAD(YAD),
    .YBD(YBD),

    .CSAn(),
    .CSBn(),
    .IOA(),
    .IOC(), // FIXME: mute

    .sdr_address(sdr_audio_addr),
    .sdr_data(sdr_audio_q),
    .sdr_req(sdr_audio_req),
    .sdr_ack(sdr_audio_ack),

    .ss_hold,
    .ssbus(ssb[SSIDX_SYT])
);

// The TC0060DCA, on the sub CPU of a board without a sound CPU, or on the Z80 at E400-E403. Each channel of the
// YM2610 has a volume for each side: the right one and then the left one, first for its left channel and then for
// its right one
reg  [7:0] volume[4];
wire [31:0] ss_volume;
wire ss_volume_wr;

auto_save_adaptor #(.N_BITS(32), .SS_IDX(SSIDX_VOLUME)) volume_ss(
    .clk,
    .ssbus(ssb[SSIDX_VOLUME]),
    .bits_in({ volume[3], volume[2], volume[1], volume[0] }),
    .bits_out(ss_volume),
    .bits_wr(ss_volume_wr)
);

always_ff @(posedge clk) begin
    if (~SUB_VOLUMEn & ~sub_ds_n[0] & ~sub_rw & ~sub_addr[2]) volume[sub_addr[1:0]] <= sub_data_out[7:0];
    if (cfg.volume_z80 & ~ss_hold & ~SNMREQn & ~SNWRn & SND_ADD[15:2] == 14'h3900) volume[SND_ADD[1:0]] <= z80_dout;
    if (ss_volume_wr) { volume[3], volume[2], volume[1], volume[0] } <= ss_volume;
    if (reset) volume <= '{ default: 8'd0 };
end

audio_mix audio_mix(
    .clk,
    .reset,

    .fm_sample(audio_sample),
    .fm_left(audio_left),
    .fm_right(audio_right),
    .psg(psg_snd),

    .use_volume(cfg.sub.volume != NOT_THERE | cfg.volume_z80),
    .volume_low_gain(cfg.volume_z80),
    .volume,

    .output_left(audio_out_left),
    .output_right(audio_out_right)
);

endmodule
