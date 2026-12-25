"""The garage of the village (P3 scene 11), seen from inside: an open wooden shed with tools for the car and the bike,
a landing stage for the boat, a little tin hangar for the plane, and the round turning floor. Floor at 0, the
village lies to +y, the eye is at -y (as for the veranda in places.py)."""
import math, random
from kit import *
from props import bam, tie, BU
from places import TEAK, TEAK_D, TEAK_L, GOLD_L, carved

ALL = ["garage_shed", "garage_stand", "garage_dock", "garage_hangar"]
STEEL = (.78, .81, .86); IRON = (.30, .32, .36); RED_ = (.82, .20, .17); SLAB = (.86, .82, .75)


def planks(m, x0, x1, y0, y1, w=.34, tint=TEAK_L, seed=3, z=0.0):
    rd = random.Random(seed); n = int(round((y1 - y0) / w)); w = (y1 - y0) / n
    for i in range(n):
        y = y0 + w * (i + .5); cuts = [x0] + sorted(rd.uniform(x0 + 1.2, x1 - 1.0) for _ in range(1 if x1 - x0 < 5 else 2)) + [x1]
        for a, b in zip(cuts, cuts[1:]): m.box(((a + b) / 2, y, z - .03), (b - a - .012, w - .012, .06), "wood", mul(tint, rd.uniform(.80, 1.02)), 0, u_m=2.2, skip="bottom")


def boards(m, a, b, z0, z1, w=.36, tint=TEAK_L, seed=5):
    """A wall of upright boards from a to b (x, y); it looks to the right of a -> b turned by 90 degrees."""
    rd = random.Random(seed); A, B = Vector((*a, 0)), Vector((*b, 0)); L = (B - A).length; d = (B - A) / L; ang = math.atan2(d.y, d.x); n = int(round(L / w)); w = L / n
    for i in range(n): c = A + d * w * (i + .5); m.box((c.x, c.y, (z0 + z1) / 2), (w - .014, .07, z1 - z0), "wood", mul(tint, rd.uniform(.74, .98)), 0, rot=ang, u_m=2.4, along='z')


def beam(m, a, b, s=.20, tint=TEAK):
    a, b = Vector(a), Vector(b); d = b - a; L = d.length; c = (a + b) / 2; m.push(tuple(c), math.atan2(d.y, d.x), 1, 0, -math.asin(d.z / L)); m.box((0, 0, 0), (L, s, s), "wood", tint, .012, u_m=2.4, along='x'); m.pop()


def spanner(m, x, y, z, h):
    m.box((x, y, z), (.055, .022, h), "white", STEEL, .006); m.lathe((x, y + .012, z), [(0, 0)], 6) if False else None
    for s in (-1, 1): m.push((x, y, z + s * h * .5), 0, 1, math.pi / 2); m.lathe((0, 0, -.013), [(0, 0), (.062, 0), (.062, .026), (0, .026)], 10, "white", STEEL); m.pop(); m.box((x, y - .014, z + s * (h * .5 + .035)), (.040, .012, .060), "white", IRON)


def hammer(m, x, y, z): m.box((x, y, z), (.05, .035, .44), "wood", (.90, .62, .34), .008, along='z'); m.box((x, y, z + .24), (.26, .075, .10), "white", (.98, .66, .16), .015); m.box((x - .12, y, z + .24), (.05, .085, .11), "white", IRON, .01)


def driver(m, x, y, z, c): m.pole((x, y, z), (x, y, z - .22), .012, strip="white", tint=STEEL, n=6); m.lathe((x, y, z), [(.020, 0), (.032, .03), (.028, .10), (.034, .15), (0, .17)], 8, "white", c)


def basket(m, x, y, r=.34, h=.62):
    m.lathe((x, y, 0), [(r * .80, 0), (r * .98, h * .25), (r * 1.05, h * .60), (r * .92, h), (r * .86, h), (r * .70, h * .55), (0, h * .50)], 16, "thatch", [(.92, .72, .44), (.98, .80, .50), (.94, .74, .46), (.80, .58, .32), (.62, .44, .25), (.4, .27, .16), (.4, .27, .16)], u_rep=3)
    for k in (.25, .60, 1.0): m.lathe((x, y, h * k - .02), [(r * (1.0 if k < .5 else 1.07 if k < .9 else .94) + .01, 0), (r * (1.0 if k < .5 else 1.07 if k < .9 else .94) + .02, .02), (r * (1.0 if k < .5 else 1.07 if k < .9 else .94) + .005, .045)], 16, "thatch", (.80, .56, .30), u_rep=4)


