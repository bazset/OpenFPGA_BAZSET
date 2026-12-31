//
// User core top-level
//
// Instantiated by the real top-level: apf_top
//

`default_nettype none

module core_top (

//
// physical connections
//

///////////////////////////////////////////////////
// clock inputs 74.25mhz. not phase aligned, so treat these domains as asynchronous

input   wire            clk_74a, // mainclk1
input   wire            clk_74b, // mainclk1 

///////////////////////////////////////////////////
// cartridge interface
// switches between 3.3v and 5v mechanically
// output enable for multibit translators controlled by pic32

// GBA AD[15:8]
inout   wire    [7:0]   cart_tran_bank2,
output  wire            cart_tran_bank2_dir,

// GBA AD[7:0]
inout   wire    [7:0]   cart_tran_bank3,
output  wire            cart_tran_bank3_dir,

// GBA A[23:16]
inout   wire    [7:0]   cart_tran_bank1,
output  wire            cart_tran_bank1_dir,

// GBA [7] PHI#
// GBA [6] WR#
// GBA [5] RD#
// GBA [4] CS1#/CS#
//     [3:0] unwired
inout   wire    [7:4]   cart_tran_bank0,
output  wire            cart_tran_bank0_dir,

// GBA CS2#/RES#
inout   wire            cart_tran_pin30,
output  wire            cart_tran_pin30_dir,
// when GBC cart is inserted, this signal when low or weak will pull GBC /RES low with a special circuit
// the goal is that when unconfigured, the FPGA weak pullups won't interfere.
// thus, if GBC cart is inserted, FPGA must drive this high in order to let the level translators
// and general IO drive this pin.
output  wire            cart_pin30_pwroff_reset,

// GBA IRQ/DRQ
inout   wire            cart_tran_pin31,
output  wire            cart_tran_pin31_dir,

// infrared
input   wire            port_ir_rx,
output  wire            port_ir_tx,
output  wire            port_ir_rx_disable, 

// GBA link port
inout   wire            port_tran_si,
output  wire            port_tran_si_dir,
inout   wire            port_tran_so,
output  wire            port_tran_so_dir,
inout   wire            port_tran_sck,
output  wire            port_tran_sck_dir,
inout   wire            port_tran_sd,
output  wire            port_tran_sd_dir,
 
///////////////////////////////////////////////////
// cellular psram 0 and 1, two chips (64mbit x2 dual die per chip)

output  wire    [21:16] cram0_a,
inout   wire    [15:0]  cram0_dq,
input   wire            cram0_wait,
output  wire            cram0_clk,
output  wire            cram0_adv_n,
output  wire            cram0_cre,
output  wire            cram0_ce0_n,
output  wire            cram0_ce1_n,
output  wire            cram0_oe_n,
output  wire            cram0_we_n,
output  wire            cram0_ub_n,
output  wire            cram0_lb_n,

output  wire    [21:16] cram1_a,
inout   wire    [15:0]  cram1_dq,
input   wire            cram1_wait,
output  wire            cram1_clk,
output  wire            cram1_adv_n,
output  wire            cram1_cre,
output  wire            cram1_ce0_n,
output  wire            cram1_ce1_n,
output  wire            cram1_oe_n,
output  wire            cram1_we_n,
output  wire            cram1_ub_n,
output  wire            cram1_lb_n,

///////////////////////////////////////////////////
// sdram, 512mbit 16bit

output  wire    [12:0]  dram_a,
output  wire    [1:0]   dram_ba,
inout   wire    [15:0]  dram_dq,
output  wire    [1:0]   dram_dqm,
output  wire            dram_clk,
output  wire            dram_cke,
output  wire            dram_ras_n,
output  wire            dram_cas_n,
output  wire            dram_we_n,

///////////////////////////////////////////////////
// sram, 1mbit 16bit

output  wire    [16:0]  sram_a,
inout   wire    [15:0]  sram_dq,
output  wire            sram_oe_n,
output  wire            sram_we_n,
output  wire            sram_ub_n,
output  wire            sram_lb_n,

///////////////////////////////////////////////////
// vblank driven by dock for sync in a certain mode

input   wire            vblank,

///////////////////////////////////////////////////
// i/o to 6515D breakout usb uart

output  wire            dbg_tx,
input   wire            dbg_rx,

///////////////////////////////////////////////////
// i/o pads near jtag connector user can solder to

output  wire            user1,
input   wire            user2,

///////////////////////////////////////////////////
// RFU internal i2c bus 

inout   wire            aux_sda,
output  wire            aux_scl,

///////////////////////////////////////////////////
// RFU, do not use
output  wire            vpll_feed,


//
// logical connections
//

///////////////////////////////////////////////////
// video, audio output to scaler
output  wire    [23:0]  video_rgb,
output  wire            video_rgb_clock,
output  wire            video_rgb_clock_90,
output  wire            video_de,
output  wire            video_skip,
output  wire            video_vs,
output  wire            video_hs,
    
output  wire            audio_mclk,
input   wire            audio_adc,
output  wire            audio_dac,
output  wire            audio_lrck,

///////////////////////////////////////////////////
// bridge bus connection
// synchronous to clk_74a
output  wire            bridge_endian_little,
input   wire    [31:0]  bridge_addr,
input   wire            bridge_rd,
output  reg     [31:0]  bridge_rd_data,
input   wire            bridge_wr,
input   wire    [31:0]  bridge_wr_data,

///////////////////////////////////////////////////
// controller data
// 
// key bitmap:
//   [0]    dpad_up
//   [1]    dpad_down
//   [2]    dpad_left
//   [3]    dpad_right
//   [4]    face_a
//   [5]    face_b
//   [6]    face_x
//   [7]    face_y
//   [8]    trig_l1
//   [9]    trig_r1
//   [10]   trig_l2
//   [11]   trig_r2
//   [12]   trig_l3
//   [13]   trig_r3
//   [14]   face_select
//   [15]   face_start
//   [31:28] type
// joy values - unsigned
//   [ 7: 0] lstick_x
//   [15: 8] lstick_y
//   [23:16] rstick_x
//   [31:24] rstick_y
// trigger values - unsigned
//   [ 7: 0] ltrig
//   [15: 8] rtrig
//
input   wire    [31:0]  cont1_key,
input   wire    [31:0]  cont2_key,
input   wire    [31:0]  cont3_key,
input   wire    [31:0]  cont4_key,
input   wire    [31:0]  cont1_joy,
input   wire    [31:0]  cont2_joy,
input   wire    [31:0]  cont3_joy,
input   wire    [31:0]  cont4_joy,
input   wire    [15:0]  cont1_trig,
input   wire    [15:0]  cont2_trig,
input   wire    [15:0]  cont3_trig,
input   wire    [15:0]  cont4_trig
    
);

// not using the IR port, so turn off both the LED, and
// disable the receive circuit to save power
assign port_ir_tx = 0;
assign port_ir_rx_disable = 1;

// bridge endianness

// cart is unused, so set all level translators accordingly
// directions are 0:IN, 1:OUT
assign cart_tran_bank3 = 8'hzz;
assign cart_tran_bank3_dir = 1'b0;
assign cart_tran_bank2 = 8'hzz;
assign cart_tran_bank2_dir = 1'b0;
assign cart_tran_bank1 = 8'hzz;
assign cart_tran_bank1_dir = 1'b0;
assign cart_tran_bank0 = 4'hf;
assign cart_tran_bank0_dir = 1'b1;
assign cart_tran_pin30 = 1'b0;      // reset or cs2, we let the hw control it by itself
assign cart_tran_pin30_dir = 1'bz;
assign cart_pin30_pwroff_reset = 1'b0;  // hardware can control this
assign cart_tran_pin31 = 1'bz;      // input
assign cart_tran_pin31_dir = 1'b0;  // input

// link port is unused, set to input only to be safe
// each bit may be bidirectional in some applications
assign port_tran_so = 1'bz;
assign port_tran_so_dir = 1'b0;     // SO is output only
assign port_tran_si = 1'bz;
assign port_tran_si_dir = 1'b0;     // SI is input only
assign port_tran_sck = 1'bz;
assign port_tran_sck_dir = 1'b0;    // clock direction can change
assign port_tran_sd = 1'bz;
assign port_tran_sd_dir = 1'b0;     // SD is input and not used

// tie off the rest of the pins we are not using

assign cram1_a = 'h0;
assign cram1_dq = {16{1'bZ}};
assign cram1_clk = 0;
assign cram1_adv_n = 1;
assign cram1_cre = 0;
assign cram1_ce0_n = 1;
assign cram1_ce1_n = 1;
assign cram1_oe_n = 1;
assign cram1_we_n = 1;
assign cram1_ub_n = 1;
assign cram1_lb_n = 1;







assign dbg_tx = 1'bZ;
assign aux_scl = 1'bZ;
assign vpll_feed = 1'bZ;



// Chack uses no external RAM in this first transport-only target.
assign aux_sda=1'bz;
// ---- BAZFRAME Pocket: Taito Z Multicore (core by wickerwaka, Pocket port by BAZSET) ----
assign bridge_endian_little = 0;
assign user1 = 1'bZ;

wire clk_ram, clk_sys, clk_sdr, clk_vid, clk_vid90, clk_aud, sys_locked, aud_locked;
wire pll_locked = sys_locked && aud_locked;
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(5),
    .output_clock_frequency0("106.744000 MHz"), .phase_shift0("0 ps"),     .duty_cycle0(50),
    .output_clock_frequency1("53.372000 MHz"),  .phase_shift1("0 ps"),     .duty_cycle1(50),
    .output_clock_frequency2("6.671500 MHz"),   .phase_shift2("0 ps"),     .duty_cycle2(50),
    .output_clock_frequency3("6.671500 MHz"),   .phase_shift3("37473 ps"), .duty_cycle3(50),
    .output_clock_frequency4("106.744000 MHz"), .phase_shift4("5464 ps"),  .duty_cycle4(50),   // SDRAM chip clock, 210 deg
    .pll_type("General"), .pll_subtype("General")
) sys_pll (.rst(1'b0), .refclk(clk_74a), .outclk({clk_ram, clk_vid90, clk_vid, clk_sys, clk_sdr}), .locked(sys_locked), .fboutclk(), .fbclk(1'b0));
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(1), .output_clock_frequency0("12.288000 MHz"), .phase_shift0("0 ps"), .duty_cycle0(50),
    .pll_type("General"), .pll_subtype("General")
) aud_pll (.rst(1'b0), .refclk(clk_74a), .outclk(clk_aud), .locked(aud_locked), .fboutclk(), .fbclk(1'b0));

assign video_rgb_clock    = clk_vid;
assign video_rgb_clock_90 = clk_vid90;
assign audio_mclk         = clk_aud;

// ---- APF commands (no menu registers: Display Modes and Controls only) ----
wire reset_n, allcomplete, osnotify_inmenu, slot_req;
wire [31:0] cmd_bridge_rd_data;
always @* bridge_rd_data = (bridge_addr[31:24] == 8'hF8) ? cmd_bridge_rd_data : 32'd0;
core_bridge_cmd icb (
    .clk(clk_74a), .reset_n(reset_n),
    .bridge_endian_little(bridge_endian_little), .bridge_addr(bridge_addr),
    .bridge_rd(bridge_rd), .bridge_rd_data(cmd_bridge_rd_data),
    .bridge_wr(bridge_wr), .bridge_wr_data(bridge_wr_data),
    .status_boot_done(pll_locked), .status_setup_done(pll_locked), .status_running(reset_n),
    .dataslot_requestread(), .dataslot_requestread_id(), .dataslot_requestread_ack(1'b1), .dataslot_requestread_ok(1'b0),
    .dataslot_requestwrite(slot_req), .dataslot_requestwrite_id(), .dataslot_requestwrite_size(),
    .dataslot_requestwrite_ack(slot_req), .dataslot_requestwrite_ok(1'b1), .dataslot_allcomplete(allcomplete),
    .savestate_supported(1'b0), .savestate_addr(32'd0), .savestate_size(32'd0), .savestate_maxloadsize(32'd0),
    .savestate_start_ack(1'b0), .savestate_start_busy(1'b0), .savestate_start_ok(1'b0), .savestate_start_err(1'b1),
    .savestate_load_ack(1'b0), .savestate_load_busy(1'b0), .savestate_load_ok(1'b0), .savestate_load_err(1'b1),
    .osnotify_inmenu(osnotify_inmenu),
    .target_dataslot_read(1'b0), .target_dataslot_write(1'b0), .target_dataslot_getfile(1'b0), .target_dataslot_openfile(1'b0),
    .target_dataslot_id(16'd0), .target_dataslot_slotoffset(32'd0), .target_dataslot_bridgeaddr(32'd0), .target_dataslot_length(32'd0),
    .target_buffer_param_struct(32'd0), .target_buffer_resp_struct(32'd0),
    .datatable_addr(10'd0), .datatable_wren(1'b0), .datatable_data(32'd0)
);

// ---- host -> clk_sys ----
reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [31:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0, j1a = 0, j1 = 0;
always @(posedge clk_sys) begin
    s_reset_n <= {s_reset_n[1:0], reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], osnotify_inmenu};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a; j1a <= cont1_joy; j1 <= j1a;
end

// ---- bridge writes to 0x0xxxxxxx -> FIFO -> bytes -> upstream rom_loader ----
wire        lf_empty, lf_rd;
wire [31:0] lf_q;
reg         lf_over = 0;
wire        lf_full;
wire        lf_wr = bridge_wr && bridge_addr[31:28] == 4'h0;
dcfifo #(.lpm_width(32), .lpm_numwords(4096), .lpm_widthu(12), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(lf_wr), .data(bridge_wr_data), .wrfull(lf_full),
    .rdclk(clk_sys), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));
always @(posedge clk_74a) if (lf_wr && lf_full) lf_over <= 1;

wire       rom_wait, bram_wr;
reg        byte_wr = 0;
reg  [7:0] byte_d = 0;
reg  [1:0] byte_n = 0;
reg  [2:0] gap = 0;
wire       take = !byte_wr && !bram_wr && gap == 0 && !rom_wait && !lf_empty;
assign lf_rd = take && byte_n == 2'd3;
always @(posedge clk_sys) begin
    byte_wr <= take;
    if (take) begin
        byte_d <= byte_n == 0 ? lf_q[31:24] : byte_n == 1 ? lf_q[23:16] : byte_n == 2 ? lf_q[15:8] : lf_q[7:0];
        byte_n <= byte_n + 2'd1;
    end
    if (bram_wr) gap <= 3'd3;               // the Z80 ROM in SRAM needs 6 clocks a byte, this gives exactly 6
    else if (gap != 0) gap <= gap - 3'd1;
end

wire loading = !s_done[2] || !lf_empty || byte_wr || rom_wait;
reg reset = 1;
always @(posedge clk_sys) reset <= !sys_locked || !s_reset_n[2] || loading;

// ---- memories ----
ddr_if ddr_psram(), ddr_romload(), ddr_taitoz();
ddr_mux ddr_mux(.clk(clk_sys), .x(ddr_psram), .a(ddr_taitoz), .b(ddr_romload));
pocket_ddr_psram psram (
    .clk(clk_sys), .reset(!sys_locked), .ddr(ddr_psram),
    .cram_a(cram0_a), .cram_dq(cram0_dq), .cram_wait(cram0_wait), .cram_clk(cram0_clk), .cram_adv_n(cram0_adv_n),
    .cram_cre(cram0_cre), .cram_ce0_n(cram0_ce0_n), .cram_ce1_n(cram0_ce1_n), .cram_oe_n(cram0_oe_n),
    .cram_we_n(cram0_we_n), .cram_ub_n(cram0_ub_n), .cram_lb_n(cram0_lb_n)
);

wire [26:0] sdr_scn0_addr, sdr_audio_addr, sdr_road_addr, sdr_cpu_addr, sdr_rom_addr;
wire sdr_scn0_req, sdr_audio_req, sdr_road_req, sdr_cpu_req, sdr_rom_req, sdr_rom_rw;
wire sdr_scn0_ack, sdr_audio_ack, sdr_road_ack, sdr_ch3_ack;
wire [63:0] sdr_scn0_q, sdr_road_q, sdr_ch3_dout;
wire [15:0] sdr_audio_q, sdr_rom_din;
wire [1:0]  sdr_rom_be;
board_cfg_t board_cfg;
wire [23:0] bram_addr;
wire  [7:0] bram_data;

rom_loader rom_loader (
    .sys_clk(clk_sys), .ioctl_wr(byte_wr), .ioctl_data(byte_d), .ioctl_wait(rom_wait),
    .sdr_addr(sdr_rom_addr), .sdr_data(sdr_rom_din), .sdr_be(sdr_rom_be), .sdr_req(sdr_rom_req),
    .sdr_ack(loading ? sdr_ch3_ack : sdr_rom_req), .sdr_rw(sdr_rom_rw),
    .ddr(ddr_romload), .bram_addr(bram_addr), .bram_data(bram_data), .bram_wr(bram_wr), .board_cfg(board_cfg)
);

sdram sdram (
    .init(!sys_locked), .clk(clk_sdr), .doRefresh(hb | vb),
    .SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_BA(dram_ba), .SDRAM_DQML(), .SDRAM_DQMH(),
    .SDRAM_nCS(), .SDRAM_nWE(dram_we_n), .SDRAM_nRAS(dram_ras_n), .SDRAM_nCAS(dram_cas_n),
    .SDRAM_CKE(dram_cke), .SDRAM_CLK(),
    .ch1_addr(sdr_scn0_addr), .ch1_dout(sdr_scn0_q), .ch1_req(sdr_scn0_req), .ch1_ack(sdr_scn0_ack),
    .ch2_addr(sdr_audio_addr), .ch2_dout(sdr_audio_q), .ch2_req(sdr_audio_req), .ch2_ack(sdr_audio_ack),
    .ch3_addr(loading ? sdr_rom_addr : sdr_cpu_addr), .ch3_dout(sdr_ch3_dout), .ch3_din(sdr_rom_din),
    .ch3_be(loading ? sdr_rom_be : 2'b00), .ch3_req(loading ? sdr_rom_req : sdr_cpu_req),
    .ch3_rnw(loading ? sdr_rom_rw : 1'b1), .ch3_ack(sdr_ch3_ack),
    .ch4_addr(sdr_road_addr), .ch4_dout(sdr_road_q), .ch4_req(sdr_road_req), .ch4_ack(sdr_road_ack)
);
altddio_out #(.width(1), .intended_device_family("Cyclone V")) sdclk (
    .datain_h(1'b1), .datain_l(1'b0), .outclock(clk_ram), .dataout(dram_clk),
    .aclr(1'b0), .aset(1'b0), .oe(1'b1), .outclocken(1'b1), .sclr(1'b0), .sset(1'b0), .oe_out());
// MiSTer modules take the byte masks from A[12:11]; the Pocket has its own pins
assign dram_dqm = dram_a[12:11];

// ---- controls: D-pad turns the wheel; a docked analog stick takes over when moved ----
// A accel/fire, B brake/warp, X gun/reverse, Y nitro/pit in, R gear, Select coin, Start start
wire [9:0] joy1 = {1'b0, k1[6], k1[9], k1[7], k1[5], k1[4], k1[0], k1[1], k1[2], k1[3]};
wire [9:0] joy2 = {1'b0, k2[6], k2[9], k2[7], k2[5], k2[4], k2[0], k2[1], k2[2], k2[3]};
reg vb_q = 0;
always @(posedge clk_sys) vb_q <= vb;
wire signed [7:0] dpad_pos;
dpad_steering dpad_steering (
    .clk(clk_sys), .reset(reset), .frame(vb & ~vb_q), .left(k1[2]), .right(k1[3]),
    .sensitivity(3'd0), .invert(1'b0), .position(dpad_pos)
);
wire signed [7:0] stick_x = {~j1[7], j1[6:0]};
wire use_stick = k1[31:28] == 4'h3 && (stick_x > 8'sd12 || stick_x < -8'sd12);
reg [7:0] wheel = 0;
always @(posedge clk_sys) wheel <= use_stick ? stick_x : dpad_pos;
wire coin1, coin2;
coin_pulse cp0 (.clk(clk_sys), .vblank(vb), .button(k1[14]), .pulse(coin1));
coin_pulse cp1 (.clk(clk_sys), .vblank(vb), .button(k2[14]), .pulse(coin2));

// ---- DIP switches: factory defaults from each game's MRA (the core takes them inverted) ----
reg [7:0] dsw_a, dsw_b;
always_comb begin
    dsw_a = ~8'hFF; dsw_b = ~8'hFF;
    case (board_cfg.game)
        GAME_SCI:     dsw_a = ~8'hFE;
        GAME_BSHARK:  dsw_b = ~8'hF7;
        GAME_DBLAXLE: dsw_b = ~8'h7B;
        default: ;
    endcase
end

// Battle Shark aims with the D-pad; a docked analog stick also moves the sight
wire signed [7:0] stick_y = {~j1[15], j1[14:8]};
wire [7:0] aim_x = k1[31:28] == 4'h3 ? stick_x : 8'd0;
wire [7:0] aim_y = k1[31:28] == 4'h3 ? stick_y : 8'd0;

// ---- the game ----
wire ce_pix, hs, vs, hb, vb;
wire [7:0] r, g, b;
wire [15:0] audio_l, audio_r;
TaitoZ taitoz (
    .clk(clk_sys), .reset(reset), .pause(s_menu[2]), .game(board_cfg.game),
    .ce_pixel(ce_pix), .hsync(hs), .hblank(hb), .vsync(vs), .vblank(vb), .red(r), .green(g), .blue(b),
    .dswa(dsw_a), .dswb(dsw_b),
    .joystick_p1(joy1), .joystick_p2(joy2), .joystick_p3(10'd0), .joystick_p4(10'd0),
    .analog_abs(1'b1), .analog_inc(1'b0), .analog_p1(wheel), .analog_p2(8'd0), .stick_x(aim_x), .stick_y(aim_y),
    .start({2'b00, k2[15], k1[15]}), .coin({2'b00, coin2, coin1}),
    .audio_out_left(audio_l), .audio_out_right(audio_r),
    .sdr_cpu_addr(sdr_cpu_addr), .sdr_cpu_q(sdr_ch3_dout), .sdr_cpu_req(sdr_cpu_req),
    .sdr_cpu_ack(loading ? sdr_cpu_req : sdr_ch3_ack),
    .sdr_scn0_addr(sdr_scn0_addr), .sdr_scn0_q(sdr_scn0_q), .sdr_scn0_req(sdr_scn0_req), .sdr_scn0_ack(sdr_scn0_ack),
    .sdr_audio_addr(sdr_audio_addr), .sdr_audio_q(sdr_audio_q), .sdr_audio_req(sdr_audio_req), .sdr_audio_ack(sdr_audio_ack),
    .sdr_road_addr(sdr_road_addr), .sdr_road_q(sdr_road_q), .sdr_road_req(sdr_road_req), .sdr_road_ack(sdr_road_ack),
    .ddr(ddr_taitoz), .obj_debug_idx(13'h1fff),
    .ss_index(2'd0), .ss_do_save(1'b0), .ss_do_restore(1'b0), .ss_state_out(),
    .bram_addr(bram_addr), .bram_data(bram_data), .bram_wr(bram_wr),
    .gear_hold(1'b0), .gear_wr(1'b0), .gear_addr(11'd0), .gear_data(8'd0), .sync_fix(1'b0),
    .sram_a(sram_a), .sram_dq(sram_dq), .sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n),
    .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n)
);

// ---- video: the pixel rate is clk_vid, so no line buffer. Scaler slot 0 = 240 lines, 1 = 224 ----
reg [23:0] p_rgb = 0;
reg p_de = 0, p_hs = 0, p_vs = 0, hs_q = 0, vs_q = 0;
reg [3:0] hs_dly = 0;
reg [8:0] lines = 0;
reg       short_pic = 0, de_line = 0;
always @(posedge clk_sys) if (ce_pix) begin
    hs_q <= hs; vs_q <= vs;
    p_de  <= !hb && !vb;
    p_rgb <= (!hb && !vb) ? {r, g, b} : 24'd0;
    p_vs  <= vs && !vs_q;
    hs_dly <= {hs_dly[2:0], hs && !hs_q};
    p_hs  <= hs_dly[3];
    if (!hb && !vb) de_line <= 1;
    if (hs && !hs_q) begin if (de_line) lines <= lines + 9'd1; de_line <= 0; end
    if (vs && !vs_q) begin short_pic <= lines <= 9'd224 && lines != 0; lines <= 0; end
end
reg [23:0] o_rgb; reg o_de, o_hs, o_vs;
wire [23:0] slotw = {8'd0, 2'd0, short_pic, 13'd0};
always @(posedge clk_vid) begin o_rgb <= (o_de && !p_de) ? slotw : p_rgb; o_de <= p_de; o_hs <= p_hs; o_vs <= p_vs; end
assign video_rgb = o_rgb;
assign video_de  = o_de;
assign video_hs  = o_hs;
assign video_vs  = o_vs;
assign video_skip = 1'b0;

// ---- audio: I2S, 48 kHz from 12.288 MHz ----
reg [15:0] al1, al2, ar1, ar2;
reg [7:0] acnt = 0;
reg [31:0] sh = 0;
always @(posedge clk_aud) begin
    al1 <= s_menu[2] ? 16'd0 : audio_l; al2 <= al1;
    ar1 <= s_menu[2] ? 16'd0 : audio_r; ar2 <= ar1;
    acnt <= acnt + 8'd1;
    if (acnt[1:0] == 2'd3) begin
        if (acnt[6:2] == 5'd0) sh <= {(acnt[7] ? ar2 : al2), 16'd0};
        else sh <= {sh[30:0], 1'b0};
    end
end
assign audio_lrck = acnt[7];
assign audio_dac  = sh[31];
endmodule
`default_nettype wire
