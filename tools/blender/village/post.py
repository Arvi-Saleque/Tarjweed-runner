"""The village post and the railway of three ways (level 1.13): the red letter box, the wooden stamps, envelopes, the
postman's bag, the rack of pigeonholes, a rolled letter; the line that parts into three, its movable tongues and a bridge."""
import math
from kit import *
from stage1 import ring, shell, lid, RIM, RIM_D, FACE

ALL = ["post_box", "post_stamp", "envelope", "envelope_flap", "letter_roll", "post_bag", "post_rack", "rail_main", "rail_way_a", "rail_way_b", "rail_way_c", "rail_tongue_a", "rail_tongue_b", "rail_tongue_c", "rail_bridge"]
POST, POST_D, IRON = (.90, .16, .13), (.66, .09, .08), (.16, .17, .20)
PAPER, SEAM = (.99, .95, .84), (.86, .77, .58)
# The railway: the same numbers stand in scripts/learning/activities/rail_ways.gd
FROM, LONG, TO, SPLIT = -5.5, 10.0, {"a": -5.2, "b": 0.0, "c": 5.2}, -1.3


def post_box():
    """The round red letter box, 1.66 m, its slot high; the letter's frame goes on its belly (middle at z .82)."""
    m = Model("post_box"); m.lathe((0, 0, 0), [(.43, 0), (.45, .03), (.45, .15), (.41, .18)], 28, "white", IRON)
    m.lathe((0, 0, 0), [(.39, .18), (.39, 1.32)], 28, "white", [POST, POST]); m.lathe((0, 0, 0), [(.39, 1.31), (.47, 1.34), (.48, 1.40), (.44, 1.44), (.38, 1.52), (.24, 1.60), (.08, 1.64), (0, 1.645)], 28, "white", [POST_D, POST, POST, POST, POST, POST, POST, POST])
    [m.lathe((0, 0, z), [(.392, 0), (.408, .012), (.408, .034), (.392, .046)], 28, "white", RIM) for z in (.21, 1.25)]
    m.box((0, -.385, 1.13), (.50, .06, .13), "white", POST_D, .02); m.box((0, -.412, 1.13), (.42, .02, .055), "white", (.06, .05, .05)); m.box((0, -.415, 1.185), (.50, .09, .022), "white", POST, .008)
    m.lathe((0, 0, 1.64), [(0, 0), (.05, .01), (.06, .05), (.035, .09), (0, .10)], 12, "white", RIM); return m


def post_stamp():
    """A big wooden hand stamp, 1.05 m: a turned handle on a block; the letter's frame goes on the block's front (z .36)."""
    m = Model("post_stamp"); W = (.80, .52, .30); D = mul(W, .72)
    m.box((0, 0, .035), (.86, .46, .07), "white", (.30, .10, .10), .01); m.box((0, 0, .36), (.92, .52, .58), "wood", W, .05, u_m=1.4); m.box((0, 0, .675), (.74, .40, .06), "wood", D, .02, u_m=1.4)
    m.lathe((0, 0, .70), [(.10, 0), (.075, .05), (.065, .12), (.09, .20), (.15, .28), (.175, .36), (.155, .43), (.09, .475), (0, .49)], 18, "wood", [D, W, W, W, mul(W, 1.1), mul(W, 1.12), mul(W, 1.12), mul(W, 1.1), W]); m.lathe((0, 0, .70), [(.102, 0), (.112, .012), (.112, .03), (.09, .04)], 18, "white", RIM); return m


def envelope():
    """An envelope lying on its face, 1.2 x .8 m, the mouth to the back (y .4); two folds show."""
    m = Model("envelope"); W, H, z = .6, .4, .022; m.box((0, 0, .010), (W * 2, H * 2, .020), "white", PAPER, .006)
    for a, b, c in (((-W, -H), (0, .02), (-W, H)), ((W, H), (0, .02), (W, -H))): m.face([(*a, z), (*b, z + .010), (*c, z)], [(.2, .2), (.8, .2), (.5, .8)], "white", mul(PAPER, .955))
    m.face([(-W, -H, z + .003), (W, -H, z + .003), (0, .10, z + .016)], [(.2, .2), (.8, .2), (.5, .8)], "white", mul(PAPER, .985))
    for s in (-1, 1): m.pole((s * (W - .01), -H + .005, z + .004), (0, .10, z + .018), .005, strip="white", tint=SEAM, n=5)
    n = 12   # the red and green edge of an air letter
    for k in range(n): x = -W + (k + .5) * 2 * W / n; m.box((x, -H + .02, z + .002), (W / n * 1.1, .034, .010), "white", (POST, PAPER, (.05, .52, .36), PAPER)[k % 4])
    return m


