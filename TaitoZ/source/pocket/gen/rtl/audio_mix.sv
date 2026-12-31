// Filters the two channels of the YM2610 and adds the PSG, which has only one, to both of them.
module audio_mix(
    input clk,
    input reset,

    input               fm_sample,
    input signed [15:0] fm_left,
    input signed [15:0] fm_right,
    input        [ 9:0] psg,

    // Of a TC0060DCA: left channel to the right, left to the left, right to the right, right to the left
    input               use_volume,
    input               volume_low_gain,
    input        [ 7:0] volume[4],

    output reg signed [15:0] output_left,
    output reg signed [15:0] output_right
);

// 2mhz, 4mhz
wire ce_2x, ce;
jtframe_frac_cen #(2) mix_cen
(
    .clk(clk),
    .cen_in(1),
    .n(10'd35),
    .m(10'd467),
    .cen({ce, ce_2x}),
    .cenb()
);


reg [15:0] stage1_in_l, stage1_in_r;
wire [15:0] stage1_out_l, stage1_out_r;
reg [15:0] stage2_in_l, stage2_in_r;
wire [15:0] stage2_out_l, stage2_out_r;

IIR_filter #( .use_params(1), .stereo(1),
    .coeff_x(0.00202671686372780935),
    .coeff_x0(2), .coeff_x1(1), .coeff_x2(0),
    .coeff_y0(-1.96768012268835534861), .coeff_y1(0.97027297798961131825), .coeff_y2(0.00000000000000000000)
    ) pre_filter (
    .clk(clk),
    .reset(reset),

    .ce(ce_2x),
    .sample_ce(ce),

    .cx(), .cx0(), .cx1(), .cx2(), .cy0(), .cy1(), .cy2(),

    .input_l(stage1_in_l),
    .input_r(stage1_in_r),
    .output_l(stage1_out_l),
    .output_r(stage1_out_r)
);

IIR_filter #( .use_params(1), .stereo(1),
    .coeff_x(0.00015337009365802624),
    .coeff_x0(2), .coeff_x1(1), .coeff_x2(0),
    .coeff_y0(-1.99065970687776427894), .coeff_y1(0.99082479882215979128), .coeff_y2(0.00000000000000000000)
    ) main_filter (
    .clk(clk),
    .reset(reset),

    .ce(ce_2x),
    .sample_ce(ce),

    .cx(), .cx0(), .cx1(), .cx2(), .cy0(), .cy1(), .cy2(),

    .input_l(stage2_in_l),
    .input_r(stage2_in_r),
    .output_l(stage2_out_l),
    .output_r(stage2_out_r)
);


reg signed [15:0] fm_left_final, fm_right_final;

// 6 times the FM and ADPCM, with that the loudest parts of S.C.I. are at about 2/3 of the range
function automatic bit signed [15:0] mix(input signed [15:0] fm, input [9:0] psg_in);
    bit signed [19:0] sum;
    sum = 20'(fm) * 20'sd6 + 20'(signed'({ 1'b0, psg_in, 6'd0 }));
    return sum > 20'sd32767 ? 16'sh7fff : sum < -20'sd32768 ? 16'sh8000 : sum[15:0];
endfunction

// About as loud as MAME. The joystick version of Battle Shark gets close to the limits with that. Double Axle and
// Racing Beat set the volume higher than Battle Shark, they need the low gain.
function automatic bit signed [15:0] pan(input signed [15:0] fm_a, input signed [15:0] fm_b, input [7:0] volume_a, input [7:0] volume_b,
                                         input [9:0] psg_in, input low_gain);
    bit signed [27:0] sum;
    sum = 28'(fm_a) * 28'(signed'({ 1'b0, volume_a })) + 28'(fm_b) * 28'(signed'({ 1'b0, volume_b }));
    sum = low_gain ? sum >>> 3 : (sum + (sum <<< 1)) >>> 4;
    sum = sum + 28'(signed'({ 2'b0, psg_in, 4'd0 })) + 28'(signed'({ 3'b0, psg_in, 3'd0 }));
    return sum > 28'sd32767 ? 16'sh7fff : sum < -28'sd32768 ? 16'sh8000 : sum[15:0];
endfunction

always @(posedge clk) begin
    if (ce) begin
        stage1_in_l <= fm_left;
        stage1_in_r <= fm_right;

        stage2_in_l <= stage1_out_l;
        stage2_in_r <= stage1_out_r;

        fm_left_final <= stage2_out_l;
        fm_right_final <= stage2_out_r;

        output_left <= use_volume ? pan(fm_left_final, fm_right_final, volume[1], volume[3], psg, volume_low_gain) : mix(fm_left_final, psg);
        output_right <= use_volume ? pan(fm_left_final, fm_right_final, volume[0], volume[2], psg, volume_low_gain) : mix(fm_right_final, psg);
    end
end

endmodule



