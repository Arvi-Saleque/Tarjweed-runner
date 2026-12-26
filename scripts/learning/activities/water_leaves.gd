extends "res://scripts/ui/mini_games/mini_game.gd"
## ভাসমান হরফ (level 1.5) - large lotus leaves float on the canal, each with a letter
## in a golden frame. First the child touches them freely: the water rings, the letter
## comes close and is heard; what tells the two apart is their dot. Then the letter is
## heard first and the leaf is found, each letter three times, while the leaves drift
## to other places and change their look. A right one makes a lotus bloom.
##
## Only the letters of `only` float here (the new ones of the level); the first part
## is never counted.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const WordCard = preload("res://scripts/learning/stages/word_card.gd")

const VIEW := [Vector3(0.0, 6.6, 6.7), Vector3(0.0, 0.0, -0.45), 32.5]
const TILT := 0.62             # the letters lean to the eye
const LEAF := 1.55
const FACE_AT := Vector3(0.0, 0.76, 0.05)
const SPOTS := {2: [Vector3(2.05, 0, -0.25), Vector3(-2.05, 0, -0.05)], 3: [Vector3(3.1, 0, -0.7), Vector3(0, 0, -0.1), Vector3(-3.1, 0, -0.6)]}

var only: Array = []
## Meet and see the difference; no questions (level 1.6 asks on the way).
var meet_only: bool = false
var dusk: float = 0.0
var stage: Control
var place: Node3D
var _hero: Node3D
var _letters: Array[String] = []
var _leaves: Array[Dictionary] = []    # {id, node, face, button, spot, heard, busy, lag, bloom}
var _part: String = "meet"
var _order: Array[String] = []
var _still: float = 0.0
var _hand: Control
var _words: Array = []                 # [button, id, node]


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	game_title = "ভাসমান হরফ"
	_letters.assign(only if not only.is_empty() else pool_override.slice(0, 3))
	pool_override = _letters.duplicate()
	rounds_total = _letters.size() * 3 if _letters.size() < 3 else 6
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Canal.build(stage)
	if dusk > 0.0:
		place.call("dusk", dusk)
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	for lily: Node3D in place.get("lilies"):   # the middle belongs to the letters
		if absf(lily.position.x) < 5.0 and lily.position.z > -3.6:
			lily.visible = false
	for i in _letters.size():
		_leaves.append(_leaf(i))
	_hero = place.call("add_hero", Vector3(-3.15, 0.2, 3.35), 1.9, 0.95, "Squat")
	for one: Array in [["zahra", "lotus", Vector3(0.05, 0.0, 1.75)], ["waraqa", "lily_pad", Vector3(-3.75, 0.0, 1.55)]]:
		var at: Vector3 = one[2] + Vector3(0.0, Canal.WATER_Y + 0.02, 0.0)
		var thing: Node3D
		if one[1] == "lotus":
			thing = place.call("part", "lotus", place.call("plain"), at, place, Canal.DIR)
			thing.scale = Vector3.ONE * 1.15
		else:
			thing = stage.call("add_nature", one[1], at, 1.25, 0.4, place)
		_words.append([_button(_word.bind(_words.size())), one[0], thing])
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)


func _button(then: Callable) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.pressed.connect(then)
	_root.add_child(button)
	return button


## A leaf, on it the golden frame leaning to the eye, in it the letter.
func _leaf(i: int) -> Dictionary:
	var node := Node3D.new()
	place.add_child(node)
	var leaf := place.call("put", "lotus_leaf", Vector3.ZERO, LEAF, 1.3 * i, node) as Node3D
	var face := Node3D.new()
	face.position = FACE_AT
	face.rotation.x = TILT
	node.add_child(face)
	place.call("put", "leaf_medal", Vector3.ZERO, 1.62, 0.0, face)
	var letter := Letters3D.letter(letter_text(_letters[i]), Vector2(1.34, 1.24))
	var lay := Node3D.new()
	lay.rotation.x = -PI * 0.5
	lay.position.y = 0.150
	lay.add_child(letter)
	face.add_child(lay)
	var bloom := place.call("part", "lotus", place.call("plain"), Vector3(0.95, 0.05, 0.75), node, Canal.DIR) as Node3D
	bloom.scale = Vector3.ONE * 0.001
	var spot: Vector3 = SPOTS[_letters.size()][i]
	node.position = spot + Vector3(9.0 * signf(spot.x + 0.01), Canal.WATER_Y + 0.02, 0.0)   # they come floating in
	create_tween().tween_property(node, "position:x", spot.x, 2.2 + 0.3 * i).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return {"id": _letters[i], "node": node, "leaf": leaf, "face": face, "button": _button(_pick.bind(i)), "spot": spot, "heard": false, "busy": false, "lag": 2.1 * i, "bloom": bloom, "in": 0.0}


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel3d = stage.call("add_doel", Vector3(3.0, 0.72, 2.0), 1.6, 2.6)
		_scene3d = stage
		_child3d = _hero
		_doel.call("set_home", Vector2(1300, 560))
		_doel.set("bubble_offset", Vector2(-90, 60))).call_deferred()


