extends "res://scripts/learning/stages/story_who.gd"
## StoryFarewell - the last of the story (level 1.21): Surah Saba, ayah 14. It begins on the morning of the fair beside the ants' way.
## Then, quietly, the place of the great works: nobody is there. A staff leans by itself against a stone; close by, small
## termites are in its wood; the eye goes back to the still place and the sky. No body, shadow, hand or fall is shown,
## and nothing cheers: no chime at the answer, no sparks, a slow way back.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Works = preload("res://scripts/learning/stage/great_works.gd")
const Animals2 = preload("res://scripts/world/animals.gd")
const WHAT := [["ask121_1", [8, "উইপোকা", true, "name_termite"], [9, "পিঁপড়া", false, "name_an_ant"], [10, "প্রজাপতি", false, "name_a_butterfly"]]]
const FAR := [Vector3(3.4, 2.6, 19.2), Vector3(0.4, 1.2, 11.6), 42.0]
const LOW := [Vector3(1.9, 0.75, 16.6), Vector3(0.6, 0.12, 14.4), 40.0]
const STAFF := Vector3(1.6, 0.0, 2.6)
const WOOD := Vector3(-34.0, 0.0, 22.0)    # the same wood, seen from very near

var _road: Control
var _place: Node3D
var _hero: Node3D
var _crawl: Array[Dictionary] = []


func _build() -> void:
	questions = WHAT
	quiet = true
	sheet = "res://assets/premium/ui/play/T_StoryCards3.webp"
	views = {"wide": [Vector3(-5.4, 3.0, 12.4), Vector3(0.6, 2.4, -3.0), 46.0], "staff": [STAFF + Vector3(-1.5, 1.3, 4.2), STAFF + Vector3(0.0, 0.62, 0.0), 38.0],
		"wood": [WOOD + Vector3(-1.9, 1.5, 5.0), WOOD + Vector3(-0.8, 0.86, 0.0), 40.0], "wood2": [WOOD + Vector3(1.1, 1.3, 3.9), WOOD + Vector3(0.7, 0.80, 0.0), 38.0],
		"back": [Vector3(3.6, 2.6, 11.6), Vector3(0.6, 2.2, -2.0), 44.0], "sky": [Vector3(1.6, 3.0, 13.0), Vector3(0.4, 5.0, -8.0), 46.0], "water": [Vector3(1.4, 3.0, 13.4), Vector3(0.4, 4.6, -8.0), 46.0]}
	views["far"] = views["wide"]
	tale = [[], ["farewell_1", 7.4, "wide", "staff"], ["farewell_2", 8.6, "wood", "wood2"], ["farewell_3", 7.0, "back", "sky"], ["farewell_learn", 7.0, "sky", "water"]]
	super._build()


func _land(stage: Control) -> void:
	var works: Node3D = Works.build(stage)
	stage.sun.light_color = Color("FFDDB0")
	stage.sun.light_energy = 1.25
	var staff: Node3D = works.call("put", "staff", STAFF, 1.0, 0.0, works)
	staff.rotation.z = -0.26
	works.call("put", "ruin_pillar", STAFF + Vector3(0.95, 0.0, -0.25), 0.92, 0.7, works)
	works.call("put", "staff_wood", WOOD, 1.0, 0.0, works)
	for k in 5:                            # they walk on the open wood and in and out of its hollows
		var one: Node3D = works.call("put", "termite", WOOD, 0.44, 0.0, works)
		_crawl.append({"node": one, "x": [-2.3, -0.5, 0.6, 1.7, -1.4][k], "z": [1.05, 0.98, 0.74, 1.02, 0.82][k], "wide": [0.9, 0.7, 0.8, 0.6, 0.7][k], "pace": [0.35, 0.28, 0.4, 0.3, 0.33][k], "at": k * 1.3})


## Upright on the face of the wood, to and fro.
func _process(delta: float) -> void:
	super._process(delta)
	if _valley_stage == null or not _valley_stage.visible:
		return
	for one in _crawl:
		one["at"] = float(one["at"]) + delta * float(one["pace"])
		var f := sin(float(one["at"]))
		var node: Node3D = one["node"]
		node.position = WOOD + Vector3(float(one["x"]) + f * float(one["wide"]), float(one["z"]) - 0.12 + 0.05 * sin(float(one["at"]) * 3.0), 0.52)
		node.basis = Basis(Vector3.UP, (PI * 0.5 if cos(float(one["at"])) > 0.0 else -PI * 0.5) * 0.92).scaled(Vector3.ONE * 0.44)
		node.position.y += 0.012 * absf(sin(_t * 9.0 + float(one["x"])))


func _first_place() -> void:
	_road = _stage()
	Garden.bare = Rect2(-5.4, 8.6, 10.8, 7.4)
	_place = Garden.build(_road, false, true)
	Garden.bare = Rect2()
	_hero = _place.call("add_hero", Vector3(-1.1, 0.0, 13.0), 0.5, 1.15)
	_road.call("add_doel", Vector3(-0.1, 0.0, 13.4), 1.7, 0.6)
	var cart := OxCartScript.build(_place, 0.80)
	cart.call("stand", Vector3(2.6, 0.0, 7.6), Vector3.FORWARD)
	_place.get("life").add("boatman", Vector3(4.0, 0.0, 7.9), "stay", {"size": 1.10, "yaw": 0.2, "clips": ["look", "wave", "look"]})
	_place.call("put", "pop_mound", Vector3(-1.9, 0.0, 14.9), 1.3, 0.3, _place)
	for k in 9:
		var path: Array[Vector3] = []
		for f in 6:
			path.append(Vector3(2.4 - 0.62 * (k * 0.5 + f), 0.02, 14.7 + 0.13 * sin(k * 0.5 + f)))
		_place.get("life").add("ant", path[0], "route", {"path": path, "walk": "carry", "pause": [2.0, 4.0], "size": 0.26, "far": false})
	_place.get("life").call("ready_up")


const OxCartScript = preload("res://scripts/learning/stage/ox_cart.gd")


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1100, 330))
	_look(_road, FAR, LOW, 5.0)
	await _wait(1.4)
	await _say("s121_open", 5.4)
	_road.call("act", _hero, "LookAround", 2.4)
	await _wait(0.8)
	await _say("s121_story", 6.0)
	if not _over:
		await _change(_road, _valley_stage, Color("EFE6D4"))


## Slowly out of it: a cream veil, and no word.
func _end(what: Signal) -> void:
	if _over or what != finished or _question < 0 or not is_inside_tree():
		super._end(what)
		return
	_veil.color = Color(Color("EFE6D4"), _veil.color.a)
	var veil := create_tween()
	veil.tween_property(_veil, "color:a", 1.0, 1.2)
	veil.tween_callback(func() -> void: super_end(what))


func super_end(what: Signal) -> void:
	super._end(what)
