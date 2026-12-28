"""Levels 1.20 and 1.21: a small old town of stone for the picture book (no real place), a termite, a staff and the inside of
its wood seen close by, and the green and golden letter of invitation."""
import math
from kit import *
from stage1 import RIM, OAK

ALL = ["old_city", "termite", "staff", "staff_wood", "invite_card"]
STONE = (.96, .88, .72)


def old_city():
    """An old hill town on a round base, 4.4 m wide, about 1.7 m high: a wall with towers and a gate, houses with flat roofs in three steps, stone lanes, olive trees, a plain hall of arches at the top."""
    m = Model("old_city"); G = (.62, .72, .40)
    m.lathe((0, 0, 0), [(2.20, 0), (2.24, .06), (2.20, .16), (1.75, .20), (1.60, .42), (1.18, .48), (1.02, .72), (.62, .78), (0, .80)], 40, "white", [mul(G, .7), mul(G, .8), G, G, mul((.86, .78, .60), .92), (.88, .80, .62), mul((.86, .78, .60), .92), (.90, .82, .64), (.90, .82, .64)])
    # the wall round the foot of the hill, eight towers, one gate to -y
    n = 32; R = 1.90
    for k in range(n):
        a = math.tau * (k + .5) / n - math.pi / 2
        if k in (n - 1, 0): continue
        m.box((R * math.cos(a), R * math.sin(a), .34), (.385, .09, .34), "stone", mul(STONE, (.96, 1.0, .92)[k % 3]), 0, rot=a + math.pi / 2, u_m=.9)
        for s in (-1, 1): m.box((R * math.cos(a) - s * .09 * math.sin(a), R * math.sin(a) + s * .09 * math.cos(a), .545), (.09, .09, .075), "stone", STONE, 0, rot=a + math.pi / 2, u_m=.9)
    for k in range(8):
        a = math.tau * k / 8 + math.pi / 8
        m.box((R * math.cos(a), R * math.sin(a), .42), (.24, .24, .52), "stone", mul(STONE, .95), .01, rot=a, u_m=.9); m.box((R * math.cos(a), R * math.sin(a), .70), (.29, .29, .06), "stone", mul(STONE, 1.05), .01, rot=a, u_m=.9)
    for s in (-1, 1): m.box((s * .25, -R, .44), (.20, .22, .56), "stone", mul(STONE, 1.02), .01, u_m=.9)
    m.box((0, -R, .66), (.70, .20, .12), "stone", mul(STONE, 1.05), .01, u_m=.9)
    # lanes from the gate up
    for k in range(9): t = k / 8; m.box((.16 * math.sin(t * 5), -1.72 + 1.42 * t, .205 + .60 * max(0, t - .1) ** 1.2), (.26, .20, .035), "stone", mul(STONE, (1.0, .92)[k % 2]), .008, rot=.3 * math.sin(k * 2.1), u_m=.6)
    # houses: flat roofs with an edge, small dark windows, a door
    C = [(.98, .90, .76), (.94, .84, .68), (1.0, .94, .82), (.92, .80, .64)]
    spots = [(1.42, .20, 13), (.86, .47, 9)]; k = 0
    for r, z, many in spots:
        for i in range(many):
            a = math.tau * (i + .5) / many - math.pi / 2; k += 1
            if abs(math.atan2(math.sin(a + math.pi / 2), math.cos(a + math.pi / 2))) < .26: continue
            w, d, h = .30 + .06 * (k % 3), .28 + .05 * (k % 2), .26 + .09 * (k * 7 % 4); c = C[k % 4]; x, y = r * math.cos(a), r * math.sin(a); rot = a + math.pi / 2
            m.push((x, y, z), rot=rot)
            m.box((0, 0, h / 2), (w, d, h), "stone", c, 0, u_m=.7); m.box((0, 0, h + .012), (w + .03, d + .03, .035), "stone", mul(c, 1.05), .006, u_m=.7); m.box((0, 0, h + .034), (w - .05, d - .05, .012), "white", mul(c, .82), 0)
            for s in (-1, 1): m.box((s * w * .26, -d / 2 - .002, h * .68), (.05, .008, .075), "white", (.36, .30, .30), 0); m.box((s * w * .26, d / 2 + .002, h * .68), (.05, .008, .075), "white", (.36, .30, .30), 0)
            m.box((0, -d / 2 - .002, .06), (.065, .008, .12), "white", (.42, .28, .18), 0); m.pop()
    # the hall at the top: a plain stone house of prayer, three pointed doorways, a low dome of the same stone
    m.push((0, .05, .80)); m.box((0, 0, .03), (1.10, .74, .06), "stone", mul(STONE, 1.05), .01, u_m=.9); m.box((0, 0, .26), (.96, .60, .42), "stone", (1, .94, .82), .008, u_m=.7); m.box((0, 0, .485), (1.00, .64, .04), "stone", mul(STONE, 1.08), .008, u_m=.7)
    for y, side in ((-.302, 1), (.302, -1)):
        for x in (-.30, 0, .30):
            w, h = .085, .20; pts = [(x - w, y, .06), (x + w, y, .06), (x + w, y, .06 + h)] + [(x + w * math.cos(b) * (1 - .15 * math.sin(b)), y, .06 + h + .12 * math.sin(b)) for b in (.5, 1.0, 1.57, 2.14, 2.64)] + [(x - w, y, .06 + h)]
            m.face(pts if side > 0 else pts[::-1], [(.5, .5)] * len(pts), "white", (.40, .32, .28))
    m.lathe((0, 0, .50), [(.25, 0), (.25, .05), (.235, .12), (.17, .20), (.08, .245), (0, .255)], 20, "stone", (.98, .90, .76)); m.pop()
    # olive trees: grey green, round, on short trunks
    for i, (r, a, z) in enumerate([(1.66, .3, .20), (1.68, 1.25, .20), (1.66, 2.3, .20), (1.68, 3.35, .20), (1.10, .75, .47), (1.12, 2.0, .47), (1.12, 3.6, .47), (1.10, 5.6, .47), (1.66, 5.6, .20), (2.06, -.9, .17), (2.06, -2.3, .17), (2.07, .9, .17), (2.07, 2.2, .17)]):
        x, y = r * math.cos(a), r * math.sin(a); m.pole((x, y, z), (x + .02, y, z + .14), .018, tint=(.50, .38, .28), n=6)
        for dx, dy, dz, q in ((0, 0, .20, .085), (.055, .02, .17, .06), (-.05, -.02, .175, .062)): m.lathe((x + dx, y + dy, z + dz - q), [(0, 0), (q * .8, q * .4), (q, q), (q * .75, q * 1.6), (0, q * 2)], 8, "white", [mul((.50, .60, .38), v) for v in (.75, .85, 1.0, 1.12, 1.2)])
    return m


