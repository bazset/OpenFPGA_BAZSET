// BAZFRAME Pocket: Williams machine (loader, main ROM in SDRAM, controls, upstream board dispatcher)
module williams_core (
    input  wire        clk_sys, pll_locked, host_reset_n, host_done, in_menu,
    input  wire        lf_empty,
    input  wire [56:0] lf_q,            // {addr[24:0], data[31:0]}, first file byte in data[31:24]
    output reg         lf_rd,
    input  wire [31:0] k1, k2,
    output wire [12:0] dram_a, output wire [1:0] dram_ba, inout wire [15:0] dram_dq,
    output wire  [1:0] dram_dqm, output wire dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output wire        sdram_ready,
    output wire        ce_pix, video_hs, video_vs, video_hblank, video_vblank,
    output wire  [7:0] video_r, video_g, video_b,
    output wire signed [15:0] audio_l, audio_r,
    output wire        pause_cpu,
    output wire  [2:0] video_slot
);
wire CLK_SYS = clk_sys;

// ---------------- loader ----------------
reg         ld_we = 0, loading_word = 0;
reg  [24:0] ld_a = 0, wa = 0;
reg   [7:0] ld_d = 0;
reg  [31:0] wd = 0;
reg   [1:0] bn = 0;
reg  [63:0] sd_line = 0;
reg         sd_wpend = 0;
reg  [15:0] sd_waddr = 0;
wire        sd_busy;
always @(posedge clk_sys) begin
    lf_rd <= 1'b0;
    ld_we <= 1'b0;
    if (!loading_word) begin
        if (!lf_empty && !lf_rd && !sd_wpend && sdram_ready) begin
            {wa, wd} <= lf_q; lf_rd <= 1'b1; loading_word <= 1'b1; bn <= 0;
        end
    end else begin
        ld_we <= 1'b1;
        ld_a  <= {wa[24:2], bn};
        ld_d  <= wd[31:24];
        wd    <= {wd[23:0], 8'h00};
        if (wa < 25'h50000) sd_line[{wa[2], bn, 3'd0} +: 8] <= wd[31:24];
        bn <= bn + 2'd1;
        if (bn == 2'd3) begin
            loading_word <= 1'b0;
            if (wa < 25'h50000 && wa[2]) begin sd_wpend <= 1'b1; sd_waddr <= wa[18:3]; end
        end
    end
    if (sd_wpend && sd_wr) sd_wpend <= 1'b0;
end
wire sd_wr = sd_wpend && !sd_busy;

// config block at 50800, DIP bytes at 508C0, CMOS at 50C00
wire        cfg_we  = ld_we && ld_a[24:8] == 17'h00508 && ld_a[7:0] < 8'd189;
wire        dip_we  = ld_we && ld_a[24:3] == 22'h00A118;
wire        cmos_we = ld_we && ld_a[24:10] == 15'h0143;
wire [24:0] cfg_a   = {17'd0, ld_a[7:0]};

__CONFIG__

reg [7:0] dip_sw[8] = '{8'hFF,8'hFF,8'hFF,8'hFF,8'h00,8'h00,8'h00,8'h00};
always @(posedge clk_sys) if (dip_we) dip_sw[ld_a[2:0]] <= ld_d;

wire game_vert = game_flags[4];
wire tb_game   = (game_var == 8'd15);
wire joust2    = (game_var == 8'd20);
wire gen2      = (game_var >= 8'd12 && game_var <= 8'd14) || joust2;
// scaler slots, see video.json
assign video_slot = joust2 ? 3'd5 : gen2 ? 3'd1 : game_var == 8'd8 ? 3'd3 : game_var == 8'd9 ? 3'd4 :
                    game_vert ? 3'd2 : 3'd0;

reg [15:0] rst_cnt = 0;
reg        reset = 1;
always @(posedge clk_sys) begin
    if (!pll_locked || !host_reset_n || !host_done || !lf_empty || loading_word || sd_wpend) begin
        rst_cnt <= 0; reset <= 1'b1;
    end else if (!(&rst_cnt)) rst_cnt <= rst_cnt + 1'd1;
    else reset <= 1'b0;
end

// ---------------- Pocket pad -> MiSTer joystick bits (0 R,1 L,2 D,3 U,4..7 buttons,8 coin,9/10 start,11 pause) -------
wire twin = game_var == 8'd2 || game_var == 8'd5 || game_var == 8'd12;   // fire stick on the face buttons
wire revb = game_var <= 8'd1 || game_var == 8'd12;                       // Defender, Stargate, Inferno: R = button 5
function automatic [31:0] pad(input [31:0] k);
    pad = 32'd0;
    pad[3:0]  = {k[0], k[1], k[2], k[3]};
    pad[7:4]  = twin ? {k[4], k[7], k[5], k[6]} : {k[7], k[6], k[5], k[4]};   // twin: up=X down=B left=Y right=A
    pad[8]    = k[14];
    pad[9]    = k[15];
    pad[10]   = !revb && k[9];
    pad[11]   = !revb && k[8];
    pad[12]   = revb && k[9];
    pad[13]   = game_var == 8'd1 && k[8];
endfunction
wire [31:0] joystick_0 = pad(k1), joystick_1 = pad(k2);
wire [15:0] joy_a0 = 16'd0, joy_a1 = 16'd0, joy_r0 = 16'd0, joy_r1 = 16'd0;
wire [127:0] status = 128'd0;
wire [10:0] ps2_key = 11'd0;
wire [24:0] ps2_mouse = 25'd0;

reg pause_tgl = 0, p_d = 0;
wire m_pause_in;
always @(posedge clk_sys) begin
    p_d <= m_pause_in;
    if (reset) pause_tgl <= 0; else if (m_pause_in && !p_d) pause_tgl <= ~pause_tgl;
end
assign pause_cpu = pause_tgl | in_menu;

wire vblank = video_vblank;
__CONTROLS__
assign m_pause_in = m_pause;

// ---------------- main ROM line buffer in SDRAM ----------------
wire [18:0] main_pa;
reg  [63:0] line = 0;
reg  [15:0] tag = 0, tag_req = 0;
reg         valid = 0, pending = 0;
wire        want = !reset && !pending && (!valid || tag != main_pa[18:3]);
wire        sd_rd = want && !sd_busy && !sd_wr;
wire [63:0] sd_dout;
wire        sd_ready;
reg   [7:0] main_q = 0;
reg         q_ok = 0;
reg  [18:0] q_pa = 0;
always @(posedge clk_sys) begin
    if (sd_rd) begin pending <= 1'b1; tag_req <= main_pa[18:3]; valid <= 1'b0; end
    if (pending && sd_ready) begin line <= sd_dout; tag <= tag_req; valid <= 1'b1; pending <= 1'b0; end
    if (reset && !pending) valid <= 1'b0;
    main_q <= line[{main_pa[2:0], 3'd0} +: 8];
    q_ok   <= valid && tag == main_pa[18:3];
    q_pa   <= main_pa;
end
wire rom_miss = !(q_ok && q_pa == main_pa);

ddram_sdram #(.BASE_W(29'd0)) sdram (
    .clk(clk_sys), .init(!pll_locked), .busy(sd_busy), .rd(sd_rd), .we(sd_wr),
    .addr(sd_wr ? {13'd0, sd_waddr} : {13'd0, main_pa[18:3]}), .din(sd_line), .be(8'hFF),
    .dout(sd_dout), .dout_ready(sd_ready), .ready(sdram_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n));

williams_dispatcher board (
    .clk(clk_sys), .reset(reset), .pause(pause_cpu), .variant(game_var),
    .no_wd(game_flags[5]), .swap07(game_flags[6]), .snd312(game_flags[1]), .ce_pix(ce_pix),
    .in0(in_port[0]), .in1(in_port[1]), .in2(in_port[2]), .in3(in_port[3]), .in4(in_port[4]),
    .gun_x(gun_x), .gun_y(gun_y), .an({track_x1, track_y1, track_x0, track_y0}), .s49(s49),
    .ioctl_addr(ld_a), .ioctl_dout(ld_d), .ioctl_wr0(ld_we), .rom_map(rom_map),
    .main_pa(main_pa), .main_q(main_q), .rom_miss(rom_miss),
    .nv_addr(ld_a[9:0]), .nv_din(ld_d), .nv_we(cmos_we), .nv_dout(),
    .crt_flip(1'b0), .h_adj(4'd0), .v_adj(4'd0),
    .video_r(video_r), .video_g(video_g), .video_b(video_b), .video_hs(video_hs), .video_vs(video_vs),
    .video_hblank(video_hblank), .video_vblank(video_vblank),
    .audio(audio_l), .audio_r(audio_r), .cpu_wa(cpu_wa), .cpu_wd(cpu_wd), .cpu_we(cpu_we));
endmodule
