extends "res://scripts/ui/mini_games/mini_game.gd"
## বাঁশ তুলি নৌকায় (level 1.6) - on a bamboo deck lie tied bundles, each with its letter. The one
## that is heard is touched or carried into the boat, and there it lies: how much is done
## is seen in the boat itself. Four rounds; the letters that look alike lie side by side.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const RowBoat = preload("res://scripts/learning/stage/row_boat.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const VIEW := [Vector3(0.0, 5.95, 4.2), Vector3(0.0, 1.68, -2.7), 47.0]
const DECK_Z := -3.9
const GAP := 2.15

var only: Array = []
var dusk: float = 0.5
var stage: Control
var place: Node3D
var _boat: Node3D
var _heaps: Array[Dictionary] = []     # {id, node, button, spot}
var _order: Array[String] = []
var _drag: int = -1
var _from := Vector2.ZERO
var _moved: bool = false
var _still: float = 0.0
var _hand: Control


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	game_title = "বাঁশ তুলি নৌকায়"
	if not only.is_empty():
		pool_override.assign(only)
	rounds_total = 4
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Canal.build(stage)
	place.call("dusk", dusk)
	place.get("boat").visible = false
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	for lily: Node3D in place.get("lilies"):
		lily.visible = absf(lily.position.x) > 5.4
	for heap: Node3D in place.get("bamboo"):
		heap.position.z -= 0.6
	for x: float in [-3.0, 0.0, 3.0]:
		place.call("put", "bamboo_deck", Vector3(x, 0.02, DECK_Z), 1.0, 0.0, place)
	_boat = RowBoat.build(stage, place, Vector3(-0.2, 0.0, -0.9), -PI * 0.5, 1.12)
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_scene3d = stage
		_doel3d = _boat.get("doel")
		_child3d = _boat.get("hero")
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1290, 700))
		_doel.set("bubble_offset", Vector2(-40, -190))).call_deferred()


func _choice_count() -> int:
	return mini(4 if _round > 1 else 3, _pool.size())


func _pick_correct() -> String:
	if _order.is_empty():
		_order = _pool.duplicate()
		_order.shuffle()
	return _order.pop_front()


func _start_round(question: Dictionary) -> void:
	_still = 0.0
	for one in _heaps:
		(one["button"] as Button).queue_free()
		var old: Node3D = one["node"]
		if is_instance_valid(old) and old.get_parent() == place:
			var sink := create_tween()
			sink.tween_property(old, "scale", Vector3.ONE * 0.01, 0.25)
			sink.tween_callback(old.queue_free)
	_heaps.clear()
	var ids: Array = question.get("choices", [])
	for i in ids.size():
		var spot := Vector3((0.5 * (ids.size() - 1) - i) * GAP, 0.62, DECK_Z + 0.15)
		var node := Node3D.new()
		node.position = spot + Vector3(0.0, 1.6, 0.0)
		place.add_child(node)
		place.call("put", "bamboo_bundle", Vector3.ZERO, 0.96, PI * 0.5 + 0.10 * sin(i * 2.0 + _round), node)
		var face := Node3D.new()
		face.name = "Face"
		face.position = Vector3(0.0, 1.02, -0.12)
		face.rotation.x = 0.80
		node.add_child(face)
		place.call("put", "leaf_medal", Vector3.ZERO, 1.10, 0.0, face)
		var lay := Node3D.new()
		lay.rotation.x = -PI * 0.5
		lay.position.y = 0.11
		lay.add_child(Letters3D.letter(letter_text(str(ids[i])), Vector2(0.90, 0.84)))
		face.add_child(lay)
		create_tween().tween_property(node, "position", spot, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_delay(0.08 * i)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.gui_input.connect(_on_heap.bind(i))
		_root.add_child(button)
		_heaps.append({"id": str(ids[i]), "node": node, "button": button, "spot": spot})


func _on_heap(event: InputEvent, i: int) -> void:
	if i >= _heaps.size() or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		_still = 0.0
		if button.pressed:
			_drag = i
			_from = _to_board(button.global_position)
			_moved = false
		elif _drag == i:
			_drag = -1
			var at := _to_board(button.global_position)
			if not _moved or at.distance_to(stage.call("project", _boat.position)) < 330.0:
				_pick(i)
			else:
				note_slip("drag")
				_home(i)
	elif event is InputEventMouseMotion and _drag == i:
		var p := _to_board((event as InputEventMouseMotion).global_position)
		_moved = _moved or p.distance_to(_from) > 16.0
		if _moved:
			(_heaps[i]["node"] as Node3D).position = stage.call("before", p, 6.6)


func _home(i: int) -> void:
	create_tween().tween_property(_heaps[i]["node"], "position", _heaps[i]["spot"], 0.35).set_trans(Tween.TRANS_SINE)


func _pick(i: int) -> void:
	if _round_locked or _too_early():
		_home(i)
		return
	var one := _heaps[i]
	var node: Node3D = one["node"]
	if not _answer(str(one["id"])):
		_home(i)
		var no := create_tween()
		for a: float in [0.14, -0.12, 0.07, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.1)
		return
	ListenManager.play_letter_sound(str(one["id"]))
	(one["button"] as Button).visible = false
	place.call("sparkle", node.position + Vector3(0.0, 1.0, 0.3), 20)
	var face := node.get_node("Face") as Node3D
	var off := create_tween()
	off.tween_interval(0.5)
	off.tween_property(face, "scale", Vector3.ONE * 0.01, 0.25)
	off.tween_callback(func() -> void:
		face.queue_free()
		_boat.call("load_up", node, 0.9))
	off.tween_interval(1.0)
	off.tween_callback(func() -> void:
		place.call("splash", _boat.position + Vector3(0.4, 0.0, 0.8), 0.4)
		AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.15))
	off.tween_interval(0.7)
	off.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	for one in _heaps:
		if not is_instance_valid(one["node"]) or not (one["button"] as Button).visible:
			continue
		var c: Vector2 = stage.call("project", (one["node"] as Node3D).position + Vector3(0.0, 0.72, 0.0))
		(one["button"] as Button).position = c - Vector2(140, 165)
		(one["button"] as Button).size = Vector2(280, 330)


## The first time a hand carries one over (any one: which is right is for the ear).
func _draw_hand(ci: Control, t: float) -> void:
	if _round != 1 or _round_locked or _drag >= 0 or _still < 3.2 or _heaps.is_empty():
		return
	var from: Vector2 = stage.call("project", (_heaps[1 % _heaps.size()]["node"] as Node3D).position)
	var to: Vector2 = stage.call("project", _boat.position + Vector3(0.9, 0.5, 0.0))
	HandArt.draw(ci, from.lerp(to, smoothstep(0.1, 0.8, fmod(t * 0.4, 1.0))), 1.0, 1.0, 0.0)


func _choice_control(letter_id: String) -> Control:
	for one in _heaps:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _heaps:
		out.append(one["button"])
	return out


func _mix_answers() -> int:
	return _mix_things(_heaps, ["spot"])