def envelope_flap():
    """Its flap, hinged at the origin along x, closed to -y."""
    m = Model("envelope_flap"); W, L = .6, .50; p = [(-W, 0, 0), (0, -L, .012), (W, 0, 0)]; q = [(.2, .8), (.5, .2), (.8, .8)]
    m.face(p, q, "white", mul(PAPER, 1.0)); m.face([(x, y, z - .006) for x, y, z in p][::-1], q[::-1], "white", mul(PAPER, .88)); [m.pole((s * W, 0, .002), (0, -L, .014), .006, strip="white", tint=SEAM, n=5) for s in (-1, 1)]; return m


def letter_roll():
    """A plain rolled letter, .62 m along x, tied with a dark ribbon; nothing is written on it."""
    m = Model("letter_roll"); P = (.95, .86, .66); m.push((0, 0, .10), 0, 1, 0, math.pi / 2); m.lathe((0, 0, -.31), [(.055, .0), (.088, .0), (.094, .01), (.094, .61), (.088, .62), (.055, .62)], 18, "white", P); m.lathe((0, 0, -.300), [(0, 0), (.055, .0)], 14, "white", mul(P, .55)); m.lathe((0, 0, .300), [(.055, 0), (0, .0)], 14, "white", mul(P, .55)); m.lathe((0, 0, -.035), [(.094, 0), (.104, .008), (.104, .062), (.094, .07)], 18, "white", (.20, .40, .36)); m.pop()
    m.box((0, -.06, .19), (.10, .05, .03), "white", (.20, .40, .36), .01, .4); return m


def post_bag():
    """The postman's canvas bag, .85 m high, open, with letters looking out, its strap hanging."""
    m = Model("post_bag"); C = (.80, .62, .36); D = mul(C, .7)
    m.lathe((0, 0, 0), [(0, 0), (.40, 0), (.46, .05), (.48, .22), (.45, .44), (.43, .60), (.45, .70), (.42, .71), (.38, .60), (0, .56)], 24, "thatch", [D, D, C, C, C, C, mul(C, 1.12), C, D, mul(D, .6)], squash=.66); m.lathe((0, 0, 0), [(.468, .10), (.485, .12), (.485, .18), (.468, .20)], 24, "white", POST, squash=.66)
    for x, y, r, t, c in ((-.20, .06, .22, .10, PAPER), (.05, .10, -.12, -.12, (.80, .90, .96)), (.22, .02, .30, .14, (1, .88, .74)), (-.04, -.08, -.20, .08, PAPER)): m.push((x, y, .62), r, 1, t, t * 1.6); m.box((0, 0, .12), (.40, .022, .34), "white", c, .004); m.box((.12, -.013, .22), (.08, .006, .09), "white", (POST, (.05, .52, .36))[x > 0]); m.pop()
    P = [(-.44, 0, .66), (-.62, -.10, .46), (-.60, -.30, .14), (-.36, -.44, .03), (.05, -.48, .03)]; [m.pole(a, b, .028, tint=D, n=7) for a, b in zip(P, P[1:])]; return m


def post_rack():
    """The rack of twelve pigeonholes with letters in them, 2.5 m wide, 1.7 m high."""
    m = Model("post_rack"); W = (.72, .47, .27); D = mul(W, .62); X, Z, N, R = 2.5, 1.62, 4, 3
    m.box((0, .17, Z / 2), (X, .04, Z), "wood", mul(D, .7), 0, u_m=2); [m.box((-X / 2 + X * k / N, 0, Z / 2), (.06, .36, Z), "wood", W, .008, along='z') for k in range(N + 1)]; [m.box((0, 0, Z * k / R + (.03 if k == 0 else 0)), (X + .06, .38, .06), "wood", W, .008) for k in range(R + 1)]; m.box((0, 0, Z + .06), (X + .22, .46, .07), "wood", mul(W, 1.1), .015)
    k = 0
    for i in range(N):
        for j in range(R):
            x0, z0 = -X / 2 + X * (i + .5) / N, Z * j / R + .06
            for q in range(1 + (i * 5 + j * 3) % 3): c = (PAPER, (.82, .91, .97), (1, .87, .72), (.88, .95, .80))[k % 4]; k += 1; m.box((x0 - .14 + .13 * q, .02 - .05 * q, z0 + .15), (.30, .02, .27), "white", c, .003, .12 * (q - 1), tilt=(.10, .06 * (q - 1)))
    return m


