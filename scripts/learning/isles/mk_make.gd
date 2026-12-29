extends "res://scripts/learning/isles/mk_game.gd"
## হাত ধরো বন্ধু - a murakkab is heard name by name, and the child makes it: the letters are taken from the row below, the first one to the right place. Each
## changes into its joined shape as it takes hold of the other. The first round shows what is to come; later the ear is enough.

## What a set of letters is made on (told by a game built on this one).
## Told by the level: [list of Revision, how many it holds, from which on].
var personal: Array = []
const TRAY := preload("res://assets/premium/ui/play/T_TownTray.webp")
var slots_at := Vector2(MID, 420.0)
var slot_gap := 250.0
var place_size := 210.0
var slots_room := 960.0                  # so much room there is for all places together
var chips_room := 960.0
var chips_y := 756.0
var chip_art: Texture2D = TILE
var chip_size := 168.0
var first_line := "mk_make_first"
var show_model := 1                      # so many rounds have a small picture of the whole
var done_wait := 1.5
var made_hue := MkWord.INK
## What was made does something in the place itself: paper and tray step aside meanwhile, so that it is seen.
var shows_place := false
var _slots: Array[Tile] = []
var _chips: Array[Tile] = []
var _next := 0
var _step := 250.0
var _place := 210.0
var _made: Control
var _model: Tile
## A name of Allah is never put together out of pieces: it stands there whole, and the letter that is heard and touched begins to shine in it.
var _whole := false


func _ready() -> void:
	if game_title.is_empty():
		game_title = "হাত ধরো বন্ধু"
	super._ready()
	if activity_id == "mk_make":           # (the plain game: its sisters build something of their own out of what the level tells them)
		items = Positions.rotate(items, fresh.filter(func(id: String) -> bool: return not CLEAN.has(id)))
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(330, 240, 1000, 390))
	add_picture(TRAY, Rect2(330, 660, 1000, 214))


func _start_round(question: Dictionary) -> void:
	clear(_slots)
	clear(_chips)
	if is_instance_valid(_made):
		_made.queue_free()
	if is_instance_valid(_model):
		_model.queue_free()
	_busy = false
	_next = 0
	_put_away(true, 1.0)
	_put_away(false, 1.0)
	var item := str(question["correct"])
	var ids := Murakkab.letters(item)
	_whole = MkWord.WHOLE.has(item)
	task("শুনে হরফ ছোঁও" if _whole else "শুনে হরফ বসাও")
	if ids.size() > 4 and slots_at.y == 420.0:      # (so many places need the whole breadth: under the small picture of the whole)
		slots_at.y = 506.0
	_step = minf(slot_gap, slots_room / ids.size())
	_place = minf(place_size, _step - 12.0)
	if _whole:
		_made = word(item, slots_at, Vector2(minf(slots_room - 20.0, 210.0 * ids.size()), place_size * 1.1), place_size * 1.1, null, made_hue)
	for i in 0 if _whole else ids.size():
		var slot := Tile.new().setup(chip_art, Vector2(_place, _place))
		slot.still = true
		slot.modulate = Color(1, 1, 1, 0.42)
		slot.put(slots_at + Vector2(((ids.size() - 1) * 0.5 - i) * _step, 0.0))
		board.add_child(slot)
		_slots.append(slot)
	_light_slot()
	var models: int = show_model if graded() else ([9, 2, show_model, show_model, 0][_help] if show_model == 1 else show_model)
	if _round <= models and not _whole:
		_model = word_tile(item, Vector2(MID + 400.0, 330.0), Vector2(150, 150))
		_model.still = true
		_model.modulate.a = 0.92
	var bag: Array[String] = ids.duplicate()
	bag.append_array(rivals(ids[0], ids, 1))
	if graded() or _help > 0:
		bag.append_array(rivals(ids[-1], bag, 1))
	if not graded() and _help >= 3 and ids.size() < 5:
		bag.append_array(rivals(ids[1], bag, 1))
	bag.shuffle()
	var step := minf(chip_size + 56.0, chips_room / bag.size())
	for i in bag.size():
		var chip := new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * step, chips_y), minf(chip_size, step - 14.0), chip_art)
		chip.carries = true
		chip.pressed.connect(_take.bind(chip))
		chip.dropped.connect(func(at: Vector2) -> void:
			if at.y < chips_y - 110.0:
				_take(chip)
			else:
				chip.go_home())
		_chips.append(chip)
	_lines(item)


## The empty tray and leaf do not stay lying there: they go when nothing is on them and come back with the next letters.
func _put_away(tray: bool, alpha: float) -> void:
	if not IslePlan.polished():
		return
	for one in board.get_children():
		if one is TextureRect and (one as TextureRect).texture == (TRAY if tray else PAPER):
			create_tween().tween_property(one, "modulate:a", alpha, 0.25)


