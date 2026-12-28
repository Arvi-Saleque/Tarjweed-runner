"""Stage 2: what stands in the quarters of the town of books: the scribe's desk, the binder, the wood carver, the potter, the seal maker,
the garden of machines, the terrace of the stars, the inside of the great library, the feast. No writing on anything: letters come from the game's font."""
import math, random
from kit import *
from town import *
from town import Q4, both

ALL = ["town_ink_stall", "town_binder_stall", "town_wood_stall", "town_seal_stall", "town_kiln", "town_potter", "town_clay", "town_vases", "town_aqueduct", "town_fountain", "town_pavilion", "town_machine",
    "town_gear", "town_bloom_arch", "town_garden", "town_terrace", "town_star_desk", "town_star_globe", "town_astrolabe", "town_dome", "town_hall_in", "town_cupboard", "town_secret", "town_scrolls", "town_seal_wood", "town_seal", "town_fountain_dry", "town_garden_dry", "town_blooms_dry", "town_open_book", "town_puzzle", "town_board", "town_stage", "town_map_land", "town_starlamp", "town_workshop", "town_skytube", "town_lift", "town_moonfield", "town_rover", "town_moonball", "town_planet", "town_orrery", "town_library", "town_bluelamp", "town_lightstep", "town_island", "town_bluebook", "town_house_c", "town_passage", "town_bridge", "town_timber", "town_toys", "town_pot_rack", "town_workbench", "town_boiler", "town_pulley", "town_tower", "town_rover_body", "town_rover_wheel", "town_ladder", "town_cupboard_open", "town_cupboard_way", "town_stoneroom", "town_oldmap", "town_readdesk"]
CLAY = (.86, .50, .32); CLAY_D = (.70, .38, .24); NIGHT = (.12, .20, .46); NIGHT_L = (.24, .36, .68); GLASS = (.66, .90, .96); MAROON = (.62, .16, .20); PAPER = (1.0, .94, .78)


def frame_of(m, w=3.9, roof="cloth", shelves=True, seed=1):
    """What every little shop has: a carved counter, a back wall, posts, a striped cloth or a tiled roof, two lamps."""
    m.box((0, .92, 1.6), (w, .10, 3.2), "darkwood", OAK_D, 0); m.box((0, -.55, .48), (w - .1, .80, .96), "wood", OAK, .04, u_m=1.6); m.box((0, -.58, 1.00), (w + .1, 1.06, .09), "wood", mul(OAK, 1.12), .02); n = 3
    for i in range(n):
        x = (i - 1) * w * .318; m.box((x, -.965, .48), (w * .275, .04, .66), "white", OAK_D, 0); [star(m, (x + (j - 1) * w * .085, -.99, .33 + .30 * k), (1, 0, 0), (0, 0, 1), .14, mul(OAK, 1.22), OAK_D) for j in range(3) for k in range(2)]
    if shelves:
        rnd = random.Random(seed)
        for z in (1.45, 2.05, 2.62): m.box((0, .74, z), (w - .1, .34, .05), "wood", OAK, 0); books(m, -w / 2 + .12, w / 2 - .12, .74, z + .03, .44, rnd)
    for s in (-1, 1): m.box((s * (w / 2), .45, 1.6), (.12, 1.0, 3.2), "wood", OAK, .02); m.pole((s * w / 2, -1.25, 0), (s * w / 2, -1.25, 2.72), .07, tint=OAK, n=8); m.pole((s * w / 2, -1.25, 2.15), (s * w / 2, -.55, 2.85), .045, tint=OAK_D, n=6)
    if roof == "cloth": awning(m, -w / 2 - .3, w / 2 + .3, -1.62, 2.68, 1.0, 3.50, 11); m.pole((-w / 2 - .2, -1.25, 2.72), (w / 2 + .2, -1.25, 2.72), .05, tint=OAK_D, n=6)
    else:
        m.pole((-w / 2 - .3, -1.25, 2.76), (w / 2 + .3, -1.25, 2.76), .08, tint=OAK, n=6); m.slope((-w / 2 - .45, -1.75, 2.66), (w / 2 + .45, -1.75, 2.66), (w / 2 + .45, 1.1, 3.75), (-w / 2 - .45, 1.1, 3.75), "tiles", ROOF, .12, 2.4, 4, OAK_D)
        for i in range(8): x = -w / 2 - .3 + (w + .6) * i / 7; m.pole((x, -1.8, 2.58), (x, .8, 3.56), .035, tint=OAK_D, n=5)
    for s in (-1, 1): lamp(m, s * (w / 2 - .42), -1.3, 2.60, .85, .12)


def town_ink_stall():
    """The scribe's shop: a big blue ink jar, a quill, a sheet with a blot, rolls in a cup."""
    m = Model("town_ink_stall"); frame_of(m, seed=21); z = 1.045
    m.lathe((-1.42, -.62, z), [(.17, 0), (.24, .06), (.27, .22), (.22, .36), (.11, .42), (.10, .50), (.16, .54), (.12, .54)], 18, "white", [GOLD, (.10, .20, .58), (.14, .28, .70), (.14, .28, .70), GOLD, (.10, .20, .58), GOLD])
    [star(m, (-1.42 + .268 * math.sin(t), -.62 - .268 * math.cos(t), z + .22), (math.cos(t), math.sin(t), 0), (0, 0, 1), .085, GOLD, (.98, .90, .6)) for t in (-1.1, -.4, .3, 1.0)]
    m.face([(-.62, -1.04, z + .006), (.52, -1.06, z + .006), (.56, -.36, z + .006), (-.58, -.34, z + .006)], Q4, "white", PAPER); m.face([(-.62, -1.04, z + .004), (-.60, -1.10, z - .20), (.50, -1.12, z - .22), (.52, -1.06, z + .004)], Q4, "white", mul(PAPER, .92))
    for k in range(4): m.face([(-.50, -.94 + .15 * k, z + .009), (.12, -.94 + .15 * k, z + .009), (.12, -.925 + .15 * k, z + .009), (-.50, -.925 + .15 * k, z + .009)], Q4, "white", (.80, .70, .52))
    star(m, (.33, -.78, z + .010), (1, 0, 0), (0, 1, 0), .13, (.12, .16, .48), (.12, .16, .48), 7); star(m, (.18, -.92, z + .010), (1, 0, 0), (0, 1, 0), .045, (.12, .16, .48), None, 6)
    a, b = Vector((-.12, -.80, z + .03)), Vector((-.62, -.55, z + .92)); m.pole(a, b, .010, strip="white", tint=PAPER, n=5); side = Vector((.5, .75, 0)).normalized()                      # the quill
    for s, k in ((1, 1.0), (-1, .86)):
        P = [(a.lerp(b, t) + side * s * w) for t, w in ((.30, 0), (.42, .07), (.65, .11), (.88, .09), (1.06, .0))]; Q = [a.lerp(b, t) for t in (.30, .42, .65, .88, 1.06)]
        for i in range(4): both(m, [Q[i], P[i], P[i + 1], Q[i + 1]] if i else [Q[0], P[1], Q[1]], "white", mul((1, 1, 1), k), mul((1, 1, 1), k))
    m.lathe((.95, -.56, z), [(.13, 0), (.15, .30), (.13, .30)], 12, "white", [TEAL, GOLD]); [m.pole((.95 + .05 * math.cos(t), -.56 + .05 * math.sin(t), z + .05), (.95 + .15 * math.cos(t), -.56 + .12 * math.sin(t), z + .56), .035, strip="white", tint=PAPER, n=7) for t in (0, 1.6, 3.1, 4.6)]
    [lying(m, 1.45, -.62, z + .10 * i, .44, .32, .095, COVERS[(3 * i + 1) % 6], .1 * i) for i in range(3)]; return m


def town_binder_stall():
    """The binder's shop: a press with a screw, a cover being sewn, spools of thread."""
    m = Model("town_binder_stall"); frame_of(m, seed=31); z = 1.045; m.box((-1.05, -.62, z + .06), (.95, .66, .12), "wood", OAK_D, .02); m.box((-1.05, -.62, z + .95), (.95, .30, .16), "wood", mul(OAK, 1.05), .03)
    for s in (-1, 1): m.box((-1.05 + s * .42, -.62, z + .52), (.11, .24, .86), "wood", OAK, .02)
    m.pole((-1.05, -.62, z + .36), (-1.05, -.62, z + 1.18), .055, strip="white", tint=mul(OAK, .8), n=8); [m.lathe((-1.05, -.62, z + .44 + .07 * k), [(.055, 0), (.075, .02), (.055, .04)], 10, "white", mul(OAK, 1.1)) for k in range(7)]; m.pole((-1.38, -.62, z + 1.16), (-.72, -.62, z + 1.16), .035, tint=OAK, n=6); m.box((-1.05, -.62, z + .34), (.66, .52, .07), "wood", OAK, .01)
    m.box((-1.05, -.62, z + .21), (.52, .42, .17), "white", PAPER, 0); [m.box((-1.05, -.835, z + .15 + .03 * k), (.52, .006, .008), "white", (.86, .78, .60), 0) for k in range(5)]
    m.push((.30, -.80, z + .02), rot=-.12); m.box((0, 0, 0), (.80, .54, .035), "white", (.10, .44, .48), 0); m.box((0, 0, .02), (.68, .42, .006), "white", GOLD, 0); m.box((0, 0, .024), (.64, .38, .006), "white", (.10, .44, .48), 0); star(m, (0, 0, .031), (1, 0, 0), (0, 1, 0), .13, GOLD, PAPER); m.pop()
    for i, c in enumerate(((.98, .92, .76), (.84, .24, .24), (.16, .48, .66), (.95, .72, .26))): x = .98 + .24 * i; [m.lathe((x, -.70, z + .04 * 0), [(.095, 0), (.095, .03), (.06, .03), (.075, .10), (.075, .22), (.06, .27), (.095, .27), (.095, .30), (0, .30)], 10, "white", [OAK, OAK, OAK, c, c, c, OAK, OAK])]
    return m


def lattice_panel(m, x, z, w, h, y=0.0, n=3):
    """A carved panel: a frame, eight-pointed stars that stand out from a dark ground."""
    m.box((x, y, z + h / 2), (w, .06, h), "wood", mul(OAK, 1.05), .012); m.box((x, y - .032, z + h / 2), (w - .12, .012, h - .12), "white", mul(OAK_D, .72), 0); a = (w - .14) / n; k = max(1, round((h - .14) / a))
    for i in range(n):
        for j in range(k): star(m, (x + (i - (n - 1) / 2) * a, y - .045, z + h / 2 + (j - (k - 1) / 2) * (h - .14) / k), (1, 0, 0), (0, 0, 1), a * .52, mul(OAK, 1.25), OAK_D)


def town_seal():
    """A golden seal with a wooden handle, lying slantwise, .5 m."""
    m = Model("town_seal"); m.push((0, 0, .17), ry=1.05); m.lathe((0, 0, -.24), [(0, 0), (.17, 0), (.19, .03), (.17, .09), (.08, .13), (.06, .17), (.09, .20)], 18, "white", GOLD); m.lathe((0, 0, -.04), [(.06, 0), (.10, .10), (.07, .20), (.10, .30), (.08, .38), (0, .42)], 14, "white", (.52, .24, .14)); star(m, (0, -.005, -.245), (1, 0, 0), (0, 1, 0), .13, (1, .93, .66), GOLD, 8); m.pop(); return m


def town_seal_wood():
    """The carved piece out of the old book: a small panel that stands."""
    m = Model("town_seal_wood"); lattice_panel(m, 0, 0, .86, .86, 0, 2); m.box((0, .06, .05), (.5, .22, .10), "wood", OAK_D, .02); star(m, (0, -.07, .43), (1, 0, 0), (0, 0, 1), .26, GOLD, OAK_D); return m


def town_wood_stall():
    """The carver's shop under a tiled roof: panels of stars, a panel on the bench, curls of wood, two chisels."""
    m = Model("town_wood_stall"); frame_of(m, roof="tiles", shelves=False); z = 1.045
    for x, w, h in ((-1.35, .85, 1.35), (-.30, .95, 1.55), (.80, .85, 1.35)): lattice_panel(m, x, 1.15, w, h, .84)
    m.push((-.15, -.70, z + .04), rx=-.30); lattice_panel(m, 0, 0, .95, .80, 0, 3); m.pop(); m.push((-1.75, -1.35, 0), rot=.25, rx=-.16); lattice_panel(m, 0, .02, .72, 1.15); m.pop()
    for i in range(3): m.box((1.35, -.60, z + .11 + .20 * i), (.52 - .06 * i, .36, .18), "wood", mul(OAK, .9 + .1 * i), .02); star(m, (1.35, -.785, z + .11 + .20 * i), (1, 0, 0), (0, 0, 1), .07, GOLD)
    for x, r in ((.62, .4), (.82, .7)): m.push((x, -.86, z + .03), rot=r); m.pole((-.20, 0, 0), (.02, 0, 0), .032, strip="white", tint=(.92, .56, .26), n=7); m.box((.13, 0, 0), (.22, .05, .012), "white", (.80, .84, .88), 0); m.pop()
    r = random.Random(4)
    for i in range(9):                                                                                 # curls of wood
        x, y, q = r.uniform(-1.3, .5), r.uniform(-1.0, -.82), r.uniform(.045, .075); P = [(x + q * (1 - .06 * k) * math.cos(k * .9 + i), y, z + .02 + q + q * (1 - .06 * k) * math.sin(k * .9 + i)) for k in range(8)]; [both(m, [(a[0], a[1], a[2]), (a[0], a[1] + .07, a[2]), (b[0], b[1] + .07, b[2]), (b[0], b[1], b[2])], "white", (1, .86, .60), (.92, .74, .48)) for a, b in zip(P, P[1:])]
    return m


def seal(m, c, r, ux=(1, 0, 0), uz=(0, 0, 1)):
    ux, uz = Vector(ux), Vector(uz); o = ux.cross(uz); c = Vector(c); n = 14; ring = lambda q, d: [c + o * d + (ux * math.cos(math.tau * i / n) + uz * math.sin(math.tau * i / n)) * q for i in range(n)]; a, b = ring(r, 0), ring(r * .92, r * .35)
    for i in range(n): j = (i + 1) % n; m.face([a[i], a[j], b[j], b[i]], Q4, "white", mul(GOLD, .82), True)
    m.face(b, [(.5, .5)] * n, "white", GOLD); star(m, c + o * (r * .37), ux, uz, r * .62, (1, .90, .55), mul(GOLD, .75))


def town_seal_stall():
    """The seal maker's shop: round golden seals on a slanting board, a sheet with red wax, a stamp."""
    m = Model("town_seal_stall"); frame_of(m, roof="tiles", shelves=False); z = 1.045; m.push((1.05, -.52, z), rx=-.38); m.box((0, .03, .55), (1.35, .06, 1.12), "wood", OAK, .02)
    for j in range(3): m.box((0, -.05, .05 + .36 * j), (1.35, .14, .04), "wood", mul(OAK, 1.1), 0); [seal(m, ((i - 1) * .42, -.02, .25 + .36 * j), .145) for i in range(3)]
    m.pop(); m.face([(-.95, -1.03, z + .006), (.12, -1.05, z + .006), (.16, -.42, z + .006), (-.91, -.40, z + .006)], Q4, "white", PAPER)
    for y, x in ((-1.03, -.42), (-.40, -.38)): m.pole((x - .54, y, z + .04), (x + .54, y - .02, z + .04), .045, strip="white", tint=mul(PAPER, .95), n=8)
    m.lathe((-.36, -.74, z + .008), [(.17, 0), (.18, .02), (.13, .03), (.12, .022), (0, .022)], 12, "white", [(.80, .12, .14), (.88, .18, .18), (.66, .08, .10), (.80, .12, .14)]); star(m, (-.36, -.74, z + .032), (1, 0, 0), (0, 1, 0), .09, (.94, .30, .28))
    m.lathe((-1.40, -.70, z), [(.16, 0), (.17, .08), (.06, .13), (.05, .20), (.09, .26), (.10, .36), (.06, .44), (0, .46)], 14, "white", [GOLD, GOLD, GOLD, mul(OAK_D, 1.1), mul(OAK_D, 1.2), mul(OAK_D, 1.2), mul(OAK_D, 1.1)]); [m.box((0, .84, 1.6 + .55 * k), (3.4, .05, .04), "wood", OAK, 0) for k in range(2)]
    for i in range(7): seal(m, (-1.35 + .45 * i, .78, 1.98 + (.55 if i % 2 else 0)), .17)
    return m


def town_kiln():
    """The potter's kiln: a round brick oven, 3 m high, a fire in its mouth."""
    m = Model("town_kiln"); m.lathe((0, 0, 0), [(1.55, 0), (1.58, .5), (1.50, 1.2), (1.22, 1.85), (.80, 2.35), (.42, 2.62), (.34, 2.95), (.42, 3.0), (.42, 3.12), (.26, 3.12)], 22, "plaster", [CLAY_D, CLAY, mul(CLAY, 1.05), mul(CLAY, 1.08), mul(CLAY, 1.12), mul(CLAY, 1.15), CLAY_D, CLAY_D, CLAY_D], u_rep=5.0)
    for i in range(14): t = math.tau * i / 14; u = Vector((-math.sin(t), math.cos(t), 0)); star(m, (1.40 * math.cos(t), 1.40 * math.sin(t), 1.62), u, (-math.cos(t) * .5, -math.sin(t) * .5, .85), .11, (.30, .14, .10), None, 6)
    m.push((0, -1.40, 0)); opening(m, 0, .35, 1.05, 1.15, -.12, (.26, .08, .05), CLAY_D, 6, .22, .22); m.box((0, -.05, .17), (1.7, .7, .34), "white", mul(CLAY, .95), .04, u_m=.8)
    for x, h, c in ((-.24, .62, (1, .46, .12)), (0, .86, (1, .66, .18)), (.25, .58, (1, .46, .12)), (-.10, .42, (1, .92, .50)), (.13, .46, (1, .92, .50))): y = -.16 - .02 * (c[1] > .8); m.face([(x - .16, y, .38), (x + .16, y, .38), (x + .11, y, .38 + h * .5), (x, y, .38 + h), (x - .13, y, .38 + h * .45)], [(.5, .5)] * 5, "white", [c, c, mul(c, 1.1), (1, .95, .6), mul(c, 1.1)])
    m.pop(); return m


def vase(m, x, y, z, s, base, band, seed=0):
    pr = [(.20, 0), (.24, .04), (.40, .26), (.45, .46), (.38, .66), (.20, .80), (.16, .92), (.23, 1.0), (.18, 1.0)]; m.lathe((x, y, z), [(a * s, b * s) for a, b in pr], 18, "white", [band, base, base, base, band, base, GOLD, GOLD]); n = 9
    for i in range(n): t = math.tau * i / n + seed; star(m, (x + math.cos(t) * .455 * s, y + math.sin(t) * .455 * s, z + .45 * s), (-math.sin(t), math.cos(t), 0), (0, 0, 1), .13 * s, band, GOLD, 6)


