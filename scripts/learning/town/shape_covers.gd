extends "res://scripts/learning/town/shape_leaves.gd"
## হারানো মলাট (2.6) - covers hang and lie about the binder's place: on the line, on the shelf, on the boxes. The child is told a letter and its
## room, and looks for that cover among its brothers. A cover comes near when it is touched, so its letter is always large.

const Table = preload("res://scripts/learning/town/shape_table.gd")
const COVER := Vector2(150, 191)
const HANGS := [[Vector2(380, 372), 0.05], [Vector2(590, 384), -0.04], [Vector2(800, 390), 0.03], [Vector2(1010, 384), -0.05], [Vector2(1220, 372), 0.04], [Vector2(485, 574), -0.08], [Vector2(1115, 574), 0.08]]


func _ready() -> void:
	game_title = "হারানো মলাট"
	super._ready()
	_asked.clear()
	for letter in letters:
		var forms := ListenManager.real_forms(letter)
		_asked.append(ListenManager.form_item(letter, forms[_asked.size() % forms.size()]))
	_asked.shuffle()
	_asked = _asked.slice(0, 8)
	rounds_total = _asked.size()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	var line := Control.new()              # the line the covers hang on
	line.size = BASE_SIZE
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.draw.connect(func() -> void:
		var points := PackedVector2Array()
		for i in 41:
			var x := lerpf(-60.0, 1660.0, i / 40.0)
			points.append(Vector2(x, 262.0 + 34.0 * sin(PI * i / 40.0)))
		var low := PackedVector2Array()        # (and a lower one for two more)
		for i in 21:
			low.append(Vector2(lerpf(300.0, 1300.0, i / 20.0), 472.0 + 10.0 * sin(PI * i / 20.0)))
		for one: PackedVector2Array in [points, low]:
			line.draw_polyline(one, Color("6B3D1D"), 9.0, true)
			line.draw_polyline(one, Color("D9A760"), 4.0, true))
	board.add_child(line)
	add_picture(BOOK, BOOK_SMALL)
	for i in 8:
		var slot := new_tile("", Vector2(BOOK_SMALL.get_center().x + (3.5 - i) * 73.0, BOOK_SMALL.get_center().y - 4.0), 70.0, CHIP)
		slot.still = true
		slot.modulate.a = 0.7
		_slots.append(slot)


func _start_round(question: Dictionary) -> void:
	_busy = true
	clear(_leaves)
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	_retask({"initial": "শুরুর মলাটটা খোঁজো", "medial": "মাঝের মলাটটা খোঁজো", "final": "শেষের মলাটটা খোঁজো"}.get(form, "মলাটটা খোঁজো"))
	var items: Array[String] = [item]
	for family: Array in Table.FAMILIES:
		if family.has(letter):
			for other: String in family:
				if other != letter and letters.has(other) and ListenManager.real_forms(other).has(form) and items.size() < 3:
					items.append(ListenManager.form_item(other, form))
	for f in ListenManager.real_forms(letter):
		if f != form and items.size() < 5:
			items.append(ListenManager.form_item(letter, f))
	while items.size() < 5:
		var one := ListenManager.form_item(letters.pick_random(), form)
		if not items.has(one):
			items.append(one)
	items.shuffle()
	var spots := HANGS.duplicate()
	spots.shuffle()
	for i in items.size():
		var leaf := Tile.new().setup(Table.COVERS[(i + _round) % 4], COVER)
		leaf.put(spots[i][0])
		leaf.item = items[i]
		leaf.letter = make_letter(letter_text(items[i]), COVER * Vector2(0.455, 0.555), COVER * Vector2(0.58, 0.44), Kit.INK)
		leaf.add_child(leaf.letter)
		var peg := Control.new()           # a wooden peg holds it on the line
		peg.position = Vector2(COVER.x * 0.5, -4.0)
		peg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peg.draw.connect(func() -> void:
			for half: Array in [[-13.0, Color("C98A4B")], [1.0, Color("E3AE6E")]]:
				peg.draw_rect(Rect2(half[0], -26.0, 12.0, 58.0), half[1])
				peg.draw_rect(Rect2(half[0], -26.0, 12.0, 58.0), Color("7A4A22"), false, 2.0)
			peg.draw_rect(Rect2(-15.0, -2.0, 30.0, 7.0), Color("8E99A6")))
		leaf.add_child(peg)
		leaf.set_meta("lean", spots[i][1])
		leaf.set_meta("beat", i * 1.7)
		leaf.pressed.connect(_on_leaf.bind(leaf))
		board.add_child(leaf)
		_leaves.append(leaf)
		leaf.scale = Vector2.ONE * 0.1
		create_tween().tween_property(leaf, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var ready_ := create_tween()
	ready_.tween_interval(0.6)
	ready_.tween_callback(func() -> void:
		_busy = false
		_round_started = _clock)


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	if _round == 1 and not _round_missed and _got.is_empty() and _clock - _round_started < 1.0:
		_doel.call("say", "sh_covers", "", 3.0)
		_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(item)], "", 2.4)
		name_it(item)
		return
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.6)
