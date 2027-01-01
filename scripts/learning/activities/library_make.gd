extends "res://scripts/ui/mini_games/mini_game.gd"
## নিজের পাঠাগার (level 1.19) - the child builds the village's reading room: three windows by the names of their letters, two
## racks by a card that is shown, two books onto the shelf with the same letter. Then nothing is right or wrong:
## carpet, curtains and lamp are chosen freely and kept; and the children of the village come in. A piece is touched,
## or drawn up to its place.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const VIEW := [Vector3(0.0, 2.75, 8.8), Vector3(0.0, 1.72, -1.0), 46.0]
const AT_SHELVES := [Vector3(0.0, 2.05, 5.0), Vector3(0.0, 1.28, -1.5), 46.0]   # (near: three shelves for three small fingers)
const WINDOWS := 3
const RACKS := 2
const BOOKS := 2
const WISHES := ["lm_carpet", "lm_curtain", "lm_lamp"]

var stage: Control
var place: Node3D
var _hero: Node3D
var _maker: Dictionary
var _pieces: Array[Dictionary] = []    # {id, node, button, own}
var _shown: Node3D                     # the card that is shown, or the book that is to be put away
var _wish: int = -1                    # what is being chosen at the end
var _chosen: Array[int] = [0, 0, 0]
var _held: int = -1
var _grip := Vector2.ZERO
var _busy: bool = false
var _near: float = 0.0                 # 0 the whole room, 1 close to the shelves


func _ready() -> void:
	game_title = "নিজের পাঠাগার"
	rounds_total = WINDOWS + RACKS + BOOKS
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Room.build(stage)
	place.call("add_racks")
	place.call("hang_plates")
	place.call("add_maker", Vector3(4.35, 0.0, 1.5), -40.0, ["look", "talk", "idle"])
	place.get("life").call("ready_up")
	_hero = place.call("add_hero", Vector3(-4.5, 0.0, 1.9), 0.6, 1.12)
	_doel3d = stage.call("add_doel", Vector3(4.2, 0.0, 3.0), 1.9, 2.7)
	stage.callv("look", VIEW)
	_scene3d = stage
	_child3d = _hero


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1640, 345))
		_doel.set("bubble_offset", Vector2(-150, -120))).call_deferred()


# What is asked -----------------------------------------------------------------

func _part_now() -> String:
	return "window" if _round <= WINDOWS else ("rack" if _round <= WINDOWS + RACKS else "book")


func _choice_count() -> int:
	return 3


