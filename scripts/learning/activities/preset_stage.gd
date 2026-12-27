extends "res://scripts/learning/activities/place_stage.gd"
## PresetStage - the places many learning games share (see StagePresets): the
## courtyard, the lane, the orchard, the valley after rain, the river bank,
## the sky over the fields, the garden of hedges, the summer night and the old
## garden with its mysterious doors. Painted land, soft painted shadows, the
## village's own models; people and animals come from StageLife.FOLK.
##
## Every place is one table below; tools/blender/places/plan.py reads them and
## paints assets/premium/games/T_<name>.png.
##   places: [set, model, x, z, size, turn, how wide its soft shadow is]
##   paths:  [[[x, z] ...], half width]     yards: [x, z, radius]

const DIR := "res://assets/premium/games/"

const YARD := {
	"view": [Vector3(0.0, 6.0, 15.0), Vector3(0.0, 1.6, -3.0), 44.0], "mood": "clear", "grass": [90, 4.6, 8.4],
	"places": [
		["village", "house_mud_a", -10.2, -9.2, 1.15, 0.50, 3.0], ["village", "house_tin_b", 9.8, -13.4, 1.15, -0.35, 3.0], ["village", "haystack", -14.4, -3.6, 1.15, 0.0, 1.5],
		["village", "well", 4.4, -9.6, 1.05, 0.2, 1.4], ["village", "tubewell", -5.2, -7.6, 1.1, 0.4, 0.9], ["village", "clay_pots", -6.9, -5.6, 1.0, 0.5, 0.8], ["village", "veg_bed", 13.4, -3.2, 1.05, -0.5, 0.0],
		["village", "seesaw", 6.6, -6.8, 1.0, 0.3, 1.0], ["village", "fence", -1.6, -11.6, 1.0, 0.05, 0.7], ["village", "fence", 0.9, -11.6, 1.0, -0.05, 0.7], ["village", "fence", 13.6, -6.4, 1.0, 0.1, 0.7],
		["nature", "mango", 11.8, -8.4, 1.35, 0.4, 2.7], ["nature", "jackfruit", 1.6, -15.4, 1.45, 1.0, 2.4], ["nature", "mango", -4.4, -15.0, 1.45, 2.0, 2.7], ["nature", "banana", -15.4, -8.2, 1.2, 0.3, 1.4],
		["nature", "banana", -13.6, -10.8, 1.15, 1.3, 1.4], ["nature", "coconut", 6.4, -12.0, 1.2, 2.6, 1.5], ["nature", "coconut_b", -12.4, -13.2, 1.2, 0.2, 1.5], ["nature", "bamboo", -19.0, -13.0, 1.4, 0.5, 2.0],
		["nature", "krishnachura", 17.0, -14.0, 1.45, 2.4, 2.7], ["nature", "bush_hibiscus", -4.0, -9.2, 1.0, 1.2, 1.0], ["nature", "bush_pink", 7.6, -10.0, 1.0, 0.7, 1.0], ["nature", "bush", -12.0, -5.4, 1.1, 0.2, 1.1],
		["nature", "bush_hibiscus", 15.4, -5.4, 1.0, 0.4, 1.0], ["nature", "taro", 5.6, -8.2, 0.9, 0.4, 0.5], ["nature", "fern", -16.0, -1.4, 1.1, 0.4, 0.5],
	],
	"paths": [[[[-7.4, -5.8], [-3.0, -3.0], [0.0, 0.0]], 1.0], [[[0.0, 0.0], [3.4, -5.6], [4.0, -9.0], [8.0, -11.6]], 0.7]],
	"yards": [[0.0, 0.4, 7.4], [-9.0, -6.4, 2.8]],
}
const LANE := {
	"view": [Vector3(0.0, 3.2, 9.5), Vector3(0.0, 1.6, -2.0), 46.0], "mood": "morning", "grass": [80, 4.2, 6.4],
	"places": [
		["village", "house_tin_a", -15.6, -9.6, 1.0, 0.30, 3.0], ["village", "house_mud_b", -7.8, -10.6, 1.05, 0.12, 3.0], ["village", "shop_tea", 0.2, -10.0, 1.0, 0.0, 2.4], ["village", "house_tin_b", 8.0, -10.8, 1.05, -0.12, 3.0],
		["village", "house_mud_a", 15.8, -9.8, 1.0, -0.30, 3.0], ["village", "lantern_post", -6.6, -3.6, 1.15, 0.0, 0.4], ["village", "lantern_post", 6.6, -3.6, 1.15, 3.1, 0.4], ["village", "clay_pots", 9.4, -5.6, 1.0, 0.4, 0.8],
		["village", "fence", -11.4, -4.6, 1.0, 0.0, 0.7], ["village", "fence", -8.9, -4.6, 1.0, 0.0, 0.7], ["village", "fence", 8.9, -4.6, 1.0, 0.0, 0.7], ["village", "fence", 11.4, -4.6, 1.0, 0.0, 0.7],
		["village", "bird_house", 11.0, -3.4, 1.1, -0.3, 0.4], ["village", "flower_bed", -10.6, -6.2, 1.0, 0.1, 0.0],
		["nature", "mango", -11.8, -15.4, 1.5, 0.4, 2.7], ["nature", "krishnachura", 4.2, -16.6, 1.5, 2.4, 2.7], ["nature", "jackfruit", 12.4, -16.0, 1.45, 1.0, 2.4], ["nature", "coconut", -4.0, -13.0, 1.2, 2.6, 1.5],
		["nature", "coconut_b", 11.8, -12.4, 1.2, 0.2, 1.5], ["nature", "banana", -12.2, -8.4, 1.15, 0.3, 1.4], ["nature", "banana", 12.0, -8.0, 1.15, 1.3, 1.4], ["nature", "bush_pink", -4.4, -5.6, 0.95, 0.7, 1.0],
		["nature", "bush_hibiscus", 4.6, -5.6, 0.95, 1.2, 1.0], ["nature", "bush", 14.4, -4.0, 1.1, 0.2, 1.1], ["nature", "bush", -14.4, -4.2, 1.1, 1.2, 1.1],
	],
	"paths": [[[[-32.0, 1.4], [32.0, 1.4]], 1.9], [[[0.0, 0.8], [0.2, -8.0]], 1.0], [[[-7.8, 0.6], [-7.8, -8.4]], 0.5], [[[8.0, 0.6], [8.0, -8.6]], 0.5]],
	"yards": [[0.0, -1.0, 6.4]],
}
const ORCHARD := {
	"view": [Vector3(0.0, 4.6, 11.5), Vector3(0.0, 2.2, -2.0), 46.0], "mood": "clear", "grass": [110, 3.8, 6.8],
	"places": [
		["nature", "mango", -14.0, -12.6, 1.5, 0.0, 2.7], ["nature", "jackfruit", -7.6, -15.0, 1.5, 1.0, 2.4], ["nature", "mango", -0.4, -14.0, 1.5, 2.0, 2.7], ["nature", "jackfruit", 7.0, -15.4, 1.5, 3.0, 2.4], ["nature", "mango", 14.0, -12.8, 1.5, 4.0, 2.7],
		["nature", "guava_tree", -9.4, -6.4, 1.35, 0.4, 1.7], ["nature", "guava_tree", 9.8, -6.8, 1.35, 1.9, 1.7], ["nature", "banana", -13.6, -5.0, 1.2, 0.3, 1.4], ["nature", "banana", 14.2, -4.6, 1.2, 1.3, 1.4],
		["nature", "coconut", 17.6, -10.0, 1.2, 2.6, 1.5], ["nature", "coconut_b", -18.0, -9.0, 1.2, 0.2, 1.5], ["nature", "bush_hibiscus", -5.6, -9.2, 1.0, 1.2, 1.0], ["nature", "bush_pink", 5.4, -9.0, 1.0, 0.7, 1.0],
		["village", "fence", -11.6, -9.4, 1.0, 0.0, 0.7], ["village", "fence", -9.1, -9.4, 1.0, 0.0, 0.7], ["village", "fence", -2.6, -9.4, 1.0, 0.0, 0.7], ["village", "fence", 2.4, -9.4, 1.0, 0.0, 0.7], ["village", "fence", 9.0, -9.4, 1.0, 0.0, 0.7], ["village", "fence", 11.6, -9.4, 1.0, 0.0, 0.7],
		["village", "house_mud_b", -15.6, -17.2, 1.1, 0.4, 3.0], ["village", "haystack", 12.2, -8.0, 1.0, 0.0, 1.4], ["village", "well", -6.0, -5.2, 0.95, 0.3, 1.3],
	],
	"paths": [[[[0.2, 6.0], [0.0, 1.0], [-0.2, -9.6], [0.4, -13.0]], 0.8], [[[-4.6, 2.4], [0.0, 2.6], [3.6, 2.4]], 0.9]],
	"yards": [[0.4, 0.8, 4.2]],
}
const VALLEY := {
	"view": [Vector3(0.0, 4.0, 12.0), Vector3(0.0, 3.4, -4.0), 52.0], "mood": "rain", "grass": [100, 1.6, 7.6],
	"water": [Vector3(0.0, 0.03, -8.4), Vector2(9.0, 3.6), true],
	"places": [
		["village", "house_tin_a", -9.4, -10.6, 1.05, 0.45, 3.0], ["village", "house_mud_a", -15.4, -12.4, 1.1, 0.55, 3.0], ["village", "haystack", 8.2, -10.2, 1.1, 0.0, 1.5], ["village", "fence", 6.8, -6.0, 1.0, 0.1, 0.7], ["village", "fence", 9.3, -5.8, 1.0, 0.1, 0.7],
		["village", "boat", 1.6, -8.0, 0.8, 0.25, 0.0], ["village", "bench", -5.6, -5.4, 1.0, 0.3, 0.6],
		["nature", "mango", 13.6, -11.4, 1.5, 0.4, 2.7], ["nature", "krishnachura", -5.4, -14.4, 1.5, 2.4, 2.7], ["nature", "coconut", 5.6, -12.6, 1.25, 2.6, 1.5], ["nature", "coconut_b", -12.6, -7.0, 1.2, 0.2, 1.5], ["nature", "taal", 9.4, -15.8, 1.3, 0.9, 1.5],
		["nature", "banana", -13.0, -4.6, 1.2, 0.3, 1.4], ["nature", "bamboo", 17.6, -8.6, 1.4, 0.5, 2.0], ["nature", "kash", -4.9, -8.8, 1.0, 0.0, 0.0], ["nature", "kash", 4.9, -7.6, 1.0, 1.0, 0.0], ["nature", "reed", -4.6, -7.0, 0.8, 0.4, 0.0],
		["nature", "reed", 4.2, -10.2, 0.8, 1.4, 0.0], ["nature", "lily", -1.8, -8.6, 1.0, 0.4, 0.0], ["nature", "lily", 2.9, -9.4, 0.9, 1.4, 0.0], ["nature", "bush_hibiscus", -10.4, -5.4, 1.0, 1.2, 1.0], ["nature", "bush_pink", 11.8, -5.2, 1.0, 0.7, 1.0],
	],
	"paths": [[[[-16.0, -2.4], [-6.0, -3.6], [2.0, -3.4], [16.0, -2.2]], 0.8], [[[-6.6, -3.6], [-9.0, -8.0]], 0.6]],
	"yards": [[-8.8, -8.4, 2.4]],
}
const RIVERBANK := {
	"view": [Vector3(0.0, 5.2, 13.0), Vector3(0.0, 1.4, -3.0), 46.0], "mood": "clear", "grass": [90, 1.4, 7.6],
	"water": [Vector3(0.0, 0.04, -2.6), Vector2(70.0, 5.0), false],
	"places": [
		["village", "house_mud_a", -10.4, -11.6, 1.1, 0.40, 3.0], ["village", "house_tin_a", 9.6, -11.8, 1.1, -0.30, 3.0], ["village", "dock", -10.2, -6.4, 0.8, 0.0, 0.0], ["village", "boat", -11.0, -3.5, 0.75, 0.15, 0.0], ["village", "fishing_macha", 11.0, -5.0, 0.9, -1.2, 0.0],
		["village", "haystack", 14.8, -8.4, 1.1, 0.0, 1.5], ["village", "fence", 3.4, -7.4, 1.0, 0.0, 0.7], ["village", "fence", 5.9, -7.4, 1.0, 0.0, 0.7],
		["nature", "mango", 14.0, -14.0, 1.5, 0.4, 2.7], ["nature", "krishnachura", 1.6, -13.8, 1.5, 2.4, 2.7], ["nature", "jackfruit", -4.6, -15.4, 1.45, 1.0, 2.4], ["nature", "coconut", 6.0, -10.0, 1.2, 2.6, 1.5], ["nature", "coconut_b", -14.4, -7.4, 1.2, 0.2, 1.5],
		["nature", "banana", -13.2, -9.2, 1.2, 0.3, 1.4], ["nature", "bamboo", -18.0, -11.0, 1.4, 0.5, 2.0], ["nature", "kash", -7.8, -5.9, 1.0, 0.0, 0.0], ["nature", "kash", 8.2, -5.9, 1.0, 1.0, 0.0], ["nature", "reed", 2.4, -5.2, 0.9, 0.4, 0.0], ["nature", "reed", -1.6, -5.3, 0.8, 1.4, 0.0],
		["nature", "reed", -9.6, 0.0, 0.8, 0.4, 0.0], ["nature", "reed", 9.4, -0.1, 0.8, 2.4, 0.0], ["nature", "lily", 4.8, -3.4, 1.0, 0.4, 0.0], ["nature", "lily", -8.4, -1.8, 0.9, 1.4, 0.0], ["nature", "bush_hibiscus", -7.0, -8.2, 1.0, 1.2, 1.0], ["nature", "bush_pink", 12.2, -7.4, 1.0, 0.7, 1.0],
	],
	"paths": [[[[-16.0, -8.6], [-4.6, -7.8], [6.0, -8.6], [16.0, -9.2]], 0.7], [[[-10.2, -8.0], [-10.2, -6.0]], 0.7]],
	"yards": [[-9.4, -9.2, 2.6], [0.0, 2.4, 4.6]],
}
const SKY := {
	"view": [Vector3(0.0, 9.0, 12.0), Vector3(0.0, 7.0, -4.0), 52.0], "mood": "clear", "base": -6.0, "grass": [0, 0.0, 0.0],
	"water": [Vector3(-3.4, -5.94, -8.6), Vector2(11.0, 3.8), true],
	"places": [
		["village", "house_mud_a", -14.0, -21.0, 1.4, 0.5, 3.0], ["village", "house_tin_b", 9.0, -20.0, 1.4, -0.3, 3.0], ["village", "house_tin_a", 16.0, -23.5, 1.4, -0.4, 3.0], ["village", "mosque", -4.6, -25.0, 1.2, 0.1, 4.0], ["village", "haystack", 13.0, -16.6, 1.4, 0.0, 1.5],
		["village", "boat", -5.2, -8.4, 0.9, 0.2, 0.0], ["nature", "mango", -9.0, -23.0, 1.8, 0.4, 2.7], ["nature", "krishnachura", 3.4, -22.4, 1.8, 2.4, 2.7], ["nature", "jackfruit", 19.0, -18.0, 1.8, 1.0, 2.4], ["nature", "coconut", 6.0, -15.2, 1.6, 2.6, 1.5],
		["nature", "coconut_b", -15.4, -15.4, 1.6, 0.2, 1.5], ["nature", "bamboo", -19.5, -20.0, 1.7, 0.5, 2.0], ["nature", "taal", 0.4, -19.4, 1.6, 0.9, 1.5], ["nature", "bush", 9.6, -14.6, 1.5, 0.2, 1.1],
	],
	"paths": [[[[-20.0, -13.0], [-6.0, -12.4], [6.0, -13.4], [20.0, -14.0]], 0.9], [[[8.0, -13.4], [9.0, -18.0]], 0.7]],
	"yards": [[9.0, -18.0, 3.0], [-13.0, -18.6, 3.0]],
}
const MAZE := {
	"view": [Vector3(0.0, 15.0, 7.0), Vector3(0.0, 0.0, -1.0), 50.0], "mood": "clear", "grass": [0, 0.0, 0.0],
	"places": [
		["nature", "mango", -11.6, -8.8, 1.5, 0.4, 2.7], ["nature", "krishnachura", 11.4, -9.0, 1.5, 2.4, 2.7], ["nature", "guava_tree", -9.6, 0.4, 1.1, 0.4, 1.6], ["nature", "guava_tree", 10.2, -1.4, 1.1, 1.4, 1.6], ["nature", "banana", -11.0, 5.0, 1.0, 0.3, 1.3],
		["nature", "bush_hibiscus", -8.2, -4.2, 1.0, 1.2, 1.0], ["nature", "bush_pink", 8.2, -4.8, 1.0, 0.7, 1.0], ["nature", "bush_pink", -8.0, 3.6, 0.9, 0.7, 1.0], ["nature", "bush_hibiscus", 8.4, 2.4, 0.9, 1.2, 1.0], ["nature", "bush", -5.4, -7.6, 1.0, 0.2, 1.0], ["nature", "bush", 5.6, -7.6, 1.0, 1.2, 1.0],
		["village", "flower_bed", -4.2, -9.4, 0.9, 0.0, 0.0], ["village", "flower_bed", 4.2, -9.4, 0.9, 0.0, 0.0], ["village", "clay_pots", 8.0, 5.0, 1.0, 0.4, 0.8], ["village", "well", -8.2, -9.6, 1.0, 0.3, 1.3],
	],
	"paths": [[[[0.0, -4.0], [0.0, -9.0]], 0.8]],
	"yards": [],
}
const NIGHT := {
	"view": [Vector3(0.0, 4.0, 11.0), Vector3(0.0, 1.6, -3.0), 48.0], "mood": "night", "grass": [90, 2.4, 6.4],
	"water": [Vector3(5.4, 0.03, -4.4), Vector2(9.0, 4.2), true],
	"places": [
		["village", "house_mud_a", -8.4, -8.4, 1.15, 0.60, 3.0], ["village", "house_tin_b", 12.6, -13.0, 1.1, -0.4, 3.0], ["village", "lantern_post", -4.0, -4.8, 1.15, 0.0, 0.4], ["village", "fence", -11.6, -4.6, 1.0, 0.3, 0.7], ["village", "bench", -5.4, -5.8, 1.0, 0.5, 0.6], ["village", "boat", 6.4, -4.6, 0.7, 0.3, 0.0],
		["nature", "mango", -13.8, -10.0, 1.5, 0.4, 2.7], ["nature", "coconut", 1.0, -9.6, 1.25, 2.6, 1.5], ["nature", "coconut_b", 11.0, -7.2, 1.2, 0.2, 1.5], ["nature", "bamboo", 16.6, -8.8, 1.4, 0.5, 2.0], ["nature", "banana", -4.6, -9.8, 1.15, 0.3, 1.4], ["nature", "krishnachura", 5.6, -14.0, 1.5, 2.4, 2.7],
		["nature", "bush", -1.8, -7.8, 1.1, 0.2, 1.1], ["nature", "bush_pink", 9.8, -8.4, 1.0, 0.7, 1.0], ["nature", "reed", 1.4, -5.6, 0.8, 0.4, 0.0], ["nature", "reed", 9.6, -3.2, 0.8, 1.4, 0.0], ["nature", "kash", 2.6, -7.0, 1.0, 0.0, 0.0], ["nature", "lily", 4.0, -3.8, 1.0, 0.4, 0.0], ["nature", "lily", 7.8, -5.6, 1.0, 1.4, 0.0],
	],
	"paths": [[[[-10.0, 6.0], [-5.6, 0.0], [-6.4, -5.8]], 0.7]],
	"yards": [[-7.4, -5.8, 2.2]],
}
## Doors in old garden walls, at sunset; nothing dark, lanterns everywhere.
const DOORS := {
	"view": [Vector3(0.0, 5.4, 11.0), Vector3(0.0, 1.0, -1.5), 46.0], "mood": "evening", "grass": [60, 3.6, 6.4],
	"places": [
		["village", "ruin_wall", -8.6, -4.6, 1.35, 0.35, 1.8], ["village", "ruin_wall", 8.8, -4.6, 1.35, -0.35, 1.8], ["village", "ruin_gate", 0.0, -9.6, 1.25, 0.0, 2.8], ["village", "ruin_wall", -6.4, -9.0, 1.25, 0.15, 1.8], ["village", "ruin_wall", 6.6, -9.0, 1.25, -0.15, 1.8],
		["village", "ruin_pillar", -5.4, -5.6, 1.1, 0.3, 0.9], ["village", "ruin_pillar", 5.4, -5.6, 1.1, 1.9, 0.9], ["village", "lantern_post", -7.2, -2.2, 1.2, 0.0, 0.4], ["village", "lantern_post", 7.2, -2.2, 1.2, 3.1, 0.4], ["village", "lantern_post", -2.6, -6.8, 1.2, 0.0, 0.4], ["village", "lantern_post", 2.6, -6.8, 1.2, 3.1, 0.4],
		["village", "clay_pots", 9.0, -1.4, 1.0, 0.5, 0.8], ["village", "clay_pots", -9.4, -1.2, 1.0, 1.5, 0.8],
		["nature", "mango", -13.0, -10.0, 1.5, 0.4, 2.7], ["nature", "krishnachura", 12.6, -11.0, 1.5, 2.4, 2.7], ["nature", "coconut", 4.6, -14.0, 1.25, 2.6, 1.5], ["nature", "coconut_b", -5.4, -14.4, 1.25, 0.2, 1.5], ["nature", "banana", 13.0, -5.4, 1.15, 0.3, 1.4], ["nature", "banana", -13.4, -4.6, 1.15, 1.3, 1.4],
		["nature", "bush_pink", -10.6, -3.4, 1.0, 0.7, 1.0], ["nature", "bush_hibiscus", 10.8, -3.2, 1.0, 1.2, 1.0], ["nature", "fern", -4.6, -7.2, 1.1, 0.4, 0.5], ["nature", "fern", 4.8, -7.4, 1.1, 1.4, 0.5],
	],
	"paths": [[[[0.0, 6.0], [0.0, -10.0], [0.0, -14.0]], 0.9]],
	"yards": [[0.0, 0.8, 5.6]],
}
## Mustard in flower as far as one can see (the butterfly game).
const FIELD := {
	"view": [Vector3(0.0, 4.4, 11.0), Vector3(0.0, 2.2, -3.0), 48.0], "mood": "clear", "grass": [70, 2.6, 6.8],
	"places": [
		["village", "house_mud_b", -13.4, -14.6, 1.15, 0.45, 3.0], ["village", "house_tin_c", 13.0, -15.0, 1.15, -0.35, 3.0], ["village", "haystack", 10.4, -11.2, 1.2, 0.0, 1.5], ["village", "fence", -11.0, -2.6, 1.0, 0.5, 0.7], ["village", "fence", 11.0, -2.6, 1.0, -0.5, 0.7], ["village", "bird_house", 9.0, -3.4, 1.1, -0.4, 0.4],
		["nature", "mango", -8.0, -16.6, 1.5, 0.4, 2.7], ["nature", "krishnachura", 5.0, -17.0, 1.5, 2.4, 2.7], ["nature", "taal", -2.0, -17.4, 1.35, 0.9, 1.5], ["nature", "coconut", 15.4, -9.4, 1.25, 2.6, 1.5], ["nature", "coconut_b", -15.6, -8.4, 1.25, 0.2, 1.5], ["nature", "banana", 16.2, -13.0, 1.2, 0.3, 1.4],
		["nature", "bush_pink", -8.8, -4.2, 1.0, 0.7, 1.0], ["nature", "bush_hibiscus", 7.4, -3.4, 0.95, 1.2, 1.0],
	],
	"paths": [[[[0.0, 7.0], [0.4, 0.0], [-0.6, -8.0], [0.0, -15.0]], 0.6]],
	"yards": [],
}

