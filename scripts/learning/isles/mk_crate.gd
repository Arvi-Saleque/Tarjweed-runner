extends "res://scripts/learning/isles/mk_make.gd"
## বাক্সটা ওপরে তুলি (3.26) - every murakkab made brings a part of the crane to its place: the pulley, the rope, the drum. Then the child turns the handle: rope is wound on the drum, over the
## pulley, and the crate goes up. It may let it down and up again as often as it likes.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const TURNS := 6
var _play_f := 0.0
var _keys: Array[Control] = []
signal _enough


func _ready() -> void:
	game_title = "বাক্সটা ওপরে তুলি"
	first_line = "mk_crate"
	at = "cloud_yard"
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"path": 1, "lift": 0, "car": 0, "compass": 0, "water": 1.0}
	super._build_scene()
	place.own["pace"] = 0.0
	(place.own["pulley"] as Node3D).visible = false
	for k in 2:
		(place.own["ropes"][k] as Node3D).visible = false


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	var part: Node3D = place.own["pulley"] if _round == 1 else place.own["ropes"][2 - _round if _round < 3 else 1]
	part.visible = true
	place.sparkle([CloudIsle.PULLEY, CloudIsle.PULLEY + Vector3(-0.3, -1.4, 0.0), CloudIsle.HUB + Vector3(0.0, 0.4, 1.2)][_round - 1], 14)
	AudioManager.play_impact()
	await wait(0.7)


func _all_done() -> void:
	task("হাতল ঘোরাও!")
	for one in board.get_children():
		if one is TextureRect:
			(one as TextureRect).visible = false
	stage.call("look", Vector3(4.6, 4.6, 13.0), Vector3(5.6, 3.6, -0.6), 48.0)
	_doel.call("say", "mk_turn", "", 2.2)
	await crank(TURNS, Vector2(1220, 700), func(f: float) -> void: _raise(f))
	if not is_inside_tree():
		return
	joy(Vector2(MID, 420))
	await say("c26_pulls", 3.2)
	task("ওপরে তোলো, নিচে নামাও")
	for one: Array in [["Up", -90.0, 1080.0], ["Down", 90.0, 1240.0]]:
		var key: Button = Kit.RoundButton.new().setup("cream", 130.0, "s_arrow", 0.6)
		key.name = one[0]
		(key.get("mark") as TextureRect).pivot_offset = (key.get("mark") as TextureRect).size * 0.5
		(key.get("mark") as TextureRect).rotation_degrees = one[1]
		key.position = Vector2(one[2], 700)
		key.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_release)
			_raise(clampf(_play_f + (0.34 if one[0] == "Up" else -0.34), 0.0, 1.0)))
		board.add_child(key)
		_keys.append(key)
	var on: Button = Kit.RoundButton.new().setup("green", 130.0, "s_arrow", 0.62)
	on.position = Vector2(1420, 700)
	on.pressed.connect(func() -> void: _enough.emit())
	board.add_child(on)
	_keys.append(on)
	await _enough
	clear(_keys)
	_raise(1.0)
	await wait(0.6)


func _raise(f: float) -> void:
	var from := _play_f
	_play_f = f
	create_tween().tween_method(func(k: float) -> void: CloudIsle.crate(place, k), from, f, 0.5)
	var hub := place.own["hub"] as Node3D
	hub.create_tween().tween_property(hub, "rotation:z", hub.rotation.z + (f - from) * TAU, 0.5)


func right_move() -> Array:
	if is_instance_valid(crank_handle):
		return crank_move()
	if _keys.size() == 3 and is_instance_valid(_keys[2]):
		return ["tap", _keys[2].position + _keys[2].size * 0.5, Vector2.ZERO]
	return super.right_move()
