"""Who the people are and what they wear. Everything is sewn on the child's T-pose with the P0.5
kit (characters/outfits.py), then the skeleton stretches it to a grown-up (build_people.py), so
faces, cloth and hands belong to the same family as the game's children.
A part's material is (picture, tint): pictures are the squares of T_People.png."""
import math, os, sys
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
import kidlib as K, kidparts as P, build_boy as B, build_girl as G, outfits as O
from kidlib import v, smoothstep, lerp
from mathutils import Vector as V

W = (1, 1, 1)
# Fewer corners round than the hero has: these people stand further away.
B.body_ring.__defaults__ = (20, 0.0)
_head_mesh, _ring = K.head_mesh, K.ring
K.head_mesh = lambda p, h, n_lon=36, n_lat=22, **k: _head_mesh(p, h, 24, 15, **k)
K.ring = lambda c, u, w, a, b, n, *r, **k: _ring(c, u, w, a, b, {14: 10, 16: 12, 12: 10}.get(n, n), *r, **k)
# T_People.png, 1024: skin and face on top, trims, plain and flowered cloth, veil cloth
SHEET = {"body": (0, .5, 1, .5), "trim": (0, 0, .5, .5), "plain": (.5, .25, .25, .25), "print": (.75, .25, .25, .25), "veil": (.5, 0, .25, .25)}
# inside the trim square
CROCHET, GAMCHHA = (.20, .40, .40, .30), (.60, .40, .40, .30); COTTON, CHECK, BORDER = (.005, .005, .325, .39), (.34, .005, .325, .39), (.675, .005, .32, .39)
GREY, BLACK = (.86, .86, .85), (.16, .13, .12)
SKIN = {"fair": (1.04, 1.03, 1.02), "wheat": (.95, .92, .88), "brown": (.88, .82, .76), "dark": (.78, .70, .62)}


# -- faces ------------------------------------------------------------------

HEAD_C = (0, -.004, .934)
FACES = {   # a, b, c: half width, depth, height of the skull
    "man": dict(a=.150, b=.150, c=.172, taper=.10, nose=.021, jaw=.013, cheek=.010, eye=(.046, .054), brow=(.052, .0145), mouth=(.050, .026)),
    "old": dict(a=.147, b=.150, c=.170, taper=.13, nose=.024, jaw=.010, cheek=.014, eye=(.043, .042), brow=(.056, .018), mouth=(.046, .024)),
    "woman": dict(a=.149, b=.149, c=.168, taper=.13, nose=.013, jaw=.006, cheek=.013, eye=(.050, .062), brow=(.045, .0085), mouth=(.043, .026)),
}


def head_of(kind):
    if kind == "child": P.EYE_W, P.EYE_H, P.BROW_W, P.BROW_H, P.MOUTH_W, P.MOUTH_H = .062, .076, .049, .011, .049, .032; P.EYE_DIR, P.BROW_DIR, P.MOUTH_DIR = (.34, -.93, -.13), (.33, -.89, .12), (0, -.84, -.54); return P.kid_head(B.HEAD_C)
    f = FACES[kind]; (P.EYE_W, P.EYE_H), (P.BROW_W, P.BROW_H), (P.MOUTH_W, P.MOUTH_H) = f["eye"], f["brow"], f["mouth"]; P.EYE_DIR, P.BROW_DIR, P.MOUTH_DIR = (.31, -.945, -.03), (.30, -.92, .22), (0, -.84, -.545)
    return K.Head(HEAD_C, a=f["a"], b=f["b"], c=f["c"], taper=f["taper"], bumps=(((.55, -.70, -.40), f["cheek"], .34), ((-.55, -.70, -.40), f["cheek"], .34), ((0, -.60, -.80), f["jaw"], .30), ((0, -.985, -.17), f["nose"], .105), ((0, -.97, -.08), f["nose"] * .45, .12), ((0, .60, .55), .008, .60)))


def beard(head, length, colour, full=1.0):
    """From ear to ear under the mouth; length: how far it hangs down."""
    p = K.Part("Beard", ("plain" if min(colour) > .3 else "body", colour if min(colour) > .3 else W), K.const("Head")); rect = (.1, .3, .35, .5) if min(colour) > .3 else P.HAIR_UV; n = 16; rings = []
    top = lambda a: lerp(-.70, -.10, smoothstep(.42, 1.25, a)) if a < 1.25 else -.10
    for k in range(7):
        t = k / 6; r = []
        for i in range(n + 1):
            lon = lerp(-1.42, 1.42, i / n); a = abs(lon); lat = lerp(top(a), -1.25, t); q = head.point(K.sphere_dir(lon, lat), (.004 + .018 * math.sin(math.pi * min(1, t * 1.15 + .12)) * full) * (1 - .6 * smoothstep(1.0, 1.42, a))); drop = length * smoothstep(.25, 1, t) * math.exp(-(a / .62) ** 2); r.append(V((q.x * (1 - .35 * min(1, drop / .12)), q.y + .15 * drop - .012 * smoothstep(.2, .6, t) * (a < .7), q.z - drop)))
        rings.append(r)
    K.loft(p, rings, rect, u_wrap=False); return p


