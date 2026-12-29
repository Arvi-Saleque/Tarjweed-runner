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
## In the garden the table is a wall of the fountain: under every row that is known water runs. In the workshop it is the drawing of a
## machine: every row that is known adds a part.
var _wall: Control
var _known: Array[float] = []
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
	if area in ["garden", "workshop", "hidden"]:
		_wall = Control.new()
		_wall.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_wall.draw.connect({"garden": _draw_wall, "workshop": _draw_blueprint, "hidden": _draw_sheet}[area])
		board.add_child(_wall)
	else:
		super._build_board()
	_box = minf(100.0, 376.0 / _rows.size())
	var gap := Vector2(26, 5)
	var top := 292.0
	if _wall == null and _rows.size() <= 2:   # few rows: they are large, and stand in the middle of the room over the answers
		_box = 140.0
		gap = Vector2(12, 24)
		top = 502.0 - (_rows.size() * (_box + gap.y) - gap.y) * 0.5
	for r in _rows.size():
		var row: Array[Tile] = []
		for c in wide:
			var cell := new_tile(_rows[r][c], Vector2(MID + ((wide - 1) * 0.5 - c) * (_box + gap.x), top + _box * 0.5 + r * (_box + gap.y)), _box)
			if _box > 100.0:
				cell.letter.queue_free()
				cell.letter = make_letter(letter_text(_rows[r][c]), cell.size * 0.5, cell.size * Vector2(0.74, 0.66), Kit.INK)
				cell.add_child(cell.letter)
			cell.still = true
			cell.modulate = Color(1, 1, 1, 0.55 if _wall == null else 0.80)
			row.append(cell)
		_cells.append(row)


func _row_y(r: int) -> float:
	return 292.0 + _box + r * (_box + 5.0) + 2.5


func _draw_wall() -> void:
	var at := BOOK_AT
	_wall.draw_style_box(KidUI.make_style(Color("0F7F7C"), Color("F2C14E"), 10, 30, 0), at)
	_wall.draw_style_box(KidUI.make_style(Color("15938D"), Color("E9F6EE"), 5, 22, 0), at.grow(-20.0))
	for i in 9:                            # little stars of the glaze along both rims
		for y: float in [at.position.y + 34.0, at.end.y - 34.0]:
			_wall.draw_colored_polygon(_star(Vector2(at.position.x + 95.0 + 125.0 * i, y), 11.0), Color("BFE9DC"))
	for r in _rows.size():
		var y := _row_y(r)
		var from := Vector2(at.end.x - 60.0, y)
		_wall.draw_line(from, Vector2(at.position.x + 60.0, y), Color("0A5450"), 13.0, true)
		var f: float = _known[r] if r < _known.size() else 0.0
		if f > 0.0:
			var to := from.lerp(Vector2(at.position.x + 60.0, y), f)
			_wall.draw_line(from, to, Color("5CC3E0"), 10.0, true)
			for k in 14:
				var g := fmod(k / 14.0 + _clock * 0.12, 1.0)
				if g < f:
					_wall.draw_circle(from.lerp(Vector2(at.position.x + 60.0, y), g), 3.6, Color(1, 1, 1, 0.9), true, -1.0, true)
			for k in 5:                    # it leaps out at the end
				var g := fmod(k / 5.0 + _clock * 0.9, 1.0) * f
				_wall.draw_circle(Vector2(at.position.x + 60.0 - 44.0 * g, y - 60.0 * g * (1.0 - g) + 26.0 * g * g), 5.0, Color("BDEBF7"), true, -1.0, true)


