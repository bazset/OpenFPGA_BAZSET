// Pocket wrapper around leland_board: ROM stream, controls, 60 Hz video, audio DC block.
module leland_core #(parameter bit USE_ALTDDIO = 1'b1, parameter int BUILD = 1) (
    input             clk_sys, clk_sdram, pll_locked,
    input             host_reset_n, host_done,
    input             lf_empty,
    input      [56:0] lf_q,                 // {addr[24:0], word[31:0]}, first byte in [31:24]
    output reg        lf_rd,
    input      [31:0] k1, k2, k3, k4,
    input      [31:0] joy1, joy2, joy3,
    output     [12:0] dram_a,
    output      [1:0] dram_ba,
    inout      [15:0] dram_dq,
    output      [1:0] dram_dqm,
    output            dram_clk, dram_cke, dram_ras_n, dram_cas_n, dram_we_n,
    output     [16:0] sram_a,
    inout      [15:0] sram_dq,
    output            sram_oe_n, sram_we_n, sram_ub_n, sram_lb_n,
    inout      [15:0] cr_dq,
    output            cr_adv_n, cr_ce_n, cr_oe_n, cr_we_n,
    output            o_ce, o_de, o_hs, o_vs,
    output     [23:0] o_rgb,
    output reg signed [15:0] audio
);
    // ---- loader: one byte every 4 clocks, held while the board asks ----
    reg         io_wr = 0;
    reg  [26:0] io_addr = 0;
    reg   [7:0] io_data = 0;
    wire        io_wait;
    reg   [3:0] lst = 0;           // {byte, step}
    reg         busy = 0;
    reg  [56:0] word;
    always @(posedge clk_sys) begin
        lf_rd <= 1'b0; io_wr <= 1'b0;
        if (!busy) begin
            if (!lf_empty && !lf_rd && !io_wait) begin word <= lf_q; lf_rd <= 1'b1; busy <= 1'b1; lst <= 4'd0; end
        end else begin
            case (lst[1:0])
                2'd0: if (!io_wait) begin
                          io_addr <= {2'd0, word[56:34], lst[3:2]};
                          case (lst[3:2])
                              2'd0: io_data <= word[31:24];
                              2'd1: io_data <= word[23:16];
                              2'd2: io_data <= word[15:8];
                              default: io_data <= word[7:0];
                          endcase
                          lst <= lst + 4'd1;
                      end
                2'd1: begin io_wr <= 1'b1; lst <= lst + 4'd1; end
                2'd2: lst <= lst + 4'd1;
                default: begin if (lst[3:2] == 2'd3) busy <= 1'b0; lst <= lst + 4'd1; end
            endcase
        end
    end
    wire downloading = !host_done || !lf_empty || busy;
    wire reset = !host_reset_n || downloading || !pll_locked;

    // ---- controls ----
    wire       HBlank, HSync, VBlank, VSync, ce_pix;
    wire [23:0] rgb;
    wire [7:0] game_id;
    wire       pig = (game_id == 8'd2);
    // Controller bits in each game's MRA button order (A, B, [Menu Enter not mapped], Coin, Start).
    function automatic [8:0] mister(input [31:0] k, input [7:0] g);
        case (g)
            8'd2:    mister = {1'b0, k[15], k[14], k[5], k[4], k[0], k[1], k[2], k[3]};   // Pig Out
            8'd3:    mister = {1'b0, 1'b0, k[15], k[14], k[4], k[0], k[1], k[2], k[3]};   // Ataxx
            8'd5:    mister = {k[15], k[14], 1'b0, k[5], k[4], k[0], k[1], k[2], k[3]};   // Brute Force
            default: mister = {1'b0, k[14], 1'b0, k[5], k[4], k[0], k[1], k[2], k[3]};    // Off-Road, Indy Heat
        endcase
    endfunction
    wire [7:0] j1, j2, j3, j4;
    wire       mn1, mn2, mn3, mn4;
    wire [7:0] mp1, mp2, mp3, mp4;
    button_map bm1 (.game_id(game_id), .joy(mister(k1, game_id)), .board(j1), .menu(mn1), .menu_p3(mp1));
    button_map bm2 (.game_id(game_id), .joy(mister(k2, game_id)), .board(j2), .menu(mn2), .menu_p3(mp2));
    button_map bm3 (.game_id(game_id), .joy(mister(k3, game_id)), .board(j3), .menu(mn3), .menu_p3(mp3));
    button_map bm4 (.game_id(game_id), .joy(mister(k4, game_id)), .board(j4), .menu(mn4), .menu_p3(mp4));

    reg vb_d = 0;
    always @(posedge clk_sys) vb_d <= VBlank;
    wire ce_frame = VBlank & ~vb_d;
    // Docked analog stick only (controller type 3); unsigned 0..255 -> signed.
    function automatic [7:0] stick(input [31:0] k, input [31:0] j);
        stick = (k[31:28] == 4'd3) ? {~j[7], j[6:0]} : 8'd0;
    endfunction
    wire [7:0] wheel1, wheel2, wheel3;
    steering_input s1 (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .dpad_pos_mode(1'b0),
        .analog_x(stick(k1, joy1)), .dpad_left(k1[2]), .dpad_right(k1[3]), .spinner(9'd0), .wheel_pos(wheel1));
    steering_input s2 (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .dpad_pos_mode(1'b0),
        .analog_x(stick(k2, joy2)), .dpad_left(k2[2]), .dpad_right(k2[3]), .spinner(9'd0), .wheel_pos(wheel2));
    steering_input s3 (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .dpad_pos_mode(1'b0),
        .analog_x(stick(k3, joy3)), .dpad_left(k3[2]), .dpad_right(k3[3]), .spinner(9'd0), .wheel_pos(wheel3));

    // Ataxx trackballs: D-pad, or the analog stick when docked (k0 up, k1 down, k2 left, k3 right)
    wire [7:0] tb1_x, tb1_y, tb2_x, tb2_y;
    trackball_input t1x (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .analog(stick(k1, joy1[7:0])),
        .dpad_neg(k1[2]), .dpad_pos(k1[3]), .spinner(9'd0), .mouse(9'd0), .mouse_invert(1'b0), .pos(tb1_x));
    trackball_input t1y (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .analog(stick(k1, joy1[15:8])),
        .dpad_neg(k1[0]), .dpad_pos(k1[1]), .spinner(9'd0), .mouse(9'd0), .mouse_invert(1'b0), .pos(tb1_y));
    trackball_input t2x (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .analog(stick(k2, joy2[7:0])),
        .dpad_neg(k2[2]), .dpad_pos(k2[3]), .spinner(9'd0), .mouse(9'd0), .mouse_invert(1'b0), .pos(tb2_x));
    trackball_input t2y (.clk_sys(clk_sys), .reset(reset), .ce_frame(ce_frame), .analog(stick(k2, joy2[15:8])),
        .dpad_neg(k2[0]), .dpad_pos(k2[1]), .spinner(9'd0), .mouse(9'd0), .mouse_invert(1'b0), .pos(tb2_y));

    wire signed [15:0] snd;
    wire [7:0] nv_rd_data;
    wire       nv_dirty, ax_video;

    leland_board #(.BUILD(BUILD), .USE_ALTDDIO(USE_ALTDDIO)) board (
        .clk_sys(clk_sys), .clk_sdram(clk_sdram), .reset(reset), .sdram_init(!pll_locked),
        .ioctl_download(downloading), .ioctl_index(16'd0), .ioctl_wr(io_wr),
        .ioctl_addr(io_addr), .ioctl_data(io_data), .ioctl_wait(io_wait),
        // BAZFRAME rule 3: no save file
        .nvl_download(1'b0), .nvl_index(16'd0), .nvl_wr(1'b0), .nvl_addr(27'd0), .nvl_data(8'd0),
        .nv_rd_addr(8'd0), .nv_rd_data(nv_rd_data), .nv_dirty(nv_dirty), .nv_dirty_clr(1'b0),
        .SDRAM_DQ(dram_dq), .SDRAM_A(dram_a), .SDRAM_BA(dram_ba), .SDRAM_CLK(dram_clk), .SDRAM_CKE(dram_cke),
        .SDRAM_nCS(), .SDRAM_nRAS(dram_ras_n), .SDRAM_nCAS(dram_cas_n), .SDRAM_nWE(dram_we_n),
        .SDRAM_DQML(dram_dqm[0]), .SDRAM_DQMH(dram_dqm[1]),
        .xq_addr_a(), .xq_addr_b(), .xq_din_a(), .xq_we_a(), .xq_dout_a(8'd0), .xq_dout_b(8'd0),
        .ce_pix(ce_pix), .HBlank(HBlank), .HSync(HSync), .VBlank(VBlank), .VSync(VSync), .rgb(rgb),
        .p1_btn({j1[5], 1'b0, j1[4], 1'b0}), .p2_btn({j2[5], 1'b0, j2[4], 1'b0}), .p3_btn({j3[5], 1'b0, j3[4], 1'b0}),
        .p1_wheel(wheel1), .p2_wheel(wheel2), .p3_wheel(wheel3),
        .p1_pedal({8{j1[6]}}), .p2_pedal({8{j2[6]}}), .p3_pedal({8{j3[6]}}),
        .p1_tb_x(tb1_x), .p1_tb_y(tb1_y), .p2_tb_x(tb2_x), .p2_tb_y(tb2_y),
        .p1_joy(j1), .p2_joy(j2), .p3_joy(j3), .p4_joy(j4),
        .service(1'b0), .game_id(game_id), .ax_video(ax_video), .audio_out(snd)
    );

    pocket_retimer #(.DEEP(BUILD == 2)) rt (
        .clk(clk_sys), .ce_in(ce_pix), .hblank(HBlank), .vblank(VBlank), .rgb_in(rgb),
        .o_ce(o_ce), .o_de(o_de), .o_hs(o_hs), .o_vs(o_vs), .o_rgb(o_rgb),
        .sram_a(sram_a), .sram_dq(sram_dq), .sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n),
        .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n)
    , .cr_dq(cr_dq), .cr_adv_n(cr_adv_n), .cr_ce_n(cr_ce_n), .cr_oe_n(cr_oe_n), .cr_we_n(cr_we_n));

    // ---- DC blocker at 48 kHz (BAZFRAME rule 20) ----
    reg [9:0] adiv = 0;
    reg signed [15:0] x1 = 0;
    reg signed [27:0] acc = 0;     // output with 10 fraction bits
    wire signed [27:0] dx = $signed({snd[15], snd}) - $signed({x1[15], x1});
    wire signed [27:0] acc_n = acc + (dx <<< 10) - (acc >>> 10);
    wire signed [17:0] y = acc_n[27:10];
    always @(posedge clk_sys) begin
        adiv <= (adiv == 10'd999) ? 10'd0 : adiv + 10'd1;
        if (adiv == 10'd0) begin
            x1 <= snd; acc <= acc_n;
            audio <= (y > 18'sd32767) ? 16'sh7FFF : (y < -18'sd32768) ? 16'sh8000 : y[15:0];
        end
    end
endmodule
