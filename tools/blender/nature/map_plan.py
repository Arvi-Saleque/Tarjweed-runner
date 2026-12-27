"""The mission maps of the seven Worlds (scripts/learning/journey_map.gd): where the road, the water,
the bridges, the houses, the plants and the people are. No Blender in here.

A map is a line of sections, 14.4 m each and four missions long. Every World has three kinds of
section (a, b, c) that take turns; land and plants belong to the kind, houses and people to a place
on the whole road. x runs along the road, z toward the child (Godot's axes), the grass is y = 0.

python tools/blender/nature/map_plan.py   writes scripts/learning/premium/map_lands.gd
"""
import json, math, os, random

T = 14.4; P = 3 * T; TAU = 2 * math.pi
IDS = ["letters", "joined", "muqattaat", "harakat", "tanween", "mashq_harakat", "khari"]
MORE = 4   # levels that came later into World 1, before the fair: what belongs to the fair moves on so many places
COUNT = [17 + MORE + 1, 17, 8, 18, 16, 12, 16]


def smooth(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a))); return t * t * (3 - 2 * t)


# bridge: the kinds of section whose road crosses water; way: how the road winds; seaside, hills: see below
WORLD = [
    dict(bridge=[1], way=(1.75, .4, .75, 1.0)), dict(bridge=[0, 2], way=(1.5, 2.2, .85, .3)), dict(bridge=[1], way=(1.6, 3.6, .7, 2.0)), dict(bridge=[2], way=(1.5, .9, .8, 2.6), sea=-6.6),
    dict(bridge=[1], way=(1.8, 5.0, .7, .6), hills=2.6), dict(bridge=[2], way=(1.4, 1.6, .7, 1.9)), dict(bridge=[0], way=(1.7, 4.2, .8, 1.2)),
]


def slots(k, kind): return [1.6, 4.8, 8.0, 12.8] if kind in WORLD[k]["bridge"] else [1.8, 5.4, 9.0, 12.6]
def node_x(k, i): j = math.floor(i / 4); return j * T + slots(k, j % 3)[int(i - 4 * j)]
def spot_x(k, n): i = math.floor(n); return node_x(k, i) + (node_x(k, i + 1) - node_x(k, i)) * (n - i)          # n = 2.5: between missions 3 and 4 (they count from 0)
def way_z(k, x): a, p, b, q = WORLD[k]["way"]; return a * math.sin(3 * TAU * x / P + p) + b * math.sin(5 * TAU * x / P + q)
def bridges(k): return [b * T + 10.4 for b in WORLD[k]["bridge"]]


def river(k, x, z, b, lean, wide):
    """The stream under a bridge: from far off, winding, to the pond in front."""
    pz = way_z(k, b); s = z - pz
    c = b + (lean * 2.6 * math.sin(-s * .17) - lean * s * -.18 if s < 0 else .16 * lean * s); w = 1.02 + (.13 * max(0, s - 1.6) if s > 0 else .03 * min(12, max(0, -s - 2))) * wide
    return abs(x - c) - w


def pond(x, z, cx, cz, rx, rz): q = math.hypot((x - cx) / rx, (z - cz) / rz); return (q - 1) * min(rx, rz) * (.75 + .25 * min(1, q))


# ponds in front (and behind): x in the World's three sections, z, half sizes
PONDS = [
    [(25.5, 10.8, 10.5, 4.6), (4.0, 13.2, 5.0, 2.4)], [(10.8, 10.6, 8.5, 4.0), (39.0, 10.6, 7.0, 4.2), (22.5, -6.4, 4.2, 1.7)], [(24.4, 10.4, 7.5, 3.8)], [(39.4, 11.4, 5.0, 3.6)],
    [(25.0, 10.8, 8.0, 4.4)], [(39.4, 10.8, 8.0, 4.0), (14.0, 13.4, 6.0, 2.4)], [(10.6, 10.8, 9.0, 4.4)],
]


