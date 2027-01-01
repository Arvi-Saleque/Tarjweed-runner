extends "res://scripts/learning/activities/place_stage.gd"
## TownArea - one quarter of the town of books in 3D, with the places where its three or four levels stand.
## Each number stands beside the thing its level is about, so a child that cannot read knows it again.
## It answers the same questions as MapWorld (node_point, spot, walk_to ...), so the page of the map can use it.

signal arrived

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const CoralIsle = preload("res://scripts/learning/isles/coral_isle.gd")
const CaveIsle = preload("res://scripts/learning/isles/cave_isle.gd")
const GearsIsle = preload("res://scripts/learning/isles/gears_isle.gd")
const ClockIsle = preload("res://scripts/learning/isles/clock_isle.gd")
const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const MillIsle = preload("res://scripts/learning/isles/mill_isle.gd")
const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const GlowIsle = preload("res://scripts/learning/isles/glow_isle.gd")
const CrystalIsle = preload("res://scripts/learning/isles/crystal_isle.gd")
const LanternIsle = preload("res://scripts/learning/isles/lantern_isle.gd")
const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
## The islands of stage 3: each has its own table of things, its places and its life.
const ISLES := {"coral": CoralIsle, "bamboo": BambooIsle, "falls": FallsIsle, "cave": CaveIsle, "gears": GearsIsle, "clock": ClockIsle, "sails": SailsIsle, "mill": MillIsle, "glow": GlowIsle, "crystal": CrystalIsle, "lantern": LanternIsle, "cloud": CloudIsle, "invent": InventIsle}
const HERO_SIZE := 1.62
const DOEL_SIZE := 2.9
const WALK := 3.4
const EYE := [Vector3(0.0, 4.9, 16.4), Vector3(0.0, 2.15, 0.0), 36.0]
const FOLK := {
	"port": [
		["book_elder", Vector3(-6.62, 0.10, -0.55), "stay", {"face": 24, "size": 1.5, "clips": ["talk", "wave", "look", "idle"]}, true],
		["craftsman", Vector3(-2.8, 0, -7.6), "stay", {"face": -30, "size": 1.42, "clips": ["fold", "look", "idle"]}, true],
		["visitor_man", Vector3(3.2, 0, -13.0), "route", {"path": [Vector3(1.4, 0, -11.0), Vector3(3.4, 0, -44.0)], "walk": "walk", "pause": [3.0, 8.0], "size": 1.42}, false],
		["visitor_woman", Vector3(3.9, 0, -9.0), "stay", {"face": 20, "size": 1.38, "clips": ["look", "idle"]}, false],
		["seagull", Vector3(9.4, 1.05, -2.6), "stay", {"size": 1.3, "clips": ["idle"]}, false],
	],
	"market": [
		["scribe", Vector3(-6.55, 0, -0.35), "stay", {"face": 24, "size": 1.42, "clips": ["fold", "look", "fold", "idle"]}, true],
		["craftsman", Vector3(-1.75, 0, -3.55), "stay", {"face": 4, "size": 1.42, "clips": ["look", "talk", "wave"]}, true],
		["craftsman", Vector3(6.75, 0, -0.5), "stay", {"face": -24, "size": 1.42, "clips": ["fold", "fold", "look"]}, true],
		["visitor_man", Vector3(2.4, 0, -13.0), "route", {"path": [Vector3(2.2, 0, -9.0), Vector3(2.2, 0, -31.0)], "walk": "walk", "pause": [3.0, 8.0], "size": 1.42}, false],
		["visitor_woman", Vector3(4.2, 0, -11.5), "stay", {"face": 30, "size": 1.36, "clips": ["look", "idle"]}, false],
		["student_boy", Vector3(0.6, 0, -15.0), "stay", {"face": 10, "size": 1.45, "clips": ["wave", "look", "idle"]}, false],
	],
	"crafts": [
		["scribe", Vector3(-6.55, 0, -0.35), "stay", {"face": 24, "size": 1.42, "clips": ["fold", "look", "talk"]}, true],
		["craftsman", Vector3(-1.55, 0, -3.0), "stay", {"face": 6, "size": 1.42, "clips": ["fold", "fold", "look"]}, true],
		["book_elder", Vector3(6.75, 0, -0.5), "stay", {"face": -24, "size": 1.42, "clips": ["talk", "look", "idle"]}, true],
		["visitor_man", Vector3(2.4, 0, -13.0), "route", {"path": [Vector3(2.2, 0, -31.0), Vector3(2.2, 0, -9.0)], "walk": "walk", "pause": [3.0, 8.0], "size": 1.42}, false],
		["mother", Vector3(4.4, 0, -12.0), "stay", {"face": 30, "size": 1.36, "clips": ["look", "idle"]}, false],
	],
	"garden": [
		["scribe", Vector3(7.35, 0.30, -2.7), "stay", {"face": -18, "size": 1.42, "clips": ["talk", "look", "wave"]}, true],
		["visitor_child", Vector3(4.4, 0, -8.0), "stay", {"face": -30, "size": 1.4, "clips": ["look", "wave", "idle"]}, false],
		["butterfly", Vector3(-3.4, 1.0, 0.6), "flit", {"size": 1.6, "flowers": [Vector3(-3.4, 1.0, -1.6), Vector3(3.4, 1.1, -1.8), Vector3(-7.9, 0.8, 4.4)]}, true],
		["butterfly", Vector3(3.0, 1.2, -0.4), "flit", {"size": 1.4, "flowers": [Vector3(3.6, 1.2, -2.0), Vector3(11.4, 1.3, 0.8), Vector3(-3.2, 1.0, -1.7)]}, false],
		["duck", Vector3(-11.0, -0.62, 1.6), "swim", {"size": 1.4, "path": [Vector3(-11.0, -0.68, 2.4), Vector3(-9.4, -0.68, 3.4), Vector3(-10.4, -0.68, 5.2), Vector3(-12.6, -0.68, 4.0)], "pace": 0.4, "along": 2.0}, false],
	],
	"stars": [
		["scribe", Vector3(-8.35, 0, -0.9), "stay", {"face": 40, "size": 1.42, "clips": ["look", "talk", "idle"]}, true],
	],
	"feast": [
		["student_boy", Vector3(2.05, 0, -2.15), "stay", {"face": 20, "size": 1.5, "clips": ["wave", "look", "wave", "idle"]}, true],
		["maktab_girl", Vector3(1.35, 0.03, 0.15), "stay", {"face": 170, "size": 1.35, "clips": ["sit"]}, true],
		["maktab_boy", Vector3(2.45, 0.03, 0.25), "stay", {"face": 185, "size": 1.35, "clips": ["sit"]}, true],
		["maktab_girl_b", Vector3(3.55, 0.03, 0.15), "stay", {"face": 195, "size": 1.35, "clips": ["sit"]}, false],
		["mother", Vector3(-4.6, 0, -8.6), "stay", {"face": 20, "size": 1.42, "clips": ["talk", "look", "idle"]}, true],
		["visitor_man", Vector3(-3.7, 0, -8.9), "stay", {"face": -30, "size": 1.45, "clips": ["look", "talk", "idle"]}, false],
		["visitor_child", Vector3(4.6, 0, -8.0), "stay", {"face": -10, "size": 1.5, "clips": ["wave", "look"]}, true],
		["scribe", Vector3(-3.15, 0, -3.4), "stay", {"face": 12, "size": 1.42, "clips": ["look", "talk", "idle"]}, true],
		["visitor_woman", Vector3(8.4, 0, -9.4), "stay", {"face": -20, "size": 1.4, "clips": ["look", "idle"]}, false],
	],
	"dome": [
		["scribe", Vector3(-4.3, 0, -2.2), "stay", {"face": 18, "size": 1.42, "clips": ["look", "talk", "idle"]}, true],
	],
	"threshold": [
		["book_elder", Vector3(3.9, 0, -4.2), "stay", {"face": -16, "size": 1.46, "clips": ["wave", "look", "idle"]}, true],
		["visitor_man", Vector3(-7.0, 0, -2.0), "stay", {"face": 40, "size": 1.42, "clips": ["look", "idle"]}, false],
	],
	"pottery": [
		["craftsman", Vector3(-1.4, 0, -3.6), "stay", {"face": 10, "size": 1.42, "clips": ["fold", "fold", "look", "talk"]}, true],
		["mother", Vector3(7.2, 0, -3.4), "stay", {"face": -30, "size": 1.38, "clips": ["look", "idle"]}, false],
	],
	"hidden": [
	],
	"sealery": [
		["book_elder", Vector3(5.2, 0, -2.8), "stay", {"face": -20, "size": 1.42, "clips": ["look", "talk", "fold", "idle"]}, true],
	],
	"bindery": [
		["craftsman", Vector3(5.1, 0, -2.9), "stay", {"face": -20, "size": 1.42, "clips": ["fold", "fold", "look", "talk"]}, true],
		["student_boy", Vector3(-6.6, 0, -4.4), "stay", {"face": 30, "size": 1.4, "clips": ["look", "idle"]}, false],
	],
	"workshop": [
		["scribe", Vector3(-3.1, 0, -2.6), "stay", {"face": 14, "size": 1.42, "clips": ["fold", "look", "talk", "idle"]}, true],
	],
	"library": [
		["book_elder", Vector3(4.55, 0, -4.6), "stay", {"face": -10, "size": 1.42, "clips": ["look", "talk", "wave", "idle"]}, true],
		["student_girl", Vector3(-4.6, 0, -6.2), "stay", {"face": 20, "size": 1.4, "clips": ["look", "idle"]}, false],
		["maktab_boy", Vector3(8.4, 0.03, -1.4), "stay", {"face": 215, "size": 1.3, "clips": ["sit"]}, false],
		["maktab_girl_b", Vector3(7.3, 0.03, -0.7), "stay", {"face": 190, "size": 1.3, "clips": ["sit"]}, false],
	],
}
## [set, model, x, z, size, turn, (height)]
const THINGS := {
	"port": [
		["village", "town_quay", 0.0, 0.0, 1.0, 0.0],
		["village", "town_stall", -6.7, -0.7, 1.12, 0.42],
		["village", "town_house_c", -11.8, -5.8, 1.10, 0.62],
		["village", "town_house_a", -18.4, -1.6, 1.15, 0.95],
		["village", "town_house_c", -15.6, -15.0, 1.10, 0.45],
		["village", "town_house_b", -6.6, -10.4, 1.05, 0.34],
		["village", "town_house_a", -8.6, -19.0, 1.0, 0.40],
		["village", "town_arcade", -8.4, -28.0, 1.1, 0.45],
		["village", "town_house_b", 9.4, -30.0, 1.0, -0.40],
		["village", "town_gate", 7.3, -2.8, 0.90, -0.46],
		["village", "town_far", 1.2, -66.0, 0.47, 0.0],
		["village", "town_hills", 0.0, -104.0, 1.7, 0.0],
		["village", "town_box", -3.05, -1.0, 1.25, 0.40],
		["village", "town_box", -1.75, -1.75, 1.55, 0.10],
		["village", "town_box", -0.20, -1.25, 1.20, -0.35],
		["village", "town_pot", -4.05, 0.25, 0.90, 0.0],
		["village", "town_pot", -8.5, 3.3, 1.12, 0.5],
		["village", "town_pot", 4.35, -2.0, 0.95, 1.0],
		["village", "town_climber", -4.72, -1.55, 0.85, 0.42, 3.15],
		["village", "town_climber", -9.55, -1.05, 1.15, 0.62, 5.0],
		["village", "town_climber", 4.55, -2.95, 1.1, -0.46, 6.1],
		["village", "town_climber", -4.5, -8.0, 1.1, 0.34, 3.6],
		["village", "town_blooms", -10.6, 1.5, 1.25, 0.3],
		["village", "town_blooms", -3.4, -12.0, 1.3, 1.3],
		["village", "town_blooms", 4.6, -15.0, 1.2, 0.3],
		["village", "town_blooms", -3.0, -24.0, 1.6, 2.0],
		["village", "town_cypress", -4.6, -16.5, 1.3, 0.0],
		["village", "town_cypress", 5.8, -19.0, 1.2, 0.0],
		["village", "town_cypress", 6.9, -20.4, 1.45, 0.0],
		["village", "town_lamp", 3.2, -7.4, 1.0, 0.0],
		["nature", "tree_round", 5.6, -34.0, 1.5, 0.0],
		["nature", "tree_round", -15.0, -15.0, 1.6, 1.0],
		["nature", "coconut", 4.3, -8.6, 0.80, 2.0],
		["nature", "shade_tree", -10.6, 5.6, 0.9, 0.6],
	],
	"market": [
		["village", "town_ink_stall", -6.7, -0.6, 1.12, 0.42],
		["village", "town_stall", -1.9, -3.9, 1.12, 0.07],
		["village", "town_book_pile", -4.05, -2.2, 1.30, 0.3],
		["village", "town_book_pile", 0.75, -2.5, 1.15, -0.5],
		["village", "town_book_pile", -2.6, -1.9, 0.80, 2.4],
		["village", "town_binder_stall", 6.9, -0.8, 1.12, -0.42],
		["village", "town_fountain", 2.7, -13.5, 0.62, 0.0],
		["village", "town_open_book", 1.4, -27.0, 1.5, 0.0, 7.5],       # (over the gate: the sign of the market)
	],
	"crafts": [
		["village", "town_wood_stall", -6.7, -0.6, 1.12, 0.42],
		["village", "town_kiln", -2.6, -5.6, 1.30, 0.06],
		["village", "town_potter", -1.55, -2.0, 1.15, 0.1],
		["village", "town_vases", -3.75, -1.9, 1.05, 0.25],
		["village", "town_vases", 1.15, -3.0, 0.85, -0.6],
		["village", "town_timber", -9.6, 1.0, 1.05, 0.62],
		["village", "town_toys", 3.5, -2.9, 0.90, -0.30],
		["village", "town_pot_rack", -4.9, -7.0, 1.0, 0.30],
		["village", "town_seal_stall", 6.9, -0.8, 1.12, -0.42],
	],
	"garden": [
		["village", "town_garden", 0.0, 0.0, 1.0, 0.0],
		["village", "town_pier", -9.4, -2.6, 1.20, 0.55, -0.6],
		["village", "town_aqueduct", -13.6, -13.5, 1.15, 0.42],
		["village", "town_fountain", 0.0, -3.6, 1.0, 0.0],
		["village", "town_pavilion", 8.0, -3.6, 1.20, -0.05],
		["village", "town_machine", 7.0, -1.25, 1.0, -0.30, 0.12],
		["village", "town_bloom_arch", 5.6, -11.5, 1.25, -0.25],
		["village", "town_blooms", -3.4, -2.2, 1.0, 0.4],
		["village", "town_blooms", 3.4, -2.4, 1.0, 1.4],
		["village", "town_blooms", -2.2, -6.6, 1.2, 0.0],
		["village", "town_blooms", 2.4, -6.6, 1.2, 0.0],
		["village", "town_blooms", 11.6, 0.4, 1.3, 0.3],
		["village", "town_blooms", -8.6, 4.4, 0.8, 0.3],
		["village", "town_cypress", -4.8, -11.0, 1.5, 0.0],
		["village", "town_cypress", -3.6, -13.0, 1.7, 0.0],
		["village", "town_cypress", 10.2, -14.0, 1.5, 0.0],
		["village", "town_far", 2.6, -66.0, 0.42, 0.0],
		["village", "town_hills", 0.0, -104.0, 1.7, 0.0],
		["nature", "mango", 0.6, -11.6, 1.15, 0.5],
		["nature", "tree_round", 12.6, -9.0, 1.5, 0.0],
		["nature", "tree_round", -5.6, -21.0, 1.5, 2.0],
		["nature", "rock_a", -7.9, 3.0, 0.8, 0.6],
		["nature", "rock_b", -8.0, 1.2, 0.9, 1.6],
	],
	"stars": [
		["village", "town_terrace", 0.0, 0.0, 1.0, 0.0],
		["village", "town_tower", 0.0, 7.02, 1.0, 0.0],
		# The town below, with its lights on.
		["village", "town_house_c", -17.0, -17.0, 1.2, 0.5, -10.0],
		["village", "town_house_a", -9.4, -20.0, 1.2, 0.2, -10.0],
		["village", "town_house_c", 9.0, -20.0, 1.2, -0.2, -10.0],
		["village", "town_house_a", 17.4, -17.4, 1.2, -0.5, -10.0],
		["village", "town_house_c", 14.0, -30.0, 1.3, -0.3, -10.0],
		["village", "town_house_a", -15.0, -30.0, 1.3, 0.3, -10.0],
		["village", "town_house_c", 25.0, -26.0, 1.3, -0.6, -10.0],
		["village", "town_house_c", -25.0, -26.0, 1.3, 0.6, -10.0],
		["village", "town_gate", 0.6, -24.0, 1.1, 0.0, -10.0],
		["village", "town_cypress", 5.0, -21.0, 1.6, 0.0, -10.0],
		["village", "town_cypress", -4.6, -21.0, 1.6, 0.0, -10.0],
		["village", "town_house_a", -14.0, 20.0, 1.2, 2.6, -9.6],
		["village", "town_house_c", 13.0, 21.0, 1.2, -2.6, -9.6],
		["village", "town_star_desk", -6.5, -0.9, 1.15, 0.42],
		["village", "town_star_globe", -2.55, -1.9, 1.10, 0.10],
		["village", "town_astrolabe", 2.0, -2.1, 1.12, -0.10],
		["village", "town_dome", 7.6, -2.9, 1.0, -0.34],
		["village", "town_far", 0.0, -62.0, 0.55, 0.0, -9.0],
		["village", "town_blooms", -10.4, 3.4, 1.1, 0.3],
		["village", "town_blooms", 10.6, 3.2, 1.1, 0.3],
		["village", "town_climber", -10.4, -1.4, 1.2, 0.9, 4.4],
	],
	"feast": [
		["village", "town_square", 0.0, 4.0, 1.0, 0.0],
		["village", "town_square", 0.0, -16.0, 1.0, 0.0],
		["village", "town_puzzle", -6.6, -0.9, 1.15, 0.36],
		["village", "town_open_book", -2.5, -1.9, 1.12, 0.14],
		["village", "magnifier", -3.95, -1.0, 1.5, 0.4, 1.25],
		["village", "town_board", 2.9, -2.6, 1.10, -0.06],
		["village", "hall_rug", 2.45, 0.2, 0.62, 0.0, 0.01],
		["village", "town_stage", 7.4, -2.6, 1.0, -0.30],
		["village", "fair_tent", -9.6, -8.6, 1.0, 0.3],
		["village", "fair_tent", -4.2, -14.0, 0.95, 0.0],
		["village", "fair_tent", 6.2, -14.0, 0.95, 0.4],
		["village", "fair_tent", 12.0, -9.0, 1.0, -0.3],
		["village", "balloon_bunch", 0.6, -8.0, 1.3, 0.0],
		["village", "town_house_c", -18.0, -12.0, 1.15, 0.80],
		["village", "town_house_a", -13.6, -21.0, 1.15, 0.45],
		["village", "town_house_c", -7.0, -25.0, 1.10, 0.20],
		["village", "town_house_a", 8.6, -25.0, 1.10, -0.20],
		["village", "town_house_c", 15.2, -20.0, 1.15, -0.45],
		["village", "town_house_a", 19.4, -10.0, 1.15, -0.90],
		["village", "town_far", 0.6, -66.0, 0.62, 0.0],
		["village", "town_hills", 0.0, -104.0, 1.7, 0.0],
		["village", "town_flags", -4.6, -4.2, 1.20, 0.22, 6.9],
		["village", "town_flags", 5.0, -4.2, 1.20, -0.22, 6.9],
		["village", "town_flags", 0.0, -10.0, 1.4, 0.0, 6.4],
		["village", "town_pot", -9.2, 1.6, 1.15, 0.5],
		["village", "town_pot", 4.9, -1.2, 0.8, 1.0],
		["village", "town_pot", 10.6, -0.2, 0.9, 1.0],
		["village", "town_lamp", -5.0, -5.2, 1.15, 0.0],
		["village", "town_lamp", 0.2, -5.8, 1.15, 0.0],
		["village", "town_lamp", 5.2, -6.4, 1.15, 0.0],
		["village", "town_lamp", -9.4, -3.0, 1.15, 0.0],
		["nature", "tree_round", -12.0, -16.0, 1.6, 0.0],
		["nature", "tree_round", 12.6, -17.0, 1.6, 1.0],
	],
	"dome": [                   # (inside the house of the stars, 2.16)
		["village", "town_planet", 0.0, 0.0, 1.0, 0.0],
		["village", "town_star_globe", -7.0, -1.6, 1.0, 0.3],
		["village", "town_astrolabe", 6.4, -2.6, 1.05, -0.3],
		["village", "town_starlamp", -2.4, -5.4, 1.0, 0.0],
		["village", "town_starlamp", 3.0, -5.4, 1.0, 0.0],
	],
	"threshold": [              # (before the great library, at sunrise)
		["village", "town_square", 0.0, 4.0, 1.0, 0.0],
		["village", "town_square", 0.0, -16.0, 1.0, 0.0],
		["village", "town_library", 0.0, -9.0, 1.0, 0.0],
		["village", "town_cypress", -14.6, -8.0, 1.5, 0.0],
		["village", "town_cypress", 14.6, -8.0, 1.5, 0.0],
		["village", "town_blooms", -6.6, -4.6, 1.1, 0.3],
		["village", "town_blooms", 7.4, -4.6, 1.1, 1.3],
		["village", "town_lamp", -4.8, -2.4, 1.0, 0.0],
		["village", "town_lamp", 5.6, -1.6, 1.0, 0.0],
		["village", "town_hills", 0.0, -96.0, 1.2, 0.0],
	],
	"pottery": [                # (inside the potter's shop, 2.8)
		["village", "town_workshop", 0.0, 0.0, 1.0, 0.0],
		["village", "town_kiln", -5.6, -3.2, 1.25, 0.30],
		["village", "town_pot_rack", 5.2, -3.0, 1.15, -0.26],
		["village", "town_pot_rack", 0.9, -4.6, 1.05, 0.0],
		["village", "town_vases", 8.0, -0.8, 1.05, -0.5],
		["village", "town_vases", -8.4, -0.6, 0.95, 0.7],
		["village", "town_potter", -2.7, -2.9, 1.0, 0.2],
		["village", "town_clay", -7.4, 1.4, 0.95, 0.4],
		["village", "town_pot", 9.4, 2.0, 0.9, 0.0],
	],
	"hidden": [                 # (the secret reading room behind the great library, 2.18)
		["village", "town_stoneroom", 0.0, 0.0, 1.0, 0.0],
		["village", "town_readdesk", 0.2, -3.2, 1.15, 0.0],
		["village", "town_oldmap", 0.0, -5.18, 1.0, 0.0, 2.35],
		["village", "town_box", -3.3, -3.4, 1.15, 0.35],
		["village", "town_box", 3.6, -3.3, 1.05, -0.3],
		["village", "town_book_pile", -5.6, -1.6, 1.05, 0.7],
		["village", "town_book_pile", 5.7, -1.8, 1.0, -0.6],
		["village", "town_vases", 7.0, 0.8, 0.8, -0.7],
		["village", "town_open_book", -6.6, 0.6, 0.85, 0.75],
		["village", "town_starlamp", -7.2, 2.6, 0.9, 0.4],
		["village", "town_starlamp", 7.4, 2.8, 0.9, -0.4],
		["village", "hall_rug", 0.0, 1.8, 1.25, 0.0, 0.01],
	],
	"sealery": [                # (inside the seal maker's shop, 2.9)
		["village", "town_workshop", 0.0, 0.0, 1.0, 0.0],
		["village", "town_seal_stall", 5.4, -2.2, 1.12, -0.30],
		["village", "town_cupboard", -6.4, -1.8, 1.15, 0.40],
		["village", "town_star_desk", -2.6, -3.2, 1.05, 0.15],
		["village", "town_scrolls", 1.2, -3.8, 1.0, 0.0],
		["village", "magnifier", -4.2, -2.4, 1.5, 0.4, 0.9],
		["village", "town_starlamp", -8.8, 0.6, 1.0, 0.4],
		["village", "town_starlamp", 9.2, 0.6, 1.0, -0.4],
		["village", "hall_rug", 0.0, 2.6, 1.55, 0.0, 0.01],
	],
	"bindery": [                # (inside the binder's shop, 2.6)
		["village", "town_workshop", 0.0, 0.0, 1.0, 0.0],
		["village", "town_binder_stall", 5.4, -2.2, 1.12, -0.30],
		["village", "town_cupboard", -6.6, -1.6, 1.15, 0.40],
		["village", "town_book_pile", -4.0, -1.8, 1.20, 0.3],
		["village", "town_book_pile", 1.6, -3.2, 1.30, -0.4],
		["village", "town_scrolls", -1.6, -3.8, 0.90, 0.2],
		["village", "hall_rug", 0.0, 2.6, 1.55, 0.0, 0.01],
		["village", "town_pot", 9.0, 1.2, 1.0, 0.0],
	],
	"workshop": [               # (inside, behind the garden: only games and tales go there)
		["village", "town_workshop", 0.0, 0.0, 1.0, 0.0],
		["village", "town_machine", 3.0, -3.4, 1.25, -0.12],
		["village", "town_star_globe", -4.2, -3.0, 0.9, 0.3],
		["village", "town_workbench", -7.4, -1.4, 1.05, 0.62],
		["village", "town_boiler", 7.2, -2.6, 1.05, -0.45],
		["village", "town_skytube", 0.2, -4.4, 1.0, 0.5],
		["village", "town_pulley", -2.6, 0.2, 0.9, 0.12, 7.4],
		["village", "town_pulley", 4.6, 0.4, 0.8, -0.2, 7.4],
		["village", "town_lamp", 9.8, 1.4, 0.9, 0.0],
		["village", "hall_rug", 0.0, 2.9, 1.35, 0.0, 0.01],
	],
	"library": [
		["village", "town_hall_in", 0.0, 0.0, 1.0, 0.0],
		["village", "town_cupboard", -6.3, -2.0, 1.12, 0.34],
		["village", "town_ladder", -9.6, -2.6, 1.05, 0.95],
		["village", "town_ladder", 3.9, -6.6, 1.05, -0.45],
		["village", "town_book_pile", 8.0, -3.0, 0.9, -0.6],
		["village", "town_secret", -2.0, -3.4, 1.05, 0.05],
		["village", "town_scrolls", 2.35, -1.7, 0.95, 0.0],
		["village", "town_open_book", 6.4, -1.5, 1.05, -0.34],
		["village", "town_pot", -9.0, 1.0, 1.1, 0.0],
		["village", "town_pot", 9.0, 0.8, 1.1, 0.0],
		["village", "hall_rug", 0.0, 2.7, 1.75, 0.0, 0.01],
	],
}
## The lane of the market and of the makers: the same street, seen from two of its ends.
const STREET := [
	["village", "town_square", 0.0, 4.0, 1.0, 0.0],
	["village", "town_square", 0.0, -16.0, 1.0, 0.0],
	["village", "town_house_c", -12.0, -6.0, 1.10, 0.62],
	["village", "town_house_a", 11.8, -5.8, 1.15, -0.62],
	["village", "town_house_c", 18.2, -2.6, 1.10, -0.95],
	["village", "town_house_a", -18.6, -2.0, 1.15, 0.95],
	["village", "town_house_c", 14.6, -14.6, 1.10, -0.40],
	["village", "town_house_c", -13.4, -15.4, 1.10, 0.45],
	["village", "town_house_b", -6.6, -11.0, 1.10, 0.40],
	["village", "town_house_b", 7.8, -11.6, 1.10, -0.36],
	["village", "town_house_a", -6.4, -19.0, 1.0, 0.45],
	["village", "town_house_a", 9.6, -19.5, 1.0, -0.45],
	["village", "town_gate", 1.4, -27.0, 0.95, 0.0],
	["village", "town_far", 1.4, -70.0, 0.50, 0.0],
	["village", "town_hills", 0.0, -104.0, 1.7, 0.0],
	["village", "town_flags", 0.6, -5.0, 1.25, 0.10, 6.4],
	["village", "town_flags", 1.4, -12.0, 1.15, -0.12, 6.2],
	["village", "town_climber", -4.72, -1.45, 0.90, 0.42, 3.2],
	["village", "town_climber", 9.5, -1.0, 1.15, -0.62, 4.6],
	["village", "town_climber", -3.95, -8.6, 1.1, 0.40, 3.6],
	["village", "town_climber", 5.3, -9.2, 1.1, -0.36, 3.6],
	["village", "town_pot", -9.0, 3.4, 1.15, 0.5],
	["village", "town_pot", 9.2, 3.2, 1.15, 0.5],
	["village", "town_pot", 4.1, -2.6, 0.95, 1.0],
	["village", "town_lamp", 4.0, -7.4, 1.0, 0.0],
	["village", "town_cypress", -2.6, -24.0, 1.4, 0.0],
	["village", "town_cypress", 5.6, -24.0, 1.3, 0.0],
	["nature", "tree_round", -3.4, -36.0, 1.7, 0.0],
	["nature", "tree_round", 6.8, -36.0, 1.6, 1.0],
	["nature", "shade_tree", -10.8, 5.4, 0.9, 0.6],
]
## Where a level's number stands (its foot), and on which side of it the hero waits.
const SPOTS := {
	"port": [[Vector3(-4.75, 0, 2.55), 1.0], [Vector3(-0.15, 0, 2.75), 1.0], [Vector3(4.85, 0, 1.75), -1.0]],
	"market": [[Vector3(-4.75, 0, 2.55), 1.0], [Vector3(-0.35, 0, 2.55), 1.0], [Vector3(4.85, 0, 2.35), -1.0]],
	"crafts": [[Vector3(-4.75, 0, 2.55), 1.0], [Vector3(-0.35, 0, 2.55), 1.0], [Vector3(4.85, 0, 2.35), -1.0]],
	"garden": [[Vector3(-4.75, 0, 2.55), 1.0], [Vector3(-0.35, 0, 2.55), 1.0], [Vector3(4.85, 0, 2.35), -1.0]],
	"stars": [[Vector3(-5.75, 0, 2.65), 1.0], [Vector3(-1.95, 0, 2.65), 1.0], [Vector3(1.85, 0, 2.65), 1.0], [Vector3(5.75, 0, 2.65), -1.0]],
	"feast": [[Vector3(-5.75, 0, 2.65), 1.0], [Vector3(-1.95, 0, 2.65), 1.0], [Vector3(1.85, 0, 2.65), 1.0], [Vector3(5.75, 0, 2.65), -1.0]],
	"library": [[Vector3(-5.75, 0, 2.65), 1.0], [Vector3(-1.95, 0, 2.65), 1.0], [Vector3(1.85, 0, 2.65), 1.0], [Vector3(5.75, 0, 2.65), -1.0]],
}

