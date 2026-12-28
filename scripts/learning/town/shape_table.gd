extends "res://scripts/learning/town/shape_game.gd"
## বইয়ের টেবিল - an exercise table of the Qaida, exactly as it is printed: the child goes through it box by box, from the right to the
## left, and for each box does what the book asks: whose shape is it, and where does it sit. The two questions take turns. A box that
## is known shines and says its name. One row is one round.
## The book has every shape twice, in two tables: what was asked in the first (whose, or where), the second does not ask again, it asks
## the other. So every shape is known both ways. In the great table of page 14 the side that is known less is asked.
## In the market and the library the table is a bookcase: every box is a book that stands crooked until it is known.

const Tables = preload("res://scripts/learning/town/qaida_tables.gd")

## Told by the level: which table, and which of its rows (first, how many).
var table: String = "9.1"
var from_row: int = 0
var many_rows: int = 4

var _rows: Array = []
var _cells: Array = []                 # rows of Tiles
var _choices: Array[Tile] = []
var _at := 0
var _place_asked := false
var _box := 112.0
var _shelf := false
var _big: Tile                         # the book that is asked for, large beside the answers
const CASE := preload("res://assets/premium/ui/play/T_TownCase.webp")
const PLANK := preload("res://assets/premium/ui/play/T_TownPlank.webp")
const COVERS := [preload("res://assets/premium/ui/play/T_TownCoverA.webp"), preload("res://assets/premium/ui/play/T_TownCoverB.webp"), preload("res://assets/premium/ui/play/T_TownCoverC.webp"), preload("res://assets/premium/ui/play/T_TownCoverD.webp")]


func _ready() -> void:
	game_title = "বইয়ের টেবিল"
	_rows = (Tables.TABLES[table] as Array).slice(from_row, from_row + many_rows)
	super._ready()
	rounds_total = _rows.size()


func _under_head() -> bool:
	return area in ["market", "library"]


func _build_board() -> void:
	var wide: int = (_rows[0] as Array).size()
	_shelf = area in ["market", "library"]
	if _shelf:
		_build_case(wide)
		return
	super._build_board()
	_box = minf(100.0, 376.0 / _rows.size())
	for r in _rows.size():
		var row: Array[Tile] = []
		for c in wide:
			var cell := new_tile(_rows[r][c], Vector2(MID + ((wide - 1) * 0.5 - c) * (_box + 26.0), 292.0 + _box * 0.5 + r * (_box + 5.0)), _box)
			cell.still = true
			cell.modulate = Color(1, 1, 1, 0.55)
			row.append(cell)
		_cells.append(row)


## Four (or five) shelves; the books stand on them from the right to the left.
func _build_case(wide: int) -> void:
	add_picture(CASE, Rect2(290, 214, 1080, 452))
	var tall := 384.0 / _rows.size()
	for r in _rows.size():
		var row: Array[Tile] = []
		var foot := 252.0 + tall * (r + 1)
		for c in wide:
			var book := Tile.new().setup(COVERS[(r + c * 2) % 4], Vector2(minf(124.0, 900.0 / wide), tall * 0.90))
			book.position = Vector2(MID + ((wide - 1) * 0.5 - c) * minf(152.0, 990.0 / wide) - book.size.x * 0.5, foot - book.size.y)
			book.home = book.position
			_on_cover(book, _rows[r][c])
			book.still = true
			book.modulate = Color(0.80, 0.78, 0.76, 0.92)
			book.rotation = 0.10 if (r + c) % 2 == 0 else -0.09
			board.add_child(book)
			row.append(book)
		add_picture(PLANK, Rect2(322, foot - 4.0, 1016, 22))
		_cells.append(row)


func _on_cover(book: Tile, item: String, color: Color = Kit.INK) -> void:
	book.item = item
	book.letter = make_letter(letter_text(item), book.size * Vector2(0.455, 0.555), book.size * Vector2(0.62, 0.52), color)
	book.add_child(book.letter)


## Whether the box at row r, column c of a table is asked for its place (else for its letter).
static func place_asked(of: String, r: int, c: int) -> bool:
	if of.ends_with(".2"):
		var first: Array = Tables.TABLES[of.trim_suffix("2") + "1"]
		for one in first.size():
			var at: int = (first[one] as Array).find(Tables.TABLES[of][r][c])
			if at >= 0:
				return (at + one + 1) % 2 != 0
	return (c + r + 1) % 2 == 0


func _asks_place(item: String) -> bool:
	if table == "14":
		var side := Mastery.weaker_side(item)
		if not side.is_empty():
			return side == "place"
	return place_asked(table, from_row + _round - 1, _at)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _rows[_round - 1][0], "choices": []}


func _start_round(_question: Dictionary) -> void:
	_at = 0
	_next_cell()


func _item() -> String:
	return str(_rows[_round - 1][_at])


