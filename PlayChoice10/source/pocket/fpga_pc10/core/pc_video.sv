// One Pocket picture from the two PlayChoice-10 screens. Timing is always the game screen's (raster_pace, clk/8).
// The menu screen has its own dot clock, so it is kept in a 256x240 frame buffer (4 bits per gun) and read out on
// the game raster. screen: 0 = as the Single BIOS switches, 1 = game, 2 = menu.
module pc_video (
    input  logic        clk,
    input  logic  [1:0] screen,
    input  logic        game_mode,
    input  logic        g_ce, g_hs, g_vs, g_hb, g_vb,
    input  logic  [7:0] g_r, g_g, g_b,
    input  logic        m_ce, m_hb, m_vb,
    input  logic  [3:0] m_r, m_g, m_b,
    output logic        ce, hs, vs, hbl, vbl,
    output logic  [7:0] r, g, b
);
    function automatic logic [7:0] dac(input logic [3:0] v);   // as pc10_board (menu colour PROM resistors)
        dac = (v[0] ? 8'h0E : 8'h00) + (v[1] ? 8'h1F : 8'h00) + (v[2] ? 8'h43 : 8'h00) + (v[3] ? 8'h8F : 8'h00);
    endfunction

    // menu writer
    logic [7:0] mx = '0, my = '0;
    logic       mhb_q = 1'b1;
    logic [11:0] fb [0:61439];
    wire  m_on = !m_hb && !m_vb && my < 8'd240;
    always_ff @(posedge clk) if (m_ce) begin
        mhb_q <= m_hb;
        if (m_vb) begin mx <= '0; my <= '0; end
        else if (m_hb) begin mx <= '0; if (!mhb_q) my <= my + 8'd1; end
        else mx <= mx + 8'd1;
        if (m_on) fb[{my, mx}] <= {m_r, m_g, m_b};
    end

    // reader: position in the game raster
    logic [7:0] x = '0, y = '0;
    logic       hb_q = 1'b1;
    logic [11:0] fq = '0;
    always_ff @(posedge clk) if (g_ce) begin
        hb_q <= g_hb;
        if (g_vb) begin x <= '0; y <= '0; end
        else if (g_hb) begin x <= '0; if (!hb_q) y <= y + 8'd1; end
        else x <= x + 8'd1;
    end
    wire [15:0] ra = {y, x};
    always_ff @(posedge clk) fq <= fb[ra < 16'd61440 ? ra : 16'd0];

    wire show_menu = screen == 2'd2 || (screen == 2'd0 && !game_mode);
    assign ce = g_ce;
    always_ff @(posedge clk) if (g_ce) begin
        hs <= g_hs; vs <= g_vs; hbl <= g_hb; vbl <= g_vb;
        {r, g, b} <= show_menu ? {dac(fq[11:8]), dac(fq[7:4]), dac(fq[3:0])} : {g_r, g_g, g_b};
    end
endmodule