def garage_shed():
    m = Model("garage_shed"); X0, X1, Y0, Y1, H = -4.85, 8.6, -7.4, 2.75, 3.72; rd = random.Random(11)
    # A floor of smooth pale slabs.
    ny, nx = 7, 8
    for j in range(ny):
        for i in range(nx): dx, dy = (X1 - X0 + .6) / nx, (Y1 - Y0 + .1) / ny; m.box((X0 - .1 + dx * (i + .5), Y0 + dy * (j + .5), -.05), (dx - .02, dy - .02, .10), "plaster", mul(SLAB, rd.uniform(.94, 1.05)), .008, u_m=3.4, skip="bottom")
    m.box(((X0 + X1) / 2, Y1 + .12, -.18), (X1 - X0 + .6, .22, .34), "stone", mul(SLAB, .84), .02, u_m=2.4)
    # Walls: on the left, and a piece at the back that carries the tools.
    XB = -2.15; boards(m, (X0, Y0), (X0, Y1), 0, H + 1.7, .40, TEAK, 5); boards(m, (X0, Y1), (XB, Y1), 0, H + .25, .34, TEAK, 9)
    for z in (.10, 1.18, H - .14): m.box(((X0 + XB) / 2, Y1 - .06, z), (XB - X0, .07, .14), "wood", TEAK_D, 0, u_m=2.4)
    # The board with the tools.
    y = Y1 - .10; m.box((-3.55, y, 2.42), (2.10, .05, 1.02), "wood", (.86, .62, .42), .01, u_m=2.0, along='x'); [m.box((-3.55, y - .01, z), (2.18, .08, .06), "wood", TEAK_D, .006) for z in (1.90, 2.94)]; [m.box((x, y - .01, 2.42), (.06, .08, 1.02), "wood", TEAK_D, .006, along='z') for x in (-4.62, -2.48)]
    y -= .07; hammer(m, -4.32, y, 2.40)
    for i, h in enumerate((.62, .54, .46, .38)): spanner(m, -3.98 + .19 * i, y, 2.48 + .02 * i, h)
    for i, c in enumerate((RED_, (.98, .72, .18), (.16, .48, .74), RED_)): driver(m, -3.16 + .13 * i, y, 2.46, c)
    m.push((-2.62, y, 2.34), 0, 1, math.pi / 2); [m.lathe((0, 0, -.02 + .012 * k), [(.17 - .012 * k, 0), (.20 - .012 * k, .018), (.17 - .012 * k, .036)], 14, "thatch", (.90, .70, .42), u_rep=5) for k in range(3)]; m.pop()
    # A bench along the wall: toolbox, paint pots, a vice, a lantern.
    m.box((-3.55, Y1 - .52, 1.04), (2.62, .86, .10), "wood", TEAK_L, .015, u_m=2.2); m.box((-3.55, Y1 - .50, .46), (2.50, .74, .06), "wood", TEAK, .01, u_m=2.2)
    for x in (-4.74, -2.36): [m.box((x, yy, .50), (.12, .12, 1.0), "wood", TEAK_D, .01, along='z') for yy in (Y1 - .86, Y1 - .18)]
    c = (-4.12, Y1 - .62, 1.09); m.box((c[0], c[1], c[2] + .13), (.62, .34, .26), "white", RED_, .025); m.box((c[0], c[1], c[2] + .285), (.64, .36, .06), "white", mul(RED_, 1.15), .02); m.box((c[0], c[1] - .18, c[2] + .20), (.12, .02, .07), "white", STEEL, .006); m.pole((c[0] - .16, c[1], c[2] + .32), (c[0] - .16, c[1], c[2] + .41), .015, strip="white", tint=IRON, n=6); m.pole((c[0] + .16, c[1], c[2] + .32), (c[0] + .16, c[1], c[2] + .41), .015, strip="white", tint=IRON, n=6); m.pole((c[0] - .18, c[1], c[2] + .41), (c[0] + .18, c[1], c[2] + .41), .022, strip="white", tint=IRON, n=7)
    for x, t, s in ((-3.40, (.18, .52, .80), 1), (-3.10, (.98, .72, .18), .86), (-2.84, (.25, .64, .38), .74)): m.lathe((x, Y1 - .55, 1.09), [(.125 * s, 0), (.125 * s, .24 * s), (.135 * s, .245 * s), (.135 * s, .27 * s), (.115 * s, .27 * s), (.110 * s, .235 * s), (0, .235 * s)], 14, "white", [STEEL, STEEL, STEEL, STEEL, t, t, t]); m.lathe((x, Y1 - .55, 1.09 + .05 * s), [(.128 * s, 0), (.128 * s, .12 * s)], 14, "white", t)
    for x, sx, t in ((-4.30, .62, (.80, .58, .36)), (-3.56, .56, (.70, .48, .30)), (-2.86, .52, (.84, .64, .40))): m.box((x, Y1 - .50, .68), (sx, .54, .38), "wood", t, .02, u_m=1.6); m.box((x, Y1 - .78, .68), (sx * .9, .03, .06), "wood", mul(t, .7), .005)
    # On the left wall: a shelf with jars, tyres leaning, a hanging bicycle wheel; baskets on the floor.
    x = X0 + .10; m.box((x + .20, .2, 2.10), (.40, 2.6, .07), "wood", TEAK_L, .01, u_m=2.2); [m.box((x + .12, yy, 1.94), (.22, .07, .26), "wood", TEAK_D, .008) for yy in (-.8, 1.2)]
    for yy, r, h, t in ((-.75, .15, .34, (.76, .42, .28)), (-.30, .12, .26, (.88, .56, .34)), (.12, .14, .22, (.26, .56, .48)), (1.0, .15, .30, (.80, .46, .30))): m.lathe((x + .22, yy, 2.135), [(r * .7, 0), (r, h * .35), (r * .92, h * .7), (r * .55, h * .86), (r * .66, h), (0, h * .96)], 12, "plaster", [mul(t, .9), t, t, mul(t, .8), mul(t, 1.1), (.3, .2, .15)])
    def tyre(c, tilt, R=.42, w=.15):
        m.push(c, 0, 1, 0, tilt); m.lathe((0, 0, -w / 2), [(R * .60, 0), (R * .92, .01), (R, w * .28), (R, w * .72), (R * .92, w - .01), (R * .60, w), (R * .56, w * .5), (R * .60, 0)], 20, "white", (.20, .20, .22)); m.pop()
    tyre((X0 + .34, -.55, .42), math.pi / 2 - .20); tyre((X0 + .56, -.40, .42), math.pi / 2 - .26); [tyre((X0 + .62, 1.10, .09 + .16 * k), .02 * (k % 2), .40) for k in range(3)]
    basket(m, -2.62, 1.36, .30, .54); basket(m, X0 + .62, -1.75, .36, .66)
    # Posts, beams, braces: the frame that is open to the village.
    for x in (XB, 5.7): m.box((x, Y1 - .02, H / 2), (.26, .26, H), "wood", TEAK, .025, along='z', u_m=2.4); m.box((x, Y1 - .02, .16), (.36, .36, .32), "stone", SLAB, .03)
    m.box((X0 + .02, -3.2, (H + 1.4) / 2), (.24, .24, H + 1.4), "wood", TEAK, .02, along='z', u_m=2.4)
    beam(m, (X0 - .2, Y1 - .02, H + .13), (X1, Y1 - .02, H + .13), .28); beam(m, (X0 - .2, Y1 - .05, H - .10), (X1, Y1 - .05, H - .10), .10, TEAK_D)
    for x, s in ((XB, 1), (5.7, -1), (5.7, 1)): beam(m, (x + s * .08, Y1 - .02, H - .98), (x + s * .98, Y1 - .02, H - .02), .16)
    # The roof from below: boards on rafters that rise towards the eye, two cross beams with king posts.
    up = lambda y: H + .30 + (Y1 + .5 - y) * .40
    m.slope((X1, Y1 + .62, H + .20), (X0 - .3, Y1 + .62, H + .20), (X0 - .3, Y0, up(Y0)), (X1, Y0, up(Y0)), "wood", TEAK, .06, u_m=2.4, under=mul(TEAK, .92))
    for i in range(10): u = X0 + 1.42 * i; beam(m, (u, Y1 + .55, H + .10), (u, Y0, up(Y0) - .10), .13, TEAK_D)
    for i in range(4): yy = Y1 - 1.35 - 1.7 * i; beam(m, (X0 - .1, yy, up(yy) - .02), (X1, yy, up(yy) - .02), .11, mul(TEAK, .86))
    beam(m, (X0, .55, H + .22), (X1, .55, H + .22), .22)
    for x in (-2.15, 1.2, 4.6): beam(m, (x, .55, H + .30), (x, .55, up(.55)), .15); [beam(m, (x + s * .75, .55, H + .32), (x + s * .04, .55, up(.55) - .16), .10, TEAK_D) for s in (-1, 1)]
    # A green lamp on its cord (its glow is put in by the game) and a string of flags.
    lx, ly = -2.35, .45; m.pole((lx, ly, H + .12), (lx, ly, 3.24), .014, strip="white", tint=IRON, n=5); m.lathe((lx, ly, 2.92), [(.40, 0), (.41, .025), (.30, .12), (.15, .20), (.07, .24), (.07, .33), (0, .34)], 20, "white", [(.10, .36, .24), (.12, .44, .30), (.12, .44, .30), (.12, .44, .30), IRON, IRON, IRON]); m.lathe((lx, ly, 2.93), [(.39, 0), (.28, .10), (.10, .17), (0, .17)], 20, "white", (1, .96, .82)) 
    A, B = Vector((X0 + .15, Y1 - .30, 3.56)), Vector((XB, Y1 - .20, 3.40)); C = Vector((2.4, Y1 - .20, 3.60)); cols = (RED_, (.98, .74, .20), (.20, .58, .36), (.16, .48, .76))
    for P, Q, n, sag in ((A, B, 8, .16), (B, C, 11, .20)):
        pt = lambda t: P.lerp(Q, t) - Vector((0, 0, sag * 4 * t * (1 - t)))
        for i in range(n):
            p, q = pt(i / n), pt((i + 1) / n); m.pole(p, q, .008, strip="white", tint=(.95, .90, .78), n=4, caps=False); c = (p + q) / 2; w = (q - p) * .36; t = [c - w, c + w, c - Vector((0, 0, .27))]; m.face(t[::-1], [(0, .5)] * 3, "white", cols[i % 4]); m.face([v + Vector((0, .004, 0)) for v in t], [(0, .5)] * 3, "white", mul(cols[i % 4], .8))
    return m


