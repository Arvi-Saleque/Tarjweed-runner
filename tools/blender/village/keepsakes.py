"""What a child keeps (P3 scene 13D): the photo album on its table, the plants of the letter garden, and small things
for the album's pictures and Doel's nest. Front faces -y.

The garden's plants: petals are painted in pure greys, and the game gives every plant its own flower colour
(scripts/ui/garden_plants.gd); everything that has a colour here keeps it."""
import math, random
from kit import *
from places import TEAK, TEAK_D, TEAK_L, GOLD_L

ALL = ["album_table", "garden_bed", "garden_sign", "plant_seed", "plant_sprout", "plant_big", "plant_bud", "bloom_joba", "bloom_golap", "bloom_gada", "bloom_surjo", "bloom_rongon", "bloom_chondro", "bloom_shiuli",
       "big_hook", "play_ball", "tea_cup", "tea_bowl", "little_chair", "hand_umbrella", "marble_bowl", "snail", "sweet_plate", "two_eggs", "water_drop", "low_table", "thing_feather", "thing_kash", "thing_bokul", "thing_joba", "thing_leaf",
       "great_nest_0", "great_nest_1", "great_nest_2", "great_nest_3", "great_bough", "mango_spray"]
sin, cos, pi, TAU = math.sin, math.cos, math.pi, 2 * math.pi
LEAF_D, LEAF_M, LEAF_L = (.16, .44, .16), (.26, .60, .20), (.52, .78, .28); SOIL, SOIL_D = (.44, .28, .18), (.32, .20, .13); BRASS = (.93, .68, .26); LEATHER = (.46, .24, .13); PAGE = (1.0, .955, .85)


def grey(k): return (k, k, k)


def petal(m, L, W, base, tip, up=.0, curl=.3, fold=.06, n=3, sharp=.75, back=False, blunt=0.0):
    """A leaf or petal from 0 along +y, its face to +z. up: how much it bows, curl: how far its tip bends down,
    blunt: how wide the tip is (0 pointed)."""
    row = []
    for i in range(n + 1):
        t = i / n; w = W * max(0, sin(pi * min(1, .10 + .90 * t) ** sharp)) ** .8 if i < n else W * blunt; y = L * t * (1 - .12 * curl * t); z = up * sin(pi * t * .8) * L - curl * L * t * t * .5
        e = L * .10 * blunt * (i == n); row.append(((-w, y - e, z + fold * w * 2), (0, y + e, z), (w, y - e, z + fold * w * 2), mix(base, tip, t), t))
    for a, b in zip(row, row[1:]):
        for s in (0, 1):
            p = [a[s], a[s + 1], b[s + 1], b[s]]; c = [a[3], a[3], b[3], b[3]]
            if b[4] == 1 and not blunt: p, c = p[:3], c[:3]
            if s == 1 and b[4] == 1 and not blunt: p = [a[1], a[2], b[1]]
            m.face(p, [(0, .5)] * len(p), "white", c, True)
            if back: m.face(p[::-1], [(0, .5)] * len(p), "white", [mul(q, .82) for q in c][::-1], True)


def ring(m, many, at, elev, L, W, base, tip, turn=0.0, **k):
    for i in range(many): m.push(at, TAU * i / many + turn, 1, elev); petal(m, L, W, base, tip, **k); m.pop()