var area: String = "port"
## How far the garden has come: 0 dry and still, 1 the wheel turns and it is green, 2 the fountain plays, 3 the machine runs too. -1: as far as the
## child has brought it (a tale may say another).
var garden: int = -1
## Models that are not to stand there (a game or a scene puts its own).
var hide_things: Array = []
var hero: Node3D
var eye_x: float = 0.0
## Only on the coral island: how many pieces of the jetty are mended (-1: as the child has left it), its fish, its dolphin and where that leaps.
var pieces: int = -1
## The next island that is set up has so many pieces (a game says it before it builds its place).
static var next_pieces: int = -1
## The same for the sections of the first bridge (0 to 6); and whether the timber lies recovered in the cart (-1: as saved).
var decks: int = -1
static var next_decks: int = -1
var timber: int = -1
## Mist lies over the shore beyond the bridge although that is whole (a tale lets it go).
var mist := false
var fish: MultiMeshInstance3D
var dolphin: Node3D
var sea: ShaderMaterial
## Only in the bamboo wood: the lift of the tree village (0 broken, 1 mended, -1 as saved), its basket and rope; held: a game moves it.
var lift: int = -1
var basket: Node3D
var basket_rope: MeshInstance3D
var basket_held := false
static var next_lift: int = -1
## What an island of stage 3 has already been given back by the child ({"cable": 1 ...}; what does not stand here is as saved), and things of its own that move.
var state: Dictionary = {}
static var next_state: Dictionary = {}
var own: Dictionary = {}
var leap := Vector3(12.6, 0.0, 12.0)
var _at: int = 0
var _walk: Array = []     # [from, to, seconds gone, seconds]
var _bored: float = 5.0
var _boat: Node3D


