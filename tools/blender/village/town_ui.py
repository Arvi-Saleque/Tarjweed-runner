"""Pictures for the games of stage 2: the room of a letter, a tile, a dot chip, the great open book. Rendered from the front, on nothing.
blender -b --python tools/blender/village/town_ui.py -- <folder for png>"""
import sys, os; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from town import *
from town import Q4, both
import bpy, random
CREAM_ = (1.0, .96, .86); NIGHT = (.12, .20, .46)


def flat(m, pts, y, tint, strip="white"): m.face([(x, y, z) for x, z in pts][::-1] if area(pts) < 0 else [(x, y, z) for x, z in pts], [(.5, .5)] * len(pts), strip, tint)


def slab(m, x0, z0, x1, z1, y, thick, r, tint, side=None):
    """A slab with round corners, its face at y."""
    n = 6; c = [(x1 - r, z1 - r, 0), (x0 + r, z1 - r, 1), (x0 + r, z0 + r, 2), (x1 - r, z0 + r, 3)]; p = [(cx + r * math.cos((q + k / n) * math.pi / 2), cz + r * math.sin((q + k / n) * math.pi / 2)) for cx, cz, q in c for k in range(n + 1)]
    flat(m, p, y, tint)
    for a, b in zip(p, p[1:] + p[:1]): m.face([(a[0], y, a[1]), (b[0], y, b[1]), (b[0], y + thick, b[1]), (a[0], y + thick, a[1])][::-1], Q4, "white", side or mul(tint, .8), True)


def ui_room():
    """A little gate with a cream wall in it: here a letter lives. 3 x 3.7."""
    m = Model("ui_room"); W, H = 3.0, 3.7; a = arch(0, 2.24, .30, 3.0, 12); slab(m, -W / 2, 0, W / 2, H, 0, .5, .16, SAND); slab(m, -W / 2 + .10, .10, W / 2 - .10, H - .10, -.03, .1, .12, TEAL); hole = a
    n = 9
    for i in range(n): star(m, (-W / 2 + .30 + (W - .60) * i / (n - 1), -.05, H - .30), (1, 0, 0), (0, 0, 1), .13, SAND_L, GOLD)
    for s in (-1, 1): [star(m, (s * (W / 2 - .26), -.05, .55 + .42 * k), (1, 0, 0), (0, 0, 1), .10, TEAL_L, GOLD, 6) for k in range(7)]
    flat(m, a, -.09, CREAM_); m.push((0, -.06, 0)); m.frame((-W / 2, 0), (W / 2, 0), [(p + W / 2, q) for p, q in a], .13, .12, GOLD, "white"); m.pop(); m.box((0, -.16, .22), (2.7, .36, .20), "white", SAND_L, .04); return m


def ui_tile(rim=TEAL):
    m = Model("ui_tile"); slab(m, -1.5, 0, 1.5, 3, 0, .4, .42, GOLD); slab(m, -1.40, .10, 1.40, 2.90, -.05, .1, .36, rim); slab(m, -1.20, .30, 1.20, 2.70, -.10, .1, .26, CREAM_)
    for x in (-1.27, 1.27):
        for z in (.23, 2.77): star(m, (x, -.13, z), (1, 0, 0), (0, 0, 1), .12, SAND_L, GOLD)
    return m


def ui_chip():
    m = Model("ui_chip"); n = 36; c = lambda r: [(r * math.cos(math.tau * i / n), 1.5 + r * math.sin(math.tau * i / n)) for i in range(n)]; [flat(m, c(r), y, t) for r, y, t in ((1.5, 0, mul(GOLD, .8)), (1.42, -.04, GOLD), (1.20, -.08, TEAL), (1.08, -.12, CREAM_))]
    for i in range(12): t = math.tau * i / 12; star(m, (1.31 * math.cos(t), -.06, 1.5 + 1.31 * math.sin(t)), (1, 0, 0), (0, 0, 1), .08, SAND_L, None, 5)
    return m


def ui_book():
    """The great open book, 15 x 7.6: two cream leaves, a golden line round each, a plain cover."""
    m = Model("ui_book"); slab(m, -7.6, -.25, 7.6, 7.55, .1, .5, .35, (.10, .42, .46)); slab(m, -7.45, -.10, 7.45, 7.40, .05, .1, .30, GOLD); slab(m, -7.35, 0, 7.35, 7.3, .02, .1, .25, (.94, .86, .68))
    for s in (-1, 1):
        k = 14
        for i in range(k):
            f, g = i / k, (i + 1) / k; t = lambda q: mix((.80, .70, .50), PAPER, min(1, (q * 4) ** .7)); x = lambda q: s * 7.15 * q; q = [(x(f), -.02, .12), (x(g), -.02, .12), (x(g), -.02, 7.18), (x(f), -.02, 7.18)]; col = [t(f), t(g), t(g), t(f)]; m.face(q if s > 0 else q[::-1], Q4, "white", col if s > 0 else col[::-1])
        for (x0, z0, x1, z1) in ((.55, .42, 6.85, .48), (.55, 6.82, 6.85, 6.88), (.55, .42, .61, 6.88), (6.79, .42, 6.85, 6.88)): q = [(s * x0, -.04, z0), (s * x1, -.04, z0), (s * x1, -.04, z1), (s * x0, -.04, z1)]; m.face(q if s > 0 else q[::-1], Q4, "white", GOLD)
        for x in (.58, 6.82):
            for z in (.45, 6.85): star(m, (s * x, -.06, z), (1, 0, 0), (0, 0, 1), .20, TEAL, GOLD)
    return m


def ui_box():
    """An open box from the front; its lid stands behind it, a cream sign on its front for a letter."""
    m = Model("ui_box"); W = 3.0; slab(m, -1.42, 1.15, 1.42, 2.55, .5, .2, .3, mul(OAK, .72)); slab(m, -1.28, 1.2, 1.28, 2.42, .42, .1, .25, (.34, .20, .12)); slab(m, -1.5, 0, 1.5, 1.45, 0, .5, .10, OAK); m.box((0, -.02, 1.36), (3.06, .12, .16), "white", GOLD, .03); m.box((0, -.02, .08), (3.06, .12, .16), "white", GOLD, .03)
    for s in (-1, 1): m.box((s * 1.38, -.05, .72), (.20, .10, 1.44), "white", GOLD, .02); star(m, (s * 1.0, -.04, .72), (1, 0, 0), (0, 0, 1), .22, GOLD, OAK_D)
    slab(m, -.72, .22, .72, 1.24, -.10, .1, .18, GOLD); slab(m, -.64, .30, .64, 1.16, -.14, .1, .14, CREAM_); return m


def ui_chest():
    """A great shut chest from the front, 11 x 6: a round lid, golden bands. The four locks hang on its middle band (ui_lock)."""
    m = Model("ui_chest"); W, H = 5.5, 3.5; n = 18; lid = [(-W, H)] + [(-W + .55 - .55 * math.cos(math.pi / 2 * i / 6), H + 1.45 + .75 * math.sin(math.pi / 2 * i / 6)) for i in range(7)] + [(W - .55 + .55 * math.sin(math.pi / 2 * i / 6), H + 1.45 + .75 * math.cos(math.pi / 2 * i / 6)) for i in range(7)] + [(W, H)]
    flat(m, lid, .1, mul(OAK, .74)); slab(m, -W, 0, W, H, 0, .5, .12, mul(OAK, .82))
    for k in range(1, 5): m.box((0, -.02, H * k / 5 - .05), (2 * W - .3, .04, .045), "white", mul(OAK, .60), 0)
    for k in range(1, 3): m.box((0, .08, H + .72 * k), (2 * W - .5, .04, .045), "white", mul(OAK, .56), 0)
    for x in (-W + .28, W - .28): m.box((x, -.06, H / 2), (.56, .12, H), "white", GOLD, .05); m.box((x, .02, H + .82), (.56, .12, 1.7), "white", GOLD, .05); [star(m, (x, -.16, z), (1, 0, 0), (0, 0, 1), .15, OAK_D) for z in (.4, 1.75, 3.1)]
    m.box((0, -.10, H - .02), (2 * W + .16, .20, .46), "white", GOLD, .08); m.box((0, -.08, .16), (2 * W + .1, .16, .34), "white", GOLD, .08)
    for i in range(23): star(m, (-W + .5 + (2 * W - 1) * i / 22, -.22, H - .02), (1, 0, 0), (0, 0, 1), .10, SAND_L, OAK_D, 6)
    star(m, (0, .04, H + 1.15), (1, 0, 0), (0, 0, 1), .62, GOLD, TEAL, 8); return m


def ui_lock(is_open=False):
    """A golden lock with a cream plate for a letter, 2.4 x 3.4; open, its bow stands up."""
    m = Model("ui_lock_open" if is_open else "ui_lock"); up = .42 if is_open else 0; r = .70; bow = [(-r, 2.0 + (up if not is_open else .75)), (-r, 2.45 + up)] + [(-r * math.cos(math.pi * i / 14), 2.45 + up + r * math.sin(math.pi * i / 14)) for i in range(15)] + [(r, 2.0)]
    for a, b in zip(bow, bow[1:]): m.pole((a[0], .1, a[1]), (b[0], .1, b[1]), .15, strip="white", tint=(.80, .84, .88), n=8)
    slab(m, -1.2, 0, 1.2, 2.25, 0, .4, .34, GOLD); slab(m, -1.08, .12, 1.08, 2.13, -.05, .1, .28, mul(GOLD, .82) if not is_open else TEAL); slab(m, -.96, .24, .96, 2.01, -.10, .1, .22, CREAM_); return m


def ui_lock_open(): return ui_lock(True)


def ui_sail():
    """A sail that floats: striped cloth with folds and sewn edges, rope at its corners, a cream patch for a letter, 4 x 3.2."""
    m = Model("ui_sail"); n = 8; k = 9; C = [(.99, .94, .82), (.93, .42, .30)]
    def P(u, v):                                                                                    # u -1..1 across, v 0 foot .. 1 yard: narrower at the top, the sides drawn in, the foot in waves
        w = 1.92 - .62 * v - .12 * math.sin(math.pi * v); return (u * w, -.10 * math.cos(u * math.pi * 3) * (1 - v), .26 + 2.62 * v + .10 * math.cos(u * math.pi * 2.5) * (1 - v))
    for i in range(k):
        for j in range(n):
            u0, u1, v0, v1 = -1 + 2 * i / k, -1 + 2 * (i + 1) / k, j / n, (j + 1) / n; f = lambda u: .90 + .10 * math.cos(u * math.pi * 3) ; c = C[i % 2]
            m.face([P(u0, v0), P(u1, v0), P(u1, v1), P(u0, v1)], Q4, "white", [mul(c, f(u0) * (.86 + .14 * v0)), mul(c, f(u1) * (.86 + .14 * v0)), mul(c, f(u1) * (.86 + .14 * v1)), mul(c, f(u0) * (.86 + .14 * v1))], True)
    E = [P(-1 + 2 * i / 24, 0) for i in range(25)] + [P(1, j / 14) for j in range(1, 15)] + [P(1 - 2 * i / 18, 1) for i in range(1, 19)] + [P(-1, 1 - j / 14) for j in range(1, 15)]
    for a, b in zip(E, E[1:]): m.pole((a[0], a[1] - .02, a[2]), (b[0], b[1] - .02, b[2]), .055, strip="white", tint=(.86, .68, .42), n=5, caps=False)
    for i, (a, b) in enumerate(zip(E, E[1:])):                                                      # the stitches, inside the edge
        if i % 2: q = lambda p: (p[0] * .93, p[1] - .06, 1.58 + (p[2] - 1.58) * .90); m.pole(q(a), q(b), .022, strip="white", tint=(.60, .14, .12), n=4)
    m.pole((-1.55, -.06, 2.93), (1.55, -.06, 2.93), .11, tint=OAK, n=8)
    for x in (-1.1, -.36, .36, 1.1): m.lathe((x, -.06, 2.82), [(.13, 0), (.16, .06), (.16, .16), (.13, .22)], 8, "white", (.92, .78, .50))
    for s in (-1, 1): p = P(s, 0); [m.pole((p[0] + s * .05 * t, p[1] - .05, p[2] - .06 * t), (p[0] + s * .05 * (t + 1), p[1] - .05, p[2] - .06 * (t + 1)), .06, strip="white", tint=(.92, .78, .50), n=5) for t in range(3)]
    slab(m, -.98, .56, .98, 2.16, -.24, .1, .28, (.80, .60, .32)); slab(m, -.91, .63, .91, 2.09, -.28, .1, .24, CREAM_); return m


def ui_sixmap():
    """The map of the six friends, 6 x 4: old parchment, the great library in its garden, a dotted way past six round places (their letters come from the game's font)."""
    m = Model("ui_sixmap"); m.push((-3, 0, 0)); rnd = random.Random(8); I = (.50, .32, .16); n = 40; W, H = 5.9, 3.9
    e = [((.05 + W * k / n), .05 + rnd.uniform(0, .07)) for k in range(n)] + [(W + .05 - rnd.uniform(0, .07), .05 + H * k / 24) for k in range(24)] + [(W + .05 - W * k / n, H + .05 - rnd.uniform(0, .07)) for k in range(n)] + [(.05 + rnd.uniform(0, .07), H + .05 - H * k / 24) for k in range(24)]
    flat(m, e, 0, (.93, .82, .58)); slab(m, .22, .22, 5.78, 3.78, -.02, .02, .2, (.98, .91, .72))
    for x0, z0, r, c in ((1.2, 3.2, .62, (.72, .82, .50)), (5.0, 1.7, .60, (.72, .82, .50)), (3.4, .55, .5, (.72, .82, .50)), (.8, 1.0, .5, (.72, .82, .50))): flat(m, [(x0 + r * 1.25 * math.cos(math.tau * k / 14) * rnd.uniform(.85, 1.1), z0 + r * .55 * math.sin(math.tau * k / 14) * rnd.uniform(.85, 1.1)) for k in range(14)], -.03, c)
    P = [(.24, 1.75), (.7, 1.6), (1.3, 1.35), (1.8, 1.45), (2.3, 1.75)]; [m.pole((a, -.05, b), (c, -.05, d), .06, strip="white", tint=(.42, .70, .82), n=6) for (a, b), (c, d) in zip(P, P[1:])]
    flat(m, [(2.45 + 1.75 * k / 12, 1.62 + (0 if k in (0, 12) else .0)) for k in (0, 12)] + [(4.2, 2.10), (2.45, 2.10)], -.06, (.95, .78, .50)); [flat(m, [(x, 1.62), (x + .16, 1.62), (x + .16, 1.92), (x + .08, 2.0), (x, 1.92)], -.08, (.16, .52, .54)) for x in (2.58, 2.86, 3.66, 3.94)]                 # the library
    flat(m, [(3.05, 1.62), (3.60, 1.62), (3.60, 2.30), (3.05, 2.30)], -.10, (1.0, .87, .62)); flat(m, [(3.20, 1.62), (3.45, 1.62), (3.45, 1.98), (3.325, 2.12), (3.20, 1.98)], -.12, (.12, .46, .48)); flat(m, [(3.325 + .34 * math.cos(math.pi * k / 14), 2.30 + .40 * math.sin(math.pi * k / 14)) for k in range(15)], -.11, (.20, .66, .64)); m.pole((3.325, -.12, 2.68), (3.325, -.12, 2.86), .02, strip="white", tint=GOLD, n=5)
    S = [(5.2, 3.1), (3.9, 3.3), (2.5, 3.0), (1.2, 2.2), (2.4, 1.0), (4.2, .9)]
    for (a, b), (c, d) in zip(S, S[1:]):
        L = math.hypot(c - a, d - b); q = int(L / .16)
        for k in range(q): f = (k + .5) / q; f * L > .36 and (1 - f) * L > .36 and m.box((a + (c - a) * f, -.10, b + (d - b) * f + .10 * math.sin(f * math.pi)), (.09, .02, .05), "white", (.74, .24, .18), 0)
    for x, z in S: flat(m, [(x + .34 * math.cos(math.tau * k / 24), z + .34 * math.sin(math.tau * k / 24)) for k in range(24)], -.13, (.74, .50, .20)); flat(m, [(x + .28 * math.cos(math.tau * k / 24), z + .28 * math.sin(math.tau * k / 24)) for k in range(24)], -.15, (1.0, .97, .86))
    for x, z in ((.55, 3.05), (.85, 3.35), (4.9, 1.95), (5.45, 1.75), (1.8, .5)): m.lathe((x, -.12, z), [(.05, 0), (.14, .10), (.12, .22), (0, .40)], 8, "white", (.34, .58, .30))
    star(m, (5.35, -.14, .62), (1, 0, 0), (0, 0, 1), .26, I, GOLD); m.pop(); return m


def ui_counter():
    """The counter of a shop as one sees it from behind it: a thick polished top, carved panels with stars and a golden list, 20 x 4."""
    m = Model("ui_counter"); m.box((0, .3, 1.62), (20, .6, 3.24), "wood", mul(OAK, .96), 0, u_m=3.0); m.box((0, 0, 3.42), (20.2, 1.5, .5), "wood", mul(OAK, 1.2), .10, u_m=3.0); m.box((0, -.70, 3.42), (20.2, .06, .10), "white", GOLD, 0); m.box((0, -.05, 2.98), (20, .30, .16), "wood", OAK_D, .03)
    return m


def ui_inkpot():
    """The scribe's ink pot: round blue glass with a golden foot and rim and little stars, 1.5 wide."""
    m = Model("ui_inkpot"); B = (.12, .24, .62); D = (.08, .15, .44)
    m.lathe((0, 0, 0), [(.44, 0), (.50, .08), (.42, .14), (.66, .30), (.74, .58), (.62, .86), (.34, 1.02), (.30, 1.16), (.42, 1.28), (.42, 1.36), (.31, 1.36), (.28, 1.22), (0, 1.22)], 28, "white", [GOLD, GOLD, GOLD, D, B, B, B, GOLD, GOLD, GOLD, D, (.05, .06, .2), (.05, .06, .2)])
    for i in range(9): t = (i - 4) * .5; star(m, (.75 * math.sin(t), -.75 * math.cos(t), .58), (math.cos(t), math.sin(t), 0), (0, 0, 1), .15, GOLD, (1, .95, .7))
    return m


def ui_cloth(tint=(.95, .46, .26)):
    """One breadth of a sail, 2.4 x 3: striped cloth with a cream patch sewn on for a letter."""
    m = Model("ui_cloth"); slab(m, -1.2, 0, 1.2, 3.0, 0, .2, .06, tint)
    for x in (-1.02, 1.02): m.box((x, -.03, 1.5), (.05, .02, 2.9), "white", mul(tint, .78), 0)
    for z in (.18, 2.82): m.box((0, -.03, z), (2.3, .02, .05), "white", mul(tint, .78), 0)
    slab(m, -.90, .56, .90, 2.44, -.05, .1, .26, mul(tint, .74)); slab(m, -.82, .64, .82, 2.36, -.10, .1, .22, CREAM_); return m


def ui_cloth_b(): m = ui_cloth((1.0, .84, .56)); m.name = "ui_cloth_b"; return m


def ui_sign():
    """A little wooden board with golden nails and a cream field, 3.6 x 2.2."""
    m = Model("ui_sign"); slab(m, -1.8, 0, 1.8, 2.2, 0, .3, .55, OAK_D); slab(m, -1.70, .10, 1.70, 2.10, -.05, .1, .48, OAK); slab(m, -1.48, .30, 1.48, 1.90, -.10, .1, .36, CREAM_)
    for s in (-1, 1): m.lathe((s * 1.59, -.16, 1.1), [(0, -.09), (.07, -.06), (.09, 0), (.07, .06), (0, .09)], 10, "white", GOLD)
    return m


def ui_rag():
    """A soft white cloth to wipe with, seen from above, 3 x 2.4."""
    m = Model("ui_rag"); rnd = random.Random(5); n = 40; e = [(math.cos(math.tau * i / n) * (1.36 + .10 * math.sin(5 * math.tau * i / n + .6)), 1.2 + math.sin(math.tau * i / n) * (1.02 + .10 * math.sin(7 * math.tau * i / n))) for i in range(n)]
    for k in range(9):
        f, g = 1 - k / 9, 1 - (k + 1) / 9; a = [(x * f, 1.2 + (z - 1.2) * f) for x, z in e]; b = [(x * g, 1.2 + (z - 1.2) * g) for x, z in e]; y = lambda q, i: -.34 * (1 - q ** 2.6) - .07 * math.sin(6 * math.tau * i / n + 5 * q) * q
        for i in range(n): j = (i + 1) % n; q = [(a[i][0], y(f, i), a[i][1]), (a[j][0], y(f, j), a[j][1]), (b[j][0], y(g, j), b[j][1]), (b[i][0], y(g, i), b[i][1])]; m.face(q, Q4, "white", mul((1.0, .98, .95), .90 + .12 * math.sin(6 * math.tau * i / n + 5 * f) * f), True)
    return m


