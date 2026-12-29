extends "res://scripts/learning/isles/mk_game.gd"
## নিজে নিজে - what the child knows of the murakkab by itself: Doel is silent, nothing is pointed at, no clock. Kinds of question:
##   whole    names are heard: which murakkab is it?       parts  a murakkab is seen: which letters are in it?
##   first, last   which letter does it begin (end) with?  missing  one letter is hidden and the names are heard: which one is it?
##   read     a murakkab is seen: the child says the names itself, then listens whether it was so (nothing is counted)
##   middle   (three letters) which one stands between the others?   gap  where does one letter not hold the hand of the next?
##   wrong    its letters lie under it, one of them is not right: which one?
##   twice    which letter stands in it more than once?
##   order    names are heard: where do the letters stand in that order (from the right)?

const Revision = preload("res://scripts/learning/isles/revision.gd")
var kinds: Array = ["whole", "parts", "first", "missing"]
## Murakkab that must be asked (told by the level).
var sure: Array = []
## Rows [page, number] of a whole island, for its great test (told by the level).
var span: Array = []
var mixed: Array = []
## Told by the last island: [list of Revision, how many it holds, from which on] - the murakkab this child needs, instead of those of the level.
var personal: Array = []
## Not a check but practice: one may try again, Doel helps, and _right_one() shows something.
var practice := false
var practice_line := "mk_store"
var _asked: Array = []
var _tiles: Array[Tile] = []
var _show: Array = []
var _missed: Array[String] = []
var _hole := 0
var _paper: TextureRect


func _ready() -> void:
	if game_title.is_empty():
		game_title = "নিজে নিজে"
	clean_board = true
	assessment = not practice
	super._ready()
	choose_questions()


## Which question about which murakkab (no scene is needed for it: tests/question_bots.gd asks the same).
func choose_questions() -> void:
	_asked.clear()
	var pool: Array[String] = fresh.duplicate()
	pool.shuffle()
	pool.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	var old := known.duplicate()
	old.shuffle()
	old.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	var take: Array[String] = []
	take.assign(sure)
	for i in kinds.size():                 # (every third one is from an earlier level, what is known least first)
		if i % 3 == 2 and not old.is_empty():
			take.append(old.pop_front())
		else:
			for one in pool:
				if not take.has(one):
					take.append(one)
					break
	if not span.is_empty():                # (the test of an island: from all its rows, what is known least first, some of the new ones always)
		var all: Array[String] = []
		for row_: Array in span:
			all.append_array(Murakkab.row(row_[0], row_[1]))
		all.shuffle()
		all.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		take.clear()
		take.append_array(pool.slice(0, 2))
		for one in all:
			if not take.has(one) and take.size() < kinds.size():
				take.append(one)
	if not personal.is_empty():
		take = Revision.list(personal[0], personal[1], int(personal[2]) == 0).slice(personal[2], int(personal[2]) + kinds.size())
	take = take.slice(0, kinds.size())
	if pool.is_empty():
		pool = known.duplicate()
	while take.size() < kinds.size():
		take.append(pool[take.size() % pool.size()])
	if personal.is_empty():
		take.shuffle()
	for i in kinds.size():
		var one: String = take[i]
		var kind: String = kinds[i]
		if kind == "gap":                  # (also murakkab in which all hold hands; not the one of the last time)
			var held := Questions.gap_word(met_words().filter(func(id: String) -> bool: return not CLEAN.has(id)), one, _asked.map(func(q: Array) -> String: return q[1]))
			if held.is_empty():
				kind = "first"
			else:
				one = held
		if kind == "twice" and twins(one).is_empty():
			var many := (fresh + known).filter(func(id: String) -> bool: return not twins(id).is_empty())
			one = many.pick_random() if not many.is_empty() else one
		if Murakkab.letters(one).size() > 7 and kind in ["parts", "order", "gap"]:      # (so long a one is never set beside itself three times)
			kind = "missing"
		if CLEAN.has(one) and kind in ["parts", "order", "missing", "gap", "wrong"]:      # (these names are never shown with a letter wrong, missing or out of place)
			kind = "whole" if i % 2 else "first"
			if IslePlan.polished():            # (never the same question twice running)
				var beside: Array = [_asked[-1][0] if i > 0 else "", kinds[i + 1] if i + 1 < kinds.size() else ""]
				var fit := ["whole", "first", "middle", "last"].filter(func(k: String) -> bool: return not beside.has(k))
				kind = fit[i % fit.size()]
		_asked.append([kind, one])
	rounds_total = _asked.size()