func setup(new_stage: Control, which: String) -> void:
	stage = new_stage
	area = which
	stage.world.add_child(self)
	if next_pieces >= 0:
		pieces = next_pieces
		next_pieces = -1
	if not next_state.is_empty():
		state = next_state
		next_state = {}
	if next_lift >= 0:
		lift = next_lift
		next_lift = -1
	if next_decks >= 0:
		decks = next_decks
		next_decks = -1
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	stage.sun.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	stage.sun.light_color = Color("FFE9C2")
	if area == "garden" and garden < 0:
		garden = garden_now()
	for one: Array in (_things() as Array) + (STREET if area in ["market", "crafts"] else []):
		if hide_things.has(one[1]):
			continue
		if area == "garden" and (garden < 1 and one[1] in ["town_garden", "town_blooms"] or garden < 2 and one[1] == "town_fountain"):
			one = one.duplicate()
			one[1] = str(one[1]) + "_dry"
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], one[6] if one.size() > 6 else 0.0, one[3]), one[4], one[5], self) as Node3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if ISLES.has(area) and one[1] in ISLES[area].NO_SHADOW or one[1] in ["town_far", "town_quay", "town_hills", "town_square", "town_garden", "town_garden_dry", "town_terrace", "town_workshop", "town_planet", "town_library", "town_stoneroom"] else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	call("_fill_" + area if not ISLES.has(area) else "_fill_isle")
	if area not in ["stars", "library", "workshop", "bindery", "pottery", "sealery", "hidden", "dome", "invent", "cloud", "glow", "crystal", "lantern"]:
		stage.call("add_clouds", 5, 26.0, -84.0)
	add_folk(((ISLES[area].FOLK if ISLES.has(area) else FOLK[area]) as Array + (own.get("folk", []) as Array)).filter(func(one: Array) -> bool: return garden != 0 or one[0] != "butterfly"))
	hero = stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], HERO_SIZE)
	doel = stage.call("add_doel", Vector3.ZERO, DOEL_SIZE)
	stage.call("add_blob_shadow", doel, 0.26, true)
	add_effects()
	stage.call("join_still", self)