def moustache(head, colour, size=1.0):
    p = K.Part("Moustache", ("plain" if min(colour) > .3 else "body", colour if min(colour) > .3 else W), K.const("Head")); rect = (.1, .3, .35, .5) if min(colour) > .3 else P.HAIR_UV
    for s in (1, -1):
        a, m, b = (head.point(K.sphere_dir(lon * s, lat), .005) for lon, lat in ((.02, -.335), (.18, -.345), (.37, -.330))); K.loft(p, K.capsule_rings(a, m, .0078 * size, .0092 * size, n=7, rings=3) + K.capsule_rings(m, b, .0092 * size, .0035, n=7, rings=3), rect, cap_start=True, cap_end=True)
    return p


# -- things on the head -----------------------------------------------------

def tupi(head, tint=W):
    p = K.Part("Tupi", ("trim", tint), K.const("Head")); K.shell(p, head, lambda lon: .34 + .04 * math.cos(lon), lambda t, lon: lerp(.020, .018, t) + .004 * math.sin(math.pi * t), n_lon=26, rows=5, tilt=math.radians(-14), rim=.008, rect=CROCHET); return p


def wrap(head, tint=W):
    """A gamchha tied round the head, with its knot and two ends behind."""
    p = K.Part("Wrap", ("trim", tint), K.const("Head")); K.shell(p, head, lambda lon: .30 + .10 * math.sin(lon * .5) ** 2 + .03 * math.sin(3 * lon), lambda t, lon: .020 + .014 * abs(math.sin(5.5 * t * math.pi + lon)) * smoothstep(.15, .5, t), n_lon=26, rows=8, tilt=math.radians(-12), rim=.006, rect=GAMCHHA)
    k = head.point(K.sphere_dir(2.7, .10), .022); K.loft(p, K.capsule_rings(k, k + V((.012, .02, -.018)), .022, .017, n=8, rings=3), GAMCHHA, cap_start=True, cap_end=True)
    for dx in (-.022, .020): rows = [[k + V((dx + s * .015 + .004 * i * (1 if dx > 0 else -1), .014 + .004 * i, -.012 - .026 * i)) for s in (-1, 0, 1)] for i in range(5)]; K.loft(p, rows, GAMCHHA, u_wrap=False)
    return p


def mathal(head):
    """The farmer's hat of woven bamboo and leaves."""
    out = []; c = head.c + V((0, .006, 0)); base = c.z + .092
    for name, tint, rows in (("Mathal", (.93, .76, .42), ((.262, .0), (.250, .014), (.185, .046), (.110, .080), (.050, .106), (.012, .118))), ("MathalRim", (.62, .42, .20), ((.262, -.004), (.268, .004), (.256, .015))), ("MathalUnder", (.70, .52, .28), ((.260, .0), (.150, .020), (.02, .03)))):
        p = K.Part(name, ("trim", tint), K.const("Head")); K.loft(p, [K.ring(V((c.x, c.y, base + z)), v(1, 0, 0), v(0, 1, 0), r, r, 22, lambda t: 1 + .012 * math.cos(11 * t)) for r, z in rows], CROCHET); out.append(p)
    return out


def peaked_cap(head, tint, badge=(.95, .80, .35)):
    out = []; c = head.c; b = c.z + .070; p = K.Part("Cap", ("plain", tint), K.const("Head")); K.loft(p, [K.ring(V((0, c.y + .004, b + z)), v(1, 0, 0), v(0, 1, 0), r, r * 1.02, 24) for r, z in ((.158, -.012), (.160, .036), (.188, .082), (.193, .098), (.176, .118), (.09, .130))], (.1, .1, .4, .3), cap_end=True); out.append(p)
    q = K.Part("CapBand", ("plain", (.12, .12, .16)), K.const("Head")); K.loft(q, [K.ring(V((0, c.y + .004, b + z)), v(1, 0, 0), v(0, 1, 0), .1625, .1655, 24) for z in (-.014, .026)], (.1, .1, .2, .2))
    rows = [[V((r * math.sin(a) * 1.0, c.y + .004 - r * math.cos(a) * k, b - .010 - d)) for a in [lerp(-1.05, 1.05, i / 10) for i in range(11)]] for r, k, d in ((.160, 1.0, 0), (.168, 1.16, .012), (.170, 1.30, .028))]; K.loft(q, rows, (.1, .1, .2, .2), u_wrap=False); out.append(q)
    z = K.Part("Badge", ("plain", badge), K.const("Head")); K.loft(z, [K.ring(V((0, c.y - .166 + dy, b + .044)), v(1, 0, 0), v(0, 0, 1), r, r * 1.2, 8) for dy, r in ((.0, .016), (-.010, .014))], (.3, .3, .1, .1), cap_end=True); out.append(z); return out


