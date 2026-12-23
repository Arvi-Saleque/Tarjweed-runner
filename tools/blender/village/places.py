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