def bank(k, x, z):
    """Metres to the water's edge: + on land, - in the water. The same again after three sections."""
    w = WORLD[k]; d = 99.0; x = x % P
    for off in (-P, 0, P):
        X = x + off
        for i, b in enumerate(bridges(k)): d = min(d, river(k, X, z, b, 1 if (i + k) % 2 else -1, 1.0))
        for q in PONDS[k]: d = min(d, pond(X, z, *q))
    d += .16 * math.sin(3 * TAU * x / P * 5 + 1.3 * math.sin(z * .7)) * smooth(1.2, 3.0, abs(z - way_z(k, x)))
    if "sea" in w: d = min(d, z - (w["sea"] + .9 * math.sin(2 * TAU * x / P) + .5 * math.sin(5 * TAU * x / P + 1)))
    return d


def height(k, x, z, d=None):
    d = bank(k, x, z) if d is None else d
    if d < 0: return max(-1.0, d * .80)
    r = z - way_z(k, x); far = smooth(3.0, 7.0, abs(r)); h = .16 * far * smooth(.3, 2.0, d) * (1 + math.sin(4 * TAU * x / P + z * .5) * math.sin(z * .37 + 1))
    if WORLD[k].get("hills"): h += WORLD[k]["hills"] * smooth(-12.5, -27, z) * (.75 + .25 * math.sin(2 * TAU * x / P + 1)) * smooth(.4, 4, d)
    return h


def sand(k, x, z, d):
    if "sea" in WORLD[k]: return smooth(6.2, 3.0, z + .5 * math.sin(4 * TAU * x / P))
    return smooth(.42, .05, d) * .9


# -- plants and stones of each kind of section ------------------------------------------------------
# [name, how many, from, to (metres from the road, - is behind it), size, to size, rule]; rule: land, bank (by the water), water
LOW = [["grass_a", 13, 2.0, 11, 1.2, 1.9, "land"], ["grass_b", 8, 2.0, 11, 1.2, 1.9, "land"], ["grass_a", 10, -8, -1.7, 1.2, 1.7, "land"], ["reed", 6, 1.8, 11.5, .7, 1.0, "bank"], ["rock_a", 4, 1.8, 11.5, .45, .85, "bank"], ["rock_b", 4, -9, 11, .6, 1.0, "bank"],
       ["lily", 5, 2.2, 11.5, .55, .85, "water"], ["lily_pad", 7, 2.2, 11.5, .8, 1.2, "water"], ["fern", 3, 2.4, 10, .7, 1.0, "land"]]
