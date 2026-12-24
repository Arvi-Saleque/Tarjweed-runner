extends "res://scripts/learning/activities/place_stage.gd"
## TrainStage - the railway halt of the alphabet train: a red-roofed village
## station with its clock, benches, luggage and waiting people, a main line, a
## side track for the loose carriages, points, a signal and a water tower,
## rice fields and homes behind.
##
## PLACES, PATHS and YARDS are read by tools/blender/places/plan.py, which
## paints the land. Only looks live here; the game is alphabet_train.gd.

const DIR := "res://assets/premium/train/"
## Top of the rails.
const RAIL := 0.22

## [set, model, x, z, size, turn, how wide its soft shadow is]
const PLACES := [
	["village", "station", 0.0, -2.9, 1.0, 0.0, 0.0],
	["village", "water_tower", -9.6, -3.4, 1.0, 0.5, 1.5],
	["village", "signal_post", 8.6, -1.9, 1.05, 0.0, 0.5],
	["village", "points_post", -4.9, 2.1, 1.0, 0.0, 0.5],
	["village", "perch_post", -5.75, 5.75, 1.0, 0.3, 0.45],
	["village", "house_mud_a", -14.6, -12.6, 1.25, 0.5, 3.0],
	["village", "house_tin_b", 14.0, -14.6, 1.25, -0.35, 3.0],
	["village", "haystack", 10.6, -10.6, 1.2, 0.0, 1.5],
	["village", "well", -11.0, -9.4, 1.1, 0.2, 1.5],
	["village", "fence", 7.7, -4.6, 1.0, 0.0, 0.6],
	["village", "fence", 10.3, -4.6, 1.0, 0.0, 0.6],
	["village", "fence", 12.9, -4.6, 1.0, 0.0, 0.6],
	["nature", "krishnachura", 5.6, -7.6, 1.5, 2.4, 2.7],
	["nature", "mango", -7.4, -9.4, 1.45, 0.4, 2.7],
	["nature", "mango", 18.0, -9.0, 1.5, 1.9, 2.7],
	["nature", "jackfruit", -18.0, -8.6, 1.4, 1.0, 2.4],
	["nature", "coconut", -12.6, -6.6, 1.2, 2.6, 1.5],
	["nature", "coconut_b", 0.6, -11.0, 1.2, 0.2, 1.5],
	["nature", "coconut", 12.6, -8.4, 1.2, 0.9, 1.5],
	["nature", "taal", -3.0, -15.0, 1.25, 0.9, 1.5],
	["nature", "banana", 16.4, -4.4, 1.2, 1.2, 1.4],
	["nature", "banana", -13.6, -4.0, 1.15, 0.3, 1.4],
	["nature", "bush_hibiscus", 7.0, -5.6, 1.0, 1.2, 1.0],
	["nature", "bush_pink", -7.2, -4.6, 1.0, 0.7, 1.0],
	["nature", "bush", 9.4, -6.0, 1.1, 0.2, 1.1],
	["nature", "bush", -8.6, -6.6, 1.2, 2.2, 1.1],
	["nature", "kash", -11.4, -1.6, 1.0, 0.0, 0.0],
	["nature", "kash", 11.6, -1.7, 1.0, 1.0, 0.0],
	["nature", "fern", 8.2, 6.0, 1.1, 2.0, 0.5],
	["nature", "taro", -8.4, 5.4, 0.9, 1.3, 0.6],
]
## Trodden earth: [[x, z] ..., half width] and round yards [x, z, radius].
const PATHS := [
	[[[-32.0, 0.0], [32.0, 0.0]], 1.0],
	[[[-5.0, 4.2], [32.0, 4.2]], 1.0],
	[[[-13.0, 0.4], [-9.0, 2.1], [-5.0, 4.0]], 1.0],
	[[[-6.6, -1.6], [-9.0, -6.0], [-13.4, -10.0]], 0.6],
]
const YARDS := [
	[0.0, -2.8, 6.6],
	[-5.0, 2.0, 0.9],
]
## On the platform: [model, x, y, z, size, turn].
const ON_TOP := [
	["station_clock", -5.55, 0.45, -2.0, 1.0, 0.0], ["luggage", -4.65, 0.45, -1.95, 0.95, 0.1], ["clay_pots", 5.25, 0.45, -3.4, 0.6, 1.0],
]
const FOLK := [
	["station_master", Vector3(-0.75, 0.45, -1.95), "stay", {"face": 5, "size": 1.12, "clips": ["look", "idle", "look"]}, true],
	["visitor_man", Vector3(-3.6, 0.45, -1.95), "stay", {"face": 30, "size": 1.1, "clips": ["look", "idle", "talk"]}, true],
	["visitor_child", Vector3(1.05, 0.45, -1.75), "stay", {"face": 5, "size": 1.12, "clips": ["look", "wave", "look", "idle"]}, true],
	["mother", Vector3(3.45, 0.45, -1.95), "stay", {"face": -25, "size": 1.1, "clips": ["idle", "look", "talk"]}, false],
	["elder", Vector3(1.6, 0.45, -2.66), "stay", {"face": 0, "size": 1.05, "clips": ["sit", "sit_talk", "sit"]}, true],
	["tea_seller", Vector3(4.6, 0.45, -1.9), "stay", {"face": -40, "size": 1.1, "clips": ["pour", "talk", "look"]}, false],
	["farmer", Vector3(8.6, 0.3, -11.4), "stay", {"face": 40, "size": 1.15, "clips": ["harvest", "harvest", "look"]}, true],
	["cow", Vector3(-15.0, 0.1, -6.8), "roam", {"round": 0.7, "hungry": 0.9, "clips": ["look"], "face": -60}, false],
	["egret", Vector3(4.0, 0.3, -12.0), "perch", {"size": 1.3, "spots": [Vector3(4.0, 0.3, -12.0), Vector3(11.4, 0.1, -9.4), Vector3(-5.0, 0.2, -11.0)], "rest": [10.0, 20.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, false],
]

var _arm: Node3D
var handle: Node3D               # the points' lever


static func build(into: Control) -> Node3D:
	var halt := new() as Node3D
	halt.name = "Halt"
	halt.set("stage", into)
	into.world.add_child(halt)
	halt.call("_fill")
	return halt


func _fill() -> void:
	view = [Vector3(0.0, 6.1, 13.3), Vector3(0.0, 1.0, -1.0), 45.0]
	view_in = [Vector3(-2.6, 1.6, 7.8), Vector3(2.6, 1.3, -1.6), 44.0]
	doel_home = Vector3(-5.75, 1.42, 5.75)
	doel_turn = -0.75
	fly_spots = [Vector3(-7.4, 1.4, 3.4), Vector3(8.0, 1.2, 5.0)]
	morning("day")
	add_land(DIR + "T_Land.png")
	for k in 31:
		_put("track", Vector3(-30.0 + 2.0 * float(k), 0, 0))
	for k in 10:
		_put("track", Vector3(-4.5 + 2.0 * float(k), 0, 4.2))
	_put("track_switch", Vector3(-9.0, 0, 0))
	add_places(PLACES)
	for one: Array in ON_TOP:
		_put(one[0], Vector3(one[1], one[2], one[3]), one[4], one[5])
	for k in (28 if _low else 60):   # rice, row by row
		var p := Vector3(6.6 + 1.5 * float(k % 10) + 0.3 * float(k / 10 % 2), 0.0, -9.6 - 1.05 * float(k / 10))
		if absf(p.x - 10.6) + absf(p.z + 10.6) > 2.0:
			(stage.call("add_nature", "rice_b" if k % 3 == 0 else "rice_a", Vector3(p.x, ground(p.x, p.z), p.z), 1.25, float(k) * 1.7) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_grass(70, Vector2(5.7, 7.2), Vector2(-9.0, -5.0), 9.0)
	stage.call("_add_woods")
	stage.call("add_clouds", 4, 13.0, -48.0)
	stage.call("join_still")
	_arm = _put("signal_arm", Vector3(8.6, 2.75, -1.86), 1.05, 0.0, self)
	handle = _put("points_handle", Vector3(-4.9, 0.30, 2.1), 1.0, 0.0, self)
	handle.rotation.z = 0.5
	add_folk(FOLK)
	life.call("add", "butterfly", Vector3(-7.4, 1.0, 5.8), "flit", {"size": 0.95, "tint": Color("FFD25A"), "flowers": [Vector3(-7.6, 0.9, 6.0), Vector3(7.4, 0.9, 6.2), Vector3(-7.0, 1.1, -4.2)]})
	life.call("ready_up")
	add_effects()


func _put(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0, parent: Node3D = null) -> Node3D:
	var node := stage.call("add_village", kind, at, size, turn, parent) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## The signal's arm: up lets the train go.
func signal_go(on: bool) -> void:
	create_tween().tween_property(_arm, "rotation:z", -0.75 if on else 0.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