## The railway of three ways from above (rail_ways.gd): fields, a small pond under a bridge, halts, the fair far off.
const RAILS := {
	"view": [Vector3(-0.6, 12.6, 15.8), Vector3(-0.6, 0.0, 0.7), 40.0], "mood": "clear", "grass": [70, 7.6, 9.4],
	"water": [Vector3(0.9, 0.028, 4.4), Vector2(3.0, 3.0), true],
	"places": [
		["village", "station", -10.4, -4.4, 0.72, 0.0, 0.0], ["village", "house_mud_a", -3.4, -8.6, 0.9, 0.3, 3.0], ["village", "house_tin_b", 3.4, -12.6, 1.0, -0.3, 3.0], ["village", "haystack", -0.4, -7.0, 0.9, 0.0, 1.5],
		["village", "water_tower", -13.8, 3.6, 0.9, 0.4, 1.5], ["village", "fence", -3.6, -3.3, 0.8, 0.0, 0.6], ["village", "fence", -1.6, -5.9, 0.8, 0.0, 0.6], 
		["village", "bench", 5.0, -7.2, 0.9, 0.0, 0.6], ["village", "bench", 11.0, -2.0, 0.9, 0.0, 0.6], ["village", "bench", 11.0, 3.2, 0.9, 0.0, 0.6], ["village", "luggage", 10.4, 7.3, 0.9, 0.4, 0.7],
		["village", "ferris_stand", 13.4, -14.0, 1.0, -0.2, 2.4], ["village", "fair_tent", 8.6, -13.6, 0.9, 0.0, 2.4], ["village", "fair_tent", 17.4, -11.6, 0.8, -0.4, 2.4],
		["nature", "mango", -7.0, -10.4, 1.3, 0.4, 2.7], ["nature", "krishnachura", 0.6, -11.6, 1.35, 2.4, 2.7], ["nature", "jackfruit", -14.6, -8.8, 1.3, 1.0, 2.4], ["nature", "coconut", 5.8, -9.4, 1.05, 2.6, 1.5], ["nature", "coconut_b", -12.6, 7.4, 1.05, 0.2, 1.5],
		["nature", "banana", 12.6, -8.0, 1.05, 0.3, 1.4], ["nature", "banana", -10.4, 8.4, 0.95, 1.3, 1.4], ["nature", "bush_pink", 2.0, -2.7, 0.75, 0.7, 1.0], ["nature", "bush_hibiscus", 12.4, 2.4, 0.85, 1.2, 1.0], ["nature", "bush", -2.2, 9.0, 0.9, 0.2, 1.1],
		["nature", "reed", -1.4, 6.6, 0.7, 0.4, 0.0], ["nature", "reed", 3.4, 6.8, 0.7, 1.4, 0.0], ["nature", "lily", 0.4, 6.4, 0.8, 0.4, 0.0], ["nature", "lily", 1.7, 6.0, 0.7, 1.4, 0.0],
	],
	"paths": [[[[-24.0, 0.0], [-5.5, 0.0]], 1.1], [[[-5.5, 0.0], [-3.0, -0.8], [-0.5, -2.6], [2.0, -4.4], [4.5, -5.2], [20.0, -5.2]], 1.0], [[[-5.5, 0.0], [20.0, 0.0]], 1.0], [[[-5.5, 0.0], [-3.0, 0.8], [-0.5, 2.6], [2.0, 4.4], [4.5, 5.2], [20.0, 5.2]], 1.0], [[[-9.0, 3.6], [-6.7, 4.6], [-3.4, 6.4]], 0.6]],
	"yards": [[7.0, -6.6, 2.0], [7.0, -1.5, 1.6], [7.0, 3.6, 1.6], [7.0, 7.0, 2.0], [-10.4, -3.4, 4.0], [-6.7, 4.6, 1.4]],
}

