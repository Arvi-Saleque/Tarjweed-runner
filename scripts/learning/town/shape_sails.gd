extends "res://scripts/learning/town/shape_game.gd"
## নদীতে পাল উদ্ধার (2.3) - the child sits in the boat itself. The lost sails float ahead, each with a face; Doel says which one is wanted. A touch on
## a sail (or a swipe to the side) steers the boat there. The boat waits as long as the child looks. A wrong sail slips back into the
## water; the right one is pulled in and lies in the boat.

const SAIL := preload("res://assets/premium/ui/play/T_TownSail.webp")
const LANES := [4.5, 0.0, -4.5]
const FAR := -4.0
const NEAR := 2.6
const BOAT := Vector3(0.0, -0.42, 9.6)

var _sails: Array[Dictionary] = []     # {tile, at, item, back}
var _boat: Node3D
var _lane := 1
var _asked: Array[String] = []
var _haul: Array[Tile] = []
var _t := 0.0
var _from := Vector2.INF


func _ready() -> void:
	game_title = "পাল উদ্ধার"
	super._ready()
	for i in letters.size() * 2:
		_asked.append(ListenManager.form_item(letters[i % letters.size()], ["initial", "medial", "final"][(i + i / letters.size()) % 3]))
	_asked.shuffle()
	rounds_total = _asked.size()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = load("res://scripts/learning/town/town_river.gd").build(stage, true)
	stage.call("look", Vector3(0.0, 4.9, 16.6), Vector3(0.0, 1.1, -2.0), 42.0)
	_boat = Node3D.new()
	_boat.position = BOAT
	stage.world.add_child(_boat)
	place.put("town_rowboat", Vector3.ZERO, 0.92, 0.0, _boat)
	place.hero.reparent(_boat, false)
	place.hero.position = Vector3(0.0, 0.22, 0.9)
	place.hero.rotation.y = PI
	Stage3D.play_anim(place.hero, ["Sit", "Idle"] as Array[String])
	place.doel.reparent(_boat, false)
	place.doel.position = Vector3(1.15, 0.75, 0.2)
	place.doel.rotation.y = PI * 0.75
	_scene3d = stage
	_child3d = null
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_PASS
	board.gui_input.connect(_on_water)
	_root.add_child(board)


func _build_header() -> void:
	super._build_header()
	(func() -> void: _doel.set("bubble_offset", Vector2(-250, -470))).call_deferred()


## A swipe to the side changes the lane, too.
func _on_water(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var at := (event as InputEventMouseButton).position
		if (event as InputEventMouseButton).pressed:
			_from = at
		elif _from != Vector2.INF:
			var way := at - _from
			_from = Vector2.INF
			if absf(way.x) > 90.0 and not _busy and not _round_locked:
				_lane = clampi(_lane + (-1 if way.x > 0.0 else 1), 0, 2)
				_steer(LANES[_lane], 0.5)


func _steer(x: float, seconds: float) -> void:
	var lean := signf(x - _boat.position.x)
	var go := create_tween()
	go.tween_property(_boat, "position:x", x, seconds).set_trans(Tween.TRANS_SINE)
	var turn := create_tween()
	turn.tween_property(_boat, "rotation:y", -0.28 * lean, seconds * 0.4)
	turn.tween_property(_boat, "rotation:y", 0.0, seconds * 0.6)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	for one in _sails:
		if is_instance_valid(one["tile"]):
			(one["tile"] as Node).queue_free()
	_sails.clear()
	_busy = false
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	_retask({"initial": "শুরুর চেহারার পাল তোলো", "medial": "মাঝের চেহারার পাল তোলো", "final": "শেষের চেহারার পাল তোলো"}[ListenManager.form_of(item)])
	var items: Array[String] = [item]
	items.append(ListenManager.form_item(letter, ["initial", "medial", "final"].filter(func(f: String) -> bool: return f != ListenManager.form_of(item)).pick_random()))
	var brothers := letters.filter(func(l: String) -> bool: return l != letter)
	items.append(ListenManager.form_item(brothers.pick_random(), ListenManager.form_of(item)))
	items.shuffle()
	for i in 3:
		var tile := Tile.new().setup(SAIL, Vector2(300, 240))
		_put_letter(tile, items[i])
		tile.pressed.connect(_on_sail.bind(i))
		board.add_child(tile)
		_sails.append({"tile": tile, "at": Vector3(LANES[i], -0.5, FAR - 1.5 * i), "item": items[i], "taken": false, "sink": 0.0})
	for one in _haul:
		one.move_to_front()
	_process(0.0)


func _put_letter(tile: Tile, item: String) -> void:
	tile.item = item
	tile.letter = make_letter(letter_text(item), tile.size * Vector2(0.5, 0.605), tile.size * Vector2(0.40, 0.36), Kit.INK)
	tile.add_child(tile.letter)


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	if _round == 1 and not _round_missed and _clock - _round_started < 1.0:
		_doel.call("say", "sh_sails", "", 3.4)
		name_it(item)
		return
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.6)


