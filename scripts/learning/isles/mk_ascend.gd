extends "res://scripts/learning/isles/mk_pick.gd"
## মেঘের দিকে যাত্রা (3.26) - in the closed lift up the mountain. It stands still at every landing until the right leaf is touched. On the way there is time to look: past the falls, down on
## the boat that grows small, into the clouds and out above them.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
var eye_own := true
var _f := 0.0
var _view: Array = [Vector3(0.4, 2.7, 9.6), Vector3(0.6, 1.7, 0.0), 46.0]      # seen from the lift


func _ready() -> void:
	game_title = "মেঘের দিকে যাত্রা"
	first_line = "mk_ascend"
	task_text = "শুনে ঠিকটা ছোঁও"
	clean_board = true
	spots.assign([Vector2(MID + 350, 776), Vector2(MID, 776), Vector2(MID - 350, 776)])
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"path": 1, "lift": 0, "car": 0, "compass": 0, "water": 1.0, "cage": 0.0}
	super._build_scene()
	for one: Array in [[Vector3(-3.8, 5.2, -1.4), 6.0, 0.72], [Vector3(5.4, 5.8, -1.0), 6.4, 0.72], [Vector3(-7.6, 5.8, 1.6), 6.4, 0.60], [Vector3(9.2, 5.2, 1.6), 6.4, 0.60], [Vector3(1.6, 7.0, -1.9), 6.0, 0.66], [Vector3(0.8, 4.7, 2.2), 4.4, 0.26]]:
		CloudIsle.puff(place, one[0], Vector2(one[1], one[1] * 0.6), one[2])      # (behind the lift and beside it; only a thin veil goes before the child)
	place.hero.scale *= 0.82
	_go(0.0)
	create_tween().tween_method(func(k: float) -> void: CloudIsle.gate(place, k), 0.0, 1.0, 1.4)


func _go(f: float) -> void:
	_f = f
	CloudIsle.lift(place, f)
	var floor_ := (place.own["cage"] as Node3D).position
	place.hero.position = floor_ + Vector3(-0.3, 0.02, 0.1)
	place.hero.rotation.y = 0.25
	place.doel.position = floor_ + Vector3(0.70, 0.98, 0.10)
	place.doel.rotation.y = 0.0
	stage.call("look", floor_ + _view[0], floor_ + _view[1], _view[2])


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("cage"):
		_go(_f)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(330, 176), PAPER, Vector2(0.76, 0.72))


func _turn_eye(to: Array, seconds: float) -> void:
	var from := _view.duplicate()
	create_tween().tween_method(func(k: float) -> void:
		_view = [(from[0] as Vector3).lerp(to[0], k), (from[1] as Vector3).lerp(to[1], k), lerpf(from[2], to[2], k)], 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var home: Array = [Vector3(0.4, 2.7, 9.6), Vector3(0.6, 1.7, 0.0), 46.0]
	var on := create_tween()
	on.tween_property(self, "_f", float(_round) / rounds_total, 6.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if _round == 2 or _round == rounds_total and rounds_total < 3:      # over the rail: far below lies the boat
		_turn_eye([Vector3(4.6, 4.8, 1.4), Vector3(-5.4, -3.0, 3.6), 48.0], 2.4)
		await wait(2.6)
		await say("c26_small", 3.4)
		_turn_eye(home, 1.8)
	if on.is_running():
		await on.finished
	if _round == rounds_total and is_inside_tree():
		create_tween().tween_method(func(k: float) -> void: CloudIsle.hour(place, k), 0.0, 0.7, 2.6)
		_turn_eye([Vector3(3.4, 3.6, 5.4), Vector3(-3.4, 1.4, -2.0), 52.0], 2.6)
		stage.call("act", place.hero, "Celebrate", 1.8)
		await say("c26_above", 3.6)
	else:
		await wait(0.6)
