# gen_core.py : cut the game logic out of upstream armedf.sv into af_core.sv (all clocks become enables on clk_sys)
import os, re
HERE = os.path.dirname(os.path.abspath(__file__)); UP = os.path.join(HERE, '..', 'upstream')
src = open(os.path.join(UP, 'armedf.sv'), encoding='utf-8', errors='replace').read().replace('\r\n', '\n')

def cut(a, b):
    i = src.index(a); j = src.index(b, i); return src[i:j]
def sub(s, old, new, count=1):
    n = s.count(old)
    assert n == count, (old, n)
    return s.replace(old, new)

clocks = 'reg clk_4M, clk_8M, clk_16M, clk_ym, clk_6M;\n' + cut('localparam  CLKSYS=72;', 'wire    reset;')
# the upstream gated clock simply stops when paused; as an enable it must go low, not freeze high
assert clocks.count('clk_16M <= ( clk16_count == 0 || clk16_count == 4 );') == 1
# upstream's 68000 is clocked by clk_16M itself and the bus logic (clk_sys, "if clk_16M") runs one clock later.
# As an enable the CPU must therefore move on cpu_tick, the clock BEFORE clk_16M reads high, or DTACK is stale.
clocks = clocks.replace('clk_16M <= ( clk16_count == 0 || clk16_count == 4 );', 'clk_16M <= cpu_tick;')
clocks = 'wire cpu_tick;\n' + clocks + 'assign cpu_tick = !pause_cpu && ( clk16_count == 0 || clk16_count == 4 );\n'
body = cut('wire [9:0] tx_x ; ', 'wire [15:0] m68k_rom_data;')

# ---- drop: bootleg Z80 (no supported set uses it), gfx2 block RAM (SRAM here) ----
def drop_instance(s, head):
    i = s.index(head); j = s.index(');', i) + 2
    while s[s.rfind('(', i, j - 2)] != '(': pass
    return s[:i] + s[j:]
def inst_span(s, i):
    k = s.index('(', s.index(' ', i)); depth = 0; k = i
    # skip parameter list, then match the port list
    m = re.compile(r'\b\w+\s*(?=\()').finditer(s, i)
    p = i; d = 0; seen = 0
    while True:
        c = s[p]
        if c == '/' and s[p + 1] == '/': p = s.index('\n', p); continue
        if c == '(': d += 1
        elif c == ')':
            d -= 1
        elif c == ';' and d == 0: return p + 1
        p += 1
def remove(s, head):
    i = s.index(head); return s[:i] + s[inst_span(s, i):]
for h in ('T80pa z80_b (', 'dual_port_ram #(.LEN(16384)) z80_b_rom (', 'dual_port_ram #(.LEN(4096)) z80_b_ram_1 (',
          'dual_port_ram #(.LEN(2048)) z80_b_ram_2 (', 'dual_port_ram #(.LEN(4096)) txt_ram_1 (', 'dual_port_ram #(.LEN(196608)) gfx2 ('):
    body = remove(body, h)

# ---- every RAM: clock clk_sys, the old clock becomes the port enable ----
def rams(s):
    out = []; p = 0
    for m in re.finditer(r'^dual_port_ram\s*#\([^\n]*?\)\s*\w+\s*\(', s, re.M):
        e = inst_span(s, m.start())
        t = re.sub(r'//[^\n]*', '', s[m.start():e])
        head = re.match(r'dual_port_ram\s*#\((.*?)\)\s*(\w+)\s*\(', t, re.S)
        ports = dict((a, b.strip()) for a, b in re.findall(r'\.(\w+)\s*\(((?:[^()]|\((?:[^()]|\([^()]*\))*\))*)\)', t[head.end():]))
        en = {}
        for side, en_name in (('a', 'ena'), ('b', 'enb')):
            ck = ports.get('clock_' + side, '')
            en[en_name] = "1'b1"
            # pixel-rate readers keep their one-pixel latency; CPU-side ports simply run every clock
            if ck == 'clk_6M': en[en_name] = 'clk_6M'
            if ('clock_' + side) not in ports: en[en_name] = "1'b0"
            ports['clock_' + side] = 'clk_sys'
            for n, dflt in (('address_', "'0"), ('data_', "'0"), ('wren_', "1'b0"), ('q_', '')):
                if not ports.get(n + side): ports[n + side] = dflt
        ports.update(en)
        out.append(s[p:m.start()])
        out.append(f"dual_port_ram #({head.group(1)}) {head.group(2)} (\n" + ',\n'.join(f'    .{a}({b})' for a, b in ports.items()) + '\n);')
        p = e
    return ''.join(out) + s[p:]