def town_vases():
    """Painted jars and plain ones, standing together, 1.6 m high."""
    m = Model("town_vases"); C = (.99, .88, .62); vase(m, -.62, .12, 0, 1.5, TEAL, C); vase(m, .26, -.18, 0, .95, C, TEAL, .3); vase(m, .92, .10, 0, 1.15, TEAL_L, C, .6); vase(m, -.02, -.72, 0, .62, TEAL, C); m.lathe((.42, .60, 0), [(.22, 0), (.40, .3), (.42, .55), (.22, .85), (.26, 1.0), (.2, 1.0)], 14, "white", [CLAY_D, CLAY, CLAY, CLAY, CLAY_D]); return m


def town_potter():
    """The potter's table with its round stone, without the clay (that one turns)."""
    m = Model("town_potter"); m.lathe((0, 0, 0), [(.42, 0), (.40, .1), (.26, .2), (.26, .62), (.62, .74), (.66, .80), (.66, .90), (.60, .92), (0, .92)], 20, "white", [SAND_D, SAND_D, SAND_D, SAND, SAND, SAND_L, SAND_L, mul(CLAY, 1.1)]); m.box((.98, .15, .32), (.60, .50, .64), "wood", OAK, .03); m.lathe((.98, .15, .64), [(.22, 0), (.26, .16), (.22, .16)], 12, "white", [CLAY_D, CLAY]); return m


def town_clay():
    """The jar on the turning stone, wet clay; its foot at the origin."""
    m = Model("town_clay"); m.lathe((0, 0, 0), [(.46, 0), (.46, .04), (.20, .05), (.31, .20), (.33, .36), (.25, .54), (.14, .68), (.15, .80), (.20, .86), (.14, .86)], 20, "white", [mul(CLAY, .9), CLAY, CLAY, mul(CLAY, 1.06), CLAY, mul(CLAY, 1.06), CLAY, mul(CLAY, 1.1), CLAY_D], ribs=.06); return m


def town_aqueduct():
    """An old water way on arches, 21 m long, 6 m high; water runs on it."""
    m = Model("town_aqueduct"); A = []
    for i in range(5): A.append(arch(-8.4 + 4.2 * i, 2.9, 0, 4.4, 7))
    hole = lambda l: l if area(l) < 0 else l[::-1]
    for a in A:
        for (x0, z0), (x1, z1) in zip(a, a[1:]): m.face([(x0, -.7, z0), (x0, .7, z0), (x1, .7, z1), (x1, -.7, z1)], Q4, "white", mul(SAND_D, .9))
        m.frame((-10.5, -.7), (10.5, -.7), [(p + 10.5, q) for p, q in a], .26, .08, SAND_L, "white")
    m.box((0, 0, 5.35), (21.2, 1.7, .22), "white", SAND_L, .03); m.box((0, -.72, 5.62), (21.2, .16, .40), "white", SAND, .02); m.box((0, .72, 5.62), (21.2, .16, .40), "white", SAND, .02); m.box((0, 0, 5.70), (21.0, 1.3, .06), "white", (.36, .80, .90), 0); m.bake(rays=24)
    m.panel((0, -.7, 0), (1, 0, 0), (0, 0, 1), [(-10.5, 0), (10.5, 0), (10.5, 5.25), (-10.5, 5.25)], [hole(a) for a in A], "plaster", SAND, 3.0, None, grad=(SAND_D, SAND_L)); m.baked = True; return m


def town_fountain(dry=False):
    """The great fountain, 5.4 m wide: a tiled basin, two bowls, arcs of water."""
    m = Model("town_fountain_dry" if dry else "town_fountain"); n = 28; W1, W2 = ((.80, .96, 1.0), (.52, .86, .95)) if not dry else (SAND, mul(SAND_D, .84)); m.lathe((0, 0, 0), [(2.72, 0), (2.72, .10), (2.60, .10), (2.60, .72), (2.74, .72), (2.74, .86), (2.42, .86), (2.42, .66), (0, .66)], n, "white", [SAND_D, SAND_D, TEAL, SAND_L, SAND_L, SAND_L, SAND_L, W2])
    for i in range(24): t = math.tau * i / 24; star(m, (2.615 * math.cos(t), 2.615 * math.sin(t), .41), (-math.sin(t), math.cos(t), 0), (0, 0, 1), .27, SAND_L, GOLD)
    m.lathe((0, 0, .6), [(.60, 0), (.42, .22), (.34, .8), (.50, .96), (1.35, 1.14), (1.46, 1.26), (1.46, 1.36), (1.30, 1.36), (1.25, 1.28), (.24, 1.28), (.20, 1.9), (.30, 2.02), (.74, 2.14), (.80, 2.24), (.80, 2.30), (.68, 2.30), (.12, 2.24), (.09, 2.6), (0, 2.66)], 22, "white", [SAND_L, TEAL, SAND_L, SAND_L, TEAL, GOLD, SAND_L, SAND_L, W2, TEAL, SAND_L, TEAL_L, GOLD, SAND_L, SAND_L, W2, GOLD, GOLD])
    def jet(p, d, r, h, wide):                                                                        # one arc of water, a flat band
        P = [Vector(p) + Vector((d[0] * r * f, d[1] * r * f, h * 4 * f * (1 - f) * .55 - (p[2] - .68) * f * f)) for f in (k / 8 for k in range(9))]; s = Vector((-d[1], d[0], 0)) * wide
        for k in range(8): c = mix((1, 1, 1), W1, k / 8); both(m, [P[k] - s, P[k] + s, P[k + 1] + s * 1.1, P[k + 1] - s * 1.1], "white", c, c)
    if dry: return m
    for i in range(10): t = math.tau * i / 10; jet((1.40 * math.cos(t), 1.40 * math.sin(t), 1.96), (math.cos(t), math.sin(t)), .72, .30, .055)
    for i in range(8): t = math.tau * (i + .5) / 8; jet((.10 * math.cos(t), .10 * math.sin(t), 3.24), (math.cos(t), math.sin(t)), .95, 1.0, .035)
    for i in range(12): t = math.tau * i / 12; m.lathe((2.02 * math.cos(t), 2.02 * math.sin(t), .665), [(.26, 0), (.20, .012), (0, .012)], 8, "white", (1, 1, 1))
    return m


def town_fountain_dry(): return town_fountain(True)


def town_pavilion():
    """A garden house on six posts, 4.6 m wide, 5 m high: pointed arches with tiles, a tiled roof."""
    m = Model("town_pavilion"); R = 2.25; P = [(R * math.cos(math.pi / 6 + math.pi / 3 * i), R * math.sin(math.pi / 6 + math.pi / 3 * i)) for i in range(6)]; m.lathe((0, 0, 0), [(2.75, 0), (2.75, .16), (2.55, .16), (2.55, .30), (0, .30)], 6 * 3, "white", [SAND_D, SAND_L, SAND_D, SAND_L])
    for x, y in P: m.lathe((x, y, .3), [(.24, 0), (.24, .35), (.13, .45), (.12, 2.5), (.20, 2.62), (.20, 2.75)], 10, "white", [SAND_L, SAND_D, OAK, OAK, GOLD, GOLD])
    for i in range(6):
        a, b = Vector((*P[i], 0)), Vector((*P[(i + 1) % 6], 0)); d = b - a; L = d.length; mid = (a + b) / 2; u = d.normalized(); o = u.cross(Vector((0, 0, 1)))
        if o.dot(mid) < 0: a, b = b, a; u = -u; o = -o
        if mid.y < -1.5: continue                                                                     # the side towards the child stays open
        q = arch(L / 2, L - .5, 0, 2.35, 6); top = [(x, z) for x, z in q if z > 1.2]
        for (x0, z0), (x1, z1) in zip(top, top[1:]): both(m, [a + u * x0 + Vector((0, 0, .3 + z0)), a + u * x1 + Vector((0, 0, .3 + z1)), a + u * x1 + Vector((0, 0, 3.2)), a + u * x0 + Vector((0, 0, 3.2))], "white", TEAL, OAK)
        for x in (.45, L / 2 - .5, L / 2 + .5, L - .45): star(m, a + u * x + o * .02 + Vector((0, 0, 2.86 if abs(x - L / 2) < .6 else 2.55)), u, (0, 0, 1), .17, SAND_L, GOLD)
    m.lathe((0, 0, 3.10), [(2.42, 0), (2.42, .22), (2.30, .22)], 18, "white", [GOLD, OAK]); m.lathe((0, 0, 3.26), [(2.95, 0), (1.5, .95), (0, 1.70)], 6, "tiles", [ROOF, mul(ROOF, 1.06)], u_rep=6); m.lathe((0, 0, 3.24), [(0, 0), (2.95, .0)], 6, "wood", OAK_D); m.lathe((0, 0, 4.85), [(.16, 0), (.10, .16), (.17, .30), (.05, .46), (0, .62)], 10, "white", GOLD)
    a = P[4]; lamp(m, P[3][0] * .92, P[3][1] * 1.05, 2.9, 1.1, .2); lamp(m, P[5][0] * .92, P[5][1] * 1.05, 2.9, 1.1, .2); return m


def town_machine():
    """The inventor's machine on its carved bench: a glass pipe with water in it, brass pipes, two axles for gears (they turn in the game) at (-.42,-.42,1.62) and (.10,-.42,2.05)."""
    m = Model("town_machine"); m.box((0, 0, .45), (2.6, 1.0, .9), "wood", OAK, .04, u_m=1.6); m.box((0, 0, .95), (2.75, 1.15, .10), "wood", mul(OAK, 1.1), .02); [star(m, (-1.0 + .5 * i, -.52, .46), (1, 0, 0), (0, 0, 1), .19, mul(OAK, 1.25), OAK_D) for i in range(5)]
    m.box((-.16, .10, 1.72), (1.30, .10, 1.50), "wood", OAK_D, .04); m.box((-.16, .04, 1.72), (1.14, .04, 1.34), "white", NIGHT, 0); [star(m, (x, .012, z), (1, 0, 0), (0, 0, 1), .10, GOLD, None, 5) for x, z in ((-.62, 2.24), (.30, 1.24), (-.60, 1.20))]; m.pole((-.42, .05, 1.62), (-.42, -.50, 1.62), .05, strip="white", tint=GOLD, n=8); m.pole((.10, .05, 2.05), (.10, -.50, 2.05), .05, strip="white", tint=GOLD, n=8);
    m.lathe((.88, 0, 1.0), [(.34, 0), (.36, .10), (.28, .18), (.25, .18), (.25, 1.35), (.30, 1.35), (.32, 1.47), (.12, 1.60), (.10, 1.80), (0, 1.80)], 16, "white", [GOLD, GOLD, GOLD, (.30, .76, .90), GOLD, GOLD, GOLD, GOLD, GOLD]); m.lathe((.88, 0, 1.98), [(.255, 0), (.255, .37)], 16, "white", (.86, .97, 1.0))
    for i in range(7): t = i * 2.4; m.lathe((.88 + .254 * math.cos(-1.57 + .7 * math.sin(t)), .254 * math.sin(-1.57 + .7 * math.sin(t)), 1.25 + .11 * i), [(0, 0), (.035, .035), (0, .07)], 6, "white", (.92, 1, 1))
    pts = [(.88, 0, 2.7), (1.28, 0, 2.7), (1.28, 0, 1.25), (1.05, 0, 1.12)]; [m.pole(a, b, .055, strip="white", tint=GLASS if i == 1 else GOLD, n=8) for i, (a, b) in enumerate(zip(pts, pts[1:]))]; m.lathe((-1.05, -.05, 1.0), [(.18, 0), (.20, .25), (.12, .34), (.12, .42), (0, .42)], 12, "white", GOLD); m.pole((-1.05, -.05, 1.30), (-1.05, -.60, 1.30), .04, strip="white", tint=GOLD, n=7); m.pole((-1.05, -.60, 1.30), (-1.05, -.60, 1.62), .035, strip="white", tint=GOLD, n=7); m.lathe((-1.05, -.60, 1.60), [(0, 0), (.07, .05), (.05, .14), (0, .17)], 8, "white", MAROON); return m


def town_gear():
    """A brass gear, 1 m across, its middle at the origin, its axle along y (front to -y)."""
    m = Model("town_gear"); n = 12; T = .06
    def ring(r0, r1, k, c, y0=-T, y1=T):
        for i in range(k):
            a, b = math.tau * i / k, math.tau * (i + 1) / k; p = lambda r, t, y: (r * math.cos(t), y, r * math.sin(t)); m.face([p(r0, a, y0), p(r1, a, y0), p(r1, b, y0), p(r0, b, y0)], Q4, "white", c); m.face([p(r1, a, y0), p(r1, a, y1), p(r1, b, y1), p(r1, b, y0)], Q4, "white", mul(c, .82)); m.face([p(r0, b, y0), p(r0, b, y1), p(r0, a, y1), p(r0, a, y0)], Q4, "white", mul(c, .7)); m.face([p(r0, b, y1), p(r1, b, y1), p(r1, a, y1), p(r0, a, y1)], Q4, "white", mul(c, .8))
    ring(.30, .42, 24, GOLD); ring(0.02, .11, 12, mul(GOLD, .9), -T * 1.4, T * 1.4)
    for i in range(n): t = math.tau * i / n; m.push((0, 0, 0), ry=-t); m.box((.46, 0, 0), (.10, 2 * T, .12), "white", GOLD, .012); m.pop()
    for i in range(6): t = math.tau * i / 6; m.push((0, 0, 0), ry=-t); m.box((.20, 0, 0), (.24, T * 1.3, .055), "white", mul(GOLD, .94), 0); m.pop()
    return m


def town_starlamp(name="town_starlamp"):
    """The inventor's star lamp, 1.5 m high: a brass drum cut through with stars, warm light behind them, a round eye at the top that throws the light up."""
    m = Model(name); W = (1.0, .86, .46); m.lathe((0, 0, 0), [(.56, 0), (.58, .10), (.44, .18), (.40, .26), (.46, .32)], 20, "white", [GOLD, mul(GOLD, .86), GOLD, TEAL]); m.lathe((0, 0, .32), [(.44, 0), (.44, .66)], 20, "white", mul(OAK_D, 1.05)); m.lathe((0, 0, .98), [(.50, 0), (.52, .07), (.44, .14), (.34, .24), (.20, .32), (.20, .44), (.27, .48), (.27, .54), (.19, .54), (0, .50)], 20, "white", [GOLD, GOLD, TEAL, GOLD, GOLD, GOLD, GOLD, W, W])
    for i in range(10):
        t = math.tau * (i + .25) / 10; c, s = math.cos(t), math.sin(t); star(m, (.448 * c, .448 * s, .65 + (.17 if i % 2 else -.15)), (-s, c, 0), (0, 0, 1), .15 if i % 2 else .12, W, W, 8 if i % 2 else 5); m.pole((.455 * math.cos(t + .314), .455 * math.sin(t + .314), .32), (.455 * math.cos(t + .314), .455 * math.sin(t + .314), .98), .022, strip="white", tint=GOLD, n=6)
    return m


def town_bloom_arch():
    """An arch of flowers over a garden path, 3.4 m high."""
    m = Model("town_bloom_arch"); r = random.Random(3); n = 11
    for i in range(n): t = math.pi * i / (n - 1); x, z = 1.45 * math.cos(t), 1.5 + 1.5 * math.sin(t); petals(m, (x, 0, z), (.42, .38, .40), 18, r, big=.13)
    for s in (-1, 1): [petals(m, (s * 1.45, 0, z), (.40, .38, .42), 18, r, big=.13) for z in (.35, .95)]
    return m


def town_garden(dry=False):
    """The ground of the garden: a round paved place in grass, a path to the back, the stone edge of a canal on the left (its water is the game's)."""
    m = Model("town_garden_dry" if dry else "town_garden"); rnd = random.Random(15); G = [(.42, .70, .26), (.52, .78, .32), (.46, .74, .28)] if not dry else [(.76, .64, .36), (.82, .71, .42), (.72, .62, .34)]; edge = lambda y: -7.6 - .5 * math.sin(y * .22) if y < 26 else -99
    for i in range(16):
        for j in range(12):
            x0, y0 = -8 + 4 * i - 0, -8 + 5 * j; x1, y1 = x0 + 4, y0 + 5; q = [(max(x0, edge(y0)) if i == 0 else x0, y0), (x1, y0), (x1, y1), (max(x0, edge(y1)) if i == 0 else x0, y1)]; m.face([(a, b, -.02) for a, b in q], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + j + 2) % 3], G[(i + j + 1) % 3]])
    for i in range(9):
        for j in range(12): x0, y0 = -16 - 4 * i, -8 + 5 * j; m.face([(x0 - 4, y0, -.02), (x0, y0, -.02), (x0, y0 + 5, -.02), (x0 - 4, y0 + 5, -.02)], Q4, "white", [G[(i + j) % 3], G[(i + j + 1) % 3], G[(i + j + 2) % 3], G[(i + j + 1) % 3]])
    m.face([(-7.5, -8, -.005), (15, -8, -.005), (15, 3.2, -.005), (-7.3, 3.2, -.005)], Q4, "white", (.58, .44, .30)); inn = lambda x, y: -7.3 < x < 14.6 and y < 3.2 and not math.hypot(x, y - 3.6) < 3.35; paving(m, inn, -8, 15, -8, 3.2, rnd, 1.15, .78); paving(m, lambda x, y: abs(x - 4.2 - .25 * (y - 3)) < 1.3, 1, 14, 3.4, 30, rnd, 1.5, 1.2, .004)
    edge_stones(m, [(edge(y) + .12, y) for y in range(26, -9, -3)], 0, rnd, size=1.2, fine=0); edge_stones(m, [(-16 - .1, y) for y in range(-8, 27, 5)], 0, rnd, size=2.2, fine=0); return m


def town_garden_dry(): return town_garden(True)


def town_blooms_dry():
    """The flower bush of the garden before the water comes: its leaves hang, no flower is open."""
    m = Model("town_blooms_dry"); rnd = random.Random(12)
    for i in range(70):
        a, r = rnd.uniform(0, math.tau), rnd.uniform(0, 1) ** .6; h = .62 * (1 - r * r) + .10; p = Vector((.95 * r * math.cos(a), .75 * r * math.sin(a), h)); d = Vector((math.cos(a), math.sin(a), 0)); s = Vector((-d.y, d.x, 0)) * rnd.uniform(.05, .09); q = p + d * rnd.uniform(.10, .18) + Vector((0, 0, .04)); e = q + d * .07 - Vector((0, 0, rnd.uniform(.16, .28))); c = rnd.choice([(.62, .50, .24), (.70, .56, .28), (.54, .46, .22), (.50, .52, .24)])
        both(m, [p - s * .5, q - s, q + s, p + s * .5], "white", c, mul(c, .8)); both(m, [q - s, e, q + s], "white", mul(c, .88), mul(c, .7))
    for i in range(9): a = math.tau * i / 9 + .3; m.pole((0, 0, 0), (.5 * math.cos(a), .4 * math.sin(a), .45), .016, strip="white", tint=(.48, .36, .20), n=4, caps=False)
    return m


