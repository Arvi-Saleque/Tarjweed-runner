"""Things of the learning games' places, in the village's look (see kit.py): the old brick ruin of
the treasure garden, its wooden path, lanterns and digging places."""
import math, os, random
from kit import *
from props import bam, tie, rock, BU
from buildings import lamp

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