## A long village road for the bullock cart (cart_ride.gd, ox_road.gd): there, round a bend, and back, four partings; a
## pond with ducks between, homes and trees outside, the fair at its end. PATHS: tools/blender/places/roads.py.
const ROADS := {
	"view": [Vector3(-24.0, 5.0, 9.9), Vector3(-13.0, 1.3, 9.0), 46.0], "mood": "morning", "grass": [0, 0.0, 0.0],
	"water": [Vector3(-3.0, 0.03, 1.0), Vector2(7.0, 3.6), true],
	"places": [
		["village", "house_mud_a", 6.6, 2.6, 1.0, -0.6, 3.0], ["village", "haystack", 3.6, -0.6, 1.0, 0.0, 1.5], ["village", "well", -12.4, 1.6, 0.95, 0.3, 1.3], ["village", "fence", 9.6, 2.6, 0.9, 1.4, 0.6], ["village", "boat", -5.4, 1.2, 0.62, 0.35, 0.0],
		["village", "house_tin_b", -6.4, -14.6, 1.05, 0.2, 3.0], ["village", "house_mud_b", 8.6, -14.6, 1.05, -0.2, 3.0], ["village", "haystack", 1.6, -14.0, 1.1, 0.0, 1.5], ["village", "house_tin_a", 19.6, -9.6, 1.0, -0.9, 3.0],
		["village", "ferris_stand", -26.0, -14.0, 1.0, 1.2, 2.4], ["village", "fair_tent", -23.4, -2.2, 1.1, 1.3, 2.4], ["village", "fair_tent", -24.4, -8.0, 1.0, 1.5, 2.4], ["village", "stall_b", -20.4, -11.2, 1.0, 1.1, 1.9],
		["nature", "mango", 24.4, 3.4, 1.4, 0.4, 2.7], ["nature", "krishnachura", 23.4, 13.8, 1.4, 2.4, 2.7], ["nature", "mango", 5.4, 15.4, 1.35, 1.2, 2.7], ["nature", "jackfruit", -8.4, 15.6, 1.35, 1.0, 2.4], ["nature", "coconut", -0.6, 15.0, 1.15, 2.6, 1.5],
		["nature", "coconut_b", 14.8, 16.4, 1.15, 0.2, 1.5], ["nature", "mango", -15.8, 15.6, 1.4, 2.0, 2.7], ["nature", "banana", 4.6, 0.6, 1.0, 0.3, 1.4], ["nature", "coconut", -10.0, 0.0, 1.1, 0.9, 1.5], ["nature", "guava_tree", -16.6, 1.4, 1.1, 0.4, 1.6],
		["nature", "mango", 14.6, -13.4, 1.4, 1.9, 2.7], ["nature", "jackfruit", -12.6, -15.2, 1.35, 3.0, 2.4], ["nature", "banana", 4.6, -13.4, 1.05, 1.3, 1.4], ["nature", "krishnachura", -18.0, -16.4, 1.4, 1.0, 2.7], ["nature", "taal", -1.8, -16.8, 1.2, 0.9, 1.5],
		["nature", "bush_pink", -13.6, 4.2, 0.85, 0.7, 1.0], ["nature", "bush_hibiscus", 1.0, 4.0, 0.85, 1.2, 1.0], ["nature", "bush_pink", 7.0, -1.6, 0.85, 1.7, 1.0], ["nature", "bush", -8.2, -2.0, 0.9, 0.2, 1.1], ["nature", "bush_hibiscus", -14.0, -2.2, 0.85, 2.2, 1.0],
		["nature", "reed", -6.8, 2.6, 0.8, 0.4, 0.0], ["nature", "reed", 0.8, -0.2, 0.8, 1.4, 0.0], ["nature", "lily", -2.0, 1.8, 0.9, 0.4, 0.0], ["nature", "lily", -4.4, 0.0, 0.8, 1.4, 0.0], ["nature", "kash", 0.8, 2.4, 0.9, 0.0, 0.0],
	],
	"paths": [[[[-22.0, 9.0], [-18.0, 9.0], [-14.0, 9.0]], 1.05],
		[[[-4.0, 9.0], [-3.5, 9.0], [-3.0, 9.0]], 1.05],
		[[[7.0, 9.0], [9.01, 8.94], [10.96, 8.43], [12.72, 7.46], [14.18, 6.08], [15.25, 4.38], [15.86, 2.47], [15.98, 0.47], [15.6, -1.51], [14.73, -3.32], [13.45, -4.86], [11.81, -6.03], [9.94, -6.76], [7.95, -7.0], [5.93, -7.0]], 1.05],
		[[[-4.07, -7.0], [-4.57, -7.0], [-5.07, -7.0]], 1.05],
		[[[-15.07, -7.0], [-18.47, -7.0], [-21.87, -7.0]], 1.05],
		[[[-14.0, 9.0], [-13.0, 8.42], [-12.0, 7.19], [-11.0, 6.13], [-10.0, 5.9], [-9.0, 5.9], [-8.0, 5.9], [-7.0, 6.13], [-6.0, 7.19], [-5.0, 8.42], [-4.0, 9.0]], 0.92],
		[[[-14.0, 9.0], [-13.0, 9.58], [-12.0, 10.81], [-11.0, 11.87], [-10.0, 12.1], [-9.0, 12.1], [-8.0, 12.1], [-7.0, 11.87], [-6.0, 10.81], [-5.0, 9.58], [-4.0, 9.0]], 0.92],
		[[[-3.0, 9.0], [-2.0, 8.42], [-1.0, 7.19], [0.0, 6.13], [1.0, 5.9], [2.0, 5.9], [3.0, 5.9], [4.0, 6.13], [5.0, 7.19], [6.0, 8.42], [7.0, 9.0]], 0.92],
		[[[-3.0, 9.0], [7.0, 9.0]], 0.92],
		[[[-3.0, 9.0], [-2.0, 9.58], [-1.0, 10.81], [0.0, 11.87], [1.0, 12.1], [2.0, 12.1], [3.0, 12.1], [4.0, 11.87], [5.0, 10.81], [6.0, 9.58], [7.0, 9.0]], 0.92],
		[[[5.93, -7.0], [4.93, -6.42], [3.93, -5.19], [2.93, -4.13], [1.93, -3.9], [0.93, -3.9], [-0.07, -3.9], [-1.07, -4.13], [-2.07, -5.19], [-3.07, -6.42], [-4.07, -7.0]], 0.92],
		[[[5.93, -7.0], [-4.07, -7.0]], 0.92],
		[[[5.93, -7.0], [4.93, -7.58], [3.93, -8.81], [2.93, -9.87], [1.93, -10.1], [0.93, -10.1], [-0.07, -10.1], [-1.07, -9.87], [-2.07, -8.81], [-3.07, -7.58], [-4.07, -7.0]], 0.92],
		[[[-5.07, -7.0], [-6.07, -6.42], [-7.07, -5.19], [-8.07, -4.13], [-9.07, -3.9], [-10.07, -3.9], [-11.07, -3.9], [-12.07, -4.13], [-13.07, -5.19], [-14.07, -6.42], [-15.07, -7.0]], 0.92],
		[[[-5.07, -7.0], [-15.07, -7.0]], 0.92],
		[[[-5.07, -7.0], [-6.07, -7.58], [-7.07, -8.81], [-8.07, -9.87], [-9.07, -10.1], [-10.07, -10.1], [-11.07, -10.1], [-12.07, -9.87], [-13.07, -8.81], [-14.07, -7.58], [-15.07, -7.0]], 0.92]],
	"yards": [[5.6, 3.4, 1.8], [-6.0, -13.4, 2.0], [-19.4, -7.0, 2.6]],
}