func _things() -> Array:
	return ISLES[area].THINGS if ISLES.has(area) else THINGS[area]


func _spots() -> Array:
	return ISLES[area].SPOTS if ISLES.has(area) else SPOTS[area]


func _fill_isle() -> void:
	ISLES[area].set_up(self)


func _fill_port() -> void:
	surface = -0.52
	stage.call("add_water", Vector3(6.0, -0.52, -18.0), Vector2(150.0, 84.0), false, Color("0E7F96"), Color("49C4C0"), false)
	_boat = put("town_boat", Vector3(13.6, -0.50, -14.5), 1.30, 2.95)
	stage.call("bob", _boat, 0.05, 0.9)
	for one: Array in [[5.6, 6.3, 0.5], [6.6, 5.9, 0.42], [-6.8, 6.8, 0.5], [8.6, 4.9, 0.5]]:
		stage.call("add_nature", "lily", Vector3(one[0], -0.50, one[1]), one[2], one[0])


func _fill_pottery() -> void:
	call("_fill_workshop")
	stage.env.ambient_light_color = Color(1.0, 0.90, 0.80)      # (the fire warms the room)
	add_glow(Vector3(-5.3, 1.1, -1.4), Vector2(3.4, 3.4), Color("FF9A3C"), false, null, 0.9)
	stage.call("spin", put("town_clay", Vector3(-2.7, 0.92, -2.9), 1.0), Vector3.UP, 2.4)


