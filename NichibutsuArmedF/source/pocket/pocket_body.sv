// ---- BAZFRAME Pocket: Armed F multicore ----
assign bridge_endian_little = 0;
assign user1 = 1'bZ;

// 72 MHz system, 6 MHz video (72/12, so the core's pixel enable and the Pocket video clock cannot drift),
// and the SDRAM clock: 72 MHz, +9.5 ns (reads are captured one clock later; see af_sdram and the SDC)
wire clk_sys, clk_vid, clk_vid90, clk_ram, clk_aud, sys_locked, aud_locked;
wire pll_locked = sys_locked && aud_locked;
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(4),
    .output_clock_frequency0("72.000000 MHz"), .phase_shift0("0 ps"),     .duty_cycle0(50),
    .output_clock_frequency1("6.000000 MHz"),  .phase_shift1("0 ps"),     .duty_cycle1(50),
    .output_clock_frequency2("6.000000 MHz"),  .phase_shift2("41667 ps"), .duty_cycle2(50),
    .output_clock_frequency3("72.000000 MHz"), .phase_shift3("9500 ps"),  .duty_cycle3(50),
    .pll_type("General"), .pll_subtype("General")
) sys_pll (.rst(1'b0), .refclk(clk_74a), .outclk({clk_ram, clk_vid90, clk_vid, clk_sys}), .locked(sys_locked), .fboutclk(), .fbclk(1'b0));
altera_pll #(
    .fractional_vco_multiplier("true"), .reference_clock_frequency("74.25 MHz"), .operation_mode("normal"),
    .number_of_clocks(1), .output_clock_frequency0("12.288000 MHz"), .phase_shift0("0 ps"), .duty_cycle0(50),
    .pll_type("General"), .pll_subtype("General")
) aud_pll (.rst(1'b0), .refclk(clk_74a), .outclk(clk_aud), .locked(aud_locked), .fboutclk(), .fbclk(1'b0));

assign video_rgb_clock    = clk_vid;
assign video_rgb_clock_90 = clk_vid90;
assign audio_mclk         = clk_aud;

// ---- APF commands (no menu registers: BAZFRAME standard 1) ----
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

reg [2:0] s_reset_n = 0, s_done = 0, s_menu = 0;
reg [31:0] k1a = 0, k1 = 0, k2a = 0, k2 = 0;
always @(posedge clk_sys) begin
    s_reset_n <= {s_reset_n[1:0], reset_n};
    s_done    <= {s_done[1:0], allcomplete};
    s_menu    <= {s_menu[1:0], osnotify_inmenu};
    k1a <= cont1_key; k1 <= k1a; k2a <= cont2_key; k2 <= k2a;
end