# =============================================================================
# 1 Touch and hear
# =============================================================================

func _next_round() -> void:
	if _part == "meet":
		_doel.call("say", "leaf_meet", "", 4.0)
		_retask("পাতা ছুঁয়ে শোনো")
		return
	super._next_round()


func _pick_correct() -> String:
	if _order.is_empty():
		for tries in 20:   # every letter as often as the others, never thrice running
			_order.clear()
			for k in ceili(float(rounds_total) / _letters.size()):
				_order.append_array(_letters)
			_order.shuffle()
			var thrice := false
			for i in _order.size() - 2:
				thrice = thrice or (_order[i] == _order[i + 1] and _order[i] == _order[i + 2])
			if not thrice:
				break
	return _order.pop_front()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _letters.duplicate()}


func _hear(i: int) -> void:
	var one := _leaves[i]
	if one["busy"]:
		return
	one["busy"] = true
	_still = 0.0
	_doel.call("hush")
	_ring(one, 1.0)
	stage.call("act", _hero, "SquatPoint", 1.4)
	var face: Node3D = one["face"]
	var up := create_tween()
	up.tween_property(face, "position", Vector3(0.0, 1.35, 0.95), 0.40).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(face, "scale", Vector3.ONE * 1.16, 0.40)
	up.tween_callback(func() -> void:
		ListenManager.play_letter_sound(str(one["id"]))
		place.call("sparkle", (one["node"] as Node3D).position + Vector3(0.0, 1.4, 0.7), 12))
	up.tween_interval(1.7)
	up.tween_property(face, "position", FACE_AT, 0.40).set_trans(Tween.TRANS_SINE)
	up.parallel().tween_property(face, "scale", Vector3.ONE, 0.40)
	up.tween_callback(func() -> void:
		one["busy"] = false
		one["heard"] = true
		_still = 0.0
		_ring(one, 0.6)
		if _part == "meet" and _leaves.all(func(each: Dictionary) -> bool: return each["heard"]):
			_tell_apart())


## The dots light up: this is how the letters differ. Then the game begins.
func _tell_apart() -> void:
	_part = "apart"
	_doel.call("say", "leaf_dot", "", 4.6)
	for round_ in 3:
		await get_tree().create_timer(0.9).timeout
		if not is_inside_tree():
			return
		for one in _leaves:
			for dot: Array in Letters3D.parts(letter_text(str(one["id"])))["dots"]:
				var glyph := (one["face"] as Node3D).find_child("Letter", true, false) as Node3D
				var at := glyph.global_transform * (dot[0] as Vector3)
				place.call("sparkle", place.to_local(at) + Vector3(0.0, 0.05, 0.05), 8)
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	if meet_only:
		_part = "pick"
		await get_tree().create_timer(0.8).timeout
		if is_inside_tree():
			super._finish()
		return
	_part = "pick"
	_doel.call("say", "leaf_find", "", 3.4)
	_retask("শুনে পাতা ছোঁও")
	super._next_round()


# =============================================================================
# 2 Hear and find
# =============================================================================

func _start_round(_question: Dictionary) -> void:
	_still = 0.0
	if _round > 1:
		_drift()


