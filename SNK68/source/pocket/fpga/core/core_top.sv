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
assign cram0_a = 'h0;
assign cram0_dq = {16{1'bZ}};
assign cram0_clk = 0;
assign cram0_adv_n = 1;
assign cram0_cre = 0;
assign cram0_ce0_n = 1;
assign cram0_ce1_n = 1;
assign cram0_oe_n = 1;
assign cram0_we_n = 1;
assign cram0_ub_n = 1;
assign cram0_lb_n = 1;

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
assign sram_a=0,sram_dq=16'hzzzz,sram_oe_n=1,sram_we_n=1,sram_ub_n=1,sram_lb_n=1;
assign aux_sda=1'bz;
// ---- BAZFRAME Pocket: SNK 68000 ----
assign bridge_endian_little = 0;
assign user1 = 1'bZ;
wire clk_sys, clk_vid, clk_vid90, clk_aud, aud_locked, sys_locked;
wire pll_locked = sys_locked && aud_locked;
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(1), .output_clock_frequency0("12.288000 MHz"), .phase_shift0("0 ps"), .duty_cycle0(50),
    .pll_type("General"), .pll_subtype("General")
) aud_pll (.rst(1'b0), .refclk(clk_74a), .outclk(clk_aud), .locked(aud_locked), .fboutclk(), .fbclk(1'b0));
assign video_rgb_clock = clk_vid;
assign video_rgb_clock_90 = clk_vid90;
assign audio_mclk = clk_aud;
reg [14:0] rdy = 0;                       // SDRAM needs 200 us after lock (14400 clocks at 72 MHz)
always @(posedge clk_sys) if (sys_locked && !rdy[14]) rdy <= rdy + 1'd1;

// ---- APF commands (no menu registers: BAZFRAME standard 1, Display Modes and Controls only) ----
wire reset_n, allcomplete, osnotify_inmenu, slot_req;
wire [31:0] cmd_bridge_rd_data;
wire        sdram_ready = rdy[14];
reg   [2:0] s_ramrdy = 0;
always @(posedge clk_74a) s_ramrdy <= {s_ramrdy[1:0], sdram_ready};
always @* bridge_rd_data = (bridge_addr[31:24] == 8'hF8) ? cmd_bridge_rd_data : 32'd0;
core_bridge_cmd icb (
    .clk(clk_74a), .reset_n(reset_n),
    .bridge_endian_little(bridge_endian_little), .bridge_addr(bridge_addr),
    .bridge_rd(bridge_rd), .bridge_rd_data(cmd_bridge_rd_data),
    .bridge_wr(bridge_wr), .bridge_wr_data(bridge_wr_data),
    .status_boot_done(pll_locked), .status_setup_done(pll_locked && s_ramrdy[2]), .status_running(reset_n),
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
reg [2:0] s_reset_n = 0, s_done = 0;
reg [31:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0;
always @(posedge clk_sys) begin
    s_reset_n <= {s_reset_n[1:0], reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
end

// ---- loader: bridge words -> FIFO -> one byte per 6 clocks (24 per word, the bridge needs 31) ----
// File: 16-byte header (0 = board id, 1 = DSW1, 2 = DSW2), then the MiSTer index-0 image.
wire lf_empty;
wire [56:0] lf_q;
reg lf_rd = 0;
dcfifo #(.lpm_width(57), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(bridge_wr && bridge_addr[31:28] == 4'h0), .data({bridge_addr[24:0], bridge_wr_data}),
    .rdclk(clk_sys), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

reg        dl = 0, wr = 0, loaded = 0, busy = 0;
reg  [7:0] idx = 8'd1, din = 0;
reg        vert = 0;              // header byte 3: vertical game (scaler slot 1)
reg [24:0] da = 0;
reg [56:0] word = 0;
reg  [1:0] bsel = 0;
reg  [2:0] step = 0;
wire [24:0] fa = {word[56:34], bsel};     // file address of this byte
wire  [7:0] fb = word[31 - 8*bsel -: 8];
always @(posedge clk_sys) begin
    lf_rd <= 0;
    wr <= 0;
    if (!busy) begin
        if (!lf_empty && !lf_rd && sdram_ready) begin word <= lf_q; lf_rd <= 1; busy <= 1; bsel <= 0; step <= 0; end
        else if (s_done[2] && lf_empty && dl) begin dl <= 0; loaded <= 1; end
    end else begin
        step <= step + 1'd1;
        if (step == 3'd0) begin
            dl <= 1;
            din <= fb;
            if (fa == 25'd3) vert <= fb[0];
            if (fa < 25'd16) begin
                idx <= (fa == 25'd0) ? 8'd1 : 8'd254;
                da  <= (fa == 25'd0) ? 25'd0 : fa - 25'd1;
            end else begin
                idx <= 8'd0;
                da  <= fa - 25'd16;
            end
        end
        if (step == 3'd2) wr <= !(fa >= 25'd3 && fa < 25'd16);
        if (step == 3'd5) begin
            step <= 0;
            bsel <= bsel + 1'd1;
            if (bsel == 2'd3) busy <= 0;
        end
    end
end

// ---- controls: A B X = buttons 1-3, L/R = rotary, Select = coin, Start = start ----
wire [15:0] joy0 = {2'b0, k1[8], k1[9], 1'b0, 1'b0, k1[14], 1'b0, k1[15], k1[6], k1[5], k1[4], k1[0], k1[1], k1[2], k1[3]};
wire [15:0] joy1 = {2'b0, k2[8], k2[9], 1'b0, k2[14], 1'b0, k2[15], 1'b0, k2[6], k2[5], k2[4], k2[0], k2[1], k2[2], k2[3]};

// ---- the game machine (upstream MiSTer top level, patched by setup.py) ----
wire ce_pix, hb, vb, hs, vs, pause_cpu;
wire [23:0] rgb;
wire signed [15:0] core_l, core_r;
wire sd_cke, sd_clk, sd_dqml, sd_dqmh;
wire [12:0] sd_a;
wire [1:0] sd_ba;
snk68_core core (
    .CLK_50M(clk_74a), .RESET(!(s_reset_n[2] && loaded)),
    .pk_joy0(joy0), .pk_joy1(joy1), .pk_dl(dl), .pk_wr(wr), .pk_index(idx), .pk_data(din), .pk_addr(da),
    .pk_ce(ce_pix), .pk_hb(hb), .pk_vb(vb), .pk_hs(hs), .pk_vs(vs), .pk_rgb(rgb),
    .pk_vid(clk_vid), .pk_vid90(clk_vid90), .pk_clk(clk_sys), .pk_locked(sys_locked), .pk_pause(pause_cpu),
    .AUDIO_L(core_l), .AUDIO_R(core_r), .OSD_STATUS(1'b0),
    .SDRAM_CLK(sd_clk), .SDRAM_CKE(sd_cke), .SDRAM_A(sd_a), .SDRAM_BA(sd_ba), .SDRAM_DQ(dram_dq),
    .SDRAM_DQML(sd_dqml), .SDRAM_DQMH(sd_dqmh), .SDRAM_nCS(), .SDRAM_nCAS(dram_cas_n),
    .SDRAM_nRAS(dram_ras_n), .SDRAM_nWE(dram_we_n)
);
altddio_out #(.width(1), .intended_device_family("Cyclone V")) sdclk (
    .datain_h(1'b1), .datain_l(1'b0), .outclock(sd_clk), .dataout(dram_clk),
    .aclr(1'b0), .aset(1'b0), .oe(1'b1), .outclocken(1'b1), .sclr(1'b0), .sset(1'b0), .oe_out());
assign dram_cke = sd_cke;
assign dram_a = sd_a;
assign dram_ba = sd_ba;
assign dram_dqm = {sd_dqmh, sd_dqml};

// ---- video: clk_6M free-runs at exactly the clk_vid rate ----
reg [23:0] p_rgb = 0;
reg p_de = 0, p_hs = 0, p_vs = 0, hs_q = 0, vs_q = 0, ce_q = 0;
always @(posedge clk_sys) begin
    ce_q <= ce_pix;
    if (ce_pix && !ce_q) begin
        hs_q <= hs; vs_q <= vs;
        p_de  <= !hb && !vb;
        p_rgb <= (!hb && !vb) ? rgb : 24'd0;
        p_vs  <= vs && !vs_q;
        p_hs  <= hs && !hs_q;
    end
end
reg [23:0] o_rgb; reg o_de, o_hs, o_vs;
// end-of-line word: set scaler slot (video.json 0 = horizontal, 1 = rotated)
wire [23:0] slotw = {8'd0, 2'd0, vert, 13'd0};
always @(posedge clk_vid) begin o_rgb <= (o_de && !p_de) ? slotw : p_rgb; o_de <= p_de; o_hs <= p_hs; o_vs <= p_vs; end
assign video_rgb = o_rgb;
assign video_de = o_de;
assign video_hs = o_hs;
assign video_vs = o_vs;
assign video_skip = 1'b0;

// ---- DC block, about 7.5 Hz (BAZFRAME rule 20) ----
function signed [15:0] sat(input signed [31:0] v);
    sat = (v > 32767) ? 16'sh7FFF : (v < -32768) ? 16'sh8000 : v[15:0];
endfunction
reg [10:0] adiv = 0;
reg signed [31:0] dcl = 0, dcr = 0;
reg signed [15:0] audio_l = 0, audio_r = 0;
always @(posedge clk_sys) begin
    adiv <= (adiv == 11'd1499) ? 11'd0 : adiv + 1'd1;      // 48 kHz
    if (adiv == 0) begin
        dcl <= dcl + (((core_l <<< 10) - dcl) >>> 10);
        dcr <= dcr + (((core_r <<< 10) - dcr) >>> 10);
        audio_l <= sat(core_l - (dcl >>> 10));
        audio_r <= sat(core_r - (dcr >>> 10));
    end
end

// ---- audio: I2S, 48 kHz from 12.288 MHz ----
reg [15:0] al1, al2, ar1, ar2;
reg [7:0] acnt = 0;
reg [31:0] sh = 0;
always @(posedge clk_aud) begin
    al1 <= pause_cpu ? 16'd0 : audio_l; al2 <= al1;
    ar1 <= pause_cpu ? 16'd0 : audio_r; ar2 <= ar1;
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
