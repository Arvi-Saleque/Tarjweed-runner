extends "res://scripts/learning/stages/scene.gd"
## Level 1.12 begins: on a mat the torn kite is mended by the child's own hands: the paper on the frame, the
## golden star, a new tail, the string. Then the wind takes it up.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const TABLE := [Vector3(0.0, 3.7, 5.9), Vector3(0.0, 0.25, 1.9), 40.0]
const WIDE := [Vector3(1.8, 2.7, 9.4), Vector3(-0.4, 1.3, 0.0), 44.0]
const UP := [Vector3(1.2, 1.5, 7.6), Vector3(0.0, 3.6, -1.0), 48.0]
const LAY := Vector3(0.35, 0.16, 1.95)
## What is carried on to it: [model, from where, line].
const PARTS := [["kite_bare", Vector3(-2.35, 0.14, 2.9), "kite_paper"], ["gold_star", Vector3(2.75, 0.14, 2.9), "kite_star"], ["kite_ribbon", Vector3(-2.2, 0.14, 1.75), "kite_tail"], ["kite_spool", Vector3(2.75, 0.05, 1.5), "kite_string"]]

var _field_stage: Control
var _field: Node3D
var _hero: Node3D
var _kite: Node3D
var _things: Array[Node3D] = []
var _gesture: Control
var _put_: bool = false


func _build() -> void:
	_field_stage = _stage()
	Preset.bare = Rect2(-4.4, 0.0, 9.0, 4.6)
	_field = Preset.build(_field_stage, "field")
	Preset.bare = Rect2()
	_field.call("add_effects")
	_hero = _field.call("add_hero", Vector3(-1.3, 0.0, 0.55), 0.5, 1.30, "Squat")
	_field_stage.call("add_doel", Vector3(2.0, 0.0, 0.4), 1.9, 2.6)
	_kite = Node3D.new()
	_kite.position = LAY
	_kite.rotation.x = -PI * 0.5 + 0.10
	_field.add_child(_kite)
	_field.call("put", "kite_frame", Vector3.ZERO, 1.15, 0.0, _kite)
	for one: Array in PARTS:
		var thing := Node3D.new()
		thing.position = one[1]
		_field.add_child(thing)
		var body := _field.call("put", one[0], Vector3.ZERO, {"kite_bare": 0.74, "gold_star": 1.15, "kite_ribbon": 0.72, "kite_spool": 1.15}[one[0]], 0.0, thing) as Node3D
		if one[0] != "kite_spool":
			body.rotation.x = -PI * 0.5
		_things.append(thing)


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 420))
	_doel.set("bubble_offset", Vector2(-60, -280))
	_look(_field_stage, WIDE, WIDE, 0.01)
	await _wait(0.8)
	_look(_field_stage, WIDE, TABLE, 2.6)
	await _wait(2.4)
	for k in PARTS.size():
		await _fit_on(k)
		if _over:
			return
	await _say("kite_ready", 3.4)
	if _over:
		return
	# Up it goes.
	_kite.queue_free()
	var kite := Kite.build(_field, 1.15)
	kite.position = LAY
	var line := Kite.string(_field)
	_field_stage.call("play_anim", _hero, ["Idle"] as Array[String])
	_hero.rotation.y = 0.2
	_look(_field_stage, TABLE, UP, 2.6)
	create_tween().tween_method(func(f: float) -> void:
		kite.position = LAY.lerp(Vector3(0.9, 5.4, -2.4), f) + Vector3(0.6 * sin(f * 7.0) * (1.0 - f), 0.0, 0.0)
		kite.rotation = Vector3(lerpf(-1.4, -0.25, minf(1.0, f * 2.0)), 0.0, 0.25 * sin(f * 8.0))
		Kite.draw_string(line, _hero.position + Vector3(0.25, 0.95, 0.3), kite.position, _field_stage.camera.position), 0.0, 1.0, 3.4).set_trans(Tween.TRANS_SINE)
	await _wait(2.0)
	_field_stage.call("act", _hero, "Celebrate", 1.8)
	await _wait(2.2)
	if not _over:
		_end(finished)


## A piece goes with the finger to the kite and snaps on.
func _fit_on(k: int) -> void:
	var thing := _things[k]
	_put_ = false
	_doel.call("say", str(PARTS[k][2]), "", 3.4)
	var goal := func() -> Rect2:
		var c := _on_board(_field_stage, LAY)
		return Rect2(c - Vector2(170, 170), Vector2(340, 340))
	_gesture.call("start_drag", func() -> Vector2: return _on_board(_field_stage, thing.position), goal, func() -> void: _put_ = true,
		func(at: Vector2) -> void:
			var spot: Vector3 = _field_stage.call("ground_point", at * _root.scale.x + _root.position, 0.3)
			thing.position = Vector3(spot.x, 0.35, spot.z))
	while not _put_ and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	var to: Vector3 = LAY + [Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.06, 0.0), Vector3(0.0, 0.03, 0.88), Vector3(0.85, 0.0, 0.45)][k]
	var snap := create_tween()
	snap.tween_property(thing, "position", to, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	snap.parallel().tween_property(thing, "scale", Vector3.ONE * [1.55, 1.0, 1.5, 1.0][k], 0.3)
	AudioManager.play_coin_sound()
	_field.call("sparkle", to + Vector3(0.0, 0.2, 0.0), 16)
	_field_stage.call("act", _hero, "Clap", 0.8, "Squat")
	if k < 3:
		snap.tween_callback(func() -> void: thing.reparent(_kite))
	await _wait(1.2)
