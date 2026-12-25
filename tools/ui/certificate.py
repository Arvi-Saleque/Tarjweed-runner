"""The paper of হাতেখড়ি সনদ (scripts/ui/certificate_card.gd): cream paper in an emerald frame with golden star
lines, a pointed golden arch line inside, white flowers on golden vines in the corners; and the golden seal with its
ribbons. Drawn here, nothing from outside; every word on it is written by the game itself.
    python tools/ui/certificate.py     -> assets/premium/ui/certificate/T_Certificate.png, T_Seal.png"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "premium", "ui", "certificate"); K = 3; W, H = 1600, 900; TAU = 2 * math.pi
GREEN, DEEP, GOLD, LIGHT, DARK = (7, 92, 62), (4, 62, 43), (214, 160, 52), (255, 226, 140), (138, 92, 22)
sin, cos = math.sin, math.cos


def new(w=W, h=H): im = Image.new("L", (w * K, h * K), 0); return im, ImageDraw.Draw(im)
def pts(p): return [(x * K, y * K) for x, y in p]


def line(d, p, w):
    p = pts(p); d.line(p, fill=255, width=round(w * K), joint="curve")
    for x, y in (p[0], p[-1]): r = w * K / 2; d.ellipse([x - r, y - r, x + r, y + r], fill=255)


def gold(mask, soft=2.0):
    """Gold with a light upper and a dark lower edge."""
    m = np.asarray(mask, float) / 255; b = np.asarray(mask.filter(ImageFilter.GaussianBlur(soft * K)), float) / 255; gy, gx = np.gradient(b); lit = np.clip((-gx - gy) * soft * K * -1.6, -1, 1)[..., None]
    c = np.array(GOLD, float) + np.where(lit > 0, lit * (np.array(LIGHT, float) - GOLD), -lit * (np.array(DARK, float) - GOLD)); return Image.fromarray(np.dstack([np.clip(c, 0, 255), m * 255]).astype(np.uint8), "RGBA")


def over(base, top, shade=0):
    if shade: a = top.split()[3].filter(ImageFilter.GaussianBlur(shade * K)); s = Image.new("RGBA", base.size, (40, 26, 6, 0)); s.putalpha(a.point(lambda v: int(v * .45))); base.alpha_composite(s, (0, int(shade * K * .8)))
    base.alpha_composite(top); return base


def flat(mask, c): im = Image.new("RGBA", mask.size, (*c, 0)); im.putalpha(mask); return im


def window(m):
    """The paper's outline, `m` in from the edge: straight sides, and in every corner a stepped arch."""
    c = 118; p = []
    def corner(cx, cy, sx, sy):                                                  # from the upright side to the level one
        a = [(cx, cy + sy * c)]
        a += [(cx + sx * c * (.30 - .30 * cos(t)), cy + sy * c * (1.0 - .32 * sin(t))) for t in [math.pi / 2 * k / 10 for k in range(1, 11)]]
        a += [(cx + sx * c * (.30 + .02 + .42 * (1 - cos(t))) , cy + sy * c * (.68 - .42 * sin(t))) for t in [math.pi / 2 * k / 12 for k in range(1, 13)]]
        a += [(cx + sx * c * (.74 + .26 * sin(t)), cy + sy * c * (.26 * cos(t))) for t in [math.pi / 2 * k / 10 for k in range(1, 11)]]; return a
    x0, y0, x1, y1 = m, m, W - m, H - m
    tl = corner(x0, y0, 1, 1); tr = corner(x1, y0, -1, 1)[::-1]; br = corner(x1, y1, -1, -1); bl = corner(x0, y1, 1, -1)[::-1]; return tl + tr + br + bl


def star8(d, x, y, r, w):
    for t in (0, math.pi / 4): p = [(x + r * cos(t + TAU * k / 4 + math.pi / 4), y + r * sin(t + TAU * k / 4 + math.pi / 4)) for k in range(5)]; d.line(pts(p), fill=255, width=round(w * K))


def flower(im, x, y, r, turn=0.0):
    pet, d = new(); inner, e = new()
    for k in range(5):
        a = turn + TAU * k / 5; cx, cy = x + r * .55 * cos(a), y + r * .55 * sin(a); q = [(cx + r * .52 * cos(t) * cos(a) - r * .40 * sin(t) * sin(a), cy + r * .52 * cos(t) * sin(a) + r * .40 * sin(t) * cos(a)) for t in [TAU * j / 24 for j in range(24)]]; d.polygon(pts(q), fill=255); e.line(pts([(x + r * .25 * cos(a), y + r * .25 * sin(a)), (x + r * .70 * cos(a), y + r * .70 * sin(a))]), fill=255, width=round(1.6 * K))
    over(im, flat(pet, (255, 252, 242)), 2); im.alpha_composite(flat(inner, (236, 176, 150))); c, f = new(); f.ellipse([(x - r * .22) * K, (y - r * .22) * K, (x + r * .22) * K, (y + r * .22) * K], fill=255); im.alpha_composite(gold(c, 1.2))


