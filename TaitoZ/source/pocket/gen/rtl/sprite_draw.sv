import system_consts::*;

// Draws the sprites that the TC0370MSO read, and shows them
//
// This does what the TC0300FLA, the TC0380BSH, the TC0270MOD and the ROMs and RAMs around them do on an
// S.C.I. board, but not with their timing: nothing outside can notice when a sprite is drawn, as long as it
// is there when the frame buffer is shown. The sprites wait in a FIFO, so this can be slower than the board
// for a while. The rules for which pixels are drawn were measured, see "Drawing a sprite" in
// docs/discoveries.md, and util/sprite_model.py is a model of them.
//
// Everything is in DDR:
//
//   OBJ_DATA_DDR_BASE   sprite graphics. 64 bits are a line of 16 pixels, 8 lines are a chunk
//   OBJ_MAP_DDR_BASE    sprite map ROM. 32 words for a sprite, the 4 x 8 chunks that it is made of
//   OBJ_ZOOM_DDR_BASE   0000: vertical zoom ROM (C09-16), 10000: and 10400: horizontal zoom PROMs (C09-17, C09-18)
//   OBJ_FB_DDR_BASE     two frame buffers of 512 x 256 pixels. 16 bits for a pixel: 15 is the priority,
//                       11-4 the color, 3-0 the pen, and pen 0 is no sprite

module sprite_draw #(parameter SS_IDX=-1) (
    input             clk,
    input             ce_pixel,
    input             reset,

    // From the TC0370MSO
    input             sprite_valid,
    input      [63:0] sprite_data,
    input       [6:0] sprite_lines,

    input             draw_buffer,  // The buffer that is drawn, the other one is shown
    input             clear,        // Clear the lines after they were read, because it is the last time

    input       [4:0] y_offset,     // How much higher than its Y a sprite is on the screen
    input             rom_4m,       // The graphics are 4MB, not 2MB

    output            idle,         // All of the sprites are drawn

    // Video
    input       [8:0] hcnt,
    input       [8:0] vcnt,
    output     [11:0] color,        // Bits 3-0 are 0 if there is no sprite
    output            behind,       // Priority bit

    ddr_if.to_host    ddr,

    ssbus_if.slave    ssbus
);

ddr_if ddr_show(), ddr_other(), ddr_draw(), ddr_ss();

ddr_mux ddr_mux1(.clk, .x(ddr), .a(ddr_show), .b(ddr_other));
ddr_mux ddr_mux2(.clk, .x(ddr_other), .a(ddr_draw), .b(ddr_ss));

wire cleared;       // The frame buffers were cleared after the reset

//////////////////////////////////
//// FIFO
//
// A list has 512 sprites, so it is only full if the drawing is a list behind

reg  [71:0] fifo[512];
reg  [71:0] fifo_q;
reg   [9:0] fifo_wr, fifo_rd;
wire        fifo_empty = fifo_wr == fifo_rd;
wire        fifo_full = fifo_wr[8:0] == fifo_rd[8:0] && fifo_wr[9] != fifo_rd[9];

always_ff @(posedge clk) begin
    if (sprite_valid & ~fifo_full) begin
        fifo[fifo_wr[8:0]] <= { draw_buffer, sprite_lines, sprite_data };
        fifo_wr <= fifo_wr + 10'd1;
    end
    fifo_q <= fifo[fifo_rd[8:0]];
    if (reset) fifo_wr <= 10'd0;
end

//////////////////////////////////
//// DRAWING

typedef enum bit [3:0] {
    ST_IDLE,
    ST_POP,
    ST_CHECK,
    ST_READ,            // A burst, then next_state
    ST_READ_DATA,
    ST_ZOOM2,
    ST_ZOOM_V,
    ST_MAP,
    ST_LINE,            // Decide what the next line needs
    ST_GFX,             // Read a chunk
    ST_SLICES,          // Put the pixels in the line buffer
    ST_SLICES_END,
    ST_WRITE,           // Write it to the frame buffer
    ST_WRITE_DATA,
    ST_NEXT_LINE
} state_t;

state_t state, next_state;

