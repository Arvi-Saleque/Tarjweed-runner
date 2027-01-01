extends "res://scripts/ui/mini_games/mini_game.gd"
## Medals - what many games of stage 1 share: somewhere in a place stand or hang a few letters
## in golden frames; one is heard, one is touched. A game that is made from it says where
## (_make_place, _spot), what carries a letter (_carry) and what happens when it was
## right (_good, which calls _round_done at its end). Two parts are ready: `meet` (first
## touch and hear freely, see what tells them apart) and the questions.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")

## Only these letters of the level (else all of it).
var only: Array = []
## First every letter is met: touched, near, heard. Not counted.
var meet: bool = false
var meet_only: bool = false
## Doel's lines and the words on the pill.
var line_meet: String = "leaf_meet"
var line_apart: String = "leaf_dot"
var line_find: String = "leaf_find"
var task_meet: String = "ছুঁয়ে নাম শোনো"
var task_find: String = "শুনে হরফ ছোঁও"
## Always these many choices (0: by age, as elsewhere).
var choices: int = 0
## There is no room for more in this place.
var most_choices: int = 4
var many: int = 6
## Revision: the letters that went worst come first.
var weak_first: bool = false
var lit: bool = false                 # at night the letters shine by themselves

var stage: Control
var place: Node3D
var _hero: Node3D
var _marks: Array[Dictionary] = []    # {id, node, face, button, busy, heard}
var _part: String = "find"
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
	if not only.is_empty():
		pool_override.assign(only)
	if meet and not _pool_size() == 0:   # (its letters are new: each about twice)
		many = mini(many, AgePreset.rounds_for(_pool_size()))
	rounds_total = many
	if meet or meet_only:
		_part = "meet"
	super._ready()


func _pool_size() -> int:
	return pool_override.size()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_make_place()
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_scene3d = stage
		_child3d = _hero
		_seat()).call_deferred()


# For the games ----------------------------------------------------------------

func _make_place() -> void:
	pass


## Doel's seat and where her words stand.
func _seat() -> void:
	pass


## The place of the i-th of n letters.
func _spot(_i: int, _n: int) -> Transform3D:
	return Transform3D()


## What carries the letter: puts it under `node` and returns the node the frame hangs on.
func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	return node


func _medal_size() -> float:
	return 1.4


## Right: the show, then _round_done.
func _good(_i: int) -> void:
	get_tree().create_timer(1.4).timeout.connect(_round_done)


