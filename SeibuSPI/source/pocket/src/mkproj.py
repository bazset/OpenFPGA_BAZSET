import os, re, shutil, glob
root = r'C:\BAZSET_BUILD\SEIBUSPI_POCKET'
dd = r'C:\BAZSET_BUILD\DYNDUKE_POCKET\pocket\fpga'
o5 = os.path.join(root, 'opt5'); fp = os.path.join(root, 'pocket', 'fpga')
src = os.path.join(root, 'pocket', 'src')
os.makedirs(fp + r'\core', exist_ok=True)
shutil.copytree(dd + r'\apf', fp + r'\apf', dirs_exist_ok=True)
shutil.copytree(o5 + r'\rtl', fp + r'\rtl', dirs_exist_ok=True, ignore=shutil.ignore_patterns('*.pre_*', '*.orig'))
shutil.copy(dd + r'\core\core_bridge_cmd.v', fp + r'\core')
shell = open(dd + r'\core\core_top.sv', encoding='utf-8', errors='replace').read()
shell = shell[:shell.index('// ---- BAZFRAME Pocket:')]
shell = shell.replace('assign aux_sda', '// assign aux_sda', 0)
open(fp + r'\core\core_top.sv', 'w', encoding='utf-8').write(shell + open(src + r'\section.sv').read())
for f in ('spi_pocket.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(src, f), fp + r'\core')
for h in glob.glob(fp + r'\rtl\z386\*.hex') + glob.glob(fp + r'\rtl\z386\*.mif') + glob.glob(o5 + r'\*.hex') + glob.glob(o5 + r'\*.mif'):
    shutil.copy(h, fp)
drop = re.compile(r'(QIP_FILE (?!apf)|VERILOG_FILE|SYSTEMVERILOG_FILE|VHDL_FILE|VERILOG_MACRO|SEARCH_PATH|SDC_FILE|MULTICYCLE)')
q = [l for l in open(dd + r'\ap_core.qsf').read().splitlines() if not drop.search(l)]
m = open(o5 + r'\measure.qsf').read().splitlines()
q += [l for l in m if re.search(r'(VERILOG_MACRO|SYSTEMVERILOG_FILE|VERILOG_FILE|SEARCH_PATH|QIP_FILE)', l) and 'spi_measure_top' not in l]
q += ['set_global_assignment -name VERILOG_FILE rtl/spi_clk_throttle.sv' if 'spi_clk_throttle' not in '\n'.join(m) else '',
      'set_global_assignment -name SYSTEMVERILOG_FILE rtl/sdram.sv',
      'set_global_assignment -name SYSTEMVERILOG_FILE core/spi_pocket.sv',
      'set_global_assignment -name SYSTEMVERILOG_FILE core/core_top.sv',
      'set_global_assignment -name VERILOG_FILE core/core_bridge_cmd.v',
      'set_global_assignment -name SDC_FILE core/core_constraints.sdc']
q = [l.replace('VERILOG_FILE rtl/spi_clk', 'SYSTEMVERILOG_FILE rtl/spi_clk').replace('SYSTEMSYSTEM', 'SYSTEM') for l in q]
q = [l for l in q if not re.search(r'OPTIMIZATION_MODE|OPTIMIZATION_TECHNIQUE|PHYSICAL_SYNTHESIS|ECO_OPTIMIZE', l)]
q += [l for l in m if re.search(r'OPTIMIZATION_|MUX_RESTRUCTURE|PHYSICAL|TECHNIQUE|REMOVE|ALM_|AUTO_', l)]
q += ['set_global_assignment -name OPTIMIZATION_TECHNIQUE AREA'] if not any('OPTIMIZATION_TECHNIQUE' in l for l in m) else []
q += ['set_global_assignment -name OPTIMIZATION_MODE "AGGRESSIVE AREA"'] if not any('OPTIMIZATION_MODE' in l for l in m) else []
open(fp + r'\ap_core.qsf', 'w').write('\n'.join(q) + '\n')
shutil.copy(dd + r'\ap_core.qpf', fp)
print('ok', len(q))

import subprocess, sys
subprocess.check_call([sys.executable, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "patch_sdram.py")])
subprocess.check_call([sys.executable, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "fix_timing.py")])
subprocess.check_call([sys.executable, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "multi.py")])
