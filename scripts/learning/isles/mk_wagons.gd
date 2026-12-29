extends "res://scripts/learning/isles/mk_game.gd"
## হরফের ছোট্ট ট্রেন (3.9) - three wagons behind a small engine, the first letter right behind it at the right. One hears the names and seats the letters in their order; then one
## couples the wagons: a hook where two letters hold hands, none where the rule of the six leaves a gap. All of them stay one train: a gap is no mistake.

const ENGINE := preload("res://assets/premium/ui/play/T_TownEngine.webp")
const WAGON := preload("res://assets/premium/ui/play/T_TownWagon.webp")
const WIDE := 236.0
const FIRST := 960.0                      # the middle of the first wagon
const FLOOR := 640.0
var _train: Control
var _hooks: Control
var _chips: Array[Tile] = []
var _seats: Array[Tile] = []
var _held: Array[bool] = []               # where the child has put a hook
var _next := 0
var _coupling := false
var _go: Tile
var _made: Control


func _ready() -> void:
	game_title = "হরফের ছোট্ট ট্রেন"
	super._ready()
	items = Positions.rotate(items, fresh.filter(func(id: String) -> bool: return Murakkab.letters(id).size() == 3 and not CLEAN.has(id)))
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(1010, 236, 330, 200)).name = "Leaf"
	_train = Control.new()
	_train.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_train)
	_hooks = Control.new()
	_hooks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hooks.draw.connect(_draw_hooks)
	_go = Tile.new().setup(CHIP, Vector2(150, 150))
	_go.put(Vector2(MID, 806))
	var tick := Kit.pic("s_check", Vector2(88, 88), Vector2(31, 28))
	tick.modulate = Kit.GREEN
	_go.add_child(tick)
	_go.pressed.connect(_check)
	board.add_child(_go)


func _start_round(question: Dictionary) -> void:
	clear(_chips)
	clear(_seats)
	for one in _train.get_children():
		if one != _hooks:
			one.queue_free()
	if is_instance_valid(_made):
		_made.queue_free()
	_train.position.x = 0.0
	_go.visible = false
	_busy = false
	_coupling = false
	_next = 0
	_held.clear()
	var ids := Murakkab.letters(str(question["correct"]))
	task("শুনে হরফ তোলো")
	var engine := add_picture(ENGINE, Rect2(FIRST + WIDE * 0.5 - 6.0, FLOOR - 150.0, 250, 190), _train)
	engine.flip_h = true
	for i in ids.size():
		add_picture(WAGON, Rect2(_seat(i).x - WIDE * 0.5 + 4.0, FLOOR - 188.0, WIDE - 8.0, 228), _train)
		var seat := Tile.new().setup(TILE, Vector2(138, 138))
		seat.still = true
		seat.modulate.a = 0.5
		seat.put(_seat(i))
		_train.add_child(seat)
		_seats.append(seat)
		if i > 0:
			_held.append(false)
	if _hooks.get_parent():
		_hooks.get_parent().remove_child(_hooks)
	_train.add_child(_hooks)
	_light()
	var bag: Array[String] = ids.duplicate()
	bag.append_array(rivals(ids[0], ids, 1))
	bag.shuffle()
	for i in bag.size():
		var chip := new_tile(bag[i], Vector2(MID + ((bag.size() - 1) * 0.5 - i) * 200.0, 806), 146.0)
		chip.carries = true
		chip.pressed.connect(_take.bind(chip))
		chip.dropped.connect(func(at_: Vector2) -> void:
			if at_.y < 710.0:
				_take(chip)
			else:
				chip.go_home())
		_chips.append(chip)
	if _round == 1:
		_doel.call("say", "mk_wagons", "", 3.6)


func _seat(i: int) -> Vector2:
	return Vector2(FIRST - WIDE * i, FLOOR - 92.0)


func _light() -> void:
	for i in _seats.size():
		_seats[i].glow = 1.0 if i == _next else 0.0
		_seats[i].queue_redraw()


