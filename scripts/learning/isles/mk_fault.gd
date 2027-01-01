extends "res://scripts/learning/isles/mk_game.gd"
## যন্ত্রের ভুল খুঁজে বের করো (3.16) - a murakkab, and under it its letters alone; one of them is not right. The child finds it, then puts the right letter there. (Names of Allah and of His
## Messenger are never shown with a wrong letter: they are not asked here.)

var line := "mk_fault"
var _word: Control
var _row: Array[Tile] = []
var _tiles: Array[Tile] = []
var _wrong := 0
var _found := false
var _last := -1


func _ready() -> void:
	if game_title.is_empty():
		game_title = "ভুল খুঁজে বের করো"
	clean_board = true
	super._ready()
	items = items.filter(func(one: String) -> bool: return not CLEAN.has(one))
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(380, 232, 900, 250))


func _start_round(question: Dictionary) -> void:
	clear(_row)
	clear(_tiles)
	if is_instance_valid(_word):
		_word.queue_free()
	_busy = false
	_found = false
	var item := str(question["correct"])
	var ids := Murakkab.letters(item)
	task("কোন হরফটা ভুল? ছোঁও")
	_word = word(item, Vector2(MID, 357), Vector2(640, 200), 240.0)
	_wrong = Positions.pick(item, range(ids.size()), [_last])
	_last = _wrong
	var step := minf(170.0, 940.0 / ids.size())
	var other := rivals(ids[_wrong], ids, 1)[0]
	for i in ids.size():
		var tile := new_tile(other if i == _wrong else ids[i], Vector2(MID + ((ids.size() - 1) * 0.5 - i) * step, 590), step - 16.0)
		tile.pressed.connect(_point.bind(i))
		_row.append(tile)
	if _round == 1:
		_doel.call("say", line, "", 3.8)


func _point(i: int) -> void:
	if _busy or _round_locked or _found:
		return
	var item := str(_current["correct"])
	if i != _wrong:
		mark(item, false, "")
		_row[i].shake()
		name_it(_row[i].item)
		_word.call("paint", i, MkWord.SHINE)
		_doel.call("say", "mk_fault_fine", "", 2.2)
		if _round_misses >= help_after():
			_give_hint()
		return
	_found = true
	_doel.call("hide_help")
	_row[i].hop()
	_row[i].modulate = Color(1.0, 0.72, 0.62)
	name_it(_row[i].item)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	task("এখানে কোন হরফ হবে?")
	var ids := Murakkab.letters(item)
	var bag: Array[String] = [ids[_wrong], _row[i].item]
	bag.append_array(rivals(ids[_wrong], ids + [_row[i].item], 1))
	bag.shuffle()
	for k in bag.size():
		var tile := new_tile(bag[k], Vector2(MID + (1 - k) * 230.0, 792), 164.0)
		tile.pressed.connect(_put_right.bind(tile))
		_tiles.append(tile)
	_round_started = _clock


## The row are the letters of the murakkab in their order: it never moves. Only the three that may take the place of the false one do.
func _mix_answers() -> int:
	return super() if _found else 0


func _put_right(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	answered(item, _wrong, tile.item == ids[_wrong], false, _round_missed, tile.item)      # (alone only when the false one was found at once too)
	if tile.item != ids[_wrong]:
		mark(item, false, "")
		tile.shake()
		name_it(tile.item)
		_doel.call("say", _miss_line(), "", 1.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	mark(item, true)
	var spot := _row[_wrong]
	var go := tile.create_tween()
	go.tween_property(tile, "position", spot.middle() - tile.size * 0.5, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await go.finished
	if not is_inside_tree():
		return
	spot.visible = false
	joy(spot.middle())
	AudioManager.play_impact()
	await hear(item)
	await _mended()
	_round_done()


## Something of the place goes again (a game may say what).
func _mended() -> void:
	if place.own.has("cogs"):
		for one: Array in place.own["cogs"].slice(0, _round + 1):
			(one[0] as Node3D).create_tween().tween_property(one[0], "rotation:z", (one[0] as Node3D).rotation.z + 1.2 * signf(one[1]), 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wait(0.9)


func _ask_again() -> void:
	if _round >= 1 and not _busy:
		name_it(str(_current.get("correct", "")))


func _choice_control(_item: String) -> Control:
	if not _found:
		return _row[_wrong] if _wrong < _row.size() and is_instance_valid(_row[_wrong]) else null
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for tile in _tiles:
		if is_instance_valid(tile) and tile.item == ids[_wrong]:
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
