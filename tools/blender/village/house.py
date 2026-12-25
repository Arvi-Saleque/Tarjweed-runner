"""Inside a village home (P3 scene 13A): a wooden floor with a woven rug, shelves with books and toys, a wide window to
the green village, baskets and fans of cane on a warm wall. Floor at 0, the village lies to +y, the eye is at -y."""
import math, random
from kit import *
from places import TEAK, TEAK_D, TEAK_L, GOLD_L
from garage import planks, beam, basket, RED_, STEEL, IRON

ALL = ["house_room", "play_table", "magnifier", "letter_easel"]
WALL = (1.0, .88, .70); INDIGO = (.18, .36, .50); ROSE = (.74, .30, .33); SAND = (.95, .82, .60); MOSS = (.30, .52, .40)


def fan(m, x, z, r, y, cols):
    """A round tray of cane on the wall."""
    m.push((x, y, z), 0, 1, math.pi / 2); n = 28; k = len(cols)
    for i, c in enumerate(cols): a, b = r * (k - i) / k, r * (k - i - 1) / k; m.lathe((0, 0, 0), [(a, .03 + .05 * (i == 0)), (max(b, 0), .03)], n, "thatch", c, ribs=.10, u_rep=6)
    m.lathe((0, 0, 0), [(r * 1.00, 0), (r * 1.05, .04), (r * 1.02, .10), (r * .95, .09)], n, "thatch", mul(SAND, .86), u_rep=8); m.pop()


def books(m, x0, x1, y, z, h, u=0.0):
    m.box(((x0 + x1) / 2, y + .13, z + h / 2), (x1 - x0, .26, h), "white", (.36, .22, .14)); w = um("books", h)
    m.face([(x0, y - .005, z), (x1, y - .005, z), (x1, y - .005, z + h), (x0, y - .005, z + h)], [(u, .02), (u + (x1 - x0) / w, .02), (u + (x1 - x0) / w, .98), (u, .98)], "books", (1, 1, 1))


def toy_train(m, x, y, z, s):
    G, R, Y = (.20, .52, .34), RED_, (.98, .74, .22); m.push((x, y, z), .12, s)
    m.box((0, 0, .17), (1.10, .34, .08), "white", TEAK_D, .02); m.push((-.12, 0, .38), 0, 1, 0, math.pi / 2); m.lathe((0, 0, -.32), [(0, 0), (.17, 0), (.17, .64), (.14, .68), (0, .68)], 14, "white", [G, G, Y, Y]); m.pop()
    m.box((-.40, 0, .46), (.30, .36, .50), "white", R, .02); m.box((-.40, 0, .74), (.40, .44, .06), "white", Y, .02); m.box((-.40, -.185, .56), (.18, .01, .18), "white", (.80, .93, 1)); m.lathe((.32, 0, .50), [(.05, 0), (.06, .16), (.09, .24), (.07, .24)], 10, "white", R); m.lathe((.08, 0, .54), [(.06, 0), (.06, .07), (0, .12)], 10, "white", Y)
    for wx in (-.40, -.06, .28):
        for sy in (-1, 1): m.push((wx, sy * .19, .13), 0, 1, math.pi / 2); m.lathe((0, 0, -.025), [(0, 0), (.13, 0), (.13, .05), (0, .05)], 14, "white", [IRON, R, IRON]); m.lathe((0, 0, -.035), [(0, 0), (.04, 0), (.04, .07), (0, .07)], 8, "white", Y); m.pop()
    m.pop()


def jar(m, x, y, z, r, h, t): m.lathe((x, y, z), [(r * .68, 0), (r, h * .36), (r * .92, h * .70), (r * .56, h * .86), (r * .70, h), (0, h * .96)], 14, "plaster", [mul(t, .9), t, t, mul(t, .8), mul(t, 1.1), (.3, .2, .15)]); m.lathe((x, y, z + h * .34), [(r * 1.005, 0), (r * 1.01, h * .10)], 14, "white", (1, .94, .80))


