"""Things of the learning games' places, in the village's look (see kit.py): the old brick ruin of
the treasure garden, its wooden path, lanterns and digging places."""
import math, os, random
from kit import *
from props import bam, tie, rock, BU
from buildings import lamp, shutters, alpona

ALL = ["ruin_gate", "ruin_wall", "ruin_pillar", "boardwalk", "lantern_post", "clay_pots", "dig_mound", "dig_hole", "dig_flag"]
OLD = (.98, .80, .70); MOSS = (.62, .74, .44); SOIL = (.60, .40, .24); SOIL_D = (.40, .25, .15)


def ruin(m, outline, holes, y0, y1, rows=.62):
    """A broken brick wall: its outline (x, z) counter-clockwise seen from the front, thick from y0 (front) to y1."""
    lo, hi = min(p[1] for p in outline), max(p[1] for p in outline); g = (mix(MOSS, OLD, .35), OLD); X, Z = Vector((1, 0, 0)), Vector((0, 0, 1))
    m.panel((0, y0, 0), X, Z, outline, holes, "brick", OLD, 3.0, rows, g); m.panel((0, y1, 0), -X, Z, [(-x, z) for x, z in outline][::-1], [[(-x, z) for x, z in h][::-1] for h in holes], "brick", OLD, 3.0, rows, g)
    for loop, inner in [(outline, False)] + [(h, True) for h in holes]:
        a = area(loop) > 0; loop = loop if a != inner else loop[::-1]
        for p, q in zip(loop, loop[1:] + loop[:1]):
            if abs(p[1] - q[1]) < 1e-6 and p[1] <= lo + 1e-6: continue
            top = abs(q[0] - p[0]) > abs(q[1] - p[1]) and not inner; L = math.dist(p, q); m.face([(p[0], y0, p[1]), (p[0], y1, p[1]), (q[0], y1, q[1]), (q[0], y0, q[1])], [(0, 0), (0, .8), (L / 3, .8), (L / 3, 0)], "brick", mix(OLD, MOSS, .55) if top else mul(OLD, .82))


def ruin_gate():
    """The gate of a forgotten garden house: a cusped arch in terracotta, one shoulder fallen. 6.4 m wide, front to -y."""
    m = Model("ruin_gate"); T = .75; big = arch(0, 2.3, 0, 3.2, 10, .05); nl, nr = arch(-2.15, .72, 1.0, 1.35, 6), arch(2.15, .72, 1.0, 1.35, 6)
    ruin(m, [(-3.1, 0), (3.1, 0), (3.1, 2.25), (2.86, 2.25), (2.86, 2.68), (2.52, 2.68), (2.52, 3.05), (2.0, 3.05), (2.0, 3.62), (1.62, 3.62), (1.62, 4.12), (.7, 4.12), (.7, 4.42), (-.55, 4.42), (-.55, 4.24), (-1.7, 4.24), (-1.7, 4.5), (-2.3, 4.5), (-2.3, 4.0), (-3.1, 4.0)], [big, nl, nr], -T / 2, T / 2)
    m.frame((-3.1, -T / 2), (3.1, -T / 2), [(x + 3.1, z) for x, z in big], .20, .09, (.98, .84, .72)); m.frame((-3.1, -T / 2), (3.1, -T / 2), [(x + 3.1, z) for x, z in arch(0, 2.78, 0, 3.62, 10, .05)], .09, .13, (.93, .62, .46), "border")
    for n in (nl, nr): m.panel((0, .05, 0), (1, 0, 0), (0, 0, 1), n if area(n) > 0 else n[::-1], [], "brick", mul(OLD, .62), 3.0, .62); m.frame((-3.1, -T / 2), (3.1, -T / 2), [(x + 3.1, z) for x, z in n], .10, .07, (.98, .84, .72))
    for x0, x1, z in ((-3.1, -1.5, .62), (1.5, 3.1, .62), (-3.1, -1.55, 2.92), (1.55, 2.5, 2.60)): m.box(((x0 + x1) / 2, -T / 2 - .03, z), (x1 - x0, .12, .30), "border", (.96, .66, .50), 0, u_m=um("border", .30))
    for x in (-3.1, 3.1): m.box((x * .97, 0, .22), (.62, T + .34, .44), "stone", (.86, .80, .72), .05, u_m=1.6, skip="bottom")
    m.box((0, -.05, .05), (2.5, T + .8, .10), "stone", (.80, .76, .68), .02, u_m=1.6)
    rd = random.Random(4)
    for i in range(9): m.box((3.5 + rd.uniform(-.7, .8), rd.uniform(-1.0, .5), .10 + .14 * (i % 3 == 0)), (.34, .18, .15), "brick", mul(OLD, rd.uniform(.8, 1)), .01, rd.uniform(0, 3), u_m=um("brick", .60))
    return m


def ruin_wall():
    """A length of old garden wall with a niche, 3.4 m, its top broken in steps."""
    m = Model("ruin_wall"); n = arch(-.5, .8, .55, 1.15, 6); ruin(m, [(-1.7, 0), (1.7, 0), (1.7, .7), (1.35, .7), (1.35, 1.05), (.9, 1.05), (.9, 1.6), (.35, 1.6), (.35, 2.05), (-1.15, 2.05), (-1.15, 1.75), (-1.7, 1.75)], [n], -.24, .24)
    m.panel((0, .04, 0), (1, 0, 0), (0, 0, 1), n if area(n) > 0 else n[::-1], [], "brick", mul(OLD, .66), 3.0, .62); m.frame((-1.7, -.24), (1.7, -.24), [(x + 1.7, z) for x, z in n], .10, .06, (.98, .84, .72)); m.box((-.4, -.26, .30), (2.5, .10, .22), "border", (.96, .66, .50), 0, u_m=um("border", .22)); return m


def ruin_pillar():
    """A round brick pillar, broken off, with a carved foot."""
    m = Model("ruin_pillar"); m.box((0, 0, .16), (1.1, 1.1, .32), "stone", (.86, .80, .72), .05, u_m=1.6, skip="bottom"); m.lathe((0, 0, .32), [(.46, 0), (.46, .10), (.38, .16), (.37, .80)], 14, "brick", OLD, u_rep=1); m.lathe((0, 0, 1.12), [(.37, 0), (.36, .62)], 14, "brick", OLD, u_rep=1); m.lathe((0, 0, .88), [(.40, 0), (.42, .04), (.42, .20), (.40, .24)], 14, "border", (.96, .66, .50), u_rep=.55)
    for x, y, z, s in ((-.08, 0, 1.78, .36), (.12, .06, 1.72, .30)): m.box((x, y, z), (s, s * .8, .20), "brick", mix(OLD, MOSS, .4), .02, .4, u_m=um("brick", .5))
    m.box((.75, -.35, .13), (.5, .30, .24), "brick", mul(OLD, .9), .03, .7, u_m=um("brick", .6)); return m


def boardwalk():
    """Planks on sleepers, 2.4 m of path toward -y, 1.3 m wide."""
    m = Model("boardwalk")
    for x in (-.45, .45): m.box((x, 0, .05), (.12, 2.4, .10), "wood", WOOD_D, 0, u_m=2.0)
    for i in range(9): m.box((.02 * ((i * 7) % 3 - 1), -1.2 + 2.4 * (i + .5) / 9, .13), (1.3 + .05 * ((i * 5) % 3), .235, .055), "wood", mul(WOOD, .92 + .06 * ((i * 4) % 3)), .008, .02 * ((i * 3) % 3 - 1), u_m=1.6)
    return m


def lantern_post():
    """A bamboo with a hanging lantern, 2.1 m."""
    m = Model("lantern_post"); bam(m, (0, 0, -.3), (0, 0, 2.1), .06, n=8); bam(m, (-.05, 0, 1.98), (.62, 0, 2.06), .035); m.pole((.0, 0, 1.55), (.40, 0, 2.0), .02, strip="white", tint=(.62, .40, .22), n=5); tie(m, (0, 0, 1.96), .085); lamp(m, .54, 0, 2.02, 1.7)
    for i in range(5): t = i * 1.3; rock(m, math.cos(t) * .16, math.sin(t) * .16, .03, .10, 80 + i, (.76, .70, .62), .9)
    return m


def clay_pots():
    """Three painted clay pots, one tipped over."""
    m = Model("clay_pots"); red = (.86, .47, .31)
    def pot(x, y, s, tilt=0.0):
        m.push((x, y, .0 if not tilt else .30 * s), .4, s, rx=tilt); m.lathe((0, 0, 0), [(.16, 0), (.34, .12), (.42, .32), (.36, .52), (.19, .64), (.18, .70), (.25, .76), (.17, .75), (0, .60)], 14, "plaster", [red, red, red, red, mul(red, .9), mul(red, 1.1), mul(red, .8), (.26, .15, .10)]); m.lathe((0, 0, .34), [(.424, 0), (.405, .10)], 14, "border", (1, .92, .80), u_rep=.7); m.pop()
    pot(-.42, .10, 1.0); pot(.30, .28, .82); pot(.52, -.42, .70, 1.25); return m


def dig_mound():
    """Loose earth with pebbles and roots, about 2.4 m across: something is buried here."""
    m = Model("dig_mound"); n = 18; rd = random.Random(3); R = [[(1 - (k / 5) ** 1.6) for k in range(6)]]; prof = [(1.20, 0), (1.08, .13), (.84, .32), (.52, .46), (.22, .52), (0, .53)]; P = []
    for k, (r, z) in enumerate(prof): P.append([(math.cos(6.2832 * i / n) * r * (1 + .09 * math.sin(3 * i + k) + rd.uniform(-.04, .04)), math.sin(6.2832 * i / n) * r * .86 * (1 + .08 * math.cos(2 * i + k)), z * (1 + rd.uniform(-.10, .10)) if 0 < k < 5 else z) for i in range(n)])
    for k in range(5):
        for i in range(n):
            j = (i + 1) % n; c = [mix(SOIL_D, SOIL, a) for a in (k / 5, k / 5, (k + 1) / 5, (k + 1) / 5)]; q = [P[k][i], P[k][j], P[k + 1][j], P[k + 1][i]]
            if k == 4: q, c = q[:3], c[:3]
            m.face(q, [(i / 6, 0), ((i + 1) / 6, 0), ((i + 1) / 6, 1), (i / 6, 1)][:len(q)], "plaster", c, True)
    for i in range(9): t = i * 2.1; r = rd.uniform(.55, 1.12); rock(m, math.cos(t) * r, math.sin(t) * r * .86, .40 * (1 - r / 1.2) + .05, rd.uniform(.07, .15), 100 + i, (.74, .68, .60), .9)
    for t in (.6, 2.6, 4.4): m.pole((math.cos(t) * .5, math.sin(t) * .45, .40), (math.cos(t) * 1.05, math.sin(t) * .9, .16), .025, .010, strip="wood", tint=WOOD_D, n=5, bend=.05, segs=2)
    return m


def dig_hole():
    """The hole that is left: a rim of thrown-out earth round a dark middle."""
    m = Model("dig_hole"); n = 20; rd = random.Random(6); prof = [(1.42, 0, SOIL), (1.22, .15, SOIL), (1.00, .17, mul(SOIL, .9)), (.86, .06, SOIL_D), (.70, .012, (.22, .13, .08)), (0, .010, (.15, .09, .06))]
    P = [[(math.cos(6.2832 * i / n) * r * (1 + .05 * math.sin(4 * i + k)), math.sin(6.2832 * i / n) * r * .84, z * (1 + rd.uniform(-.2, .3))) for i in range(n)] for k, (r, z, _) in enumerate(prof)]
    for k in range(5):
        for i in range(n):
            j = (i + 1) % n; c = [prof[k][2]] * 2 + [prof[k + 1][2]] * 2; q = [P[k][i], P[k][j], P[k + 1][j], P[k + 1][i]]
            if k == 4: q, c = q[:3], c[:3]
            m.face(q, [(i / 6, 0), ((i + 1) / 6, 0), ((i + 1) / 6, 1), (i / 6, 1)][:len(q)], "plaster", c, True)
    for i in range(8): t = i * .8; rock(m, math.cos(t) * 1.2, math.sin(t) * 1.0, .14, rd.uniform(.06, .12), 120 + i, (.70, .62, .54), .9)
    return m


def dig_flag():
    """A little bamboo flag at a digging place, .95 m."""
    m = Model("dig_flag"); bam(m, (0, 0, -.1), (.03, 0, .95), .022, n=5); m.face([(.03, 0, .93), (.03, 0, .60), (.44, -.05, .70), (.44, -.05, .84)], [(0, 1), (0, 0), (1, 0), (1, 1)], "plaster", (.93, .30, .22), True); m.face([(.03, 0, .60), (.03, 0, .93), (.44, -.05, .84), (.44, -.05, .70)], [(0, 0), (0, 1), (1, 1), (1, 0)], "plaster", (.80, .24, .18), True); rock(m, 0, 0, .02, .09, 71, (.74, .68, .60), .9); return m


# =============================================================================
# The alphabet train: six carriages (0 = top of the rail, 1.5 m long) and the halt
# =============================================================================
ALL += ["car_coach_red", "car_coach_blue", "car_summer", "car_mango", "car_flowers", "car_pots", "track_switch", "signal_post", "signal_arm", "points_post", "points_handle", "station_clock", "luggage", "water_tower"]
IRON = (.24, .26, .30); BRASS = (.96, .76, .32); GLASS = (.36, .58, .70)


def frame_car(m):
    """Underframe with springs, buffers and hooks; the wheels are the game's (they turn)."""
    m.box((0, 0, .27), (1.36, .74, .10), "white", IRON, .01)
    for x in (-.42, .42):
        for y in (-.40, .40): m.box((x, y, .19), (.26, .05, .10), "white", mul(IRON, 1.5), .015); m.lathe((x, y - .02, .13), [(0, 0), (.05, .01), (.05, .07), (0, .08)], 6, "white", BRASS)
    for s in (-1, 1):
        for y in (-.26, .26): m.pole((s * .66, y, .29), (s * .76, y, .29), .025, strip="white", tint=IRON, n=6); m.pole((s * .755, y, .29), (s * .785, y, .29), .06, strip="white", tint=mul(IRON, 1.6), n=8)
        m.box((s * .72, 0, .28), (.12, .06, .04), "white", mul(IRON, 1.3))


def round_roof(m, tint, z, w=1.06, long=1.50, h=.24, strip="tin", under=(.72, .60, .44)):
    n = 7; P = [(-w / 2 * math.cos(math.pi * i / n), z + h * math.sin(math.pi * i / n) ** .8) for i in range(n + 1)]; x = long / 2
    for (y0, z0), (y1, z1) in zip(P, P[1:]): m.face([(x, y0, z0), (x, y1, z1), (-x, y1, z1), (-x, y0, z0)], [(0, 0), (0, .3), (long / 2, .3), (long / 2, 0)], strip, tint, True)
    for s in (-1, 1): ring = [(s * x, y, q) for y, q in P]; ring = ring if s < 0 else ring[::-1]; m.face(ring, [(p[1], p[2] - z) for p in ring], "white", mul(tint, .85))
    m.face([(-x, -w / 2, z), (-x, w / 2, z), (x, w / 2, z), (x, -w / 2, z)], [(0, 0), (0, 1), (1, 1), (1, 0)], "wood", under); m.box((0, 0, z + h + .02), (long * .6, .16, .06), "white", mul(tint, .9), .015)


def coach(name, body, trim, roof):
    m = Model(name); frame_car(m); m.box((0, 0, .52), (1.34, .90, .40), "wood", body, .02, u_m=2.4); m.box((0, 0, 1.06), (1.34, .90, .10), "white", trim, .015); m.box((0, 0, .72), (1.37, .93, .045), "white", trim)
    for x in (-.64, -.215, .215, .64):
        for y in (-.42, .42): m.box((x, y, .88), (.07, .07, .34), "wood", body)
    for s in (-1, 1):
        m.box((s * .645, 0, .88), (.05, .84, .34), "wood", mul(body, .92))
        for x in (-.43, 0, .43): m.box((x, s * .395, .89), (.36, .02, .32), "white", GLASS); m.box((x, s * .415, .80), (.36, .025, .035), "white", trim); [m.box((x + d * .13, s * .41, .92), (.09, .02, .24), "white", (.99, .92, .74), 0) for d in (-1, 1)]
        m.box((0, s * .456, .50), (1.28, .01, .17), "border", (1, .96, .86), u_m=um("border", .17))
    round_roof(m, roof, 1.10); return m


def car_coach_red(): return coach("car_coach_red", (.90, .27, .22), (1, .94, .80), (.98, .90, .74))
def car_coach_blue(): return coach("car_coach_blue", (.18, .52, .80), (1, .94, .80), (.95, .42, .30))


def car_summer():
    """An open carriage with benches and a striped cloth roof."""
    m = Model("car_summer"); frame_car(m); g = (.24, .62, .38); m.box((0, 0, .35), (1.34, .90, .06), "wood", WOOD)
    for s in (-1, 1): m.box((0, s * .43, .53), (1.34, .05, .30), "wood", g, .01, u_m=2.4); m.box((0, s * .43, .70), (1.38, .08, .045), "white", (1, .94, .80)); m.box((0, s * .457, .52), (1.24, .01, .16), "border", (1, .96, .86), u_m=um("border", .16)); m.box((s * .655, 0, .53), (.05, .84, .30), "wood", mul(g, .9))
    for x in (-.64, 0, .64):
        for y in (-.42, .42): m.pole((x, y, .5), (x, y, 1.12), .028, strip="white", tint=(1, .94, .80), n=6)
    for x in (-.34, .34): m.box((x, 0, .54), (.24, .74, .05), "wood", WOOD); m.box((x, 0, .45), (.18, .66, .16), "wood", WOOD_D)
    n = 8
    for i in range(n): a, b = -.76 + 1.52 * i / n, -.76 + 1.52 * (i + 1) / n; c = (.98, .93, .82) if i % 2 else (.95, .42, .30); [m.face([(a, s * .56, 1.10), (b, s * .56, 1.10), (b, 0, 1.34), (a, 0, 1.34)][::s], [(0, 0), (1, 0), (1, 1), (0, 1)][::s], "plaster", c) or m.face([(a, s * .56, 1.10), (a, 0, 1.34), (b, 0, 1.34), (b, s * .56, 1.10)][::s], [(0, 0), (0, 1), (1, 1), (1, 0)][::s], "plaster", mul(c, .7)) or m.box(((a + b) / 2, s * .56, 1.06), (.17, .015, .10), "plaster", mul(c, .95)) for s in (1, -1)]
    return m