def ball(m, at, r, c, n=10, k=6): c = [c[i * len(c) // k] for i in range(k)] if isinstance(c, list) else c; m.lathe(at, [(r * sin(pi * i / k), -r * cos(pi * i / k)) for i in range(k + 1)], n, "white", c)


def bush(m, h, whorls, L, W, seed=1, stems=1):
    """Stems with leaves in rounds, the largest below."""
    rd = random.Random(seed)
    for s in range(stems):
        a = TAU * s / stems + .6; x, y = (.10 * cos(a), .10 * sin(a)) if stems > 1 else (0, 0); m.pole((x * .3, y * .3, 0), (x * 1.6, y * 1.6, h), .032, .018, "white", mul(LEAF_M, .82), 6)
    for k in range(whorls):
        f = k / max(1, whorls - 1); z = h * (.14 + .72 * f); q = 5 if k < whorls - 1 else 4
        for i in range(q):
            a = TAU * i / q + k * .7 + rd.uniform(-.2, .2); g = 1 - .42 * f; m.push((.03 * sin(-a), .03 * cos(a), z), a, g * rd.uniform(.9, 1.15), .72 + .30 * f + rd.uniform(-.1, .1)); petal(m, L * 1.22, W * 1.05, LEAF_D, LEAF_M if (i + k) % 3 else LEAF_L, .16, .75, .10); m.pop()


def done(m, reach=.35, strength=.34): m.bake(24, reach, strength); m.baked = True; return m


# -- the garden ----------------------------------------------------------------

def garden_bed():
    """A raised bed 8.6 long, 2.1 deep, a border of bricks, soil at .34."""
    m = Model("garden_bed"); X, Y, H = 4.3, 1.05, .34; rd = random.Random(5); n = 22; q = 6
    hz = lambda i, j: H - .02 + (0 if i in (0, n) or j in (0, q) else .07 * abs(sin(i * 1.9)) + .05 * sin(j * 2.4 + i))
    for i in range(n):
        for j in range(q):
            P = lambda a, b: (-X + .16 + (2 * X - .32) * a / n, -Y + .16 + (2 * Y - .32) * b / q, hz(a, b)); c = mix(SOIL, SOIL_D, rd.random()); m.face([P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)], [(0, .5)] * 4, "white", c, True)
    def side(x0, y0, x1, y1):
        L = math.hypot(x1 - x0, y1 - y0); k = round(L / .46)
        for r in range(2):
            for i in range(k):
                f = (i + .5) / k; c = mix((.80, .40, .28), (.66, .30, .22), rd.random()); a = math.atan2(y1 - y0, x1 - x0); m.box((x0 + (x1 - x0) * f, y0 + (y1 - y0) * f, .10 + .20 * r), (L / k - .025, .22, .18), "white", mul(c, rd.uniform(.92, 1.06)), 0, a, skip="bottom")
    side(-X, -Y, X, -Y); side(-X, Y, X, Y); side(-X, -Y, -X, Y); side(X, -Y, X, Y); return m


def garden_sign():
    """A cream board on a stick; its middle at (0, 0, .62), .86 x .58."""
    m = Model("garden_sign"); m.box((0, .035, .31), (.09, .06, .66), "wood", TEAK, .01, along='z'); m.box((0, 0, .62), (.92, .06, .64), "wood", TEAK, .06); m.box((0, -.032, .62), (.82, .03, .54), "white", (1, .965, .86), .04); return m


def plant_seed():
    m = Model("plant_seed"); m.lathe((0, 0, -.04), [(.42, 0), (.34, .10), (.18, .17), (0, .19)], 14, "white", [SOIL_D, SOIL, mul(SOIL, 1.1)]); m.push((.02, -.10, .165), .5, (1, 1.5, .8)); ball(m, (0, 0, 0), .085, (.96, .80, .48)); m.pop(); return done(m)


def plant_sprout():
    m = Model("plant_sprout"); m.lathe((0, 0, -.04), [(.34, 0), (.24, .08), (0, .13)], 12, "white", [SOIL_D, SOIL]); m.pole((0, 0, 0), (.02, 0, .40), .026, .018, "white", LEAF_L, 6)
    for a, L in ((pi / 2 + .2, .40), (-pi / 2 + .1, .36)): m.push((.02, 0, .38), a, 1, .62); petal(m, L, .13, LEAF_M, LEAF_L, .14, .8, .10); m.pop()
    m.push((.02, 0, .40), .3, 1, 1.2); petal(m, .20, .06, LEAF_L, LEAF_L); m.pop(); return done(m)


def plant_big():
    m = Model("plant_big"); bush(m, .92, 4, .46, .15, 3, 2); return done(m)


def bud(m, at, s, tilt=.25):
    m.push(at, 0, s, tilt); m.lathe((0, 0, 0), [(.05, 0), (.105, .09), (.085, .21), (.02, .31), (0, .32)], 10, "white", [grey(.80), grey(.95), grey(1), grey(1)])
    ring(m, 5, (0, 0, .0), 1.25, .20, .05, LEAF_D, LEAF_L, curl=-.2, n=2); m.pop()


def plant_bud():
    m = Model("plant_bud"); bush(m, .92, 4, .44, .14, 3, 2); m.pole((0, 0, .85), (0, -.04, 1.06), .022, .018, "white", LEAF_M, 6); bud(m, (0, -.04, 1.05), 1.15); m.pole((.1, 0, .7), (.24, -.12, .86), .018, .014, "white", LEAF_M, 6); bud(m, (.24, -.12, .86), .75, .5); return done(m)


def head(m, at, s=1.0, tilt=.95, turn=0.0): m.push(at, turn, s, tilt)


def bloom_joba():
    m = Model("bloom_joba"); bush(m, .90, 4, .46, .155, 3, 2)
    def one(at, s, turn=0.0):
        head(m, at, s, .95, turn); ring(m, 5, (0, 0, 0), .42, .44, .25, grey(.60), grey(1), up=.16, curl=.6, fold=.10, n=4, sharp=.62, blunt=.62); m.pole((0, 0, 0), (0, 0, .36), .020, .016, "white", (1, .74, .50), 6)
        for k in range(7): a = k * 2.4; ball(m, (.045 * cos(a), .045 * sin(a), .22 + .024 * k), .024, (1, .84, .24), 6, 4)
        m.pop()
    m.pole((0, 0, .85), (0, -.12, 1.06), .026, .022, "white", LEAF_M, 6); one((0, -.13, 1.08), 1.0); bud(m, (.30, -.05, .82), .7, .4); return done(m)


def bloom_golap():
    m = Model("bloom_golap"); bush(m, .90, 4, .36, .15, 5, 2)
    def one(at, s, turn=0.0):
        head(m, at, s, .80, turn); ball(m, (0, 0, .10), .10, grey(.62), 10)
        for n, e, L, W, g, z in ((4, 1.35, .22, .13, .74, .02), (5, 1.02, .28, .16, .84, .01), (6, .62, .34, .18, .93, 0), (7, .28, .38, .19, 1.0, -.01)): ring(m, n, (0, 0, z), e, L, W, grey(g * .74), grey(g), n * .4, up=.30, curl=.35, fold=.16, sharp=.55, blunt=.62)
        ring(m, 5, (0, 0, -.04), -.1, .26, .05, LEAF_D, LEAF_L, n=2); m.pop()
    m.pole((0, 0, .85), (0, -.08, 1.05), .026, .022, "white", LEAF_M, 6); one((0, -.10, 1.08), 1.0); one((.32, -.10, .80), .58, .5); return done(m)


def bloom_gada():
    m = Model("bloom_gada"); bush(m, .86, 4, .34, .09, 7, 3)
    def one(at, s, turn=0.0):
        head(m, at, s, .75, turn)
        for n, e, L, g, z in ((13, .10, .32, .90, 0), (12, .42, .29, 1.0, .03), (9, .82, .24, .94, .06), (6, 1.25, .18, .84, .08)): ring(m, n, (0, 0, z), e, L, .072, grey(g * .72), grey(g), n * .3, up=.22, curl=.5, fold=.2, n=2, sharp=.42, blunt=.85)
        m.lathe((0, 0, -.10), [(.03, 0), (.09, .06), (.10, .11)], 8, "white", LEAF_M); m.pop()
    for at, s, t in (((-.10, -.10, 1.08), 1.0, -.15), ((.30, -.16, .88), .82, .3), ((-.36, -.02, .82), .66, -.4)): m.pole((at[0] * .4, at[1] * .4, .6), at, .022, .020, "white", LEAF_M, 6); one(at, s, t)
    return done(m)


def bloom_surjo():
    m = Model("bloom_surjo"); m.pole((0, 0, 0), (.02, .04, 1.32), .042, .034, "white", LEAF_M, 7, bend=.01, segs=2)
    for k, (z, a, L) in enumerate(((.26, .9, .56), (.42, -1.5, .54), (.60, 2.6, .48), (.78, -.3, .42), (.94, 1.7, .36))): m.push((0, 0, z), a, 1, .45); petal(m, L, .21, LEAF_D, LEAF_M, .12, .9, .08); m.pop()
    head(m, (.02, -.06, 1.38), 1.0, 1.15); ring(m, 15, (0, 0, 0), .10, .50, .085, grey(.80), grey(1), up=.1, curl=.2); ring(m, 15, (0, 0, .015), .28, .44, .08, grey(.74), grey(.96), .21, up=.1, curl=.2)
    m.lathe((0, 0, 0), [(.23, 0), (.225, .06), (.15, .095), (0, .085)], 18, "white", [(.42, .24, .10), (.34, .18, .08), (.56, .36, .12)]); ring(m, 9, (0, 0, -.03), -.05, .34, .08, LEAF_D, LEAF_M, n=2); m.pop(); return done(m)


def bloom_rongon():
    m = Model("bloom_rongon"); bush(m, .84, 4, .42, .15, 9, 2)
    def one(at, s, turn=0.0):
        head(m, at, s, .70, turn); rd = random.Random(3)
        for k in range(19):
            f = (k + .5) / 19; e = math.acos(1 - .92 * f); a = k * 2.39996; d = (sin(e) * cos(a), sin(e) * sin(a), cos(e)); p = tuple(.27 * x for x in d); m.pole((0, 0, .02), tuple(.95 * x for x in p), .010, .008, "white", (.92, .46, .30), 5, caps=False)
            q = Vector(d).to_track_quat('Z', 'Y').to_matrix().to_4x4(); m.stack.append(m.stack[-1] @ Matrix.Translation(p) @ q); g = rd.uniform(.82, 1.0); ring(m, 4, (0, 0, 0), .20, .115, .042, grey(g * .8), grey(g), rd.random(), n=2, curl=.2, blunt=.5); m.push((0, 0, .012)); m.face([(-.016, -.016, 0), (.016, -.016, 0), (.016, .016, 0), (-.016, .016, 0)], [(0, .5)] * 4, "white", (1, .86, .36)); m.pop(); m.stack.pop()
        m.pop()
    for at, s, t in (((-.04, -.08, 1.02), 1.0, 0), ((.34, -.12, .80), .72, .4)): m.pole((at[0] * .4, at[1] * .4, .6), at, .022, .018, "white", LEAF_M, 6); one(at, s, t)
    return done(m)


def bloom_chondro():
    m = Model("bloom_chondro"); bush(m, .86, 4, .36, .13, 11, 2)
    def one(at, s, turn=0.0):
        head(m, at, s, .85, turn)
        for n, e, L, g, z in ((16, .02, .40, 1.0, 0), (14, .32, .37, .95, .02), (11, .66, .32, .90, .04), (8, 1.05, .25, .82, .05), (4, 1.4, .18, .72, .05)): ring(m, n, (0, 0, z), e, L, .045, grey(g * .76), grey(g), n * .37, up=.20, curl=-.25, fold=.4, n=2, blunt=.5)
        m.pop()
    for at, s, t in (((.02, -.10, 1.08), 1.0, 0), ((-.34, -.08, .84), .68, -.4)): m.pole((at[0] * .4, at[1] * .4, .6), at, .022, .018, "white", LEAF_M, 6); one(at, s, t)
    return done(m)


def bloom_shiuli():
    m = Model("bloom_shiuli"); bush(m, 1.0, 5, .38, .15, 13, 2)
    for k, (x, y, z, s, t) in enumerate(((0, -.22, 1.08, 1.0, 0), (-.32, -.16, .90, .92, -.4), (.32, -.18, .94, .95, .4), (-.10, -.34, .74, .86, -.1), (.26, -.32, .64, .80, .3), (-.38, -.24, .58, .74, -.3))):
        head(m, (x, y, z), s, 1.0, t); m.pole((0, 0, -.12), (0, 0, .02), .018, .034, "white", (1, .48, .08), 7); ring(m, 6, (0, 0, .01), .16, .20, .072, grey(.93), grey(1), k * .5, up=.12, curl=.2, blunt=.45); m.lathe((0, 0, .018), [(.045, 0), (.02, .02), (0, .02)], 8, "white", (1, .50, .08)); m.pop()
    return done(m)


# -- the album -----------------------------------------------------------------

def album_table():
    """An open album seen from above, on the wooden table of a village house. Pages: x -4.1..4.1, y -2.75..2.75."""
    m = Model("album_table"); rd = random.Random(8)
    for k in range(9): y = -5.4 + 1.35 * k; m.box((0, y, -.10), (22, 1.32, .20), "wood", mul(TEAK, rd.uniform(.86, 1.02)), .02, u_m=3.4, along='x')
    W, D, H = 4.1, 2.75, .34
    m.box((0, 0, .05), (2 * W + .62, 2 * D + .56, .10), "white", LEATHER, .05); m.box((0, 0, .06), (.60, 2 * D + .60, .12), "white", mul(LEATHER, .78), .04)
    for sx in (-1, 1):                                                                                                       # brass corners on the cover
        for sy in (-1, 1): x, y = sx * (W + .31), sy * (D + .28); p = [(x, y, .112), (x - sx * .85, y, .112), (x, y - sy * .85, .112)]; p = p if sx * sy < 0 else p[::-1]; m.face(p, [(0, .5)] * 3, "white", BRASS); m.box((x - sx * .42, y + sy * .005, .055), (.86, .03, .125), "white", BRASS); m.box((x + sx * .005, y - sy * .42, .055), (.03, .86, .125), "white", BRASS)
    n = 18; prof = lambda t: H * (1 - math.exp(-t * 17)) * (1 - .30 * t ** 1.6) + .11
    for s in (-1, 1):
        for lay in range(6):                                                                                                 # leaves of the block, one under the other
            k = 1 - lay / 6; out = .035 * lay; c = mul(PAGE, .98 - .05 * (lay % 2) - .02 * lay)
            for i in range(n):
                t0, t1 = (i / n) ** 1.7, ((i + 1) / n) ** 1.7; f = lambda t: (s * (W + out) * t, prof(t) * k + .11 * (1 - k)); (x0, z0), (x1, z1) = f(t0), f(t1); d = D + out * .6; sh = lambda t: mul(c, .66 + .34 * min(1, t * 6.5))
                if lay == 0:
                    q = [(x0, -d, z0), (x1, -d, z1), (x1, d, z1), (x0, d, z0)]; g = [sh(t0), sh(t1), sh(t1), sh(t0)]; q, g = (q, g) if s > 0 else (q[::-1], g[::-1]); m.face(q, [(0, .5)] * 4, "white", g, True)
                zb0, zb1 = z0 - .05, z1 - .05; q = [(x0, -d, zb0), (x1, -d, zb1), (x1, -d, z1), (x0, -d, z0)]; q = q if s > 0 else q[::-1]; m.face(q, [(0, .5)] * 4, "white", mul(c, .90))
            x1, z1 = s * (W + out), prof(1) * k + .11 * (1 - k); q = [(x1, -D - out * .6, z1 - .05), (x1, D + out * .6, z1 - .05), (x1, D + out * .6, z1), (x1, -D - out * .6, z1)]; m.face(q if s > 0 else q[::-1], [(0, .5)] * 4, "white", mul(c, .86))
    # A line of gold around each page, small curls in its corners.
    zt = lambda x: prof(min(1, abs(x) / W)) + .006
    for s in (-1, 1):
        for (xa, ya), (xb, yb) in (((.55, -2.5), (3.85, -2.5)), ((.55, 2.5), (3.85, 2.5)), ((3.85, -2.5), (3.85, 2.5)), ((.55, -2.5), (.55, 2.5))):
            for i in range(8):
                f0, f1 = i / 8, (i + 1) / 8; p0 = (s * (xa + (xb - xa) * f0), ya + (yb - ya) * f0); p1 = (s * (xa + (xb - xa) * f1), ya + (yb - ya) * f1); d = Vector((p1[0] - p0[0], p1[1] - p0[1])).normalized(); w = Vector((-d.y, d.x)) * .016
                q = [(p0[0] - w.x, p0[1] - w.y, zt(p0[0])), (p1[0] - w.x, p1[1] - w.y, zt(p1[0])), (p1[0] + w.x, p1[1] + w.y, zt(p1[0])), (p0[0] + w.x, p0[1] + w.y, zt(p0[0]))]; m.face(q, [(0, .5)] * 4, "white", (.86, .70, .40))
        for sx in (0, 1):
            for sy in (-1, 1):
                cx, cy = s * (.55 + 3.30 * sx), sy * 2.5; ix, iy = (1 if sx == 0 else -1) * s, -sy
                for r0, a0 in ((.34, 0), (.20, .5)):
                    pts = [(cx + ix * (.10 + r0 * (1 - cos(a)) + a0 * .3), cy + iy * (.10 + r0 * sin(a) + a0 * .1)) for a in [pi * .9 * k / 7 for k in range(8)]]
                    for p0, p1 in zip(pts, pts[1:]): d = (Vector(p1) - Vector(p0)).normalized(); w = Vector((-d.y, d.x)) * .017; q = [(p0[0] - w.x, p0[1] - w.y), (p1[0] - w.x, p1[1] - w.y), (p1[0] + w.x, p1[1] + w.y), (p0[0] + w.x, p0[1] + w.y)]; m.face([(x, y, zt(x)) for x, y in q], [(0, .5)] * 4, "white", (.82, .64, .34))
    # A ribbon in the gutter, a stitched cloth, a brass pot, two old books and a tray of cane.
    m.box((.05, -3.1, .13), (.13, .9, .02), "white", RED, 0, .06)
    m.push((-6.7, .7, .012), .10); m.box((0, 0, 0), (3.6, 6.2, .024), "white", (1, .97, .90), .006)
    for y in (-2.85, 2.85): m.face([(-1.8, y - .2, .016), (1.8, y - .2, .016), (1.8, y + .2, .016), (-1.8, y + .2, .016)], [(0, .04), (3.6 / um("border", .4), .04), (3.6 / um("border", .4), .96), (0, .96)], "border", (1, .60, .55))
    for x in (-1.56, 1.56):
        for i in range(26): m.box((x, -2.5 + .2 * i, .016), (.05, .12, .010), "white", RED, 0, skip="bottom")
    for x, y, c in ((-.7, -1.5, RED), (.7, -1.5, (.20, .46, .66)), (-.7, 0, (.20, .46, .66)), (.7, 0, RED), (-.7, 1.5, RED), (.7, 1.5, (.20, .46, .66))):
        for i in range(8): a = TAU * i / 8; m.push((x + .20 * cos(a), y + .20 * sin(a), .02), a - pi / 2); petal(m, .26, .075, c, c, curl=0, fold=0, n=2); m.pop()
    m.pop(); m.lathe((-6.3, 3.35, .02), [(.42, 0), (.50, .10), (.86, .48), (.92, .80), (.70, 1.14), (.50, 1.26), (.62, 1.42), (.72, 1.46), (.66, 1.50), (.44, 1.30)], 26, "white", [mul(BRASS, .72), mul(BRASS, .84), BRASS, mul(BRASS, 1.06), BRASS, mul(BRASS, .84), BRASS, mul(BRASS, 1.1), (.40, .28, .12)])
    for k, (c, r) in enumerate(((.28, .10), (.16, -.06))): col = [(.20, .42, .32), (.62, .24, .20)][k]; m.push((6.75, 2.35, .02 + .40 * k), r + .25); m.box((0, 0, .18), (2.0, 2.7, .34), "white", PAGE, 0); m.box((0, 0, .02), (2.1, 2.8, .05), "white", col, .01); m.box((0, 0, .36), (2.1, 2.8, .05), "white", col, .01); m.box((-1.04, 0, .19), (.06, 2.8, .38), "white", mul(col, .85), .01); m.box((.1, 0, .388), (1.2, 1.7, .008), "white", BRASS, 0); m.box((.1, 0, .393), (1.1, 1.6, .008), "white", col, 0); m.pop()
    m.push((6.6, -2.2, .02)); [m.lathe((0, 0, 0), [(r, z), (max(r - .22, 0), z + .004)], 28, "white", c) for r, z, c in ((1.30, .06, (.95, .78, .50)), (1.08, .058, (.80, .34, .28)), (.86, .056, (.95, .80, .54)), (.64, .054, (.24, .48, .42)), (.42, .052, (.95, .80, .54)), (.20, .050, (.80, .34, .28)))]; m.lathe((0, 0, 0), [(1.30, .06), (1.42, .16), (1.36, .18), (1.24, .07)], 28, "thatch", (.92, .74, .48), .1, 8); m.pop()
    m.bake(26, .8, .42, False); m.baked = True; return m


# -- small things for the pictures -----------------------------------------------

def tube(m, pts, r, c, n=7):
    for a, b in zip(pts, pts[1:]): m.pole(a, b, r, r, "white", c, n, caps=False)
    ball(m, pts[0], r, c, n, 4); ball(m, pts[-1], r, c, n, 4)


def big_hook():
    m = Model("big_hook"); c = (.72, .76, .80); p = [(0, 0, 1.5), (0, 0, .75)] + [(-.36 + .36 * cos(a), 0, .75 - .42 * sin(a)) for a in [pi * k / 9 for k in range(1, 10)]] + [(-.72, 0, .98)]; tube(m, p, .055, c); m.pole((-.72, 0, .98), (-.56, 0, .74), .05, .008, "white", c, 6)
    m.push((0, 0, 1.6), 0, 1, pi / 2); m.lathe((0, 0, -.05), [(.07, 0), (.13, 0), (.13, .10), (.07, .10), (.07, 0)], 14, "white", c); m.pop(); m.pole((0, 0, 1.7), (.05, 0, 4.2), .014, .014, "white", (.95, .95, .92), 5); return m


def play_ball():
    m = Model("play_ball"); r = .34; k = 10; n = 16; cs = ((.92, .26, .22), (1, .97, .9), (.20, .56, .82), (1, .80, .24))
    for i in range(k):
        for j in range(n):
            P = lambda a, b: (r * sin(pi * a / k) * cos(TAU * b / n), r * sin(pi * a / k) * sin(TAU * b / n), r - r * cos(pi * a / k)); q = [P(i, j), P(i, j + 1), P(i + 1, j + 1), P(i + 1, j)]; q = q[1:] if i == 0 else q[:3] if i == k - 1 else q; m.face(q, [(0, .5)] * len(q), "white", cs[j // 2 % 4] if 0 < i < k - 1 else (1, .97, .9), True)
    return m


def cup(m, r, h, c, band, tea=(.62, .28, .10), saucer=True):
    if saucer: m.lathe((0, 0, 0), [(r * .7, 0), (r * 1.75, .10), (r * 1.80, .13), (r * 1.60, .12), (r * .7, .05), (0, .05)], 24, "white", [mul(c, .8), c, c, band, c])
    z = .05 if saucer else 0; m.lathe((0, 0, z), [(r * .52, 0), (r * .60, .03), (r * .92, h * .5), (r, h), (r * .94, h), (r * .90, h * .86)], 24, "white", [c, c, band, c, mul(c, .9)]); m.lathe((0, 0, z), [(r * .92, h * .86), (0, h * .865)], 24, "white", tea)


def handle(m, x, z, r, c, s=1):
    tube(m, [(x + s * r * sin(a) * .9, 0, z + r * cos(a)) for a in [pi * k / 8 for k in range(9)]], .038, c, 6)


def tea_cup(): m = Model("tea_cup"); c = (1, .98, .94); cup(m, .46, .62, c, (.20, .56, .42)); handle(m, .42, .40, .19, c); return m
def tea_bowl(): m = Model("tea_bowl"); c = (1, .95, .86); cup(m, .70, .62, c, (.86, .34, .24), saucer=False); handle(m, .64, .36, .17, c); handle(m, -.64, .36, .17, c, -1); return m


def little_chair():
    m = Model("little_chair"); c, d = (.20, .60, .52), (.98, .76, .28)
    for x in (-.36, .36): m.box((x, .34, .78), (.09, .09, 1.56), "wood", c, .02, along='z'); m.box((x, -.34, .30), (.09, .09, .60), "wood", c, .02, along='z'); m.box((x, 0, .26), (.06, .62, .06), "wood", c, .01)
    m.box((0, 0, .63), (.88, .84, .08), "wood", d, .03); [m.box((0, .34, z), (.70, .05, .17), "wood", d, .02) for z in (.98, 1.38)]; [ball(m, (x, .34, 1.60), .07, d, 8, 5) for x in (-.36, .36)]; return m


def hand_umbrella():
    """Open, its crook down at 0."""
    m = Model("hand_umbrella"); R, Z, n = 1.05, 1.80, 16; cs = ((.90, .26, .28), (1, .82, .30)); pr = [(.0, .62), (.40, .54), (.74, .34), (1.0, 0)]
    for k in range(3):
        for i in range(n):
            P = lambda q, j: (R * pr[q][0] * cos(TAU * j / n), R * pr[q][0] * sin(TAU * j / n), Z + pr[q][1] * R * (1 if q < 3 else 1) - (.10 if q == 3 and j % 2 else 0)); q = [P(k + 1, i), P(k + 1, i + 1), P(k, i + 1), P(k, i)]; q = q[:3] if k == 0 else q; c = cs[i // 2 % 2]; m.face(q, [(0, .5)] * len(q), "white", c, True); m.face(q[::-1], [(0, .5)] * len(q), "white", mul(c, .72), True)
    m.pole((0, 0, .22), (0, 0, Z + .72), .030, .024, "white", (.34, .24, .18), 8); tube(m, [(-.17 + .17 * cos(a), 0, .22 - .17 * sin(a)) for a in [pi * k / 8 for k in range(9)]] + [(-.34, 0, .30)], .042, (.62, .30, .14)); ball(m, (0, 0, Z + .74), .05, cs[1], 8, 5); return m


def marble_bowl():
    m = Model("marble_bowl"); c = (.80, .42, .26); m.lathe((0, 0, 0), [(.34, 0), (.40, .06), (.78, .34), (.94, .60), (.98, .66), (.90, .66), (.72, .38), (.36, .14), (0, .12)], 28, "plaster", [mul(c, .8), c, c, (1, .90, .70), c, mul(c, .9), mul(c, .8), mul(c, .7)]); ball(m, (0, 0, .86), .24, [(.10, .36, .78), (.12, .44, .86), (.30, .66, .98), (.98, .86, .40), (.30, .66, .98), (.66, .88, 1), (.95, .99, 1)], 18, 8); return m


def snail():
    m = Model("snail"); b, s = (.80, .62, .38), (.92, .46, .22); p = [(.95, 0, .06), (.55, 0, .12), (0, 0, .15), (-.45, 0, .17), (-.70, 0, .30), (-.80, 0, .52)]
    for (a, q), (r0, r1) in zip(zip(p, p[1:]), ((.03, .14), (.14, .19), (.19, .19), (.19, .17), (.17, .15))): m.pole(a, q, r0, r1, "white", b, 10, caps=False)
    ball(m, (-.82, 0, .58), .17, b, 12); [(m.pole((-.86, y, .68), (-1.0, y * 2.2, .98), .026, .02, "white", b, 6), ball(m, (-1.0, y * 2.2, 1.0), .05, (.20, .14, .10), 8, 5)) for y in (-.07, .07)]
    m.push((.10, 0, .62), 0, 1, pi / 2); t0 = 0
    pts = [((.50 - .42 * (k / 40)) * cos(TAU * 2.1 * k / 40 + 2.6), (.50 - .42 * (k / 40)) * sin(TAU * 2.1 * k / 40 + 2.6), 0, .19 - .13 * k / 40) for k in range(41)]
    m.lathe((0, 0, -.06), [(0, 0), (.46, .02), (.46, .10), (0, .12)], 22, "white", mul(s, .75))
    for a, q in zip(pts, pts[1:]): m.pole(a[:3], q[:3], a[3], q[3], "white", mix(s, (1, .88, .58), .5 + .5 * sin(pts.index(a) * 1.1)), 9, caps=False)
    m.pop(); return m


def sweet_plate():
    m = Model("sweet_plate"); c = (1, .97, .90); m.lathe((0, 0, 0), [(.5, 0), (.95, .10), (1.08, .16), (1.04, .18), (.86, .11), (0, .08)], 30, "white", [c, c, (.20, .56, .42), c, c]); m.lathe((0, 0, .02), [(.80, .085), (0, .09)], 26, "white", (1, .88, .56))
    for x, y in ((-.34, .12), (.36, .16), (0, -.34)): ball(m, (x, y, .38), .30, [(.95, .86, .68), (1, .95, .84), (1, .98, .92), (1, 1, .97)], 18, 9)
    ball(m, (0, .04, .82), .27, [(.95, .86, .68), (1, .95, .84), (1, .98, .92), (1, 1, .97)], 18, 9); return m


def water_drop():
    """A drop of water, .5 wide, its tip up; the middle at 0."""
    m = Model("water_drop"); n = 26; c = [mix((.10, .46, .86), (.62, .88, 1), (k / n) ** .8) for k in range(n)]
    m.lathe((0, 0, 0), [(max(0, .25 * sin(pi * k / n) * (1 if k < n * .5 else abs(sin(pi * k / n)) ** .7)), -.25 * cos(pi * k / n) * (1 if k < n * .5 else 1.75)) for k in range(n + 1)], 28, "white", c); return done(m, .1, .03)


def low_table():
    """A plain table 1.7 x .9, its top at .80, a cloth of red and white across it."""
    m = Model("low_table"); [m.box((0, -.30 + .30 * k, .77), (1.7, .29, .06), "wood", mul(TEAK_L, (.94, 1, .97)[k]), .01, u_m=1.8) for k in range(3)]; m.box((0, 0, .69), (1.5, .74, .10), "wood", TEAK, .01); [m.box((x, y, .32), (.10, .10, .64), "wood", TEAK_D, .015, along='z') for x in (-.70, .70) for y in (-.32, .32)]
    m.box((0, 0, .804), (.96, .94, .010), "white", (1, .97, .90), 0); m.face([(-.48, -.472, .50), (.48, -.472, .50), (.48, -.472, .805), (-.48, -.472, .805)], [(0, .5)] * 4, "white", (1, .97, .90)); m.face([(-.48, -.476, .52), (.48, -.476, .52), (.48, -.476, .68), (-.48, -.476, .68)], [(0, .04), (.96 / um("border", .16), .04), (.96 / um("border", .16), .96), (0, .96)], "border", (1, .62, .56)); return m


def two_eggs():
    m = Model("two_eggs"); rd = random.Random(2); egg = lambda x, r: (m.push((x, 0, .10), 0, 1, 0, r), m.lathe((0, 0, 0), [(.17 * sin(pi * k / 9) * (1.06 - .12 * k / 9), .42 * (1 - cos(pi * k / 9)) * .5) for k in range(10)], 16, "white", [(.93, .88, .78), (.98, .95, .87)] + [(1, .98, .92)] * 7), m.pop())
    egg(-.20, -.18); egg(.20, .18)
    for k in range(26): a = rd.uniform(0, TAU); r = rd.uniform(.25, .62); b = a + rd.uniform(1.2, 1.9); m.pole((r * cos(a), r * sin(a) * .6, .03 + rd.random() * .10), (r * cos(b), r * sin(b) * .6, .03 + rd.random() * .12), .014, .010, "white", mix((.93, .76, .40), (.76, .56, .26), rd.random()), 5, caps=False)
    return m


# -- things for Doel's nest (the others are in places.py) -----------------------------

def thing_feather():
    """Black and white, as her own. Along x, .9 long."""
    m = Model("thing_feather"); w = lambda t: .13 * max(0, sin(pi * min(1, .06 + .94 * t) ** .8)) ** .7; n = 12; z = lambda t: .06 + .10 * t * t
    for i in range(n):
        t0, t1 = i / n, (i + 1) / n; x0, x1 = -.28 + .72 * t0, -.28 + .72 * t1
        for s in (-1, 1): q = [(x0, 0, z(t0)), (x1, 0, z(t1)), (x1 + .06, s * w(t1), z(t1) + .02), (x0 + .06, s * w(t0), z(t0) + .02)]; q = q if s > 0 else q[::-1]; c = (.13, .15, .20) if t0 > .42 or s > 0 and t0 > .28 else (.97, .97, .95); c = mul(c, .90 if i % 2 else 1.0); m.face(q, [(0, .5)] * 4, "white", c, True); m.face(q[::-1], [(0, .5)] * 4, "white", mul(c, .85), True)
    m.pole((-.46, 0, .05), (.42, 0, .15), .013, .005, "white", (.98, .96, .88), 5); return m


def thing_leaf():
    """Three mango leaves on a stalk. Along x, .9 long."""
    m = Model("thing_leaf"); m.pole((-.44, 0, .05), (-.16, 0, .07), .016, .012, "white", (.52, .44, .24), 5)
    for a, L, z in ((-pi / 2 + .62, .56, .06), (-pi / 2 - .60, .54, .05), (-pi / 2, .64, .09)): m.push((-.18, 0, z), a); petal(m, L, .13, (.14, .46, .17), (.40, .72, .26), .12, .20, .10, n=4, sharp=.9, back=True); m.pop()
    return m


def thing_kash():
    m = Model("thing_kash"); rd = random.Random(4)
    for y, r in ((-.05, -.10), (.05, .12), (0, .02)):
        m.push((0, y, .05), r); m.pole((-.46, 0, 0), (.10, 0, .05), .012, .010, "white", (.62, .72, .34), 5)
        for k in range(16): t = k / 16; a = k * 2.4; p = (.02 + .44 * t, .0, .05); q = (p[0] + .13 * (1 - .5 * t), .07 * (1 - .6 * t) * cos(a), .06 + .07 * (1 - .6 * t) * sin(a)); m.pole(p, q, .020, .008, "white", mix((1, .98, .93), (.96, .90, .82), rd.random()), 5, caps=False)
        m.pop()
    return m


def thing_bokul():
    m = Model("thing_bokul")
    for x, y, s in ((-.16, .04, 1), (.14, .12, .9), (.05, -.14, .95)):
        m.push((x, y, .06), x * 3, s); ring(m, 12, (0, 0, 0), .16, .16, .026, (.98, .90, .68), (1, .97, .84), up=.1, curl=.1, n=2, back=True); ring(m, 8, (0, 0, .01), .8, .09, .02, (.94, .78, .46), (1, .92, .70), n=2, back=True); ball(m, (0, 0, .02), .035, (.86, .56, .20), 8, 4); m.pop()
    return m


def thing_joba():
    m = Model("thing_joba"); m.push((0, 0, .06)); ring(m, 5, (0, 0, 0), .34, .30, .17, (.62, .04, .08), (.93, .16, .16), up=.16, curl=.6, fold=.10, n=3, sharp=.62, back=True, blunt=.62); m.pole((0, 0, 0), (.03, -.03, .26), .014, .010, "white", (1, .72, .50), 6); [ball(m, (.03 + .03 * cos(k * 2.4), -.03 + .03 * sin(k * 2.4), .17 + .02 * k), .017, (1, .84, .24), 6, 4) for k in range(5)]; ring(m, 2, (0, 0, -.02), .05, .34, .09, LEAF_D, LEAF_M, 1.2, back=True); m.pop(); return m


# -- Doel's nest, near to the eye -----------------------------------------------------

def _great_nest(k):
    """The nest after a part of its things: a few twigs, half a bowl, a whole one, one with leaves and a soft rim.
    A bowl 2.0 wide, .75 high, its hollow at .25."""
    m = Model("great_nest_%d" % k); rd = random.Random(31); twig = ((.50, .33, .20), (.64, .44, .26), (.80, .60, .36), (.90, .74, .46))
    def around(a, r, z, L, dz, w, c):
        """One twig laid round the bowl, bent with it."""
        q = [(r * cos(a + L * f) * (1 + .05 * sin(3 * f + a)), r * .92 * sin(a + L * f), z + dz * f + .03 * sin(pi * f)) for f in (0, .5, 1)]; m.pole(q[0], q[1], w, w * .9, "wood", c, 5, caps=False); m.pole(q[1], q[2], w * .9, w * .5, "wood", c, 5, caps=False)
    if k: prof = [(.42, .02), (.80, .20), (1.0, .52 if k > 1 else .34), (.86, .56 if k > 1 else .38), (.60, .24), (0, .16)]; m.lathe((0, 0, 0), prof, 22, "thatch", [(.42, .28, .17), (.56, .38, .22), (.70, .50, .30), (.50, .34, .20), (.34, .23, .14)], u_rep=3, squash=.92)
    top = (.16, .38, .62, .64)[k]
    for i in range((16, 58, 104, 104)[k]):
        f = rd.random(); z = .04 + top * f; r = .52 + .52 * sin(min(1, .10 + z / .62) * pi / 2) + rd.uniform(-.03, .06); c = mul(twig[rd.randrange(4)], rd.uniform(.88, 1.06)); around(rd.uniform(0, TAU), r, z, rd.uniform(.7, 1.25), rd.uniform(-.10, .14), rd.uniform(.022, .038), c)
    for i in range((4, 9, 16, 16)[k]):                                                                                   # ends that stick out
        a = rd.uniform(0, TAU); z = .1 + top * rd.random(); r = .95; m.pole((r * .8 * cos(a), r * .74 * sin(a), z), ((r + rd.uniform(.12, .34)) * cos(a + .5), (r + .2) * .92 * sin(a + .5), z + rd.uniform(-.02, .22)), .022, .008, "wood", twig[rd.randrange(4)], 5, caps=False)
    if k >= 2:
        for i in range(26): a = rd.uniform(0, TAU); r = .84; m.pole((r * cos(a), r * .92 * sin(a), top + .02), (r * cos(a + .5), r * .92 * sin(a + .5), top + rd.uniform(.01, .07)), .012, .008, "white", mix((.92, .80, .46), (.60, .72, .30), rd.random()), 5, caps=False)
    if k >= 3:
        for i in range(16): a = TAU * i / 16 + rd.uniform(-.15, .15); m.push((.92 * cos(a), .85 * sin(a), top - .02), a - pi / 2, 1, rd.uniform(-.1, .5)); petal(m, .36, .10, LEAF_D, LEAF_M if i % 2 else LEAF_L, .1, .5, .1, back=True); m.pop()
        for i in range(40): a = rd.uniform(0, TAU); r = rd.uniform(.35, .70); m.pole((r * cos(a), r * .92 * sin(a), .20 + .30 * (r - .35)), (r * cos(a + .6), r * .92 * sin(a + .6), .24 + .34 * (r - .35)), .014, .010, "white", mix((1, .90, .60), (.96, .80, .44), rd.random()), 5, caps=False)
    m.bake(24, .5, .40, False); m.baked = True; return m


for _k in range(4): globals()["great_nest_%d" % _k] = (lambda k: lambda: _great_nest(k))(_k)


def great_bough():
    """The bough of an old mango tree: the nest sits at 0, it goes up to the right."""
    m = Model("great_bough"); P = [(-7.0, .3, -2.3), (-4.4, .25, -1.25), (-2.2, .12, -.62), (0, 0, -.36), (2.0, .05, -.10), (3.6, .1, .75), (5.4, .2, 2.0), (7.6, .3, 3.5)]; R = (.26, .30, .33, .36, .40, .46, .54, .62); n = 14; rd = random.Random(6); bark = (.60, .46, .34); rings = []
    for i, (p, r) in enumerate(zip(P, R)):
        p = Vector(p); d = (Vector(P[min(i + 1, 7)]) - Vector(P[max(i - 1, 0)])).normalized(); s = d.cross(Vector((0, 1, 0))).normalized(); u = Vector((0, 1, 0)); rings.append([p + (s * cos(TAU * j / n) + u * sin(TAU * j / n)) * r * (1 + .09 * sin(j * 2.6 + i * 1.7) + rd.uniform(-.03, .03)) for j in range(n)])
    for i in range(7):
        for sub in range(3):
            f0, f1 = sub / 3, (sub + 1) / 3
            for j in range(n): a, b = rings[i], rings[i + 1]; L = lambda q, f: a[q % n].lerp(b[q % n], f); c = mul(bark, .88 + .14 * abs(sin(j * 1.9))); m.face([L(j, f0), L(j + 1, f0), L(j + 1, f1), L(j, f1)][::-1], [((i + f0) * 1.3, j % 2), ((i + f0) * 1.3, (j + 1) % 2), ((i + f1) * 1.3, (j + 1) % 2), ((i + f1) * 1.3, j % 2)][::-1], "wood", c, True)
    for x, y, z, r in ((3.0, -.34, .42, .16), (4.4, -.42, 1.25, .20), (-1.6, -.24, -.52, .12), (5.2, -.40, 2.05, .13), (-3.2, -.16, -.92, .14)): m.push((x, y, z), 0, 1, pi / 2 - .2); [m.lathe((q * r * .8, w * r * .7, -.02), [(r * h, .0), (r * h * .8, .025), (0, .03)], 12, "white", [(.60, .66, .48), (.66, .72, .53)]) for q, w, h in ((0, 0, .5), (.7, .3, .34), (-.5, .6, .28))]; m.pop()
    for a, b, r, k in (((-3.0, .1, -.80), (-4.1, -.3, .15), .10, 9), ((2.7, .1, .35), (1.9, .7, 1.7), .12, 10), ((4.9, .1, 1.75), (3.9, -.3, 2.9), .13, 12), ((5.6, -.2, 1.9), (6.4, -.9, 1.2), .08, 8)):
        a, b = Vector(a), Vector(b); m.pole(a, b, r, r * .3, "wood", bark, 8, segs=2, bend=.05); d = (b - a).normalized()
        for i in range(k):                                                                                                   # leaves on both sides of the twig, the last ones at its end
            f = .35 + .65 * i / (k - 1); p = a.lerp(b, f) + Vector((0, 0, .05)); t = math.atan2(d.y, d.x) - pi / 2 + (.9 if i % 2 else -.9) * (1.15 - .75 * f) + rd.uniform(-.2, .2); m.push(tuple(p), t, rd.uniform(.75, 1.05), rd.uniform(-.55, .25)); petal(m, .95, .13, (.10, .36, .15), (.30, .62, .22) if i % 3 else (.52, .74, .28), .10, .45, .14, n=4, sharp=.9, back=True); m.pop()
    m.bake(20, .6, .36, False); m.baked = True; return m


def spray(m, at, k, rd, L=1.05, hang=-.35):
    """A bunch of long mango leaves."""
    for i in range(k): a = TAU * i / k + rd.uniform(-.25, .25); m.push(at, a, rd.uniform(.8, 1.1), hang + rd.uniform(-.35, .75)); petal(m, L, .14, (.10, .36, .15), (.30, .62, .22) if i % 3 else (.52, .74, .28), .10, .45, .14, n=4, sharp=.9, back=True); m.pop()


def mango_spray():
    """The end of a twig near the eye: long leaves and two mangoes hanging from it. The twig comes from above at 0."""
    m = Model("mango_spray"); rd = random.Random(12); m.pole((0, 0, 1.6), (0, 0, 0), .07, .04, "wood", (.52, .38, .26), 8); spray(m, (0, 0, .1), 10, rd, 1.25, -.5); spray(m, (0, 0, .75), 7, rd, 1.1, -.3)
    for x, y, z, s, t in ((-.34, -.30, -.70, 1.0, .12), (.30, -.34, -1.02, 1.12, -.10)):
        m.pole((0, 0, .05), (x, y, z + .42 * s), .018, .016, "white", (.46, .60, .26), 6); m.push((x, y, z), 0, s, 0, t); prof = [(0, -.42), (.16, -.38), (.27, -.24), (.32, -.04), (.30, .14), (.22, .30), (.10, .41), (0, .43)]; m.lathe((0, 0, 0), prof, 18, "white", [(.98, .52, .16), (.99, .60, .20), (.98, .74, .28), (.86, .78, .32), (.62, .72, .30), (.46, .64, .26), (.40, .56, .22)], squash=.88, blend=True); m.pop()
    m.bake(20, .5, .30, False); m.baked = True; return m


# -- for the storybook (P3 scene 13E) -----------------------------------------------

ALL += ["bd_flag", "crescent", "alpona", "meal_mat", "pointer"]


def bd_flag():
    """The flag of Bangladesh on a bamboo pole, 10 : 6, the red disc a fifth of the length wide and a little towards the pole."""
    m = Model("bd_flag"); m.pole((0, 0, 0), (0, 0, 4.6), .05, .035, "bamboo", BAMBOO, 8); ball(m, (0, 0, 4.64), .07, GOLD_L, 10, 6)
    L, H, X0, Z0 = 2.0, 1.2, .05, 3.30; cx, cz, r = X0 + L * .45, Z0 + H / 2, L / 5; g, red = (0, .40, .29), (.90, .10, .17); n = 64; w = lambda x, z: (x, .10 * sin((x - X0) * 4.2) * (x - X0) / L + .03 * sin(z * 3), z - .05 * ((x - X0) / L) ** 2)
    def edge(a):
        c, s = cos(a), sin(a); t = min((X0 + L - cx) / c if c > 1e-6 else 9, (X0 - cx) / c if c < -1e-6 else 9, (H / 2) / abs(s) if abs(s) > 1e-6 else 9); return cx + c * t, cz + s * t
    ang = sorted([TAU * i / n for i in range(n)] + [math.atan2(sz * H / 2, xx - cx) % TAU for xx in (X0, X0 + L) for sz in (-1, 1)])
    for a, b in zip(ang, ang[1:] + [ang[0] + TAU]):
        p, q = edge(a), edge(b)
        for k in range(3):
            f0, f1 = k / 3, (k + 1) / 3; P = lambda ang_, e, f: w(cx + r * cos(ang_) + (e[0] - cx - r * cos(ang_)) * f, cz + r * sin(ang_) + (e[1] - cz - r * sin(ang_)) * f); f = [P(a, p, f0), P(a, p, f1), P(b, q, f1), P(b, q, f0)]; m.face(f, [(0, .5)] * 4, "white", g, True); m.face(f[::-1], [(0, .5)] * 4, "white", g, True)
        for k in range(2):
            r0, r1 = r * k / 2, r * (k + 1) / 2; P = lambda ang_, rr: w(cx + rr * cos(ang_), cz + rr * sin(ang_)); f = [P(a, r0), P(a, r1), P(b, r1), P(b, r0)]; f = f[1:] + f[:1] if k else [P(a, 0), P(a, r1), P(b, r1)]; m.face(f, [(0, .5)] * len(f), "white", red, True); m.face(f[::-1], [(0, .5)] * len(f), "white", red, True)
    m.baked = True; return m


def crescent():
    """A thin new moon, 2 high, facing the front."""
    m = Model("crescent"); n = 28; a0 = 1.05; out = [(-cos(t), sin(t)) for t in [-pi + a0 + (TAU - 2 * a0) * k / n for k in range(n + 1)]]; c = (.42, 0.0); R = math.hypot(out[0][0] - c[0], out[0][1])
    t0 = math.atan2(out[0][1], out[0][0] - c[0]); t1 = math.atan2(out[-1][1], out[-1][0] - c[0]); t1 = t1 if t1 < t0 else t1 - TAU; inn = [(c[0] + R * cos(t0 + (t1 - t0) * k / n), R * sin(t0 + (t1 - t0) * k / n)) for k in range(n + 1)]
    for k in range(n):
        q = [(out[k][0], 0, out[k][1]), (inn[k][0], 0, inn[k][1]), (inn[k + 1][0], 0, inn[k + 1][1]), (out[k + 1][0], 0, out[k + 1][1])]
        for f in (q, q[::-1]): m.face(f, [(0, .5)] * 4, "white", (1, .96, .78))
    m.baked = True; return m


def alpona():
    """White patterns painted on the ground, 3.4 wide."""
    m = Model("alpona"); W_, R_ = (1, .98, .94), (.88, .22, .18)
    for r0, r1, c in ((1.62, 1.70, W_), (1.14, 1.20, W_), (.40, .46, R_)): m.lathe((0, 0, .02), [(r1, 0), (r0, .002)], 48, "white", c)
    for q, r, L, w, c in ((16, 1.22, .36, .12, W_), (12, .50, .60, .15, W_), (8, .02, .36, .11, R_), (16, 1.72, .16, .05, R_)):
        for i in range(q): a = TAU * i / q; m.push((-sin(a) * r, cos(a) * r, .022), a); petal(m, L, w, c, c, curl=0, fold=0, n=3); m.pop()
    m.baked = True; return m


def meal_mat():
    """A long woven mat with plates of dates, sweets, fruit and a jug, for sitting around."""
    m = Model("meal_mat"); m.box((0, 0, .015), (3.6, 1.7, .03), "thatch", (.96, .84, .58), 0, u_m=1.2); [m.box((0, y, .032), (3.5, .10, .006), "white", RED, 0) for y in (-.72, .72)]; [m.box((x, 0, .032), (.10, 1.5, .006), "white", (.20, .52, .42), 0) for x in (-1.66, 1.66)]
    def plate(x, y, r, c): m.lathe((x, y, .04), [(r * .5, 0), (r, .06), (r * .94, .07), (r * .5, .02), (0, .02)], 18, "white", [c, (.20, .56, .42), c, c])
    c = (1, .98, .92); plate(-1.05, 0, .34, c); [ball(m, (-1.05 + .16 * cos(k * 1.05), .16 * sin(k * 1.05), .12), .07, (.42, .20, .10), 7, 4) for k in range(6)]; ball(m, (-1.05, 0, .16), .08, (.48, .24, .12), 7, 4)
    plate(-.15, .22, .34, c); [ball(m, (-.15 + x, .22 + y, .18), .11, (1, .98, .92), 10, 6) for x, y in ((-.10, 0), (.12, .06), (.02, -.12))]
    plate(.72, -.12, .38, c); [ball(m, (.72 + x, -.12 + y, .18), .12, k, 10, 6) for x, y, k in ((-.12, 0, (.98, .60, .16)), (.13, .06, (.86, .22, .20)), (.02, -.13, (.60, .76, .26)))]
    m.lathe((1.36, .18, .03), [(.11, 0), (.18, .12), (.16, .28), (.09, .38), (.12, .46)], 14, "white", [BRASS, mul(BRASS, 1.08), BRASS, mul(BRASS, .9)])
    for x, y in ((-.62, -.42), (.22, -.44), (1.1, -.44), (-.60, .50), (.36, .52)): m.lathe((x, y, .03), [(.06, 0), (.085, .16), (.075, .15), (0, .12)], 10, "white", [(.86, .94, .96), (.86, .94, .96), (.94, .46, .42)])
    return m


def pointer():
    """A teacher's stick, .9 long, along z; held at 0."""
    m = Model("pointer"); m.pole((0, 0, -.12), (0, 0, .78), .022, .012, "wood", (.66, .36, .20), 8); ball(m, (0, 0, .79), .02, (.98, .86, .50), 8, 5); return m


# -- for the last screens (P3 scene 13F) ----------------------------------------------

ALL += ["elephant_calf", "sanko_frame", "sanko_plank", "finish_arch", "feast_lantern"]


def elephant_calf():
    """A small round elephant, 1.25 high, a friend; it looks along -y (turned in the game)."""
    m = Model("elephant_calf"); g, d, l, pink, k = (.60, .64, .72), (.48, .52, .61), (.72, .76, .83), (.98, .70, .74), (.12, .11, .14)
    def egg(at, r, c, n=18, q=10, rx=0.0): m.push(at, 0, r, rx); m.lathe((0, 0, 0), [(sin(pi * i / q), -cos(pi * i / q)) for i in range(q + 1)], n, "white", [mix(d, c, min(1, i / (q * .55))) for i in range(q)] if c == g else c, blend=False); m.pop()
    for x in (-.21, .21):
        for y in (-.26, .30): m.lathe((x, y, 0), [(.145, 0), (.150, .05), (.128, .14), (.135, .38)], 14, "white", [d, d, g]); [m.lathe((x + .055 * (i - 1), y - .135, .03), [(0, -.03), (.030, 0), (0, .045)], 8, "white", (.95, .92, .86)) for i in range(3)]
    egg((0, .04, .60), (.40, .52, .37), g); egg((0, -.50, .90), (.33, .31, .32), g, 20); egg((0, -.50, 1.14), (.15, .14, .09), l, 12, 6)
    for s in (-1, 1):                                                                                                        # large ears, rosy inside
        n = 14; c = Vector((s * .26, -.44, .98)); e = [Vector((s * (.30 + .33 * (cos(a) * .5 + .5)), -.44 - .10 * (cos(a) * .5 + .5) + .10, .93 + .36 * sin(a) - .05 * (1 - cos(a)))) for a in [-pi * .62 + pi * 1.24 * i / n for i in range(n + 1)]]
        for a, b in zip(e, e[1:]): f = [c, a, b]; f = f if s > 0 else f[::-1]; ia, ib = c.lerp(a, .82) + Vector((0, -.022, 0)), c.lerp(b, .82) + Vector((0, -.022, 0)); m.face(f, [(0, .5)] * 3, "white", g, True); m.face([p + Vector((0, .02, 0)) for p in f[::-1]], [(0, .5)] * 3, "white", d, True); q = [c + Vector((0, -.022, 0)), ia, ib]; m.face(q if s > 0 else q[::-1], [(0, .5)] * 3, "white", pink, True)
        ball(m, (s * .150, -.775, .96), .066, (1, 1, 1), 14, 8); ball(m, (s * .142, -.812, .96), .046, k, 12, 7); ball(m, (s * .128, -.850, .982), .015, (1, 1, 1), 7, 4); m.push((s * .150, -.775, 1.055), 0, 1, .5); m.box((0, 0, 0), (.10, .02, .018), "white", d, .004, 0, 2.0, None, (0, s * -.35)); m.pop(); ball(m, (s * .225, -.70, .82), .045, (.94, .62, .66), 10, 6)
        m.pole((s * .10, -.74, .74), (s * .13, -.86, .68), .026, .016, "white", (1, .98, .92), 8)
    T = [(0, -.76, .86), (0, -.90, .76), (0, -.98, .62), (0, -1.02, .50), (0, -1.10, .42), (0, -1.21, .42), (0, -1.27, .50)]; R = (.115, .100, .085, .074, .066, .060, .058)
    for i, (a, b) in enumerate(zip(T, T[1:])): m.pole(a, b, R[i], R[i + 1], "white", g if i % 2 else mul(g, 1.04), 12, caps=False)
    [ball(m, T[i], R[i], g, 12, 6) for i in range(1, 7)]; m.push(T[-1], 0, 1, .5); m.lathe((0, 0, .035), [(.050, 0), (0, .004)], 10, "white", pink); m.pop()
    m.pole((0, .55, .66), (.03, .72, .46), .022, .016, "white", g, 7); ball(m, (.03, .73, .43), .035, k, 7, 4); m.pole((-.09, -.86, .735), (.09, -.86, .735), .010, .010, "white", (.70, .34, .38), 6)
    m.bake(24, .45, .30); m.baked = True; return m


def sanko_frame():
    """What stands of the bridge at first: posts in the water, two long bamboos to lay the planks on, rails. Along x, 7.0 m, deck at .62."""
    m = Model("sanko_frame"); L, W = 7.0, .80
    for i in range(6):
        x = -L / 2 + L * i / 5
        for y in (-W, W): h = 1.40; m.pole((x, y, -1.2), (x, y, h), .085, .075, "bamboo", BAMBOO, 9); m.lathe((x, y, h), [(.075, 0), (.05, .05), (0, .06)], 9, "white", mul(BAMBOO, .9)); m.lathe((x, y, .50), [(.090, 0), (.115, .03), (.115, .09), (.090, .12)], 10, "white", (.70, .48, .28))
        m.pole((x, -W, .50), (x, W, .50), .055, .055, "bamboo", mul(BAMBOO, .92), 8)
    for y in (-W * .62, W * .62): m.pole((-L / 2 - .3, y, .57), (L / 2 + .3, y, .57), .050, .050, "bamboo", mul(BAMBOO, .86), 8, segs=3)
    for y in (-W, W): m.pole((-L / 2 - .1, y, 1.24), (L / 2 + .1, y, 1.24), .050, .045, "bamboo", BAMBOO, 8, segs=5); m.pole((-L / 2, y, .94), (L / 2, y, .94), .032, .032, "bamboo", mul(BAMBOO, .94), 7, segs=5)
    return m


def sanko_plank():
    """One piece of the deck: 1.36 along x, 1.7 wide, its top at .06."""
    m = Model("sanko_plank"); rd = random.Random(3); [m.box((-.68 + .17 + .34 * i, 0, .03), (.315, 1.72 + rd.uniform(-.06, .06), .062), "wood", mul(TEAK_L, rd.uniform(.94, 1.06)), .012, 0, 1.6, 'y') for i in range(4)]; [m.box((0, y, -.02), (1.30, .09, .05), "wood", TEAK, .008) for y in (-.52, .52)]; return m


def finish_arch():
    """The end of a run: two red and white poles 6.4 m apart, a black and white cloth between them, a flag on each."""
    m = Model("finish_arch"); W, H = 3.2, 3.5
    for s in (-1, 1):
        for i in range(8): m.pole((s * W, 0, H * i / 8), (s * W, 0, H * (i + 1) / 8), .10, .10, "white", RED if i % 2 else (1, .98, .93), 12, caps=False)
        ball(m, (s * W, 0, H + .08), .15, GOLD_L, 14, 8); m.lathe((s * W, 0, 0), [(.30, 0), (.26, .10), (.12, .14)], 14, "white", (.50, .34, .22))
    n, q = 22, 3; z = lambda x, j: H - .16 - .78 * j / q - .20 * (1 - (x / W) ** 2)
    for i in range(n):
        x0, x1 = -W + 2 * W * i / n, -W + 2 * W * (i + 1) / n
        for j in range(q): f = [(x0, .04 * sin(x0 * 3), z(x0, j + 1)), (x1, .04 * sin(x1 * 3), z(x1, j + 1)), (x1, .04 * sin(x1 * 3), z(x1, j)), (x0, .04 * sin(x0 * 3), z(x0, j))]; c = (.12, .13, .15) if (i + j) % 2 else (1, .99, .95); m.face(f, [(0, .5)] * 4, "white", c); m.face(f[::-1], [(0, .5)] * 4, "white", mul(c, .8))
    return m


def feast_lantern():
    """A six-sided golden lantern with coloured glass, for the feast days (1.5 high)."""
    m = Model("feast_lantern"); g, r, y = GOLD_L, (.93, .26, .24), (1, .86, .42)
    m.lathe((0, 0, 0), [(.0, 0), (.20, .02), (.34, .08), (.34, .14), (.26, .18)], 6, "white", g)
    m.lathe((0, 0, .18), [(.24, 0), (.40, .30), (.40, .34)], 6, "white", r); m.lathe((0, 0, .52), [(.40, 0), (.40, .20), (.27, .42)], 6, "white", y)
    for i in range(6):
        a = TAU * i / 6; P = lambda q, z: (q * cos(a), q * sin(a), z)
        for p, q in ((P(.25, .18), P(.41, .48)), (P(.41, .48), P(.41, .72)), (P(.41, .72), P(.28, .94))): m.pole(p, q, .025, .025, "white", g, 6)
    m.lathe((0, 0, .47), [(.40, 0), (.44, .03), (.40, .06)], 6, "white", g); m.lathe((0, 0, .93), [(.30, 0), (.33, .04), (.20, .20), (.05, .34), (.03, .42)], 6, "white", g); ball(m, (0, 0, 1.38), .06, g, 10, 6)
    m.baked = True; return m