def topknot_hair(head, colour=W):
    """A woman's hair under the cloth: only the parting shows."""
    p = K.Part("Hair", ("body", colour), K.const("Head"))
    def line(lon): a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi); return lerp(lerp(.60, .30, smoothstep(0, .55, a)), -.10, smoothstep(.55, 1.35, a))
    K.shell(p, head, line, lambda t, lon: .010 - .004 * t - .006 * math.exp(-(math.sin(lon) / .12) ** 2) * (math.cos(lon) > 0), n_lon=36, rows=5, rim=.0005, rect=P.HAIR_UV, lat_top=math.pi / 2 - .08); return p


def head_cloth(arm, head, tint, sheet="veil", drop=.0, border=None):
    """The end of a sari or an orna drawn over the head and shoulders."""
    out = []; hood = K.Part("Hood", (sheet, tint), K.const("Head"))
    def edge(lon):
        a = abs(((lon + math.pi) % (2 * math.pi)) - math.pi)
        for (a0, l0), (a1, l1) in zip(E, E[1:]):
            if a0 <= a <= a1: return lerp(l0, l1, smoothstep(a0, a1, a))
        return E[-1][1]
    E = ((0, .74), (.50, .62), (.95, .15), (1.22, -.50), (1.45, -1.15), (math.pi, -1.38)); rect = G.HJ_HOOD if sheet == "veil" else (.02, .02, .55, .5)
    K.shell(hood, head, edge, lambda t, lon: .015 + .014 * t * t, n_lon=36, rows=8, rim=.006, rect=rect, lat_top=math.pi / 2 - .10); out.append(hood); hw = K.by_axis_weights(arm, ["spine_02", "spine_03", "neck_01", "Head"], blend=.03); d = K.Part("Drape", (sheet, tint), hw)
    rows = [(.850, .122, .070, .122, 0, .030), (.815, .134, .080, .128, .008, .035), (.785, .146, .092, .124, .018, .040), (.755, .160, .104, .118, .030, .050), (.715, .170, .118, .118, .042, .070), (.670 - drop, .172, .126, .120, .050, .100)]; rg = [G.drape_ring(z, rx, rf, rb, n=30, folds=fo, hem_drop=hd) for z, rx, rf, rb, fo, hd in rows]; K.loft(d, rg, G.HJ_DRAPE if sheet == "veil" else (.02, .4, .55, .5)); out.append(d)
    if border:
        z, rx, rf, rb, fo, hd = rows[-1]; q = K.Part("DrapeBorder", ("trim", border), hw); K.loft(q, [G.drape_ring(z + dz, rx + g, rf + g, rb + g, n=30, folds=fo, hem_drop=hd) for dz, g in ((.016, .003), (0, .0032), (-.006, .001))], B.TR_COLLAR); out.append(q)
    return out


# -- clothes ----------------------------------------------------------------

LONG = B.KURTA[:12] + [(.262, .172, .123, .112), (.215, .177, .126, .115)]
HIGH_LUNGI = O.LUNGI[:4] + [(.262, .160, .119, .108), (.250, .160, .119, .108)]
FULL_LUNGI = O.LUNGI[:5] + [(.170, .156, .120, .109), (.112, .158, .122, .111)]
SARI = G.DRESS[:9] + [(.360, .160, .118, .108), (.290, .168, .124, .114), (.210, .176, .132, .122), (.130, .184, .140, .130), (.082, .190, .146, .136)]
MIDI = O.DRESS[:12]
VEST = B.KURTA[1:9]


def stout(rows, k):
    """More belly: k metres in front, half of it at the sides."""
    return [(z, rx + .45 * k * math.exp(-((z - .56) / .09) ** 2), rf + k * math.exp(-((z - .55) / .085) ** 2), rb) for z, rx, rf, rb in rows]


def plain_sleeves(arm, prof, tint, turn=True): return O.sleeves(arm, "Sleeve", prof, ("plain", tint), B.CL_SLEEVE, turn=turn)


def lungi(arm, tint, rows=FULL_LUNGI, knot=True):
    lw = O.skirt_weights(arm, calf_follow=.55 if rows is FULL_LUNGI else .30, hem_z=rows[-1][0]); out = [O.tunic("Lungi", rows, ("trim", tint), CHECK, lw)]
    if knot: p = K.Part("Knot", ("trim", tint), lw); a = V((.0, -.121, .515)); K.loft(p, K.capsule_rings(a, a + V((.004, -.012, -.030)), .019, .012, n=8, rings=3), CHECK, cap_start=True, cap_end=True); out.append(p)
    return out


