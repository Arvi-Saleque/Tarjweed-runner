"""Ground and water of the mission maps, three sections for each World (plan: map_plan.py).
map_land_<n><a|b|c>: vertex red = trodden earth, green = sand, blue = light, alpha = depth of the water over it.
map_water_<n><a|b|c>: vertex red = depth."""
import math
import map_plan as M
import bpy
from mathutils import Vector as V


class Land:
    """One smooth sheet with shared corners (a third of the size of loose triangles)."""
    def __init__(self, name): self.name = name; self.v, self.n, self.c, self.f = [], [], [], []

    def tris(self): return len(self.f)

    def build(self):
        used = sorted({i for t in self.f for i in t}); at = {i: n for n, i in enumerate(used)}; me = bpy.data.meshes.new(self.name); me.from_pydata([self.v[i] for i in used], [], [tuple(at[i] for i in t) for t in self.f])
        col = me.color_attributes.new("Color", 'FLOAT_COLOR', 'POINT')
        for n, i in enumerate(used): col.data[n].color = self.c[i]
        me.shade_smooth(); me.normals_split_custom_set_from_vertices([self.n[i] for i in used]); ob = bpy.data.objects.new(self.name, me); bpy.context.scene.collection.objects.link(ob); return ob


def rows(): return [13.6, 12.6, 11.7, 10.9, 10.1, 9.3, 8.5, 7.7, 6.9, 6.1, 5.4, 4.7, 4.0, 3.4, 2.8, 2.2, 1.7, 1.22, .96, .70, .35, 0, -.35, -.70, -.96, -1.22, -1.7, -2.2, -2.8, -3.5, -4.2, -4.9, -5.6, -6.4, -7.2, -8.0, -8.9, -9.8, -10.8, -12, -13.4, -15, -17, -19.5, -22.5, -26, -30, -34]


def section(name, k, kind, water):
    p = Land(name); nx = 32; R = rows(); X = [i * M.T / nx for i in range(nx + 1)]; Q = {}
    for i, x in enumerate(X):
        for j, r in enumerate(R):
            gx = kind * M.T + x; z = r + M.way_z(k, gx) * M.smooth(12, 4, abs(r)); a, b = gx, z
            if abs(r) > 1.3 and -20 < r:
                for _ in range(3):                                            # corners near the water's edge move onto it
                    d = M.bank(k, a, b)
                    if abs(d) > .42: break
                    ga, gb = (M.bank(k, a + .05, b) - d) / .05 if 0 < i < nx else 0, (M.bank(k, a, b + .05) - d) / .05; g = ga * ga + gb * gb + 1e-6; a -= d * ga / g; b -= d * gb / g
                if math.hypot(a - gx, b - z) > .34: a, b = gx, z
            Q[i, j] = (a, b, M.bank(k, a, b))
    trees = [(q[1], q[3], 1.5 * q[4]) for q in M.plants(k, kind) if q[0] in M.HIGH]
    up = (lambda x, z, d: -.28) if water else (lambda x, z, d: M.height(k, x, z, d))
    H = {c: up(*q) for c, q in Q.items()}; N = {}; C = {}
    for c, (x, z, d) in Q.items():
        e = .3; N[c] = V((0, 0, 1)) if water else V((-(M.height(k, x + e, z) - M.height(k, x - e, z)) / (2 * e), (M.height(k, x, z + e) - M.height(k, x, z - e)) / (2 * e), 1)).normalized()
        if water: C[c] = (min(1, max(0, (-d - .26) / 2.3)),) * 3 + (1.0,); continue
        r = abs(z - M.way_z(k, x)); road = 1 - M.smooth(.70, 1.18, r); shade = 1.0
        for tx, tz, tr in trees: shade = min(shade, 1 - .42 * M.smooth(1.25 * tr, .2 * tr, math.hypot(x - kind * M.T - tx, z - tz)))
        C[c] = (road * M.smooth(-.1, .35, d), M.sand(k, x, z, d) * (1 - .92 * road), shade, min(1, max(0, (-d) / 2.3)))
    cs = list(Q); at = {c: n for n, c in enumerate(cs)}; p.v = [(Q[c][0] - kind * M.T, -Q[c][1], H[c]) for c in cs]; p.n = [N[c] for c in cs]; p.c = [C[c] for c in cs]
    for i in range(nx):
        for j in range(len(R) - 1):
            ks = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; D = [Q[c][2] for c in ks]
            if (min(D) > .12 if water else max(D) < -2.6): continue
            p.f += [tuple(at[ks[c]] for c in t) for t in ([(0, 1, 2), (0, 2, 3)] if abs(D[0] - D[2]) <= abs(D[1] - D[3]) else [(0, 1, 3), (1, 2, 3)])]
    return p


ALL = []
for _k in range(7):
    for _t in range(3):
        for _w in (False, True):
            _n = "map_%s_%d%s" % ("water" if _w else "land", _k + 1, "abc"[_t]); _f = lambda low=False, n=_n, k=_k, t=_t, w=_w: section(n, k, t, w); _f.__name__ = _n; ALL.append(_f)