## The letters that stand in it more than once.
static func twins(id: String) -> Array:
	var ids := Murakkab.letters(id)
	var out: Array = []
	for one in ids:
		if ids.count(one) > 1 and not out.has(one):
			out.append(one)
	return out


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1][1], "choices": []}


## What is offered for a question, the right one first: murakkab, rows of letters, letters, or (gap) behind which letter the hand is not taken. Sets _hole, the letter that is asked for.
func offers(kind: String, item: String) -> Array:
	var ids := Murakkab.letters(item)
	match kind:
		"whole":
			return [item] + rival_words(item, 2)
		"parts", "order":
			return Questions.rows(ids, kind == "order")
		"gap":
			return Questions.gap_ways(ids, Murakkab.gaps(item))
		"wrong":                           # (the letter that takes the place of the right one)
			_hole = randi() % ids.size()
			return [rivals(ids[_hole], ids, 1)[0]]
		"twice":
			var bag: Array = [twins(item)[0]]
			for one: String in ids:
				if bag.size() < 3 and not bag.has(one) and ids.count(one) == 1:
					bag.append(one)
			return bag
		"first", "last", "missing", "middle":
			_hole = 0 if kind == "first" else (ids.size() - 1 if kind == "last" else (1 + randi() % (ids.size() - 2) if kind == "middle" and ids.size() > 2 else randi() % ids.size()))
			return Questions.letters_for(ids, _hole, kind == "missing")
	return []


func _build_board() -> void:
	_paper = sheet(Rect2(330, 236, 1000, 390))