func _fill_hidden() -> void:
	stage.call("set_mood", "evening")
	stage.env.ambient_light_color = Color(0.96, 0.84, 0.74)     # (old stone in the light of lamps: secret, but snug)
	stage.env.ambient_light_energy = 0.92
	stage.sun.light_color = Color("FFDCA8")
	stage.sun.light_energy = 0.55
	for at: Vector3 in [Vector3(-5.4, 2.9, -1.4), Vector3(0.0, 2.9, -1.4), Vector3(5.4, 2.9, -1.4), Vector3(-1.0, 1.9, -3.0), Vector3(-7.2, 0.9, 2.8), Vector3(7.4, 0.9, 3.0)]:
		add_glow(at, Vector2(3.2, 3.2), Color("FFB84D"), false, null, 0.7)


func _fill_sealery() -> void:
	call("_fill_workshop")
	stage.env.ambient_light_color = Color(0.94, 0.90, 0.92)
	for x: float in [-8.8, 9.2]:
		add_glow(Vector3(x, 1.0, 0.9), Vector2(3.0, 3.0), Color("FFB84D"), false, null, 0.8)


func _fill_bindery() -> void:
	call("_fill_workshop")


func _fill_market() -> void:
	stage.call("add_ground", Color("7DBB4A"), Vector2(160, 160), -0.06)


