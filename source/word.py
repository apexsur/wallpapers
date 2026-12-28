# SPDX-License-Identifier: AGPL-3.0-or-later
# word.py PICTURE OUT.metal: the name's shape as distances, so that it can be a relief like the rest.
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("L"); W, H = im.size; im = im.resize((W * 2, H * 2), Image.LANCZOS); w, h = im.size; px = im.tobytes()
def edt(on):
    big = 1e12
    def line(f):
        n = len(f); v = [0] * n; z = [0.0] * (n + 1); k = 0; z[0] = -big; z[1] = big
        for q in range(1, n):
            while True:
                s = ((f[q] + q * q) - (f[v[k]] + v[k] ** 2)) / (2 * q - 2 * v[k])
                if s <= z[k] and k: k -= 1
                else: break
            k += 1; v[k] = q; z[k] = s; z[k + 1] = big
        out = [0.0] * n; k = 0
        for q in range(n):
            while z[k + 1] < q: k += 1
            out[q] = (q - v[k]) ** 2 + f[v[k]]
        return out
    cols = [line([0.0 if on(x, y) else 1e7 for y in range(h)]) for x in range(w)]
    return [line([cols[x][y] for x in range(w)]) for y in range(h)]
into, out = edt(lambda x, y: px[y * w + x] > 127), edt(lambda x, y: px[y * w + x] <= 127)
step, cap = 3, 40.0; nw, nh = w // step, h // step; v = []
for y in range(nh):
    for x in range(nw):
        s = sum(into[y * step + j][x * step + i] ** .5 - out[y * step + j][x * step + i] ** .5 for j in range(step) for i in range(step)) / step ** 2
        v.append(int(min(max(s / cap, -1), 1) * 32767))
open(sys.argv[2], "w").write(f"constant int2 WORD_SIZE = int2({nw}, {nh}); constant float WORD_CAP = {cap / w:.6f}; // in widths of the picture\nconstant short WORD[{nw * nh}] = {{{','.join(map(str, v))}}};\n")
print(nw, nh)
