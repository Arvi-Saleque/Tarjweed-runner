extends RefCounted
## VillageMap - what stands where in "আমার গ্রাম". The river, the roads and the fields are painted by
## tools/blender/places/village_plan.py: a change there needs one here.
## Godot axes: x to the right, z toward the child. The child's own meadow lies round the origin, just where
## it was in the older village, so everything a child has put down keeps its place.

const DIR := "res://assets/premium/myvillage/"
## West and north edge of the painted map and its side.
const BOX := Vector3(-52.0, -64.0, 104.0)
## Where one can walk: west and north edge, metres a cell (T_Walk.png has a dot for every cell).
const WALK := Vector3(-38.0, -50.0, 0.5)
## The home pond: middle, half length, half width.
const POND := [Vector3(-7.2, 0.0, 1.6), 3.2, 1.8]
## The river's middle line: x, z, half width.
const RIVER: Array[Vector3] = [Vector3(-46, -35, 4.2), Vector3(-30, -30, 3.7), Vector3(-16, -25.6, 3.4), Vector3(-3, -23, 3.2), Vector3(8, -20.6, 3.0), Vector3(16.5, -15.5, 2.45), Vector3(22.5, -9, 3.0), Vector3(28, -2, 3.6), Vector3(33, 7, 4.2), Vector3(37, 17, 5.0), Vector3(42, 30, 6.5)]
## The bamboo bridge: middle, turn, half length of its way.
const BRIDGE := [Vector3(16.5, 0.0, -15.5), 0.899, 3.2]
const RAIL_Z := -49.2
const START := Vector3(10.4, 0.0, 9.8)
## The reading room the child has built (level 1.19): middle, turn, size.
const LIBRARY := [Vector3(17.1, 0.0, 16.0), -0.35, 0.46]

