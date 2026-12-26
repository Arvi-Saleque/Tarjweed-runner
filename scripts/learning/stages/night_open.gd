extends "res://scripts/learning/stages/scene.gd"
## Level 1.7 begins: night over the canal, warm windows, a small moon. By the bamboo a firefly comes
## down to the child; touched, it flies off to the water, and the eye goes with it.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const WIDE := [Vector3(-0.6, 3.2, 11.4), Vector3(0.4, 1.6, -3.0), 44.0]
const NEAR := [Vector3(-1.5, 1.65, 8.2), Vector3(-2.0, 0.95, 3.4), 40.0]
const OUT := [Vector3(0.4, 2.3, 6.4), Vector3(1.6, 1.3, -4.0), 42.0]
const HAND := Vector3(-1.75, 0.95, 5.2)

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _bird: Node3D
var _fly: Node3D


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.call("night", 1.0)
	_canal.call("send_away", "butterfly")
	_hero = _canal.call("add_hero", Vector3(-3.1, 0.2, 4.5), 0.95, 1.34, "Squat")
	_bird = _canal_stage.call("add_doel", Vector3(-0.7, 0.2, 4.9), 2.3, 2.75)
	bamboo_pile(_canal)
	_fly = _canal.call("add_glows", [Vector3.ZERO], 0.75)
	_fly.position = Vector3(1.5, 2.4, 1.0)
	_canal.call("add_glows", [Vector3(-5.6, 1.1, 4.2), Vector3(2.0, 0.8, 4.4), Vector3(3.2, 1.4, 3.6), Vector3(-4.6, 2.0, 2.0), Vector3(5.0, 1.0, 4.4), Vector3(0.4, 1.7, 2.4)], 0.36)


## The bamboo that was brought home yesterday.
static func bamboo_pile(canal: Node3D) -> void:
	for k in 4:
		canal.call("put", "bamboo_bundle", Vector3(1.5, 0.20, 3.45) + [Vector3(0, 0, 0.56), Vector3.ZERO, Vector3(0, 0.42, 0.28), Vector3(1.45, 0, 0.35)][k], 0.76, 0.12 * (k % 2), canal)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1010, 560))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, WIDE, WIDE, 0.01)
	await _wait(1.4)
	_look(_canal_stage, WIDE, NEAR, 3.6)
	var from := _fly.position
	create_tween().tween_method(func(f: float) -> void: _fly.position = from.lerp(HAND, f) + Vector3(0.7 * sin(f * 7.0) * (1.0 - f), 0.5 * sin(PI * f), 0.0), 0.0, 1.0, 3.6).set_trans(Tween.TRANS_SINE)
	await _wait(3.0)
	_canal_stage.call("act", _bird, "Surprise", 1.6)
	await _say("s17_open_1", 4.0)
	if _over:
		return
	_doel.call("say", "s17_open_2", "", 3.0)
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_coin_sound()
	_canal_stage.call("play_anim", _hero, ["SquatPoint"] as Array[String])
	_look(_canal_stage, NEAR, OUT, 3.0)
	create_tween().tween_method(func(f: float) -> void: _fly.position = HAND.lerp(Vector3(1.8, 1.7, -0.6), f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0), 0.0, 1.0, 2.8).set_trans(Tween.TRANS_SINE)
	await _wait(3.4)
	if not _over:
		_end(finished)


func _fly_at() -> Vector2:
	return _on_board(_canal_stage, _fly.position)


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_fly_at()) < 260.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _fly_at(), t, 50.0)
