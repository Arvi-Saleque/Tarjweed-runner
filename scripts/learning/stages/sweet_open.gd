extends "res://scripts/learning/stages/scene.gd"
## Level 1.14 begins at the fair: from the sacks of the sweet shop sugar runs over the ground, and the
## ants have found it: this is why their way lies here. The sacks must be closed. The same scene
## with `done` ends the level: the sacks are covered, the ants turn round and go home.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const FAR := [Vector3(-1.6, 4.0, 8.6), Vector3(1.0, 2.6, -8.0), 50.0]
const SACKS := [Vector3(1.5, 0.0, -3.4), Vector3(2.7, 0.0, -3.9), Vector3(3.8, 0.0, -3.3)]
const NEAR := [Vector3(1.6, 1.9, 1.6), Vector3(2.5, 0.55, -3.6), 42.0]
const LOW := [Vector3(1.5, 0.85, 0.5), Vector3(0.9, 0.25, -2.6), 40.0]

var done: bool = false
var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _drop: float = 0.0


func _build() -> void:
	_fair_stage = _stage()
	Fair.bare = Rect2(-4.0, -4.6, 9.0, 7.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	for k in 3:
		_fair.call("put", "sugar_sack", SACKS[k], 1.0, [0.5, -0.1, -0.5][k], _fair)
		if done:
			_fair.call("put", "sack_cloth", SACKS[k] + Vector3(0.0, 1.0, 0.0), 1.0, 0.7 * k, _fair)
	_hero = _fair.call("add_hero", Vector3(-0.9, 0.0, -3.5), 1.7, 1.15)
	_fair_stage.call("add_doel", Vector3(-0.1, 0.0, -3.2), 1.7, 0.6)
	# One behind the other from the sacks away over the grass, each with its grain.
	var way := Curve3D.new()
	for p: Vector3 in [Vector3(2.0, 0.02, -2.8), Vector3(0.9, 0.02, -2.0), Vector3(-0.8, 0.02, -1.4), Vector3(-3.6, 0.02, -1.2)]:
		way.add_point(p, Vector3(0.5, 0.0, -0.2), Vector3(-0.5, 0.0, 0.2))
	for k in 9:
		var path: Array[Vector3] = []
		for f in 6:
			path.append(way.sample_baked(minf(way.get_baked_length(), 0.42 * k + 0.8 * f)))
		_fair.get("life").add("ant", path[0], "route", {"path": path, "walk": "carry", "pause": [2.0, 4.0], "size": 0.24, "far": false})
	_fair.get("life").call("ready_up")


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(520, 460))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_fair_stage, FAR, FAR, 0.01)
	await _wait(0.8)
	_look(_fair_stage, FAR, NEAR, 3.0)
	await _wait(2.6)
	if done:
		_fair_stage.call("act", _hero, "Celebrate", 1.8)
		await _say("s114_end_1", 4.2)
	else:
		await _say("s114_open_1", 4.0)
	if _over:
		return
	_look(_fair_stage, NEAR, LOW, 2.4)
	await _wait(2.0)
	await _say("s114_end_2" if done else "s114_open_2", 4.8)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _process(delta: float) -> void:
	super._process(delta)
	if done or _fair == null:
		return
	_drop -= delta
	if _drop <= 0.0:
		_drop = 0.02
		var k := randi() % 3
		var way := Basis(Vector3.UP, [0.5, -0.1, -0.5][k]) * Vector3(0.0, 0.0, 1.0)
		_fair.call("_drop", SACKS[k] + way * 0.47 + Vector3(0.0, 0.30, 0.0), way * randf_range(0.4, 0.8) + Vector3(0.0, 0.3, 0.0), 0.7, 0.048, Color(1, 1, 1))
