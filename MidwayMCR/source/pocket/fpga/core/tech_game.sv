// BAZFRAME Pocket: Bally Midway MCR game side (everything except APF commands, PLLs and the audio serialiser).
module tech_game
(
    input  wire        clk_74a,          // APF bridge domain
    input  wire        clk,              // 80 MHz
    input  wire        clk_vid,          // 10 MHz, same PLL
    // APF bridge (clk_74a)
    input  wire        bridge_wr,
    input  wire [31:0] bridge_addr,
    input  wire [31:0] bridge_wr_data,
    input  wire        host_reset_n,
    input  wire        allcomplete,
    input  wire        inmenu,
    input  wire [31:0] cont1_key, cont2_key, cont3_key, cont4_key,
    input  wire [31:0] cont1_joy, cont2_joy,
    // video (clk_vid)
    output wire [23:0] video_rgb,
    output wire        video_de, video_hs, video_vs,
    output wire signed [15:0] audio_l, audio_r,
    output wire        paused
);

// ---- host -> clk ----
reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [15:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0, k3a = 0, k3 = 0, k4a = 0, k4 = 0;
reg  [3:0] t1a = 0, t1 = 0, t2a = 0, t2 = 0;
reg [31:0] j1a = 0, j1 = 0, j2a = 0, j2 = 0;
always @(posedge clk) begin
    s_reset_n <= {s_reset_n[1:0], host_reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], inmenu};
    k1a <= cont1_key[15:0]; k1 <= k1a; k2a <= cont2_key[15:0]; k2 <= k2a;
    k3a <= cont3_key[15:0]; k3 <= k3a; k4a <= cont4_key[15:0]; k4 <= k4a;
    t1a <= cont1_key[31:28]; t1 <= t1a; t2a <= cont2_key[31:28]; t2 <= t2a;
    j1a <= cont1_joy; j1 <= j1a; j2a <= cont2_joy; j2 <= j2a;
end
wire pause_cpu = s_menu[2];
assign paused = pause_cpu;

// ---- loader: bridge words -> byte stream (two clocks a byte, far above the bridge rate) ----
wire        lf_empty;
wire [55:0] lf_q;
reg         lf_rd = 0;
wire        lf_wr = bridge_wr && bridge_addr[31:28] == 4'h0;
dcfifo #(.lpm_width(56), .lpm_numwords(16), .lpm_widthu(4), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(lf_wr), .data({bridge_addr[23:0], bridge_wr_data}),
    .rdclk(clk), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

