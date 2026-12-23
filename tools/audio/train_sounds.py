"""Chuff, whistle, clank and brake of the alphabet train, made from noise and tones (our own, no recording).
  python tools/audio/train_sounds.py      (needs numpy and ffmpeg)"""
import os, subprocess, wave
import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "Audio", "Gameplay", "train"); os.makedirs(OUT, exist_ok=True); R = 44100; rng = np.random.default_rng(3)
t = lambda s: np.arange(int(R * s)) / R


def band(x, lo, hi): f = np.fft.rfft(x); k = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(f * np.exp(-(np.maximum(0, lo - k) / (lo * .35)) ** 2) * np.exp(-(np.maximum(0, k - hi) / (hi * .35)) ** 2), len(x))
def chuff(): x = t(.26); n = rng.normal(size=len(x)); return band(n, 350, 2400) * np.minimum(1, x * 70) * np.exp(-x * 17) + 1.3 * band(n, 90, 260) * np.minimum(1, x * 90) * np.exp(-x * 13)


def whistle(s=1.15):
    """Two short breaths of a small steam whistle: three pipes with air round them."""
    x = t(s); on = lambda a, b: np.clip((x - a) * 22, 0, 1) * np.clip((b - x) * 14, 0, 1); env = on(0, .32) + on(.42, 1.12); wob = 1 + .004 * np.sin(2 * np.pi * 5.5 * x) - .03 * np.exp(-((x % .42) * 18)); out = np.zeros_like(x)
    for f, k in ((622, .5), (784, .42), (932, .34), (1244, .12)): out += k * np.sin(2 * np.pi * np.cumsum(f * wob) / R)
    return (out + .30 * band(rng.normal(size=len(x)), 900, 4200)) * env


def clank():
    x = t(.40); out = .5 * band(rng.normal(size=len(x)), 700, 3000) * np.exp(-x * 60)
    for f, k, d in ((410, .5, 16), (1130, .35, 22), (1790, .22, 30), (2650, .12, 38)): out += k * np.sin(2 * np.pi * f * x) * np.exp(-x * d)
    y = np.zeros(len(x) + int(.09 * R)); y[:len(x)] += out; y[int(.09 * R):] += out * .55; return y


def steam(): x = t(.9); return band(rng.normal(size=len(x)), 1800, 6500) * np.minimum(1, x * 12) * np.exp(-x * 3.6)


for name, x, loud in (("chuff", chuff(), .6), ("whistle", whistle(), .5), ("clank", clank(), .7), ("steam", steam(), .35)):
    x = x / np.abs(x).max() * loud; x[-600:] *= np.linspace(1, 0, 600); w = os.path.join(OUT, name + ".wav")
    with wave.open(w, "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-c:a", "libvorbis", "-q:a", "4", os.path.join(OUT, name + ".ogg")], check=True); os.remove(w)
print(os.listdir(OUT))