// bridge writes to 0x0xxxxxxx -> loader FIFO
wire        lf_empty, lf_rd;
wire [56:0] lf_q;
dcfifo #(.lpm_width(57), .lpm_numwords(512), .lpm_widthu(9), .lpm_showahead("ON"), .lpm_type("dcfifo"),
         .overflow_checking("ON"), .underflow_checking("ON"), .rdsync_delaypipe(4), .wrsync_delaypipe(4),
         .use_eab("ON"), .intended_device_family("Cyclone V")) loadfifo (
    .wrclk(clk_74a), .wrreq(bridge_wr && bridge_addr[31:28] == 4'h0), .data({bridge_addr[24:0], bridge_wr_data}),
    .rdclk(clk_sys), .rdreq(lf_rd), .q(lf_q), .rdempty(lf_empty), .aclr(1'b0));

wire ce_pix, hs, vs, hbl, vbl, pause_cpu;
wire [2:0] slot;
wire        sd_busy, sd_ready, sd_rd, sd_we, sd_dout_ready;
wire [28:0] sd_addr;
wire [63:0] sd_din, sd_dout;
wire  [7:0] sd_be;
wire [23:0] rgb;
wire signed [15:0] audio;
af_core core (
    .clk_sys(clk_sys), .pll_locked(pll_locked), .host_reset_n(s_reset_n[2]), .host_done(s_done[2]), .in_menu(s_menu[2]),
    .lf_empty(lf_empty), .lf_q(lf_q), .lf_rd(lf_rd), .k1(k1), .k2(k2),
    .sram_a(sram_a), .sram_dq(sram_dq), .sram_oe_n(sram_oe_n), .sram_we_n(sram_we_n),
    .sram_ub_n(sram_ub_n), .sram_lb_n(sram_lb_n),
    .sd_busy(sd_busy), .sd_ready(sd_ready), .sd_rd(sd_rd), .sd_we(sd_we), .sd_addr(sd_addr), .sd_din(sd_din),
    .sd_be(sd_be), .sd_dout(sd_dout), .sd_dout_ready(sd_dout_ready), .video_slot(slot),
    .ce_pix(ce_pix), .video_hs(hs), .video_vs(vs), .video_hblank(hbl), .video_vblank(vbl), .video_rgb(rgb),
    .AUDIO_L(audio), .AUDIO_R(), .pause_cpu(pause_cpu), .core_reset()
);

af_sdram #(.INIT_N(18000), .REF_N(500)) sdram (
    .clk(clk_sys), .init(!pll_locked), .busy(sd_busy), .rd(sd_rd), .we(sd_we), .addr(sd_addr), .din(sd_din), .be(sd_be),
    .dout(sd_dout), .dout_ready(sd_dout_ready), .ready(sd_ready),
    .dram_a(dram_a), .dram_ba(dram_ba), .dram_dq(dram_dq), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n));
altddio_out #(.width(1), .intended_device_family("Cyclone V")) sdclk (
    .datain_h(1'b1), .datain_l(1'b0), .outclock(clk_ram), .dataout(dram_clk),
    .aclr(1'b0), .aset(1'b0), .oe(1'b1), .outclocken(1'b1), .sclr(1'b0), .sset(1'b0), .oe_out());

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
// end-of-line word after DE falls: scaler slot in bits [23:13] (video.json mode for this board)
wire [23:0] slotw = {8'd0, slot, 13'd0};
always @(posedge clk_vid) begin o_rgb <= (o_de && !p_de) ? slotw : p_rgb; o_de <= p_de; o_hs <= p_hs; o_vs <= p_vs; end
assign video_rgb = o_rgb;
assign video_de  = o_de;
assign video_hs  = o_hs;
assign video_vs  = o_vs;
assign video_skip = 1'b0;

// ---- audio: 48 kHz, DC blocker (about 7.5 Hz, BAZFRAME rule 20), I2S ----
reg [10:0] adiv = 0;
reg signed [15:0] x0 = 0, x1 = 0;
reg signed [27:0] y = 0;          // 10 fraction bits
always @(posedge clk_sys) begin
    adiv <= (adiv == 11'd1499) ? 11'd0 : adiv + 11'd1;     // 72 MHz / 1500 = 48 kHz
    if (adiv == 0) begin
        x0 <= audio; x1 <= x0;
        y <= y - (y >>> 10) + ((28'(x0) - 28'(x1)) <<< 10);
    end
end
wire signed [17:0] ydc = y >>> 10;
reg [15:0] dc_out = 0;
always @(posedge clk_sys) dc_out <= pause_cpu ? 16'd0 : ydc > 18'sd32767 ? 16'h7fff : ydc < -18'sd32768 ? 16'h8000 : ydc[15:0];

reg [15:0] a1 = 0, a2 = 0;
reg [7:0] acnt = 0;
reg [31:0] sh = 0;
always @(posedge clk_aud) begin
    a1 <= dc_out; a2 <= a1;
    acnt <= acnt + 8'd1;
    if (acnt[1:0] == 2'd3) begin
        if (acnt[6:2] == 5'd0) sh <= {a2, 16'd0};
        else sh <= {sh[30:0], 1'b0};
    end
end
assign audio_lrck = acnt[7];
assign audio_dac  = sh[31];
endmodule
`default_nettype wire
