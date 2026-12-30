import sys
tbl = bytes(int(f"{i:08b}"[::-1], 2) for i in range(256))
src, dst = sys.argv[1], sys.argv[2]
with open(src, "rb") as f:
    data = f.read()
out = data.translate(tbl)
with open(dst, "wb") as f:
    f.write(out)
print(f"{src} -> {dst} ({len(out)} bytes, bit-reversed per byte)")