## Every step of the village story and where it stands: the middle of its scene (as in
## CelebrationPlace.SCENES, so that the village shows just what the celebration showed), turn, size.
const SPOTS := {
	"m_bridge": [Vector3(16.5, 0, -15.5), 0.899, 1.12],
	"m_nest": [Vector3(3.8, 0, 14.6), 0.5, 1.0],
	"m_pond": [Vector3(-7.4, 0, 2.2), 0.0, 0.66],
	"m_treasure": [Vector3(-13.6, 0, -13.0), 0.3, 1.0],
	"m_house": [Vector3(3.0, 0, -11.4), 0.06, 1.0],
	"m_shop": [Vector3(31.0, 0, -15.8), -0.55, 1.0],
	"m_ghat": [Vector3(26.2, 0, -5.4), -0.62, 1.0],
	"m_orchard": [Vector3(-24.4, 0, -4.4), 0.5, 1.15],
	"m_station": [Vector3(24.0, 0, -47.6), 0.0, 1.35],
	"m_playground": [Vector3(-3.6, 0, 11.2), 0.0, 1.0],
	"m_repair": [Vector3(-22.6, 0, 4.6), 0.75, 1.0],
	"m_lamps": [Vector3(0, 0, 0), 0.0, 1.0],
	"m_island": [Vector3(32.4, 0, 5.8), 0.0, 1.0],
	"m_garden": [Vector3(-6.0, 0, -12.0), 0.05, 1.0],
	"m_fair": [Vector3(39.4, 0, -20.0), -0.35, 1.0],
	"m_lights": [Vector3(13.2, 0, 3.0), 0.15, 1.0],
	"m_festival": [Vector3(34.6, 0, -29.6), -0.20, 1.1],
	"m2_boats": [Vector3(22.4, 0, -9.2), -0.90, 0.85],
	"m2_kites": [Vector3(-13.4, 0, 14.0), 0.2, 1.1],
	"m2_maktab": [Vector3(11.8, 0, -35.2), 0.05, 1.05],
	"m2_lanterns": [Vector3(25.2, 0, -19.0), 0.1, 0.95],
	"m2_boatrace": [Vector3(-4.0, 0, -23.6), -0.20, 1.0],
	"m2_gate": [Vector3(14.6, 0, -4.4), 0.05, 0.98],
	"m3_stars": [Vector3(8.2, 0, -13.6), 0.1, 1.0],
	"m3_door": [Vector3(19.4, 0, 1.6), -0.6, 0.95],
	"m3_tower": [Vector3(8.6, 0, -22.4), -0.25, 1.0],
	"m4_flowers": [Vector3(16.8, 0, 8.4), -0.2, 0.8],
	"m4_swings": [Vector3(-10.6, 0, 11.6), 0.15, 1.0],
	"m4_bells": [Vector3(19.0, 0, -31.4), 0.0, 1.0],
	"m4_school": [Vector3(3.6, 0, -39.6), 0.1, 1.05],
	"m5_flags": [Vector3(-0.8, 0, -35.2), -0.2, 1.0],
	"m5_drums": [Vector3(27.6, 0, -29.0), 0.2, 0.9],
	"m5_hill": [Vector3(-26.0, 0, 11.6), 0.5, 1.15],
	"m6_sign": [Vector3(11.0, 0, -10.8), 0.25, 0.85],
	"m6_stall": [Vector3(35.8, 0, -9.6), -0.75, 1.0],
	"m6_field": [Vector3(-17.8, 0, -35.8), 0.2, 1.1],
	"m7_poles": [Vector3(-15.4, 0, 0.6), 0.6, 0.85],
	"m7_kite": [Vector3(0.6, 0, 17.0), 0.0, 1.15],
	"m7_minaret": [Vector3(-3.6, 0, -43.0), 0.0, 1.05],
}
## What a scene stands on, where nobody walks through: [x, z, half width, half depth] from the scene's middle.
const SOLID := {
	"m_nest": [[1.3, -1.9, 0.5, 0.5], [-0.5, 0.5, 0.4, 0.4], [2.1, 0.8, 0.8, 0.4]], "m_treasure": [[-0.3, 0.1, 1.5, 1.1]], "m_house": [[0.1, -1.6, 2.9, 2.9], [2.6, 1.2, 0.7, 0.5]],
	"m_shop": [[-0.1, -0.8, 2.2, 1.9], [2.4, 0.7, 0.6, 0.5]], "m_ghat": [], "m_orchard": [[-1.5, -1.4, 0.4, 0.4], [1.0, -1.0, 0.4, 0.4], [3.3, -2.4, 0.4, 0.4], [-0.2, 1.4, 0.8, 0.8]],
	"m_station": [[1.1, -2.4, 4.0, 1.4]], "m_playground": [[-1.3, 0.0, 1.4, 0.5], [1.6, -0.6, 1.6, 0.7]], "m_repair": [[0.2, -1.7, 2.8, 2.6], [-0.4, 1.5, 2.5, 0.2]],
	"m_garden": [[-1.5, 0.9, 1.4, 1.0], [1.4, 0.7, 1.4, 1.0], [-0.1, -1.3, 1.4, 1.0]], "m_fair": [[-1.4, -0.6, 1.7, 1.3], [2.0, -0.8, 1.7, 1.3]],
	"m_festival": [[1.1, -3.4, 2.6, 1.6], [-1.4, -1.4, 1.9, 1.9]], "m2_maktab": [[0.5, -2.1, 2.6, 2.6], [-1.4, 1.2, 1.0, 0.3]], "m2_lanterns": [[1.4, -1.6, 1.7, 1.5]],
	"m2_gate": [[-2.2, -0.5, 0.35, 0.6], [2.2, -0.5, 0.35, 0.6]], "m3_door": [[0.0, 0.0, 1.5, 0.5]], "m3_tower": [[-0.1, -1.9, 0.9, 0.9]], "m4_flowers": [],
	"m4_swings": [[0.0, 0.0, 2.8, 0.5]], "m4_bells": [[-1.8, 0.1, 0.3, 0.4], [1.8, 0.1, 0.3, 0.4]], "m4_school": [[0.8, -1.8, 2.8, 2.6], [-1.4, 1.2, 1.0, 0.3]], "m5_drums": [[-1.0, 1.3, 0.9, 0.7], [1.0, 1.3, 0.9, 0.7]],
	"m5_hill": [[0.1, -0.4, 2.7, 2.4]], "m6_sign": [[-0.1, 0.5, 1.3, 0.3]], "m6_stall": [[0.2, -0.9, 1.9, 1.5], [-0.4, 1.2, 1.1, 0.5]], "m6_field": [[-1.6, -0.4, 0.8, 0.8], [0.5, -1.2, 0.9, 0.9], [2.6, -0.5, 0.8, 0.8]],
	"m7_minaret": [[0.0, -1.6, 0.8, 0.8]],
}
## How high these stand (metres), so that the view goes over them when they come between.
const TALL := {"m_nest": 5.0, "m_house": 4.4, "m_shop": 3.8, "m_orchard": 4.4, "m_station": 5.0, "m_playground": 3.2, "m_repair": 4.0, "m_fair": 3.0, "m_festival": 5.2, "m2_maktab": 6.0, "m2_lanterns": 3.4, "m2_gate": 4.2, "m3_door": 3.6,
	"m3_tower": 4.6, "m4_swings": 2.8, "m4_bells": 3.8, "m4_school": 4.6, "m6_stall": 3.0, "m7_minaret": 6.0}