FLOWERS = [["flower_pink", 5, 1.7, 9, 1.4, 1.9, "land"], ["flower_yellow", 4, 1.7, 9, 1.4, 1.9, "land"], ["flower_red", 3, -7, -1.6, 1.4, 1.9, "land"], ["flower_purple", 3, -7, -1.6, 1.4, 1.9, "land"]]
BUSH = [["bush", 2, -7.5, -3.0, .5, .75, "land"], ["bush_hibiscus", 2, -7.5, -3.0, .5, .75, "land"], ["bush_pink", 2, -7.5, -3.0, .5, .75, "land"], ["bush", 5, -20, -13, .9, 1.4, "land"], ["bush_hibiscus", 1, 4.5, 9, .45, .6, "land"]]
WOOD = [["mango", 3, -27, -16, .85, 1.15, "land"], ["tree_round", 2, -27, -16, .9, 1.2, "land"], ["coconut", 3, -30, -15.5, .9, 1.2, "land"], ["coconut_b", 2, -26, -15, .9, 1.2, "land"], ["banana", 2, -18, -14.5, .9, 1.2, "land"], ["taal", 1, -30, -20, 1.0, 1.3, "land"]]
PLANTS = [
    LOW + FLOWERS + BUSH + WOOD,
    LOW + FLOWERS[:2] + BUSH + [["bamboo", 5, -24, -14.5, .8, 1.15, "land"], ["banana", 4, -19, -13.5, .9, 1.25, "land"], ["mango", 2, -28, -18, .9, 1.2, "land"], ["jackfruit", 1, -26, -17, .9, 1.1, "land"], ["coconut", 2, -30, -17, .9, 1.2, "land"], ["taro", 5, -7, -2.2, .7, 1.0, "land"]],
    LOW + [[n, c * 2, a, b, s, e, r] for n, c, a, b, s, e, r in FLOWERS] + BUSH + [["bush_pink", 4, -12, -4, .6, .9, "land"], ["krishnachura", 3, -24, -14.5, .85, 1.1, "land"], ["tree_round", 3, -27, -16, .9, 1.25, "land"], ["mango", 2, -28, -18, .9, 1.1, "land"], ["bush_hibiscus", 3, -13, -4, .6, .9, "land"]],
    [["grass_b", 14, 3.5, 11.5, 1.2, 1.9, "land"], ["grass_a", 10, 4.5, 11.5, 1.2, 1.9, "land"], ["pandan", 3, 4.8, 10, .45, .6, "land"], ["rock_a", 5, -7, 11, .8, 1.7, "bank"], ["rock_b", 5, -7, 11, .9, 1.9, "bank"], ["rock_c", 5, -5, 9, .5, .8, "land"], ["coconut_b", 1, -4.8, -3.0, .72, .85, "land"], ["flower_yellow", 4, 4, 10, 1.3, 1.8, "land"], ["flower_pink", 4, 4, 10, 1.3, 1.8, "land"], ["lily_pad", 4, 3, 11, .8, 1.1, "water"], ["fern", 3, 4.6, 10.5, .7, 1, "land"]],
    LOW + FLOWERS[:2] + BUSH[:3] + [["shade_tree", 4, -26, -14, .55, .8, "land"], ["tree_round", 2, -29, -18, .8, 1.1, "land"], ["bush", 5, -14, -8, .7, 1.0, "land"], ["fern", 5, -9, -2, .8, 1.1, "land"]],
    LOW + FLOWERS[:3] + [["rice_a", 8, 6.0, 11.5, .9, 1.1, "land"], ["mango", 3, -29, -21, .9, 1.2, "land"], ["taal", 2, -30, -20, 1.0, 1.3, "land"], ["coconut", 2, -30, -20, .9, 1.2, "land"], ["tree_round", 2, -29, -21, .9, 1.2, "land"], ["bush", 2, -6, -2.6, .45, .6, "land"]],
    LOW + [[n, c * 2, a, b, s, e, r] for n, c, a, b, s, e, r in FLOWERS] + BUSH[:3] + [["mustard", 14, -13, -5.5, .8, 1.0, "land"], ["mango", 2, -28, -18, .9, 1.2, "land"], ["tree_round", 3, -27, -16.5, .9, 1.2, "land"], ["bush_pink", 3, -14, -9, .7, 1, "land"]],
]

