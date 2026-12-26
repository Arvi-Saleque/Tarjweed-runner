extends "res://scripts/learning/stages/scene.gd"
## Level 1.16 begins: the day before the fair. The child touches the merry-go-round, and it turns.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const WIDE := [Vector3(-7.0, 4.6, 10.0), Vector3(-1.0, 4.0, -9.0), 52.0]
const NEAR := [Vector3(-2.6, 2.6, 2.2), Vector3(-1.9, 2.0, -8.8), 46.0]
const HUB := Vector3(-1.9, 2.3, -7.4)

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _merry: Array                     # [node, axis, speed] of the merry-go-round


func _build() -> void:
	_fair_stage = _stage()
	_fair = Fair.build(_fair_stage)
	for one: Array in _fair_stage.get("_spinners"):
		if one[1] == Vector3.UP:
			_merry = one
	_merry[2] = 0.0
	_hero = _fair.call("add_hero", Vector3(-4.3, 0.0, -2.6), 2.5, 1.15)
	_fair_stage.call("add_doel", Vector3(-3.4, 0.0, -2.2), 1.8, 0.9)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 480))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_fair_stage, WIDE, WIDE, 0.01)
	await _wait(0.8)
	_look(_fair_stage, WIDE, NEAR, 4.0)
	await _say("s116_open_1", 4.2)
	await _say("s116_open_2", 2.4)
	if _over:
		return
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_fair.call("sparkle", HUB, 26)
	create_tween().tween_method(func(v: float) -> void: _merry[2] = v, 0.0, 0.9, 1.6)
	_fair_stage.call("act", _hero, "Celebrate", 2.2)
	await _wait(1.2)
	await _say("s116_open_3", 4.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _on_board(_fair_stage, HUB), t)


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_on_board(_fair_stage, HUB)) < 320.0:
		_touched.emit(at)


## (for the bot)
func _fly_at() -> Vector2:
	return _on_board(_fair_stage, HUB)
