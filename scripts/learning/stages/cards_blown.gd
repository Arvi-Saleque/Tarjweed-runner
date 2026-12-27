extends "res://scripts/learning/stages/scene.gd"
## Level 1.17 ends: beside the child stands an open crate, and its 29 letter cards lie in order on the grass, five in a row from the
## right. A wind comes; first one or two fly up, then all of them, and they come down all over the fair, each by
## itself. Knowing them out of their order is the next level.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const NEAR := [Vector3(0.4, 4.4, 6.4), Vector3(0.6, 0.2, 0.2), 42.0]
const AWAY := [Vector3(0.0, 6.4, 10.6), Vector3(0.4, 1.6, -3.4), 48.0]

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _cards: Array[Node3D] = []
var _wind: float = 0.0


func _build() -> void:
	_fair_stage = _stage()
	Fair.bare = Rect2(-4.6, -3.0, 9.6, 8.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	_hero = _fair.call("add_hero", Vector3(-2.9, 0.0, 0.2), 1.1, 1.15, "Squat")
	_fair_stage.call("add_doel", Vector3(3.6, 0.0, 0.6), 1.8, 2.9)
	_fair.call("put", "letter_crate", Vector3(-1.7, 0.0, -1.5), 0.9, 0.3, _fair)
	var all: Array = ListenManager.get_all_letters().duplicate()
	all.insert(all.size() - 1, ListenManager.HAMZA)
	for i in all.size():
		var card := Letters3D.sign(_fair_stage, str((all[i] as Dictionary)["letter"]), 0.52)
		_fair.add_child(card)
		var last := i >= 25                # (the four of the last row stand in the middle)
		card.position = Vector3(2.4 - 0.72 * (i % 5) - (0.36 if last else 0.0), 0.10, -1.2 + 0.62 * (i / 5))
		card.rotation.x = -PI * 0.5 + 0.12
		_cards.append(card)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1180, 330))
	_doel.set("bubble_offset", Vector2(-60, -190))
	_look(_fair_stage, NEAR, NEAR, 0.01)
	await _wait(1.6)
	_wind = 1.0
	for i in 2:
		_blow([3, 17][i])
		await _wait(0.5)
	_fair_stage.call("act", _hero, "Surprise", 1.6)
	_doel.call("say", "s117_end_1", "", 4.6)
	await _wait(0.6)
	_look(_fair_stage, NEAR, AWAY, 4.0)
	for i in _cards.size():
		if i not in [3, 17]:
			_blow(i)
			await _wait(0.07)
	await _heard(2.0)
	if _over:
		return
	await _say("s117_end_2", 5.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


## Up it goes, round and round, and down somewhere over the fair, standing so that it can still be read.
func _blow(i: int) -> void:
	var card := _cards[i]
	var from := card.position
	var k := (i * 11) % 29                 # out of their order, but never two in one place
	var to := Vector3(-6.4 + 2.05 * (k % 7) + 0.5 * sin(k * 2.3), 0.62 + (1.5 if k % 5 == 0 and k >= 14 else 0.0), 2.4 - 2.15 * (k / 7))
	if absf(to.x + 2.9) < 1.0 and to.z < 0.0 and to.z > -2.5:   # (not behind the child)
		to.x += 1.05
	var start := card.rotation.x
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		card.position = from.lerp(to, f) + Vector3(1.2 * sin(f * 8.0 + i) * (1.0 - f) * f * 4.0 * 0.5, (2.4 + 1.2 * sin(i * 1.7)) * sin(PI * f), 0.0)
		card.rotation = Vector3(lerpf(start, -0.35, f), TAU * f * (1 if i % 2 == 0 else -1), 0.25 * sin(k * 1.9) * f), 0.0, 1.0, 2.0 + 0.25 * sin(i * 2.7)).set_trans(Tween.TRANS_SINE)


var _dust: float = 0.0


func _process(delta: float) -> void:
	super._process(delta)
	if _wind <= 0.0 or _fair == null:
		return
	_dust -= delta
	if _dust <= 0.0:
		_dust = 0.09
		_fair.call("puff", Vector3(-7.0, randf_range(0.3, 2.6), randf_range(-3.0, 3.0)), Vector3(5.0, 0.3, 0.0), 0.22, 2.0, Color(1.0, 1.0, 1.0, 0.28))
