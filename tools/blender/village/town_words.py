"""The eight things of the school whose Arabic names are learned in stage 2, each about 1.2 m, standing at the origin, its front to -y."""
from town import *
from town import Q4, both

ALL = ["word_kitab", "word_qalam", "word_daftar", "word_haqiba", "word_kursi", "word_tawila", "word_bab", "word_sabbura"]
PAPER = (1.0, .95, .84)


def word_kitab():
    """A thick closed book, standing, a little turned."""
    m = Model("word_kitab"); m.push((0, 0, 0), rot=-.35); m.box((0, 0, .62), (.92, .30, 1.24), "white", (.10, .46, .50), .03); m.box((.03, 0, .62), (.90, .22, 1.16), "white", PAPER, 0); m.box((-.44, 0, .62), (.10, .32, 1.26), "white", (.07, .36, .40), .02); m.box((0, -.155, .62), (.70, .01, 1.0), "white", GOLD, 0); m.box((0, -.160, .62), (.64, .01, .94), "white", (.10, .46, .50), 0); star(m, (0, -.168, .68), (1, 0, 0), (0, 0, 1), .22, GOLD, PAPER)
    for z in (.16, 1.08): m.box((-.44, -.002, z), (.11, .33, .05), "white", GOLD, 0)
    m.pop(); return m


def word_qalam():
    """A reed pen, leaning in its little stand."""
    m = Model("word_qalam"); m.lathe((0, 0, 0), [(.30, 0), (.32, .06), (.22, .14), (.20, .30), (.24, .34), (.12, .34)], 16, "white", [GOLD, NAVY, NAVY, GOLD, GOLD]); a, b = Vector((.02, 0, .16)), Vector((.36, 0, 1.34)); m.pole(a, b, .075, .085, strip="white", tint=(.86, .56, .28), n=10); d = (b - a).normalized(); m.pole(b, b + d * .05, .09, .09, strip="white", tint=GOLD, n=10); m.pole(a.lerp(b, .55), a.lerp(b, .62), .095, .095, strip="white", tint=(.80, .20, .22), n=10); return m


def word_daftar():
    """A thin copy book with lines, open towards the child."""
    m = Model("word_daftar"); m.push((0, 0, .06), rx=1.12); m.box((0, .46, -.03), (1.34, .96, .04), "white", (.90, .34, .36), .01)
    for s in (-1, 1):
        m.box((s * .325, .46, .012), (.62, .88, .035), "white", PAPER, 0)
        for k in range(6): m.box((s * .325, .16 + .12 * k, .032), (.50, .012, .004), "white", (.42, .62, .86), 0)
    m.box((0, .46, .02), (.03, .92, .05), "white", (.80, .26, .28), 0); m.pop(); return m


def word_haqiba():
    """A school bag with a flap, two straps and a handle."""
    m = Model("word_haqiba"); B, D = (.88, .52, .24), (.62, .32, .14); m.box((0, 0, .50), (1.10, .46, .96), "white", B, .10); m.box((0, -.25, .34), (.80, .12, .46), "white", mul(B, 1.08), .05); m.box((0, -.245, .80), (1.12, .10, .44), "white", mul(B, .92), .04)
    for x in (-.28, .28): m.box((x, -.31, .66), (.11, .05, .52), "white", D, .01); m.box((x, -.345, .52), (.17, .03, .13), "white", GOLD, .01)
    for s in (-1, 1): m.pole((s * .16, 0, .98), (s * .12, 0, 1.16), .035, strip="white", tint=D, n=7)
    m.pole((-.13, 0, 1.16), (.13, 0, 1.16), .04, strip="white", tint=D, n=7); return m


def word_kursi():
    """A wooden chair."""
    m = Model("word_kursi"); m.push((0, 0, 0), rot=-.45); [m.box((x, y, .28), (.09, .09, .56), "wood", OAK_D, .01) for x in (-.32, .32) for y in (-.30, .30)]; m.box((0, 0, .60), (.82, .78, .09), "wood", mul(OAK, 1.1), .03); [m.box((x, .32, .98), (.09, .08, .80), "wood", OAK, .01) for x in (-.32, .32)]; [m.box((0, .32, z), (.62, .05, .13), "wood", mul(OAK, 1.08), .01) for z in (.86, 1.08, 1.30)]; m.box((0, -.02, .66), (.66, .60, .05), "white", TEAL_L, .02); m.pop(); return m


def word_tawila():
    """A table with a drawer."""
    m = Model("word_tawila"); m.push((0, 0, 0), rot=-.25); [m.box((x, y, .40), (.10, .10, .80), "wood", OAK_D, .01) for x in (-.62, .62) for y in (-.30, .30)]; m.box((0, 0, .86), (1.50, .84, .10), "wood", mul(OAK, 1.12), .03); m.box((0, 0, .72), (1.30, .66, .20), "wood", OAK, .01); m.box((0, -.345, .72), (.50, .03, .15), "wood", mul(OAK, 1.2), .01); m.lathe((0, -.38, .69), [(0, 0), (.04, .02), (.04, .05), (0, .07)], 8, "white", GOLD); m.pop(); return m


def word_bab():
    """A door in its arch, a golden ring on it."""
    m = Model("word_bab"); a = arch(0, 1.0, 0, 1.52, 8); m.box((0, .10, .86), (1.36, .22, 1.72), "plaster", SAND, .03); m.frame((-.68, -.01), (.68, -.01), [(p + .68, q) for p, q in a], .10, .07, SAND_L, "white"); m.face([(x, -.018, z) for x, z in a][::-1], [(.5, .5)] * len(a), "white", (.10, .50, .52)); m.box((0, -.024, .70), (.025, .012, 1.40), "white", (.06, .36, .38), 0)
    for s in (-1, 1): [star(m, (s * .25, -.03, z), (1, 0, 0), (0, 0, 1), .13, TEAL_L, GOLD) for z in (.30, .66, 1.02)]; m.lathe((s * .08, -.07, .66), [(0, 0), (.045, .03), (.045, .06), (0, .09)], 8, "white", GOLD)
    return m


def word_sabbura():
    """A dark green school board on legs, a piece of chalk."""
    m = Model("word_sabbura"); [m.pole((s * .55, -.05, 0), (s * .48, .06, 1.42), .045, tint=OAK_D, n=7) for s in (-1, 1)]; m.box((0, 0, .92), (1.46, .08, .96), "wood", OAK, .02); m.box((0, -.045, .92), (1.30, .02, .80), "white", (.12, .34, .26), 0); m.box((0, -.10, .43), (1.30, .14, .05), "wood", mul(OAK, 1.1), .01); m.box((.30, -.12, .475), (.16, .035, .035), "white", (1, 1, 1), .005); f = lambda x, z, n, r, c, t0: m.face([(x + r * math.cos(t0 + math.tau * q / n), -.06, z + r * math.sin(t0 + math.tau * q / n)) for q in range(n)], [(.5, .5)] * n, "white", c); f(-.30, .92, 3, .20, (.96, .84, .40), math.pi / 2); f(.28, .92, 18, .17, (.62, .84, .96), 0); return m