## What is said when a round begins.
func _lines(item: String) -> void:
	if _round == 1:
		_doel.call("say", "mk_make_all" if first_line == "mk_make_first" and Murakkab.letters(item).size() > 2 else first_line, "", 3.6)
	elif item == "mk_15_1_6":
		_doel.call("say", "mk_lam_alif_1", "", 4.2)


func _light_slot() -> void:
	for i in _slots.size():
		_slots[i].glow = 1.0 if i == _next else 0.0
		_slots[i].queue_redraw()


func _take(chip: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	answered(item, _next, chip.item == ids[_next], true, _whole or is_instance_valid(_model), chip.item)      # (a picture of the whole can be copied)
	if chip.item != ids[_next]:
		mark(item, false, _with_letter(ids, chip.item))
		chip.go_home()
		chip.shake()
		if ids.has(chip.item):
			_doel.call("say", "mk_other_place", "", 2.6)     # (right letter, but it comes later)
		else:
			_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		name_it(ids[_next])
		if _round_misses >= help_after():
			_give_hint()
		return
	_doel.call("hide_help")
	name_it(chip.item)
	AudioManager.play_ui_sound(AudioManager.ui_release)
	chip.still = true
	chip.carries = false
	var to: Vector2 = _made.position + (_made.call("middle_of", _next) as Vector2) if _whole else _slots[_next].middle()
	create_tween().tween_property(chip, "position", to - chip.size * 0.5, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_chips.erase(chip)
	if _whole:
		_made.call("paint", _next, MkWord.SHINE)
		var gone := chip.create_tween()
		gone.tween_property(chip, "modulate:a", 0.0, 0.3)
		gone.tween_callback(chip.queue_free)
	else:
		_slots[_next].set_meta("chip", chip)
	_next += 1
	_light_slot()
	if _next == ids.size():
		_round_locked = true
		mark(item, true)
		_join.call_deferred()


## For the look back: the murakkab one would have made with that letter, when there is one.
func _with_letter(ids: Array[String], wrong: String) -> String:
	for other in fresh + known:
		var theirs := Murakkab.letters(other)
		if theirs.size() == ids.size() and theirs[_next] == wrong:
			return other
	return ""


## The letters let go of their tiles, take hands and are one.
func _join() -> void:
	var item := str(_current["correct"])
	await wait(0.55)
	if not is_inside_tree():
		return
	if not _whole:
		_made = word(item, slots_at, Vector2(minf(slots_room - 20.0, 210.0 * _slots.size()), place_size * 1.1), place_size * 1.1, null, made_hue)
		_made.set("gap", _step)
		_made.call("set_apart", 1.0)
	for slot in _slots:
		var chip: Tile = slot.get_meta("chip")
		chip.letter.visible = false
		for one: Control in [slot, chip]:
			create_tween().tween_property(one, "modulate:a", 0.0, 0.35)
	for chip in _chips:
		create_tween().tween_property(chip, "modulate:a", 0.0, 0.3)
	_put_away(true, 0.0)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if _whole:
		await wait(0.4)
	else:
		await (_made.call("join", 0.8) as Tween).finished
	if not is_inside_tree():
		return
	_made.call("hop")
	joy(slots_at)
	if item == "mk_15_1_6":
		await say("mk_lam_alif_2", 2.2)
	await hear(item)
	if shows_place:
		_aside(0.0)
	await _done(item)
	await wait(done_wait)
	if _round == rounds_total:
		await _all_done()
	elif shows_place:
		_aside(1.0)
	for slot in _slots:
		if slot.has_meta("chip") and is_instance_valid(slot.get_meta("chip")):
			(slot.get_meta("chip") as Node).queue_free()
	_round_done()


func _aside(alpha: float) -> void:
	if alpha == 0.0 and is_instance_valid(_made):      # (what was made has been seen and heard; without its paper it would stand over the place)
		create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	for one in board.get_children():
		if one is TextureRect:
			create_tween().tween_property(one, "modulate:a", alpha, 0.3)


## Something of the game's own happens for every murakkab made.
func _done(_item: String) -> void:
	pass


## And something when all are made.
func _all_done() -> void:
	pass


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for chip in _chips:
		if is_instance_valid(chip) and _next < ids.size() and chip.item == ids[_next]:
			return chip
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var chip := _choice_control("") as Tile
	return ["tap", chip.middle(), Vector2.ZERO] if chip else ["", Vector2.ZERO, Vector2.ZERO]
