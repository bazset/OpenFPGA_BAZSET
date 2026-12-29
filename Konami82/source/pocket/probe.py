# probe.py [group ...] : Quartus analysis+synthesis of the dispatcher with only some boards enabled (sizing)
import os, re, sys, subprocess, shutil, concurrent.futures as cf
P = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(P); UP = os.path.join(ROOT, 'upstream')
QMAP = r'C:\intelFPGA_lite\17.0\quartus\bin64\quartus_map.exe'
# board -> dispatcher select wires it needs
BOARDS = {'tp': ['tp', 'ck'], 'po': ['po'], 'rr': ['rr'], 'tk': ['tk', 'jf'], 'gy': ['gy'], 'cc': ['cc'], 't8': ['t8'],
          'gb': ['gb', 'mg'], 'mk': ['mk'], 'sl': ['sl'], 'mz': ['mz'], 'pd': ['pd'], 'pg': ['pg'], 'tf': ['tf', 'rk'],
          'sb': ['sb'], 'ye': ['ye'], 'hs': ['hs', 'rf'], 'jb': ['jb'], 'fz': ['fz'], 'jg': ['jg']}
ALLW = [w for v in BOARDS.values() for w in v]

def gen(keep, out):
    t = open(os.path.join(UP, 'rtl', 'konami82_dispatcher.sv'), encoding='utf-8').read()
    keep = list(BOARDS) if list(keep) == ['all'] else [b for b in keep if b != 'none']
    on = {w for b in keep for w in BOARDS[b]}
    for w in ALLW:
        if w not in on:
            t, n = re.subn(rf'(wire is_{w}\s*=)[^;]*;', r"\g<1> 1'b0;", t)
            assert n == 1, w
    # Pocket timing: register each SN76489 sample before the board's audio filters (one clock of delay, inaudible)
    t, n = re.subn(r'assign sn76489_o\[si\]\.sound = ([^;]*);',
                   r'logic signed [10:0] snd_q;\n        always_ff @(posedge clk) snd_q <= \1;\n        assign sn76489_o[si].sound = snd_q;', t)
    assert n == 1, 'sn76489 output'
    open(out, 'w', encoding='utf-8').write(t)

def files():
    out = []
    for l in open(os.path.join(UP, 'files.qip')):
        m = re.match(r'set_global_assignment -name (\S+_FILE) (\S+)', l.strip())
        if m and not re.search(r'(^Arcade-|mister_custom|rtl/art/|ddr_|sdram|konami82_dispatcher|rtl/pll)', m[2]):
            out.append((m[1], m[2]))
    return out

def run(name, keep):
    d = os.path.join(P, 'probe', name); shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    gen(keep, os.path.join(d, 'konami82_dispatcher.sv'))
    q = ['set_global_assignment -name FAMILY "Cyclone V"', 'set_global_assignment -name DEVICE 5CEBA4F23C8',
         'set_global_assignment -name TOP_LEVEL_ENTITY konami82_dispatcher', 'set_global_assignment -name PROJECT_OUTPUT_DIRECTORY out',
         'set_global_assignment -name NUM_PARALLEL_PROCESSORS 2']
    q += [f'set_global_assignment -name {k} "{os.path.join(UP, f).replace(chr(92), "/")}"' for k, f in files()]
    q += ['set_global_assignment -name SYSTEMVERILOG_FILE konami82_dispatcher.sv',
          f'set_global_assignment -name SEARCH_PATH "{UP.replace(chr(92), "/")}"']
    open(os.path.join(d, 'p.qsf'), 'w').write('\n'.join(q) + '\n')
    open(os.path.join(d, 'p.qpf'), 'w').write('PROJECT_REVISION = "p"\n')
    r = subprocess.run([QMAP, 'p'], cwd=d, capture_output=True, text=True, errors='replace')
    open(os.path.join(d, 'map.log'), 'w').write(r.stdout)
    line = f'{name:6} rc={r.returncode}'
    try:
        rpt = open(os.path.join(d, 'out', 'p.map.rpt'), errors='replace').read()
        for key, lab in (('Estimate of Logic utilization', 'alm'), ('Total registers', 'reg'), ('Total block memory bits', 'bits')):
            m = re.search(r';\s*' + key + r'[^;]*;\s*([\d,]+)', rpt)
            line += f' {lab}={m[1] if m else "?"}'
    except OSError:
        line += ' no report: ' + ' | '.join([l for l in r.stdout.splitlines() if l.startswith('Error')][:3])
    print(line, flush=True)
    open(os.path.join(P, 'probe', 'results.txt'), 'a').write(line + '\n')

if __name__ == '__main__':
    groups = {a.split('=')[0]: (a.split('=')[1] if '=' in a else a).split(',') for a in sys.argv[1:]} or \
             {**{'none': []}, **{b: [b] for b in BOARDS}, 'all': list(BOARDS)}
    os.makedirs(os.path.join(P, 'probe'), exist_ok=True)
    with cf.ThreadPoolExecutor(max(1, (os.cpu_count() or 4) // 3)) as ex:
        list(ex.map(lambda kv: run(*kv), groups.items()))
    print('PROBE DONE')