def town_terrace():
    """The terrace of the stars, 26 x 14 m: dark blue stone with golden seams, a carved rail round the back, lit lamps on its posts."""
    m = Model("town_terrace"); rnd = random.Random(19); m.face([(-13, -7, -.03), (13, -7, -.03), (13, 7, -.03), (-13, 7, -.03)], Q4, "white", (.86, .66, .30)); y = -7; j = 0; B = [(.44, .50, .74), (.50, .56, .80), (.40, .46, .70), (.55, .60, .82)]
    while y < 7:
        x = -13 - (.8 if j % 2 else 0)
        while x < 13: w = 1.6 * rnd.uniform(.9, 1.1); a, b = max(x + .016, -13), min(x + w - .016, 13); b > a and m.face([(a, y + .016, 0), (b, y + .016, 0), (b, y + .984, 0), (a, y + .984, 0)], Q4, "white", mul(rnd.choice(B), rnd.uniform(.94, 1.08))); x += w
        y += 1; j += 1
    R = [(-12.4, -5.5), (-11.6, -1.5), (-9.2, 2.2), (-5.4, 4.6), (-1.0, 5.6), (3.4, 5.2), (7.6, 3.6), (10.8, .8), (12.4, -3.0)]
    for p, q in zip(R, R[1:]):
        p, q = Vector(p), Vector(q); d = q - p; L = d.length; r = math.atan2(d.y, d.x); c = (p + q) / 2; m.push((c.x, c.y, 0), rot=r); m.box((0, 0, .10), (L, .34, .20), "white", SAND_D, .02); m.box((0, 0, 1.12), (L, .36, .14), "white", SAND_L, .02); m.box((0, 0, .60), (L, .06, .82), "white", NIGHT, 0); k = int(L / .62)
        for i in range(k): [star(m, ((i - (k - 1) / 2) * L / k, s * .035, .60), (-s, 0, 0), (0, 0, 1), .30, SAND_L, GOLD) for s in (-1,)]
        m.pop()
    for x, y in R:
        m.box((x, y, .66), (.52, .52, 1.32), "white", SAND, .04); m.box((x, y, 1.36), (.66, .66, .12), "white", SAND_L, .03); m.lathe((x, y, 1.42), [(.20, 0), (.22, .06), (.17, .12), (.22, .56), (.25, .62), (.14, .78), (.05, .84), (0, .96)], 8, "white", [GOLD, GOLD, (1, .93, .60), GOLD, GOLD, GOLD, GOLD])
    return m


def town_star_desk():
    """A slanting table with a map of the sky on it (dots and lines, nothing written), an ink pot."""
    m = Model("town_star_desk"); [m.box((s * .95, y, .38), (.13, .13, .76), "wood", OAK_D, .02) for s in (-1, 1) for y in (-.45, .45)]; m.box((0, 0, .78), (2.2, 1.15, .26), "wood", OAK, .03); [star(m, (-.8 + .4 * i, -.585, .78), (1, 0, 0), (0, 0, 1), .11, GOLD, NIGHT) for i in range(5)]
    m.push((0, -.42, .95), rx=.72); m.box((0, .62, -.03), (2.15, 1.3, .07), "wood", mul(OAK, 1.08), .02); m.box((0, .62, .012), (1.70, 1.08, .012), "white", PAPER, 0); [m.pole((s * .86, .08, .03), (s * .86, 1.16, .03), .045, strip="white", tint=mul(PAPER, .94), n=7) for s in (-1, 1)]
    r = .46; ink = (.20, .28, .52); [m.face([(q * math.cos(a), .62 + q * math.sin(a), .021), ((q + .014) * math.cos(a), .62 + (q + .014) * math.sin(a), .021), ((q + .014) * math.cos(b), .62 + (q + .014) * math.sin(b), .021), (q * math.cos(b), .62 + q * math.sin(b), .021)], Q4, "white", ink) for q in (r, r * .62) for a, b in ((math.tau * i / 28, math.tau * (i + 1) / 28) for i in range(28))]
    S = [(-.30, .40), (-.16, .62), (.05, .70), (.20, .56), (.34, .78), (.08, .92), (-.22, .86)]
    for (a, b), (c, d) in zip(S, S[1:]): m.pole((a, b, .022), (c, d, .022), .007, strip="white", tint=ink, n=4, caps=False)
    [star(m, (a, b, .026), (1, 0, 0), (0, 1, 0), .055, (.92, .56, .10), None, 5) for a, b in S]; m.pop(); m.lathe((.98, -.42, .91), [(.09, 0), (.10, .10), (.05, .14), (.06, .17)], 10, "white", NIGHT); return m


def town_star_globe():
    """A globe of the night sky, 2.6 m high: dark blue, its stars golden, in a brass half ring."""
    m = Model("town_star_globe"); m.lathe((0, 0, 0), [(1.05, 0), (1.05, .14), (.85, .14), (.85, .28), (.55, .34), (.42, .52), (.16, .60), (.12, .78)], 22, "white", [GOLD, mul(GOLD, .85), NIGHT, GOLD, GOLD, mul(GOLD, .85), GOLD]); c = Vector((0, 0, 1.68)); r = .88; n = 12
    m.lathe(c - Vector((0, 0, r)), [(r * math.sin(math.pi * i / n), r - r * math.cos(math.pi * i / n)) for i in range(n + 1)], 24, "white", [mix(NIGHT_L, NIGHT, abs(i - 6) / 6) for i in range(n + 1)], blend=True); rnd = random.Random(8); S = [(-.55, .30), (-.25, .55), (.15, .42), (.38, .62), (.58, .10), (.10, -.22), (-.38, -.15)]
    at = lambda a, b, k=1.0: c + Vector((math.sin(a) * math.cos(b), -math.cos(a) * math.cos(b), math.sin(b))) * r * k
    def st(a, b, q, col): d = (at(a, b) - c).normalized(); u = Vector((0, 0, 1)).cross(d).normalized() * -1; star(m, at(a, b, 1.012), -u, Vector((0, 0, 1)) - d * d.z, q, col, None, 5)
    for (a, b), (e, f) in zip(S, S[1:] + S[:1]): m.pole(at(a, b, 1.008), at(e, f, 1.008), .010, strip="white", tint=(1, .88, .5), n=4, caps=False, segs=1)
    [st(a, b, .10, (1, .86, .40)) for a, b in S]; [st(rnd.uniform(-1.5, 1.5), rnd.uniform(-1, 1.1), .035, (1, .97, .85)) for _ in range(26)]
    for i in range(18): a, b = -math.pi / 2 + math.pi * i / 18, -math.pi / 2 + math.pi * (i + 1) / 18; P = lambda t: c + Vector((-math.cos(t) * r * 1.13, 0, math.sin(t) * r * 1.13)); m.pole(P(a), P(b), .045, strip="white", tint=GOLD, n=6, caps=False)
    m.lathe(c + Vector((0, 0, r * 1.02)), [(.05, 0), (.10, .08), (.05, .16), (.08, .24), (0, .32)], 8, "white", GOLD); return m


def town_astrolabe():
    """A great brass astrolabe on a foot, 3 m high (what the learned looked at the sky with long before there were telescopes): a ring with marks, a net of stars, a pointer."""
    m = Model("town_astrolabe"); m.lathe((0, 0, 0), [(1.2, 0), (1.2, .14), (1.0, .14), (1.0, .28), (.60, .36), (.40, .58), (.18, .66), (.15, .92)], 22, "white", [GOLD, mul(GOLD, .85), NIGHT, GOLD, GOLD, mul(GOLD, .85), GOLD]); [star(m, (math.sin(t) * 1.012, -math.cos(t) * 1.012, .21), (math.cos(t), math.sin(t), 0), (0, 0, 1), .07, GOLD) for t in (-1.2, -.6, 0, .6, 1.2)]
    m.push((0, 0, 1.95), rot=0, rx=-.12); k = 40; P = lambda r, t, y=0: (r * math.cos(t), y, r * math.sin(t)); T = math.tau
    def ring(r0, r1, c, y0=-.06, y1=.06):
        for i in range(k): a, b = T * i / k, T * (i + 1) / k; m.face([P(r0, a, y0), P(r1, a, y0), P(r1, b, y0), P(r0, b, y0)], Q4, "white", c); m.face([P(r1, a, y0), P(r1, a, y1), P(r1, b, y1), P(r1, b, y0)], Q4, "white", mul(c, .8)); m.face([P(r0, b, y0), P(r0, b, y1), P(r0, a, y1), P(r0, a, y0)], Q4, "white", mul(c, .7)); m.face([P(r0, b, y1), P(r1, b, y1), P(r1, a, y1), P(r0, a, y1)], Q4, "white", mul(c, .8))
    ring(.98, 1.16, GOLD); ring(0, .985, NIGHT, -.01, .04); ring(.55, .60, GOLD, -.035, 0); m.push((.18, 0, .16)); ring(.36, .41, mul(GOLD, 1.05), -.045, -.01); m.pop()
    for i in range(36): t = T * i / 36; a = .03 if i % 3 else .055; m.face([P(1.0, t - .008, -.064), P(1.0 + a * 2, t - .008, -.064), P(1.0 + a * 2, t + .008, -.064), P(1.0, t + .008, -.064)], Q4, "white", (.42, .26, .10))
    for t, r in ((.5, .8), (1.3, .72), (2.2, .82), (3.0, .74), (3.9, .80), (4.7, .72), (5.5, .84)): m.pole(P(.58, t + .15, -.03), P(r, t, -.03), .018, strip="white", tint=GOLD, n=5, caps=False); star(m, P(r, t, -.05), (1, 0, 0), (0, 0, 1), .085, (1, .92, .60), None, 5)
    m.push((0, -.08, 0), ry=-.62); m.box((0, 0, 0), (2.0, .03, .10), "white", mul(GOLD, 1.08), .01); m.pop(); m.push((0, -.13, 0), rx=math.pi / 2); m.lathe((0, 0, -.03), [(.10, 0), (.10, .06), (0, .06)], 12, "white", mul(GOLD, .9)); m.pop()
    m.lathe((0, 0, 1.12), [(.14, 0), (.20, .10), (.08, .24), (0, .24)], 10, "white", GOLD); m.push((0, 0, 1.46), rx=math.pi / 2); [m.pole((.12 * math.cos(T * i / 12), .12 * math.sin(T * i / 12), 0), (.12 * math.cos(T * (i + 1) / 12), .12 * math.sin(T * (i + 1) / 12), 0), .028, strip="white", tint=GOLD, n=5, caps=False) for i in range(12)]; m.pop(); m.pop(); return m


def town_dome():
    """The house of the stars, 5 m high: a round house with lit windows, its blue dome open in front, golden rings inside."""
    m = Model("town_dome"); m.lathe((0, 0, 0), [(2.5, 0), (2.5, .25), (2.3, .25), (2.3, .45), (2.02, .45), (2.02, 2.55), (2.25, 2.6), (2.25, 2.85), (1.95, 2.85)], 28, "white", [SAND_D, SAND_L, SAND_D, SAND_L, SAND, GOLD, SAND_L, SAND_L]); LIT = (1.0, .82, .42)
    for i in range(8):
        t = math.tau * i / 8; m.push((0, 0, .45), rot=t); opening(m, 0, 0 if i == 0 else .55, 1.0 if i == 0 else .62, 1.85 if i == 0 else 1.15, -2.02, LIT if i else (.98, .72, .34), GOLD, 6, .08, .12); i or [m.box((x, -2.05, .9), (.03, .02, 1.7), "white", OAK_D, 0) for x in (-.25, 0, .25)]; m.pop()
        m.push((0, 0, .45), rot=t + math.pi / 8); m.lathe((0, -2.08, 0), [(.16, 0), (.11, .15), (.10, 1.8), (.17, 2.0), (.17, 2.1)], 8, "white", [GOLD, SAND_L, SAND_L, GOLD]); m.pop()
    for k in range(3): m.box((0, -2.75 - .28 * k + .0, .36 - .12 * k), (1.7 + .25 * k, .36, .12), "white", SAND_L, .02)
    n, q, R = 24, 8, 1.92; pt = lambda i, j, r=R: Vector((r * math.cos(math.pi / 2 * j / q) * math.sin(math.tau * i / n), -r * math.cos(math.pi / 2 * j / q) * math.cos(math.tau * i / n), 2.85 + r * 1.05 * math.sin(math.pi / 2 * j / q)))
    for i in range(n):
        if i in (0, 1, n - 1, n - 2): continue                                                      # the slit
        for j in range(q): c = mix(NIGHT_L, NIGHT, j / q); f = [pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)]; f = f[:3] if j == q - 1 else f; u = [(.5, .5)] * len(f); m.face(f, u, "white", mul(c, .93 if i % 4 == 0 else 1), True); m.face(f[::-1], u, "white", (.30, .20, .14))
        if i % 2 == 0: p = pt(i + .5, 2.6, R * 1.01); d = (p - Vector((0, 0, 2.85))).normalized(); u = Vector((0, 0, 1)).cross(d).normalized(); star(m, p, u, d.cross(u), .16, GOLD, None, 5)
    for i in (2, n - 2): [m.pole(pt(i, j), pt(i, j + 1), .06, strip="white", tint=GOLD, n=6, caps=False) for j in range(q)]
    m.lathe((0, 0, 4.84), [(.22, 0), (.10, .14), (.20, .30), (.06, .46), (0, .7)], 10, "white", GOLD)
    for turn, tilt, c in ((0, 0, GOLD), (.9, math.pi / 2, mul(GOLD, 1.1)), (0, .42, GOLD)): m.push((0, -.35, 3.75), rot=turn, rx=tilt); [m.pole((.62 * math.cos(math.tau * i / 20), .62 * math.sin(math.tau * i / 20), 0), (.62 * math.cos(math.tau * (i + 1) / 20), .62 * math.sin(math.tau * (i + 1) / 20), 0), .035, strip="white", tint=c, n=5, caps=False) for i in range(20)]; m.pop()
    m.lathe((0, -.35, 3.60), [(0, 0), (.13, .05), (.17, .15), (.13, .25), (0, .30)], 12, "white", (1, .84, .36)); return m


def town_hall_in():
    """The inside of the great library: a half round hall, 22 m wide, two floors of shelves between columns, a carved gallery, tall windows of turquoise glass, a stone floor."""
    m = Model("town_hall_in"); rnd = random.Random(23); R = 10.5; n = 11; F = [(.93, .80, .60), (.88, .74, .54), (.96, .85, .66)]; H = Vector((0, 0, 1)); w = 2 * R * math.sin(math.pi * 1.16 / n / 2)
    for i in range(14):
        for j in range(11): x, y = -12.6 + 1.8 * i, -9 + 1.8 * j; m.face([(x + .012, y + .012, 0), (x + 1.788, y + .012, 0), (x + 1.788, y + 1.788, 0), (x + .012, y + 1.788, 0)], Q4, "white", mul(F[(i * 2 + j) % 3], rnd.uniform(.97, 1.03)))
    m.face([(-13, -9.2, -.01), (13, -9.2, -.01), (13, 12, -.01), (-13, 12, -.01)], Q4, "white", (.60, .46, .30))
    for i in range(n):
        t = -math.pi * .58 + math.pi * 1.16 * (i + .5) / n; m.push((R * math.sin(t), R * math.cos(t) - 1.0, 0), rot=-t); mid = i == n // 2
        m.box((0, .5, 4.6), (w, .1, 9.2), "white", (.52, .34, .20), 0)
        if mid: opening(m, 0, 0, 2.0, 3.6, .44, (.98, .80, .46), SAND_L, 9, .12, .24); opening(m, 0, 0, 1.2, 2.6, .43, (.74, .92, .92), GOLD, 7, .05, .08)
        for z0, rows in ((.55, 4), (4.55, 3)):
            if mid and z0 < 1: continue
            m.box((0, .20, z0 - .28 if z0 < 1 else z0 - .05), (w - .55, .62, .5 if z0 < 1 else .1), "wood", OAK_D, 0)
            for k in range(rows): z = z0 + .74 * k; m.box((0, .20, z), (w - .55, .50, .06), "wood", OAK, 0); q = [(-(w - .6) / 2, .0, z + .03), ((w - .6) / 2, .0, z + .03), ((w - .6) / 2, .0, z + .03 + rnd.uniform(.54, .60)), (-(w - .6) / 2, .0, z + .60)]; u0 = rnd.random() * 3; m.face(q, [(u0, 0), (u0 + (w - .6) / um("books", .57), 0), (u0 + (w - .6) / um("books", .57), 1), (u0, 1)], "books", (1, .95, .88))
        fr = arch(0, w - .5, 0, 3.72, 6); m.frame((-w / 2, -.12), (w / 2, -.12), [(p + w / 2, z) for p, z in fr], .16, .10, SAND_L, "white")
        m.box((0, -.42, 4.05), (w + .05, 1.0, .22), "white", SAND_L, .02); m.box((0, -.88, 4.62), (w + .05, .07, .78), "white", OAK_D, 0); [star(m, ((j - 1.5) * w / 4, -.925, 4.62), (1, 0, 0), (0, 0, 1), .30, mul(OAK, 1.2), OAK_D) for j in range(4)]; m.box((0, -.88, 5.06), (w + .08, .16, .10), "wood", mul(OAK, 1.15), 0)
        m.box((0, .1, 6.98), (w + .05, .6, .3), "white", GOLD, .02); opening(m, 0, 7.25, w - .9, 1.9, .42, (.30, .82, .84), SAND_L, 7, .10, .16)
        for j in range(3): star(m, ((j - 1) * .55, .38, 7.75 + (.35 if j == 1 else 0)), (1, 0, 0), (0, 0, 1), .24, (.72, .97, .95), (1, .95, .7))
        m.pop()
    for i in range(n + 1): t = -math.pi * .58 + math.pi * 1.16 * i / n; m.lathe(((R - .25) * math.sin(t), (R - .25) * math.cos(t) - 1.0, 0), [(.40, 0), (.40, .35), (.26, .50), (.24, 3.5), (.38, 3.75), (.38, 4.0), (.24, 4.2), (.22, 6.6), (.36, 6.85), (.36, 7.1), (.22, 7.2), (.20, 9.2)], 10, "white", [SAND_D, SAND_D, SAND_L, SAND_L, GOLD, GOLD, SAND_L, SAND_L, GOLD, GOLD, SAND_L])
    for x, y in ((-6.2, 1.2), (6.2, 1.2), (-3.2, 4.4), (3.2, 4.4)): lamp(m, x, y, 5.4, 2.0, 2.2)
    return m


