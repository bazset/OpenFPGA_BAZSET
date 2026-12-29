# gen.py <upstream> <outdir> : patched copies of upstream RTL + pc_core.sv
import os, sys
up, out = sys.argv[1:]
HERE = os.path.dirname(os.path.abspath(__file__))
rd = lambda p: open(p, encoding='utf-8', errors='replace').read().replace('\r\n', '\n')
def sub(s, a, b):
    assert s.count(a) == 1, (a, s.count(a)); return s.replace(a, b)
os.makedirs(out, exist_ok=True)
d = rd(up + '/rtl/nintendopc_dispatcher.sv')
d = sub(d, "    input  logic        hs_write\n);", "    input  logic        hs_write,\n    // PRG store in Pocket SRAM\n    output logic        prg_we,\n    output logic [17:0] prg_wa,\n    output logic  [7:0] prg_wd,\n    output logic [17:0] prg_ra,\n    input  logic  [7:0] prg_q\n);")
a = d.index("dpram_dc #(.widthad_a(ROM_AW)) rom\n"); b = d.index(");\n", d.index(".q_b(rom0_d)", a)) + 3
d = d[:a] + "assign prg_we = cp_we_prg;\nassign prg_wa = cp_wa;\nassign prg_wd = cp_d;\nassign prg_ra = rom0_a;\nassign rom0_d = prg_q;\n" + d[b:]
# SRAM takes one byte every 4 clocks: pace the PRG phase of the copy engine
d = sub(d, "wire         cp_wr_on = cp_st == CP_RUN && cp_fn != 3'd0;",
           "logic  [1:0] cp_wph = 2'd0;\nalways_ff @(posedge clk) cp_wph <= cp_wph + 2'd1;\nwire         cp_wr_on = cp_st == CP_RUN && cp_fn != 3'd0 && (cp_ph != 2'd2 || cp_wph == 2'd3);")
d = sub(d, "wire         cp_pop = cp_st == CP_RUN && cp_fn != 3'd0 && cp_wb == 3'd7;", "wire         cp_pop;")
d = sub(d, "assign cp_addr      = cp_ra;", "assign cp_pop       = cp_wr_on && cp_wb == 3'd7;\nassign cp_addr      = cp_ra;")
open(out + '/nintendopc_dispatcher.sv', 'w').write(d)
bd = rd(up + '/rtl/boards/pc10/pc10_board.sv')
for c in 'rgb':   # menu screen out as the raw 4-bit PROM values; pc_video applies the DAC after its frame buffer
    bd = sub(bd, f"tx_{c}   <= tx_blk ? 8'd0 : dac(pr_{c});", f"tx_{c}   <= tx_blk ? 8'd0 : {{4'd0, pr_{c}}};")
# light gun photodiode: pipeline the row sum (32 ns path into the CPU missed 42.95 MHz). 3 clocks of latency.
a = bd.index("logic [17:0] lsum;"); b = bd.index("\n", bd.index("wire light = is_gun && lsum >=")) + 1
bd = bd[:a] + """logic [10:0] lwin = '0;
logic [17:0] ls0 = '0, ls1 = '0, ls2 = '0;
logic        light = 1'b0;
integer gr;
always_ff @(posedge clk) begin
    for (gr = 0; gr < 11; gr = gr + 1)
        lwin[gr] <= {1'b0, gy} + 10'(gr) >= 10'd5 && {1'b0, gy} + 10'(gr) - 10'd5 <= {1'b0, vline} &&
                    {1'b0, gy} + 10'(gr) - 10'd5 + 10'd22 > {1'b0, vline};
    ls0 <= 18'(lwin[0] ? rsum[0*14 +: 14] : 14'd0) + 18'(lwin[1] ? rsum[1*14 +: 14] : 14'd0) +
           18'(lwin[2] ? rsum[2*14 +: 14] : 14'd0) + 18'(lwin[3] ? rsum[3*14 +: 14] : 14'd0);
    ls1 <= 18'(lwin[4] ? rsum[4*14 +: 14] : 14'd0) + 18'(lwin[5] ? rsum[5*14 +: 14] : 14'd0) +
           18'(lwin[6] ? rsum[6*14 +: 14] : 14'd0) + 18'(lwin[7] ? rsum[7*14 +: 14] : 14'd0);
    ls2 <= 18'(lwin[8] ? rsum[8*14 +: 14] : 14'd0) + 18'(lwin[9] ? rsum[9*14 +: 14] : 14'd0) +
           18'(lwin[10] ? rsum[10*14 +: 14] : 14'd0);
    light <= is_gun && (ls0 + ls1 + ls2) >= 18'd15552;   // 0xC0 x 81
end
""" + bd[b:]
open(out + '/pc10_board.sv', 'w').write(bd)
t = rd(up + '/Arcade-NintendoPC.sv')
config = t[t.index("reg [7:0] game_var "):t.index("wire game_vert = game_flags[4];")] + "wire game_vert = game_flags[4];"
ctl = t[t.index("wire [3:0] dir1_raw"):]
ctl = ctl[:ctl.index("\n", ctl.index("assign in_ports = {")) + 1]
core = rd(HERE + '/pc_core.tmpl').replace('__CONFIG__', config).replace('__CONTROLS__', ctl)
open(out + '/pc_core.sv', 'w').write(core)
