// ---- BAZFRAME Pocket: Seibu SPI Multicore (test build: Raiden Fighters) ----
assign bridge_endian_little = 0;
assign user1 = 1'bZ;

// 114.545455 MHz SDRAM, 57.272727 system, 28.636364 CPU source, 7.159091 pixel
wire clk_ram, clk_sys, clk_cpu_src, clk_vid, clk_vid90, clk_aud, sys_locked, aud_locked;
wire pll_locked = sys_locked && aud_locked;
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(5),
    .output_clock_frequency0("114.545455 MHz"), .phase_shift0("0 ps"),     .duty_cycle0(50),
    .output_clock_frequency1("57.272727 MHz"),  .phase_shift1("0 ps"),     .duty_cycle1(50),
    .output_clock_frequency2("28.636364 MHz"),  .phase_shift2("0 ps"),     .duty_cycle2(50),
    .output_clock_frequency3("7.159091 MHz"),   .phase_shift3("0 ps"),     .duty_cycle3(50),
    .output_clock_frequency4("7.159091 MHz"),   .phase_shift4("34921 ps"), .duty_cycle4(50),
    .pll_type("General"), .pll_subtype("General")
) sys_pll (.rst(1'b0), .refclk(clk_74a), .outclk({clk_vid90, clk_vid, clk_cpu_src, clk_sys, clk_ram}), .locked(sys_locked), .fboutclk(), .fbclk(1'b0));
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(1), .output_clock_frequency0("12.288000 MHz"), .phase_shift0("0 ps"), .duty_cycle0(50),
    .pll_type("General"), .pll_subtype("General")
) aud_pll (.rst(1'b0), .refclk(clk_74a), .outclk(clk_aud), .locked(aud_locked), .fboutclk(), .fbclk(1'b0));

assign video_rgb_clock    = clk_vid;
assign video_rgb_clock_90 = clk_vid90;
assign audio_mclk         = clk_aud;

// ---- APF commands (no menu registers: BAZFRAME standard) ----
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

reg [2:0] s_reset_n = 0, s_done = 0;
reg [31:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0;
always @(posedge clk_sys) begin
    s_reset_n <= {s_reset_n[1:0], reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
end

// which game: mod byte (bits 3:1 = game), written by the instance JSON before Reset Exit
reg [7:0] game_mb = 8'h11;
always @(posedge clk_74a) if (bridge_wr && bridge_addr == 32'h50000000)
    game_mb <= (bridge_wr_data[7:0] != 8'd0) ? bridge_wr_data[7:0] : bridge_wr_data[31:24];
reg [2:0] g1 = 0, game = 0;
always @(posedge clk_sys) begin g1 <= game_mb[3:1]; game <= g1; end
wire [3:0] set_id = {1'b0, game} + 4'd1;          // 1 rdft, 2 rdft2, 3 rfjet, 4 viprp1, 5 senkyu

// bridge writes to 0x0xxxxxxx -> loader FIFO
wire        lf_empty, lf_rd;
wire [57:0] lf_q;
dcfifo #(.lpm_width(58), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(bridge_wr && bridge_addr[31:28] == 4'h0), .data({bridge_addr[25:0], bridge_wr_data}),
    .rdclk(clk_sys), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

wire ce_pix, hs, vs, hbl, vbl;
wire [23:0] rgb;
wire signed [15:0] audio_l, audio_r;
spi_pocket core (
    .clk_ram(clk_ram), .clk_sys(clk_sys), .clk_cpu_src(clk_cpu_src), .pll_locked(pll_locked),
    .host_reset_n(s_reset_n[2]), .host_done(s_done[2]), .set_id(set_id),
    .lf_empty(lf_empty), .lf_q(lf_q), .lf_rd(lf_rd), .k1(k1[15:0]), .k2(k2[15:0]),
    .dram_dq(dram_dq), .dram_a(dram_a), .dram_ba(dram_ba), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n), .dram_clk(dram_clk),
    .sram_a(sram_a), .sram_dq(sram_dq), .sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n),
    .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n),
    .ce_pix(ce_pix), .video_hs(hs), .video_vs(vs), .video_hblank(hbl), .video_vblank(vbl), .video_rgb(rgb),
    .audio_l(audio_l), .audio_r(audio_r)
);

// ---- video ----
reg [23:0] p_rgb = 0;
reg p_de = 0, p_hs = 0, p_vs = 0, hs_q = 0, vs_q = 0;
reg [3:0] hs_dly = 0;
always @(posedge clk_sys) if (ce_pix) begin
    hs_q <= hs; vs_q <= vs;
    p_de  <= !hbl && !vbl;
    p_rgb <= (!hbl && !vbl) ? rgb : 24'd0;
    p_vs  <= vs && !vs_q;
    hs_dly <= {hs_dly[2:0], hs && !hs_q};
    p_hs  <= hs_dly[3];
end
reg [23:0] o_rgb; reg o_de, o_hs, o_vs;
// end-of-line word after DE falls selects the scaler slot: 0 vertical, 1 horizontal (senkyu)
wire [23:0] slotw = {8'd0, 2'd0, set_id == 4'd5, 13'd0};
always @(posedge clk_vid) begin o_rgb <= (o_de && !p_de) ? slotw : p_rgb; o_de <= p_de; o_hs <= p_hs; o_vs <= p_vs; end
assign video_rgb = o_rgb;
assign video_de  = o_de;
assign video_hs  = o_hs;
assign video_vs  = o_vs;
assign video_skip = 1'b0;

// ---- audio: 48 kHz I2S, stereo ----
reg [31:0] pcm = 0;
reg [10:0] adiv = 0;
always @(posedge clk_sys) begin
    adiv <= (adiv == 11'd1192) ? 11'd0 : adiv + 11'd1;     // 57.27 MHz / 1193 = 48 kHz
    if (adiv == 0) pcm <= {audio_l, audio_r};
end
reg [31:0] a1 = 0, a2 = 0;
reg [7:0] acnt = 0;
reg [31:0] sh = 0;
always @(posedge clk_aud) begin
    a1 <= pcm; a2 <= a1;
    acnt <= acnt + 8'd1;
    if (acnt[1:0] == 2'd3) begin
        if (acnt[6:2] == 5'd0) sh <= {acnt[7] ? a2[15:0] : a2[31:16], 16'd0};
        else sh <= {sh[30:0], 1'b0};
    end
end
assign audio_lrck = acnt[7];
assign audio_dac  = sh[31];
endmodule
`default_nettype wire
