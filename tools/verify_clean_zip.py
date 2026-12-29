#!/usr/bin/env python3
"""Rule 69: a Pocket ZIP holds only SD card files. No builders, scripts or loose documents."""
import glob,re,sys,zipfile
zips=sys.argv[1:] or [z for z in glob.glob('*/*Pocket.zip') if not z.startswith('Pocket_Manager')]
bad=0
for z in zips:
    for n in zipfile.ZipFile(z).namelist():
        if not re.match(r'(Cores|Platforms|Assets|Presets)/',n) or re.search(r'\.(exe|dll|py|ps1|bat|cmd|zip)$',n,re.I):
            print(f'{z}: not allowed: {n}'); bad=1
print(f'Checked {len(zips)} Pocket ZIP(s): '+('FAIL' if bad else 'clean'))
sys.exit(bad)
