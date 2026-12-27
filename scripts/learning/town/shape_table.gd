extends "res://scripts/learning/town/shape_game.gd"
## বইয়ের টেবিল - an exercise table of the Qaida, exactly as it is printed: the child goes through it box by box, from the right to the
## left, and for each box does what the book asks: whose shape is it, and where does it sit. The two questions take turns. A box that
## is known shines and says its name. One row is one round.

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


func _ready() -> void:
	game_title = "বইয়ের টেবিল"
	_rows = (Tables.TABLES[table] as Array).slice(from_row, from_row + many_rows)
	super._ready()
	rounds_total = _rows.size()


func _build_board() -> void:
	super._build_board()
	var wide: int = (_rows[0] as Array).size()
	_box = minf(100.0, 376.0 / _rows.size())
	for r in _rows.size():
		var row: Array[Tile] = []
		for c in wide:
			var cell := new_tile(_rows[r][c], Vector2(MID + ((wide - 1) * 0.5 - c) * (_box + 26.0), 292.0 + _box * 0.5 + r * (_box + 5.0)), _box)
			cell.still = true
			cell.modulate = Color(1, 1, 1, 0.55)
			row.append(cell)
		_cells.append(row)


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
	_place_asked = (_at + _round) % 2 == 0
	var item := _item()
	var letter := ListenManager.base_id(item)
	if _place_asked:
		_retask("এটা কোন ঘরে বসে?")
		for i in 3:
			var room := new_room(FORMS[i + 1], Vector2(MID + 230.0 - 230.0 * i, 720.0), Vector2(132, 150), false)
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
			var tile := new_tile(names[i], Vector2(MID + (i - (names.size() - 1) * 0.5) * 210.0, 790.0), 146.0, CHIP)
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
		mark(item, false, taken)
		tile.shake()
		_ask_again()
		if _round_misses >= 2:
			_give_hint()
		return
	mark(item, true)
	_busy = true
	_doel.call("hide_help")
	var cell: Tile = _cells[_round - 1][_at]
	cell.glow = 0.0
	cell.queue_redraw()
	cell.letter.add_theme_color_override("font_color", Color("0F7B3E"))
	cell.picture.modulate = Color(1.0, 0.94, 0.70)
	name_it(item)
	AudioManager.play_coin_sound()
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
