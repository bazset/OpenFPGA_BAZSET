// BAZFRAME Pocket: Atari 68000 core, clk_sys side (everything except the APF shell, so it can be simulated whole).
// The config and control-map blocks are cut unchanged from Arcade-Atari68K.sv (C) 2026 Rodimus, MIT licence.
// No save file (BAZFRAME Pocket standard): hiscore + NVRAM pool inputs on the dispatcher stay tied idle.
module atari68k_core (
    input  logic        clk_sys,
    input  logic        pll_locked,
    input  logic        host_reset_n,    // synchronised to clk_sys
    input  logic        host_done,       // synchronised: all data slots loaded
    input  logic        in_menu,         // synchronised
    // loader FIFO (show-ahead): {bridge byte address[24:0], 32-bit big-endian word}
    input  logic        lf_empty,
    input  logic [56:0] lf_q,
    output logic        lf_rd,
    // synchronised Pocket pads
    input  logic [31:0] k1, k2, k3, k4,
    // SDRAM
    output logic [12:0] dram_a,
    output logic  [1:0] dram_ba,
    inout  wire  [15:0] dram_dq,
    output logic  [1:0] dram_dqm,
    output logic        dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output logic        sdram_ready,
    // native video / audio
    output logic        ce_pix, video_hs, video_vs, video_hblank, video_vblank,
    output logic  [7:0] video_r, video_g, video_b,
    output logic signed [15:0] audio_l, audio_r,
    output logic        pause_cpu,
    output logic        core_reset,
output logic  [7:0] core_var
);
wire CLK_SYS = clk_sys;

