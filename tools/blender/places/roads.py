"""The painted paths of PresetStage "roads", from the numbers of scripts/learning/stage/ox_road.gd: prints the PATHS table."""
import math, os, re
g = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..", "scripts/learning/stage/ox_road.gd"), encoding="utf-8").read()
N = lambda k: float(re.search(r"const %s := (-?[\d.]+)" % k, g)[1]); ROW, BACK, WEST, BEND, R, PART, WIDE = map(N, ("ROW", "BACK", "WEST", "BEND", "RADIUS", "PART", "WIDE")); FORKS = [float(x) for x in re.search(r"FORKS: Array\[float\] = \[(.*?)\]", g)[1].split(",")]
def at(s):
    a, b = BEND - WEST, math.pi * R
    if s < a: return (WEST + s, ROW), (0, 1)
    if s < a + b: t = (s - a) / R; return (BEND + R * math.sin(t), 1 + R * math.cos(t)), (math.sin(t), math.cos(t))
    return (BEND - (s - a - b), BACK), (0, -1)
S = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(max(0, min(1, (v - a) / (b - a))))
def on(s, arm):
    (x, z), (rx, rz) = at(s)
    for f in FORKS:
        u = (s - f) / PART
        if 0 < u < 1: d = arm * WIDE * S(0, .36, u) * (1 - S(.64, 1, u)); return round(x + rx * d, 2), round(z + rz * d, 2)
    return round(x, 2), round(z, 2)
line = lambda a, b, arm=0, n=9: [list(on(a + (b - a) * k / n, arm)) for k in range(n + 1)]
cut = [-3] + [x for f in FORKS for x in (f, f + PART)] + [82]; out = [[line(cut[i], cut[i + 1], 0, 2 if i != 4 else 14), 1.05] for i in range(0, len(cut), 2)]
for k, f in enumerate(FORKS):
    for arm in ((-1, 1) if k == 0 else (-1, 0, 1)): out.append([line(f, f + PART, arm, 10 if arm else 1), .92])
if __name__ == "__main__": print(",\n\t\t".join(str(p) for p in out))