# -- what stands at one place of the road: [model, mission place, z, size, turn]; "~" a plant, z < 0 behind the road
H = .0
THINGS = [
    [["mosque", .9, -11.4, .95, .12], ["maktab", 3.0, -11.0, .95, -.10], ["~krishnachura", -.9, -11, 1.05, 0], ["~coconut", 2.0, -14.2, 1.2, 1], ["big_pot", 1.95, -7.4, .9, 0], ["big_pot", 3.9, -7.6, .9, 0], ["house_mud_a", 7.6, -10.6, .95, .15], ["haystack", 8.7, -8.4, .95, 0], ["house_mud_b", 10.9, -12.6, .95, -.15],
     ["fence", 8.7, -4.8, 1, 0], ["fence", 9.4, -4.8, 1, 0], ["fence", 10.1, -4.8, 1, 0], ["fence", 10.8, -4.8, 1, 0], ["house_tin_a", 12.6, -10.4, .95, -.12], ["stall", 14.0, -7.4, 1, .1], ["stall_b", 15.1, -7.8, 1, -.1], ["fair_tent", 16.4, -10.6, 1, -.2], ["wheel_stand", 14.8, -14.6, .85, 0], ["bunting", 15.6, -6.2, 1, 1.57],
     ["house_mud_b", -2.4, -11.5, .95, .3], ["haystack", -3.4, -8.6, .9, 0], ["house_tin_b", 19.3, -10.6, .95, -.2], ["~mango", 5.0, -9.4, .9, 0], ["~banana", 6.3, -9.0, .95, 0]],
    [["house_tin_b", .6, -10.6, .95, .14], ["well", 1.7, -7.2, .9, 0], ["house_mud_a", 3.1, -10.4, .95, -.1], ["haystack", 3.8, -7.6, .95, 0], ["~bamboo", 5.0, -9.6, 1.1, 0], ["~bamboo", 5.6, -10.8, 1.2, 1], ["sanko", 5.95, -6.4, .62, 0], ["house_tin_c", 7.5, -11.2, .95, .1], ["shop_tea", 9.3, -9.2, .95, -.05], ["house_mud_b", 11.4, -10.8, .95, .1], ["~bamboo", 12.5, -9.6, 1.1, 2],
     ["house_tin_d", 13.7, -10.4, .95, -.12], ["haystack", 15.4, -7.6, .9, 1], ["house_mud_a", 16.3, -10.8, .95, .1], ["fence", 13.2, -6.6, 1, 0], ["fence", 13.95, -6.6, 1, 0], ["fence", 3.4, -6.4, 1, 0], ["house_mud_b", -3.2, -10.8, .95, .2], ["house_tin_a", 18.8, -10.6, .95, -.2]],
    [["library", 2.6, -9.8, 1.15, 0], ["flower_bed", 1.2, -5.8, 1, .1], ["flower_bed", 4.0, -5.8, 1, -.1], ["bench", 1.9, -5.0, 1, 0], ["ruin_gate", 6.3, -9.0, .9, -.08], ["flower_bed", 5.4, -5.6, 1, 0], ["tall_flowers", .3, -4.6, 1.3, 0], ["tall_flowers", 4.8, -4.4, 1.3, 0], ["flower_bed", 7.5, -5.6, 1, .2], ["fence", -.9, -5.4, 1, 0], ["fence", -1.65, -5.4, 1, 0],
     ["~krishnachura", .2, -10.6, 1.1, 0], ["~krishnachura", 5.0, -11.4, 1.05, 1], ["~hedge", -.4, -8.0, 1.2, 0], ["~hedge", .5, -8.2, 1.2, 0], ["~hedge", 7.4, -8.0, 1.2, 0], ["~hedge", 8.2, -8.0, 1.2, 0], ["well", 8.9, -8.4, .9, 0], ["ruin_pillar", 5.5, -7.0, 1, 0], ["ruin_pillar", 7.1, -7.0, 1, 0], ["~krishnachura", 9.8, -10.6, 1.05, 2], ["house_tin_c", -2.9, -10.6, .95, .2], ["~krishnachura", -2.0, -12, 1.0, 0]],
    [["lighthouse", 2.1, -9.6, 1.0, .1, .35], ["rocks_a", 2.1, -9.2, 2.1, 0, -.3], ["rocks_b", 1.0, -8.9, 1.9, 1, -.3], ["rocks_a", 3.1, -8.9, 1.6, 2, -.3], ["umbrella", 4.8, -3.9, 1, 0], ["umbrella", 6.0, -4.2, 1, .5], ["dock", 7.7, -7.4, 1, 3.14, .1], ["perch_post", 8.9, -7.2, 1, 0, -.4], ["~coconut", 9.6, -4.6, .95, 1], ["house_tin_c", 11.7, 6.6, .001, 0], ["umbrella", 12.9, -3.9, 1, .2], ["rocks_b", 14.4, -8.0, 1.8, 0, -.3], ["rocks_a", 15.2, -8.6, 2.2, 1, -.3],
     ["fishing_macha", 10.9, -9.8, .95, 0, -.6], ["dock", 16.4, -7.4, 1, 3.0, .1], ["umbrella", 17.4, -4.0, 1, 0], ["rocks_a", -1.6, -8.4, 2, 0, -.3], ["~coconut", -.6, -4.4, .95, 0], ["~coconut", 19.2, -4.4, .95, 2], ["fish_basket", 7.1, -4.3, 1.2, 0], ["sea_boat", 13.8, -5.0, .8, .4, .05]],
    [["house_tin_d", .3, -8.6, .92, .15], ["tea_mound", 5.0, -11.6, 1.12, 0], ["tea_fall", 5.0, -11.6, 1.12, 0], ["shop_tea", 8.3, -8.8, .95, 0], ["tea_mound", 13.0, -11.8, 1.05, 0], ["tea_mound", 2.0, -17.5, 1.25, .1], ["tea_mound", 9.6, -18.0, 1.3, -.1], ["tea_mound", 16.6, -18.0, 1.3, .1], ["tea_mound", -4.6, -13.0, 1.1, 0], ["tea_row", 9.6, -5.6, 1.1, 0], ["tea_row", 10.2, -5.7, 1.1, 0], ["tea_row", 10.8, -5.5, 1.1, 0], ["tea_row", 9.9, -7.0, 1.1, 0], ["tea_row", 10.5, -7.1, 1.1, 0], ["tea_row", 11.1, -6.9, 1.1, 0],
     ["tea_row", 1.6, -5.8, 1.1, 0], ["tea_row", 2.2, -5.9, 1.1, 0], ["tea_row", 1.9, -7.2, 1.1, 0], ["tea_row", 2.5, -7.3, 1.1, 0], ["house_tin_b", 16.3, -8.8, .92, -.15], ["rocks_a", 7.0, -6.2, 1.1, 0]],
    [["station", 2.6, -10.6, 1.0, 0], ["signal_post", 4.9, -6.2, 1.25, 0], ["signal_arm", 4.9, -6.2, 1.25, 0, 3.25], ["water_tower", .2, -11.0, .9, 0], ["house_mud_a", 6.2, -13.4, .95, .1], ["haystack", 7.2, -11.6, 1, 0], ["house_mud_b", 11.0, -13.8, .95, -.1], ["signal_post", 9.6, -6.2, 1.25, 0], ["signal_arm", 9.6, -6.2, 1.25, 0, 3.25], ["haystack", 11.2, -11.4, .9, 1], ["house_tin_a", -2.4, -13.0, .95, .2], ["house_tin_c", 13.4, -13.2, .95, -.1]],
    [["windmill", 1.1, -9.8, 1.12, .10], ["stall", 4.0, -7.6, 1, -.1], ["fence", .6, -5.6, 1, 0], ["fence", 1.35, -5.6, 1, 0], ["fence", 2.9, -5.6, 1, 0], ["house_tin_b", 6.6, -11.6, .95, .1], ["windmill", 9.4, -10.8, 1.0, -.1], ["fence", 8.3, -5.8, 1, 0], ["fence", 9.0, -5.8, 1, 0], ["tall_flowers", 5.2, -4.6, 1.3, 0], ["tall_flowers", 11.4, -4.6, 1.3, 0], ["fair_tent", 11.6, -9.6, .9, .1], ["minaret", 13.1, -10.6, 1.15, 0], ["maktab", 15.8, -11.4, .92, -.1],
     ["pinwheel_pot", 7.7, -5.4, 1.1, 0], ["kite_gold", 4.6, -12, 2.4, .1, 7.4], ["kite_red", 6.0, -13, 2.1, -.1, 6.2], ["kite_blue", 7.6, -12, 2.2, 0, 7.8], ["kite_green", 11.0, -13, 2.2, .1, 7.2], ["kite_red", 12.4, -12, 2.0, 0, 8.0], ["kite_gold", 16.0, -13, 2.3, 0, 7.6], ["kite_blue", .2, -13, 2.0, 0, 7.4], ["house_mud_a", -2.2, -11.2, .95, .2], ["house_tin_c", 18.2, -11.0, .95, -.2]],
]
# rice fields: [from place, to place, z from, z to, ripe]
FIELDS = [[[8.55, 11.1, -5.6, -9.4, 1], [-3.4, -1.6, -5.0, -7.4, 1]], [[9.9, 12.0, -5.2, -7.6, 0]], [], [], [], [[-3.5, 1.4, -7.9, -9.0, 1], [5.3, 13.6, -8.2, -11.2, 1], [4.4, 13.6, -14.8, -19, 0], [-3, 1.4, -14.6, -19, 0]], []]

