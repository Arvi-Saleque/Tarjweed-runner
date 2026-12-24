"""Paints the nature textures (plain Python: python tools/blender/nature/paint.py).

T_Nature.png  1024, RGBA: leaves, fronds, blossoms, grasses, bark, rock. One
              texture for every plant. Leaves, ferns, flowers, bark and rock
              come from Quaternius' "Stylized Nature MegaKit" (CC0), cut out
              and laid together again as mango, jackfruit, bamboo ... sprays.
T_Ground.png  512, tiles: R grass blades, G trodden earth (ambientCG
              Ground054 and Ground103, CC0), B soft noise.
T_Clouds.png  four soft clouds.
T_HomeMap.png Home seen from above (home_plan.py): R earth, G wet sand,
              B soft shadow, A depth of the water.
atlas.json    where each picture sits in T_Nature.
"""
import json, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageChops
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
OUT = os.path.join(ROOT, "assets", "premium", "nature"); DL = os.path.join(ROOT, "art_source", "nature", "downloads"); MK = os.path.join(DL, "stylized_megakit", "Textures")
S = 4                                                                       # painted four times larger
RECT = dict(mango=(0, 0, 256, 256), jack=(256, 0, 256, 256), bush=(512, 0, 256, 256), flame=(768, 0, 256, 256), coconut=(0, 256, 512, 128), banana=(0, 384, 512, 128), fan=(512, 256, 256, 256), bamboo=(768, 256, 256, 256),
            rice=(0, 512, 256, 128), rice_gold=(0, 640, 256, 128), reed=(256, 512, 128, 256), kash=(384, 512, 128, 256), taro=(512, 512, 128, 128), fern=(640, 512, 128, 256), lily=(512, 640, 128, 128),
            hibiscus=(768, 512, 128, 128), pink=(896, 512, 128, 128), yellow=(768, 640, 128, 128), purple=(896, 640, 128, 128), bark=(0, 768, 256, 256), palmbark=(256, 768, 128, 256), culm=(384, 768, 64, 256), white=(448, 768, 64, 64), petal=(448, 832, 64, 128),
            rock=(512, 768, 256, 256), treeline=(768, 768, 256, 128), core=(768, 896, 256, 128))
rng = np.random.default_rng(7)
mix = lambda a, b, t: tuple(x + (y - x) * t for x, y in zip(a, b))
rgb = lambda c, k=1.0: tuple(int(max(0, min(255, x * 255 * k))) for x in c)


def leaf(d, x, y, a, l, w, col, bend=0.0, rib=True, tip=0.55):
    """One leaf from its stalk at (x, y) along angle a: two halves, a midrib, a lit edge."""
    n = 9; mid, L, R = [], [], []; px, py, an = x, y, a
    for i in range(n + 1):
        t = i / n; ww = w * math.sin(math.pi * min(1, t ** tip)) ** 0.85 * (0.98 if t < 1 else 0) + (0.02 * w if t < 1 else 0); nx, ny = -math.sin(an), math.cos(an); mid.append((px, py)); L.append((px + nx * ww, py + ny * ww)); R.append((px - nx * ww, py - ny * ww)); an += bend / n; px += math.cos(an) * l / n; py += math.sin(an) * l / n
    up = math.cos(a) > 0; d.polygon(L + mid[::-1], fill=rgb(col, 0.86 if up else 1.06) + (255,)); d.polygon(R + mid[::-1], fill=rgb(col, 1.06 if up else 0.86) + (255,))
    if rib: d.line(mid[:-1], fill=rgb(mix(col, (0.95, 1.0, 0.6), 0.45)) + (255,), width=max(1, int(w * 0.11)))


def canvas(name): x, y, w, h = RECT[name]; im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0)); return im, ImageDraw.Draw(im), w * S, h * S


