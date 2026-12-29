extends "res://scripts/learning/town/shape_game.gd"
## ঘুরন্ত চাকা - shapes go round slowly: round the potter's stone, or up and over with the water wheel. Doel asks for a room and a letter;
## the child touches that shape while it goes by. It never hurries, and what has gone by comes again.

## Told by the level: "pot" (they go round a jar) or "wheel" (they hang on the great wheel).
var kind: String = "pot"
var _tiles: Array[Tile] = []
var _turn := 0.0
var _speed := 0.42
var _thing: Node3D


func _ready() -> void:
	game_title = {"pot": "কুমোরের চাকা", "wheel": "পানির চাকা", "moon": "চাঁদের চারপাশে"}[kind]
	super._ready()
	rounds_total = clampi(letters.size() * 3, 5, 6)


func _build_scene() -> void:
	super._build_scene()
	place.hero.position = Vector3(-4.35, 0.0, 6.0)
	_doel3d.position = Vector3(4.9, 0.0, 6.6)
	if kind == "pot":
		place.put("town_potter", Vector3(0.0, 0.0, 4.2), 1.7, 0.0, stage.world)
		_thing = place.put("town_clay", Vector3(0.0, 1.56, 4.2), 1.9, 0.0, stage.world)
	elif kind == "moon":
		_thing = place.put("crescent", Vector3(0.0, 2.6, 2.4), 1.5, 0.0, stage.world)
		place.bright(_thing, 1.0)
		place.add_glow(Vector3(0.0, 2.9, 2.0), Vector2(7.0, 7.0), Color("FFF2C0"), false, stage.world, 0.4)
	else:
		place.put("town_pier", Vector3(0.0, -1.0, 1.6), 1.0, 0.0, stage.world)
		_thing = place.put("town_wheel", Vector3(0.0, 2.7, 3.4), 0.98, 0.0, stage.world)
	stage.call("look", Vector3(0.0, 4.2, 13.8), Vector3(0.0, 2.35, 2.0), 40.0)


func _build_board() -> void:
	pass


func _make_question(_count: int) -> Dictionary:
	var letter: String = letters[(_round - 1) % letters.size()]
	var forms := ListenManager.real_forms(letter)
	return {"correct": ListenManager.form_item(letter, forms[((_round - 1) / letters.size()) % forms.size()]), "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_busy = false
	_retask("ঠিক চেহারাটা ছোঁও")
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var items: Array[String] = []
	for form in ListenManager.real_forms(letter):
		items.append(ListenManager.form_item(letter, form))
	for other in letters:
		if other != letter:
			for form in ListenManager.real_forms(other):
				if items.size() < 6:
					items.append(ListenManager.form_item(other, form))
	items.shuffle()
	for one in items:
		var tile := new_tile(one, Vector2.ZERO, 168.0, CHIP)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_spread()


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.4)


func _spread() -> void:
	for i in _tiles.size():
		var tile := _tiles[i]
		if tile.has_meta("caught"):
			continue
		var a := _turn + TAU * i / _tiles.size()
		if kind == "pot":
			var depth := cos(a)
			var at := Vector2(800.0 + 560.0 * sin(a), 560.0 + 170.0 * depth)
			tile.scale = Vector2.ONE * (0.86 + 0.24 * depth)
			tile.position = at - tile.size * 0.5
			tile.z_index = int(depth * 10.0)
			tile.modulate = Color(1, 1, 1, 0.78 + 0.22 * depth)
		else:
			tile.position = Vector2(800.0 + 330.0 * sin(a), 548.0 - 262.0 * cos(a)) - tile.size * 0.5


func _process(delta: float) -> void:
	super(delta)
	if _round_locked or _tiles.is_empty():
		return
	_turn += delta * _speed
	if is_instance_valid(_thing):
		if kind == "pot":
			_thing.rotation.y += delta * 2.2
		elif kind == "wheel":
			_thing.rotation.z = -_turn
	_spread()


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile.item != item:
		mark(item, false, tile.item)
		tile.shake()
		if ListenManager.base_id(tile.item) != ListenManager.base_id(item):
			name_it(tile.item)
		else:
			_doel.call("say", "sh_look_arm", "", 2.8)
		_speed = 0.22                    # (slower for whoever has missed)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	_speed = 0.42
	tile.set_meta("caught", true)
	tile.z_index = 20
	tile.modulate = Color.WHITE
	name_it(item)
	var come := create_tween()
	come.tween_property(tile, "position", Vector2(800, 430) - tile.size * 0.5, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	come.parallel().tween_property(tile, "scale", Vector2.ONE * 1.5, 0.4)
	come.tween_callback(func() -> void: joy(Vector2(800, 430)))
	come.tween_interval(1.7)
	come.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	for tile in _tiles:
		if tile.item == item:
			return tile
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
