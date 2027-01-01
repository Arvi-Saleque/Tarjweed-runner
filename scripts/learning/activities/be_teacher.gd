extends "res://scripts/ui/mini_games/mini_game.gd"
## আজ আমি শিক্ষক (level 1.20) - in the child's own reading room its hero stands at the board, three children and Doel sit before it, and
## now it is they who may be wrong. Doel asks "is it this letter?" and the owner's recording says a name: right, or look
## again? Then the right one is shown. A pupil asks whether a letter has no dot. A letter without its dots is finished.
## At last the pupil who holds the letter that is heard is called. Doel never says an Arabic name herself, and after every
## wrong one the right one is heard.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const LetterDots = preload("res://scripts/learning/activities/letter_dots.gd")
const Detective = preload("res://scripts/learning/activities/letter_detective.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const VIEW := [Vector3(0.0, 2.75, 8.0), Vector3(0.0, 1.62, 0.0), 45.0]
const BOARD := Vector3(0.0, 1.98, -0.4)
const SEATS: Array[Vector3] = [Vector3(-2.5, 0.0, 2.5), Vector3(-0.55, 0.0, 2.9), Vector3(1.45, 0.0, 2.6)]
const PUPILS := ["student_girl", "student_boy", "visitor_child"]
## is: "is it this one?"; show: show me the right one; bare: has it no dot?; dot: set the dots; card: who holds it?
const KINDS := ["is", "show", "bare", "dot", "card"]
const DOTTED := ["07_kha", "09_dhal", "11_zay", "13_shin", "15_dad", "17_zaa", "19_ghain", "03_ta", "04_tha", "21_qaf", "20_fa"]

var stage: Control
var place: Node3D
var _hero: Node3D
var _pupils: Array[Dictionary] = []
var _things: Array[Node3D] = []
var _picks: Array[Dictionary] = []     # {id, node, button, own}
var _buttons: Array[Button] = []
var _pair: Array = []                  # what is on the board, what it is called
var _dots_at: Vector3
var _busy: bool = false
var _still: float = 0.0
var _board: Control


class Board extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_board", self, t)


func _ready() -> void:
	game_title = "আজ আমি শিক্ষক"
	rounds_total = KINDS.size()
	var some: Array = Detective.TWINS.duplicate(true)
	some.shuffle()
	some.sort_custom(func(a: Array, b: Array) -> bool: return Detective._need(a) > Detective._need(b))
	_pair = [some[0][1], some[0][0]]
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Room.build(stage, true)
	var life: Node3D = place.get("life")
	for i in 3:                            # they sit on the carpet, their faces to the board
		life.call("add", PUPILS[i], SEATS[i], "stay", {"face": 180 + [20, 0, -20][i], "size": 1.0, "clips": ["idle", "look", "idle"]})
	life.call("ready_up")
	_pupils.assign(life.get("list"))
	var board: Node3D = place.call("put", "board_stand", Vector3(BOARD.x, 0.0, BOARD.z - 0.12), 1.55, 0.0, place)
	board.scale = Vector3(1.75, 1.62, 1.55)
	_hero = place.call("add_hero", Vector3(-2.55, 0.0, 0.2), 0.55, 1.18)
	_doel3d = stage.call("add_doel", Vector3(3.05, 0.0, 2.5), 1.9, PI * 0.5 + 0.7)
	stage.callv("look", VIEW)
	_scene3d = stage
	_child3d = _hero
	_board = Board.new()
	_board.set("game", self)
	_board.size = BASE_SIZE
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_board)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1640, 400))
		_doel.set("bubble_offset", Vector2(-150, -120))).call_deferred()


func _kind() -> String:
	return KINDS[(_round - 1) % KINDS.size()]


# What the pupils want to know --------------------------------------------------