def vine(im, cx, cy, sx, sy, s=1.0):
    """Golden tendrils with leaves out of a corner, along both sides, and three flowers."""
    g, d = new()
    def tendril(p0, a0, length, bend, w, leaves):
        x, y = p0; a = a0; n = 60; path = [(x, y)]
        for k in range(n): a += bend(k / n) / n; x += cos(a) * length / n; y += sin(a) * length / n; path.append((x, y))
        P = lambda q: (cx + sx * q[0] * s, cy + sy * q[1] * s); line(d, [P(q) for q in path], w * s)
        for f, side in leaves:
            i = int(f * n); (x0, y0), (x1, y1) = path[i], path[min(i + 1, n)]; b = math.atan2(y1 - y0, x1 - x0) + side * .9; L, T = 25, 7.5; leaf = [(x0 + L * t * cos(b) - T * sin(math.pi * t) * v * sin(b), y0 + L * t * sin(b) + T * sin(math.pi * t) * v * cos(b)) for v, rng in ((1, range(0, 11)), (-1, range(10, -1, -1))) for t in [q / 10 for q in rng]]; d.polygon(pts([P(q) for q in leaf]), fill=255)
    many = [(.12 + .11 * k, 1 if k % 2 else -1) for k in range(8)]
    tendril((26, 26), .16, 250, lambda f: .55 - 2.2 * f if f < .6 else 6.5, 4.6, many); tendril((26, 26), math.pi / 2 - .16, 220, lambda f: -.55 + 2.2 * f if f < .6 else -6.5, 4.6, many); tendril((30, 30), math.pi / 4, 74, lambda f: 5.0 * f, 4.0, [(.35, 1), (.6, -1)])
    over(im, gold(g, 1.4), 1.6)
    for x, y, r, t in ((44, 44, 25, .3), (118, 38, 16, .8), (38, 112, 16, 0)): flower(im, cx + sx * x * s, cy + sy * y * s, r * s, t)