func _take(chip: Tile) -> void:
	if _busy or _round_locked or _coupling or _next >= _seats.size():
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	answered(item, _next, chip.item == ids[_next], true, false, chip.item)
	if chip.item != ids[_next]:
		mark(item, false, "")
		chip.go_home()
		chip.shake()
		_doel.call("say", "mk_other_place" if ids.has(chip.item) else VoiceLinesScript.pick_try_again(), "", 2.0)
		name_it(ids[_next])
		if _round_misses >= help_after():
			_give_hint()
		return
	_doel.call("hide_help")
	name_it(chip.item)
	AudioManager.play_ui_sound(AudioManager.ui_release)
	chip.still = true
	chip.carries = false
	_chips.erase(chip)
	chip.reparent(_train)
	var in_ := chip.create_tween().set_parallel()
	in_.tween_property(chip, "position", _seat(_next) - chip.size * 0.5, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	in_.tween_property(chip, "scale", Vector2.ONE * 0.94, 0.3)
	_next += 1
	_light()
	if _next == ids.size():
		_couple.call_deferred()


func _couple() -> void:
	await wait(0.6)
	if not is_inside_tree():
		return
	for chip in _chips:
		create_tween().tween_property(chip, "modulate:a", 0.0, 0.25)
	_coupling = true
	_go.visible = true
	_train.move_child(_hooks, -1)
	task("কে কার হাত ধরবে? ছুঁয়ে জোড়ো")
	if _round <= 2:
		_doel.call("say", "mk_couple", "", 4.0)


## The middle of the hook between wagon i and the next.
func _hook(i: int) -> Vector2:
	return Vector2(FIRST - WIDE * (i + 0.5), FLOOR + 4.0)


func _input(event: InputEvent) -> void:
	if not _coupling or _busy or _round_locked or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	for i in _held.size():
		if at_.distance_to(_hook(i)) < 92.0:
			_held[i] = not _held[i]
			AudioManager.play_ui_sound(AudioManager.ui_release if _held[i] else AudioManager.ui_click)


func _process(delta: float) -> void:
	super._process(delta)
	if _hooks:
		_hooks.queue_redraw()


func _draw_hooks() -> void:
	if not _coupling and not _round_locked:
		return
	for i in _held.size():
		var c := _hook(i)
		if _coupling:
			_hooks.draw_circle(c, 50.0 + 3.0 * sin(_clock * 4.0), Color(1.0, 0.98, 0.88, 0.92), true, -1.0, true)
			_hooks.draw_arc(c, 50.0, 0.0, TAU, 40, Color("E8A92B") if _held[i] else Color("A98A5C"), 6.0, true)
		if _held[i]:
			_hooks.draw_line(c - Vector2(30, 0), c + Vector2(30, 0), Color("B57A12"), 22.0, true)
			_hooks.draw_line(c - Vector2(30, 0), c + Vector2(30, 0), Color("F2B93A"), 14.0, true)
			_hooks.draw_circle(c, 13.0, Color("B57A12"), true, -1.0, true)
		else:
			for side: float in [-1.0, 1.0]:
				_hooks.draw_line(c + Vector2(side * 36, 0), c + Vector2(side * 18, 0), Color("8C6A33"), 13.0, true)


func _wrong_hook() -> int:
	var gaps := Murakkab.gaps(str(_current["correct"]))
	for i in _held.size():
		if _held[i] == gaps.has(i):
			return i
	return -1


func _check() -> void:
	if not _coupling or _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var wrong := _wrong_hook()
	if wrong >= 0:
		mark(item, false, "")
		_doel.call("say", "mk_no_hand" if _held[wrong] else "mk_hold_here", "", 3.0)
		_seats[wrong].shake()
		_seats[wrong + 1].shake()
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_coupling = false
	_doel.call("hide_help")
	mark(item, true)
	_depart.call_deferred(item)


func _depart(item: String) -> void:
	_go.visible = false
	_made = word(item, Vector2(1175, 336), Vector2(250, 140), 170.0)
	_made.call("hop")
	joy(Vector2(1175, 336))
	await hear(item)
	if not Murakkab.gaps(item).is_empty():
		await say("mk_same_word", 3.6)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	go.tween_property(_train, "position:x", 1500.0, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await go.finished
	_round_done()


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	if _coupling:
		var wrong := _wrong_hook()
		return _seats[wrong] if wrong >= 0 else _go
	for chip in _chips:
		if is_instance_valid(chip) and _next < ids.size() and chip.item == ids[_next]:
			return chip
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _coupling:
		var wrong := _wrong_hook()
		return ["tap", _hook(wrong) if wrong >= 0 else _go.middle(), Vector2.ZERO]
	var chip := _choice_control("") as Tile
	return ["tap", chip.middle(), Vector2.ZERO] if chip else ["", Vector2.ZERO, Vector2.ZERO]
