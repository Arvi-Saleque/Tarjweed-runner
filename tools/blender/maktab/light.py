"""L_Maktab.png from the light Cycles baked (room.py ... light): half value = light 1.0, sRGB.
Halved in size, the grain taken out (but no edge), empty places filled from their neighbours so that nothing
dark bleeds in, and a soft shoulder so that the sun patches do not burn out.

  python tools/blender/maktab/light.py [lesson]
"""
import os, sys
import numpy as np
from PIL import Image
LESSON = "lesson" in sys.argv

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); GAIN, LIFT, KNEE, WARM = 1.42, np.array([.05, .045, .035]), 1.0, np.array([1.03, 1.0, .95])
a = np.load(os.path.join(ROOT, "art_source/maktab/work/light_lesson.npy" if LESSON else "art_source/maktab/work/light.npy"))[::-1].astype(np.float32); on = (a.sum(2, keepdims=True) > 0).astype(np.float32)
h, w = a.shape[0] // 2, a.shape[1] // 2; half = lambda x: x.reshape(h, 2, w, 2, -1).sum((1, 3)); n = half(on); a = half(np.minimum(a, 6) * on) / np.maximum(n, 1); on = (n > 0).astype(np.float32); near = [(dy, dx) for dy in range(-2, 3) for dx in range(-2, 3)]; to = lambda x, s: np.roll(x, s, (0, 1))
for _ in range(2):   # only alike neighbours count
    t = wsum = 0
    for s in near: b, m = to(a, s), to(on, s); k = m * np.exp(-(((b - a) / (.07 * a + .02)).max(2, keepdims=True)) ** 2); t = t + b * k; wsum = wsum + k
    a = t / np.maximum(wsum, 1e-6)
for _ in range(24):
    t = sum(to(a * on, s) for s in near); k = sum(to(on, s) for s in near); a = np.where(on > 0, a, t / np.maximum(k, 1e-6)); on = np.maximum(on, (k > 0).astype(np.float32))
a = np.where(on > 0, a, .7) * GAIN + LIFT; k = a.max(2, keepdims=True); a = a / np.maximum(k, 1e-5) * np.sqrt(k * k + .36 ** 2)   # no black folds and corners
a = a * (a.max(2, keepdims=True) / .85) ** .42 * WARM   # sun and shade further apart
k = a.max(2, keepdims=True); a = a * np.where(k > KNEE, KNEE + .95 * (1 - np.exp(-(k - KNEE) / .95)), k) / np.maximum(k, 1e-5)
Image.fromarray((np.clip(a / 2, 0, 1) ** (1 / 2.2) * 255 + .5).astype(np.uint8)).save(os.path.join(ROOT, "assets/premium/maktab/L_MaktabLesson.png" if LESSON else "assets/premium/maktab/L_Maktab.png")); print("light: median %.2f, 5%% %.2f, 95%% %.2f" % tuple(np.percentile(a, (50, 5, 95))))
