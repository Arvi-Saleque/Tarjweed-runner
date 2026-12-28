extends "res://scripts/learning/town/shape_game.gd"
## কে ভুল ঘরে? - three joined rooms, and in one of them somebody sits who belongs in another. The child finds that room (its
## arm does not reach the rope, or reaches into nothing), and then sends in the right face.

var _rooms: Dictionary = {}
var _tiles: Array[Tile] = []
var _bad: String = ""                  # the room with the wrong face
var _found := false
## Told by the level: the plain letter has its room too (four rooms); the first round is then about two of them only.
var with_alone: bool = false


func _ready() -> void:
	game_title = "কে ভুল ঘরে?"
	super._ready()
	letters.assign(letters.filter(func(l: String) -> bool: return ListenManager.is_connector(l)))
	rounds_total = clampi(letters.size() + 1, 3, 4)


func _build_board() -> void:
	super._build_board()
	rope(ROOM_Y + 175.0, MID - 350.0 if not with_alone else ROOM_X["final"], MID + 350.0 if not with_alone else ROOM_X["initial"])
	for i in (4 if with_alone else 3):
		var form: String = FORMS[i if with_alone else i + 1]
		var room := new_room(form, Vector2(MID + 350.0 - 350.0 * i, ROOM_Y) if not with_alone else Vector2(ROOM_X[form], ROOM_Y))
		room.pressed.connect(_on_room.bind(form))
		_rooms[form] = room


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_busy = false
	_found = false
	var letter := str(question["correct"])
	var before := _bad
	while _bad == before:
		_bad = FORMS[randi_range(1, 3)]
	var few := with_alone and _round == 1
	var beside: String = FORMS.filter(func(f: String) -> bool: return f != _bad and f != "isolated").pick_random()
	_busy = true
	var lay := create_tween()          # (Doel sets them in, one after the other)
	for form in FORMS:
		if not _rooms.has(form):
			continue
		var there := form
		if form == _bad:
			there = [["medial", "final"], ["initial", "final"], ["initial", "medial"]][FORMS.find(form) - 1].pick_random()
		var room: Tile = _rooms[form]
		letter_on(room, "")
		room.still = few and form != _bad and form != beside
		room.modulate.a = 0.35 if room.still else 1.0
		if room.still:
			continue
		lay.tween_callback(func() -> void:
			letter_on(room, ListenManager.form_item(letter, there))
			room.hop()
			AudioManager.play_impact())
		lay.tween_interval(0.35)
	lay.tween_callback(func() -> void:
		_busy = false
		_round_started = _clock)
	_retask("কোন ঘরে ভুল হরফ বসেছে?")


func _ask_again() -> void:
	if with_alone and _round == 1 and not _round_missed and not _found:
		_doel.call("say", "sh_fix_doel", "", 3.6)
		return
	ask("sh_fix_find" if not _found else ROOM_ASKS[_bad], "" if not _found else str(_current.get("correct", "")), 3.0)


func _on_room(form: String) -> void:
	if _busy or _round_locked or _found:
		return
	var letter := str(_current["correct"])
	var room: Tile = _rooms[form]
	if form != _bad:
		mark(ListenManager.form_item(letter, _bad), false, ListenManager.form_item(letter, form))
		room.shake()
		_doel.call("say", "sh_look_arm", "", 3.0)
		if _round_misses >= 2:
			_give_hint()
		return
	_found = true
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var gone := room.letter
	create_tween().tween_property(gone, "modulate:a", 0.0, 0.3)
	room.item = ""
	_retask("ঠিক চেহারাটা এই ঘরে দাও")
	_ask_again()
	var items: Array[String] = []
	for f in ["initial", "medial", "final"]:
		items.append(ListenManager.form_item(letter, f))
	items.shuffle()
	for i in 3:
		var tile := new_tile(items[i], Vector2(MID + (i - 1) * 240.0, 760.0))
		tile.carries = true
		tile.pressed.connect(_on_tile.bind(tile))
		tile.dropped.connect(_on_drop.bind(tile))
		_tiles.append(tile)


func _on_drop(at: Vector2, tile: Tile) -> void:
	var room: Tile = _rooms[_bad]
	if Rect2(room.position, room.size).grow(40.0).has_point(at):
		_on_tile(tile)
	else:
		tile.go_home()


func _on_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var want := ListenManager.form_item(str(_current["correct"]), _bad)
	if tile.item != want:
		mark(want, false, tile.item)
		tile.go_home()
		tile.shake()
		_doel.call("say", "sh_look_arm", "", 3.0)
		return
	mark(want, true)
	_round_locked = true
	_doel.call("hide_help")
	tile.still = true
	var room: Tile = _rooms[_bad]
	var go := create_tween()
	go.tween_property(tile, "position", room.middle() - tile.size * 0.5, 0.25)
	go.tween_callback(func() -> void:
		tile.visible = false
		letter_on(room, want)
		room.hop()
		name_it(want)
		joy(room.middle()))
	go.tween_interval(2.2)
	go.tween_callback(_round_done)


func _choice_control(_letter: String) -> Control:
	if not _found:
		return _rooms.get(_bad)
	for tile in _tiles:
		if ListenManager.form_of(tile.item) == _bad:
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _bad.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to: Tile = _rooms[_bad]
	return ["tap", to.middle(), Vector2.ZERO] if not _found else ["drag", (_choice_control("") as Tile).middle(), to.middle()]