def ui_case():
    """A wide bookcase from the front, 13 x 7: a frame of carved wood, dark inside; the shelves are ui_plank, put in by the game."""
    m = Model("ui_case"); W, H = 6.5, 6.6; slab(m, -W, 0, W, H, 0, .5, .14, OAK_D); slab(m, -W + .34, .34, W - .34, H - .42, -.02, .1, .06, (.27, .16, .10))
    for x in (-W + .17, W - .17): m.box((x, -.08, H / 2), (.34, .16, H), "white", OAK, .05); [star(m, (x, -.18, .8 + 1.25 * k), (1, 0, 0), (0, 0, 1), .11, GOLD, OAK_D, 6) for k in range(5)]
    m.box((0, -.12, H - .16), (2 * W + .3, .26, .46), "white", OAK, .08); m.box((0, -.10, .14), (2 * W + .2, .22, .34), "white", OAK, .06)
    for i in range(17): star(m, (-W + .6 + (2 * W - 1.2) * i / 16, -.27, H - .16), (1, 0, 0), (0, 0, 1), .10, GOLD, OAK_D, 6)
    return m


def ui_plank(): m = Model("ui_plank"); m.box((0, 0, .18), (12.4, .3, .30), "white", mul(OAK, .96), .05); m.box((0, -.17, .30), (12.3, .02, .05), "white", mul(OAK, 1.2), 0); return m


def ui_cover(tint=(.10, .46, .50), name="ui_cover_a"):
    """A book from the front, 2.2 x 2.8: its back at the right (it opens from the right), a cream plate for a letter, a star; quite plain."""
    m = Model(name); slab(m, -1.06, 0, 1.0, 2.74, .1, .2, .08, PAPER); slab(m, -1.1, -.02, 1.1, 2.8, 0, .1, .12, tint); m.box((.98, -.05, 1.39), (.22, .08, 2.78), "white", mul(tint, .74), .04)
    slab(m, -.94, .40, .74, 2.10, -.05, .1, .24, mul(tint, .68)); slab(m, -.87, .47, .67, 2.03, -.10, .1, .20, CREAM_); star(m, (-.10, -.06, 2.44), (1, 0, 0), (0, 0, 1), .20, (1.0, .86, .50), mul(tint, .7), 8); return m


def ui_cover_b(): return ui_cover((.24, .36, .66), "ui_cover_b")
def ui_cover_c(): return ui_cover((.50, .28, .52), "ui_cover_c")
def ui_cover_d(): return ui_cover((.80, .48, .20), "ui_cover_d")


def ui_rack():
    """One narrow bookcase with a cream sign on top for a letter, 3.4 x 4.7; books in it."""
    m = Model("ui_rack"); rnd = random.Random(8); W = 1.55; slab(m, -W, 0, W, 3.4, 0, .5, .10, OAK_D); slab(m, -W + .18, .18, W - .18, 3.22, -.02, .1, .04, (.27, .16, .10)); C = [(.10, .46, .50), (.24, .36, .66), (.50, .28, .52), (.80, .48, .20), (.30, .54, .34)]
    for z in (.18, 1.20, 2.22):
        x = -W + .24
        while x < W - .42: w = rnd.uniform(.15, .24); h = rnd.uniform(.62, .84); c = rnd.choice(C); m.box((x + w / 2, -.10, z + .10 + h / 2), (w - .02, .12, h), "white", c, .03); m.box((x + w / 2, -.17, z + .10 + h * .75), (w - .03, .01, .04), "white", GOLD, 0); x += w + (.10 if rnd.random() < .12 else 0)
        m.box((0, -.10, z + .03), (2 * W - .2, .26, .12), "white", OAK, .03)
    for x in (-W + .08, W - .08): m.box((x, -.10, 1.7), (.18, .2, 3.4), "white", OAK, .04)
    m.box((0, -.12, 3.42), (2 * W + .24, .28, .20), "white", OAK, .05); slab(m, -.86, 3.34, .86, 4.62, -.16, .2, .34, GOLD); slab(m, -.76, 3.44, .76, 4.52, -.24, .1, .28, CREAM_); return m


def ui_cart():
    """A little wooden cart on rails, seen from its end, 3 x 2.2; a book stands in it."""
    m = Model("ui_cart"); slab(m, -1.45, .55, 1.45, 1.55, 0, .5, .12, OAK); m.box((0, -.05, 1.52), (3.0, .14, .16), "white", GOLD, .04); m.box((0, -.05, .60), (3.0, .14, .16), "white", GOLD, .04)
    for x in (-1.36, 1.36): m.box((x, -.06, 1.05), (.18, .14, 1.0), "white", GOLD, .03)
    star(m, (0, -.06, 1.05), (1, 0, 0), (0, 0, 1), .30, GOLD, OAK_D); m.box((0, .1, .36), (2.4, .2, .16), "white", OAK_D, .03)
    for x in (-.98, .98): m.push((x, -.1, .30), rx=math.pi / 2); m.lathe((0, 0, -.12), [(0, 0), (.30, 0), (.34, .06), (.30, .16), (.12, .20), (0, .20)], 18, "white", [(.45, .48, .52), (.45, .48, .52), (.62, .65, .70), (.45, .48, .52), GOLD, GOLD]); m.pop()
    return m


def ui_tray():
    """A long wooden tray for the answers, 12.3 x 3: a rim of oak, green cloth in it."""
    m = Model("ui_tray"); slab(m, -6.1, 0, 6.1, 2.95, 0, .4, .55, OAK_D); slab(m, -6.0, .12, 6.0, 2.88, -.06, .1, .50, OAK); slab(m, -5.72, .34, 5.72, 2.64, -.04, .1, .40, mul(OAK_D, .8)); slab(m, -5.66, .38, 5.66, 2.60, -.10, .1, .38, (.08, .36, .36))
    for x in (-5.86, 5.86): star(m, (x, -.12, 1.48), (1, 0, 0), (0, 0, 1), .13, GOLD, OAK_D, 6)
    return m


def ui_press():
    """The binder's press from the front, 6 x 6.4: two posts, a beam, the table; screw and plate are ui_press_plate, the wheel is ui_crank."""
    m = Model("ui_press"); m.box((0, 0, .45), (6.2, .6, .9), "white", OAK, .08); m.box((0, -.32, .45), (5.8, .04, .14), "white", mul(OAK, .7), 0); [star(m, (x, -.34, .45), (1, 0, 0), (0, 0, 1), .18, GOLD, OAK_D) for x in (-2.2, 0, 2.2)]
    for s in (-1, 1): m.box((s * 2.45, 0, 3.0), (.62, .5, 4.4), "white", mul(OAK, .92), .07); m.box((s * 2.45, -.27, 3.0), (.20, .04, 3.8), "white", mul(OAK, .68), 0); m.lathe((s * 2.45, 0, 5.7), [(.0, .75), (.22, .62), (.30, .40), (.20, .16), (.34, .06), (.34, -.04)], 14, "white", GOLD)
    m.box((0, 0, 5.05), (5.7, .56, .86), "white", OAK, .10); star(m, (-1.3, -.32, 5.05), (1, 0, 0), (0, 0, 1), .26, GOLD, OAK_D); star(m, (1.3, -.32, 5.05), (1, 0, 0), (0, 0, 1), .26, GOLD, OAK_D); m.box((0, -.05, 5.05), (.9, .7, 1.0), "white", GOLD, .08); return m


def ui_press_plate():
    """The screw with the plate that presses, 4.2 x 3."""
    m = Model("ui_press_plate"); m.pole((0, .1, .5), (0, .1, 3.0), .26, strip="white", tint=(.86, .66, .30), n=14)
    for k in range(9): m.lathe((0, .1, .62 + .26 * k), [(.26, 0), (.34, .06), (.26, .13)], 14, "white", GOLD)
    m.box((0, 0, .30), (4.1, .5, .52), "white", mul(OAK, 1.08), .07); m.box((0, -.02, .62), (1.1, .5, .22), "white", GOLD, .05); return m


def ui_crank():
    """A golden wheel with a wooden knob, 3 x 3."""
    m = Model("ui_crank"); n = 28; P = lambda i, r: (r * math.cos(math.tau * i / n), 0, 1.5 + r * math.sin(math.tau * i / n))
    for i in range(n): m.pole(P(i, 1.18), P(i + 1, 1.18), .15, strip="white", tint=GOLD, n=8)
    for k in range(3): a = math.tau * k / 6; m.pole((1.15 * math.cos(a), 0, 1.5 + 1.15 * math.sin(a)), (-1.15 * math.cos(a), 0, 1.5 - 1.15 * math.sin(a)), .09, strip="white", tint=mul(GOLD, .88), n=8)
    m.push((0, -.1, 1.5), rx=math.pi / 2); m.lathe((0, 0, -.12), [(0, 0), (.32, 0), (.36, .10), (.22, .26), (0, .28)], 18, "white", [GOLD, GOLD, (1, .9, .55), GOLD, OAK_D]); m.pop(); m.lathe((1.02, -.3, 2.1), [(0, -.24), (.20, -.18), (.26, 0), (.20, .18), (0, .24)], 14, "white", (.66, .22, .16)); return m


def ui_pattern():
    """The golden ornament of a cover, 8 x 4: stars and leaves on dark green, one picture that the game cuts into eight."""
    m = Model("ui_pattern"); flat(m, [(-4, 0), (4, 0), (4, 4), (-4, 4)], .1, (.09, .36, .38)); rnd = random.Random(3)
    for x0, z0, x1, z1 in ((-3.9, .10, 3.9, .18), (-3.9, 3.82, 3.9, 3.90), (-3.9, .10, -3.82, 3.9), (3.82, .10, 3.9, 3.9)): flat(m, [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], .02, GOLD)
    for cx in (-2, 2):
        star(m, (cx, 0, 2), (1, 0, 0), (0, 0, 1), 1.02, GOLD, (.09, .36, .38), 8); star(m, (cx, -.03, 2), (1, 0, 0), (0, 0, 1), .56, (1, .92, .62), (.80, .42, .24), 8)
        for k in range(8): a = math.tau * k / 8 + math.pi / 8; star(m, (cx + 1.5 * math.cos(a), 0, 2 + 1.5 * math.sin(a)), (1, 0, 0), (0, 0, 1), .22, (1, .92, .62), GOLD, 6)
    for k in range(5): z = .45 + .78 * k; star(m, (0, 0, z), (1, 0, 0), (0, 0, 1), .30 if k % 2 == 0 else .20, GOLD, (.80, .42, .24), 8)
    for s in (-1, 1):
        for k in range(5): z = .45 + .78 * k; star(m, (s * 3.62, 0, z), (1, 0, 0), (0, 0, 1), .16, GOLD, None, 6)
    return m


def ui_bigcover():
    """A great book from the front, lying open to be mended, 9.6 x 5.4; the ornament is put on its middle (8 x 4)."""
    m = Model("ui_bigcover"); slab(m, -4.7, -.02, 4.6, 5.2, .15, .3, .12, PAPER); slab(m, -4.8, 0, 4.8, 5.4, 0, .2, .22, (.12, .46, .48)); m.box((4.55, -.04, 2.7), (.46, .12, 5.4), "white", (.08, .34, .36), .06); slab(m, -4.42, .52, 4.02, 4.88, -.03, .1, .10, (.07, .28, .30)); return m


def ui_door():
    """The great library's door, 9 x 6.4: two leaves of carved wood with eight hollows for tiles (the game cuts it in the middle)."""
    m = Model("ui_door"); W, H = 4.5, 6.4; slab(m, -W, 0, W, H, 0, .4, .10, mul(OAK, .80)); slab(m, -W + .22, .22, W - .22, H - .22, -.03, .1, .08, mul(OAK, .62))
    for s in (-1, 1):
        m.box((s * W / 2, -.06, H - .52), (W - .7, .06, .46), "white", TEAL, .04); [star(m, (s * W / 2 + (k - 2) * .72, -.12, H - .52), (1, 0, 0), (0, 0, 1), .19, GOLD, SAND_L, 8) for k in range(5)]
        m.box((s * W / 2, -.06, .50), (W - .7, .06, .40), "white", TEAL, .04); [star(m, (s * W / 2 + (k - 2) * .72, -.12, .50), (1, 0, 0), (0, 0, 1), .17, GOLD, SAND_L, 8) for k in range(5)]
        m.box((s * .10, -.10, H / 2), (.14, .12, H - .2), "white", GOLD, .03); m.lathe((s * .42, -.22, H / 2 - .1), [(0, -.16), (.14, -.10), (.17, 0), (.14, .10), (0, .16)], 14, "white", GOLD)
        for k in range(2):
            for r in range(2): x = s * (1.36 + 1.86 * k); z = 1.92 + 2.42 * r; slab(m, x - .80, z - 1.02, x + .80, z + 1.02, -.07, .05, .20, GOLD); slab(m, x - .72, z - .94, x + .72, z + .94, -.10, .05, .16, (.30, .18, .11))
    return m


def ui_doorframe():
    """The gate round it, 11.4 x 7.6: sand stone, a band of turquoise tiles; the hole is for the door."""
    m = Model("ui_doorframe"); W, H = 4.5, 6.4; X = 5.6
    for s in (-1, 1):
        m.box((s * (W + X) / 2, -.2, H / 2 + .4), (X - W, .5, H + .8), "white", SAND, .06); m.box((s * (W + X) / 2, -.47, H / 2 + .4), (.62, .04, H + .3), "white", TEAL, .02); [star(m, (s * (W + X) / 2, -.52, .7 + .92 * k), (1, 0, 0), (0, 0, 1), .27, SAND_L, GOLD, 8) for k in range(7)]
    m.box((0, -.2, H + .55), (2 * X + .2, .5, 1.10), "white", SAND, .06); m.box((0, -.47, H + .55), (2 * W + .8, .04, .66), "white", TEAL, .02); [star(m, (x * .92, -.52, H + .55), (1, 0, 0), (0, 0, 1), .27, SAND_L, GOLD, 8) for x in range(-5, 6)]
    return m


def ui_doortile():
    """A tile of pale wood for a hollow of the door, 1.5 x 1.94."""
    m = Model("ui_doortile"); slab(m, -.75, 0, .75, 1.94, 0, .2, .18, GOLD); slab(m, -.68, .07, .68, 1.87, -.04, .1, .15, (.93, .74, .48)); slab(m, -.56, .32, .56, 1.62, -.08, .1, .14, CREAM_); star(m, (0, -.09, 1.745), (1, 0, 0), (0, 0, 1), .09, GOLD, OAK_D, 6); star(m, (0, -.09, .195), (1, 0, 0), (0, 0, 1), .09, GOLD, OAK_D, 6); return m


def ui_chisel():
    """The carver's chisel, lying slantwise, its edge at the lower left; 3 x 3."""
    m = Model("ui_chisel"); a = Vector((-1.4, 0, .1)); d = Vector((.70, 0, .714)); p = lambda t: tuple(a + d * t); n = Vector((-d.z, 0, d.x)); q = lambda t, w: tuple(a + d * t + n * w)
    m.face([q(0, .02), q(.25, -.19), q(1.25, -.16), q(1.25, .16), q(.25, .19)][::-1], [(.5, .5)] * 5, "white", (.82, .86, .90)); m.face([q(0, .02), q(.25, -.19), q(.42, -.18), q(.30, .19)][::-1], Q4, "white", (.97, .98, 1.0))
    m.pole(p(1.2), p(1.5), .16, .20, strip="white", tint=GOLD, n=12); m.pole(p(1.5), p(3.3), .24, .30, strip="white", tint=(.62, .30, .16), n=14); m.pole(p(3.3), p(3.5), .30, .20, strip="white", tint=GOLD, n=14); return m


WAX = (.74, .13, .11)


def ui_wax(WAX=WAX, name="ui_wax"):
    """A round of red sealing wax with a ragged rim and a smooth cream middle for a letter, 2.4 x 2.4 (it is always read the right way round)."""
    m = Model(name); n = 48; e = lambda k, w=.06: [((1.06 * k + w * math.sin(9 * math.tau * i / n) + w * .5 * math.sin(5 * math.tau * i / n + 1)) * math.cos(math.tau * i / n), 1.2 + (1.06 * k + w * math.sin(9 * math.tau * i / n) + w * .5 * math.sin(5 * math.tau * i / n + 1)) * math.sin(math.tau * i / n)) for i in range(n)]
    flat(m, e(1.03), .05, mul(WAX, .62)); flat(m, e(1.0), 0, WAX); flat(m, [(x - .02, z + .03) for x, z in e(.93, .05)], -.03, mul(WAX, 1.28)); flat(m, e(.88, .045), -.05, WAX); c = lambda r: [(r * math.cos(math.tau * i / n), 1.2 + r * math.sin(math.tau * i / n)) for i in range(n)]; flat(m, c(.80), -.07, mul(WAX, .68)); flat(m, c(.75), -.09, CREAM_); return m


def ui_wax_b(): return ui_wax((.16, .36, .66), "ui_wax_b")
def ui_wax_c(): return ui_wax((.10, .46, .34), "ui_wax_c")
def ui_waxblank_b(): return ui_waxblank((.16, .36, .66), "ui_waxblank_b")
def ui_waxblank_c(): return ui_waxblank((.10, .46, .34), "ui_waxblank_c")


def ui_waxblank(WAX=WAX, name="ui_waxblank"):
    """The same wax before the seal has come down on it."""
    m = Model(name); n = 48; e = lambda k, w=.06: [((1.0 * k + w * math.sin(7 * math.tau * i / n) + w * .6 * math.sin(4 * math.tau * i / n + 2)) * math.cos(math.tau * i / n), 1.2 + (1.0 * k + w * math.sin(7 * math.tau * i / n) + w * .6 * math.sin(4 * math.tau * i / n + 2)) * math.sin(math.tau * i / n)) for i in range(n)]
    flat(m, e(1.03), .05, mul(WAX, .62)); flat(m, e(1.0), 0, WAX); flat(m, [(x - .06, z + .09) for x, z in e(.62, .03)], -.03, mul(WAX, 1.18)); flat(m, [(x * .5 - .22, 1.2 + (z - 1.2) * .28 + .36) for x, z in e(.62, .02)], -.05, mul(WAX, 1.6)); return m


def ui_letter():
    """A shut letter from its back, 9 x 5.6: old paper, the four flaps meet in the middle."""
    m = Model("ui_letter"); P = (.95, .86, .66); slab(m, -4.5, 0, 4.5, 5.6, .05, .1, .14, mul(P, .72)); slab(m, -4.44, .06, 4.44, 5.54, 0, .1, .12, P); c = (0, 2.75)
    for q, k in (([(-4.44, 5.54), (4.44, 5.54), c], 1.05), ([(-4.44, .06), (4.44, .06), c], .97), ([(-4.44, .06), (-4.44, 5.54), c], .90), ([(4.44, .06), (4.44, 5.54), c], .90)): flat(m, q, -.02, mul(P, k))
    for s in (-1, 1):
        for z in (.06, 5.54): m.pole((s * 4.44, -.03, z), (0, -.03, 2.75), .018, strip="white", tint=mul(P, .66), n=4, caps=False)
    return m