def garage_stand():
    """The round floor the ride stands on: planks, a dark side, two golden hoops with studs. Radius 1.5, .24 high."""
    m = Model("garage_stand"); R = 1.5; n = 48; m.lathe((0, 0, 0), [(R - .02, 0), (R - .02, .20)], n, "wood", TEAK_D, u_rep=6); m.lathe((0, 0, 0), [(R, 0), (R + .035, .012), (R + .035, .045), (R - .01, .055)], n, "white", GOLD_L); m.lathe((0, 0, 0), [(R - .01, .175), (R + .035, .185), (R + .04, .225), (R, .245), (R - .07, .246)], n, "white", GOLD_L)
    k = 11
    for i in range(k):                                                                                                    # the planks on top, each cut to the circle
        a, b = -R + .07 + (2 * R - .14) * i / k, -R + .07 + (2 * R - .14) * (i + 1) / k; g = .006; r = R - .07; f = lambda y: math.sqrt(max(0, r * r - y * y)); ys = [a + g + (b - a - 2 * g) * j / 4 for j in range(5)]; loop = [(f(y), y, .243) for y in ys] + [(-f(y), y, .243) for y in ys[::-1]]
        m.face(loop, [(x / 2.2 + i * .37, (y - a) / (b - a)) for x, y, z in loop], "wood", mul((.86, .56, .35), .86 + .07 * (i % 3)))
    m.face([(math.cos(6.2832 * i / 32) * (R - .07), math.sin(6.2832 * i / 32) * (R - .07), .236) for i in range(32)], [(0, .5)] * 32, "white", (.24, .14, .09))
    for i in range(14): t = 6.2832 * (i + .5) / 14; m.push((math.cos(t) * (R - .015), math.sin(t) * (R - .015), .115), t + math.pi / 2, 1, math.pi / 2); m.lathe((0, 0, 0), [(.040, 0), (.034, .022), (0, .032)], 10, "white", GOLD_L); m.pop()
    return m