def spray(name, n, l, w, dark, light, reach=0.40, droop=0.0, flowers=None, seed=1):
    """A ragged round clump of leaves: dark ones behind, light ones in front."""
    im, d, W, H = canvas(name); r = np.random.default_rng(seed)
    for i in range(n):
        t = i / n; ang = i * 2.39996 + r.uniform(-.35, .35); rad = W * reach * (1 - t) ** 0.62 * r.uniform(0.82, 1.0); x, y = W / 2 + math.cos(ang) * rad, H / 2 + math.sin(ang) * rad
        out = ang + r.uniform(-.5, .5); out = math.atan2(math.sin(out) + droop, math.cos(out)); ll = W * l * r.uniform(0.8, 1.1); c = mix(dark, light, min(1, max(0, t * 0.75 + 0.25 * (1 - y / H) + r.uniform(-.1, .12)))); leaf(d, x - math.cos(out) * ll * 0.45, y - math.sin(out) * ll * 0.45, out, ll, ll * w * 0.5, c, r.uniform(-.35, .35))
        if flowers and i > n * 0.25 and r.random() < flowers[0]: k = W * flowers[1] * r.uniform(.8, 1.2); im.alpha_composite(flowers[2].resize((int(k), int(k)), 1).rotate(r.uniform(0, 360)), (int(max(0, min(W - k, x - k / 2))), int(max(0, min(H - k, y - k / 2)))))
    return im


def pick(file, box):
    a = Image.open(os.path.join(MK, file)).convert("RGBA"); W, H = a.size; a = a.crop(tuple(int(v * s) for v, s in zip(box, (W, H, W, H)))); return a.crop(a.getchannel("A").point(lambda v: 255 * (v > 40)).getbbox())


def alone(im):
    """Only the flower in the middle, not the corners of its neighbours."""
    m = Image.new("L", im.size, 0); w, h = im.size; k = min(w, h) * .505; ImageDraw.Draw(m).ellipse((w / 2 - k, h / 2 - k, w / 2 + k, h / 2 + k), fill=255); im = im.copy(); im.putalpha(ImageChops.multiply(im.getchannel("A"), m)); return im