// The sprite
wire [63:0] sp = fifo_q[63:0];
reg         buffer;
reg   [6:0] lines_left;
reg   [8:0] x, y;
reg   [6:0] zoom_x, zoom_y;
reg   [7:0] sprite_color;
reg         priority_bit;
reg         flip_x, flip_y;
reg  [12:0] tile;

// What was read for it. The zoom is kept, often the next sprite has the same one
typedef enum bit [2:0] { DEST_COUNT, DEST_SKIP, DEST_ZOOM_V, DEST_MAP, DEST_GFX } dest_t;
dest_t      dest;
reg   [3:0] slice_count[8], slice_skip[8];  // For a slice of 8 pixels: how much X moves, and 8 - the pixels drawn
reg  [63:0] zoom_v[8];
reg  [63:0] map[8];
reg  [63:0] gfx[32];                        // 4 chunks beside each other
reg   [7:0] cached_zoom_x, cached_zoom_y;   // The top bit is 1 if there is nothing
reg         cached_flip_y;
reg         gfx_valid;
reg   [2:0] gfx_row;
reg   [1:0] gfx_col;
reg   [3:0] beat;

// A line of it. Position 63 is the last line of the sprite, which is always at the same Y
reg   [5:0] position;
wire  [7:0] source = zoom_v[position[5:3]][position[2:0] * 8 +: 8];
wire  [8:0] screen_line = y - { 4'd0, y_offset } + { 3'd0, position };
wire        no_line = source == 8'hff || screen_line >= 9'd240;
wire        half_size = zoom_x[6];          // 32 pixels wide: 4 slices, not 8

reg   [2:0] slice;
reg   [6:0] offset;                         // Pixels from the X of the word that the sprite starts in
wire  [1:0] chunk_col = gfx_col ^ {2{flip_x}};
wire [15:0] chunk = map[source[5:3]][chunk_col * 16 +: 16];
wire [15:0] chunk_masked = { chunk[15] & rom_4m, chunk[14:0] };

// The 8 pixels of a slice, from left to right on the screen
wire  [2:0] slice_flipped = slice ^ {3{flip_x}};
wire [63:0] gfx_q = gfx[{ slice_flipped[2:1], source[2:0] }];

