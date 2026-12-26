"""The bamboo bridge of stage 1 (levels 1.8 and 1.9) in the pieces a child puts together. The span runs along
Blender's y (Godot's z), its middle at the origin, the water at z 0; every piece has its place already, so all of
them stand at the same spot. How high the deck lies: deck(t), t from -1 to 1 (BridgeSpan.height in Godot)."""
import math
from kit import *

ALL = ["br_posts", "br_beams", "br_deck_a", "br_deck_b", "br_deck_c", "br_rail_l", "br_rail_r", "br_trim", "cane_row"]
L = 5.7; W = .92; CANE = (.80, .74, .34); GREEN = (.62, .68, .28); DARK = (.60, .50, .22); ROPE = (.93, .82, .58)


def deck(t): return .42 + 1.02 * (1 - t * t)
def at(t, x=0, up=0): return (x, t * L, deck(t) + up)


def lash(m, p, r, turns=3, axis="y"):
    for k in range(turns):
        d = (k - (turns - 1) / 2) * .045; q = (p[0], p[1] + d, p[2]) if axis == "y" else (p[0], p[1], p[2] + d)
        m.lathe((q[0], q[1], q[2] - .02), [(r * .7, 0), (r, .0), (r * 1.06, .02), (r, .04), (r * .7, .04)], 9, "wood", ROPE) if axis == "z" else m.pole((q[0], q[1] - .018, q[2]), (q[0], q[1] + .018, q[2]), r, tint=ROPE, n=9)


def cane(m, pts, r, tint, n=8, knots=True):
    for a, b in zip(pts, pts[1:]):
        m.pole(a, b, r, r * .97, tint=tint, n=n, caps=False)
        if knots: m.pole(a, tuple(x + (y - x) * .05 for x, y in zip(a, b)), r * 1.10, tint=mul(tint, .82), n=n, caps=False)


def br_posts():
    m = Model("br_posts")
    for t in (-.44, .44):
        y = t * L; top = deck(t) - .16
        for x in (-W - .02, W + .02):
            m.pole((x * 1.12, y, -1.3), (x, y, top + .10), .125, .115, tint=GREEN, n=10); [m.lathe((x * (1.12 - .12 * (z + 1.3) / 2.4), y, z), [(.13, 0), (.142, .02), (.13, .04)], 10, "wood", mul(GREEN, .8)) for z in (-.5, .1, .6)]; lash(m, (x, y, top - .06), .15, 4, "z")
        m.pole((-W - .28, y - .13, top - .02), (W + .28, y - .13, top - .02), .085, tint=CANE, n=8); m.pole((-W - .28, y + .13, top - .02), (W + .28, y + .13, top - .02), .085, tint=CANE, n=8)
        m.pole((-W * 1.08, y, .15), (W * 1.02, y, top - .15), .055, tint=DARK, n=7); m.pole((W * 1.08, y, .15), (-W * 1.02, y, top - .15), .055, tint=DARK, n=7)
        for x in (-W, W):   # struts that carry the beams
            for s in (-1, 1): m.pole((x, y, top - .62), (x, y + s * 1.05, deck((y + s * 1.05) / L) - .17), .062, tint=CANE, n=7)
    for t in (-.985, .985):   # a sill of logs on the banks
        m.pole((-W - .30, t * L, deck(t) - .20), (W + .30, t * L, deck(t) - .20), .13, tint=DARK, n=9)
    return m


def br_beams():
    m = Model("br_beams"); n = 12
    for x in (-W + .06, 0, W - .06): cane(m, [at(-1 + 2 * k / n, x, -.10) for k in range(n + 1)], .085, GREEN if x else CANE, 9)
    return m


