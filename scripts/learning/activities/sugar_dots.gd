extends "res://scripts/ui/mini_games/mini_game.gd"
## চিনির দানা গুনি (level 1.1; the Qaida's page of dots) - in the ants' world three leaves lie with one, two and
## three grains of sugar. The child hears a number and finds the leaf; then the grains rise and turn into
## nuktas on three golden signs, Doel says what a nukta is, and the child finds one, two, three once more.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const WordCard = preload("res://scripts/learning/stages/word_card.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const Z := 1.5
const PLATE := 1.55            # how large a sign is
const HIGH := 1.12             # and how high its middle

var stage: Control
var ants: Node3D
var _part: String = "sugar"    # then "turn", then "dots"
var _heaps: Array[Dictionary] = []     # {n, node, things: the grains or dots, button, ant}
var _order: Array[String] = []
var _still: float = 0.0
var _hand: Control


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	for n in [1, 2, 3]:
		asks["sugar_%d" % n] = "sugar_%d" % n
		asks["nukta_%d" % n] = "nukta_%d" % n
	game_title = "চিনির দানা গুনি"
	super._ready()
	rounds_total = 6
	_doel.call("set_home", Vector2(120, 330))   # (clear of the leaves)
	_doel.call("set_bubble_width", 300.0)
	_retask("শুনে পাতাটা ছোঁও")


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	ants = AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage, 0)
	ants.clear_front(0.4)
	stage.look(Vector3(0.0, 3.5, 8.4), Vector3(0.0, 1.05, 0.2), 40.0)
	for i in 3:
		var node := Node3D.new()
		ants.add_child(node)
		var ant: Dictionary = ants.add_ant(Vector3(_x(i) + 1.25, 0.0, Z - 1.75), 1.15, -0.5, "idle")
		var heap := {"n": i + 1, "node": node, "things": [], "button": _clear_button(_pick.bind(i)), "ant": ant, "at": i}
		_heaps.append(heap)
		var leaf := stage.call("add_village", "lotus_leaf", Vector3.ZERO, 1.08, 0.6 * i, node) as MeshInstance3D
		leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in i + 1:
			var grain := MeshInstance3D.new()
			grain.mesh = AntWorld._grain_of_sugar()
			grain.material_override = AntWorld.sugar_look(Vector3(0.6, -0.7, 0.4).normalized())
			grain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			grain.scale = Vector3.ONE * 0.46
			grain.rotation = Vector3(0.2, k * 1.3, 0.1)
			grain.position = _on_leaf(k, i + 1)
			node.add_child(grain)
			(heap["things"] as Array).append(grain)
	ants.animals.ready_up()
	var friend := _clear_button(func() -> void:
		WordCard.show_on(_root, "namla", stage.call("project", (_heaps[0]["ant"]["pos"] as Vector3) + Vector3(0.0, 0.8, 0.0))))
	friend.name = "Word"
	_place_heaps(false)
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)


func _x(place: int) -> float:
	return -2.75 + 2.75 * place


## Two side by side; three as the book has them, one over two.
func _on_leaf(k: int, n: int) -> Vector3:
	var flat: Vector2 = [[Vector2(0, 0)], [Vector2(0.38, 0), Vector2(-0.38, 0)], [Vector2(0.38, 0.32), Vector2(-0.38, 0.32), Vector2(0, -0.42)]][n - 1][k]
	return Vector3(flat.x, 0.30, flat.y)


func _clear_button(then: Callable) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.pressed.connect(then)
	_root.add_child(button)
	return button


## Every heap to its place on the ground (or, as signs, over it).
func _place_heaps(glide: bool) -> void:
	for heap in _heaps:
		var to: Vector3 = ants.on_ground(_x(heap["at"]), Z) + Vector3(0.0, 0.20, 0.0)
		if _part == "dots":
			to = Vector3(_x(heap["at"]), HIGH, Z - 0.3)
		var node: Node3D = heap["node"]
		if glide:
			create_tween().tween_property(node, "position", to, 0.6).set_trans(Tween.TRANS_SINE)
		else:
			node.position = to


# =============================================================================
# The questions: 1, 2, 3 in any order, first of sugar, then of nuktas
# =============================================================================

func _pick_correct() -> String:
	if _order.is_empty():
		_order.assign(["1", "2", "3"])
		_order.shuffle()
	return ("sugar_" if _part == "sugar" else "nukta_") + str(_order.pop_front())


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": asks.keys()}


func _next_round() -> void:
	if _part == "sugar" and _round >= 3:
		_turn()
		return
	super._next_round()


func _start_round(_question: Dictionary) -> void:
	_still = 0.0
	if _round in [1, 4]:
		return
	var before := _heaps.map(func(h: Dictionary) -> int: return h["at"])
	var places := [0, 1, 2]
	while places == before:
		places.shuffle()
	for i in 3:
		_heaps[i]["at"] = places[i]
	_place_heaps(true)
	_round_locked = true
	get_tree().create_timer(0.65).timeout.connect(func() -> void: _round_locked = false)