# people and animals: [who, place, z, way of life, face, clips, also on Low]; ducks and boats lie on the water
LIFE = [
    [["ducks", 6.6, 7.4, 1], ["boat", 7.9, 9.4, .85], ["imam", 2.05, -6.6, "stay", 10, ["idle", "look"], 1], ["student_boy", 3.6, -5.6, "stay", -30, ["wave", "talk", "idle"], 1], ["student_girl", 3.95, -5.9, "stay", 40, ["talk", "look", "idle"], 0], ["cow", 7.0, -6.4, "roam", 60, ["look"], 1], ["farmer", 9.6, -6.2, "stay", 30, ["harvest", "harvest", "look"], 1], ["hen", 12.2, -5.6, "roam", 0, ["flap", "eat"], 1], ["mother", 12.9, -6.6, "stay", 20, ["fold", "look"], 1], ["fruit_seller", 14.05, -5.9, "stay", 0, ["talk", "look", "idle"], 0], ["visitor_child", 15.6, -4.9, "stay", 20, ["wave", "look"], 1], ["goat", .1, -5.6, "roam", 0, ["look"], 0], ["ducks", 18.6, 7.4, 0]],
    [["ducks", 2.7, 7.4, 1], ["boat", 11.0, 9.4, .85], ["mother", 1.0, -6.4, "stay", 20, ["fold", "look", "idle"], 1], ["hen", 1.9, -4.8, "roam", 0, ["flap", "eat"], 1], ["goat", 4.0, -5.6, "roam", 40, ["look"], 1], ["elder", 9.0, -6.2, "stay", 15, ["sit_talk", "sit"], 1], ["tea_seller", 9.6, -6.6, "stay", -10, ["talk", "idle"], 0], ["student_girl", 7.4, -6.2, "stay", -20, ["wave", "talk"], 1], ["cow", 12.7, -6.2, "roam", -60, ["look"], 1], ["farmer", 11.0, -5.9, "stay", 40, ["plant", "plant", "look"], 1], ["visitor_child", 14.3, -5.2, "stay", 0, ["wave", "look"], 0], ["ducks", 14.7, 7.4, 0]],
    [["ducks", 6.4, 7.4, 1], ["student_girl", 2.2, -4.6, "stay", 25, ["read", "look", "idle"], 1], ["student_boy", 3.3, -5.4, "stay", -30, ["talk", "wave", "idle"], 1], ["elder", 1.75, -4.6, "stay", 20, ["sit", "sit_talk"], 0], ["mother", 5.0, -6.0, "stay", 0, ["look", "talk"], 0], ["butterfly", 1.2, -5.0, "flit"], ["butterfly", 4.4, -4.6, "flit"], ["cat", 7.8, -5.0, "stay", 30, ["sit", "stretch", "look"], 1]],
    [["sail_boat", 4.2, -15, 1.0], ["boat", 9.2, -19, 1.1], ["sail_boat", 15.0, -17, 1.0], ["fisherman", 7.75, -7.4, "stay", 150, ["fish", "fish", "look"], 1], ["visitor_child", 5.3, -3.9, "stay", 0, ["wave", "look", "idle"], 1], ["visitor_woman", 6.4, -4.4, "stay", 20, ["look", "talk"], 0], ["crab", 3.6, -3.2, "roam", 0, ["idle"], 1], ["crab", 11.6, -3.4, "roam", 0, ["idle"], 0], ["seagull", 8.9, -7.2, "perch"], ["visitor_man", 13.2, -4.6, "stay", 160, ["look", "idle"], 1], ["ducks", 11.0, 8.4, 0]],
    [["ducks", 6.2, 7.6, 1], ["tea_worker", 2.05, -6.5, "stay", 30, ["pluck", "pluck", "look"], 1], ["tea_worker", 10.4, -6.3, "stay", -20, ["pluck", "pluck", "look"], 1], ["tea_worker", 9.75, -4.9, "stay", 40, ["pluck", "look"], 0], ["tea_seller", 8.7, -6.4, "stay", 0, ["talk", "idle"], 0], ["visitor_man", 7.6, -5.0, "stay", 20, ["look", "wave"], 1], ["goat", 14.8, -5.6, "roam", 0, ["look"], 1], ["deer", 12.6, -6.4, "roam", 0, ["look"], 0], ["student_girl", .9, -5.2, "stay", 10, ["wave", "talk"], 1]],
    [["ducks", 10.6, 7.4, 1], ["station_master", 2.4, -8.4, "stay", 0, ["look", "wave", "idle"], 1], ["visitor_man", 3.5, -8.4, "stay", -20, ["look", "talk"], 0], ["visitor_child", 1.6, -8.3, "stay", 15, ["wave", "look"], 1], ["farmer", 7.2, -9.0, "stay", 30, ["harvest", "harvest", "look"], 1], ["farmer", 8.2, -9.6, "stay", -40, ["harvest", "look"], 0], ["cow", 6.2, -4.6, "roam", 60, ["look"], 1], ["egret", 9.2, 5.4, "stand", 0, ["idle", "eat"], 0], ["goat", 11.4, -4.8, "roam", 0, ["look"], 1]],
    [["ducks", 2.6, 7.6, 1], ["visitor_child", 1.0, -4.4, "stay", 0, ["wave", "look"], 1], ["student_boy", 5.6, -4.8, "stay", -160, ["look", "wave"], 1], ["student_girl", 6.1, -5.2, "stay", 170, ["wave", "look"], 0], ["mother", 6.9, -7.0, "stay", 15, ["fold", "look"], 0], ["butterfly", 3.4, -5.0, "flit"], ["butterfly", 8.6, -5.2, "flit"], ["visitor_woman", 12.3, -6.2, "stay", 0, ["talk", "look"], 1], ["imam", 14.9, -6.4, "stay", 10, ["idle", "look"], 1], ["goat", 10.4, -5.4, "roam", 0, ["look"], 1]],
]
def later(rows, places={}):
    return [[r[0], places.get(r[0], r[1] + MORE)] + r[2:] if r[1] >= 13.4 else r for r in rows]