def fit(im, name, pad=4):
    _, _, w, h = RECT[name]; W, H = w * S, h * S; o = Image.new("RGBA", (W, H), (0, 0, 0, 0)); k = min((W - 2 * pad * S) / im.width, (H - 2 * pad * S) / im.height); im = im.resize((int(im.width * k), int(im.height * k)), 1); o.alpha_composite(im, ((W - im.width) // 2, (H - im.height) // 2)); return o


def tone(im, k=1.0, sat=1.0, tint=(1, 1, 1)):
    a = np.asarray(im).astype(float); g = a[..., :3].mean(2, keepdims=True); a[..., :3] = np.clip((g + (a[..., :3] - g) * sat) * k * np.array(tint), 0, 255); return Image.fromarray(a.astype(np.uint8), im.mode)


def frond(name, blades, dark, light, droop):
    """A coconut leaf, stalk at the left: slim blades off a yellow rib."""
    im, d, W, H = canvas(name); r = np.random.default_rng(3)
    for s in (-1, 1):
        for i in range(blades):
            t = (i + 0.3) / blades; l = H * 0.50 * math.sin(math.pi * (0.16 + 0.80 * t)) ** 0.7; leaf(d, W * (0.03 + 0.90 * t), H / 2, s * (1.02 - 0.55 * t) + r.uniform(-.05, .05), l * 1.12, W * 0.0085, mix(dark, light, 0.25 + 0.5 * t + r.uniform(-.15, .25)), s * droop, False, 0.45)
    d.polygon([(0, H / 2 - 7 * S / 4), (W * 0.97, H / 2 - 1), (W * 0.97, H / 2 + 1), (0, H / 2 + 7 * S / 4)], fill=rgb((0.72, 0.74, 0.30)) + (255,)); return im


def banana():
    im, d, W, H = canvas("banana"); r = np.random.default_rng(5); top, bot = [], []; n = 60
    for i in range(n + 1):
        t = i / n; w = H * 0.46 * math.sin(math.pi * (0.05 + 0.92 * t) ** 0.72) ** 0.55; x = W * (0.02 + 0.96 * t); top.append((x, H / 2 - w * r.uniform(0.95, 1))); bot.append((x, H / 2 + w * r.uniform(0.95, 1)))
    d.polygon(top + [(W * .98, H / 2), (W * .02, H / 2)], fill=rgb((0.50, 0.80, 0.26)) + (255,)); d.polygon(bot + [(W * .98, H / 2), (W * .02, H / 2)], fill=rgb((0.40, 0.70, 0.20)) + (255,))
    for i in range(2, 46):                                                     # side veins, and the splits the wind tears
        t = i / 47
        for s in (-1, 1): x = W * (0.02 + 0.94 * t); d.line([(x, H / 2), (x + W * 0.045, H / 2 + s * H * 0.46)], fill=rgb((0.62, 0.88, 0.34) if i % 2 else (0.36, 0.64, 0.18)) + (255,), width=S)
    for t, s in ((0.30, 1), (0.47, -1), (0.63, 1), (0.75, -1), (0.86, 1)): x = W * t; d.polygon([(x + W * 0.012, H / 2 + s * H * 0.10), (x + W * 0.030, H / 2 + s * H * 0.52), (x + W * 0.062, H / 2 + s * H * 0.52)], fill=(0, 0, 0, 0))
    d.polygon([(0, H / 2 - 2.6 * S), (W * 0.97, H / 2 - 1), (W * 0.97, H / 2 + 1), (0, H / 2 + 2.6 * S)], fill=rgb((0.82, 0.92, 0.50)) + (255,)); return im


def fan():
    """Palmyra (taal): a stiff round fan, stalk at the bottom middle."""
    im, d, W, H = canvas("fan"); n = 26; c = (W / 2, H * 0.60)
    for i in range(n):
        a = math.pi * (-1.18 + 1.36 * i / (n - 1)); l = H * (0.56 if 3 < i < n - 4 else 0.44); leaf(d, c[0], c[1], a, l, W * 0.034, mix((0.24, 0.48, 0.16), (0.48, 0.74, 0.28), (i % 2) * .5 + .25), 0, True, 0.7)
    d.polygon([(W / 2 - 3 * S, H), (W / 2 + 3 * S, H), (W / 2 + S, c[1]), (W / 2 - S, c[1])], fill=rgb((0.60, 0.68, 0.30)) + (255,)); return im


def bamboo():
    im, d, W, H = canvas("bamboo"); r = np.random.default_rng(11)
    for k in range(9):                                                         # twigs from the bottom middle, slim leaves hanging off
        a = -math.pi / 2 + (k - 4) * 0.30 + r.uniform(-.06, .06); x, y = W / 2, H * 0.96; L = H * r.uniform(.72, .90) * (1 - abs(k - 4) * 0.04)
        for i in range(13):
            t = (i + 2) / 15; px, py = x + math.cos(a) * L * t, y + math.sin(a) * L * t + H * 0.10 * t * t
            for s in (-1, 1): leaf(d, px, py, a + s * r.uniform(.4, .85), W * 0.155 * r.uniform(.8, 1.1), W * 0.013, mix((0.34, 0.56, 0.16), (0.74, 0.88, 0.38), r.uniform(0, 1) * .6 + .4 * t), s * .3, False)
    return im


def blades(name, n, cols, ear=None, seed=2, lean=0.32, wide=0.010, top=0.98):
    """Grass seen from the side; it repeats left to right."""
    im, d, W, H = canvas(name); r = np.random.default_rng(seed); tile = Image.new("RGBA", (W * 3, H), (0, 0, 0, 0)); d = ImageDraw.Draw(tile)
    for i in range(n):
        x = W * ((i * 0.618) % 1.0); l = H * r.uniform(.62, top); a = -math.pi / 2 + r.uniform(-lean, lean); b = r.uniform(-.5, .5); c = mix(cols[0], cols[1], r.uniform(0, 1))
        for o in (0, W, 2 * W): leaf(d, x + o, H * 1.02, a, l, H * wide * 2, c, b, False, 0.32)
        if ear and i % 2 == 0:
            for o in (0, W, 2 * W):
                ex, ey = x + o + math.cos(a + b * .5) * l * 0.93, H * 1.02 + math.sin(a + b * .5) * l * 0.93
                for k in range(8): q = k / 7; d.ellipse((ex + (b * 2) * q * H * 0.10 - 2.2 * S, ey + q * H * 0.20 - 1.4 * S, ex + (b * 2) * q * H * 0.10 + 2.2 * S, ey + q * H * 0.20 + 2.6 * S), fill=rgb(mix(ear, (1, .95, .6), r.uniform(0, .5))) + (255,))
    return tile.crop((W, 0, 2 * W, H))


def reed(kash):
    im, d, W, H = canvas("kash" if kash else "reed"); r = np.random.default_rng(8)
    for i in range(15 if not kash else 13): leaf(d, W * r.uniform(.36, .64), H * 1.01, -math.pi / 2 + r.uniform(-.42, .42), H * r.uniform(.45, .82), W * .020, mix((0.30, 0.52, 0.18), (0.62, 0.78, 0.30), r.random()), r.uniform(-.6, .6), False, .32)
    for i in range(4):
        x = W * (.24 + .17 * i); y = H * (.10 + .10 * (i % 2)); d.line([(W * .5 + (x - W * .5) * .3, H), (x, y)], fill=rgb((0.60, 0.66, 0.30)) + (255,), width=int(1.2 * S))
        if kash:
            for k in range(26): t = k / 25; leaf(d, x + (t - .5) * W * .02, y + t * H * .28, -math.pi / 2 + (1 if k % 2 else -1) * (.25 + .35 * t) , H * .095, W * .020, mix((0.90, 0.88, 0.82), (1, 1, 1), r.random()), 0, False)
        else: d.rounded_rectangle((x - W * .030, y, x + W * .030, y + H * .17), W * .03, fill=rgb((0.48, 0.28, 0.14)) + (255,)); d.rounded_rectangle((x - W * .020, y + H * .01, x - W * .002, y + H * .16), W * .01, fill=rgb((0.64, 0.42, 0.24)) + (255,))
    return im


def lily():
    im, d, W, H = canvas("lily"); c = W / 2; R = W * .47; d.pieslice((c - R, c - R, c + R, c + R), 285, 255 + 360, fill=rgb((0.30, 0.60, 0.26)) + (255,)); d.pieslice((c - R * .90, c - R * .90, c + R * .90, c + R * .90), 287, 253 + 360, fill=rgb((0.42, 0.72, 0.30)) + (255,))
    for i in range(12): a = math.radians(300 + i * 27.5); d.line([(c, c), (c + math.cos(a) * R * .88, c + math.sin(a) * R * .88)], fill=rgb((0.58, 0.82, 0.40)) + (255,), width=S)
    return im


def treeline():
    """Far trees in one band, for the horizon."""
    im, d, W, H = canvas("treeline"); r = np.random.default_rng(21)
    for i in range(260):
        t = i / 260; x = r.uniform(0, W); h = H * (.56 + .14 * math.sin(x / W * 12.57 + 1) + .09 * math.sin(x / W * 31.4)); y = H - h * (1 - t * .75) * r.uniform(.85, 1.1); R = W * r.uniform(.022, .040); c = mix((0.34, 0.54, 0.34), (0.56, 0.74, 0.44), t * .7 + r.uniform(0, .3))
        for o in (-W, 0, W): d.ellipse((x + o - R, y - R, x + o + R, y + R), fill=rgb(c) + (255,))
    d.rectangle((0, H * .82, W, H), fill=rgb((0.42, 0.62, 0.36)) + (255,))
    for x0, h in ((.14, .92), (.46, .98), (.80, .88)):                         # palms stand out of it
        x = W * x0; y = H * (1 - h); d.line([(x + W * .012, H * .8), (x, y + H * .06)], fill=rgb((0.46, 0.48, 0.36)) + (255,), width=6 * S)
        for k in range(9): a = math.pi * (-1.12 + 1.24 * k / 8); leaf(d, x, y + H * .06, a, W * .062, W * .009, mix((0.36, 0.58, 0.32), (0.56, 0.76, 0.42), k % 2), .8 if math.cos(a) > 0 else -.8, False)
    return im


def core():
    im, d, W, H = canvas("core"); r = np.random.default_rng(31); im.paste(rgb((0.34, 0.55, 0.18)) + (255,), (0, 0, W, H))
    for i in range(520):
        x, y = r.uniform(0, W), r.uniform(0, H); a = r.uniform(0, 6.28); c = mix((0.30, 0.52, 0.16), (0.66, 0.86, 0.34), i / 520 * .8 + r.uniform(0, .2))
        for ox in (-W, 0, W):
            for oy in (-H, 0, H): leaf(d, x + ox, y + oy, a, W * .075, W * .016, c, .2, False)
    return im


def nature():
    os.makedirs(OUT, exist_ok=True); at = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0)); bl = [alone(pick("Flowers.png", b)) for b in ((0, .565, .44, 1), (.335, .335, .70, .70), (.645, .585, 1, 1), (.555, 0, 1, .455))]; red = tone(bl[0], 1.0, 1.05)
    flame = tone(bl[0], 1.12, 1.0, (1.0, 1.10, 0.9))
    P = dict(mango=spray("mango", 120, .30, .27, (0.24, 0.42, 0.13), (0.62, 0.82, 0.30), .37, .35, seed=1), jack=spray("jack", 105, .24, .52, (0.22, 0.40, 0.13), (0.56, 0.80, 0.28), .38, .1, seed=2), bush=spray("bush", 130, .19, .55, (0.30, 0.50, 0.15), (0.72, 0.90, 0.36), .40, 0, seed=3),
             flame=spray("flame", 120, .15, .40, (0.34, 0.50, 0.16), (0.60, 0.76, 0.28), .40, 0, (0.62, .20, flame), seed=4), coconut=frond("coconut", 46, (0.30, 0.52, 0.15), (0.72, 0.88, 0.34), .35), banana=banana(), fan=fan(), bamboo=bamboo(),
             rice=blades("rice", 120, ((0.34, 0.62, 0.16), (0.74, 0.92, 0.36)), None, 2), rice_gold=blades("rice_gold", 110, ((0.62, 0.70, 0.22), (0.92, 0.88, 0.40)), (0.94, 0.72, 0.26), 3), reed=reed(False), kash=reed(True), lily=lily(), treeline=treeline(), core=core(),
             taro=fit(pick("Leaves.png", (.76, .30, 1, .57)).transpose(1), "taro"), fern=fit(pick("Leaves.png", (0, .44, .30, 1)), "fern"), hibiscus=fit(red, "hibiscus"), pink=fit(tone(bl[1], 1.12, 1.25, (1.05, .92, 1.08)), "pink"), yellow=fit(bl[2], "yellow"), purple=fit(bl[3], "purple"))
    bark = Image.open(os.path.join(MK, "Bark_NormalTree.png")).convert("RGB"); P["bark"] = tone(bark.resize((1024, 1024), 1), 1.12, .62).convert("RGBA")
    P["rock"] = tone(Image.open(os.path.join(MK, "Rocks_Diffuse.png")).convert("RGB").resize((1024, 1024), 1), 1.22, .72, (1.05, 1.0, .95)).convert("RGBA")
    im, d, W, H = canvas("palmbark"); im.paste(rgb((0.70, 0.60, 0.46)) + (255,), (0, 0, W, H))
    for i in range(9): y = H * i / 9; d.polygon([(0, y), (W * .5, y + H * .035), (W, y), (W, y + H * .022), (W * .5, y + H * .060), (0, y + H * .022)], fill=rgb((0.46, 0.38, 0.28)) + (255,)); d.polygon([(0, y + H * .026), (W * .5, y + H * .064), (W, y + H * .026), (W, y + H * .040), (W * .5, y + H * .078), (0, y + H * .040)], fill=rgb((0.82, 0.72, 0.56)) + (255,))
    P["palmbark"] = im; im, d, W, H = canvas("culm"); im.paste(rgb((0.66, 0.78, 0.36)) + (255,), (0, 0, W, H)); d.rectangle((0, 0, W * .3, H), fill=rgb((0.56, 0.70, 0.30)) + (255,))
    for i in range(5): y = H * (i + .5) / 5; d.rectangle((0, y, W, y + H * .016), fill=rgb((0.40, 0.50, 0.20)) + (255,)); d.rectangle((0, y + H * .016, W, y + H * .034), fill=rgb((0.86, 0.90, 0.60)) + (255,))
    P["culm"] = im; im, d, W, H = canvas("white"); im.paste((255, 255, 255, 255), (0, 0, W, H)); P["white"] = im
    im, d, W, H = canvas("petal"); leaf(d, W / 2, H * .99, -math.pi / 2, H * .97, W * .44, (0.98, 0.60, 0.78), 0, False, .75); g = np.linspace(1, 0, H)[:, None, None] ** 1.4; a = np.asarray(im).astype(float); a[..., :3] = a[..., :3] * g + np.array([255, 236, 240]) * (1 - g); P["petal"] = Image.fromarray(a.astype(np.uint8), "RGBA")
    for n, (x, y, w, h) in RECT.items():
        a = np.asarray(P[n]).astype(float); al = a[..., 3:] / 255; pre = np.concatenate([a[..., :3] * al, a[..., 3:]], 2).reshape(h, S, w, S, 4).mean((1, 3)); c = pre[..., :3] / np.maximum(pre[..., 3:] / 255, 1e-3); mean = c[pre[..., 3] > 128].mean(0); c = np.where(pre[..., 3:] > 8, c, mean)   # leaf colour under the holes: no dark rims
        at.paste(Image.fromarray(np.concatenate([np.clip(c, 0, 255), pre[..., 3:]], 2).astype(np.uint8), "RGBA"), (x, y))
    at.save(os.path.join(OUT, "T_Nature.png")); json.dump({k: [v[0] / 1024, v[1] / 1024, (v[0] + v[2]) / 1024, (v[1] + v[3]) / 1024] for k, v in RECT.items()}, open(os.path.join(HERE, "atlas.json"), "w"), indent=1)


