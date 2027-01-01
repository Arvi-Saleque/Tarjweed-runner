extends "res://scripts/learning/isles/mk_game.gd"
## MkPick - what the games share in which the murakkab one hears is found among three things that bear one each. What the things are and what happens with the
## right one says the game (_thing, _taken).

var spots: Array[Vector2] = [Vector2(MID + 340, 760), Vector2(MID, 760), Vector2(MID - 340, 760)]
var first_line := ""
var task_text := "যেটা শুনছ, সেটা খোঁজো"
## A picture that hides what stands on a thing until it is touched (bubbles, leaves). Uncovering is free: only what is seen can be right or wrong.
var veil: Texture2D
var _things: Array[Tile] = []
## Asked by the eye instead of the ear (pilot, scripts/learning/murakkab/mk_pilot.gd): "join": the letters stand apart above, the things bear murakkab; "rows": the murakkab stands above, the things bear letters apart. The
## place, the things and what happens with the right one stay as they are; a name is heard only when the right one was taken.
var by_eye := ""
var _above: Array[Control] = []


func _ready() -> void:
	super._ready()
	rounds_total = items.size()


## One thing with a murakkab on it.
func _thing(id: String, at: Vector2) -> Tile:
	return word_tile(id, at, Vector2(326, 168), PLANK, Vector2(0.54, 0.58))


## The right one was taken: what is seen. The round goes on when this is over.
func _taken(_id: String, _tile: Tile) -> void:
	await wait(1.2)


func _start_round(question: Dictionary) -> void:
	_busy = false
	task(task_text if by_eye.is_empty() else ("জুড়লে কোনটা হয়?" if by_eye == "join" else "এর ভেতরে কোন কোন হরফ?"))
	clear(_things)
	var item := str(question["correct"])
	var bag: Array[String] = [item]
	bag.append_array(rival_words(item, spots.size() - 1, not graded() and (_round == 1 or _help == 0 or _help == 1 and _round == 2)))      # (the first round is easy; not when it is asked for the stars, 3.29)
	bag.assign(offered(bag))
	bag.shuffle()
	for i in bag.size():
		var thing := _thing(bag[i], spots[i if bag.size() == spots.size() else roundi(i * (spots.size() - 1.0) / (bag.size() - 1.0))])      # (fewer than there are places: the outer ones first)
		thing.pressed.connect(_pick.bind(thing))
		thing.dropped.connect(func(_at: Vector2) -> void: _pick(thing))
		_things.append(thing)
		if veil:
			_cover(thing)
	if not by_eye.is_empty():
		_stand_above(item)
	if _round == 1 and not first_line.is_empty():
		_doel.call("say", first_line if by_eye.is_empty() else "ml_" + by_eye, "", 3.4)


func _stand_above(item: String) -> void:
	clear(_above)
	_above.append(sheet(Rect2(MID - 330, 234, 660, 176)))
	var face := word(item, Vector2(MID, 322), Vector2(560, 132), 170.0)
	_above.append(face)
	if by_eye == "join":
		face.set("gap", minf(190.0, 600.0 / Murakkab.letters(item).size()))
		face.call("set_apart", 1.0)
		return
	# The wrong rows have one letter changed (MkQuestions.rows), so one has to look at all of them: not at the first one only.
	var rows := Questions.rows(Murakkab.letters(item), false)
	var next := 1
	for thing in _things:
		var own := thing.get_node("Word") as Control
		var ids: Array = rows[0] if thing.item == item else rows[next]
		if thing.item == item:
			own.set("gap", thing.size.x * 0.62 / ids.size())
			own.call("set_apart", 1.0)
		else:
			next += 1
			thing.item = ""
		own.visible = false
		var step := thing.size.x * 0.62 / ids.size()
		var row := Control.new()
		row.name = "Row"
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		thing.add_child(row)
		for i in ids.size():
			row.add_child(make_letter(letter_text(ids[i]), Vector2(thing.size.x * 0.5 + ((ids.size() - 1) * 0.5 - i) * step, thing.size.y * 0.5), Vector2(step * 0.86, thing.size.y * 0.42)))


func _ask_again() -> void:
	if by_eye.is_empty():
		super()
	elif _round >= 1 and not _round_locked:
		_doel.call("say", "ml_" + by_eye, "", 3.0)


## What hides a thing (a game may do it in its own way).
func _cover(tile: Tile) -> void:
	var cover := add_picture(veil, Rect2(Vector2(-26, -30), tile.size + Vector2(52, 60)), tile)
	cover.name = "Cover"
	(tile.get_node("Word") as Control).modulate.a = 0.0


func _uncover(tile: Tile) -> void:
	var cover := tile.get_node("Cover") as Control
	cover.name = "Gone"
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var away := cover.create_tween().set_parallel()
	away.tween_property(cover, "position", cover.position + Vector2(90, -110), 0.6)
	away.tween_property(cover, "rotation", 0.5, 0.6)
	away.tween_property(cover, "modulate:a", 0.0, 0.6)
	away.chain().tween_callback(cover.queue_free)
	create_tween().tween_property(tile.get_node("Word"), "modulate:a", 1.0, 0.35)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	if tile.has_node("Cover"):
		_uncover(tile)
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.go_home()
		tile.shake()
		_doel.call("say", _miss_line(), "", 1.6)
		if by_eye.is_empty():
			name_it(item)
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	mark(item, true)
	joy(tile.middle())
	if by_eye == "join":
		await (_above[1].call("join", 0.7) as Tween).finished
	elif by_eye == "rows":
		(tile.get_node("Row") as Control).visible = false
		(tile.get_node("Word") as Control).visible = true
		await (tile.get_node("Word").call("join", 0.7) as Tween).finished
	for one in _above:                     # (it was seen; what happens now in the place is not hidden by the leaf)
		create_tween().tween_property(one, "modulate:a", 0.0, 0.35).set_delay(0.5)
	await _taken(item, tile)
	clear(_above)
	if is_inside_tree():
		_round_done()


func skill_now() -> String:
	return super() if by_eye.is_empty() else "sequence"


func _choice_control(_item: String) -> Control:
	for tile in _things:
		if is_instance_valid(tile) and tile.item == str(_current.get("correct", "")):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var tile := _choice_control("") as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
