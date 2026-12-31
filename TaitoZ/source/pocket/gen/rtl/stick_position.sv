// Position of an analog stick for a game that takes it as the place of the sight. The stick of a gamepad has the
// position itself. With the directions of a D-pad or keyboard it moves, and stays where it is after that.
module stick_position(
    input             clk,
    input             reset,
    input             frame,        // Once per frame

    input             right, left, down, up,
    input  signed [7:0] stick_x,      // Positive is right
    input  signed [7:0] stick_y,      // Positive is down

    output      [7:0] x,            // 80 is the center, and larger values are left as the picture is mirrored
    output      [7:0] y             // and down
);

// One step of the position is 3 pixels across and 2.5 down, and the game moves the sight about 2 pixels per frame
// to it (in MAME, with the default of its speed switch). These steps in 3 of 4 frames are as fast.
localparam bit signed [9:0] STEP = 10'sd1;

// Where the sight is at the edge of the screen
localparam bit signed [9:0] X_EDGE = 10'sd53, Y_EDGE = 10'sd48;

function automatic bit signed [9:0] limit(input signed [9:0] value, input signed [9:0] edge_value);
    return value < -edge_value ? -edge_value : value > edge_value ? edge_value : value;
endfunction

reg signed [9:0] moved_x, moved_y;
reg [1:0] frame_count;

// A stick can also be reported as directions, they do nothing while it is not in its center
wire stick_used = stick_x != 8'sd0 || stick_y != 8'sd0;

always_ff @(posedge clk) begin
    if (frame) begin
        frame_count <= frame_count + 2'd1;
        if (frame_count != 2'd0) begin
            moved_x <= limit(moved_x + (right ? STEP : 10'sd0) - (left ? STEP : 10'sd0), X_EDGE);
            moved_y <= limit(moved_y + (down ? STEP : 10'sd0) - (up ? STEP : 10'sd0), Y_EDGE);
        end
    end
    if (reset | stick_used) begin
        moved_x <= 10'sd0;
        moved_y <= 10'sd0;
    end
    if (reset) frame_count <= 2'd0;
end

// Half of the value, so the stick has to go most of its way to get to the edge
wire signed [9:0] sum_x = stick_used ? 10'(stick_x >>> 1) : moved_x;
wire signed [9:0] sum_y = stick_used ? 10'(stick_y >>> 1) : moved_y;

assign x = 8'h80 - sum_x[7:0];
assign y = 8'h80 + sum_y[7:0];

endmodule
