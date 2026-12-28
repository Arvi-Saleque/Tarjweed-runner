extends "res://scripts/learning/town/shape_rings.gd"
## পাঠাগারের বড় ঘড়ি (2.20) - the old clock stands still. Eight plates with faces lie round it; Doel asks for one, the child turns the hand to it (or touches the plate) and
## presses the green button. With every right one the clock wakes a little more; at the end its drawer opens with two lost leaves in it. Nothing runs down, there is no hurry.

const CLOCK := preload("res://assets/premium/ui/play/T_TownClock.webp")
const HAND_ := preload("res://assets/premium/ui/play/T_TownClockhand.webp")
const COG_ := preload("res://assets/premium/ui/play/T_TownCog.webp")
const KITAB := preload("res://assets/premium/ui/rewards/R_town_kitab.png")
const LEAF := preload("res://assets/premium/ui/rewards/R_page.png")
const FACE_AT := Vector2(830, 538)
const RING := 164.0

var _hand: TextureRect
var _cogs: Array[TextureRect] = []
var _rush := 0.0                       # after a right answer the wheels run fast for a moment


func _ready() -> void:
	super._ready()
	game_title = "পাঠাগারের বড় ঘড়ি"
	first_line = "sh_clock"
	# The faces that are known least, of all letters.
	_plan.clear()
	var items: Array[String] = []
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			if letter != "29_hamza":           # (its seats have no place of their own to ask for)
				items.append(ListenManager.form_item(letter, form))
	items.shuffle()
	items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	for i in rounds:
		_plan.append(["room", items[i % items.size()]])


func _build_board() -> void:
	for one: Array in [[Vector2(470, 380), 150.0], [Vector2(420, 510), 110.0], [Vector2(1190, 390), 150.0], [Vector2(1240, 520), 110.0], [Vector2(480, 640), 130.0], [Vector2(1180, 650), 130.0]]:
		var cog := add_picture(COG_, Rect2((one[0] as Vector2) - Vector2.ONE * float(one[1]) * 0.64, Vector2.ONE * float(one[1]) * 1.28))
		cog.pivot_offset = cog.size * 0.5
		cog.modulate = Color(0.62, 0.56, 0.50)
		_cogs.append(cog)
	add_picture(CLOCK, Rect2(FACE_AT.x - 306.5, FACE_AT.y - 322.5, 613, 668))
	var hold_ := Control.new()
	hold_.position = FACE_AT - Vector2(236, 236)
	hold_.size = Vector2(472, 472)
	hold_.gui_input.connect(_on_dial.bind(hold_))
	board.add_child(hold_)
	_hand = add_picture(HAND_, Rect2(FACE_AT.x - 21.5, FACE_AT.y - 131.0, 43, 156))
	_hand.pivot_offset = Vector2(21.5, 131.0)
	_dial = _hand
	_over = Control.new()
	board.add_child(_over)
	_ok = Kit.RoundButton.new().setup("green", 140.0, "s_check", 0.62)
	_ok.name = "Ok"
	_ok.position = Vector2(1250, 730)
	_ok.pressed.connect(_press_ok)
	board.add_child(_ok)


func _start_round(question: Dictionary) -> void:
	clear(_answers)
	_busy = false
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	_retask({"initial": "কাঁটা শুরুর চেহারায় নাও", "medial": "কাঁটা মাঝের চেহারায় নাও", "final": "কাঁটা শেষের চেহারায় নাও"}[form])
	var items: Array[String] = [item]
	for f in ListenManager.real_forms(letter):
		if f != form:
			items.append(ListenManager.form_item(letter, f))
	for other in brothers(letter):
		if items.size() < 5 and ListenManager.real_forms(other).has(form):
			items.append(ListenManager.form_item(other, form))
	var more := letters.filter(func(l: String) -> bool: return not items.any(func(it: String) -> bool: return ListenManager.base_id(it) == l) and l != "29_hamza")
	more.shuffle()
	for other: String in more:
		if items.size() < 8:
			items.append(ListenManager.form_item(other, ListenManager.real_forms(other).pick_random()))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], FACE_AT + Vector2.from_angle(-PI * 0.5 + TAU * i / 8.0) * RING, 106.0, PLATE)
		tile.letter.queue_free()
		tile.letter = make_letter(letter_text(items[i]), tile.size * 0.5, tile.size * Vector2(0.62, 0.52), Kit.INK)
		tile.add_child(tile.letter)
		tile.pressed.connect(_bring.bind(i))
		tile.gui_input.connect(_on_dial.bind(tile))
		_answers.append(tile)
	if _top() == items.find(item):
		_go_to(_turn + TAU * 3.0 / 8.0, 0.4)
	_hand.move_to_front()
	_ask_again()