def town_workshop():
    """The inventor's workshop from inside, 19 m wide: a floor of planks, a plastered back wall with two pointed windows, drawings of machines, shelves of glass, beams and lamps."""
    m = Model("town_workshop"); rnd = random.Random(12); W = 9.6; D = 5.6; H = 8.4; WALL = (.93, .80, .60); SKY_ = (.62, .86, .96)
    for i in range(22):
        x = -13.2 + 1.2 * i; m.face([(x + .015, -9, 0), (x + 1.185, -9, 0), (x + 1.185, D + .4, 0), (x + .015, D + .4, 0)], [(0, 0), (.6, 0), (.6, 6), (0, 6)], "wood", mul(OAK, rnd.uniform(.94, 1.10)))
    m.face([(-14, -9.2, -.02), (14, -9.2, -.02), (14, 6.4, -.02), (-14, 6.4, -.02)], Q4, "white", OAK_D)
    def wall(u):                                                                                       # a wall in the plane y = 0, u wide, looks to -y
        m.face([(-u / 2, 0, 0), (u / 2, 0, 0), (u / 2, 0, H), (-u / 2, 0, H)], Q4, "white", [mul(WALL, .86), mul(WALL, .86), WALL, WALL]); m.box((0, -.06, .62), (u, .12, 1.24), "wood", OAK, 0, u_m=1.6); m.box((0, -.12, 1.28), (u, .22, .12), "white", GOLD, .02); m.box((0, -.10, H - .95), (u, .20, .30), "white", TEAL, .02)
        for i in range(int(u / .62)): star(m, (-u / 2 + .31 + .62 * i, -.215, H - .95), (1, 0, 0), (0, 0, 1), .11, SAND_L, GOLD, 5)
    def shelf(x, z, w, seed):                                                                         # glass, jars and books on a board
        r = random.Random(seed); m.box((x, -.34, z), (w, .56, .10), "wood", mul(OAK, 1.1), .02); [m.pole((x + s * (w / 2 - .2), -.04, z - .42), (x + s * (w / 2 - .2), -.50, z - .06), .045, tint=OAK_D, n=6) for s in (-1, 1)]; q = x - w / 2 + .22
        while q < x + w / 2 - .2:
            k = r.randrange(4); c = r.choice([(.30, .76, .90), (.62, .48, .86), (.42, .78, .52), (.96, .66, .32)])
            if k < 2: m.lathe((q, -.34, z + .05), [(0, 0), (.15, 0), (.18, .16), (.12, .30), (.05, .38), (.05, .52), (.07, .54), (0, .54)], 10, "white", [c, c, c, (.86, .96, 1), (.86, .96, 1), GOLD, GOLD]); q += .46
            elif k == 2: m.lathe((q, -.34, z + .05), [(0, 0), (.14, 0), (.17, .10), (.17, .34), (.12, .40), (.14, .46), (0, .46)], 10, "white", [CLAY_D, CLAY, CLAY, CLAY, GOLD, GOLD]); q += .44
            else: books(m, q - .1, q + .62, -.30, z + .05, .46, r); q += .92
    def sheet(x, z, w, h, what):                                                                      # a drawing of a machine: circles, lines, stars
        m.box((x, -.03, z), (w, .03, h), "white", PAPER, 0); m.box((x, -.05, z), (w - .10, .01, h - .10), "white", mul(PAPER, 1.0), 0); I = (.24, .38, .60)
        def ring(cx, cz, r):
            for i in range(12): a, b = math.tau * i / 12, math.tau * (i + 1) / 12; m.pole((cx + r * math.cos(a), -.075, cz + r * math.sin(a)), (cx + r * math.cos(b), -.075, cz + r * math.sin(b)), .014, strip="white", tint=I, n=4)
        if what: ring(x - w * .16, z + h * .10, h * .24); ring(x + w * .20, z - h * .14, h * .15); ring(x - w * .16, z + h * .10, h * .06); m.pole((x - w * .16, -.075, z + h * .10), (x + w * .20, -.075, z - h * .14), .014, strip="white", tint=I, n=4)
        else: ring(x, z, h * .30); [star(m, (x + a * w, -.08, z + b * h), (1, 0, 0), (0, 0, 1), .07, I, None, 5) for a, b in ((-.16, .12), (.10, .18), (.18, -.08), (-.05, -.16))]
        [m.lathe((x + s * (w / 2 - .06), -.07, z + h / 2 - .06), [(0, -.03), (.035, 0), (0, .03)], 6, "white", GOLD) for s in (-1, 1)]
    m.push((0, D, 0)); wall(14.0)
    for x in (-4.3, 4.3): opening(m, x, 1.9, 2.5, 4.6, -.02, SKY_, SAND_L, 9, .12, .26); m.pole((x, -.12, 1.9), (x, -.12, 6.3), .05, strip="white", tint=OAK_D, n=6); m.pole((x - 1.2, -.12, 3.6), (x + 1.2, -.12, 3.6), .05, strip="white", tint=OAK_D, n=6)
    shelf(0, 5.35, 4.4, 5); sheet(-1.35, 3.95, 1.5, 1.7, True); sheet(1.35, 3.95, 1.5, 1.7, False); m.pop()
    for s in (-1, 1): m.push((s * 8.55, D - 3.1, 0), rot=-s * 1.12); wall(7.4); shelf(-.2, 3.0, 5.2, 7 + s); shelf(-.2, 4.5, 5.2, 9 + s); shelf(-.2, 6.0, 5.2, 11 + s); m.pop()
    for x in (-6.4, -2.15, 2.15, 6.4): m.box((x, -1.0, H - .1), (.42, 14, .46), "wood", OAK_D, .03, u_m=1.6)
    m.box((0, 1.6, H - .55), (19, .40, .42), "wood", OAK, .03, u_m=1.6)
    for x in (-5.0, 0.0, 5.0): m.pole((x, 1.6, 6.5), (x, 1.6, H - .7), .02, strip="white", tint=GOLD, n=5); m.lathe((x, 1.6, 5.75), [(0, 0), (.16, .04), (.24, .14), (.24, .56), (.10, .74), (.03, .84)], 8, "white", [GOLD, GOLD, (1, .84, .46), GOLD, GOLD])
    return m


def town_skytube():
    """The tube to look at the sky with (there is no glass in it), 2 m high: a brass tube with turquoise bands on three wooden legs."""
    m = Model("town_skytube")
    for i in range(3): t = math.tau * i / 3 + .5; m.pole((.10 * math.cos(t), .10 * math.sin(t), 1.12), (.62 * math.cos(t), .62 * math.sin(t), 0), .055, strip="wood", tint=OAK, n=8)
    m.lathe((0, 0, 1.02), [(0, 0), (.16, .02), (.18, .12), (.10, .22), (.10, .34), (0, .34)], 14, "white", [GOLD, GOLD, TEAL, GOLD, GOLD]); m.push((0, 0, 1.45), rx=.95)
    m.lathe((0, 0, -.85), [(.10, 0), (.13, 0), (.13, .10), (.10, .10), (.11, .62), (.15, .62), (.15, .74), (.13, .74), (.15, 1.36), (.20, 1.36), (.21, 1.62), (.17, 1.62), (.16, 1.40), (0, 1.36)], 20, "white", [GOLD, GOLD, GOLD, mul(GOLD, .92), TEAL, TEAL, TEAL, mul(GOLD, .92), GOLD, GOLD, GOLD, OAK_D, NIGHT]); m.pop()
    return m


def town_lift():
    """A wooden lift for two, 2.4 m wide: a floor, a carved rail, four golden posts, ropes up to a beam with a wheel."""
    m = Model("town_lift"); m.box((0, 0, .12), (2.4, 1.9, .20), "wood", OAK, .04, u_m=1.6); m.box((0, 0, .02), (2.1, 1.6, .10), "white", GOLD, 0)
    for x in (-1.1, 1.1):
        for y in (-.85, .85): m.lathe((x, y, .22), [(.09, 0), (.07, .1), (.06, 3.5), (.10, 3.6), (.06, 3.7)], 8, "white", [GOLD, OAK, GOLD, GOLD])
        m.box((x, 0, .92), (.08, 1.7, .10), "wood", OAK_D, .02); m.box((x, 0, .58), (.05, 1.6, .50), "white", TEAL, 0); [star(m, (x * 1.03, -.5 + .5 * j, .58), (0, 1 if x > 0 else -1, 0), (0, 0, 1), .16, SAND_L, GOLD) for j in range(3)]
    m.box((0, .85, .92), (2.2, .08, .10), "wood", OAK_D, .02); m.box((0, .85, .58), (2.1, .05, .50), "white", TEAL, 0); [star(m, (-.75 + .5 * j, .82, .58), (1, 0, 0), (0, 0, 1), .16, SAND_L, GOLD) for j in range(4)]; m.box((0, 0, 3.95), (2.5, 2.0, .12), "wood", OAK, .03)
    [m.pole((x, 0, 4.0), (x, 0, 15), .035, strip="white", tint=OAK_D, n=5) for x in (-.7, .7)]
    return m


CRATERS = [(-4.6, -1.2, 1.5, .50), (3.9, 1.5, 1.2, .38), (5.4, -3.8, 1.7, .55), (-.9, -5.4, 1.3, .42), (-6.8, 3.2, 1.1, .32), (7.8, 3.0, .9, .26), (-3.0, 5.6, .8, .22), (1.0, -1.6, .7, .20)]


def moon_ground(x, z):
    """The height of the model of the moon (x right, z towards the child, as in the game: town_moon.gd says the same)."""
    h = .16 * math.sin(.62 * x + 1) * math.cos(.5 * z) + .08 * math.sin(1.3 * x + .7 * z)
    for cx, cz, r, d in CRATERS: q = math.hypot(x - cx, z - cz) / r; h += (d * (q * q - 1) if q < 1 else 0) + d * .5 * math.exp(-((q - 1) / .20) ** 2)
    return h


def town_moonfield():
    """The learned man's model of the moon, 22 m across: grey ground with craters and stones in a round frame of wood and brass."""
    m = Model("town_moonfield"); R = 10.9; k = 46; s = 2 * R / k; rnd = random.Random(4); P = {}; C = {}
    for i in range(k + 1):
        for j in range(k + 1):
            x, z = -R + s * i, -R + s * j; r = math.hypot(x, z); f = min(1, R / r) if r else 1; x, z = x * f, z * f; h = moon_ground(x, z); P[i, j] = (x, -z, h); e = moon_ground(x + .25, z - .2) - h; g = .66 + .10 * h - e * 1.1 + rnd.uniform(-.018, .018); C[i, j] = (g * .97, g * .98, g * 1.06)
    for i in range(k):
        for j in range(k):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            if sum(math.hypot(P[c][0], P[c][1]) > R - .02 for c in q) == 4: continue
            m.face([P[c] for c in q][::-1], Q4, "white", [C[c] for c in q][::-1], True)
    for i in range(40):
        t = rnd.uniform(0, math.tau); r = rnd.uniform(3.4, 10.2); x, z = r * math.cos(t), r * math.sin(t); w = rnd.uniform(.12, .42) * (1 if r > 6 else .6); g = rnd.uniform(.56, .74); m.lathe((x, -z, moon_ground(x, z) - w * .3), [(w, 0), (w * .92, w * .5), (w * .5, w * .95), (0, w * 1.05)], 6, "white", [(g, g, g * 1.06), (g * 1.08, g * 1.08, g * 1.14), (g * 1.12, g * 1.12, g * 1.2)])
    m.lathe((0, 0, -.7), [(R - .1, .3), (R - .1, 1.05), (R + .1, 1.12), (R + .45, 1.12), (R + .55, 1.0), (R + .5, 0)], 56, "white", [OAK_D, GOLD, NIGHT, GOLD, OAK]); [star(m, (math.cos(t) * (R + .27), math.sin(t) * (R + .27), .425), (1, 0, 0), (0, 1, 0), .15, SAND_L, GOLD) for t in (math.tau * i / 40 for i in range(40))]
    return m


def town_rover(name="town_rover", wheels=True):
    """A toy car for the model of the moon, 2 m long (front to -y): a wooden boat of a body on six brass wheels, a lantern in front, a box for tablets behind."""
    m = Model(name); m.box((0, 0, .62), (1.0, 1.9, .26), "wood", OAK, .08); m.box((0, -.10, .80), (.92, 1.0, .16), "white", TEAL, .05); m.box((0, .62, .98), (.92, .66, .44), "wood", mul(OAK, 1.1), .03); m.box((0, .62, 1.21), (.78, .52, .02), "white", OAK_D, 0); [star(m, (0, .955, .98), (-1, 0, 0), (0, 0, 1), .15, SAND_L, GOLD)]; m.box((0, .98, .62), (.9, .10, .14), "white", GOLD, .02); m.box((0, -.98, .62), (.9, .10, .14), "white", GOLD, .02)
    for s in (-1, 1):
        star(m, (s * .515, -.1, .62), (0, s, 0), (0, 0, 1), .11, SAND_L, GOLD)
        for y in (-.68, 0, .68) if wheels else (): m.push((s * .60, y, .30), ry=s * math.pi / 2); m.lathe((0, 0, -.10), [(0, 0), (.30, 0), (.32, .05), (.32, .15), (.30, .20), (.20, .20), (.18, .16), (.08, .16), (.07, .24), (0, .24)], 14, "white", [OAK_D, OAK_D, (.30, .24, .22), OAK_D, GOLD, GOLD, mul(GOLD, .8), GOLD, GOLD]); m.pop()
    m.pole((0, -.80, .74), (0, -.80, 1.12), .035, strip="white", tint=GOLD, n=6); m.lathe((0, -.80, 1.10), [(.05, 0), (.13, .04), (.13, .22), (.08, .30), (0, .36)], 8, "white", [GOLD, (1, .90, .56), GOLD, GOLD]); m.pole((0, .12, .84), (0, -.14, 1.10), .03, strip="white", tint=GOLD, n=6); m.push((0, -.15, 1.12), rx=.7); m.lathe((0, 0, 0), [(.18, 0), (.20, .025), (.18, .05), (.14, .025), (.18, 0)], 14, "white", OAK_D); m.pop(); return m


def town_moonball(name="town_moonball", lit=False):
    """A ball of the moon on a brass foot, 2 m high: grey with round spots, as the learned man drew it."""
    m = Model(name); m.lathe((0, 0, 0), [(.62, 0), (.62, .10), (.46, .16), (.46, .26), (.16, .36), (.12, .56)], 22, "white", [GOLD, mul(GOLD, .85), TEAL, GOLD, GOLD]); r = .74; c = Vector((0, 0, 1.26)); n = 14; A = (.84, .85, .92); m.lathe(c - Vector((0, 0, r)), [(r * math.sin(math.pi * i / n), r - r * math.cos(math.pi * i / n)) for i in range(n + 1)], 26, "white", [mul(A, .84 + .20 * i / n) for i in range(n + 1)], blend=True); rnd = random.Random(3)
    def spot(d, w, layers, k=12, rough=0.0):
        u = d.orthogonal().normalized(); v = d.cross(u); e = [1 + rough * rnd.uniform(-1, 1) for _ in range(k)]
        for f, q, t in layers: m.face([c + d * (r + q) + (u * math.cos(math.tau * j / k) + v * math.sin(math.tau * j / k)) * w * f * e[j] for j in range(k)], [(.5, .5)] * k, "white", t)
    way = lambda: Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1))).normalized()
    for i in range(7): spot(way(), rnd.uniform(.14, .20), ((1, -.016, mul(A, .80)), (.8, -.004, mul(A, .74))), 14, .16)                  # the dark seas
    for i in range(64): spot(way(), rnd.uniform(.03, .13), ((1, .008, mul(A, 1.10)), (.80, .012, mul(A, .66)), (.52, .015, mul(A, .80))))        # craters: bright rim, dark bowl, lit floor
    for i in range(16): d = way(); p = c + d * (r + .012); m.box(tuple(p), (rnd.uniform(.02, .05),) * 3, "white", mul(A, rnd.uniform(.7, 1.0)), .006, rot=rnd.uniform(0, 3))
    n = 18
    for i in range(n): a, b = -.3 + (math.pi + .6) * i / n, -.3 + (math.pi + .6) * (i + 1) / n; m.pole(c + Vector((.84 * math.cos(a), 0, -.84 * math.sin(a))), c + Vector((.84 * math.cos(b), 0, -.84 * math.sin(b))), .045, strip="white", tint=GOLD, n=7)
    return m


def arch_wall(m, w, ow, oh, H, deep, tint, rim, y=0.0, n=9):
    """A wall w wide and H high that looks to -y, with a pointed opening ow wide and oh high through it, and a rim round the opening."""
    a = arch(0, ow, 0, oh, n); top = lambda x: (x, y, H)
    for (x0, z0), (x1, z1) in zip(a, a[1:]):
        if abs(x0 - x1) > 1e-6: both(m, [(x0, y, z0), (x1, y, z1), top(x1), top(x0)], "white", tint)
        m.face([(x0, y, z0), (x0, y + deep, z0), (x1, y + deep, z1), (x1, y, z1)][::-1], Q4, "white", mul(tint, .82), True)
    for s in (-1, 1): both(m, [(s * ow / 2, y, 0), (s * w / 2, y, 0), top(s * w / 2), top(s * ow / 2)][::s], "white", tint)
    m.frame((-w / 2, y - .02), (w / 2, y - .02), [(x + w / 2, z) for x, z in a], .20, .12, rim, "white")


def town_planet():
    """The inside of the house of the stars, 20 m wide: a round hall with open arches to the night, a dark blue dome of eight fields with golden ribs, a floor with a great star."""
    m = Model("town_planet"); R = 9.4; n = 12; H = 5.0; NI = (.10, .15, .40); F = [(.40, .46, .72), (.46, .52, .78)]; span = math.pi * 1.24
    for j in range(7):
        r0, r1 = j * 1.7, (j + 1) * 1.7
        for i in range(24): a, b = math.tau * i / 24, math.tau * (i + 1) / 24; p = lambda r, t: (r * math.cos(t), r * math.sin(t), 0); q = [p(r0, a), p(r1, a), p(r1, b), p(r0, b)]; m.face(q if j else q[1:], Q4 if j else Q4[1:], "white", F[(i + j) % 2])
    star(m, (0, 0, .015), (1, 0, 0), (0, 1, 0), 3.0, SAND_L, GOLD, 8); star(m, (0, 0, .03), (1, 0, 0), (0, 1, 0), 1.6, NIGHT, GOLD, 8)
    for i in range(n):
        t = -span / 2 + span * (i + .5) / n; w = 2 * R * math.sin(span / n / 2); m.push((R * math.sin(t), R * math.cos(t), 0), rot=-t)
        arch_wall(m, w, w - 1.0, 4.1, H, .3, (.80, .74, .74), GOLD); m.box((0, -.10, .30), (w, .34, .60), "white", NIGHT, .02); star(m, (0, -.275, .32), (1, 0, 0), (0, 0, 1), .22, SAND_L, GOLD); m.box((0, -.08, .66), (w, .42, .12), "white", SAND_L, .02); m.box((0, -.06, H + .10), (w + .05, .5, .30), "white", GOLD, .03)
        for s in (-1, 1): star(m, (s * w * .33, -.04, 4.35), (1, 0, 0), (0, 0, 1), .24, TEAL, GOLD)
        m.pop()
    for i in range(n + 1): t = -span / 2 + span * i / n; m.lathe(((R - .1) * math.sin(t), (R - .1) * math.cos(t), 0), [(.32, 0), (.32, .3), (.20, .45), (.18, 3.6), (.30, 3.8), (.30, 4.0), (.20, 4.1), (.20, 5.0)], 9, "white", [SAND_D, SAND_D, SAND_L, SAND_L, GOLD, GOLD, SAND_L])
    k = 9; dome = lambda j, t: ((R + .1) * math.cos(j / k * math.pi / 2) * math.sin(t), (R + .1) * math.cos(j / k * math.pi / 2) * math.cos(t), H + .2 + 4.6 * math.sin(j / k * math.pi / 2)); rnd = random.Random(5)
    for i in range(16):
        a, b = -span / 2 + span * i / 16, -span / 2 + span * (i + 1) / 16
        for j in range(k): c0, c1 = mix((.20, .28, .62), NI, j / k), mix((.20, .28, .62), NI, (j + 1) / k); m.face([dome(j, a), dome(j, b), dome(j + 1, b), dome(j + 1, a)][::-1], Q4, "white", [c0, c0, c1, c1][::-1])
        if i % 2 == 0:
            for j in range(k): m.pole(Vector(dome(j, a)) * .995, Vector(dome(j + 1, a)) * .995, .07, strip="white", tint=GOLD, n=5)
    for i in range(70):
        t = rnd.uniform(-span / 2, span / 2); j = rnd.uniform(.4, k - 1.5); p = Vector(dome(j, t)); d = (Vector((0, 0, H)) - p).normalized(); u = d.cross(Vector((0, 0, 1))).normalized(); star(m, p + d * .09, -u, u.cross(d) * -1, rnd.uniform(.06, .16), (1, .92, .62), None, 5)
    return m