body = rams(body)

body = re.sub(r'(?m)^.*\.(DIRSET|Stop|HALT_n)\s*\(.*\n', '', body)
body = sub(body, "assign AUDIO_S = 1'b1 ;", '')
# upstream assigns these "wire"s procedurally (Quartus lets it pass; the simulator does not)
for n in ('tx_x', 'tx_y', 'nb1414m4_din', 'nb1414m4_tile', 'nb1414m4_pal', 'curr_line', 'spr_pix'):
    body, k = re.subn(r'(?m)^(\s*)wire\b([^;=\n]*\b%s\b)' % n, r'\1reg \2', body)
    assert k == 1, (n, k)
# upstream ties VPA low, so the 68000 ends a waiting cycle on its E clock whether or not DTACK has arrived and
# reads whatever is on the bus when program ROM is late.  Assert it only for interrupt acknowledge (autovector).
body, k = re.subn(r"wire m68k_vpa_n = 1'b0;[^\n]*", "wire m68k_vpa_n = !(!m68k_as_n && m68k_fc == 3'b111);", body); assert k == 1
# ---- clocked logic ----
body = sub(body, 'always @ (posedge clk_6M) begin', 'always @ (posedge clk_sys) if (clk_6M) begin')
body = sub(body, '.clk( clk_16M ),\n    .enPhi1(fx68_phi1),\n    .enPhi2(~fx68_phi1),',
           '.clk( clk_sys ),\n    .enPhi1(cpu_tick & fx68_phi1),\n    .enPhi2(cpu_tick & ~fx68_phi1),')
body = sub(body, '.clk(clk_4M),\n    .cen(1\'b1),', '.clk(clk_sys),\n    .cen(clk_4M),')
assert not re.search(r'posedge\s+clk_(4M|6M|8M|16M)', body)

# ---- ioctl ROM loads keep the upstream address windows; the bootleg ROM and gfx2 go elsewhere ----
body = sub(body, 'wire rom_download = ioctl_download && (ioctl_index==0);', 'wire rom_download = ioctl_download && (ioctl_index==0);', 1)

# ---- audio: registered (two adders and the DC blocker do not fit behind the FM accumulator) ----
a = body.index('always @ * begin\n    // mix audio'); b = body.index('reg [7:0] dac1;', a)
body = body[:a] + '''reg signed [17:0] mix = 0;
always @(posedge clk_sys) begin
    mix <= $signed(sample) + $signed({ ~dac1[7], dac1[6:0], 7'b0 }) + $signed({ ~dac2[7], dac2[6:0], 7'b0 });
    AUDIO_L <= mix > 18'sd32767 ? 16'sh7fff : mix < -18'sd32768 ? 16'sh8000 : mix[15:0];
    AUDIO_R <= mix > 18'sd32767 ? 16'sh7fff : mix < -18'sd32768 ? 16'sh8000 : mix[15:0];
end

''' + body[b:]

head = open(os.path.join(HERE, 'core_head.sv')).read()
tail = open(os.path.join(HERE, 'core_tail.sv')).read()
open(os.path.join(HERE, 'af_core.sv'), 'w').write(head + '\n// ---- upstream clocks ----\n' + clocks + '\n// ---- upstream game logic ----\n' + body + tail)
print('af_core.sv', (head + clocks + body + tail).count('\n'), 'lines')

# text RAM reads must always be acknowledged: txt_ram_valid only tracks writes (upstream relied on VPAn low)
p = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'af_core.sv')
t = open(p).read(); a = "m68k_txt_ram_cs ? !txt_ram_valid :"
assert t.count(a) == 1
open(p, 'w').write(t.replace(a, "m68k_txt_ram_cs ? (!m68k_rw && !txt_ram_valid) :"))

