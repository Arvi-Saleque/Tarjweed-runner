extends "res://scripts/learning/town/shape_game.gd"
## পালের নৌকা - boats go by on the river, each with a shape at its sail. Doel asks for a room and a letter ("মাঝে", and the name); the
## child touches that boat and it comes to the landing. Nobody has to hurry: a boat that has gone by comes round again.

const LANES := [Vector3(0.0, -0.5, -1.0), Vector3(0.0, -0.5, -6.5), Vector3(0.0, -0.5, -12.0), Vector3(0.0, -0.5, 3.6)]
const WIDE := 11.5

var _boats: Array[Dictionary] = []     # {node, tile, speed, item, lane}
var _home := false


func _ready() -> void:
	game_title = "পালের নৌকা"
	super._ready()
	rounds_total = clampi(letters.size() * 2, 4, 6)


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = load("res://scripts/learning/town/town_river.gd").build(stage)
	_scene3d = stage
	_child3d = place.hero
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)


func _make_question(_count: int) -> Dictionary:
	var letter: String = letters[(_round - 1) % letters.size()]
	var forms := ListenManager.real_forms(letter)
	return {"correct": ListenManager.form_item(letter, forms[(_round - 1 + (_round - 1) / letters.size()) % forms.size()]), "choices": []}


func _start_round(question: Dictionary) -> void:
	for one in _boats:
		(one["node"] as Node).queue_free()
		(one["tile"] as Node).queue_free()
	_boats.clear()
	_busy = false
	_home = false
	_retask("ঠিক নৌকাটা ছোঁও")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var items: Array[String] = [item]
	# One of the same letter in another room, and others in the same room.
	var forms := ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != ListenManager.form_of(item))
	items.append(ListenManager.form_item(letter, forms.pick_random()))
	for other in letters:
		if other != letter and items.size() < 4:
			items.append(ListenManager.form_item(other, ListenManager.form_of(item) if ListenManager.real_forms(other).has(ListenManager.form_of(item)) else "final"))
	items.shuffle()
	for i in items.size():
		var boat := place.call("put", "town_boat", LANES[i] + Vector3(-WIDE * 0.7 + 5.4 * i, 0.0, 0.0), 1.0 if i < 3 else 0.86, 0.0 if i % 2 == 0 else PI, stage.world) as Node3D
		stage.call("bob", boat, 0.05, 0.9, i * 1.3)
		var tile := new_tile(items[i], Vector2.ZERO, 176.0, CHIP)
		tile.pressed.connect(_on_boat.bind(i))
		_boats.append({"node": boat, "tile": tile, "speed": (0.75 + 0.12 * i) * (1.0 if i % 2 == 0 else -1.0), "item": items[i]})


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.4)


func _on_boat(i: int) -> void:
	if _busy or _round_locked:
		return
	var one := _boats[i]
	var item := str(_current["correct"])
	var tile: Tile = one["tile"]
	if one["item"] != item:
		mark(item, false, one["item"])
		tile.shake()
		if ListenManager.base_id(one["item"]) != ListenManager.base_id(item):
			name_it(one["item"])
		else:
			_doel.call("say", "sh_look_arm", "", 2.8)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	tile.hop()
	var boat: Node3D = one["node"]
	stage.call("unbob", boat)
	one["speed"] = 0.0
	var from := boat.position
	boat.rotation.y = 0.0 if from.x < 0.5 else PI
	var come := create_tween()
	come.tween_method(func(f: float) -> void: boat.position = from.lerp(Vector3(0.0, -0.5, 1.2), f), 0.0, 1.0, 1.2).set_trans(Tween.TRANS_SINE)
	come.tween_callback(func() -> void: joy(tile.middle()))
	come.tween_interval(1.4)
	come.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	for one in _boats:
		var boat: Node3D = one["node"]
		if not is_instance_valid(boat):
			continue
		boat.position.x = wrapf(boat.position.x + float(one["speed"]) * delta, -WIDE, WIDE) if one["speed"] != 0.0 else boat.position.x
		var tile: Tile = one["tile"]
		var at: Vector2 = stage.call("project", boat.position + Vector3(0.0, 3.3, 0.0))
		tile.position = at - tile.size * 0.5
		tile.visible = at.x > 40.0 and at.x < 1560.0


func _choice_control(item: String) -> Control:
	for one in _boats:
		if one["item"] == item:
			return one["tile"]
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile and tile.visible and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