def wagon(name, c, trim=(1, .94, .80)):
    m = Model(name); frame_car(m); m.box((0, 0, .36), (1.34, .90, .08), "wood", WOOD_D)
    for s in (-1, 1):
        for z in (.46, .60): m.box((0, s * .43, z), (1.34, .05, .125), "wood", mul(c, 1 if z < .5 else 1.08), .01, u_m=2.4); m.box((s * .655, 0, z), (.05, .84, .125), "wood", mul(c, .92), .01)
        m.box((0, s * .43, .69), (1.38, .08, .045), "white", trim); [m.box((x, s * .462, .53), (.06, .02, .30), "white", trim) for x in (-.60, -.2, .2, .60)]
    return m


def ball(m, x, y, z, r, tint, n=8, squash=1.0): m.lathe((x, y, z - r), [(0, 0), (r * .75, r * .30), (r, r), (r * .72, r * 1.72), (0, r * 2 * squash)], n, "plaster", [mul(tint, .8), mul(tint, .92), tint, mul(tint, 1.08)])


def heap(m, r, tints, seed, n=26):
    rd = random.Random(seed); at = [(-.52 + .21 * i + .10 * (j % 2), -.30 + .20 * j, .72) for j in range(4) for i in range(6)] + [(-.38 + .21 * i, -.18 + .20 * j, .86) for j in range(3) for i in range(4)] + [(-.16 + .22 * i, -.08 + .16 * j, .98) for j in range(2) for i in range(2)]
    for k, (x, y, z) in enumerate(at): ball(m, x + rd.uniform(-.03, .03), y + rd.uniform(-.03, .03), z + rd.uniform(-.02, .03), r * rd.uniform(.9, 1.1), tints[(k * 7 + seed) % len(tints)], 7)


def car_mango(): m = wagon("car_mango", (.98, .66, .16)); m.box((0, 0, .62), (1.26, .80, .06), "wood", WOOD_D); heap(m, .115, [(.98, .74, .20), (.95, .56, .18), (.62, .76, .24), (.99, .82, .30)], 3); return m
def car_flowers(): m = wagon("car_flowers", (.66, .38, .78)); m.box((0, 0, .62), (1.26, .80, .06), "plaster", (.30, .52, .20)); heap(m, .105, [(1, .62, .10), (1, .84, .22), (.96, .36, .50), (1, .95, .86), (.42, .70, .28)], 5); return m


def car_pots():
    m = wagon("car_pots", (.16, .62, .60)); red = (.88, .48, .32); m.box((0, 0, .60), (1.26, .80, .08), "thatch", (.98, .86, .52))
    for i, (x, y, s) in enumerate([(-.40, -.16, .62), (.02, .14, .72), (.42, -.14, .60), (-.36, .24, .46), (.40, .26, .48), (.02, -.28, .42)]):
        m.push((x, y, .62), i, s); m.lathe((0, 0, 0), [(.16, 0), (.34, .12), (.42, .32), (.36, .52), (.19, .64), (.18, .70), (.25, .76), (.17, .75), (0, .60)], 10, "plaster", [red, red, red, red, mul(red, .9), mul(red, 1.1), mul(red, .8), (.26, .15, .10)]); m.lathe((0, 0, .34), [(.424, 0), (.405, .10)], 10, "border", (1, .92, .80), u_rep=.7); m.pop()
    return m


def track_switch():
    """The side track (y = -4.2 at +x) swings over to the main line (y = 0), 7 m long."""
    m = Model("track_switch"); n = 14; f = lambda t: -4.2 + 4.2 * (t * t * (3 - 2 * t)); P = [(3.5 - 7 * i / n, f(i / n)) for i in range(n + 1)]; D = []
    for i in range(n + 1): a, b = P[max(0, i - 1)], P[min(n, i + 1)]; d = Vector((b[0] - a[0], b[1] - a[1], 0)).normalized(); D.append(Vector((-d.y, d.x, 0)))
    for i in range(n):
        p, q = Vector((*P[i], 0)), Vector((*P[i + 1], 0)); c = (p + q) / 2; r = math.atan2(q.y - p.y, q.x - p.x)
        if abs(c.y) > .5: m.face([p - D[i] * .95 + Vector((0, 0, .045)), p + D[i] * .95 + Vector((0, 0, .045)), q + D[i + 1] * .95 + Vector((0, 0, .045)), q - D[i + 1] * .95 + Vector((0, 0, .045))][::-1], [(0, 0), (0, 1), (.6, 1), (.6, 0)], "stone", (.74, .70, .66)); m.box((c.x, c.y, .085), (.20, 1.6, .09), "wood", WOOD_D, .012, r, skip="bottom")
        for s in (-.55, .55): a, b = p + D[i] * s, q + D[i + 1] * s; m.box(((a.x + b.x) / 2, (a.y + b.y) / 2, .172), ((b - a).length + .02, .085, .10), "white", (.58, .60, .66), 0, math.atan2(b.y - a.y, b.x - a.x), skip="bottom")
    return m


def signal_post():
    """A railway signal without its arm (signal_arm hangs at 2.62), 3.1 m."""
    m = Model("signal_post"); m.box((0, 0, .10), (.5, .5, .20), "stone", (.86, .80, .72), .03, u_m=1.6, skip="bottom")
    for i in range(6): m.lathe((0, 0, .2 + i * .46), [(.065, 0), (.062, .46)], 8, "white", (.93, .26, .20) if i % 2 else (.98, .96, .92))
    m.lathe((0, 0, 2.94), [(.09, 0), (.10, .04), (0, .22)], 8, "white", BRASS); m.pole((.20, 0, .3), (.20, 0, 2.5), .016, strip="white", tint=IRON, n=5); m.pole((.0, 0, .3), (.20, 0, .3), .016, strip="white", tint=IRON, n=5); return m


def signal_arm(): m = Model("signal_arm"); m.pole((0, -.11, 0), (0, .06, 0), .08, strip="white", tint=IRON, n=9); m.box((-.48, -.09, 0), (.88, .03, .20), "white", (.95, .26, .20), .01); m.box((-.70, -.108, 0), (.10, .01, .205), "white", (1, .97, .92)); return m
def points_post(): m = Model("points_post"); m.box((0, 0, .08), (.62, .42, .16), "wood", WOOD_D, .02, skip="bottom"); m.box((0, 0, .26), (.24, .16, .24), "white", IRON, .02); return m
def points_handle(): m = Model("points_handle"); m.pole((0, 0, 0), (0, 0, .95), .035, strip="white", tint=(.93, .26, .20), n=7); ball(m, 0, 0, 1.0, .09, BRASS); m.box((0, 0, .42), (.06, .10, .30), "white", IRON, .01); return m


def station_clock():
    """A platform clock on an iron post, a face on either side (strokes, no figures), 2.7 m."""
    m = Model("station_clock"); g = (.12, .42, .34); m.lathe((0, 0, 0), [(.20, 0), (.20, .10), (.10, .22), (.06, .34), (.055, 2.0), (.09, 2.06), (.09, 2.12)], 10, "white", g); m.push((0, 0, 2.45), 0, 1, rx=math.pi / 2); m.lathe((0, 0, -.13), [(.36, 0), (.38, .03), (.38, .23), (.36, .26)], 20, "white", [BRASS, g, BRASS]); m.pop()
    for s in (-1, 1):
        ring = [(math.cos(a) * .345 * s, s * .135, 2.45 + math.sin(a) * .345) for a in [6.2832 * i / 20 for i in range(20)]]; m.face(ring if s < 0 else ring, [(.5, .5)] * 20, "white", (1, .98, .92))
        for i in range(12): a = i * math.pi / 6; r = .27; m.box((math.sin(a) * r, s * .14, 2.45 + math.cos(a) * r), (.03, .012, .03 if i % 3 else .07), "white", IRON)
        m.pole((0, s * .148, 2.45), (s * -.10, s * .148, 2.58), .014, strip="white", tint=IRON, n=4); m.pole((0, s * .150, 2.45), (s * -.02, s * .150, 2.69), .011, strip="white", tint=IRON, n=4)
    m.lathe((0, 0, 2.82), [(.05, 0), (.07, .05), (0, .16)], 8, "white", BRASS); return m


def luggage():
    """A tin trunk with painted flowers, a suitcase, a bedroll and a basket."""
    m = Model("luggage"); m.box((-.30, 0, .22), (.80, .46, .44), "white", (.20, .58, .66), .02, .08); m.box((-.30, -.235, .22), (.70, .012, .24), "border", (1, .95, .84), 0, .08, u_m=um("border", .24)); m.box((-.30, 0, .455), (.84, .50, .05), "white", (.16, .48, .56), .015, .08)
    m.box((-.26, .02, .60), (.56, .36, .22), "wood", (.86, .52, .30), .03, -.15, u_m=2.0); [m.box((-.26 + d, .02, .60), (.05, .375, .235), "white", (.52, .28, .16), .01, -.15) for d in (-.15, .15)]; m.pole((.55, -.24, .17), (.55, .24, .17), .17, strip="plaster", tint=(.94, .52, .36), n=12); [m.pole((.55, y - .02, .17), (.55, y + .02, .17), .178, strip="white", tint=(.52, .28, .16), n=12) for y in (-.12, .12)]
    m.lathe((.20, -.42, 0), [(.14, 0), (.20, .10), (.22, .24), (.18, .25), (0, .20)], 12, "thatch", (1, .88, .58)); return m


def water_tower():
    """The engine's water tank on a brick foot, 3.6 m."""
    m = Model("water_tower"); m.lathe((0, 0, 0), [(.86, 0), (.80, .16), (.72, .30), (.70, 1.9), (.80, 2.02)], 14, "brick", BRICK, u_rep=2); m.lathe((0, 0, 2.02), [(1.02, 0), (1.02, .08), (1.0, .08), (1.0, 1.02), (1.05, 1.02), (1.05, 1.10)], 16, "tin", [IRON, IRON, (.55, .70, .74), IRON, IRON], u_rep=3); m.lathe((0, 0, 3.12), [(1.12, 0), (.1, .42), (0, .46)], 16, "tin", TIN_RED, u_rep=3); m.pole((.7, -.5, 1.9), (1.0, -1.3, 1.75), .06, strip="white", tint=IRON, n=7); m.pole((1.0, -1.3, 1.78), (1.0, -1.3, 1.2), .07, strip="plaster", tint=(.45, .34, .26), n=7); return m


# =============================================================================
# The fair: hot-air balloon, merry-go-round with painted wooden horses, the child's own toy shop
# =============================================================================
from buildings import awning
from props import BU as _BU
ALL += ["hot_balloon", "balloon_basket", "merry_top", "merry_base", "shop_frame", "shop_counter", "jute_bag", "card_stand", "toy_rack", "balloon_bunch", "gift_boxes"]
GAY = [(.93, .28, .24), (.99, .78, .22), (.18, .56, .84), (.98, .95, .88), (.30, .68, .40), (.96, .50, .24), (.62, .40, .78), (.96, .48, .62)]
P3 = lambda t, r, z: Vector((math.sin(t) * r, -math.cos(t) * r, z))


def hot_balloon():
    """A big cloth balloon with a painted band; 0 = the middle, 1.25 m round; ropes go down to the basket (-1.95)."""
    m = Model("hot_balloon"); n = 16; prof = [(.20, -1.30), (.42, -1.18), (.86, -.78), (1.16, -.28), (1.25, .16), (1.14, .62), (.82, .98), (.40, 1.19), (0, 1.26)]
    for i in range(n):
        t0, t1 = 6.2832 * i / n, 6.2832 * (i + 1) / n; c = GAY[[0, 3, 1, 3][i % 4]]
        for k, ((r0, z0), (r1, z1)) in enumerate(zip(prof, prof[1:])):
            q = [P3(t0, r0, z0), P3(t1, r0, z0), P3(t1, r1, z1), P3(t0, r1, z1)]; q = q[:3] if r1 == 0 else q; m.face(q, [(0, 0), (.1, 0), (.1, .4), (0, .4)][:len(q)], "white", GAY[2] if k in (0, 7) else c, True)
    for i in range(n): t0, t1 = 6.2832 * i / n, 6.2832 * (i + 1) / n; m.face([P3(t0, 1.262, .02), P3(t1, 1.262, .02), P3(t1, 1.255, .32), P3(t0, 1.255, .32)], [(i * .044, 0), (i * .044 + .044, 0), (i * .044 + .044, 1), (i * .044, 1)], "border", (1, .95, .80), True); m.face([P3(t0, .20, -1.30), P3(t1, .20, -1.30), P3(t1, .30, -1.48), P3(t0, .30, -1.48)][::-1], [(0, 0), (.1, 0), (.1, .4), (0, .4)], "white", GAY[1], True)
    for i in range(8): t = 6.2832 * (i + .5) / 8; m.pole(P3(t, 1.0, -.62), P3(t, .47, -1.98), .013, strip="white", tint=(.55, .38, .24), n=4)
    return m


def balloon_basket():
    """The wicker basket, open at the top; 0 = its floor, .62 high."""
    m = Model("balloon_basket"); m.lathe((0, 0, 0), [(0, 0), (.42, 0), (.47, .08), (.50, .56), (.54, .62), (.49, .64), (.44, .56), (.40, .06), (0, .05)], 14, "thatch", [(.80, .56, .32), (.84, .60, .34), (.92, .70, .42), (.62, .36, .20), (.72, .44, .24), (.62, .46, .30), (.56, .40, .26), (.5, .36, .24)], u_rep=2.5)
    m.lathe((0, 0, .28), [(.492, 0), (.498, .14)], 14, "border", (1, .92, .74), u_rep=.6)
    for i in range(4): t = 6.2832 * (i + .5) / 4; b = P3(t, .56, .20); m.lathe((b.x, b.y, b.z), [(0, -.16), (.09, -.10), (.10, .04), (.04, .12), (0, .13)], 7, "plaster", (.88, .68, .42))
    return m


