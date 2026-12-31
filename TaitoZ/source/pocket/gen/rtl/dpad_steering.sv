// Position of a steering wheel that is turned with two buttons. It turns at a constant rate while one of them is
// held, up to the end, and returns to the center at the same rate after that. The other direction starts from the
// center at once.
module dpad_steering(
    input             clk,
    input             reset,
    input             frame,        // Once per frame

    input             left, right,
    input       [2:0] sensitivity,  // The option of the OSD. It is the rate here, the end is always the same
    input             invert,

    output signed [7:0] position    // Positive is right
);

// Everything in here is in quarters of a step of the position
localparam bit signed [9:0] END = 10'sd256;     // 40

reg signed [9:0] value;
reg signed [9:0] rate;

always_comb begin
    unique case (sensitivity)
        3'b000: rate = 10'sd32;     // 100%, 8 frames to the end
        3'b001: rate = 10'sd16;     // 50%
        3'b010: rate = 10'sd8;      // 25%
        3'b011: rate = 10'sd4;      // 12%
        3'b100: rate = 10'sd2;      // 6%
        3'b101: rate = END;         // 200%, at once
        3'b110: rate = 10'sd48;     // 150%
        3'b111: rate = 10'sd40;     // 125%
    endcase
end

// Both at once are as none
wire signed [9:0] target = (left == right) ? 10'sd0 : (right ^ invert) ? END : -END;

// Where the step of this frame starts
wire signed [9:0] from = ((value > 0 && target < 0) || (value < 0 && target > 0)) ? 10'sd0 : value;

always_ff @(posedge clk) begin
    if (frame) begin
        if (from < target)
            value <= (target - from < rate) ? target : from + rate;
        else
            value <= (from - target < rate) ? target : from - rate;
    end
    if (reset) value <= 10'sd0;
end

assign position = value[9:2];

endmodule
