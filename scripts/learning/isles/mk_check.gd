extends "res://scripts/learning/isles/mk_game.gd"
## নিজে নিজে - what the child knows of the murakkab by itself: Doel is silent, nothing is pointed at, no clock. Kinds of question:
##   whole    names are heard: which murakkab is it?       parts  a murakkab is seen: which letters are in it?
##   first, last   which letter does it begin (end) with?  missing  one letter is hidden and the names are heard: which one is it?
##   order    names are heard: where do the letters stand in that order (from the right)?

var kinds: Array = ["whole", "parts", "first", "missing"]
## Murakkab that must be asked (told by the level).
var sure: Array = []
var mixed: Array = []
var _asked: Array = []
var _tiles: Array[Tile] = []
var _show: Array = []
var _missed: Array[String] = []
var _hole := 0


func _ready() -> void:
	game_title = "নিজে নিজে"
	assessment = true
	super._ready()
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
	take = take.slice(0, kinds.size())
	while take.size() < kinds.size():
		take.append(pool[take.size() % pool.size()])
	take.shuffle()
	for i in kinds.size():
		_asked.append([kinds[i], take[i]])
	rounds_total = _asked.size()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1][1], "choices": []}


func _build_board() -> void:
	sheet(Rect2(330, 236, 1000, 390))


func _start_round(_question: Dictionary) -> void:
	clear(_tiles)
	clear(_show)
	_busy = false
	var kind: String = _asked[_round - 1][0]
	var item: String = _asked[_round - 1][1]
	var ids := Murakkab.letters(item)
	match kind:
		"whole":
			task("যেটা শুনছ, সেটা ছোঁও")
			var bag: Array[String] = [item]
			bag.append_array(rival_words(item, 2))
			bag.shuffle()
			for i in bag.size():
				_add(word_tile(bag[i], Vector2(MID + (1 - i) * 300.0, 520), Vector2(250, 250)), bag[i])
		"parts", "order":
			task("ভেতরে কোন কোন হরফ?" if kind == "parts" else "শোনো, কোন সারিটা ঠিক?")
			if kind == "parts":
				_show.append(word(item, Vector2(MID, 424), Vector2(420, 260), 260.0))
			var rows: Array = [ids.duplicate()]
			var back := ids.duplicate()
			back.reverse()
			var other := ids.duplicate()
			other[0] = rivals(ids[0], ids, 1)[0]
			var third := ids.duplicate()
			third[-1] = rivals(ids[-1], ids, 1)[0]
			rows.append(other if kind == "parts" else back)
			rows.append(third if kind == "parts" else other)
			rows.shuffle()
			for i in rows.size():
				_add(_row_tile(rows[i], Vector2(MID + (1 - i) * 340.0, 766.0 if kind == "parts" else 560.0)), ",".join(rows[i]))
		"first", "last", "missing":
			_hole = 0 if kind == "first" else (ids.size() - 1 if kind == "last" else randi() % ids.size())
			task({"first": "প্রথম হরফ কোনটা?", "last": "শেষ হরফ কোনটা?", "missing": "কোন হরফটা নেই?"}[kind])
			var face := word(item, Vector2(MID, 424), Vector2(420, 260), 260.0)
			_show.append(face)
			if kind == "missing":
				face.call("show_letter", _hole, false)
				var ask := Kit.label("?", 130, Color("C2571A"))
				ask.size = Vector2(120, 150)
				ask.position = face.position + (face.call("middle_of", _hole) as Vector2) - Vector2(60, 90)
				board.add_child(ask)
				_show.append(ask)
			var bag: Array[String] = [ids[_hole]]
			bag.append_array(rivals(ids[_hole], ids, 1 if kind != "missing" else 2))
			if kind != "missing":              # (the other letter of it stands there too)
				bag.append(ids[(_hole + 1) % ids.size()])
			bag.shuffle()
			for i in bag.size():
				_add(new_tile(bag[i], Vector2(MID + (1 - i) * 270.0, 766), 196.0), bag[i])


func _add(tile: Tile, answer: String) -> void:
	tile.set_meta("answer", answer)
	tile.pressed.connect(_pick.bind(tile))
	_tiles.append(tile)


## Letters side by side as they are read, the first at the right.
func _row_tile(ids: Array, at: Vector2) -> Tile:
	var tile := Tile.new().setup(PLANK, Vector2(320, 168))
	tile.put(at)
	for i in ids.size():
		tile.add_child(make_letter(letter_text(ids[i]), Vector2(tile.size.x * 0.5 + ((ids.size() - 1) * 0.5 - i) * 118.0, tile.size.y * 0.5), Vector2(92, 104), Kit.INK))
	board.add_child(tile)
	return tile


func _answer_now() -> String:
	var ids := Murakkab.letters(str(_asked[_round - 1][1]))
	match str(_asked[_round - 1][0]):
		"whole": return str(_asked[_round - 1][1])
		"parts", "order": return ",".join(ids)
	return ids[_hole]


func _ask_again() -> void:
	if _round < 1:
		return
	var kind: String = _asked[_round - 1][0]
	if _round == 1 and _clock - _round_started < 1.0:
		_doel.call("say", "sh_check", "", 2.6)
	if kind in ["whole", "order", "missing"]:
		name_it(str(_asked[_round - 1][1]))
	else:
		_doel.call("say_next", {"parts": "mk_ask_parts", "first": "mk_ask_first", "last": "mk_ask_last"}[kind], "", 2.4)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_round_locked = true
	var item: String = _asked[_round - 1][1]
	var taken := str(tile.get_meta("answer"))
	var right := taken == _answer_now()
	mark(item, right, taken if Murakkab.is_item(taken) else "")
	if right:
		AudioManager.play_coin_sound()
		_joy_at(board.get_transform() * tile.middle())
		stage.call("act", _child3d, "Celebrate", 1.2)
	else:
		_missed.append(item)
		if Murakkab.is_item(taken):
			mixed.append([item, taken])
		AudioManager.play_ui_sound(AudioManager.ui_release)
	tile.hop()
	await wait(1.1)
	_round_done()


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3 if _mistakes == 0 else (2 if _mistakes < 3 else 1), "mistakes": _mistakes, "hints": 0, "rounds": rounds_total, "slips": _slips, "missed": _missed, "mixed": mixed})
	queue_free()


func right_move() -> Array:
	if _busy or _round_locked or _round < 1:
		return ["", Vector2.ZERO, Vector2.ZERO]
	for tile in _tiles:
		if str(tile.get_meta("answer")) == _answer_now():
			return ["tap", tile.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
