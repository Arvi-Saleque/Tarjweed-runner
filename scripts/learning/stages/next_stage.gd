extends "res://scripts/learning/stages/scene.gd"
## The very end of stage 1 (level 1.20): it is night, everybody has gone home. Two letters the child knows glide
## towards each other, join hands and look different: the riddle of the next World (হরফের বন্ধুত্ব).

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const FAR := [Vector3(0.4, 3.0, 12.4), Vector3(0.2, 2.3, 0.0), 42.0]
const NEAR := [Vector3(0.2, 2.6, 10.2), Vector3(0.2, 2.35, 0.0), 40.0]
const ZWJ := "\u200d"

var _stage_: Control
var _canal: Node3D
var _signs: Array[Node3D] = []


func _build() -> void:
	_stage_ = _stage()
	_canal = Canal.build(_stage_)
	_canal.call("night", 1.0)
	_canal.call("send_away", "butterfly")
	_canal.call("add_glows", [Vector3(-4.2, 1.6, 3.0), Vector3(4.4, 2.2, 2.4), Vector3(-2.8, 3.2, 1.0), Vector3(3.0, 3.6, 0.6), Vector3(0.2, 0.9, 4.0)], 0.32)


func _sign(text: String, at: Vector3, size: float) -> Node3D:
	var sign_ := Letters3D.sign(_stage_, text, size)
	_canal.add_child(sign_)
	sign_.position = at
	_canal.call("bright", sign_, 0.96)
	var full := sign_.scale
	sign_.scale = full * 0.05
	create_tween().tween_property(sign_, "scale", full, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_signs.append(sign_)
	return sign_


func _clear() -> void:
	for one in _signs:
		var off := one.create_tween()
		off.tween_property(one, "scale", one.scale * 0.05, 0.3)
		off.tween_callback(one.queue_free)
	_signs.clear()


func _play() -> void:
	_doel.call("set_home", Vector2(170, 760))
	_doel.call("set_bubble_width", 420.0)
	_doel.set("bubble_offset", Vector2(120, -110))
	_look(_stage_, FAR, NEAR, 5.0)
	await _wait(1.2)
	if _over:
		return
	var ba := _sign("ب", Vector3(2.5, 2.7, 2.0), 1.5)      # (the first one at the right)
	ListenManager.play_letter_sound("02_ba")
	await _wait(1.7)
	if _over:
		return
	var ta := _sign("ت", Vector3(-2.1, 2.7, 2.0), 1.5)
	ListenManager.play_letter_sound("03_ta")
	await _wait(1.8)
	if _over:
		return
	var close := create_tween().set_parallel(true)
	close.tween_property(ba, "position:x", 0.85, 1.3).set_trans(Tween.TRANS_SINE)
	close.tween_property(ta, "position:x", -0.45, 1.3).set_trans(Tween.TRANS_SINE)
	await _wait(1.35)
	if _over:
		return
	_clear()
	_canal.call("sparkle", Vector3(0.2, 2.8, 2.4), 40)
	AudioManager.play_coin_sound()
	_sign("بت", Vector3(0.2, 2.75, 2.0), 2.3)
	await _wait(0.6)
	await _say("next_1", 5.0)
	if _over:
		return
	await _wait(0.4)
	_clear()
	await _wait(0.5)
	for k in 3:   # at the beginning, in the middle, at the end: from the right
		if _over:
			return
		_sign(["ع" + ZWJ, ZWJ + "ع" + ZWJ, ZWJ + "ع"][k], Vector3(2.6 - 2.4 * k, 2.7, 2.0), 1.45)
		AudioManager.play_ui_sound(AudioManager.ui_click)
		await _wait(0.7)
	await _say("next_2", 7.0)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
