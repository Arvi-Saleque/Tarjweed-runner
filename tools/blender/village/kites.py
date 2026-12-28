"""The kites of stage 1 (levels 1.11 and 1.12): the repaired red and green one with the golden star, four that carry
letters, their ribbons and the spool. A kite stands in the xz plane and looks to -y (Godot: +z)."""
import math
from kit import *

ALL = ["kite_star", "kite_a", "kite_b", "kite_c", "kite_d", "kite_ribbon", "kite_spool", "kite_frame", "kite_patch", "gold_star", "kite_bare", "sky_ring", "kite_stick", "kite_paper_b", "kite_paper_c", "kite_paper_d", "kite_ribbon_b", "kite_ribbon_c"]
RED, TEAL, GOLD, CANE, CREAM = (.88, .16, .16), (.03, .56, .50), (1, .74, .16), (.86, .68, .36), (1, .95, .82)
T, B, L, R = (0, .66), (0, -.78), (-.66, .06), (.66, .06)
UV = [(.2, .2), (.8, .2), (.8, .8), (.2, .8)]


def bow(x, z): return -.045 * (1 - min(1, (abs(x) / .66 + abs(z) / .72)))   # the paper is a little full of wind
def sheet(m, pts, tint, y=0, n=5):
    """A triangle or a quad in the xz plane, cut fine so that it can bulge, seen from both sides."""
    q = pts if len(pts) == 4 else [pts[0], pts[1], pts[2], pts[2]]
    f = lambda u, v: tuple((q[0][i] * (1 - u) + q[1][i] * u) * (1 - v) + (q[3][i] * (1 - u) + q[2][i] * u) * v for i in (0, 1))
    for i in range(n):
        for j in range(n):
            c = [f(*a) for a in ((i / n, j / n), ((i + 1) / n, j / n), ((i + 1) / n, (j + 1) / n), (i / n, (j + 1) / n))]; p = [(x, bow(x, z) + y, z) for x, z in c]
            m.face(p, UV, "white", [tint] * 4, True); m.face([(x, w + .006, z) for x, w, z in p][::-1], UV, "white", [mul(tint, .86)] * 4, True)


def rod(m, a, b, r=.017, y=-.012): n = 6; [m.pole((x0, bow(x0, z0) + y, z0), (x1, bow(x1, z1) + y, z1), r, tint=CANE, n=7, caps=False) for (x0, z0), (x1, z1) in ((tuple(a[i] + (b[i] - a[i]) * k / n for i in (0, 1)), tuple(a[i] + (b[i] - a[i]) * (k + 1) / n for i in (0, 1))) for k in range(n))]


def frame(m):
    for a, b in ((T, R), (R, B), (B, L), (L, T), (T, B), (L, R)): rod(m, a, b)
    for x, z in (T, B, L, R): m.lathe((x, -.012, z - .035), [(0, 0), (.040, .015), (.046, .035), (.040, .055), (0, .07)], 9, "white", GOLD)


def star(m, r, y, at=(0, 0), tint=GOLD):
    P = [((r if k % 2 == 0 else r * .42) * math.sin(math.pi * k / 5) + at[0], (r if k % 2 == 0 else r * .42) * math.cos(math.pi * k / 5) + at[1]) for k in range(10)]
    for k in range(10):
        a, b = P[k], P[(k + 1) % 10]; c = (at[0], bow(*at) + y - .022, at[1]); p = [c, (b[0], bow(*b) + y, b[1]), (a[0], bow(*a) + y, a[1])]; m.face(p, UV[:3], "white", [tint if k % 2 else mul(tint, .86)] * 3, False)


def kite_bare(): return kite_star("kite_bare", False)
def kite_star(name="kite_star", shine=True):
    m = Model(name); mid = [(a[0] * .52, a[1] * .52) for a in (T, R, B, L)]; out = [T, R, B, L]
    for k in range(4): sheet(m, [out[k], out[(k + 1) % 4], mid[(k + 1) % 4], mid[k]], RED if k % 2 == 0 else mul(RED, .93))
    sheet(m, [mid[0], mid[1], mid[2], mid[3]], TEAL, n=8); frame(m); shine and star(m, .27, -.030, (0, .0)); return m


