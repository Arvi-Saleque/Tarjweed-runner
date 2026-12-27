extends RefCounted
## StageLife - who is at work in the shared places of the learning games (PresetStage);
## the maktab, the pond, the halt, the garden and the fair have their people in their
## own scripts. All in the background or at the edges, busy with small quiet things,
## never between the child and an answer; nobody walks through the middle of the
## picture. Low has about half of them.

const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## [kind, place, way of life, its needs, also on Low]. "face" is in degrees: 0 looks at the child.
const FOLK := {
	"roads": [
		["cow", Vector3(-15.0, 0, 3.4), "roam", {"round": 0.7, "hungry": 0.9, "clips": ["look"], "face": 60}, true],
		["goat", Vector3(1.8, 0, 2.0), "roam", {"round": 0.6, "hungry": 0.9}, true],
		["mother", Vector3(5.0, 0, 4.2), "stay", {"face": 20, "size": 1.0, "clips": ["look", "wave", "idle"]}, true],
		["student_boy", Vector3(-4.6, 0, -12.4), "stay", {"face": 0, "size": 1.0, "clips": ["wave", "look", "wave"]}, true],
		["farmer", Vector3(11.6, 0, -12.0), "stay", {"face": 10, "size": 1.0, "clips": ["harvest", "look"]}, false],
		["elder", Vector3(-17.6, 0, -11.4), "stay", {"face": 40, "size": 1.0, "clips": ["look", "wave"]}, false],
	],
	"rails": [
		["visitor_child", Vector3(6.0, 0, -7.0), "stay", {"face": 10, "size": 1.0, "clips": ["look", "wave", "idle"]}, true],
		["student_girl", Vector3(6.2, 0, 7.4), "stay", {"face": 170, "size": 1.0, "clips": ["look", "wave", "idle"]}, true],
		["mother", Vector3(5.6, 0, -1.8), "stay", {"face": 10, "size": 1.0, "clips": ["idle", "look"]}, false],
		["station_master", Vector3(-8.6, 0, -2.2), "stay", {"face": 5, "size": 1.0, "clips": ["look", "idle", "look"]}, true],
		["cow", Vector3(-4.6, 0, -6.2), "roam", {"round": 0.5, "hungry": 0.9, "clips": ["look"], "face": 60}, false],
	],
	"yard": [
		["mother", Vector3(-7.3, 0, -6.6), "stay", {"face": 30, "clips": ["fold", "fold", "look", "idle"]}, true],
		["visitor_child", Vector3(7.9, 0, -6.6), "stay", {"face": -60, "clips": ["wave", "talk", "look", "idle"]}, true],
		["student_girl", Vector3(4.3, 0, -7.0), "stay", {"face": 60, "clips": ["talk", "look", "idle"]}, false],
		["cow", Vector3(12.6, 0, -5.6), "roam", {"face": -110, "round": 0.5, "hungry": 0.9, "clips": ["look"]}, true],
		["hen", Vector3(-10.4, 0, -4.6), "roam", {"size": 1.4, "round": 0.9, "clips": ["flap", "eat"]}, true],
		["sparrow", Vector3(-13.0, 0, -1.2), "perch", {"size": 1.5, "spots": [Vector3(-13.0, 0, -1.2), Vector3(12.2, 0, -2.4), Vector3(-10.4, 0, -2.6)], "rest": [9.0, 20.0], "beat": 1.7, "pace": 4.5}, false],
	],
	"night": [
		["cat", Vector3(-5.2, 0, -4.4), "stay", {"face": 20, "size": 1.5, "clips": ["sit", "sit", "sit", "stretch"]}, true],
	],
	"lane": [
		["elder", Vector3(-8.4, 0, -6.4), "stay", {"face": 25, "clips": ["sit", "sit_talk"]}, true],
		["visitor_man", Vector3(-6.9, 0, -6.2), "stay", {"face": -50, "clips": ["sit_talk", "sit", "sit"]}, false],
		["mother", Vector3(8.2, 0, -6.6), "stay", {"face": -20, "clips": ["fold", "look", "idle"]}, true],
		["student_girl", Vector3(13.0, 0, -5.4), "route", {"path": [Vector3(13.0, 0, -5.4), Vector3(-13.0, 0, -5.4)], "walk": "walk_book", "pause": [12.0, 20.0]}, false],
		["goat", Vector3(11.4, 0, -5.8), "roam", {"round": 0.7, "hungry": 0.9}, false],
	],
	"orchard": [
		["farmer", Vector3(-9.2, 0, -10.6), "stay", {"face": 150, "clips": ["pluck", "pluck", "look"]}, true],
		["student_boy", Vector3(9.4, 0, -10.2), "stay", {"face": -30, "clips": ["look", "wave", "idle"]}, true],
		["mother", Vector3(10.7, 0, -10.6), "stay", {"face": -50, "clips": ["talk", "look", "idle"]}, false],
		["goat", Vector3(-12.0, 0, -7.6), "roam", {"round": 0.9, "hungry": 0.9}, true],
		["kid", Vector3(-10.8, 0, -7.0), "roam", {"round": 0.8, "clips": ["jump", "eat"]}, false],
	],
	"valley": [
		["farmer", Vector3(-7.6, 0, -6.4), "stay", {"face": 40, "clips": ["harvest", "harvest", "look"]}, true],
		["cow", Vector3(10.6, 0, -9.4), "roam", {"round": 0.7, "hungry": 0.9, "clips": ["look"], "face": -60}, true],
		["egret", Vector3(-3.2, 0, -11.0), "perch", {"size": 1.3, "spots": [Vector3(-3.2, 0, -11.0), Vector3(3.6, 0, -14.0), Vector3(3.3, 0, -8.6)], "rest": [10.0, 20.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, false],
	],
	"riverbank": [
		["mother", Vector3(-7.0, 0, -6.4), "stay", {"face": 30, "clips": ["fold", "look", "talk"]}, true],
		["farmer", Vector3(9.0, 0, -6.2), "stay", {"face": -40, "clips": ["harvest", "harvest", "look"]}, false],
		["egret", Vector3(-5.6, 0, -5.0), "perch", {"size": 1.3, "spots": [Vector3(-5.6, 0, -5.0), Vector3(6.4, 0, -5.2), Vector3(11.0, 0, 0.9)], "rest": [9.0, 18.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, true],
	],
}


static func add(life: Node3D, entry: Array) -> Dictionary:
	var more: Dictionary = (entry[3] as Dictionary).duplicate(true)
	if more.has("face"):
		more["yaw"] = deg_to_rad(float(more["face"]))
	if more.has("clips"):
		more["first"] = more["clips"][0]
	return life.call("add", entry[0], entry[1], entry[2], more)


## A duck and her ducklings, round and round on the water.
static func ducks(life: Node3D, at: Vector3, long: float, wide: float, little: int, size: float = 1.4) -> Dictionary:
	var path: Array = []
	for i in 8:
		var a := TAU * float(i) / 8.0
		path.append(at + Vector3(cos(a) * long, -0.20 * size, sin(a) * wide))
	var duck: Dictionary = life.call("add", "duck", path[0], "swim", {"size": size, "path": path, "pace": 0.42, "along": 2.0})
	for i in little:
		life.call("add", "duckling", path[0] + Vector3(0, 0.12 * size, 0), "follow", {"size": size, "who": duck, "gap": 0.7 + 0.42 * float(i), "leads": i == 0, "aside": 0.14 * (1.0 if i % 2 == 0 else -1.0), "wet": true, "first": "swim"})
	return duck


## Egrets on their way, high at the back.
static func flock(life: Node3D, at: Vector3, count: int) -> void:
	var path: Array = []
	for i in 8:
		var a := TAU * float(i) / 8.0
		path.append(at + Vector3(cos(a) * 34.0, 0.0, sin(a) * 6.0))
	for i in count:
		var row := float((i + 1) / 2)
		life.call("add", "egret", path[0], "soar", {"path": path, "along": 20.0, "pace": 4.0, "size": 1.5, "aside": Vector3((1.0 if i % 2 == 0 else -1.0) * row * 1.6, 0.1 * row, -1.4 * row)})
