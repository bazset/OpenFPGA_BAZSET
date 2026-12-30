// Native 65.95 Hz -> 60 Hz (320x240 in 400x250 at 6 MHz). Triple frame buffer in the
// Pocket's async SRAM, 8 bpp (the gen1-3 palette is 3-3-2, so this is lossless).
// DEEP (build 2): the Ataxx-class palette is 4-4-4, so the low nibble of each pixel goes to
// PSRAM (cram0, async mode), four pixels per word, beside the 8 bpp in SRAM.
module pocket_retimer #(parameter bit DEEP = 1'b0) (
    input             clk,            // 48 MHz
    input             ce_in, hblank, vblank,
    input      [23:0] rgb_in,
    output reg        o_ce, o_de, o_hs, o_vs,
    output reg [23:0] o_rgb,
    output reg [16:0] sram_a,
    inout      [15:0] sram_dq,
    output reg        sram_oe_n, sram_we_n,
    output            sram_ub_n, sram_lb_n,
    inout      [15:0] cr_dq,
    output reg        cr_adv_n = 1'b1, cr_ce_n = 1'b1, cr_oe_n = 1'b1, cr_we_n = 1'b1
);
    assign sram_ub_n = 1'b0;
    assign sram_lb_n = 1'b0;
    function automatic [16:0] base(input [1:0] b);
        base = (b == 2'd0) ? 17'd0 : (b == 2'd1) ? 17'd38400 : 17'd76800;
    endfunction
    function automatic [1:0] third(input [1:0] a, input [1:0] b);
        third = (a != 2'd0 && b != 2'd0) ? 2'd0 : (a != 2'd1 && b != 2'd1) ? 2'd1 : 2'd2;
    endfunction

    reg [1:0] wr_buf = 0, done_buf = 1, rd_buf = 2;

    // output raster
    reg [2:0] div = 0;
    reg [8:0] ox = 0;
    reg [7:0] oy = 0;
    wire tick      = (div == 3'd7);
    wire out_start = tick && ox == 9'd399 && oy == 8'd239;   // first line of vertical blank
    wire [1:0] next_rd = out_start ? done_buf : rd_buf;

    // capture
    reg [8:0]  ix = 0;
    reg [7:0]  iy = 0;
    reg        hb_d = 0, vb_d = 0, line_had = 0;
    reg [7:0]  left;
    reg        w_req = 0;
    reg [16:0] w_addr;
    reg [15:0] w_data;
    wire [7:0] px = {rgb_in[23:21], rgb_in[15:13], rgb_in[7:6]};

    // prefetch: the word for output pixels x, x+1 is requested during x-2
    reg        r_req = 0;
    reg [16:0] r_addr;
    reg [15:0] r_word, r_next;
    reg [1:0]  ph = 0;
    reg        acc = 0, writing = 0;
    reg [15:0] dq_out;
    reg        dq_en = 0;
    assign sram_dq = dq_en ? dq_out : 16'hZZZZ;

    // ---- low nibbles in PSRAM: 8 clocks (166 ns) per access, at most one read and one write per 32 ----
    function automatic [15:0] nbase(input [1:0] b);
        nbase = (b == 2'd0) ? 16'd0 : (b == 2'd1) ? 16'd19200 : 16'd38400;
    endfunction
    wire [3:0]  pn = {rgb_in[20], rgb_in[12], rgb_in[5:4]};
    reg  [11:0] nleft;
    reg         nw_req = 0, nr_req = 0, nacc = 0, nwriting = 0;
    reg  [15:0] nw_addr, nw_data, nr_addr, n_word, n_next, cr_out;
    reg         cr_drv = 0;
    reg  [2:0]  nph = 0;
    assign cr_dq = cr_drv ? cr_out : 16'hZZZZ;
    wire [8:0]  nfx = (ox >= 9'd396) ? 9'd0 : ox + 9'd4;
    wire [7:0]  nfy = (ox >= 9'd396) ? ((oy == 8'd249) ? 8'd0 : oy + 8'd1) : oy;
    wire [3:0]  nib = !DEEP ? 4'd0 : n_word[4*ox[1:0] +: 4];

    wire line_vis = (oy < 8'd240);
    wire [8:0] fx = (ox == 9'd398) ? 9'd0 : ox + 9'd2;
    wire [7:0] fy = (ox == 9'd398) ? ((oy == 8'd249) ? 8'd0 : oy + 8'd1) : oy;
    wire [7:0] cur = ox[0] ? r_word[15:8] : r_word[7:0];

    always @(posedge clk) begin
        div  <= div + 3'd1;
        o_ce <= tick;

        // SRAM: 4 clocks (83 ns) per access. Requests set below win over the clears here.
        if (!acc) begin
            sram_we_n <= 1'b1;
            if (r_req) begin
                r_req <= 1'b0; writing <= 1'b0; acc <= 1'b1; ph <= 2'd0;
                sram_a <= r_addr; sram_oe_n <= 1'b0; dq_en <= 1'b0;
            end else if (w_req) begin
                w_req <= 1'b0; writing <= 1'b1; acc <= 1'b1; ph <= 2'd0;
                sram_a <= w_addr; sram_oe_n <= 1'b1; dq_en <= 1'b1; dq_out <= w_data;
            end else begin
                sram_oe_n <= 1'b1; dq_en <= 1'b0;
            end
        end else begin
            ph <= ph + 2'd1;
            if (ph == 2'd0 && writing) sram_we_n <= 1'b0;
            if (ph == 2'd2) begin
                if (writing) sram_we_n <= 1'b1; else r_next <= sram_dq;
                acc <= 1'b0;
            end
        end

        if (DEEP) begin
            if (!nacc) begin
                if (nr_req || nw_req) begin
                    nacc <= 1'b1; nph <= 3'd0; nwriting <= !nr_req;
                    cr_ce_n <= 1'b0; cr_adv_n <= 1'b0; cr_drv <= 1'b1;
                    cr_out <= nr_req ? nr_addr : nw_addr;
                    if (nr_req) nr_req <= 1'b0; else nw_req <= 1'b0;
                end
            end else begin
                nph <= nph + 3'd1;
                if (nph == 3'd0) cr_adv_n <= 1'b1;               // address latched
                if (nph == 3'd1) begin
                    if (nwriting) begin cr_out <= nw_data; cr_we_n <= 1'b0; end
                    else begin cr_drv <= 1'b0; cr_oe_n <= 1'b0; end
                end
                if (nph == 3'd5) begin
                    cr_we_n <= 1'b1; cr_oe_n <= 1'b1;
                    if (!nwriting) n_next <= cr_dq;
                end
                if (nph == 3'd6) begin cr_ce_n <= 1'b1; cr_drv <= 1'b0; end
                if (nph == 3'd7) nacc <= 1'b0;
            end
        end

        if (ce_in) begin
            hb_d <= hblank; vb_d <= vblank;
            if (!hblank && !vblank) begin
                line_had <= 1'b1;
                if (ix < 9'd320 && iy < 8'd240) begin
                    ix <= ix + 9'd1;
                    case (ix[1:0])
                        2'd0: nleft[3:0]  <= pn;
                        2'd1: nleft[7:4]  <= pn;
                        2'd2: nleft[11:8] <= pn;
                        default: if (DEEP) begin
                            nw_req  <= 1'b1;
                            nw_data <= {pn, nleft};
                            nw_addr <= nbase(wr_buf) + {2'd0, iy, 6'd0} + {4'd0, iy, 4'd0} + {9'd0, ix[8:2]};
                        end
                    endcase
                    if (!ix[0]) left <= px;
                    else begin
                        w_req  <= 1'b1;
                        w_data <= {px, left};
                        w_addr <= base(wr_buf) + {2'd0, iy, 7'd0} + {4'd0, iy, 5'd0} + {9'd0, ix[8:1]};
                    end
                end
            end
            if (hblank && !hb_d) begin
                ix <= 9'd0;
                if (line_had && iy < 8'd240) iy <= iy + 8'd1;
                line_had <= 1'b0;
            end
            if (vblank && !vb_d) begin
                iy <= 8'd0; line_had <= 1'b0;
                done_buf <= wr_buf;
                wr_buf   <= third(wr_buf, next_rd);
            end
        end
        if (out_start) rd_buf <= done_buf;

        if (tick) begin
            ox <= (ox == 9'd399) ? 9'd0 : ox + 9'd1;
            if (ox == 9'd399) oy <= (oy == 8'd249) ? 8'd0 : oy + 8'd1;
            o_de  <= line_vis && ox < 9'd320;
            o_rgb <= (line_vis && ox < 9'd320)
                     ? (DEEP ? {cur[7:5], nib[3], cur[7:5], nib[3], cur[4:2], nib[2], cur[4:2], nib[2], cur[1:0], nib[1:0], cur[1:0], nib[1:0]}
                             : {cur[7:5], cur[7:5], cur[7:6], cur[4:2], cur[4:2], cur[4:3], {4{cur[1:0]}}})
                     : 24'd0;
            o_hs  <= (ox == 9'd344);
            o_vs  <= (ox == 9'd0 && oy == 8'd243);
            if (DEEP) begin
                if (ox[1:0] == 2'd3) n_word <= n_next;
                if (ox[1:0] == 2'd0 && nfx < 9'd320 && nfy < 8'd240) begin
                    nr_req  <= 1'b1;
                    nr_addr <= nbase(rd_buf) + {2'd0, nfy, 6'd0} + {4'd0, nfy, 4'd0} + {9'd0, nfx[8:2]};
                end
            end
            if (ox[0]) r_word <= r_next;
            else if (fx < 9'd320 && fy < 8'd240) begin
                r_req  <= 1'b1;
                r_addr <= base(rd_buf) + {2'd0, fy, 7'd0} + {4'd0, fy, 5'd0} + {9'd0, fx[8:1]};
            end
        end
    end
endmodule
