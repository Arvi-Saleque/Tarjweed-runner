extends "res://scripts/learning/activities/medals.gd"
## আকাশের দুই হরফ (level 1.12) - kites stand in the blue sky over the field, each with a letter. First they are
## met, then found by their name; colour and place change every time.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const VIEW := [Vector3(0.0, 1.7, 12.6), Vector3(0.0, 3.75, 0.0), 42.0]

var _strings: Array[MeshInstance3D] = []


func _ready() -> void:
	game_title = "আকাশের দুই হরফ"
	meet = true
	line_meet = "kite_meet"
	line_apart = "kite_dots"
	line_find = "kite_find"
	task_meet = "ঘুড়ি ছুঁয়ে শোনো"
	task_find = "শুনে ঘুড়ি ছোঁও"
	super._ready()


func _make_place() -> void:
	place = Preset.build(stage, "field")
	place.call("add_effects")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.4, 0.0, 5.6), 2.5, 1.30)
	for k in 2:
		_strings.append(Kite.string(place))
	word_at("sama", Vector3(-7.0, 7.4, -8.0))


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.3, 0.0, 6.4), 2.0, 2.75)
	_doel.call("set_home", Vector2(1330, 740))
	_doel.set("bubble_offset", Vector2(-70, -240))


func _medal_size() -> float:
	return 1.30


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(0.10, 0.0, 0.0)), Vector3((0.5 * (n - 1) - i) * (4.3 if n == 2 else 3.3), 3.75 + 0.25 * (i % 2), 2.0))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	var kite := Kite.build(place, 2.25, false, Kite.COLOURS[(i + _round * 3 + (_round / 2)) % 4])
	kite.reparent(node, false)
	kite.position = Vector3(0.0, 0.0, -0.12)
	return node


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	var from := node.position
	var rise := create_tween()
	rise.tween_method(func(f: float) -> void:
		node.position = from + Vector3(0.7 * sin(f * TAU), 0.55 * sin(f * PI), 0.0)
		node.rotation.z = -0.35 * sin(f * TAU), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE)
	rise.tween_interval(0.5)
	rise.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	for i in _strings.size():
		var on := i < _marks.size() and is_instance_valid(_marks[i]["node"])
		_strings[i].visible = on
		if not on:
			continue
		var node: Node3D = _marks[i]["node"]
		if not _marks[i]["busy"] and not _round_locked:
			var rest: Transform3D = _marks[i]["rest"]
			node.position = rest.origin + Vector3(0.22 * sin(_clock * 0.8 + i * 2.2), 0.14 * sin(_clock * 1.3 + i), 0.0)
			node.rotation.z = 0.06 * sin(_clock * 0.9 + i * 1.7)
		Kite.draw_string(_strings[i], Vector3(signf(node.position.x + 0.01) * 1.6, -0.2, 5.4), node.position + Vector3(0.0, -0.4, -0.2), stage.camera.position, 0.5)
