"""Levels 1.14 and 1.15: the sweet stall and what a sweet maker works with, a quiet hall of three arches (nobody in it, no
throne), closed gifts, the boards of the three signs, the great golden book of letters."""
import math, random
from kit import *
from buildings import awning
from stage1 import ring, shell, lid, plaque, RIM, RIM_D, FACE, OAK

ALL = ["sweet_stall", "sweet_dough", "rolling_pin", "sweet_mould", "sweet_disc", "sweet_pearl", "sweet_box", "sweet_lid", "hall_arcade", "hall_rug", "hall_lamp", "gift_chest", "gift_bundle", "gift_jar", "flag_board_a", "flag_board_b", "flag_board_c", "gold_book"]
ROSE, SYRUP, MILK, PISTA, COCO = (.96, .46, .56), (.95, .56, .12), (1.0, .97, .90), (.62, .80, .44), (.98, .94, .86)
SAND, SAND_D = (.93, .82, .64), (.78, .63, .45)


def ball(m, x, y, z, r, c, n=10, k=6): m.lathe((x, y, z), [(r * math.sin(math.pi * i / k), -r * math.cos(math.pi * i / k)) for i in range(k + 1)], n, "white", c)


def coil(m, x, y, z, r, c):
    """One jalebi: a flat spiral."""
    P = [(x + r * (1 - .72 * i / 26) * math.cos(i * .62), y + r * (1 - .72 * i / 26) * math.sin(i * .62), z) for i in range(27)]; [m.pole(a, b, .030, strip="white", tint=c, n=5, caps=False) for a, b in zip(P, P[1:])]


def tray(m, x, y, z, w, d): m.box((x, y, z + .02), (w, d, .04), "white", (.86, .88, .92), .012); [m.box((x, y + s * d / 2, z + .05), (w, .03, .07), "white", (.72, .75, .82), .006) for s in (-1, 1)]; [m.box((x + s * w / 2, y, z + .05), (.03, d, .07), "white", (.72, .75, .82), .006) for s in (-1, 1)]