def termite():
    """A termite, .9 m long, looking to -y: pale, soft and straight without an ant's narrow waist, a round amber head."""
    m = Model("termite"); P, P2, H = (1.0, .93, .78), (.92, .82, .64), (.86, .52, .20)
    m.push((0, .20, .15), rx=math.pi / 2); m.lathe((0, 0, -.32), [(0, 0), (.10, .03), (.155, .12), (.165, .22), (.15, .24), (.165, .27), (.16, .38), (.145, .40), (.155, .43), (.13, .54), (.115, .56), (.12, .60), (.10, .68), (0, .70)], 14, "white", [P2, P, P, P2, P2, P, P, P2, P2, P, P2, P2, P, P]); m.pop()
    m.push((0, -.33, .17), rx=math.pi / 2); m.lathe((0, 0, -.13), [(0, 0), (.09, .02), (.135, .10), (.12, .20), (0, .25)], 14, "white", [mul(H, v) for v in (.85, .95, 1.05, 1.1, 1.1)]); m.pop()
    for s in (-1, 1):
        m.lathe((s * .075, -.42, .20), [(0, 0), (.022, .01), (.022, .03), (0, .042)], 8, "white", (.10, .07, .06)); m.pole((s * .03, -.45, .12), (s * .012, -.53, .10), .014, strip="white", tint=(.40, .20, .10), n=6)
        m.pole((s * .05, -.43, .26), (s * .14, -.56, .34), .011, strip="white", tint=P2, n=6); m.pole((s * .14, -.56, .34), (s * .20, -.68, .33), .009, strip="white", tint=P2, n=6)
        for y, a in ((-.20, -.10), (-.10, 0), (.0, .10)): m.pole((s * .09, y, .11), (s * .22, y + a * .6, .13), .014, strip="white", tint=P2, n=6); m.pole((s * .22, y + a * .6, .13), (s * .28, y + a, 0), .011, strip="white", tint=P2, n=6)
    return m


