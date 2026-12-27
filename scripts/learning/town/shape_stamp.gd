extends "res://scripts/learning/town/shape_game.gd"
## গোপন সিলমোহর - a seal is pressed into red wax: its mark is seen for a few breaths, then the letter is folded shut. Which of the seals
## was it? The eye has to keep the whole shape, its body and its dots. A second look is always to be had.

const WAX := Color("B3261E")

var _tiles: Array[Tile] = []
var _wax: Tile
var _look: Button
var _plan: Array[String] = []


func _ready() -> void:
	game_title = "গোপন সিলমোহর"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	rounds_total = mini(5, _plan.size())


func _build_board() -> void:
	super._build_board()
	_look = Kit.RoundButton.new().setup("purple", 104.0, "s_play", 0.6)
	_look.position = Vector2(1130, 366)
	_look.pressed.connect(func() -> void:
		if not _busy and not _round_locked:
			_round_hinted = true
			_press_seal(2.2))
	board.add_child(_look)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_wax):
		_wax.queue_free()
	var item := str(question["correct"])
	_retask("সিলের ছাপটা মনে রাখো")
	_wax = Tile.new().setup(CHIP, Vector2(300, 300))
	_wax.still = true
	_wax.put(Vector2(MID, 440))
	_wax.picture.modulate = Color(1.0, 0.42, 0.38)
	board.add_child(_wax)
	_press_seal(2.6)


## The mark is there, then the wax is smooth again.
func _press_seal(seconds: float) -> void:
	_busy = true
	_look.visible = false
	var item := str(_current["correct"])
	letter_on(_wax, item, WAX.darkened(0.25))
	_wax.hop()
	AudioManager.play_impact()
	for tile in _tiles:
		tile.visible = false
	var on := create_tween()
	on.tween_interval(seconds)
	on.tween_callback(func() -> void:
		letter_on(_wax, "")
		_busy = false
		_look.visible = true
		_retask("কোন সিলের ছাপ ছিল?")
		if _tiles.is_empty():
			_put_seals(item)
		for tile in _tiles:
			tile.visible = true
			tile.hop()
		_doel.call("say", "sh_stamp_which", "", 2.4))


func _put_seals(item: String) -> void:
	var letter := ListenManager.base_id(item)
	var items: Array[String] = [item]
	items.append(ListenManager.form_item(letter, ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != ListenManager.form_of(item)).pick_random()))
	for other in letters:
		if other != letter and items.size() < 4:
			items.append(ListenManager.form_item(other, ListenManager.form_of(item)))
			if items.size() < 4:
				items.append(ListenManager.form_item(other, ListenManager.form_of(items[1])))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * 232.0, 746.0), 196.0, CHIP)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)


func _ask_again() -> void:
	if _busy:
		ask("sh_stamp_look", "", 2.4)
	else:
		ask("sh_stamp_which", "", 2.4)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.shake()
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		_press_seal(2.4)
		return
	mark(item, true)
	_round_locked = true
	_look.visible = false
	letter_on(_wax, item, WAX.darkened(0.25))
	_wax.hop()
	tile.hop()
	name_it(item)
	joy(_wax.middle())
	var on := create_tween()
	on.tween_interval(1.9)
	on.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == item:
			return tile
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile and tile.visible and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