def shoulder_gamchha(arm, tint, rows):
    """Folded over the left shoulder, hanging in front and behind."""
    gw = K.by_axis_weights(arm, ["spine_01", "spine_02", "spine_03"], blend=.03); p = K.Part("Gamchha", ("trim", tint), gw); x = .070; pts = []
    for t in range(12):
        f = t / 11; z = .775 - .20 * abs(f - .5) * 2 if f != .5 else .775; front = f < .5; rx, rf, rb = O.rows_at(rows, min(z, .752)); d = (rf if front else rb) * math.sqrt(max(0, 1 - (x / max(rx, x + .01)) ** 2)) + .010; y = -d if front else d; k = smoothstep(.36, .5, f) * (1 - smoothstep(.5, .64, f)); y *= 1 - .9 * k; pts.append([V((x + s * .030, y, z + .008 * k + (.004 if s == 0 else 0))) for s in (-1, 0, 1)])
    K.loft(p, pts, GAMCHHA, u_wrap=False); return p


def shawl(arm, tint):
    hw = K.by_axis_weights(arm, ["spine_01", "spine_02", "spine_03", "neck_01"], blend=.04); p = K.Part("Shawl", ("veil", tint), hw); rows = [(.800, .070, .058, .070, 0, .03), (.780, .116, .080, .096, .012, .05), (.755, .150, .102, .108, .026, .06), (.700, .172, .122, .118, .036, .05), (.630, .180, .134, .124, .044, .03), (.560, .182, .138, .126, .050, .00)]
    K.loft(p, [G.drape_ring(z, rx, rf, rb, n=30, folds=fo, hem_drop=hd) for z, rx, rf, rb, fo, hd in rows], G.HJ_DRAPE); return p


def apron(arm, rows, tint, low):
    tw = O.skirt_weights(arm); p = K.Part("Apron", ("plain", tint), tw); zs = (.655, .60, .54, .48, .42, .36, .315); g = [[V((x * w, min(O.front_at(rows, x * w, z) if z > .50 else 0, O.front_at(low, x * w, z) if z < .525 else 0) - .012, z)) for x in (-1, -.6, -.2, .2, .6, 1)] for z, w in zip(zs, (.060, .085, .108, .112, .115, .116, .112))]; K.loft(p, g, (.05, .1, .4, .8), u_wrap=False); return p


def skin_parts(arm, tone, legs="full"):
    s = ("body", tone); out = [P.neck(arm, s)] + P.hands(arm, s) + (P.shins(arm, s, 0.0, .030) if legs == "bare" else P.shins(arm, s)); return out


def person(who, arm):
    """All parts of one person, and the head."""
    d = PEOPLE[who]; tone = SKIN[d.get("skin", "wheat")]; skin = ("body", tone); face = d["face"]; head = head_of(face); woman = face == "woman"; parts = []; grey = d.get("hair", W)
    hp = P.head_parts(arm, head, skin, ("body", W), lashes=woman or d.get("girl", False)); f = hp[1]; sm, bs = f.shape_keys["Smile"], f.verts; k = d.get("smile", .35); bu, sad = f.shape_keys["BrowUp"], f.shape_keys["BrowSad"]; soft = d.get("soft", 0 if face == "child" else .42); f.verts = [a.lerp(b, k) + (u - a) * soft * .5 + (w - a) * soft for a, b, u, w in zip(bs, sm, bu, sad)]; f.shape_keys = {}; f.brow = d.get("brow"); parts += hp; parts += d["wear"](arm, head, tone)
    return parts, head


# -- the people -------------------------------------------------------------

def bare_feet(arm, tone): return P.feet(arm, ("body", tone))
def sandals(arm, tone): return P.feet(arm, ("body", tone)) + P.sandals(arm, ("body", W), ("body", W))
def shoes(arm, tint=(.20, .15, .13)): return O.shoes(arm, ("plain", tint), (.1, .1, .3, .3))
def neckband(arm, tint, low=.020, r0=.058): return O.collar_band("Neckband", ("plain", tint), (.1, .3, .4, .3), K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=.02), low_front=low, r0=r0)


def panjabi(arm, tint, rows=LONG, trim=W, cotton=W, buttons=3):
    tw = O.skirt_weights(arm); out = [O.tunic("Panjabi", rows, ("plain", tint), O.CL_BODY, tw), O.band("HemBand", rows, rows[-1][0] + .026, rows[-1][0], ("trim", trim), B.TR_HEM, tw, turn=True)] if trim else [O.tunic("Panjabi", rows, ("plain", tint), O.CL_BODY, tw)]
    out += O.placket("Placket", rows, ("trim", trim) if trim else ("plain", tuple(c * .93 for c in tint)), B.TR_PLACKET if trim else (.1, .3, .1, .3), tw, n_buttons=0); out += plain_sleeves(arm, O.LONG_SLEEVE, tint, False) + (O.sleeves(arm, "Cuff", O.CUFF, ("trim", trim), B.TR_CUFF) if trim else [])
    out.append(O.collar_band("Collar", ("trim", trim) if trim else ("plain", tint), B.TR_COLLAR if trim else (.1, .3, .4, .3), K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=.02))); return out + O.legs(arm, "Pajama", O.PAJAMA, ("trim", cotton), COTTON)


