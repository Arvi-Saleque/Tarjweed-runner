"""Levels 1.18 and 1.19: the village's own reading room (room, roof, window, rack, board, book, curtains) and, for the true
story of Surah Saba ayah 13, a basin wide as a pool and a cauldron that stands where it stands."""
import math
from kit import *
from stage1 import RIM, OAK

ALL = ["lib_room", "lib_roof", "lib_window", "lib_rack", "lib_board", "lib_book", "lib_curtain", "great_basin", "great_cauldron"]
WALL, WOODY, COPPER, COPPER_D = (.99, .93, .80), (.80, .54, .32), (.96, .56, .30), (.66, .32, .16)
W, D, H = 11.0, 5.4, 3.6
OPEN = (-3.4, 0.0, 3.4)        # the middles of the three window holes, each 1.3 wide, z 1.25 to 2.55


def lib_room():
    """The room without its front: floor, three walls, three empty holes for windows in the back one (its face at y 2.6), beams. 11 x 5.4 m."""
    m = Model("lib_room")
    for k in range(9): m.box((0, -D / 2 + .3 + .6 * k, -.05), (W, .585, .10), "wood", mul(OAK, (1.0, .93, 1.05)[k % 3]), .012, u_m=2.4)
    y = D / 2 - .03; bands = [(0, .625, W, 1.25), (0, 3.075, W, 1.05)]; edges = [-W / 2] + [e for o in OPEN for e in (o - .65, o + .65)] + [W / 2]
    for x, z, w, h in bands: m.box((x, y, z), (w, .16, h), "plaster", WALL, 0, u_m=2.0)
    for a, b in zip(edges[::2], edges[1::2]): m.box(((a + b) / 2, y, 1.90), (b - a, .16, 1.30), "plaster", WALL, 0, u_m=2.0)
    for o in OPEN:   # raw wood round the holes
        for s in (-1, 1): m.box((o + s * .68, y - .09, 1.90), (.08, .05, 1.44), "wood", WOODY, .01, along='z')
        for z in (1.21, 2.59): m.box((o, y - .09, z), (1.44, .05, .08), "wood", WOODY, .01)
    for s in (-1, 1): m.box((s * W / 2, 0, H / 2), (.16, D, H), "plaster", mul(WALL, .94), 0, u_m=2.0); m.pole((s * (W / 2 - .02), -D / 2, 0), (s * (W / 2 - .02), -D / 2, H + .1), .13, tint=WOODY, n=10); m.box((s * (W / 2 - .10), 0, .12), (.05, D - .2, .24), "wood", WOODY, .01)
    m.box((0, y - .10, .12), (W - .2, .05, .24), "wood", WOODY, .01); m.box((0, y - .10, H - .12), (W - .2, .05, .16), "border", (1, .90, .66), u_m=um("border", .16))
    for k in range(6): x = -4.6 + 1.84 * k; m.pole((x, -D / 2, H + .06), (x, D / 2, H + .06), .085, tint=WOODY, n=8)
    m.pole((-W / 2, -D / 2, H + .06), (W / 2, -D / 2, H + .06), .11, tint=mul(WOODY, .9), n=10)
    return m


def lib_roof():
    """The roof boards that are still missing, over the beams of lib_room."""
    m = Model("lib_roof")
    for k in range(16): m.box((-W / 2 + .35 + .687 * k, 0, H + .19), (.66, D + .3, .06), "wood", mul((.86, .62, .38), (1.0, .92, 1.06)[k % 3]), .01, along='y')
    for k in range(18): x = -W / 2 + (W / 18) * (k + .5); c = ((.86, .24, .26), (.98, .96, .90))[k % 2]; m.face([(x - W / 36, -D / 2 - .16, H + .12), (x - W / 36, -D / 2 - .16, H - .06), (x, -D / 2 - .16, H - .22), (x + W / 36, -D / 2 - .16, H - .06), (x + W / 36, -D / 2 - .16, H + .12)], [(0, .5)] * 5, "white", c)
    return m


def lib_window():
    """A window that fits a hole of lib_room, its middle at the origin: frame, cross, two shutters standing open."""
    m = Model("lib_window"); c = (.30, .62, .52)
    for s in (-1, 1): m.box((s * .61, 0, 0), (.10, .12, 1.32), "wood", c, .015, along='z'); m.box((0, 0, s * .61), (1.32, .12, .10), "wood", c, .015)
    m.box((0, 0, 0), (.06, .08, 1.2), "wood", c, .01, along='z'); m.box((0, 0, .1), (1.2, .08, .06), "wood", c, .01)
    for s in (-1, 1): m.push((s * .66, -.05, 0), rot=s * -.55); m.box((s * .30, 0, 0), (.58, .05, 1.28), "wood", mul(c, 1.12), .012, along='z'); [m.box((s * .30, -.032, z), (.44, .012, .30), "wood", mul(c, .86), .006) for z in (-.40, 0, .40)]; m.pop()
    return m


def lib_rack():
    """A tall book rack without its boards, 1.7 m wide, 2.3 m high, its back at y .2; the boards lie at z .30, .95, 1.60."""
    m = Model("lib_rack")
    for s in (-1, 1): m.box((s * .82, 0, 1.15), (.08, .42, 2.30), "wood", WOODY, .015, along='z')
    m.box((0, .19, 1.15), (1.6, .03, 2.26), "wood", mul(WOODY, .72), 0, u_m=1.4); m.box((0, 0, 2.27), (1.78, .48, .08), "wood", mul(WOODY, 1.08), .02); m.box((0, -.02, .05), (1.72, .44, .10), "wood", mul(WOODY, .9), .015)
    m.box((0, -.245, 2.27), (1.5, .012, .06), "white", (1.0, .78, .30))
    return m


