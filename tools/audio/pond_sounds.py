"""Splash, plop and nibble of the fishing pond, made from noise and falling tones (our own, no recording).
  python tools/audio/pond_sounds.py      (needs numpy and ffmpeg)"""
import os, subprocess, wave
import numpy as np

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "Audio", "Gameplay", "pond"); R = 44100; rng = np.random.default_rng(7)
t = lambda s: np.arange(int(R * s)) / R


def band(x, lo, hi): f = np.fft.rfft(x); k = np.fft.rfftfreq(len(x), 1 / R); return np.fft.irfft(f * np.exp(-(np.maximum(0, lo - k) / (lo * .35)) ** 2) * np.exp(-(np.maximum(0, k - hi) / (hi * .35)) ** 2), len(x))
def bubble(s, f0, f1, decay): x = t(s); f = f0 + (f1 - f0) * (x / s) ** .6; return np.sin(2 * np.pi * np.cumsum(f) / R) * np.exp(-x * decay) * np.minimum(1, x * 400)
def put(out, x, at, k): i = int(at * R); n = min(len(x), len(out) - i); out[i:i + n] += x[:n] * k


def splash(s=1.25, big=1.0):
    x = t(s); n = rng.normal(size=len(x)); out = band(n, 500, 3800) * np.exp(-x * 5.5) * np.minimum(1, x * 90) * .55 + band(n, 120, 520) * np.exp(-x * 9) * np.minimum(1, x * 160) * .9 * big
    for k in range(int(26 * big)): put(out, bubble(.09, rng.uniform(500, 1100), rng.uniform(1200, 2400), rng.uniform(35, 70)), rng.uniform(.12, s - .15) ** 1.0, .10 * rng.uniform(.4, 1))
    return out


def plop(): out = np.zeros(int(R * .45)); put(out, bubble(.20, 260, 760, 20), 0, .8); put(out, bubble(.10, 620, 1300, 40), .09, .35); return out + band(rng.normal(size=len(out)), 700, 2600) * np.exp(-t(.45) * 26) * .22
def nibble(): out = np.zeros(int(R * .30)); put(out, bubble(.08, 520, 900, 45), 0, .6); put(out, bubble(.07, 600, 1000, 50), .11, .5); return out


for name, x in (("splash", splash()), ("splash_small", splash(.7, .45)), ("plop", plop()), ("nibble", nibble())):
    x = x / np.abs(x).max() * .8; x[-600:] *= np.linspace(1, 0, 600); w = os.path.join(OUT, name + ".wav")
    with wave.open(w, "wb") as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(R); f.writeframes((x * 32767).astype("<i2").tobytes())
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-c:a", "libvorbis", "-q:a", "4", os.path.join(OUT, name + ".ogg")], check=True); os.remove(w)
print(os.listdir(OUT))
