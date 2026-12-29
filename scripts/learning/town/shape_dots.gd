extends "res://scripts/learning/town/shape_game.gd"
## নুকতা দাও - letters whose bodies are alike in a room and differ by their dots only. The body stands there bare; Doel says the name,
## and the child gives it its dots. The dots are the answer to the name: this is the place where the ear and the eye meet.
## The bare bodies are letters of the font too, so nothing is drawn by hand.

## Letter -> [its bare body, dots, above (1) or below (-1)]
const DOTS := {"02_ba": ["ٮ", 1, -1], "03_ta": ["ٮ", 2, 1], "04_tha": ["ٮ", 3, 1], "05_jim": ["ح", 1, -1], "06_hha": ["ح", 0, 0], "07_kha": ["ح", 1, 1],
	"12_sin": ["س", 0, 0], "13_shin": ["س", 3, 1], "14_sad": ["ص", 0, 0], "15_dad": ["ص", 1, 1], "16_taa": ["ط", 0, 0], "17_zaa": ["ط", 1, 1],
	"18_ain": ["ع", 0, 0], "19_ghain": ["ع", 1, 1], "20_fa": ["ڡ", 1, 1], "21_qaf": ["ٯ", 2, 1], "25_nun": ["ٮ", 1, 1], "28_ya": ["ٮ", 2, -1],
	"08_dal": ["د", 0, 0], "09_dhal": ["د", 1, 1], "10_ra": ["ر", 0, 0], "11_zay": ["ر", 1, 1]}

var _face: Tile
var _chips: Array[Tile] = []
var _plan: Array[String] = []


## The dots of a letter, large, with the line of its body as a faint stroke: so above and below can be told apart.
class Dots extends Control:
	var many: int = 1
	var side: int = 1
	func _draw() -> void:
		var c := size * 0.5
		draw_line(c + Vector2(-size.x * 0.26, 0), c + Vector2(size.x * 0.26, 0), Color(0.08, 0.33, 0.18, 0.22), 14.0, true)
		if many == 0:
			return
		var r := size.x * 0.085
		var y := c.y - side * size.y * 0.17
		var at: Array = {1: [Vector2.ZERO], 2: [Vector2(-1.15, 0), Vector2(1.15, 0)], 3: [Vector2(-1.15, 0), Vector2(1.15, 0), Vector2(0, -1.75 * side)]}[many]
		for one: Vector2 in at:
			var p := Vector2(c.x, y) + one * r
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r * 1.12), p + Vector2(r * 1.12, 0), p + Vector2(0, r * 1.12), p + Vector2(-r * 1.12, 0)]), Color("14532D"))


func _ready() -> void:
	game_title = "নুকতা দাও"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	rounds_total = clampi(letters.size() * 2, 4, 6)
	# (Every letter comes, and not twice the same one after the other.)
	_plan.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	var row: Array[String] = []
	while row.size() < rounds_total and not _plan.is_empty():
		var i := 0
		while i < _plan.size() - 1 and (row.size() % letters.size() != letters.find(ListenManager.base_id(_plan[i]))):
			i += 1
		row.append(_plan.pop_at(i))
	# (Letters that only have a face at the end come twice.)
	while row.size() < mini(rounds_total, 4) and not row.is_empty():
		row.append(row[row.size() % (letters.size() if letters.size() < row.size() else row.size())])
	rounds_total = mini(rounds_total, row.size())
	_plan = row


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": letters}


func bare(item: String) -> String:
	return bare_of(item)


static func bare_of(item: String) -> String:
	var body: String = DOTS[ListenManager.base_id(item)][0]
	match ListenManager.form_of(item):
		"initial":
			return body + "ـ"
		"medial":
			return "ـ" + body + "ـ"
		"final":
			return "ـ" + (body if not ListenManager.base_id(item) in ["25_nun", "28_ya"] else {"25_nun": "ں", "28_ya": "ى"}[ListenManager.base_id(item)])
	return body


func _start_round(question: Dictionary) -> void:
	clear(_chips)
	if is_instance_valid(_face):
		_face.queue_free()
	_busy = false
	_retask("নাম শুনে নুকতা দাও")
	var item := str(question["correct"])
	_face = new_tile("", Vector2(MID, 430), 290.0)
	_face.still = true
	_face.letter = make_letter(bare(item), _face.size * 0.5, _face.size * Vector2(0.62, 0.42), Kit.INK)
	_face.add_child(_face.letter)
	# Two letters of the level can have the same dots (ذ and ز): such dots lie there once, and they are those of the letter that is called.
	var kinds: Array[String] = [ListenManager.base_id(item)]
	for one in letters:
		if not kinds.any(func(k: String) -> bool: return DOTS[k].slice(1) == DOTS[one].slice(1)):
			kinds.append(one)
	kinds.shuffle()
	var big := 206.0 if kinds.size() > 3 else 232.0
	for i in kinds.size():
		var chip := new_tile("", Vector2(MID + (i - (kinds.size() - 1) * 0.5) * (big + 56.0), 744.0), big, CHIP)
		chip.set_meta("letter", kinds[i])
		chip.carries = true
		var dots := Dots.new()
		dots.size = chip.size
		dots.many = DOTS[kinds[i]][1]
		dots.side = DOTS[kinds[i]][2]
		dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(dots)
		if dots.many == 0:
			var none := Kit.label("নেই", 34, Kit.GREEN)
			none.position = Vector2(0, chip.size.y * 0.52)
			none.size = Vector2(chip.size.x, 46)
			chip.add_child(none)
		chip.pressed.connect(_give.bind(chip))
		chip.dropped.connect(func(at: Vector2) -> void:
			if at.distance_to(_face.middle()) < 210.0:
				_give(chip)
			else:
				chip.go_home())
		_chips.append(chip)


func _ask_again() -> void:
	ask("sh_dots", str(_current.get("correct", "")), 2.4)


func _give(chip: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var letter := str(chip.get_meta("letter"))
	if letter != ListenManager.base_id(item):
		# What these dots would make is seen for a moment, and says its own name.
		mark(item, false, ListenManager.form_item(letter, ListenManager.form_of(item)) if ListenManager.form_of(item) != "isolated" else letter)
		_busy = true
		chip.go_home()
		chip.shake()
		var was := bare(item)
		_set_face(letter_text(ListenManager.form_item(letter, ListenManager.form_of(item))), Color("B45309"))
		name_it(letter)
		var back := create_tween()
		back.tween_interval(1.5)
		back.tween_callback(func() -> void:
			_set_face(was, Kit.INK)
			_busy = false
			_ask_again()
			if _round_misses >= help_after():
				_give_hint())
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	var go := create_tween()
	go.tween_property(chip, "position", _face.middle() - chip.size * 0.5, 0.24)
	go.parallel().tween_property(chip, "scale", Vector2.ONE * 0.5, 0.24)
	go.tween_callback(func() -> void:
		chip.visible = false
		_set_face(letter_text(item), Color("14532D"))
		_face.hop()
		name_it(item)
		joy(_face.middle()))
	go.tween_interval(1.9)
	go.tween_callback(_round_done)


func _set_face(text: String, color: Color) -> void:
	_face.letter.queue_free()
	_face.letter = make_letter(text, _face.size * 0.5, _face.size * Vector2(0.62, 0.50), color)
	_face.add_child(_face.letter)


func _choice_control(item: String) -> Control:
	for chip in _chips:
		if str(chip.get_meta("letter")) == ListenManager.base_id(item):
			return chip
	return null


func right_move() -> Array:
	var chip := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["drag", chip.middle(), _face.middle()] if chip and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