def staff():
    """A plain wooden staff, 1.6 m, standing up from the origin, a round knob at its top."""
    m = Model("staff"); m.pole((0, 0, 0), (.01, 0, 1.52), .034, .040, tint=(.66, .44, .26), n=10, segs=6, bend=.012); m.lathe((.01, 0, 1.48), [(.040, 0), (.062, .04), (.058, .10), (.03, .14), (0, .15)], 12, "white", (.56, .36, .20)); m.box((0, 0, .02), (.075, .075, .05), "white", (.42, .28, .18), .012); return m


def staff_wood():
    """The same wood seen from very near: a thick log, 7 m along x, 1.7 m high, its upper side open over the tunnels that have been eaten into it."""
    m = Model("staff_wood"); W, D = (.78, .54, .33), (.36, .22, .13); n = 40
    top = lambda x: 1.62 + .05 * math.sin(x * 2.3)
    for i in range(n):   # the front face, plank by plank, with holes left dark
        x = -3.5 + 7.0 * (i + .5) / n; c = mul(W, (1.0, .94, 1.05, .97)[i % 4]); m.box((x, .0, top(x) / 2), (7.0 / n + .005, .95, top(x)), "wood", c, 0, u_m=1.4, along='x')
    for k, (x, z, w, h) in enumerate([(-2.3, 1.05, 1.0, .26), (-1.35, .82, 1.1, .24), (-.35, .98, 1.1, .30), (.70, .74, 1.2, .25), (1.70, 1.02, 1.0, .28), (2.5, .66, .9, .22), (-2.9, .52, .7, .20), (.1, .42, .9, .20), (1.4, .38, .7, .18)]):   # tunnels: dark hollows with a pale rim
        for r, y, c in ((1.16, -.480, mul(W, 1.16)), (1.0, -.486, D), (.74, -.492, mul(D, .62))):
            pts = [(x + w / 2 * r * math.cos(a), y, z + h / 2 * r * math.sin(a) * (1 + .12 * math.sin(3 * a + k))) for a in [math.tau * j / 18 for j in range(18)]]; m.face(pts, [(.5, .5)] * 18, "white", c)
    for k in range(26): x = -3.3 + .27 * k; m.lathe((x, -.66 - .10 * math.sin(k * 2.2), 0), [(0, 0), (.05 + .02 * (k % 3), .015), (.03, .06), (0, .07)], 6, "white", mul(W, (1.1, 1.2, 1.0)[k % 3]))   # fine wood dust below
    return m


def invite_card():
    """The letter of invitation, 1.5 x 1.0 m, standing, looking to -y: green with a golden frame and corner stars, a cream field for the words."""
    m = Model("invite_card"); G, A = (.06, .40, .28), (1.0, .78, .30)
    m.box((0, 0, .50), (1.50, .04, 1.00), "white", G, .02); m.box((0, -.022, .50), (1.40, .006, .90), "white", A, 0); m.box((0, -.026, .50), (1.36, .006, .86), "white", mul(G, 1.2), 0); m.box((0, -.030, .50), (1.16, .006, .66), "white", (1, .97, .86), .004); m.box((0, -.031, .92), (.9, .004, .05), "border", (1, .92, .62), u_m=um("border", .05)); m.box((0, -.031, .08), (.9, .004, .05), "border", (1, .92, .62), u_m=um("border", .05))
    for x in (-.62, .62):
        for z in (.12, .88): m.push((x, -.030, z), rx=math.pi / 2); m.lathe((0, 0, 0), [(.055, 0), (.045, .015), (0, .022)], 8, "white", A); m.pop()
    m.push((0, -.034, .16), rx=math.pi / 2); m.lathe((0, 0, 0), [(.10, 0), (.10, .012), (.075, .018), (0, .026)], 16, "white", (.80, .14, .16)); m.pop()
    return m