def house_room():
    m = Model("house_room"); X0, X1, Y0, Y1, H = -12.6, 12.6, -11.0, 2.5, 6.3; rd = random.Random(4)
    planks(m, X0, X1, Y0, Y1, .46, TEAK_L, 21)
    # The wall with the window; a low band of wood; painted dots and leaves above it, as women draw them.
    a, b = (X0, Y1), (X1, Y1); wx, ww, wz, wh = 6.75, 3.3, 1.75, 3.3; loop = rect(wx - X0, ww, wz, wh)
    m.wall(a, b, 0, H + .6, .24, "white", WALL, [loop], u_m=4.0, reveal=mul(CREAM, .98), grad=(mul(WALL, .88), WALL)); m.frame(a, b, loop, .20, .12, TEAK, "wood", True)
    for z in (wz + wh * .5,): m.box((wx, Y1 + .06, z), (ww, .07, .09), "wood", TEAK, .01)
    for x in (wx - ww / 6, wx + ww / 6): m.box((x, Y1 + .06, wz + wh / 2), (.09, .07, wh), "wood", TEAK, .01, along='z')
    m.box((wx, Y1 - .22, wz - .10), (ww + .7, .50, .12), "wood", TEAK_L, .02)
    for s in (-1, 1):                                                                                                       # shutters folded back against the wall
        c = Vector((wx + s * (ww / 2 + .80), Y1 - .16, wz + wh / 2)); m.box(tuple(c), (1.10, .07, wh + .1), "wood", (.20, .50, .40), .015, along='z', u_m=2.0)
        for k in range(9): m.box((c.x, c.y - .045, wz + .32 + k * (wh - .64) / 8), (.84, .035, .16), "wood", (.26, .58, .46), 0, tilt=(.35, 0))
        for zz in (wz + .02, wz + wh - .02): m.box((c.x, c.y - .05, zz), (1.10, .05, .16), "wood", (.17, .44, .35), .01)
    m.box(((X0 + X1) / 2, Y1 - .05, .52), (X1 - X0, .10, 1.04), "wood", TEAK, .0, u_m=3.0, along='x'); m.box(((X0 + X1) / 2, Y1 - .08, 1.08), (X1 - X0, .18, .10), "wood", TEAK_D, .015, u_m=3.0)
    for i in range(28): m.box((X0 + .45 + i * .90, Y1 - .115, .52), (.05, .03, .92), "wood", TEAK_D, 0)
    fan(m, -3.55, 4.95, .82, Y1 - .10, [ROSE, SAND, INDIGO, SAND, ROSE, GOLD_L]); fan(m, -2.0, 5.55, .46, Y1 - .10, [INDIGO, SAND, ROSE, SAND]); fan(m, 1.9, 5.15, .62, Y1 - .10, [MOSS, SAND, ROSE, SAND, INDIGO])
    # Shelves on the left.
    sx0, sx1, sy, d = -9.9, -5.35, 1.86, 1.05; m.box(((sx0 + sx1) / 2, Y1 - .16, 2.85), (sx1 - sx0, .06, 5.7), "wood", mul(TEAK_D, .92), 0, u_m=2.4, along='z')
    for x in (sx0, sx1): m.box((x, sy, 2.85), (.16, d, 5.7), "wood", TEAK, .02, along='z')
    m.box(((sx0 + sx1) / 2, sy - .05, 5.78), (sx1 - sx0 + .4, d + .2, .16), "wood", TEAK, .03)
    levels = (1.02, 2.42, 3.80); [m.box(((sx0 + sx1) / 2, sy, z), (sx1 - sx0, d, .11), "wood", TEAK_L, .012) for z in levels]
    y = 1.52; books(m, -9.7, -8.05, y, levels[2] + .06, .96, .1); jar(m, -7.62, 1.72, levels[2] + .06, .26, .62, (.76, .42, .28)); basket(m, -6.75, 1.78, .44, .60) if False else None
    m.push((-6.55, 1.80, levels[2] + .055)); basket(m, 0, 0, .52, .74); m.pop()
    toy_train(m, -6.75, 1.62, levels[1] + .055, 1.45); books(m, -9.7, -8.35, y, levels[1] + .06, .92, .55); jar(m, -8.02, 1.70, levels[1] + .06, .20, .46, (.26, .56, .48))
    books(m, -7.25, -5.55, y, levels[0] + .06, .90, .3); m.push((-8.75, 1.80, levels[0] + .055)); basket(m, 0, 0, .60, .82); m.pop()
    for k, (c, w) in enumerate(((INDIGO, .92), (ROSE, .80), (SAND, .86))): m.box((-7.86, 1.72, levels[0] + .10 + .10 * k), (w * .9, .56, .09), "white", c, .015, rot=.05 * (k - 1))
    jar(m, -9.1, 1.80, 5.86, .30, .52, (.88, .56, .34)); jar(m, -6.2, 1.80, 5.86, .26, .42, (.80, .46, .30))
    # A low chest under the window with a folded quilt and a clay horse's place taken by jars; a great basket.
    m.box((6.3, 1.72, .46), (3.3, 1.0, .80), "wood", TEAK_L, .04, u_m=2.4); m.box((6.3, 1.70, .90), (3.44, 1.12, .12), "wood", TEAK, .03); [m.box((6.3 + q, 1.205, .48), (.10, .04, .74), "wood", TEAK_D, .008, along='z') for q in (-1.1, 0, 1.1)]
    for k, c in enumerate((ROSE, SAND, INDIGO)): m.box((5.65, 1.70, 1.03 + .13 * k), (1.35 - .06 * k, .82, .12), "white", c, .04)
    jar(m, 7.15, 1.72, .96, .24, .56, (.76, .42, .28)); jar(m, 7.62, 1.66, .96, .17, .38, (.26, .56, .48))
    m.push((9.35, .55, 0)); basket(m, 0, 0, .95, 1.55); m.pop(); m.push((8.55, -.75, 0)); basket(m, 0, 0, .52, .74); m.pop()
    # The rug: bands of red, blue and sand with a border of stars, and a fringe.
    rx, ry0, ry1, z = 6.2, -6.6, .55, .012; m.box((0, (ry0 + ry1) / 2, z), (rx * 2, ry1 - ry0, .024), "white", ROSE, .008, skip="bottom")
    def band(y0, y1, strip, tint, lift, inset, u=None): w = rx - inset; m.face([(-w, y0, lift), (w, y0, lift), (w, y1, lift), (-w, y1, lift)], [(0, .06), (2 * w / (u or 3), .06), (2 * w / (u or 3), .94), (0, .94)], strip, tint)
    y = ry1 - .16; k = 0
    while y > ry0 + .3:
        strip, h, t = [("white", .22, INDIGO), ("border", .46, (1, .98, .92)), ("white", .22, SAND), ("white", .34, ROSE), ("white", .16, SAND), ("border", .46, (.98, .80, .74)), ("white", .30, MOSS), ("white", .14, SAND)][k % 8]; h = min(h, y - ry0 - .16); band(y - h, y, strip, t, .027, .22, um("border", .46)); y -= h + .02; k += 1
    for s in (-1, 1):
        for i in range(46): yy = ry0 + .08 + (ry1 - ry0 - .16) * i / 45; m.box((s * (rx + .12), yy, .012), (.26, .05, .016), "thatch", mul(SAND, 1.02), 0, skip="bottom")
    # Posts and beams, and the boards of the roof from below.
    for x in (-4.85, 3.35, 9.7): m.box((x, Y1 - .10, H / 2), (.30, .30, H), "wood", TEAK, .03, along='z', u_m=2.4)
    beam(m, (X0, Y1 - .12, H - .06), (X1, Y1 - .12, H - .06), .34)
    m.slope((X1, Y1 + .2, H + .42), (X0, Y1 + .2, H + .42), (X0, Y0, H + 2.4), (X1, Y0, H + 2.4), "wood", TEAK, .06, u_m=3.0, under=mul(TEAK, .90))
    for i in range(11): u = X0 + 1.0 + 2.3 * i; beam(m, (u, Y1, H + .30), (u, Y0, H + 2.24), .22, TEAK_D)
    beam(m, (X0, -1.2, H + .75), (X1, -1.2, H + .75), .30)
    return m