func _start_round(question: Dictionary) -> void:
	_clear_pieces()
	_busy = false
	var part := _part_now()
	# Only the windows are asked for by their names; the rest is seen and matched, which is no mark for hearing.
	asks = {} if part == "window" else {"seen": ""}
	match part:
		"window":
			_retask("শুনে জানালা বসাও")
			if _round == 1:
				_doel.call("say", "lm_start", "", 3.4)
		"rack":
			_retask("একই হরফের তক্তা আনো")
			if _round == WINDOWS + 1:
				_doel.call("say", "lm_shelf", "", 3.6)
		"book":
			_retask("বইটা ঠিক তাকে রাখো")
			if _round == WINDOWS + RACKS + 1:
				_doel.call("say", "lm_books", "", 3.6)
	var order: Array = (question["choices"] as Array).duplicate()
	order.shuffle()
	var text := letter_text(str(question["correct"]))
	for i in order.size():
		var node := Node3D.new()
		place.add_child(node)
		match part:
			"window":
				node.position = Vector3(2.35 * (1 - i), 0.62, 3.1)
				place.call("put", "lib_window", Vector3.ZERO, 0.80, 0.0, node)
				_plate(node, str(order[i]), Vector3(0.0, 0.02, 0.10), 0.62)
			"rack":
				node.position = Vector3(2.35 * (1 - i), 0.34, 3.2)
				place.call("put", "lib_board", Vector3.ZERO, 1.25, 0.0, node)
				_plate(node, str(order[i]), Vector3(0.0, 0.34, 0.08), 0.62)
			"book":
				var rack := _round - WINDOWS - RACKS - 1
				node.position = place.call("board_at", rack, i) + Vector3(-0.52, 0.28, 0.24)
				_plate(node, str(order[i]), Vector3.ZERO, 0.50)
		node.scale = Vector3.ONE * 0.01
		create_tween().tween_property(node, "scale", Vector3.ONE, 0.4).set_delay(0.08 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_add_piece(str(order[i]), node, part)
	if part == "rack":     # the card to match, at the left
		_shown = Letters3D.sign(stage, text, 1.05)
		place.add_child(_shown)
		_shown.position = Vector3(0.0, 2.05, 0.9)
	elif part == "book":   # the book that wants its shelf
		_shown = place.call("book", Room.COVERS[(_round * 2) % 6], text, place)
		_shown.position = Vector3(0.0, 0.32, 0.4)
		_shown.scale = Vector3.ONE * 1.5
	if _shown:
		var full := _shown.scale
		_shown.scale = full * 0.01
		create_tween().tween_property(_shown, "scale", full, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _plate(on: Node3D, id: String, at: Vector3, size: float) -> void:
	var plate := Letters3D.sign(stage, letter_text(id), size)
	plate.name = "Plate"
	on.add_child(plate)
	plate.position = at


func _add_piece(id: String, node: Node3D, part: String) -> void:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	var one := {"id": id, "node": node, "button": button, "own": node.position, "part": part}
	_place_button(one)
	button.gui_input.connect(func(event: InputEvent) -> void: _on_piece(_pieces.find(one), event, part != "book"))
	_root.add_child(button)
	_pieces.append(one)


## Over its piece; for a book the whole shelf, and never into the next one.
func _place_button(one: Dictionary) -> void:
	var button: Button = one["button"]
	var own: Vector3 = one["own"]
	if one["part"] == "book":
		var from: Vector2 = stage.call("project", own + Vector3(-0.32, 0.34, 0.0))
		var to: Vector2 = stage.call("project", own + Vector3(1.34, -0.30, 0.0))
		button.position = from
		button.size = to - from
		return
	button.size = Vector2(330, 270)
	button.position = (stage.call("project", own + Vector3(0.0, 0.25 if one["part"] == "rack" else 0.0, 0.0)) as Vector2) - button.size * 0.5


func _process(delta: float) -> void:
	super._process(delta)
	var goal := 1.0 if _wish < 0 and _round > WINDOWS + RACKS and _round <= rounds_total else 0.0
	if absf(goal - _near) < 0.001 or stage == null:
		return
	_near = move_toward(_near, goal, delta * 1.4)
	var f := smoothstep(0.0, 1.0, _near)
	stage.call("look", (VIEW[0] as Vector3).lerp(AT_SHELVES[0], f), (VIEW[1] as Vector3).lerp(AT_SHELVES[1], f), lerpf(VIEW[2], AT_SHELVES[2], f))
	for one in _pieces:
		_place_button(one)


func _clear_pieces() -> void:
	for one in _pieces:
		(one["button"] as Button).queue_free()
		if is_instance_valid(one["node"]):
			(one["node"] as Node3D).queue_free()
	_pieces.clear()
	if _shown and is_instance_valid(_shown):
		_shown.queue_free()
	_shown = null
	_held = -1


## A touch takes it; or it follows the finger, and is let go high enough.
func _on_piece(i: int, event: InputEvent, can_draw: bool) -> void:
	if i < 0 or _busy:
		return
	var button: Button = _pieces[i]["button"]
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (event as InputEventMouseButton).pressed:
			_held = i
			_grip = (event as InputEventMouseButton).position
		elif _held == i:
			_held = -1
			var way := (event as InputEventMouseButton).position - _grip
			if way.length() < 40.0 or way.y < -90.0 or not can_draw:
				_choose(i)
			else:
				_settle_piece(i)
	elif event is InputEventMouseMotion and _held == i and can_draw and ((event as InputEventMouseMotion).position - _grip).length() > 26.0:
		var node: Node3D = _pieces[i]["node"]
		var finger := button.position + (event as InputEventMouseMotion).position
		node.position = node.position.lerp(stage.call("before", finger, 6.4), 0.6)


func _settle_piece(i: int) -> void:
	create_tween().tween_property(_pieces[i]["node"], "position", _pieces[i]["own"], 0.25).set_trans(Tween.TRANS_SINE)


func _choose(i: int) -> void:
	if _wish >= 0:
		_take_wish(i)
		return
	if _round_locked or _too_early():
		_settle_piece(i)
		return
	var one := _pieces[i]
	if not _answer(str(one["id"])):
		_settle_piece(i)
		var no := create_tween()
		for a: float in [0.14, -0.12, 0.07, 0.0]:
			no.tween_property(one["node"], "rotation:z", a, 0.1)
		return
	_busy = true
	ListenManager.play_letter_sound(str(one["id"]))
	stage.call("act", _hero, "Celebrate", 1.4)
	match _part_now():
		"window":
			_fly(one["node"], Room.HOLES[_round - 1], 1.25, func() -> void:
				_knock(Room.HOLES[_round - 1])
				place.call("add_window", _round - 1)
				(one["node"] as Node3D).visible = false
				_round_done())
		"rack":
			var rack := _round - WINDOWS - 1
			_fly(one["node"], place.call("board_at", rack, 0), 0.8, func() -> void:
				(one["node"] as Node3D).visible = false
				for shelf in 3:
					place.call("add_board", rack, shelf)
					_knock(place.call("board_at", rack, shelf))
					await get_tree().create_timer(0.28).timeout
					if not is_inside_tree():
						return
				_round_done())
		"book":
			var rack := _round - WINDOWS - RACKS - 1
			_fly(_shown, place.call("board_at", rack, i) + Vector3(-0.1, 0.03, 0.05), 1.0, func() -> void:
				for shelf in 3:
					place.call("fill_shelf", rack, shelf, -0.66 if shelf != i else 0.18)
				place.call("sparkle", place.call("board_at", rack, i) + Vector3(0.0, 0.3, 0.3), 18)
				AudioManager.play_coin_sound()
				var kept: Node3D = _shown
				_shown = null          # (it stays on its shelf)
				kept.scale = Vector3.ONE * 0.92
				await get_tree().create_timer(0.7).timeout
				if is_inside_tree():
					_round_done())


func _knock(at: Vector3) -> void:
	AudioManager.play_impact()
	place.call("sparkle", at + Vector3(0.0, 0.0, 0.3), 12)


func _fly(node: Node3D, to: Vector3, size: float, then: Callable) -> void:
	var from := node.position
	var full := node.scale.x
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		node.position = from.lerp(to, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)
		node.scale = Vector3.ONE * lerpf(full, size, f), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	go.tween_callback(then)


# The child's own choice --------------------------------------------------------

func _next_round() -> void:
	if _round < rounds_total or _wish >= 0:
		super._next_round()
		return
	_clear_pieces()
	place.call("_part", "lib_roof", Vector3.ZERO)
	_knock(Vector3(0.0, 3.2, 1.5))
	_offer(0)


func _offer(what: int) -> void:
	_clear_pieces()
	_wish = what
	_busy = false
	_round_locked = false
	_help_offered = true                   # (nothing to help with: every choice is right)
	_doel.call("hide_help")
	_doel.call("go_home")
	_retask("নিজের পছন্দে সাজাও")
	_doel.call("say", WISHES[what], "", 3.0)
	for i in 3:
		var node := Node3D.new()
		place.add_child(node)
		node.position = Vector3(2.35 * (i - 1), 0.70, 3.2)
		match what:
			0:
				var rug: Node3D = place.call("put", "hall_rug", Vector3(0.0, 0.0, 0.0), 0.30, 0.0, node)
				rug.rotation.x = PI * 0.5 - 0.25
				Room.tint(rug, Room.CARPETS[i])
			1:
				Room.tint(place.call("put", "lib_curtain", Vector3(0.0, 0.0, 0.0), 0.82, 0.0, node), Room.CURTAINS[i])
			2:
				place.call("put", Room.LAMPS[i], Vector3(0.0, -0.45 if i != 1 else 0.0, 0.0), [0.75, 3.2, 0.62][i], 0.0, node)
		node.scale = Vector3.ONE * 0.01
		create_tween().tween_property(node, "scale", Vector3.ONE, 0.4).set_delay(0.08 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_add_piece("wish%d" % i, node, "wish")


func _take_wish(i: int) -> void:
	_busy = true
	_chosen[_wish] = i
	AudioManager.play_coin_sound()
	for k in _pieces.size():
		if k != i:
			create_tween().tween_property(_pieces[k]["node"], "scale", Vector3.ONE * 0.01, 0.25)
	_fly(_pieces[i]["node"], [Vector3(0.0, 0.1, 0.4), Vector3(0.0, 1.9, -2.2), Vector3(0.0, 2.7, 0.4)][_wish], 1.6, func() -> void:
		match _wish:
			0:
				place.call("set_carpet", i)
			1:
				place.call("set_curtains", i)
			2:
				place.call("set_lamps", i)
		place.call("sparkle", (_pieces[i]["node"] as Node3D).position, 24)
		await get_tree().create_timer(0.6).timeout
		if not is_inside_tree():
			return
		if _wish < 2:
			_offer(_wish + 1)
		else:
			_open_up())


## The lamps are lit and the children come in.
func _open_up() -> void:
	_clear_pieces()
	Room.keep(_chosen[0], _chosen[1], _chosen[2])
	_retask("আমাদের পাঠাগার!")
	_doel.call("say", "lm_open", "", 3.2)
	place.call("light_lamps")
	var life: Node3D = place.get("life")
	for one: Array in [["student_girl", Vector3(-5.0, 0.0, 3.4), Vector3(-1.2, 0.0, -0.9)], ["student_boy", Vector3(5.0, 0.0, 3.6), Vector3(1.3, 0.0, -1.0)], ["visitor_child", Vector3(6.0, 0.0, 4.0), Vector3(2.7, 0.0, 0.2)]]:
		life.call("add", one[0], one[1], "route", {"path": [one[1], Vector3(one[2].x * 1.4, 0.0, 2.6), one[2]] as Array[Vector3], "walk": "walk_book" if one[0] == "student_boy" else "walk", "back": "look", "pause": [30.0, 40.0], "size": 1.05})
	life.call("ready_up")
	stage.call("act", _hero, "Celebrate", 2.4)
	var sill := _doel3d.position
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void: _doel3d.position = sill.lerp(Room.HOLES[1] + Vector3(0.0, -0.58, 0.22), f) + Vector3(0.0, 1.2 * sin(PI * f), 0.0), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE)
	await get_tree().create_timer(3.8).timeout
	if not is_inside_tree():
		return
	_doel.call("say", "lm_done", "", 4.6)
	stage.call("act", _hero, "Wave", 2.0)
	await get_tree().create_timer(5.2).timeout
	if is_inside_tree():
		super._finish()


func _choice_control(letter_id: String) -> Control:
	for one in _pieces:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _pieces:
		out.append(one["button"])
	return out


func _mix_answers() -> int:
	return _mix_things(_pieces, ["own"]) if _pieces.all(func(one: Dictionary) -> bool: return one["part"] == _pieces[0]["part"]) else 0
