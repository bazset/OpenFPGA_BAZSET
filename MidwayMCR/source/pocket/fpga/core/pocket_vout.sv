// Pocket video output: one-line double buffer, replayed on the 10 MHz video clock.
// The MCR picture is 480i; the Pocket gets each 240-line field as its own progressive frame.
module pocket_vout (
    input  wire        clk, clk_vid,
    input  wire        ce_pix, hblank, vblank, vs, field, ilace,
    input  wire [23:0] rgb,
    input  wire [23:0] slotw,
    output reg  [23:0] o_rgb,
    output reg         o_de, o_hs, o_vs
);
    reg [23:0] lbuf [0:2047];
    reg        wb = 0, rb = 0, go = 0, hb_q = 0, vs_q = 0, vs_pend = 0, vs_line = 0, f_next = 0;
    reg  [9:0] wx = 0, len = 0;

    always @(posedge clk) if (ce_pix) begin
        hb_q <= hblank;
        vs_q <= vs;
        if (vs && !vs_q) begin vs_pend <= 1'b1; f_next <= ~field; end   // this VS starts the other field
        if (!hblank && !vblank && !wx[9]) begin
            lbuf[{wb, wx}] <= rgb;
            wx <= wx + 10'd1;
        end
        if (hblank && !hb_q) begin
            rb <= wb; wb <= !wb;
            len <= wx; wx <= 10'd0;
            vs_line <= vs_pend || (vs && !vs_q); vs_pend <= 1'b0;
            go <= !go;
        end
    end

    reg        go_q = 0, go_seen = 0;
    reg  [9:0] cnt = 10'h3FF;
    reg [23:0] q = 0;
    wire [9:0] rx  = cnt - 10'd15;
    wire       act = cnt >= 10'd16 && cnt < 10'd16 + len;
    // No APF interlace flag: with it the Pocket weaves the fields inside the 240-line frame (alternate lines junk, lower
    // half lost).  Each 240-line field is shown as a progressive frame.
    wire [23:0] feat = 24'd0;

    always @(posedge clk_vid) begin
        go_q <= go;
        go_seen <= go_q;
        if (go_q != go_seen)      cnt <= 10'd0;
        else if (cnt != 10'h3FF)  cnt <= cnt + 10'd1;
        q     <= lbuf[{rb, rx}];
        o_vs  <= cnt == 10'd1 && vs_line;
        o_hs  <= cnt == 10'd8;
        o_de  <= act;
        o_rgb <= act ? q : o_de ? slotw : (cnt == 10'd1 && vs_line) ? feat : 24'd0;
    end
endmodule