func _bad(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var no := create_tween()
	for a: float in [0.14, -0.12, 0.07, 0.0]:
		no.tween_property(node, "rotation:z", a, 0.1)


## How a letter comes in, and how it goes.
func _come(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var full := node.scale
	node.scale = full * 0.1
	create_tween().tween_property(node, "scale", full, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * i)


func _go(one: Dictionary) -> void:
	var node: Node3D = one["node"]
	if is_instance_valid(node):
		var leave := node.create_tween()
		leave.tween_property(node, "scale", node.scale * 0.05, 0.25)
		leave.tween_callback(node.queue_free)


# ------------------------------------------------------------------------------

## What is heard once more when it was right.
func _heard_of(i: int) -> String:
	return str(_marks[i]["id"])


## What stands in the frame of a letter.
func _glyph(id: String) -> String:
	return letter_text(id)


## A letter in its golden frame, looking along +z of `on`.
func medal(id: String, size_: float, on: Node3D) -> Node3D:
	var face := Node3D.new()
	face.name = "Face"
	face.rotation.x = PI * 0.5
	on.add_child(face)
	place.call("put", "leaf_medal", Vector3.ZERO, size_, 0.0, face)
	var lay := Node3D.new()
	lay.name = "Glyph"
	lay.rotation.x = -PI * 0.5
	lay.position.y = 0.095 * size_
	lay.add_child(Letters3D.letter(_glyph(id), Vector2(0.84, 0.78) * size_))
	face.add_child(lay)
	if lit:
		place.call("bright", face, 0.96)
	return face


func clear_button(then: Callable) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.pressed.connect(then)
	_root.add_child(button)
	return button


func _set_marks(ids: Array) -> void:
	for one in _marks:
		(one["button"] as Button).queue_free()
		_go(one)
	_marks.clear()
	for i in ids.size():
		var node := Node3D.new()
		node.transform = _spot(i, ids.size())
		place.add_child(node)
		var on := _carry(node, i, str(ids[i]))
		var face := medal(str(ids[i]), _medal_size(), on)
		_marks.append({"id": str(ids[i]), "node": node, "face": face, "button": clear_button(_pick.bind(i)), "busy": false, "heard": false, "rest": node.transform})
		_come(i)


# =============================================================================
# 1 Touch and hear
# =============================================================================

func _next_round() -> void:
	if _part == "meet":
		_set_marks(_pool)
		_doel.call("say", line_meet, "", 4.0)
		_retask(task_meet)
		return
	super._next_round()


func _hear(i: int) -> void:
	var one := _marks[i]
	if one["busy"]:
		return
	one["busy"] = true
	_still = 0.0
	_doel.call("hush")
	var node: Node3D = one["node"]
	var rest: Transform3D = one["rest"]
	var near := rest.translated((stage.camera.position - rest.origin).normalized() * 1.1 - stage.camera.global_basis.y * 0.42)   # (down: clear of the task)
	near.basis = near.basis.scaled(Vector3.ONE * 1.14)
	var up := create_tween()
	up.tween_property(node, "transform", near, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_callback(func() -> void:
		ListenManager.play_letter_sound(str(one["id"]))
		place.call("sparkle", node.position + Vector3(0.0, 0.3, 0.2), 12))
	up.tween_interval(1.7)
	up.tween_property(node, "transform", rest, 0.4).set_trans(Tween.TRANS_SINE)
	up.tween_callback(func() -> void:
		one["busy"] = false
		one["heard"] = true
		_still = 0.0
		if _part == "meet" and _marks.all(func(each: Dictionary) -> bool: return each["heard"]):
			_tell_apart())


## The dots light up: this is how the letters differ. Then the questions begin.
func _tell_apart() -> void:
	_part = "apart"
	if not line_apart.is_empty():
		_doel.call("say", line_apart, "", 4.6)
		for round_ in 3:
			await get_tree().create_timer(0.9).timeout
			if not is_inside_tree():
				return
			for one in _marks:
				for dot: Array in Letters3D.parts(letter_text(str(one["id"])))["dots"]:
					var glyph := (one["face"] as Node3D).find_child("Letter", true, false) as Node3D
					place.call("sparkle", place.to_local(glyph.global_transform * (dot[0] as Vector3)) + Vector3(0.0, 0.05, 0.05), 8)
		while is_inside_tree() and VoiceLinesScript.is_playing():
			await get_tree().process_frame
	if not is_inside_tree():
		return
	_part = "find"
	if meet_only:
		await get_tree().create_timer(0.8).timeout
		if is_inside_tree():
			super._finish()
		return
	if not line_find.is_empty():
		_doel.call("say", line_find, "", 3.4)
	_retask(task_find)
	super._next_round()


# =============================================================================
# 2 Hear and find
# =============================================================================

func _choice_count() -> int:
	return mini(choices if choices > 0 else mini(super._choice_count(), most_choices), _pool.size())


## Every letter as often as the others, never thrice running.
func _pick_correct() -> String:
	if not just.is_empty():
		return super()
	if _order.is_empty():
		for tries in 20:
			_order.clear()
			while _order.size() < maxi(_pool.size(), rounds_total):
				var all := _pool.duplicate()
				all.shuffle()
				if weak_first:
					all.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
				if _order.is_empty():   # what this level has not asked yet comes first
					all.sort_custom(func(a: String, b: String) -> bool: return not MissionSession.asked.has(a) and MissionSession.asked.has(b))
				_order.append_array(all)
			var thrice := false
			for i in _order.size() - 2:
				thrice = thrice or (_order[i] == _order[i + 1] and _order[i] == _order[i + 2])
			if not thrice:
				break
	return _order.pop_front()


static func _shuffled(list: Array) -> Array:
	var out := list.duplicate()
	out.shuffle()
	return out


func _start_round(question: Dictionary) -> void:
	_still = 0.0
	_set_marks(question.get("choices", []))


func _pick(i: int) -> void:
	if i >= _marks.size():
		return
	if _part == "meet":
		_hear(i)
		return
	if _part != "find" or _round_locked or _marks[i]["busy"] or _too_early():
		return
	_still = 0.0
	if not _answer(str(_marks[i]["id"])):
		_bad(i)
		return
	ListenManager.play_letter_sound(_heard_of(i))
	place.call("sparkle", (_marks[i]["node"] as Node3D).position + Vector3(0.0, 0.3, 0.3), 22)
	_good(i)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	for one in _marks:
		if not is_instance_valid(one["face"]):
			continue
		var face: Node3D = one["face"]
		var c: Vector2 = stage.call("project", place.to_local(face.global_position))
		var edge: Vector2 = stage.call("project", place.to_local(face.global_position + stage.camera.global_basis.x * 0.68 * _medal_size()))
		var r := maxf(120.0, c.distance_to(edge) + 18.0)
		(one["button"] as Button).position = c - Vector2(r, r)
		(one["button"] as Button).size = Vector2(r, r) * 2.0


## The letters change their frames: what hangs, floats or drives stays where it is (many games know a place by its number), only the letter on it is another.
func _mix_answers() -> int:
	if _part != "find" or _marks.size() < 2:
		return 0
	var signs: Array = _marks.map(func(one: Dictionary) -> Node: return (one["face"] as Node).get_node_or_null("Glyph") if is_instance_valid(one["face"]) else null)
	if signs.any(func(one: Variant) -> bool: return one == null) or _marks.any(func(one: Dictionary) -> bool: return one["busy"]):
		return 0
	var ids: Array = _marks.map(func(one: Dictionary) -> String: return one["id"])
	var new_ := mix_order(_marks.size())             # (the letter of frame i goes to frame new_[i])
	for i in signs.size():
		var glyph: Node3D = signs[i]
		var own := glyph.transform
		var to: Node3D = _marks[new_[i]]["face"]
		glyph.name = "Going%d" % i
		glyph.reparent(to, true)
		var from := glyph.transform
		_marks[new_[i]]["id"] = ids[i]
		var go := create_tween()
		go.tween_method(func(f: float) -> void:
			if is_instance_valid(glyph):
				glyph.transform = from.interpolate_with(own, f)
				glyph.position.y += 0.45 * sin(PI * f), 0.0, 1.0, MIX_TIME).set_trans(Tween.TRANS_SINE)
	for glyph: Node3D in signs:
		glyph.name = "Glyph"
	return _marks.size()


func _teaches_itself() -> bool:
	return _part == "meet"   # (in the questions the general hand of the first time shows it)


func _draw_hand(ci: Control, t: float) -> void:
	if _part != "meet" or _still < 2.6:
		return
	for one in _marks:
		if one["busy"]:
			return
		if not one["heard"]:
			var button: Button = one["button"]
			var at := button.position + button.size * Vector2(0.5, 0.6)
			HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
			HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
			return


func _choice_control(letter_id: String) -> Control:
	for one in _marks:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _marks:
		out.append(one["button"])
	return out