## A sheet from the archive: its painted border is faded, and with every row that is known a part of it has its colours again.
func _draw_sheet() -> void:
	var at := BOOK_AT
	_wall.draw_style_box(KidUI.make_style(Color("C9A66B"), Color("8A6234"), 6, 14, 0), at)
	_wall.draw_style_box(KidUI.make_style(Color("F3E3BC"), Color("D8BC82"), 3, 8, 0), at.grow(-12.0))
	for k in 30:                           # age spots
		_wall.draw_circle(at.position + Vector2(40.0 + fmod(k * 397.0, at.size.x - 80.0), 40.0 + fmod(k * 211.0, at.size.y - 80.0)), 5.0 + fmod(k * 7.0, 22.0), Color(0.72, 0.52, 0.28, 0.06), true, -1.0, true)
	var faded := Color(0.62, 0.50, 0.34, 0.30)
	for r in _rows.size():
		var f: float = _known[r] if r < _known.size() else 0.0
		var y := 292.0 + _box * 0.5 + r * (_box + 5.0)
		for side: float in [1.0, -1.0]:
			var c := Vector2(at.get_center().x + side * (at.size.x * 0.5 - 92.0), y)
			_wall.draw_colored_polygon(_star(c, 40.0), faded.lerp(Color("1F6F8F"), f))
			_wall.draw_colored_polygon(_star(c, 28.0), Color(0.95, 0.89, 0.74).lerp(Color("F2C14E"), f))
			_wall.draw_colored_polygon(_star(c, 15.0), faded.lerp(Color("B4442E"), f))
			for k in 2:                    # a leaf above and below, joined by a stem
				var way := -1.0 if k == 0 else 1.0
				_wall.draw_line(c + Vector2(0, 40.0 * way), c + Vector2(0, (_box * 0.5 + 3.0) * way), faded.lerp(Color("2F7A46"), f), 4.0, true)
				_wall.draw_circle(c + Vector2(17.0 * side * way, 43.0 * way), 6.0, faded.lerp(Color("2F7A46"), f), true, -1.0, true)
		_wall.draw_line(Vector2(at.position.x + 150.0, y + _box * 0.5 + 2.5), Vector2(at.end.x - 150.0, y + _box * 0.5 + 2.5), faded.lerp(Color("C99A3A"), f), 2.0, true)
	var whole := float(_known.size()) / _rows.size()
	for i in 17:                           # the line of little stars along the foot
		_wall.draw_colored_polygon(_star(Vector2(at.position.x + 72.0 + 65.4 * i, at.end.y - 26.0), 9.0), faded.lerp(Color("1F6F8F") if i % 2 else Color("C99A3A"), whole))