def town_orrery():
    """A machine of the sky, 3 m high: a blue and green earth in three golden rings on a carved foot (the rings stand still here; the game turns the whole)."""
    m = Model("town_orrery"); m.lathe((0, 0, 0), [(1.0, 0), (1.0, .14), (.80, .20), (.80, .34), (.40, .44), (.22, .70), (.14, .90)], 22, "white", [GOLD, mul(GOLD, .86), NIGHT, GOLD, GOLD, mul(GOLD, .9)]); c = Vector((0, 0, 1.90)); r = .60; n = 12
    m.lathe(c - Vector((0, 0, r)), [(r * math.sin(math.pi * i / n), r - r * math.cos(math.pi * i / n)) for i in range(n + 1)], 24, "white", [(.20, .50, .82)] * (n + 1), blend=True); rnd = random.Random(9)
    for i in range(15):
        d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-.8, .8))).normalized(); u = d.orthogonal().normalized(); v = d.cross(u); w = rnd.uniform(.12, .26); m.face([c + d * (r + .012) + (u * math.cos(math.tau * j / 9) + v * math.sin(math.tau * j / 9)) * w * rnd.uniform(.7, 1.1) for j in range(9)], [(.5, .5)] * 9, "white", rnd.choice([(.38, .72, .38), (.52, .76, .40), (.82, .76, .52)]))
    for R_, ax, ay in ((.86, .3, 0), (1.02, -.5, .5), (1.16, 1.25, .2)):
        m.push(tuple(c), rx=ax, ry=ay); k = 34
        for i in range(k): a, b = math.tau * i / k, math.tau * (i + 1) / k; m.pole((R_ * math.cos(a), R_ * math.sin(a), 0), (R_ * math.cos(b), R_ * math.sin(b), 0), .028, strip="white", tint=GOLD, n=6)
        for i in range(2): a = math.pi * i + R_ * 3; m.lathe((R_ * math.cos(a), R_ * math.sin(a), -.09), [(0, 0), (.07, .03), (.09, .09), (.07, .15), (0, .18)], 8, "white", (1, .92, .6))
        m.pop()
    return m


def town_library():
    """The great library from outside, 24 m wide: broad steps, a portal 4 m wide (empty: its door is a model of its own), two wings with lit windows, a turquoise dome."""
    m = Model("town_library"); LIT = (1.0, .84, .48); [m.box((0, -2.2 + .55 * i, .11 + .22 * i), (9.0 - .5 * i, 4.4 - 1.1 * i, .22), "white", (SAND_L, SAND)[i % 2], .02) for i in range(3)]
    for s in (-1, 1):
        m.box((s * 7.6, 2.2, 2.5), (8.0, 4.0, 5.0), "white", SAND_L, 0); m.box((s * 7.6, 2.1, 5.1), (8.3, 4.4, .34), "white", GOLD, .03); m.box((s * 7.6, 2.1, .3), (8.2, 4.3, .6), "white", SAND_D, .02)
        for k in range(3): x = s * 7.6 + (k - 1) * 2.5; opening(m, x, 1.0, 1.3, 2.9, .20, LIT, TEAL, 8, .10, .18); star(m, (x, .19, 4.5), (1, 0, 0), (0, 0, 1), .30, TEAL, GOLD)
        m.lathe((s * 11.9, .6, 0), [(.95, 0), (.95, .5), (.72, .7), (.66, 6.4), (.92, 6.7), (.92, 7.0), (.70, 7.1), (.80, 7.7), (.62, 8.5), (.26, 9.2), (.07, 9.6), (.10, 9.8), (0, 10.2)], 14, "white", [SAND_D, SAND_D, SAND_L, SAND_L, GOLD, GOLD, TEAL, TEAL_L, TEAL, TEAL, GOLD, GOLD])
    m.push((0, 0, .66)); arch_wall(m, 7.2, 3.5, 5.3, 7.1, 1.2, SAND_L, GOLD, -.6, 12); m.pop(); m.box((-3.55, .3, 4.2), (.12, 1.8, 7.1), "white", SAND_L, 0); m.box((3.55, .3, 4.2), (.12, 1.8, 7.1), "white", SAND_L, 0); m.box((0, .0, 7.86), (7.6, 1.7, .40), "white", GOLD, .03)
    for s in (-1, 1): m.box((s * 3.15, -.70, 4.1), (.62, .16, 6.7), "white", TEAL, .02); [star(m, (s * 3.15, -.79, 1.4 + .82 * k), (1, 0, 0), (0, 0, 1), .24, SAND_L, GOLD) for k in range(7)]
    [star(m, ((k - 3) * .74, -.66, 7.05), (1, 0, 0), (0, 0, 1), .26, TEAL, GOLD) for k in range(7)]; m.box((0, 1.9, 3.8), (6.8, .1, 6.6), "white", (.98, .80, .46), 0); [m.box((0, 1.78, 1.5 + 1.05 * k), (4.4, .3, .10), "wood", OAK, 0) for k in range(5)]; [books(m, -2.1, 2.1, 1.72, 1.55 + 1.05 * k, .7, random.Random(k)) for k in range(4)]; m.lathe((0, 3.6, 7.4), [(3.7, 0), (3.7, 1.0), (3.5, 1.1), (3.75, 1.9), (3.5, 3.1), (2.5, 4.4), (1.1, 5.3), (.2, 5.8), (.28, 6.1), (0, 6.9)], 26, "white", [SAND_L, GOLD, TEAL, TEAL_L, TEAL, TEAL, TEAL, GOLD, GOLD])
    return m


def town_bluelamp(name="town_bluelamp"):
    """The blue lantern of the hidden room, 1.2 m high: brass ribs round glass of a clear blue, a ring to hold it by."""
    m = Model(name); B = (.30, .78, 1.0); BL = (.66, .94, 1.0); m.lathe((0, 0, 0), [(.42, 0), (.44, .08), (.30, .15), (.26, .20)], 18, "white", [GOLD, mul(GOLD, .86), GOLD]); m.lathe((0, 0, .20), [(.26, 0), (.40, .20), (.42, .34), (.34, .54), (.24, .60)], 18, "white", [B, BL, BL, B], blend=False); m.lathe((0, 0, .80), [(.27, 0), (.30, .04), (.20, .12), (.10, .18), (.05, .22), (0, .24)], 18, "white", [GOLD, GOLD, TEAL, GOLD, GOLD])
    for i in range(8):
        t = math.tau * i / 8; c, s = math.cos(t), math.sin(t); P = [(.27, .20), (.415, .40), (.435, .54), (.355, .74), (.255, .80)]; [m.pole((r0 * c, r0 * s, z0), (r1 * c, r1 * s, z1), .022, strip="white", tint=GOLD, n=5) for (r0, z0), (r1, z1) in zip(P, P[1:])]
        u = t + math.pi / 8; star(m, (.425 * math.cos(u), .425 * math.sin(u), .47), (-math.sin(u), math.cos(u), 0), (0, 0, 1), .09, (1, 1, 1), BL, 6)
    for i in range(14): a, b = math.tau * i / 14, math.tau * (i + 1) / 14; m.pole((.11 * math.cos(a), 0, 1.13 + .11 * math.sin(a)), (.11 * math.cos(b), 0, 1.13 + .11 * math.sin(b)), .02, strip="white", tint=GOLD, n=6)
    return m


def town_lightstep():
    """One piece of the bridge of light, 3 x 2.6 m: a slab of clear turquoise with a bright seam, brass rails at both sides."""
    m = Model("town_lightstep"); m.box((0, 0, -.07), (2.9, 2.6, .10), "white", (.42, .90, .96), .02); [m.box((0, y, -.015), (2.7, .05, .012), "white", (.92, 1, 1), 0) for y in (-1.22, -.4, .4, 1.22)]; m.box((0, 0, -.16), (2.7, 2.5, .06), "white", (.26, .66, .82), 0)
    for s in (-1, 1): m.box((s * 1.42, 0, 0), (.12, 2.6, .12), "white", GOLD, .02); m.pole((s * 1.42, -1.3, .62), (s * 1.42, 1.3, .62), .045, strip="white", tint=GOLD, n=7); [m.lathe((s * 1.42, y, 0), [(.07, 0), (.045, .08), (.045, .56), (.08, .62), (.05, .70), (0, .74)], 8, "white", [GOLD, GOLD, GOLD, (1, .9, .55), GOLD]) for y in (-1.1, 0, 1.1)]
    return m


def town_island():
    """An island far out in the mist, 60 m wide: soft hills, a few arches and columns of an old town, all of it pale (what waits there is not told)."""
    m = Model("town_island"); rnd = random.Random(21); A = (.52, .62, .68); B_ = (.60, .70, .74)
    for x, y, r, h in ((0, 0, 17, 9), (-13, 2, 12, 5.5), (14, 1, 13, 6.5), (-24, 3, 8, 2.6), (25, 3, 8, 3)):
        n = 26; k = 7
        for j in range(k):
            q0, q1 = j / k, (j + 1) / k; f = lambda q, t: (x + r * (1 - q) ** .8 * math.cos(t) * (1 + .07 * math.sin(5 * t + x)), y + r * .5 * (1 - q) ** .8 * math.sin(t), h * q ** .8)
            for i in range(n): a0, a1 = math.tau * i / n, math.tau * (i + 1) / n; c0, c1 = mix(A, B_, q0), mix(A, B_, q1); m.face([f(q0, a0), f(q0, a1), f(q1, a1), f(q1, a0)], Q4, "white", [c0, c0, c1, c1])
    W = (.80, .84, .86)
    for x, z, s in ((-3, 8.2, 1.5), (4.5, 7.6, 1.2), (-12, 5.0, 1.3), (13, 6.0, 1.4), (17.5, 4.6, 1.0)):
        for q in (-1, 1): m.lathe((x + q * 1.1 * s, -1.5, z - 1.0), [(.34 * s, 0), (.26 * s, .4), (.24 * s, 3.0 * s), (.36 * s, 3.2 * s)], 8, "white", W)
        ap = [(x + 1.1 * s * math.cos(math.pi * i / 10), z - 1.0 + 3.1 * s + 1.1 * s * math.sin(math.pi * i / 10)) for i in range(11)]; [m.pole((a0, -1.5, b0), (a1, -1.5, b1), .24 * s, strip="white", tint=W, n=6) for (a0, b0), (a1, b1) in zip(ap, ap[1:])]
    for i in range(26): x = rnd.uniform(-24, 24); m.lathe((x, -3 + rnd.uniform(-2, 1), max(.4, 7.0 - abs(x) * .27 + rnd.uniform(-1.5, .5))), [(0, 0), (.9, .5), (1.1, 1.3), (.6, 2.2), (0, 2.6)], 7, "white", (.44, .58, .58))
    return m


def town_bluebook():
    """A shut book, dark blue, a golden ornament of lines on it, a clasp, 1 m high: the next tale. Nothing is written on it."""
    m = Model("town_bluebook"); C = (.14, .20, .48); m.box((0, 0, .5), (.74, .20, 1.0), "white", C, .02); m.box((.03, 0, .5), (.72, .15, .95), "white", (1, .95, .82), 0); m.box((-.37, 0, .5), (.04, .22, 1.0), "white", mul(C, .8), .02)
    for s in (-1, 1):
        y = s * .104; star(m, (0, y, .52), (-s, 0, 0), (0, 0, 1), .27, GOLD, C, 8); star(m, (0, y * 1.02, .52), (-s, 0, 0), (0, 0, 1), .20, C, GOLD, 8); star(m, (0, y * 1.04, .52), (-s, 0, 0), (0, 0, 1), .11, GOLD, None, 8)
        for x0, z0, x1, z1 in ((-.31, .06, .31, .06), (-.31, .94, .31, .94), (-.31, .06, -.31, .94), (.31, .06, .31, .94)): m.pole((x0, y, z0), (x1, y, z1), .010, strip="white", tint=GOLD, n=4)
    m.box((.37, 0, .5), (.03, .24, .12), "white", GOLD, .01); return m


def town_cupboard():
    """The shut cupboard, 2.4 m wide, 2.9 m high, golden stars on its doors (its lock is a piece of its own in the game)."""
    m = Model("town_cupboard"); W, H, D = 2.3, 2.3, .85; m.box((0, 0, .30 + H / 2), (W, D, H), "wood", mul(OAK, .82), .03, u_m=1.6); [m.lathe((s * .98, y, 0), [(.10, 0), (.13, .12), (.08, .30)], 10, "white", GOLD) for s in (-1, 1) for y in (-.28, .28)]; m.box((0, 0, H + .36), (W + .24, D + .20, .16), "wood", OAK, .03)
    p = [(-W / 2, 0), (W / 2, 0), (W * .30, .22), (0, .42), (-W * .30, .22)]; both(m, [(a, -D / 2, H + .44 + b) for a, b in p], "wood", OAK); both(m, [(a, D / 2, H + .44 + b) for a, b in p], "wood", OAK); [m.face([(a, -D / 2, H + .44 + b), (a, D / 2, H + .44 + b), (c, D / 2, H + .44 + d), (c, -D / 2, H + .44 + d)], Q4, "wood", mul(OAK, 1.1)) for (a, b), (c, d) in zip(p[1:][::-1], p[1:][::-1][1:])]
    m.lathe((0, -.1, H + .84), [(.08, 0), (.13, .12), (.05, .24), (0, .30)], 10, "white", GOLD); star(m, (0, -D / 2 - .012, H + .62), (1, 0, 0), (0, 0, 1), .15, GOLD, MAROON)
    for s in (-1, 1):
        x = s * W * .235; m.box((x, -D / 2 - .02, .30 + H / 2), (W * .43, .05, H * .90), "wood", OAK, .015); m.box((x, -D / 2 - .05, .30 + H / 2), (W * .36, .02, H * .80), "white", GOLD, 0); m.box((x, -D / 2 - .055, .30 + H / 2), (W * .335, .02, H * .775), "white", mul(OAK_D, .85), 0)
        for j in range(4): star(m, (x, -D / 2 - .072, .30 + H * (.20 + .20 * j)), (1, 0, 0), (0, 0, 1), .21, GOLD, OAK); [star(m, (x + q * .26, -D / 2 - .072, .30 + H * (.30 + .20 * j)), (1, 0, 0), (0, 0, 1), .085, mul(GOLD, 1.05), None, 6) for q in (-1, 1) if j < 3]
        m.box((s * (W / 2 + .02), -D / 2 + .02, .30 + H / 2), (.12, .12, H + .04), "white", mul(GOLD, .92), .03)
    return m


def town_secret():
    """A bookcase that is a door, open: behind it a small warm reading room with cushions and a lamp. 3.4 m wide, 3.2 m high."""
    m = Model("town_secret"); rnd = random.Random(31); W, H = 2.5, 3.0; m.box((0, .95, H / 2), (W, .1, H), "white", (.98, .74, .40), 0); m.box((0, .45, .05), (W, 1.0, .1), "white", MAROON, 0); [m.box((s * W / 2, .45, H / 2), (.16, 1.1, H + .1), "wood", OAK, .02) for s in (-1, 1)]; m.box((0, .40, H + .05), (W + .4, 1.25, .22), "wood", OAK, .03); m.box((0, -.10, H + .30), (W + .2, .2, .32), "wood", mul(OAK, 1.1), .03); [star(m, (x, -.21, H + .30), (1, 0, 0), (0, 0, 1), .12, GOLD) for x in (-.9, -.45, 0, .45, .9)]
    for z in (1.5, 2.05, 2.55): m.box((.30, .78, z), (1.75, .24, .05), "wood", OAK_D, 0); books(m, -.5, 1.12, .78, z + .03, .40, rnd, .2)
    m.box((.1, .62, .30), (2.0, .55, .38), "white", (.72, .18, .26), .08); [m.box((x, .50, .62), (.46, .16, .40), "white", c, .06, rot=q, tilt=(-.3, 0)) for x, q, c in ((-.65, .2, (.95, .66, .22)), (-.12, -.1, (.14, .52, .56)), (.75, -.2, (.92, .40, .44)))]; m.lathe((.45, .10, .1), [(.16, 0), (.06, .08), (.05, .30), (.34, .36), (.34, .42), (0, .42)], 14, "wood", OAK); m.lathe((.45, .10, .52), [(.08, 0), (.10, .10), (.05, .20), (0, .24)], 10, "white", GOLD); lamp(m, -.35, .35, 2.45, 1.1, .5)
    m.push((-W / 2 - .05, -.12, 0), rot=-1.95); D = 1.35; m.box((D / 2, .16, H / 2), (D, .06, H - .05), "wood", OAK_D, 0); [m.box((x, 0, H / 2), (.09, .36, H - .05), "wood", OAK, .01) for x in (.04, D - .04)]                                          # the door
    for z in (.10, .72, 1.34, 1.96, 2.58): m.box((D / 2, 0, z), (D - .05, .32, .06), "wood", OAK, 0); (books if z < 2.5 else lambda *a: 0)(m, .10, D - .10, 0, z + .03, .48, rnd, .24)
    m.box((D / 2, 0, H - .06), (D, .36, .08), "wood", OAK, 0); m.pop(); return m


