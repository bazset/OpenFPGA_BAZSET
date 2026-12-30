# fix.py : CPU must not sample main ROM before the SDRAM line holds it; blitter waits only when it reads ROM
def sub1(t, a, b):
    assert t.count(a) == 1, a
    return t.replace(a, b)
def main_board(t):
    t = sub1(t, "    output logic        video_vblank\n);", "    output logic        video_vblank,\n    input  logic        rom_miss,     // ROM byte at rom_a not here yet\n    output logic        rom_rd        // this bus cycle's read data comes from rom_d\n);")
    t = sub1(t, "wire   fall_q = (ph == 6'd35) & e_run & ~sc_busy;\nwire   fall_e = (ph == 6'd47) & e_run & ~sc_busy;",
                "wire   cpu_wait;\nwire   fall_q = (ph == 6'd35) & e_run & ~sc_busy & ~cpu_wait;\nwire   fall_e = (ph == 6'd47) & e_run & ~sc_busy & ~cpu_wait;")
    t = sub1(t, "always_comb begin\n    if      (g_rlo)   cpu_di = rom_d;",
                "assign rom_rd   = g_rlo | w_rlo | d_prom | (cs_rom & ~cs_vram & ~w_palv);\n// a late byte stretches the E cycle, like a blitter halt\nassign cpu_wait = rom_rd & rom_miss & cpu_rw & ~sc_busy & ~cpu_rst;\n\nalways_comb begin\n    if      (g_rlo)   cpu_di = rom_d;")
    return t
def dispatcher(t):
    t = sub1(t, "wire        sc_rom_wait = main_ok && rom_miss;", "wire        main_miss = main_ok && rom_miss;\nwire        main_rd;\nwire        sc_rom_wait = main_rd && main_miss;")
    t = sub1(t, "williams1_main main_b\n(\n", "williams1_main main_b\n(\n    .rom_miss(main_miss), .rom_rd(main_rd),\n")
    return t
def blitter(t):
    t = sub1(t, "4'd11: if (!rom_wait) begin", "4'd11: if (!rom_wait || dst < 16'hC000) begin   // below C000 the old pixel comes from video RAM")
    return t