def play_table():
    """A low table with a wooden race track for two toy cars: start and finish in black and white. 2.0 x .9, top at .60."""
    m = Model("play_table"); H = .60; m.box((0, 0, H - .04), (2.06, .94, .08), "wood", TEAK_L, .02, u_m=2.0); m.box((0, 0, H - .12), (1.86, .76, .10), "wood", TEAK, .01)
    for x in (-.88, .88):
        for y in (-.34, .34): m.box((x, y, (H - .08) / 2), (.11, .11, H - .08), "wood", TEAK_D, .015, along='z')
    m.box((0, 0, H + .02), (1.80, .60, .04), "wood", (.98, .84, .60), .008, u_m=2.0)
    for y in (-.31, 0, .31): m.box((0, y, H + .06), (1.80, .035, .08 if y else .05), "wood", (.88, .62, .36), .008)
    for x0 in (-.86, .70):
        for i in range(2):
            for j in range(8): m.box((x0 + .08 * i + .04, -.255 + .073 * j, H + .044), (.078, .071, .008), "white", (.14, .14, .16) if (i + j) % 2 else (1, .99, .95), 0, skip="bottom")
    # The gate at the finish.
    for y in (-.34, .34): m.pole((.78, y, H), (.78, y, H + .44), .022, strip="wood", tint=RED_, n=8)
    m.box((.78, 0, H + .40), (.03, .70, .13), "white", (1, .98, .92), .006)
    for j in range(9): m.box((.762, -.30 + .075 * j, H + .40 + (.032 if j % 2 else -.032)), (.006, .073, .06), "white", (.14, .14, .16), 0)
    return m


