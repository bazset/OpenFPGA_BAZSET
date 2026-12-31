// 424 x 262 pixels with 320 x 240 on the screen, a pixel is 8 clk. On an S.C.I. board HSYNC is 16 pixels
// and VSYNC 4 lines, 4 lines after the picture. Where HSYNC is was not measured against the picture.
// That is only 2.4 us, a TV expects 4.7. sync_fix makes the pulses longer, 6 us and 6 lines as in the F2 core.
module video_timing(
    input clk,
    input ce_13m,

    input lines_224,    // Without the first and last 8 lines
    input sync_fix,     // Sync for a consumer CRT, not the one of the board

    output ce_pixel,

    output reg [8:0] hcnt,
    output reg [8:0] vcnt,

    output reg hsync,
    output reg vsync,
    output reg hblank,
    output reg vblank
);

wire [8:0] H_START = 0;
wire [8:0] H_END = 424 - 1;
wire [8:0] HS_START = sync_fix ? 9'd340 : 9'd368;
wire [8:0] HS_END = sync_fix ? 9'd379 : 9'd383;
wire [8:0] HB_START = 320;
wire [8:0] HB_END = H_END;

wire [8:0] V_START = 0;
wire [8:0] V_END = 262 - 1;
wire [8:0] VS_START = 244;
wire [8:0] VS_END = sync_fix ? 9'd249 : 9'd247;
wire [8:0] VB_START = lines_224 ? 9'd232 : 9'd240;
wire [8:0] VB_END = 7;    // Only with 224 lines, it is V_END with 240

reg ce_div;

assign ce_pixel = ce_13m & ce_div;

always_ff @(posedge clk) begin
    if (ce_13m) ce_div <= ~ce_div;

    if (ce_pixel) begin
        hcnt <= hcnt + 1;
        if (hcnt == H_END) begin
            hcnt <= H_START;
            vcnt <= vcnt + 1;

            if (vcnt == V_END) begin
                vcnt <= V_START;
            end
        end

        hsync <= (hcnt >= HS_START && hcnt <= HS_END);
        hblank <= (hcnt >= HB_START && hcnt <= HB_END);
        vsync <= (vcnt >= VS_START && vcnt <= VS_END);
        vblank <= (vcnt >= VB_START || (lines_224 && vcnt <= VB_END));
    end
end

endmodule