def sweet_stall():
    """The sweet shop, 5.6 m wide, its front to -y, open at the back: red and white cloth, a counter (top 1.0) with trays."""
    m = Model("sweet_stall"); W = 5.6; wd = (.74, .46, .28)
    for x in (-W / 2 + .1, W / 2 - .1):
        for y, h in ((-1.05, 2.75), (1.0, 2.95)): m.pole((x, y, 0), (x, y, h), .075, tint=wd, n=9); m.lathe((x, y, 0), [(.15, 0), (.16, .12), (.09, .18)], 9, "stone", (.86, .80, .72)); m.lathe((x, y, h), [(.08, 0), (.12, .06), (.05, .16), (0, .18)], 9, "white", RIM)
    awning(m, 0, -1.55, 0.0, W + .7, 2.62, 3.30, RED, WHITE, 14, .30); m.push((0, 0, 0), math.pi); awning(m, 0, -1.25, 0.0, W + .7, 2.80, 3.30, RED, WHITE, 14, .18); m.pop(); m.pole((-W / 2 - .3, 0, 3.30), (W / 2 + .3, 0, 3.30), .05, tint=wd, n=7)
    m.box((0, -.62, .47), (W - .1, .10, .88), "wood", (.16, .50, .50), .01, u_m=2.4); m.box((0, -.35, .96), (W + .1, .86, .08), "wood", mul(WOOD, 1.05), .02, u_m=2.4); m.box((0, -.678, .50), (W - .3, .012, .34), "border", (1, .92, .74), u_m=um("border", .34))
    for i in range(14): x0 = -W / 2 + W * i / 14; c = (ROSE, MILK)[i % 2]; q = [(x0, -.79, 1.0), (x0, -.79, .84), (x0 + W / 28, -.79, .74), (x0 + W / 14, -.79, .84), (x0 + W / 14, -.79, 1.0)]; m.face(q, [(0, .5)] * 5, "white", c); m.face(q[::-1], [(0, .5)] * 5, "white", mul(c, .8))
    tray(m, -1.95, -.46, 1.0, 1.05, .52); [coil(m, -2.28 + .33 * (k % 3), -.60 + .28 * (k // 3), 1.07 + .0 * k, .135, SYRUP) for k in range(6)]; [coil(m, -2.12 + .33 * k, -.46, 1.13, .13, mul(SYRUP, 1.06)) for k in range(2)]
    tray(m, -.72, -.46, 1.0, .95, .52)
    for l, (a, b) in enumerate(((4, 2), (3, 1))):
        for i in range(a):
            for j in range(b): ball(m, -.72 + (i - (a - 1) / 2) * .21, -.46 + (j - (b - 1) / 2) * .22, 1.14 + .16 * l, .105, MILK)
    tray(m, .55, -.46, 1.0, .95, .52)
    for l, (a, b) in enumerate(((4, 2), (3, 1))):
        for i in range(a):
            for j in range(b): ball(m, .55 + (i - (a - 1) / 2) * .21, -.46 + (j - (b - 1) / 2) * .22, 1.14 + .16 * l, .105, (COCO, (.86, .62, .36))[(i + j) % 2])
    tray(m, 1.85, -.46, 1.0, 1.10, .52)
    for i in range(4):
        for j in range(2): m.box((1.46 + .26 * i, -.58 + .24 * j, 1.09), (.19, .17, .10), "white", (PISTA, ROSE)[(i + j) % 2], .02, tilt=(0, 0)); m.box((1.46 + .26 * i, -.58 + .24 * j, 1.145), (.10, .08, .012), "white", (.94, .95, .98))
    m.box((0, .90, 1.05), (W - .4, .30, .06), "wood", wd, .01); m.box((0, .90, .50), (W - .4, .30, .06), "wood", wd, .01)
    for k, c in enumerate((ROSE, PISTA, SYRUP, MILK, ROSE, PISTA)): m.lathe((-2.0 + .8 * k, .90, 1.08), [(0, 0), (.15, 0), (.16, .03), (.16, .26), (.13, .32), (.13, .36), (0, .37)], 12, "white", [c, c, c, c, mul(c, .9), RIM, RIM])
    return m


def sweet_dough():
    """A lump of soft dough, 1 m across and .3 high; the game presses it flat."""
    m = Model("sweet_dough"); C = (1.0, .93, .78); m.lathe((0, 0, 0), [(.44, 0), (.49, .03), (.50, .10), (.48, .17), (.42, .235), (.30, .28), (.15, .297), (0, .30)], 34, "white", [mul(C, k) for k in (.84, .92, .97, 1, 1, 1, 1, 1)]); m.baked = True; return m


def rolling_pin():
    """The wooden pin, 1.9 m along x, its middle at the origin."""
    m = Model("rolling_pin"); W = (.86, .62, .38); m.push((0, 0, 0), 0, 1, 0, math.pi / 2); m.lathe((0, 0, -.95), [(0, 0), (.05, .01), (.07, .06), (.055, .20), (.05, .28), (.10, .29), (.135, .32), (.14, .95), (.135, 1.58), (.10, 1.61), (.05, 1.62), (.055, 1.70), (.07, 1.84), (.05, 1.89), (0, 1.90)], 20, "wood", W); [m.lathe((0, 0, z), [(.139, 0), (.145, .01), (.145, .05), (.139, .06)], 20, "white", (.84, .24, .20)) for z in (-.56, .50)]; m.pop(); return m


def sweet_mould():
    """A round wooden mould lying on its back, 1.1 m wide, a short handle to -y; the letter's frame goes on it (z .16)."""
    m = Model("sweet_mould"); W = (.74, .46, .26); m.lathe((0, 0, 0), [(0, 0), (.50, 0), (.56, .03), (.58, .09), (.56, .14), (.50, .16), (0, .16)], 34, "wood", [W, W, W, mul(W, 1.1), mul(W, 1.15), W, W])
    m.pole((0, -.52, .08), (0, -1.02, .08), .085, .070, tint=mul(W, .92), n=10); ball(m, 0, -1.05, .08, .105, mul(W, 1.12))
    for k in range(18): a = math.tau * k / 18; m.lathe((.545 * math.cos(a), .545 * math.sin(a), .125), [(0, 0), (.026, .012), (.018, .034), (0, .04)], 6, "white", RIM)
    return m


def sweet_disc():
    """The flat sweet that takes the print, 1.2 m wide, .12 high, its edge pinched."""
    m = Model("sweet_disc"); C = (1.0, .93, .78); m.lathe((0, 0, 0), [(.54, 0), (.56, .05), (.55, .09), (.50, .105), (0, .105)], 40, "white", [mul(C, k) for k in (.82, .92, .97, 1, 1)])
    for k in range(24): a = math.tau * k / 24; ball(m, .555 * math.cos(a), .555 * math.sin(a), .062, .062, [mul(C, q) for q in (.78, .84, .90, .97, 1, 1, 1)], 8, 6)
    m.baked = True; return m


def sweet_pearl(): m = Model("sweet_pearl"); ball(m, 0, 0, 0, .15, [(.03, .44, .28), (.04, .52, .34), (.05, .60, .40), (.10, .68, .46), (.22, .78, .56), (.40, .88, .68), (.6, .95, .8)], 18, 6); m.baked = True; return m


def sweet_box():
    """A paper box of sweets, 1.5 x 1.1 m, .42 high, open."""
    m = Model("sweet_box"); W, D, H = 1.5, 1.1, .42; c = (.90, .22, .30); m.box((0, 0, .02), (W, D, .04), "white", mul(c, .8), .004)
    for s in (-1, 1): m.box((s * (W / 2 - .02), 0, H / 2), (.04, D, H), "white", c, .006); m.box((0, s * (D / 2 - .02), H / 2), (W, .04, H), "white", c, .006)
    m.box((0, -D / 2 - .003, H / 2), (W - .1, .008, .20), "border", (1, .92, .72), u_m=um("border", .20)); [m.box((0, s * (D / 2 - .02), H), (W + .02, .055, .03), "white", RIM, .006) for s in (-1, 1)]; [m.box((s * (W / 2 - .02), 0, H), (.055, D + .02, .03), "white", RIM, .006) for s in (-1, 1)]; k = 0
    for i in range(5):
        for j in range(3): x, y = -.54 + .27 * i, -.30 + .30 * j; ball(m, x, y, .22, .125, (MILK, PISTA, SYRUP, COCO, ROSE)[(i + 2 * j) % 5], 10, 6)
    return m


def sweet_lid():
    """The lid of that box, its middle at the origin (the underside at z 0); a round place for the seal."""
    m = Model("sweet_lid"); W, D = 1.58, 1.18; c = (.90, .22, .30); m.box((0, 0, .05), (W, D, .10), "white", c, .015); [m.box((0, s * (D / 2 - .06), .102), (W - .10, .05, .01), "white", RIM, .0) for s in (-1, 1)]; [m.box((s * (W / 2 - .06), 0, .102), (.05, D - .16, .01), "white", RIM, .0) for s in (-1, 1)]
    m.lathe((0, 0, .10), [(.50, 0), (.50, .012), (0, .012)], 34, "white", (1, .95, .84)); return m


def hall_arcade():
    """A wall of three pointed arches on slender columns, 11 m wide, 5 m high, its front to -y: the sky stands in them."""
    m = Model("hall_arcade"); T = .5; A = [arch(x, 2.5, 0, 3.75, 10, .04) for x in (-3.4, 0, 3.4)]; out = [(-5.5, 0), (5.5, 0), (5.5, 5.0), (-5.5, 5.0)]
    hole = lambda l: l if area(l) < 0 else l[::-1]
    m.panel((0, -T / 2, 0), (1, 0, 0), (0, 0, 1), out, [hole(a) for a in A], "plaster", SAND, 3.0, 1.0, grad=(mul(SAND, .82), SAND))
    for a in A:
        for (x0, z0), (x1, z1) in zip(a, a[1:]): q = [(x0, -T / 2, z0), (x0, T / 2, z0), (x1, T / 2, z1), (x1, -T / 2, z1)]; m.face(q, [(0, .2), (.2, .2), (.2, .8), (0, .8)], "plaster", mul(SAND, .86)); m.face(q[::-1], [(0, .2), (.2, .2), (.2, .8), (0, .8)], "plaster", mul(SAND, .86))
    for x in (-3.4, 0, 3.4): m.frame((-5.5, -T / 2), (5.5, -T / 2), [(p + 5.5, z) for p, z in arch(x, 2.5, 0, 3.75, 10, .04)], .16, .07, (1.0, .90, .72)); m.frame((-5.5, -T / 2), (5.5, -T / 2), [(p + 5.5, z) for p, z in arch(x, 2.92, 0, 4.12, 10, .04)], .10, .10, (.20, .54, .52), "border")
    for x in (-5.05, -1.7, 1.7, 5.05):
        y = -T / 2 - .24; m.box((x, y, .16), (.56, .56, .32), "stone", (.92, .84, .72), .04, u_m=1.6); m.lathe((x, y, .32), [(.24, 0), (.24, .06), (.17, .14), (.155, 1.1), (.15, 2.35), (.17, 2.42), (.24, 2.54), (.27, 2.62), (.27, 2.70)], 18, "stone", [(.96, .90, .80), (.96, .90, .80), (.98, .94, .86), (.98, .94, .86), (.98, .94, .86), RIM, (.96, .90, .80), RIM, (.96, .90, .80)], ribs=.05); m.box((x, y, 3.08), (.62, .60, .12), "stone", (.96, .88, .74), .02, u_m=1.6)
    m.box((0, -T / 2 - .06, 4.62), (11.0, .16, .40), "border", (.96, .80, .54), 0, u_m=um("border", .40)); m.box((0, -T / 2 - .10, 4.94), (11.2, .34, .16), "stone", (.96, .88, .74), .03, u_m=1.6); return m


def hall_rug():
    """A patterned rug, 6 x 3.4 m, lying."""
    m = Model("hall_rug"); W, D = 6.0, 3.4; m.box((0, 0, .012), (W, D, .024), "white", (.60, .12, .16), 0)
    for k, (i, h, c) in enumerate(((.06, .34, (1, .80, .50)), (.48, .22, (.52, .86, .80)))):
        w, d = W - 2 * i, D - 2 * i
        for s in (-1, 1): m.face([(-w / 2, s * d / 2 - (s > 0) * h, .026 + .001 * k), (w / 2, s * d / 2 - (s > 0) * h, .026 + .001 * k), (w / 2, s * d / 2 + (s < 0) * h, .026 + .001 * k), (-w / 2, s * d / 2 + (s < 0) * h, .026 + .001 * k)], [(0, .04), (w / um("border", h), .04), (w / um("border", h), .96), (0, .96)], "border", c); m.face([(s * w / 2 - (s > 0) * h, -d / 2, .027 + .001 * k), (s * w / 2 + (s < 0) * h, -d / 2, .027 + .001 * k), (s * w / 2 + (s < 0) * h, d / 2, .027 + .001 * k), (s * w / 2 - (s > 0) * h, d / 2, .027 + .001 * k)], [(0, .04), (0, .96), (d / um("border", h), .96), (d / um("border", h), .04)], "border", c)
    for x in (-1.5, 0, 1.5): m.lathe((x, 0, .024), [(.56, 0), (.56, .004), (0, .004)], 8, "white", (.95, .72, .34)); m.lathe((x, 0, .028), [(.42, 0), (.42, .004), (0, .004)], 8, "white", (.12, .42, .44)); m.lathe((x, 0, .032), [(.20, 0), (.20, .004), (0, .004)], 8, "white", (.98, .90, .72))
    for s in (-1, 1): [m.box((s * (W / 2 + .06), -D / 2 + .1 + .16 * k, .010), (.14, .05, .012), "white", (.98, .90, .74)) for k in range(21)]
    return m


def hall_lamp():
    """A small clay oil lamp on a brass foot, 1.0 m, with its flame."""
    m = Model("hall_lamp"); B = (.90, .66, .26); m.lathe((0, 0, 0), [(.22, 0), (.23, .04), (.10, .09), (.045, .16), (.04, .52), (.07, .56), (.04, .60), (.045, .70), (.16, .76), (.20, .80), (.12, .80)], 16, "white", B); m.lathe((0, 0, .80), [(.05, 0), (.15, .03), (.17, .08), (.10, .13), (.05, .13)], 14, "white", (.80, .46, .30)); m.pole((.10, 0, .88), (.27, 0, .93), .05, .03, strip="white", tint=(.80, .46, .30), n=8); m.lathe((.28, 0, .93), [(0, 0), (.035, .03), (.030, .08), (.012, .15), (0, .19)], 9, "white", [(1, .62, .16), (1, .72, .22), (1, .86, .40), (1, .95, .70), (1, 1, .9)]); return m


def gift_chest():
    """A closed carved box, 1.1 m wide."""
    m = Model("gift_chest"); W = (.62, .34, .20); m.box((0, 0, .27), (1.1, .66, .50), "wood", W, .02, u_m=1.4); m.box((0, -.336, .27), (.98, .012, .26), "border", (1, .84, .54), u_m=um("border", .26)); m.push((0, 0, .53), 0, 1, 0, math.pi / 2); m.pop()
    n = 10; P = [(-.35 * math.cos(math.pi * k / n), .52 + .22 * math.sin(math.pi * k / n)) for k in range(n + 1)]
    for (y0, z0), (y1, z1) in zip(P, P[1:]): m.face([(-.57, y1, z1), (-.57, y0, z0), (.57, y0, z0), (.57, y1, z1)], [(0, .9), (0, .1), (1, .1), (1, .9)], "wood", mul(W, 1.16), True)
    for s in (-1, 1): q = [(s * .57, y, z) for y, z in P]; m.face(q if s < 0 else q[::-1], [(.5, .5)] * len(q), "wood", W)
    for x in (-.40, .40):
        for (y0, z0), (y1, z1) in zip(P, P[1:]): m.pole((x, y0, z0), (x, y1, z1), .032, strip="white", tint=RIM, n=5, caps=False)
        m.box((x, -.34, .27), (.07, .02, .50), "white", RIM, .004)
    m.box((0, -.35, .50), (.18, .04, .20), "white", RIM, .012); ball(m, 0, -.38, .48, .04, RIM_D); return m


def gift_bundle():
    """Something wrapped in a fine cloth, knotted on top, .8 m wide."""
    m = Model("gift_bundle"); c = (.20, .46, .66); m.lathe((0, 0, 0), [(.30, 0), (.40, .05), (.43, .20), (.38, .36), (.22, .47), (.07, .52), (.06, .56), (.13, .64), (.16, .70), (.02, .60)], 14, "white", [mul(c, .7), mul(c, .85), c, mul(c, 1.1), mul(c, 1.2), RIM, RIM, mul(c, 1.25), mul(c, 1.3), mul(c, .7)], ribs=.16)
    for k in range(10): a = math.tau * k / 10; ball(m, .425 * math.cos(a), .425 * math.sin(a), .20, .03, RIM, 6, 4)
    return m


def gift_jar(): m = Model("gift_jar"); m.lathe((0, 0, 0), [(.16, 0), (.18, .03), (.10, .08), (.26, .24), (.30, .40), (.24, .56), (.10, .66), (.09, .76), (.15, .82), (.13, .85), (.05, .84), (.06, .92), (0, .98)], 20, "white", [RIM, RIM, RIM_D, (.12, .44, .44), (.14, .52, .52), (.12, .44, .44), RIM, RIM, RIM, RIM_D, RIM, RIM, RIM]); return m


def plank(name, z0, z1, l, r):
    """One board of a way sign: from z0 to z1, its ends l and r (functions of z), .10 thick, looking to -y."""
    m = Model(name); W = {"a": (.84, .60, .36), "b": (.78, .54, .32), "c": (.88, .64, .40)}[name[-1]]; g = .012; p = [(l(z0), z0 + g), (r(z0), z0 + g), (r(z1), z1 - g), (l(z1), z1 - g)]
    m.face([(x, -.05, z) for x, z in p], [(0, .1), (.8, .1), (.8, .9), (0, .9)], "wood", W); m.face([(x, .05, z) for x, z in p][::-1], [(0, .1), (.8, .1), (.8, .9), (0, .9)], "wood", mul(W, .7))
    for (x0, a), (x1, b) in zip(p, p[1:] + p[:1]): m.face([(x0, -.05, a), (x0, .05, a), (x1, .05, b), (x1, -.05, b)][::-1], [(0, .2), (.1, .2), (.1, .8), (0, .8)], "wood", mul(W, .82))
    for x in (l((z0 + z1) / 2) + .12, r((z0 + z1) / 2) - .22): m.push((x, -.052, (z0 + z1) / 2), rx=math.pi / 2); m.lathe((0, 0, 0), [(.028, 0), (.02, .012), (0, .016)], 8, "white", (.40, .40, .44)); m.pop()
    return m


def flag_board_a(): return plank("flag_board_a", .20, .60, lambda z: -.80, lambda z: 1.05 - (z - .0) * .62)
def flag_board_b(): return plank("flag_board_b", -.20, .20, lambda z: -.80, lambda z: 1.05 - abs(z) * .62)
def flag_board_c(): return plank("flag_board_c", -.60, -.20, lambda z: -.80, lambda z: 1.05 + z * .62)


def gold_book():
    """The great open book of letters, 7.4 x 4.9 m, standing, its pages empty and flat, looking to -y; middle at the origin."""
    m = Model("gold_book"); W, H = 3.55, 4.6; P = (1.0, .965, .87)
    for s in (-1, 1):
        a = .10; X = lambda t: s * t * math.cos(a); Y = lambda t: -t * math.sin(a)
        m.push((0, .20, 0)); q = [(X(0), 0, -H / 2 - .16), (X(W + .18), Y(W + .18), -H / 2 - .16), (X(W + .18), Y(W + .18), H / 2 + .16), (X(0), 0, H / 2 + .16)]; m.face(q if s > 0 else q[::-1], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", (.06, .42, .30)); m.face(q[::-1] if s > 0 else q, [(0, 0), (1, 0), (1, 1), (0, 1)], "white", (.04, .30, .22)); m.pop()
        for k in range(4): y = .16 - .05 * k; w = W + .05 - .02 * k; q = [(X(0), y - .02, -H / 2 - .03 + .01 * k), (X(w), Y(w) + y - .02, -H / 2 - .03 + .01 * k), (X(w), Y(w) + y - .02, H / 2 + .03 - .01 * k), (X(0), y - .02, H / 2 + .03 - .01 * k)]; m.face(q if s > 0 else q[::-1], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", mul(P, .86 + .045 * k))
        n = 8
        for k in range(n): t0, t1 = W * k / n, W * (k + 1) / n; c = [mul(P, .80 + .20 * min(1, t / .7)) for t in (t0, t1, t1, t0)]; q = [(X(t0), Y(t0) - .02, -H / 2), (X(t1), Y(t1) - .02, -H / 2), (X(t1), Y(t1) - .02, H / 2), (X(t0), Y(t0) - .02, H / 2)]; m.face(q if s > 0 else q[::-1], [(0, 0), (1, 0), (1, 1), (0, 1)], "white", c if s > 0 else c[::-1], True)
        for t0, t1, z0, z1 in ((.16, W - .12, H / 2 - .17, H / 2 - .12), (.16, W - .12, -H / 2 + .12, -H / 2 + .17), (.16, .21, -H / 2 + .12, H / 2 - .12), (W - .17, W - .12, -H / 2 + .12, H / 2 - .12)): q = [(X(t0), Y(t0) - .028, z0), (X(t1), Y(t1) - .028, z0), (X(t1), Y(t1) - .028, z1), (X(t0), Y(t0) - .028, z1)]; m.face(q if s > 0 else q[::-1], [(0, .5)] * 4, "white", RIM)
        for z in (-H / 2 - .10, H / 2 + .10): m.box((X(W + .10), Y(W + .10) + .12, z), (.34, .10, .34), "white", RIM, .03, -s * a)
    m.pole((0, .16, -H / 2 - .16), (0, .16, H / 2 + .16), .10, strip="white", tint=RIM, n=10); m.bake(ground=False, rays=12); m.baked = True; return m
