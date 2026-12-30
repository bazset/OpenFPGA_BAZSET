# Pocket has ONE SDRAM chip with no chip select: drop MiSTer's second-chip refresh (it lands back to back on the same chip)
import os, re
f = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'fpga', 'rtl', 'sdram.sv')
t = open(f, 'rb').read().decode('utf-8', 'replace')
pat = r'(STATE_RFSH: begin\s*state\s*<= STATE_IDLE_5;\s*)command\s*<= CMD_AUTO_REFRESH;'
t, n = re.subn(pat, r'\1command  <= CMD_NOP;   // Pocket: single chip', t)
assert n == 1, n
open(f, 'wb').write(t.encode('utf-8'))
print('patched')