def garage_dock():
    """A landing stage of bamboo and planks on the left, where the child stands beside the boat."""
    m = Model("garage_dock"); X0, X1, Y0, Y1 = -6.4, -2.15, -6.5, .55; planks(m, X0, X1, Y0, Y1, .32, TEAK_L, 7, .0); planks(m, X1, 9.0, Y0, -2.55, .32, TEAK_L, 17, .0)
    m.box(((X0 + X1) / 2, Y1 + .04, -.16), (X1 - X0 + .1, .10, .26), "wood", TEAK_D, .01, u_m=2.4); m.box((X1 + .04, (Y1 - 2.55) / 2, -.16), (.10, Y1 + 2.55, .26), "wood", TEAK_D, .01, u_m=2.4); m.box(((X1 + 9.0) / 2, -2.50, -.16), (9.0 - X1, .10, .26), "wood", TEAK_D, .01, u_m=2.4)
    for x, y, h in ((X1 - .04, Y1 - .06, .86), (-4.3, Y1 - .06, .86), (X0 + .2, Y1 - .06, .86), (X1 - .04, -2.42, .60), (1.4, -2.62, .30), (4.6, -2.62, .30)): bam(m, (x, y, -1.4), (x, y, h), .085, n=9); [tie(m, (x, y, z)) if False else None for z in (.1,)]; m.lathe((x, y, h - .02), [(.10, 0), (.10, .05), (0, .07)], 9, "white", (.95, .74, .30))
    for a, b in (((X1 - .04, Y1 - .06, .72), (-4.3, Y1 - .06, .72)), ((-4.3, Y1 - .06, .72), (X0 + .2, Y1 - .06, .72))):          # a rope between the posts
        P, Q = Vector(a), Vector(b); pt = lambda t: P.lerp(Q, t) - Vector((0, 0, .22 * 4 * t * (1 - t)))
        for i in range(8): m.pole(pt(i / 8), pt((i + 1) / 8), .022, strip="thatch", tint=(.92, .76, .50), n=6, caps=False)
    # Two spare paddles against a rack, a coil of rope, a basket, a fish trap's round, a lantern post.
    for k, t in enumerate(((.86, .24, .20), (.18, .50, .76))): x = X0 + 1.02 + .34 * k; y = .32; m.pole((x, y, .04), (x + .05, y + .14, 1.66), .026, strip="wood", tint=(.92, .68, .42), n=7); m.box((x - .006, y - .02, .36), (.20, .035, .62), "white", t, .015, tilt=(-.085, .03)); m.box((x + .052, y + .145, 1.68), (.17, .05, .05), "wood", TEAK, .01)
    beam(m, (X0 + .72, .48, 1.22), (X0 + 1.86, .48, 1.22), .07, TEAK_D); [bam(m, (X0 + .74 + 1.1 * k, .50, 0), (X0 + .74 + 1.1 * k, .50, 1.36), .045, n=7) for k in (0, 1)]
    for i in range(4): m.lathe((-2.72, -.72, .015 + .05 * i), [(.20 - .012 * i, 0), (.245 - .012 * i, .025), (.20 - .012 * i, .05)], 16, "thatch", (.90, .74, .48), u_rep=6)
    basket(m, -5.05, -.30, .32, .52); lx, ly = -4.86, .34; bam(m, (lx, ly, 0), (lx, ly, 2.5), .06, n=8); beam(m, (lx, ly, 2.38), (lx + .62, ly, 2.46), .06, TEAK); m.pole((lx + .56, ly, 2.44), (lx + .56, ly, 2.30), .008, strip="white", tint=IRON, n=4); m.lathe((lx + .56, ly, 1.92), [(.10, 0), (.13, .03), (.10, .06)], 10, "white", RED_); m.lathe((lx + .56, ly, 1.98), [(.085, 0), (.12, .10), (.085, .20)], 10, "white", (1, .93, .66)); m.lathe((lx + .56, ly, 2.18), [(.13, 0), (.09, .06), (.03, .11), (0, .12)], 10, "white", RED_)
    return m


