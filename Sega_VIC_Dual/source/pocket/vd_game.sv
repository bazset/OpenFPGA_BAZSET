// BAZFRAME Pocket: Sega VIC Dual hardware, game side. The boards and the per-game input tables are upstream
// (RodimusFVC/Arcade-SegaVICDual_MiSTer, commit 5b016a7); loader, controls, audio DC block and video are Pocket glue.
module vd_game
(
    input  wire        clk_74a,          // APF bridge domain
    input  wire        clk,              // 30.93696 MHz
    input  wire        clk_vid,          // 5.15616 MHz = clk/6, same PLL

    input  wire        bridge_wr,
    input  wire [31:0] bridge_addr,
    input  wire [31:0] bridge_wr_data,
    input  wire        host_reset_n,
    input  wire        allcomplete,
    input  wire        inmenu,
    input  wire [15:0] cont1_key, cont2_key,

    output wire [23:0] video_rgb,
    output wire        video_de, video_hs, video_vs,
    output wire signed [15:0] audio_l, audio_r,
    output wire        paused
);

// ---- host -> clk ----
reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [15:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0;
always @(posedge clk) begin
    s_reset_n <= {s_reset_n[1:0], host_reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], inmenu};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
end

// ---- loader: bridge words -> the byte stream upstream gets from MiSTer ----
// ROM file: 0x00 MRA index 1 (64 bytes), 0x60 DIP bytes (index 254), 0x80 index 0 image (64 KB),
// 0x10080 discrete sound programs (index 5, only for games that have them).
wire        lf_empty;
wire [55:0] lf_q;
reg         lf_rd = 0;
wire        lf_wr = bridge_wr && bridge_addr[31:28] == 4'h0;
dcfifo #(.lpm_width(56), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(lf_wr), .data({bridge_addr[23:0], bridge_wr_data}),
    .rdclk(clk), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

