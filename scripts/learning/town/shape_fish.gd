extends "res://scripts/learning/town/shape_game.gd"
## নুকতার লুকোচুরি (2.3) - three fish put their heads out of the river, each holds up a board. On the boards are brothers in the same room, one body
## and other dots: only who counts the dots finds the right one. The right fish leaps for joy; colours and places change every time.

const SIGN := preload("res://assets/premium/ui/play/T_TownSign.webp")
const PondStage = preload("res://scripts/learning/activities/pond_stage.gd")
const KINDS := ["koi", "rui", "tilapia", "lal", "katla"]
const SPOTS := [Vector3(4.3, -0.9, 3.2), Vector3(0.0, -0.9, 2.2), Vector3(-4.3, -0.9, 3.2)]
const UP := 0.75

var _fish: Array[Dictionary] = []      # {node, look, tile, item, at, up, leap}
var _asked: Array[String] = []
var _t := 0.0


func _ready() -> void:
	game_title = "নুকতার লুকোচুরি"
	super._ready()
	for form in ["initial", "medial", "final"]:
		var some := letters.duplicate()
		some.shuffle()
		for letter: String in some.slice(0, 2):
			_asked.append(ListenManager.form_item(letter, form))
	_asked.shuffle()
	rounds_total = _asked.size()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = load("res://scripts/learning/town/town_river.gd").build(stage)
	stage.call("look", Vector3(0.0, 4.4, 15.4), Vector3(0.0, 1.5, 0.0), 40.0)
	place.hero.position = Vector3(-4.9, 0.0, 7.6)
	place.doel.position = Vector3(4.9, 0.0, 8.0)
	_scene3d = stage
	_child3d = place.hero
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	for one in _fish:
		(one["node"] as Node).queue_free()
		(one["tile"] as Node).queue_free()
	_fish.clear()
	_busy = false
	var item := str(question["correct"])
	_retask({"initial": "শুরুর চেহারার মাছটা ছোঁও", "medial": "মাঝের চেহারার মাছটা ছোঁও", "final": "শেষের চেহারার মাছটা ছোঁও"}[ListenManager.form_of(item)])
	var items: Array[String] = []
	for letter in letters.slice(0, 3):
		items.append(ListenManager.form_item(letter, ListenManager.form_of(item)))
	items.shuffle()
	var kinds := KINDS.duplicate()
	kinds.shuffle()
	for i in items.size():
		var look := place.call("made", PondStage.FISH_SHADER) as ShaderMaterial
		look.set_shader_parameter("surface", -0.5)
		look.set_shader_parameter("detail", load("res://assets/premium/nature/T_Ground.png"))
		look.render_priority = 1
		var holder := Node3D.new()
		holder.position = SPOTS[i] - Vector3(0.0, 2.6, 0.0)
		stage.world.add_child(holder)
		var body := place.call("part", kinds[i], look, Vector3.ZERO, holder, PondStage.DIR) as Node3D
		body.scale = Vector3.ONE * 3.7
		body.rotation = Vector3(-PI * 0.44, 0.0, 0.0)      # (its head up, its belly to the child)
		var tile := Tile.new().setup(SIGN, Vector2(276, 169))
		letter_on(tile, items[i])
		tile.letter.queue_free()
		tile.letter = make_letter(letter_text(items[i]), tile.size * 0.5, tile.size * Vector2(0.62, 0.62), Kit.INK)
		tile.add_child(tile.letter)
		tile.pressed.connect(_on_fish.bind(i))
		board.add_child(tile)
		_fish.append({"node": holder, "look": look, "tile": tile, "item": items[i], "at": SPOTS[i], "up": 0.0, "leap": 0.0, "beat": randf() * 6.0})
		var rise := create_tween()
		rise.tween_interval(0.18 * i)
		rise.tween_method(func(f: float) -> void: _fish[i]["up"] = f, 0.0, 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_process(0.0)


## (Doel's words do not lie on a fish either.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	for one in _fish:
		out.append(Rect2((one["tile"] as Tile).position, Vector2(276, 420)))
	return out


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	ask("sh_fish" if _round == 1 and not _round_missed else ROOM_ASKS[ListenManager.form_of(item)], item, 2.8)


func _on_fish(i: int) -> void:
	if _busy or _round_locked:
		return
	var one := _fish[i]
	var item := str(_current["correct"])
	if one["item"] != item:
		mark(item, false, one["item"])
		(one["tile"] as Tile).shake()
		name_it(one["item"])
		_doel.call("say", dots_line(), "", 2.4)
		var dip := create_tween()
		dip.tween_method(func(f: float) -> void: one["up"] = 1.0 - 0.35 * sin(PI * f), 0.0, 1.0, 0.8)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	joy((one["tile"] as Tile).middle())
	var leap := create_tween()
	leap.tween_method(func(f: float) -> void: one["leap"] = f, 0.0, 1.0, 1.3)
	leap.tween_interval(0.9)
	leap.tween_callback(_round_done)
	for other in _fish:
		if other != one:
			create_tween().tween_method(func(f: float) -> void: other["up"] = f, 1.0, 0.0, 0.8)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for one in _fish:
		var node: Node3D = one["node"]
		if not is_instance_valid(node):
			continue
		var up: float = one["up"]
		var leap: float = one["leap"]
		var at: Vector3 = one["at"]
		node.position = at + Vector3(0.0, UP * up - 2.4 * (1.0 - up) + 0.10 * sin(_t * 1.7 + float(one["beat"])) + 1.3 * sin(PI * leap), 0.0)
		node.rotation = Vector3(0.0, TAU * leap, 0.10 * sin(_t * 1.3 + float(one["beat"])))
		(one["look"] as ShaderMaterial).set_shader_parameter("beat", _t * (6.0 + 8.0 * float(leap > 0.0 and leap < 1.0)))
		var tile: Tile = one["tile"]
		var over: Vector2 = stage.call("project", node.position + Vector3(0.0, 2.35, 0.0))
		tile.position = over - tile.size * 0.5
		tile.position.y = maxf(tile.position.y, 318.0)      # (never behind the words above)
		tile.modulate.a = clampf(up * 3.0 - 1.6, 0.0, 1.0)


func _choice_control(item: String) -> Control:
	for one in _fish:
		if one["item"] == item:
			return one["tile"]
	return null


func right_move() -> Array:
	var tile := _choice_control(str(_current.get("correct", ""))) as Tile
	return ["tap", tile.middle(), Vector2.ZERO] if tile and tile.modulate.a >= 1.0 and not _busy and not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
