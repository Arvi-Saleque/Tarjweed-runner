extends "res://scripts/learning/stages/scene.gd"
## The lost nukta (level 1.11) - on the board of the mango garden stands a bare ain; the golden dot that makes it a
## ghain has fallen somewhere: under the leaves, behind the stone or under the basket. A finger moves them aside, one
## after the other; what is found is carried onto the letter. There is no wrong place, only an empty one.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const EYE := [Vector3(0.0, 3.3, 18.2), Vector3(0.0, 1.15, 10.0), 40.0]
const NEAR := [Vector3(0.0, 3.2, 16.9), Vector3(0.0, 1.12, 10.0), 40.0]
const BOARD := Vector3(0.0, 2.02, 9.2)
const PLACES := [Vector3(-1.9, 0.0, 11.3), Vector3(0.0, 0.0, 11.7), Vector3(1.9, 0.0, 11.3)]

var _garden_stage: Control
var _garden: Node3D
var _covers: Array[Node3D] = []
var _gem: Node3D
var _in: int = 0                       # where it lies
var _gesture: Control
var _off: bool = false
var _sign: Node3D


func _build() -> void:
	_garden_stage = _stage()
	Garden.bare = Rect2(-4.4, 8.0, 8.8, 5.4)
	_garden = Garden.build(_garden_stage, false, true)
	Garden.bare = Rect2()
	_garden.call("add_hero", Vector3(-3.5, 0.0, 9.6), 0.8, 1.25)
	_garden_stage.call("add_doel", Vector3(3.4, 0.0, 9.8), 2.2, 2.6)
	_garden.call("put", "sign_pole", BOARD - Vector3(0.0, 2.02, 0.12), 1.55, 0.0, _garden)
	_sign = Letters3D.sign(_garden_stage, "ع", 1.9)
	_sign.position = BOARD
	_garden.add_child(_sign)
	for k in 3:   # leaves, a stone, a basket
		var cover := Node3D.new()
		cover.position = PLACES[k]
		_garden.add_child(cover)
		match k:
			0:
				for q in 3:
					var leaf := _garden.call("put", "big_leaf", Vector3(0.30 * (q - 1), 0.10 + 0.07 * q, 0.1 * q), 0.42, 1.3 * q, cover) as Node3D
					leaf.scale = Vector3(0.42, 0.16, 0.42)
			1:
				_garden_stage.call("add_nature", "rock_a", Vector3.ZERO, 0.85, 0.5, cover)
			2:
				_garden.call("put", "bump_basket", Vector3.ZERO, 0.9, 0.0, cover)
		_covers.append(cover)
	_in = randi_range(1, 2)   # (never the first one that is tried: a search needs a second look)
	_gem = _garden.call("put", "dot_gem", PLACES[_in] + Vector3(0.0, 0.22, -0.05), 1.3, 0.0, _garden)
	_gem.visible = false


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1330, 520))
	_doel.set("bubble_offset", Vector2(-190, -250))
	_look(_garden_stage, EYE, EYE, 0.01)
	await _wait(0.6)
	_look(_garden_stage, EYE, NEAR, 2.4)
	await _say("hunt_1", 5.0)
	for k in 3:
		if _over:
			return
		await _lift(k)
		if _over or k == _in:
			break
		_doel.call("say", "hunt_no", "", 2.2)
		await _wait(0.9)
	if _over:
		return
	_gem.visible = true
	_garden.call("sparkle", _gem.position + Vector3(0.0, 0.2, 0.2), 20)
	AudioManager.play_coin_sound()
	create_tween().tween_property(_gem, "position:y", _gem.position.y + 0.35, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _say("hunt_yes", 3.6)
	if _over:
		return
	await _carry()
	if _over:
		return
	(_sign.get_node("Letter") as MeshInstance3D).visible = false
	_gem.visible = false
	var full := Letters3D.sign(_garden_stage, "غ", 1.9)
	full.position = BOARD
	_garden.add_child(full)
	_sign.visible = false
	_garden.call("sparkle", BOARD + Vector3(0.0, 0.2, 0.5), 28)
	var beat := create_tween()
	beat.tween_property(full, "scale", Vector3.ONE * 2.1, 0.2)
	beat.tween_property(full, "scale", Vector3.ONE * 1.9, 0.25)
	ListenManager.play_letter_sound("19_ghain")
	await _wait(1.8)
	await _say("hunt_end", 4.4)
	if not _over:
		_end(finished)


## A cover goes aside with the finger.
func _lift(k: int) -> void:
	var cover := _covers[k]
	_off = false
	var side := -1.0 if k < 2 else 1.0
	var at: Vector2 = _on_board(_garden_stage, cover.position + Vector3(0.0, 0.3, 0.0))
	_gesture.call("start_drag", func() -> Vector2: return _on_board(_garden_stage, cover.position + Vector3(0.0, 0.3, 0.0)),
		Rect2(at + Vector2(side * 230.0 - 120.0, -150.0), Vector2(240, 240)), func() -> void: _off = true)
	while not _off and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var away := create_tween()
	away.tween_property(cover, "position", cover.position + Vector3(side * 1.25, 0.0, 0.5), 0.45).set_trans(Tween.TRANS_SINE)
	await _wait(0.6)


## The dot goes up onto the letter.
func _carry() -> void:
	_off = false
	var over := BOARD + Vector3(0.0, 0.55, 0.3)
	var at: Vector2 = _on_board(_garden_stage, over)
	_gesture.call("start_drag", func() -> Vector2: return _on_board(_garden_stage, _gem.position), Rect2(at - Vector2(120, 100), Vector2(240, 200)), func() -> void: _off = true)
	while not _off and not _over and is_inside_tree():
		await get_tree().process_frame
	if _over:
		return
	var up := create_tween()
	up.tween_property(_gem, "position", over, 0.5).set_trans(Tween.TRANS_SINE)
	await _wait(0.6)
