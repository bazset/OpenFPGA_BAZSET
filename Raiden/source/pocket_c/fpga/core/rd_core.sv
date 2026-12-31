// SPDX-License-Identifier: GPL-3.0-or-later
// BAZFRAME Pocket: Raiden (Seibu Kaihatsu 1990). 80 MHz system clock.
// Game logic: rm-Raiden_MiSTer by Umberto Parisi (rmonic79). GENERATED from Raiden.sv by gen.py.
module rd_core(
    input             clk_sys,
    input             pll_locked,
    input             host_reset_n,
    input             host_done,
    input             in_menu,
    // ROM loader FIFO: {byte address[24:0], 32-bit word, first byte in [31:24]}
    input             lf_empty,
    input      [56:0] lf_q,
    output reg        lf_rd,
    input      [31:0] k1, k2,
    inout      [15:0] dram_dq,
    output     [12:0] dram_a,
    output     [ 1:0] dram_ba, dram_dqm,
    output            dram_cke, dram_ras_n, dram_cas_n, dram_we_n, dram_clk,
    output            ce_pix,
    output            video_hs, video_vs, video_hblank, video_vblank,
    output     [23:0] video_rgb,
    output signed [15:0] audio,
    output            pause_cpu
);
wire clk = clk_sys;
wire [127:0] status = 128'd0;          // every MiSTer OSD option at its default
wire signed [9:0] osd_l0_xoff = 0, osd_l0_yoff = 10'sd16, osd_spr_xoff = 0, osd_spr_yoff = -10'sd16;
wire signed [9:0] osd_fg_xoff = 0, osd_fg_yoff = 10'sd16, osd_txt_xoff = -10'sd1, osd_txt_yoff = 0;
wire signed [9:0] osd_bg_xoff = osd_l0_xoff, osd_bg_yoff = osd_l0_yoff;
wire paused_safe = in_menu;
assign pause_cpu = in_menu;

