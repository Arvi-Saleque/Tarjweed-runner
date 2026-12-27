extends "res://scripts/learning/stages/scene.gd"
## Level 1.6 begins: the child sits in the boat in a life vest, Doel flies on to the bow, and
## with a touch on the paddle they row off for the bamboo.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const WordCard = preload("res://scripts/learning/stages/word_card.gd")
const WIDE := [Vector3(-3.4, 2.6, 9.2), Vector3(1.2, 0.9, -0.5), 42.0]
const NEAR := [Vector3(-1.2, 1.75, 4.9), Vector3(0.5, 0.75, 0.4), 40.0]
const AWAY := [Vector3(2.6, 2.3, 3.9), Vector3(-3.6, 0.6, -2.4), 42.0]

var _canal_stage: Control
var _canal: Node3D
var _boat: Node3D


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.get("boat").visible = false
	_canal.call("dusk", 0.12)
	_canal.call("send_away", "butterfly")   # (close to this eye one would be a giant)
	_boat = RowBoat.build(_canal_stage, _canal, Vector3(0.7, 0.0, 0.5), PI * 0.5 - 0.35, 1.15)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(420, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	var bird: Node3D = _boat.get("doel")
	bird.visible = false
	var flier := _canal_stage.call("add_doel", Vector3(5.4, 3.2, 3.0), 2.2, 2.8) as Node3D
	_look(_canal_stage, WIDE, NEAR, 3.4)
	var to: Vector3 = _boat.to_global(RowBoat.BOW)
	var from := flier.position
	_canal_stage.call("act", flier, "WingCelebrate", 2.6)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void: flier.position = from.lerp(to, f) + Vector3(0.0, 0.8 * sin(PI * f), 0.0), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		flier.queue_free()
		bird.visible = true
		_canal.call("ring", _boat.position, 1.8, 1.6))
	await _wait(3.2)
	await _say("s16_open_1", 4.6)
	if _over:
		return
	_doel.call("say", "s16_open_2", "", 3.0)
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.05)
	_look(_canal_stage, NEAR, AWAY, 3.0)
	_boat.call("go", [Vector3(-2.2, 0.0, -0.9), Vector3(-5.0, 0.0, -2.2), Vector3(-8.0, 0.0, -2.4)], 6.0)
	await _wait(5.2)
	if not _over:
		_end(finished)


func _paddle_at() -> Vector2:
	return _on_board(_canal_stage, _boat.to_global(Vector3(-0.35, 0.75, -0.35)))


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_paddle_at()) < 300.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _paddle_at(), t, 60.0)