def lib_board():
    """One board of the rack, 1.56 m wide, its top at .03, a small cream plate for a letter on its front edge's middle."""
    m = Model("lib_board"); m.box((0, 0, 0), (1.56, .38, .06), "wood", mul(OAK, 1.1), .012); return m


def lib_book():
    """A closed book standing, .44 wide, .60 high, .12 thick, looking to -y: cover white (the game gives the colour), pages cream."""
    m = Model("lib_book"); m.box((0, 0, .30), (.40, .09, .56), "white", (.98, .94, .82), 0)
    for s in (-1, 1): m.box((0, s * .055, .30), (.44, .02, .60), "white", (1, 1, 1), .006)
    m.box((-.215, 0, .30), (.02, .12, .60), "white", (.92, .92, .92), .006); m.box((0, -.068, .30), (.36, .004, .50), "white", (.86, .86, .86), 0); m.box((0, -.071, .30), (.33, .004, .47), "white", (1, 1, 1), 0)
    return m


def lib_curtain():
    """Two curtains drawn aside on a rod, for a hole 1.3 m wide; its middle at the origin; cloth white (the game gives the colour)."""
    m = Model("lib_curtain"); m.pole((-.95, 0, .80), (.95, 0, .80), .03, strip="white", tint=(.98, .76, .30), n=8)
    for s in (-1, 1):
        n = 9; top = [(s * (.24 + .66 * k / (n - 1)), -.03 - .05 * (k % 2), .78) for k in range(n)]; mid = [(s * (.62 + .26 * k / (n - 1)), -.05 - .05 * (k % 2), -.20) for k in range(n)]; low = [(s * (.54 + .40 * k / (n - 1)), -.03 - .06 * (k % 2), -.86) for k in range(n)]
        for a, b in ((top, mid), (mid, low)):
            for k in range(n - 1):
                q = [a[k], b[k], b[k + 1], a[k + 1]]; c = (1, 1, 1) if k % 2 else (.86, .86, .88)
                m.face(q if s > 0 else q[::-1], [(0, .5)] * 4, "white", c); m.face(q[::-1] if s > 0 else q, [(0, .5)] * 4, "white", mul(c, .8))
        m.box((s * .75, -.07, -.20), (.32, .05, .07), "white", (.98, .76, .30), .01)
    return m


def great_basin():
    """A basin like a pool: 7 m wide, 1.5 m high, on a stone foot; the water (z 1.28) is the game's."""
    m = Model("great_basin"); S = (.96, .92, .84)
    m.lathe((0, 0, 0), [(2.2, 0), (2.3, .12), (1.9, .30), (2.1, .46), (3.0, .80), (3.40, 1.20), (3.50, 1.44), (3.50, 1.52), (3.22, 1.52), (3.14, 1.40), (2.7, .95), (0, .80)], 44, "stone", [mul(S, .9), S, mul(S, .86), S, S, S, mul(S, 1.05), mul(S, 1.05), S, mul(S, .8), (.50, .72, .74), (.44, .68, .72)])
    m.lathe((0, 0, 0), [(3.52, 1.22), (3.56, 1.26), (3.60, 1.38), (3.56, 1.44)], 44, "white", (1.0, .78, .32))
    for k in range(22): a = k * math.tau / 22; m.push((3.28 * math.cos(a), 3.28 * math.sin(a), 1.04), rot=a + math.pi / 2, rx=math.pi / 2 + .5); m.lathe((0, 0, 0), [(.16, 0), (.13, .05), (0, .07)], 8, "white", ((1.0, .78, .32), (.20, .56, .50))[k % 2]); m.pop()
    return m


def great_cauldron():
    """A copper cauldron that never leaves its place: 4.4 m wide, 3.3 m high, on stones set in the ground."""
    m = Model("great_cauldron"); C, E = COPPER, COPPER_D
    for k in range(5): a = k * math.tau / 5 + .3; m.box((1.35 * math.cos(a), 1.35 * math.sin(a), .34), (.80, .72, .72), "stone", (.78, .72, .66), .08, rot=a, u_m=1.2)
    m.lathe((0, 0, .55), [(0, 0), (1.0, .06), (1.75, .45), (2.12, 1.10), (2.08, 1.80), (1.90, 2.30), (2.02, 2.46), (2.20, 2.52), (2.20, 2.64), (1.94, 2.64), (1.78, 2.40), (1.90, 1.80), (1.60, .90), (0, .60)], 40, "white", [E, E, C, C, mul(C, 1.08), C, mul(C, 1.12), mul(C, 1.18), mul(C, 1.18), C, E, E, mul(E, .7), mul(E, .6)])
    m.lathe((0, 0, .55), [(2.10, 1.86), (2.13, 1.90), (2.09, 2.02), (2.05, 2.04)], 40, "white", (1.0, .80, .40))
    for s in (-1, 1):
        ps = [(s * 2.02, -.42, 2.30), (s * 2.55, -.38, 2.36), (s * 2.70, 0, 2.38), (s * 2.55, .38, 2.36), (s * 2.02, .42, 2.30)]
        [m.pole(a, b, .11, strip="white", tint=mul(C, .9), n=8) for a, b in zip(ps, ps[1:])]
    for k in range(26): a = k * math.tau / 26; m.push((2.13 * math.cos(a), 2.13 * math.sin(a), 1.70), rot=a + math.pi / 2, rx=math.pi / 2); m.lathe((0, 0, 0), [(.08, 0), (.06, .04), (0, .055)], 6, "white", (1.0, .74, .40)); m.pop()
    return m