# (a stream crosses the road between the places 18 and 18.7)
THINGS[0] = later(THINGS[0], {"stall": 17.5, "stall_b": 19.0, "bunting": 19.6, "wheel_stand": 17.5}) + [["~mango", 13.9, -9.6, .95, 1], ["haystack", 14.7, -8.0, .95, 0], ["house_mud_a", 15.6, -11.0, .95, .1], ["well", 14.4, -7.0, .9, 0], ["~banana", 16.3, -9.2, 1.0, 1], ["~mango", 16.8, -10.4, 1.0, 1]]
LIFE[0] = later(LIFE[0], {"fruit_seller": 17.55, "visitor_child": 19.0, "ducks": 18.4}) + [["student_girl", 15.0, -5.6, "stay", 10, ["read", "look", "idle"], 1], ["goat", 13.8, -6.0, "roam", 40, ["look"], 0]]
HIGH = {"mango", "jackfruit", "krishnachura", "tree_round", "coconut", "coconut_b", "banana", "taal", "bamboo", "shade_tree", "jhau"}


def solid(k):
    """Circles that plants keep out of, from every place where this kind of section comes by."""
    out = []
    size = {"mosque": 4.4, "maktab": 3.8, "station": 6.4, "library": 4.2, "lighthouse": 4.2, "tea_mound": 8.0, "windmill": 2.4, "ruin_gate": 3.4, "fair_tent": 2.6, "wheel_stand": 4.0, "fence": 1.3}
    for one in THINGS[k]:
        r = size.get(one[0], 3.0 if one[0].startswith(("house", "shop")) else 1.5) * one[3]; out.append((spot_x(k, one[1]) % P, one[2], r))
    return out


