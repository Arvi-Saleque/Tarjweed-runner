extends "res://scripts/learning/isles/mk_game.gd"
## MkSee - murakkab by the eye (docs/MURAKKAB-GAME-LIBRARY.md): one game with seven ways of asking (`look`). First one looks and thinks, then one touches, and only when it is right the names are heard, letter by letter.
## Nothing that is heard before says what is right.
##
##   join    the letters stand apart above        which murakkab do they make?
##   rows    the murakkab stands above             which letters are in it?
##   which   one letter of the murakkab shines     which letter is it?
##   find    a letter stands above                 where is it in the murakkab?
##   wrong   the murakkab above, its letters below one of them is wrong: touch it
##   form    one letter of the murakkab shines     does it stand at the beginning, in the middle, at the end?
##   gap     the murakkab above, its letters below one is missing: which one?

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
const TEACHES := "sequence"
## It takes things apart and shows them wrong: what is protected never gets into it (Skills.breaks).
const BREAKS := true
const ORANGE := Color("D8571A")
const TASKS := {"join": "হরফগুলো জুড়লে কোনটা হয়?", "rows": "এর ভেতরে কোন কোন হরফ?", "which": "রঙিন হরফটা কোনটা?", "find": "ভেতরে এই হরফটা কোথায়?", "wrong": "নিচে কোন হরফটা ভুল?", "form": "রঙিন হরফটা কোথায় বসেছে?", "gap": "কোন হরফটা নেই?"}
const TITLES := {"join": "জুড়লে কী হয়?", "rows": "ভেতরে কে কে?", "which": "রঙিন হরফ", "find": "হরফ কোথায় লুকিয়ে?", "wrong": "ভুল হরফ ধরি", "form": "শুরু, মাঝে, শেষে", "gap": "হারানো হরফ"}
const SKILL := {"join": "sequence", "rows": "sequence", "which": "context", "find": "place", "wrong": "error", "form": "place", "gap": "place"}

## Told by the level (or by the gallery): how it asks.
var look := "join"
## Told by the gallery: played outside a level, nothing is written into the child's notes.
var preview := false
## The murakkab wrong answers are taken from (empty: those the child has met).
var from_these: Array = []
var _above: Control
var _tiles: Array[Tile] = []             # what can be touched
var _shown: Array = []                   # what else belongs to this round
var _spot := 0
var _row: Array = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = TITLES[look]
	super._ready()
	items = items.filter(func(id: String) -> bool: return Tools.open_for(id) and (look != "form" or not Tools.places(id).is_empty()))
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(MID - 440, 236, 880, 250))


func skill_now() -> String:
	return SKILL[look]


func kind_of_game() -> String:
	return "murakkab"


func _words() -> Array:
	return from_these if not from_these.is_empty() else met_words()


func _start_round(question: Dictionary) -> void:
	_busy = false
	clear(_tiles)
	clear(_shown)
	if is_instance_valid(_above):
		_above.queue_free()
	var item := str(question["correct"])
	var ids := Murakkab.letters(item)
	task(TASKS[look])
	match look:
		"join":
			_put_above(item)
			_above.set("gap", minf(230.0, 780.0 / ids.size()))
			_above.call("set_apart", 1.0)
			for one: String in _dealt([item] + Tools.beside(item, _many() - 1, _words())):
				_tiles.append(word_tile(one, Vector2.ZERO, Vector2(340, 190), PLANK, Vector2(0.58, 0.62)))
			_stand(700.0, 356.0, 40.0)
		"rows":
			_put_above(item)
			for row: Array in _dealt(Questions.rows(ids, false).slice(0, _many())):
				_tiles.append(_row_tile(row))
			_stand_rows()
		"which", "gap":
			_put_above(item)
			_spot = randi_range(0, ids.size() - 1)
			if look == "which":
				_above.call("paint", _spot, ORANGE)
			else:
				_lay_row(ids, 588.0, _spot)
			for one: String in _dealt(Questions.letters_for(ids, _spot, false).slice(0, _many())):
				_tiles.append(new_tile(one, Vector2.ZERO))
			_stand(764.0 if look == "gap" else 690.0, 300.0)
		"form":
			_put_above(item)
			_spot = Tools.places(item).pick_random()
			_above.call("paint", _spot, ORANGE)
			_shown.append(sheet(Rect2(MID - 480, 512, 960, 352)))
			for form: String in ["final", "medial", "initial"]:      # (they stand as in the book: the beginning at the right. That never changes)
				var room := new_room(form, Vector2(MID + {"final": -300.0, "medial": 0.0, "initial": 300.0}[form], 540.0), Vector2(200, 246))
				room.item = form
				_tiles.append(room)
		"find":
			var known_ := randi_range(0, ids.size() - 1)
			_spot = known_
			var small := new_tile(ids[known_], Vector2(MID, 361), 206.0)
			small.still = true
			_shown.append(small)
			var paper := sheet(Rect2(MID - 440, 520, 880, 330))
			_shown.append(paper)
			_above = word(item, Vector2(MID, 686), Vector2(760, 250), 300.0)
			_above.call("listen")
			_above.connect("touched", _on_letter)
		"wrong":
			_put_above(item)
			var made := Tools.one_wrong(item)
			_row = made[0]
			_spot = made[1]
			var step := minf(210.0, 1040.0 / ids.size())
			for i in _row.size():
				var tile := new_tile(_row[i], Vector2(MID + ((_row.size() - 1) * 0.5 - i) * step, 690.0), minf(180.0, step - 14.0))
				_tiles.append(tile)
	for tile in _tiles:
		tile.pressed.connect(_touch.bind(tile))
	if _round == 1:
		_doel.call("say", "ml_" + look, "", 3.4)