func _start_round(_question: Dictionary) -> void:
	clear(_tiles)
	clear(_show)
	_busy = false
	if _round > 1 and str(_doel.get("last_line")).begins_with("mk_"):      # (what she asked before does not stand beside the new question)
		_doel.call("hush")
	var kind: String = _asked[_round - 1][0]
	var item: String = _asked[_round - 1][1]
	var ids := Murakkab.letters(item)
	var long := ids.size() > 4               # (five letters and more: the rows lie one under the other, each as broad as the leaf)
	_paper.size.y = 270.0 if long and kind in ["parts", "gap"] else 390.0
	_paper.visible = not (long and kind == "order")
	match kind:
		"read":
			task("নিজে হরফের নাম বলো")
			_show.append(word(item, Vector2(MID, 424), Vector2(860 if long else 460, 280), 290.0))
			var ear := Tile.new().setup(CHIP, Vector2(190, 190))
			ear.put(Vector2(MID, 760))
			ear.add_child(Kit.pic("i_sound", Vector2(104, 104), Vector2(43, 40)))
			board.add_child(ear)
			ear.pressed.connect(_listen.bind(ear))
			_tiles.append(ear)
		"whole":
			task("যেটা শুনছ, সেটা ছোঁও")
			var bag := offers(kind, item)
			bag.shuffle()
			for i in bag.size():
				_add(word_tile(bag[i], Vector2(MID + (1 - i) * (350.0 if long else 300.0), 520), Vector2(330, 240) if long else Vector2(250, 250), TILE if not long else PAPER, Vector2(0.66, 0.56) if not long else Vector2(0.76, 0.70)), bag[i])
		"parts", "order":
			task("ভেতরে কোন কোন হরফ?" if kind == "parts" else "শোনো, কোন সারিটা ঠিক?")
			if kind == "parts":
				_show.append(word(item, Vector2(MID, 366 if long else 424), Vector2(560, 200) if long else Vector2(420, 260), 260.0))
			var rows := offers(kind, item)
			rows.shuffle()
			for i in rows.size():
				_add(_row_tile(rows[i], Vector2(MID, (574.0 if kind == "parts" else 394.0) + (124.0 if kind == "parts" else 164.0) * i) if long else Vector2(MID + (1 - i) * 340.0, 766.0 if kind == "parts" else 560.0)), ",".join(rows[i]))
		"wrong":
			task("কোন হরফটা ভুল? ছোঁও")
			_show.append(word(item, Vector2(MID, 424), Vector2(820 if ids.size() > 6 else 560, 250), 260.0))
			var false_one: String = offers(kind, item)[0]
			var room := minf(186.0, 1000.0 / ids.size())
			for i in ids.size():
				_add(new_tile(false_one if i == _hole else ids[i], Vector2(MID + ((ids.size() - 1) * 0.5 - i) * room, 766), room - 14.0), str(i))
		"twice":
			task("কোন হরফটা একবারের বেশি আছে?")
			_show.append(word(item, Vector2(MID, 424), Vector2(760 if long else 420, 260), 260.0))
			var bag := offers(kind, item)
			bag.shuffle()
			for i in bag.size():
				_add(new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * 270.0, 766), 196.0), bag[i])
		"gap":
			task("কোন সারিতে হাত ধরা ঠিক?")
			_show.append(word(item, Vector2(MID, 366 if long else 424), Vector2(560, 200) if long else Vector2(420, 260), 260.0))
			var ways := offers(kind, item)     # (open after the first letter, after the second ..., nowhere; long ones: three of the ways are enough)
			ways.shuffle()
			for i in ways.size():
				_add(_hands_tile(ids, ways[i], Vector2(MID, 574.0 + 124.0 * i) if long else Vector2(MID + ((ways.size() - 1) * 0.5 - i) * 340.0, 766.0)), str(ways[i]))
		"first", "last", "missing", "middle":
			var bag := offers(kind, item)
			task({"middle": "মাঝের হরফ কোনটা?" if ids.size() == 3 else NTH[_hole] + " হরফ কোনটা?", "first": "প্রথম হরফ কোনটা?", "last": "শেষ হরফ কোনটা?", "missing": "কোন হরফটা নেই?"}[kind])
			var face := word(item, Vector2(MID, 424), Vector2(820 if ids.size() > 6 else (620 if long else 420), 260), 260.0)
			_show.append(face)
			if kind == "missing":
				face.call("show_letter", _hole, false)
				var ask := Kit.label("?", 130, Color("C2571A"))
				ask.size = Vector2(120, 150)
				ask.position = face.position + (face.call("middle_of", _hole) as Vector2) - Vector2(60, 90)
				board.add_child(ask)
				_show.append(ask)
			bag.shuffle()
			for i in bag.size():
				_add(new_tile(bag[i], Vector2(MID + (1 - i) * 270.0, 766), 196.0), bag[i])


func _add(tile: Tile, answer: String) -> void:
	tile.set_meta("answer", answer)
	tile.pressed.connect(_pick.bind(tile))
	_tiles.append(tile)