def bare_arms(arm, tone, start=.080):
    """The whole arm, so that nothing is hollow behind a short sleeve."""
    out = []
    for side, sx in (("l", 1), ("r", -1)): p = K.Part("Arm_" + side, ("body", tone), O.sleeve_weights(arm, side)); sh = K.joint(arm, "upperarm_" + side); K.loft(p, K.capsule_rings(V((sx * start, sh.y, sh.z - .002)), V((sx * .352, sh.y, sh.z - .002)), .036, .026, n=10, rings=5), P.SKIN_BODY, cap_start=True, cap_end=True); out.append(p)
    return out


def chest(arm, tone):
    """Skin from the neck to the chest under an open vest."""
    p = K.Part("Chest", ("body", tone), O.skirt_weights(arm)); K.loft(p, [B.body_ring(z, rx - .004, rf - .004, rb - .004) for z, rx, rf, rb in B.KURTA[:5]], P.SKIN_BODY); return p


def fotua(arm, tint, rows=O.FOTUA, sleeve=O.SHORT_SLEEVE, tone=W, dark=.86):
    tw = O.skirt_weights(arm); return [O.tunic("Fotua", rows, ("plain", tint), O.CL_BODY, tw), neckband(arm, tuple(c * dark for c in tint), .026, .060)] + O.placket("Placket", rows, ("plain", tuple(c * dark for c in tint)), (.1, .3, .1, .3), tw, length=.11, n_buttons=0) + plain_sleeves(arm, sleeve, tint) + bare_arms(arm, tone)


def vest(arm, tint, tone):
    """A sleeveless cotton vest: bare arms."""
    tw = O.skirt_weights(arm); return [chest(arm, tone), O.tunic("Vest", VEST[1:] + [(.450, .124, .094, .078)], ("plain", tint), O.CL_BODY, tw), neckband(arm, tint, .034, .064)] + O.sleeves(arm, "Edge", ((.088, .047), (.108, .049), (.112, .044)), ("plain", tint), B.CL_SLEEVE) + bare_arms(arm, tone, .062)


def sari(arm, head, tone, cloth, border, blouse, print_="print"):
    dw = O.skirt_weights(arm, calf_follow=.45, hem_z=SARI[-1][0], follow=.62, split=.12); out = [O.tunic("Sari", SARI, (print_, cloth), O.CL_BODY, dw), O.band("Border", SARI, SARI[-1][0] + .034, SARI[-1][0] + .002, ("trim", border), B.TR_HEM, dw, turn=True)]
    out += plain_sleeves(arm, O.SHORT_SLEEVE[:-1] + ((.215, .046),), blouse) + bare_arms(arm, tone); p = K.Part("Sash", (print_, cloth), O.skirt_weights(arm)); g = []   # the end of the sari, from the right hip up over the left shoulder
    for i in range(9): t = i / 8; x = lerp(-.105, .085, t); z = lerp(.500, .752, t); y = O.front_at(SARI, x, z) - .009; g.append([V((x - .030 * (1 - .4 * t), O.front_at(SARI, x - .030 * (1 - .4 * t), z + .035) - .007, z + .035)), V((x, y, z)), V((x + .030 * (1 - .4 * t), O.front_at(SARI, x + .030 * (1 - .4 * t), z - .035) - .007, z - .035))])
    K.loft(p, g, (.05, .05, .4, .5), u_wrap=False); return out + [p] + head_cloth(arm, head, cloth, print_, border=border) + [topknot_hair(head)] + sandals(arm, tone)


def kameez(arm, head, tone, cloth, orna, salwar=W, hood=True):
    dw = O.skirt_weights(arm, calf_follow=.25, hem_z=MIDI[-1][0], follow=.94, split=.10); return [O.tunic("Kameez", MIDI, ("print", cloth), O.CL_BODY, dw), O.band("HemBand", MIDI, MIDI[-1][0] + .030, MIDI[-1][0], ("trim", W), B.TR_HEM, dw, turn=True)] + O.sleeves(arm, "Sleeve", O.GIRL_SLEEVE, ("print", cloth), O.CL_SLEEVE) + O.sleeves(arm, "Cuff", O.CUFF, ("trim", W), B.TR_CUFF) + O.legs(arm, "Salwar", O.SALWAR, ("trim", salwar), COTTON) + (O.hijab(arm, head, ("veil", orna), None) if hood else head_cloth(arm, head, orna) + [topknot_hair(head)]) + shoes(arm, (.55, .24, .26))


