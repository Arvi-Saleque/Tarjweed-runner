extends "res://scripts/learning/town/shape_game.gd"
## হরফের চার ঘর (level 2.1 and wherever new letters come) - first the child carries the plain letter from room to room and sees
## how it changes; then the shapes lie mixed in front of the rooms and each has to go home.
## Owner, 2027-01-01: the four faces are one letter, so its name is heard once, when all sit there; whoever wants it sooner or again touches the speaker, or a room that is taken already.
## The rope ties the three joined rooms together: a shape stretches its arm to the rope on the side where a neighbour is.

const TRAY_Y := 760.0

## Told by the level: only the meeting; another game asks for the places (the sewing, the locks).
var meet_only: bool = false

var _rooms: Dictionary = {}            # form -> Tile
var _tiles: Array[Tile] = []
var _teach: Array[String] = []         # rooms still to be visited with the plain letter
var _carried: Tile
var _picked: Tile
var _plan: Array = []                  # [letter, "meet" | "place"]
var _t := 0.0
var _asked := 0                         # the round whose question was said already


func _ready() -> void:
	game_title = "হরফের চার ঘর"
	super._ready()


func _build_board() -> void:
	super._build_board()
	for letter in letters:
		_plan.append([letter, "meet"])
		if letters.size() < 3 and not meet_only:
			_plan.append([letter, "place"])
	if letters.size() >= 3 and not meet_only:
		var mixed := letters.duplicate()
		mixed.shuffle()
		for letter in mixed:
			_plan.append([letter, "place"])
	if letters.size() == 1 and not meet_only:
		_plan.append([letters[0], "place"])
	rounds_total = _plan.size()
	rope(ROOM_Y + 175.0)
	for form in FORMS:
		var room := new_room(form, Vector2(ROOM_X[form], ROOM_Y))
		room.pressed.connect(_on_room.bind(form))
		_rooms[form] = room


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1][0], "choices": letters}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_picked = null
	_busy = false
	var letter := str(question["correct"])
	for form: String in _rooms:
		letter_on(_rooms[form], "")
	if _plan[_round - 1][1] == "meet":
		_retask("হরফটা ঘরে নাও")
		_teach.assign(["isolated"] + Array(ListenManager.real_forms(letter)))
		_carried = _tile_for(letter, Vector2(MID, TRAY_Y))
	else:
		_retask("যার ঘর যেটা, সেখানে দাও")
		_teach.clear()
		var items := all_forms(letter)
		items.shuffle()
		while items == all_forms(letter) and items.size() > 1:
			items.shuffle()
		for i in items.size():
			_tile_for(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * 210.0, TRAY_Y))


func _tile_for(item: String, at: Vector2) -> Tile:
	var tile := new_tile(item, at)
	tile.carries = true
	tile.pressed.connect(_on_tile.bind(tile))
	tile.dropped.connect(_on_drop.bind(tile))
	_tiles.append(tile)
	return tile


func _ask_again() -> void:
	var letter := str(_current.get("correct", "")) if _asked == _round else ""
	_asked = _round
	ask("sh_place" if _teach.is_empty() else "sh_carry", letter, 3.4)


func _on_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	if not _teach.is_empty():          # (a tap is enough: it goes to the room that calls)
		_visit(_teach[0])
		return
	_picked = tile
	tile.hop()


func _on_room(form: String) -> void:
	if _busy or _round_locked:
		return
	if not _teach.is_empty():
		_visit(form)
	elif _picked:
		_try(_picked, form)
	elif not (_rooms[form] as Tile).item.is_empty():
		name_it((_rooms[form] as Tile).item)


func _on_drop(at: Vector2, tile: Tile) -> void:
	for form: String in _rooms:
		var room: Tile = _rooms[form]
		if Rect2(room.position, room.size).grow(34.0).has_point(at):
			if not _teach.is_empty():
				_visit(form)
			else:
				_try(tile, form)
			return
	tile.go_home()


## The plain letter comes into a room, and takes on the face it has there.
func _visit(form: String) -> void:
	if form != _teach[0]:              # (one after the other, as in the book)
		note_slip("room")
		_carried.go_home()
		(_rooms[_teach[0]] as Tile).hop()
		return
	_busy = true
	var letter := str(_current["correct"])
	var room: Tile = _rooms[form]
	var go := create_tween()
	go.tween_property(_carried, "position", room.middle() - _carried.size * 0.5, 0.3).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_property(_carried, "scale", Vector2.ONE * 0.4, 0.3)
	go.tween_callback(func() -> void:
		_carried.visible = false
		letter_on(room, ListenManager.form_item(letter, form))
		room.hop()
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		_doel.call("say", {"isolated": "sh_is_alone", "initial": "sh_is_start", "medial": "sh_is_middle", "final": "sh_is_end"}[form], "", 2.2))
	go.tween_interval(1.9)
	go.tween_callback(func() -> void:
		_teach.pop_front()
		_busy = false
		if _teach.is_empty():
			_all_home(letter)
			return
		_carried.position = _carried.home
		_carried.visible = true
		_carried.scale = Vector2.ONE * 0.4
		create_tween().tween_property(_carried, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


func _try(tile: Tile, form: String) -> void:
	_picked = null
	if ListenManager.form_of(tile.item) != form:
		mark(tile.item, false, ListenManager.form_item(ListenManager.base_id(tile.item), form))
		tile.go_home()
		tile.shake()
		_doel.call("say", "sh_look_arm", "", 3.0)      # (look on which side it stretches its arm)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(tile.item, true)
	_tiles.erase(tile)
	tile.still = true
	var room: Tile = _rooms[form]
	var item := tile.item
	var go := create_tween()
	go.tween_property(tile, "position", room.middle() - tile.size * 0.5, 0.2)
	go.tween_callback(func() -> void:
		tile.queue_free()
		letter_on(room, item)
		room.hop()
		AudioManager.play_impact()
		if _tiles.is_empty():
			_all_home(str(_current["correct"])))


## Four faces, one letter: now it is named, once.
func _all_home(letter: String) -> void:
	if _round_locked:
		return
	_round_locked = true
	_doel.call("hide_help")
	_doel.call("say", "sh_all_one", "", 3.0)
	joy(Vector2(MID, 400))
	var row := create_tween()
	row.tween_interval(1.1)
	for form in FORMS:
		row.tween_callback((_rooms[form] as Tile).hop)
		row.tween_interval(0.28)
	row.tween_callback(name_it.bind(letter))
	row.tween_interval(1.6)
	row.tween_callback(_round_done)


func _choice_control(_letter: String) -> Control:
	if not _teach.is_empty():
		return _rooms[_teach[0]]
	return _rooms[ListenManager.form_of(_tiles[0].item)] if not _tiles.is_empty() else null


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for form: String in _rooms:
		var room: Tile = _rooms[form]
		var calls := not _teach.is_empty() and form == _teach[0] and not _busy or _picked != null and room.item.is_empty()
		room.glow = move_toward(room.glow, (0.6 + 0.4 * sin(_t * 4.0)) if calls else 0.0, delta * 4.0)
		room.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if not _teach.is_empty():
		return ["drag", _carried.middle(), (_rooms[_teach[0]] as Tile).middle()]
	if _tiles.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["drag", _tiles[0].middle(), (_rooms[ListenManager.form_of(_tiles[0].item)] as Tile).middle()]