def magnifier():
    """A looking glass, its handle down along -z; the ring's middle at 0."""
    m = Model("magnifier"); m.push((0, 0, 0), 0, 1, math.pi / 2); m.lathe((0, 0, -.022), [(.150, 0), (.182, .004), (.186, .022), (.182, .040), (.150, .044), (.146, .022), (.150, 0)], 28, "white", (.93, .66, .18)); m.pop()
    m.pole((0, 0, -.18), (0, 0, -.23), .026, strip="white", tint=(.93, .66, .18), n=12); m.lathe((0, 0, -.52), [(0, 0), (.030, .01), (.036, .06), (.030, .20), (.034, .29), (.026, .30)], 12, "wood", (.62, .30, .18)); return m


def letter_easel():
    """A small green board on three legs for a child to teach at: the board's middle at 1.02."""
    m = Model("letter_easel"); m.box((0, 0, 1.02), (.98, .05, .80), "white", (.13, .34, .27), .008); [m.box((x, -.005, 1.02), (.07, .08, .92), "wood", TEAK_L, .012, along='z') for x in (-.50, .50)]; [m.box((0, -.005, z), (1.07, .08, .07), "wood", TEAK_L, .012) for z in (.60, 1.44)]
    for x in (-.46, .46): m.pole((x, .02, 1.58), (x * 1.12, -.06, 0), .032, strip="wood", tint=TEAK, n=8)
    m.pole((0, .05, 1.52), (0, .62, 0), .030, strip="wood", tint=TEAK_D, n=8); m.box((0, -.07, .57), (.90, .10, .03), "wood", TEAK, .006); [m.pole((-.2 + .16 * k, -.085, .60), (-.12 + .16 * k, -.085, .60), .013, strip="white", tint=c, n=6) for k, c in enumerate(((1, 1, 1), (1, .8, .3), (.95, .5, .5)))]
    return m
