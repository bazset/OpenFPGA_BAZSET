# pack_rom.py game.mra index0.rom out.rom : config (MRA index 1) + DIPs @4032 + image @4096
import sys, re, xml.etree.ElementTree as ET
def pack(mra, idx0):
    x = ET.parse(mra).getroot()
    cfg = b''.join(bytes.fromhex(''.join((p.text or '').split())) for p in x.find("rom[@index='1']").findall('part'))
    sw = x.find('switches')
    dips = bytes(int(v, 16) for v in sw.get('default').split(','))
    dips += bytes([0xFF, 0xFF, 0, 0, 0, 0, 0, 0])[len(dips):]
    assert len(cfg) <= 4032 and len(dips) == 8
    return cfg.ljust(4032, b'\0') + dips + bytes(56) + open(idx0, 'rb').read()
if __name__ == '__main__':
    open(sys.argv[3], 'wb').write(pack(sys.argv[1], sys.argv[2]))