def town_scrolls():
    """Six rolls of coloured paper with friendly faces, on a low golden table: the six friends of level 2.19."""
    m = Model("town_scrolls"); C = [(.98, .80, .26), (.72, .50, .90), (.38, .66, .96), (.46, .80, .40), (.98, .52, .66), (.98, .60, .30)]; m.lathe((0, 0, 0), [(.9, 0), (.95, .06), (.5, .14), (.42, .42), (1.05, .54), (1.62, .60), (1.66, .70), (1.55, .74), (0, .74)], 26, "white", [GOLD, OAK, OAK_D, OAK, GOLD, mul(GOLD, 1.06), GOLD, OAK], squash=.62)
    for i, c in enumerate(C):
        back = i < 3; x = (i % 3 - 1) * (.80 if back else .92); y = .32 if back else -.38; z = .74 + (.42 if back else 0); h = .92 if back else .78; r = .27; m.push((x, y, z), ry=(i % 3 - 1) * .10); back and m.lathe((0, 0, -.42), [(.30, 0), (.30, .42)], 12, "white", OAK_D)
        m.lathe((0, 0, 0), [(r, 0), (r * 1.02, .06), (r, .12), (r * 1.0, h - .10), (r * 1.06, h - .04), (r * 1.04, h), (r * .80, h), (r * .78, h - .05), (r * .55, h - .04), (r * .53, h), (r * .30, h), (0, h - .04)], 18, "white", [GOLD, GOLD, c, c, mul(c, 1.1), mul(c, 1.12), mul(c, .7), PAPER, mul(c, 1.05), mul(c, 1.12), mul(c, .7)])
        f = lambda a, zz, k=1.0: Vector((r * k * math.sin(a), -r * k * math.cos(a), zz)); ze = h * .58
        for s in (-1, 1):
            a = s * .36; u = Vector((math.cos(a), math.sin(a), 0)); oval = lambda p, q, w, t: [p + u * q * math.cos(math.tau * j / 12) + Vector((0, 0, w * math.sin(math.tau * j / 12))) - Vector((0, t, 0)) for j in range(12)]
            m.face(oval(f(a, ze, 1.02), .052, .072, 0), [(.5, .5)] * 12, "white", (1, 1, 1)); m.face(oval(f(a * .94, ze - .006, 1.04), .034, .050, .004), [(.5, .5)] * 12, "white", (.12, .08, .08)); m.face(oval(f(a * .90, ze + .018, 1.06), .012, .016, .008), [(.5, .5)] * 12, "white", (1, 1, 1)); m.face(oval(f(s * .66, ze - .10, 1.02), .040, .026, 0), [(.5, .5)] * 12, "white", mix(c, (1, .35, .40), .55))
            m.pole((s * r * .95, -.05, h * .40), (s * (r + .15), -.12, h * .52), .022, strip="white", tint=mul(c, .8), n=5); m.lathe((s * (r + .17), -.13, h * .50), [(0, 0), (.045, .03), (.045, .07), (0, .10)], 7, "white", (1, 1, 1))
        n = 9; [m.pole(f(-.24 + .48 * j / n, ze - .13 - .055 * math.sin(math.pi * j / n), 1.02), f(-.24 + .48 * (j + 1) / n, ze - .13 - .055 * math.sin(math.pi * (j + 1) / n), 1.02), .012, strip="white", tint=(.40, .12, .12), n=5, caps=False) for j in range(n)]; m.pop()
    return m


def town_open_book():
    """A great book on its stand, open: the left leaf painted, the right one empty, only a dashed line where the lost page belongs. 2.2 m wide."""
    m = Model("town_open_book"); m.box((0, .10, .38), (2.0, .85, .62), "wood", OAK, .04, u_m=1.6); m.box((0, .10, .05), (2.2, 1.0, .10), "wood", OAK_D, .02); m.box((0, .10, .72), (2.2, 1.0, .10), "wood", mul(OAK, 1.12), .02); [star(m, (-.75 + .375 * i, -.335, .38), (1, 0, 0), (0, 0, 1), .15, GOLD, NIGHT) for i in range(5)]
    m.push((0, -.22, .80), rx=.95); m.box((0, .72, -.05), (2.35, 1.50, .06), "white", MAROON, .02); n = 6
    for s in (-1, 1):
        for i in range(n):
            f, g = i / n, (i + 1) / n; z = lambda t: .16 * math.sin(math.pi * min(1, t * 1.15) ** .7) + .02; q = [(s * 1.10 * f, .05, z(f)), (s * 1.10 * g, .05, z(g)), (s * 1.10 * g, 1.40, z(g)), (s * 1.10 * f, 1.40, z(f))]; m.face(q if s > 0 else q[::-1], Q4, "white", mix(PAPER, (.88, .76, .56), .45 * (1 - f) ** 3)); e = [(s * 1.10 * f, .05, -.02), (s * 1.10 * g, .05, -.02), (s * 1.10 * g, .05, z(g)), (s * 1.10 * f, .05, z(f))]; m.face(e if s > 0 else e[::-1], Q4, "white", mul(PAPER, .88))
    zz = lambda x: .16 * math.sin(math.pi * min(1, abs(x) / 1.10 * 1.15) ** .7) + .032
    for r, c in ((.36, TEAL), (.28, GOLD), (.20, (.90, .32, .36))): m.face([(-.56 + r * 1.05 * math.cos(math.tau * i / 14), .73 + r * 1.35 * math.sin(math.tau * i / 14), zz(-.56 + r * math.cos(math.tau * i / 14)) + .012 * (.4 - r) * 10) for i in range(14)], [(.5, .5)] * 14, "white", c)
    star(m, (-.56, .73, zz(-.56) + .045), (1, 0, 0), (0, 1, 0), .16, PAPER, GOLD)
    for i in range(8): x = .24 + .08 * i; [m.box((x, y, zz(x)), (.045, .014, .006), "white", (.62, .48, .30), 0) for y in (.20, 1.26)]
    for i in range(11): [m.box((x, .22 + .10 * i, zz(x)), (.014, .055, .006), "white", (.62, .48, .30), 0) for x in (.22, .86)]
    m.pop(); return m


def easel(m, w, h, z=.95):
    """A wooden easel behind a board w x h; the board leans back a little (stand on the pushed frame)."""
    for s in (-1, 1): m.pole((s * w * .46, -.10, 0), (s * w * .30, .22, z + h + .15), .06, tint=OAK, n=7)
    m.pole((0, .95, 0), (0, .26, z + h), .05, tint=OAK_D, n=6); m.box((0, -.05, z - .06), (w + .25, .26, .10), "wood", mul(OAK, 1.1), .02); m.push((0, 0, z), rx=-.16); m.box((0, .03, h / 2), (w + .14, .06, h + .14), "wood", OAK, .02)


def town_puzzle():
    """A puzzle of six bright pieces on an easel (its knobs reach into the neighbour), 2.6 m high."""
    m = Model("town_puzzle"); W, H = 1.8, 1.25; easel(m, W, H); C = [(.24, .56, .92), (.94, .30, .28), (.98, .78, .22), (.98, .66, .20), (.34, .74, .36), (.62, .36, .82)]; a, b = W / 3, H / 2; k = 0
    for j in range(2):
        for i in range(3): x, z = -W / 2 + a * i, b * (1 - j); m.box((x + a / 2, -.02, z + b / 2), (a - .018, .05, b - .018), "white", C[k], .012); k += 1
    kn = lambda x, z, c, r=.105: m.face([(x + r * math.cos(t), -.052, z + r * math.sin(t)) for t in (math.tau * q / 14 for q in range(14))], [(.5, .5)] * 14, "white", c)
    for x, z, c in ((-W / 2 + a, b * 1.5, C[1]), (-W / 2 + 2 * a, b * 1.5, C[2]), (-W / 2 + a, b * .5, C[3]), (-W / 2 + 2 * a, b * .5, C[4]), (-W / 2 + a * .5, b, C[0]), (-W / 2 + a * 1.5, b, C[4]), (-W / 2 + a * 2.5, b, C[2])): kn(x, z, mul(c, .97))
    m.pop(); return m


def town_board():
    """A green board on an easel with a triangle, a circle, a square and a hexagon, 2.7 m high."""
    m = Model("town_board"); W, H = 2.0, 1.35; easel(m, W, H, 1.0); m.box((0, -.005, H / 2), (W, .02, H), "white", (.14, .36, .28), 0); f = lambda x, z, n, r, c, t0: m.face([(x + r * math.cos(t0 + math.tau * q / n), -.02, z + r * math.sin(t0 + math.tau * q / n)) for q in range(n)], [(.5, .5)] * n, "white", c)
    f(-.48, 1.00, 3, .30, (.94, .34, .32), math.pi / 2); f(.48, 1.02, 20, .25, (.98, .80, .24), 0); f(-.48, .40, 4, .31, (.30, .62, .94), math.pi / 4); f(.48, .40, 6, .26, (.66, .42, .86), 0); star(m, (0, .0, H + .16), (1, 0, 0), (0, 0, 1), .15, GOLD, MAROON); m.pop(); return m


def town_stage():
    """The stage of the feast, 5.2 m wide, 4.6 m high: round steps with a carpet, golden columns, curtains, a star, the finished book of the child and a rolled certificate."""
    m = Model("town_stage"); m.lathe((0, 0, 0), [(2.9, 0), (2.9, .20), (2.5, .20), (2.5, .42), (2.1, .42), (2.1, .62), (0, .62)], 30, "white", [SAND_L, GOLD, SAND_L, GOLD, SAND_L, (.86, .62, .34)], squash=.72)
    for k in range(3): m.box((0, -2.0 + .30 * k, .115 + .21 * k), (1.5, .42 if k else .6, .23), "white", MAROON, .01)
    for s in (-1, 1): m.lathe((s * 1.95, .30, .5), [(.30, 0), (.30, .22), (.19, .32), (.18, 2.3), (.30, 2.45), (.30, 2.65)], 14, "white", [GOLD, mul(GOLD, .85), GOLD, mul(GOLD, 1.05), GOLD], ribs=.10)
    n = 14; A = [(1.95 * math.cos(math.pi * i / n), 3.05 + 1.0 * math.sin(math.pi * i / n)) for i in range(n + 1)]
    for (x0, z0), (x1, z1) in zip(A, A[1:]): o = 1.16; m.face([(x0, .1, z0), (x0 * o, .1, 3.05 + (z0 - 3.05) * 1.30), (x1 * o, .1, 3.05 + (z1 - 3.05) * 1.30), (x1, .1, z1)], Q4, "white", GOLD); m.face([(x0, .1, z0), (x1, .1, z1), (x1, .6, z1), (x0, .6, z0)][::-1], Q4, "white", mul(GOLD, .75)); m.face([(x0 * o, .1, 3.05 + (z0 - 3.05) * 1.30), (x0 * o, .6, 3.05 + (z0 - 3.05) * 1.30), (x1 * o, .6, 3.05 + (z1 - 3.05) * 1.30), (x1 * o, .1, 3.05 + (z1 - 3.05) * 1.30)], Q4, "white", mul(GOLD, .9))
    m.box((0, .74, 2.0), (3.8, .06, 2.9), "white", (.98, .76, .38), 0)
    k = 8
    for s in (-1, 1):
        for i in range(k):
            c = mul(MAROON, 1.25 if i % 2 else .95); x = lambda t, z: s * (1.86 - (.95 * t) * (.35 + .65 * min(1, max(0, (z - 1.5) / 1.9)))); q = [(x(i / k, z), .40 + .05 * (i % 2), z) for z in (.62, 1.5, 2.6, 3.5)], [(x((i + 1) / k, z), .40 + .05 * ((i + 1) % 2), z) for z in (.62, 1.5, 2.6, 3.5)]
            for j in range(3): both(m, [q[0][j], q[1][j], q[1][j + 1], q[0][j + 1]], "white", c, c)
        m.box((s * 1.62, .34, 1.5), (.52, .12, .09), "white", GOLD, .02)
    star(m, (0, .06, 4.28), (1, 0, 0), (0, 0, 1), .62, (1, .84, .36), (1, .95, .7), 5); star(m, (0, .04, 4.28), (1, 0, 0), (0, 0, 1), .42, (1, .92, .55), None, 5)
    m.push((.42, -.05, .62), rot=-.2, rx=-.22); m.box((0, 0, .62), (.86, .20, 1.20), "white", (.08, .48, .50), .02); m.box((.03, 0, .62), (.82, .14, 1.14), "white", PAPER, 0); m.box((-.40, 0, .62), (.08, .22, 1.22), "white", (.06, .38, .40), .01); star(m, (.04, -.106, .66), (1, 0, 0), (0, 0, 1), .26, GOLD, PAPER); m.pop()
    m.push((-.62, -.12, .62), rot=.15, rx=-.20); m.box((0, 0, .50), (.70, .03, .92), "white", PAPER, 0); [m.pole((-.38, 0, z), (.38, 0, z), .06, strip="white", tint=mul(PAPER, .95), n=8) for z in (.05, .96)]; star(m, (0, -.03, .42), (1, 0, 0), (0, 0, 1), .15, (.86, .18, .22), GOLD); m.pop(); return m


MAP = {"port": (-13.0, -8.5), "market": (-2.2, -8.0), "crafts": (10.5, -8.2), "garden": (10.0, 1.6), "stars": (-10.0, 3.4), "library": (-.5, 8.2), "feast": (13.0, 11.5)}
ROAD = [(-13.0, -7.6), (-8.2, -9.2), (-2.2, -8.6), (4.2, -9.6), (10.0, -8.6), (14.6, -4.8), (13.4, -.6), (8.6, 1.0), (3.2, -1.6), (-3.4, -2.4), (-8.6, .4), (-9.2, 3.6), (-5.4, 5.8), (-.5, 6.0), (4.4, 6.2), (8.6, 8.6), (13.0, 10.6)]


def curve(P, k=8):
    """A smooth line through points."""
    out = []; Q = [P[0]] + P + [P[-1]]
    for i in range(1, len(Q) - 2):
        a, b, c, d = (Vector(Q[i + j]) for j in (-1, 0, 1, 2)); out += [(b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t * t + (b * 3 - a - c * 3 + d) * t ** 3) * .5 for t in (j / k for j in range(k))]
    return out + [Vector(P[-1])]


def town_map_land():
    """The ground of the whole town seen from above, 46 x 34 m: grass between a river on the left and one in front, one golden road that winds through the seven quarters, a round paved place for each."""
    m = Model("town_map_land"); rnd = random.Random(41); G = [(.40, .68, .24), (.48, .75, .28), (.54, .80, .32)]; left = lambda y: -17.4 + 1.3 * math.sin(y * .33) + max(0, y - 4) * .20; front = lambda x: -12.6 + .8 * math.sin(x * .42 + 1); N, K = 40, 38; X0, X1, Y0, Y1 = -18, 42, -13, 47
    P = lambda i, j: (max(left(Y0 + (Y1 - Y0) * j / K), X0 + (X1 - X0) * i / N) if i < 4 else X0 + (X1 - X0) * i / N, max(front(X0 + (X1 - X0) * i / N), Y0 + (Y1 - Y0) * j / K) if j < 3 else Y0 + (Y1 - Y0) * j / K)
    tone = lambda x, y: mix(G[0], G[2], .5 + .5 * math.sin(x * .55 + 1.3 * math.sin(y * .4)) * math.cos(y * .5))
    for i in range(N):
        for j in range(K): q = [P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)]; m.face([(*p, 0) for p in q], Q4, "white", [tone(*p) for p in q], True)
    edge = [(left(Y1 - k * 1.4), Y1 - k * 1.4) for k in range(30)] + [(x, front(x)) for x in [-17.2 + 1.5 * k for k in range(40)]]
    for (x0, y0), (x1, y1) in zip(edge, edge[1:]): m.face([(x0, y0, -1), (x1, y1, -1), (x1, y1, 0), (x0, y0, 0)], Q4, "white", [(.50, .40, .24)] * 2 + [G[0]] * 2)
    for x, y in edge[::1]:
        if y < 24 and rnd.random() < .85: r = rnd.uniform(.45, .85); m.lathe((x + rnd.uniform(-.3, .2), y + rnd.uniform(-.3, .2), -.45), [(r, 0), (r * .95, r * .55), (r * .6, r * .95), (0, r * 1.05)], 7, "white", [mul((.70, .64, .56), v) for v in (.75, .95, 1.08)], squash=rnd.uniform(.75, 1.1))
    C = curve(ROAD); w = .80
    side = []
    for i, p in enumerate(C): d = (C[min(i + 1, len(C) - 1)] - C[max(i - 1, 0)]).normalized(); side.append(Vector((-d.y, d.x)))
    for (p, s), (q, t) in zip(zip(C, side), zip(C[1:], side[1:])):
        for a, b, z, c in ((-w - .16, w + .16, .030, SAND_D), (-w, w, .045, (.98, .82, .52))): e = [p + s * a, q + t * a, q + t * b, p + s * b]; m.face([(*v, z) for v in e], Q4, "white", c); m.face([(*v, z) for v in e][::-1], Q4, "white", c)
    for i in range(0, len(C), 1): p, s = C[i], side[i]; m.face([(*(p + s * a), .05) for a in (-w, w)] + [(*(p + s * a + Vector((s.y, -s.x)) * .05), .05) for a in (w, -w)], Q4, "white", (.86, .68, .42)); m.face([(*(p + s * a), .05) for a in (-w, w)][::-1] + [(*(p + s * a + Vector((s.y, -s.x)) * .05), .05) for a in (-w, w)], Q4, "white", (.86, .68, .42))
    for k, (x, y) in MAP.items():
        if k == "library": continue
        m.lathe((x, y, 0), [(3.5, 0), (3.5, .09), (3.3, .10), (0, .10)], 30, "white", [SAND_D, SAND_L, NIGHT_L if k == "stars" else PAVE[0]], squash=.80); m.push((x, y, 0), scale=(1, .8, 1)); n = 10; [m.face([(1.1 * math.cos(math.tau * i / n), 1.1 * math.sin(math.tau * i / n), .108), (3.2 * math.cos(math.tau * i / n), 3.2 * math.sin(math.tau * i / n), .108), (3.2 * math.cos(math.tau * i / n + .02), 3.2 * math.sin(math.tau * i / n + .02), .108), (1.1 * math.cos(math.tau * i / n + .06), 1.1 * math.sin(math.tau * i / n + .06), .108)], Q4, "white", SAND_D) for i in range(n)]; m.pop()
    return m


def town_house_c(): return house("town_house_c", 5.0, 4.2, 8.4, 3, 7)


