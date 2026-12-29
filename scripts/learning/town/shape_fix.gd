extends "res://scripts/learning/town/shape_game.gd"
## কে ভুল ঘরে? - three joined rooms, and in one of them somebody sits who belongs in another. The child finds that room (its
## arm does not reach the rope, or reaches into nothing), and then sends in the right face.

var _rooms: Dictionary = {}
var _tiles: Array[Tile] = []
var _bad: String = ""                  # the room with the wrong face
var _found := false
## Told by the level: the plain letter has its room too (four rooms); the first round is then about two of them only.
var with_alone: bool = false
## Told by the level: the scribe lays out four faces on his sheet, and one is wrong: it belongs into another room, or it has the dots of
## another letter (only true letters are shown).
var scribe: bool = false
var _wrong := ""                       # the wrong face
const PAPER := preload("res://assets/premium/ui/play/T_PaperBed.webp")


func _ready() -> void:
	game_title = "কে ভুল ঘরে?" if not scribe else "লেখকের ভুল"
	with_alone = with_alone or scribe
	super._ready()
	letters.assign(letters.filter(func(l: String) -> bool: return ListenManager.is_connector(l)))
	rounds_total = clampi(letters.size() + 1, 3, 4) if not scribe else 5


func _build_board() -> void:
	if scribe:
		add_picture(PAPER, Rect2(255, 226, 1150, 662))
	else:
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
	var few := with_alone and not scribe and _round == 1
	var beside: String = FORMS.filter(func(f: String) -> bool: return f != _bad and f != "isolated").pick_random()
	_busy = true
	var lay := create_tween()          # (Doel sets them in, one after the other)
	for form in FORMS:
		if not _rooms.has(form):
			continue
		var there := form
		if form == _bad:
			there = [["medial", "final"], ["initial", "final"], ["initial", "medial"]][FORMS.find(form) - 1].pick_random()
			_wrong = ListenManager.form_item(letter, there)
			if scribe and _round % 2 == 1 and not _twin(letter).is_empty():   # (this time it is the dots)
				_wrong = ListenManager.form_item(_twin(letter), form)
		var room: Tile = _rooms[form]
		letter_on(room, "")
		room.still = few and form != _bad and form != beside
		room.modulate.a = 0.35 if room.still else 1.0
		if room.still:
			continue
		lay.tween_callback(func() -> void:
			letter_on(room, ListenManager.form_item(letter, form) if form != _bad else _wrong)
			room.hop()
			AudioManager.play_impact())
		lay.tween_interval(0.35)
	lay.tween_callback(func() -> void:
		_busy = false
		_round_started = _clock)
	_retask("কোন ঘরে ভুল হরফ বসেছে?")


func _ask_again() -> void:
	if with_alone and _round == 1 and not _round_missed and not _found:
		_doel.call("say", "sh_fix_doel" if not scribe else "sh_fix_scribe", "", 3.8)
		name_it(str(_current.get("correct", "")))
		return
	ask("sh_fix_find" if not _found else ROOM_ASKS[_bad], "" if not _found else str(_current.get("correct", "")), 3.0)


func _on_room(form: String) -> void:
	if _busy or _round_locked or _found:
		return
	var letter := str(_current["correct"])
	var room: Tile = _rooms[form]
	if form != _bad:
		mark(ListenManager.form_item(letter, _bad), false, ListenManager.form_item(letter, form), "", Skills.ERROR)
		room.shake()
		_doel.call("say", "sh_look_arm", "", 3.0)
		if _round_misses >= help_after():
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
	if scribe and not _twin(letter).is_empty():
		items.append(ListenManager.form_item(_twin(letter), _bad))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * (240.0 if items.size() < 4 else 206.0), 760.0))
		tile.carries = true
		tile.pressed.connect(_on_tile.bind(tile))
		tile.dropped.connect(_on_drop.bind(tile))
		_tiles.append(tile)


## The letter with the same body and other dots ("": none).
func _twin(letter: String) -> String:
	const Dots = preload("res://scripts/learning/town/shape_dots.gd")
	if not Dots.DOTS.has(letter):
		return ""
	var out: Array = Dots.DOTS.keys().filter(func(id: String) -> bool: return id != letter and Dots.DOTS[id][0] == Dots.DOTS[letter][0] and not id in ["25_nun", "28_ya"])
	return "" if out.is_empty() else str(out[posmod(_round, out.size())])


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
		if ListenManager.base_id(tile.item) != ListenManager.base_id(want):
			name_it(tile.item)
		_doel.call("say", "sh_look_arm" if ListenManager.base_id(tile.item) == ListenManager.base_id(want) else dots_line(), "", 3.0)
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
		joy(room.middle())
		if scribe:
			_show_large(want, room))
	go.tween_interval(3.0 if scribe else 2.2)
	go.tween_callback(_round_done)


## The corrected letter comes forward once, large, and goes back into its room.
func _show_large(item: String, room: Tile) -> void:
	var big := new_tile(item, room.middle(), 330.0)
	big.still = true
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big.scale = Vector2.ONE * 0.3
	big.glow = 1.0
	var mid := Vector2(MID, 560.0)
	var go := create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_property(big, "position", mid - big.size * 0.5, 0.4)
	go.parallel().tween_property(big, "scale", Vector2.ONE, 0.4)
	go.tween_interval(1.3)
	go.tween_property(big, "position", room.middle() - big.size * 0.5, 0.4).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(big, "scale", Vector2.ONE * 0.3, 0.4)
	go.tween_callback(big.queue_free)


func _choice_control(_letter: String) -> Control:
	if not _found:
		return _rooms.get(_bad)
	for tile in _tiles:
		if tile.item == ListenManager.form_item(str(_current["correct"]), _bad):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _bad.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to: Tile = _rooms[_bad]
	return ["tap", to.middle(), Vector2.ZERO] if not _found else ["drag", (_choice_control("") as Tile).middle(), to.middle()]
