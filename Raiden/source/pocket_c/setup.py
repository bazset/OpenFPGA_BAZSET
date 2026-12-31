# setup.py [seed] : assemble the Quartus project (pocket/fpga)
import os, re, glob, shutil, json, sys
HERE = os.path.dirname(os.path.abspath(__file__)); root = os.path.dirname(HERE)
ref = os.path.join(root, '..', 'PACMAN_POCKET_BAZFRAME_P001', 'out', 'outfoxies_p001', 'rel', 'repo', 'Chack_n_Pop', 'apf', 'src', 'fpga')
prj = os.path.join(HERE, 'fpga'); core = os.path.join(prj, 'core'); os.makedirs(core, exist_ok=True)
shutil.copytree(os.path.join(ref, 'apf'), os.path.join(prj, 'apf'), dirs_exist_ok=True)
shutil.copy(os.path.join(ref, 'core', 'core_bridge_cmd.v'), core)
shutil.copy(os.path.join(ref, 'ap_core.qpf'), prj)
top = open(os.path.join(ref, 'core', 'core_top.v')).read()
head = top[:top.index('wire reset_n,boot_done')]
head = re.sub(r'(?m)^assign (bridge_endian_little|user1|dram_|sram_).*\n', '', head)
open(os.path.join(core, 'core_top.sv'), 'w').write(head + open(os.path.join(HERE, 'pocket_body.sv')).read())
for f in ('rd_core.sv', 'rd_mem.sv', 'rd_bridge.sv', 'core_constraints.sdc'):
    shutil.copy(os.path.join(HERE, f), core)
U = os.path.join(root, 'upstream', 'rtl')
for h in glob.glob(os.path.join(U, 'Raiden', '*.mem')) + glob.glob(os.path.join(U, 'sound', 'jt6295', '*.hex')):
    shutil.copy(h, prj)
qsf = open(os.path.join(ref, 'ap_core.qsf')).read().splitlines()
drop = re.compile(r'(_FILE|SEARCH_PATH)\s')
qsf = [l for l in qsf if not drop.search(l) or 'apf/apf.qip' in l]
up = '../../upstream/rtl/'
kind = {'.sv': 'SYSTEMVERILOG_FILE', '.v': 'VERILOG_FILE', '.vhd': 'VHDL_FILE'}
files = ['../../rtl/chip_pool_pkg.sv', up + 'Raiden/raiden_ddr_if.sv', up + 'common/memory_stream.sv', up + 'common/savestate.sv', up + 'common/savestate_ram.sv',
         '../../rtl/x86sv_all.sv', '../../rtl/x86sv_fleet.sv', '../../rtl/cpu_v30_bridge.sv']
files += [up + f'Raiden/{n}.sv' for n in ('raiden_ce_gen raiden_addr_main raiden_addr_sub raiden_sprite_mainbus Raiden_seibu_crtc '
          'raiden_video_subbus raiden_shared_ram Raiden_main_top Raiden_sub_top Raiden_video_timing Raiden_tile_layer '
          'Raiden_text_renderer Raiden_sprite_renderer raiden_sprite_rom_cache tile_rom_arbiter rom_cache raiden_decrypt '
          'Raiden_audio_z80').split()]
files = ['../../rtl/Raiden_audio_z80.sv' if f.endswith('/Raiden_audio_z80.sv') else f for f in files]
files += [up + 'Raiden/sei80bu.v', up + 'sdram.sv']
for d in ('sound/jtopl', 'sound/jt6295'):
    files += [up + d + '/' + os.path.basename(f) for f in sorted(glob.glob(os.path.join(U, d, '*.v')))]
files += [up + 'sound/' + f for f in ('jtframe_dual_ram.v', 'jtframe_fir_mono.v', 'jtframe_mixer.v')]
files += [up + 'sound/t80/' + f + '.vhd' for f in ('T80_ALU', 'T80_MCode', 'T80_Reg', 'T80', 'T80s')]
files += ['core/' + f for f in ('rd_bridge.sv', 'rd_mem.sv', 'rd_core.sv', 'core_top.sv', 'core_bridge_cmd.v')]
qsf += [f'set_global_assignment -name {kind[os.path.splitext(f)[1]]} {f}' for f in files]
qsf += ['set_global_assignment -name SDC_FILE core/core_constraints.sdc']
qsf += [f'set_global_assignment -name SEARCH_PATH {up}{p}' for p in ('Raiden', 'sound/jtopl', 'sound/jt6295')]
qsf += ['set_global_assignment -name VHDL_INPUT_VERSION VHDL_2008',
        'set_global_assignment -name GENERATE_RBF_FILE ON', 'set_global_assignment -name OPTIMIZE_HOLD_TIMING "ALL PATHS"',
        'set_global_assignment -name OPTIMIZE_MULTI_CORNER_TIMING ON',
        'set_global_assignment -name OPTIMIZATION_MODE "HIGH PERFORMANCE EFFORT"']
qsf += [f'set_instance_assignment -name FAST_OUTPUT_REGISTER ON -to {n}' for n in
        ('dram_dq[*]', 'dram_a[*]', 'dram_ba[*]', 'dram_dqm[*]', 'dram_ras_n', 'dram_cas_n', 'dram_we_n')]
qsf += ['set_instance_assignment -name FAST_OUTPUT_ENABLE_REGISTER ON -to dram_dq[*]',
        'set_instance_assignment -name FAST_INPUT_REGISTER ON -to dram_dq[*]']
if len(sys.argv) > 1:
    qsf.append(f'set_global_assignment -name SEED {int(sys.argv[1])}')
open(os.path.join(prj, 'ap_core.qsf'), 'w').write('\n'.join(qsf) + '\n')
print('project ready')
