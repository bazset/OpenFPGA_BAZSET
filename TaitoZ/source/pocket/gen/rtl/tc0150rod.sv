// TC0150ROD, the road. It draws two roads, A and B, from a line of 4 words for each in the road RAM.
//
// This follows what was measured on an S.C.I. board, see "TC0150ROD, the road" in docs/discoveries.md:
//
//   - The chip reads the RAM all the time, a word every pixel, and uses the words at once. One pixel in
//     4 is for the CPU, and the first 17 pixels of a line.
//   - The ROM is read for a fixed pixel in every 8: a word of the body and a word of the edge of each
//     road. The word is the one that this pixel is in, wherever it starts.
//
// Different from the chip:
//
//   - ROM words come from SDRAM 4 at a time, and can be late. So the pixels come out 8 later than they
//     could with a ROM that is read in 2 pixels.
//   - The priority of the two roads is in a PROM on the board (C09-23), here it is part of this module. The rule
//     is the same as all 256 entries of the PROM. Racing Beat's own PROM has no good dump.

// One road. pixel is the road's own count along the line, road B does everything 4 pixels after road A.
module tc0150rod_road(
    input             clk,
    input             ce_pixel,

    // What was fetched, for the 8 pixels that end with the one that the fetch was for
    input             load,             // for one clk
    input       [1:0] load_index,       // they are drawn while the next ones are fetched
    input       [2:0] load_body_place,  // place in the word of the last of the 8 pixels
    input       [2:0] load_edge_place,
    input       [3:0] load_bank,
    input       [3:0] load_body_attr,   // priority and palette
    input       [4:0] load_edge_attr,   // background, priority and palette
    input             load_edge,        // draw the edge, not the body
    input             load_edge_pens,   // there are graphics here, otherwise only background

    input             rom_body_wr,
    input             rom_edge_wr,
    input       [1:0] rom_index,
    input      [15:0] rom_data,

    // Drawing
    input       [1:0] draw_index,
    input       [2:0] draw_pixel,       // of the 8

    output reg        drawn,
    output reg  [2:0] prio,
    output reg  [9:0] color
);

typedef struct packed {
    logic [2:0] body_start;
    logic [2:0] edge_start;
    logic [3:0] bank;
    logic [3:0] body_attr;
    logic [4:0] edge_attr;
    logic       is_edge;
    logic       edge_pens;
} fetch_t;

fetch_t fetch[4];
reg [15:0] rom_body[4], rom_edge[4];

// Both words start at one of the 8 pixels. There the word and everything that belongs to it is taken,
// and is used for 8 pixels. If the next word of the edge starts later than that, because it is the
// other edge or the width was changed, there is body in between.
//
// Where an edge has no graphics no word is loaded, and what is left of the last one runs out. That can
// be seen at the center, where the words of the two edges do not start 8 pixels apart.
reg [15:0] body_shift, edge_shift;
reg  [3:0] body_bank, edge_bank;
reg  [3:0] body_attr;
reg  [4:0] edge_attr;
reg  [3:0] edge_count;

fetch_t cur;
assign cur = fetch[draw_index];
wire body_start = draw_pixel == cur.body_start;
wire edge_start = draw_pixel == cur.edge_start;

logic [15:0] body_word, edge_word;
logic [3:0]  body_bank_now, edge_bank_now, body_attr_now, edge_count_now;
logic [4:0]  edge_attr_now;
logic [1:0]  body_pen, edge_pen;

always_comb begin
    body_word      = body_start ? rom_body[draw_index] : body_shift;
    body_bank_now  = body_start ? cur.bank : body_bank;
    body_attr_now  = body_start ? cur.body_attr : body_attr;

    edge_word      = edge_start & cur.edge_pens ? rom_edge[draw_index] : edge_shift;
    edge_bank_now  = edge_start ? cur.bank : edge_bank;
    edge_attr_now  = edge_start ? cur.edge_attr : edge_attr;
    edge_count_now = edge_start ? (cur.is_edge ? 4'd8 : 4'd0) : edge_count;

    // The word's two halves are the two bits of the pens, the first pixel is in the highest bit
    body_pen = { body_word[15], body_word[7] };
    edge_pen = { edge_word[15], edge_word[7] };
end