// ROM file = 256-byte header, then the MiSTer index-0 image.
//   header 0..163 = MRA index 1;  168..175 = DIP bytes 0..7;  176 bit 0 = report the two fields as interlaced
//            (unused by pocket_vout);  176 bit 1 = spinner turns on L / R instead of Y / X (Discs of Tron)
reg         ioctl_wr = 0, gap = 0;
reg  [24:0] ioctl_addr = 0;
reg   [7:0] ioctl_dout = 0;
reg   [1:0] bn = 0;
reg   [7:0] game_flags = 8'h00, vmode = 8'h01;
reg   [7:0] cfg [16];
reg   [7:0] port_idle [8], port_dip [8], dip_sw [8];
reg   [5:0] in_map [64];
reg   [2:0] dip_bit [64];
wire [23:0] a = lf_q[55:32] + {22'd0, bn};
wire  [7:0] d = lf_q[31 - 8*bn -: 8];
wire [23:0] ia = a - 24'd256;
always @(posedge clk) begin
    ioctl_wr <= 0;
    lf_rd    <= 0;
    gap      <= 0;
    if (!gap && !lf_empty) begin
        if (a >= 24'd256) begin ioctl_wr <= 1; ioctl_addr <= {1'b0, ia}; ioctl_dout <= d; end
        else if (a == 24'd1)                    game_flags <= d;
        else if (a >= 24'd4   && a < 24'd12)    port_idle[3'(a - 24'd4)]  <= d;
        else if (a >= 24'd12  && a < 24'd20)    port_dip [3'(a - 24'd12)] <= d;
        else if (a >= 24'd20  && a < 24'd84)    in_map   [6'(a - 24'd20)] <= d[5:0];
        else if (a >= 24'd84  && a < 24'd148)   dip_bit  [6'(a - 24'd84)] <= d[2:0];
        else if (a >= 24'd148 && a < 24'd164)   cfg      [4'(a - 24'd148)] <= d;
        else if (a >= 24'd168 && a < 24'd176)   dip_sw   [3'(a - 24'd168)] <= d;
        else if (a == 24'd176)                  vmode <= d;
        bn  <= bn + 2'd1;
        gap <= 1'b1;
        if (bn == 2'd3) lf_rd <= 1;
    end
end

wire downloading = !s_done[2] || !lf_empty;
reg [15:0] boot_cnt = 0;
always @(posedge clk) if (downloading) boot_cnt <= 0; else if (!(&boot_cnt)) boot_cnt <= boot_cnt + 16'd1;
reg reset = 1;
always @(posedge clk) reset <= !s_reset_n[2] || downloading || !(&boot_cnt);

// ---- controls (MiSTer joystick bit order; the input map comes from the game's MRA) ----
function automatic [15:0] joy(input [15:0] k);
    joy = 16'd0;
    joy[0] = k[3]; joy[1] = k[2]; joy[2] = k[1]; joy[3] = k[0];      // R L D U
    joy[4] = k[4]; joy[5] = k[5]; joy[6] = k[6]; joy[7] = k[7];      // A B X Y = Button 1-4
    joy[8] = k[14];                                                  // Coin = Select
    joy[9]  = k[15] & ~(vmode[1] & k[9]);                            // Start
    joy[10] = vmode[1] ? k[9] & k[15] : k[9];                        // 2P Start = R (Discs of Tron: R + Start)
    joy[12] = k[8];                                                  // L = Button 5
endfunction
wire [15:0] joy0 = joy(k1), joy1 = joy(k2), joy2 = joy(k3), joy3 = joy(k4);
wire [3:0] dir1, dir2;
ctl_joy4way jw1 (.clk(clk), .en(game_flags[0]), .in(joy0[3:0]), .out(dir1));
ctl_joy4way jw2 (.clk(clk), .en(game_flags[0]), .in(joy1[3:0]), .out(dir2));

// docked controllers with analog sticks (type 3): signed {Y, X}; zero otherwise
function automatic [15:0] stick(input [3:0] t, input [15:0] v);
    stick = t == 4'd3 ? {v[15:8] ^ 8'h80, v[7:0] ^ 8'h80} : 16'd0;
endfunction
reg [15:0] ls0 = 0, ls1 = 0, rs0 = 0, rs1 = 0;
always @(posedge clk) begin
    ls0 <= stick(t1, j1[15:0]);  ls1 <= stick(t2, j2[15:0]);
    rs0 <= stick(t1, j1[31:16]); rs1 <= stick(t2, j2[31:16]);
end
wire [3:0] rsd0, rsd1;                                               // {U, D, L, R}
ctl_stick_dirs #(.MODE(1), .THRESH(7'd64)) u_rs0 (.stick(rs0), .dir(rsd0));
ctl_stick_dirs #(.MODE(1), .THRESH(7'd64)) u_rs1 (.stick(rs1), .dir(rsd1));
// Spinners that the game config steers from the right stick also turn on buttons: Y anticlockwise, X clockwise
// (Discs of Tron, which uses those to aim: L and R).  5 counts a frame, as upstream's digital dial.
wire spin_rs = (cfg[5][2:0] == 3'd1 && cfg[5][7]) || (cfg[6][2:0] == 3'd1 && cfg[6][7]) ||
               (cfg[7][2:0] == 3'd1 && cfg[7][7]);
function automatic [15:0] turn(input [15:0] k, input [15:0] s);
    reg l, r;
    l = vmode[1] ? k[8] : k[7];
    r = vmode[1] ? k[9] : k[6];
    turn = (spin_rs && (l ^ r)) ? {s[15:8], r ? 8'h50 : 8'hB0} : s;
endfunction
reg [15:0] rd0 = 0, rd1 = 0;
always @(posedge clk) begin
    rd0 <= turn(k1, rs0);  rd1 <= turn(k2, rs1);
end
// Pocket has no right stick: the face buttons double as one (only sets that map ids 24-31 see it)
wire [3:0] rb0 = rsd0 | {joy0[6], joy0[5], joy0[7], joy0[4]};        // X up, B down, Y left, A right
wire [3:0] rb1 = rsd1 | {joy1[6], joy1[5], joy1[7], joy1[4]};

wire [35:0] ids;
ctl_ids u_ids (.joy0(joy0), .joy1(joy1), .kb(13'd0), .dir1(dir1), .dir2(dir2),
    .coin1(joy0[8]), .coin2(joy1[8]), .coin3(joy2[8]), .ctl(ids));
// same numbering as upstream Arcade-BallyMidwayMCR.sv (operator / Draw Poker door ids unused here)
wire [63:0] ctl =
{
    4'd0, 7'd0, joy0[15:14], joy3[5:4], joy2[5], 1'b0, 1'b0, joy3[9], joy3[8], joy2[9], joy2[4],
    joy2[0], joy2[1], joy2[2], joy2[3], 2'd0, ids[35:32],
    rb1[0], rb1[1], rb1[2], rb1[3], rb0[0], rb0[1], rb0[2], rb0[3],
    ids[23], 1'b0, ids[21], ids[20:0]
};

wire [63:0] pm_idle, pm_sel, pm_dips, pm_ports;
wire [511:0] pm_map;
wire [191:0] pm_dbit;
genvar p, b;
generate
    for (p = 0; p < 8; p = p + 1) begin : g_pm
        assign pm_idle[p*8 +: 8] = port_idle[p];
        assign pm_sel [p*8 +: 8] = port_dip[p];
        assign pm_dips[p*8 +: 8] = dip_sw[p];
        for (b = 0; b < 8; b = b + 1) begin : g_b
            assign pm_map [(p*8 + b)*8 +: 8] = {2'b00, in_map[p*8 + b]};
            assign pm_dbit[(p*8 + b)*3 +: 3] = dip_bit[p*8 + b];
        end
    end
endgenerate
ctl_port_map #(.NP(8), .IDW(6), .BASE_MODE(2)) u_ports (
    .clk(clk), .idle(pm_idle), .in_map(pm_map), .dips(32'd0), .port_sel(pm_sel), .dip_bytes(pm_dips),
    .dip_bit(pm_dbit), .ctl(ctl), .ovr_mask(64'd0), .ovr_val(64'd0), .ports(pm_ports));

// ---- board ----
wire game_vert = game_flags[4];
wire ce_pix, hs, vs, hblank, vblank, field;
wire [7:0] r, g, bl;
wire signed [15:0] raw_l, raw_r;
wire [8:0] spinner [4];
wire [7:0] paddle [4];
wire [15:0] lstick [4], rstick [4];
wire [3:0] dpad [4];
assign spinner = '{9'd0, 9'd0, 9'd0, 9'd0};
assign paddle  = '{8'd0, 8'd0, 8'd0, 8'd0};
assign lstick  = '{ls0, ls1, 16'd0, 16'd0};
assign rstick  = '{rd0, rd1, 16'd0, 16'd0};
assign dpad    = '{dir1, dir2, joy2[3:0], joy3[3:0]};
wire [7:0] an_desc [3], an_sens [3], an_keyd [3];
assign an_desc = '{cfg[5], cfg[6], cfg[7]};
assign an_sens = '{cfg[10], cfg[11], cfg[12]};
assign an_keyd = '{cfg[13], cfg[14], cfg[15]};

ballymidwaymcr_dispatcher board (
    .clk(clk), .reset(reset), .pause(pause_cpu),
    .cfg_cpu(cfg[0]), .cfg_spr(cfg[1]), .cfg_snd(cfg[2]), .cfg_io(cfg[3]), .cfg_xoffs(cfg[4]),
    .ip0(pm_ports[0+:8]), .ip1(pm_ports[8+:8]), .ip2(pm_ports[16+:8]), .ip3(pm_ports[24+:8]), .ip4(pm_ports[32+:8]),
    .ssio_dip(pm_ports[40+:8]), .p24(pm_ports[48+:8]), .p2c(pm_ports[56+:8]),
    .an_desc(an_desc), .an_min(cfg[8]), .an_max(cfg[9]), .an_sens(an_sens), .an_keyd(an_keyd),
    .osd_sens(3'd0), .osd_rev(1'b0), .osd_wheel(1'b0),
    .spinner(spinner), .paddle(paddle), .lstick(lstick), .rstick(rstick), .mouse(25'd0), .dpad(dpad),
    .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout), .ioctl_wr0(ioctl_wr),
    .nv_addr(11'd0), .nv_din(8'd0), .nv_we(1'b0), .nv_dout(),
    .crt_flip(1'b0), .mirror_x(game_vert ? game_flags[2] : game_flags[1]),
    .mirror_y(game_vert ? game_flags[1] : game_flags[2]), .h_adj(4'd0), .v_adj(4'd0),
    .ce_pix(ce_pix), .video_r(r), .video_g(g), .video_b(bl), .video_hs(hs), .video_vs(vs),
    .video_hblank(hblank), .video_vblank(vblank), .video_field(field),
    .audio_l(raw_l), .audio_r(raw_r), .op0(), .wd_reset(),
    .tape_game(), .tape_run(), .tape_l(16'd0), .tape_r(16'd0)      // cassette / 8-track audio not ported yet
);

// ---- audio: remove DC, as MiSTer's sys/audio_out.sv does before the DAC ----
reg [9:0] adiv = 0;
always @(posedge clk) adiv <= adiv + 10'd1;
reg signed [15:0] mix_l = 0, mix_r = 0;
always @(posedge clk) begin mix_l <= raw_l; mix_r <= raw_r; end
mcr_dcblock dcl (.clk(clk), .tick(&adiv), .x(mix_l), .y(audio_l));
mcr_dcblock dcr (.clk(clk), .tick(&adiv), .x(mix_r), .y(audio_r));

// ---- video ----
// end-of-line word selects the scaler mode: 0 horizontal, 1 vertical (rotation 270), 2 vertical (rotation 90)
wire [23:0] slotw = !game_vert ? 24'd0 : game_flags[7] ? (24'd2 << 13) : (24'd1 << 13);
pocket_vout vout (.clk(clk), .clk_vid(clk_vid), .ce_pix(ce_pix), .hblank(hblank), .vblank(vblank), .vs(vs),
    .field(field), .ilace(vmode[0]), .rgb({r, g, bl}), .slotw(slotw),
    .o_rgb(video_rgb), .o_de(video_de), .o_hs(video_hs), .o_vs(video_vs));

endmodule

module mcr_dcblock (input wire clk, tick, input wire signed [15:0] x, output reg signed [15:0] y = 0);
    reg signed [15:0] x1 = 0;
    reg signed [27:0] acc = 0;
    always @(posedge clk) if (tick) begin
        x1  <= x;
        acc <= acc - (acc >>> 10) + ((28'(x) - 28'(x1)) <<< 10);
    end
    wire signed [17:0] v = 18'(acc >>> 10);
    always @(posedge clk) y <= v > 18'sd32767 ? 16'sh7FFF : v < -18'sd32768 ? 16'sh8000 : v[15:0];
endmodule