## What a model hides of what is behind it: a drum of this half width, from this high to this high (measured on the models).
const SHAPE := {"mosque": [4.4, 0.0, 6.0], "house_mud_a": [3.2, 0.0, 3.2], "house_mud_b": [3.0, 0.0, 3.3], "house_tin_a": [3.3, 0.0, 3.5], "house_tin_c": [3.0, 0.0, 3.6], "house_tin_d": [2.8, 0.0, 3.2], "haystack": [1.0, 0.0, 2.5], "fishing_macha": [1.9, 0.0, 3.0],
	"mango": [2.5, 1.7, 4.3], "jackfruit": [2.0, 2.3, 5.2], "krishnachura": [2.6, 2.2, 4.4], "coconut": [2.9, 4.2, 6.4], "coconut_b": [3.5, 2.9, 5.0], "banana": [1.5, 0.0, 2.9], "taal": [1.8, 4.4, 6.9], "bamboo": [2.2, 0.0, 5.4], "tree_round": [2.0, 0.0, 4.0], "tree_tall": [1.7, 3.0, 6.1]}
## Lamps along the roads (they come with "m_lamps").
const LAMPS: Array[Vector3] = [Vector3(9.4, 0, 9.0), Vector3(16.2, 0, -8.6), Vector3(19.0, 0, -22.0), Vector3(27.2, 0, -21.9), Vector3(13.8, 0, -27.0), Vector3(-1.0, 0, -9.8)]