def plants(k, kind):
    rd = random.Random(k * 31 + kind * 7 + 5); out = []; taken = []; keep = solid(k)
    for name, many, a, b, s0, s1, rule in PLANTS[k]:
        done = 0
        for _ in range(many * 40):
            if done >= many: break
            x, r = rd.uniform(.2, T - .2), rd.uniform(min(a, b), max(a, b)); X = kind * T + x; z = r + way_z(k, X) * smooth(12, 4, abs(r)); d = bank(k, X, z); big = name in HIGH; s = rd.uniform(s0, s1); room = 1.5 * s if big else .35
            if z > 13 or (rule == "land" and d < (1.1 if big else .45)) or (rule == "bank" and not .0 < d < .55) or (rule == "water" and d > -.75): continue
            if rule != "water" and abs(z - way_z(k, X)) < 1.45: continue
            if any(abs(X - q) < 2.6 and abs(z - way_z(k, q)) < 1.9 for q in bridges(k)): continue
            if any(math.hypot(min(abs(X - q), P - abs(X - q)), z - w) < c + room * .6 for q, w, c in keep if c): continue
            if any(math.hypot(x - q, z - w) < c + room for q, w, c in taken): continue
            if big: taken.append((x, z, room))
            out.append([name, round(x, 2), round(-.20 if rule == "water" else height(k, X, z, d) - .03, 2), round(z, 2), round(s, 2), round(rd.uniform(0, 6.28), 1)]); done += 1
    return out