def fbm(n, cells, seed, octaves=4):
    """Soft noise 0..1 that tiles."""
    r = np.random.default_rng(seed); out = np.zeros((n, n)); amp = 1; tot = 0
    for o in range(octaves):
        c = cells * 2 ** o; g = r.random((c, c)); x = np.arange(n) * c / n; i = x.astype(int); f = x - i; f = f * f * (3 - 2 * f); a = g[np.ix_(i % c, i % c)]; b = g[np.ix_(i % c, (i + 1) % c)]; cc = g[np.ix_((i + 1) % c, i % c)]; dd = g[np.ix_((i + 1) % c, (i + 1) % c)]; fx, fy = f[None, :], f[:, None]; out += amp * ((a * (1 - fx) + b * fx) * (1 - fy) + (cc * (1 - fx) + dd * fx) * fy); tot += amp; amp *= .5
    out /= tot; return (out - out.min()) / (out.max() - out.min())


def flat(a, r=40):
    """Takes the big light and dark patches out of a photo, so its tiles do not show."""
    im = Image.fromarray(np.tile(a, (3, 3)).astype(np.uint8)); lo = np.asarray(im.filter(ImageFilter.GaussianBlur(r))).astype(float); n = a.shape[0]; d = a - lo[n:2 * n, n:2 * n]; return np.clip(0.5 + d / (4.2 * d.std()), 0, 1)