func _fill_crafts() -> void:
	_fill_market()
	# The jar turns on its stone, and the fire is warm.
	stage.call("spin", put("town_clay", Vector3(-1.55, 1.06, -2.0), 1.15), Vector3.UP, 2.4)
	add_glow(Vector3(-2.52, 1.15, -3.5), Vector2(2.6, 2.6), Color("FFA23C"), false, null, 0.7)


func _fill_garden() -> void:
	if garden < 2 and not hide_things.has("town_fountain"):   # still water in the basin
		stage.call("add_water", Vector3(0.0, 0.70, -3.6), Vector2(4.84, 4.84), true, Color("0E7F96"), Color("49C4C0"), false)
	surface = -0.55
	stage.call("add_water", Vector3(-11.8, -0.55, -6.0), Vector2(12.0, 60.0), false, Color("0E7F96"), Color("49C4C0"), false)
	stage.call("spin", put("town_wheel", Vector3(-9.4, 1.95, -2.6), 1.15, 0.55), Vector3.BACK, 0.55 if garden > 0 else 0.0)
	for one: Array in [[-0.42, 1.62, 1.0, 0.9], [0.10, 2.05, 0.72, -1.25]]:
		var at := Vector3(7.0, 0.12, -1.25) + Vector3(one[0], one[1], 0.46).rotated(Vector3.UP, -0.30)
		stage.call("spin", put("town_gear", at, one[2], -0.30), Vector3.BACK, one[3] if garden > 2 else 0.0)