reg         ioctl_wr = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0;
reg   [7:0] ioctl_index = 0;
reg   [1:0] bn = 0;
reg         gap = 0;
wire [23:0] lf_a = lf_q[55:32] + {22'd0, bn};
wire  [7:0] lf_b = lf_q[31 - 8*bn -: 8];
always @(posedge clk) begin
    ioctl_wr <= 0;
    lf_rd <= 0;
    gap   <= 0;
    if (!gap && !lf_empty) begin
        ioctl_dout <= lf_b;
        if (lf_a < 24'd64)                            begin ioctl_wr <= 1; ioctl_index <= 8'd1;   ioctl_addr <= 25'(lf_a); end
        else if (lf_a >= 24'd96 && lf_a < 24'd104)    begin ioctl_wr <= 1; ioctl_index <= 8'd254; ioctl_addr <= 25'(lf_a[2:0]); end
        else if (lf_a >= 24'd128 && lf_a < 24'h10080) begin ioctl_wr <= 1; ioctl_index <= 8'd0;   ioctl_addr <= 25'(lf_a - 24'd128); end
        else if (lf_a >= 24'h10080 && lf_a < 24'h18080) begin ioctl_wr <= 1; ioctl_index <= 8'd5; ioctl_addr <= 25'(lf_a - 24'h10080); end
        bn  <= bn + 2'd1;
        gap <= 1;
        if (bn == 2'd3) lf_rd <= 1;
    end
end

wire downloading = !s_done[2] || !lf_empty;
reg [15:0] boot_cnt = 0;
always @(posedge clk) begin
    if (downloading) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
end
reg reset = 1;
always @(posedge clk) reset <= !s_reset_n[2] || downloading || !(&boot_cnt);

// ---- per-game setup, as upstream Arcade-SegaVICDual.sv ----
reg [7:0] game_var = 8'd0;
reg [7:0] game_flags = 8'h90;
reg [7:0] core_byte = 8'd0;
reg [7:0] game_flags2 = 8'd0;
reg [6:0] in_map[48];
reg [7:0] port_idle[6] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'hFF,8'h00};
reg [7:0] port_dip[6]  = '{8'h80,8'h80,8'h80,8'h80,8'h80,8'h80};
wire [5:0] map_idx  = ioctl_addr[5:0] - 6'd16;
wire [2:0] idle_idx = ioctl_addr[2:0] - 3'd4;
wire [3:0] dip_idx4 = ioctl_addr[3:0] - 4'd10;
wire [2:0] dip_idx  = dip_idx4[2:0];
reg [3:0] ds_on = 4'd0;
always @(posedge clk) if (ioctl_wr) begin
    if (ioctl_index == 8'd1 && ioctl_addr == 25'd0) ds_on <= 4'd0;
    if (ioctl_index == 8'd5) ds_on[ioctl_addr[14:13]] <= 1'b1;
end
always @(posedge clk) if (ioctl_wr && ioctl_index == 8'd1) begin
    if (ioctl_addr == 25'd0) game_var    <= ioctl_dout;
    if (ioctl_addr == 25'd1) game_flags  <= ioctl_dout;
    if (ioctl_addr == 25'd2) core_byte   <= ioctl_dout;
    if (ioctl_addr == 25'd3) game_flags2 <= ioctl_dout;
    if (ioctl_addr >= 25'd4  && ioctl_addr < 25'd10) port_idle[idle_idx] <= ioctl_dout;
    if (ioctl_addr >= 25'd10 && ioctl_addr < 25'd16) port_dip[dip_idx]   <= ioctl_dout;
    if (ioctl_addr >= 25'd16 && ioctl_addr < 25'd64) in_map[map_idx]     <= {ioctl_dout[7], ioctl_dout[5:0]};
end
reg [7:0] dip_sw[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'h00,8'h00,8'h00};
always @(posedge clk) if (ioctl_wr && ioctl_index == 8'd254) dip_sw[ioctl_addr[2:0]] <= ioctl_dout;

// ---- Pocket keys -> MiSTer joystick order (R L D U, fire 1-3, -, coin, 1P, 2P) ----
function automatic [15:0] joy(input [15:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6];
    joy[8] = k[14]; joy[9] = k[15];
endfunction
wire [15:0] joystick_0 = joy(k1) | {5'd0, k1[9] | k2[15], 10'd0};   // 2P start: R1, or Start on pad 2
wire [15:0] joystick_1 = joy(k2) & 16'hFDFF;

wire pause_cpu = s_menu[2];
assign paused = pause_cpu;
wire hblank, vblank, hs, vs, ce_pix;
wire [7:0] r, g, b;

wire [3:0] dir1_raw = {joystick_0[3], joystick_0[2], joystick_0[1], joystick_0[0]};
wire [3:0] dir2_raw = joystick_1[3:0];
wire [3:0] dir1, dir2;
ctl_joy4way joy4way_1(.clk(clk), .en(game_flags[0]), .in(dir1_raw), .out(dir1));
ctl_joy4way joy4way_2(.clk(clk), .en(game_flags[0]), .in(dir2_raw), .out(dir2));
wire coin1, coin2;
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp1(.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
    .coin_raw(joystick_0[8]), .coin(coin1));
ctl_coin_impulse #(.PAUSE_MODE(1)) coin_imp2(.clk(clk), .pause(pause_cpu), .vblank(vblank), .en(game_flags[2]),
    .coin_raw(joystick_1[8]), .coin(coin2));
wire [35:0] ctl36;
ctl_ids ids(.joy0(joystick_0), .joy1(joystick_1), .kb(13'd0), .dir1(dir1), .dir2(dir2),
    .coin1(coin1), .coin2(coin2), .coin3(1'b0), .ctl(ctl36));
wire [7:0] tog_btn = {ctl36[16:13], ctl36[8:5]};
wire [7:0] tog_q;
genvar ti;
generate
    for (ti = 0; ti < 8; ti = ti + 1) begin : g_tog
        ctl_toggle btn_toggle(.clk(clk), .clear(downloading), .btn(tog_btn[ti]), .pause(pause_cpu), .q(tog_q[ti]));
    end
endgenerate
// no right stick or rack-advance switch on the Pocket
wire [63:0] ctl = { 6'd0, tog_q,
    joystick_1[5], joystick_1[4], joystick_0[5], joystick_0[4],
    8'd0,
    2'd0, ctl36 };

wire [47:0] port_idle_flat, port_sel_flat, in_ports;
wire [7:0] board_live;
wire [63:0] dip_bytes_flat;
wire [383:0] in_map_flat;
genvar gi;
generate
    for (gi = 0; gi < 6; gi = gi + 1) begin : g_port
        assign port_idle_flat[gi*8 +: 8] = port_idle[gi];
        assign port_sel_flat[gi*8 +: 8]  = port_dip[gi];
    end
    for (gi = 0; gi < 8; gi = gi + 1) begin : g_dip
        assign dip_bytes_flat[gi*8 +: 8] = dip_sw[gi];
    end
    for (gi = 0; gi < 48; gi = gi + 1) begin : g_map
        assign in_map_flat[gi*8 +: 8] = {in_map[gi][6], 1'b0, in_map[gi][5:0]};
    end
endgenerate
ctl_port_map #(.NP(6), .IDW(6), .DIP_MODE(1), .BASE_MODE(1)) port_map
(
    .clk(clk), .idle(port_idle_flat), .in_map(in_map_flat), .dips({16'd0, board_live, dip_sw[port_dip[5][2:0]]}),
    .port_sel(port_sel_flat), .dip_bytes(dip_bytes_flat), .dip_bit(144'd0), .ctl(ctl), .ovr_mask(48'd0),
    .ovr_val(48'd0), .ports(in_ports)
);

// ---- board ----
wire signed [15:0] bd_l, bd_r;
segavicdual_dispatcher board
(
    .clk(clk), .reset(reset), .pause(pause_cpu),
    .variant(game_var), .core_byte(core_byte), .game_flags2(game_flags2), .ce_pix(ce_pix),
    .in_ports(in_ports), .live(board_live),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr & (ioctl_index == 8'd0)),
    .ds_wr(ioctl_wr & (ioctl_index == 8'd5)), .ds_addr(ioctl_addr[14:0]), .ds_data(ioctl_dout), .ds_on(ds_on),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(r), .video_g(g), .video_b(b), .video_hs(hs), .video_vs(vs), .video_hblank(hblank), .video_vblank(vblank),
    .audio_l(bd_l), .audio_r(bd_r),
    .hs_address(16'd0), .hs_data_in(8'd0), .hs_data_out(), .hs_write(1'b0)
);

// ---- audio: DC removed as MiSTer's sys/audio_out.sv does ----
reg [9:0] adiv = 0;
always @(posedge clk) adiv <= adiv + 10'd1;
reg signed [15:0] mix_l = 0, mix_r = 0;
always @(posedge clk) begin mix_l <= bd_l; mix_r <= bd_r; end
vd_dcblock dcl (.clk(clk), .tick(&adiv), .x(mix_l), .y(audio_l));
vd_dcblock dcr (.clk(clk), .tick(&adiv), .x(mix_r), .y(audio_r));

// ---- video ----
// end-of-line word selects the scaler mode: 0 horizontal, 1 vertical (MRA "ccw")
wire [23:0] slotw = game_flags[4] ? (24'd1 << 13) : 24'd0;
pocket_vout vout (.clk(clk), .clk_vid(clk_vid), .ce_pix(ce_pix), .hblank(hblank), .vblank(vblank), .vs(vs),
    .rgb({r, g, b}), .slotw(slotw), .o_rgb(video_rgb), .o_de(video_de), .o_hs(video_hs), .o_vs(video_vs));

endmodule

module vd_dcblock (input wire clk, tick, input wire signed [15:0] x, output reg signed [15:0] y = 0);
    reg signed [15:0] x1 = 0;
    reg signed [27:0] acc = 0;
    always @(posedge clk) if (tick) begin
        x1  <= x;
        acc <= acc - (acc >>> 10) + ((28'(x) - 28'(x1)) <<< 10);
    end
    wire signed [17:0] v = 18'(acc >>> 10);
    always @(posedge clk) y <= v > 18'sd32767 ? 16'sh7FFF : v < -18'sd32768 ? 16'sh8000 : v[15:0];
endmodule