def ground():
    n = 512; g = Image.new("L", (n * 2, n * 2), 96); d = ImageDraw.Draw(g); r = np.random.default_rng(4); N = n * 2
    for i in range(5200):                                                      # painted blades, light over dark
        x, y = r.uniform(0, N), r.uniform(0, N); a = -math.pi / 2 + r.uniform(-.7, .7); l = r.uniform(16, 34); v = int(70 + 150 * (i / 5200) ** .8 * r.uniform(.75, 1.1)); 
        for ox in (-N, 0, N):
            for oy in (-N, 0, N):
                if -40 < x + ox < N + 40 and -40 < y + oy < N + 40: X, Y = x + ox, y + oy; d.polygon([(X - 2.6, Y), (X + 2.6, Y), (X + math.cos(a) * l, Y + math.sin(a) * l)], fill=min(255, v))
    g = np.asarray(g.resize((n, n), 1)).astype(float); g = flat(g, 30)
    q = lambda f: np.asarray(Image.open(os.path.join(DL, "ambientcg", f + "_1K-JPG_Color.jpg")).convert("L").resize((n, n), 1)).astype(float)
    e = np.clip(.62 * flat(q("Ground054"), 24) + .38 * flat(q("Ground103"), 24), 0, 1)
    Image.fromarray((np.stack([g, e, fbm(n, 4, 9, 5)], 2) * 255).astype(np.uint8)).save(os.path.join(OUT, "T_Ground.png"))


