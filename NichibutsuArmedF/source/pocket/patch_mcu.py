# patch_mcu.py <out> : jtframe_8751mcu copy whose address/strobe registers sample 8 clocks after the MCU's clock
# enable, not every clock.  The Oregano 8051's logic needs more than one 72 MHz period; with this the two-to-four
# cycle constraint in core_constraints.sdc is true and no half-settled write reaches the 68000 shared RAM.
import os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(HERE, '..', 'upstream', 'rtl', 'jtframe', 'jtframe_8751mcu.v')).read().replace('\r\n', '\n')
a = '''always @(posedge clk) begin
    x_addr   <= pre_addr;'''
assert s.count(a) == 1
s = s.replace(a, '''reg [7:0] settle = 0;
always @(posedge clk) settle <= {settle[6:0], cen_eff};

always @(posedge clk) if (settle[7]) begin
    x_addr   <= pre_addr;''')
open(sys.argv[1], 'w').write(s)