def way(key, x): t = max(0, min(1, (x - FROM) / LONG)); return TO[key] * t * t * (3 - 2 * t)


def line(name, key, x0, x1, lift=0.0):
    """Railway along x from x0 to x1 (y is -z of the game), bending as its way does: gravel, sleepers, two rails."""
    m = Model(name); f = lambda x: -way(key, x) if key else 0.0; n = max(1, round((x1 - x0) / .5)); P = []
    for k in range(n + 1):
        x = x0 + (x1 - x0) * k / n; d = Vector((1, (f(x + .01) - f(x - .01)) / .02, 0)).normalized(); P.append((Vector((x, f(x), lift)), d, Vector((-d.y, d.x, 0))))
    S = (.74, .70, .66)
    for k in range(n):
        (a, da, sa), (b, db, sb) = P[k], P[k + 1]; u = lambda q: q * .5 / um("stone", .9); up = Vector((0, 0, 1))
        m.face([a - sa * .82 + up * .05, b - sb * .82 + up * .05, b + sb * .82 + up * .05, a + sa * .82 + up * .05], [(u(k), 0), (u(k + 1), 0), (u(k + 1), 1), (u(k), 1)], "stone", S)
        for s in (-1, 1): q = [a + sa * s * .82 + up * .05, b + sb * s * .82 + up * .05, b + sb * s * 1.02, a + sa * s * 1.02]; m.face(q if s < 0 else q[::-1], [(u(k), .5), (u(k + 1), .5), (u(k + 1), .9), (u(k), .9)] if s < 0 else [(u(k), .9), (u(k + 1), .9), (u(k + 1), .5), (u(k), .5)], "stone", mul(S, .86))
        c = (a + b) / 2; m.box((c.x, c.y, lift + .085), (.20, 1.6, .09), "wood", WOOD_D, 0, math.atan2(da.y, da.x), skip="bottom")
        for s in (-1, 1):   # the rails, one smooth ribbon each
            L = [(-.045, .12), (-.045, .22), (.045, .22), (.045, .12)]; A = [a + sa * (s * .55 + o) + up * h for o, h in L]; B = [b + sb * (s * .55 + o) + up * h for o, h in L]
            for i in range(3): m.face([A[i], B[i], B[i + 1], A[i + 1]][::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", (.70, .73, .80) if i == 1 else (.44, .46, .52))
    m.bake(ground=False, rays=16); m.baked = True; return m


def rail_main(): return line("rail_main", None, -24, FROM)
def rail_way_a(): return line("rail_way_a", "a", SPLIT, 22)
def rail_way_b(): return line("rail_way_b", "b", SPLIT, 22, .003)
def rail_way_c(): return line("rail_way_c", "c", SPLIT, 22, .006)
def rail_tongue_a(): return line("rail_tongue_a", "a", FROM, SPLIT)
def rail_tongue_b(): return line("rail_tongue_b", "b", FROM, SPLIT)
def rail_tongue_c(): return line("rail_tongue_c", "c", FROM, SPLIT)


def rail_bridge():
    """The two painted sides of a small railway bridge, 4.4 m along x, 2.5 m apart, on brick feet."""
    m = Model("rail_bridge"); C = (.80, .30, .20)
    for y in (-1.25, 1.25):
        m.box((0, y, .16), (4.4, .14, .20), "white", mul(C, .8), .01); m.box((0, y, .98), (3.4, .11, .11), "white", C, .01); X = [-2.1, -1.4, -.7, 0, .7, 1.4, 2.1]
        for i, (a, b) in enumerate(zip(X, X[1:])): m.pole((a, y, .22 if i % 2 == 0 else .96), (b, y, .96 if i % 2 == 0 else .22), .048, strip="white", tint=C, n=6)
        for x in (-1.4, 0, 1.4): m.pole((x, y, .2), (x, y, .96), .04, strip="white", tint=mul(C, 1.1), n=6)
        for x in (-2.15, 2.15): m.box((x, y, .13), (.44, .44, .46), "brick", BRICK, .01, u_m=1.6); m.box((x, y, .39), (.52, .52, .07), "white", CREAM, .012)
    return m