// ---- loader: 4 header bytes {board, DIP low, DIP high, 0}, then the MRA index-0 image ----
reg        board_raidenb = 0;
reg [15:0] dip_sw = 16'hFFFF;
reg        ioctl_download = 1, ioctl_wr_raw = 0;
reg [26:0] ioctl_addr_raw = 0;
reg [15:0] ioctl_dout_raw = 0;
wire       ioctl_wait, sdram_ready;
reg  [ 2:0] st = 0;
reg  [26:0] l_base = 0;
reg  [31:0] l_data = 0;
reg         l_half = 0;
reg  [23:0] idle = 0;
always @(posedge clk_sys) begin
    lf_rd <= 0; ioctl_wr_raw <= 0;
    if (!pll_locked) begin st <= 0; ioctl_download <= 1; end
    else case (st)
        0: if (!lf_empty && !lf_rd && sdram_ready) begin
                lf_rd <= 1; l_data <= lf_q[31:0]; l_base <= {2'd0, lf_q[56:32]}; l_half <= 0; ioctl_download <= 1;
                if (lf_q[56:32] == 0) begin board_raidenb <= lf_q[24]; dip_sw <= {lf_q[15:8], lf_q[23:16]}; end
                else st <= 1;
                idle <= 0;
           end else if (lf_empty && host_done) begin
                if (&idle[15:0]) ioctl_download <= 0; else idle <= idle + 1'd1;
           end
        1: if (!ioctl_wait && !ioctl_wr_raw) begin
                ioctl_wr_raw   <= 1;
                ioctl_addr_raw <= l_base - 27'd4 + (l_half ? 27'd2 : 27'd0);
                ioctl_dout_raw <= l_half ? {l_data[7:0], l_data[15:8]} : {l_data[23:16], l_data[31:24]};
                st <= 2;
           end
        2: st <= 3;
        3: if (l_half) st <= 0; else begin l_half <= 1; st <= 1; end
        default: st <= 0;
    endcase
end
wire [26:0] ioctl_addr;
wire [15:0] ioctl_dout, ioctl_index;
wire        ioctl_wr, dl_dec;
raiden_decrypt u_decrypt (
    .bypass(board_raidenb), .ioctl_addr_in(ioctl_addr_raw), .ioctl_dout_in(ioctl_dout_raw),
    .ioctl_wr_in(ioctl_wr_raw), .ioctl_index_in(16'd0), .ioctl_download_in(ioctl_download),
    .ioctl_addr_out(ioctl_addr), .ioctl_dout_out(ioctl_dout), .ioctl_wr_out(ioctl_wr),
    .ioctl_index_out(ioctl_index), .ioctl_download_out(dl_dec));

reg [21:0] reset_hold_cnt = 22'h3FFFFF;
wire reset_cause = !pll_locked || ioctl_download || !host_reset_n;
always @(posedge clk_sys)
    if (reset_cause) reset_hold_cnt <= 22'h3FFFFF;
    else if (reset_hold_cnt != 0) reset_hold_cnt <= reset_hold_cnt - 22'd1;
wire reset = reset_hold_cnt != 0;
wire video_reset = !pll_locked;

// ---- controls (APF: 0 up 1 down 2 left 3 right 4 A 5 B 14 select 15 start) ----
wire [7:0] p1_input = {~k1[15], 1'b1, ~k1[5], ~k1[4], ~k1[3], ~k1[2], ~k1[1], ~k1[0]};
wire [7:0] p2_input = {~k2[15], 1'b1, ~k2[5], ~k2[4], ~k2[3], ~k2[2], ~k2[1], ~k2[0]};
wire [7:0] coin_input = {6'd0, k2[14], k1[14]};

// ---- savestate bus: present in the game RTL, never driven here ----
ssbus_if ssb[15]();
wire ss_cpu_reload = 1'b0;
wire main_clk_sel_dummy = 1'b0;
wire [2:0] main_clk_sel_iso = 3'd0, sub_clk_sel_iso = 3'd0;
wire main_cpu_idle, sub_cpu_idle, z80_ss_ready;
wire main_cpu_pause = paused_safe, sub_cpu_pause = paused_safe;

wire signed [15:0] game_audio_l, game_audio_r;
wire [17:0] oki_rom_addr;
wire  [7:0] oki_rom_data;
wire        oki_rom_ok;
wire [23:0] game_tile_addr, game_main_addr, game_sub_addr;
wire        game_tile_req, game_main_req, game_sub_req;
wire  [2:0] game_tile_kind;
wire [31:0] game_tile_data;
wire        game_tile_valid;
wire [15:0] game_main_data, game_sub_data;
wire        game_main_ready, game_sub_ready;

// sprite cache <-> SDRAM
wire [27:0] ddr_rdaddr;
wire [63:0] ddr_rdata;
wire        ddr_rd_req, ddr_rd_ack;
wire [9:0]  render_x;
wire [8:0]  render_y;

// Palette read-side: indirizzo deciso dal pixel pipeline (priorità tra layer)
reg  [10:0] pal_b_addr;
wire [7:0]  pal_b_r, pal_b_g, pal_b_b;

// Text VRAM read wires
wire [10:0] text_vram_addr;
wire [15:0] text_vram_data;

// ── Scroll/ctrl esposti dal Main top (scroll_ram $0F000 + ctrl_w $0E006) ──
// Layout legacy ctrl_l0: [0]=BG, [1]=MG, [2]=FG, [3]=Text, [4]=Spr, [5]=flip
wire [511:0] scroll_words_flat;
// MAME raiden.cpp:391-401 — scroll_ram è u16 array, indici 0xNN sono WORD index
// (non byte address). Ogni m_scroll_ram[N] = u16 word, di cui CPU usa solo low byte.
// Formula (raiden.cpp:398): ((b_hi & 0xF0) << 4) | ((b_lo & 0x7F) << 1) | ((b_lo & 0x80) >> 7)
//   scrollregs[0] = BG_X = scroll_ram[0x09].lo<<4 | scroll_ram[0x0A].lo shifted
//   scrollregs[1] = BG_Y = scroll_ram[0x01].lo<<4 | scroll_ram[0x02].lo shifted
//   scrollregs[2] = FG_X = scroll_ram[0x19].lo<<4 | scroll_ram[0x1A].lo shifted
//   scrollregs[3] = FG_Y = scroll_ram[0x11].lo<<4 | scroll_ram[0x12].lo shifted
// scroll_words_flat[gi*16 +: 16] = scroll_ram[gi]  →  low byte = [gi*16 +: 8]
// (BUG corretto v81: prima usavamo byte indices, MAME usa word indices.)
wire [7:0] sr_b09 = scroll_words_flat[ 9*16+0 +: 8];   // scroll_ram[0x09] low
wire [7:0] sr_b0A = scroll_words_flat[10*16+0 +: 8];   // scroll_ram[0x0A] low
wire [7:0] sr_b01 = scroll_words_flat[ 1*16+0 +: 8];   // scroll_ram[0x01] low
wire [7:0] sr_b02 = scroll_words_flat[ 2*16+0 +: 8];   // scroll_ram[0x02] low
wire [7:0] sr_b19 = scroll_words_flat[25*16+0 +: 8];   // scroll_ram[0x19] low
wire [7:0] sr_b1A = scroll_words_flat[26*16+0 +: 8];   // scroll_ram[0x1A] low
wire [7:0] sr_b11 = scroll_words_flat[17*16+0 +: 8];   // scroll_ram[0x11] low
wire [7:0] sr_b12 = scroll_words_flat[18*16+0 +: 8];   // scroll_ram[0x12] low
// raidenb: gli scroll arrivano dal CRTC come word intere (raiden.cpp:407-410,
// nessuna ricomposizione byte) — mux sul board select.
//
// FLIP su raidenb — centratura BG/FG. L'algebra MAME completa (tilemap.cpp:
// scroll trasformato + CONTENUTO mirrorato) dimostra che il contratto di
// rotazione 180° si soddisfa con lo scroll RAW: nessuna negazione. Col nostro
// schema (mirror della riga/colonna + scroll raw) resta solo un BIAS COSTANTE
// per asse, dovuto agli offset di pipeline (+3 X, read-ahead, 222 vs 223).
// I set vecchi non lo vedono: il gioco compensa nello scroll che scrive.
// Su raidenb (scroll raw dal CRTC) il bias va aggiunto qui, SOLO in flip.
// Valori misurati con flip-vs-unflip ruotato in sim (utente su HW: ~2px/asse).
// Catena misurata (2026-08-21): (1) utente su HW: fondale flippato 2px verso
// SUD (asse di scroll); (2) sim: il terreno avanza verso x=0 ⇒ nord = x=255;
// (3) linebuf[i]=texture(i-1+S+K) (inchiodata dalla correttezza unflipped su
// HW) ⇒ read flippato: posizione contenuto p = 255+S+K-T ⇒ dp/dS = +1.
// Servono +2 verso nord ⇒ BIAS_X = +2. Le compensazioni di pipeline K si
// elidono (stanno nella stessa relazione che rende giusto l'unflipped).
localparam signed [15:0] RB_FLIP_BIAS_X = 16'sd0;  // il 2px era il read-side (5dee128), non lo scroll
localparam signed [15:0] RB_FLIP_BIAS_Y = 16'sd0;
wire        ctrl_bg_en, ctrl_fg_en, ctrl_tx_en, ctrl_sp_en, ctrl_flipscreen;
wire        flip_scr_pre = ctrl_flipscreen;  // pre-pack, per il mux scroll
wire [15:0] crtc_bg_x, crtc_bg_y, crtc_fg_x, crtc_fg_y;
wire [15:0] crtc_bg_x_eff = flip_scr_pre ? (crtc_bg_x + 16'(RB_FLIP_BIAS_X)) : crtc_bg_x;
wire [15:0] crtc_bg_y_eff = flip_scr_pre ? (crtc_bg_y + 16'(RB_FLIP_BIAS_Y)) : crtc_bg_y;
wire [15:0] crtc_fg_x_eff = flip_scr_pre ? (crtc_fg_x + 16'(RB_FLIP_BIAS_X)) : crtc_fg_x;
wire [15:0] crtc_fg_y_eff = flip_scr_pre ? (crtc_fg_y + 16'(RB_FLIP_BIAS_Y)) : crtc_fg_y;
wire [15:0] map_xscroll_l0 = board_raidenb ? crtc_bg_x_eff
                           : {4'd0, sr_b09[7:4], sr_b0A[6:0], sr_b0A[7]};  // BG X
wire [15:0] map_yscroll_l0 = board_raidenb ? crtc_bg_y_eff
                           : {4'd0, sr_b01[7:4], sr_b02[6:0], sr_b02[7]};  // BG Y
wire [15:0] map_xscroll_l1 = board_raidenb ? crtc_fg_x_eff
                           : {4'd0, sr_b19[7:4], sr_b1A[6:0], sr_b1A[7]};  // FG X
wire [15:0] map_yscroll_l1 = board_raidenb ? crtc_fg_y_eff
                           : {4'd0, sr_b11[7:4], sr_b12[6:0], sr_b12[7]};  // FG Y
wire [15:0] map_ctrl_l0 = {9'd0, 1'b0, ctrl_flipscreen,
                            ctrl_sp_en, ctrl_tx_en, ctrl_fg_en, 1'b0, ctrl_bg_en};

// ── Shared RAM Main ↔ Sub: 2 BRAM speculari (no race, no stall) ──
wire [11:1] main_shared_addr;
wire        main_shared_cs;
wire  [1:0] main_shared_we;
wire [15:0] main_shared_wdata;
wire [15:0] main_shared_rdata;
wire [11:1] sub_shared_addr;
wire        sub_shared_cs;
wire  [1:0] sub_shared_we;
wire [15:0] sub_shared_wdata;
wire [15:0] sub_shared_rdata;

raiden_shared_ram #(.SS_IDX(3)) u_shared (
	.clk        (clk_sys),
	.reset      (reset),
	.main_addr  (main_shared_addr),
	.main_cs    (main_shared_cs),
	.main_din   (main_shared_wdata),
	.main_dout  (main_shared_rdata),
	.main_we    (main_shared_we),
	.sub_addr   (sub_shared_addr),
	.sub_cs     (sub_shared_cs),
	.sub_din    (sub_shared_wdata),
	.sub_dout   (sub_shared_rdata),
	.sub_we     (sub_shared_we),
	.ss_shared  (ssb[3])
);


// ── Sound comm bus: pilotato da Z80 audio reale (Raiden_audio_z80) ────────
wire        snd_cs;
wire  [3:1] snd_addr;
wire        snd_wr;
wire        snd_rd;
wire [15:0] snd_wdata;
wire [15:0] snd_rdata;

// ── Palette → RGB888 ── modalità selezionabile da OSD P1O[91:89]
//   000 xBGR       : R=[ 3:0]  G=[ 7:4]  B=[11:8]   (MAME palette_device::xBGR_444)
//   001 xRGB       : R=[11:8]  G=[ 7:4]  B=[ 3:0]   (R↔B swap)
//   010 xBRG       : R=[ 3:0]  G=[11:8]  B=[ 7:4]   (rotazione 1)
//   011 xGBR       : R=[ 7:4]  G=[ 3:0]  B=[11:8]   (rotazione 2)
//   100 xRBG       : R=[11:8]  G=[ 3:0]  B=[ 7:4]   (rotazione 3)
//   101 xGRB       : R=[ 7:4]  G=[11:8]  B=[ 3:0]   (rotazione 4)
//   110 nibblesHi  : usa nibble alti [15:12]/[11:8]/[ 7:4]  (palette in word HI)
//   111 nibblesLo  : usa nibble bassi [11:8]/[ 7:4]/[ 3:0] in ordine inverso (R↔B nibble alto)
wire [15:0] pal_word_raw;
wire [2:0]  pal_fmt = 3'b000;  // xBGR (MAME palette_device::xBGR_444)
reg  [3:0]  pal_r4, pal_g4, pal_b4;
always @(*) begin
	case (pal_fmt)
		3'b000: begin pal_r4 = pal_word_raw[ 3:0];  pal_g4 = pal_word_raw[ 7:4];  pal_b4 = pal_word_raw[11:8];  end
		3'b001: begin pal_r4 = pal_word_raw[11:8];  pal_g4 = pal_word_raw[ 7:4];  pal_b4 = pal_word_raw[ 3:0];  end
		3'b010: begin pal_r4 = pal_word_raw[ 3:0];  pal_g4 = pal_word_raw[11:8];  pal_b4 = pal_word_raw[ 7:4];  end
		3'b011: begin pal_r4 = pal_word_raw[ 7:4];  pal_g4 = pal_word_raw[ 3:0];  pal_b4 = pal_word_raw[11:8];  end
		3'b100: begin pal_r4 = pal_word_raw[11:8];  pal_g4 = pal_word_raw[ 3:0];  pal_b4 = pal_word_raw[ 7:4];  end
		3'b101: begin pal_r4 = pal_word_raw[ 7:4];  pal_g4 = pal_word_raw[11:8];  pal_b4 = pal_word_raw[ 3:0];  end
		3'b110: begin pal_r4 = pal_word_raw[ 7:4];  pal_g4 = pal_word_raw[11:8];  pal_b4 = pal_word_raw[15:12]; end
		3'b111: begin pal_r4 = pal_word_raw[15:12]; pal_g4 = pal_word_raw[11:8];  pal_b4 = pal_word_raw[ 7:4];  end
	endcase
end
assign pal_b_r = {pal_r4, pal_r4};
assign pal_b_g = {pal_g4, pal_g4};
assign pal_b_b = {pal_b4, pal_b4};


// ── Audio Seibu reale: Z80 + YM3812 (jtopl2) + OKI6295 (jt6295) ─────────────
// MRA layout audiocpu: 0x0A0000-0x0AFFFF (64KB raw byte-pack)
// OKI ROM: SDRAM @ OKI_BASE (oki_rom_addr/data/ok via SDRAM bridge)
// Coin button (joy[11]) → Z80 0x4013 → sub2main → main 0xA0004 → coin_credit
Raiden_audio_z80 #(.SS_IDX_ZRAM(10), .SS_IDX_Z80(12), .SS_IDX_YMSH(13), .SS_IDX_GLUE(14)) u_audio (
	.clk           (clk_sys),
	.reset         (reset),
	.pause         (paused_safe),
	.clk_sel       (2'd0),         // legacy, ignored
	.z80_decrypt_en(~board_raidenb), // raidenb: rai6.u212 in chiaro, niente sei80bu
	.fm_vol_sel    (status[87:84]),
	.oki_vol_sel   (status[91:88]),
	.oki_ch_vol_sel0 (status[70:67]),
	.oki_ch_vol_sel1 (status[74:71]),
	.oki_ch_vol_sel2 (status[78:75]),
	.oki_ch_vol_sel3 (status[82:79]),
	.fm_ch_vol_sel0 (status[11:8]),
	.fm_ch_vol_sel1 (status[15:12]),
	.fm_ch_vol_sel2 (status[23:20]),
	.fm_ch_vol_sel3 (status[27:24]),
	.fm_ch_vol_sel4 (status[39:36]),
	.fm_ch_vol_sel5 (status[43:40]),
	.fm_ch_vol_sel6 (status[47:44]),
	.fm_ch_vol_sel7 (status[51:48]),
	.fm_ch_vol_sel8 (status[55:52]),
	.ioctl_download(ioctl_download),
	.ioctl_wr      (ioctl_wr),
	.ioctl_addr    (ioctl_addr),
	.ioctl_dout    (ioctl_dout),
	.snd_cs        (snd_cs),
	.snd_addr      (snd_addr),
	.snd_wr        (snd_wr),
	.snd_rd        (snd_rd),
	.snd_wdata     (snd_wdata),
	.snd_rdata     (snd_rdata),
	.snd_nmi_n     (1'b1),
	.snd_reset_in  (1'b0),
	.coin_input    (coin_input),
	.oki_rom_addr  (oki_rom_addr),
	.oki_rom_data  (oki_rom_data),
	.oki_rom_ok    (oki_rom_ok),
	.audio_l       (game_audio_l),
	.audio_r       (game_audio_r),
	.ss_zram       (ssb[10]),
	.ss_z80        (ssb[12]),
	.ss_ymsh       (ssb[13]),
	.ss_glue       (ssb[14]),
	.z80_ss_ready  (z80_ss_ready)
);

// ── Main V30 (raiden_state::main_map) ──
Raiden_main_top #(.SS_IDX_SPR(7), .SS_IDX_CPU(8)) u_main (
	.clk              (clk_sys),
	.reset            (reset),
	.pause            (main_cpu_pause),
	.cpu_idle         (main_cpu_idle),
	.board_raidenb    (board_raidenb),
	.clk_sel          (main_clk_sel_iso),      // 0 = 10 MHz (default); 3 = 16 MHz nom. se CPU Boost=On
	.p1_input         (p1_input),
	.p2_input         (p2_input),
	.dsw_input        (dip_sw),
	.main_rom_rdata   (game_main_data),
	.main_rom_ready   (game_main_ready),
	.main_rom_addr    (game_main_addr),
	.main_rom_req     (game_main_req),
	.vblank_in        (VBlank),
	.ioctl_download   (ioctl_download),
	.ctrl_bg_en       (ctrl_bg_en),
	.ctrl_fg_en       (ctrl_fg_en),
	.ctrl_tx_en       (ctrl_tx_en),
	.ctrl_sp_en       (ctrl_sp_en),
	.ctrl_flipscreen  (ctrl_flipscreen),
	.scroll_words_flat(scroll_words_flat),
	.crtc_bg_x        (crtc_bg_x),
	.crtc_bg_y        (crtc_bg_y),
	.crtc_fg_x        (crtc_fg_x),
	.crtc_fg_y        (crtc_fg_y),
	.snd_cs           (snd_cs),
	.snd_addr         (snd_addr),
	.snd_wr           (snd_wr),
	.snd_rd           (snd_rd),
	.snd_wdata        (snd_wdata),
	.snd_rdata        (snd_rdata),
	.text_vram_addr   (text_vram_addr),
	.text_vram_data   (text_vram_data),
	.spr_vram_addr    (spr_vram_addr),
	.spr_vram_data    (spr_vram_data),
	.main_shared_addr (main_shared_addr),
	.main_shared_cs   (main_shared_cs),
	.main_shared_we   (main_shared_we),
	.main_shared_wdata(main_shared_wdata),
	.main_shared_rdata(main_shared_rdata),
	.dbg_irq_pending  (main_irq_pending_probe),
	.ss_workram       (ssb[0]),
	.ss_txt           (ssb[1]),
	.ss_scroll        (ssb[2]),
	.ss_spr           (ssb[7]),
	.ss_cpu           (ssb[8]),
	.ss_cpu_reload    (ss_cpu_reload)
);

// ── Sub V30 (raiden_state::sub_map) ──
Raiden_sub_top #(.SS_IDX_BG(4), .SS_IDX_FG(5), .SS_IDX_PAL(6), .SS_IDX_CPU(9), .SS_IDX_SUBRAM(11)) u_sub (
	.clk              (clk_sys),
	.reset            (reset),
	.pause            (sub_cpu_pause),
	.cpu_idle         (sub_cpu_idle),
	.clk_sel          (sub_clk_sel_iso),       // = 0 → 10 MHz fisso (no overclock OSD)
	.sub_rom_rdata    (game_sub_data),
	.sub_rom_ready    (game_sub_ready),
	.sub_rom_addr     (game_sub_addr),
	.sub_rom_req      (game_sub_req),
	.vblank_in        (VBlank),
	.sub_shared_addr  (sub_shared_addr),
	.sub_shared_cs    (sub_shared_cs),
	.sub_shared_we    (sub_shared_we),
	.sub_shared_wdata (sub_shared_wdata),
	.sub_shared_rdata (sub_shared_rdata),
	.bg_vram_addr     (bg_vram_addr),
	.bg_vram_data     (bg_vram_data),
	.fg_vram_addr     (fg_vram_addr),
	.fg_vram_data     (fg_vram_data),
	.pal_vram_addr    (pal_b_addr),
	.pal_vram_data    (pal_word_raw),
	.dbg_irq_pending  (sub_irq_pending_probe),
	// Palette overlay tap
	.dbg_cpu_addr     (sub_dbg_cpu_addr),
	.dbg_cpu_dout     (sub_dbg_cpu_dout),
	.dbg_cpu_be       (sub_dbg_cpu_be),
	.dbg_cpu_wr       (sub_dbg_cpu_wr),
	.dbg_palette_memrq(sub_dbg_palette_memrq),
	.ss_bg            (ssb[4]),
	.ss_fg            (ssb[5]),
	.ss_pal           (ssb[6]),
	.ss_cpu           (ssb[9]),
	.ss_cpu_reload    (ss_cpu_reload),
	.ss_subram        (ssb[11])
);

// Wires per palette overlay tap
wire [19:0] sub_dbg_cpu_addr;
wire [15:0] sub_dbg_cpu_dout;
wire  [1:0] sub_dbg_cpu_be;
wire        sub_dbg_cpu_wr;
wire        sub_dbg_palette_memrq;

wire HBlank, VBlank, HSync, VSync, video_de;
wire [9:0] timing_hpos;
wire [9:0] timing_vpos;

Raiden_video_timing u_video_timing (
	.clk        (clk_sys),
	.reset      (video_reset),
	.mode_60hz  (status[19]),
	.ce_pix     (ce_pix),
	.hpos       (timing_hpos),
	.vpos       (timing_vpos),
	.active_x   (render_x),
	.active_y   (render_y),
	.hblank     (HBlank),
	.vblank     (VBlank),
	.hsync      (HSync),
	.vsync      (VSync),
	.de         (video_de)
);

// ── Flip screen (CRTC reg 0x1A bit 0) ───────────────────────────────────────
// MAME: BIT(reg_1a, 0) → flip_screen. Arcade reale = monitor CRT capovolto;
// game scrive in VRAM convinto che lo schermo sia ruotato 180° → noi vediamo
// flippato finchè non invertiamo.
//
// Strategia:
//  - X flip: il read-side dei line_buffer (dentro tile_layer/text_renderer)
//    legge linebuf[hpos]. Sostituisco hpos con (319-hpos) → mostra mirror H.
//  - Y flip: la prefetch durante display vpos=N riempie il buffer per il
//    display vpos=N+1. In flip ON serve che mostri riga ROM (V_VISIBLE-1-(N+1))
//    = (V_VISIBLE-2-N). Sostituisco vpos del prefetch con (V_VISIBLE-2-vpos)
//    quando flip on, così target_y = V_VISIBLE-2-vpos + 1 = V_VISIBLE-1-vpos.
wire        flip_screen = map_ctrl_l0[5];
// Coordinate LOGICHE display (0..319, 0..223), shiftate dal timing CRTC raw.
// Il timing CRTC ora è SYNC→BP→VISIBLE→FP, quindi VISIBLE inizia a hpos=48,
// vpos=30. I renderer devono vedere coordinate "del gioco" 0..319/0..223.
localparam [9:0] H_VIS_START_TOP = 10'd48;   // = H_SYNC + H_BP (256 wide @clk_sys=80MHz)
localparam [8:0] V_VIS_START_TOP = 9'd30;    // = V_SYNC + V_BP
wire [9:0]  hpos_logic = timing_hpos - H_VIS_START_TOP;
wire [8:0]  vpos_logic = timing_vpos[8:0] - V_VIS_START_TOP;
// Tile_layer prefetch usa target_y = vpos+1 (la riga ROMda mostrare al display
// vpos=N+1). Quando flip ON serve target_y = V_VISIBLE-1-(N+1) = 222-N.
wire [8:0]  vpos_for_pf   = flip_screen ? (9'd222 - vpos_logic) : vpos_logic;
// (text ora flippa internamente su eff_y, non usa piu' vpos_for_text)
// Read path (X): tile_layer linebuf[hpos]. Per text è eff_x = hpos+scroll.
// Flip DIP service specchia le 256 colonne visibili (0..255): 255-hpos.
// Era 319 (off-by-64, residuo vecchio H_TOTAL) → BG/FG flippati shiftati di
// 64px. MAME raiden.cpp: tilemap set_flip_all su 256 colonne = 255-x.
// FIX flip 2px (2026-08-21): dal commit 5dee128 (M10K read-ahead, 31 lug, NON
// nella 1.0 del 29 lug) il read-side legge linebuf[hpos+1] REGISTRATO. Unflipped
// e' latency-free (pixel p <- linebuf[p]); flippato il +1 si somma all'indice
// gia' specchiato: pixel p <- linebuf[(255-(p-1))+1] = linebuf[257-p] invece
// di linebuf[255-p] (1.0) → BG/FG 2px fuori, entrambi i set, solo in flip.
// Mirror 255 → 253: pixel p <- linebuf[(253-(p-1))+1] = linebuf[255-p] = 1.0.
wire [9:0]  hpos_for_read = flip_screen ? (10'd253 - hpos_logic) : hpos_logic;

// ── Text layer renderer (8x8, 4bpp, 64x32 grid) ─────────────────────────────
// Char ROM caricata via ioctl da MRA: txtiles SDRAM region 0x040000..0x05FFFF
// (TXT_BASE byte = 0x040000*2 = 0x080000 byte? NO: TXT_BASE è word address.
//  ioctl_addr è BYTE address. Quindi ioctl carica byte da 0x080000..0x0BFFFF
//  per 128KB di txtiles in word-base 0x040000).
wire        text_opaque;
wire [10:0] text_pen;

// Raiden text region MRA byte = 0x0B0000-0x0BFFFF (64KB, interleave 9+10 word).
// (Layout MRA v2: bg/fg/spr ora raw byte-pack, text shift -64KB rispetto a v1.)
// Filtro range e converto a offset relativo (17 bit, byte index).
wire        text_rom_dl_wr =
	ioctl_download && ioctl_wr && (ioctl_index == 16'd0) &&
	(ioctl_addr >= 27'h0B0000) && (ioctl_addr < 27'h0C0000);
wire [16:0] text_rom_dl_offset = {1'b0, ioctl_addr[15:0]};
// Raiden Text scroll fissi: 128 X (MAME), 16 Y (centratura HW reale)
Raiden_text_renderer u_text (
	.clk          (clk_sys),
	.reset        (reset),                 // include ioctl_download (fix garbage primo boot, vedi GundamSD c7ace01/1bdcd6c)
	.ce_pix       (ce_pix),
	.scan_cols    (board_raidenb),         // raidenb: text TILEMAP_SCAN_COLS
	.decode_mode  (7'b0010000),  // HW verified 2026-05-19: Default + NIB
	.hpos         (hpos_logic),           // NORMALE: flip fatto dentro su eff_x
	.vpos         (vpos_logic),           // NORMALE: flip fatto dentro su eff_y
	.flip_screen  (flip_screen),
	.de           (video_de),
	.layer_en     (map_ctrl_l0[3]),       // bit3 = Text enable
	.scroll_x     (16'd0),
	.scroll_y     (16'd16),
	.xoff         (osd_txt_xoff),
	.yoff         (osd_txt_yoff),
	.vram_addr    (text_vram_addr),
	.vram_data    (text_vram_data),
	.rom_dl_wr    (text_rom_dl_wr),
	.rom_dl_addr  (text_rom_dl_offset),
	.rom_dl_data  (ioctl_dout),
	.opaque       (text_opaque),
	.pen_index    (text_pen)
);

// ── BG/FG layer renderer (16x16, 4bpp, 32x32) — fetch SDRAM via arbiter ──
// Raiden plain: NO MG layer (MAME raiden.cpp:493-495 sub_map ha solo bgram+fgram+palette).
wire        bg_opaque, fg_opaque;
wire [10:0] bg_pen, fg_pen;
wire [10:0] bg_vram_addr, fg_vram_addr;
wire [15:0] bg_vram_data, fg_vram_data;

// new_line pulse: hpos passa da H_TOTAL-1 a 0
reg [9:0] hpos_prev;
always @(posedge clk_sys) if (ce_pix) hpos_prev <= timing_hpos;
wire layer_new_line = ce_pix && (timing_hpos == 10'd0) && (hpos_prev != 10'd0);

// Scroll (Raiden scroll_ram[0..3]: BG x/y, FG x/y). Display 256x224 (BloodBros pattern).
wire [15:0] bg_scroll_x = map_xscroll_l0;
wire [15:0] bg_scroll_y = map_yscroll_l0;
wire [15:0] fg_scroll_x = map_xscroll_l1;
wire [15:0] fg_scroll_y = map_yscroll_l1;

// Arbiter wires (BG + FG)
wire        arb_bg_req,  arb_fg_req;
wire [23:0] arb_bg_addr, arb_fg_addr;
wire [31:0] arb_bg_data, arb_fg_data;
wire        arb_bg_valid, arb_fg_valid;

// Pipeline reg per decode_mode (taglia critical path status[]→tile_layer/sprite).
// HARDCODED HW-verified 2026-05-19 (mantenuti come reg per non cambiare il fanin
// dei moduli renderer; il sintetizzatore costantifica e via).
//   BGFG = {nibble=1, decode=BS=0001}    = 5'b10001
//   SPR  = {nibble=1, decode=BRSIBL=1110}= 5'b11110
reg [4:0] bgfg_decode_mode_r;
reg [4:0] spr_decode_mode_r;
always @(posedge clk_sys) begin
	bgfg_decode_mode_r <= 5'b10001;
	spr_decode_mode_r  <= 5'b11110;
end

// MAME gfx_raiden palette bases: bgtiles=0, fgtiles=256(0x100), sprites=512(0x200), text=768(0x300)
Raiden_tile_layer #(
	.COLOR_BASE   (11'h000),  // BG palette base 0 (raiden.cpp:698 GFXDECODE bgtiles 0,16)
	.HAS_TRANSP   (0),
	.HAS_GFX_BANK (0),
	.TILE_KIND    (3'd0)
) u_bg (
	.clk(clk_sys), .reset(reset), .ce_pix(ce_pix),
	.decode_mode(bgfg_decode_mode_r),
	.hpos(hpos_for_read), .vpos(vpos_logic[8:0]),  // vpos REALE: il mirror riga lo fa il layer (fix desync flip)
	.de(video_de), .layer_en(map_ctrl_l0[0]),
	.new_line(layer_new_line),
	.flip_screen(flip_screen),
	.scroll_x(bg_scroll_x), .scroll_y(bg_scroll_y),
	.xoff(osd_bg_xoff), .yoff(osd_bg_yoff),
	.gfx_bank(16'd0),
	.vram_addr(bg_vram_addr), .vram_data(bg_vram_data),
	.rom_req(arb_bg_req), .rom_addr(arb_bg_addr),
	.rom_data(arb_bg_data), .rom_valid(arb_bg_valid),
	.opaque(bg_opaque), .pen_index(bg_pen)
);

Raiden_tile_layer #(
	.COLOR_BASE   (11'h100),  // FG palette base 256 (raiden.cpp:699 GFXDECODE fgtiles 256,16)
	.HAS_TRANSP   (1),
	.HAS_GFX_BANK (0),
	.TILE_KIND    (3'd2)
) u_fg (
	.clk(clk_sys), .reset(reset), .ce_pix(ce_pix),
	.decode_mode(bgfg_decode_mode_r),
	.hpos(hpos_for_read), .vpos(vpos_logic[8:0]),  // vpos REALE (fix desync flip)
	.de(video_de), .layer_en(map_ctrl_l0[2]),
	.new_line(layer_new_line),
	.flip_screen(flip_screen),
	.scroll_x(fg_scroll_x), .scroll_y(fg_scroll_y),
	.xoff(osd_fg_xoff), .yoff(osd_fg_yoff),
	.gfx_bank(16'd0),
	.vram_addr(fg_vram_addr), .vram_data(fg_vram_data),
	.rom_req(arb_fg_req), .rom_addr(arb_fg_addr),
	.rom_data(arb_fg_data), .rom_valid(arb_fg_valid),
	.opaque(fg_opaque), .pen_index(fg_pen)
);

// ── Sprite renderer (SEI0211) ───────────────────────────────────────────────
wire        spr_opaque;
wire [10:0] spr_pen;
wire  [1:0] spr_pri;
wire [10:0] spr_vram_addr;
wire [15:0] spr_vram_data;

// Sprite ROM cache (DDR3 backend)
wire [23:0] spr_cache_addr;
wire        spr_cache_req_pulse;
wire [63:0] spr_cache_data;
wire        spr_cache_valid;

raiden_sprite_rom_cache #(
	.DDR_BASE_ADDR(28'h0000000)
) u_spr_cache (
	.clk      (clk_sys),
	.reset    (reset),
	.req_addr (spr_cache_addr),
	.req_pulse(spr_cache_req_pulse),
	.resp_data(spr_cache_data),
	.resp_valid(spr_cache_valid),
	.ddr_addr (ddr_rdaddr),
	.ddr_req  (ddr_rd_req),
	.ddr_data (ddr_rdata),
	.ddr_ack  (ddr_rd_ack)
);

// Adapter sprite renderer (level rom_req → rising-edge req_pulse)
wire        spr_renderer_rom_req;
wire [23:0] spr_renderer_rom_addr;
reg         spr_renderer_rom_req_prev;
always @(posedge clk_sys) spr_renderer_rom_req_prev <= spr_renderer_rom_req;
assign spr_cache_addr      = spr_renderer_rom_addr;
assign spr_cache_req_pulse = spr_renderer_rom_req & ~spr_renderer_rom_req_prev;

Raiden_sprite_renderer u_spr (
	.clk(clk_sys), .reset(reset), .ce_pix(ce_pix),
	.hpos(hpos_logic), .vpos(vpos_logic),          // read NORMALE: il flip lo fa il write 240-x
	.de(video_de), .layer_en(map_ctrl_l0[4]),    // bit4 = sprite enable
	.new_line(layer_new_line),
	.flip_screen(flip_screen),
	.xoff(osd_spr_xoff), .yoff(osd_spr_yoff),
	.decode_mode(spr_decode_mode_r),
	.spr_addr(spr_vram_addr), .spr_data(spr_vram_data),
	.rom_req(spr_renderer_rom_req), .rom_addr(spr_renderer_rom_addr),
	.rom_data(spr_cache_data), .rom_valid(spr_cache_valid),
	.opaque(spr_opaque), .pen_index(spr_pen), .pri_code(spr_pri)
);

// ── Tile ROM arbiter (BG/FG/Sprite; MG/text slot tied off) ──
tile_rom_arbiter u_arb (
	.clk(clk_sys), .reset(reset), .hblank(HBlank),
	.r0_req(arb_bg_req),  .r0_addr(arb_bg_addr),  .r0_data(arb_bg_data),  .r0_valid(arb_bg_valid),
	.r1_req(1'b0), .r1_addr(24'd0), .r1_data(), .r1_valid(),                         // MG removed (Raiden plain)
	.r2_req(arb_fg_req),  .r2_addr(arb_fg_addr),  .r2_data(arb_fg_data),  .r2_valid(arb_fg_valid),
	.r3_req(1'b0), .r3_addr(24'd0), .r3_data(), .r3_valid(),                          // SPR ora su DDR3 (raiden_sprite_rom_cache)
	.r4_req(1'b0), .r4_addr(24'd0), .r4_data(), .r4_valid(),
	.tile_req(game_tile_req), .tile_addr(game_tile_addr), .tile_kind(game_tile_kind),
	.tile_data(game_tile_data), .tile_valid(game_tile_valid)
);

// Pixel pipeline MAME RAIDEN (raiden.cpp:286-358 draw_sprites + 361-397 update):
//   Render order MAME: BG (priority 1) → FG (priority 2) → Text (priority 4)
//   Sprite con pri_mask:
//     pri=0 → SKIP (gestito nel renderer, opaque=0)
//     pri=1 → mask = GFX_PMASK_4 | GFX_PMASK_2 → sotto FG e Text → SOPRA SOLO BG
//     pri=2,3 → mask = GFX_PMASK_4 → sotto Text only → SOPRA BG e FG
// Nota: nessun sprite "above all" (sopra Text). Text è sempre sopra tutti gli sprite.
// PROBE: latch quando le 2 CPU accettano IRQ (falling edge irq_pending).
// In fase backdrop bypassiamo palette per mostrare stato direttamente:
//   nero    = nessuno IRQ acceptato
//   rosso   = solo Main IRQ
//   verde   = solo Sub IRQ
//   giallo  = entrambi
wire main_irq_pending_probe;
wire sub_irq_pending_probe;
reg  sub_irq_prev, main_irq_prev;
reg  sub_irq_seen, main_irq_seen;
always @(posedge clk_sys) begin
	if (reset) begin
		sub_irq_seen <= 0; main_irq_seen <= 0;
		sub_irq_prev <= 0; main_irq_prev <= 0;
	end else begin
		sub_irq_prev  <= sub_irq_pending_probe;
		main_irq_prev <= main_irq_pending_probe;
		if (sub_irq_prev  && !sub_irq_pending_probe)  sub_irq_seen  <= 1;
		if (main_irq_prev && !main_irq_pending_probe) main_irq_seen <= 1;
	end
end
wire [10:0] backdrop_pen = 11'h000;
`ifdef V30_SIM_NOSPR
// Isolamento layer (solo sim): sprite spenti -> cosa resta e' BG/FG/TXT.
wire spr_above_fg = 1'b0;
wire spr_above_bg = 1'b0;
`else
wire spr_above_fg = spr_opaque & (spr_pri >= 2'd2);   // pri=2,3 sopra FG
wire spr_above_bg = spr_opaque & (spr_pri == 2'd1);   // pri=1 sopra BG (sotto FG)
`endif

// OSD palette base override: i 2 bit [9:8] del pen_index = palette region (256 entry).
// Renderer originale produce: BG=0x0xx, FG=0x1xx, SPR=0x2xx, TXT=0x3xx.
// Selettore OSD permette di switchare runtime quale region usa ciascun layer.
//   bg_base_sel maps 0→00, 1→01, 2→10, 3→11
//   fg_base_sel default 01, swap con 00/10/11
//   spr_base_sel default 10, swap con 00/01/11
//   txt_base_sel default 11, swap con 00/01/10
// Palette base per layer hardcodate ai default (gli OSD base-swap erano bit
// morti senza voce → status 0 → ramo sel=0 = def_base). Rimossa function +
// 4 mux per liberare ALM. Comportamento HW identico.
wire [1:0] bg_base_eff  = 2'd0;   // palette base 0x000
wire [1:0] fg_base_eff  = 2'd1;   // palette base 0x100
wire [1:0] spr_base_eff = 2'd2;   // palette base 0x200
wire [1:0] txt_base_eff = 2'd3;   // palette base 0x300
wire [10:0] bg_pen_eff  = {bg_pen[10],  bg_base_eff,  bg_pen[7:0]};
wire [10:0] fg_pen_eff  = {fg_pen[10],  fg_base_eff,  fg_pen[7:0]};
wire [10:0] spr_pen_eff = {spr_pen[10], spr_base_eff, spr_pen[7:0]};
wire [10:0] text_pen_eff= {text_pen[10],txt_base_eff, text_pen[7:0]};

// Ordine: Text > sprite(pri=2,3) > FG > sprite(pri=1) > BG > backdrop
wire [10:0] composite_pen =
                    text_opaque   ? text_pen_eff :
                    spr_above_fg  ? spr_pen_eff  :
                    fg_opaque     ? fg_pen_eff   :
                    spr_above_bg  ? spr_pen_eff  :
                    bg_opaque     ? bg_pen_eff   :
                                    backdrop_pen;
// is_backdrop = nessun layer opaco. MAME: bitmap.fill(black_pen) prima di
// disegnare i layer → backdrop = NERO fisso, NON palette[0]. Usato sotto per
// forzare nero invece di leggere palette[0] (che il gioco usa per scene-color).
wire is_backdrop = !text_opaque & !spr_above_fg & !fg_opaque & !spr_above_bg & !bg_opaque;

// Timing closure: registriamo pal_b_addr per spezzare path lungo hpos→composite_pen→BRAM.
// video_de + is_backdrop ritardati di 1 clk_sys per allineamento.
wire [10:0] pal_b_addr_next = ~video_de ? backdrop_pen : composite_pen;
reg video_de_d;
reg is_backdrop_d;
always @(posedge clk_sys) begin
	pal_b_addr    <= pal_b_addr_next;
	video_de_d    <= video_de;
	is_backdrop_d <= is_backdrop;
end

// is_backdrop_d forza nero (MAME bitmap.fill(black_pen)) → no scene-color
// dell'area "vuota" tra layer (es. lampo blu durante coin insert).
wire [7:0] video_r = (video_de_d & ~is_backdrop_d) ? pal_b_r : 8'h00;
wire [7:0] video_g = (video_de_d & ~is_backdrop_d) ? pal_b_g : 8'h00;
wire [7:0] video_b = (video_de_d & ~is_backdrop_d) ? pal_b_b : 8'h00;

assign video_rgb = {video_r, video_g, video_b};
assign video_hs = HSync, video_vs = VSync, video_hblank = HBlank, video_vblank = VBlank;
assign audio = game_audio_l;

rd_mem u_mem (
    .clk(clk_sys), .pll_locked(pll_locked), .sdram_ready(sdram_ready),
    .dram_dq(dram_dq), .dram_a(dram_a), .dram_ba(dram_ba), .dram_dqm(dram_dqm), .dram_cke(dram_cke),
    .dram_ras_n(dram_ras_n), .dram_cas_n(dram_cas_n), .dram_we_n(dram_we_n), .dram_clk(dram_clk),
    .ioctl_download(ioctl_download), .ioctl_wr(ioctl_wr), .ioctl_addr(ioctl_addr), .ioctl_dout(ioctl_dout),
    .ioctl_wait(ioctl_wait),
    .tile_byte_addr(game_tile_addr), .tile_req(game_tile_req), .gfx_kind(game_tile_kind),
    .tile_data(game_tile_data), .tile_valid(game_tile_valid),
    .main_addr(game_main_addr), .main_req(game_main_req), .main_data(game_main_data), .main_ready(game_main_ready),
    .sub_addr(game_sub_addr), .sub_req(game_sub_req), .sub_data(game_sub_data), .sub_ready(game_sub_ready),
    .oki_addr(oki_rom_addr), .oki_data(oki_rom_data), .oki_ok(oki_rom_ok),
    .spr_addr(ddr_rdaddr), .spr_req(ddr_rd_req), .spr_data(ddr_rdata), .spr_ack(ddr_rd_ack));
endmodule