// ---- ROM loader: .rom = 96 config/DIP bytes, index-0 image at 128 ----
reg         ioctl_wr = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0, ioctl_index = 0;
reg   [1:0] bn = 0;
reg   [1:0] gap = 0;
reg         pk_we = 0;
reg  [21:0] pk_a = 0;
reg  [63:0] pk_d = 0;
wire        g_busy;
wire [24:0] lf_a = lf_q[56:32] + {23'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
wire [24:0] img_a = lf_a - 25'd128;
initial lf_rd = 0;
always @(posedge clk_sys) begin
    ioctl_wr <= 0;
    lf_rd    <= 0;
    if (pk_we && !g_busy) pk_we <= 0;
    if (gap != 0) gap <= gap - 2'd1;
    else if (!lf_empty && sdram_ready && !(pk_we && g_busy)) begin
        ioctl_dout <= lf_b;
        if (lf_a >= 25'd128) begin
            ioctl_wr <= 1; ioctl_index <= 8'd0; ioctl_addr <= img_a;
            pk_d[{img_a[2:0], 3'b000} +: 8] <= lf_b;
            if (img_a[2:0] == 3'd7) begin pk_we <= 1; pk_a <= img_a[24:3]; end
        end else begin
            ioctl_wr <= lf_a < 25'd96; ioctl_index <= 8'd1; ioctl_addr <= lf_a;
        end
        bn <= bn + 2'd1;
        if (bn == 2'd3) begin lf_rd <= 1; gap <= 2'd2; end
    end
end
wire ioctl_download = !host_done || !lf_empty || pk_we;
reg [15:0] boot_cnt = 0;
always @(posedge clk_sys)
    if (ioctl_download) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
reg reset = 1;
always @(posedge clk_sys) reset <= !host_reset_n || ioctl_download || !(&boot_cnt);
assign core_reset = reset;
assign core_var = game_var;

// ---- controls in MiSTer joystick bit order ----
function automatic [15:0] joy(input [31:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];    // A B X Y
    joy[8] = k[14]; joy[9] = k[15]; joy[10] = k[9];                // Coin = Select, Start, 2P start = R
    joy[12] = k[10]; joy[13] = k[11];                              // L2 / R2 (dock pads)
endfunction
wire [15:0] joystick_1 = joy(k2), joystick_2 = joy(k3), joystick_3 = joy(k4);
wire [12:0] kb = 13'd0;
// no OSD on the Pocket (BAZFRAME standard: Display Modes and Controls only) and no spinner/analog-stick
// pad on this board family yet -- every upstream config/control reference below reads as 0 / disabled
wire [127:0] status = 128'd0;
wire [15:0] joystick_l_analog_0 = 16'd0, joystick_l_analog_1 = 16'd0;
wire [15:0] joystick_r_analog_0 = 16'd0, joystick_r_analog_1 = 16'd0;
wire  [7:0] joystick_rt_analog_0 = 8'd0;
wire  [8:0] spinner_0 = 9'd0;

// Pause: L toggles, cleared by reset; the Pocket menu also pauses
reg pause_t = 0, l_q = 0;
always @(posedge clk_sys) begin
    l_q <= k1[8];
    if (reset) pause_t <= 0;
    else if (k1[8] && !l_q) pause_t <= !pause_t;
end
reg no_pause = 1'b0;    // Vindicators and Xybots use L as a game button
assign pause_cpu = in_menu || (pause_t && !no_pause);
wire bhbl, bvbl;

// ---- from Arcade-Atari68K.sv, unchanged: game config ----
__CONFIG__
wire [2:0] an_mode = game_cfg[194:192];   // System 1 input mode (unused on Food Fight; needed by the controls cut below)
// signals the controls block needs (MiSTer declares them outside the cut); vblank clocks every analog control
wire vblank = video_vblank;
wire osd_dl = game_var == 8'd8 || game_var == 8'd9;     // Bad Lands, Blasteroids dials
wire [7:0] paddle_0 = 8'd0;
wire [24:0] ps2_mouse = 25'd0;
reg twin = 1'b0;                                        // game uses P1 right stick (control id 40)
always @(posedge clk_sys) begin
    if (ioctl_wr && ioctl_index == 8'd1) begin
        if (ioctl_addr == 25'd0) twin <= 1'b0;
        else if (ioctl_addr >= 25'd16 && ioctl_addr < 25'd64 && ioctl_dout[6:0] == 7'd40) twin <= 1'b1;
    end
    no_pause <= twin || game_var == 8'd6;
end
reg [15:0] joystick_0;
always @* begin
    joystick_0 = joy(k1);
    if (twin) begin            // Vindicators: right tread X up / B down; buttons A, Y, R, L
        joystick_0[4] = k1[4]; joystick_0[5] = k1[7]; joystick_0[6] = k1[9]; joystick_0[7] = k1[8];
        joystick_0[10] = 1'b0; joystick_0[12] = k1[5] | k1[10]; joystick_0[13] = k1[6] | k1[11];
    end
    if (game_var == 8'd6) joystick_0[11] = k1[8];       // Xybots: L = twist left
end
// ---- from Arcade-Atari68K.sv: controls and port map ----
__CONTROLS__

// ---- ROM in SDRAM (upstream ddr_rom unchanged, DDR3 replaced by ddram_sdram) ----
wire        row_req, row_rdy, byte_en, byte_rdy, ram_we, ram_wbusy;
wire [24:0] row_addr, byte_addr, ram_addr;
wire [63:0] row_q, ram_din;
wire  [7:0] byte_q, ram_be;
wire        r_rd, r_we, g_dout_ready;
wire [28:0] r_addr;
wire [63:0] r_din, g_dout;
wire  [7:0] r_be;
ddr_rom #(.ROW_INFL(8), .RAM_WR(1'b0)) rom (
    .clk(clk_sys), .ioctl_download(ioctl_download), .ioctl_wr0(1'b0), .ioctl_addr(25'd0), .ioctl_dout(8'd0), .ioctl_wait(),
    .row_req(row_req), .row_addr(row_addr), .row_q(row_q), .row_rdy(row_rdy),
    .byte_en(byte_en), .byte_addr(byte_addr), .byte_q(byte_q), .byte_rdy(byte_rdy),
    .ram_we(1'b0), .ram_addr(25'd0), .ram_din(64'd0), .ram_be(8'd0), .ram_wbusy(ram_wbusy),
    .sr_we(1'b0), .sr_addr(29'd0), .sr_din(64'd0), .sr_be(8'd0),
    .DDRAM_CLK(), .DDRAM_BUSY(g_busy || pk_we), .DDRAM_BURSTCNT(), .DDRAM_ADDR(r_addr), .DDRAM_DOUT(g_dout),
    .DDRAM_DOUT_READY(g_dout_ready), .DDRAM_RD(r_rd), .DDRAM_DIN(r_din), .DDRAM_BE(r_be), .DDRAM_WE(r_we)
);
ddram_sdram sdram (
    .clk(clk_sys), .init(!pll_locked), .busy(g_busy),
    .rd(r_rd && !pk_we), .we(pk_we || r_we),
    .addr(pk_we ? 29'h07800000 + {7'd0, pk_a} : r_addr), .din(pk_we ? pk_d : r_din), .be(pk_we ? 8'hFF : r_be),
    .dout(g_dout), .dout_ready(g_dout_ready), .ready(sdram_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n)
);

// ---- board (variant forced to Food Fight by the trimmed dispatcher; no save file: hiscore/NVRAM tied idle) ----
atari68k_dispatcher board (
    .clk(clk_sys), .reset(reset), .pause(pause_cpu),
    .variant(game_var), .core_byte(core_byte), .game_flags2(game_flags2), .game_cfg(game_cfg),
    .ce_pix(ce_pix), .in_ports(in_ports), .stick(stick), .analog(analog),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
    .rom_req(row_req), .rom_addr(row_addr), .rom_q(row_q), .rom_rdy(row_rdy),
    .rom_b_en(byte_en), .rom_b_addr(byte_addr), .rom_b_q(byte_q), .rom_b_rdy(byte_rdy),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(video_r), .video_g(video_g), .video_b(video_b), .video_hs(video_hs), .video_vs(video_vs),
    .video_hblank(video_hblank), .video_vblank(video_vblank),
    .audio_l(audio_l), .audio_r(audio_r),
    .ioctl_wr4(1'b0), .nv_addr(11'd0), .nv_q(),
    .hs_a(17'd0), .hs_d(8'd0), .hs_we(1'b0), .hs_q()
);
assign bhbl = video_hblank;
assign bvbl = video_vblank;
endmodule