func _on_sail(i: int) -> void:
	if _busy or _round_locked:
		return
	var one := _sails[i]
	var item := str(_current["correct"])
	_busy = true
	_lane = i
	_steer(LANES[i], 0.8)
	var right: bool = one["item"] == item
	mark(item, right, "" if right else one["item"])
	if right:
		_round_locked = true
		_doel.call("hide_help")
	var go := create_tween()
	go.tween_method(func(f: float) -> void: one["at"] = Vector3(LANES[i], -0.5, lerpf(NEAR, 5.4, f)), 0.0, 1.0, 0.9)
	if not right:
		go.tween_callback(func() -> void:
			(one["tile"] as Tile).shake()
			if ListenManager.base_id(one["item"]) != ListenManager.base_id(item):
				name_it(one["item"])
				_doel.call("say", dots_line(), "", 2.4)
			else:
				_doel.call("say", "sh_look_arm", "", 2.6))
		go.tween_interval(0.7)
		go.tween_method(func(f: float) -> void: one["at"] = Vector3(LANES[i], -0.5 - 0.9 * sin(PI * f), lerpf(5.4, NEAR, f)), 0.0, 1.0, 1.0)
		go.tween_callback(func() -> void:
			_busy = false
			if _round_misses >= help_after():
				_give_hint())
		return
	go.tween_callback(func() -> void:
		one["taken"] = true
		var tile: Tile = one["tile"]
		tile.still = true
		name_it(item)
		joy(tile.middle())
		# Out of the water it comes, dripping, and down into the boat to the others.
		place.splash(Vector3(one["at"].x, -0.45, one["at"].z), 1.3)
		var pull := create_tween()
		pull.tween_property(tile, "position:y", tile.position.y - 130.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pull.parallel().tween_property(tile, "rotation", 0.07, 0.25)
		pull.tween_property(tile, "rotation", -0.06, 0.25)
		pull.tween_property(tile, "rotation", 0.0, 0.2)
		pull.tween_method(_into_boat.bind(tile, _haul.size(), tile.scale.x), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		pull.tween_callback(func() -> void: _haul.append(tile))
		_drip(tile))
	go.tween_interval(2.5)
	go.tween_callback(func() -> void:
		_sails.erase(one)
		_round_done())


func _mix_answers() -> int:
	if _busy:
		return 0
	var many := _mix_faces(_sails.map(func(one: Dictionary) -> Tile: return one["tile"]))
	for one in _sails:
		one["item"] = (one["tile"] as Tile).item
	return many


## Where the sail number i lies in the boat, on the board: a row along the side.
func _pile(i: int) -> Vector2:
	return stage.call("project", _boat.to_global(Vector3(-1.12 + 0.12 * i, 0.80, -0.7 - 0.5 * i)))


var _come: Dictionary = {}             # tile -> where it hung when it was pulled in


func _into_boat(f: float, tile: Tile, i: int, big: float) -> void:
	if not is_instance_valid(tile):
		return
	if f < 0.02 or not _come.has(tile):
		_come[tile] = tile.position + tile.size * 0.5
	tile.scale = Vector2.ONE * lerpf(big, 0.22, f)
	tile.position = (_come[tile] as Vector2).lerp(_pile(i), f) - Vector2(0, 90.0 * sin(PI * f)) - tile.size * 0.5
	tile.rotation = 0.22 * (i % 3 - 1) * f


## Drops run off a sail that is lifted out.
func _drip(tile: Tile) -> void:
	var drops := Control.new()
	drops.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(drops)
	var born := _t
	drops.draw.connect(func() -> void:
		for k in 9:
			var age := fposmod((_t - born) * 1.5 + k * 0.37, 1.0)
			drops.draw_circle(Vector2(34.0 + 29.0 * k, 216.0 + 150.0 * age * age), 7.0 * (1.0 - 0.5 * age), Color(0.72, 0.94, 1.0, 0.95 - 0.8 * age)))
	var run := create_tween()
	run.tween_method(func(_f: float) -> void: drops.queue_redraw(), 0.0, 1.0, 1.3)
	run.tween_callback(drops.queue_free)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	_boat.position.y = BOAT.y + 0.05 * sin(_t * 1.4)
	_boat.rotation.z = 0.02 * sin(_t * 1.1)
	for i in _haul.size():
		_into_boat(1.0, _haul[i], i, 1.0)
	for one in _sails:
		if one["taken"] or not is_instance_valid(one["tile"]):
			continue
		var at: Vector3 = one["at"]
		if at.z < NEAR - 0.01 and not _busy:      # (they drift nearer and then wait)
			at.z = minf(NEAR, at.z + delta * 5.0)
			one["at"] = at
		var tile: Tile = one["tile"]
		var foot: Vector2 = stage.call("project", at + Vector3(0.0, 0.06 * sin(_t * 1.6 + at.x), 0.0))
		var wide := absf((stage.call("project", at + Vector3(1.9, 0.0, 0.0)) as Vector2).x - foot.x) * 2.0
		tile.scale = Vector2.ONE * wide / tile.size.x
		tile.position = foot - Vector2(tile.size.x * 0.5, tile.size.y * (0.5 + 0.46 * tile.scale.y))
		tile.z_index = 0


func _choice_control(item: String) -> Control:
	for one in _sails:
		if one["item"] == item:
			return one["tile"]
	return null


func right_move() -> Array:
	if _busy or _round_locked or _sails.any(func(one: Dictionary) -> bool: return (one["at"] as Vector3).z < NEAR - 0.05):
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control(str(_current["correct"])) as Tile).middle(), Vector2.ZERO]