func _next_cell() -> void:
	clear(_choices)
	_busy = false
	_round_missed = false
	_round_hinted = false
	_round_misses = 0
	_round_started = _clock
	_current["correct"] = _item()
	var cell: Tile = _cells[_round - 1][_at]
	cell.modulate = Color.WHITE
	cell.move_to_front()
	cell.scale = Vector2.ONE * 1.16
	cell.glow = 1.0
	cell.queue_redraw()
	var item := _item()
	_place_asked = _asks_place(item)
	if _shelf:
		cell.rotation = 0.0
		if is_instance_valid(_big):
			_big.queue_free()
		_big = Tile.new().setup(cell.picture.texture, Vector2(158, 202))
		_big.put(Vector2(470, 778))
		_big.still = true
		_big.letter = make_letter(letter_text(item), _big.size * Vector2(0.455, 0.555), _big.size * Vector2(0.60, 0.44), Kit.INK)
		_big.add_child(_big.letter)
		board.add_child(_big)
		# It comes forward out of its place on the shelf.
		_big.position = cell.middle() - _big.size * 0.5
		_big.scale = Vector2.ONE * 0.5
		var out := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		out.tween_property(_big, "position", _big.home, 0.4)
		out.tween_property(_big, "scale", Vector2.ONE, 0.4)
	var letter := ListenManager.base_id(item)
	if _place_asked:
		_retask("এটা কোন ঘরে বসে?")
		for i in 3:
			var room := new_room(FORMS[i + 1], Vector2(MID + 230.0 - 230.0 * i + (110.0 if _shelf else 0.0), 700.0 if _shelf else 720.0), Vector2(132, 150), false)
			var word := Kit.label(ROOM_NAMES[FORMS[i + 1]], 27, Kit.GREEN)
			word.position = Vector2(3, 62)
			word.size = Vector2(126, 44)
			room.add_child(word)
			room.pressed.connect(_pick.bind(FORMS[i + 1] == _form(item), room, ListenManager.form_item(letter, FORMS[i + 1])))
			room.item = FORMS[i + 1]
			_choices.append(room)
	else:
		_retask("এটা কোন হরফ?")
		var names: Array[String] = [letter]
		for other in _twins(letter):
			if names.size() < 3:
				names.append(other)
		names.shuffle()
		for i in names.size():
			var tile := new_tile(names[i], Vector2(MID + (i - (names.size() - 1) * 0.5) * 210.0 + (110.0 if _shelf else 0.0), 776.0 if _shelf else 790.0), 146.0, CHIP)
			tile.pressed.connect(_pick.bind(names[i] == letter, tile, names[i]))
			_choices.append(tile)


## (The shapes of hamza have rooms with a seat: "final_waw".)
func _form(item: String) -> String:
	return ListenManager.form_of(item).get_slice("_", 0)


## Letters that are easily taken for this one come first.
func _twins(letter: String) -> Array[String]:
	var out: Array[String] = []
	for family: Array in FAMILIES:
		if family.has(letter):
			for other: String in family:
				if other != letter:
					out.append(other)
	out.shuffle()
	var more := letters.filter(func(l: String) -> bool: return l != letter and not out.has(l))
	more.shuffle()
	out.append_array(more)
	return out


const FAMILIES := [["02_ba", "03_ta", "04_tha", "25_nun", "28_ya"], ["05_jim", "06_hha", "07_kha"], ["12_sin", "13_shin"], ["14_sad", "15_dad"], ["16_taa", "17_zaa"], ["18_ain", "19_ghain"], ["20_fa", "21_qaf"], ["22_kaf", "23_lam"], ["24_mim", "27_ha"]]


func _ask_again() -> void:
	if _at == 0 and _round == 1 and not _round_missed:
		ask("sh_table", "", 3.2)
	elif _round_missed:
		ask("sh_look_arm" if _place_asked else "sh_look_dots", "", 2.6)


func _pick(right: bool, tile: Tile, taken: String) -> void:
	if _busy or _round_locked:
		return
	var item := _item()
	if not right:
		mark(item, false, taken, "place" if _place_asked else "name")
		tile.shake()
		_ask_again()
		if _round_misses >= 2:
			_give_hint()
		return
	mark(item, true, "", "place" if _place_asked else "name")
	_busy = true
	_doel.call("hide_help")
	var cell: Tile = _cells[_round - 1][_at]
	cell.glow = 0.0
	cell.queue_redraw()
	cell.letter.add_theme_color_override("font_color", Color("0F7B3E"))
	if not _shelf:
		cell.picture.modulate = Color(1.0, 0.94, 0.70)
	name_it(item)
	AudioManager.play_coin_sound()
	if is_instance_valid(_big):            # (and goes back to it, straight now)
		var home := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		home.tween_property(_big, "position", cell.middle() - _big.size * 0.5, 0.45).set_delay(0.3)
		home.tween_property(_big, "scale", Vector2.ONE * 0.5, 0.45).set_delay(0.3)
		home.tween_property(_big, "modulate:a", 0.0, 0.15).set_delay(0.7)
	var on := create_tween()
	on.tween_property(cell, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	on.tween_interval(0.75)
	on.tween_callback(func() -> void:
		_at += 1
		if _at < (_rows[_round - 1] as Array).size():
			_next_cell()
			return
		_round_locked = true
		clear(_choices)
		if is_instance_valid(_big):
			_big.queue_free()
		joy(Vector2(MID, 420))
		var row := create_tween()
		for one: Tile in _cells[_round - 1]:
			row.tween_callback(one.hop)
			row.tween_interval(0.10)
		row.tween_interval(1.0)
		row.tween_callback(_round_done))


func _choice_control(_letter: String) -> Control:
	for tile in _choices:
		if tile.item == (_form(_item()) if _place_asked else ListenManager.base_id(_item())):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _choices.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control("") as Tile).middle(), Vector2.ZERO]