def farmer(arm, head, tone): return vest(arm, (.97, .96, .92), tone) + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("body", W)), moustache(head, BLACK, .9)] + mathal(head) + lungi(arm, (.62, .82, .74), HIGH_LUNGI) + [shoulder_gamchha(arm, W, VEST)] + bare_feet(arm, tone)
def boatman(arm, head, tone): return fotua(arm, (.98, .93, .80), tone=tone) + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), wrap(head), moustache(head, BLACK, 1.1), beard(head, .0, BLACK, .45)] + lungi(arm, (.62, .74, 1.0)) + bare_feet(arm, tone)
def fisherman(arm, head, tone): return vest(arm, (.52, .74, .86), tone) + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), O.boy_hair_full(head, ("body", W)), beard(head, .012, BLACK, .7), moustache(head, BLACK)] + lungi(arm, (.96, .80, .58), HIGH_LUNGI) + [shoulder_gamchha(arm, (1, .86, .60), VEST)] + bare_feet(arm, tone)
def imam(arm, head, tone): return panjabi(arm, (.99, .99, .97), trim=None) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("body", W)), tupi(head), beard(head, .085, BLACK), moustache(head, BLACK, .7)] + sandals(arm, tone)
def mother(arm, head, tone): return kameez(arm, head, tone, (.62, .84, .74), (.98, .80, .52), (.96, .94, .90), hood=False) + skin_parts(arm, tone)
def shopkeeper(arm, head, tone): r = stout(O.FOTUA, .034); return fotua(arm, (.80, .90, .98), r, tone=tone) + [apron(arm, r, (.80, .36, .26), stout(FULL_LUNGI, .020))] + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), O.boy_hair_full(head, ("body", W)), moustache(head, BLACK, 1.25)] + lungi(arm, (.90, .74, .74), stout(FULL_LUNGI, .020), False) + sandals(arm, tone)
def tea_seller(arm, head, tone): return fotua(arm, (.95, .72, .38), tone=tone) + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), O.boy_hair_full(head, ("body", W)), beard(head, .008, BLACK, .6), moustache(head, BLACK), shoulder_gamchha(arm, W, O.FOTUA)] + lungi(arm, (.70, .86, .98)) + sandals(arm, tone)
def tea_worker(arm, head, tone): return sari(arm, head, tone, (.94, .46, .40), (1, .92, .66), (.98, .80, .36)) + skin_parts(arm, tone)
def fruit_seller(arm, head, tone): return fotua(arm, (.62, .82, .52), tone=tone) + skin_parts(arm, tone, "bare") + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("body", W)), tupi(head, (.98, .97, .92)), beard(head, .035, BLACK, .9), moustache(head, BLACK, .8)] + lungi(arm, (1, .78, .62)) + sandals(arm, tone)
def elder(arm, head, tone): return panjabi(arm, (.93, .90, .82), trim=None, cotton=(.96, .94, .90)) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), white_hair(head), tupi(head), beard(head, .075, GREY), moustache(head, GREY, 1.1), shawl(arm, (.66, .48, .36))] + sandals(arm, tone)


def white_hair(head):
    p = O.boy_hair(head, ("plain", GREY)); return p


def master(arm, head, tone):
    navy = (.24, .32, .50); tw = O.skirt_weights(arm); rows = B.KURTA[:8] + [(.490, .140, .110, .089), (.455, .143, .111, .091)]; out = [O.tunic("Coat", rows, ("plain", navy), O.CL_BODY, tw)] + plain_sleeves(arm, O.LONG_SLEEVE, navy, False) + O.sleeves(arm, "Cuff", O.CUFF, ("plain", (.92, .76, .34)), (.1, .3, .3, .1))
    out += O.placket("Front", rows, ("plain", tuple(c * .8 for c in navy)), (.1, .3, .1, .3), tw, length=.27, n_buttons=5, btn_rect=(.1, .3, .1, .1)); [setattr(p, "material", ("plain", (.95, .80, .36))) for p in out if p.name.endswith("Buttons")]
    collar = O.collar_band("Collar", ("plain", navy), (.1, .3, .4, .3), K.by_axis_weights(arm, ["spine_03", "neck_01"], blend=.02)); belt = O.band("Belt", rows, .534, .508, ("plain", (.14, .11, .10)), (.1, .3, .4, .1), tw, grow=.003); epaul = []
    for s in (1, -1): p = K.Part("Epaulette", ("plain", (.92, .76, .34)), K.chain_weights(arm, ["clavicle_" + "lr"[s < 0], "upperarm_" + "lr"[s < 0]], .02)); K.loft(p, [[V((s * x, y, .762 - .16 * (x - .07) + .004)) for y in (-.014, .014)] for x in (.068, .085, .105, .120)], (.1, .3, .1, .1), u_wrap=False); epaul.append(p)
    return out + [collar, belt] + epaul + O.legs(arm, "Trousers", O.PANTS, ("plain", tuple(c * .92 for c in navy)), O.CL_BODY) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("body", W)), moustache(head, (.62, .60, .58), 1.2)] + peaked_cap(head, navy) + shoes(arm)