func _fill_dome() -> void:
	stage.call("set_mood", "night")
	stage.call("add_ground", Color("24452F"), Vector2(220, 220), -4.0)
	stage.env.ambient_light_color = Color(0.70, 0.70, 0.92)
	stage.env.ambient_light_energy = 1.15
	stage.sun.light_energy = 0.6
	add_stars(self)
	if not hide_things.has("town_orrery"):
		stage.call("spin", put("town_orrery", Vector3(0.3, 0.0, -2.6), 1.35), Vector3.UP, 0.5 if garden != 0 else 0.0)
	if garden == 0:                        # (the great machine sleeps: only the two lamps are lit)
		stage.env.ambient_light_energy = 0.62
		stage.sun.light_energy = 0.3
	else:
		for k in 8:                        # warm light along the foot of the arches, and under the machine
			var a := lerpf(-1.75, 1.75, k / 7.0)
			add_glow(Vector3(sin(a) * 8.2, 0.9, -cos(a) * 8.2), Vector2(3.4, 2.6), Color("FFB850"), false, null, 0.5)
		add_glow(Vector3(0.3, 0.25, -1.4), Vector2(6.4, 2.4), Color("8FD8FF"), false, null, 0.55)
		add_glow(Vector3(0.3, 2.7, -2.9), Vector2(5.6, 5.6), Color("6FB8FF"), false, null, 0.35)
	for at: Vector3 in [Vector3(-2.4, 0.7, -5.2), Vector3(3.0, 0.7, -5.2)]:
		add_glow(at, Vector2(3.2, 3.2), Color("FFC65A"), false, null, 0.7)


func _fill_threshold() -> void:
	stage.call("set_mood", "morning")
	stage.sun.light_color = Color("FFD9A0")
	stage.call("add_ground", Color("7DBB4A"), Vector2(160, 160), -0.06)
	if not hide_things.has("word_bab"):
		put("word_bab", Vector3(0.0, 0.64, -8.45), 3.3)


func _fill_workshop() -> void:
	stage.call("set_mood", "morning")
	stage.env.ambient_light_energy = 0.95
	for one: Array in ([[-0.42, 1.62, 1.0, 0.9], [0.10, 2.05, 0.72, -1.25]] if area == "workshop" else []):
		stage.call("spin", put("town_gear", Vector3(3.0, 0.0, -3.4) + (Vector3(one[0], one[1], 0.46) * 1.25).rotated(Vector3.UP, -0.12), one[2] * 1.25, -0.12), Vector3.BACK, one[3] if garden != 2 else 0.0)
	for x: float in [-5.0, 0.0, 5.0]:
		add_glow(Vector3(x, 6.0, -1.4), Vector2(2.6, 2.6), Color("FFC65A"), false, null, 0.55)


func _fill_stars() -> void:
	stage.call("set_mood", "night")
	stage.call("add_ground", Color("24452F"), Vector2(220, 220), -9.0)
	# A clear night, not a dark one: a child wants to see who is there.
	stage.env.ambient_light_color = Color(0.52, 0.58, 0.86)
	stage.env.ambient_light_energy = 1.15
	stage.sun.light_energy = 0.55
	var sky := Node3D.new()
	sky.position = Vector3(0.0, -3.5, 0.0)
	stage.world.add_child(sky)
	add_stars(sky)
	bright(put("crescent", Vector3(16.4, 7.0, -36.0), 3.0), 1.0)
	add_glow(Vector3(16.4, 8.4, -36.4), Vector2(11.0, 11.0), Color("FFF2C0"), false, null, 0.45)
	for one: Vector3 in [Vector3(-17.0, -4.6, -14.0), Vector3(-9.4, -5.0, -17.0), Vector3(9.0, -4.6, -17.0), Vector3(17.4, -5.0, -14.4), Vector3(14.0, -4.0, -27.0), Vector3(-15.0, -4.2, -27.0)]:
		add_glow(one, Vector2(6.0, 5.0), Color("FFB850"), false, null, 0.55)
	for one: Vector3 in [Vector3(-7.4, -4.6, -47.0), Vector3(-3.0, -5.4, -46.0), Vector3(3.6, -5.0, -46.6), Vector3(7.6, -4.4, -48.0), Vector3(0.0, 1.2, -56.0)]:
		add_glow(one, Vector2(5.0, 3.6), Color("FFC65A"), false, null, 0.5)
	var lit: Array = []
	for post: Vector2 in [Vector2(-12.4, 5.5), Vector2(-11.6, 1.5), Vector2(-9.2, -2.2), Vector2(-5.4, -4.6), Vector2(-1.0, -5.6), Vector2(3.4, -5.2), Vector2(7.6, -3.6), Vector2(10.8, -0.8), Vector2(12.4, 3.0)]:
		lit.append([Vector3(post.x, 1.85, post.y), 1.0, Color("FFC65A")])
	for one: Array in lit:
		add_glow(one[0], Vector2(2.3, 2.3), one[2], false, null, 0.8)


