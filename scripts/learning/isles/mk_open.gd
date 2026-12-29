extends "res://scripts/learning/isles/mk_game.gd"
## ভেতরে কে আছে? - a joined word lies there whole; a touch opens it and its letters are named from the right. Then it closes again, and the child says which
## letter came first (or last).

## Told by the level: "first", "last" or "turn" (any letter: the one this child knows least comes most often, MkPositions).
var side: String = "first"
var _spot := 0
var _word: Control
var _shut := true
var _tiles: Array[Tile] = []
var _dots: Array[Panel] = []
signal _opened


func _ready() -> void:
	game_title = "ভেতরে কে আছে?"
	clean_board = true
	if at.is_empty() and GameFrame.level <= 4:
		at = "shed"
	super._ready()
	items = Positions.rotate(items, fresh, true)      # (played again: those that were not opened yet)
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(380, 236, 900, 400) if not _long() else Rect2(330, 236, 1000, 400))


## Six letters and more (the island of clouds): the leaf is broader, and the letters stand further apart.
func _long() -> bool:
	return items.any(func(id: String) -> bool: return Murakkab.letters(id).size() > 5)


func _asked() -> int:
	return _spot


func _choose_spot(item: String) -> void:
	var many := Murakkab.letters(item).size()
	_spot = 0 if side == "first" else (many - 1 if side == "last" else Positions.pick(item, range(many), [_spot] if many > 2 and _round > 1 else []))


## The line that asks for it.
func _asks() -> String:
	var many := Murakkab.letters(str(_current["correct"])).size()
	return "mk_ask_first" if _asked() == 0 else ("mk_ask_last" if _asked() == many - 1 else "mk_ask_nth_%d" % (_asked() + 1))


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_word):
		_word.queue_free()
	_busy = true
	_shut = true
	_choose_spot(str(question["correct"]))
	_word = word(str(question["correct"]), Vector2(MID, 430), Vector2(480, 250), 260.0)
	_word.set("gap", minf(330.0, (780.0 if not _long() else 920.0) / (_word.get("letters") as Array).size()))
	_word.connect("touched", func(_i: int) -> void:
		if _shut:
			_shut = false
			_opened.emit())
	_word.call("hop")
	_play.call_deferred()


func _play() -> void:
	var whole := MkWord.WHOLE.has(str(_current["correct"]))      # (a name of Allah stays whole: only its letters are named)
	task("ছুঁয়ে খুলে দেখো" if not whole else "ছুঁয়ে হরফের নাম শোনো")
	if _round == 1 and not whole:
		_doel.call("say", "mk_open_it", "", 2.4)
	_word.call("listen", true)
	await _opened
	if not is_inside_tree():
		return
	_word.call("listen", false)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	await (_word.call("apart", 0.7) as Tween).finished
	await name_all(_word)
	if not is_inside_tree():
		return
	for dot in _dots:
		dot.queue_free()
	_dots.clear()
	await (_word.call("join", 0.5) as Tween).finished
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	var right := ids[_asked()]
	task(("প্রথমে কোন হরফ?" if _asked() == 0 else Lang.f("%s হরফ কোনটা?", NTH[_asked()])) if _asked() < ids.size() - 1 else "শেষে কোন হরফ?")
	_doel.call("say", _asks(), "", 2.2)
	var bag := Questions.letters_for(ids, _asked(), true)      # (its names were all heard just now: another letter of it is among the answers)
	if _round == 1:                        # (the first round is easy)
		bag.assign([right] + rivals(right, ids, 2))
	bag.assign(offered(bag, one_more(right, ids, bag)))
	bag.shuffle()
	for i in bag.size():
		var tile := new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * minf(270.0, 940.0 / bag.size()), 766), 196.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_round_started = _clock
	_busy = false


## Four letters and more: a small number comes under each as it is named, ১ at the right, so that one sees from where one counts. Gone before the question.
func _on_name(node: Control, i: int) -> void:
	if not IslePlan.polished() or (node.get("letters") as Array).size() < 4:
		return
	var dot := Panel.new()
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_theme_stylebox_override("panel", KidUI.make_style(Kit.GREEN, Kit.GOLD, 3, 27))
	dot.size = Vector2(54, 54)
	dot.pivot_offset = dot.size * 0.5
	dot.position = Vector2(node.position.x + (node.call("middle_of", i) as Vector2).x, 594.0) - dot.pivot_offset
	var digit := Kit.label(KidUI.bn(i + 1), 34, Color.WHITE)
	digit.size = dot.size
	dot.add_child(digit)
	board.add_child(dot)
	KidUI.pop_in(dot)
	_dots.append(dot)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	answered(item, _asked(), tile.item == ids[_asked()], true, true, tile.item)      # (its names were heard just before: that is help)
	if tile.item != ids[_asked()]:
		mark(item, false, "")
		tile.shake()
		name_it(tile.item)
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	mark(item, true)
	_doel.call("hide_help")
	_word.call("paint", _asked(), MkWord.SHINE)
	tile.hop()
	joy(tile.middle())
	await hear(tile.item)
	await wait(0.7)
	_round_done()


func _ask_again() -> void:
	if not _busy and _round >= 1:
		_doel.call("say", _asks(), "", 2.2)


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for tile in _tiles:
		if is_instance_valid(tile) and tile.item == ids[_asked()]:
			return tile
	return null


func right_move() -> Array:
	if _shut and is_instance_valid(_word) and _word.mouse_filter == Control.MOUSE_FILTER_STOP:
		return ["tap", _word.position + (_word.call("middle_of", 0) as Vector2), Vector2.ZERO]
	if _busy or _round_locked or _round == 0 or _tiles.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control("") as Tile).middle(), Vector2.ZERO]