def visitor_man(arm, head, tone): return panjabi(arm, (.40, .56, .80), B.KURTA) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), O.boy_hair_full(head, ("body", W)), beard(head, .0, BLACK, .4), moustache(head, BLACK, .7)] + sandals(arm, tone)
def visitor_woman(arm, head, tone): return kameez(arm, head, tone, (.80, .52, .78), (.98, .84, .92), (.96, .94, .96)) + skin_parts(arm, tone)


def student_boy(arm, head, tone, t=(.98, .98, .95)): return panjabi(arm, t, B.KURTA) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("body", W)), tupi(head)] + sandals(arm, tone)


def student_girl(arm, head, tone, t=(.42, .66, .62), veil=(.99, .99, .97)):
    dw = O.skirt_weights(arm, calf_follow=.25, hem_z=O.SCHOOL_TUNIC[-1][0]); r = O.DRESS; return [O.tunic("Dress", r, ("plain", t), O.CL_BODY, O.skirt_weights(arm, calf_follow=.25, hem_z=r[-1][0], follow=.75, split=.10))] + O.sleeves(arm, "Sleeve", O.GIRL_SLEEVE, ("plain", t), O.CL_SLEEVE) + O.legs(arm, "Salwar", O.SALWAR, ("trim", W), COTTON) + O.hijab(arm, head, ("veil", veil), None) + shoes(arm, (.22, .18, .18)) + skin_parts(arm, tone)


def visitor_child(arm, head, tone): f = (.98, .62, .36); fw = O.skirt_weights(arm, calf_follow=.12, hem_z=O.FROCK[-1][0], follow=.75, split=.10); return O.girl_hair(arm, head, ("body", W), ("plain", (.90, .24, .26)), (.6, .3, .2, .2)) + [O.tunic("Frock", O.FROCK, ("print", f), O.CL_BODY, fw), O.orna(arm, ("veil", (1, .90, .62)))] + O.sleeves(arm, "Puff", O.PUFF_SLEEVE, ("print", f), O.CL_SLEEVE, turn=True) + O.sleeves(arm, "Inner", O.INNER_SLEEVE, ("trim", W), COTTON) + O.legs(arm, "Leggings", O.LEGGINGS, ("trim", W), COTTON) + shoes(arm, (.80, .28, .32)) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone))]


def turban(head, tint):
    """A thick cloth wound round the head in soft rolls, plain."""
    p = K.Part("Turban", ("plain", tint), K.const("Head")); K.shell(p, head, lambda lon: .26 + .05 * math.cos(lon), lambda t, lon: .030 + .030 * math.sin(math.pi * min(1, t * 1.1)) + .009 * abs(math.sin(3.2 * math.pi * t + lon * 1.0)), n_lon=26, rows=10, tilt=math.radians(-10), rim=.010, rect=(.1, .3, .3, .3)); return p


# The people of the town of books (stage 2). None of them is anybody from history.
def book_elder(arm, head, tone, vest_=(.46, .28, .20), robe=(.97, .93, .84), cloth=(.99, .97, .92), hair=GREY, long=.085):
    r = B.KURTA; tw = O.skirt_weights(arm); coat = [(z, x + .010, a + .010, b + .012) for z, x, a, b in r[:8]]
    return panjabi(arm, robe, trim=None, cotton=(.96, .94, .90)) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), O.boy_hair(head, ("plain", hair) if min(hair) > .3 else ("body", W)), turban(head, cloth), beard(head, long, hair), moustache(head, hair, 1.0)] + [apron(arm, stout(O.FOTUA, .012), vest_, stout(FULL_LUNGI, .012))] + sandals(arm, tone)


def craftsman(arm, head, tone): return book_elder(arm, head, tone, (.52, .36, .24), (.94, .88, .74), (.98, .95, .88), BLACK, .012)
def scribe(arm, head, tone): return book_elder(arm, head, tone, (.20, .34, .52), (.98, .95, .88), (.99, .98, .95), GREY, .10)


def hakim(arm, head, tone):
    """Hakim Chacha of stage 3, an old boat builder (made up): the game's own old man with his cap, in a brown leather apron."""
    rows = low = stout(LONG, .016)
    return panjabi(arm, (.97, .94, .86), trim=None, cotton=(.96, .94, .90)) + skin_parts(arm, tone) + [P.ears(arm, head, ("body", tone)), white_hair(head), tupi(head), beard(head, .06, GREY, 1.1), moustache(head, GREY, 1.15), apron(arm, rows, (.52, .32, .19), low)] + sandals(arm, tone)