func _put_above(item: String) -> void:
	_above = word(item, Vector2(MID, 361), Vector2(780, 190), 230.0)


## Two answers for a child that needs help, else three.
func _many() -> int:
	return 2 if not graded() and (_easier or _help == 0) else 3


func _dealt(those: Array) -> Array:
	var out := those.duplicate()
	out.shuffle()
	return out


## The answers side by side.
func _stand(y: float, step: float, more: float = 0.0) -> void:
	for i in _tiles.size():
		_tiles[i].put(Vector2(MID + more + ((_tiles.size() - 1) * 0.5 - i) * step, y))


## Rows of letters stand one under the other (long ones need the breadth).
func _stand_rows() -> void:
	for i in _tiles.size():
		_tiles[i].put(Vector2(MID, 566.0 + 122.0 * i + (61.0 if _tiles.size() == 2 else 0.0)))


func _row_tile(ids: Array) -> Tile:
	var box := Vector2(maxf(480.0, 128.0 * ids.size() + 90.0), 112)
	var tile := Tile.new().setup(PLANK, box)
	tile.item = " ".join(ids)
	for i in ids.size():
		tile.add_child(make_letter(letter_text(ids[i]), Vector2(box.x * 0.5 + ((ids.size() - 1) * 0.5 - i) * 128.0, box.y * 0.5), Vector2(96, 74)))
	board.add_child(tile)
	return tile


## The letters of a murakkab in a row, right to left; at `empty` nothing stands yet.
func _lay_row(ids: Array, y: float, empty: int) -> void:
	var step := minf(170.0, 1040.0 / ids.size())
	for i in ids.size():
		var tile := new_tile("" if i == empty else ids[i], Vector2(MID + ((ids.size() - 1) * 0.5 - i) * step, y), minf(148.0, step - 12.0))
		tile.still = true
		if i == empty:
			tile.modulate = Color(1, 1, 1, 0.55)
			tile.glow = 1.0
		_shown.append(tile)


## Is this the right one?
func _fits(tile: Tile) -> bool:
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	match look:
		"join": return tile.item == item
		"rows": return tile.item == " ".join(ids)
		"which", "gap": return tile.item == ids[_spot]
		"form": return tile.item == Murakkab.forms(item)[_spot]
		"wrong": return _tiles.find(tile) == _spot
	return false


func _touch(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var right := _fits(tile)
	_note(right, tile.item)
	if not right:
		tile.go_home()
		tile.shake()
		return
	joy(tile.middle())
	_show(tile)


## A letter of the murakkab itself was touched ("find").
func _on_letter(i: int) -> void:
	if _busy or _round_locked or i < 0 or look != "find":
		return
	var ids := Murakkab.letters(str(_current["correct"]))
	var right := ListenManager.base_id(ids[i]) == ListenManager.base_id(ids[_spot])
	_note(right, ids[i])
	if right:
		_spot = i
		joy(_above.position + (_above.call("middle_of", i) as Vector2))
		_show(null)
		return
	var there := _above
	there.call("paint", i, Color("B9402B"))
	await wait(0.6)
	if is_instance_valid(there):
		there.call("paint", i, MkWord.INK)


## What the answer says about the child, and the word after a miss. Nothing is named here: the voice would give the right one away.
func _note(right: bool, taken: String) -> void:
	var item := str(_current["correct"])
	if right:
		_round_locked = true
		_doel.call("hide_help")
	if preview:
		if not right:
			_round_missed = true
			_mistakes += 1
			_round_misses += 1
	else:
		var one := look in ["which", "find", "gap", "form", "wrong"]
		mark(item, right, taken if Murakkab.is_item(taken) else "")
		if one:
			answered(item, _spot, right, false, false, taken if taken.contains("_") and not taken.contains(" ") else "")
	if not right:
		_doel.call("say", _miss_line(), "", 1.8)


## Now it is seen why, and heard: the letters take hands (or the wrong one is put right), then each is named and shines.
func _show(tile: Tile) -> void:
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	for one in _tiles:
		if one != tile and look != "wrong":
			create_tween().tween_property(one, "modulate:a", 0.25, 0.3)
	match look:
		"join":
			await (_above.call("join", 0.9) as Tween).finished
		"gap":
			(_shown[_spot] as Tile).modulate.a = 1.0
			create_tween().tween_property(tile, "position", (_shown[_spot] as Tile).position + ((_shown[_spot] as Tile).size - tile.size) * 0.5, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			await wait(0.4)
		"wrong":
			var away := create_tween()
			away.tween_property(tile, "scale", Vector2(0.05, 1.0), 0.18)
			away.tween_callback(func() -> void: letter_on(tile, ids[_spot], MkWord.SHINE))
			away.tween_property(tile, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			await wait(0.5)
	if is_instance_valid(_above):
		for i in ids.size():
			_above.call("paint", i, MkWord.INK)
		_above.call("hop")
		await name_all(_above)
	await wait(0.4)
	if is_inside_tree():
		_round_done()


## What is asked, said again (never a name before the answer).
func _ask_again() -> void:
	if _round >= 1 and not _round_locked:
		_doel.call("say", "ml_" + look, "", 3.0)


func _choice_control(_item: String) -> Control:
	for tile in _tiles:
		if is_instance_valid(tile) and not _current.is_empty() and _fits(tile):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if look == "find":
		return ["tap", _above.position + (_above.call("middle_of", _spot) as Vector2), Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]


## Rooms, letters in their order and the row with a wrong one stay where they are: there the place means something.
func _mix_answers() -> int:
	return super() if look in ["join", "rows", "which", "gap"] else 0


## (Rows stand under each other: all of them are the answers.)
func _answers_now() -> Array[Control]:
	var out: Array[Control] = []
	out.assign(_tiles)
	return out