func _ask_again() -> void:
	var item := str(_current["correct"])
	if _round == 1 and not _round_missed and _clock - _round_started < 1.0:
		_doel.call("say", first_line, "", 3.6)
		_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(item)], "", 2.4)
		name_it(item)
		return
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.6)


func _angle(i: int) -> float:              # (how the hand stands to plate i)
	return -PI * 0.5 + _turn - TAU * i / 8.0


func _hang() -> void:
	_hand.rotation = _turn
	for i in _answers.size():
		if is_instance_valid(_answers[i]):
			_answers[i].glow = 0.8 if i == _top() and not _round_locked else 0.0
			_answers[i].queue_redraw()


func _top() -> int:
	return posmod(roundi(_turn / (TAU / 8.0)), 8)


func _on_dial(event: InputEvent, on: Control) -> void:
	if event is InputEventMouse and not (event is InputEventMouseButton):
		pass
	super(event, on)


func _dial_middle() -> Vector2:
	return FACE_AT


func _grow(_i: int, from: Vector2) -> void:
	AudioManager.play_impact()
	joy(from)
	var plate := send(str(_current["correct"]), from, FACE_AT, 1.0)
	create_tween().tween_property(plate, "modulate:a", 0.0, 0.4).set_delay(1.1)
	_middle = null
	_rush = 1.0
	var cog := _cogs[mini(_built, _cogs.size()) - 1]      # the wheel that wakes now jumps
	cog.scale = Vector2.ONE * 1.45
	create_tween().tween_property(cog, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	place.sparkle(Vector3(0.3, 2.7, -2.0), 14)
	create_tween().tween_property(self, "_turn", _turn + TAU, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_doel.call("say", "sh_clock_done", "", 3.0)
		for k in 2:
			var leaf := add_picture(LEAF, Rect2(765, 770, 130, 130))
			leaf.pivot_offset = Vector2(65, 65)
			leaf.scale = Vector2.ONE * 0.3
			var up := create_tween().set_parallel()
			up.tween_property(leaf, "position", Vector2(600.0 + 330.0 * k, 560), 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			up.tween_property(leaf, "scale", Vector2.ONE * 1.5, 0.8)
			var into := create_tween()             # and both go into the book that waits for them
			into.tween_interval(1.7 + 0.35 * k)
			into.tween_property(leaf, "position", FACE_AT - Vector2(65, 65), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
			into.parallel().tween_property(leaf, "scale", Vector2.ONE * 0.5, 0.5)
			into.parallel().tween_property(leaf, "rotation", 0.0, 0.5)
			into.tween_callback(leaf.hide)
		var book := add_picture(KITAB, Rect2(FACE_AT - Vector2(150, 150), Vector2(300, 300)))
		book.pivot_offset = Vector2(150, 150)
		book.scale = Vector2.ZERO
		board.move_child(book, _hand.get_index() + 1)
		var come := create_tween()
		come.tween_interval(1.0)
		come.tween_property(book, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for k in 2:
			come.tween_interval(0.62 if k == 0 else 0.10)
			come.tween_callback(AudioManager.play_impact)
			come.tween_property(book, "scale", Vector2(1.14, 0.92), 0.10)
			come.tween_property(book, "scale", Vector2.ONE, 0.16)
		come.tween_callback(joy.bind(FACE_AT)))
	return 4.6


func _process(delta: float) -> void:
	super(delta)
	_rush = maxf(0.0, _rush - delta * 0.55)
	for k in _cogs.size():                   # one wheel more turns with every right answer
		if k < _built:
			_cogs[k].rotation += delta * (1.2 if k % 2 == 0 else -1.6) * (1.0 + 5.0 * _rush)
			_cogs[k].modulate = _cogs[k].modulate.lerp(Color.WHITE, 1.0 - exp(-3.0 * delta))
