"""The land and the water of "আমার গ্রাম" (plan: village_plan.py), fine by the water and coarse further off.
  blender -b --python-exit-code 1 --python tools/blender/places/village_ground.py"""
import math, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, os.path.join(HERE, "..", "fishing"), os.path.join(HERE, "..", "nature")]
import bpy
import numpy as np
import fish as F, things as T
import village_plan as P
from plants import Plant

F.OUT = P.OUT; bpy.ops.wm.read_factory_settings(use_empty=True)


def axis(lo, hi, step, far, grow=1.35):
    a = list(np.arange(lo, hi + 1e-6, step)); s = step
    while a[-1] < hi + far: s *= grow; a.append(a[-1] + s)
    s = step
    while a[0] > lo - far: s *= grow; a.insert(0, a[0] - s)
    return np.array(a)


def finer(a, lo, hi):   # twice as fine by the little pond
    b = (a[:-1] + a[1:]) / 2; return np.sort(np.concatenate([a, b[(b > lo) & (b < hi)]]))


xs = finer(axis(-42, 50, 1.6, 70), -11.6, -2.8); zs = finer(axis(-54, 26, 1.6, 45), -1.4, 4.6); X, Z = np.meshgrid(xs, zs, indexing="ij"); x, z = X.copy(), Z.copy()
far = .65 * np.minimum(*np.meshgrid(np.gradient(xs), np.gradient(zs), indexing="ij"))
for _ in range(4):   # corners near the water's edge move onto it
    d = P.bank(x, z); gx, gz = (P.bank(x + .05, z) - d) / .05, (P.bank(x, z + .05) - d) / .05; g = gx * gx + gz * gz + 1e-6; near = (np.abs(d) < far) & (np.abs(X) < 60) & (np.abs(Z) < 60); x = np.where(near, x - d * gx / g, x); z = np.where(near, z - d * gz / g, z)
off = np.hypot(x - X, z - Z) > 1.1 * far; x, z = np.where(off, X, x), np.where(off, Z, z); d = P.bank(x, z); d = np.where(np.abs(d) < .06, 0, d)


def surface(name, keep, up, colour):
    p = Plant(name); h = up(x, z, d); e = .3; nx, nz = -(up(x + e, z, P.bank(x + e, z)) - up(x - e, z, P.bank(x - e, z))) / (2 * e), (up(x, z + e, P.bank(x, z + e)) - up(x, z - e, P.bank(x, z - e))) / (2 * e); c = colour(x, z, d)
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            ks = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if not keep([d[k] for k in ks]): continue
            for t in ([(0, 1, 2), (0, 2, 3)] if abs(d[ks[0]] - d[ks[2]]) <= abs(d[ks[1]] - d[ks[3]]) else [(0, 1, 3), (1, 2, 3)]):
                q = [ks[k] for k in t][::-1]; p.face([(x[k], -z[k], h[k]) for k in q], [(.5, .5)] * 3, "white", [tuple(float(v[k]) for v in c) for k in q], 0, [(nx[k], nz[k], 1.0) for k in q])
    print(name, p.tris()); T.send(p)


one = lambda x: np.ones_like(x)
surface("village_land", lambda q: max(q) > -1.1, P.height, lambda x, z, d: (np.maximum.reduce([P.smooth(-34, -78, z), P.smooth(44, 90, x), P.smooth(-38, -84, x)]), .5 + .25 * np.sin(x * .55 + 2 * np.sin(z * .31)) + .25 * np.sin(z * .63 + 1.7 * np.sin(x * .27)), one(x)))
surface("village_water", lambda q: min(q) < -.10, lambda x, z, d: np.full_like(x, -.26), lambda x, z, d: (np.clip((-d - .26) / 2.3, 0, 1),) * 3)
