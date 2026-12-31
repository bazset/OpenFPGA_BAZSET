// TC0170ABT, shared RAM arbiter
//
// Connects two 68000s to one pair of 6264s. Each bus cycle is arbitrated separately and a CPU waits
// for its DTACK while the other one is using the RAM. The timing was measured on an S.C.I. board and
// this follows it to the clock, see docs/discoveries.md.
//
// Both CPUs have to use the same clock enables as this module: ce_cpu is the rising edge of the
// 68000's clock (enPhi1) and ce_cpu_180 is the falling edge (enPhi2).
//
// - The selects are sampled on the falling edge. If both are low then the main CPU goes first.
// - DTACK goes low on the second rising edge after that, and the write enable on the third.
// - The RAM belongs to that CPU until its select is high on a falling edge. The other CPU can be
//   given the RAM on that same edge.
//
// On the board a main CPU access has 1 wait state when it does not have to wait for the sub CPU, but
// the sub CPU has 2. This chip gives both of them the same timing, the DTACK of the sub CPU just gets
// there too late to be sampled. sub_dtack_late adds that clock. On a Double Axle board both have 1.
//
// DTACK is low when the CPU is not selected, like for the other chips in this core, so that they can
// be ORed together. On the real chip it is high then.

module TC0170ABT #(
    parameter WIDTHAD = 13  // The chip has 13
) (
    input             clk,
    input             ce_cpu,
    input             ce_cpu_180,

    input             sub_dtack_late,

    // Main CPU
    input             MCSn,     // Pin 94
    input      [WIDTHAD-1:0] MA,
    input      [15:0] MDin,
    output     [15:0] MDout,
    input             MRWn,
    input             MUDSn,
    input             MLDSn,
    output            MDTACKn,  // Pin 90

    // Sub CPU
    input             SCSn,     // Pin 95
    input      [WIDTHAD-1:0] SA,
    input      [15:0] SDin,
    output     [15:0] SDout,
    input             SRWn,
    input             SUDSn,
    input             SLDSn,
    output            SDTACKn,  // Pin 18

    // RAM interface. The RAM is synchronous to clk, RDin is valid one clk after RA
    output     [WIDTHAD-1:0] RA,
    input      [15:0] RDin,
    output     [15:0] RDout,
    output            RWELn,
    output            RWEHn
);

reg       busy = 0;
reg       sub = 0;    // The sub CPU has the RAM
reg [2:0] phase = 0;  // Rising edges since the RAM was given to a CPU

wire cs_n = sub ? SCSn : MCSn;

always_ff @(posedge clk) begin
    if (ce_cpu_180) begin
        if (~busy | cs_n) begin
            busy <= ~MCSn | ~SCSn;
            sub <= MCSn & ~SCSn;
            phase <= 0;
        end
    end else if (ce_cpu) begin
        phase <= { phase[1:0], busy };
    end
end

wire active = busy & ~cs_n;
wire dtack = active & phase[1];
wire write = active & phase[2] & ~(sub ? SRWn : MRWn);

assign MDTACKn = MCSn ? 1'b0 : ~(dtack & ~sub);
assign SDTACKn = SCSn ? 1'b0 : ~(dtack & sub & (phase[2] | ~sub_dtack_late));

assign RA = sub ? SA : MA;
assign RDout = sub ? SDin : MDin;
assign RWELn = ~write | (sub ? SLDSn : MLDSn);
assign RWEHn = ~write | (sub ? SUDSn : MUDSn);

assign MDout = RDin;
assign SDout = RDin;

endmodule