## What always stands: [set, model, x, z, size, turn, how wide the trunk or wall is (0: one walks through)].
const STILL: Array = [
	# The mosque, and homes at the edges.
	["village", "mosque", -10.4, -43.6, 0.95, 0.18, 3.6], ["village", "house_mud_b", -28.6, -1.4, 1.0, 0.9, 2.9], ["village", "house_tin_c", -31.0, 6.6, 1.0, 1.2, 2.9], ["village", "house_mud_a", 40.6, -13.2, 1.0, -0.9, 2.9], ["village", "house_tin_d", 43.6, -24.8, 1.0, -0.6, 2.9],
	["village", "house_mud_b", 33.4, -42.6, 1.0, -0.3, 2.9], ["village", "house_tin_a", -18.4, -47.2, 1.0, 0.3, 2.9], ["village", "well", -25.0, -8.6, 0.8, 0.4, 0.9], ["village", "haystack", -25.4, 1.4, 0.85, 0.0, 0.9], ["village", "haystack", -27.2, 3.4, 0.7, 1.0, 0.8], ["village", "haystack", 38.2, -40.8, 0.8, 0.0, 0.9],
	["village", "bench", 16.6, 2.6, 1.0, -1.2, 0.6], ["village", "clay_pots", -26.0, -0.2, 1.0, 0.0, 0.7], ["village", "fishing_macha", 21.8, 6.6, 0.9, 1.9, 0.9], ["village", "nouka", 24.6, 6.8, 0.62, 1.2, 0.0],
	# Big trees: by the road where the child comes in, and round the meadow.
	["nature", "mango", 20.8, 15.8, 1.15, 0.6, 0.6], ["nature", "mango", -13.0, 6.0, 1.0, 1.6, 0.5], ["nature", "jackfruit", 9.2, -12.6, 1.0, 0.3, 0.5], ["nature", "krishnachura", -16.4, -17.0, 1.15, 0.0, 0.5], ["nature", "coconut", 17.6, 5.6, 1.05, 2.4, 0.4],
	["nature", "coconut", 18.4, -4.6, 1.1, 0.7, 0.4], ["nature", "coconut_b", 21.2, 3.8, 1.1, 0.0, 0.4], ["nature", "banana", 7.6, -14.8, 0.95, 0.0, 0.6], ["nature", "banana", -1.4, -14.6, 0.95, 1.2, 0.6], ["nature", "taal", -19.6, 8.4, 1.0, 0.0, 0.4], ["nature", "taal", 12.6, 17.6, 1.0, 0.0, 0.4],
	["nature", "bamboo", -21.4, -20.6, 1.1, 0.0, 1.4], ["nature", "bamboo", -31.4, -5.6, 1.1, 1.0, 1.4], ["nature", "tree_round", 19.6, 11.8, 1.0, 0.0, 0.5], ["nature", "tree_tall", -9.6, 18.4, 1.0, 0.0, 0.5], ["nature", "mango", 12.4, 22.8, 1.1, 0.0, 0.5], ["nature", "banana", -16.2, 13.8, 0.9, 0.5, 0.6],
	["nature", "coconut", -5.4, -17.6, 1.05, 1.1, 0.4], ["nature", "tree_round", 2.2, -17.4, 1.0, 0.0, 0.5],
	# Across the river.
	["nature", "krishnachura", 5.4, -29.0, 1.15, 0.4, 0.5], ["nature", "mango", 24.4, -27.4, 1.0, 0.0, 0.5], ["nature", "coconut", 21.6, -14.6, 1.1, 2.0, 0.4], ["nature", "coconut_b", 34.8, -5.4, 1.1, 0.4, 0.4], ["nature", "banana", 38.6, -9.0, 0.95, 0.0, 0.6], ["nature", "taal", 17.0, -37.6, 1.05, 0.0, 0.4],
	["nature", "tree_round", 14.4, -30.6, 1.0, 0.8, 0.5], ["nature", "jackfruit", -14.6, -38.6, 1.0, 0.0, 0.5], ["nature", "coconut", -5.6, -31.4, 1.05, 0.2, 0.4], ["nature", "mango", 29.8, -37.4, 1.05, 1.0, 0.5], ["nature", "tree_tall", 40.4, -29.0, 1.05, 0.0, 0.5], ["nature", "bamboo", 45.4, -17.6, 1.1, 0.0, 1.4],
	["nature", "banana", -12.4, -31.6, 0.9, 0.0, 0.6], ["nature", "taal", 33.0, -47.0, 1.0, 0.0, 0.4], ["nature", "coconut", 15.6, -44.4, 1.05, 0.9, 0.4], ["nature", "krishnachura", 42.4, -5.8, 1.1, 0.0, 0.5], ["nature", "tree_round", 38.6, -1.4, 1.0, 0.0, 0.5], ["nature", "coconut", 8.4, -44.6, 1.0, 0.0, 0.4],
	# Along the water: stones, reeds, leaves, lilies.
	["nature", "rock_a", 12.2, -16.4, 1.3, 0.0, 0.5], ["nature", "rock_b", 18.2, -9.6, 1.2, 0.6, 0.5], ["nature", "rock_a", 21.6, -18.0, 1.1, 1.0, 0.5], ["nature", "rock_c", 23.2, -0.2, 1.3, 0.0, 0.5], ["nature", "rock_a", 25.0, 3.8, 1.2, 2.0, 0.5], ["nature", "reed", 13.0, -15.2, 0.95, 0.0, 0.0], ["nature", "reed", 19.0, -8.2, 0.9, 1.0, 0.0],
	["nature", "reed", 24.0, 1.8, 1.0, 2.0, 0.0], ["nature", "reed", 27.6, 8.6, 1.1, 0.0, 0.0], ["nature", "kash", 5.0, -17.4, 1.0, 0.0, 0.0], ["nature", "kash", 6.4, -17.0, 0.9, 1.0, 0.0], ["nature", "kash", 21.2, -20.0, 1.0, 0.0, 0.0], ["nature", "taro", 20.6, -6.0, 1.1, 0.0, 0.0], ["nature", "taro", 22.8, -14.6, 1.1, 1.4, 0.0],
	["nature", "taro", -4.0, 3.6, 0.8, 0.0, 0.0], ["nature", "reed", -10.8, 0.4, 0.7, 0.0, 0.0], ["nature", "reed", -9.6, 3.8, 0.7, 1.0, 0.0], ["nature", "fern", -4.2, 0.0, 0.7, 0.0, 0.0], ["nature", "kash", -14.6, -21.2, 1.0, 0.0, 0.0], ["nature", "kash", -26.0, -25.0, 1.1, 0.0, 0.0], ["nature", "reed", -2.0, -26.8, 1.0, 0.0, 0.0],
	["nature", "rock_b", -8.4, -20.4, 1.3, 0.0, 0.5], ["nature", "rock_c", 32.2, -3.6, 1.2, 0.0, 0.5], ["nature", "taro", 31.4, -5.2, 1.0, 0.0, 0.0], ["nature", "reed", 35.8, 1.4, 1.0, 0.0, 0.0],
	["water", "lily", 19.6, -12.8, 1.4, 0.0, 0.0], ["water", "lily", 23.8, -5.8, 1.5, 1.0, 0.0], ["water", "lily", 12.4, -18.4, 1.3, 2.0, 0.0], ["water", "lily_pad", 20.4, -10.6, 0.9, 0.0, 0.0], ["water", "lily", 27.4, 1.8, 1.5, 0.0, 0.0], ["water", "lily", 0.2, -21.6, 1.4, 0.0, 0.0], ["water", "lily_pad", 25.2, -3.2, 0.9, 2.0, 0.0], ["water", "lily", -8.9, 2.0, 0.7, 0.0, 0.0],
]
const FENCES: Array = [[-20.6, -11.4, 0.1], [-23.0, -11.2, -0.1], [-25.4, -12.0, 0.35], [40.0, -30.4, 0.0], [42.4, -30.6, 0.1], [-20.4, -33.2, 0.0], [-22.8, -33.4, 0.1]]
## Rice and mustard: x, z, 0 green, 1 golden, 2 young (half 2.6 x 1.9 m each).
const PADDY: Array[Vector3] = [Vector3(-34, -19, 0), Vector3(-28, -19.6, 1), Vector3(-34, -14.4, 2), Vector3(-28, -15, 0), Vector3(-22.4, -15.6, 1), Vector3(-34, -9.8, 0), Vector3(-28, -10.4, 2), Vector3(42, -38, 1), Vector3(36, -38, 0), Vector3(42, -33.4, 0), Vector3(36, -33.4, 2), Vector3(48, -36, 0),
	Vector3(48, -31, 1), Vector3(6, -47, 1), Vector3(0, -47.6, 0), Vector3(-22, -36, 0), Vector3(-28, -37, 1), Vector3(-22, -41, 2), Vector3(-28, -42, 0)]