always_ff @(posedge clk) begin
    if (load) begin
        fetch[load_index].body_start <= 3'd7 - load_body_place;
        fetch[load_index].edge_start <= 3'd7 - load_edge_place;
        fetch[load_index].bank       <= load_bank;
        fetch[load_index].body_attr  <= load_body_attr;
        fetch[load_index].edge_attr  <= load_edge_attr;
        fetch[load_index].is_edge    <= load_edge;
        fetch[load_index].edge_pens  <= load_edge_pens;
    end

    if (rom_body_wr) rom_body[rom_index] <= rom_data;
    if (rom_edge_wr) rom_edge[rom_index] <= rom_data;

    if (ce_pixel) begin
        body_shift <= { body_word[14:8], 1'b0, body_word[6:0], 1'b0 };
        edge_shift <= { edge_word[14:8], 1'b0, edge_word[6:0], 1'b0 };
        body_bank  <= body_bank_now;
        body_attr  <= body_attr_now;
        edge_bank  <= edge_bank_now;
        edge_attr  <= edge_attr_now;
        edge_count <= |edge_count_now ? edge_count_now - 4'd1 : 4'd0;

        if (|edge_count_now) begin
            drawn <= |edge_pen | edge_attr_now[4];
            prio  <= { edge_attr_now[3:2], 1'b0 };
            color <= { edge_bank_now, edge_attr_now[1:0], 2'b01, edge_pen };
        end else begin
            drawn <= 1;
            prio  <= { body_attr_now[3:2], 1'b1 };
            color <= { body_bank_now, body_attr_now[1:0], 2'b01, body_pen };
        end
    end
end

endmodule


module TC0150ROD #(parameter SS_IDX=-1) (
    input             clk,
    input             ce_pixel,

    input             reset,

    // CPU interface
    input             CSn,
    input      [11:0] A,
    input             RWn,
    input             UDSn,
    input             LDSn,
    input      [15:0] Din,
    output reg [15:0] Dout,
    output            DTACKn,

    // RAM interface
    output     [11:0] RA,
    input      [15:0] RDin,
    output     [15:0] RDout,
    output            RWELn,
    output            RWEHn,

    // ROM interface, for 4 words
    output reg [15:0] rom_address,
    input      [63:0] rom_data,
    output reg        rom_req,
    input             rom_ack,

    // Video interface, sync is active high. Everything in a line is counted from the start of HSYNC.
    // Pixel x, by the columns that MAME has for the screen, is at the output 66 pixels after the first
    // one with HSYNC, plus x.
    input             HSYNC,
    input             VSYNC,

    // RTB10 is 1 where there is no road, the rest is the lower 10 bits of the color. It is not known
    // what RTB11 is
    output     [10:0] RTB,

    ssbus_if.slave    ssbus
);

//////////////////////////////////
//// Position

reg [8:0] pixel;
reg [7:0] line;
reg       hsync_prev;

always_ff @(posedge clk) begin
    if (ce_pixel) begin
        hsync_prev <= HSYNC;
        if (HSYNC & ~hsync_prev) begin
            pixel <= 9'd0;
            line <= VSYNC ? 8'd0 : line + 8'd1;
        end else begin
            pixel <= pixel + 9'd1;
        end
    end
end

// Where in the pixel this is
reg [2:0] phase;
always_ff @(posedge clk) begin
    if (ce_pixel) phase <= 3'd0;
    else if (~&phase) phase <= phase + 3'd1;
end

//////////////////////////////////
//// RAM
//
// The words of a line are read in the order 3, 2, 1, 0. Word 3 is only read if the CPU does not need
// the RAM, otherwise the last one is kept.
//
//    word 0  15 background, 14:13 priority, 12:11 palette, 10:0 width of the left edge
//    word 1  the same for the right edge
//    word 2  14:13 priority, 12:11 palette, 10:0 X offset
//    word 3  15:12 color bank, 9:0 tile

wire       first_pixels = pixel < 9'd17;
wire       read_road = ~first_pixels & pixel[2];
wire [1:0] read_word = first_pixels ? 2'd3 : 2'd3 - pixel[1:0];

reg [15:0] ctrl;
reg [15:0] word0, word1, word2, word3[2];

wire [15:0] ss_ctrl;
wire        ss_ctrl_wr;
auto_save_adaptor #(.N_BITS(16), .SS_IDX(SS_IDX)) ctrl_ss(
    .clk, .ssbus, .bits_in(ctrl), .bits_out(ss_ctrl), .bits_wr(ss_ctrl_wr)
);

wire [1:0] page = read_road ? ctrl[11:10] : ctrl[9:8];

wire cpu_request = ~CSn & ~(UDSn & LDSn);
reg  cpu_slot;      // this pixel is for the CPU
reg  cpu_done;

// The left width is not read for the right half
assign RA = cpu_slot ? A : { page, line, read_word == 2'd0 && ~left ? 2'd3 : read_word };
assign RDout = Din;
assign RWELn = ~(cpu_slot & ~RWn & ~LDSn & phase == 3'd4);
assign RWEHn = ~(cpu_slot & ~RWn & ~UDSn & phase == 3'd4);

assign DTACKn = CSn ? 1'b0 : ~cpu_done;

// Of the pixel that comes next
wire [8:0] next_pixel = HSYNC & ~hsync_prev ? 9'd0 : pixel + 9'd1;
wire       next_is_slot = next_pixel < 9'd17 || next_pixel[1:0] == 2'd0;

always_ff @(posedge clk) begin
    if (~cpu_request) cpu_done <= 0;

    if (cpu_slot) begin
        if (phase == 3'd2) Dout <= RDin;
        if (phase == 3'd4 && ~RWn && &A) begin
            if (~UDSn) ctrl[15:8] <= Din[15:8];
            if (~LDSn) ctrl[7:0] <= Din[7:0];
        end
        if (phase == 3'd5 && cpu_request) cpu_done <= 1;
    end

    if (ce_pixel) begin
        cpu_slot <= next_is_slot & cpu_request & ~cpu_done;

        case (read_word)
            2'd0: word0 <= RDin;
            2'd1: word1 <= RDin;
            2'd2: word2 <= RDin;
            2'd3: if (~cpu_slot) word3[read_road] <= RDin;
        endcase
    end

    if (ss_ctrl_wr) ctrl <= ss_ctrl;

    if (reset) begin
        ctrl <= 16'd0;
        cpu_slot <= 0;
        cpu_done <= 0;
    end
end

//////////////////////////////////
//// Place on the road
//
// The fetch for road A starts at pixel 20, 28 and so on, that for road B at 24, 32... Each has the words
// that were read in the 3 pixels before it, and is for the pixel of the screen that is 45 before it.
//
// place is that of the pixel of the screen from the center of the road, in 11 bits: 000 and up is the
// right half, 7ff and down the left one.

wire [8:0] fetch_pixel = { 7'((pixel + 9'd3) >> 2), 2'b00 };    // of the next fetch, or this one
wire       road = ~fetch_pixel[2];
wire [5:0] fetch_number = 6'((fetch_pixel - 9'd20) >> 3);       // in the line, for each road

localparam bit [10:0] CENTER = 11'h619 - 11'h200 - 11'd45;

reg  [7:0] place_first[2];  // upper bits for control bit 14
wire [10:0] place_normal = word2[10:0] + CENTER + { 2'd0, fetch_pixel };
logic [10:0] place;

// Bits 14 and 15 are test modes of the counter's upper 8 bits, no game is known to use them
always_comb begin
    place = place_normal;
    if (ctrl[14]) begin
        if (fetch_number != 0) place[10:3] = place_first[road];
    end else if (ctrl[15]) begin
        place = place_normal - { 2'd0, fetch_number, 3'd0 } + 11'h020
              + (fetch_number[0] ? 11'h088 : 11'd0) + (fetch_number[1] ? 11'h100 : 11'd0)
              + (road ? 11'h040 : 11'd0);
    end
end

wire left = place[10];

// Place from where the body ends. In the left edge it is negative, in the right one positive.
wire [10:0] edge_place = left ? place + word0[10:0] : place - word1[10:0];
wire        is_edge = edge_place[10] == left;

wire [17:0] body_address = { word3[road][9:0], 1'b1, ~left, place[8:3] };
wire [17:0] edge_address = { word3[road][9:0], 1'b0, ~edge_place[10], edge_place[8:3] };

// Pixel 20, 24, 28... With 424 pixels the last one is 420
wire fetch_start = pixel >= 9'd20 && pixel[1:0] == 2'd0 && phase == 3'd0;

always_ff @(posedge clk) begin
    if (fetch_start && fetch_number == 0) place_first[road] <= place_normal[10:3];
end

//////////////////////////////////
//// ROM

// The last 4 words of each kind are kept, the next one that is needed is usually one of them
reg [63:0] rom_line[4];
reg [15:0] rom_line_address[4];
reg  [3:0] rom_line_valid;

// Four fetches, by { road, edge }. A road's fetches are 8 pixels apart
reg [17:0] want_address[4];
reg  [1:0] want_index[4];
reg  [3:0] want;

reg  [1:0] rom_ch;
reg        rom_busy;

wire [1:0] fetch_index = fetch_number[1:0];

logic [1:0] next_ch;
always_comb begin
    next_ch = 2'd0;
    for (int i = 0; i < 4; i = i + 1) begin
        // The older road first
        if (want[{ ~road, 1'b0 } ^ 2'(3 - i)]) next_ch = { ~road, 1'b0 } ^ 2'(3 - i);
    end
end

reg         word_wr;
reg  [1:0]  word_ch;
reg  [1:0]  word_index;
reg  [15:0] word_data;

always_ff @(posedge clk) begin
    word_wr <= 0;

    if (rom_busy) begin
        if (rom_req == rom_ack) begin
            rom_line[rom_ch] <= rom_data;
            rom_line_address[rom_ch] <= rom_address;
            rom_line_valid[rom_ch] <= 1;
            rom_busy <= 0;
        end
    end else if (|want) begin
        if (rom_line_valid[next_ch] && rom_line_address[next_ch] == want_address[next_ch][17:2]) begin
            word_wr <= 1;
            word_ch <= next_ch;
            word_index <= want_index[next_ch];
            word_data <= rom_line[next_ch][16 * want_address[next_ch][1:0] +: 16];
            want[next_ch] <= 0;
        end else begin
            rom_address <= want_address[next_ch][17:2];
            rom_ch <= next_ch;
            rom_req <= ~rom_req;
            rom_busy <= 1;
        end
    end

    if (fetch_start) begin
        want[{ road, 1'b0 }] <= 1;
        want[{ road, 1'b1 }] <= 1;
        want_address[{ road, 1'b0 }] <= body_address;
        want_address[{ road, 1'b1 }] <= edge_address;
        want_index[{ road, 1'b0 }] <= fetch_index;
        want_index[{ road, 1'b1 }] <= fetch_index;
    end

    if (reset) begin
        rom_line_valid <= 4'd0;
        want <= 4'd0;
    end
end

//////////////////////////////////
//// Drawing
//
// The 8 pixels of a fetch start 12 pixels after it

wire       drawn[2];
wire [2:0] prio[2];
wire [9:0] color[2];

genvar r;
generate
for (r = 0; r < 2; r = r + 1) begin: roads
    wire [8:0] draw_pixel = pixel - (r == 0 ? 9'd32 : 9'd36);

    tc0150rod_road draw(
        .clk, .ce_pixel,
        .load(fetch_start && road == r),
        .load_index(fetch_index),
        .load_body_place(place[2:0]),
        .load_edge_place(edge_place[2:0]),
        .load_bank(word3[r][15:12]),
        .load_body_attr(word2[14:11]),
        .load_edge_attr(left ? word0[15:11] : word1[15:11]),
        .load_edge(is_edge),
        .load_edge_pens(edge_place[9] == left),

        .rom_body_wr(word_wr && word_ch == { 1'(r), 1'b0 }),
        .rom_edge_wr(word_wr && word_ch == { 1'(r), 1'b1 }),
        .rom_index(word_index),
        .rom_data(word_data),

        .draw_index(draw_pixel[4:3]),
        .draw_pixel(draw_pixel[2:0]),

        .drawn(drawn[r]), .prio(prio[r]), .color(color[r])
    );
end
endgenerate

// Road B is in front if they are the same
wire show_b = drawn[1] & (~drawn[0] | prio[1] >= prio[0]);

assign RTB = { ~drawn[0] & ~drawn[1], show_b ? color[1] : color[0] };

endmodule