static func _star(c: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in 16:
		out.append(c + Vector2.from_angle(TAU * k / 16.0) * (r if k % 2 == 0 else r * 0.62))
	return out


func _draw_blueprint() -> void:
	var at := BOOK_AT
	_wall.draw_style_box(KidUI.make_style(Color("24508C"), Color("C98A4B"), 12, 18, 0), at)
	for i in range(1, 24):
		_wall.draw_line(Vector2(at.position.x + 50.0 * i, at.position.y + 12.0), Vector2(at.position.x + 50.0 * i, at.end.y - 12.0), Color(1, 1, 1, 0.09), 2.0)
	for i in range(1, 13):
		_wall.draw_line(Vector2(at.position.x + 12.0, at.position.y + 50.0 * i), Vector2(at.end.x - 12.0, at.position.y + 50.0 * i), Color(1, 1, 1, 0.09), 2.0)
	# The machine of the next games, drawn on both sides of the table: gears, pipe, lamp, stars.
	var left := at.position.x + 92.0
	var right := at.end.x - 92.0
	for r in _rows.size():
		var f: float = _known[r] if r < _known.size() else 0.0
		var ink := Color(1, 1, 1, 0.22).lerp(Color("FFE08A"), f)
		var y := 292.0 + _box * 0.5 + r * (_box + 5.0)
		var turn := _clock * 1.2 * f
		for x: float in [left, right]:
			match r % 4:
				0:
					_wall.draw_arc(Vector2(x, y), 26.0, 0.0, TAU, 32, ink, 4.0, true)
					for k in 8:
						var d := Vector2.from_angle(TAU * k / 8.0 + turn)
						_wall.draw_line(Vector2(x, y) + d * 26.0, Vector2(x, y) + d * 38.0, ink, 7.0, true)
				1:
					_wall.draw_rect(Rect2(x - 14.0, y - 38.0, 28.0, 76.0), ink, false, 4.0)
					_wall.draw_rect(Rect2(x - 10.0, y + 34.0 - 60.0 * f, 20.0, 60.0 * f), Color(0.55, 0.85, 1.0, 0.65))
				2:
					_wall.draw_polyline(PackedVector2Array([Vector2(x - 20, y + 32), Vector2(x - 24, y - 16), Vector2(x, y - 38), Vector2(x + 24, y - 16), Vector2(x + 20, y + 32), Vector2(x - 20, y + 32)]), ink, 4.0, true)
					_wall.draw_colored_polygon(_star(Vector2(x, y + 4), 13.0), ink)
				3:
					for k in 3:
						_wall.draw_colored_polygon(_star(Vector2(x - 26.0 + 26.0 * k, y + 16.0 * (k % 2)), 9.0 + 2.0 * sin(_clock * 3.0 + k) * f), ink)
		if r > 0:
			for x: float in [left, right]:
				_wall.draw_line(Vector2(x, y - _box * 0.5 - 8.0), Vector2(x, y - _box * 0.5 + 6.0), ink, 4.0, true)


func _process(delta: float) -> void:
	super(delta)
	if _wall:
		_wall.queue_redraw()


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
	cell.scale = Vector2.ONE * (1.16 if _wall == null else 1.32)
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
		ask("sh_look_arm" if _place_asked else dots_line(), "", 2.6)


func _pick(right: bool, tile: Tile, taken: String) -> void:
	if _busy or _round_locked:
		return
	var item := _item()
	if not right:
		mark(item, false, taken, "place" if _place_asked else "name")
		tile.shake()
		_ask_again()
		if _round_misses >= help_after():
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
		if _shelf and area == "library":   # something for the shelf's own corner after every row
			var gift := add_picture(load("res://assets/premium/ui/rewards/R_%s.png" % ["town_kitab", "town_seal", "town_starlamp", "town_skytube", "key"][(_round - 1) % 5]), Rect2(1384, 236 + 104 * (_round - 1), 96, 96))
			gift.pivot_offset = Vector2(48, 48)
			gift.scale = Vector2.ONE * 0.1
			create_tween().tween_property(gift, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if _wall:                          # (this row's water runs, or its part of the drawing lights up)
			_known.append(0.0)
			var n := _known.size() - 1
			create_tween().tween_method(func(f: float) -> void: _known[n] = f, 0.0, 1.0, 1.2)
			AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		var row := create_tween()
		for one: Tile in _cells[_round - 1]:
			row.tween_callback(one.hop)
			row.tween_interval(0.10)
		row.tween_interval(1.0)
		if _fills_book() and _round == rounds_total:
			row.tween_callback(_show_book)
			row.tween_interval(1.4 + 0.75 * _rows.size() + 1.2)
		row.tween_callback(_round_done))


## In the library (2.20) the great table is the book that was never finished: after every part of the table it is seen open, and its new rows are written into it.
func _fills_book() -> bool:
	return table == "14" and area == "library"


func _show_book() -> void:
	const PAGE := Vector2(470, 118)         # one row of seven, and how the rows stand on the two pages
	var book := Control.new()
	book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	book.size = Vector2(1140, 600)
	book.position = Vector2(MID, 556) - book.size * 0.5
	book.pivot_offset = book.size * 0.5
	book.scale = Vector2.ONE * 0.2
	board.add_child(book)
	add_picture(BOOK, Rect2(Vector2.ZERO, book.size), book)
	var all: Array = Tables.TABLES["14"]
	AudioManager.play_ui_sound(AudioManager.ui_open)
	create_tween().tween_property(book, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for r in 5:                              # (the first three rows on the right page, the others on the left)
		var page := Rect2(Vector2(book.size.x * 0.5 + 50.0 if r < 3 else 50.0, 76.0 + (r % 3) * 154.0), PAGE)
		for c in 7:
			var at := Vector2(page.end.x - page.size.x * (c + 0.5) / 7.0, page.get_center().y)
			var line := ColorRect.new()          # an empty place
			line.color = Color(0.70, 0.56, 0.32, 0.45)
			line.position = at + Vector2(-24, 44)
			line.size = Vector2(48, 5)
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			book.add_child(line)
			if r >= from_row + _rows.size():
				continue
			var letter := make_letter(letter_text(all[r][c]), at, Vector2(58, 78), Kit.INK if r < from_row else Color("0F7B3E"))
			book.add_child(letter)
			if r >= from_row:
				letter.modulate.a = 0.0
				create_tween().tween_property(letter, "modulate:a", 1.0, 0.25).set_delay(0.7 + 0.75 * (r - from_row) + 0.09 * c)
	joy(Vector2(MID, 330))


func _choice_control(_letter: String) -> Control:
	for tile in _choices:
		if tile.item == (_form(_item()) if _place_asked else ListenManager.base_id(_item())):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _choices.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control("") as Tile).middle(), Vector2.ZERO]