def ui_gardenmap():
    """The map that lies in the letter: the garden from above, 8 x 5: the great wheel, water ways, the fountain, flower beds, a bridge."""
    m = Model("ui_gardenmap"); P = (.96, .88, .68); G = (.62, .76, .46); B = (.36, .68, .76); slab(m, -4, 0, 4, 5, .05, .1, .10, mul(P, .74)); slab(m, -3.92, .08, 3.92, 4.92, 0, .1, .08, P)
    for x0, z0, x1, z1 in ((-3.4, .5, -1.6, 1.9), (-3.4, 3.1, -1.6, 4.5), (1.3, .5, 3.4, 1.9), (1.3, 3.1, 3.4, 4.5)): slab(m, x0, z0, x1, z1, -.03, .1, .2, G); [star(m, (x0 + .3 + (x1 - x0 - .6) * (i % 4) / 3, -.05, z0 + .35 + (z1 - z0 - .7) * (i // 4) / 1), (1, 0, 0), (0, 0, 1), .16, ((.94, .40, .60), (.98, .78, .30))[i % 2], (1, 1, .8), 6) for i in range(8)]
    for x0, z0, x1, z1 in ((-3.9, 2.32, 3.9, 2.70), (-1.25, .1, -.87, 4.9), (.70, .1, 1.08, 4.9)): flat(m, [(x0, z0), (x1, z0), (x1, z1), (x0, z1)], -.035, B)
    n = 30; c = lambda r, x=0: [(x + r * math.cos(math.tau * i / n), 2.5 + r * math.sin(math.tau * i / n)) for i in range(n)]; flat(m, c(.72, -.09), -.05, SAND_L); flat(m, c(.58, -.09), -.06, B); star(m, (-.09, -.08, 2.5), (1, 0, 0), (0, 0, 1), .36, (1, 1, 1), B, 8); flat(m, c(.62, 3.1), -.05, OAK_D); flat(m, c(.50, 3.1), -.06, P); [m.pole((3.1, -.08, 2.5), (3.1 + .6 * math.cos(k * math.pi / 4), -.08, 2.5 + .6 * math.sin(k * math.pi / 4)), .05, tint=OAK, n=5, caps=False) for k in range(8)]
    return m


def ui_glass():
    """The magnifying glass from the front, 4 x 4, its handle to the lower right; the lens is open (the game shows what is in it)."""
    m = Model("ui_glass"); n = 40; c = (-.55, 2.55); P = lambda i, r: (c[0] + r * math.cos(math.tau * i / n), 0, c[1] + r * math.sin(math.tau * i / n))
    for i in range(n): m.pole(P(i, 1.26), P(i + 1, 1.26), .13, strip="white", tint=GOLD, n=8); m.pole(P(i, 1.40), P(i + 1, 1.40), .05, strip="white", tint=mul(GOLD, .72), n=6)
    d = Vector((.707, 0, -.707)); a = Vector((c[0], 0, c[1])); m.pole(a + d * 1.38, a + d * 1.75, .16, strip="white", tint=mul(GOLD, .86), n=12); m.pole(a + d * 1.75, a + d * 3.2, .20, .25, strip="white", tint=(.52, .26, .15), n=14); m.pole(a + d * 3.2, a + d * 3.34, .26, .18, strip="white", tint=GOLD, n=14); return m


def ui_sealhead():
    """A seal seen from below at a slant, its face cream for a letter, 2.2 x 3.6, the handle above."""
    m = Model("ui_sealhead"); n = 40; c = lambda r: [(r * math.cos(math.tau * i / n), 1.05 + r * math.sin(math.tau * i / n)) for i in range(n)]; m.lathe((0, .8, 1.7), [(.42, 0), (.30, .20), (.22, .36), (.34, .60), (.38, .90), (.30, 1.20), (.36, 1.45), (.26, 1.72), (0, 1.80)], 20, "white", [GOLD, GOLD, GOLD, (.55, .27, .15), (.60, .30, .17), (.55, .27, .15), (.60, .30, .17), (.55, .27, .15), (.55, .27, .15)])
    flat(m, c(1.05), 0, mul(GOLD, .78)); flat(m, c(.99), -.03, GOLD); flat(m, c(.84), -.05, mul(GOLD, .70)); flat(m, c(.79), -.07, CREAM_); [star(m, (.915 * math.cos(math.tau * i / 16), -.05, 1.05 + .915 * math.sin(math.tau * i / 16)), (1, 0, 0), (0, 0, 1), .06, SAND_L, None, 5) for i in range(16)]; return m


def ui_waterwheel():
    """The great wheel from its side without its paddles, 5.6 across: two rings, eight spokes with a golden shoe at each end."""
    m = Model("ui_waterwheel"); n = 32; P = lambda i, r, y=0: (r * math.cos(math.tau * i / n), y, 2.8 + r * math.sin(math.tau * i / n))
    for i in range(n): m.pole(P(i, 2.2), P(i + 1, 2.2), .17, strip="white", tint=OAK, n=8); m.pole(P(i, 1.35), P(i + 1, 1.35), .11, strip="white", tint=mul(OAK, .86), n=6)
    for k in range(8): a = math.tau * k / 8; d = Vector((math.cos(a), 0, math.sin(a))); c = Vector((0, 0, 2.8)); m.pole(c, c + d * 2.35, .13, strip="white", tint=OAK_D, n=8); m.pole(c + d * 2.28, c + d * 2.62, .20, strip="white", tint=GOLD, n=10)
    m.push((0, -.2, 2.8), rx=math.pi / 2); m.lathe((0, 0, -.1), [(0, 0), (.62, 0), (.66, .10), (.44, .24), (.30, .40), (0, .46)], 22, "white", [GOLD, GOLD, (1, .9, .55), GOLD, OAK_D, OAK_D]); m.pop(); return m


def ui_paddle():
    """A paddle of the wheel: a little trough with a cream field for a letter, 2.2 x 1.7; it always hangs upright."""
    m = Model("ui_paddle"); slab(m, -1.1, 0, 1.1, 1.62, 0, .3, .20, OAK_D); slab(m, -1.02, .08, 1.02, 1.54, -.04, .1, .16, OAK); slab(m, -.82, .22, .82, 1.40, -.09, .1, .16, CREAM_)
    for x in (-.93, .93): m.lathe((x, -.14, .81), [(0, -.09), (.06, -.05), (.08, 0), (.06, .05), (0, .09)], 10, "white", GOLD)
    return m


def ui_canaltile():
    """A piece of a stone channel with a cream field, 2 x 2: all pieces have one form."""
    m = Model("ui_canaltile"); slab(m, -1, 0, 1, 2, 0, .3, .16, mul(SAND_D, .86)); slab(m, -.94, .06, .94, 1.94, -.04, .1, .13, SAND_L); slab(m, -.74, .26, .74, 1.74, -.08, .1, .20, (.40, .70, .78)); slab(m, -.66, .34, .66, 1.66, -.11, .1, .16, CREAM_); return m


def ui_gate():
    """A stone water gate from the front, 3.2 x 3.6, its opening is empty; the wooden board that shuts it is ui_sluice, the sign stands above."""
    m = Model("ui_gate")
    for s in (-1, 1):
        for k in range(4): m.box((s * 1.25, 0, .36 + .72 * k), (.68, .5, .70), "white", mul(SAND, (.94, 1.02, .97, 1.05)[k]), .05)
    m.box((0, 0, 3.02), (3.2, .54, .44), "white", SAND_L, .06); m.box((0, -.05, 3.30), (2.2, .4, .2), "white", TEAL, .04); return m


def ui_sluice():
    """The board of the gate with its handle, 1.9 x 2.7."""
    m = Model("ui_sluice"); [m.box((0, 0, .24 + .46 * k), (1.80, .2, .45), "white", mul(OAK, (.92, 1.04, .97)[k]), .03) for k in range(3)]; [m.box((x, -.12, .70), (.12, .06, 1.40), "white", GOLD, .02) for x in (-.62, .62)]; m.pole((0, 0, 1.36), (0, 0, 2.45), .08, strip="white", tint=GOLD, n=8); m.pole((-.5, 0, 2.5), (.5, 0, 2.5), .11, strip="white", tint=OAK_D, n=10); return m


CLAY = (.86, .46, .28)


def ui_potbig():
    """A great flower pot of burnt clay from the front, 7.4 x 5.2, two bands of turquoise stars; its belly is plain for the shards."""
    m = Model("ui_potbig"); n = 18; W = lambda z: 2.35 + 1.25 * math.sin(math.pi * min(1, .18 + z / 5.6)); L = [(-W(4.6 * i / n), 4.6 * i / n) for i in range(n + 1)]; pts = [(x, z) for x, z in L] + [(-x, z) for x, z in L[::-1]]
    for i in range(n):
        (x0, z0), (x1, z1) = L[i], L[i + 1]; k = 12
        for j in range(k):
            a, b = -1 + 2 * j / k, -1 + 2 * (j + 1) / k; s = lambda q: mul(CLAY, .80 + .28 * math.sqrt(max(0, 1 - (q + .25) ** 2 / 1.7))); m.face([(-x0 * a, 0, z0), (-x0 * b, 0, z0), (-x1 * b, 0, z1), (-x1 * a, 0, z1)], Q4, "white", [s(a), s(b), s(b), s(a)])
    m.box((0, -.08, 4.78), (7.3, .5, .56), "white", mul(CLAY, 1.08), .16); m.box((0, -.05, .10), (4.9, .4, .28), "white", mul(CLAY, .82), .08)
    for z, h in ((.62, .52), (4.02, .52)):
        w = W(z) - .04; flat(m, [(-w, z - h / 2), (w, z - h / 2), (W(z + h / 2) - .02, z + h / 2), (-W(z + h / 2) + .02, z + h / 2)], -.03, TEAL); c = int(w / .42); [star(m, (x * .84, -.07, z), (1, 0, 0), (0, 0, 1), .22, SAND_L, GOLD, 8) for x in range(-c // 2 + 1, c // 2 + 1)]
    return m


def ui_shard():
    """A piece of the pot, always the same form, 2 x 1.6: clay round a cream field, a letter stands whole on it."""
    m = Model("ui_shard"); P = [(-.92, .22), (-.66, 1.50), (-.10, 1.58), (.72, 1.44), (.95, .60), (.60, .08), (-.24, .04)]; flat(m, P, .0, mul(CLAY, .72)); q = lambda k: [(x * k, .80 + (z - .80) * k) for x, z in P]; flat(m, q(.95), -.03, CLAY); flat(m, q(.80), -.06, CREAM_); return m


def ui_bowl():
    """A little bowl for paint, 2 x 1.3; the paint itself is ui_bowlpaint."""
    m = Model("ui_bowl"); n = 28; m.push((0, 0, .1), rx=.42); m.lathe((0, 0, 0), [(0, 0), (.42, 0), (.72, .22), (.92, .56), (.98, .74), (.86, .74), (.80, .60)], n, "white", [SAND, SAND, SAND_L, SAND_L, GOLD, GOLD, SAND_D]); m.pop(); return m


def ui_bowlpaint(): m = Model("ui_bowlpaint"); m.push((0, 0, .1), rx=.42); m.lathe((0, 0, .60), [(0, .05), (.4, .05), (.84, .02)], 28, "white", (1, 1, 1)); m.pop(); return m


def ui_claw(shut=False):
    """A brass claw on its eye, 2.4 x 2.4; the rope is drawn by the game."""
    m = Model("ui_claw_shut" if shut else "ui_claw"); m.lathe((0, 0, 1.55), [(.14, 0), (.34, .06), (.38, .22), (.26, .36), (.20, .50), (.12, .62), (.16, .70), (.10, .82), (0, .84)], 18, "white", [mul(GOLD, .8), GOLD, (1, .9, .55), GOLD, OAK_D, GOLD, GOLD, GOLD])
    for s, y in ((-1, 0), (1, 0), (0, -.3)):
        P = [(0, 1.62), (.62, 1.52), (.98, 1.10), (1.02, .62), (.74, .16)] if not shut else [(0, 1.62), (.56, 1.48), (.80, 1.10), (.76, .72), (.42, .40)]
        if s == 0: P = [(0, 1.60), (0, 1.30), (0, 1.0), (0, .7), (0, .42)]
        for k, ((x0, z0), (x1, z1)) in enumerate(zip(P, P[1:])): m.pole((s * x0, y * (k > 0) - .1, z0), (s * x1, y - .1, z1), .115 - .018 * k, strip="white", tint=mul(GOLD, (1.0, 1.08, .96, .86)[k]), n=10)
        m.lathe((s * P[1][0], y - .12, P[1][1] - .14), [(0, 0), (.13, .05), (.17, .14), (.13, .23), (0, .28)], 10, "white", OAK_D)
    return m


def ui_claw_shut(): return ui_claw(True)


def ui_skiff():
    """The little salvage boat from its side, 5 x 2: a wooden hull, a house with a round window, the drum of the rope below its middle."""
    m = Model("ui_skiff"); H = [(-2.35, 1.02), (-1.95, .34), (-1.2, .12), (1.2, .12), (2.0, .34), (2.45, 1.10)]; flat(m, H, 0, OAK); flat(m, [(-2.22, .84), (-2.12, .66), (2.10, .66), (2.26, .86)], -.03, TEAL); flat(m, [(-2.42, 1.0), (-2.36, .88), (2.40, .94), (2.50, 1.10)], -.05, GOLD)
    slab(m, -1.25, 1.02, .75, 1.86, .1, .2, .16, SAND_L); slab(m, -1.40, 1.76, .92, 1.96, .05, .2, .09, TEAL)
    for x in (-.85, .30): m.push((x, .04, 1.40), rx=math.pi / 2); m.lathe((0, 0, 0), [(.26, 0), (.26, .06), (.19, .08), (0, .08)], 18, "white", [GOLD, GOLD, (.56, .86, .92)]); m.pop()
    m.pole((1.4, 0, 1.0), (1.4, 0, 1.85), .06, strip="white", tint=OAK_D, n=8); m.lathe((1.4, 0, 1.78), [(0, 0), (.13, .06), (.16, .15), (.10, .26), (0, .30)], 10, "white", (1, .80, .36)); m.lathe((0, -.1, -.02), [(0, 0), (.20, 0), (.24, .10), (.20, .20), (0, .20)], 14, "white", GOLD); return m


def ui_fountain():
    """The great fountain from the front, 10.4 x 4.8: a long basin with eight round fields for letters, two bowls above; the water is drawn by the game."""
    m = Model("ui_fountain"); m.lathe((0, 1.0, 1.9), [(1.5, 0.00), (.9, 0.07), (.62, 0.20), (.50, 0.61), (.72, 0.75), (2.35, 0.97), (2.52, 1.06), (2.52, 1.17), (2.30, 1.17), (.44, 1.18), (.30, 1.70), (.44, 1.81), (1.16, 1.97), (1.26, 2.05), (1.26, 2.14), (1.12, 2.14), (.22, 2.14), (.15, 2.45), (.24, 2.54), (.14, 2.68), (0, 2.77)], 34, "white", [SAND_L, SAND, SAND_L, SAND_L, TEAL, GOLD, SAND_L, SAND_L, (.44, .80, .90), SAND_L, SAND_L, TEAL, GOLD, SAND_L, SAND_L, (.44, .80, .90), GOLD, GOLD, GOLD, GOLD])
    slab(m, -5.1, 0, 5.1, .34, .0, .6, .12, SAND_D); slab(m, -4.9, .20, 4.9, 1.98, .05, .5, .16, SAND_L); slab(m, -4.78, .40, 4.78, 1.74, .0, .1, .12, TEAL); slab(m, -5.1, 1.78, 5.1, 2.08, -.05, .7, .13, SAND_L); slab(m, -4.96, 1.98, 4.96, 2.06, -.08, .1, .03, GOLD)
    for i in range(8):
        x = (i - 3.5) * 1.18; m.push((x, -.02, 1.07), rx=math.pi / 2); m.lathe((0, 0, 0), [(.56, 0), (.56, .08), (.49, .11), (.46, .05), (0, .05)], 30, "white", [mul(GOLD, .86), GOLD, mul(OAK_D, .9), mul(OAK_D, .72)]); m.pop()
        if i < 7: star(m, (x + .59, -.06, .56), (1, 0, 0), (0, 0, 1), .11, SAND_L, GOLD, 6); star(m, (x + .59, -.06, 1.58), (1, 0, 0), (0, 0, 1), .11, SAND_L, GOLD, 6)
    return m


def ui_starlamp(): import town_things; return town_things.town_starlamp("ui_starlamp")


def ui_cog():
    """A brass gear with twelve teeth from the front, 3 across, its middle open: the cream field (ui_cogface) does not turn with it."""
    m = Model("ui_cog"); n = 12; P = []
    for i in range(n):
        for a, r in ((-.27, 1.18), (-.17, 1.46), (.17, 1.46), (.27, 1.18)): t = math.tau * (i + a) / n; P.append((r * math.cos(t), 1.5 + r * math.sin(t)))
    for k, (x0, z0) in enumerate(P): x1, z1 = P[(k + 1) % len(P)]; m.face([(0, 0, 1.5), (x0, 0, z0), (x1, 0, z1)][::-1], Q4[:3], "white", GOLD); m.face([(x0, 0, z0), (x1, 0, z1), (x1, .3, z1), (x0, .3, z0)], Q4, "white", mul(GOLD, .74), True)
    m.push((0, 0, 1.5), rx=math.pi / 2); m.lathe((0, 0, 0), [(1.10, 0), (1.06, .05), (.98, .02), (0, .02)], 40, "white", [(1, .92, .6), mul(GOLD, .8), mul(GOLD, .9)]); m.pop(); [star(m, (1.02 * math.cos(math.tau * (i + .5) / 6), -.07, 1.5 + 1.02 * math.sin(math.tau * (i + .5) / 6)), (1, 0, 0), (0, 0, 1), .07, OAK_D, None, 6) for i in range(6)]; return m


def ui_cogface(): m = Model("ui_cogface"); m.push((0, 0, 1), rx=math.pi / 2); m.lathe((0, 0, 0), [(.96, 0), (.96, .06), (.88, .09), (.86, .05), (0, .05)], 40, "white", [TEAL, TEAL, GOLD, CREAM_]); m.pop(); return m


def ui_cogboard():
    """The wooden front of the machine, 10.4 x 4.7: a carved frame, a dark field in it for the gears."""
    m = Model("ui_cogboard"); slab(m, -5.2, 0, 5.2, 4.7, .1, .4, .3, OAK_D); slab(m, -5.1, .10, 5.1, 4.6, .05, .1, .26, OAK); slab(m, -4.72, .46, 4.72, 4.24, .0, .1, .2, GOLD); slab(m, -4.64, .54, 4.64, 4.16, -.02, .1, .18, mul(OAK_D, .62))
    for i in range(17): x = -4.8 + .6 * i; [star(m, (x, -.03, z), (1, 0, 0), (0, 0, 1), .11, SAND_L, GOLD, 8) for z in (.28, 4.42)]
    return m


def ui_tube():
    """A glass pipe between two brass feet, 1.8 x 4; its middle is empty, the water stands behind it."""
    m = Model("ui_tube"); [m.box((0, 0, z), (1.76, .5, .30), "white", GOLD, .07) for z in (.17, 3.83)]; [m.box((0, -.05, z), (1.54, .5, .16), "white", mul(GOLD, .82), .05) for z in (.40, 3.60)]
    for x, w, c in ((-.68, .07, (.70, .88, .94)), (.68, .07, (.62, .82, .90)), (-.46, .10, (.97, 1, 1))): m.box((x, 0, 2.0 if w < .1 else 2.35), (w, .05, 3.1 if w < .1 else 1.7), "white", c, .02)
    return m


def ui_valve():
    """A brass hand wheel from the front, 2 across."""
    m = Model("ui_valve"); n = 30; P = lambda i, r: (r * math.cos(math.tau * i / n), 0, 1 + r * math.sin(math.tau * i / n)); [m.pole(P(i, .84), P(i + 1, .84), .12, strip="white", tint=GOLD, n=8) for i in range(n)]
    for k in range(5): a = math.tau * k / 5 + .3; m.pole((0, 0, 1), (.8 * math.cos(a), 0, 1 + .8 * math.sin(a)), .08, strip="white", tint=mul(GOLD, .9), n=8)
    m.push((0, -.1, 1), rx=math.pi / 2); m.lathe((0, 0, 0), [(.26, 0), (.26, .06), (.16, .14), (0, .16)], 18, "white", [TEAL, TEAL, GOLD]); m.pop(); return m


def ring_(m, c, r0, r1, y0, y1, tint, n=64):
    """A flat ring in front, its face at y0, its inner side seen a little."""
    P = lambda i, r, y: (c[0] + r * math.cos(math.tau * i / n), y, c[1] + r * math.sin(math.tau * i / n))
    for i in range(n): m.face([P(i, r0, y0), P(i, r1, y0), P(i + 1, r1, y0), P(i + 1, r0, y0)], Q4, "white", [mul(tint, .92), tint, tint, mul(tint, .92)])


def ui_scope():
    """The round eye of the sky tube, 4 across, 3 of it open: rings of brass and turquoise with stars."""
    m = Model("ui_scope"); c = (0, 2); ring_(m, c, 1.50, 2.0, .1, .2, mul(GOLD, .70)); ring_(m, c, 1.88, 1.98, 0, .1, GOLD); ring_(m, c, 1.62, 1.88, .02, .1, TEAL); ring_(m, c, 1.54, 1.62, 0, .1, GOLD); ring_(m, c, 1.50, 1.54, .01, .1, OAK_D)
    for i in range(24): t = math.tau * i / 24; star(m, (1.75 * math.cos(t), -.02, 2 + 1.75 * math.sin(t)), (1, 0, 0), (0, 0, 1), .095 if i % 2 else .06, SAND_L, GOLD, 8)
    return m


def ui_skymap():
    """The round map of the sky, 4 across: a golden ring with stars, its field dark and empty, eight golden rays."""
    m = Model("ui_skymap"); c = (0, 2); ring_(m, c, 0, 1.62, .1, .2, (.30, .22, .18)); ring_(m, c, 1.62, 2.0, .05, .1, mul(GOLD, .74)); ring_(m, c, 1.92, 1.99, 0, .1, GOLD); ring_(m, c, 1.66, 1.92, .02, .1, NIGHT); ring_(m, c, 1.60, 1.66, 0, .1, GOLD)
    for i in range(16): t = math.tau * (i + .5) / 16; star(m, (1.79 * math.cos(t), -.02, 2 + 1.79 * math.sin(t)), (1, 0, 0), (0, 0, 1), .10 if i % 2 else .06, (1, .88, .5), GOLD, 5)
    for i in range(8): t = math.tau * i / 8; m.pole((0, .06, 2), (1.62 * math.cos(t), .06, 2 + 1.62 * math.sin(t)), .018, strip="white", tint=mul(GOLD, .8), n=5)
    return m


def ui_skyslice():
    """An eighth of the map with its point down, 1.4 x 1.7: night blue, a golden rim, five stars joined (no sign of anything)."""
    m = Model("ui_skyslice"); n = 10; A = math.pi / 8; q = lambda r, k: [(0, .04 + (1.62 - r) * .9)] + [(r * math.sin(-A * k + 2 * A * k * i / n), .02 + r * math.cos(-A * k + 2 * A * k * i / n)) for i in range(n + 1)]
    flat(m, q(1.62, 1.0), .05, GOLD); flat(m, q(1.56, .92), .0, NIGHT); S = [(-.34, 1.36), (-.05, 1.44), (.30, 1.30), (.10, 1.12), (-.16, 1.10)]
    for a, b in zip(S, S[1:]): m.pole((a[0], -.02, a[1]), (b[0], -.02, b[1]), .010, strip="white", tint=(.86, .80, .56), n=4)
    [star(m, (x, -.05, z), (1, 0, 0), (0, 0, 1), .07, (1, .90, .55), None, 5) for x, z in S]; return m


def ui_orbbase():
    """The brass foot of a glass ball from the front, 2.2 x 1: two steps, turquoise with stars between."""
    m = Model("ui_orbbase"); m.push((0, 0, 0), rx=.16); m.lathe((0, 0, 0), [(1.05, 0), (1.05, .12), (.90, .18), (.82, .22), (.82, .58), (.92, .62), (.96, .74), (.70, .84), (0, .80)], 30, "white", [GOLD, mul(GOLD, .9), GOLD, TEAL, GOLD, GOLD, (1, .92, .6), mul(GOLD, .8)])
    for i in range(16): t = math.tau * i / 16; star(m, (.83 * math.cos(t), .83 * math.sin(t), .40), (-math.sin(t), math.cos(t), 0), (0, 0, 1), .12, SAND_L, GOLD, 8)
    m.pop(); return m


def ui_ring():
    """A golden ring to fly through, 3 across, four turquoise stones on it."""
    m = Model("ui_ring"); c = (0, 1.5); ring_(m, c, 1.12, 1.42, .1, .2, mul(GOLD, .72)); ring_(m, c, 1.17, 1.38, 0, .1, GOLD); ring_(m, c, 1.25, 1.31, -.03, .1, (1, .94, .66))
    for i in range(4): t = math.tau * i / 4 + math.pi / 2; m.push((1.275 * math.cos(t), -.05, 1.5 + 1.275 * math.sin(t)), rx=math.pi / 2); m.lathe((0, 0, 0), [(.20, 0), (.20, .05), (.14, .07), (.08, .13), (0, .14)], 14, "white", [GOLD, GOLD, TEAL, TEAL_L]); m.pop()
    return m


def ui_skyframe():
    """A golden frame for a picture of the sky, 10.4 x 4.7; it is open inside."""
    m = Model("ui_skyframe"); W, H, T = 5.2, 4.7, .34
    for (x0, z0, x1, z1) in ((-W, 0, W, T), (-W, H - T, W, H), (-W, 0, -W + T, H), (W - T, 0, W, H)): slab(m, x0, z0, x1, z1, .05, .3, .12, mul(GOLD, .84)); slab(m, x0 + .07, z0 + .07, x1 - .07, z1 - .07, .0, .1, .09, GOLD); slab(m, x0 + .13, z0 + .13, x1 - .13, z1 - .13, -.03, .1, .03, TEAL)
    for x in (-W + .17, W - .17):
        for z in (.17, H - .17): star(m, (x, -.12, z), (1, 0, 0), (0, 0, 1), .26, SAND_L, GOLD, 8)
    for i in range(1, 16): x = -W + i * 2 * W / 16; [star(m, (x, -.06, z), (1, 0, 0), (0, 0, 1), .09, SAND_L, GOLD, 8) for z in (.17, H - .17)]
    return m


def ui_moon():
    """A crescent, 2 x 2, soft at its back."""
    m = Model("ui_moon"); n = 26; o = [(1 + .92 * math.cos(t), 1 + .92 * math.sin(t)) for t in (.62 + (math.tau - 1.24) * i / n for i in range(n + 1))]; a = o[0]; b = o[-1]; q = [(1.42 + .72 * math.cos(t), 1 + .72 * math.sin(t)) for t in (.83 + (math.tau - 1.66) * i / n for i in range(n + 1))]
    for i in range(n): c = lambda k: mix((1, .90, .56), (1, .97, .80), k / n); m.face([(o[i][0] - 1, 0, o[i][1]), (o[i + 1][0] - 1, 0, o[i + 1][1]), (q[i + 1][0] - 1, 0, q[i + 1][1]), (q[i][0] - 1, 0, q[i][1])][::-1], Q4, "white", [c(i), c(i + 1), mul(c(i + 1), .92), mul(c(i), .92)])
    return m


def ui_hills():
    """Far blue mountains with white tops, 5 x 1.8."""
    m = Model("ui_hills")
    for x, w, h, c, y in ((-1.4, 2.1, 1.35, (.34, .44, .74), .2), (1.5, 1.9, 1.2, (.32, .42, .72), .2), (.1, 2.3, 1.75, (.42, .54, .84), 0)):
        flat(m, [(x - w / 2, 0), (x + w / 2, 0), (x, h)], y, c); flat(m, [(x, 0), (x + w / 2, 0), (x, h)], y - .02, mul(c, .78)); k = .30; flat(m, [(x - w / 2 * k, h * (1 - k)), (x - w * .06, h * (1 - k * 1.22)), (x + w * .02, h * (1 - k * .9)), (x + w * .09, h * (1 - k * 1.2)), (x + w / 2 * k, h * (1 - k)), (x, h)], y - .05, (.94, .97, 1))
    return m


def ui_streak():
    """A shooting star, 3 x 1.4: a star and its tail of light."""
    m = Model("ui_streak")
    for k, c in ((1.0, (.62, .74, 1.0)), (.6, (.84, .90, 1.0)), (.28, (1, .98, .86))): flat(m, [(1.42, 1.32), (-.82 + .22 * k, .26 + .30 * k), (-.86 - .16 * k, .30 - .22 * k)], .1 - .05 * k, c)
    star(m, (-.92, -.10, .44), (1, 0, 0), (0, 0, 1), .44, (1, .86, .36), (1, .96, .7), 5); return m


def ui_moonball(): import town_things; return town_things.town_moonball("ui_moonball")


def ui_mirror():
    """A round mirror in a brass frame without its stand, 2 x 2 (it turns in the game): pale glass with a slanting light."""
    m = Model("ui_mirror"); c = (0, 1); ring_(m, c, .80, .98, .05, .1, mul(GOLD, .75)); ring_(m, c, .84, .95, 0, .1, GOLD); ring_(m, c, 0, .82, .03, .1, (.62, .80, .90)); flat(m, [(-.52, .62), (-.30, .42), (.52, 1.36), (.32, 1.58)], .01, (.86, .95, 1)); flat(m, [(-.62, .82), (-.56, .72), (.22, 1.64), (.10, 1.70)], .01, (.80, .92, .98))
    for i in range(8): t = math.tau * i / 8; star(m, (.895 * math.cos(t), -.03, 1 + .895 * math.sin(t)), (1, 0, 0), (0, 0, 1), .06, SAND_L, None, 6)
    return m


def ui_mirrorstand():
    """The foot and the fork of the mirror, 2.2 x 2.2."""
    m = Model("ui_mirrorstand"); n = 16; P = lambda i: (1.02 * math.cos(math.pi + math.pi * i / n), .2, 1.18 + 1.02 * math.sin(math.pi + math.pi * i / n)); [m.pole(P(i), P(i + 1), .05, strip="white", tint=GOLD, n=7) for i in range(n)]; m.push((0, 0, 0), rx=.12); m.lathe((0, 0, 0), [(.62, 0), (.62, .07), (.44, .11), (.14, .14), (.10, .24)], 22, "white", [GOLD, mul(GOLD, .86), GOLD, GOLD]); m.pop(); return m


def ui_brush():
    """A soft brush, its hair down to the left, 2 x 2."""
    m = Model("ui_brush"); m.push((.30, 0, .72), ry=.62); m.lathe((0, 0, -.72), [(.02, 0), (.30, .06), (.34, .34), (.24, .62), (.25, .64), (.27, .86), (.20, .92), (.11, 1.0), (.10, 1.5), (.13, 1.7), (.08, 1.8), (0, 1.82)], 16, "white", [(1, .95, .82), (1, .96, .86), (.94, .86, .70), GOLD, GOLD, GOLD, OAK_D, OAK, OAK, OAK, OAK]); m.pop(); return m


def ui_dial():
    """The great dial of the sky machine, 6.6 across: an outer ring of brass for the plates, a dark one, an inner ring; it turns, the plates stay upright (they are the game's)."""
    m = Model("ui_dial"); c = (0, 3.3); ring_(m, c, 0, 3.3, .3, .4, mul(OAK_D, .8)); ring_(m, c, 2.02, 3.24, .10, .2, mul(GOLD, .80)); ring_(m, c, 3.12, 3.24, 0, .1, GOLD); ring_(m, c, 2.02, 2.14, 0, .1, GOLD); ring_(m, c, 1.34, 1.86, .10, .2, NIGHT); ring_(m, c, 1.78, 1.86, 0, .1, GOLD); ring_(m, c, 1.34, 1.42, 0, .1, GOLD)
    for i in range(8): t = math.tau * (i + .5) / 8; star(m, (2.63 * math.cos(t), .02, 3.3 + 2.63 * math.sin(t)), (1, 0, 0), (0, 0, 1), .24, SAND_L, OAK_D, 8)
    return m


def ui_pointer():
    """The golden hand over the dial, 1.2 x 1.1: it points down."""
    m = Model("ui_pointer"); flat(m, [(-.52, 1.02), (.52, 1.02), (.44, .74), (0, .04), (-.44, .74)], .05, mul(GOLD, .72)); flat(m, [(-.44, .96), (.44, .96), (.36, .74), (0, .16), (-.36, .74)], 0, GOLD); star(m, (0, -.03, .70), (1, 0, 0), (0, 0, 1), .22, TEAL, SAND_L, 8); return m


def ui_domeframe():
    """The ribs of the dome as a half round, 10.4 x 5.2: nine golden ribs, an outer ring with stars; the eight fields are empty."""
    m = Model("ui_domeframe"); n = 60; R = 4.9; P = lambda r, i, k=n: (r * math.cos(math.pi * i / k), .1 + r * math.sin(math.pi * i / k))
    for (r0, r1, y, c) in ((4.86, 5.14, .05, mul(GOLD, .76)), (4.92, 5.10, .02, TEAL), (4.84, 4.92, 0, GOLD), (5.08, 5.16, 0, GOLD), (0, .72, .02, mul(GOLD, .8)), (0, .60, 0, NIGHT)):
        for i in range(n): a, b, d, e = P(r0, i), P(r1, i), P(r1, i + 1), P(r0, i + 1); flat(m, [a, b, d, e] if r0 else [(0, .1), b, d], y, c)
    for i in range(9): a, b = P(.66, i, 8), P(4.88, i, 8); m.pole((a[0], .02, a[1]), (b[0], .02, b[1]), .045, strip="white", tint=GOLD, n=7)
    for i in range(24): x, z = P(5.01, i + .5, 24); star(m, (x, -.02, z), (1, 0, 0), (0, 0, 1), .08, SAND_L, GOLD, 8)
    star(m, (0, -.03, .38), (1, 0, 0), (0, 0, 1), .22, (1, .88, .5), GOLD, 8); return m


def ui_bluelamp(): import town_things; return town_things.town_bluelamp("ui_bluelamp")


def ui_drawer():
    """The front of a drawer, 2.9 x 1.65: carved wood, a brass plate with a keyhole."""
    m = Model("ui_drawer"); slab(m, -1.45, 0, 1.45, 1.65, .05, .3, .10, OAK_D); slab(m, -1.38, .07, 1.38, 1.58, .0, .1, .08, OAK); slab(m, -1.20, .24, 1.20, 1.41, -.03, .1, .06, mul(OAK, .84))
    for s in (-1, 1): star(m, (s * .86, -.05, .83), (1, 0, 0), (0, 0, 1), .30, TEAL, GOLD, 8); star(m, (s * .86, -.06, .83), (1, 0, 0), (0, 0, 1), .15, SAND_L, GOLD, 8)
    m.push((0, -.05, .83), rx=math.pi / 2); m.lathe((0, 0, 0), [(.44, 0), (.44, .05), (.36, .09), (0, .09)], 24, "white", [mul(GOLD, .8), GOLD, (1, .90, .56)]); m.pop(); flat(m, [(.11 * math.cos(math.tau * i / 16), .92 + .11 * math.sin(math.tau * i / 16)) for i in range(16)], -.17, OAK_D); flat(m, [(-.05, .90), (.05, .90), (.10, .60), (-.10, .60)], -.17, OAK_D); return m


def ui_drawer_open():
    """The same drawer pulled out, seen a little from above: its dark inside and the edge of its front below, 2.9 x 1.65."""
    m = Model("ui_drawer_open"); slab(m, -1.45, 0, 1.45, 1.65, .1, .2, .10, mul(OAK_D, .5)); flat(m, [(-1.30, .30), (1.30, .30), (1.16, 1.50), (-1.16, 1.50)], .04, (.34, .14, .30)); slab(m, -1.42, .02, 1.42, .40, .0, .1, .08, OAK); [star(m, (x, -.03, .21), (1, 0, 0), (0, 0, 1), .10, TEAL, GOLD, 8) for x in (-1.0, -.5, 0, .5, 1.0)]; return m


def ui_keyplate():
    """A key with a round cream plate as its handle, 1.4 x 2.5; the letter stands on the plate."""
    m = Model("ui_keyplate"); c = (0, 1.80); ring_(m, c, .56, .69, .0, .1, GOLD); ring_(m, c, .52, .57, -.02, .1, TEAL); ring_(m, c, 0, .54, .01, .1, CREAM_); m.lathe((0, 0, 2.44), [(0, 0), (.10, .02), (.06, .06), (0, .07)], 8, "white", GOLD); m.lathe((0, 0, .02), [(0, 0), (.10, .02), (.10, .98), (.17, 1.0), (.17, 1.09), (.0, 1.1)], 12, "white", [GOLD, GOLD, GOLD, (1, .9, .55), GOLD])
    for z, w in ((.10, .42), (.34, .34)): m.box((w / 2, 0, z + .05), (w, .14, .14), "white", mul(GOLD, .94), .02)
    return m


def ui_floors():
    """Three floors of the library cut open, 5.8 x 6.6: shelves of books in arches, carved galleries, lamps; a place on each floor stays free for new books."""
    m = Model("ui_floors"); rnd = random.Random(8); slab(m, -2.9, 0, 2.9, 6.6, .4, .2, .08, SAND)
    for k in range(3):
        z = .16 + 2.12 * k; m.box((0, .25, z + 1.0), (5.5, .1, 1.9), "white", (.50, .33, .20), 0); m.box((0, .0, z + .02), (5.8, .5, .16), "white", GOLD, .02)
        for r in range(2): m.box((0, .12, z + .62 + .66 * r), (5.4, .2, .06), "wood", OAK, 0); books(m, -2.6, (.75 if r == 0 else 2.6), .04, z + .65 + .66 * r, .50, rnd)
        for x in (-2.75, 0, 2.75): m.box((x, .0, z + 1.0), (.20, .3, 1.95), "white", SAND_L, .03); star(m, (x, -.17, z + 1.72), (1, 0, 0), (0, 0, 1), .13, TEAL, GOLD, 8)
        m.box((0, -.16, z + .44), (5.8, .08, .09), "wood", mul(OAK, 1.1), .02); [m.pole((-2.7 + .3 * i, -.14, z + .08), (-2.7 + .3 * i, -.14, z + .42), .03, strip="white", tint=OAK_D, n=5) for i in range(19)]
    slab(m, -2.9, 6.36, 2.9, 6.6, -.1, .3, .05, TEAL); return m


def ui_cage():
    """The cage of the book lift, 1.6 x 1.9: a brass floor and roof on four rods, open in front."""
    m = Model("ui_cage"); m.box((0, 0, .10), (1.56, .5, .16), "white", GOLD, .04); m.box((0, 0, .22), (1.36, .4, .10), "white", TEAL, .02); m.lathe((0, 0, 1.52), [(.76, 0), (.76, .08), (.60, .20), (.26, .30), (.10, .36), (.10, .42), (0, .42)], 24, "white", [GOLD, mul(GOLD, .9), GOLD, TEAL, GOLD, GOLD])
    for x in (-.70, .70): m.pole((x, 0, .16), (x, 0, 1.56), .04, strip="white", tint=GOLD, n=7)
    m.box((0, .2, .88), (1.36, .03, 1.3), "white", (.32, .22, .18), 0); return m


def ui_drum():
    """One wooden drum of the lock from the front, 2.1 x 3.5: it bends away above and below, brass rims at its sides, a cream field in the middle is the game's."""
    m = Model("ui_drum"); n = 16
    for i in range(n): a, b = -math.pi / 2 + math.pi * i / n, -math.pi / 2 + math.pi * (i + 1) / n; z0, z1 = 1.75 + 1.72 * math.sin(a), 1.75 + 1.72 * math.sin(b); s = lambda q: mul(OAK, .42 + .68 * math.cos(q)); m.face([(-.92, 0, z0), (.92, 0, z0), (.92, 0, z1), (-.92, 0, z1)], Q4, "white", [s(a), s(a), s(b), s(b)]); [m.face([(x - .11, -.03, z0), (x + .11, -.03, z0), (x + .11, -.03, z1), (x - .11, -.03, z1)], Q4, "white", [mul(GOLD, .5 + .6 * math.cos(a))] * 2 + [mul(GOLD, .5 + .6 * math.cos(b))] * 2) for x in (-.94, .94)]
    return m


def ui_bolt():
    """A brass bolt with a round knob, 1.9 x .5."""
    m = Model("ui_bolt"); m.push((-.85, 0, .25), ry=math.pi / 2); m.lathe((0, 0, 0), [(0, 0), (.15, .02), (.17, .08), (.17, 1.45), (.21, 1.47), (.21, 1.55), (.14, 1.57), (.22, 1.66), (.12, 1.75), (0, 1.76)], 16, "white", [GOLD, GOLD, GOLD, OAK_D, (1, .9, .55), GOLD, GOLD, GOLD, GOLD]); m.pop(); return m


def ui_desk():
    """The hidden table behind the shelf, 6 x 4: a niche with a pointed arch, a writing desk with an open map and a lit lamp, scrolls."""
    m = Model("ui_desk"); slab(m, -3, 0, 3, 4, .6, .2, .05, (.36, .24, .20)); a = arch(0, 4.6, .3, 3.4, 12); flat(m, a, .5, (.16, .34, .40)); m.push((0, .45, 0)); m.frame((-3, 0), (3, 0), [(p + 3, q) for p, q in a], .16, .12, GOLD, "white"); m.pop(); [star(m, (x, .44, z), (1, 0, 0), (0, 0, 1), r, (.24, .48, .54), GOLD, 8) for x, z, r in ((0, 2.9, .30), (-1.2, 2.4, .22), (1.2, 2.4, .22))]
    m.box((0, 0, 1.18), (3.9, .8, .14), "wood", mul(OAK, 1.1), .03); [m.box((x, 0, .56), (.9, .6, 1.1), "wood", OAK, .03) for x in (-1.4, 1.4)]; [m.lathe((x, -.34, z), [(0, 0), (.05, .03), (0, .06)], 8, "white", GOLD) for x in (-1.4, 1.4) for z in (.35, .75)]
    m.push((-.1, -.1, 1.27), rx=-.55); m.box((0, .5, 0), (1.9, 1.1, .03), "white", (1.0, .93, .74), 0); [m.pole((-.7 + .28 * i, .3 + .12 * math.sin(i * 1.9), .03), (-.42 + .28 * i, .3 + .12 * math.sin(i * 1.9 + 1.9), .03), .022, strip="white", tint=(.80, .30, .24), n=4) for i in range(5)]; m.pop()
    m.lathe((1.5, 0, 1.25), [(.20, 0), (.20, .06), (.08, .10), (.08, .18), (.24, .28), (.24, .62), (.10, .78), (0, .84)], 12, "white", [GOLD, GOLD, GOLD, GOLD, (1, .86, .48), GOLD, GOLD]); [m.pole((-1.62 + .16 * i, 0, 1.25), (-1.70 + .20 * i, 0, 1.95 + .1 * (i % 2)), .08, strip="white", tint=(1, .94, .76), n=9) for i in range(3)]; return m


PAPER = (1.0, .96, .84)


PALS = [(.98, .80, .26), (.38, .66, .96), (.72, .50, .90), (.46, .80, .40), (.98, .60, .30), (.98, .52, .66)]


def pal(c, name):
    """A roll of coloured paper with a friendly face and little arms, 1.8 x 2.5; on its belly a wide cream field for its letter. Each of the six wears something else."""
    m = Model(name); r = .64; h = 2.10; m.push((0, 0, .06)); m.lathe((0, 0, 0), [(r, 0), (r * 1.04, .08), (r, .14), (r, h - .20), (r * 1.07, h - .10), (r * 1.04, h), (r * .80, h), (r * .78, h - .08), (r * .52, h - .06), (r * .50, h), (r * .28, h), (0, h - .06)], 28, "white", [GOLD, GOLD, c, mul(c, 1.06), mul(c, 1.12), mul(c, .7), PAPER, mul(c, 1.05), mul(c, 1.12), mul(c, .7), c])
    oval = lambda x, z, w, k, y: [(x + w * math.cos(math.tau * j / 16), y, z + k * math.sin(math.tau * j / 16)) for j in range(16)]; face = lambda x, z, w, k, y, tint: m.face(oval(x, z, w, k, y), [(.5, .5)] * 16, "white", tint); Y = -r - .02
    slab(m, -.58, .13, .58, 1.13, Y - .02, .1, .18, GOLD); slab(m, -.53, .18, .53, 1.08, Y - .05, .1, .15, CREAM_)
    for s in (-1, 1):
        face(s * .21, 1.60, .125, .160, Y, (1, 1, 1)); face(s * .19, 1.59, .080, .115, Y - .01, (.12, .08, .08)); face(s * .17, 1.64, .030, .036, Y - .02, (1, 1, 1)); face(s * .42, 1.38, .090, .055, Y, mix(c, (1, .35, .40), .6))
        m.pole((s * r * .94, -.1, 1.00), (s * (r + .13), -.2, 1.20), .05, strip="white", tint=mul(c, .84), n=7); m.lathe((s * (r + .13), -.2, 1.16), [(0, 0), (.08, .05), (.09, .12), (0, .20)], 9, "white", (1, 1, 1))
    n = 10; [m.pole((-.13 + .26 * j / n, Y, 1.36 - .07 * math.sin(math.pi * j / n)), (-.13 + .26 * (j + 1) / n, Y, 1.36 - .07 * math.sin(math.pi * (j + 1) / n)), .020, strip="white", tint=(.40, .12, .12), n=5) for j in range(n)]
    k = PALS.index(c); q = (0, 0, h - .04)
    if k == 0: m.lathe(q, [(.34, 0), (.34, .12), (.0, .12)], 14, "white", [mul(GOLD, .9), GOLD]); [m.lathe((.30 * math.cos(math.tau * j / 7), .30 * math.sin(math.tau * j / 7), h + .06), [(.09, 0), (0, .24)], 8, "white", GOLD) for j in range(7)]          # a crown
    if k == 1: m.lathe(q, [(.46, 0), (.44, .10), (.30, .24), (0, .30)], 18, "white", [(.95, .97, 1), (.16, .38, .74), (.16, .38, .74)])                                       # a round cap
    if k == 2: m.lathe(q, [(.52, 0), (.52, .05), (.26, .07), (.04, .40), (0, .41)], 18, "white", [GOLD, (.44, .26, .66), (.44, .26, .66), GOLD])                                   # a pointed hat
    if k == 3: m.pole(q, (0, 0, h + .20), .035, strip="white", tint=(.30, .52, .22), n=7); [m.face([(0, -.05, h + .16), (s * .16, -.06, h + .33), (s * .40, -.05, h + .34), (s * .22, -.06, h + .17)], Q4, "white", (.36, .74, .26)) for s in (-1, 1)]     # two leaves
    if k == 4: m.lathe(q, [(.40, 0), (.42, .08), (.36, .16), (.20, .22), (0, .24)], 16, "white", [(1, .95, .84), (1, .95, .84), (.86, .32, .20), (.86, .32, .20)]); m.lathe((0, 0, h + .16), [(0, 0), (.11, .08), (.10, .18), (0, .24)], 10, "white", (1, .97, .88))    # a woolly cap
    if k == 5: [m.lathe((.24 * math.cos(math.tau * j / 6), -.12, h + .16 + .16 * math.sin(math.tau * j / 6)), [(0, -.10), (.12, -.04), (.12, .04), (0, .10)], 9, "white", (1, .96, .98)) for j in range(6)]; m.lathe((0, -.22, h + .16), [(0, -.09), (.10, -.03), (.10, .03), (0, .09)], 9, "white", GOLD)     # a flower
    m.pop(); return m


def ui_pal_a(): return pal(PALS[0], "ui_pal_a")
def ui_pal_b(): return pal(PALS[1], "ui_pal_b")
def ui_pal_c(): return pal(PALS[2], "ui_pal_c")
def ui_pal_d(): return pal(PALS[3], "ui_pal_d")
def ui_pal_e(): return pal(PALS[4], "ui_pal_e")
def ui_pal_f(): return pal(PALS[5], "ui_pal_f")


def ui_arm():
    """A little arm with a white glove that points to the right, 2.0 x .9: two of them hold hands."""
    m = Model("ui_arm"); m.pole((-1.0, 0, .45), (.36, 0, .45), .16, strip="white", tint=(.30, .70, .66), n=12); m.push((.24, 0, .45), ry=math.pi / 2); m.lathe((0, 0, 0), [(.17, 0), (.23, .02), (.23, .14), (.17, .16)], 14, "white", GOLD); m.pop()
    m.push((.40, 0, .45), ry=math.pi / 2); m.lathe((0, 0, 0), [(.12, 0), (.24, .10), (.27, .26), (.22, .42), (.10, .50), (0, .52)], 16, "white", (1, 1, 1)); m.pop(); m.push((.56, -.12, .62), ry=.7); m.lathe((0, 0, 0), [(.09, -.06), (.09, .12), (0, .20)], 10, "white", (1, 1, 1)); m.pop(); return m


def ui_clock():
    """The great clock of the library, 6.6 x 7.2: a turquoise front with golden pillars, a round face whose eight fields are empty, a drawer below."""
    m = Model("ui_clock"); slab(m, -3.3, 0, 3.3, 6.5, .5, .4, .5, OAK_D); slab(m, -3.2, .1, 3.2, 6.4, .42, .1, .46, TEAL)
    for s in (-1, 1): m.lathe((s * 2.98, .1, .1), [(.24, 0), (.24, .2), (.16, .3), (.16, 5.7), (.24, 5.8), (.24, 6.0), (.10, 6.2), (0, 6.5)], 12, "white", [GOLD, GOLD, GOLD, mul(GOLD, 1.05), GOLD, GOLD, GOLD]); [star(m, (s * 2.35, .38, z), (1, 0, 0), (0, 0, 1), .30, SAND_L, GOLD, 8) for z in (1.35, 6.0)]
    c = (0, 3.78); ring_(m, c, 0, 2.62, .30, .1, (.96, .90, .76)); ring_(m, c, 2.44, 2.66, .22, .1, GOLD); ring_(m, c, 1.08, 1.20, .24, .1, GOLD); ring_(m, c, 0, 1.08, .26, .1, TEAL); star(m, (0, .22, 3.78), (1, 0, 0), (0, 0, 1), .98, TEAL_L, GOLD, 8); star(m, (0, .20, 3.78), (1, 0, 0), (0, 0, 1), .58, GOLD, TEAL, 8)
    slab(m, -1.7, .18, 1.7, .98, .30, .1, .10, OAK); [star(m, (x, .26, .58), (1, 0, 0), (0, 0, 1), .22, GOLD, TEAL, 8) for x in (-1.2, -.6, .6, 1.2)]; m.lathe((0, .22, .48), [(0, 0), (.11, .05), (.11, .15), (0, .20)], 10, "white", GOLD); m.lathe((0, .3, 6.46), [(.5, 0), (.36, .16), (.12, .30), (.16, .44), (0, .74)], 12, "white", [GOLD, TEAL, GOLD, GOLD]); return m


def ui_clockhand():
    """The hand of the clock, .7 x 2.6, its axle at .35 from below; it points up."""
    m = Model("ui_clockhand"); flat(m, [(-.10, .35), (-.20, 1.55), (0, 2.55), (.20, 1.55), (.10, .35)], .02, mul(GOLD, .72)); flat(m, [(-.06, .35), (-.13, 1.55), (0, 2.38), (.13, 1.55), (.06, .35)], 0, (1, .84, .36)); m.push((0, 0, .35), rx=math.pi / 2); m.lathe((0, 0, 0), [(.33, 0), (.33, .05), (.22, .12), (0, .14)], 20, "white", [GOLD, GOLD, (1, .92, .6)]); m.pop(); return m


def ui_curtain():
    """A turquoise curtain on a golden pole, 2.6 x 3.2."""
    m = Model("ui_curtain"); n = 26; W = 1.2
    for i in range(n): x0, x1 = -W + 2 * W * i / n, -W + 2 * W * (i + 1) / n; s = lambda x: mul(TEAL, .78 + .30 * (.5 + .5 * math.sin(x * 11))); z = lambda x: .08 + .06 * math.sin(x * 5); m.face([(x0, 0, z(x0)), (x1, 0, z(x1)), (x1, 0, 2.95), (x0, 0, 2.95)], Q4, "white", [s(x0), s(x1), s(x1), s(x0)]); m.face([(x0, -.01, z(x0) + .14), (x1, -.01, z(x1) + .14), (x1, -.01, z(x1) + .24), (x0, -.01, z(x0) + .24)], Q4, "white", GOLD)
    m.pole((-1.28, -.05, 3.0), (1.28, -.05, 3.0), .06, strip="white", tint=GOLD, n=8); [m.lathe((s * 1.28, -.05, 2.9), [(0, 0), (.10, .05), (.10, .14), (0, .20)], 10, "white", GOLD) for s in (-1, 1)]; return m


def ui_stairs():
    """A little library ladder of steps with a rail, 2.6 x 2.8."""
    m = Model("ui_stairs")
    for i in range(6): m.box((-1.0 + .40 * i, 0, .20 + .36 * i), (.44, .7, .10), "wood", OAK, .02); m.box((-1.0 + .40 * i, .2, .10 + .18 * i), (.40, .3, .20 + .36 * i), "white", mul(TEAL, .86), 0); star(m, (-1.0 + .40 * i, .02, .10 + .14 * i), (1, 0, 0), (0, 0, 1), .09, SAND_L, GOLD, 8)
    m.pole((-1.2, -.3, .95), (1.2, -.3, 2.75), .05, strip="white", tint=GOLD, n=8); [m.pole((-1.0 + .40 * i, -.3, .24 + .36 * i), (-1.0 + .40 * i, -.3, 1.06 + .345 * i), .03, strip="white", tint=GOLD, n=6) for i in range(6)]; return m


def ui_starglobe(): import town_things; m = town_things.town_star_globe(); m.name = "ui_starglobe"; return m


def ui_engine():
    """The little book train of the library: a wooden engine, 2.8 x 2.2, its front to the left."""
    m = Model("ui_engine"); m.box((.1, 0, .62), (2.5, .8, .22), "wood", OAK_D, .04); m.push((-.45, 0, 1.12), ry=-math.pi / 2); m.lathe((0, 0, -.62), [(0, 0), (.42, 0), (.44, .06), (.40, .10), (.40, 1.16), (.46, 1.20), (.46, 1.30), (0, 1.34)], 20, "white", [TEAL, GOLD, GOLD, TEAL, GOLD, GOLD, GOLD]); m.pop(); m.box((.80, 0, 1.30), (.90, .8, 1.16), "wood", OAK, .04); m.box((.80, -.42, 1.48), (.52, .02, .50), "white", (.60, .88, .94), 0); m.box((.80, 0, 1.94), (1.14, .96, .14), "white", TEAL, .04); star(m, (.80, -.43, .98), (1, 0, 0), (0, 0, 1), .16, SAND_L, GOLD, 8)
    m.lathe((-.72, 0, 1.48), [(.12, 0), (.12, .34), (.20, .42), (.20, .50), (0, .50)], 12, "white", [GOLD, TEAL, GOLD, OAK_D]); m.lathe((-.20, 0, 1.50), [(.12, 0), (.12, .10), (0, .22)], 10, "white", GOLD); flat(m, [(-1.55, .16), (-1.12, .16), (-1.12, .60)], -.3, GOLD)
    for x in (-.72, .06, .84): m.push((x, -.44, .34), rx=math.pi / 2); m.lathe((0, 0, 0), [(.34, 0), (.34, .06), (.25, .08), (.25, .05), (.08, .05), (.08, .10), (0, .10)], 18, "white", [GOLD, GOLD, mul(GOLD, .8), OAK, GOLD, GOLD]); m.pop()
    return m


def ui_wagon():
    """A wagon of the book train, 2.4 x 2.4: a roof on three posts, two open windows for the passengers (the friends are drawn behind it)."""
    m = Model("ui_wagon"); m.box((0, 0, .64), (2.26, .8, .40), "wood", OAK, .04); m.box((0, -.41, .64), (2.0, .02, .20), "white", TEAL, 0); m.box((0, 0, .86), (2.34, .9, .08), "white", GOLD, .02); m.box((0, 0, .44), (2.32, .86, .08), "white", GOLD, .02); [star(m, (x, -.43, .64), (1, 0, 0), (0, 0, 1), .12, SAND_L, GOLD, 8) for x in (-.8, -.4, 0, .4, .8)]
    for x in (-1.12, 0, 1.12): m.box((x, 0, 1.52), (.07, .8, 1.30), "wood", OAK_D, .02)
    m.box((0, 0, 2.20), (2.40, .96, .12), "white", TEAL, .04); m.box((0, 0, 2.12), (2.34, .9, .06), "white", GOLD, .02); m.box((-1.18, 0, .50), (.10, .2, .10), "white", OAK_D, 0); m.box((1.18, 0, .50), (.10, .2, .10), "white", OAK_D, 0)
    for x in (-.70, .70): m.push((x, -.44, .27), rx=math.pi / 2); m.lathe((0, 0, 0), [(.27, 0), (.27, .06), (.20, .08), (.20, .05), (.07, .05), (.07, .10), (0, .10)], 18, "white", [GOLD, GOLD, mul(GOLD, .8), OAK, GOLD, GOLD]); m.pop()
    return m


KEYS = [(.22, .48, .92), (.88, .26, .26), (.30, .70, .34), (.16, .74, .76), (.60, .36, .84), (1.0, .80, .28)]


def gemkey(c, name):
    """A key with a coloured flower for its handle, 1.4 x 2.6."""
    m = Model(name); q = (0, 1.86); [ring_(m, (.33 * math.cos(math.tau * i / 5 + math.pi / 2), 1.86 + .33 * math.sin(math.tau * i / 5 + math.pi / 2)), 0, .30, .02, .1, c) for i in range(5)]; [ring_(m, (.33 * math.cos(math.tau * i / 5 + math.pi / 2), 1.86 + .33 * math.sin(math.tau * i / 5 + math.pi / 2)), .24, .31, 0, .1, GOLD) for i in range(5)]
    ring_(m, q, 0, .27, -.03, .1, GOLD); ring_(m, q, 0, .19, -.05, .1, mul(c, 1.25)); m.lathe((0, 0, .06), [(0, 0), (.11, .02), (.11, 1.04), (.19, 1.08), (.19, 1.20), (0, 1.22)], 14, "white", [GOLD, GOLD, GOLD, (1, .92, .6), GOLD])
    for z, w in ((.14, .48), (.42, .38)): m.box((w / 2, 0, z + .06), (w, .16, .16), "white", mul(GOLD, .94), .02)
    return m


def ui_key_a(): return gemkey(KEYS[0], "ui_key_a")
def ui_key_b(): return gemkey(KEYS[1], "ui_key_b")
def ui_key_c(): return gemkey(KEYS[2], "ui_key_c")
def ui_key_d(): return gemkey(KEYS[3], "ui_key_d")
def ui_key_e(): return gemkey(KEYS[4], "ui_key_e")
def ui_key_f(): return gemkey(KEYS[5], "ui_key_f")


def ui_sixchest():
    """The great golden chest of the feast, shut, 9 x 4.6: six coloured locks in a row on its front."""
    m = Model("ui_sixchest"); slab(m, -4.4, 0, 4.4, 3.0, .1, .4, .20, OAK_D); slab(m, -4.3, .1, 4.3, 2.9, .05, .1, .16, OAK); slab(m, -4.0, .42, 4.0, 2.58, .0, .1, .12, TEAL)
    n = 20; a = [(-4.5, 2.95)] + [(-4.5 + 9.0 * i / n, 2.95 + 1.55 * math.sin(math.pi * (.10 + .80 * i / n))) for i in range(n + 1)] + [(4.5, 2.95)]; flat(m, a, .02, mul(OAK, 1.08)); b = [(x * .94, 2.95 + (z - 2.95) * .84 + .06) for x, z in a]; flat(m, b, -.02, OAK_D); b = [(x * .92, 2.95 + (z - 2.95) * .78 + .08) for x, z in a]; flat(m, b, -.04, TEAL)
    m.box((0, -.06, 2.95), (9.2, .2, .24), "white", GOLD, .04); m.box((0, -.04, .10), (9.0, .2, .22), "white", GOLD, .04)
    for s in (-1, 1): m.box((s * 4.25, -.06, 1.5), (.36, .2, 2.8), "white", GOLD, .04)
    [star(m, (x, -.08, 3.62), (1, 0, 0), (0, 0, 1), r, GOLD, SAND_L, 8) for x, r in ((-2.4, .30), (-1.2, .36), (0, .46), (1.2, .36), (2.4, .30))]
    for i, c in enumerate(KEYS): x = -3.25 + 1.30 * i; ring_(m, (x, 1.5), 0, .52, -.06, .1, GOLD); ring_(m, (x, 1.5), 0, .42, -.09, .1, c); flat(m, [(x + .10 * math.cos(math.tau * j / 14), 1.60 + .10 * math.sin(math.tau * j / 14)) for j in range(14)], -.20, OAK_D); flat(m, [(x - .05, 1.58), (x + .05, 1.58), (x + .09, 1.30), (x - .09, 1.30)], -.20, OAK_D)
    return m


def ui_sixchest_open():
    """The same chest with its lid up and light in it."""
    m = Model("ui_sixchest_open"); slab(m, -4.4, 0, 4.4, 2.2, .1, .4, .20, OAK_D); slab(m, -4.3, .1, 4.3, 2.1, .05, .1, .16, OAK); slab(m, -4.0, .36, 4.0, 1.84, .0, .1, .12, TEAL); slab(m, -4.4, 2.4, 4.4, 4.6, .4, .2, .5, OAK_D); slab(m, -4.2, 2.5, 4.2, 4.45, .36, .1, .42, (.42, .16, .36)); slab(m, -4.1, 2.0, 4.1, 2.75, .3, .1, .1, (1, .88, .52)); m.box((0, -.06, 2.15), (9.2, .2, .24), "white", GOLD, .04); m.box((0, -.04, .10), (9.0, .2, .22), "white", GOLD, .04)
    for s in (-1, 1): m.box((s * 4.25, -.06, 1.1), (.36, .2, 2.0), "white", GOLD, .04)
    [star(m, (x, -.05, 1.1), (1, 0, 0), (0, 0, 1), .34, GOLD, SAND_L, 8) for x in (-3, -1.5, 0, 1.5, 3)]; return m


def ui_bigstar():
    """The great golden star for the stage, 4 x 4."""
    m = Model("ui_bigstar"); c = (0, .1, 2); star(m, c, (1, 0, 0), (0, 0, 1), 1.95, mul(GOLD, .82), mul(GOLD, .9), 8); star(m, (0, .05, 2), (1, 0, 0), (0, 0, 1), 1.72, GOLD, GOLD, 8); star(m, (0, 0, 2), (1, 0, 0), (0, 0, 1), 1.18, TEAL, TEAL_L, 8); star(m, (0, -.05, 2), (1, 0, 0), (0, 0, 1), .74, SAND_L, GOLD, 8); star(m, (0, -.1, 2), (1, 0, 0), (0, 0, 1), .34, GOLD, (1, .95, .7), 8); return m


def ui_thinker():
    """The inventor's answering machine, 10 x 5.4: two cream windows, wheels and a lamp on its head, two empty round seats below for the buttons."""
    m = Model("ui_thinker"); slab(m, -4.6, 0, 4.6, 1.55, .0, .5, .16, OAK_D); slab(m, -4.5, .08, 4.5, 1.47, -.04, .1, .12, OAK); slab(m, -4.9, 1.45, 4.9, 4.5, .1, .5, .3, mul(GOLD, .8)); slab(m, -4.8, 1.55, 4.8, 4.4, .05, .1, .26, GOLD); slab(m, -4.6, 1.75, 4.6, 4.2, .02, .1, .2, OAK_D)
    for s in (-1, 1): slab(m, s * 2.3 - 2.05, 1.95, s * 2.3 + 2.05, 4.0, -.03, .1, .24, GOLD); slab(m, s * 2.3 - 1.92, 2.08, s * 2.3 + 1.92, 3.87, -.07, .1, .2, CREAM_); ring_(m, (s * 1.7, .78), .50, .64, -.10, .1, GOLD); ring_(m, (s * 1.7, .78), 0, .52, -.06, .1, OAK_D); star(m, (s * 3.7, -.06, .78), (1, 0, 0), (0, 0, 1), .36, TEAL, GOLD, 8)
    star(m, (0, -.06, .78), (1, 0, 0), (0, 0, 1), .36, TEAL, GOLD, 8)
    for x, r in ((-3.2, .52), (3.2, .52), (-2.1, .36), (2.1, .36)):
        k = 10; P = []
        for i in range(k):
            for a, q in ((-.27, .80), (-.16, 1), (.16, 1), (.27, .80)): u = math.tau * (i + a) / k; P.append((x + r * q * math.cos(u), 4.62 + r * q * math.sin(u)))
        flat(m, P, .25, mul(GOLD, .88)); ring_(m, (x, 4.62), 0, r * .3, .2, .1, OAK_D)
    m.lathe((0, .1, 4.45), [(.62, 0), (.62, .16), (.50, .22), (.50, .60), (.34, .82), (0, .92)], 20, "white", [GOLD, GOLD, (1, .90, .55), (1, .94, .70), (1, .97, .82)]); return m


def ui_testbox():
    """The box of riddles, open, 8.6 x 6.4: a cream field in its lid, three empty seats below."""
    m = Model("ui_testbox"); V = (.36, .18, .42); slab(m, -4.0, 2.9, 4.0, 6.35, .3, .4, .4, OAK_D); slab(m, -3.9, 3.0, 3.9, 6.25, .26, .1, .34, GOLD); slab(m, -3.75, 3.1, 3.75, 6.1, .22, .1, .3, V); slab(m, -2.3, 3.45, 2.3, 5.85, .18, .1, .24, GOLD); slab(m, -2.18, 3.57, 2.18, 5.73, .14, .1, .2, CREAM_)
    slab(m, -4.3, 0, 4.3, 3.0, .1, .4, .2, OAK_D); slab(m, -4.2, .10, 4.2, 2.95, .05, .1, .16, OAK); slab(m, -4.0, .74, 4.0, 2.80, .02, .1, .14, V); [slab(m, x - 1.12, .82, x + 1.12, 2.72, .0, .1, .14, mul(V, .7)) for x in (-2.6, 0, 2.6)]; m.box((0, 0, .36), (8.5, .1, .12), "white", GOLD, .02); [star(m, (x, -.05, .36), (1, 0, 0), (0, 0, 1), .22, TEAL, GOLD, 8) for x in (-3, -1.5, 1.5, 3)]; star(m, (0, -.06, .36), (1, 0, 0), (0, 0, 1), .34, GOLD, OAK_D, 8); [star(m, (x, .18, 4.6), (1, 0, 0), (0, 0, 1), .30, GOLD, TEAL, 8) for x in (-3.0, 3.0)]; return m


def ui_testbox_shut():
    """The same box with its lid down, on the same sheet as the open one: a rounded lid, a golden star for its lock."""
    m = Model("ui_testbox_shut"); V = (.36, .18, .42); slab(m, -4.4, 2.6, 4.4, 4.7, .12, .4, .9, OAK_D); slab(m, -4.25, 2.7, 4.25, 4.55, .06, .1, .8, GOLD); slab(m, -4.05, 2.85, 4.05, 4.38, .02, .1, .7, V); [star(m, (x, -.03, 3.62), (1, 0, 0), (0, 0, 1), .34, GOLD, TEAL, 8) for x in (-2.9, -1.6, 1.6, 2.9)]
    slab(m, -4.3, 0, 4.3, 2.9, .1, .4, .2, OAK_D); slab(m, -4.2, .10, 4.2, 2.85, .05, .1, .16, OAK); slab(m, -4.0, .74, 4.0, 2.62, .02, .1, .14, V); m.box((0, 0, .36), (8.5, .1, .12), "white", GOLD, .02); m.box((0, -.02, 2.74), (8.9, .2, .18), "white", GOLD, .03); [star(m, (x, -.05, 1.66), (1, 0, 0), (0, 0, 1), .52, TEAL, GOLD, 8) for x in (-2.6, 2.6)]
    ring_(m, (0, 2.62), 0, .86, -.16, .1, GOLD); ring_(m, (0, 2.62), 0, .72, -.20, .1, OAK_D); star(m, (0, -.26, 2.62), (1, 0, 0), (0, 0, 1), .58, GOLD, V, 8); return m


def ui_badge(c=TEAL, name="ui_badge", mark="lens"):
    """A round golden badge on a ribbon, 2.4 x 3.2: what it is for stands in its middle."""
    m = Model(name)
    for s in (-1, 1): flat(m, [(s * .10, 1.2), (s * .80, 1.0), (s * .95, .05), (s * .55, .32), (s * .25, 0)], .1, mul(c, .9))
    k = 16; P = []
    for i in range(k * 2): u = math.pi * i / k; r = 1.18 if i % 2 else 1.04; P.append((r * math.cos(u), 2.0 + r * math.sin(u)))
    flat(m, P, .05, GOLD); ring_(m, (0, 2.0), .74, .90, .0, .1, mul(GOLD, 1.1)); ring_(m, (0, 2.0), 0, .78, .02, .1, c)
    if mark == "lens": ring_(m, (.08, 2.10), .26, .38, -.04, .1, GOLD); ring_(m, (.08, 2.10), 0, .27, -.02, .1, (.80, .94, 1)); m.pole((-.16, -.05, 1.84), (-.42, -.05, 1.56), .07, strip="white", tint=GOLD, n=7)
    elif mark == "link": [ring_(m, (s * .20, 2.0), .27, .40, -.03 - .03 * (s > 0), .08, c2) for s, c2 in ((-1, GOLD), (1, (1, .95, .80)))]; flat(m, [(.0, 1.80), (.10, 1.72), (.06, 1.90)], -.09, GOLD)
    elif mark == "mallet": m.pole((-.34, -.05, 1.56), (.18, -.05, 2.22), .07, strip="wood", tint=(1, .74, .46), n=7); m.push((.26, -.05, 2.32), ry=.67); m.box((0, 0, 0), (.62, .2, .34), "wood", (.86, .40, .26), .05); m.pop()
    elif mark == "planks": [(m.push((0, -.04, 1.70 + .24 * k), ry=(-.16, .10, -.06)[k]), m.box((0, 0, 0), (1.05, .1, .19), "wood", (1, .76 - .05 * k, .48), .03), m.pop()) for k in range(3)]
    elif mark == "leaf": ring_(m, (.08, 2.10), .28, .40, -.05, .1, GOLD); m.pole((-.16, -.06, 1.84), (-.42, -.06, 1.56), .07, strip="white", tint=GOLD, n=7); flat(m, [(-.18, 1.94), (.0, 1.90), (.22, 2.05), (.32, 2.30), (.08, 2.28), (-.12, 2.14)], -.04, (.62, .92, .44)); flat(m, [(-.18, 1.94), (.10, 2.10), (.32, 2.30), (.08, 2.14)], -.06, (.86, 1, .70))
    elif mark == "lift":
        ring_(m, (0, 2.32), .13, .24, -.05, .1, GOLD); [m.pole((s * .19, -.06, 2.30), (s * .19, -.06, 1.92), .03, strip="white", tint=(1, .92, .72), n=5) for s in (-1, 1)]; flat(m, [(-.34, 1.92), (.34, 1.92), (.25, 1.54), (-.25, 1.54)], -.05, (.98, .82, .48)); [ring_(m, (x, 1.98), 0, .11, -.04, .08, (1, .56, .14)) for x in (-.16, .02, .19)]
    elif mark == "drop":
        P = [(.40 * math.cos(t) * (1 if math.sin(t) < 0 else math.cos(t) ** 2 * .6 + .4), 1.88 + (.40 * math.sin(t) if math.sin(t) < 0 else .78 * math.sin(t))) for t in [math.tau * k / 26 for k in range(26)]]; flat(m, P, -.05, (.40, .80, 1)); flat(m, [(-.16, 1.70), (-.04, 1.62), (.02, 1.70), (-.08, 1.90)], -.07, (.92, .98, 1))
    elif mark == "wheel":
        ring_(m, (0, 2.0), .42, .54, -.05, .1, (.86, .56, .30)); ring_(m, (0, 2.0), 0, .13, -.07, .1, GOLD); [m.pole((0, -.05, 2.0), (.46 * math.cos(math.tau * k / 8), -.05, 2.0 + .46 * math.sin(math.tau * k / 8)), .035, strip="white", tint=(.80, .50, .26), n=5) for k in range(8)]
        for k in range(8): a = math.tau * (k + .5) / 8; m.push((.58 * math.cos(a), -.05, 2.0 + .58 * math.sin(a)), ry=-a); m.box((0, 0, 0), (.14, .1, .10), "white", GOLD, .01); m.pop()
    elif mark == "cave":
        flat(m, [(-.62, 1.52)] + [(.62 * math.cos(t), 1.52 + .98 * math.sin(t)) for t in [math.pi * (1 - k / 14) for k in range(15)]], -.02, (.56, .58, .64)); flat(m, [(.34 * math.cos(t), 1.52 + .66 * math.sin(t)) for t in [math.pi * (1 - k / 12) for k in range(13)]], -.05, (.10, .14, .26)); flat(m, [(-.10, 1.66), (.10, 1.66), (.13, 1.86), (0, 2.0), (-.13, 1.86)], -.07, (1, .84, .36))
    elif mark == "flower":
        for k in range(6): a = math.tau * k / 6; ring_(m, (.27 * math.cos(a), 2.0 + .27 * math.sin(a)), 0, .21, -.04 - .002 * k, .1, (1, .52, .70) if k % 2 else (1, .66, .80))
        ring_(m, (0, 2.0), 0, .17, -.08, .1, GOLD)
    elif mark == "gate":
        A = [(-.46, 1.50), (-.46, 2.05)] + [(.46 * math.cos(math.pi * (1 - k / 10)), 2.05 + .52 * math.sin(math.pi * k / 10)) for k in range(1, 10)] + [(.46, 2.05), (.46, 1.50)]; flat(m, A, -.03, GOLD); flat(m, [(x * .80, 1.50 + (z - 1.50) * .88) for x, z in A], -.05, (.10, .58, .60)); m.box((0, -.07, 1.94), (.04, .06, .84), "white", GOLD); [ring_(m, (s * .17, 1.92), .06, .12, -.09, .03, GOLD) for s in (-1, 1)]
    elif mark == "clock":
        flat(m, [(-.34, 2.52), (.34, 2.52), (.06, 2.02), (.34, 1.52), (-.34, 1.52), (-.06, 2.02)], -.03, (.78, .94, 1)); flat(m, [(-.20, 2.28), (.20, 2.28), (.03, 2.02), (-.03, 2.02)], -.06, (.24, .66, .92)); flat(m, [(-.27, 1.58), (.27, 1.58), (.16, 1.76), (-.16, 1.76)], -.06, (.24, .66, .92)); [m.box((0, -.05, z), (.86, .1, .10), "white", GOLD, .02) for z in (1.48, 2.56)]
    elif mark == "cog":
        for c, r, n, t in (((-.14, 1.92), .36, 10, (.90, .52, .30)), ((.36, 2.28), .20, 8, GOLD)): ring_(m, c, 0, r, -.05, .08, t); [(m.push((c[0] + r * math.cos(math.tau * k / n), -.03, c[1] + r * math.sin(math.tau * k / n)), ry=-math.tau * k / n), m.box((0, 0, 0), (.14, .08, .12), "white", t, .01), m.pop()) for k in range(n)]; ring_(m, c, 0, r * .36, -.10, .05, (1, .95, .8))
    elif mark == "tower":
        m.box((0, -.03, 1.94), (.42, .1, .90), "white", (1, .92, .74), .02); flat(m, [(-.30, 2.36), (.30, 2.36), (0, 2.72)], -.09, (.10, .58, .60)); ring_(m, (0, 2.06), 0, .17, -.12, .03, GOLD); ring_(m, (0, 2.06), 0, .13, -.14, .02, (1, .98, .90)); m.pole((0, -.17, 2.06), (0, -.17, 2.16), .015, strip="white", tint=(.2, .3, .4), n=4); m.pole((0, -.17, 2.06), (.07, -.17, 2.06), .015, strip="white", tint=(.2, .3, .4), n=4); flat(m, [(-.09, 1.50), (.09, 1.50), (.09, 1.70), (0, 1.80), (-.09, 1.70)], -.09, (.50, .32, .20))
    elif mark == "wind":
        m.box((-.44, -.03, 1.98), (.07, .08, 1.0), "wood", (.80, .52, .30), .01)
        for k in range(5): a, b = -.38 + .19 * k, -.38 + .19 * (k + 1); h = lambda x: .24 - .20 * (x + .38); flat(m, [(a, 2.18 - h(a)), (b, 2.18 - h(b)), (b, 2.18 + h(b)), (a, 2.18 + h(a))], -.06, (.94, .26, .24) if k % 2 == 0 else (1, .98, .92))
    elif mark == "sail":
        flat(m, [(-.46, 1.74), (.46, 1.74), (.30, 1.50), (-.30, 1.50)], -.05, (.80, .50, .28)); m.box((0, -.04, 2.10), (.05, .06, .78), "wood", (.62, .40, .24)); flat(m, [(.05, 1.80), (.42, 1.80), (.05, 2.50)], -.06, (1, .97, .88)); flat(m, [(-.05, 1.80), (-.36, 1.80), (-.05, 2.36)], -.06, (1, .74, .22))
    elif mark == "mill":
        flat(m, [(-.24, 1.50), (.24, 1.50), (.17, 2.10), (-.17, 2.10)], -.03, (1, .94, .80)); flat(m, [(-.22, 2.10), (.22, 2.10), (0, 2.36)], -.05, (.94, .50, .30))
        for k in range(4): a = math.pi / 4 + math.pi / 2 * k; u, n_ = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a)); c = (0, 2.12); flat(m, [(c[0] + u[0] * f + n_[0] * w, c[1] + u[1] * f + n_[1] * w) for f, w in ((.08, 0), (.56, 0), (.56, .16), (.14, .10))], -.10, (1, .98, .92))
        ring_(m, (0, 2.12), 0, .07, -.13, .03, GOLD)
    elif mark == "hang":
        S = lambda t: 1.72 + .34 * t * t; [m.pole((-.62 + .155 * k, -.05, S(-1 + k / 4) + .34), (-.62 + .155 * (k + 1), -.05, S(-1 + (k + 1) / 4) + .34), .03, strip="white", tint=(1, .90, .66), n=5) for k in range(8)]
        for k in range(9): t = -1 + k / 4; m.box((.62 * t, -.05, S(t)), (.12, .1, .09), "wood", (1, .78, .50), .01); m.pole((.62 * t, -.05, S(t)), (.62 * t, -.05, S(t) + .34), .018, strip="white", tint=(1, .90, .66), n=4)
        for s in (-1, 1): m.box((s * .66, -.06, 2.16), (.10, .1, .56), "wood", (.86, .52, .30), .02)
    elif mark == "bridge":
        for k in range(9): t = -1 + k / 4; m.box((t * .58, -.05, 1.88 + .20 * (1 - t * t)), (.13, .1, .12), "wood", (1, .78, .50), .01)
        for s in (-1, 1): m.box((s * .60, -.06, 1.94), (.12, .1, .62), "wood", (.86, .52, .30), .02)
        flat(m, [(-.70, 1.52), (.70, 1.52), (.62, 1.66), (-.62, 1.66)], -.02, (.66, .92, 1))
    elif mark == "fly":
        for s in (-1, 1): flat(m, [(s * .06, 2.10), (s * .52, 2.46), (s * .60, 2.22), (s * .30, 1.98)], -.05, (.86, .95, 1))
        ring_(m, (0, 1.86), 0, .30, -.08, .1, (1, .84, .28)); ring_(m, (0, 1.82), 0, .19, -.10, .1, (1, .97, .66)); ring_(m, (0, 2.22), 0, .17, -.09, .1, (.26, .18, .16)); [ring_(m, (s * .07, 2.25), 0, .045, -.12, .1, (1, 1, 1)) for s in (-1, 1)]
    elif mark == "lily":
        for k, (a, r) in enumerate(((-1.25, .60), (1.25, .60), (-.80, .68), (.80, .68), (-.36, .72), (.36, .72), (0, .74))): u, n_ = (math.sin(a), math.cos(a)), (math.cos(a), -math.sin(a)); c = (0, 1.70); flat(m, [(c[0], c[1]), (c[0] + u[0] * r * .55 + n_[0] * .15, c[1] + u[1] * r * .55 + n_[1] * .15), (c[0] + u[0] * r, c[1] + u[1] * r), (c[0] + u[0] * r * .55 - n_[0] * .15, c[1] + u[1] * r * .55 - n_[1] * .15)], -.04 - .012 * k, ((1, .52, .74), (1, .66, .82), (1, .80, .90))[k // 2 % 3 if k < 6 else 2])
        ring_(m, (0, 1.72), 0, .15, -.16, .05, GOLD)
    elif mark == "crystal":
        for x, h, w, t in ((-.30, .62, .15, -.24), (.32, .56, .14, .26), (0, 1.0, .20, 0)): P = lambda f, s: (x + t * f + s * w * (1 if f < .75 else 0), 1.52 + h * f); y = -.08 if t == 0 else -.05; flat(m, [P(0, -.7), P(0, .1), P(.72, .1), P(1, 0), P(.72, -1)], y, (.62, .94, 1)); flat(m, [P(0, .1), P(0, .7), P(.72, 1), P(1, 0), P(.72, .1)], y, (.16, .60, .96))
    elif mark == "lantern":
        flat(m, [(-.26, 1.60), (.26, 1.60), (.34, 1.95), (.26, 2.26), (-.26, 2.26), (-.34, 1.95)], -.04, (1, .93, .62)); [m.box((0, -.05, z), (w, .1, .11), "white", GOLD, .02) for z, w in ((1.56, .66), (2.28, .66))]; flat(m, [(-.30, 2.32), (.30, 2.32), (.08, 2.52), (-.08, 2.52)], -.08, GOLD); ring_(m, (0, 2.60), .05, .10, -.08, .1, GOLD); flat(m, [(0, 1.68), (.13, 1.94), (0, 2.20), (-.13, 1.94)], -.09, (.20, .66, .98)); [m.pole((s * .16, -.10, 1.62), (s * .19, -.10, 2.24), .02, strip="white", tint=GOLD, n=5) for s in (-1, 1)]
    elif mark == "cloud":
        flat(m, [(-.44, 1.58), (.44, 1.58), (0, 2.56)], -.02, (.44, .62, .52)); flat(m, [(-.13, 2.27), (.13, 2.27), (0, 2.56)], -.04, (1, 1, 1)); [ring_(m, (x, z), 0, r, -.08 - .004 * k, .05, (1, 1, 1) if k % 2 else (.90, .95, 1)) for k, (x, z, r) in enumerate(((-.34, 1.72, .20), (.34, 1.74, .19), (-.10, 1.80, .25), (.16, 1.70, .22)))]
    elif mark == "winch":
        m.box((0, -.03, 1.56), (1.0, .1, .10), "wood", (.86, .56, .32), .01); [m.box((s * .40, -.03, 2.02), (.10, .1, .90), "wood", (.80, .50, .28), .01) for s in (-1, 1)]; m.box((0, -.03, 2.46), (.98, .1, .10), "wood", (.86, .56, .32), .01); ring_(m, (0, 2.32), .07, .17, -.10, .06, GOLD); m.pole((0, -.08, 2.18), (0, -.08, 1.98), .025, strip="white", tint=(1, .92, .72), n=5); m.box((0, -.09, 1.82), (.42, .1, .34), "wood", (1, .78, .46), .02); m.box((0, -.15, 1.82), (.42, .02, .05), "white", GOLD)
    elif mark == "gondola":
        m.pole((-.66, -.05, 2.52), (.66, -.05, 2.36), .025, strip="white", tint=(1, .92, .72), n=5); m.pole((0, -.06, 2.44), (0, -.06, 2.24), .04, strip="white", tint=GOLD, n=5); flat(m, [(-.34, 2.16), (.34, 2.16), (.22, 2.30), (-.22, 2.30)], -.05, (.80, .14, .18)); flat(m, [(-.36, 2.16), (.36, 2.16), (.36, 1.86), (-.36, 1.86)], -.04, (.78, .94, 1)); flat(m, [(-.38, 1.88), (.38, 1.88), (.26, 1.52), (-.26, 1.52)], -.06, (.80, .14, .18)); [m.box((x, -.08, 2.01), (.05, .06, .32), "white", GOLD) for x in (-.35, -.12, .12, .35)]; m.box((0, -.10, 1.87), (.78, .06, .06), "white", GOLD)
    elif mark == "compass":
        ring_(m, (0, 2.0), .46, .60, -.06, .1, GOLD); ring_(m, (0, 2.0), 0, .47, -.03, .1, (1, .98, .90)); [flat(m, [(.44 * math.cos(a), 2.0 + .44 * math.sin(a)), (.10 * math.cos(a + .78), 2.0 + .10 * math.sin(a + .78)), (0, 2.0), (.10 * math.cos(a - .78), 2.0 + .10 * math.sin(a - .78))], -.08, (.86, .62, .20)) for a in (0, math.pi, -math.pi / 2)]; flat(m, [(0, 2.44), (.10, 2.0), (-.10, 2.0)], -.10, (.90, .16, .16)); ring_(m, (0, 2.0), 0, .06, -.12, .05, GOLD)
    elif mark == "bamboo":
        for x, h, t in ((-.24, .86, -.06), (.02, 1.04, 0), (.28, .80, .08)):
            for k in range(4): z0, z1 = 1.50 + h * k / 4, 1.50 + h * (k + 1) / 4 - .02; m.pole((x + t * k / 4, -.05, z0), (x + t * (k + 1) / 4, -.05, z1), .065, strip="white", tint=(.46, .78, .30) if k % 2 else (.58, .88, .40), n=9)
        for x, z, s in ((-.40, 2.28, -1), (.18, 2.50, 1), (.44, 2.18, 1), (-.10, 2.30, -1)): flat(m, [(x, z), (x + s * .14, z + .06), (x + s * .32, z - .06), (x + s * .13, z - .05)], -.12, (.36, .70, .26))
    elif mark == "memory":
        for k in range(7): a = math.pi / 2 + math.tau * (k - 1) / 6; c = (0, 2.0) if k == 0 else (.44 * math.cos(a), 2.0 + .44 * math.sin(a)); ring_(m, c, 0, .17, -.06, .08, GOLD); ring_(m, c, 0, .11, -.09, .05, ((.95, .92, .80), (.18, .75, .71), (.25, .64, .35), (.24, .62, .84), (.79, .54, .21), (.48, .39, .78), (.44, .70, .90))[k])
    elif mark == "key":
        for k in range(8): a = math.pi / 2 + math.tau * k / 8; P = lambda t, q: (q * math.cos(t), 2.18 + q * math.sin(t)); flat(m, [P(a, .06), P(a + .39, .20), P(a, .38), P(a - .39, .20)], -.06 - .003 * k, (.20, .76, .74) if k % 2 else (.34, .86, .82))
        ring_(m, (0, 2.18), 0, .08, -.12, .05, GOLD); m.box((0, -.05, 1.62), (.10, .08, .50), "white", GOLD, .01); [m.box((.13, -.05, z), (.20, .08, .08), "white", GOLD, .01) for z in (1.44, 1.58)]
    elif mark == "reader":
        for s in (-1, 1): flat(m, [(0, 1.62), (s * .56, 1.70), (s * .56, 2.20), (0, 2.10)], -.05, (1, .97, .88) if s < 0 else (.94, .90, .80)); [m.box((s * .29, -.08, 1.84 + .10 * k), (.38, .02, .03), "white", (.24, .40, .66)) for k in range(3)]
        star(m, (0, -.08, 2.46), (1, 0, 0), (0, 0, 1), .20, (1, .88, .40), None, 5)
    elif mark == "inventor":
        for k in range(8): a = math.pi / 2 + math.tau * k / 8; P = lambda t, q: (q * math.cos(t), 2.0 + q * math.sin(t)); flat(m, [P(a - .39, .40), P(a, .72), P(a + .39, .40)], -.04, GOLD); ring_(m, P(a, .72), 0, .06, -.08, .05, (1, .92, .60))
        ring_(m, (0, 2.0), 0, .46, -.06, .06, (1, .86, .42)); ring_(m, (0, 2.0), .36, .42, -.09, .05, (.86, .60, .18)); [flat(m, [(0, 1.80), (s * .28, 1.85), (s * .28, 2.18), (0, 2.13)], -.11, (.16, .34, .74) if s < 0 else (.22, .42, .84)) for s in (-1, 1)]; star(m, (0, -.14, 2.0), (1, 0, 0), (0, 0, 1), .11, (1, .90, .50), None, 8)
    elif mark == "star": star(m, (0, -.04, 2.0), (1, 0, 0), (0, 0, 1), .62, GOLD, (1, .95, .7), 5)
    else: flat(m, [(-.50, 1.68), (0, 1.60), (0, 2.26), (-.50, 2.34)], -.02, CREAM_); flat(m, [(.50, 1.68), (0, 1.60), (0, 2.26), (.50, 2.34)], -.02, mul(CREAM_, .93)); star(m, (0, -.05, 2.50), (1, 0, 0), (0, 0, 1), .17, (1, .9, .5), None, 5)
    return m


def ui_badge_link(): return ui_badge((.10, .56, .62), "ui_badge_link", "link")
def ui_badge_mallet(): return ui_badge((.16, .46, .70), "ui_badge_mallet", "mallet")
def ui_badge_planks(): return ui_badge((.10, .52, .46), "ui_badge_planks", "planks")
def ui_badge_leaf(): return ui_badge((.20, .56, .28), "ui_badge_leaf", "leaf")
def ui_badge_lift(): return ui_badge((.62, .42, .20), "ui_badge_lift", "lift")
def ui_badge_bridge(): return ui_badge((.24, .40, .74), "ui_badge_bridge", "bridge")
def ui_badge_lens(): return ui_badge((.40, .30, .66), "ui_badge_lens", "lens")
def ui_sail(kind):
    """The child's sail with one pattern, 3.2 x 3.2."""
    import sails; m = Model("ui_sail_" + kind); sails.triangle(m, [(-1.35, .25), (1.35, .25), (.10, 3.0)], 0, kind, 2.0); return m


def ui_sail_sun(): return ui_sail("sun")
def ui_sail_waves(): return ui_sail("waves")
def ui_sail_stripes(): return ui_sail("stripes")
def ui_badge_fly(): return ui_badge((.28, .22, .56), "ui_badge_fly", "fly")
def ui_badge_lily(): return ui_badge((.12, .50, .58), "ui_badge_lily", "lily")
def ui_badge_crystal(): return ui_badge((.16, .24, .54), "ui_badge_crystal", "crystal")
def ui_badge_lantern(): return ui_badge((.36, .20, .52), "ui_badge_lantern", "lantern")
def ui_badge_cloud(): return ui_badge((.24, .56, .86), "ui_badge_cloud", "cloud")
def ui_badge_winch(): return ui_badge((.18, .48, .40), "ui_badge_winch", "winch")
def ui_badge_gondola(): return ui_badge((.30, .52, .78), "ui_badge_gondola", "gondola")
def ui_badge_compass(): return ui_badge((.14, .30, .56), "ui_badge_compass", "compass")


def ui_badge_bamboo(): return ui_badge((.18, .42, .24), "ui_badge_bamboo", "bamboo")
def ui_badge_memory(): return ui_badge((.20, .26, .60), "ui_badge_memory", "memory")
def ui_badge_key(): return ui_badge((.36, .22, .50), "ui_badge_key", "key")
def ui_badge_reader(): return ui_badge((.14, .42, .56), "ui_badge_reader", "reader")
def ui_badge_inventor(): return ui_badge((.12, .24, .56), "ui_badge_inventor", "inventor")
def ui_kite(gem):
    """One of the eight points of the star key, standing up: its golden rim, or its stone (white: the game gives it its colour)."""
    import invent; m = Model("ui_kite_gem" if gem else "ui_kite"); A = [(0, .10), (-.115, .277), (0, .58), (.115, .277)]
    if gem: [m.face([(p[0], 0, p[1]), (q[0], 0, q[1]), (0, -.08, .30)][::-1], [(.5, .5)] * 3, "white", (f, f, f)) for p, q, f in zip(A, A[1:] + A[:1], (1.0, .84, .70, .92))]
    else: [m.pole((p[0], 0, p[1]), (q[0], 0, q[1]), .030, strip="white", tint=GOLD, n=8, caps=False) for p, q in zip(A, A[1:] + A[:1])]; ring_(m, (0, .63), 0, .062, -.05, .05, (1, .90, .50))
    return m
def ui_kite_a(): return ui_kite(False)
def ui_kite_b(): return ui_kite(True)
def ui_shaft(): import invent; m = Model("ui_shaft"); m.push((0, 0, 1.86)); invent.shaft(m); m.pop(); return m
def ui_bud(): import glow; m = Model("ui_bud"); m.push((0, 0, .45), rx=.42); glow.lily(m, 0); m.pop(); return m
def ui_lily(): import glow; m = Model("ui_lily"); m.push((0, 0, .55), rx=.72); glow.lily(m, 1); m.pop(); return m
def ui_fly(): import glow; m = glow.glow_fly(); m.name = "ui_fly"; return m
def ui_badge_wind(): return ui_badge((.16, .50, .74), "ui_badge_wind", "wind")
def ui_badge_sail(): return ui_badge((.12, .46, .52), "ui_badge_sail", "sail")
def ui_badge_rope(): return ui_badge((.56, .36, .22), "ui_badge_rope", "hang")
def ui_badge_mill(): return ui_badge((.72, .28, .24), "ui_badge_mill", "mill")
def ui_badge_gate(): return ui_badge((.30, .24, .56), "ui_badge_gate", "gate")
def ui_badge_clock(): return ui_badge((.12, .44, .60), "ui_badge_clock", "clock")
def ui_badge_cog(): return ui_badge((.20, .50, .46), "ui_badge_cog", "cog")
def ui_badge_tower(): return ui_badge((.62, .30, .42), "ui_badge_tower", "tower")
def ui_badge_drop(): return ui_badge((.12, .40, .72), "ui_badge_drop", "drop")
def ui_badge_wheel(): return ui_badge((.16, .52, .60), "ui_badge_wheel", "wheel")
def ui_badge_cave(): return ui_badge((.26, .30, .56), "ui_badge_cave", "cave")
def ui_badge_flower(): return ui_badge((.24, .58, .30), "ui_badge_flower", "flower")


def ui_scoop():
    """A wooden vessel of the great wheel from the front with a pale label, 3.2 x 2.0."""
    m = Model("ui_scoop"); W = (.86, .60, .36)
    for k in range(4): w = 2.70 + .11 * k; m.box((0, 0, .26 + .42 * k), (w, .3, .41), "wood", mul(W, (.94, 1.05)[k % 2]), .04)
    for s in (-1, 1): m.push((s * 1.44, -.06, .92), ry=s * .13); m.box((0, 0, 0), (.20, .4, 1.86), "wood", (.60, .39, .22), .04); m.pop()
    m.box((0, -.05, 1.76), (3.22, .4, .16), "wood", (.66, .43, .25), .04); slab(m, -1.14, .26, 1.14, 1.50, -.20, .05, .20, (.62, .40, .23)); slab(m, -1.06, .33, 1.06, 1.43, -.25, .05, .17, CREAM_)
    for x in (-1.26, 1.26):
        for z in (.30, 1.42): m.push((x, -.18, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(.075, 0), (.065, .04), (0, .06)], 10, "white", (.74, .75, .80)); m.pop()
    return m


def ui_badge_hang(): return ui_badge((.14, .50, .56), "ui_badge_hang", "hang")


def ui_raft():
    """A small raft of bamboo on the water with a pale board that stands on it, 3.4 x 2.3."""
    from bamboo import BAM, ROPE, ROPE_D; m = Model("ui_raft")
    for k in range(9): c = mul(BAM, 1 + .10 * (k % 2)); m.pole((-1.44 + .36 * k, -.7, .26), (-1.44 + .36 * k, .5, .26), .18, strip="bamboo", tint=c, n=12); m.lathe((-1.44 + .36 * k, -.72, .26), [(0, 0)] * 2, 6, "white", c); ring_(m, (-1.44 + .36 * k, .26), 0, .115, -.74, .02, (.90, .86, .56)); ring_(m, (-1.44 + .36 * k, .26), .115, .18, -.735, .02, mul(BAM, .86))
    m.pole((-1.62, -.60, .47), (1.62, -.60, .47), .075, strip="bamboo", tint=mul(BAM, 1.1), n=9); [m.pole((-1.26 + .72 * k + .06 * j, -.70, .36), (-1.26 + .72 * k + .06 * j, -.70, .58), .035, strip="white", tint=ROPE if j % 2 else ROPE_D, n=5) for k in range(4) for j in range(-1, 2)]
    m.box((0, -.30, 1.42), (2.6, .08, 1.36), "wood", (.95, .82, .56), .03); slab(m, -1.14, .86, 1.14, 1.98, -.36, .05, .16, CREAM_)
    for a, b in (((-1.42, -.40, .78), (1.42, -.40, .78)), ((-1.42, -.40, 2.08), (1.42, -.40, 2.08)), ((-1.28, -.48, .40), (-1.28, -.48, 2.26)), ((1.28, -.48, .40), (1.28, -.48, 2.26))): m.pole(a, b, .095, strip="bamboo", tint=BAM, n=10)
    return m


def ui_peg():
    """A post head to which a rope is tied, for one letter, 2.6 across: a slice of wood, rope wound round its rim, a pale middle."""
    from bamboo import ROPE, ROPE_D; m = Model("ui_peg"); ring_(m, (0, 1.3), 0, 1.22, 0, .1, (.62, .42, .24)); n = 40
    for i in range(n): a = math.tau * i / n; c, s = math.cos(a), math.sin(a); c2, s2 = math.cos(a + .13), math.sin(a + .13); m.pole((1.02 * c, -.06, 1.3 + 1.02 * s), (1.22 * c2, -.06, 1.3 + 1.22 * s2), .085, strip="white", tint=ROPE if i % 2 else ROPE_D, n=6)
    ring_(m, (0, 1.3), 0, 1.0, -.10, .1, (.80, .58, .34)); ring_(m, (0, 1.3), 0, .90, -.14, .1, CREAM_); return m


def ui_isleplank():
    """A board of the jetty with a pale field for a murakkab, 3.4 x 1.7."""
    m = Model("ui_isleplank")
    for k, c in enumerate(((.90, .64, .38), (.82, .56, .32), (.88, .61, .36))): m.box((0, 0, .30 + .55 * k), (3.3 - .06 * (k == 1), .3, .53), "wood", c, .05, u_m=2.4)
    slab(m, -1.18, .16, 1.18, 1.54, -.20, .06, .24, (.70, .46, .26)); slab(m, -1.11, .22, 1.11, 1.48, -.24, .06, .20, CREAM_)
    for x in (-1.42, 1.42):
        for z in (.30, 1.40): m.push((x, -.16, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(.085, 0), (.075, .04), (0, .06)], 10, "white", (.74, .75, .80)); m.pop()
    return m


def ui_seaglass():
    """What one sees through the glass in the bottom of a boat: sand, rocks and coral under clear water, in a wooden frame with brass bolts, 10.4 x 6.4."""
    import coral; m = Model("ui_seaglass"); W, H = 10.4, 6.4; r = random.Random(7); n = 12
    for i in range(n):
        z0, z1 = H * i / n, H * (i + 1) / n; a, b = mix((.86, .92, .74), (.20, .74, .80), min(1, i / 5)), mix((.86, .92, .74), (.20, .74, .80), min(1, (i + 1) / 5)); m.face([(-W / 2, .75, z0), (W / 2, .75, z0), (W / 2, .75, z1), (-W / 2, .75, z1)], Q4, "white", [a, a, b, b])
    for x, z, s, seed in ((-4.1, .55, 1.0, 1), (4.0, .5, 1.05, 6), (-4.3, 3.0, .7, 8), (4.3, 3.1, .72, 3), (-1.6, 5.5, .5, 5), (2.6, 5.6, .5, 9)):
        c = [coral.CORALS[(seed + k) % 4] for k in range(3)]; q = coral.reef("q", seed, c); m.push((x, .45, z), rx=.75, scale=s)
        for f, uv, col, sm in zip(q.f, q.uv, q.col, q.smooth): m.face([q.v[i] for i in f], [(.5, .5)] * len(f), "white", [mix(t, (.20, .74, .80), .06) for t in col], sm)
        m.pop()
    for x, z, k in ((-2.7, .35, .55), (2.3, .3, .6), (0.2, .2, .4), (-3.1, 4.9, .45), (3.6, 4.7, .4)): coral.rock(m, x, .55, z - .3, k, r, (.52, .66, .72))
    for s in (-1, 1): m.box((s * (W / 2 - .22), 0, H / 2), (.52, .5, H), "wood", OAK, .06); m.box((0, -.04, .22 if s < 0 else H - .22), (W, .56, .50), "wood", mul(OAK, 1.1), .06)
    for x in (-W / 2 + .24, W / 2 - .24):
        for z in (.24, H - .24): m.push((x, -.30, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(.17, 0), (.15, .08), (.08, .13), (0, .14)], 16, "white", GOLD); m.pop()
    return m


def ui_bamboosign():
    """A sign of the wood: a pale field in a frame of bamboo tied at the corners, 3.2 x 1.7."""
    from bamboo import BAM, STRAW, ROPE, ROPE_D; m = Model("ui_bamboosign"); m.box((0, .05, .86), (2.7, .08, 1.28), "wood", (.95, .82, .56), .03); slab(m, -1.18, .30, 1.18, 1.42, -.02, .05, .16, CREAM_)
    for a, b in (((-1.55, -.06, .20), (1.55, -.06, .20)), ((-1.55, -.06, 1.52), (1.55, -.06, 1.52)), ((-1.36, -.16, .02), (-1.36, -.16, 1.70)), ((1.36, -.16, .02), (1.36, -.16, 1.70))): m.pole(a, b, .115, strip="bamboo", tint=BAM, n=10)
    for x in (-1.36, 1.36):
        for z in (.20, 1.52): [m.pole((x - .17, -.29, z - .15 + .10 * k), (x + .17, -.29, z - .05 + .10 * k), .045, strip="white", tint=ROPE if k % 2 else ROPE_D, n=6) for k in range(3)]
    return m


def ui_leafveil():
    """A thick bunch of leaves that hides a sign, 3.6 x 2.2."""
    m = Model("ui_leafveil"); r = random.Random(12)
    for k in range(34):
        x, z = r.uniform(-1.45, 1.45), r.uniform(.35, 1.85); a = r.uniform(-.7, .7) + (math.pi if r.random() < .5 else 0); l, w = r.uniform(.75, 1.15), r.uniform(.17, .26); y = -.02 * k; c = mul(r.choice(LEAFS), r.uniform(.85, 1.25)); d, n = (math.cos(a), math.sin(a)), (-math.sin(a), math.cos(a)); P = lambda f, g: (x + d[0] * l * f + n[0] * w * g, z + d[1] * l * f + n[1] * w * g)
        flat(m, [P(-.5, 0), P(-.15, -.9), P(.2, -.7), P(.5, 0), P(.2, .7), P(-.15, .9)], y, c); flat(m, [P(-.5, 0), P(.2, -.05), P(.5, 0), P(.2, .05)], y - .008, mul(c, 1.25))
    for x, z in ((-.9, 1.5), (1.0, .7), (.2, 1.7)): [flat(m, [(x + .16 * math.cos(math.tau * (i + q) / 5) * s, z + .16 * math.sin(math.tau * (i + q) / 5) * s) for q, s in ((-.35, .7), (0, 1.25), (.35, .7))] + [(x, z)], -.75, PINKS[i % 3]) for i in range(5)]; flat(m, [(x + .06 * math.cos(math.tau * i / 10), z + .06 * math.sin(math.tau * i / 10)) for i in range(10)], -.78, GOLD)
    return m


def ui_basket():
    """A fruit basket of the tree village from the front with a pale label, 2.8 x 2.3."""
    from bamboo import STRAW, ROPE, ROPE_D; m = Model("ui_basket"); n = 26; lv = [(.95, 0), (1.18, .45), (1.30, 1.05), (1.34, 1.55)]; P = lambda i, l: (lv[l][0] * math.cos(math.pi * i / n + math.pi), .55 * lv[l][0] * math.sin(math.pi * i / n + math.pi), lv[l][1])
    for l in range(3):
        for i in range(n): m.face([P(i, l), P(i + 1, l), P(i + 1, l + 1), P(i, l + 1)], [(0, 0), (.3, 0), (.3, 1), (0, 1)], "bamboo", mul(STRAW, (.82, 1.02)[(i + l) % 2]), True)
    for i in range(n): m.pole(P(i, 3), P(i + 1, 3), .09, strip="white", tint=ROPE_D if i % 2 else ROPE, n=6, caps=False)
    m.pole((-1.3, 0, 1.6), (0, 0, 2.25), .055, strip="white", tint=ROPE, n=6, caps=False); m.pole((1.3, 0, 1.6), (0, 0, 2.25), .055, strip="white", tint=ROPE, n=6, caps=False)
    slab(m, -.86, .26, .86, 1.24, -.86, .06, .18, (.70, .46, .26)); slab(m, -.79, .32, .79, 1.18, -.90, .06, .15, CREAM_); return m


def ui_disc():
    """A turning wheel of bamboo for one letter, 3 across: a ring of canes, a pale middle, three knobs to turn it by."""
    from bamboo import BAM, STRAW; m = Model("ui_disc"); n = 24
    for i in range(n): a, b = math.tau * i / n, math.tau * (i + 1) / n; m.pole((1.32 * math.cos(a), 0, 1.5 + 1.32 * math.sin(a)), (1.32 * math.cos(b), 0, 1.5 + 1.32 * math.sin(b)), .14, strip="bamboo", tint=mul(BAM, 1 + .12 * (i % 2)), n=8, caps=False)
    ring_(m, (0, 1.5), 0, 1.22, -.02, .1, mul(STRAW, .9)); ring_(m, (0, 1.5), 0, 1.02, -.08, .1, CREAM_)
    for k in range(8): a = math.tau * (k + .5) / 8; m.pole((1.32 * math.cos(a) * .93, -.14, 1.5 + 1.32 * math.sin(a) * .93), (1.32 * math.cos(a) * 1.10, -.14, 1.5 + 1.32 * math.sin(a) * 1.10), .07, strip="white", tint=(.86, .66, .36), n=6)
    return m


def ui_medal(): return ui_badge((.20, .38, .80), "ui_medal", "star")


def ui_badge_teach(): return ui_badge((.62, .22, .46), "ui_badge_teach", "book")


def ui_schoolboard():
    """The board of the open school, 10.4 x 5: dark green in a carved wooden frame, a pointed crown with a star, a ledge for chalk."""
    m = Model("ui_schoolboard"); slab(m, -5.1, .3, 5.1, 4.5, .1, .4, .2, OAK_D); slab(m, -5.0, .4, 5.0, 4.4, .05, .1, .16, OAK); slab(m, -4.72, .66, 4.72, 4.14, .02, .1, .12, GOLD); slab(m, -4.64, .74, 4.64, 4.06, 0, .1, .10, (.10, .30, .24)); a = [(2.4 * math.cos(math.pi * i / 16), 4.38 + .56 * math.sin(math.pi * i / 16)) for i in range(17)]; flat(m, a, .06, OAK); star(m, (0, 0, 4.62), (1, 0, 0), (0, 0, 1), .24, GOLD, TEAL, 8)
    m.box((0, -.1, .34), (10.2, .4, .16), "wood", mul(OAK, 1.1), .03); [m.box((x, -.24, .45), (.34, .07, .07), "white", c, .02) for x, c in ((-1.0, (1, 1, 1)), (-.5, (1, .9, .5)), (.6, (.7, .9, 1)))]
    for i in range(15): z = 4.27; [star(m, (-4.7 + .672 * i, 0, z), (1, 0, 0), (0, 0, 1), .09, SAND_L, GOLD, 8)]
    return m


def ui_feastwheel():
    """The wheel of the six quarters without its stand, 6 x 6: six fields of soft colours, a golden rim with lamps, a hub; the pictures are the game's."""
    m = Model("ui_feastwheel"); c = (0, 3); n = 72; F = [(.62, .84, .96), (1.0, .84, .62), (.94, .74, .58), (.70, .88, .62), (.62, .62, .90), (.98, .90, .66)]
    for i in range(6):
        P = [(0, 3)] + [(2.62 * math.cos(math.tau * (i / 6 + k / 60) + math.pi / 3), 3 + 2.62 * math.sin(math.tau * (i / 6 + k / 60) + math.pi / 3)) for k in range(11)]; flat(m, P, .05, F[i])
    for i in range(6): t = math.tau * i / 6 + math.pi / 3; m.pole((0, .02, 3), (2.7 * math.cos(t), .02, 3 + 2.7 * math.sin(t)), .055, strip="white", tint=GOLD, n=7)
    ring_(m, c, 2.60, 2.96, 0, .2, OAK_D); ring_(m, c, 2.86, 2.98, -.03, .1, GOLD); ring_(m, c, 2.58, 2.68, -.03, .1, GOLD); [m.lathe((2.77 * math.cos(math.tau * i / 24), -.10, 3 + 2.77 * math.sin(math.tau * i / 24) - .07), [(0, 0), (.08, .03), (.08, .10), (0, .14)], 8, "white", (1, .92, .60)) for i in range(24)]
    ring_(m, c, 0, .52, -.06, .1, GOLD); ring_(m, c, 0, .40, -.09, .1, TEAL); star(m, (0, -.12, 3), (1, 0, 0), (0, 0, 1), .30, GOLD, SAND_L, 8); return m


def ui_wheelstand():
    """The stand of the wheel, 5 x 3: two carved legs on a base."""
    m = Model("ui_wheelstand"); [flat(m, [(s * .35, 2.9), (s * .75, 2.9), (s * 2.1, .4), (s * 1.4, .4)], .1, OAK) for s in (-1, 1)]; [flat(m, [(s * .45, 2.8), (s * .62, 2.8), (s * 1.86, .5), (s * 1.62, .5)], .06, GOLD) for s in (-1, 1)]; slab(m, -2.5, 0, 2.5, .50, .05, .4, .12, OAK_D); slab(m, -2.4, .08, 2.4, .42, 0, .1, .08, TEAL); [star(m, (x, -.03, .25), (1, 0, 0), (0, 0, 1), .13, SAND_L, GOLD, 8) for x in (-1.8, -.9, 0, .9, 1.8)]; return m


def lastdoor(open_, name):
    """The last golden door, 8 x 6: a turquoise arch, five empty round seats for light along it, two golden wings (or, open, the warm light of the feast)."""
    m = Model(name); a = arch(0, 4.4, .3, 4.9, 14); slab(m, -3.9, 0, 3.9, 5.9, .4, .4, .3, SAND_D); slab(m, -3.8, .08, 3.8, 5.8, .36, .1, .26, SAND_L); slab(m, -3.5, .3, 3.5, 5.55, .32, .1, .2, TEAL); [star(m, (s * x, .28, z), (1, 0, 0), (0, 0, 1), .26, SAND_L, GOLD, 8) for s in (-1, 1) for x, z in ((3.05, .9), (3.05, 1.9), (3.05, 5.0))]
    flat(m, a, .26, (1.0, .90, .60) if open_ else mul(GOLD, .92)); m.push((0, .24, 0)); m.frame((-3.9, 0), (3.9, 0), [(p + 3.9, q) for p, q in a], .20, .14, GOLD, "white"); m.pop()
    if open_:
        for i in range(9): t = math.pi * (i + .5) / 9; flat(m, [(0, .6), (3.0 * math.cos(t - .06), .6 + 3.4 * math.sin(t - .06)), (3.0 * math.cos(t + .06), .6 + 3.4 * math.sin(t + .06))], .22, (1, .97, .80))
        for s in (-1, 1): flat(m, [(s * 2.2, .3), (s * 2.75, .05), (s * 2.75, 3.4), (s * 2.2, 3.1)], .1, mul(GOLD, .86))
    else:
        for s in (-1, 1):
            for z in (1.0, 2.2, 3.3): star(m, (s * 1.05, .20, z), (1, 0, 0), (0, 0, 1), .44, (1, .92, .60), mul(GOLD, .7), 8); star(m, (s * 1.05, .18, z), (1, 0, 0), (0, 0, 1), .22, TEAL, GOLD, 8)
            m.lathe((s * .22, .16, 1.9), [(0, 0), (.09, .04), (.09, .12), (0, .16)], 9, "white", (1, .95, .7))
        m.pole((0, .22, .3), (0, .22, 5.0), .03, strip="white", tint=mul(GOLD, .6), n=5)
    for i in range(5): t = math.pi * (.14 + .18 * i); x, z = 2.86 * math.cos(t), 3.1 + 2.30 * math.sin(t); ring_(m, (x, z), .26, .38, .16, .1, GOLD); ring_(m, (x, z), 0, .28, .18, .1, OAK_D)
    m.box((0, 0, .12), (8.0, .6, .24), "white", GOLD, .03); return m


def ui_lastdoor(): return lastdoor(False, "ui_lastdoor")
def ui_lastdoor_open(): return lastdoor(True, "ui_lastdoor_open")


if __name__ == "__main__":
    out = sys.argv[sys.argv.index("--") + 1]; os.makedirs(out, exist_ok=True)
    for f, (w, h, x, z) in {**{f: (420, 420, 3.2, 3.2) for f in (ui_sail_sun, ui_sail_waves, ui_sail_stripes)}, ui_kite_a: (130, 330, .28, .71), ui_kite_b: (130, 330, .28, .71), ui_shaft: (200, 420, .66, 1.38), ui_bud: (300, 260, 2.8, 2.4), ui_lily: (380, 300, 2.9, 2.2), ui_fly: (300, 260, .56, .48), ui_scoop: (600, 360, 3.4, 2.0), **{f: (400, 512, 2.5, 3.3) for f in (ui_badge_bamboo, ui_badge_memory, ui_badge_key, ui_badge_reader, ui_badge_inventor, ui_badge_fly, ui_badge_lily, ui_badge_crystal, ui_badge_lantern, ui_badge_cloud, ui_badge_winch, ui_badge_gondola, ui_badge_compass, ui_badge_wind, ui_badge_sail, ui_badge_rope, ui_badge_mill, ui_badge_gate, ui_badge_clock, ui_badge_cog, ui_badge_tower, ui_badge_drop, ui_badge_wheel, ui_badge_cave, ui_badge_flower)}, ui_raft: (560, 380, 3.5, 2.4), ui_peg: (420, 420, 2.7, 2.7), ui_badge_lens: (400, 512, 2.5, 3.3), ui_badge_hang: (400, 512, 2.5, 3.3), ui_isleplank: (640, 330, 3.4, 1.7), ui_seaglass: (1300, 800, 10.4, 6.4), ui_bamboosign: (640, 340, 3.3, 1.75), ui_leafveil: (680, 440, 3.7, 2.3), ui_basket: (520, 470, 2.95, 2.6), ui_disc: (560, 560, 3.1, 3.05), **{f: (400, 512, 2.5, 3.3) for f in (ui_badge_leaf, ui_badge_lift)}, **{f: (400, 512, 2.5, 3.3) for f in (ui_badge_link, ui_badge_mallet, ui_badge_planks, ui_badge_bridge)}, ui_schoolboard: (1300, 640, 10.4, 5), ui_feastwheel: (760, 760, 6, 6), ui_wheelstand: (640, 390, 5, 3), ui_lastdoor: (1000, 740, 8, 5.9), ui_lastdoor_open: (1000, 740, 8, 5.9), **{f: (230, 420, 1.42, 2.62) for f in (ui_key_a, ui_key_b, ui_key_c, ui_key_d, ui_key_e, ui_key_f)}, ui_sixchest: (1150, 590, 9.3, 4.7), ui_sixchest_open: (1150, 590, 9.3, 4.7), ui_bigstar: (560, 560, 4, 4), ui_thinker: (1250, 680, 10, 5.4), ui_testbox: (1100, 820, 8.7, 6.4), ui_testbox_shut: (1100, 820, 8.7, 6.4), ui_badge: (330, 440, 2.4, 3.2), ui_medal: (330, 440, 2.4, 3.2), ui_badge_teach: (330, 440, 2.4, 3.2), **{f: (350, 500, 1.84, 2.62) for f in (ui_pal_a, ui_pal_b, ui_pal_c, ui_pal_d, ui_pal_e, ui_pal_f)}, ui_clock: (900, 980, 6.7, 7.3), ui_clockhand: (110, 400, .72, 2.62), ui_curtain: (300, 360, 2.72, 3.26), ui_stairs: (330, 360, 2.6, 2.84), ui_starglobe: (320, 400, 2.2, 2.75), ui_engine: (420, 320, 2.9, 2.2), ui_wagon: (480, 464, 2.42, 2.3), ui_arm: (400, 184, 2.0, .9), ui_bluelamp: (260, 360, .95, 1.27), ui_drawer: (420, 240, 2.9, 1.65), ui_drawer_open: (420, 240, 2.9, 1.65), ui_keyplate: (240, 430, 1.4, 2.52), ui_floors: (720, 820, 5.8, 6.6), ui_cage: (300, 356, 1.6, 1.95), ui_drum: (300, 500, 2.12, 3.5), ui_bolt: (300, 80, 1.9, .5), ui_desk: (780, 520, 6, 4), ui_dial: (800, 800, 6.6, 6.6), ui_pointer: (180, 165, 1.2, 1.1), ui_domeframe: (1200, 606, 10.4, 5.25), ui_moonball: (360, 400, 1.8, 2.04), ui_mirror: (320, 320, 2, 2), ui_mirrorstand: (352, 352, 2.2, 2.2), ui_brush: (300, 300, 2, 2), ui_orbbase: (420, 200, 2.2, 1), ui_ring: (460, 460, 3, 3), ui_skyframe: (1300, 588, 10.4, 4.7), ui_moon: (260, 260, 2, 2), ui_hills: (600, 216, 5, 1.8), ui_streak: (360, 168, 3, 1.4), ui_scope: (760, 760, 4, 4), ui_skymap: (640, 640, 4, 4), ui_skyslice: (300, 370, 1.4, 1.72), ui_starlamp: (400, 520, 1.2, 1.56), ui_cog: (360, 360, 3, 3), ui_cogface: (260, 260, 2, 2), ui_cogboard: (1300, 588, 10.4, 4.7), ui_tube: (240, 532, 1.8, 4), ui_valve: (260, 260, 2, 2), ui_claw: (380, 380, 2.5, 2.5), ui_claw_shut: (380, 380, 2.5, 2.5), ui_skiff: (700, 280, 5.2, 2.08), ui_fountain: (1300, 600, 10.4, 4.8), ui_room: (420, 518, 3.0, 3.7), ui_tile: (360, 360, 3, 3), ui_chip: (300, 300, 3, 3), ui_book: (1520, 800, 15.2, 7.8), ui_box: (480, 420, 3.0, 2.62), ui_chest: (1180, 640, 11.3, 6.0), ui_lock: (264, 374, 2.5, 3.55), ui_lock_open: (264, 374, 2.5, 3.98), ui_sail: (480, 384, 4.2, 3.36), ui_inkpot: (300, 348, 1.62, 1.88), ui_counter: (1600, 320, 20, 4), ui_sixmap: (1200, 800, 6, 4), ui_cloth: (300, 375, 2.4, 3.0), ui_cloth_b: (300, 375, 2.4, 3.0), ui_sign: (432, 264, 3.6, 2.2), ui_rag: (300, 240, 3.0, 2.4), ui_case: (1100, 580, 13.4, 7.05), ui_plank: (1000, 36, 12.5, .45), ui_cover: (240, 306, 2.24, 2.86), ui_cover_b: (240, 306, 2.24, 2.86), ui_cover_c: (240, 306, 2.24, 2.86), ui_cover_d: (240, 306, 2.24, 2.86), ui_rack: (372, 516, 3.44, 4.76), ui_cart: (360, 200, 3.1, 1.7), ui_tray: (1230, 306, 12.3, 3.05), ui_press: (640, 680, 6.3, 6.7), ui_press_plate: (430, 320, 4.2, 3.12), ui_crank: (300, 300, 3.0, 3.0), ui_pattern: (1024, 512, 8.0, 4.0), ui_bigcover: (980, 556, 9.7, 5.5), ui_door: (900, 640, 9.0, 6.4), ui_doorframe: (1150, 760, 11.5, 7.6), ui_doortile: (192, 248, 1.5, 1.94), ui_chisel: (320, 320, 3.0, 3.0), ui_potbig: (780, 560, 7.5, 5.2), ui_shard: (240, 200, 2.0, 1.64), ui_bowl: (220, 150, 2.0, 1.32), ui_bowlpaint: (220, 150, 2.0, 1.32), ui_wax: (260, 260, 2.4, 2.4), ui_waxblank: (260, 260, 2.4, 2.4), ui_wax_b: (260, 260, 2.4, 2.4), ui_wax_c: (260, 260, 2.4, 2.4), ui_waxblank_b: (260, 260, 2.4, 2.4), ui_waxblank_c: (260, 260, 2.4, 2.4), ui_letter: (900, 560, 9.1, 5.65), ui_gardenmap: (800, 500, 8.1, 5.05), ui_glass: (420, 420, 4.1, 4.1), ui_waterwheel: (680, 680, 5.7, 5.7), ui_paddle: (260, 196, 2.24, 1.66), ui_canaltile: (220, 220, 2.04, 2.04), ui_gate: (380, 420, 3.3, 3.5), ui_sluice: (230, 320, 1.94, 2.65), ui_sealhead: (240, 392, 2.2, 3.6)}.items():
        if len(sys.argv) > sys.argv.index("--") + 2 and f.__name__ not in sys.argv[sys.argv.index("--") + 2:]: continue
        reset(); m = f(); m.build(); sc = bpy.context.scene; sc.render.engine = 'BLENDER_EEVEE'; sc.render.film_transparent = True; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y = w, h
        l = bpy.data.objects.new('s', bpy.data.lights.new('s', 'SUN')); l.data.energy = 2.6; l.data.color = (1, .97, .90); l.rotation_euler = (.75, .25, 0); sc.collection.objects.link(l); wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (1, 1, 1, 1); wd.node_tree.nodes['Background'].inputs[1].default_value = .55
        c = bpy.data.objects.new('c', bpy.data.cameras.new('c')); c.data.type = 'ORTHO'; c.data.ortho_scale = max(x * 1.03, z * 1.03 * max(1, 1)) if w >= h else z * 1.03; c.location = (0, -20, z / 2 - (.25 if f is ui_book else 0) + (.08 if f is ui_book else 0)); c.rotation_euler = (math.pi / 2, 0, 0); sc.collection.objects.link(c); sc.camera = c; sc.eevee.taa_render_samples = 32; sc.render.filepath = os.path.join(out, m.name + ".png"); bpy.ops.render.render(write_still=True); print("UI", m.name)
