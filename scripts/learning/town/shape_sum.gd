extends "res://scripts/learning/town/shape_game.gd"
## হরফ আর ঘর মিলে কী হয়? - the inventor's machine: a letter goes in on the right, a room is set in the middle, and before anything comes
## out the child says what it will be. Then the machine turns, and shows it.

var _in: Tile
var _room: Tile
var _out: Tile
var _tiles: Array[Tile] = []
var _signs: Array = []
var _plan: Array[String] = []
var _showing := false                  # an example is being shown


func _ready() -> void:
	game_title = "আবিষ্কারকের যন্ত্র"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	_plan.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	rounds_total = mini(6, _plan.size())


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	if _round == 1 and not _showing:
		_showing = true
		_busy = true
		_show_how(question)
		return
	_lay_out(question)


## Once, before the child does it itself: ب goes into the room of the beginning, and comes out with the face it has there.
func _show_how(question: Dictionary) -> void:
	_lay_out({"correct": "02_ba@initial"})
	_retask("আগে দেখো!")
	clear(_tiles)
	_busy = true
	var go := create_tween()
	go.tween_interval(0.7)
	go.tween_callback(func() -> void:
		_in.hop()
		name_it("02_ba"))
	go.tween_interval(0.8)
	go.tween_callback(_room.hop)
	go.tween_interval(0.5)
	go.tween_callback(_in.move_to_front)
	go.tween_property(_in, "position", Vector2(MID + 24.0, 437.0) - _in.size * 0.5, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(_in, "scale", Vector2.ONE * 0.55, 0.7)
	go.tween_interval(0.45)
	go.tween_callback(func() -> void:
		letter_on(_in, "02_ba@initial")      # (in the room it changes)
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		(_signs[2] as Control).visible = false)
	go.tween_interval(0.7)
	go.tween_property(_in, "position", Vector2(MID - 356.0, 432.0) - _in.size * 0.5, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(_in, "scale", Vector2.ONE, 0.8)
	go.tween_callback(func() -> void:
		_in.visible = false
		letter_on(_out, "02_ba@initial")
		_out.hop()
		joy(_out.middle()))
	go.tween_interval(1.6)
	go.tween_callback(func() -> void:
		_lay_out(question)
		_showing = false
		_round_started = _clock
		_ask_again())


func _lay_out(question: Dictionary) -> void:
	clear(_tiles)
	clear(_signs)
	for one: Variant in [_in, _room, _out]:
		if is_instance_valid(one):
			(one as Node).queue_free()
	_busy = false
	_retask("দুটো মিলে কোনটা হবে?")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	_in = new_tile(letter, Vector2(MID + 372.0, 432.0), 206.0)
	_in.still = true
	_room = new_room(ListenManager.form_of(item), Vector2(MID + 24.0, 300.0), Vector2(200, 247))
	_room.still = true
	_out = new_tile("", Vector2(MID - 356.0, 432.0), 226.0)
	_out.still = true
	_out.glow = 1.0
	for one: Array in [["+", MID + 204.0], ["=", MID - 152.0], ["?", MID - 356.0]]:
		var sign_ := Kit.label(one[0], 110, Kit.GREEN)
		sign_.position = Vector2(float(one[1]) - 70.0, 360.0)
		sign_.size = Vector2(140, 140)
		board.add_child(sign_)
		_signs.append(sign_)
	var items: Array[String] = [item]
	for form in ListenManager.real_forms(letter):
		if form != ListenManager.form_of(item):
			items.append(ListenManager.form_item(letter, form))
	var other: String = letters.filter(func(l: String) -> bool: return l != letter).pick_random() if letters.size() > 1 else ""
	if not other.is_empty():
		items.append(ListenManager.form_item(other, ListenManager.form_of(item)))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * 222.0, 760.0), 178.0)
		tile.carries = true
		tile.pressed.connect(_give.bind(tile))
		tile.dropped.connect(func(at: Vector2) -> void:
			if at.distance_to(_out.middle()) < 200.0:
				_give(tile)
			else:
				tile.go_home())
		_tiles.append(tile)


func _ask_again() -> void:
	if _showing:
		return
	ask("sh_sum", str(_current.get("correct", "")), 2.6)


func _give(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.go_home()
		tile.shake()
		_doel.call("say", "sh_look_arm" if ListenManager.base_id(tile.item) == ListenManager.base_id(item) else dots_line(), "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	tile.still = true
	(_signs[2] as Control).visible = false
	var go := create_tween()
	go.tween_property(tile, "position", _out.middle() - tile.size * 0.5, 0.25)
	# The letter goes through its room.
	go.parallel().tween_property(_in, "position", _room.middle() - _in.size * 0.5, 0.35)
	go.parallel().tween_property(_in, "scale", Vector2.ONE * 0.4, 0.35)
	go.tween_callback(func() -> void:
		tile.visible = false
		_in.visible = false
		letter_on(_out, item)
		_out.glow = 0.0
		_out.queue_redraw()
		_out.hop()
		_room.hop()
		name_it(item)
		joy(_out.middle()))
	go.tween_interval(1.9)
	go.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == item:
			return tile
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["drag", tile.middle(), _out.middle()] if tile and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
