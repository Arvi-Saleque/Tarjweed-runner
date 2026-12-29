extends "res://scripts/learning/town/shape_game.gd"
## কে নেই? - the row of the book's own table with one room empty. Four faces wait below: the right one, the same letter's face from another
## room, and others that belong into this room but are somebody else. So both the letter and the place have to be thought of.

var _rooms: Dictionary = {}
var _tiles: Array[Tile] = []
var _gap: String = ""
var _plan: Array[String] = []


func _ready() -> void:
	game_title = "কে নেই?"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	_plan.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	rounds_total = mini(5, _plan.size())


func _build_board() -> void:
	super._build_board()
	rope(ROOM_Y + 175.0)
	for form in FORMS:
		_rooms[form] = new_room(form, Vector2(ROOM_X[form], ROOM_Y))
		(_rooms[form] as Tile).still = true


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_busy = false
	_retask("খালি ঘরে কে বসবে?")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	_gap = ListenManager.form_of(item)
	for form in FORMS:
		letter_on(_rooms[form], "" if form == _gap else ListenManager.form_item(letter, form))
		(_rooms[form] as Tile).glow = 1.0 if form == _gap else 0.0
		(_rooms[form] as Tile).queue_redraw()
	var items: Array[String] = [item]
	items.append(ListenManager.form_item(letter, ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != _gap).pick_random()))
	var rest := letters.filter(func(l: String) -> bool: return l != letter and ListenManager.real_forms(l).has(_gap))
	rest.shuffle()
	for other: String in rest.slice(0, 2):
		items.append(ListenManager.form_item(other, _gap))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * 220.0, 760.0))
		tile.carries = true
		tile.pressed.connect(_give.bind(tile))
		tile.dropped.connect(func(at: Vector2) -> void:
			var room: Tile = _rooms[_gap]
			if Rect2(room.position, room.size).grow(40.0).has_point(at):
				_give(tile)
			else:
				tile.go_home())
		_tiles.append(tile)


func _ask_again() -> void:
	ask(ROOM_ASKS[_gap], str(_current.get("correct", "")), 2.4)


func _give(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.go_home()
		tile.shake()
		var same := ListenManager.base_id(tile.item) == ListenManager.base_id(item)
		_doel.call("say", "sh_look_arm" if same else dots_line(), "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	tile.still = true
	var room: Tile = _rooms[_gap]
	room.glow = 0.0
	room.queue_redraw()
	var go := create_tween()
	go.tween_property(tile, "position", room.middle() - tile.size * 0.5, 0.25)
	go.tween_callback(func() -> void:
		tile.visible = false
		letter_on(room, item)
		room.hop()
		name_it(item)
		joy(room.middle()))
	go.tween_interval(2.0)
	go.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == item:
			return tile
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["drag", tile.middle(), (_rooms[_gap] as Tile).middle()] if tile and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
