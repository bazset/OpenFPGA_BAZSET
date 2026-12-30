import hashlib,re
d=open(r'pocket\roms\terracre.raw','rb').read()
want=re.search(r'md5="(\w+)"',open(r'upstream\releases\Terra Cresta (YM3526 set 1) [MD].mra').read()).group(1)
sw=bytearray(d); sw[0:0x20000:2],sw[1:0x20000:2]=d[1:0x20000:2],d[0:0x20000:2]
for n,x in [('asis',d),('swapped',bytes(sw))]: print(n,hashlib.md5(x).hexdigest(),want)
print('reset vectors',d[:8].hex())