def write():
    root = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", ".."); num = lambda v: json.dumps(v, ensure_ascii=False)
    L = ["extends RefCounted", "## Written by tools/blender/nature/map_plan.py: the mission maps of the seven Worlds. Change the plan there, not here.", "", "const SECTION := %.1f" % T, "const WORLDS := {"]
    for k, id in enumerate(IDS):
        n = COUNT[k]; L.append('\t"%s": {' % id); xs = [node_x(k, i) for i in range(n)]
        L.append('\t\t"nodes": %s,' % num([[round(x, 2), round(way_z(k, x), 2)] for x in xs])); lo, hi = -24, int((xs[-1] + 24) * 2.5)
        L.append('\t\t"way": %s,' % num([round(way_z(k, x * .4), 2) for x in range(int(lo * 2.5), hi)])); L.append('\t\t"way_from": %.1f,' % lo)
        B = [q + P * j for j in range(-1, 3) for q in bridges(k) if lo < q + P * j < xs[-1] + 24]; L.append('\t\t"bridges": %s,' % num([[round(b, 2), round(way_z(k, b), 2), round(-math.atan2(way_z(k, b + .1) - way_z(k, b - .1), .2), 3)] for b in B]))
        things = []
        for one in THINGS[k]:
            x = spot_x(k, one[1]); z = one[2]
            if one[3] < .01: continue
            things.append([one[0], round(x, 2), round(height(k, x, z, max(0, bank(k, x, z))) + (one[5] if len(one) > 5 else 0) - .03, 2), z, one[3], one[4]])
        L.append('\t\t"things": %s,' % num(things))
        rice = []
        for a, b, z0, z1, ripe in FIELDS[k]:
            x0, x1 = spot_x(k, a), spot_x(k, b); nx, nz = max(1, round((x1 - x0) / 2.1)), max(1, round(abs(z1 - z0) / .85))
            for i in range(nx):
                for j in range(nz + 1):
                    x, z = x0 + (x1 - x0) * (i + .5) / nx + .3 * (j % 2), z0 + (z1 - z0) * j / nz
                    if bank(k, x, z) > .7: rice.append([round(x, 2), round(height(k, x, z) - .05, 2), round(z, 2), ripe])
        L.append('\t\t"rice": %s,' % num(rice))
        life = []
        for one in LIFE[k]:
            x = spot_x(k, one[1]); water = one[0] in ("ducks", "sail_boat", "boat", "sea_boat"); life.append([one[0], round(x, 2), -.26 if water else round(height(k, x, one[2], max(0, bank(k, x, one[2]))) + (.95 if one[0] == "seagull" else .42 if one[0] == "fisherman" else .56 if k == 5 and one[2] == -8.4 or k == 5 and one[2] == -8.3 else 0), 2)] + one[2:])
        L.append('\t\t"life": %s,' % num(life)); L.append('\t\t"plants": %s,' % num([plants(k, q) for q in range(3)])); L.append("\t},")
    L += ["}", ""]; open(os.path.join(root, "scripts", "learning", "premium", "map_lands.gd"), "w", encoding="utf-8", newline="\n").write("\n".join(L))


def check():
    """What is wrong: the road in the water without a bridge, somebody on the road or in the water, a house on the bank."""
    bad = []
    for k in range(7):
        for i in range(int(P / .2)):
            x = i * .2
            if all(abs(x - b) > 1.75 for b in bridges(k)) and bank(k, x, way_z(k, x)) < .35: bad.append((IDS[k], "road", round(x, 1)))
        for one in LIFE[k]:
            x = spot_x(k, one[1]); d = bank(k, x, one[2]); wet = one[0] in ("ducks", "sail_boat", "boat", "sea_boat"); off = abs(one[2] - way_z(k, x))
            if (d > -.8 if wet else one[0] not in ("fisherman", "seagull") and (d < .3 or off < 1.6)): bad.append((IDS[k], one[:3], round(d, 2), round(off, 2)))
        for one in THINGS[k]:
            x = spot_x(k, one[1]); d = bank(k, x, one[2])
            if one[3] > .01 and (abs(one[2] - way_z(k, x)) < 1.7 or d < 1.2 and one[0].startswith(("mosque", "maktab", "station", "library", "tea_m", "windmill", "minaret", "house", "shop", "stall", "hay", "well", "flower", "fair"))): bad.append((IDS[k], one[:3], round(d, 2)))
    return bad


if __name__ == "__main__":
    bad = check(); print(*bad, sep="\n"); assert not bad; write(); print("map_lands.gd written")
