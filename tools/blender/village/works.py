"""Levels 1.16 and 1.17: the empty throne of the true story, the frame of the floor of glass, a little fountain, and the
toy-like wooden workshop of dots (belt, gears, plate, crate)."""
import math
from kit import *
from stage1 import ring, shell, lid, plaque, RIM, RIM_D, FACE, OAK

ALL = ["throne", "glass_frame", "fountain", "toy_belt", "toy_gear", "work_plate", "letter_crate", "ferris_cabin"]
GOLDEN, GOLDEN_D, VELVET, VELVET_D = (1.0, .78, .30), (.78, .52, .14), (.10, .44, .34), (.06, .28, .22)
MARBLE = (.96, .94, .90)


def gem(m, x, y, z, r, c): m.push((x, y, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(r, 0), (r * 1.06, r * .25), (r * .62, r * .62), (0, r * .7)], 8, "white", [mul(c, .8), c, mul(c, 1.2), mul(c, 1.35)]); m.lathe((0, 0, -.004), [(r * 1.3, 0), (r * 1.3, r * .2), (r, r * .24)], 14, "white", GOLDEN); m.pop()


def throne():
    """A great empty throne on two steps, 3.2 m wide, 3.9 m high, its front to -y: gold work, green velvet, two small columns."""
    m = Model("throne")
    for k, (w, d, z) in enumerate(((3.3, 2.5, .10), (2.8, 2.1, .30))): m.box((0, .05 + .08 * k, z), (w, d, .20), "stone", MARBLE, .03, u_m=1.6); m.box((0, .05 + .08 * k - d / 2 - .004, z), (w - .12, .012, .13), "border", (1, .84, .50), u_m=um("border", .13))
    m.box((0, .10, .72), (1.75, 1.35, .62), "white", GOLDEN, .04); m.box((0, -.585, .72), (1.55, .012, .40), "border", (1, .90, .62), u_m=um("border", .40)); m.box((0, .02, 1.10), (1.55, 1.22, .20), "white", VELVET, .08); m.box((0, -.60, 1.03), (1.60, .05, .07), "white", GOLDEN, .02)
    # the back: a pointed arch, velvet within gold
    o, i = arch(0, 1.95, 0, 2.65, 10), arch(0, 1.45, 0, 2.18, 10)
    m.push((0, .74, .95)); m.panel((0, -.10, 0), (1, 0, 0), (0, 0, 1), o[::-1] if area(o) < 0 else o, [], "white", GOLDEN, 3, 1); m.panel((0, .12, 0), (-1, 0, 0), (0, 0, 1), [(-x, z) for x, z in (o if area(o) < 0 else o[::-1])][::1], [], "white", GOLDEN_D, 3, 1)
    for (x0, z0), (x1, z1) in zip(o, o[1:]): q = [(x0, -.10, z0), (x0, .12, z0), (x1, .12, z1), (x1, -.10, z1)]; m.face(q, [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", GOLDEN_D); m.face(q[::-1], [(.2, .2), (.8, .2), (.8, .8), (.2, .8)], "white", GOLDEN_D)
    m.panel((0, -.115, .16), (1, 0, 0), (0, 0, 1), i[::-1] if area(i) < 0 else i, [], "white", VELVET, 3, 1); m.pop()
    m.frame((-1, .74 - .115), (1, .74 - .115), [(x + 1, z + .95) for x, z in arch(0, 1.95, 0, 2.65, 10)], .13, .09, (1, .88, .48)); m.frame((-1, .74 - .125), (1, .74 - .125), [(x + 1, z + 1.11) for x, z in arch(0, 1.45, 0, 2.18, 10)], .08, .06, (1, .82, .40), "border")
    [gem(m, x, .60, z, r, (.86, .12, .20) if x == 0 else (.16, .50, .86)) for x, z, r in ((0, 1.65, .07), (0, 2.75, .10), (-.30, 2.20, .06), (.30, 2.20, .06), (0, 2.20, .09))]
    for s in (-1, 1):
        m.box((s * .90, .10, 1.32), (.20, 1.30, .16), "white", GOLDEN, .05); m.box((s * .90, .08, 1.42), (.15, 1.05, .07), "white", VELVET, .03); m.lathe((s * .90, -.56, 1.02), [(.10, 0), (.13, .06), (.09, .14), (.12, .30), (.14, .40), (.09, .47), (0, .50)], 14, "white", GOLDEN); gem(m, s * .90, -.69, 1.36, .055, (.86, .12, .20))
        x = s * 1.28; m.box((x, .20, .48), (.46, .46, .18), "stone", MARBLE, .03, u_m=1.6); m.lathe((x, .20, .57), [(.17, 0), (.17, .05), (.12, .10), (.11, 1.45), (.15, 1.53), (.18, 1.62)], 16, "stone", [MARBLE, RIM, MARBLE, MARBLE, RIM, RIM], ribs=.05); m.lathe((x, .20, 2.19), [(.19, 0), (.15, .04), (.20, .20), (.17, .36), (.06, .48), (0, .56)], 14, "white", [GOLDEN, GOLDEN_D, GOLDEN, GOLDEN, GOLDEN, (1, .9, .6)])
    return m


def glass_frame():
    """The golden seams and the marble edge of a floor of glass, 9 x 7 m, its top at 0; the panes are the game's."""
    m = Model("glass_frame"); W, D = 9.0, 7.0
    for s in (-1, 1): m.box((s * (W / 2 + .16), 0, -.10), (.32, D + .64, .22), "stone", MARBLE, .02, u_m=1.6); m.box((0, s * (D / 2 + .16), -.10), (W, .32, .22), "stone", MARBLE, .02, u_m=1.6); m.box((0, s * (D / 2 - .01) , -.05), (W, .02, .11), "white", (.72, .92, .94)); m.box((s * (W / 2 - .01), 0, -.05), (.02, D, .11), "white", (.72, .92, .94))
    for k in range(1, 6): m.box((-W / 2 + W * k / 6, 0, -.012), (.045, D, .028), "white", GOLDEN)
    for k in range(1, 5): m.box((0, -D / 2 + D * k / 5, -.012), (W, .045, .028), "white", GOLDEN)
    for i in range(1, 6):
        for j in range(1, 5): m.lathe((-W / 2 + W * i / 6, -D / 2 + D * j / 5, -.02), [(.13, 0), (.13, .024), (0, .026)], 8, "white", GOLDEN)
    return m


def fountain():
    """A little round fountain of the fair, 2.6 m wide, .6 m high, coloured stones on its floor (z .20); no water in it."""
    m = Model("fountain"); S = (.90, .84, .74); m.lathe((0, 0, 0), [(1.30, 0), (1.34, .06), (1.24, .12), (1.24, .46), (1.34, .52), (1.34, .60), (1.12, .60), (1.10, .54), (1.10, .20), (0, .20)], 30, "stone", [S, S, S, S, mul(S, 1.06), mul(S, 1.08), mul(S, 1.06), mul(S, .9), mul(S, .7), (.70, .82, .84)])
    m.lathe((0, 0, .20), [(.20, 0), (.13, .08), (.10, .60), (.16, .68), (.46, .76), (.50, .82), (.40, .82), (.08, .80), (.07, 1.02), (.10, 1.08), (0, 1.14)], 18, "stone", mul(S, 1.05))
    for k in range(34): a, r = k * 2.4, .28 + .76 * math.sqrt((k + .5) / 34); c = ((.90, .30, .34), (.98, .74, .24), (.24, .58, .84), (.36, .72, .42), (.96, .95, .92), (.66, .40, .76))[k % 6]; m.lathe((r * math.cos(a), r * math.sin(a), .19), [(0, 0), (.075, .02), (.065, .06), (0, .075)], 7, "white", c)
    return m


def toy_belt():
    """The belt of the workshop, 9 m along x, 1.1 m deep, its top at .62: wooden sides, rollers, a green band."""
    m = Model("toy_belt"); W = (.86, .60, .36)
    for s in (-1, 1): m.box((0, s * .52, .52), (9.0, .10, .22), "wood", W, .02, u_m=2.4); [m.box((x, s * .52, .21), (.16, .14, .42), "wood", mul(W, .8), .02, along='z') for x in (-4.1, -2.05, 0, 2.05, 4.1)]; [m.lathe((x, 0, 0), [(0, 0)], 6, "white", W) for x in ()]
    for k in range(22): m.pole((-4.4 + .42 * k, -.46, .56), (-4.4 + .42 * k, .46, .56), .055, strip="white", tint=(.72, .74, .80), n=8)
    m.box((0, 0, .615), (8.9, .84, .02), "white", (.20, .56, .46)); [m.box((-4.2 + .60 * k, 0, .628), (.05, .84, .008), "white", (.96, .90, .70)) for k in range(15)]
    for x in (-3.1, -1.0, 1.0, 3.1): m.push((x, -.575, .52), rx=math.pi / 2); m.lathe((0, 0, 0), [(.075, 0), (.06, .02), (0, .025)], 10, "white", RIM); m.pop()
    return m


def toy_gear():
    """A wooden toy gear, 1.5 m wide, standing in the xz plane, turning round y; its middle at the origin."""
    m = Model("toy_gear"); C = (.95, .62, .24); m.push((0, .09, 0), rx=math.pi / 2); m.lathe((0, 0, 0), [(.30, 0), (.62, 0), (.64, .03), (.64, .15), (.62, .18), (.30, .18), (.28, .09), (.30, 0)], 28, "white", C); m.lathe((0, 0, -.02), [(0, 0), (.17, 0), (.18, .03), (.18, .19), (.17, .22), (0, .22)], 16, "white", (.24, .56, .78)); m.pop()
    for k in range(10): a = math.tau * k / 10; m.push((.70 * math.cos(a), 0, .70 * math.sin(a)), ry=-a); m.box((0, 0, 0), (.17, .17, .20), "white", mul(C, 1.05), .02); m.pop()
    for k in range(5): a = math.tau * k / 5; m.pole((.16 * math.cos(a), 0, .16 * math.sin(a)), (.33 * math.cos(a), 0, .33 * math.sin(a)), .055, strip="white", tint=mul(C, .9), n=7)
    return m


def work_plate():
    """The plate a letter rides on, 2.72 x 1.92 m, on a little carriage; the middle of its face at the origin."""
    m = Model("work_plate"); plaque(m, 2.72, 1.92, .17, .13, .22); W = (.62, .40, .24); m.box((0, .10, -1.04), (2.0, .62, .14), "wood", W, .03, u_m=1.6); [m.pole((x, .10, -1.0), (x, .10, -.80), .07, tint=W, n=8) for x in (-.7, .7)]
    for x in (-.72, .72):
        for y in (-.16, .36): m.push((x, y, -1.14), rx=math.pi / 2); m.lathe((0, 0, -.05), [(0, 0), (.11, 0), (.12, .02), (.12, .08), (.11, .10), (0, .10)], 14, "white", (.24, .56, .78)); m.pop()
    return m


def letter_crate():
    """An open wooden box for letters, 1.6 x 1.0 m, .66 high."""
    m = Model("letter_crate"); C = (.36, .62, .84); W, D, H = 1.6, 1.0, .66; m.box((0, 0, .03), (W, D, .06), "wood", OAK, .01, u_m=1.6)
    for s in (-1, 1):
        for k in range(2): m.box((0, s * (D / 2 - .03), .20 + .30 * k), (W, .06, .26), "wood", C if k else mul(C, 1.12), .012, u_m=1.6); m.box((s * (W / 2 - .03), 0, .20 + .30 * k), (.06, D - .12, .26), "wood", C if k else mul(C, 1.12), .012, u_m=1.6)
        for t in (-1, 1): m.box((s * (W / 2 - .05), t * (D / 2 - .05), .34), (.13, .13, .70), "wood", OAK, .015, along='z')
    m.push((0, -D / 2 - .006, .36), rx=math.pi / 2); m.lathe((0, 0, 0), [(.17, 0), (.17, .02), (0, .024)], 4, "white", RIM); m.pop(); return m


def ferris_cabin():
    """One cabin of the wheel seen from within, 3.4 m wide: its rail before us, two posts, a striped roof; open to -y."""
    m = Model("ferris_cabin"); W = 3.4
    for x in (-W / 2, W / 2): m.pole((x, -.5, 0), (x, -.5, 2.55), .07, strip="white", tint=RED, n=10)
    m.pole((-W / 2, -.5, .92), (W / 2, -.5, .92), .075, strip="white", tint=RIM, n=10); m.box((0, -.5, .45), (W, .08, .80), "white", (.22, .58, .82), .03); m.box((0, -.545, .45), (W - .3, .012, .40), "border", (1, .92, .74), u_m=um("border", .40)); m.box((0, 0, .02), (W, 1.4, .06), "wood", OAK, .01)
    for i in range(12): x0 = -W / 2 - .2 + (W + .4) * i / 12; w = (W + .4) / 12; c = (RED, WHITE)[i % 2]; q = [(x0, -.95, 2.50), (x0 + w, -.95, 2.50), (x0 + w, .3, 2.95), (x0, .3, 2.95)]; m.face(q, [(0, .5)] * 4, "white", c); m.face([(a, b, z - .02) for a, b, z in q][::-1], [(0, .5)] * 4, "white", mul(c, .75)); e = [(x0, -.95, 2.50), (x0, -.95, 2.36), (x0 + w / 2, -.95, 2.26), (x0 + w, -.95, 2.36), (x0 + w, -.95, 2.50)]; m.face(e, [(0, .5)] * 5, "white", c); m.face([(a, b + .01, z) for a, b, z in e][::-1], [(0, .5)] * 5, "white", mul(c, .8))
    return m