def slats(m, a, b):
    n = 60; k0, k1 = round((a + 1) / 2 * n), round((b + 1) / 2 * n)
    for k in range(k0, k1):
        t = -1 + 2 * (k + .5) / n; s = .5 + .5 * math.sin(k * 2.7); c = mix(CANE, GREEN, .45 * s); j = .03 * math.sin(k * 5.1)
        m.pole((-W - .04 + j, t * L, deck(t) + .035), (W + .04 + j, t * L, deck(t) + .035), .088, .084, tint=c, n=7)
    for x in (-W * .72, W * .72):   # rope that ties the slats
        for k in range(k0, k1): t, u = -1 + 2 * k / n, -1 + 2 * (k + 1) / n; m.pole(at(t, x, .125 if k % 2 else .105), at(u, x, .105 if k % 2 else .125), .032, tint=ROPE, n=5, caps=False)


def br_deck_a(): m = Model("br_deck_a"); slats(m, -1, -.334); return m
def br_deck_b(): m = Model("br_deck_b"); slats(m, -.334, .334); return m
def br_deck_c(): m = Model("br_deck_c"); slats(m, .334, 1); return m


def rail(name, s):
    m = Model(name); x = s * (W + .03); T = [-.94 + 1.88 * k / 8 for k in range(9)]
    for i, t in enumerate(T):
        m.pole(at(t, x, -.14), at(t, x, .98), .062, .058, tint=GREEN if i % 2 else CANE, n=8); lash(m, at(t, x, .92), .085, 3); lash(m, at(t, x, .50), .080, 2)
    n = 16
    for up, r in ((.92, .066), (.50, .050)): cane(m, [at(-1 + 2 * k / n, x + s * .055, up) for k in range(n + 1)], r, CANE, 8)
    return m


def br_rail_l(): return rail("br_rail_l", -1)
def br_rail_r(): return rail("br_rail_r", 1)


def br_trim():
    """Strong end posts with caps and rope, and marigold garlands along the rails."""
    m = Model("br_trim")
    for t in (-.985, .985):
        for x in (-W - .14, W + .14):
            z = deck(t); m.pole((x, t * L, z - .55), (x, t * L, z + 1.18), .125, .115, tint=GREEN, n=10); m.lathe((x, t * L, z + 1.18), [(.12, 0), (.15, .03), (.14, .09), (.06, .15), (0, .16)], 10, "wood", DARK); lash(m, (x, t * L, z + .92), .145, 5, "z"); lash(m, (x, t * L, z + .30), .145, 3, "z")
    for x in (-W - .12, W + .12):
        T = [-.94 + 1.88 * k / 8 for k in range(9)]
        for a, b in zip(T, T[1:]):
            for k in range(6):
                f = k / 6; t = a + (b - a) * f; p = at(t, x, .90 - .24 * math.sin(math.pi * f)); m.lathe((p[0], p[1], p[2] - .045), [(0, 0), (.062, .035), (.062, .065), (0, .10)], 6, "white", ((1, .62, .10), (1, .80, .16), (1, .45, .10))[k % 3])
    return m


def cane_row():
    """Six canes side by side, 3.3 m along x, to be tied into a panel; they lie on z 0."""
    m = Model("cane_row")
    for k in range(6):
        y = (k - 2.5) * .262; a, b = 1.62 + .06 * math.sin(k * 2.1), 1.62 + .06 * math.sin(k * 1.4 + 1); c = mix(CANE, GREEN, (.2, .8, .4, 1, .1, .6)[k]); m.pole((-a, y, .125), (b, y, .125), .125, .118, tint=c, n=12, caps=False)
        for x in (-1.05 + .1 * (k % 3), -.1 + .08 * (k % 2), .85 + .1 * (k % 3)): m.pole((x, y, .125), (x + .045, y, .125), .134, tint=mul(c, .8), n=12, caps=False)
        for x, s in ((-a, -1), (b, 1)):
            T = [math.tau * j / 12 for j in range(12)]; A = [(x, y + .118 * math.cos(t), .125 + .118 * math.sin(t)) for t in T]; H = [(x, y + .076 * math.cos(t), .125 + .076 * math.sin(t)) for t in T]
            for j in range(12): q = [A[j], A[(j + 1) % 12], H[(j + 1) % 12], H[j]]; m.face(q if s > 0 else q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", [(.96, .90, .62)] * 4, False)
            m.face(H if s > 0 else H[::-1], [(.5, .5)] * 12, "white", [(.42, .32, .15)] * 12, False)
    return m