def clouds():
    """Four heaped clouds, 512 x 256 each: heaps of balls lit from the upper left, crisp above, flat and blue below."""
    S2 = 2; W, H = 512 * S2, 256 * S2; out = np.zeros((512, 1024, 4)); yy, xx = np.mgrid[0:H, 0:W].astype(float); xx /= H; yy /= H; L = np.array([-.46, -.66, .60]); L /= np.linalg.norm(L)
    for k in range(4):
        r = np.random.default_rng(80 + k); depth = np.full((H, W), -9.0); shade = np.zeros((H, W)); peaks = [(r.uniform(.45, .75), .30 + .08 * k % .1), (r.uniform(.85, 1.15), .40), (r.uniform(1.3, 1.6), .26)]
        for i in range(150):
            px, ph = peaks[i % 3]; t = r.uniform(-1, 1); cx = px + t * .34; top = ph * (1 - abs(t) ** 1.6); cy = .80 - r.uniform(0, 1) ** .8 * top; R = (.035 + .085 * (1 - (.80 - cy) / .62)) * r.uniform(.65, 1.15); z = r.uniform(-.06, .06) - abs(t) * .05
            if not (R + .02 < cx < 2 - R - .02) or cy - R < .03: continue
            q = R * R - (xx - cx) ** 2 - (yy - cy) ** 2; m = q > 0; h = np.sqrt(np.where(m, q, 0)); zz = z + h; v = m & (zz > depth); lit = ((xx - cx) * L[0] + (yy - cy) * L[1] + h * L[2]) / R; depth[v] = zz[v]; shade[v] = (np.clip(lit, -.4, 1) * .5 + .5)[v]
        a = (depth > -8) & (yy < .815); soft = lambda x, b: np.asarray(Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(b))).astype(float) / 255
        big = soft(np.where(a, shade, .5), 26); fine = soft(np.where(a, shade, .75), 2.2); s = np.clip(.55 * fine + .45 * big, 0, 1); s = np.clip((s - .30) / .55, 0, 1) * (1 - .55 * np.clip((yy - .50) / .32, 0, 1)); al = soft(a.astype(float), 1.6); c = np.array([.66, .76, .92]) * (1 - s[..., None]) + np.array([1.0, .99, .97]) * s[..., None]
        px4 = np.concatenate([c, al[..., None]], 2).reshape(256, S2, 512, S2, 4).mean((1, 3)); Y, X = (k // 2) * 256, (k % 2) * 512; out[Y:Y + 256, X:X + 512] = px4
    out[..., :3] = np.where(out[..., 3:] > .02, out[..., :3], .9); Image.fromarray((out * 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, "T_Clouds.png"))


if __name__ == "__main__":
    what = sys.argv[1:] or ["nature", "ground", "clouds", "home"]
    for w in what:
        if w == "home": import home_plan; home_plan.paint(os.path.join(OUT, "T_HomeMap.png"), fbm)
        else: globals()[w]()
        print("PAINTED", w)