def paper():
    yy, xx = np.mgrid[0:H * K, 0:W * K]; rng = np.random.default_rng(4); n = np.asarray(Image.fromarray((rng.random((H // 2, W // 2)) * 255).astype(np.uint8)).resize((W * K, H * K), Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.4 * K)), float) / 255 - .5
    r = np.hypot((xx / K - W / 2) / W, (yy / K - H / 2) / H); base = np.array([253, 246, 228], float) - (np.clip(r - .22, 0, 1) * np.array([34, 48, 82], float)[:, None, None]).transpose(1, 2, 0) + n[..., None] * 16; im = Image.fromarray(np.dstack([np.clip(base, 0, 255), np.full(xx.shape, 255.0)]).astype(np.uint8), "RGBA")
    # The emerald frame.
    frame, d = new(); d.rectangle([0, 0, W * K, H * K], fill=255); d.polygon(pts(window(56)), fill=0); g = np.clip(1 - np.hypot(xx / K - W / 2, yy / K - H / 2) / 1000, 0, 1)[..., None]; green = np.array(DEEP, float) + g * 1.3 * (np.array(GREEN, float) - DEEP); emerald = Image.fromarray(np.dstack([np.clip(green, 0, 255), np.asarray(frame, float)]).astype(np.uint8), "RGBA"); over(im, emerald, 4)
    # A net of eight-pointed stars in it.
    net, d = new()
    for j in range(-1, 23):
        for i in range(-1, 39): x, y = i * 42 + 2, j * 42 - 12; star8(d, x, y, 17, 1.3); d.line(pts([(x + 17, y), (x + 25, y)]), fill=255, width=round(1.3 * K)); d.line(pts([(x, y + 17), (x, y + 25)]), fill=255, width=round(1.3 * K))
    net = Image.fromarray((np.asarray(net, float) * np.asarray(frame, float) / 255 * .42).astype(np.uint8)); im.alpha_composite(flat(net, (236, 190, 92)))
    lines, d = new(); d.rectangle([9 * K, 9 * K, (W - 9) * K, (H - 9) * K], outline=255, width=5 * K); d.rectangle([19 * K, 19 * K, (W - 19) * K, (H - 19) * K], outline=255, width=round(1.6 * K)); p = window(56); line(d, p + [p[0]], 6.5); q = window(70); line(d, q + [q[0]], 1.8); over(im, gold(lines, 1.6), 2)
    for cx, cy, sx, sy in ((20, 20, 1, 1), (W - 20, 20, -1, 1), (20, H - 20, 1, -1), (W - 20, H - 20, -1, -1)): vine(im, cx, cy, sx, sy, .92)
    # A small dome over the heading, and a flourish below.
    top, d = new(); x, y = W / 2, 146; dome = [(x + 46 * v * (sin(t) ** .8 if t > 0 else 0), y - 62 * (1 - t / 1.75) - 0) for v, rg in ((-1, range(0, 15)), (1, range(14, -1, -1))) for t in [1.75 * k / 14 for k in rg]]; d.polygon(pts(dome), fill=255); d.rectangle([(x - 40) * K, y * K, (x + 40) * K, (y + 9) * K], fill=255)
    for s in (-1, 1):
        d.rectangle([(x + s * 78 - 5) * K, (y - 36) * K, (x + s * 78 + 5) * K, (y + 9) * K], fill=255); d.polygon(pts([(x + s * 78 - 9, y - 36), (x + s * 78, y - 56), (x + s * 78 + 9, y - 36)]), fill=255); line(d, [(x + s * 100, y + 5), (x + s * 300, y + 5)], 2.4); star8(d, x + s * 316, y + 5, 8, 2)
    d.ellipse([(x - 9) * K, (y - 86) * K, (x + 9) * K, (y - 68) * K], fill=255); d.ellipse([(x - 4) * K, (y - 88) * K, (x + 11) * K, (y - 73) * K], fill=0); over(im, gold(top, 1.6), 1.6)
    return im.resize((W, H), Image.LANCZOS).convert("RGB")


def seal(n=380):
    global W, H; w0, h0 = W, H; W, H = n, n; im = Image.new("RGBA", (n * K, n * K), (0, 0, 0, 0)); c, r = n / 2, 128; y0 = 150
    for s in (-1, 1): t, d = new(n, n); q = [(c + s * 10, y0 + 60), (c + s * 72, y0 + 66), (c + s * 96, n - 14), (c + s * 62, n - 44), (c + s * 26, n - 10)]; d.polygon(pts(q), fill=255); over(im, flat(t, (196, 34, 40)), 3); u, e = new(n, n); e.line(pts([(c + s * 30, y0 + 70), (c + s * 46, n - 34)]), fill=255, width=6 * K); im.alpha_composite(flat(u, (236, 86, 80)))
    t, d = new(n, n); d.polygon(pts([(c + (r + 12 * (1 if k % 2 else -1) * .5) * cos(TAU * k / 48), y0 + (r + 12 * (1 if k % 2 else -1) * .5) * sin(TAU * k / 48)) for k in range(48)]), fill=255); over(im, gold(t, 5), 4)
    t, d = new(n, n); d.ellipse([(c - 104) * K, (y0 - 104) * K, (c + 104) * K, (y0 + 104) * K], fill=255); im.alpha_composite(flat(t, (7, 104, 70))); t, d = new(n, n)
    for q, w in ((104, 6), (92, 2)): d.ellipse([(c - q) * K, (y0 - q) * K, (c + q) * K, (y0 + q) * K], outline=255, width=w * K)
    for s in (-1, 1):                                                                 # a wreath
        for k in range(8): a = math.pi / 2 + s * (.45 + .27 * k); x, y = c + 72 * cos(a), y0 + 72 * sin(a); b = a + s * 1.95; L, T = 25, 7; d.polygon(pts([(x + L * f * cos(b) - v * T * sin(math.pi * f) * sin(b), y + L * f * sin(b) + v * T * sin(math.pi * f) * cos(b)) for v, rg in ((1, range(0, 9)), (-1, range(8, -1, -1))) for f in [j / 8 for j in rg]]), fill=255)
    d.polygon(pts([(c + (44 if k % 2 == 0 else 19) * sin(TAU * k / 10), y0 - 2 - (44 if k % 2 == 0 else 19) * cos(TAU * k / 10)) for k in range(10)]), fill=255); over(im, gold(t, 2), 2); W, H = w0, h0; return im.resize((n, n), Image.LANCZOS)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True); paper().save(os.path.join(OUT, "T_Certificate.png"), optimize=True); seal().save(os.path.join(OUT, "T_Seal.png"), optimize=True); print({f: os.path.getsize(os.path.join(OUT, f)) // 1024 for f in os.listdir(OUT) if f.endswith("png")})