## The letters in a row, and who holds whom: letters that hold hands stand on one golden ribbon, close together; where a hand is not taken the ribbon ends, there is a wide gap, and a red
## broken line stands in it (after letter `open`; the last number: nowhere).
func _hands_tile(ids: Array, open: int, at: Vector2) -> Tile:
	if GameFrame.level <= 15:                # (3.1 to 3.15 are approved as they are)
		return _hands_tile_first(ids, open, at)
	var many := ids.size()
	var wide := Vector2(330, 150) if many < 5 else Vector2(740, 104)
	var tile := Tile.new().setup(PAPER, wide)
	tile.put(at)
	var gap := 0.0 if open >= many - 1 else (58.0 if many < 5 else 84.0)
	var step := (wide.x - 34.0 - gap) / many
	var spot := func(i: int) -> float: return wide.x * 0.5 + (step * many + gap) * 0.5 - step * (i + 0.5) - (gap if i > open else 0.0)      # (the first at the right)
	var band := Control.new()
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.draw.connect(func() -> void:
		var ribbon := StyleBoxFlat.new()
		ribbon.bg_color = Color("FFDF8C")
		ribbon.border_color = Color("D08A12")
		ribbon.set_border_width_all(4)
		ribbon.set_corner_radius_all(20)
		for part: Array in ([[0, many - 1]] if gap == 0.0 else [[0, open], [open + 1, many - 1]]):
			var left: float = spot.call(part[1]) - step * 0.5 + 3.0
			var right: float = spot.call(part[0]) + step * 0.5 - 3.0
			band.draw_style_box(ribbon, Rect2(left, 17.0, right - left, wide.y - 34.0))
		if gap > 0.0:
			var x: float = (float(spot.call(open)) + float(spot.call(open + 1))) * 0.5
			for k in 4:
				var y := lerpf(26.0, wide.y - 26.0, (k + 0.5) / 4.0)
				band.draw_line(Vector2(x, y - 7.0), Vector2(x, y + 7.0), Color("C2392B"), 8.0, true))
	tile.add_child(band)
	for i in many:
		tile.add_child(make_letter(letter_text(ids[i]), Vector2(spot.call(i), wide.y * 0.5), Vector2(minf(84.0, step * 0.86), wide.y - 56.0), Kit.INK))
	board.add_child(tile)
	return tile


## As it is seen up to 3.15: a golden band between two that hold each other, two short ends where they do not.
func _hands_tile_first(ids: Array, open: int, at: Vector2) -> Tile:
	var tile := _row_tile(ids, at)
	var foot := tile.size.y - (18.0 if ids.size() < 5 else 12.0)
	var band := Control.new()
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	band.draw.connect(func() -> void:
		for i in ids.size() - 1:
			var step := _row_step(ids.size())
			var x := tile.size.x * 0.5 + ((ids.size() - 1) * 0.5 - i - 0.5) * step
			if i != open:
				band.draw_line(Vector2(x - 30, foot), Vector2(x + 30, foot), Color("E8A92B"), 12.0, true)
			else:
				band.draw_line(Vector2(x - 34, foot), Vector2(x - 20, foot), Color("9A8259"), 9.0, true)
				band.draw_line(Vector2(x + 20, foot), Vector2(x + 34, foot), Color("9A8259"), 9.0, true))
	tile.add_child(band)
	return tile


## Letters side by side as they are read, the first at the right.
func _row_step(many: int) -> float:
	return 104.0 if many == 2 else (288.0 / many if many < 5 else 640.0 / many)


func _row_tile(ids: Array, at: Vector2) -> Tile:
	var step := _row_step(ids.size())      # (three and more: a leaf, there the whole breadth can be written on)
	var tile := Tile.new().setup(PLANK if ids.size() == 2 else PAPER, Vector2(330, 170 if ids.size() == 2 else 150) if ids.size() < 5 else Vector2(740, 104 if _asked[_round - 1][0] != "order" else 134))
	tile.put(at)
	for i in ids.size():
		tile.add_child(make_letter(letter_text(ids[i]), Vector2(tile.size.x * 0.5 + ((ids.size() - 1) * 0.5 - i) * step, tile.size.y * 0.5), Vector2(minf(84.0, step * 0.88), minf(92.0, tile.size.y - 32.0)), Kit.INK))
	board.add_child(tile)
	return tile


func _answer_now() -> String:
	var ids := Murakkab.letters(str(_asked[_round - 1][1]))
	match str(_asked[_round - 1][0]):
		"whole": return str(_asked[_round - 1][1])
		"parts", "order": return ",".join(ids)
		"wrong": return str(_hole)
		"twice": return str(twins(str(_asked[_round - 1][1]))[0])
		"gap": return str((Murakkab.gaps(str(_asked[_round - 1][1])) + [ids.size() - 1])[0])
	return ids[_hole]