# hold: [(tool, bone)] ; size: height factor; girth: (width, depth) of the body, limbs
PEOPLE = {
    "farmer": dict(face="man", skin="dark", wear=farmer, hold=[("sickle", "tool_r")], girth=(1.32, 1.24, 1.30), size=1.0),
    "boatman": dict(face="man", skin="dark", wear=boatman, hold=[("oar", "tool_r")], girth=(1.32, 1.28, 1.34), size=1.02),
    "fisherman": dict(face="man", skin="dark", wear=fisherman, hold=[("net", "net")], girth=(1.38, 1.30, 1.36), size=1.0),
    "imam": dict(face="man", skin="wheat", wear=imam, hold=[("book_open", "tool_l")], girth=(1.34, 1.36, 1.30), size=1.03, smile=.45),
    "mother": dict(face="woman", skin="wheat", wear=mother, hold=[], girth=(1.18, 1.22, 1.18), size=.95, smile=.5),
    "shopkeeper": dict(face="man", skin="brown", wear=shopkeeper, hold=[("bag", "hang_r")], girth=(1.40, 1.36, 1.36), size=.98, smile=.6),
    "tea_seller": dict(face="man", skin="brown", wear=tea_seller, hold=[("kettle", "hang_r"), ("cup", "hang_l")], girth=(1.30, 1.24, 1.28), size=.99, smile=.5),
    "tea_worker": dict(face="woman", skin="dark", wear=tea_worker, hold=[("back_basket", "spine_03")], girth=(1.18, 1.20, 1.18), size=.94, smile=.45),
    "fruit_seller": dict(face="man", skin="brown", wear=fruit_seller, hold=[("fruit_basket", "hang_l")], girth=(1.32, 1.28, 1.30), size=.99, smile=.55),
    "elder": dict(face="old", skin="brown", wear=elder, hold=[("stick", "hang_r")], girth=(1.24, 1.24, 1.18), size=.96, brow=GREY, smile=.45),
    "station_master": dict(face="man", skin="wheat", wear=master, hold=[("flag", "hang_r")], girth=(1.36, 1.38, 1.34), size=1.03),
    "book_elder": dict(face="old", skin="wheat", wear=book_elder, hold=[], girth=(1.34, 1.36, 1.30), size=1.0, brow=GREY, smile=.7),
    "craftsman": dict(face="man", skin="brown", wear=craftsman, hold=[], girth=(1.36, 1.32, 1.36), size=1.0, smile=.6),
    "scribe": dict(face="old", skin="fair", wear=scribe, hold=[], girth=(1.24, 1.26, 1.20), size=.97, brow=GREY, smile=.5),
    "hakim": dict(face="old", skin="wheat", wear=hakim, hold=[], girth=(1.38, 1.36, 1.34), size=1.0, brow=GREY, smile=.75),
    "visitor_man": dict(face="man", skin="wheat", wear=visitor_man, hold=[], girth=(1.32, 1.28, 1.30), size=1.01, smile=.5),
    "visitor_woman": dict(face="woman", skin="fair", wear=visitor_woman, hold=[], girth=(1.18, 1.22, 1.18), size=.95, smile=.5),
    "student_boy": dict(face="child", skin="wheat", wear=student_boy, hold=[("book", "tool_l")], size=1.0, smile=.4),
    "student_girl": dict(face="child", skin="fair", wear=student_girl, hold=[("book", "tool_l")], size=.98, girl=True, smile=.4),
    # Rayhan of the tree village (stage 3): the game's own boy in a light green dress, no book in his hand.
    "rayhan": dict(face="child", skin="wheat", wear=lambda a, h, t: student_boy(a, h, t, (.66, .86, .72)), hold=[], size=1.02, smile=.6),
    "visitor_child": dict(face="child", skin="wheat", wear=visitor_child, hold=[("balloon", "hang_r")], size=.88, girl=True, smile=.6),
    # Always on the carpet of the maktab: their clothes lie in the lap (maktab_moves.lap).
    "maktab_imam": dict(face="man", skin="fair", wear=imam, hold=[], girth=(1.34, 1.36, 1.30), size=1.03, smile=.95, soft=.12, sits=True),
    "maktab_boy": dict(face="child", skin="wheat", wear=student_boy, hold=[], size=1.0, smile=.4, sits=True),
    "maktab_boy_b": dict(face="child", skin="brown", wear=lambda a, h, t: student_boy(a, h, t, (.62, .80, .92)), hold=[], size=.97, smile=.5, sits=True),
    "maktab_girl": dict(face="child", skin="fair", wear=student_girl, hold=[], size=.98, girl=True, smile=.4, sits=True),
    "maktab_girl_b": dict(face="child", skin="wheat", wear=lambda a, h, t: student_girl(a, h, t, (.94, .56, .50), (1, .93, .78)), hold=[], size=.96, girl=True, smile=.5, sits=True),
}