const SETS := {"roads": ROADS, "rails": RAILS, "yard": YARD, "lane": LANE, "orchard": ORCHARD, "valley": VALLEY, "riverbank": RIVERBANK, "sky": SKY, "maze": MAZE, "night": NIGHT, "cave": DOORS, "field": FIELD}
## Names of the painted maps (as in plan.py).
const MAPS := {"cave": "doors"}

var kind: String = ""
var _base: float = 0.0
var _bare: bool = false


## bare: only its land, water and plants, no homes and nobody there.
static func build(into: Control, what: String, bare: bool = false) -> Node3D:
	var here := new() as Node3D
	here.set("_bare", bare)
	here.name = "Place"
	here.set("stage", into)
	here.set("kind", what)
	into.world.add_child(here)
	here.call("_fill")
	return here


## More of the village under the place "sky" (the kite, the great wheel).
static func whole_village(sky: Node3D, wheel: bool = true) -> void:
	# the rail halt, the fair, the maktab, the bamboo bridge, rows of rice, the kites of others.
	for one: Array in [["station", Vector3(9.4, 0.0, -11.0), 0.85, -0.3], ["fair_tent", Vector3(-11.4, 0.0, -15.6), 1.1, 0.3], ["fair_tent", Vector3(-9.0, 0.0, -17.6), 0.9, 0.2], ["ferris_stand", Vector3(-15.0, 0.0, -14.4), 1.0, 0.4], ["ferris_wheel", Vector3(-15.0, 6.55, -14.4), 1.0, 0.4],
			["maktab", Vector3(3.6, 0.0, -17.4), 1.0, 0.0], ["bridge_bamboo", Vector3(-3.4, 0.05, -8.6), 1.0, PI * 0.5], ["haystack", Vector3(1.0, 0.0, -14.4), 1.2, 0.0]]:
		if not wheel and str(one[0]).begins_with("ferris"):   # (the child sits in it)
			continue
		sky.call("put", one[0], (one[1] as Vector3) + Vector3(0.0, -5.96, 0.0), one[2], one[3], sky.get("stage").world)
	for k in 24:
		(sky.get("stage").call("add_nature", "rice_a" if k % 3 else "rice_b", Vector3(2.6 + 1.5 * (k % 6), -5.95, -8.4 - 1.1 * (k / 6)), 1.3, k * 1.7) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func ground(x: float, z: float) -> float:
	return super.ground(x, z) + _base


func _fill() -> void:
	var one: Dictionary = SETS[kind]
	_base = float(one.get("base", 0.0))
	surface = _base + 0.03
	doel_turn = -0.7
	view = one["view"]
	morning(one["mood"])
	set_view(view[0], view[1], view[2])
	if kind == "sky":
		doel_home = Vector3(-6.4, 4.9, 4.0)   # on a little cloud of her own
	var land := add_land(DIR + "T_%s.png" % str(MAPS.get(kind, kind)).capitalize())
	land.position.y = _base
	if one.has("water"):
		var water: Array = one["water"]
		stage.call("add_water", water[0], water[1], water[2])
	add_places(one["places"] if not _bare else (one["places"] as Array).filter(func(thing: Array) -> bool: return thing[0] != "village"))
	var grass: Array = one["grass"]
	if int(grass[0]) > 0:
		add_grass(grass[0], Vector2(grass[1], grass[2]), Vector2(-9.0, -4.0), 10.0)
	var before: int = stage.world.get_child_count()
	stage.call("_add_woods")
	for k in range(before, stage.world.get_child_count()):   # the far woods stand on this land
		(stage.world.get_child(k) as Node3D).position.y += _base
	if kind != "night":
		stage.call("add_clouds", 4 if kind != "sky" else 7, 12.0 if kind != "sky" else 7.0, -44.0)
	if has_method("_" + kind):
		call("_" + kind)
	stage.call("join_still")
	if kind == "sky":
		cloud(doel_home + Vector3(0.0, -0.36, 0.0), 0.62, Color.WHITE, self)
	add_folk([])
	if _bare:
		life.call("ready_up")
	else:
		_people()
	add_effects()


## Who lives here (StageLife.FOLK), standing on this land.
func _people() -> void:
	for entry: Array in StageLife.FOLK.get(kind, []):
		if _low and not entry[4]:
			continue
		var who: Array = entry.duplicate(true)
		who[1].y += ground(who[1].x, who[1].z)
		StageLife.add(life, who)
	match kind:
		"riverbank":
			StageLife.ducks(life, Vector3(-1.0, 0.04, -3.0), 3.0, 0.8, 1 if _low else 3)
		"roads":
			StageLife.ducks(life, Vector3(-3.0, 0.04, 1.0), 2.4, 0.8, 1 if _low else 3)
		"valley":
			StageLife.ducks(life, Vector3(-0.6, 0.04, -8.6), 1.8, 0.7, 1 if _low else 2)
		"sky":
			StageLife.flock(life, Vector3(0.0, 12.5, -34.0), 4 if _low else 7)
		"night":
			_moon()
	if kind in ["yard", "orchard", "field", "maze", "lane"]:
		for k in (1 if _low else 2):
			life.call("add", "butterfly", Vector3(-7.0, 1.2, 2.0), "flit", {"size": 0.9, "tint": [Color("FFD25A"), Color("8FD0FF")][k], "flowers": [Vector3(-8.0, 1.0, -4.0), Vector3(8.0, 1.0, -4.4), Vector3(-6.4, 0.8, 3.4), Vector3(6.8, 0.8, 3.6)]})
	life.call("ready_up")


## Rows of mustard and rice.
func _field() -> void:
	for k in (40 if _low else 84):
		var p := Vector3(-14.4 + 2.4 * float(k % 13) + 0.5 * float(k / 13 % 2), 0.0, -3.6 - 1.55 * float(k / 13))
		if absf(p.x + 0.1) < 1.0:
			continue
		(stage.call("add_nature", "mustard" if k % 5 != 3 else "rice_a", Vector3(p.x, ground(p.x, p.z) - 0.10, p.z), 1.15, PI * float(k % 2)) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Flowers and tufts beside the road (the painted map says where it runs), and the wheel of the fair.
func _roads() -> void:
	stage.call("add_ground", Color("7FB04A"), Vector2(200, 200), -0.06)   # (here one looks to all sides: the painted land ends at z 16)
	for one: Array in [[-24.0, 34.0], [-4.0, 38.0], [18.0, 36.0], [38.0, 28.0], [46.0, 8.0], [44.0, -14.0], [-46.0, 14.0]]:
		(stage.call("add_nature", "forest_hill", Vector3(one[0], -2.4, one[1]), 0.62, one[0]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 9:
		(stage.call("add_nature", ["mango", "jackfruit", "coconut"][k % 3], Vector3(-22.0 + 6.0 * k, 0.0, 19.0 + 1.6 * (k % 2)), 1.4, k * 1.3) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_village", "ferris_wheel", Vector3(-26.0, 6.55, -14.0), 1.0, 1.2)
	var map := (load(DIR + "T_Roads.png") as Texture2D).get_image()
	if map.is_compressed():
		map.decompress()
	var dice := RandomNumberGenerator.new()
	dice.seed = 5
	var left := 60 if _low else 150
	for tries in 900:
		if left <= 0:
			break
		var p := Vector3(dice.randf_range(-19.0, 18.0), 0.0, dice.randf_range(-13.0, 14.6))
		var earth := map.get_pixel(clampi(int((p.x - LAND_BOX.x) / LAND_BOX.z * map.get_width()), 0, map.get_width() - 1), clampi(int((p.z - LAND_BOX.y) / LAND_BOX.z * map.get_height()), 0, map.get_height() - 1)).r
		if earth > 0.05 or Vector2((p.x + 3.0) / 4.0, (p.z - 1.0) / 2.3).length() < 1.0:
			continue
		left -= 1
		p.y = ground(p.x, p.z)
		(stage.call("add_nature", ["grass_a", "grass_b", "flower_yellow", "grass_a", "flower_pink"][tries % 5], p, dice.randf_range(0.7, 1.1), dice.randf() * TAU) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Rice between the lines, and the bridge the third way goes over.
func _rails() -> void:
	stage.call("add_village", "rail_bridge", Vector3(0.9, 0.0, 3.66), 0.86, -0.62)
	stage.call("add_village", "ferris_wheel", Vector3(13.4, 6.55, -14.0), 1.0, -0.2)
	for k in (30 if _low else 56):
		var p := Vector3(-1.0 + 0.95 * float(k % 14), 0.0, -2.5 - 0.75 * float(k / 28)) if k < 28 else Vector3(-13.5 + 1.0 * float(k % 7), 0.0, 5.0 + 0.9 * float((k - 28) / 7))
		if k < 28 and (p.x < 1.2 or (p.x > 1.4 and p.x < 4.0 and p.z < -3.0) or p.x > 5.4):
			continue
		(stage.call("add_nature", "rice_b" if k % 3 == 0 else "rice_a", p, 0.95, float(k) * 1.7) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _valley() -> void:
	for k in 6:
		var side := -1.0 if k % 2 == 0 else 1.0
		(stage.call("add_nature", "forest_hill", Vector3(side * (20.0 + 4.5 * float(k / 2)), -1.9, -24.0 - 7.0 * float(k / 2)), 0.62 + 0.14 * float(k % 3)) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for k in 16:
		(stage.call("add_nature", "rice_a", Vector3(10.8 + 1.5 * float(k % 4), ground(0.0, -12.6 - 1.1 * float(k / 4)), -12.6 - 1.1 * float(k / 4)), 1.2, float(k)) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The lamp's own light on the garden walls: a warm glow, no real lights.
func _cave() -> void:
	stage.sun.light_color = Color("FFD9AC")
	stage.env.ambient_light_color = Color(0.78, 0.73, 0.76)
	for one: Array in [[-9.8, 2.6, -4.2, 1.1, 0.35], [10.0, 2.6, -4.2, 1.1, -0.35], [-2.6, 5.0, -9.1, 1.1, 0.0], [2.9, 3.4, -9.1, 0.9, 0.0]]:
		(stage.call("add_nature", "vine", Vector3(one[0], one[1], one[2]), one[3], one[4]) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A full moon, stars, a lit window and the lamp's glow on the grass.
func _moon() -> void:
	var glow := func(at: Vector3, wide: float, color: Color, card: bool) -> void:
		var node := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE * wide
		node.mesh = quad
		node.position = at
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not card:
			node.rotation.x = -PI * 0.5
		var look := made("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
uniform vec4 color : source_color;
uniform float disc = 0.0;
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float halo = pow(clamp(1.0 - r, 0.0, 1.0), 2.0);
	ALBEDO = color.rgb;
	ALPHA = clamp(halo * color.a + disc * smoothstep(0.34, 0.31, r), 0.0, 1.0);
}
""")
		look.set_shader_parameter("color", color)
		look.set_shader_parameter("disc", 1.0 if wide > 6.0 else 0.0)
		node.material_override = look
		add_child(node)
	glow.call(Vector3(12.5, 12.6, -40.0), 9.0, Color(1.0, 0.95, 0.76, 0.55), true)
	glow.call(Vector3(-3.36, 2.0, -4.7), 2.6, Color(1.0, 0.72, 0.34, 0.8), true)
	glow.call(Vector3(-3.4, 0.06, -4.2), 5.5, Color(1.0, 0.66, 0.30, 0.40), false)
	var hut := Transform3D(Basis(Vector3.UP, 0.60).scaled(Vector3.ONE * 1.15), Vector3(-8.4, 0.0, -8.4))
	glow.call(hut * (preload("res://scripts/world/premium_meshes.gd").WINDOWS["house_mud_a"] as Vector3) + Vector3(0.1, 0.0, 0.15), 1.6, Color(1.0, 0.74, 0.34, 1.0), true)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = model("star", "res://assets/premium/places/")
	mm.instance_count = 60
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 60:
		mm.set_instance_transform(k, Transform3D(Basis(Vector3.BACK, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.25, 0.62)), Vector3(rng.randf_range(-36, 36), rng.randf_range(9, 24), -40.0)))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = mm
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stars.material_override = made("""
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
varying flat float own;
void vertex() { own = float(INSTANCE_ID); }
void fragment() { ALBEDO = vec3(1.0, 0.97, 0.80) * (0.72 + 0.28 * sin(TIME * 1.3 + own * 2.4)); }
""")
	add_child(stars)
