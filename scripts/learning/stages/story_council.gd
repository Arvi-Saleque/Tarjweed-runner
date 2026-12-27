extends "res://scripts/learning/stages/story_who.gd"
## StoryCouncil - the queen of Saba asks for counsel (level 1.14): Surah an-Naml, ayat 29-32. It begins at the sweet
## stall of the fair: a sack leaks, the child covers it (the ants of this stage came for that sugar), and the keeper
## talks things over with his people. Then the quiet hall with the closed letter; nobody is in it.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Hall = preload("res://scripts/learning/stage/quiet_hall.gd")
const ASKED := [["ask114_1", [-1, "পরামর্শ চেয়েছিলেন", true, "name_asked"], [-1, "কাউকে কিছু বলেননি", false, "name_silent"]]]
const STALL := Vector3(3.4, 0.0, -4.8)
const SACK := Vector3(0.0, 0.0, -3.1)
const FAR := [Vector3(-1.6, 3.4, 8.0), Vector3(1.6, 2.2, -8.0), 48.0]
const NEAR_SACK := [Vector3(0.6, 1.9, 2.6), Vector3(0.7, 0.85, -3.6), 42.0]
const TALK := [Vector3(1.4, 1.9, 2.2), Vector3(3.0, 1.45, -4.8), 42.0]

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _cloth: Node3D
var _pours: bool = true
var _wait_drop: float = 0.0


func _build() -> void:
	questions = ASKED
	line_no = "ask114_no"
	views = {"far": [Vector3(0.4, 1.45, 4.4), Vector3(0.0, 0.62, 0.8), 34.0], "letter": [Vector3(0.0, 1.9, 5.4), Vector3(0.0, 0.95, 0.4), 40.0],
		"hall": [Vector3(-0.6, 2.5, 9.6), Vector3(0.0, 1.95, -1.0), 44.0], "sky": [Vector3(1.0, 2.6, 9.0), Vector3(0.6, 2.3, -2.0), 44.0], "water": [Vector3(0.6, 2.5, 9.4), Vector3(0.2, 2.1, -1.4), 44.0]}
	tale = [[], ["council_1", 6.6, "far", "letter"], ["council_2", 7.0, "letter", "hall"], ["council_learn", 4.6, "hall", "sky", "দোয়েল"]]
	super._build()


func _land(stage: Control) -> void:
	Hall.build(stage)


## The stall with its people: shared with the end of the level (sweet_gift.gd).
static func stall(fair: Node3D, talking: bool) -> void:
	fair.call("put", "sweet_stall", STALL, 1.0, -0.12, fair)
	var life: Node3D = fair.get("life")
	life.call("add", "shopkeeper", STALL + Vector3(-0.2, 0.0, 0.35) , "stay", {"yaw": -0.35, "size": 1.12, "clips": ["talk", "give", "talk"] if talking else ["give", "look", "wave"], "near": 0.0})
	for one: Array in [["visitor_woman", Vector3(1.5, 0.0, 1.75), -2.6], ["visitor_man", Vector3(-1.5, 0.0, 1.75), 2.5]].slice(0, 2 if talking else 1):
		life.call("add", one[0], STALL + one[1], "stay", {"yaw": one[2], "size": 1.10, "clips": ["talk", "look", "idle"], "near": 0.0})


func _first_place() -> void:
	_fair_stage = _stage()
	Fair.bare = Rect2(-4.0, -5.0, 11.0, 8.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	stall(_fair, true)
	_fair.call("put", "sugar_sack", SACK, 1.05, 0.35, _fair)
	_cloth = _fair.call("put", "sack_cloth", SACK + Vector3(-1.15, 0.04, 0.75), 1.05, 0.0, _fair)
	_hero = _fair.call("add_hero", Vector3(-1.5, 0.0, -2.9), 0.9, 1.15)
	_fair_stage.call("add_doel", Vector3(1.15, 0.0, -2.2), 1.7, 2.6)
	for k in 7:   # the ants that smelt it
		var path: Array[Vector3] = []
		for f in 6:
			path.append(Vector3(0.35 - 0.62 * (k * 0.7 + f), 0.02, -1.9 + 0.16 * sin(k * 0.7 + f)))
		_fair.get("life").add("ant", path[0], "route", {"path": path, "walk": "carry", "pause": [2.0, 4.0], "size": 0.24, "far": false})
	_fair.get("life").call("ready_up")


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 420))
	_look(_fair_stage, FAR, FAR, 0.01)
	await _wait(0.7)
	_look(_fair_stage, FAR, NEAR_SACK, 2.6)
	_doel.call("say", "s114_open_3", "", 3.6)
	await _wait(1.8)
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_coin_sound()
	var from := _cloth.position
	create_tween().tween_method(func(f: float) -> void: _cloth.position = from.lerp(SACK + Vector3(0.0, 1.05, 0.0), f) + Vector3(0.0, 0.8 * sin(PI * f), 0.0), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	await _wait(0.7)
	_pours = false
	_fair.call("sparkle", SACK + Vector3(0.0, 1.3, 0.2), 20)
	_fair_stage.call("act", _hero, "Clap", 1.2)
	await _wait(1.0)
	_look(_fair_stage, NEAR_SACK, TALK, 2.2)
	await _say("s114_open_4", 6.4)
	if not _over:
		await _change(_fair_stage, _valley_stage, Color("F6ECD0"))


func _process(delta: float) -> void:
	super._process(delta)
	if _pours and _fair:
		_wait_drop -= delta
		if _wait_drop <= 0.0:
			_wait_drop = 0.04
			var way := Basis(Vector3.UP, 0.35) * Vector3.BACK
			_fair.call("_drop", SACK + way * 0.49 + Vector3(0.0, 0.31, 0.0), way * randf_range(0.4, 0.8) + Vector3(0.0, 0.3, 0.0), 0.7, 0.048, Color(1, 1, 1))


func _sack_at() -> Vector2:
	return _on_board(_fair_stage, SACK + Vector3(0.0, 0.7, 0.0))


func _book_at() -> Vector2:      # (for the bot: where a finger is wanted)
	return _sack_at()


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_sack_at()) < 300.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _sack_at(), t, 70.0)