def over(name, w, ow, oh, H, D, hump):
    """What goes over a street or a canal: a wall w wide with an opening ow wide and oh high through it from front to back, a walk on top with railings, lamps in it.
    hump: how much higher the walk is in the middle than at its ends."""
    m = Model(name); y0 = D / 2; n = 12; r = ow / 2; rise = oh * .52; hs = oh - rise
    a = [(-r, 0)] + [(-r * math.cos(math.pi * i / n), hs + rise * math.sin(math.pi * i / n)) for i in range(n + 1)] + [(r, 0)]
    top = lambda x: H + hump * (1 - min(1, abs(x) / (w / 2)) ** 1.6)
    for s in (-1, 1):
        for (x0, z0), (x1, z1) in zip(a, a[1:]):
            if abs(x0 - x1) > 1e-6: q = [(x0, s * y0, z0), (x1, s * y0, z1), (x1, s * y0, top(x1)), (x0, s * y0, top(x0))]; m.face(q if s < 0 else q[::-1], Q4, "white", [SAND, SAND, SAND_L, SAND_L])
        for e in (-1, 1):
            q = [(e * r, s * y0, 0), (e * w / 2, s * y0, 0), (e * w / 2, s * y0, top(w / 2)), (e * r, s * y0, top(r))]; m.face(q if s * e < 0 else q[::-1], Q4, "white", [SAND_D, SAND_D, SAND_L, SAND_L])
            star(m, (e * (r + (w / 2 - r) / 2), s * (y0 + .02), H * .55), (-s, 0, 0), (0, 0, 1), min(.55, (w / 2 - r) * .36), TEAL, GOLD)
        P = [(x * 1.0, z) for x, z in a[1:-1]]                                                      # the stones round the opening, every other one teal
        for i, ((x0, z0), (x1, z1)) in enumerate(zip(P, P[1:])):
            u = lambda x, z: (x * 1.075, z + (.42 if z > hs + .1 else .06)); (c, d), (e, f) = u(x0, z0), u(x1, z1); q = [(x0, s * (y0 + .06), z0), (x1, s * (y0 + .06), z1), (e, s * (y0 + .06), f), (c, s * (y0 + .06), d)]; m.face(q if s < 0 else q[::-1], Q4, "white", TEAL if i % 2 else SAND_L)
    for (x0, z0), (x1, z1) in zip(a, a[1:]): m.face([(x0, -y0, z0), (x0, y0, z0), (x1, y0, z1), (x1, -y0, z1)], Q4, "white", mul(SAND_D, .92))
    for e in (-1, 1): q = [(e * w / 2, -y0, 0), (e * w / 2, y0, 0), (e * w / 2, y0, top(w / 2)), (e * w / 2, -y0, top(w / 2))]; m.face(q if e > 0 else q[::-1], Q4, "white", [SAND_D, SAND_D, SAND, SAND])
    k = 14; X = [-w / 2 + w * i / k for i in range(k + 1)]
    for x0, x1 in zip(X, X[1:]):
        m.face([(x0, -y0, top(x0)), (x1, -y0, top(x1)), (x1, y0, top(x1)), (x0, y0, top(x0))], Q4, "white", SAND_L)
        for s in (-1, 1): t = math.atan2(top(x1) - top(x0), x1 - x0); m.box(((x0 + x1) / 2, s * y0, (top(x0) + top(x1)) / 2 + .30), (math.hypot(x1 - x0, top(x1) - top(x0)) + .03, .26, .60), "white", SAND, 0, tilt=(0, -t)); m.box(((x0 + x1) / 2, s * y0, (top(x0) + top(x1)) / 2 + .64), (math.hypot(x1 - x0, top(x1) - top(x0)) + .03, .38, .12), "white", SAND_L, 0, tilt=(0, -t))
    for s in (-1, 1): lamp(m, s * r * .62, 0, hs + rise * .60, 1.5, .5); [petals(m, (x, s * (y0 + .12), top(x) + .56), (.8, .28, .42), 6, random.Random(int(x * 9) + s), big=.22, round_=6) for x in (-w * .36, w * .36)]
    return m


def town_passage():
    """A walk on an arch from house to house over the street, the opening 9 m wide and 6 m high."""
    return over("town_passage", 13.0, 9.0, 6.0, 6.7, 2.2, 0.0)


def town_bridge():
    """A humped stone bridge over the canal, the opening 13 m wide and 5.6 m high."""
    return over("town_bridge", 21.0, 13.0, 5.6, 3.9, 3.0, 2.5)


def town_timber():
    """The carver's timber: logs in a pile between two posts, planks that lean, a saw horse, 3.4 m wide."""
    m = Model("town_timber"); BARK = (.50, .33, .22); CUT = (.94, .74, .48)
    for row, (n, z) in enumerate(((5, .22), (4, .59), (3, .96))):
        for i in range(n):
            x = (i - (n - 1) / 2) * .44 - .5; m.pole((x, -.95, z), (x, .95, z), .21, strip="white", tint=mul(BARK, .9 + .08 * ((i + row) % 3)), n=10)
            for r, c in ((.17, CUT), (.11, mul(CUT, .84)), (.06, CUT)): flat_ring(m, x, -.965 - (.17 - r) * .05, z, r, c)
    for x in (-1.75, .75): m.pole((x, -.5, 0), (x, -.5, 1.5), .06, tint=OAK_D, n=6)
    for i in range(4): m.box((1.25 + .17 * i, .30 + .05 * i, 1.15), (.15, .08, 2.4), "wood", mul(OAK, 1.0 + .06 * (i % 3)), .01, tilt=(-.20, 0))
    return m


def flat_ring(m, x, y, z, r, c, n=12): m.face([(x + r * math.cos(math.tau * i / n), y, z + r * math.sin(math.tau * i / n)) for i in range(n)], [(.5, .5)] * n, "white", c)


def town_toys():
    """A low table with wooden toys: a horse on wheels, a little cart, a tower of blocks, a spinning top, 2.4 m wide."""
    m = Model("town_toys"); R = (.92, .34, .28); B = (.20, .52, .72); Y = (.98, .78, .30); G = (.36, .66, .38)
    m.box((0, 0, .72), (2.4, 1.0, .10), "wood", mul(OAK, 1.15), .03); [m.box((x, y, .34), (.12, .12, .68), "wood", OAK_D, .02) for x in (-1.05, 1.05) for y in (-.36, .36)]; m.push((0, 0, .77))
    m.push((-.72, -.02, 0)); m.box((0, 0, .15), (.62, .26, .05), "white", R, .01); [m.pole((x, y - .03, .10), (x, y + .03, .10), .10, strip="white", tint=Y, n=12) for x in (-.22, .22) for y in (-.15, .15)]   # the horse
    [m.box((x, y, .30), (.07, .06, .28), "wood", mul(OAK, 1.3), .01) for x in (-.17, .17) for y in (-.07, .07)]; m.box((0, 0, .50), (.46, .20, .20), "wood", mul(OAK, 1.3), .05); m.box((.24, 0, .68), (.13, .14, .32), "wood", mul(OAK, 1.3), .04, tilt=(0, .35)); m.box((.35, 0, .83), (.26, .13, .13), "wood", mul(OAK, 1.3), .04); m.box((.17, 0, .74), (.05, .08, .34), "white", OAK_D, .01, tilt=(0, .35)); m.box((-.27, 0, .50), (.05, .05, .26), "white", OAK_D, .01, tilt=(0, .3)); m.box((0, 0, .61), (.20, .22, .04), "white", B, .01); m.pop()
    for i, (c, s) in enumerate(((B, .30), (Y, .25), (R, .20), (G, .15))): m.box((.06, .02, .15 + .27 * i - .012 * i * i), (s, s, s), "white", c, .02, rot=.3 * i)
    m.push((.70, 0, 0)); m.box((0, 0, .22), (.56, .32, .18), "white", G, .02); [m.pole((x, y - .03, .12), (x, y + .03, .12), .12, strip="white", tint=R, n=12) for x in (-.18, .18) for y in (-.19, .19)]; [m.box((-.16 + .16 * k, 0, .36), (.13, .20, .12), "white", (Y, B, R)[k], .02) for k in range(3)]; m.pop()
    m.lathe((.40, -.36, 0), [(0, 0), (.03, .04), (.14, .14), (.14, .18), (.03, .22), (.03, .30), (0, .30)], 14, "white", [Y, R, R, Y, B, B]); m.pop(); return m


def town_pot_rack():
    """The potter's drying rack: three boards full of jars and bowls, some grey and wet, some burnt, 3 m wide."""
    m = Model("town_pot_rack"); rnd = random.Random(4); WET = (.62, .50, .42)
    for s in (-1, 1): [m.box((s * 1.45, y, 1.25), (.10, .10, 2.5), "wood", OAK_D, .02) for y in (-.28, .28)]
    for k, z in enumerate((.32, 1.08, 1.84)):
        m.box((0, 0, z), (3.0, .70, .08), "wood", mul(OAK, 1.1), .02); x = -1.22
        while x < 1.25:
            s = rnd.uniform(.30, .46); c = rnd.choice((CLAY, CLAY, WET, (.90, .60, .42), TEAL)); d = mul(c, .8)
            if rnd.random() < .32: m.lathe((x, 0, z + .04), [(.10 * s / .4, 0), (.20 * s / .4, .10), (.25 * s / .4, .20), (.22 * s / .4, .20), (.10 * s / .4, .07), (0, .07)], 14, "white", [d, c, c, d, d])
            else: m.lathe((x, 0, z + .04), [(.28 * s, 0), (.46 * s, .30 * s), (.50 * s, .62 * s), (.36 * s, .98 * s), (.20 * s, 1.14 * s), (.28 * s, 1.30 * s), (.20 * s, 1.28 * s), (0, 1.1 * s)], 14, "white", [d, c, c, c, c, SAND_L if c != WET else c, d])
            x += s + .10
    m.box((0, 0, 2.52), (3.1, .74, .06), "wood", OAK, .02); return m


COPPER = (.92, .52, .30); COPPER_D = (.70, .34, .20); STEEL = (.62, .68, .74)


def little_gear(m, x, y, z, r, c, flat=False):
    """A gear that hangs at a wall (its face to -y), or lies on a table."""
    k = 10
    for i in range(k):
        a = math.tau * i / k; p = (x + r * 1.08 * math.cos(a), y, z + r * 1.08 * math.sin(a)) if not flat else (x + r * 1.08 * math.cos(a), y + r * 1.08 * math.sin(a), z); m.box(p, (.26 * r, .07, .26 * r) if not flat else (.26 * r, .26 * r, .07), "white", c, .01, rot=a if flat else 0, tilt=(0, 0) if flat else (0, -a))
    a, b = ((x, y - .035, z), (x, y + .035, z)) if not flat else ((x, y, z - .035), (x, y, z + .035)); m.pole(a, b, r, strip="white", tint=c, n=18)
    a, b = ((x, y - .05, z), (x, y + .02, z)) if not flat else ((x, y, z - .02), (x, y, z + .05)); m.pole(a, b, r * .62, strip="white", tint=mul(c, .74), n=16); m.pole((a[0], a[1] - (0 if flat else .012), a[2]), (b[0], b[1], b[2] + (.012 if flat else 0)), r * .20, strip="white", tint=mul(c, 1.15), n=10)


def town_workbench():
    """The inventor's bench: a thick table with drawers, a vice, hammer and saw, a half made flying toy, gears, rolled drawings, a board of tools behind it, 4 m wide."""
    m = Model("town_workbench"); m.box((0, 0, 1.0), (4.0, 1.2, .14), "wood", mul(OAK, 1.12), .03, u_m=1.6)
    for s in (-1, 1): m.box((s * 1.55, .05, .48), (.78, 1.0, .94), "wood", OAK, .03); [m.box((s * 1.55, -.47, .24 + .28 * k), (.66, .04, .24), "wood", mul(OAK, 1.2), .02) for k in range(3)]; [m.pole((s * 1.55, -.52, .24 + .28 * k), (s * 1.55, -.48, .24 + .28 * k), .045, strip="white", tint=GOLD, n=8) for k in range(3)]
    m.box((0, .62, 2.1), (4.0, .08, 2.1), "wood", mul(OAK, .92), .02, u_m=1.6); m.box((0, .56, 3.18), (4.1, .12, .10), "white", GOLD, .02)
    for i, (x, h) in enumerate(((-1.75, .7), (-1.5, .62), (-1.25, .74))): m.box((x, .55, 2.55 - h / 2), (.07, .04, h), "wood", OAK_D, .01); m.box((x, .54, 2.62), ((.26, .10, .16)[i], .06, (.12, .24, .14)[i]), "white", STEEL, .01)            # hammer, chisel, mallet
    m.face([(-.95, .56, 2.75), (-.30, .56, 2.35), (-.30, .56, 2.62), (-.95, .56, 2.85)][::-1], Q4, "white", STEEL); m.box((-1.02, .55, 2.78), (.16, .05, .26), "wood", OAK_D, .02)                                                          # a saw
    little_gear(m, .32, .54, 2.55, .30, GOLD); little_gear(m, .86, .54, 2.30, .20, COPPER); little_gear(m, .78, .54, 2.78, .16, STEEL)
    m.box((1.55, .55, 2.35), (.86, .03, 1.1), "white", (.20, .40, .66), .01); [m.pole((1.55 + .24 * math.cos(math.tau * i / 14), .52, 2.45 + .24 * math.sin(math.tau * i / 14)), (1.55 + .24 * math.cos(math.tau * (i + 1) / 14), .52, 2.45 + .24 * math.sin(math.tau * (i + 1) / 14)), .012, strip="white", tint=PAPER, n=4) for i in range(14)]; [m.box((1.55, .52, 1.96 + .08 * k), (.6 - .1 * k, .01, .02), "white", PAPER, 0) for k in range(3)]
    m.push((0, 0, 1.07)); m.box((-1.6, -.42, .12), (.34, .22, .24), "white", STEEL, .03); m.pole((-1.6, -.80, .14), (-1.6, -.50, .14), .035, strip="white", tint=STEEL, n=8); m.pole((-1.76, -.78, .14), (-1.44, -.78, .14), .022, strip="white", tint=GOLD, n=6)      # the vice
    m.pole((-.55, -.05, .0), (-.55, -.05, .42), .03, strip="white", tint=GOLD, n=6); m.box((-.55, -.05, .50), (.16, .62, .14), "wood", mul(OAK, 1.35), .04)                                        # a bird of wood, half made: body, one wing on, one lying there
    m.face([(-.55, .02, .56), (-.55, -.18, .56), (.12, -.26, .74), (.12, .0, .74)], Q4, "white", (.94, .88, .70)); m.face([(-.55, .02, .56), (-.55, -.18, .56), (.12, -.26, .74), (.12, .0, .74)][::-1], Q4, "white", mul((.94, .88, .70), .8)); m.face([(-1.15, -.42, .02), (-.62, -.50, .02), (-.62, -.30, .02), (-1.15, -.24, .02)], Q4, "white", (.94, .88, .70)); m.pole((-.55, -.36, .50), (-.55, -.50, .48), .05, .01, strip="white", tint=GOLD, n=8)
    little_gear(m, .62, -.28, .04, .17, COPPER, True); little_gear(m, .98, -.12, .04, .12, GOLD, True)
    for k, (y, r) in enumerate(((-.05, .07), (.12, .07), (.03, .07))): m.pole((1.05, y, .08 + .13 * (k == 2)), (1.85, y + .08, .08 + .13 * (k == 2)), r, strip="white", tint=PAPER, n=10)
    m.pop(); return m


def town_boiler():
    """A copper tank on legs with a gauge and a little window of water, pipes that go up and along, a turbine wheel, 3 m wide, 4 m high."""
    m = Model("town_boiler"); [m.pole((.62 * math.cos(a), .5 * math.sin(a), 0), (.5 * math.cos(a), .4 * math.sin(a), .8), .06, strip="white", tint=OAK_D, n=6) for a in (.6, 2.5, 3.8, 5.6)]
    m.lathe((0, 0, .7), [(0, 0), (.42, .04), (.70, .24), (.74, .40), (.78, .42), (.78, .52), (.74, .54), (.74, 1.30), (.78, 1.32), (.78, 1.42), (.74, 1.44), (.66, 1.70), (.36, 1.94), (.16, 2.0), (.16, 2.2), (0, 2.2)], 24, "white", [COPPER_D, COPPER_D, COPPER, COPPER, GOLD, GOLD, COPPER, COPPER, COPPER, GOLD, GOLD, COPPER, COPPER, mul(COPPER, 1.1), GOLD, GOLD])
    m.pole((0, -.80, 1.95), (0, -.72, 1.95), .22, strip="white", tint=GOLD, n=18); m.pole((0, -.815, 1.95), (0, -.80, 1.95), .17, strip="white", tint=PAPER, n=18); m.box((.04, -.825, 2.0), (.03, .01, .16), "white", (.86, .24, .20), 0, tilt=(0, .5))
    m.box((0, -.77, 1.40), (.24, .06, .50), "white", GOLD, .03); m.box((0, -.80, 1.36), (.16, .03, .34), "white", (.36, .78, .92), .02)
    def pipe(P, r=.085):
        for a, b in zip(P, P[1:]): m.pole(a, b, r, strip="white", tint=COPPER, n=10, caps=False); d = (Vector(b) - Vector(a)).normalized() * .07; m.pole(tuple(Vector(b) - d), tuple(Vector(b) + d), r * 1.35, strip="white", tint=GOLD, n=10)
    pipe([(0, 0, 2.8), (0, 0, 3.7), (1.5, 0, 3.7), (1.5, 0, 1.5)]); pipe([(-.7, 0, 1.5), (-1.3, 0, 1.5), (-1.3, 0, 3.9)]); m.pole((1.5, -.16, 1.3), (1.5, .16, 1.3), .10, strip="white", tint=GOLD, n=10)
    for i in range(8): a = math.tau * i / 8; m.box((1.5 + .27 * math.cos(a), 0, 1.3 + .27 * math.sin(a)), (.34, .24, .05), "white", mul(COPPER, .9 + .2 * (i % 2)), .01, tilt=(0, -a + .5))
    m.box((1.5, .2, .62), (.12, .12, 1.24), "wood", OAK_D, .02); m.lathe((-1.3, -.0, 2.6), [(.10, 0), (.17, .04), (.17, .14), (.10, .18)], 12, "white", GOLD); return m


def town_pulley():
    """What hangs from the beams: a bar with two wheels, a rope over them, a hook with a big gear, a basket, 3.4 m wide; its top is at z 0."""
    m = Model("town_pulley"); m.box((0, 0, -.12), (3.4, .16, .18), "wood", OAK_D, .03); ROPE = (.88, .72, .46)
    for x in (-1.1, 1.1): m.box((x, 0, -.40), (.10, .24, .44), "white", GOLD, .02); m.pole((x, -.07, -.60), (x, .07, -.60), .26, strip="white", tint=mul(OAK, 1.2), n=18); m.pole((x, -.09, -.60), (x, .09, -.60), .08, strip="white", tint=GOLD, n=10)
    m.pole((-.84, 0, -.60), (.84, 0, -.60), .03, strip="white", tint=ROPE, n=5, caps=False); m.pole((-1.36, 0, -.60), (-1.36, 0, -1.9), .03, strip="white", tint=ROPE, n=5, caps=False); m.pole((1.36, 0, -.60), (1.36, 0, -1.4), .03, strip="white", tint=ROPE, n=5, caps=False)
    little_gear(m, -1.36, 0, -2.25, .34, GOLD); m.lathe((1.36, 0, -1.95), [(0, 0), (.24, 0), (.32, .30), (.35, .34), (.30, .34), (.22, .06), (0, .06)], 14, "white", [mul(ROPE, .8), mul(ROPE, .8), ROPE, ROPE, ROPE, mul(ROPE, .7), mul(ROPE, .7)]); [m.pole((1.36, 0, -1.4), (1.36 + s * .32, 0, -1.62), .02, strip="white", tint=ROPE, n=4) for s in (-1, 1)]; return m