## The leaves drift to other places, turn, and look a little different: only the letter tells.
func _drift() -> void:
	_round_locked = true
	var order: Array = range(_leaves.size())
	order.shuffle()
	for i in _leaves.size():
		var one := _leaves[i]
		one["spot"] = SPOTS[_leaves.size()][order[i]]
		var node: Node3D = one["node"]
		var to: Vector3 = one["spot"]
		var from := node.position
		var side := 0.75 if i % 2 == 0 else -0.45
		var go := create_tween()
		go.tween_method(func(f: float) -> void:
			node.position.x = lerpf(from.x, to.x, f)
			node.position.z = lerpf(from.z, to.z, f) + side * sin(PI * f) * (1.0 if absf(from.x - to.x) > 0.5 else 0.2), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE)
		var leaf: Node3D = one["leaf"]
		go.parallel().tween_property(leaf, "rotation:y", leaf.rotation.y + randf_range(0.8, 2.2), 1.1).set_trans(Tween.TRANS_SINE)
		go.parallel().tween_property(leaf, "scale", Vector3(randf_range(0.94, 1.06), 1.0, randf_range(0.94, 1.06)) * LEAF, 1.1)
		go.parallel().tween_property(one["bloom"], "scale", Vector3.ONE * 0.001, 0.5)
	get_tree().create_timer(1.15).timeout.connect(func() -> void: _round_locked = false)


func _pick(i: int) -> void:
	if _part == "meet":
		_hear(i)
		return
	if _part != "pick" or _round_locked or _leaves[i]["busy"] or _too_early():
		return
	var one := _leaves[i]
	_still = 0.0
	if not _answer(str(one["id"])):
		_ring(one, 0.5)
		var no := create_tween()
		for a: float in [0.16, -0.13, 0.08, 0.0]:
			no.tween_property(one["node"], "rotation:z", a, 0.13)
		return
	var node: Node3D = one["node"]
	place.call("splash", node.position + Vector3(0.9, 0.0, 0.9), 0.7)
	_ring(one, 1.2)
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.05)
	place.call("sparkle", node.position + Vector3(0.0, 0.9, 0.5), 22)
	stage.call("act", _hero, "Clap", 1.3)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var bloom := create_tween()
	bloom.tween_property(one["bloom"], "scale", Vector3.ONE * 1.0, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bloom.parallel().tween_property(one["face"], "scale", Vector3.ONE * 1.12, 0.2)
	bloom.tween_callback(func() -> void: ListenManager.play_letter_sound(str(one["id"])))
	bloom.tween_property(one["face"], "scale", Vector3.ONE, 0.25)
	bloom.tween_interval(0.9)
	bloom.tween_callback(_round_done)


func _ring(one: Dictionary, size_: float) -> void:
	place.call("ring", (one["node"] as Node3D).position, 1.9 * size_, 1.6)
	place.call("ring", (one["node"] as Node3D).position, 2.6 * size_, 2.2)


## A flower, a small leaf: their word, only to see.
func _word(k: int) -> void:
	if _part == "pick" and not _round_locked and _round > 0 and _still < 0.3:
		return
	var thing: Node3D = _words[k][2]
	place.call("ring", thing.position, 0.9, 1.2)
	WordCard.show_on(_root, str(_words[k][1]), stage.call("project", thing.position))


# =============================================================================

func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	for one in _leaves:
		var node: Node3D = one["node"]
		var t := _clock + float(one["lag"])
		node.position.y = Canal.WATER_Y + 0.02 + 0.022 * sin(t * 1.5)
		if not one["busy"] and not _round_locked:
			node.rotation.x = 0.020 * sin(t * 1.1)
			node.rotation.z = lerpf(node.rotation.z, 0.022 * sin(t * 0.9), minf(1.0, delta * 3.0))
		var c: Vector2 = stage.call("project", (one["face"] as Node3D).global_position - place.global_position)
		var button: Button = one["button"]
		button.position = c - Vector2(230, 215)
		button.size = Vector2(460, 430)
	for one: Array in _words:
		var c: Vector2 = stage.call("project", (one[2] as Node3D).position)
		(one[0] as Button).position = c - Vector2(100, 80)
		(one[0] as Button).size = Vector2(200, 160)


func _draw_hand(ci: Control, t: float) -> void:
	if _part != "meet" or _still < 2.6:
		return
	for one in _leaves:
		if one["busy"]:
			return
		if not one["heard"]:
			var at: Vector2 = (one["button"] as Button).position + Vector2(230, 240)
			HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
			HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
			return


func _choice_control(letter_id: String) -> Control:
	for one in _leaves:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _leaves:
		out.append(one["button"])
	return out