## Who lives here from the first day: [middle, turn, folk as in StageLife, seen from there]. Places are from the middle.
const ALWAYS := {
	"yard": [Vector3(3.0, 0, -7.4), 0.0, [["hen", Vector3(-3.6, 0, 0.6), "roam", {"size": 1.5, "round": 1.0, "clips": ["flap", "eat"]}, true], ["chick", Vector3(-3.0, 0, 1.0), "roam", {"size": 1.5, "round": 0.9, "clips": ["eat"]}, true], ["chick", Vector3(-4.1, 0, 1.2), "roam", {"size": 1.5, "round": 0.9, "clips": ["eat"]}, false],
		["cat", Vector3(4.4, 0, 1.6), "stay", {"size": 1.4, "face": -30, "clips": ["sit", "sit", "stretch"]}, false]]],
	"west": [Vector3(-26.0, 0, -9.0), 0.0, [["farmer", Vector3(-1.8, 0, -8.6), "stay", {"face": 60, "clips": ["harvest", "harvest", "look"]}, true], ["farmer", Vector3(-4.6, 0, -4.0), "stay", {"face": 90, "clips": ["plant", "plant", "look"]}, false], ["cow", Vector3(5.6, 0, 1.4), "roam", {"size": 1.05, "round": 1.6, "hungry": 0.8, "clips": ["look"]}, true],
		["calf", Vector3(7.2, 0, 2.4), "roam", {"round": 1.4, "clips": ["look"]}, true], ["egret", Vector3(2.4, 0, -2.0), "perch", {"size": 1.2, "spots": [Vector3(2.4, 0, -2.0), Vector3(-5.0, 0, -7.0), Vector3(4.6, 0, -9.6)], "rest": [8.0, 16.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, true]]],
	"pasture": [Vector3(-20.0, 0, 13.0), 0.0, [["goat", Vector3(1.0, 0, -2.0), "roam", {"size": 1.25, "round": 1.4, "hungry": 0.8}, true], ["kid", Vector3(2.2, 0, -1.0), "roam", {"size": 1.25, "round": 1.2, "clips": ["jump", "eat"]}, true], ["student_boy", Vector3(-1.4, 0, -2.6), "stay", {"face": 40, "clips": ["look", "wave", "idle"]}, true]]],
	"mosque": [Vector3(-8.6, 0, -37.2), 0.0, [["imam", Vector3(-1.6, 0, -0.6), "stay", {"face": 20, "clips": ["talk", "salam", "look", "idle"]}, true], ["elder", Vector3(-0.2, 0, -0.9), "stay", {"face": -40, "clips": ["old", "old"]}, true],
		["student_boy", Vector3(2.4, 0, 0.6), "route", {"path": [Vector3(2.4, 0, 0.6), Vector3(12.0, 0, 4.0), Vector3(20.4, 0, 6.6)], "walk": "walk_book", "back": "look", "pause": [3.0, 6.0]}, true]]],
	"river": [Vector3(20.0, 0, -4.0), 0.0, [["fisherman", Vector3(2.2, 0, 9.4), "stay", {"face": 70, "clips": ["look", "idle", "cast"]}, true]]],
	"road": [Vector3(13.0, 0, 6.0), 0.0, [["mother", Vector3(-1.0, 0, 14.0), "route", {"path": [Vector3(-7.0, 0, 13.0), Vector3(-3.6, 0, 5.4), Vector3(0.6, 0, -1.6), Vector3(1.9, 0, -9.0), Vector3(1.4, 0, -14.0)], "walk": "hand", "back": "talk", "pause": [4.0, 7.0], "tempo": 0.82}, true]]],
	"east": [Vector3(40.0, 0, -31.0), 0.0, [["farmer", Vector3(-1.2, 0, -5.0), "stay", {"face": 40, "clips": ["harvest", "look", "harvest"]}, true], ["cow", Vector3(5.0, 0, 5.2), "roam", {"size": 1.05, "round": 1.4, "hungry": 0.9, "clips": ["look"]}, false]]],
}


## A place of the older village's save (x 0..1480, y 232..548) and the ground.
const SAVE_W := 1480.0
const SAVE_TOP := 232.0
const SAVE_BOTTOM := 548.0
const X_SPAN := 24.0
const Z_FAR := -6.5
const Z_NEAR := 4.5