func _pick(i: int) -> void:
	if _part == "turn" or _round_locked or _current.is_empty() or _too_early():
		return
	_still = 0.0
	var heap := _heaps[i]
	var node: Node3D = heap["node"]
	if not _answer(("sugar_%d" if _part == "sugar" else "nukta_%d") % int(heap["n"])):
		var no := create_tween()
		for a: float in [0.10, -0.09, 0.05, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.09)
		return
	# Counted aloud: each one hops as its number is said.
	_doel.call("say", "count_%d" % int(heap["n"]), "", 1.6)
	var things: Array = heap["things"]
	for k in things.size():
		var one: Node3D = things[k]
		var rest := one.position
		var up := create_tween()
		up.tween_interval(0.25 + 0.55 * k)
		up.tween_property(one, "position", rest + Vector3(0.0, 0.38, 0.0), 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(one, "position", rest, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	ants.animals.play(heap["ant"], "cheer")
	get_tree().create_timer(2.0 + 0.3 * things.size()).timeout.connect(func() -> void:
		if is_inside_tree():
			ants.animals.play(heap["ant"], "idle")
			_round_done())


## The grains rise, a golden sign comes under them, and they are nuktas.
func _turn() -> void:
	_part = "turn"
	_retask("দেখো, নুকতা!")
	_doel.call("say", "nukta_is", "", 6.4)
	for heap in _heaps:
		var n := int(heap["n"])
		var node: Node3D = heap["node"]
		var plate := Node3D.new()
		node.add_child(plate)
		var gold := stage.call("add_village", "sign_plate", Vector3.ZERO, PLATE, 0.0, plate) as MeshInstance3D
		gold.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		plate.position = Vector3(0.0, HIGH - node.position.y, -0.3)
		plate.scale = Vector3.ONE * 0.05
		var old: Array = heap["things"]
		var fresh: Array = []
		for k in n:
			var at := _on_leaf(k, n)
			var to := plate.position + Vector3(at.x * 0.62, -at.z * 0.62, 0.16)
			var dot := stage.call("add_village", "dot_gem", to, 0.95, 0.0, node) as MeshInstance3D
			dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var full := dot.scale
			dot.scale = full * 0.02
			dot.visible = false
			fresh.append(dot)
			var grain: Node3D = old[k]
			var way := create_tween()
			way.tween_interval(0.2 + 0.15 * k)
			way.tween_property(grain, "position", to, 1.0).set_trans(Tween.TRANS_SINE)
			way.parallel().tween_property(grain, "rotation", grain.rotation + Vector3(2.0, 5.0, 1.0), 1.0)
			way.tween_callback(func() -> void: dot.visible = true)
			way.tween_property(grain, "scale", Vector3.ONE * 0.02, 0.35)
			way.parallel().tween_property(dot, "scale", full, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			way.tween_callback(grain.queue_free)
		heap["things"] = fresh
		var up := create_tween()
		up.tween_interval(0.8)
		up.tween_property(plate, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var leaf := node.get_child(0) as Node3D
		create_tween().tween_property(leaf, "scale", leaf.scale * 0.02, 0.7).set_delay(0.9)
	await get_tree().create_timer(2.0).timeout
	if not is_inside_tree():
		return
	AudioManager.play_coin_sound()
	for heap in _heaps:   # (from here on the sign itself is the thing's middle)
		var node: Node3D = heap["node"]
		var to := Vector3(node.position.x, HIGH, Z - 0.3)
		var by := to - node.position
		for child in node.get_children():
			(child as Node3D).position -= by
		node.position = to
		(node.get_child(0) as Node3D).visible = false
	await get_tree().create_timer(2.4).timeout
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	_part = "dots"
	_order.clear()
	_retask("শুনে নুকতা ছোঁও")
	super._next_round()


# =============================================================================

func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	for heap in _heaps:
		var node: Node3D = heap["node"]
		var c: Vector2 = stage.call("project", node.position + (Vector3(0.0, 0.3, 0.0) if _part == "sugar" else Vector3.ZERO))
		var button: Button = heap["button"]
		button.position = c - Vector2(150, 125)
		button.size = Vector2(300, 250)
	var word := _root.get_node_or_null("Word") as Button
	if word:
		word.position = (stage.call("project", (_heaps[0]["ant"]["pos"] as Vector3) + Vector3(0.0, 0.5, 0.0)) as Vector2) - Vector2(70, 50)
		word.size = Vector2(140, 100)


## Quiet at the beginning: the hand goes over all three, never to the right one alone.
func _draw_hand(ci: Control, t: float) -> void:
	if _round != 1 or _round_locked or _still < 4.0:
		return
	var button: Button = _heaps[int(t * 0.8) % 3]["button"]
	var at := button.position + button.size * 0.5
	HandArt.draw_ripple(ci, at, fmod(t * 0.8, 1.0), 1.5)
	HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)


func _choice_control(id: String) -> Control:
	return _heaps[int(id.right(1)) - 1]["button"]


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for heap in _heaps:
		out.append(heap["button"])
	return out
