#!/usr/bin/env python3
"""Block RAM cuts, applied after make_nossave.py. Exact-text edits to rtl/TaitoZ.sv that stop with an
error if upstream changes the lines. Usage: make_pocket_mem.py <tree>   (pocket_z80_rom.sv next to this)"""
import sys, pathlib, shutil
t = pathlib.Path(sys.argv[1])
top = t / "rtl" / "TaitoZ.sv"; s = top.read_text()

def sub(old, new):
    global s
    if s.count(old) != 1: sys.exit("expected exactly one match: " + old)
    s = s.replace(old, new)

sub("    output     [26:0] sdr_cpu_addr,", """    // Pocket SRAM: the sound CPU ROM
    output     [16:0] sram_a,
    inout      [15:0] sram_dq,
    output            sram_oe_n,
    output            sram_we_n,
    output            sram_ub_n,
    output            sram_lb_n,

    output     [26:0] sdr_cpu_addr,""")
sub("singleport_ram #(.WIDTH(8), .WIDTHAD(17)) sound_rom(", "pocket_z80_rom sound_rom(")
sub("    .q(sound_rom0_q)\n", """    .q(sound_rom0_q),
    .overrun(),
    .sram_a, .sram_dq, .sram_oe_n, .sram_we_n, .sram_ub_n, .sram_lb_n
""")
# Block RAM does not fit both 64KB work RAM (Battle Shark) and 64KB shared RAM (Double Axle, Racing Beat).
# No game needs both: one 64KB and one 16KB RAM, and the game decides which is which.
def inst(name, pre, q, ad):
    return f"""m68k_ram #(.WIDTHAD({ad})) {name}(
    .clock(clk),
    .address({pre}_ss_addr),
    .we_lds_n({pre}_ss_lds_n),
    .we_uds_n({pre}_ss_uds_n),
    .data({pre}_ss_data),
    .q({q})
);
"""
sub(inst("work_ram", "work_ram", "workram_q", 15), "// work RAM: below, with the shared RAM\n")

def ram(name, ad, hi, shared, work):
    pick = lambda f, r="": f"big_is_shared == {shared} ? shared_ram_ss_{f}{r} : work_ram_ss_{f}{r}"
    return f"""m68k_ram #(.WIDTHAD({ad})) {name}(
    .clock(clk),
    .address({pick("addr", hi)}),
    .we_lds_n({pick("lds_n")}),
    .we_uds_n({pick("uds_n")}),
    .data({pick("data")}),
    .q({name}_q)
);
"""
sub(inst("shared_ram", "shared_ram", "shared_ram_q", 15), """wire big_is_shared = cfg.shared_64k;
wire [15:0] big_ram_q, small_ram_q;
assign workram_q    = big_is_shared ? small_ram_q : big_ram_q;
assign shared_ram_q = big_is_shared ? big_ram_q : small_ram_q;

""" + ram("big_ram", 15, "[14:0]", "1'b1", 0) + "\n" + ram("small_ram", 13, "[12:0]", "1'b0", 0))
top.write_text(s)
shutil.copy(pathlib.Path(__file__).parent / "pocket_z80_rom.sv", t / "pocket_rtl")
q = (t / "files.qip").read_text()
(t / "files.qip").write_text(q + "\nset_global_assignment -name SYSTEMVERILOG_FILE pocket_rtl/pocket_z80_rom.sv\n")
print("ok")
