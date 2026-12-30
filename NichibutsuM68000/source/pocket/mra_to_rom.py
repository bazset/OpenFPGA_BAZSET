import os,glob,zipfile,hashlib,zlib,xml.etree.ElementTree as ET
rel=r'C:\BAZSET_BUILD\TERRACRESTA_POCKET\upstream\releases'; roms=r'C:\Users\bazba\Desktop\MisterCores\Shared Resources\roms'
os.makedirs(r'C:\BAZSET_BUILD\TERRACRESTA_POCKET\pocket\roms',exist_ok=True)
pool={}
for z in glob.glob(roms+r'\*.zip'):
    n=os.path.basename(z).lower()
    if n.startswith(('terracr','amazon','amatelas','horekid','boobhack')):
        with zipfile.ZipFile(z) as f:
            for i in f.infolist(): pool[i.CRC]=f.read(i)
for m in glob.glob(rel+r'\**\*.mra',recursive=True):
    r=ET.fromstring(open(m,encoding='utf-8-sig').read().replace(' & ',' &amp; '))
    rom=next(x for x in r.findall('rom') if x.get('index')=='0')
    out=bytearray();miss=[]
    def part(p):
        if p.get('crc'):
            c=int(p.get('crc'),16)
            if c not in pool: miss.append(p.get('name')+' '+p.get('crc')); return b'\0'
            d=pool[c]
        else:
            d=bytes.fromhex(''.join((p.text or '').split()))
        if p.get('offset'): d=d[int(p.get('offset'),0):]
        if p.get('length'): d=d[:int(p.get('length'),0)]
        return d*int(p.get('repeat','1'),0)
    for c in rom:
        if c.tag=='part': out+=part(c)
        elif c.tag=='interleave':
            ps=[(part(p),p.get('map')) for p in c]; w=int(c.get('output'))//8
            n=len(ps[0][0]); b=bytearray(n*w)
            for d,mp in ps:
                lane=w-1-mp.index('1'); b[lane::w]=d
            out+=b
        else: miss.append('TAG '+c.tag)
    md5=hashlib.md5(out).hexdigest()
    sn=r.findtext('setname'); pcb=next((x for x in r.findall('rom') if x.get('index')=='1'),None).findtext('part').strip()
    print(sn,'len',hex(len(out)),'md5ok',md5==rom.get('md5'),'pcb',pcb,r.findtext('rotation'),r.find('switches').get('default'),'missing',miss)
    if not miss: open(rf'C:\BAZSET_BUILD\TERRACRESTA_POCKET\pocket\roms\{sn}.raw','wb').write(out)
