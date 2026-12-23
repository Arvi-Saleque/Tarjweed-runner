extends "res://scripts/ui/mini_games/mini_game.gd"
## TapActivity - shared base of the learning activities where the child
## hears a letter and taps the thing that carries it (a chest, a fish, a
## door). Each thing is a flat Button with an Art child that draws it;
## subclasses say where things stand, how they look and what a right or
## wrong tap does. Nothing is timed and the right one is never coloured in
## (Doel points at it when the child asks, see MiniGame).

const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")


class Art extends Control:
	var owner_game: Object
	var index: int = 0
	var letter_id: String = ""
	var open: float = 0.0
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if owner_game:
			owner_game.call("_draw_item", self, index, letter_id, open, t)


class Backdrop extends Control:
	var owner_game: Object
	var t: float = 0.0

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		if owner_game:
			owner_game.call("_draw_backdrop", self, t)


var _items: Array[Button] = []
var _item_ids: Array[String] = []
var _arts: Array[Art] = []
var _backdrop_node: Backdrop
## Drag and drop (set drag_target to turn it on): a thing can be dragged to
## the target, where it snaps in like a magnet (within MAGNET px); a plain
## tap still works the same, because small hands find dragging hard.
var drag_target: Rect2 = Rect2()
const MAGNET := 150.0
var _drag_index: int = -1
var _drag_from: Vector2 = Vector2.ZERO
var _drag_grab: Vector2 = Vector2.ZERO
var _drag_moved: bool = false
## While a thing is dragged (StageActivity: its bubble stops following).
var _dragging: int = -1
var _skip_press: int = -1
var _stage_bg: Control


## For subclasses ------------------------------------------------------------

func _draw_backdrop(_ci: Control, _t: float) -> void:
	pass


func _draw_item(_ci: Control, _index: int, _letter_id: String, _open: float, _t: float) -> void:
	pass


func _item_size() -> Vector2:
	return Vector2(220, 220)


## Where the things of a round stand (top-left of each), for `count` things.
func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 420.0))
	return out


## Where the letter sits on a thing (from the thing's top-left).
func _letter_spot() -> Vector2:
	return _item_size() * 0.5


func _letter_size() -> int:
	return 84


func _on_right(index: int) -> void:
	var tween := create_tween()
	tween.tween_property(_arts[index], "open", 1.0, 0.45)
	tween.tween_interval(0.9)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	var item := _items[index]
	var wiggle := create_tween()
	wiggle.tween_property(item, "rotation", 0.08, 0.08)
	wiggle.tween_property(item, "rotation", -0.08, 0.12)
	wiggle.tween_property(item, "rotation", 0.0, 0.08)


## Machinery -----------------------------------------------------------------

## A living 3D diorama behind the board (built by `setup`, which gets the
## Stage3D). Returns the stage.
func _add_stage(setup: Callable) -> Control:
	var stage_script = load("res://scripts/learning/stage/stage3d.gd")
	_stage_bg = stage_script.new()
	_stage_bg.size = BASE_SIZE
	_root.add_child(_stage_bg)
	_root.move_child(_stage_bg, 0)
	setup.call(_stage_bg)
	return _stage_bg


func _build_scene() -> void:
	_backdrop_node = Backdrop.new()
	_backdrop_node.owner_game = self
	_backdrop_node.size = BASE_SIZE
	_backdrop_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_backdrop_node)


func _start_round(question: Dictionary) -> void:
	_clear_items()
	var choices: Array = question.get("choices", [])
	var spots := _item_positions(choices.size())
	for i in choices.size():
		var item := Button.new()
		item.flat = true
		item.focus_mode = Control.FOCUS_NONE
		item.size = _item_size()
		item.pivot_offset = _item_size() * 0.5
		item.position = spots[i]
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			item.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var art := Art.new()
		art.owner_game = self
		art.index = i
		art.letter_id = str(choices[i])
		art.size = _item_size()
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.add_child(art)
		var label := make_arabic_label(letter_text(str(choices[i])), _letter_size(), COL_DARK_GREEN)
		label.size = Vector2(160, 140)
		label.position = _letter_spot() - label.size * 0.5
		label.name = "Letter"
		item.add_child(label)
		item.pressed.connect(_on_item_pressed.bind(i))
		if drag_target.has_area():
			item.gui_input.connect(_on_item_gui.bind(i))
		_root.add_child(item)
		_root.move_child(item, _backdrop_node.get_index() + 1 + i)
		_items.append(item)
		_item_ids.append(str(choices[i]))
		_arts.append(art)
		item.scale = Vector2(0.6, 0.6)
		create_tween().tween_property(item, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_item_pressed(index: int) -> void:
	if _skip_press == index:
		_skip_press = -1
		return
	if _round_locked or index < 0 or index >= _items.size():
		return
	if _too_early():
		return
	if _answer(_item_ids[index]):
		_on_right(index)
	else:
		_on_wrong(index)


func _to_root(global_pos: Vector2) -> Vector2:
	return _root.get_global_transform().affine_inverse() * global_pos


func _on_item_gui(event: InputEvent, index: int) -> void:
	if _round_locked or index >= _items.size():
		return
	var item := _items[index]
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_drag_index = index
			_drag_from = item.position
			_drag_grab = _to_root(button.global_position) - item.position
			_drag_moved = false
		elif _drag_index == index:
			_drag_index = -1
			_dragging = -1
			if _drag_moved:
				_skip_press = index
				_drop(index)
	elif event is InputEventMouseMotion and _drag_index == index:
		var motion := event as InputEventMouseMotion
		var p := _to_root(motion.global_position) - _drag_grab
		if not _drag_moved and p.distance_to(_drag_from) > 14.0:
			_drag_moved = true
			_dragging = index
			item.z_index = 10
			create_tween().tween_property(item, "scale", Vector2(1.08, 1.08), 0.1)
		if _drag_moved:
			item.position = p


## A dragged thing let go: near the target it snaps in (magnet) and counts
## as the child's pick; anywhere else it glides back home.
func _drop(index: int) -> void:
	var item := _items[index]
	item.z_index = 0
	var center := item.position + item.size * 0.5
	var near := drag_target.grow(MAGNET).has_point(center)
	var tween := create_tween()
	tween.tween_property(item, "scale", Vector2.ONE, 0.1)
	if near:
		tween.parallel().tween_property(item, "position", drag_target.get_center() - item.size * 0.5, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_callback(_dropped_on_target.bind(index))
	else:
		tween.parallel().tween_property(item, "position", _drag_from, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		note_slip("drag")
		_drag_returned(index)


## A dragged thing went back home (a slip, or a wrong pick).
func _drag_returned(_index: int) -> void:
	pass


func _dropped_on_target(index: int) -> void:
	if _round_locked or index >= _items.size():
		return
	if _too_early():
		# not heard yet: the thing glides back, nothing is counted
		create_tween().tween_property(_items[index], "position", _drag_from, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_drag_returned(index)
		return
	if _answer(_item_ids[index]):
		_on_right(index)
	else:
		_on_wrong(index)
		create_tween().tween_property(_items[index], "position", _drag_from, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.25)
		_drag_returned(index)


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for item in _items:
		out.append(item)
	return out


func _choice_control(letter_id: String) -> Control:
	var index := _item_ids.find(letter_id)
	return _items[index] if index >= 0 else null


func _clear_items() -> void:
	for item in _items:
		if is_instance_valid(item):
			item.queue_free()
	_items.clear()
	_item_ids.clear()
	_arts.clear()