def horse(m, x, y, z, t, body, mane):
    """A flat wooden toy horse, painted on both sides."""
    o = [(-.30, 0), (-.24, 0), (-.20, .20), (.10, .20), (.14, 0), (.20, 0), (.22, .26), (.24, .40), (.36, .42), (.40, .50), (.30, .62), (.22, .66), (.20, .72), (.15, .64), (.06, .46), (-.24, .46), (-.32, .40), (-.38, .20), (-.33, .22), (-.29, .32)]
    m.push((x, y, z), t)
    for s in (-1, 1):
        q = o if s < 0 else [(-a, b) for a, b in o][::-1]; m.panel((0, s * .045, 0), (-s, 0, 0), (0, 0, 1), q if s < 0 else o, [], "white", body) if False else m.panel((0, s * .045, 0), (1, 0, 0) if s < 0 else (-1, 0, 0), (0, 0, 1), o if s < 0 else [(-a, b) for a, b in o][::-1], [], "white", body)
        m.box((-.04, s * .055, .40), (.22, .02, .17), "border", (1, .94, .80), u_m=um("border", .17)); m.box((.18, s * .052, .56), (.06, .015, .20), "white", mane, 0, 0, tilt=(0, .3)); m.box((.29, s * .052, .545), (.03, .012, .03), "white", (.12, .10, .12))
    for a, b in zip(o, o[1:] + o[:1]): m.face([(a[0], -.045, a[1]), (a[0], .045, a[1]), (b[0], .045, b[1]), (b[0], -.045, b[1])], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", mul(body, .8))
    m.pop()


def merry_top():
    """What turns of the merry-go-round: roof, middle post, six wooden horses. 2.3 m round."""
    m = Model("merry_top"); n = 12; R = 2.3
    for i in range(n):
        t0, t1 = 6.2832 * i / n, 6.2832 * (i + 1) / n; c = GAY[0] if i % 2 else GAY[3]; m.face([P3(t0, R, 2.55), P3(t1, R, 2.55), P3(t0, .05, 3.45)], [(0, 0), (.2, 0), (.1, 1)], "white", c, True); m.face([P3(t1, R, 2.55), P3(t0, R, 2.55), P3(t0, .05, 3.40)], [(0, 0), (.2, 0), (.1, 1)], "white", mul(c, .72))
        a, b = P3(t0, R, 2.55), P3(t1, R, 2.55); d = Vector((0, 0, 1)); q = [a, a - d * .22, a.lerp(b, .5) - d * .36, b - d * .22, b]; m.face(q, [(0, .5)] * 5, "white", GAY[1] if i % 2 else GAY[2]); m.face(q[::-1], [(0, .5)] * 5, "white", mul(GAY[1] if i % 2 else GAY[2], .7))
    m.lathe((0, 0, .25), [(.30, 0), (.30, .5), (.20, .62), (.20, 2.0), (.32, 2.2), (.32, 2.5)], 10, "white", [GAY[1], GAY[2], GAY[0], GAY[2], GAY[1]]); m.lathe((0, 0, 3.40), [(.10, 0), (.16, .12), (0, .32)], 8, "white", BRASS); m.lathe((0, 0, .22), [(2.1, 0), (2.1, .06), (0, .07)], 16, "wood", (.90, .62, .38))
    for i in range(6): t = 6.2832 * i / 6; p = P3(t, 1.55, 0); z = .72 + .22 * (i % 2); m.pole((p.x, p.y, .28), (p.x, p.y, 2.62), .028, strip="white", tint=BRASS, n=6); horse(m, p.x, p.y, z, t, GAY[[3, 5, 7, 2, 1, 4][i]], GAY[[0, 3, 6, 1, 0, 3][i]])
    return m


def merry_base(): m = Model("merry_base"); m.lathe((0, 0, 0), [(2.35, 0), (2.35, .20), (0, .21)], 16, "white", [GAY[2], (.86, .70, .48)]); m.lathe((0, 0, .03), [(2.36, 0), (2.36, .14)], 16, "border", (1, .92, .78), u_rep=2.8); return m


def shop_frame():
    """The child's stall: four bamboo posts, a striped awning, a board wall with three shelves of country toys. 8.4 m wide, open to the front (-y)."""
    m = Model("shop_frame"); W, D, H = 4.2, 1.7, 3.35
    for x in (-W, 0, W): bam(m, (x, D, 0), (x, D, H), .085); [tie(m, (x, D, z), .11) for z in (1.0, 2.6)]
    for x in (-W, W): bam(m, (x, -.55, 0), (x, -.55, H - .1), .085); bam(m, (x, D, H - .15), (x, -.75, H - .30), .06)
    bam(m, (-W - .2, D, H - .05), (W + .2, D, H - .05), .07); bam(m, (-W - .2, -.55, H - .20), (W + .2, -.55, H - .20), .07)
    m.panel((-W, D - .06, .1), (1, 0, 0), (0, 0, 1), [(0, 0), (W * 2, 0), (W * 2, 2.9), (0, 2.9)], [], "wood", (.62, .78, .74), 3.0, .8)
    n = 14; a = -W - .35; w = (W * 2 + .7) / n
    for i in range(n):
        c = GAY[0] if i % 2 else GAY[3]; x0, x1 = a + w * i, a + w * (i + 1); q = [(x0, -1.05, H - .42), (x1, -1.05, H - .42), (x1, D + .25, H + .42), (x0, D + .25, H + .42)]; m.face(q, [(0, 0), (.1, 0), (.1, 1), (0, 1)], "plaster", c); m.face([(p[0], p[1], p[2] - .03) for p in q][::-1], [(0, 0), (.1, 0), (.1, 1), (0, 1)], "plaster", mul(c, .72)); d = GAY[1] if i % 2 else GAY[2]
        k = [(x0, -1.05, H - .42), (x0, -1.06, H - .62), ((x0 + x1) / 2, -1.06, H - .76), (x1, -1.06, H - .62), (x1, -1.05, H - .42)]; m.face(k, [(0, .5)] * 5, "white", d); m.face(k[::-1], [(0, .5)] * 5, "white", mul(d, .7))
    rd = random.Random(8)
    for r, z in enumerate((.95, 1.62, 2.28)):
        m.box((0, D - .28, z), (W * 2 - .2, .42, .06), "wood", WOOD, .01, u_m=2.4)
        for i in range(12):
            x = -W + .45 + (W * 2 - .9) * i / 11; k = (i * 5 + r * 3) % 6; c, e = GAY[(i * 3 + r) % 8], GAY[(i * 5 + r * 2 + 1) % 8]; y = D - .30
            if k == 0: m.lathe((x, y, z + .03), [(.10, 0), (.16, .03), (.16, .26), (.10, .29), (0, .29)], 10, "white", [c, e, c, (.98, .92, .80)])                       # drum
            elif k == 1: m.lathe((x, y, z + .03), [(.12, 0), (.15, .12), (.07, .24), (.10, .32), (.09, .42), (0, .47)], 9, "white", [c, c, e, (.72, .48, .34), (.20, .14, .12)])   # doll
            elif k == 2: horse(m, x, y, z + .03, 0, c, e) if r != 1 else m.lathe((x, y, z + .03), [(.05, 0), (.15, .12), (.05, .28), (.03, .34)], 9, "white", [c, e, c])                                                                                   # wooden horse / top
            elif k == 3: m.pole((x, y, z + .03), (x, y, z + .28), .012, strip="bamboo", tint=BAMBOO, n=4); [m.face([(x, y - .02, z + .34), (x + math.cos(t) * .17, y - .03, z + .34 + math.sin(t) * .17), (x + math.cos(t + .8) * .13, y + .01, z + .34 + math.sin(t + .8) * .13)], [(0, .5)] * 3, "white", GAY[int(t * 3) % 8]) for t in (0, 1.257, 2.513, 3.77, 5.027)]   # pinwheel
            elif k == 4: ball(m, x, y, z + .18, .15, c, 9)
            else: m.box((x, y, z + .15), (.30, .24, .24), "white", c, .015); m.box((x, y, z + .15), (.05, .25, .25), "white", e); m.box((x, y, z + .28), (.31, .05, .02), "white", e)      # wrapped box
    for x in (-3.3, 3.3): lamp(m, x, -.55, H - .24, 1.7)
    return m


def shop_counter():
    """Seven and a half metres of painted counter, .98 high, its cloth hanging to the front."""
    m = Model("shop_counter"); L = 7.6; m.box((0, 0, .46), (L, 1.05, .90), "wood", (.20, .52, .56), .01, u_m=2.4, skip="bottom"); m.box((0, 0, .95), (L + .3, 1.35, .09), "wood", WOOD, .02, u_m=2.4); m.box((0, -.535, .30), (L - .2, .015, .30), "border", (1, .93, .78), u_m=um("border", .30))
    n = 16; w = (L + .1) / n
    for i in range(n): x0 = -(L + .1) / 2 + w * i; c = GAY[3] if i % 2 else GAY[5]; k = [(x0, -.69, .99), (x0, -.69, .74), (x0 + w / 2, -.69, .62), (x0 + w, -.69, .74), (x0 + w, -.69, .99)]; m.face(k, [(0, .5)] * 5, "white", c); m.face([(x0, .1, 1.0), (x0, -.69, .998), (x0 + w, -.69, .998), (x0 + w, .1, 1.0)], [(0, .5)] * 4, "white", c)
    return m


def jute_bag():
    """A gift bag of jute with a painted band and two handles, .8 m high, open."""
    m = Model("jute_bag"); c = (.90, .72, .44); q = [(-.42, -.26), (.42, -.26), (.42, .26), (-.42, .26)]; up = [(x * 1.10, y * 1.15) for x, y in q]
    for i in range(4): a, b, d, e = q[i], q[(i + 1) % 4], up[(i + 1) % 4], up[i]; f = [(*a, 0), (*b, 0), (*d, .72), (*e, .72)]; m.face(f, [(0, 0), (.4, 0), (.4, .8), (0, .8)], "thatch", c); m.face(f[::-1], [(0, 0), (.4, 0), (.4, .8), (0, .8)], "thatch", mul(c, .5)); k = lambda p, r, z: (p[0] + (r[0] - p[0]) * z / .72, p[1] + (r[1] - p[1]) * z / .72, z); n = Vector((b[1] - a[1], a[0] - b[0], 0)).normalized() * .012; m.face([Vector(k(a, e, .22)) + n, Vector(k(b, d, .22)) + n, Vector(k(b, d, .50)) + n, Vector(k(a, e, .50)) + n], [(0, 0), (.84 / um("border", .28), 0), (.84 / um("border", .28), 1), (0, 1)], "border", (1, .93, .80))
    m.face([(*p, .02) for p in q], [(0, 0), (1, 0), (1, 1), (0, 1)], "thatch", mul(c, .45))
    for y in (-.29, .29): P = [(-.18, y, .66), (-.16, y, .92), (0, y, 1.0), (.16, y, .92), (.18, y, .66)]; [m.pole(a, b, .025, strip="white", tint=GAY[0], n=5, caps=False) for a, b in zip(P, P[1:])]
    return m


def card_stand():
    """A little easel with a card; the letter floats over it."""
    m = Model("card_stand"); m.box((0, 0, .03), (.62, .40, .06), "wood", WOOD_D, .015); m.box((0, .02, .34), (.60, .045, .56), "wood", WOOD, .02, 0, tilt=(-.12, 0)); m.box((0, -.012, .34), (.50, .03, .46), "white", (1, .97, .88), .01, 0, tilt=(-.12, 0)); [m.lathe((x, -.03, .60), [(0, 0), (.035, .02), (0, .05)], 6, "white", BRASS) for x in (-.24, .24)]; return m


def toy_rack():
    """A bamboo rack with pinwheels, kites and paper birds, 2.2 m wide."""
    m = Model("toy_rack"); [bam(m, (x, 0, 0), (x, 0, 2.3), .05) for x in (-1.1, 1.1)]; [bam(m, (-1.2, 0, z), (1.2, 0, z), .035) for z in (.9, 1.6, 2.25)]
    for i, x in enumerate((-.8, -.27, .27, .8)): c, e = GAY[(i * 2) % 8], GAY[(i * 3 + 1) % 8]; z = 1.92; k = [(x, -.06, z - .30), (x + .24, -.06, z), (x, -.06, z + .28), (x - .24, -.06, z)]; [m.face(f, [(0, .5)] * 3, "white", t) for f, t in (((k[0], k[1], k[2]), c), ((k[0], k[2], k[3]), e), ((k[2], k[1], k[0]), mul(c, .7)), ((k[3], k[2], k[0]), mul(e, .7)))]
    for i, x in enumerate((-.85, -.42, 0, .42, .85)):
        z = 1.25 - .35 * (i % 2); [m.face([(x, -.08, z), (x + math.cos(t) * .20, -.09, z + math.sin(t) * .20), (x + math.cos(t + .8) * .15, -.04, z + math.sin(t + .8) * .15)], [(0, .5)] * 3, "white", GAY[(int(t * 3) + i) % 8]) for t in (0, 1.257, 2.513, 3.77, 5.027)]; m.lathe((x, -.09, z - .02), [(0, 0), (.03, .02), (0, .04)], 6, "white", BRASS); m.pole((x, -.05, z), (x, -.05, z - .45), .012, strip="bamboo", tint=BAMBOO, n=4)
    return m


def balloon_bunch():
    """A balloon seller's bunch on a stick, 2.9 m."""
    m = Model("balloon_bunch"); m.lathe((0, 0, 0), [(.22, 0), (.26, .20), (.24, .22), (0, .20)], 9, "thatch", (.92, .70, .42)); bam(m, (0, 0, .1), (0, 0, 1.6), .03)
    for i in range(9): t = i * 2.4; r = .16 + .30 * ((i * 4) % 9) / 9; c = GAY[(i * 3) % 8]; p = Vector((math.cos(t) * r * 1.5, math.sin(t) * r * 1.2, 2.15 + .13 * (i % 5))); m.lathe((p.x, p.y, p.z), [(0, -.02), (.05, .02), (.19, .20), (.21, .32), (.14, .44), (0, .50)], 9, "white", [mul(c, .8), c, c, mix(c, (1, 1, 1), .15), mix(c, (1, 1, 1), .3)]); m.pole((0, 0, 1.58), (p.x, p.y, p.z), .007, strip="white", tint=(.9, .88, .82), n=3)
    return m


def gift_boxes():
    m = Model("gift_boxes")
    for x, y, z, s, a, c, e in ((-.3, 0, 0, .62, .2, 2, 3), (.38, .05, 0, .50, -.3, 5, 1), (-.22, .02, .56, .40, .5, 7, 3)): m.push((x, y, z), a, s); m.box((0, 0, .45), (1, 1, .9), "white", GAY[c], .02); m.box((0, 0, .45), (.16, 1.02, .92), "white", GAY[e]); m.box((0, 0, .45), (1.02, .16, .92), "white", GAY[e]); [m.lathe((s2 * .16, 0, .90), [(0, 0), (.14, .06), (.10, .18), (0, .20)], 7, "white", GAY[e]) for s2 in (-1, 1)]; m.pop()
    return m


# =============================================================================
# My Village: what the child earns and puts there
# =============================================================================
ALL += ["treasure_pot", "secret_door", "secret_leaf", "light_tower", "tall_flowers", "swing_triple", "bell_frame", "bell_red", "bell_blue", "bell_green", "board_stand", "word_sign", "dhol_red", "dhol_blue",
        "little_hill", "flag_violet", "flag_gold", "flag_pole", "bamboo_tall", "pole_top_red", "pole_top_blue", "pole_top_green", "kite_red", "kite_gold", "kite_blue", "kite_green", "gate_board", "book_table",
        "tubewell", "bird_house", "tiger_cub", "firefly_jar", "letter_board", "flower_bed", "veg_bed", "islet", "tea_row", "lamp_glass"]
SKIN = (.88, .50, .33)


def urn(m, s=1.0, c=SKIN):
    m.push((0, 0, 0), 0, s); m.lathe((0, 0, 0), [(.16, 0), (.34, .12), (.42, .32), (.36, .52), (.19, .64), (.18, .70), (.25, .76), (.17, .75), (0, .62)], 14, "plaster", [c, c, c, c, mul(c, .9), mul(c, 1.1), mul(c, .8), (.98, .78, .26)]); m.lathe((0, 0, .34), [(.424, 0), (.405, .10)], 14, "border", (1, .92, .80), u_rep=.7); m.pop()


def treasure_pot():
    """The pot of the lost treasure: jewels and stars, no money."""
    m = Model("treasure_pot"); urn(m, 1.25)
    for i, (x, y, z, c) in enumerate(((-.08, -.04, .96, 0), (.10, .04, .97, 2), (.0, .10, 1.02, 4), (.03, -.10, 1.05, 1))): m.lathe((x, y, z - .07), [(0, -.02), (.085, .07), (.06, .13), (0, .135)], 6, "white", mix(GAY[c], (1, 1, 1), .15))
    for x, y, c in ((.52, -.20, 7), (-.50, -.30, 2), (.36, -.46, 1)): m.lathe((x, y, .06), [(0, -.06), (.08, .02), (.055, .08), (0, .085)], 6, "white", mix(GAY[c], (1, 1, 1), .15))
    return m


def secret_door():
    """A garden arch of old brick with a creeper; its leaf is its own model."""
    m = Model("secret_door"); h = arch(0, 1.0, 0, 1.95, 8, .04); ruin(m, [(-.86, 0), (.86, 0), (.86, 2.10), (.62, 2.34), (.28, 2.50), (-.28, 2.50), (-.62, 2.34), (-.86, 2.10)], [h], -.17, .17, .5); m.frame((-.86, -.17), (.86, -.17), [(x + .86, z) for x, z in h], .10, .06, (.98, .90, .76)); m.box((0, 0, .04), (1.5, .5, .08), "stone", (.86, .80, .72), .02, u_m=1.6)
    for i in range(9): t = i / 8; ball(m, -.84 + .34 * t ** 2 + .05 * math.sin(i * 3), -.20, 1.0 + 1.35 * t, .13, mix((.30, .58, .22), (.52, .78, .30), (i * 5 % 9) / 9), 6)
    for i in range(4): ball(m, -.80 + .16 * i, -.31, 1.4 + .30 * i, .045, GAY[7], 5)
    return m


def secret_leaf():
    """The painted leaf, hinge at x = 0."""
    m = Model("secret_leaf"); o = arch(.48, .94, .06, 1.84, 8, .04)
    for y, s in ((-.035, 1), (.035, -1)): m.panel((0, y, 0), (s, 0, 0), (0, 0, 1), o if s > 0 else [(-a, b) for a, b in o][::-1], [], "wood", (.56, .38, .78), 2.0)
    for z in (.45, 1.15): m.box((.48, -.045, z), (.84, .02, .10), "border", (1, .92, .76), u_m=um("border", .10))
    m.lathe((.80, -.09, .85), [(0, -.05), (.05, 0), (0, .05)], 8, "white", BRASS); return m


def light_tower():
    """A small white and red tower of light, 3.6 m; its lamp is the game's."""
    m = Model("light_tower"); m.lathe((0, 0, 0), [(.62, 0), (.60, .22)], 14, "stone", (.86, .80, .72), u_rep=1.5)
    for i in range(5): z = .22 + .50 * i; r = lambda q: .50 - .085 * (q - .22); m.lathe((0, 0, 0), [(r(z), z), (r(z + .5), z + .5)], 14, "white", GAY[0] if i % 2 else (.99, .96, .90))
    m.lathe((0, 0, 2.72), [(.30, 0), (.46, .06), (.46, .12), (.28, .13)], 14, "white", (.99, .96, .90)); [m.pole(P3(6.2832 * i / 6, .27, 2.84), P3(6.2832 * i / 6, .25, 3.34), .02, strip="white", tint=IRON, n=5) for i in range(6)]; m.lathe((0, 0, 3.34), [(.38, 0), (.05, .30), (.05, .36), (0, .46)], 12, "white", [GAY[0], BRASS, BRASS])
    h = arch(0, .34, .22, .72, 6); m.panel((0, -.505, 0), (1, 0, 0), (0, 0, 1), h, [], "wood", (.24, .52, .60), 1.5); m.frame((-.4, -.50), (.4, -.50), [(x + .4, z) for x, z in h], .05, .04, (1, .97, .9)); return m


def bloom(m, x, y, z, r, c, n=6, mid=(1, .82, .24)):
    for i in range(n): t = 6.2832 * i / n; m.face([(x, y, z), (x + math.cos(t - .42) * r * .7, y + math.sin(t - .42) * r * .7, z + r * .30), (x + math.cos(t) * r, y + math.sin(t) * r, z + r * .18), (x + math.cos(t + .42) * r * .7, y + math.sin(t + .42) * r * .7, z + r * .30)], [(0, .5)] * 4, "white", [mul(c, .7), c, mix(c, (1, 1, 1), .25), c])
    m.lathe((x, y, z + .02), [(0, 0), (r * .30, r * .08), (r * .2, r * .26), (0, r * .32)], 7, "white", mid)


def stem(m, x, y, h, lean=0.0):
    m.pole((x, y, 0), (x + lean, y, h), .018, .012, strip="white", tint=(.36, .60, .24), n=4, caps=False)
    for s, z in ((-1, .35), (1, .5)): g = (.40, .68, .28); q = [(x, y, h * z), (x + s * .13, y - .04, h * z + .10), (x + s * .24, y, h * z + .06), (x + s * .12, y + .05, h * z + .03)]; m.face(q, [(0, .5)] * 4, "white", g); m.face(q[::-1], [(0, .5)] * 4, "white", mul(g, .8))


def tall_flowers():
    """Three flowers that hold their heads high."""
    m = Model("tall_flowers")
    for x, y, h, c in ((-.38, 0, .72, 0), (0, -.10, .92, 1), (.38, .02, .74, 7)): stem(m, x, y, h, .03); bloom(m, x + .03, y, h, .20, GAY[c], 7)
    return m


def swing_triple():
    """The frame of three swings, 5 m wide, bar at 2.36."""
    m = Model("swing_triple"); m.pole((-2.6, 0, 2.36), (2.6, 0, 2.36), .07, strip="white", tint=GAY[1], n=8)
    for x, c in ((-2.45, 0), (-.80, 2), (.80, 0), (2.45, 2)):
        for s in (-1, 1): m.pole((x, s * .62, 0), (x, 0, 2.36), .055, strip="white", tint=GAY[c], n=7)
        m.lathe((x, 0, 2.36), [(0, -.12), (.10, -.06), (.10, .06), (0, .12)], 7, "white", GAY[c])
    return m


def bell_frame():
    m = Model("bell_frame"); [bam(m, (x, 0, 0), (x, 0, 2.6), .07) for x in (-1.25, 1.25)]; bam(m, (-1.45, 0, 2.52), (1.45, 0, 2.52), .06); [tie(m, (x, 0, 2.48), .10) for x in (-1.25, 1.25)]; [m.pole((x, 0, 2.30), (x, 0, 2.50), .015, strip="white", tint=(.62, .40, .22), n=4) for x in (-.8, 0, .8)]
    m.gable(0, 0, 3.0, .8, 2.62, 2.92, "thatch", (1, .92, .7), .05, u_m=2.0); return m


def bell(name, c): m = Model(name); m.lathe((0, 0, -.42), [(0, .04), (.26, .04), (.30, 0), (.25, .06), (.19, .16), (.15, .30), (.08, .38), (0, .40)], 12, "white", [mul(c, .5), mul(c, .5), BRASS, c, c, c, mix(c, (1, 1, 1), .2)]); m.lathe((0, 0, -.52), [(0, 0), (.055, .05), (0, .11)], 7, "white", BRASS); return m
def bell_red(): return bell("bell_red", GAY[0])
def bell_blue(): return bell("bell_blue", GAY[2])
def bell_green(): return bell("bell_green", GAY[4])


def board_stand():
    """The green school board on its stand, 2 m wide; the game writes on it."""
    m = Model("board_stand"); [m.pole((x, .05, 0), (x * .92, 0, 1.9), .045, tint=WOOD_D, n=6) for x in (-.86, .86)]; m.box((0, 0, 1.22), (2.05, .07, 1.12), "wood", WOOD, .02); m.box((0, -.03, 1.22), (1.88, .04, .95), "white", (.15, .38, .30)); m.box((0, -.09, .68), (1.7, .12, .04), "wood", WOOD, .01); [m.box((x, -.11, .72), (.14, .035, .035), "white", c) for x, c in ((-.3, (1, 1, 1)), (0, GAY[1]), (.25, GAY[7]))]; return m


def word_sign(): m = Model("word_sign"); [m.pole((x, .04, 0), (x, .04, 1.72), .05, tint=WOOD_D, n=6) for x in (-.55, .55)]; m.box((0, 0, 1.35), (1.42, .07, .66), "wood", (.98, .82, .56), .025, u_m=2.0); m.gable(0, .02, 1.7, .42, 1.74, 1.96, "thatch", (1, .92, .7), .05, u_m=2.0); return m
def gate_board(): m = Model("gate_board"); m.box((0, 0, 0), (3.9, .16, .86), "wood", WOOD, .03, u_m=2.4); m.box((0, -.07, 0), (3.66, .06, .66), "white", (.98, .92, .76)); [m.box((s * 1.72, -.105, 0), (.20, .01, .60), "border", (1, .94, .8), u_m=um("border", .20)) for s in (-1, 1)]; return m


def dhol(name, c):
    """A dhol on a little stand, about .75 m high."""
    m = Model(name); m.box((0, 0, .06), (.62, .40, .10), "wood", WOOD_D, .02); m.push((0, 0, .42), 0, 1, 0, math.pi / 2); m.lathe((0, 0, -.42), [(.25, 0), (.31, .16), (.34, .42), (.31, .68), (.25, .84)], 14, "white", [c, mix(c, (1, 1, 1), .12), mix(c, (1, 1, 1), .12), c])
    for z, s in ((-.42, -1), (.42, 1)): m.lathe((0, 0, z), [(0, .005 * s), (.12, .006 * s), (.24, .004 * s), (.27, 0)][::s], 14, "white", [(.24, .16, .12), (.98, .92, .80), (.98, .92, .80)][::s]); m.lathe((0, 0, z - .03), [(.27, 0), (.28, .03), (.27, .06)], 14, "white", BRASS)
    for i in range(8): t = 6.2832 * i / 8; a = Vector((math.cos(t) * .27, math.sin(t) * .27, -.40)); b = Vector((math.cos(t + .39) * .35, math.sin(t + .39) * .35, 0)); d = Vector((math.cos(t + .78) * .27, math.sin(t + .78) * .27, .40)); m.pole(a, b, .012, strip="white", tint=(1, .95, .84), n=3); m.pole(b, d, .012, strip="white", tint=(1, .95, .84), n=3)
    m.pop(); return m
def dhol_red(): return dhol("dhol_red", (.84, .30, .20))
def dhol_blue(): return dhol("dhol_blue", (.18, .50, .78))


def little_hill():
    """The hill of tanween: grassy, a winding path of steps, two lamp posts on top."""
    m = Model("little_hill"); n = 16; prof = [(1.75, -.05), (1.55, .22), (1.18, .52), (.72, .74), (.30, .80), (0, .81)]
    for k in range(5):
        for i in range(n):
            f = lambda i, k: Vector((math.cos(6.2832 * i / n) * prof[k][0] * (1 + .06 * math.sin(3 * i + k)), math.sin(6.2832 * i / n) * prof[k][0] * .86, prof[k][1])); q = [f(i, k), f(i + 1, k), f(i + 1, k + 1), f(i, k + 1)]; c = [mix((.38, .60, .24), (.60, .80, .34), a) for a in (k / 5, k / 5, (k + 1) / 5, (k + 1) / 5)]; q, c = (q[:3], c[:3]) if k == 4 else (q, c); m.face(q, [(i / 5, k / 5), ((i + 1) / 5, k / 5), ((i + 1) / 5, (k + 1) / 5), (i / 5, (k + 1) / 5)][:len(q)], "plaster", c, True)
    for i in range(7): t = i / 6; m.box((-.62 + .70 * t + .22 * math.sin(t * 5), -1.32 + 1.2 * t, .20 + .62 * math.sin(t * 1.5)), (.36, .22, .07), "stone", (.92, .86, .76), .02, .4 * math.sin(t * 5), u_m=1.4)
    for x in (-.34, .34): m.pole((x, .12, .74), (x, .12, 1.42), .035, strip="bamboo", tint=BAMBOO, n=6); m.lathe((x, .12, 1.66), [(.16, 0), (.02, .16), (0, .20)], 8, "white", GAY[0])
    for x, y, z, c in ((-1.1, -.55, .42, 7), (1.0, -.62, .40, 1), (.62, -.92, .34, 0), (-.15, -1.16, .28, 3)): bloom(m, x, y, z, .11, GAY[c], 5)
    return m


def cloth(name, c, w=.62, h=.36):
    """A flag, its pole side at x = 0."""
    m = Model(name); P = [(w * i / 4, .05 * math.sin(i * 1.7)) for i in range(5)]
    for (x0, y0), (x1, y1) in zip(P, P[1:]): q = [(x0, y0, -h / 2), (x1, y1, -h / 2 + .02), (x1, y1, h / 2 - .02), (x0, y0, h / 2)]; m.face(q, [(0, .5)] * 4, "white", c); m.face(q[::-1], [(0, .5)] * 4, "white", mul(c, .82))
    return m
def flag_violet(): return cloth("flag_violet", GAY[6])
def flag_gold(): return cloth("flag_gold", GAY[1])
def flag_pole(): m = Model("flag_pole"); bam(m, (0, 0, 0), (0, 0, 2.15), .04); m.lathe((0, 0, 2.14), [(.05, 0), (.08, .06), (0, .16)], 7, "white", BRASS); [rock(m, math.cos(i * 1.3) * .13, math.sin(i * 1.3) * .13, .02, .08, 40 + i, (.76, .70, .62), .9) for i in range(4)]; return m
def bamboo_tall(): m = Model("bamboo_tall"); bam(m, (0, 0, 0), (.03, 0, 2.9), .06); [rock(m, math.cos(i * 1.3) * .16, math.sin(i * 1.3) * .16, .02, .09, 50 + i, (.76, .70, .62), .9) for i in range(5)]; tie(m, (0, 0, 2.6), .09); return m


def pole_top(name, c):
    m = Model(name)
    for i in range(6): t = 6.2832 * i / 6; m.face([(0, -.04, 0), (math.cos(t) * .30, -.02, math.sin(t) * .30), (math.cos(t + .62) * .22, .05, math.sin(t + .62) * .22)], [(0, .5)] * 3, "white", c if i % 2 else (1, .95, .84)); m.face([(0, -.03, 0), (math.cos(t + .62) * .22, .06, math.sin(t + .62) * .22), (math.cos(t) * .30, -.01, math.sin(t) * .30)], [(0, .5)] * 3, "white", mul(c, .8))
    m.lathe((0, -.05, -.04), [(0, 0), (.05, .04), (0, .08)], 7, "white", BRASS); return m
def pole_top_red(): return pole_top("pole_top_red", GAY[0])
def pole_top_blue(): return pole_top("pole_top_blue", GAY[2])
def pole_top_green(): return pole_top("pole_top_green", GAY[4])


def kite(name, c, e):
    """A paper kite with a tail of bows, .9 m."""
    m = Model(name); k = [(0, 0, -.44), (.36, 0, .04), (0, 0, .42), (-.36, 0, .04)]
    for f, t in (((k[0], k[1], (0, -.03, .04)), c), ((k[1], k[2], (0, -.03, .04)), e), ((k[2], k[3], (0, -.03, .04)), c), ((k[3], k[0], (0, -.03, .04)), e)): m.face(f, [(0, .5)] * 3, "white", t); m.face(f[::-1], [(0, .5)] * 3, "white", mul(t, .8))
    for a, b in ((k[0], k[2]), (k[1], k[3])): m.pole(a, b, .010, strip="bamboo", tint=BAMBOO, n=4)
    for i in range(4): x, z = .06 * math.sin(i * 1.9), -.58 - .17 * i; m.face([(x - .08, 0, z - .05), (x, 0, z), (x - .08, 0, z + .05)], [(0, .5)] * 3, "white", e); m.face([(x + .08, 0, z + .05), (x, 0, z), (x + .08, 0, z - .05)], [(0, .5)] * 3, "white", c); m.face([(x - .08, 0, z + .05), (x, 0, z), (x - .08, 0, z - .05)], [(0, .5)] * 3, "white", e); m.face([(x + .08, 0, z - .05), (x, 0, z), (x + .08, 0, z + .05)], [(0, .5)] * 3, "white", c)
    m.pole((0, 0, -.44), (.05, 0, -1.12), .006, strip="white", tint=(1, .96, .88), n=3); return m
def kite_red(): return kite("kite_red", GAY[0], GAY[3])
def kite_gold(): return kite("kite_gold", GAY[1], GAY[5])
def kite_blue(): return kite("kite_blue", GAY[2], GAY[3])
def kite_green(): return kite("kite_green", GAY[4], GAY[1])


def book_table():
    """A low table with standing books, plain covers."""
    m = Model("book_table"); m.box((0, 0, .42), (1.5, .55, .06), "wood", WOOD, .015); [m.box((x, y, .20), (.07, .07, .40), "wood", WOOD_D) for x in (-.66, .66) for y in (-.2, .2)]; x = -.62
    for i in range(9): w = .07 + .02 * (i % 3); h = .32 + .05 * ((i * 5) % 3); m.box((x + w / 2, .05, .45 + h / 2), (w, .26, h), "white", GAY[(i * 3) % 8], .008); m.box((x + w / 2, .05, .45 + h * .8), (w + .004, .264, .03), "white", BRASS); x += w + .012
    m.box((.42, -.02, .48), (.34, .26, .05), "white", GAY[2], .01, .3); m.box((.43, -.02, .53), (.30, .23, .05), "white", GAY[0], .01, -.1); return m


def tubewell():
    """The green hand pump on its cement place, with a pitcher under the spout."""
    m = Model("tubewell"); g = (.16, .50, .36); m.box((0, 0, .07), (1.25, 1.1, .14), "plaster", (.80, .78, .72), .03, skip="bottom"); m.box((0, 0, .15), (1.02, .88, .02), "plaster", (.66, .72, .72)); m.lathe((0, 0, .14), [(.17, 0), (.15, .05), (.075, .10), (.07, .70), (.12, .74), (.125, 1.0), (.10, 1.04), (.05, 1.08)], 12, "white", g)
    m.pole((0, 0, .98), (.34, 0, .96), .045, .04, strip="white", tint=g, n=7); m.pole((.34, 0, .97), (.36, 0, .84), .04, strip="white", tint=mul(g, .85), n=7); m.pole((.02, 0, 1.12), (-.20, 0, 1.24), .028, strip="white", tint=mul(g, .8), n=6); m.pole((-.18, 0, 1.23), (-.62, 0, .78), .030, .024, strip="white", tint=mul(g, .9), n=6); m.push((.40, 0, .15), 0, .42); urn(m); m.pop(); return m


def bird_house():
    """Doel's house on a bamboo: thatch roof, a round door; a perch at 2.05 in front."""
    m = Model("bird_house"); bam(m, (0, 0, 0), (0, 0, 1.78), .055); [rock(m, math.cos(i * 1.3) * .15, math.sin(i * 1.3) * .15, .02, .09, 60 + i, (.76, .70, .62), .9) for i in range(5)]; m.box((0, 0, 2.02), (.56, .48, .48), "wood", (.94, .52, .34), .02, u_m=1.6); m.gable(0, 0, .84, .74, 2.24, 2.60, "thatch", (1, .92, .7), .06, u_m=2.0)
    m.push((0, -.245, 2.06), 0, 1, math.pi / 2); m.lathe((0, 0, -.006), [(0, .012), (.105, .012)], 12, "white", (.20, .12, .10)); m.lathe((0, 0, -.01), [(.105, .02), (.14, .02)], 12, "white", (1, .94, .80)); m.pop(); m.pole((0, -.24, 1.88), (0, -.46, 1.88), .018, strip="bamboo", tint=BAMBOO, n=5); return m


def tiger_cub():
    """A plump sitting tiger cub, .8 m; a friend, not a hunter. Looks to -y."""
    m = Model("tiger_cub"); o, w, k = (.98, .60, .20), (1, .95, .86), (.24, .15, .12)
    m.lathe((0, .06, 0), [(.20, 0), (.30, .10), (.29, .26), (.20, .44), (.14, .50)], 12, "white", [o, o, o, o]); m.push((0, -.14, .20), 0, 1, .15); m.lathe((0, -.02, -.12), [(0, 0), (.13, .06), (.13, .22), (0, .32)], 9, "white", w); m.pop()
    m.push((0, -.04, .62), 0, 1); m.lathe((0, 0, -.22), [(0, 0), (.16, .03), (.265, .14), (.27, .27), (.19, .38), (0, .43)], 14, "white", o)
    for s in (-1, 1):
        m.lathe((s * .19, .02, .13), [(0, -.02), (.085, .02), (.075, .10), (0, .13)], 8, "white", o); m.lathe((s * .19, -.045, .15), [(0, 0), (.045, .02), (0, .07)], 6, "white", w); ball(m, s * .115, -.222, -.005, .058, k, 9); ball(m, s * .100, -.274, .018, .016, (1, 1, 1), 6); m.lathe((s * .05, -.245, -.115), [(0, -.05), (.07, 0), (0, .05)], 8, "white", w)
        for z in (-.02, .06): m.box((s * .255, -.05, z), (.03, .12, .022), "white", k, 0, 0)
        m.pole((s * .13, -.17, -.62 + .06), (s * .13, -.09, -.34), .075, .06, strip="white", tint=o, n=8); m.lathe((s * .13, -.21, -.62), [(0, 0), (.085, .02), (.08, .08), (0, .11)], 8, "white", w); m.lathe((s * .27, -.04, -.62), [(0, 0), (.12, .03), (.10, .13), (0, .17)], 8, "white", o)
    m.lathe((0, -.292, -.075), [(0, -.022), (.030, 0), (0, .022)], 6, "white", (.92, .46, .44)); [m.box((0, -.10 + .09 * i, .195 - .012 * i * i), (.17 - .03 * i, .03, .03), "white", k) for i in range(3)]; m.pop()
    for z, r in ((.18, .305), (.30, .285), (.40, .235)):
        for a in (.5, 2.64): [m.box((math.cos(a + d) * r, .06 + math.sin(a + d) * r, z), (.13, .03, .035), "white", k, 0, a + d + math.pi / 2) for d in (0,)]
    P = [(.10, .30, .08), (.34, .40, .10), (.50, .28, .20), (.52, .16, .36)]; [m.pole(a, b, .045, .042, strip="white", tint=o if i < 2 else k, n=7) for i, (a, b) in enumerate(zip(P, P[1:]))]; return m


def firefly_jar(): m = Model("firefly_jar"); m.lathe((0, 0, 0), [(.20, 0), (.26, .04), (.26, .40), (.19, .50), (.19, .54)], 12, "white", [(.92, 1, .72), (.94, 1, .66), (.86, .96, .78), (.90, .98, .86)]); m.lathe((0, 0, .54), [(.21, 0), (.21, .09), (0, .10)], 12, "wood", WOOD); m.lathe((0, 0, .50), [(.215, 0), (.225, .02), (.215, .05)], 12, "white", GAY[5]); [ball(m, math.cos(i * 2.4) * .262, math.sin(i * 2.4) * .262, .12 + .07 * (i % 4), .022, (1, .92, .30), 5) for i in range(8)]; return m
def lamp_glass(): m = Model("lamp_glass"); m.lathe((0, 0, -.16), [(.05, 0), (.13, .08), (.135, .18), (.07, .30), (0, .31)], 10, "white", (1, .90, .56)); return m


def letter_board():
    """The child's own letter on a painted board, 1.5 m; the game writes the letter at 1.12."""
    m = Model("letter_board"); [m.pole((x, .05, 0), (x, .03, 1.55), .045, tint=WOOD_D, n=6) for x in (-.46, .46)]; m.box((0, 0, 1.10), (1.14, .08, .92), "wood", WOOD, .025, u_m=2.0); m.box((0, -.035, 1.10), (.98, .05, .76), "white", (1, .98, .90), .01); [m.lathe((x, -.03, 1.56), [(0, 0), (.06, .04), (0, .10)], 7, "white", BRASS) for x in (-.46, .46)]; m.box((0, -.05, .60), (.96, .01, .10), "border", (1, .94, .80), u_m=um("border", .10)); m.box((0, 0, .60), (1.0, .06, .12), "wood", WOOD); return m


def bed(m, w, d):
    """A raised garden bed framed with bamboo."""
    m.box((0, 0, .07), (w, d, .14), "plaster", SOIL_D, .02); [bam(m, (-w / 2 - .05, s * d / 2, .10), (w / 2 + .05, s * d / 2, .10), .055) for s in (-1, 1)]; [bam(m, (s * w / 2, -d / 2 - .05, .13), (s * w / 2, d / 2 + .05, .13), .055) for s in (-1, 1)]


def flower_bed():
    m = Model("flower_bed"); bed(m, 2.3, 1.5); rd = random.Random(2)
    for j in range(3):
        for i in range(5): x, y, h = -.92 + .46 * i + rd.uniform(-.06, .06), -.48 + .48 * j + rd.uniform(-.05, .05), .34 + .10 * j + rd.uniform(-.04, .06); m.push((0, 0, .12)); stem(m, x, y, h); bloom(m, x, y, h, .135, GAY[[0, 1, 7, 3, 6][(i + j * 2) % 5]], 6); m.pop()
    return m


def veg_bed():
    """Cabbages, brinjals, tomatoes and a bean frame."""
    m = Model("veg_bed"); bed(m, 2.5, 1.7); rd = random.Random(5)
    for i in range(4):
        x, y = -.90 + .60 * i, -.55; [m.face([(x, y, .16), (x + math.cos(t - .5) * .20, y + math.sin(t - .5) * .20, .24), (x + math.cos(t) * .27, y + math.sin(t) * .27, .36), (x + math.cos(t + .5) * .20, y + math.sin(t + .5) * .20, .24)], [(0, .5)] * 4, "white", [(.36, .60, .28), (.52, .78, .40), (.72, .90, .56), (.52, .78, .40)], False) for t in [6.2832 * k / 7 for k in range(7)]]; ball(m, x, y, .30, .13, (.70, .90, .52), 8)
    for i in range(4): x, y = -.90 + .60 * i, .02; stem(m, x, y, .62); stem(m, x, y, .48, .08); ball(m, x + .10, y - .08, .40, .065, (.86, .20, .16) if i % 2 else (.44, .22, .52), 7, 1.1); ball(m, x - .10, y - .05, .32, .06, (.96, .46, .20) if i % 2 else (.44, .22, .52), 7, 1.1)
    for i in range(5): x = -1.0 + .5 * i; bam(m, (x, .45, .1), (x, .68, 1.12), .022)
    for z in (.45, .80, 1.10): bam(m, (-1.1, .45 + .23 * (z - .1), z), (1.1, .45 + .23 * (z - .1), z), .018)
    for i in range(20): x, t = rd.uniform(-1.05, 1.05), rd.uniform(.15, 1); ball(m, x, .42 + .22 * t, .12 + t * .98, rd.uniform(.05, .09), mix((.34, .62, .26), (.60, .84, .36), rd.random()), 5)
    return m


def islet(): m = Model("islet"); m.lathe((0, 0, -.12), [(1.02, 0), (.98, .10), (.84, .20)], 16, "plaster", (.92, .78, .52)); m.lathe((0, 0, .06), [(.86, 0), (.66, .12), (.30, .18), (0, .19)], 16, "plaster", [(.42, .66, .26), (.52, .76, .32), (.60, .82, .36)]); [rock(m, math.cos(t) * .86, math.sin(t) * .8, .04, .13, 30 + i, (.78, .72, .64), .8) for i, t in enumerate((.6, 2.2, 3.6, 5.0))]; [bloom(m, x, y, .20, .09, GAY[c], 5) for x, y, c in ((-.4, -.45, 7), (.35, -.5, 1))]; return m


def tea_row():
    """Three clipped tea bushes with young leaves."""
    m = Model("tea_row")
    for i, x in enumerate((-.62, 0, .62)): m.lathe((x, .06 * (i % 2), 0), [(.20, 0), (.36, .16), (.38, .36), (.30, .47), (0, .52)], 10, "plaster", [(.16, .36, .16), (.20, .46, .20), (.30, .58, .24), (.44, .72, .30)]); [ball(m, x + math.cos(k * 2.4) * .21 * (k > 0), .06 * (i % 2) + math.sin(k * 2.4) * .21 * (k > 0), .50, .05, (.66, .88, .40), 5) for k in range(6)]
    return m


# =============================================================================
# The other learning games: nest, fruit, hiding places, doors, hedges, jars, stones
# =============================================================================
ALL += ["bench"] + ["nest_%d" % i for i in range(7)] + ["nest_branch", "twigs", "straw", "cotton", "fruit_basket", "fruit_mango", "fruit_jackfruit", "fruit_lichi", "fruit_sign", "big_jar",
        "front_mud", "front_blue", "front_pink", "front_green", "leaf_blue", "leaf_red", "leaf_green", "leaf_violet", "leaf_gold", "leaf_teal", "maze_gate", "maze_leaf", "path_tile", "letter_jar", "step_stone", "sky_isle", "paint_tray", "race_flag", "ghat_board"]


def bench():
    """The station's bench by itself, 1.5 m."""
    m = Model("bench"); m.box((0, 0, .44), (1.5, .44, .06), "wood", WOOD, .015); m.box((0, .20, .74), (1.5, .05, .34), "wood", WOOD, .015); [m.box((s * .6, .03, .21), (.07, .40, .42), "wood", WOOD_D) for s in (-1, 1)]; return m


def _nest(k):
    """Doel's nest after k of 6 steps: twigs, then a woven bowl, leaves, a soft lining, three blue eggs."""
    m = Model("nest_%d" % k); rd = random.Random(77)
    for i in range(7 + k * 6):
        a, h = rd.uniform(0, 6.28), .015 + .040 * min(3.4, i / 11); r = .34 + .05 * h * 10 + rd.uniform(-.03, .03); p = Vector((math.cos(a) * r, math.sin(a) * r, h)); q = Vector((math.cos(a + 1.15) * r, math.sin(a + 1.15) * r, h + .03)); c = (p + q) / 2 * Vector((1.16, 1.16, 1)); c.z = h + .02; t = mix((.52, .33, .18), (.86, .62, .36), rd.random()); m.pole(p, c, .020, .018, strip="wood", tint=t, n=4); m.pole(c, q, .018, .012, strip="wood", tint=t, n=4)
    if k >= 2: m.lathe((0, 0, 0), [(.20, .01), (.34, .05), (.40, .06 + .016 * k), (.33, .06 + .014 * k), (.20, .05), (0, .045)], 14, "thatch", [(.60, .40, .22), (.80, .56, .30), (.92, .70, .40), (.72, .50, .28), (.60, .42, .24)], u_rep=2)
    if k >= 3:
        for i in range(8): t = 6.2832 * i / 8; g = mix((.34, .62, .24), (.58, .82, .34), (i % 3) / 2); q = [(math.cos(t) * .38, math.sin(t) * .38, .12), (math.cos(t + .22) * .52, math.sin(t + .22) * .52, .20), (math.cos(t + .1) * .66, math.sin(t + .1) * .66, .19), (math.cos(t - .08) * .52, math.sin(t - .08) * .52, .14)]; m.face(q, [(0, .5)] * 4, "white", g); m.face(q[::-1], [(0, .5)] * 4, "white", mul(g, .75))
    if k >= 5: [ball(m, math.cos(i * 2.4) * .17 * (i > 0), math.sin(i * 2.4) * .17 * (i > 0), .09, .10, (.99, .95, .86), 7) for i in range(6)]
    if k >= 6: [m.lathe((x, y, .13), [(0, 0), (.055, .04), (.058, .09), (.03, .14), (0, .15)], 9, "white", [(.56, .84, .86), (.66, .92, .92), (.72, .95, .95), (.80, .97, .97)]) for x, y in ((-.10, 0), (.07, -.08), (.06, .09))]
    return m


for _k in range(7): globals()["nest_%d" % _k] = (lambda k: lambda: _nest(k))(_k)


def nest_branch():
    """The mango bough that carries the nest: from the trunk (3.3, 1.9) out to the left."""
    m = Model("nest_branch"); P = [Vector(p) for p in ((3.5, 3.4, 1.7), (2.2, 2.2, 2.14), (.8, .8, 2.36), (-.5, 0, 2.42), (-2.0, -.25, 2.62))]; R = (.19, .16, .13, .10, .05)
    for a, b, r0, r1 in zip(P, P[1:], R, R[1:]): m.pole(a, b, r0, r1, strip="wood", tint=(.66, .46, .30), n=8, u_m=1.4)
    for a, b, r in ((P[2], (.5, .2, 3.1), .06), (P[3], (-1.3, .5, 3.05), .05), (P[3], (-.9, -.7, 2.2), .035)): m.pole(a, b, r, r * .4, strip="wood", tint=(.66, .46, .30), n=6)
    rd = random.Random(4)
    for c, n, s in (((.5, .2, 3.15), 9, .42), ((-1.35, .5, 3.1), 8, .38), ((-2.1, -.3, 2.66), 7, .34), ((-.95, -.75, 2.2), 5, .24)):
        for i in range(n): t, u = rd.uniform(0, 6.28), rd.uniform(-.4, .8); d = Vector((math.cos(t), math.sin(t), u)).normalized(); sd = d.cross(Vector((0, 0, 1))).normalized() * .055; b = Vector(c) + d * .05; g = mix((.20, .48, .18), (.50, .76, .28), rd.random()); q = [b, b + d * s * .5 + sd, b + d * s, b + d * s * .5 - sd]; m.face(q, [(0, .5)] * 4, "white", g); m.face(q[::-1], [(0, .5)] * 4, "white", mul(g, .8))
    [m.lathe((x, y, z), [(0, -.22), (.07, -.16), (.085, -.07), (.04, 0), (0, .01)], 8, "white", [(.98, .70, .18), (.98, .80, .24), (.80, .82, .30), (.50, .66, .24)]) for x, y, z in ((-1.35, .35, 2.95), (.55, .1, 2.95))]; return m


def twigs(): m = Model("twigs"); rd = random.Random(1); [m.pole((-.42 + rd.uniform(-.04, .04), -.12 + .06 * i, .04 + .035 * (i % 2)), (.40 + rd.uniform(-.05, .05), .14 - .07 * i, .07 + .03 * (i % 3)), .034, .022, strip="wood", tint=mix((.56, .36, .20), (.86, .62, .38), (i % 3) / 2), n=5) for i in range(6)]; m.pole((.1, 0, .09), (.28, -.16, .22), .018, .010, strip="wood", tint=(.70, .48, .28), n=4); [m.face([(.28, -.16, .22), (.36, -.24, .26), (.44, -.20, .34), (.34, -.13, .28)][::d], [(0, .5)] * 4, "white", (.46, .72, .28)) for d in (1, -1)]; return m
def straw(): m = Model("straw"); m.pole((-.40, 0, .13), (.40, 0, .13), .13, strip="thatch", tint=(1, .88, .54), n=9, u_m=.8); m.pole((-.04, 0, .13), (.04, 0, .13), .142, strip="white", tint=(.62, .40, .22), n=9); rd = random.Random(2); [m.pole((s * .38, rd.uniform(-.1, .1), .13 + rd.uniform(-.09, .1)), (s * .56, rd.uniform(-.16, .16), .13 + rd.uniform(-.12, .15)), .012, .006, strip="white", tint=(.98, .84, .46), n=3) for s in (-1, 1) for _ in range(6)]; return m
def cotton(): m = Model("cotton"); [ball(m, x, y, z, r, (1, .99, .95), 9) for x, y, z, r in ((0, 0, .16, .20), (-.20, .04, .13, .15), (.20, -.02, .13, .16), (.05, -.15, .12, .13), (-.04, .05, .30, .13))]; [m.pole((math.cos(t) * .10, math.sin(t) * .08, .01), (math.cos(t) * .34, math.sin(t) * .28, .06), .022, .008, strip="wood", tint=(.60, .42, .26), n=4) for t in (.4, 2.0, 3.6, 5.2)]; return m


def fruit_basket(): m = Model("fruit_basket"); m.lathe((0, 0, 0), [(.36, 0), (.44, .08), (.55, .38), (.60, .42), (.55, .46), (.49, .40), (.40, .09), (0, .08)], 16, "thatch", [(.74, .52, .30), (.90, .66, .38), (.66, .42, .24), (.80, .54, .30), (.60, .44, .28), (.54, .38, .24), (.50, .36, .22)], u_rep=3); m.lathe((0, 0, .20), [(.492, 0), (.522, .11)], 16, "border", (1, .92, .74), u_rep=.7); return m
def _stalk(m, z): m.pole((0, 0, z), (.03, 0, z + .13), .014, .010, strip="wood", tint=(.50, .34, .18), n=4); [m.face([(.02, 0, z + .08), (.10, -.05, z + .13), (.24, 0, z + .12), (.11, .05, z + .10)][::d], [(0, .5)] * 4, "white", (.40, .68, .26)) for d in (1, -1)]
def fruit_mango(): m = Model("fruit_mango"); m.lathe((0, 0, -.20), [(0, 0), (.09, .03), (.155, .13), (.165, .22), (.12, .33), (0, .37)], 12, "white", [(.98, .50, .16), (.99, .66, .18), (.99, .76, .22), (.98, .78, .24), (.90, .78, .26)], squash=.86); _stalk(m, .15); return m


def fruit_jackfruit():
    m = Model("fruit_jackfruit"); prof = [(0, 0), (.12, .04), (.19, .16), (.20, .30), (.15, .44), (0, .50)]; m.lathe((0, 0, -.27), prof, 12, "white", [(.60, .66, .22), (.68, .74, .26), (.74, .80, .30), (.70, .78, .30), (.58, .70, .28)])
    for k in range(6):
        for i in range(9): t = 6.2832 * (i + .5 * (k % 2)) / 9; z = .06 + .072 * k; r = .19 * math.sin(math.pi * min(1, (z + .06) / .60)) ** .6; p = Vector((math.cos(t) * r, math.sin(t) * r, z - .27)); m.lathe((p.x, p.y, p.z), [(0, -.022), (.024, 0), (0, .022)], 4, "white", (.84, .88, .42))
    _stalk(m, .22); return m


def fruit_lichi():
    m = Model("fruit_lichi")
    for x, y, z in ((0, 0, 0), (-.13, .03, .04), (.12, .04, .05), (.0, -.09, .10)): m.lathe((x, y, z - .10), [(0, 0), (.075, .03), (.10, .10), (.07, .17), (0, .20)], 9, "white", [(.80, .20, .26), (.90, .28, .32), (.94, .38, .40), (.90, .40, .40)]); m.pole((x, y, z + .09), (.0, .02, .27), .008, strip="wood", tint=(.50, .34, .18), n=3)
    _stalk(m, .22); return m


def fruit_sign(): m = Model("fruit_sign"); m.pole((0, 0, 0), (0, 0, 1.12), .035, strip="bamboo", tint=BAMBOO, n=6); m.box((0, 0, 1.44), (.70, .05, .66), "wood", WOOD, .03, u_m=2.0); m.box((0, -.025, 1.44), (.58, .03, .54), "white", (1, .98, .90), .01); return m


def big_jar():
    """A motka, big enough to hide behind."""
    m = Model("big_jar"); red = (.88, .50, .34); m.lathe((0, 0, 0), [(.28, 0), (.56, .22), (.70, .56), (.62, .90), (.38, 1.10), (.36, 1.18), (.46, 1.26), (.34, 1.25), (0, 1.0)], 16, "plaster", [red, red, red, mul(red, .94), mul(red, .88), mul(red, 1.08), mul(red, .8), (.26, .15, .10)]); m.lathe((0, 0, .60), [(.698, 0), (.655, .22)], 16, "border", (1, .92, .80), u_rep=.9); return m


def front(name, wall, dado):
    """A small home seen from the lane: thick clay wall, a doorway 1.0 x 1.8 m (its leaf is a model of its own), thatch, a step, a painted dado."""
    m = Model(name); W, H = 2.5, 2.05; h = arch(0, 1.04, .02, 1.84, 8, .03); m.wall((-W / 2, -.10), (W / 2, -.10), 0, H, .26, "plaster", wall, [[(x + W / 2, z) for x, z in h]], 3.0, 1.2); m.box((0, .75, 1.0), (W - .1, 1.3, 2.0), "plaster", mul(wall, .9)); m.panel((0, .085, 0), (1, 0, 0), (0, 0, 1), [(-.6, 0), (.6, 0), (.6, 1.95), (-.6, 1.95)], [], "plaster", (.24, .16, .13)); m.frame((-W / 2, -.10), (W / 2, -.10), [(x + W / 2, z) for x, z in h], .09, .06, (1, .97, .90))
    for s in (-1, 1): m.box((s * .90, -.125, .30), (.58, .04, .50), "plaster", dado, .01); m.box((s * .90, -.15, .30), (.50, .01, .20), "border", (1, .94, .80), u_m=um("border", .20)); m.box((s * .92, -.13, 1.30), (.34, .05, .42), "white", (1, .97, .90), .01); m.box((s * .92, -.16, 1.30), (.26, .02, .34), "lattice", (.60, .40, .24), u_m=.8)
    m.gable(0, .45, W + .7, 2.3, 2.02, 2.95, "thatch", (1, .92, .72), .13, ridge=.10, u_m=2.4); m.box((0, -.52, .05), (1.5, .60, .10), "brick", mul(BRICK, 1.0), .02, u_m=um("brick", .4)); m.push((1.02, -.52, 0), 0, .46); urn(m); m.pop(); return m
def front_mud(): return front("front_mud", (.98, .80, .58), (.80, .44, .30))
def front_blue(): return front("front_blue", (.70, .88, .94), (.22, .48, .66))
def front_pink(): return front("front_pink", (.98, .78, .74), (.76, .32, .36))
def front_green(): return front("front_green", (.80, .92, .72), (.30, .56, .34))


def leaf(name, c):
    """A door's leaf, 1.0 x 1.82, hinge at x = 0, seen from -y."""
    m = Model(name); o = arch(.5, 1.0, .03, 1.80, 8, .03)
    for y, s in ((-.035, 1), (.035, -1)): m.panel((0, y, 0), (s, 0, 0), (0, 0, 1), o if s > 0 else [(-a, b) for a, b in o][::-1], [], "wood", c, 2.0)
    for z in (.42, 1.10): m.box((.5, -.05, z), (.82, .03, .11), "wood", mul(c, .72), .008); m.box((.5, -.068, z), (.30, .008, .09), "border", (1, .94, .78), u_m=um("border", .09))
    m.lathe((.84, -.09, .86), [(0, -.05), (.05, 0), (0, .05)], 8, "white", BRASS); return m
def leaf_blue(): return leaf("leaf_blue", (.26, .56, .74))
def leaf_red(): return leaf("leaf_red", (.84, .36, .26))
def leaf_green(): return leaf("leaf_green", (.32, .62, .34))
def leaf_violet(): return leaf("leaf_violet", (.60, .40, .76))
def leaf_gold(): return leaf("leaf_gold", (.94, .66, .22))
def leaf_teal(): return leaf("leaf_teal", (.22, .72, .66))


def maze_gate(): m = Model("maze_gate"); [(m.box((s * .74, 0, .72), (.26, .26, 1.44), "brick", OLD, .02, u_m=um("brick", .6), skip="bottom"), m.box((s * .74, 0, 1.49), (.34, .34, .10), "stone", (.90, .84, .76), .02, u_m=1.6), ball(m, s * .74, 0, 1.64, .12, BRASS, 9)) for s in (-1, 1)]; P = [(-.74, 1.50), (-.52, 1.86), (0, 2.02), (.52, 1.86), (.74, 1.50)]; [m.pole((a, 0, b), (c, 0, d), .035, strip="bamboo", tint=BAMBOO, n=6) for (a, b), (c, d) in zip(P, P[1:])]; [ball(m, x, -.03, z, .10, mix((.34, .62, .26), (.60, .84, .36), (i % 3) / 2), 6) for i, (x, z) in enumerate(((-.66, 1.68), (-.42, 1.92), (-.16, 2.02), (.16, 2.02), (.42, 1.92), (.66, 1.68)))]; [bloom(m, x, -.12, z, .08, GAY[7], 5) for x, z in ((-.54, 1.82), (0, 2.04), (.54, 1.82))]; return m
def maze_leaf(): m = Model("maze_leaf"); [m.box((x, 0, .56), (.17, .05, 1.0 + .10 * math.cos(x * 2.4)), "wood", (.98, .74, .42), .015) for x in (-.5, -.3, -.1, .1, .3, .5)]; [m.box((0, .045, z), (1.18, .04, .09), "wood", WOOD, .01) for z in (.30, .84)]; return m
def path_tile(): m = Model("path_tile"); m.face([(-.87, -.87, .012), (.87, -.87, .012), (.87, .87, .012), (-.87, .87, .012)], [(0, 0), (.55, 0), (.55, 1), (0, 1)], "plaster", (.93, .74, .50)); rd = random.Random(3); [m.lathe((x + rd.uniform(-.06, .06), y + rd.uniform(-.06, .06), .012), [(.21 + rd.uniform(-.03, .03), 0), (.17, .028), (0, .03)], 7, "stone", mix((.94, .86, .74), (.82, .76, .68), rd.random()), u_rep=.6) for x, y in ((-.46, -.44), (.40, -.40), (-.02, .02), (-.42, .46), (.46, .44))]; return m


def letter_jar(): m = Model("letter_jar"); m.lathe((0, 0, 0), [(.22, 0), (.30, .05), (.31, .42), (.22, .54), (.22, .60)], 14, "white", [(.72, .90, .94), (.80, .95, .98), (.86, .98, 1), (.78, .93, .97)]); m.lathe((0, 0, .60), [(.245, 0), (.245, .10), (0, .11)], 14, "wood", WOOD, u_rep=1); m.lathe((0, 0, .53), [(.24, 0), (.255, .03), (.24, .06)], 14, "white", GAY[0]); m.lathe((0, 0, .14), [(.312, 0), (.314, .12)], 14, "border", (1, .94, .78), u_rep=.6); return m
def step_stone(): m = Model("step_stone"); m.lathe((0, 0, -.05), [(.80, 0), (.78, .14), (.66, .20), (0, .21)], 11, "stone", [(.70, .64, .58), (.90, .84, .74), (.98, .92, .82)], u_rep=2); [bloom(m, math.cos(t) * .84, math.sin(t) * .84, .06, .08, GAY[c], 5) for t, c in ((.7, 7), (2.5, 1), (4.2, 3))]; return m


def sky_isle():
    """A little floating green island: grass on top, earth and roots below. 2.6 m across, top at 0."""
    m = Model("sky_isle"); n = 14; prof = [(0, 0), (.9, -.02), (1.30, -.10), (1.22, -.26), (.92, -.62), (.52, -1.02), (.16, -1.30), (0, -1.34)]; col = [(.62, .84, .36), (.60, .82, .34), (.54, .76, .30), (.62, .44, .27), (.52, .36, .22), (.44, .30, .19), (.38, .26, .17), (.38, .26, .17)]
    for k in range(len(prof) - 1):
        for i in range(n):
            f = lambda i, k: (math.cos(6.2832 * i / n) * prof[k][0] * (1 + .07 * math.sin(3 * i + k)), math.sin(6.2832 * i / n) * prof[k][0] * (1 + .06 * math.cos(2 * i + k)), prof[k][1]); q = [f(i, k), f(i, k + 1), f(i + 1, k + 1), f(i + 1, k)]; c = [col[k], col[k + 1], col[k + 1], col[k]]; uv = [(i / 4, k / 4), (i / 4, (k + 1) / 4), ((i + 1) / 4, (k + 1) / 4), ((i + 1) / 4, k / 4)]; q, c, uv = (q[1:], c[1:], uv[1:]) if k == 0 else (q[:3], c[:3], uv[:3]) if k == len(prof) - 2 else (q, c, uv); m.face(q, uv, "plaster", c, True)
    [bloom(m, math.cos(t) * 1.0, math.sin(t) * 1.0, .0, .10, GAY[c], 5) for t, c in ((3.9, 7), (4.6, 1), (5.4, 3), (.4, 0))]; return m


def paint_tray(): m = Model("paint_tray"); m.lathe((0, 0, 0), [(.30, 0), (.42, .10), (.44, .30), (.40, .30), (.36, .14), (0, .13)], 12, "plaster", [SKIN, SKIN, mul(SKIN, 1.1), mul(SKIN, .8), mul(SKIN, .6)]); m.lathe((0, 0, .27), [(.40, 0), (0, .005)], 12, "white", (.99, .80, .26)); return m
def race_flag(): m = Model("race_flag"); bam(m, (0, 0, -.5), (0, 0, 2.6), .045); [m.face([(.02 + .26 * i, 0, 2.0 + .26 * j), (.28 + .26 * i, -.03 * (i + 1), 2.0 + .26 * j), (.28 + .26 * i, -.03 * (i + 1), 2.26 + .26 * j), (.02 + .26 * i, 0, 2.26 + .26 * j)][::d], [(0, .5)] * 4, "white", GAY[0] if (i + j) % 2 else (1, .97, .90)) for i in range(3) for j in range(2) for d in (1, -1)]; return m


def ghat_board():
    """A landing place on the river: three brick steps, two posts and an empty board for the letter (its middle at 2.0)."""
    m = Model("ghat_board"); [m.box((0, -.3 - .42 * i, .34 - .17 * i), (2.3, .46, .20), "brick", mix(BRICK, OLD, .4), .02, u_m=um("brick", .5)) for i in range(3)]; [m.pole((s * .92, .1, .2), (s * .92, .1, 2.9), .06, tint=WOOD_D, n=7) for s in (-1, 1)]; m.box((0, .05, 2.02), (1.94, .09, 1.50), "wood", WOOD, .03, u_m=2.0); m.box((0, .0, 2.02), (1.72, .05, 1.28), "white", (1, .98, .90), .01); m.gable(0, .08, 2.3, .62, 2.82, 3.14, "thatch", (1, .92, .7), .07, u_m=2.0); return m


# =====================================================================
# "আমার হিরো" (P3 scene 02): the wooden veranda by the river
# =====================================================================
ALL += ["veranda", "hero_stand", "hero_stand_gold", "big_pot", "mora"]
TEAK = (.74, .43, .25); TEAK_D = (.55, .30, .17); TEAK_L = (.90, .60, .38); LEAF_D = (.03, .40, .29); GOLD_L = (1, .80, .30)


def carved(m, outline, holes, y0, y1, tint, x=0.0, z=0.0, flip=1):
    """Fretwork: a board cut to `outline` (x, z) with round holes, from y0 to y1."""
    o = [(p[0], p[1]) for p in outline]; o = o if area(o) > 0 else o[::-1]
    hs = [[(cx + r * math.cos(t), cz + r * math.sin(t)) for t in (6.2832 * i / 10 for i in range(10))] for cx, cz, r in holes]
    m.push((x, 0, z), 0, (flip, 1, 1))
    m.panel((0, y0, 0), (1, 0, 0), (0, 0, 1), o, hs, "wood", tint, 2.0); m.panel((0, y1, 0), (-1, 0, 0), (0, 0, 1), [(-a, b) for a, b in o][::-1], [[(-a, b) for a, b in h][::-1] for h in hs], "wood", tint, 2.0)
    for loop, inner in [(o, False)] + [(h, True) for h in hs]:
        for p, q in zip(loop, loop[1:] + loop[:1]):
            k = [(p[0], y0, p[1]), (p[0], y1, p[1]), (q[0], y1, q[1]), (q[0], y0, q[1])]; m.face(k[::-1] if inner else k, [(0, .2), (0, .8), (.1, .8), (.1, .2)], "wood", mul(tint, .74))
    m.pop()


def turned(m, x, y, h, s=1.0):
    """A turned post on a square foot, h tall."""
    m.box((x, y, .30), (.44 * s, .44 * s, .60), "wood", TEAK, .03, along='z'); m.box((x, y, h - .22), (.40 * s, .40 * s, .44), "wood", TEAK, .03, along='z')
    r = [(.17, .60), (.21, .63), (.21, .70), (.13, .74), (.12, .82), (.20, .95), (.22, 1.08), (.17, 1.24), (.12, 1.32), (.15, 1.36), (.15, 1.42), (.12, 1.46), (.135, 1.9), (.12, h - .92), (.16, h - .88), (.16, h - .80), (.11, h - .75), (.19, h - .58), (.19, h - .50), (.15, h - .44)]
    m.lathe((x, y, 0), [(a * s, b) for a, b in r], 14, "wood", [mul(TEAK, 1.06 if i % 5 else .82) for i in range(len(r))], u_rep=1)


def veranda():
    """A country house's veranda seen from inside: planks, a painted wall with a green window, carved posts and railing. Floor at 0, the river lies to +y."""
    m = Model("veranda"); R = 2.15; X0, X1 = -3.45, 7.6; rd = random.Random(7); H = 3.75
    for i in range(27):                                                                                                  # planks, their ends not in one line
        y = 2.34 - .30 * i - .15; cuts = [X0 - .2, rd.uniform(-1.8, 0.4), rd.uniform(2.4, 5.0), X1]
        for a, b in zip(cuts, cuts[1:]): m.box(((a + b) / 2, y, -.03), (b - a - .012, .288, .06), "wood", mul(TEAK_L, rd.uniform(.80, 1.02)), 0, u_m=2.2, skip="bottom")
    m.box(((X0 + X1) / 2, 2.36, -.45), (X1 - X0 + .3, .10, .86), "wood", TEAK_D, 0, u_m=2.4)
    a, b = (-3.3, -5.8), (-3.3, 1.94); win = 5.55                                                                         # the wall on the left
    m.wall(a, b, 0, 5.6, .2, "plaster", (1, .97, .91), [rect(win, 1.12, 1.12, 1.62)], reveal=CREAM); shutters(m, a, b, win, 1.12, 1.12, 1.62, (.16, .48, .36), .2, TEAK)
    A, B = Vector((-3.3, -5.8, 0)), Vector((-3.3, 1.94, 0)); m.box((-3.27, -1.93, .30), (.08, 7.74, .60), "plaster", (.80, .42, .30), 0, u_m=3.0); m.box((-3.26, -1.93, .64), (.08, 7.74, .07), "wood", TEAK_D, 0)
    alpona(m, a, b, .32, 15, (1, .95, .88), .075, .15); alpona(m, a, b, 3.05, 15, (.78, .40, .30), .008, .13)
    for x in (-2.98, 5.3): turned(m, x, R, H)                                                                              # posts and the beam
    m.box(((X0 + X1) / 2, R, H + .12), (X1 - X0 + .4, .26, .26), "wood", TEAK, .03, u_m=2.4); m.box(((X0 + X1) / 2, R - .02, H - .06), (X1 - X0 + .4, .10, .10), "wood", TEAK_D, .02)
    arc = [(1.45 - 1.33 * math.cos(t) * (1 + .035 * math.sin(t * 18)), -1.45 + 1.33 * math.sin(t) * (1 + .035 * math.sin(t * 18))) for t in (math.pi / 2 * i / 26 for i in range(27))]
    bracket = [(0, 0), (0, -1.45)] + arc + [(1.45, 0)]; eyes = [(.24, -.24, .14), (.56, -.15, .08), (.15, -.56, .08), (.84, -.085, .05), (.085, -.84, .05)]
    for x, f in ((-2.80, 1), (5.12, -1), (5.48, 1)): carved(m, bracket, eyes, R - .05, R + .05, TEAK_L, x, H - .10, f)
    n = 22                                                                                                                # a fringe of little leaves under the beam
    for i in range(n):
        x = -1.25 + 4.9 * (i + .5) / n; w = 4.9 / n; q = [(-w * .48, 0), (-w * .48, -.10), (-w * .22, -.20), (0, -.27), (w * .22, -.20), (w * .48, -.10), (w * .48, 0)]; carved(m, q, [(0, -.11, .035)], R - .035, R + .035, TEAK_L if i % 2 else TEAK, x, H - .10)
    m.box(((X0 + X1) / 2 + .25, R, .98), (X1 - X0 - .3, .17, .09), "wood", TEAK, .02, u_m=2.4); m.box(((X0 + X1) / 2 + .25, R, .87), (X1 - X0 - .3, .08, .06), "wood", TEAK_D, 0); m.box(((X0 + X1) / 2 + .25, R, .14), (X1 - X0 - .3, .13, .09), "wood", TEAK, .02, u_m=2.4)
    x = -2.56
    while x < X1:
        if abs(x - 5.3) > .3: m.lathe((x, R, .18), [(.055, 0), (.03, .09), (.075, .22), (.080, .31), (.032, .50), (.055, .56), (.038, .66)], 8, "wood", TEAK_L, u_rep=.6)
        x += .31
    m.slope((8.2, 3.15, H - .03), (-4.2, 3.15, H - .03), (-4.2, -5.9, H + 2.6), (8.2, -5.9, H + 2.6), "thatch", THATCH, .12, u_m=2.0, under=(.86, .62, .40))
    for i in range(11): u = -3.9 + 1.16 * i; bam(m, (u, 3.1, H - .15), (u, -5.8, H + 2.43), .05, n=6)
    for i in range(3): bam(m, (-4.1, 1.0 - 2.2 * i, H + .36 + .63 * i), (8.1, 1.0 - 2.2 * i, H + .36 + .63 * i), .045, n=6)
    return m


def _petal(m, t0, z, ang, L, w, tint, R=1.105):
    """A leaf lying on the stand's round side at angle t0; ang turns it."""
    e = Vector((math.cos(ang), math.sin(ang))); f = Vector((-e.y, e.x)); P = lambda p, k: (math.cos(t0 + p.x / R) * (R + k), math.sin(t0 + p.x / R) * (R + k), z + p.y)
    c, a, b, l, r, t = Vector((0, 0)), e * L * .08, e * L * .5, e * L * .45 + f * w, e * L * .45 - f * w, e * L
    for q in ((a, r, t, b), (a, b, t, l)): m.face([P(q[0], .004), P(q[1], .006), P(q[2], .004), P(q[3], .030)] if q[1] is r else [P(q[0], .004), P(q[1], .030), P(q[2], .004), P(q[3], .006)], [(0, .5)] * 4, "white", tint, True)


def hero_stand():
    """The green part of the round stand the hero stands on, 2.4 m wide, .44 high."""
    m = Model("hero_stand"); m.lathe((0, 0, 0), [(1.10, .02), (1.10, .34)], 48, "white", LEAF_D); m.lathe((0, 0, 0), [(1.10, .425), (1.02, .44), (.60, .44), (0, .44)], 48, "white", [(.20, .50, .38), (.25, .56, .43), (.29, .61, .47), (.31, .63, .49)], blend=True); return m


def hero_stand_gold():
    """Its gold: two rims, and leaves and scrolls round the side."""
    m = Model("hero_stand_gold"); n = 48
    m.lathe((0, 0, 0), [(1.10, 0), (1.22, 0), (1.25, .035), (1.22, .075), (1.16, .085), (1.14, .11), (1.10, .115)], n, "white", GOLD_L); m.lathe((0, 0, 0), [(1.10, .325), (1.15, .33), (1.17, .355), (1.23, .365), (1.25, .40), (1.22, .435), (1.12, .45), (1.05, .442)], n, "white", GOLD_L)
    k = 9; R = 1.105
    for i in range(k):
        t = 6.2832 * i / k - math.pi / 2
        for a, L, w in ((90, .150, .032), (52, .125, .028), (128, .125, .028), (18, .10, .024), (162, .10, .024)): _petal(m, t, .165, math.radians(a), L, w, GOLD_L)
        for s in (-1, 1):                                                                                                 # an S-shaped scroll on both sides
            P = [Vector((s * (.10 + .27 * u), .218 + .055 * math.sin(u * 6.2832))) for u in (j / 12 for j in range(13))]; Q = [(math.cos(t + p.x / R) * (R + .012), math.sin(t + p.x / R) * (R + .012), p.y) for p in P]
            for p, q in zip(Q, Q[1:]): m.pole(p, q, .011, strip="white", tint=GOLD_L, n=5, caps=False)
            _petal(m, t + s * .16 / R, .262, math.radians(90 - s * 50), .070, .020, GOLD_L); _petal(m, t + s * .28 / R, .172, math.radians(-90 + s * 50), .070, .020, GOLD_L)
    m.baked = True; return m


def big_pot():
    """A big clay pot with white painted flowers, .74 high; its plant is put in by the game."""
    m = Model("big_pot"); C = (.86, .45, .30); m.lathe((0, 0, 0), [(.26, 0), (.30, .03), (.42, .30), (.44, .46), (.40, .58), (.38, .62), (.46, .64), (.47, .71), (.42, .73), (.38, .68), (0, .66)], 20, "plaster", [mul(C, .86), C, C, mul(C, 1.05), C, mul(C, .8), mul(C, 1.08), mul(C, 1.08), mul(C, .8), (.30, .20, .14), (.30, .20, .14)], u_rep=2)
    for i in range(9):
        t = 6.2832 * i / 9
        for j in range(8 if i % 1 == 0 else 0): a = 6.2832 * j / 8; P = lambda d, w: (math.cos(t + (math.cos(a) * d - math.sin(a) * w) / .435) * .452, math.sin(t + (math.cos(a) * d - math.sin(a) * w) / .435) * .452, .40 + math.sin(a) * d + math.cos(a) * w); m.face([P(.02, 0), P(.055, -.016), P(.095, 0), P(.055, .016)], [(0, .5)] * 4, "white", (1, .96, .88))
    return m


def mora():
    """A cane stool."""
    m = Model("mora"); C = (.90, .68, .42)
    for i in range(16):
        t = 6.2832 * i / 16
        for s in (-1, 1): m.pole((math.cos(t) * .30, math.sin(t) * .30, .03), (math.cos(t + s * 1.1) * .30, math.sin(t + s * 1.1) * .30, .45), .013, strip="bamboo", tint=C, n=5, caps=False)
    for z, r in ((.03, .32), (.24, .275), (.45, .32)): m.lathe((0, 0, z), [(r - .02, -.02), (r + .02, -.015), (r + .025, .015), (r - .02, .025)], 18, "bamboo", mul(C, .86), u_rep=3)
    m.lathe((0, 0, .46), [(.32, 0), (.30, .035), (.18, .05), (0, .055)], 18, "thatch", [(.96, .74, .46), (1, .80, .52), (.90, .66, .40)], u_rep=5); return m


# =============================================================================
# The learning world: seven islands in the river, their rims, and what only they have
# =============================================================================
TURF = [(.36, .60, .22), (.50, .74, .28), (.64, .82, .34)]; CLAY = [(.72, .52, .34), (.62, .44, .29), (.80, .60, .40), (.55, .40, .28)]; LANE = (.90, .74, .50)
TOP = 1.1                                                                                                                 # the grass of every island, over the water
RINGS = [(0, TOP), (.34, TOP), (.60, TOP), (.80, TOP - .01), (.92, TOP - .09), (1.0, TOP - .30)]
# Every island: its lobes (x, y, half width, half depth, seed), its lanes, its boulders (x, y, z, r).
ISLES = {
    1: ([(0, 0, 8.6, 6.2, 1)], [[(-.6, -4.6), (-.4, -3.2), (.2, -1.6), (.3, .4)], [(.0, -2.6), (2.0, -3.1), (3.9, -3.7)], [(-.3, -2.4), (-2.4, -2.0), (-4.8, -.9)]], [(-7.9, -2.6, .1, .7), (7.8, 2.0, .1, .8), (-3.6, -5.6, .0, .55)]),
    2: ([(-4.5, .1, 4.5, 5.6, 2), (5.0, .7, 4.1, 4.7, 5)], [[(-5.4, .8), (-4.6, -1.0), (-2.6, -1.7), (-.9, -1.6)], [(-4.4, -1.2), (-3.6, -3.0), (-3.0, -4.8)], [(1.6, -1.2), (3.4, -1.1), (4.8, .4)]], [(1.2, -2.6, .0, .7), (1.7, -3.4, .0, .5), (8.6, -1.6, .0, .8), (-8.7, 1.6, .0, .6)]),
    3: ([(0, 0, 8.3, 6.3, 3)], [[(-.3, -5.4), (.0, -3.9), (.0, -2.4), (.0, -1.0)], [(.0, -2.7), (-2.6, -2.9), (-4.9, -2.0), (-6.0, -.4)], [(.0, -2.7), (2.6, -2.9), (4.9, -2.0), (6.0, -.4)]], [(-7.0, -3.6, .0, .6), (7.3, -3.2, .0, .7)]),
    4: ([(0, 0, 7.6, 5.6, 4)], [[(-.6, -4.8), (-.6, -3.2), (.6, -1.8), (2.3, -.7)], [(-.2, -2.6), (-1.8, -2.0), (-3.0, -.9)]], [(4.3, -3.7, .3, 1.35), (5.8, -2.6, .4, 1.6), (7.0, -1.1, .3, 1.45), (7.6, .9, .3, 1.3), (3.0, -4.7, .1, .95), (6.1, -4.1, .0, 1.0), (7.9, -2.6, .0, .9), (5.0, -5.0, -.1, .7), (6.9, 2.6, .3, 1.1), (-6.4, -2.5, .1, 1.0), (-7.2, -.9, .1, 1.1), (-5.4, -3.8, .0, .75), (-7.4, .9, .1, .8)]),
    5: ([(0, 0, 8.6, 6.3, 6)], [[(-1.0, -5.2), (-1.4, -4.2), (-3.2, -3.6), (-5.6, -2.8)]], [(2.6, -4.6, .5, .9), (3.0, -5.7, .1, .8), (6.4, -4.2, .4, 1.1), (7.4, -2.8, .3, 1.2), (6.8, -5.2, .0, .9), (8.3, -1.2, .1, 1.0), (-7.8, -2.6, .0, .8)]),
    6: ([(0, 0, 9.4, 6.4, 7)], [[(-8.0, .2), (-4.0, .1), (.0, .1), (4.0, .1), (8.0, .2)]], [(-8.8, -2.0, .0, .7), (8.9, -1.7, .0, .8), (4.6, -5.8, .0, .6)]),
    7: ([(0, 0, 8.4, 6.2, 8)], [[(-.2, -5.2), (-.5, -3.6), (-1.5, -1.9), (-2.0, -.4)], [(-.6, -3.3), (1.8, -2.6), (4.2, -1.2)]], [(-7.6, -2.6, .0, .7), (7.8, -1.8, .0, .8), (3.4, -5.6, .0, .5)]),
}


def shore(l, t): s = l[4]; k = 1 + .055 * math.sin(2 * t + s) + .050 * math.sin(3 * t + s * 2.3) + .035 * math.sin(5 * t + s * 1.7) + .018 * math.sin(11 * t + s); return Vector((l[0] + math.cos(t) * l[2] * k, l[1] + math.sin(t) * l[3] * k, 0))


def turf_z(lobes, x, y):
    """How high the grass lies at (x, y)."""
    best = -1.0
    for l in lobes:
        t = math.atan2((y - l[1]) / l[3], (x - l[0]) / l[2]); e = shore(l, t); f = math.hypot(x - l[0], y - l[1]) / max(.01, math.hypot(e.x - l[0], e.y - l[1]))
        for (a, za), (b, zb) in zip(RINGS, RINGS[1:]):
            if a <= f <= b: best = max(best, za + (zb - za) * (f - a) / (b - a))
    return best


def isle(k, low=False):
    """One island: grass that hangs over a cliff of clay blocks, trodden lanes, boulders in the water."""
    m = Model("isle_%d%s" % (k, "_low" * low), low); lobes, lanes, stones = ISLES[k]; rd = random.Random(k * 7)
    for l in lobes:
        n = int((34 if low else 58) * (.72 if len(lobes) > 1 else 1)); c = Vector((l[0], l[1], 0)); lip = [rd.uniform(-.16, .08) for _ in range(n)]
        def P(i, f, z): e = shore(l, 6.2832 * i / n); q = c + (e - c) * f; q.z = z; return q
        rings = [[P(i, f, z + (lip[i] if f == 1.0 else 0)) for i in range(n)] for f, z in RINGS]
        def green(p, f): a = .5 + .5 * math.sin(p.x * .9 + l[4]) * math.sin(p.y * 1.2 + p.x * .35); return mul(mix(mix(TURF[0], TURF[1], a), TURF[2], .55 * (1 - a) * (1 - f)), 1 if f < .95 else .84)
        for a in range(len(rings) - 1):
            for i in range(n):
                j = (i + 1) % n; q = [rings[a][i], rings[a + 1][i], rings[a + 1][j], rings[a][j]]; fs = [RINGS[a][0], RINGS[a + 1][0], RINGS[a + 1][0], RINGS[a][0]]
                q, fs = (q[:3], fs[:3]) if a == 0 else (q, fs); m.face(q, [(p.x / 2.6, .5 + .45 * math.sin(p.y * .9 + p.x * .2)) for p in q], "plaster", [green(p, f) for p, f in zip(q, fs)], True)
        rows = [rings[-1]] + [[P(i, f + rd.uniform(-w, w), z + rd.uniform(-w, w) * 2) for i in range(n)] for f, z, w in ((.965, .56, .010), (.985, .24, .016), (.955, -.02, .012), (.960, -.45, .0))]; walk = 0.0
        for i in range(n):
            j = (i + 1) % n; L = (rows[0][j] - rows[0][i]).length / 1.7
            for a in range(4):
                q = [rows[a][i], rows[a + 1][i], rows[a + 1][j], rows[a][j]]; t = mul(TURF[0], .62) if a == 0 else mul(CLAY[(i // 2 * 3 + a * 2 + rd.randrange(2)) % 4], 1.0 if a < 3 else .72); m.face(q, [(walk, 1 - a / 4), (walk, .75 - a / 4), (walk + L, .75 - a / 4), (walk + L, 1 - a / 4)], "stone", t, a == 0)
            walk += L
    for lane in lanes:
        pts = [Vector(a).lerp(Vector(b), i / 5) for a, b in zip(lane, lane[1:]) for i in range(5)] + [Vector(lane[-1])]
        for _ in range(3): pts = [pts[0]] + [(a + b * 2 + c) / 4 for a, b, c in zip(pts, pts[1:], pts[2:])] + [pts[-1]]
        sides = []
        for i, p in enumerate(pts):
            d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized(); w = .62 * (1 if 0 < i < len(pts) - 1 else .45); s = [p + Vector((-d.y, d.x)) * w * o * (rd.uniform(.86, 1.16) if abs(o) == 1 else 1) for o in (1, .55, -.55, -1)]; sides.append([Vector((q.x, q.y, turf_z(lobes, q.x, q.y) + (.012 if j in (0, 3) else .05))) for j, q in enumerate(s)])
        for a, b in zip(sides, sides[1:]):
            for j in range(3): q = [a[j], a[j + 1], b[j + 1], b[j]]; m.face(q, [(p.x / 2.2, .5 + .4 * math.sin(p.y)) for p in q], "plaster", [mul(LANE, .86) if e in (0, 3) else LANE for e in (j, j + 1, j + 1, j)], True)
    for i, (x, y, z, r) in enumerate(stones): rock(m, x, y, z, r, 40 + k * 20 + i, ((.70, .68, .68) if k in (4, 5) else (.78, .68, .56)), .82)
    return m


def isle_rim(k):
    """Round an island on the water, for foam and golden light. The colour tells the shader where it is:
    R = 0 at the shore .. 1.6 out on the river (stored / 1.6), G = up the glowing wall, B = 1 on that wall."""
    m = Model("isle_rim_%d" % k)
    for l in ISLES[k][0]:
        n = 44; c = Vector((l[0], l[1], 0)); E = [shore(l, 6.2832 * i / n) for i in range(n)]
        N = [(E[(i + 1) % n] - E[i - 1]).cross(Vector((0, 0, 1))).normalized() for i in range(n)]; O = lambda i, w, z: E[i] + N[i] * w + Vector((0, 0, z))
        for i in range(n):
            j = (i + 1) % n
            for a, b in ((-.6, .3), (.3, 1.5), (1.5, 3.2), (3.2, 5.5)): m.face([O(i, a, .03), O(i, b, .03), O(j, b, .03), O(j, a, .03)], [(0, 0)] * 4, "white", [((v + .6) / 6.08, 0, 0) for v in (a, b, b, a)])
            m.face([O(i, .10, -.05), O(j, .10, -.05), O(j, .20, 1.7), O(i, .20, 1.7)], [(0, 0)] * 4, "white", [(0, 0, 1), (0, 0, 1), (0, 1, 1), (0, 1, 1)])
    m.baked = True; return m


for _k in ISLES:
    globals()["isle_%d" % _k] = lambda low=False, k=_k: isle(k, low); globals()["isle_rim_%d" % _k] = lambda k=_k: isle_rim(k); ALL += ["isle_%d" % _k, "isle_rim_%d" % _k]
ALL += ["library", "lighthouse", "tea_mound", "tea_fall", "windmill", "windmill_sails"]


def library(low=False):
    """An open reading house: cream columns with arches, walls of books, a red tiled roof with a book on its gable. 6.4 m wide."""
    from buildings import column, steps
    m = Model("library" + "_low" * low, low); W, D, F, H = 2.7, 1.75, .42, 3.05; C = (.99, .90, .70)
    m.box((0, 0, F / 2), (W * 2 + 1.0, D * 2 + .9, F), "stone", STONE, .04, u_m=1.8, skip="bottom"); m.box((0, 0, F + .02), (W * 2 + .8, D * 2 + .7, .05), "wood", (.86, .62, .40), 0, u_m=2.4); steps(m, 0, -D - .45, 3.4, 2, F)
    m.wall((W, D), (-W, D), F, H, .16, "plaster", C, inside=(.94, .82, .60))
    for s in (-1, 1): a, b = ((-W, D), (-W, .5)) if s < 0 else ((W, .5), (W, D)); m.wall(a, b, F, H, .16, "plaster", C, inside=(.94, .82, .60))
    xs = [-W, -W / 3, W / 3, W]
    for x in xs: column(m, x, -D, F, H, .13, C, GOLD)
    for s in (-1, 1): column(m, s * W, -.35, F, H, .13, C, GOLD)
    for a, b in zip(xs, xs[1:]):                                                                                         # arches between the columns
        w = b - a - .30; o = arch(w / 2 + .15, w, 0, 1.0, 5 if low else 7)
        top = [p for p in o if p[1] > .40 - 1e-6]; out = [(0, .40), (.15, .40)] + top + [(b - a - .15, .40), (b - a, .40), (b - a, 1.05), (0, 1.05)]; out = out if area(out) > 0 else out[::-1]
        m.panel((a, -D - .07, H - 1.05), (1, 0, 0), (0, 0, 1), out, [], "plaster", C); m.panel((b, -D + .07, H - 1.05), (-1, 0, 0), (0, 0, 1), [(b - a - x, z) for x, z in out][::-1], [], "plaster", mul(C, .85)); m.frame((a, -D - .07), (b, -D - .07), [(x, z + H - 1.05) for x, z in top], .09, .05, GOLD)
    for x in (-W * .64, 0, W * .64):                                                                                     # the shelves
        w = 1.56; m.box((x, D - .36, F + 1.15), (w, .40, 2.3), "wood", WOOD_D, 0, along='z')
        for i in range(4): z = F + .14 + .54 * i; m.box((x, D - .52, z + .23), (w - .16, .12, .42), "books", WHITE, 0, u_m=um("books", .42)); m.box((x, D - .58, z), (w, .06, .06), "wood", WOOD)
        for s in (-1, 1): m.box((x + s * w / 2, D - .56, F + 1.15), (.08, .08, 2.34), "wood", WOOD, along='z')
    m.box((0, -.35, F + .62), (1.5, .62, .07), "wood", WOOD, .02); [m.box((x, -.35, F + .30), (.08, .5, .60), "wood", WOOD_D) for x in (-.6, .6)]; [m.box((x, -.35, F + .69 + .05 * (i % 2)), (.34, .26, .07), "white", GAY[c], .01, r) for i, (x, c, r) in enumerate(((-.45, 2, .3), (.05, 4, -.2), (.5, 0, .1)))]
    m.box((0, -.02, H + .07), (W * 2 + .55, D * 2 + .5, .16), "plaster", C, .02); R = (.96, .42, .32); m.push((0, 0, 0), math.pi / 2); m.gable(0, 0, D * 2 + 1.25, W * 2 + 1.3, H + .10, H + 1.95, "tiles", R, .10, ridge=.09); m.pop()
    y = -D - .22; g = [(-W - .15, 0), (W + .15, 0), (0, 1.58)]; m.panel((0, y, H + .15), (1, 0, 0), (0, 0, 1), g, [], "plaster", (.99, .93, .78)); m.panel((0, -y, H + .15), (-1, 0, 0), (0, 0, 1), g, [], "plaster", C)
    for s in (-1, 1): m.box((s * (W + .65) / 2, -D - .66, H + 1.00), (.10, .12, math.hypot(W + .65, 1.85)), "white", (1, .95, .84), 0, along='z', tilt=(0, -s * math.atan2(W + .65, 1.85)))
    m.push((0, y - .03, H + .52))                                                                                        # an open book, no writing
    for s in (-1, 1):
        q = [(0, -.02, 0), (s * .62, -.02, .12), (s * .62, -.02, .62), (0, -.02, .50)]; q = q if s > 0 else q[::-1]; m.face(q, [(0, .5)] * 4, "white", (1, 1, .97)); m.box((s * .33, .02, .27), (.74, .04, .62), "white", (.86, .30, .22), 0, tilt=(0, -s * .19))
        for i in range(3): z = .14 + .12 * i; q = [(s * .10, -.035, z), (s * .52, -.035, z + .08), (s * .52, -.035, z + .12), (s * .10, -.035, z + .04)]; m.face(q if s > 0 else q[::-1], [(0, .5)] * 4, "white", GOLD)
    m.pop(); return m


def lighthouse(low=False):
    """A red and white lighthouse, 8.4 m, with a railed gallery and a lit lantern room; the keeper's white cottage leans on its left."""
    m = Model("lighthouse" + "_low" * low, low); n = 22; W = (1, .98, .93); red = (.90, .22, .18); r = lambda z: 1.30 - .066 * z
    m.lathe((0, 0, 0), [(1.62, 0), (1.58, .30), (1.42, .36)], n, "stone", STONE, u_rep=4)
    for i, (a, b) in enumerate(((.3, 1.75), (1.75, 3.2), (3.2, 4.65), (4.65, 6.0))): m.lathe((0, 0, 0), [(r(a), a), (r(b), b)], n, "plaster", red if i % 2 == 0 else W, u_rep=2); m.lathe((0, 0, b), [(r(b) + .01, -.05), (r(b) + .05, -.03), (r(b) + .05, .03), (r(b) + .01, .05)], n, "white", W) if not low else None
    m.lathe((0, 0, 6.0), [(.90, -.25), (1.32, .0), (1.36, .05), (1.36, .16), (0, .18)], n, "white", [mul(W, .8), W, W, (.62, .60, .60)])
    k = 8 if low else 14
    for i in range(k): t = 6.2832 * i / k; m.pole(P3(t, 1.26, 6.15), P3(t, 1.26, 6.72), .026, strip="white", tint=IRON, n=5)
    for z in (6.45, 6.72): m.lathe((0, 0, z), [(1.24, -.025), (1.29, -.025), (1.29, .025), (1.24, .025)], n, "white", IRON)
    m.lathe((0, 0, 6.15), [(.74, 0), (.74, .22)], 12, "white", red); m.lathe((0, 0, 6.37), [(.64, 0), (.64, .92)], 12, "white", [(1, .90, .48), (1, .97, .72)], blend=True); [m.pole(P3(6.2832 * i / 8, .68, 6.35), P3(6.2832 * i / 8, .68, 7.32), .035, strip="white", tint=red, n=5) for i in range(8)]
    m.lathe((0, 0, 7.28), [(.70, -.02), (.92, 0), (.90, .07), (.55, .46), (.18, .72), (.10, .80), (0, .82)], n, "white", [mul(red, .7), red, red, mix(red, W, .12), red, red]); ball(m, 0, 0, 8.18, .13, GOLD); m.pole((0, 0, 8.2), (0, 0, 8.55), .025, strip="white", tint=GOLD, n=5)
    for x, z in ((0, 2.45), (.42, 3.9), (-.32, 5.25)): R = r(z); y = -math.sqrt(R * R - x * x); m.push((x, y, z), math.asin(x / R)); m.box((0, 0, 0), (.44, .12, .66), "wood", WOOD, .01); m.box((0, -.05, 0), (.32, .05, .54), "white", (1, .86, .48)); m.box((0, -.085, 0), (.04, .02, .54), "wood", WOOD); m.box((0, -.085, 0), (.32, .02, .04), "wood", WOOD); m.pop()
    h = arch(0, .78, .30, 1.35, 5); m.panel((0, -1.36, 0), (1, 0, 0), (0, 0, 1), h if area(h) > 0 else h[::-1], [], "wood", WOOD, 1.5); m.frame((-1, -1.34), (1, -1.34), [(x + 1, z) for x, z in h], .11, .08, W); m.box((0, -1.60, .14), (1.2, .5, .28), "stone", STONE, .03)
    m.push((-3.2, .1, 0), .10); m.box((0, 0, .10), (3.5, 2.7, .20), "stone", STONE, .03, u_m=1.8)                         # the cottage
    A, B, H = 1.55, 1.15, 1.85; door_, win = rect(2.25, .72, .20, 1.30), rect(.85, .72, .82, .72); m.wall((-A, -B), (A, -B), .2, H, .14, "plaster", W, [door_, win], inside=(.9, .8, .6)); m.wall((A, -B), (A, B), .2, H, .14, "plaster", mul(W, .96)); m.wall((A, B), (-A, B), .2, H, .14, "plaster", W); m.wall((-A, B), (-A, -B), .2, H, .14, "plaster", mul(W, .96))
    m.box((2.25 - A, -B + .06, .84), (.72, .05, 1.28), "wood", (.46, .30, .20)); m.box((.85 - A, -B + .06, 1.18), (.72, .05, .72), "white", (1, .86, .48)); [m.box((.85 - A, -B - .02, 1.18), q, "wood", WOOD) for q in ((.05, .06, .72), (.72, .06, .05))]; m.frame((-A, -B), (A, -B), win, .08, .05, WOOD, "wood", True); m.frame((-A, -B), (A, -B), door_, .08, .05, WOOD, "wood")
    for s in (-1, 1): g = [(-B, 0), (B, 0), (0, .98)]; m.panel((s * (A - .02), 0, H), (0, s, 0), (0, 0, 1), g, [], "plaster", mul(W, .96))
    m.gable(0, 0, A * 2 + .6, B * 2 + .7, H - .18, H + 1.05, "tiles", (.92, .34, .26), .08, ridge=.07); m.pop(); return m


def tea_mound(low=False):
    """A natural hill of tea: uneven slopes, hedges that wind across them with two footpaths, and a cliff on the right for the waterfall. 13 m wide, 5.3 m high."""
    m = Model("tea_mound" + "_low" * low, low); O = Vector((-1.5, 1.0, 0)); rd = random.Random(12); A = [(.17, .38, .14), (.30, .60, .20), (.50, .78, .28), (.72, .92, .40)]; TURFS = [(.42, .60, .24), (.56, .72, .32), (.66, .62, .36)]
    def H(x, y):
        t = math.atan2((y - O.y) / 4.7, (x - O.x) / 6.4); r = math.hypot((x - O.x) / 6.4, (y - O.y) / 4.7) / (1 + .07 * math.sin(3 * t + 1) + .05 * math.sin(5 * t + 2)); h = 5.0 * max(0, 1 - r ** 1.9) ** 1.12
        return h + .75 * math.exp(-((x + 5.0) ** 2 + (y + .9) ** 2) / 2.6) - .22 * math.exp(-((x + 2.9 - .25 * y) / .75) ** 2) * min(1, h / 1.5) + .16 * math.sin(x * 1.3 + y) * min(1, h)
    n, k = (26, 14) if low else (44, 24); X = [-8.2 + 13.4 * i / n for i in range(n + 1)]; Y = [-4.2 + 9.8 * (j / k) ** 1.25 for j in range(k + 1)]
    for i in range(n):                                                                                                    # the slope itself
        for j in range(k):
            q = [(X[a], Y[b]) for a, b in ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))]; h = [H(*p) for p in q]
            if max(h) < .03: continue
            m.face([(p[0], p[1], z - .06 * (z < .04)) for p, z in zip(q, h)], [(p[0] / 2.4, .5 + .45 * math.sin(p[1] * .9 + p[0] * .3)) for p in q], "plaster", [mix(TURFS[0], TURFS[1], .5 + .5 * math.sin(p[0] * 1.1 + p[1] * 1.7)) for p in q], True)
    paths = (lambda y: -3.0 + .55 * math.sin(y * 1.1), lambda y: .55 + .5 * math.sin(y * 1.3 + 1)); G_ = lambda x, y: H(x, y) + .13 * x + .22 * math.sin(x * .85 + .6) + .10 * math.sin(x * 2.1)
    level, row = .30, 0
    while level < 5.4:                                                                                                    # the hedges: lines of (nearly) one height
        line = []; x = -8.0; step = .42 if low else .27
        while x < 4.6:
            y = -4.1; hit = None
            while y < 2.2:
                if G_(x, y) >= level and H(x, y) > .16: hit = y; break
                y += .05
            line.append((x, hit) if hit is not None and all(abs(x - p(hit)) > .20 for p in paths) and not (row % 3 == 1 and rd.random() < .05) else None); x += step
        run = []
        for p in line + [None]:
            if p and (not run or abs(p[1] - run[-1][1]) < 1.3): run.append(p); continue
            if len(run) > 2:
                rings = []; bush = rd.uniform(0, 6.28); long = rd.uniform(2.3, 3.1); tall = rd.uniform(.84, 1.14)   # every hedge is a line of round bushes of its own size
                for i, (x, y) in enumerate(run):
                    e = max(.55, min(1, i / 1.2 + .55, (len(run) - 1 - i) / 1.2 + .55)); lump = abs(math.sin(i * math.pi / long + bush)) ** .7; young = .5 + .5 * math.sin(x * 1.9 + y * 2.7 + row)
                    w = (.175 + .075 * lump + rd.uniform(-.02, .03)) * e; h = (.27 + .17 * lump + rd.uniform(-.04, .06)) * e * tall; z = H(x, y); y += rd.uniform(-.045, .045)
                    prof = [(-w * 1.15, -.10, 0), (-w * (1.15 + .12 * lump), h * .50, 1), (-w * .45, h * .96, 3), (w * .5, h * (.98 - .1 * rd.random()), 3), (w * 1.1, h * .55, 1)]
                    rings.append([(Vector((x + rd.uniform(-.03, .03), y + a, max(z, H(x, y + a)) * .5 + z * .5 + b)), c, lump, young) for a, b, c in prof])
                def leaf(p):                                                                                              # young leaves are yellow-green and light, old ones deep; dark between two bushes
                    c = mul(mix(A[p[1]], [(.08, .28, .14), (.14, .42, .18), (.22, .55, .22), (.38, .68, .26)][p[1]], .95 * (1 - p[3])), .68 + .36 * p[2]); return mix(c, (.88, .94, .40), .38 * p[3] * (p[1] == 3))
                for i in range(len(rings) - 1):
                    v = rd.uniform(.90, 1.08)
                    for j in range(4):
                        q = [rings[i][j], rings[i + 1][j], rings[i + 1][j + 1], rings[i][j + 1]]; m.face([p[0] for p in q], [(p[0].x / 1.2, .5 + .45 * math.sin(p[0].z * 4 + p[0].x)) for p in q], "plaster", [mul(leaf(p), v) for p in q], True)
                for ring, flip in ((rings[0], False), (rings[-1], True)): q = [p[0] for p in ring]; m.face(q if flip else q[::-1], [(.1, .5)] * 5, "plaster", A[1])
            run = [p] if p else []
        level += (.45 if low else .35) + .05 * math.sin(row * 2.3) + rd.uniform(-.03, .05); row += 1
    G = (.70, .68, .68)
    for i, (x, y, z, r) in enumerate([(3.3, .8, 2.9, 1.25), (5.5, .8, 2.7, 1.35), (4.4, 1.5, 3.4, 1.35), (2.9, -.5, 1.0, 1.25), (6.1, -.6, .9, 1.4), (4.4, .3, 1.1, 1.5), (4.4, .5, 2.4, 1.3), (6.7, .8, 1.1, 1.2), (2.7, .2, 2.0, 1.0), (6.2, .2, 1.9, 1.0), (2.9, -1.9, .1, .75), (6.2, -2.2, .1, .85), (3.4, -2.8, .0, .5), (5.9, -3.3, .0, .55)]): rock(m, x, y, z, r, 300 + i, G, 1.0)
    return m


def tea_fall():
    """The water over that cliff, its pool and the stream down to the river. R = across, G = way along / 16 m, B = 1 where it falls."""
    m = Model("tea_fall"); W = [(4.4, .9, 3.95, .55, 0), (4.4, -.55, 3.98, .60, 0), (4.4, -1.02, 3.6, .66, 1), (4.42, -1.22, 2.2, .72, 1), (4.45, -1.32, .16, .82, 1), (4.45, -1.75, .10, 1.25, .5), (4.5, -2.6, .08, 1.10, 0), (4.65, -3.6, .07, .72, 0), (4.8, -4.6, .02, .70, .3), (4.95, -5.5, -.22, .74, 1), (5.05, -6.15, -1.06, .95, 1), (5.1, -7.3, -1.07, 1.35, .3)]; s = 0.0; last = None
    for x, y, z, w, b in W:
        s += (Vector((x, y, z)) - last[4]).length if last else 0; now = ([Vector((x + w * (u * 2 - 1), y - .10 * math.sin(u * math.pi) * b, z)) for u in (0, .25, .5, .75, 1)], s / 16, b, w, Vector((x, y, z)))
        if last:
            for i in range(4): m.face([now[0][i], now[0][i + 1], last[0][i + 1], last[0][i]], [(0, 0)] * 4, "white", [(i / 4, now[1], now[2]), ((i + 1) / 4, now[1], now[2]), ((i + 1) / 4, last[1], last[2]), (i / 4, last[1], last[2])], True)
        last = now
    m.baked = True; return m


def windmill(low=False):
    """A cream mill with a red cap, 6 m; its sails turn in front of (0, -1.55, 4.75)."""
    m = Model("windmill" + "_low" * low, low); C = (.98, .90, .74); m.lathe((0, 0, 0), [(1.78, 0), (1.74, .35)], 20, "stone", STONE, u_rep=4); r = lambda z: 1.64 - .125 * z
    for i in range(4): a, b = .35 + 1.0 * i, 1.35 + 1.0 * i; m.lathe((0, 0, 0), [(r(a), a), (r(b), b)], 20, "plaster", [mul(C, .94 + .02 * i), mul(C, .96 + .02 * i)], u_rep=2)
    m.lathe((0, 0, 4.35), [(1.10, -.04), (1.30, .0), (1.30, .12), (1.12, .16)], 20, "wood", WOOD, u_rep=3); m.lathe((0, 0, 4.5), [(1.24, 0), (1.16, .45), (.86, .95), (.42, 1.30), (0, 1.42)], 20, "tiles", [(.86, .30, .24), (.90, .34, .26), (.94, .38, .28), (.94, .38, .28)], u_rep=3, ribs=.10); m.lathe((0, 0, 5.9), [(.09, 0), (.09, .14), (.14, .20), (0, .34)], 8, "white", GOLD)
    h = arch(0, .86, .35, 1.75, 5); m.panel((0, -1.70, 0), (1, 0, 0), (0, 0, 1), h if area(h) > 0 else h[::-1], [], "wood", WOOD, 1.5, grad=None); m.frame((-1, -1.68), (1, -1.68), [(x + 1, z) for x, z in h], .13, .10, (.99, .95, .84)); m.box((0, -1.95, .16), (1.3, .5, .32), "stone", STONE, .03)
    for x, z in ((-.62, 2.55), (.62, 2.55), (0, 3.45)): y = -math.sqrt(max(.1, r(z) ** 2 - x * x)); m.push((x, y, z), math.asin(x / r(z)) if x else 0); m.box((0, 0, 0), (.44, .10, .56), "wood", WOOD, .01); m.box((0, -.05, 0), (.32, .04, .44), "white", (.99, .84, .46)); m.box((0, -.08, 0), (.04, .03, .46), "wood", WOOD); m.box((0, -.08, 0), (.34, .03, .04), "wood", WOOD); m.pop()
    m.pole((0, -.8, 4.75), (0, -1.60, 4.75), .13, strip="wood", tint=WOOD_D, n=8); return m


def windmill_sails():
    """Four sails of lattice and cloth, 3 m each, middle at 0, facing -y."""
    m = Model("windmill_sails"); red = (.88, .30, .22); m.pole((0, .10, 0), (0, -.18, 0), .24, .18, strip="wood", tint=red, n=10)
    for i in range(4):
        m.push((0, 0, 0), 0, 1, 0, 6.2832 * i / 4 + .5); m.pole((0, 0, .1), (0, 0, 3.05), .065, .045, strip="wood", tint=WOOD, n=6)
        for x in (.10, .84): m.box((x, -.03, 1.85), (.07, .06, 2.40), "wood", red, 0, along='z')
        for z in (.68, 3.02): m.box((.47, -.03, z), (.80, .06, .07), "wood", red)
        for j in range(4): m.box((.47, -.02, 1.15 + .47 * j), (.74, .045, .045), "wood", red)
        q = [(.10, -.01, .70), (.84, -.01, .70), (.84, -.01, 3.0), (.10, -.01, 3.0)]; uv = [(0, .1), (.3, .1), (.3, .9), (0, .9)]; m.face(q, uv, "plaster", (1, .95, .82)); m.face([(x, .012, z) for x, y, z in q][::-1], uv[::-1], "plaster", (.88, .80, .68)); m.pop()
    return m
