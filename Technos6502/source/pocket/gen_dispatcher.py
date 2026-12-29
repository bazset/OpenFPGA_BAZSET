# gen_dispatcher.py <upstream dispatcher> <out> <group> : tie the other boards off so synthesis removes them
import re, sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from groups import BOARDS, GROUPS
src, out, grp = sys.argv[1:]
keep, store = GROUPS[grp]
t = open(src, encoding='utf-8').read()
for b in BOARDS:
    if b not in keep:
        t, n = re.subn(rf'(wire is_{b} +=)[^;]*;', r"\g<1> 1'b0;", t)
        assert n == 1, b
t, n = re.subn(r"(localparam int STORE_BYTES = )'h[0-9A-Fa-f]+;", rf"\g<1>'h{store:X};", t)
assert n == 1
open(out, 'w', encoding='utf-8').write(t)