func _make_question(count: int) -> Dictionary:
	match _kind():
		"is":                              # the board shows _pair[0], the name that is said is _pair[1]
			return {"correct": "no", "choices": ["yes", "no"]}
		"show":
			var out: Array[String] = [_pair[1], _pair[0]]
			for id: String in _pool_mixed():
				if out.size() < 3 and _fits_choice(id, out):
					out.append(id)
			out.shuffle()
			return {"correct": _pair[1], "choices": out}
		"bare":
			var none := randi() % 2 == 0   # (sometimes the pupil is right)
			var ids := ["06_hha", "12_sin", "14_sad", "16_taa", "18_ain"] if none else ["05_jim", "07_kha", "28_ya", "20_fa", "25_nun"]
			ids.shuffle()
			ids.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
			return {"correct": "yes" if none else "no", "choices": ["yes", "no"], "letter": ids[0]}
		"dot":
			var some := DOTTED.duplicate()
			some.shuffle()
			some.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
			return {"correct": some[0], "choices": [some[0]]}
	return super._make_question(3)


func _pool_mixed() -> Array[String]:
	var out: Array[String] = _pool.duplicate()
	out.shuffle()
	return out


func _start_round(question: Dictionary) -> void:
	_clear()
	_busy = false
	_still = 0.0
	asks = {} if _kind() in ["show", "card"] else {"seen": ""}
	match _kind():
		"is":
			_retask("ঠিক, নাকি আবার দেখবে?")
			_write(_pair[0])
			_judge()
			_ask_is()
		"show":
			_retask("ঠিক হরফটা দেখিয়ে দাও")
			_doel.call("say", "bt_show", "", 2.8)
			for i in 3:
				_pick_card(str(question["choices"][i]), BOARD + Vector3(1.02 * (i - 1), 0.0, 0.14), 0.90, i)
		"bare":
			_retask("ঠিক, নাকি আবার দেখবে?")
			_write(str(question["letter"]))
			_judge()
			_doel.call("say", "bt_bare", "", 3.0)
		"dot":
			_retask("নুকতা বসিয়ে দাও")
			_doel.call("say", "bt_dot", "", 3.4)
			_unfinished(str(question["correct"]))
		"card":
			_retask("কার হাতে? তাকে ছোঁও")
			_doel.call("say", "bt_card", "", 3.0)
			for i in 3:
				_pick_card(str(question["choices"][i]), SEATS[i] + Vector3(0.0, 1.72, 0.1), 0.86, i)


## Doel's question, then a name by the owner's voice (the wrong one).
func _ask_is() -> void:
	var round_now := _round
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame
	if not is_inside_tree() or _round != round_now or _round_locked:
		return
	_doel.call("say", "bt_is", "", 2.6)
	await get_tree().create_timer(0.4).timeout
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame
	if is_inside_tree() and _round == round_now and not _round_locked:
		ListenManager.play_letter_sound(str(_pair[1]))


func _say_current() -> void:
	if _kind() == "is" and _again and _still > 1.0:   # (the loudspeaker: the question once more)
		_ask_is()
		return
	if _kind() == "bare" and _still > 1.0:
		_doel.call("say", "bt_bare", "", 3.0)
		return
	super._say_current()


