extends "res://scripts/learning/activities/stage_activity.gd"
## শব্দ গোয়েন্দা (sound detective) - a 3D village lane with a row of huts,
## a letter bubble over every door. Doel plays a sound: which house is it?
## The child knocks (taps): the door shakes with a knock-knock; the right
## door swings open and a friend hops out (a duck, a hen, a doel) with a
## sparkle, and a clue star goes into the detective's notebook. A wrong door
## only knocks and stays shut. The houses are picked from letters that look
## or sound alike (and the ones this child mixes up), so the child really
## has to listen.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const WALLS: Array[Color] = [Color("F4E2B8"), Color("E9D3A6"), Color("F1D9C0"), Color("E6E0C8"), Color("F0DDB0")]
const DOORS: Array[Color] = [Color("2E86AB"), Color("C2553A"), Color("3E8E41"), Color("8E5BB5"), Color("D98E1F"), Color("2EC4B6")]

var _clues: int = 0
var _notebook: Notebook


class Notebook extends Control:
	var owner_game: Object
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if owner_game:
			owner_game.call("_draw_notebook", self)


func _ready() -> void:
	if game_title.is_empty():
		game_title = "শব্দ গোয়েন্দা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "lane")


func _build_scene() -> void:
	super._build_scene()
	_notebook = Notebook.new()
	_notebook.owner_game = self
	_notebook.position = Vector2(1240, 150)
	_notebook.size = Vector2(320, 90)
	_notebook.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_notebook)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var house := Node3D.new()
	var spread := 3.6 if count <= 3 else 2.9
	house.position = Vector3((float(index) - float(count - 1) * 0.5) * spread, 0, -1.2)
	stage.world.add_child(house)
	var palette := DOORS.duplicate()
	palette.shuffle()
	stage.call("add_mesh", Props3D.door_frame(WALLS[(index + _round) % WALLS.size()]), Vector3.ZERO, 1.0, 0.0, house)
	var hinge := Node3D.new()
	hinge.name = "Door"
	hinge.position = Vector3(-0.5, 0, 0.0)
	house.add_child(hinge)
	stage.call("add_mesh", Props3D.door_leaf(palette[index % palette.size()]), Vector3.ZERO, 1.0, 0.0, hinge)
	stage.call("add_kit", ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"][index % 3], Vector3(1.1, 0, 0.4), 0.6, 0.0, house)
	house.scale = Vector3.ONE * 0.05
	create_tween().tween_property(house, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.06 * float(index))
	return house


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 3.35, 0)


func _item_size() -> Vector2:
	return Vector2(140, 140)


func _knock(index: int) -> void:
	var house := _things[index]
	var door := house.get_node_or_null("Door") as Node3D
	if door == null:
		return
	var tween := create_tween()
	for k in 2:
		tween.tween_property(door, "position:z", 0.06, 0.06)
		tween.tween_property(door, "position:z", 0.0, 0.08)
		tween.tween_callback(AudioManager.play_ui_sound.bind(AudioManager.ui_click))


## Look-alike and sound-alike letters (and this child's own mix-ups) first.
func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var choices: Array[String] = [correct_id]
	for other in Mastery.confusable(correct_id, _pool):
		if choices.size() >= count:
			break
		if _fits_choice(other, choices):
			choices.append(other)
	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for other in others:
		if choices.size() >= count:
			break
		if _fits_choice(other, choices):
			choices.append(other)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _draw_notebook(ci: Control) -> void:
	var r := Rect2(Vector2.ZERO, ci.size)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("FFFDF3")
	paper.border_color = Color("9B7445")
	paper.set_border_width_all(3)
	paper.set_corner_radius_all(14)
	ci.draw_style_box(paper, r)
	for i in rounds_total:
		var c := Vector2(30.0 + 44.0 * float(i % 6), 45.0 + 0.0 * float(i / 6))
		var on := i < _clues
		ci.draw_circle(c, 16.0, Color("F2C94C") if on else Color(0.85, 0.85, 0.85, 0.7))
		if on:
			ci.draw_circle(c + Vector2(-5, -5), 4.0, Color(1, 1, 1, 0.9))


func _on_right(index: int) -> void:
	_knock(index)
	var house := _things[index]
	var door := house.get_node_or_null("Door") as Node3D
	_release_bubble(index, _items[index].position + Vector2(0, -70), 0.4)
	var tween := create_tween()
	tween.tween_interval(0.35)
	if door:
		tween.tween_property(door, "rotation:y", -1.9, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_friend_hops_out.bind(house))
	tween.tween_interval(1.1)
	tween.tween_callback(func() -> void: _clues += 1)
	tween.tween_interval(0.3)
	tween.tween_callback(_round_done)


func _friend_hops_out(house: Node3D) -> void:
	if not is_instance_valid(house):
		return
	var meshes := [Props3D.duck(), Props3D.hen(), Props3D.doel()]
	var friend := stage.call("add_mesh", meshes[randi() % meshes.size()], Vector3(0, 0.05, -0.1), 1.6, 0.0, house) as Node3D
	var hop := create_tween()
	hop.tween_property(friend, "position", Vector3(0.1, 0.9, 1.1), 0.25).set_ease(Tween.EASE_OUT)
	hop.tween_property(friend, "position", Vector3(0.2, 0.0, 1.6), 0.25).set_ease(Tween.EASE_IN)
	hop.tween_property(friend, "rotation:y", TAU, 0.5)
	sparkle(house.global_position + Vector3(0, 1.0, 0.8))
	AudioManager.play_coin_sound()


func _on_wrong(index: int) -> void:
	_knock(index)
	super._on_wrong(index)


func _restart() -> void:
	_clues = 0
	super._restart()
