extends "res://scripts/learning/town/shape_game.gd"
## কালির রহস্য - ink has run over a leaf. The child wipes it away with a finger, sees a shape come out, and finds whose it is. Everything is
## uncovered before anything is asked: no guessing at a dot that cannot be seen.

const INK_AT := Rect2(560, 300, 540, 290)

var _leaf: Tile
var _tiles: Array[Tile] = []
var _drops: Array = []                 # [middle, radius, life]
var _ink: Control
var _plan: Array[String] = []


func _ready() -> void:
	game_title = "কালির রহস্য"
	super._ready()
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			_plan.append(ListenManager.form_item(letter, form))
	_plan.shuffle()
	rounds_total = mini(5, _plan.size())


func _build_board() -> void:
	super._build_board()
	_ink = Control.new()
	_ink.size = BASE_SIZE
	_ink.position = Vector2.ZERO
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ink.draw.connect(func() -> void:
		for one: Array in _drops:
			if one[2] > 0.0:
				_ink.draw_circle(one[0], one[1] * one[2], Color("1B2A5C"))
		for one: Array in _drops:
			if one[2] > 0.0:
				_ink.draw_circle((one[0] as Vector2) - Vector2(0.28, 0.34) * float(one[1]) * one[2], one[1] * 0.20 * one[2], Color(1, 1, 1, 0.20)))
	board.add_child(_ink)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1], "choices": letters}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_leaf):
		_leaf.queue_free()
	_busy = false
	_retask("আঙুল ঘষে কালি মোছো")
	_leaf = new_tile(str(question["correct"]), INK_AT.get_center(), 276.0)
	_leaf.still = true
	_ink.move_to_front()
	_drops.clear()
	for y in 4:
		for x in 7:
			_drops.append([INK_AT.position + Vector2(50.0 + 73.0 * x + (36.0 if y % 2 else 0.0), 38.0 + 72.0 * y) + Vector2(randf_range(-8, 8), randf_range(-8, 8)), randf_range(56, 66), 1.0])
	_ink.queue_redraw()


func _ask_again() -> void:
	if not _tiles.is_empty():
		ask("sh_whose", "", 2.4)
	else:
		ask("sh_blot", "", 3.0)


func _input(event: InputEvent) -> void:
	if _drops.is_empty() or not _tiles.is_empty() or _busy:
		return
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT or event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_wipe(board.get_global_transform().affine_inverse() * (event as InputEventMouse).position)


func _wipe(at: Vector2) -> void:
	var hit := false
	for one: Array in _drops:
		if one[2] >= 1.0 and at.distance_to(one[0]) < 84.0:
			one[2] = 0.99
			hit = true
	if not hit:
		return
	# When most of it is wiped the rest goes by itself.
	if _drops.filter(func(one: Array) -> bool: return one[2] >= 1.0).size() <= 5:
		for one: Array in _drops:
			one[2] = minf(one[2], 0.99)


func _process(delta: float) -> void:
	super(delta)
	var left := 0
	for one: Array in _drops:
		if one[2] < 1.0:
			one[2] = maxf(0.0, one[2] - delta * 3.2)
		left += int(one[2] > 0.0)
	if not _drops.is_empty():
		_ink.queue_redraw()
		if left == 0:
			_drops.clear()
			_uncovered()


func _uncovered() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	_leaf.hop()
	_retask("এটা কার চেহারা?")
	var item := str(_current["correct"])
	var letter := ListenManager.base_id(item)
	var names: Array[String] = [letter]
	for other in letters + others:
		var base := ListenManager.base_id(other)
		if names.size() < 4 and not names.has(base):
			names.append(base)
	names.shuffle()
	for i in names.size():
		var tile := new_tile(names[i], Vector2(MID + (i - (names.size() - 1) * 0.5) * 214.0, 752.0), 176.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_round_started = _clock
	_ask_again()


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != ListenManager.base_id(item):
		mark(item, false, tile.item)
		tile.shake()
		name_it(tile.item)
		_doel.call("say", "sh_look_dots", "", 2.6)
		if _round_misses >= 2:
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	tile.hop()
	joy(_leaf.middle())
	var on := create_tween()
	on.tween_interval(1.9)
	on.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == ListenManager.base_id(item):
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _tiles.is_empty():
		for one: Array in _drops:
			if one[2] >= 1.0:
				return ["tap", one[0], Vector2.ZERO]
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control(str(_current["correct"])) as Tile).middle(), Vector2.ZERO]
