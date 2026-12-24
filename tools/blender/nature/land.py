"""Ground and water of the Home village (plan: home_plan.py).
home_land: vertex red = haze with distance, green = hue of the grass.
home_water: vertex red = depth outside the painted map."""
import math
from plants import Plant, V, UP
from home_plan import BOX, bank, height, smooth


def grid():
    xs = [i * 0.8 for i in range(-28, 29)]; z = 15.2; zs = []
    while z > -28: zs.append(z); z -= 0.8
    while z > -74: zs.append(z); z -= 2.8
    x = xs[-1]; st = 1.4
    while x < 80: x += st; st *= 1.35; xs = [-x] + xs + [x]
    P = {}
    for i, x in enumerate(xs):
        for j, z in enumerate(zs):
            a, b = x, z
            for _ in range(3):                                                # corners near the water's edge move onto it
                d = bank(a, b)
                if abs(d) > 0.55 or abs(x) > 24 or z < -27: break
                gx, gz = (bank(a + .05, b) - d) / .05, (bank(a, b + .05) - d) / .05; g = gx * gx + gz * gz + 1e-6; a -= d * gx / g; b -= d * gz / g
            if math.hypot(a - x, b - z) > 0.62: a, b = x, z
            d = bank(a, b); P[i, j] = (a, b, 0.0 if abs(d) < 0.04 else d)
    return xs, zs, P


def surface(name, keep, up, col):
    p = Plant(name); xs, zs, P = grid(); H = {k: up(*q) for k, q in P.items()}
    nor = lambda x, z: V((-(up(x + .3, z, bank(x + .3, z)) - up(x - .3, z, bank(x - .3, z))) / .6, (up(x, z + .3, bank(x, z + .3)) - up(x, z - .3, bank(x, z - .3))) / .6, 1.0)).normalized(); N = {k: nor(q[0], q[1]) for k, q in P.items()}
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            ks = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; q = [P[k] for k in ks]
            if not keep([c[2] for c in q]): continue
            t = [(0, 1, 2), (0, 2, 3)] if abs(q[0][2] - q[2][2]) <= abs(q[1][2] - q[3][2]) else [(0, 1, 3), (1, 2, 3)]
            for a in t: p.face([(q[k][0], -q[k][1], H[ks[k]]) for k in a], [(.5, .5)] * 3, "white", [col(*q[k]) for k in a], 0, [N[ks[k]] for k in a])
    return p


def home_land(low=False):
    return surface("home_land", lambda d: max(d) > -1.1, height, lambda x, z, d: (smooth(-20, -62, z), 0.5 + 0.25 * math.sin(x * .55 + 2 * math.sin(z * .31)) + 0.25 * math.sin(z * .63 + 1.7 * math.sin(x * .27)), 1))


def home_water(low=False):
    return surface("home_water", lambda d: min(d) < -0.12, lambda x, z, d: -0.26, lambda x, z, d: (min(1.0, max(0.0, (-d - .26) / 2.3)),) * 3)