func _ask_again() -> void:
	if _round < 1:
		return
	var kind: String = _asked[_round - 1][0]
	if _round == 1 and _clock - _round_started < 1.0:
		_doel.call("say", "sh_check" if not practice else practice_line, "", 2.6)
	if kind == "read":
		_doel.call("say_next", "mk_read", "", 3.4)
	elif kind in ["whole", "order", "missing"]:
		name_it(str(_asked[_round - 1][1]))
	else:
		_doel.call("say_next", {"parts": "mk_ask_parts", "wrong": "mk_ask_wrong", "twice": "mk_ask_twice", "middle": "mk_ask_middle" if Murakkab.letters(str(_asked[_round - 1][1])).size() == 3 else "mk_ask_nth_%d" % (_hole + 1), "gap": "mk_ask_gap", "first": "mk_ask_first", "last": "mk_ask_last"}[kind], "", 2.4)


## The names, after the child has said them.
func _listen(ear: Tile) -> void:
	if _busy or _round_locked:
		return
	_round_locked = true
	ear.hop()
	await name_all(_show[0])
	joy(Vector2(MID, 424))
	await wait(1.0)
	_round_done()


## (Practice: something of the game's own for a right answer.)
func _right_one(_tile: Tile) -> void:
	if place and place.own.has("cheer"):   # (the place itself has something that answers: the lamps before the cave of 3.22)
		(place.own["cheer"] as Callable).call()


func _choice_control(_item: String) -> Control:
	for tile in _tiles:
		if is_instance_valid(tile) and str(tile.get_meta("answer", "")) == _answer_now():
			return tile
	return null


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	if practice and str(tile.get_meta("answer")) != _answer_now():
		var other := str(tile.get_meta("answer"))
		_note(other, false)
		mark(_asked[_round - 1][1], false, other if Murakkab.is_item(other) else "")
		tile.shake()
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		if _round_misses >= 2:
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	var item: String = _asked[_round - 1][1]
	var taken := str(tile.get_meta("answer"))
	var right := taken == _answer_now()
	_note(taken, right)
	mark(item, right, taken if Murakkab.is_item(taken) else "")
	if right:
		AudioManager.play_coin_sound()
		_joy_at(board.get_transform() * tile.middle())
		cheer(1.2)
		await _right_one(tile)
	else:
		_missed.append(item)
		if Murakkab.is_item(taken):
			mixed.append([item, taken])
		AudioManager.play_ui_sound(AudioManager.ui_release)
	tile.hop()
	await wait(1.1)
	_round_done()


## What this answer says about single letters. One letter was asked: that one. A row of letters: only where the rows were not alike, and never as proof. A whole murakkab, or the hands: nothing.
func _note(taken: String, right: bool) -> void:
	var item: String = _asked[_round - 1][1]
	var ids := Murakkab.letters(item)
	match str(_asked[_round - 1][0]):
		"first", "last", "middle", "missing", "wrong":
			answered(item, _hole, right, _asked[_round - 1][0] == "missing")
		"twice":
			for i in ids.size():
				if ids[i] == twins(item)[0]:
					answered(item, i, right, false, true)
		"parts", "order":
			var ear: bool = _asked[_round - 1][0] == "order"
			for tile in _tiles:
				var row_ := str(tile.get_meta("answer")).split(",")
				if not right and ",".join(row_) != taken:
					continue
				for i in ids.size():
					if row_[i] != ids[i]:
						answered(item, i, right, ear, true)


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3 if _mistakes == 0 else (2 if _mistakes < 3 else 1), "mistakes": _mistakes, "hints": _hints_total, "rounds": maxi(1, rounds_total - _asked.filter(func(one: Array) -> bool: return one[0] == "read").size()), "slips": _slips, "missed": _missed, "mixed": mixed})
	queue_free()


func right_move() -> Array:
	if _busy or _round_locked or _round < 1:
		return ["", Vector2.ZERO, Vector2.ZERO]
	for tile in _tiles:
		if _asked[_round - 1][0] == "read" or str(tile.get_meta("answer", "")) == _answer_now():
			return ["tap", tile.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
