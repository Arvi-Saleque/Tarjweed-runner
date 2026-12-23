extends RefCounted
## StageLife - who is at work behind the little learning games (StagePresets):
## the teacher and his pupils in the maktab, passengers at the station, keepers
## in the market, a family at the fair. All in the background or at the edges,
## busy with small quiet things, never between the child and an answer; nobody
## walks through the middle of the picture. Low has about half of them.

const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## [kind, place, way of life, its needs, also on Low]. "face" is in degrees: 0 looks at the child.
const FOLK := {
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
	"station": [
		["station_master", Vector3(5.2, 0.45, -1.7), "stay", {"face": -20, "clips": ["look", "idle", "signal"]}, true],
		["visitor_man", Vector3(-1.6, 0.45, -1.9), "stay", {"face": 40, "clips": ["look", "idle", "talk"]}, true],
		["visitor_woman", Vector3(-0.5, 0.45, -2.0), "stay", {"face": -40, "clips": ["talk", "look", "idle"]}, false],
		["visitor_child", Vector3(-1.0, 0.45, -1.6), "stay", {"face": 5, "clips": ["wave", "look", "idle", "look"]}, true],
		["mother", Vector3(-4.7, 0.45, -1.9), "stay", {"face": 10, "clips": ["idle", "look"]}, false],
		["elder", Vector3(1.6, 0.45, -2.0), "stay", {"face": 0, "clips": ["sit", "sit_talk", "sit"]}, true],
		["tea_seller", Vector3(3.2, 0.45, -1.8), "stay", {"face": -70, "clips": ["pour", "talk", "look"]}, false],
	],
	"market": [
		["shopkeeper", Vector3(-7.7, 0, -7.0), "stay", {"face": -10, "clips": ["give", "talk", "look"]}, true],
		["fruit_seller", Vector3(1.4, 0, -7.0), "stay", {"face": 0, "clips": ["talk", "give", "look"]}, true],
		["tea_seller", Vector3(6.4, 0, -9.0), "stay", {"face": -10, "clips": ["pour", "pour", "look"]}, false],
		["mother", Vector3(-9.6, 0, -6.4), "stay", {"face": 160, "clips": ["look", "talk"]}, false],
		["visitor_man", Vector3(10.6, 0, -6.3), "stay", {"face": 150, "clips": ["look", "talk", "idle"]}, true],
		["visitor_child", Vector3(11.4, 0, -6.2), "stay", {"face": 120, "clips": ["look", "wave"]}, false],
	],
	"pond": [
		["fisherman", Vector3(3.4, 0, -5.5), "stay", {"face": -15, "clips": ["cast", "cast", "look"]}, true],
		["fisherman", Vector3(-3.4, 0, -5.7), "stay", {"face": 25, "clips": ["look", "cast", "cast"]}, false],
		["elder", Vector3(-7.8, 0, -4.4), "stay", {"face": 50, "clips": ["sit", "sit_talk", "sit"]}, true],
		["visitor_child", Vector3(-7.0, 0, -4.9), "stay", {"face": 40, "clips": ["look", "wave", "look"]}, false],
		["mother", Vector3(-5.2, 0, -9.4), "stay", {"face": 20, "clips": ["fold", "fold", "look"]}, false],
		["egret", Vector3(6.6, 0, -4.4), "perch", {"size": 1.3, "spots": [Vector3(6.6, 0, -4.4), Vector3(1.0, 0, -5.4), Vector3(9.0, 0, 1.6)], "rest": [8.0, 16.0], "glides": 0.6, "beat": 0.6, "pace": 2.6, "clips": ["eat", "idle", "eat"]}, true],
	],
	"valley": [
		["farmer", Vector3(-7.6, 0, -6.4), "stay", {"face": 40, "clips": ["harvest", "harvest", "look"]}, true],
		["cow", Vector3(10.6, 0, -9.4), "roam", {"round": 0.7, "hungry": 0.9, "clips": ["look"], "face": -60}, true],
		["egret", Vector3(-3.2, 0, -11.0), "perch", {"size": 1.3, "spots": [Vector3(-3.2, 0, -11.0), Vector3(3.6, 0, -14.0), Vector3(3.3, 0, -8.6)], "rest": [10.0, 20.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, false],
	],
	"maktab": [
		["imam", Vector3(6.1, 0, -5.2), "stay", {"size": 1.45, "face": -25, "clips": ["teach", "teach", "talk", "idle"]}, true],
		["student_girl", Vector3(8.8, 0, -3.0), "stay", {"size": 1.45, "face": -110, "clips": ["read", "read", "sit"]}, true],
		["student_boy", Vector3(-8.3, 0, -2.6), "stay", {"size": 1.45, "face": 70, "clips": ["read", "read", "sit", "sit_talk"]}, true],
		["student_girl", Vector3(-6.9, 0, -1.2), "stay", {"size": 1.45, "face": 100, "clips": ["read", "sit", "read"]}, false],
		["student_boy", Vector3(-9.8, 0, 2.0), "route", {"size": 1.45, "path": [Vector3(-9.8, 0, 3.0), Vector3(-9.6, 0, -3.8), Vector3(-6.2, 0, -5.4)], "walk": "walk_book", "back": "salam", "pause": [10.0, 18.0], "lag": 0.5}, false],
	],
	"fair": [
		["shopkeeper", Vector3(-10.9, 0, -8.0), "stay", {"face": 5, "clips": ["give", "talk", "salam", "look"]}, true],
		["fruit_seller", Vector3(5.0, 0, -8.0), "stay", {"face": -5, "clips": ["talk", "give", "look"]}, true],
		["mother", Vector3(-5.2, 0, -7.6), "stay", {"face": 150, "clips": ["look", "talk"]}, false],
		["visitor_child", Vector3(-6.0, 0, -7.4), "stay", {"face": 20, "clips": ["wave", "look", "wave"]}, true],
		["visitor_man", Vector3(12.8, 0, -7.2), "route", {"path": [Vector3(13.4, 0, -7.0), Vector3(-13.4, 0, -7.0)], "walk": "hand", "pause": [10.0, 16.0], "tempo": 0.86}, false],
		["student_girl", Vector3(12.8, 0, -7.6), "route", {"path": [Vector3(13.4, 0, -7.62), Vector3(-13.4, 0, -7.62)], "walk": "hand", "pause": [10.0, 16.0], "tempo": 1.44}, false],
	],
	"riverbank": [
		["mother", Vector3(-7.0, 0, -6.4), "stay", {"face": 30, "clips": ["fold", "look", "talk"]}, true],
		["farmer", Vector3(9.0, 0, -6.2), "stay", {"face": -40, "clips": ["harvest", "harvest", "look"]}, false],
		["egret", Vector3(-5.6, 0, -5.0), "perch", {"size": 1.3, "spots": [Vector3(-5.6, 0, -5.0), Vector3(6.4, 0, -5.2), Vector3(11.0, 0, 0.9)], "rest": [9.0, 18.0], "glides": 0.6, "beat": 0.6, "pace": 2.8, "clips": ["idle", "eat"]}, true],
	],
}


## Somebody of a stage does something now (the station master signals the train).
static func act(stage: Control, kind: String, clip: String) -> void:
	var life: Node3D = stage.world.get_node_or_null("Life")
	if life == null:
		return
	for one: Dictionary in life.get("list"):
		if one["kind"] == kind:
			life.call("play", one, clip)
			one["wait"] = life.call("clip_length", one)


## Fills a stage. The Animals node stands in its world as "Life" (null for a place without any).
static func build(stage: Control, kind: String) -> Node3D:
	if not FOLK.has(kind) and kind != "sky":
		return null
	var life := Animals.new()
	life.name = "Life"
	stage.world.add_child(life)
	var low: bool = GraphicsSettings.get_level() == "low"
	for entry: Array in FOLK.get(kind, []):
		if low and not entry[4]:
			continue
		add(life, entry)
	match kind:
		"riverbank":
			ducks(life, Vector3(-8.0, 0.03, -2.2), 3.4, 0.9, 1 if low else 3)
		"pond":
			ducks(life, Vector3(-5.3, 0.04, -2.9), 1.3, 0.7, 1 if low else 3)
			life.add("fish", Vector3(5.6, 0.0, -3.2), "leap", {"size": 1.1, "high": 0.9, "every": [8.0, 16.0], "wait": 5.0, "spots": [[Vector3(4.6, 0, -3.6), Vector3(6.0, 0, -2.9)], [Vector3(-2.2, 0, -4.0), Vector3(-0.8, 0, -4.1)]]})
		"valley":
			ducks(life, Vector3(0.0, 0.03, -7.0), 1.2, 2.0, 1 if low else 2)
		"sky":
			flock(life, Vector3(0.0, 12.5, -34.0), 4 if low else 7)
	life.ready_up()
	return life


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