def letter_kite(name, a, b, canes=True):
    m = Model(name); [sheet(m, [p, q, (0, 0)], c) for p, q, c in ((T, R, a), (R, B, mul(a, .92)), (B, L, a), (L, T, mul(a, .92)))]; canes and frame(m)
    for x, z in ((0, .53), (0, -.60), (-.53, .05), (.53, .05)):
        for k in range(5): t = math.tau * k / 5; m.lathe((x + .042 * math.cos(t), bow(x, z) - .022, z + .042 * math.sin(t) - .02), [(0, 0), (.026, .008), (.026, .032), (0, .04)], 7, "white", b)
    return m


def kite_a(): return letter_kite("kite_a", RED, GOLD)
def kite_b(): return letter_kite("kite_b", (.44, .20, .66), GOLD)
def kite_c(): return letter_kite("kite_c", (.05, .50, .72), CREAM)
def kite_d(): return letter_kite("kite_d", (.96, .50, .12), CREAM)


def kite_paper_b(): return letter_kite("kite_paper_b", (.44, .20, .66), GOLD, False)   # (the papers of the kites b, c, d, before they are on a frame)
def kite_paper_c(): return letter_kite("kite_paper_c", (.05, .50, .72), CREAM, False)
def kite_paper_d(): return letter_kite("kite_paper_d", (.96, .50, .12), CREAM, False)


def kite_stick():
    """One split cane of a kite, 1.44 m along z, its middle at the origin."""
    m = Model("kite_stick"); m.pole((0, 0, -.72), (0, 0, .72), .030, .026, tint=CANE, n=9); [m.lathe((0, 0, z), [(.029, 0), (.036, .008), (.036, .022), (.029, .03)], 9, "wood", mul(CANE, .8)) for z in (-.42, -.02, .38)]; return m


def kite_ribbon_b(): return kite_ribbon("kite_ribbon_b", GOLD, (.52, .26, .74))
def kite_ribbon_c(): return kite_ribbon("kite_ribbon_c", (.12, .58, .86), (.98, .52, .16))
def kite_ribbon(name="kite_ribbon", one=RED, two=TEAL):
    """Two ribbons, 1.7 m, hanging from the origin down -z; the breeze moves them in the game (alpha: how loose)."""
    m = Model(name); n = 22
    for s, c, w in ((-1, one, .055), (1, two, .050)):
        for k in range(n):
            f = lambda t: (s * (.02 + .10 * t) + .03 * math.sin(t * 6 + s), 0, -1.7 * t * (1 if s < 0 else .86)); a, b = f(k / n), f((k + 1) / n); q = [(a[0] - w, 0, a[2]), (a[0] + w, 0, a[2]), (b[0] + w, 0, b[2]), (b[0] - w, 0, b[2])]
            m.face(q[::-1], UV, "white", [c] * 4, True); m.face([(x, .004, z) for x, _, z in q], UV, "white", [mul(c, .85)] * 4, True)
    return m


def kite_spool():
    """The wooden spool with its string, lying along x, 0.62 m."""
    m = Model("kite_spool"); W = (.70, .44, .22); m.push((0, 0, .15), 0, 1, 0, math.pi / 2)
    m.lathe((0, 0, -.31), [(0, 0), (.026, .0), (.030, .02), (.030, .60), (.026, .62), (0, .62)], 10, "wood", W); [m.lathe((0, 0, z), [(.03, 0), (.145, 0), (.15, .015), (.145, .032), (.03, .032)], 20, "wood", mul(W, 1.1)) for z in (-.17, .138)]
    m.lathe((0, 0, -.14), [(.10, 0)] + [(.118 + .004 * (k % 2), .005 + .27 * k / 18) for k in range(19)] + [(.10, .28)], 20, "white", CREAM); m.pop(); return m


def kite_frame(): m = Model("kite_frame"); frame(m); return m
def kite_patch(): m = Model("kite_patch"); mid = [(a[0] * .52, a[1] * .52) for a in (T, R, B, L)]; sheet(m, [B, L, mid[3], mid[2]], RED); return m
def gold_star(): m = Model("gold_star"); star(m, .27, 0); star(m, .27, .03, tint=mul(GOLD, .8)); return m


def sky_ring():
    """A golden ring to fly through, 2.5 m wide, in the xz plane, wound with cream bands."""
    m = Model("sky_ring"); n = 40; P = [(1.22 * math.cos(math.tau * k / n), 0, 1.22 * math.sin(math.tau * k / n)) for k in range(n)]
    for k in range(n): band = k % 5 == 0; m.pole(P[k], P[(k + 1) % n], .092 if band else .075, tint=CREAM if band else GOLD, n=9, caps=False)
    return m