def garage_hangar():
    """Before the plane's shed: a paved apron, half a round tin roof on the left, barrels, flags, a wind sock."""
    m = Model("garage_hangar"); X0, Y0, Y1 = -5.2, -7.4, 2.6; rd = random.Random(4)
    for j in range(7):
        for i in range(8): dx, dy = 14.6 / 8, (Y1 - Y0) / 7; m.box((X0 - .4 + dx * (i + .5), Y0 + dy * (j + .5), -.05), (dx - .02, dy - .02, .10), "plaster", mul(SLAB, rd.uniform(.94, 1.05)), .008, u_m=3.4, skip="bottom")
    for i in range(6): m.box((-2.6 + 1.9 * i, 1.95, .004), (1.0, .16, .012), "white", (1, .96, .84))
    # The round roof: ribs of steel, corrugated tin, seen from inside.
    cx, R, rows = -1.55, 5.0, 14; P = lambda t, y, r=R: (cx - r * math.cos(t), y, r * math.sin(t) * .86); T0, T1 = .02, 1.72
    for k in range(rows):
        t0, t1 = T0 + (T1 - T0) * k / rows, T0 + (T1 - T0) * (k + 1) / rows; q = [P(t0, 1.7), P(t0, Y0), P(t1, Y0), P(t1, 1.7)]; uv = [(0, k * .5), (3.4, k * .5), (3.4, k * .5 + .5), (0, k * .5 + .5)]; c = (.72, .84, .92) if k % 2 else (.80, .90, .96); m.face(q, uv, "tin", c, True); m.face([P(t, y, R + .05) for t, y in ((t0, 1.7), (t1, 1.7), (t1, Y0), (t0, Y0))], uv, "tin", (.50, .70, .82), True)
    for y in (1.64, -1.1, -3.9):
        for k in range(rows): t0, t1 = T0 + (T1 - T0) * k / rows, T0 + (T1 - T0) * (k + 1) / rows; beam(m, P(t0, y, R - .10), P(t1, y, R - .10), .15 if y > 0 else .11, (.90, .30, .24) if y > 0 else (.62, .68, .74))
    for t in (.45, .95, 1.42): beam(m, P(t, 1.6, R - .17), P(t, Y0, R - .17), .08, (.62, .68, .74))
    # Along the wall: a cupboard, drums, a ladder, a propeller on the wall, tyres.
    m.box((-5.55, .95, .62), (.80, .90, 1.24), "wood", TEAK, .02, along='z'); [m.box((-5.13, .95 + s * .215, .62), (.03, .40, 1.06), "wood", TEAK_L, .01, along='z') for s in (-1, 1)]; [m.box((-5.10, .95 + s * .05, .66), (.03, .03, .12), "white", GOLD_L, .004) for s in (-1, 1)]
    m.box((-5.50, .95, 1.40), (.50, .36, .28), "white", RED_, .025); m.pole((-5.62, .95, 1.60), (-5.38, .95, 1.60), .02, strip="white", tint=IRON, n=6)
    for x, y, t in ((-4.62, 1.35, (.18, .50, .76)), (-4.05, 1.42, (.95, .72, .20)), (-4.40, .78, (.84, .26, .20))): m.lathe((x, y, 0), [(.27, 0), (.285, .02), (.27, .04), (.27, .27), (.29, .29), (.27, .31), (.27, .53), (.29, .55), (.27, .57), (.27, .78), (.285, .80), (.25, .80), (.24, .77), (0, .77)], 18, "white", [t] * 10 + [mul(t, 1.15), mul(t, .8), mul(t, .9), mul(t, .9)])
    for s in (-1, 1): m.pole((-3.42 + s * .19, 1.30, 0), (-3.42 + s * .15, 1.48, 2.1), .030, strip="wood", tint=(.92, .68, .42), n=6)
    for i in range(6): z = .28 + .31 * i; w = .18 - .02 * z / 2.1; m.pole((-3.42 - w, 1.30 + .086 * z, z), (-3.42 + w, 1.30 + .086 * z, z), .020, strip="wood", tint=(.88, .62, .36), n=5)
    # The wind sock and a flag on its pole at the edge of the grass.
    x, y = -2.55, 2.35; m.pole((x, y, 0), (x, y, 3.3), .040, strip="white", tint=(.96, .96, .96), n=8); m.lathe((x, y, 3.28), [(.05, 0), (.07, .05), (0, .12)], 8, "white", GOLD_L); prev = None
    for i in range(6): r = .20 - .020 * i; c = Vector((x + .14 + .24 * i, y, 3.06 - .012 * i * i)); ring = [c + Vector((0, math.cos(a) * r, math.sin(a) * r)) for a in (6.2832 * j / 10 for j in range(10))]; prev and [(m.face([prev[j], prev[(j + 1) % 10], ring[(j + 1) % 10], ring[j]], [(0, .5)] * 4, "white", (.95, .42, .16) if i % 2 else (1, .97, .92), True), m.face([prev[j], ring[j], ring[(j + 1) % 10], prev[(j + 1) % 10]], [(0, .5)] * 4, "white", (.80, .36, .16) if i % 2 else (.88, .85, .80), True)) for j in range(10)]; prev = ring
    m.pole((x, y, 3.24), (x + .14, y, 3.24), .010, strip="white", tint=IRON, n=4); m.pole((x, y, 2.88), (x + .14, y, 2.88), .010, strip="white", tint=IRON, n=4)
    basket(m, -3.98, .62, .28, .46); return m