## A letter on the board, in chalk.
func _write(id: String) -> void:
	var on := Node3D.new()
	on.position = BOARD + Vector3(0.0, 0.0, 0.10)
	on.add_child(Letters3D.letter(letter_text(id), Vector2(1.35, 1.15), Color("FFF9E6")))
	place.add_child(on)
	_things.append(on)
	on.scale = Vector3.ONE * 0.01
	create_tween().tween_property(on, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## "Right!" and "Look again".
func _judge() -> void:
	for k in 2:
		var pill: Button = Kit.PillButton.new().setup(["ঠিক বলেছ", "আবার দেখো"][k], ["green", "blue"][k], Vector2(430, 118), 50, ["s_check", "s_turn_left"][k])
		pill.name = ["Yes", "No"][k]
		pill.position = Vector2(350.0 + 460.0 * k, 762)
		pill.pressed.connect(func() -> void: _say_it(["yes", "no"][k]))
		_root.add_child(pill)
		KidUI.pop_in(pill)
		_buttons.append(pill)


func _say_it(what: String) -> void:
	if _busy or _round_locked:
		return
	var shown := str(_pair[0]) if _kind() == "is" else str(_current.get("letter", ""))
	if not _answer(what):
		ListenManager.play_letter_sound(shown)   # (what stands on the board is heard, and all look once more)
		return
	_busy = true
	_glad(BOARD)
	await get_tree().create_timer(0.7).timeout
	if not is_inside_tree():
		return
	ListenManager.play_letter_sound(shown)       # after the wrong name the right one
	await get_tree().create_timer(1.9).timeout
	if is_inside_tree():
		_round_done()


func _pick_card(id: String, at: Vector3, size: float, i: int) -> void:
	var node: Node3D = Letters3D.sign(stage, letter_text(id), size)
	place.add_child(node)
	node.position = at
	var full := node.scale
	node.scale = full * 0.01
	create_tween().tween_property(node, "scale", full, 0.4).set_delay(0.07 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var button := _clear_button(at, Vector2(1.12, 1.08 if _kind() == "show" else 2.0) * size, Vector3(0.0, 0.0 if _kind() == "show" else -0.42, 0.0))
	button.pressed.connect(func() -> void: _pick(i))
	_picks.append({"id": id, "node": node, "button": button, "own": at})


func _clear_button(at: Vector3, metres: Vector2, off: Vector3 = Vector3.ZERO) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	var middle: Vector2 = stage.call("project", at + off)
	var metre: float = (stage.call("project", at + off + Vector3.RIGHT) as Vector2).x - middle.x
	button.size = metres * metre
	button.position = middle - button.size * 0.5
	_root.add_child(button)
	_root.move_child(button, _board.get_index())
	return button


func _pick(i: int) -> void:
	if _busy or _round_locked or _too_early():
		return
	var one := _picks[i]
	if not _answer(str(one["id"])):
		var no := create_tween()
		for a: float in [0.16, -0.13, 0.07, 0.0]:
			no.tween_property(one["node"], "rotation:z", a, 0.1)
		return
	_busy = true
	ListenManager.play_letter_sound(str(one["id"]))
	create_tween().tween_property(one["node"], "scale", (one["node"] as Node3D).scale * 1.16, 0.3).set_trans(Tween.TRANS_BACK)
	if _kind() == "card":
		_cheer(i)
	_glad(one["own"])
	await get_tree().create_timer(2.0).timeout
	if is_inside_tree():
		_finish_or_next()


## The body stands on the board; its dots lie below it and are set by a touch (or carried up).
func _unfinished(id: String) -> void:
	var parts: Dictionary = Letters3D.parts(letter_text(id))
	var whole: MeshInstance3D = Letters3D.letter(letter_text(id), Vector2(1.35, 1.15), Color("FFF9E6"))
	var body := MeshInstance3D.new()
	body.mesh = parts["body"]
	body.material_override = whole.material_override
	body.scale = whole.scale
	body.position = whole.position
	var on := Node3D.new()
	on.position = BOARD + Vector3(0.0, 0.0, 0.10)
	on.add_child(body)
	place.add_child(on)
	_things.append(on)
	var middle := Vector3.ZERO
	var dots := Node3D.new()
	for dot: Array in parts["dots"]:
		middle += dot[0]
	middle /= maxf(1.0, (parts["dots"] as Array).size())
	for dot: Array in parts["dots"]:
		var gem: Node3D = place.call("put", "dot_gem", ((dot[0] as Vector3) - middle) * whole.scale * Vector3(1.0, 1.0, 0.0), 1.0, 0.0, dots)
		gem.scale = Vector3.ONE * float(dot[1]) * whole.scale.x / 0.30
	whole.free()
	_dots_at = on.position + body.position + middle * body.scale + Vector3(0.0, 0.0, 0.04)
	dots.position = BOARD + Vector3(1.55, -0.55, 0.3)
	place.add_child(dots)
	_things.append(dots)
	var button := _clear_button(dots.position, Vector2(0.95, 0.85))
	button.name = "Dots"
	var from := dots.position
	button.gui_input.connect(func(event: InputEvent) -> void:
		if _busy:
			return
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
			dots.position = dots.position.lerp(stage.call("before", button.position + (event as InputEventMouseMotion).position, 8.0), 0.7)
		elif event is InputEventMouseButton and not (event as InputEventMouseButton).pressed:
			_set_dots(dots, from))
	_picks.append({"id": id, "node": dots, "button": button, "own": from})


func _set_dots(dots: Node3D, from: Vector3) -> void:
	var near: float = (stage.call("project", dots.position) as Vector2).distance_to(stage.call("project", _dots_at))
	if near > 190.0 and dots.position.distance_to(from) > 0.35:   # let go somewhere else: back, and once more
		note_slip("dots")
		create_tween().tween_property(dots, "position", from, 0.3).set_trans(Tween.TRANS_SINE)
		return
	_busy = true
	var go := create_tween()
	go.tween_property(dots, "position", _dots_at, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		if _answer(str(_current["correct"])):
			ListenManager.play_letter_sound(str(_current["correct"]))
			_glad(_dots_at))
	go.tween_interval(2.0)
	go.tween_callback(_finish_or_next)


# Joy ---------------------------------------------------------------------------

func _glad(at: Vector3) -> void:
	place.call("sparkle", at + Vector3(0.0, 0.2, 0.3), 24)
	stage.call("act", _hero, "Celebrate", 1.6)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	for i in 3:
		_cheer(i)
	var star: Node3D = place.call("put", "gold_star", BOARD + Vector3(-1.25 + 0.42 * (_round - 1), 1.05, 0.12), 0.01, 0.0, place)
	create_tween().tween_property(star, "scale", Vector3.ONE * 0.62, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _cheer(i: int) -> void:
	if i < _pupils.size():
		var life: Node3D = place.get("life")
		life.call("play", _pupils[i], "wave")
		_pupils[i]["wait"] = 1.8


func _finish_or_next() -> void:
	if _round < rounds_total:
		_round_done()
		return
	_doel.call("say", "bt_done", "", 3.4)
	stage.call("act", _hero, "Wave", 2.0)
	await get_tree().create_timer(3.4).timeout
	if is_inside_tree():
		_round_done()


func _clear() -> void:
	for one in _picks:
		(one["button"] as Button).queue_free()
		if is_instance_valid(one["node"]):
			(one["node"] as Node3D).queue_free()
	_picks.clear()
	for button in _buttons:
		button.queue_free()
	_buttons.clear()
	for thing in _things:
		if is_instance_valid(thing):
			thing.queue_free()
	_things.clear()


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta


func _draw_board(ci: Control, t: float) -> void:
	if _busy or _round_locked or _still < 3.4 or _kind() != "dot" or _picks.is_empty():
		return
	var from: Vector2 = stage.call("project", _picks[0]["own"])
	var f := fmod(t * 0.6, 1.0)
	HandArt.draw(ci, from.lerp(stage.call("project", _dots_at), smoothstep(0.1, 0.8, f)) + Vector2(8, 20), 1.0, 1.0 - smoothstep(0.85, 1.0, f), 0.0)


func _choice_control(letter_id: String) -> Control:
	for button in _buttons:
		if button.name == {"yes": "Yes", "no": "No"}.get(letter_id, ""):
			return button
	for one in _picks:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	out.append_array(_buttons)
	for one in _picks:
		out.append(one["button"])
	return out


func _mix_answers() -> int:
	return _mix_things(_picks, ["own"])