logic [3:0] pixels[8];
always_comb begin
    for (int i = 0; i < 8; i = i + 1) begin
        bit [3:0] b;
        b = ~{ slice_flipped[0], 3'(i) ^ {3{flip_x}} };
        pixels[i] = { gfx_q[{ 2'd0, b }], gfx_q[{ 2'd1, b }], gfx_q[{ 2'd2, b }], gfx_q[{ 2'd3, b }] };
    end
end

// The zoom PROMs have the number of pixels for each slice, and which ones these are is fixed. For 64 x 64
// the slices are 4 further in the PROMs
wire  [2:0] slice_prom = { slice[2] ^ ~half_size, slice[1:0] };
wire  [3:0] draw_count = 4'd8 - slice_skip[slice_prom];

logic [3:0] drawn[8];
always_comb begin
    for (int i = 0; i < 8; i = i + 1) drawn[i] = 4'd0;
    case (draw_count)
        4'd0: ;
        4'd1: drawn[0] = pixels[2];
        4'd2: begin drawn[0] = pixels[2]; drawn[1] = pixels[6]; end
        4'd3: begin drawn[0] = pixels[0]; drawn[1] = pixels[2]; drawn[2] = pixels[6]; end
        4'd4: for (int i = 0; i < 4; i = i + 1) drawn[i] = pixels[i * 2];
        4'd5: begin drawn[0] = pixels[0]; drawn[1] = pixels[2]; drawn[2] = pixels[3]; drawn[3] = pixels[4]; drawn[4] = pixels[6]; end
        4'd6: begin drawn[0] = pixels[0]; drawn[1] = pixels[2]; drawn[2] = pixels[3]; drawn[3] = pixels[4]; drawn[4] = pixels[6]; drawn[5] = pixels[7]; end
        4'd7: begin for (int i = 0; i < 5; i = i + 1) drawn[i] = pixels[i]; drawn[5] = pixels[6]; drawn[6] = pixels[7]; end
        default: for (int i = 0; i < 8; i = i + 1) drawn[i] = pixels[i];
    endcase
end

// The line buffer, 8 pixels in a word. A slice goes to one or two words
reg   [3:0] slice_pixels[8];
reg   [6:0] slice_offset;
reg         slice_valid;

reg   [3:0] line_pen[8][16];
reg   [7:0] line_used[16];

always_ff @(posedge clk) begin
    if (slice_valid) begin
        for (int i = 0; i < 8; i = i + 1) begin
            bit [6:0] at;
            bit [2:0] n;
            // Pixel n of the slice is the one that is at i in its word
            n = 3'(i) - slice_offset[2:0];
            at = slice_offset + { 4'd0, n };
            if (slice_pixels[n] != 4'd0) begin
                line_pen[i][at[6:3]] <= slice_pixels[n];
                line_used[at[6:3]][i] <= 1;
            end
        end
    end
    if (state == ST_LINE) begin
        for (int i = 0; i < 16; i = i + 1) line_used[i] <= 8'd0;
    end
end

// The words that are on the screen and have a pixel. They are always one after the other, because the
// other part of the frame buffer is larger than a sprite
logic [3:0] first_word, last_word;
logic       any_word;
always_comb begin
    first_word = 4'd0;
    last_word = 4'd0;
    any_word = 0;
    for (int i = 0; i < 9; i = i + 1) begin
        bit [5:0] column;
        column = x[8:3] + 6'(i);
        if (|line_used[i] && column < 6'd40) begin
            if (~any_word) first_word = 4'(i);
            last_word = 4'(i);
            any_word = 1;
        end
    end
end

reg   [4:0] write_half;     // Half of a word of 8 pixels, one word of the DDR
reg   [4:0] write_last;

// What the next write is
wire  [4:0] write_next = state == ST_WRITE ? { first_word, 1'b0 } : write_half + 5'd1;

logic [63:0] write_data;
logic  [7:0] write_enable;
always_comb begin
    for (int i = 0; i < 4; i = i + 1) begin
        write_data[i * 16 +: 16] = { priority_bit, 3'd0, sprite_color, line_pen[{ write_next[0], 2'(i) }][write_next[4:1]] };
        write_enable[i * 2 +: 2] = {2{line_used[write_next[4:1]][{ write_next[0], 2'(i) }]}};
    end
end

wire  [5:0] first_column = x[8:3] + { 2'd0, first_word };

assign idle = state == ST_IDLE & fifo_empty & cleared;

// All of the words of a DDR access have to be transferred. If a write stops before that then the DDR port hangs
// until the MiSTer is rebooted, also for other cores. So a reset waits for the end of an access.
reg  draw_reset;
wire draw_access = state == ST_READ_DATA || state == ST_WRITE_DATA;

always_ff @(posedge clk) begin
    slice_valid <= 0;

    case (state)
        ST_IDLE: begin
            ddr_draw.acquire <= 0;
            if (~fifo_empty & cleared) state <= ST_POP;
        end

        ST_POP: begin
            // fifo_q is right from here on
            fifo_rd <= fifo_rd + 10'd1;
            { buffer, lines_left } <= fifo_q[71:64];
            y            <= sp[8:0];
            zoom_y       <= sp[15:9];
            zoom_x       <= sp[22:16];
            sprite_color <= sp[30:23];
            priority_bit <= sp[31];
            x            <= sp[40:32];
            flip_x       <= sp[46];
            flip_y       <= sp[47];
            tile         <= sp[60:48];
            position     <= 6'd63;
            gfx_valid    <= 0;
            state <= ST_CHECK;
        end

        ST_CHECK: begin
            // Nothing of it is on the screen if it starts right of it and does not reach column 512, which is
            // column 0, or if all of its lines are below it. screen_line is the last one here
            if ((x >= 9'd320 && x < 9'd449) || (screen_line >= 9'd240 && screen_line >= 9'd239 + { 2'd0, lines_left })) begin
                state <= ST_IDLE;
            end else if (cached_zoom_x == { 1'b0, zoom_x }) begin
                state <= ST_ZOOM_V;
            end else begin
                cached_zoom_x <= { 1'b0, zoom_x };
                ddr_draw.addr <= OBJ_ZOOM_DDR_BASE + { 16'd1, 6'd0, zoom_x, 3'd0 };
                ddr_draw.burstcnt <= 8'd1;
                dest <= DEST_COUNT;
                next_state <= ST_ZOOM2;
                state <= ST_READ;
            end
        end

        ST_ZOOM2: begin
            ddr_draw.addr <= OBJ_ZOOM_DDR_BASE + { 16'd1, 6'd1, zoom_x, 3'd0 };
            ddr_draw.burstcnt <= 8'd1;
            dest <= DEST_SKIP;
            next_state <= ST_ZOOM_V;
            state <= ST_READ;
        end

        ST_ZOOM_V: begin
            cached_zoom_y <= { 1'b0, zoom_y };
            cached_flip_y <= flip_y;
            ddr_draw.addr <= OBJ_ZOOM_DDR_BASE + { 18'd0, flip_y, zoom_y, 6'd0 };
            ddr_draw.burstcnt <= 8'd8;
            dest <= DEST_ZOOM_V;
            next_state <= ST_MAP;
            state <= cached_zoom_y == { 1'b0, zoom_y } && cached_flip_y == flip_y ? ST_MAP : ST_READ;
        end

        ST_MAP: begin
            ddr_draw.addr <= OBJ_MAP_DDR_BASE + { 13'd0, tile, 6'd0 };
            ddr_draw.burstcnt <= 8'd8;
            dest <= DEST_MAP;
            next_state <= ST_LINE;
            state <= ST_READ;
        end

        ST_READ: begin
            ddr_draw.acquire <= 1;
            ddr_draw.read <= 1;
            beat <= 4'd0;
            state <= ST_READ_DATA;
        end

        ST_READ_DATA: begin
            if (~ddr_draw.busy) ddr_draw.read <= 0;
            if (ddr_draw.rdata_ready) begin
                beat <= beat + 4'd1;
                case (dest)
                    DEST_COUNT:  for (int i = 0; i < 8; i = i + 1) slice_count[i] <= ddr_draw.rdata[i * 8 +: 4];
                    DEST_SKIP:   for (int i = 0; i < 8; i = i + 1) slice_skip[i] <= ddr_draw.rdata[i * 8 +: 4];
                    DEST_ZOOM_V: zoom_v[beat[2:0]] <= ddr_draw.rdata;
                    DEST_MAP:    map[beat[2:0]] <= ddr_draw.rdata;
                    default:     gfx[{ chunk_col, beat[2:0] }] <= ddr_draw.rdata;
                endcase
                if (beat + 4'd1 == ddr_draw.burstcnt[3:0]) begin
                    ddr_draw.acquire <= 0;
                    if (dest == DEST_GFX) gfx_col <= gfx_col + 2'd1;
                    state <= next_state;
                end
            end
        end

        ST_LINE: begin
            slice <= 3'd0;
            offset <= { 4'd0, x[2:0] };
            gfx_col <= 2'd0;
            if (lines_left == 7'd0) state <= ST_IDLE;
            else if (no_line) state <= ST_NEXT_LINE;
            else if (gfx_valid && gfx_row == source[5:3]) state <= ST_SLICES;
            else begin
                gfx_valid <= 1;
                gfx_row <= source[5:3];
                state <= ST_GFX;
            end
        end

        ST_GFX: begin
            ddr_draw.addr <= OBJ_DATA_DDR_BASE + { 10'd0, chunk_masked, 6'd0 };
            ddr_draw.burstcnt <= 8'd8;
            dest <= DEST_GFX;
            next_state <= gfx_col == (half_size ? 2'd1 : 2'd3) ? ST_SLICES : ST_GFX;
            state <= ST_READ;
        end

        ST_SLICES: begin
            slice_valid <= 1;
            slice_offset <= offset;
            slice_pixels <= drawn;
            offset <= offset + { 3'd0, slice_count[slice_prom] };
            slice <= slice + 3'd1;
            if (slice == (half_size ? 3'd3 : 3'd7)) state <= ST_SLICES_END;
        end

        // The last slice gets to the line buffer
        ST_SLICES_END: if (~slice_valid) state <= ST_WRITE;

        ST_WRITE: begin
            write_half <= write_next;
            write_last <= { last_word, 1'b1 };
            if (~any_word) state <= ST_NEXT_LINE;
            else begin
                ddr_draw.acquire <= 1;
                ddr_draw.write <= 1;
                ddr_draw.addr <= OBJ_FB_DDR_BASE + { 13'd0, buffer, screen_line[7:0], first_column, 4'd0 };
                ddr_draw.burstcnt <= { 3'd0, last_word - first_word + 4'd1, 1'b0 };
                ddr_draw.wdata <= write_data;
                ddr_draw.byteenable <= write_enable;
                state <= ST_WRITE_DATA;
            end
        end

        ST_WRITE_DATA: if (~ddr_draw.busy) begin
            write_half <= write_next;
            ddr_draw.wdata <= write_data;
            ddr_draw.byteenable <= write_enable;
            if (write_half == write_last) begin
                ddr_draw.write <= 0;
                ddr_draw.acquire <= 0;
                state <= ST_NEXT_LINE;
            end
        end

        ST_NEXT_LINE: begin
            position <= position - 6'd1;
            lines_left <= lines_left - 7'd1;
            state <= ST_LINE;
        end

        default: state <= ST_IDLE;
    endcase

    draw_reset <= (reset | draw_reset) & draw_access;
    if ((reset | draw_reset) & ~draw_access) begin
        state <= ST_IDLE;
        fifo_rd <= 10'd0;
        cached_zoom_x <= 8'h80;
        cached_zoom_y <= 8'h80;
        ddr_draw.acquire <= 0;
        ddr_draw.read <= 0;
        ddr_draw.write <= 0;
    end
end

//////////////////////////////////
//// VIDEO
//
// While a line is shown the next one is read, and then cleared if this frame is the last one that shows it.
// After a reset both of the buffers are cleared.

typedef enum bit [2:0] {
    SHOW_CLEAR_ALL,
    SHOW_IDLE,
    SHOW_READ,
    SHOW_READ_DATA,
    SHOW_CLEAR,
    SHOW_CLEAR_DATA
} show_state_t;

show_state_t show_state;

localparam bit [7:0] WORDS = 8'd80;     // 320 pixels

reg   [8:0] clear_line;     // The buffer and the line. For SHOW_CLEAR_ALL
reg         clear_all;
reg   [7:0] show_line;
reg   [7:0] show_word;
reg         line_write;
reg   [7:0] line_write_addr;
reg  [63:0] line_write_data;
wire [63:0] line_q;

wire  [8:0] next_line = vcnt == 9'd261 ? 9'd0 : vcnt + 9'd1;

assign cleared = ~clear_all;

reg  show_reset;
wire show_access = show_state == SHOW_READ_DATA || show_state == SHOW_CLEAR_DATA;

// Column 0 is at hcnt 3, that is where the board has it beside the text and the road
wire  [8:0] show_column = hcnt - 9'd3;

dualport_ram_unreg #(.WIDTH(64), .WIDTHAD(8)) line_buffer(
    .clock_a(clk),
    .wren_a(line_write),
    .address_a(line_write_addr),
    .data_a(line_write_data),
    .q_a(),

    .clock_b(clk),
    .wren_b(1'b0),
    .address_b({ vcnt[0], show_column[8:2] }),
    .data_b(64'd0),
    .q_b(line_q)
);

wire [15:0] shown = line_q[show_column[1:0] * 16 +: 16];

assign color = shown[3:0] == 4'd0 ? 12'd0 : shown[11:0];
assign behind = shown[15];

always_ff @(posedge clk) begin
    line_write <= 0;
    ddr_show.byteenable <= 8'hff;

    case (show_state)
        SHOW_CLEAR_ALL: begin
            ddr_show.addr <= OBJ_FB_DDR_BASE + { 13'd0, clear_line, 10'd0 };
            ddr_show.burstcnt <= 8'd128;
            show_word <= 8'd1;
            ddr_show.acquire <= 1;
            ddr_show.write <= 1;
            show_state <= SHOW_CLEAR_DATA;
        end

        SHOW_IDLE: begin
            if (ce_pixel && hcnt == 9'd0 && next_line < 9'd240) begin
                show_line <= next_line[7:0];
                show_state <= SHOW_READ;
            end
        end

        SHOW_READ: begin
            ddr_show.addr <= OBJ_FB_DDR_BASE + { 13'd0, ~draw_buffer, show_line, 10'd0 };
            ddr_show.burstcnt <= WORDS;
            show_word <= 8'd0;
            ddr_show.acquire <= 1;
            ddr_show.read <= 1;
            show_state <= SHOW_READ_DATA;
        end

        SHOW_READ_DATA: begin
            if (~ddr_show.busy) ddr_show.read <= 0;
            if (ddr_show.rdata_ready) begin
                line_write <= 1;
                line_write_addr <= { show_line[0], show_word[6:0] };
                line_write_data <= ddr_show.rdata;
                show_word <= show_word + 8'd1;
                if (show_word == WORDS - 8'd1) begin
                    ddr_show.acquire <= 0;
                    show_state <= clear ? SHOW_CLEAR : SHOW_IDLE;
                end
            end
        end

        SHOW_CLEAR: begin
            show_word <= 8'd1;
            ddr_show.acquire <= 1;
            ddr_show.write <= 1;
            show_state <= SHOW_CLEAR_DATA;
        end

        SHOW_CLEAR_DATA: if (~ddr_show.busy) begin
            show_word <= show_word + 8'd1;
            if (show_word == ddr_show.burstcnt) begin
                ddr_show.write <= 0;
                ddr_show.acquire <= 0;
                clear_line <= clear_line + 9'd1;
                if (&clear_line) clear_all <= 0;
                show_state <= clear_all & ~&clear_line ? SHOW_CLEAR_ALL : SHOW_IDLE;
            end
        end

        default: show_state <= SHOW_IDLE;
    endcase

    show_reset <= (reset | show_reset) & show_access;
    if ((reset | show_reset) & ~show_access) begin
        show_state <= SHOW_CLEAR_ALL;
        clear_all <= 1;
        clear_line <= 9'd0;
        ddr_show.acquire <= 0;
        ddr_show.read <= 0;
        ddr_show.write <= 0;
    end
end

assign ddr_show.wdata = 64'd0;

//////////////////////////////////
//// SAVE STATES
//
// The frame buffers are saved, because the next pictures show what was already drawn

typedef enum bit [1:0] { SS_IDLE, SS_READ, SS_WRITE, SS_END } ss_state_t;
ss_state_t ss_state;

reg  ss_reset;
wire ss_access = ss_state == SS_READ || ss_state == SS_WRITE;

assign ddr_ss.byteenable = 8'hff;
assign ddr_ss.burstcnt = 8'd1;

always_ff @(posedge clk) begin
    ssbus.setup(SS_IDX, 32'd65536, 3);

    case (ss_state)
        SS_IDLE: if (ssbus.access(SS_IDX)) begin
            ddr_ss.addr <= OBJ_FB_DDR_BASE + { 13'd0, ssbus.addr[15:0], 3'd0 };
            ddr_ss.wdata <= ssbus.data;
            ddr_ss.acquire <= 1;
            ddr_ss.read <= ssbus.read;
            ddr_ss.write <= ssbus.write;
            ss_state <= ssbus.read ? SS_READ : SS_WRITE;
        end

        SS_READ: begin
            if (~ddr_ss.busy) ddr_ss.read <= 0;
            if (ddr_ss.rdata_ready) begin
                ssbus.read_response(SS_IDX, ddr_ss.rdata);
                ddr_ss.acquire <= 0;
                ss_state <= SS_END;
            end
        end

        SS_WRITE: if (~ddr_ss.busy) begin
            ssbus.write_ack(SS_IDX);
            ddr_ss.write <= 0;
            ddr_ss.acquire <= 0;
            ss_state <= SS_END;
        end

        SS_END: if (~ssbus.read & ~ssbus.write) ss_state <= SS_IDLE;
    endcase

    ss_reset <= (reset | ss_reset) & ss_access;
    if ((reset | ss_reset) & ~ss_access) begin
        ss_state <= SS_IDLE;
        ddr_ss.acquire <= 0;
        ddr_ss.read <= 0;
        ddr_ss.write <= 0;
    end
end

endmodule
