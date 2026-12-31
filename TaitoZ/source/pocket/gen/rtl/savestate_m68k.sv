// Gets the registers of a 68000 in and out of its RAM, for save states. The core has one for each CPU.
//
// Save: the CPU gets a level 7 interrupt, and the code here instead of the game's. It puts the registers
// on the stack and writes the stack pointer to ff0000. That write gets no DTACK until the RAM was saved.
// Then the code takes the registers back and returns to the game.
//
// Restore: the CPU is reset. The reset vector that it reads here is the saved stack pointer, and the
// second half of the same code.
//
// A CPU that is held in reset has nothing to save, and is always ready.
module savestate_m68k(
    input               clk,
    input               cpu_reset,      // The game has this CPU in reset

    input               stop,           // Save: get the CPU to stop
    input               resume,         // Save: let it continue with the game
    input               restore,        // Restore: high while the CPU is reset for it
    output              ready,          // The registers are in RAM and the CPU is stopped, or in reset
    output              done,           // The CPU runs the game's code, or is in reset

    output reg   [31:0] saved_ssp,
    input        [31:0] restore_ssp,

    // The CPU's bus
    input               as_n,
    input         [1:0] ds_n,
    input               rw,
    input         [2:0] fc,
    input        [22:0] addr,
    input        [15:0] data,

    output              irq,            // Level 7

    // This answers the bus cycle, nothing else must see it
    output              sel,
    output logic [15:0] data_out,
    output              dtack_n
);

localparam bit [15:0] CODE[16] = '{
    16'h48e7, 16'hfffe,             // 00 movem.l %d0-%d7/%a0-%a6, -(%sp)
    16'h4e6e,                       // 04 move.l  %usp, %a6
    16'h2f0e,                       // 06 move.l  %a6, -(%sp)

    // Restore starts here
    16'h4df9, 16'h00ff, 16'h0000,   // 08 lea     0xff0000, %a6
    16'h2c8f,                       // 0e move.l  %sp, (%a6)

    16'h2c5f,                       // 10 move.l  (%sp)+, %a6
    16'h4e66,                       // 12 move.l  %a6, %usp
    16'h4cdf, 16'h7fff,             // 14 movem.l (%sp)+, %d0-%d7/%a0-%a6
    16'h4e73,                       // 18 rte

    16'h0000, 16'h0000, 16'h0000
};

typedef enum bit [2:0] {
    ST_GAME,        // Runs the game
    ST_INTERRUPT,   // Waits for the interrupt acknowledge
    ST_SAVE,        // In the first half of the code
    ST_STOPPED,     // Waits for the DTACK of the last write
    ST_RETURN       // In the second half of the code
} state_t;

state_t state = ST_GAME;

wire iack = &fc;
wire own_code = state == ST_SAVE || state == ST_STOPPED || state == ST_RETURN;

wire sel_code   = addr[22:4] == 19'h7f800;              // ff0000 - ff001f
wire sel_vector = addr[22:1] == 22'h00001f;             // 00007c, level 7 autovector
wire sel_reset  = addr[22:2] == 21'd0 && state == ST_RETURN;

assign sel = ~as_n & ~iack & own_code & (sel_code | sel_vector | sel_reset);

wire write_ssp = sel & sel_code & ~rw & ds_n == 2'b00;
wire last_write = write_ssp & addr[0];
wire fetch = ~as_n & rw & ds_n == 2'b00 & fc[1:0] == 2'b10;

assign dtack_n = last_write & state != ST_RETURN;
assign irq = state == ST_INTERRUPT;
assign ready = cpu_reset | state == ST_STOPPED;
assign done = state == ST_GAME;

always_comb begin
    data_out = CODE[addr[3:0]];
    if (sel_vector) data_out = addr[0] ? 16'h0000 : 16'h00ff;
    if (sel_reset) begin
        case (addr[1:0])
            2'd0: data_out = restore_ssp[31:16];
            2'd1: data_out = restore_ssp[15:0];
            2'd2: data_out = 16'h00ff;
            2'd3: data_out = 16'h0008;
        endcase
    end
end

always_ff @(posedge clk) begin
    case (state)
        ST_GAME: if (stop) state <= ST_INTERRUPT;

        ST_INTERRUPT: if (iack & ~as_n & addr[2:0] == 3'd7) state <= ST_SAVE;

        ST_SAVE: if (write_ssp) begin
            if (addr[0]) begin
                saved_ssp[15:0] <= data;
                state <= ST_STOPPED;
            end else begin
                saved_ssp[31:16] <= data;
            end
        end

        ST_STOPPED: if (resume) state <= ST_RETURN;

        ST_RETURN: if (fetch & ~sel) state <= ST_GAME;

        default: state <= ST_GAME;
    endcase

    if (restore) state <= ST_RETURN;
    if (cpu_reset) state <= ST_GAME;
end

endmodule
