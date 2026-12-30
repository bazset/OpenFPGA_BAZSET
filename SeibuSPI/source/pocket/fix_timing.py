import os
p = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(p)
def sub(f, a, b):
    t = open(f, 'rb').read()
    if b.encode() in t: return
    assert t.count(a.encode()) == 1, (f, a)
    open(f, 'wb').write(t.replace(a.encode(), b.encode()))
for f in (os.path.join(root, 'opt5', 'rtl', 'ymf271_synth.sv'), os.path.join(p, 'fpga', 'rtl', 'ymf271_synth.sv')):
    # step is step_c registered in S_PH1 and unchanged until S_LOOP: same value, shorter path
    sub(f, "{1'b0, pcm_pos, pcm_frac} + {8'd0, step_c};", "{1'b0, pcm_pos, pcm_frac} + {8'd0, step};")
extra = """
# SDRAM_CLK is the inverted RAM clock (altddio), read data is taken on the second RAM edge
create_generated_clock -name dram_clk -invert -source [get_pins $ram] [get_ports dram_clk]"""
for f in (os.path.join(p, 'src', 'core_constraints.sdc'), os.path.join(p, 'fpga', 'core', 'core_constraints.sdc')):
    t = open(f, 'rb').read().decode()
    if '-invert' in t: continue
    old = 'create_generated_clock -name dram_clk -source [get_pins $ram] [get_ports dram_clk]'
    assert t.count(old) == 1
    t = t.replace(old, extra.strip())
    t += """
set_multicycle_path -setup -end 2 -from [get_clocks dram_clk] -to [get_clocks $ram]
set_multicycle_path -setup -end 2 -to [get_registers {*spi_ds2404*|arm[*]}]
set_multicycle_path -hold  -end 1 -to [get_registers {*spi_ds2404*|arm[*]}]
"""
    open(f, 'wb').write(t.encode())
print('timing fixes applied')

# wave 6: two multiplies in one cycle (mod_in*MUL, then envelope). Register the first and spend one extra clock.
for f in (os.path.join(root, 'opt5', 'rtl', 'ymf271_synth.sv'), os.path.join(p, 'fpga', 'rtl', 'ymf271_synth.sv')):
    sub(f, "	wire signed [W_OUT-1:0] env_mul_in = p_is_pcm",
           "	reg  signed [W_OUT-1:0] lin_r;\r\n	always @(posedge clk) lin_r <= lin_c;\r\n\r\n	wire signed [W_OUT-1:0] env_mul_in = p_is_pcm")
    sub(f, ": lin_c;", ": lin_r;")
    sub(f, "(p_is_lin ? S_W6 : S_OPA)", "(p_is_lin ? S_W6A : S_OPA)")
    sub(f, "		S_W6: begin", "		S_W6A: state <= S_W6;\r\n		S_W6: begin")
    sub(f, "S_W6    = 6'd21,", "S_W6    = 6'd21, S_W6A = 6'd63,")
# SDRAM address bits with sync clear+load cannot go into the I/O cells: forbid those control signals
q = os.path.join(p, 'fpga', 'ap_core.qsf')
line = 'set_instance_assignment -name ALLOW_SYNCH_CTRL_USAGE OFF -to "core_top:ic|spi_pocket:core|sdram:sdram|SDRAM_A"'
t = open(q, 'rb').read().decode()
if line not in t: open(q, 'wb').write((t.rstrip() + '\n' + line + '\n').encode())
print('stage 2 applied')