def town_tower():
    """The front of the star tower under its terrace, 26 m wide and 9 m high (its top at z 0): courses of blue stone, tall lit windows, a band of stars, a beam with two wheels for the lift."""
    m = Model("town_tower"); B = [(.36, .42, .64), (.41, .47, .70), (.32, .38, .60)]; rnd = random.Random(3)
    for j in range(9):
        z0, z1 = -9 + j, -8 + j; x = -13 - (.9 if j % 2 else 0)
        while x < 13: a, b = max(x, -13), min(x + 1.8, 13); b > a and m.face([(a + .02, 0, z0 + .02), (b - .02, 0, z0 + .02), (b - .02, 0, z1 - .02), (a + .02, 0, z1 - .02)], Q4, "white", mul(rnd.choice(B), rnd.uniform(.92, 1.08))); x += 1.8
    m.face([(-13, .05, -9), (13, .05, -9), (13, .05, 0), (-13, .05, 0)], Q4, "white", (.22, .26, .44)); m.box((0, -.12, -.12), (26.4, .5, .30), "white", SAND_L, .04); m.box((0, -.06, -1.0), (26, .14, .90), "white", NIGHT, 0)
    for i in range(24): star(m, (-12.4 + 1.08 * i, -.15, -1.0), (1, 0, 0), (0, 0, 1), .30, SAND_L, GOLD)
    for x in (-10.4, -1.2, 2.6, 6.4, 10.2):
        for z in (-8.2, -4.7): opening(m, x, z, 1.3, 2.7, -.02, (1.0, .82, .44), SAND_L, 7, .10, .20); m.box((x, -.10, z + 1.3), (.07, .05, 2.6), "white", OAK_D, 0); m.box((x, -.10, z + 1.2), (1.2, .05, .07), "white", OAK_D, 0)
    for s in (-1, 1): m.box((-5.0 + s * 1.7, -.20, -4.9), (.30, .36, 8.2), "wood", OAK, .02); m.pole((-5.0 + s * 1.2, -1.25, .0), (-5.0 + s * 1.2, -1.25, -9), .035, strip="white", tint=(.88, .72, .46), n=5)
    return m


def town_rover_body(): return town_rover("town_rover_body", False)


def town_rover_wheel():
    """One wheel of the moon car, its middle at 0, its axle along x (the outer side at +x)."""
    m = Model("town_rover_wheel"); m.push((0, 0, 0), ry=math.pi / 2); m.lathe((0, 0, -.10), [(0, 0), (.30, 0), (.32, .05), (.32, .15), (.30, .20), (.20, .20), (.18, .16), (.08, .16), (.07, .24), (0, .24)], 14, "white", [OAK_D, OAK_D, (.30, .24, .22), OAK_D, GOLD, GOLD, mul(GOLD, .8), GOLD, GOLD])
    for i in range(6): a = math.tau * i / 6; m.box((.13 * math.cos(a), .13 * math.sin(a), .095), (.15, .04, .03), "white", GOLD, 0, rot=a)
    for i in range(12): a = math.tau * i / 12; m.box((.325 * math.cos(a), .325 * math.sin(a), 0), (.035, .06, .17), "white", OAK_D, 0, rot=a)
    m.pop(); return m


def town_ladder():
    """A library ladder on wheels that leans at a high shelf, 4.6 m high."""
    m = Model("town_ladder"); a = lambda s, f: (s * (.42 - .08 * f), -1.1 * (1 - f), .12 + 4.5 * f)
    for s in (-1, 1): m.pole(a(s, 0), a(s, 1), .055, strip="wood", tint=OAK, n=8); m.pole((s * .47, -1.1, .12), (s * .37, -1.1, .12), .12, strip="white", tint=GOLD, n=14); m.lathe(tuple(Vector(a(s, 1)) - Vector((0, 0, .02))), [(.07, 0), (.09, .06), (0, .16)], 10, "white", GOLD)
    for i in range(11): f = (i + .7) / 11.4; p, q = Vector(a(-1, f)), Vector(a(1, f)); m.box(tuple((p + q) / 2), ((q - p).length, .16, .05), "wood", mul(OAK, 1.2), .01)
    return m


def open_cupboard(name, way):
    """The cupboard of town_cupboard with its doors open. way: its back is slid aside and a narrow passage of old stone with a blue light lies behind; else three boards with the lost pages."""
    m = Model(name); W, H, D = 2.3, 2.3, .85; Z = .30; IN = mul(OAK_D, .9)
    for s in (-1, 1): m.box((s * (W / 2 - .05), 0, Z + H / 2), (.10, D, H), "wood", mul(OAK, .82), .01); m.box((s * (W / 2 + .02), -D / 2 + .02, Z + H / 2), (.12, .12, H + .04), "white", mul(GOLD, .92), .03); [m.lathe((s * .98, y, 0), [(.10, 0), (.13, .12), (.08, .30)], 10, "white", GOLD) for y in (-.28, .28)]
    m.box((0, 0, Z + .04), (W, D, .10), "wood", mul(OAK, .82), .01); m.box((0, 0, H + .36), (W + .24, D + .20, .16), "wood", OAK, .03)
    p = [(-W / 2, 0), (W / 2, 0), (W * .30, .22), (0, .42), (-W * .30, .22)]; both(m, [(a, -D / 2, H + .44 + b) for a, b in p], "wood", OAK); both(m, [(a, D / 2, H + .44 + b) for a, b in p], "wood", OAK); [m.face([(a, -D / 2, H + .44 + b), (a, D / 2, H + .44 + b), (c, D / 2, H + .44 + d), (c, -D / 2, H + .44 + d)], Q4, "wood", mul(OAK, 1.1)) for (a, b), (c, d) in zip(p[1:][::-1], p[1:][::-1][1:])]
    m.lathe((0, -.1, H + .84), [(.08, 0), (.13, .12), (.05, .24), (0, .30)], 10, "white", GOLD); star(m, (0, -D / 2 - .012, H + .62), (1, 0, 0), (0, 0, 1), .15, GOLD, MAROON)
    for s in (-1, 1):                                                                                # the doors, wide open
        m.push((s * W / 2, -D / 2, 0), rot=s * 1.95); w = W * .47; x = -s * w / 2; m.box((x, 0, Z + H / 2), (w, .06, H * .93), "wood", OAK, .015)
        for y in (-1, 1): m.box((x, y * .035, Z + H / 2), (w * .82, .01, H * .82), "white", GOLD, 0); m.box((x, y * .040, Z + H / 2), (w * .76, .01, H * .79), "white", mul(OAK_D, .85), 0); [star(m, (x, y * .050, Z + H * (.20 + .20 * j)), (-y, 0, 0), (0, 0, 1), .20, GOLD, OAK) for j in range(4)]
        m.pop()
    if not way:
        m.box((0, D / 2 - .03, Z + H / 2), (W, .05, H), "white", IN, 0); rnd = random.Random(2)
        for z in (.95, 1.55, 2.12): m.box((0, .02, z), (W - .2, D - .15, .05), "wood", OAK, 0)
        books(m, -1.0, -.3, .1, .98, .42, rnd); books(m, .2, 1.0, .1, 1.58, .40, rnd)
        for k in range(4): m.pole((.05 + .02 * (k % 2), -.30 + .16 * k, 1.05 + .11 * (k == 3)), (.92, -.26 + .16 * k, 1.05 + .11 * (k == 3)), .06, strip="white", tint=PAPER, n=10)
        for k in range(5): m.box((-.55 + .015 * k, -.05, 1.60 + .015 * k), (.62, .44, .010), "white", mul(PAPER, 1.0 - .04 * (k % 2)), 0, rot=.12 * (k - 2))
        return m
    BL = [(.40, .50, .66), (.46, .56, .72), (.35, .44, .60)]; rnd = random.Random(6); L = 3.4; w, h = 1.70, 2.35      # the passage goes back from the cupboard, a little lower every metre
    for j in range(6):
        y0, y1 = D / 2 + L * j / 6, D / 2 + L * (j + 1) / 6; dark = 1.0 - .07 * j
        for s in (-1, 1):
            for k in range(4): z0, z1 = .1 + h * .72 * k / 4, .1 + h * .72 * (k + 1) / 4; f = [(s * w / 2, y0 + .01, z0 + .01), (s * w / 2, y1 - .01, z0 + .01), (s * w / 2, y1 - .01, z1 - .01), (s * w / 2, y0 + .01, z1 - .01)]; m.face(f if s < 0 else f[::-1], Q4, "white", mul(rnd.choice(BL), dark))
        a = [(w / 2 * math.cos(math.pi * i / 8), .1 + h * .72 + h * .30 * math.sin(math.pi * i / 8)) for i in range(9)]
        for (x0, z0), (x1, z1) in zip(a, a[1:]): m.face([(x0, y0, z0), (x0, y1, z0), (x1, y1, z1), (x1, y0, z1)], Q4, "white", mul(rnd.choice(BL), dark * .92))
        m.box((0, (y0 + y1) / 2, .05), (w, y1 - y0 - .02, .10), "white", mul((.52, .60, .74), dark), 0)
    m.box((0, D / 2 + L, 1.3), (w, .05, 2.6), "white", (.42, .74, 1.0), 0); m.box((0, D / 2 + L - .04, 1.15), (.9, .03, 1.9), "white", (.80, .95, 1.0), .02)
    for s in (-1, 1): lamp(m, s * .62, D / 2 + 1.1 + .9 * (s > 0), 1.75, .8, .3)
    m.box((W * .5 + .55, D / 2 + .10, Z + H / 2), (1.1, .06, H * .95), "wood", OAK_D, .01); m.baked = True; return m                                               # the back, slid to the side


def town_cupboard_open(): return open_cupboard("town_cupboard_open", False)


def town_cupboard_way(): return open_cupboard("town_cupboard_way", True)


def town_stoneroom():
    """The hidden reading room, 18 m wide: walls of old warm stone, a low ceiling on round arches, niches with books and rolls, a window high up with a pale light."""
    m = Model("town_stoneroom"); rnd = random.Random(17); ST = [(.80, .68, .54), (.74, .62, .49), (.85, .73, .59), (.70, .59, .47)]; D = 5.4; H = 5.6
    for i in range(12):
        for j in range(8): x, y = -13.2 + 2.2 * i + (1.1 if j % 2 else 0), -9 + 1.85 * j; m.face([(x + .02, y + .02, 0), (x + 2.18, y + .02, 0), (x + 2.18, y + 1.83, 0), (x + .02, y + 1.83, 0)], Q4, "white", mul(rnd.choice(ST), rnd.uniform(.74, .86)))
    m.face([(-16, -9.4, -.02), (16, -9.4, -.02), (16, 6.4, -.02), (-16, 6.4, -.02)], Q4, "white", (.42, .33, .26))
    def wall(u, seed):
        r = random.Random(seed); m.face([(-u / 2, .03, 0), (u / 2, .03, 0), (u / 2, .03, H + 1), (-u / 2, .03, H + 1)], Q4, "white", (.46, .37, .29))
        for j in range(9):
            z0 = j * .70; x = -u / 2 - (.6 if j % 2 else 0)
            while x < u / 2: w = r.uniform(.95, 1.45); a, b = max(x + .02, -u / 2), min(x + w - .02, u / 2); b > a + .05 and m.face([(a, 0, z0 + .02), (b, 0, z0 + .02), (b, 0, z0 + .68), (a, 0, z0 + .68)], Q4, "white", mul(r.choice(ST), r.uniform(.90, 1.06))); x += w
    def niche(x, z, w, h, seed, rolls=False):                                                          # a hollow in the wall with boards in it
        r = random.Random(seed); opening(m, x, z, w, h, -.02, (.34, .24, .18), (.90, .80, .64), 9, .12, .20); n = int(h / .72)
        for k in range(n):
            q = z + .06 + k * .72; ww = w - .1 if k < n - 1 else w * .72; m.box((x, -.17, q), (ww, .30, .06), "wood", OAK_D, 0)
            if rolls and k % 2: [m.pole((x - ww / 2 + .16 + .24 * i, -.34, q + .12), (x - ww / 2 + .16 + .24 * i, -.04, q + .12), .09, strip="white", tint=mul(PAPER, r.uniform(.84, 1)), n=8) for i in range(int(ww / .24))]
            else: books(m, x - ww / 2 + .05, x + ww / 2 - .08, -.18, q + .03, .50, r, .22)
    m.push((0, D, 0)); wall(13.0, 1); niche(-4.4, .5, 2.6, 3.7, 3); niche(4.4, .5, 2.6, 3.7, 4, True); m.pop()
    for s in (-1, 1): m.push((s * 8.1, D - 3.2, 0), rot=-s * 1.12); wall(7.6, 5 + s); niche(-1.6, .5, 2.1, 3.4, 8 + s, True); niche(1.5, .5, 2.1, 3.4, 12 + s); m.pop()
    for y in (D - .3, 1.6, -2.2):                                                                      # three low round arches carry the ceiling
        n = 14; R = 8.0; P = [(R * math.cos(math.pi * i / n), 3.0 + 2.9 * math.sin(math.pi * i / n)) for i in range(n + 1)]
        for (x0, z0), (x1, z1) in zip(P, P[1:]):
            c = mul(rnd.choice(ST), 1.04); q = [(x0, z0), (x1, z1), (x1 * 1.07, z1 + .42), (x0 * 1.07, z0 + .42)]
            for f in (-1, 1): g = [(a, y + f * .32, b) for a, b in q]; m.face(g if f > 0 else g[::-1], Q4, "white", c)
            m.face([(x0, y - .32, z0), (x0, y + .32, z0), (x1, y + .32, z1), (x1, y - .32, z1)], Q4, "white", mul(c, .82))
        for s in (-1, 1): m.lathe((s * 8.2, y, 0), [(.55, 0), (.55, .35), (.40, .5), (.38, 2.6), (.56, 2.85), (.56, 3.05)], 12, "white", [mul(ST[0], .9), ST[2], ST[0], ST[1], ST[2], ST[2]])
    Y = [D, 1.6, -2.2, -6.0]; n = 14
    for ya, yb in zip(Y, Y[1:]):                                                                       # the vault between them
        for i in range(n): t = lambda k: (8.3 * math.cos(math.pi * k / n), 3.35 + 2.95 * math.sin(math.pi * k / n)); (x0, z0), (x1, z1) = t(i), t(i + 1); m.face([(x0, ya, z0), (x0, yb, z0), (x1, yb, z1), (x1, ya, z1)][::-1], Q4, "white", mul(ST[i % 2], .60 + .02 * i % 3))
    for x in (-5.4, 0, 5.4): m.pole((x, 1.6, 3.3), (x, 1.6, 4.9), .02, strip="white", tint=GOLD, n=5); m.lathe((x, 1.6, 2.55), [(0, 0), (.16, .04), (.24, .14), (.24, .56), (.10, .74), (.03, .84)], 8, "white", [GOLD, GOLD, (1, .84, .46), GOLD, GOLD])
    m.baked = True; return m


def town_oldmap():
    """An old map in a frame for the wall, 2.8 x 1.9 m: land, a river, hills, a dotted way, no writing."""
    m = Model("town_oldmap"); m.box((0, 0, .95), (2.8, .10, 1.9), "wood", OAK, .03); m.box((0, -.055, .95), (2.56, .01, 1.66), "white", PAPER, 0); I = (.52, .34, .18)
    m.face([(-1.1, -.065, .35), (-.2, -.065, .22), (.9, -.065, .40), (1.1, -.065, 1.05), (.6, -.065, 1.55), (-.5, -.065, 1.62), (-1.15, -.065, 1.2)], [(.5, .5)] * 7, "white", (.80, .80, .52))
    P = [(-1.15, 1.2), (-.6, 1.0), (-.2, 1.15), (.3, .85), (.7, .95), (1.1, .7)]; [m.pole((a, -.075, b), (c, -.075, d), .035, strip="white", tint=(.36, .62, .74), n=5) for (a, b), (c, d) in zip(P, P[1:])]
    for i in range(11): f = i / 10; m.box((-.8 + 1.5 * f, -.080, .52 + .28 * math.sin(f * 5)), (.07, .01, .03), "white", (.72, .22, .18), 0)
    for x, z in ((-.75, 1.42), (-.45, 1.46), (.35, 1.35), (.62, 1.38)): m.face([(x - .14, -.08, z - .08), (x + .14, -.08, z - .08), (x, -.08, z + .12)], [(.5, .5)] * 3, "white", I)
    star(m, (.85, -.085, .50), (1, 0, 0), (0, 0, 1), .16, I, GOLD); return m


def town_readdesk():
    """An old reading desk, 2.6 m wide: a slanting board with an open manuscript, rolls, a candle lamp, drawers, a stool."""
    m = Model("town_readdesk"); m.box((0, 0, .95), (2.6, 1.1, .12), "wood", mul(OAK, .95), .03); [m.box((s * 1.0, .02, .46), (.52, .95, .90), "wood", mul(OAK, .82), .02) for s in (-1, 1)]
    for s in (-1, 1): [(m.box((s * 1.0, -.47, .25 + .32 * k), (.42, .04, .26), "wood", mul(OAK, 1.1), .02), m.pole((s * 1.0, -.53, .25 + .32 * k), (s * 1.0, -.48, .25 + .32 * k), .04, strip="white", tint=GOLD, n=8)) for k in range(3 if s < 0 else 2)]
    m.push((0, .12, 1.02), rx=.42); m.box((0, 0, .06), (1.5, .95, .06), "wood", OAK, .02)
    for s in (-1, 1): m.box((s * .34, 0, .105), (.66, .82, .03), "white", PAPER, .01); [m.box((s * .34, .28 - .10 * k, .123), (.50, .022, .004), "white", (.62, .46, .30), 0) for k in range(6)]; star(m, (s * .34, .34, .125), (1, 0, 0), (0, 1, 0), .06, GOLD, None, 6)
    m.pop(); [m.pole((.78 + .10 * k, -.40, 1.08 + .10 * (k == 1)), (.86 + .10 * k, .30, 1.08 + .10 * (k == 1)), .06, strip="white", tint=mul(PAPER, .96), n=9) for k in range(3)]
    m.lathe((-1.02, .05, 1.01), [(.16, 0), (.16, .04), (.05, .08), (.05, .22), (.15, .26), (.15, .52), (.06, .66), (0, .74)], 10, "white", [GOLD, GOLD, GOLD, GOLD, (1, .86, .48), GOLD, GOLD]); m.lathe((0, -1.05, 0), [(.30, 0), (.10, .08), (.08, .46), (.36, .52), (.36, .62), (0, .62)], 14, "wood", mul(OAK, .9)); return m
