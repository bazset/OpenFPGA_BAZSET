// Mirrors the picture horizontally, for games whose cabinet has a mirror in front of the monitor. The picture is
// a line later, so the vertical blanking is too, and the sync stays where it is.
module screen_mirror(
    input             clk,
    input             enable,

    input             ce_pixel,
    input             hblank_in,
    input             vblank_in,
    input      [23:0] rgb_in,

    output            hblank,
    output            vblank,
    output     [23:0] rgb
);

reg [8:0] x;            // Of the pixel that comes now, 0 is the first one
reg       line;         // The half of the RAM that is written
reg       hblank_prev;
reg       vblank_delay;

always_ff @(posedge clk) if (ce_pixel) begin
    hblank_prev <= hblank_in;
    x <= hblank_in ? 9'd0 : x + 9'd1;
    if (hblank_in & ~hblank_prev) begin
        line <= ~line;
        vblank_delay <= vblank_in;
    end
end

// The pixel is stable from one ce_pixel to the next, and so is the one that is read
wire [23:0] mirrored;

dualport_ram_unreg #(.WIDTH(24), .WIDTHAD(10)) line_ram(
    .clock_a(clk),
    .wren_a(ce_pixel & ~hblank_in),
    .address_a({ line, x }),
    .data_a(rgb_in),
    .q_a(),

    .clock_b(clk),
    .wren_b(1'b0),
    .address_b({ ~line, 9'd319 - x }),
    .data_b(24'd0),
    .q_b(mirrored)
);

assign hblank = hblank_in;
assign vblank = enable ? vblank_delay : vblank_in;
assign rgb = enable ? (hblank_in | vblank_delay ? 24'd0 : mirrored) : rgb_in;

endmodule
