extends "res://scripts/learning/isles/mk_game.gd"
## MkPick - what the games share in which the murakkab one hears is found among three things that bear one each. What the things are and what happens with the
## right one says the game (_thing, _taken).

var spots: Array[Vector2] = [Vector2(MID + 340, 760), Vector2(MID, 760), Vector2(MID - 340, 760)]
var first_line := ""
var task_text := "যেটা শুনছ, সেটা খোঁজো"
var keeps := false                       # the things stay where they are for the next round
var _things: Array[Tile] = []


func _ready() -> void:
	super._ready()
	rounds_total = items.size()


## One thing with a murakkab on it.
func _thing(id: String, at: Vector2) -> Tile:
	return word_tile(id, at, Vector2(320, 150), PLANK, Vector2(0.62, 0.74))


## The right one was taken: what is seen. The round goes on when this is over.
func _taken(_id: String, _tile: Tile) -> void:
	await wait(1.2)


func _start_round(question: Dictionary) -> void:
	_busy = false
	task(task_text)
	clear(_things)
	var item := str(question["correct"])
	var bag: Array[String] = [item]
	bag.append_array(rival_words(item, spots.size() - 1))
	bag.shuffle()
	for i in bag.size():
		var thing := _thing(bag[i], spots[i])
		thing.pressed.connect(_pick.bind(thing))
		thing.dropped.connect(func(_at: Vector2) -> void: _pick(thing))
		_things.append(thing)
	if _round == 1 and not first_line.is_empty():
		_doel.call("say", first_line, "", 3.4)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.go_home()
		tile.shake()
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		name_it(item)
		if _round_misses >= 2:
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	mark(item, true)
	joy(tile.middle())
	await _taken(item, tile)
	if is_inside_tree():
		_round_done()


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
