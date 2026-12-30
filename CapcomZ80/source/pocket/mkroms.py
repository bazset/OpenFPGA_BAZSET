# mkroms.py <romdir> : build every set's .rom into pocket\roms and report failures (ROMs never leave this PC)
import os, sys, json, xml.etree.ElementTree as ET, romlib
p = os.path.dirname(os.path.abspath(__file__)); rel = os.path.join(p, '..', 'upstream', 'releases'); out = os.path.join(p, 'roms')
os.makedirs(out, exist_ok=True); sets, bad = [], []
for m in romlib.mra_list(rel):
    r = ET.fromstring(romlib.mra_text(m)); sn = r.findtext('setname'); title = os.path.splitext(os.path.basename(m))[0]
    try: img = romlib.image(r, sys.argv[1:])
    except (KeyError, AssertionError, ValueError) as e: bad.append(f'{title}: {e}'); continue
    assert sn not in [s['set'] for s in sets], sn
    open(os.path.join(out, sn + '.rom'), 'wb').write(img)
    sets.append({'set': sn, 'title': title, 'var': img[0], 'flags': img[1], 'main': '_alternatives' not in m, 'bytes': len(img),
                 'dips': romlib.dip_labels(r, romlib.defaults(r))})
json.dump(sets, open(os.path.join(p, 'sets.json'), 'w'), indent=1)
print(len(sets), 'built,', len(bad), 'failed, largest', max(s['bytes'] for s in sets)); print('\n'.join(bad))
for s in sets:
    odd = [(n, v) for n, v in s['dips'] if v.startswith('?') or 'Free' in v or (n.lower().startswith('free play') and v == 'On')]
    if odd: print('DIP', s['set'], odd)
