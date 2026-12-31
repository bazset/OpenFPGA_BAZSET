// Draws the position of the gear shifter in the lower right corner, like the overlay of MAME but further from
// the edges. The cabinet has a real lever, so there is nothing about it on the screen of the game.
//
// The two images come from <rom index="1"> of the MRA: low gear and then high gear, each 16x32 pixels from the
// upper left one, 2 bytes per pixel with the high byte first. Bit 15 is 1 where there is a pixel and 0 where
// the image is transparent, then 5 bits each of red, green and blue. Without that ROM nothing is drawn.
// The images are in util/mame2mra.toml.
module gear_indicator(
    input             clk,

    input             wr,
    input      [10:0] wr_addr,
    input       [7:0] wr_data,

    input             lines_224,
    input             gear_high,

    // The picture, and it with the image
    input             ce_pixel,
    input             hblank,
    input             vblank,
    input       [7:0] red_in,
    input       [7:0] green_in,
    input       [7:0] blue_in,
    output      [7:0] red,
    output      [7:0] green,
    output      [7:0] blue
);

// 10% of the screen from the edges, a TV does not show all of the picture
localparam bit [8:0] X_START = 9'd320 - 9'd32 - 9'd16;
wire [8:0] y_start = lines_224 ? 9'd224 - 9'd22 - 9'd32 : 9'd240 - 9'd24 - 9'd32;

reg [8:0] x, y;
reg hblank_prev;

always_ff @(posedge clk) if (ce_pixel) begin
    hblank_prev <= hblank;
    x <= hblank ? 9'd0 : x + 9'd1;
    if (hblank & ~hblank_prev) y <= y + 9'd1;
    if (vblank) y <= 9'd0;
end

// x is the pixel on the screen, it is 0 before the first one
wire [8:0] image_x = x - X_START;
wire [8:0] image_y = y - y_start;
wire in_image = ~hblank & ~vblank & image_x < 9'd16 & image_y < 9'd32;

reg [7:0] high_byte;
always_ff @(posedge clk) if (wr & ~wr_addr[0]) high_byte <= wr_data;

wire [15:0] pixel;

singleport_ram #(.WIDTH(16), .WIDTHAD(10)) image_ram(
    .clock(clk),
    .wren(wr & wr_addr[0]),
    .address(wr ? wr_addr[10:1] : { gear_high, image_y[4:0], image_x[3:0] }),
    .data({ high_byte, wr_data }),
    .q(pixel)
);

wire visible = in_image & pixel[15];

assign red   = visible ? { pixel[14:10], pixel[14:12] } : red_in;
assign green = visible ? { pixel[9:5], pixel[9:7] } : green_in;
assign blue  = visible ? { pixel[4:0], pixel[4:2] } : blue_in;

endmodule