func _fill_feast() -> void:
	stage.call("set_mood", "evening")
	stage.sun.rotation_degrees = Vector3(-30.0, -42.0, 0.0)
	stage.call("add_ground", Color("6E9A46"), Vector2(160, 160), -0.06)
	for one: Array in [[-5.0, 3.25, -5.2], [0.2, 3.25, -5.8], [5.2, 3.25, -6.4], [-9.4, 3.25, -3.0]]:
		add_glow(Vector3(one[0], one[1], one[2]), Vector2(2.4, 2.4), Color("FFC65A"), false, null, 0.8)
	add_glow(Vector3(7.2, 2.6, -2.2), Vector2(5.6, 5.0), Color("FFD36A"), false, null, 0.45)


func _fill_library() -> void:
	stage.call("set_mood", "morning")
	for x: float in [-7.4, -2.6, 2.6, 7.4]:      # morning falls in through the high windows
		add_glow(Vector3(x, 7.2, -5.0), Vector2(3.6, 7.0), Color("FFF0C8"), false, null, 0.32)
	for x: float in [-6.2, 6.2, -3.2, 3.2]:
		add_glow(Vector3(x, 5.0, -1.2 if absf(x) > 4.0 else -4.4), Vector2(3.0, 3.0), Color("FFC65A"), false, null, 0.55)


static func garden_now() -> int:
	var Journey := preload("res://scripts/learning/journey.gd")
	var step := preload("res://scripts/learning/mission_session.gd")
	if str(step.active.get("id", "")) == "s2_l10" and step.results.has("shape_gates"):
		return 1
	for i in [3, 2, 1]:
		if Journey.is_passed("s2_l%d" % (9 + i)):
			return i
	return 0


func ground(_x: float, _z: float) -> float:
	return 0.0


# --- what the page asks (as MapWorld) -----------------------------------------

func frame(box: Vector2) -> void:
	# A squarer screen sees as much from side to side, and more above and below.
	var wide := box.x / maxf(1.0, box.y)
	var eye: Array = ISLES[area].EYE if ISLES.has(area) else EYE
	var fov := float(eye[2])
	if wide < 16.0 / 9.0:
		fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov) * 0.5) * (16.0 / 9.0) / wide))
	stage.call("look", eye[0], eye[1], fov)


func count() -> int:
	return _spots().size()


func node_point(i: int) -> Vector3:
	return _spots()[i][0]


func spot(p: Vector3) -> Vector2:
	return stage.call("project", p)


func pixels(p: Vector3) -> float:
	return spot(p).distance_to(spot(p + Vector3(1.0, 0.0, 0.0)))


func hero_rect() -> Rect2:
	var foot := spot(hero.position)
	var tall := foot.y - spot(hero.position + Vector3(0, 1.95, 0)).y
	return Rect2(foot.x - tall * 0.24, foot.y - tall, tall * 0.48, tall)


func sees(_i: int) -> bool:
	return true


func half_view() -> float:
	return 100.0


func look_at_x(_x: float) -> void:
	pass


func glide(_x: float, _seconds: float) -> void:
	pass


func stop_glide() -> void:
	pass


func drag(_pixels: float) -> void:
	pass


func fling(_pixels: float) -> void:
	pass


func _side(i: int) -> float:
	return _spots()[i][1]


func _stand(i: int) -> Vector3:
	if ISLES.has(area):                    # (the map looks down from higher up: in front of the number, not behind it)
		return node_point(i) + Vector3(2.3 * _side(i), 0.0, 1.0)
	return node_point(i) + Vector3(1.62 * _side(i), 0.0, 0.05)


func _perch(i: int) -> Vector3:
	if ISLES.has(area):
		return node_point(i) + Vector3(3.5 * _side(i), 0.02, 1.5)
	return node_point(i) + Vector3(2.62 * _side(i), 0.02, 0.75)


func stand_at(i: int) -> void:
	_at = i
	_walk.clear()
	hero.position = _stand(i)
	hero.rotation.y = -0.35 * _side(i)
	doel.position = _perch(i)
	doel.rotation.y = PI if _side(i) > 0.0 else 0.0


func walk_to(i: int) -> void:
	var from := hero.position
	var to := _stand(i)
	_at = i
	if from.distance_to(to) < 0.05:
		arrived.emit()
		return
	_walk = [from, to, 0.0, clampf(from.distance_to(to) / WALK, 0.5, 2.4), doel.position, _perch(i)]
	Stage3D.play_anim(hero, ["Walk"] as Array[String])
	_bored = 6.0


func is_walking() -> bool:
	return not _walk.is_empty()


func cheer(clip: String, seconds: float) -> void:
	Stage3D.act(hero, clip, seconds, "Idle")
	Stage3D.act(doel, "WingCelebrate", seconds, "Idle")
	_bored = seconds + 5.0


func _process(delta: float) -> void:
	super(delta)
	if ISLES.has(area):
		ISLES[area].live(self, _t)
	if hero == null:
		return
	if not _walk.is_empty():
		_walk[2] = float(_walk[2]) + delta
		var u := clampf(float(_walk[2]) / float(_walk[3]), 0.0, 1.0)
		var from: Vector3 = _walk[0]
		var to: Vector3 = _walk[1]
		# In front of the numbers he passes, not through them.
		hero.position = from.lerp(to, u) + Vector3(0.0, 0.0, 1.0 * sin(PI * u))
		var way := to - from + Vector3(0.0, 0.0, PI * cos(PI * u))
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(way.x, way.z), minf(1.0, delta * 10.0))
		var e := u * u * (3.0 - 2.0 * u)
		doel.position = (_walk[4] as Vector3).lerp(_walk[5], e) + Vector3(0.0, 1.5 * sin(PI * e), 0.0)
		doel.rotation.y = 0.0 if to.x > from.x else PI
		if u >= 1.0:
			_walk.clear()
			Stage3D.play_anim(hero, ["Idle"] as Array[String])
			create_tween().tween_property(hero, "rotation:y", -0.35 * _side(_at), 0.3)
			doel.rotation.y = PI if _side(_at) > 0.0 else 0.0
			arrived.emit()
		return
	_bored -= delta
	if _bored <= 0.0:
		_bored = randf_range(7.0, 11.0)
		if hero.has_method("_current_anim") and hero.call("_current_anim") in ["Walk", "Run"]:      # (a story lets the child walk: no waving while its feet go on)
			return
		Stage3D.act(hero, "Wave" if randf() < 0.5 else "LookAround", 2.2, "Idle")
