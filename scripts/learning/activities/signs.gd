extends "res://scripts/ui/mini_games/mini_game.gd"
## ফলক (the letter signs) - the first game of stage 1. The signs of the path have
## fallen into the grass. The child touches each one and hears its letter, puts
## it on the post that shows the same letter, and then finds the signs by their
## sound while they change places.
##
## Real letters on real plates (Letters3D); a plate is touched through a button
## that follows it. Touching and dragging both work. What is only heard (the
## first part) is never counted; from the posts on it goes the usual way
## (MiniGame: first tries, hints, Mastery).

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")

const POST_Z := 1.9
const POST_TOP := 1.16         # the middle of a plate on its post
const SIZE := 1.22

var stage: Control
var yard: Node3D
var _hero: Node3D
var _new: Array[String] = []           # the letters of this level, right to left on the posts
var _posts: Array[Node3D] = []
var _ghosts: Array[Node3D] = []        # the pale letter that waits on an empty post
var _plates: Array[Dictionary] = []    # {id, node, button, post (-1: in the grass), heard}
var _part: String = "meet"
var _drag: int = -1
var _drag_from := Vector2.ZERO
var _moved: bool = false
var _still: float = 0.0                # how long nobody has touched anything (the hand shows)
var _hand: Control
var _feather: Node3D
## A feather comes sailing down at the end (level 1.1).
var feather: bool = false
## Only these letters stand on the posts (else the first three of the level); with `extra` other pieces lie
## among them: then nothing is met first and nothing is asked afterwards (LostSigns).
var only: Array = []
var extra: Array = []
var _z: float = POST_Z
var _floor: float = 0.0


class Hand extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_hand", self, t)


func _ready() -> void:
	game_title = "পথের ফলক"
	if not only.is_empty():   # (only what has a sign may be asked for)
		pool_override.assign(only)
	for id in pool_override:
		if _new.size() < 3 and not id.contains("@") and not id.contains("^"):
			_new.append(id)
	_new.sort()   # (as the book has them)
	rounds_total = _new.size() + 2
	if not extra.is_empty():
		rounds_total = _new.size()
		_part = "place"
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_make_place()
	_z = _depth()
	_floor = 0.0 if yard is Yard else float(yard.call("ground", 0.0, _z))
	stage.callv("look", yard.get("view"))
	var n := _new.size()
	var pieces: Array[String] = _new.duplicate()
	pieces.append_array(extra)
	if not extra.is_empty():
		pieces.shuffle()
	for i in n:
		var x := _post_x(i, n)
		var post := yard.call("put", "sign_pole", Vector3(x, _floor, _z), SIZE, 0.0, yard) as Node3D
		yard.call("shade", post, 0.8)
		_posts.append(post)
		var ghost := Letters3D.letter(letter_text(_new[i]), Vector2(0.62, 0.58) * SIZE, Color("F3D9A0"))
		ghost.material_override = (ghost.material_override as StandardMaterial3D).duplicate()
		(ghost.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var holder := Node3D.new()
		holder.position = Vector3(x, _floor + POST_TOP * SIZE, _z + 0.25)
		holder.add_child(ghost)
		yard.add_child(holder)
		holder.visible = extra.is_empty()
		_ghosts.append(holder)
	for i in pieces.size():
		var plate := Letters3D.sign(stage, letter_text(pieces[i]), SIZE)
		yard.add_child(plate)
		plate.transform = _in_grass(i, pieces.size())
		yard.call("shade", plate, 0.01)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.gui_input.connect(_on_plate.bind(i))
		_root.add_child(button)
		_plates.append({"id": pieces[i], "node": plate, "button": button, "post": -1, "heard": false, "busy": false})
	_hero = yard.call("add_hero", Vector3(-3.45 if n == 2 else -3.72, _floor, _z + 0.4), 0.50, 1.42)
	_hand = Hand.new()
	_hand.set("game", self)
	_hand.size = BASE_SIZE
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_hand)
	_still = 0.0


func _make_place() -> void:
	yard = Yard.build(stage)
	yard.set("view", [Vector3(0.0, 2.05, 9.4), Vector3(0.0, 1.42, 0.0), 38.0])


func _depth() -> float:
	return POST_Z


## What happens after the last round (true: it calls _finish itself later).
func _after() -> bool:
	return false


## The first letter stands at the right, as Arabic is read.
func _post_x(i: int, n: int) -> float:
	return (1.75 - 3.5 * i) if n == 2 else 2.5 - 2.25 * i   # (the hero has the left)


func _in_grass(i: int, n: int) -> Transform3D:
	var turn := Basis.from_euler(Vector3(-1.02, 0.22 - 0.44 * (i % 2), 0.16 - 0.32 * (i % 2)))
	return Transform3D(turn.scaled(Vector3.ONE * SIZE * (1.0 if extra.is_empty() else 0.84)), Vector3(_post_x(i, n) * 0.78 if extra.is_empty() else 2.10 - 4.5 * i / maxf(1.0, n - 1.0), _floor + 0.40, _z + 2.0))


func _on_post(post: int) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3.ONE * SIZE), Vector3(_posts[post].position.x, _floor + POST_TOP * SIZE, _z + 0.15))


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel3d = stage.call("add_doel", Vector3(2.92 if extra.is_empty() else 3.35, _floor, _z + (2.1 if extra.is_empty() else 0.9)), 2.1, 2.75)
		yard.call("shade", _doel3d, 0.5)
		_scene3d = stage
		_child3d = _hero
		_doel.call("set_home", Vector2(1400, 620))
		_doel.set("bubble_offset", Vector2(-330, -210))).call_deferred()


# =============================================================================
# 1 Touch and hear
# =============================================================================

func _next_round() -> void:
	if _part == "meet":
		if _doel:
			_doel.call("say", "signs_meet", "", 4.2)
		_retask("ফলক ছুঁয়ে শোনো")
		return
	if _part == "place" and _round >= _new.size() and extra.is_empty():
		_begin_pick()
		return
	super._next_round()


func _hear(i: int) -> void:
	var plate := _plates[i]
	if plate["busy"]:
		return
	plate["busy"] = true
	_doel.call("hush")
	var node: Node3D = plate["node"]
	var rest := node.transform
	var up := Transform3D(Basis.from_scale(Vector3.ONE * SIZE * 1.12), Vector3(node.position.x * 0.9, _floor + 1.72, _z + 2.0))
	stage.call("act", _hero, "Point", 1.8)
	var tween := create_tween()
	tween.tween_property(node, "transform", up, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void:
		ListenManager.play_letter_sound(str(plate["id"]))
		yard.call("sparkle", node.position + Vector3(0.0, 0.2, 0.3), 14))
	tween.tween_property(node, "scale", Vector3.ONE * SIZE * 1.22, 0.16)
	tween.tween_property(node, "scale", Vector3.ONE * SIZE * 1.12, 0.22)
	tween.tween_interval(1.5)
	tween.tween_property(node, "transform", rest, 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		plate["busy"] = false
		plate["heard"] = true
		_still = 0.0
		if _part == "meet" and _plates.all(func(one: Dictionary) -> bool: return one["heard"]):
			_part = "place"
			_doel.call("say", "signs_place", "", 4.6)
			_retask("শুনে খুঁটিতে বসাও")
			super_next())


func super_next() -> void:
	super._next_round()


# =============================================================================
# 2 On the posts, 3 found by their sound
# =============================================================================

func _make_question(count: int) -> Dictionary:
	if _part == "place":
		return {"correct": _new[_round - 1], "choices": _new.duplicate()}
	var out := super._make_question(count)
	return {"correct": out["correct"], "choices": _new.duplicate()}


func _begin_pick() -> void:
	_part = "pick"
	_doel.call("say", "signs_pick", "", 3.6)
	_retask("শুনে ফলক ছোঁও")
	super._next_round()


func _start_round(_question: Dictionary) -> void:
	_still = 0.0
	if _part == "pick" and _round > _new.size() + 1:
		_change_places()


## The signs glide past each other (one before, one behind) to another post: the place never tells the answer.
func _change_places() -> void:
	_round_locked = true
	var order: Array = range(_plates.size())
	var before: Array = _plates.map(func(one: Dictionary) -> int: return one["post"])
	for tries in 12:
		order.shuffle()
		if order != before:
			break
	for i in _plates.size():
		_plates[i]["post"] = order[i]
		var node: Node3D = _plates[i]["node"]
		var from := node.position
		var to := _on_post(order[i]).origin
		var jump := create_tween()
		jump.tween_method(func(f: float) -> void: node.position = from.lerp(to, f) + Vector3(0.0, 0.16 * sin(PI * f), sin(PI * f) * (0.9 - 0.75 * i)), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	get_tree().create_timer(0.8).timeout.connect(func() -> void: _round_locked = false)


## After a miss: the pieces in the grass, or the signs on their posts, change places. (A piece keeps its number's place; which letter lies there is another.)
func _mix_answers() -> int:
	if _plates.any(func(one: Dictionary) -> bool: return one["busy"]):
		return 0
	var those := range(_plates.size()).filter(func(i: int) -> bool: return (int(_plates[i]["post"]) < 0) == (_part == "place"))
	if _part == "meet" or those.size() < 2:
		return 0
	var what: Array = those.map(func(i: int) -> Dictionary: return {"id": _plates[i]["id"], "node": _plates[i]["node"], "heard": _plates[i]["heard"]})
	var new_ := mix_order(those.size())
	for k in those.size():
		_plates[those[new_[k]]].merge(what[k], true)
	for i: int in those:
		_home(i)
	return those.size()


func _pick(i: int) -> void:
	if _part == "meet":
		_hear(i)
		return
	if _round_locked or _plates[i]["busy"]:
		return
	if _part == "place" and int(_plates[i]["post"]) >= 0:
		ListenManager.play_letter_sound(str(_plates[i]["id"]))
		return
	if _too_early():
		_home(i)
		return
	# The last one in the grass is no choice: it only wants to be put up.
	var left := _plates.filter(func(one: Dictionary) -> bool: return int(one["post"]) < 0).size()
	if _part == "place" and left == 1 and extra.is_empty():
		_round_locked = true
		_put_up(i)
		return
	if _answer(str(_plates[i]["id"])):
		if _part == "place":
			_put_up(i)
		else:
			_cheer(i)
	else:
		_wrong(i)


func _put_up(i: int) -> void:
	var post := _new.find(str(_plates[i]["id"]))
	_plates[i]["post"] = post
	var node: Node3D = _plates[i]["node"]
	var from := node.transform
	var to := _on_post(post)
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		node.transform = from.interpolate_with(to, f)
		node.position.y += 0.55 * sin(PI * f), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_ghosts[post].visible = false
		ListenManager.play_letter_sound(str(_plates[i]["id"]))
		yard.call("sparkle", to.origin + Vector3(0.0, 0.1, 0.3), 20))
	tween.tween_property(node, "scale", Vector3(1.10, 0.90, 1.0) * SIZE, 0.09)
	tween.tween_property(node, "scale", Vector3.ONE * SIZE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: stage.call("act", _hero, "Clap", 1.2))
	tween.tween_interval(1.3)
	tween.tween_callback(_round_done)


func _cheer(i: int) -> void:
	var node: Node3D = _plates[i]["node"]
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	yard.call("sparkle", node.position + Vector3(0.0, 0.2, 0.3), 22)
	var tween := create_tween()
	tween.tween_property(node, "scale", Vector3.ONE * SIZE * 1.16, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: ListenManager.play_letter_sound(str(_plates[i]["id"])))
	tween.tween_interval(1.1)
	tween.tween_property(node, "scale", Vector3.ONE * SIZE, 0.2)
	tween.tween_callback(_round_done)


func _wrong(i: int) -> void:
	var node: Node3D = _plates[i]["node"]
	var turn := node.rotation.z
	var shake := create_tween()
	for a: float in [0.12, -0.10, 0.06, 0.0]:
		shake.tween_property(node, "rotation:z", turn + a, 0.09)
	shake.tween_callback(_home.bind(i))


## Back to where it lay or hung.
func _home(i: int) -> void:
	var plate := _plates[i]
	var to := _in_grass(i, _plates.size()) if int(plate["post"]) < 0 else _on_post(plate["post"])
	create_tween().tween_property(plate["node"], "transform", to, 0.3).set_trans(Tween.TRANS_SINE)


## The last thing of the level: a feather sails down between the signs.
func _finish() -> void:
	if _after():
		return
	if _feather or not feather:
		super._finish()
		return
	_feather = yard.call("put", "doel_feather", Vector3(-0.6, 3.6, _z + 1.6), 1.5, 0.5, yard)
	var to := Vector3(0.15, 0.06, _z + 2.5)
	var fall := create_tween()
	fall.tween_method(func(f: float) -> void:
		_feather.position = Vector3(lerpf(-0.6, to.x, f) + 0.55 * sin(f * 9.0) * (1.0 - f), lerpf(3.6, to.y, f), lerpf(_z + 1.6, to.z, f))
		_feather.rotation = Vector3(0.5 * cos(f * 9.0) * (1.0 - f), 0.5 + f * 1.6, 0.6 * sin(f * 9.0) * (1.0 - f)), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	fall.tween_callback(func() -> void:
		stage.call("act", _doel3d, "Surprise", 1.6)
		_doel.call("say", "signs_feather", "", 3.4))
	fall.tween_interval(3.6)
	fall.tween_callback(_finish)


# =============================================================================
# Touch
# =============================================================================

func _on_plate(event: InputEvent, i: int) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		_still = 0.0
		if button.pressed:
			_drag = i
			_drag_from = _to_board(button.global_position)
			_moved = false
		elif _drag == i:
			_drag = -1
			if _moved:
				_let_go(i)
			else:
				_pick(i)
	elif event is InputEventMouseMotion and _drag == i and _part == "place" and int(_plates[i]["post"]) < 0 and not _round_locked:
		var p := _to_board((event as InputEventMouseMotion).global_position)
		if not _moved and p.distance_to(_drag_from) > 16.0:
			_moved = true
		if _moved:
			var node: Node3D = _plates[i]["node"]
			node.transform = Transform3D(Basis.from_scale(Vector3.ONE * SIZE * 1.05), stage.call("before", p, 6.2) as Vector3)


## Near any empty post counts as "here": which letter it is decides, not the aim.
func _let_go(i: int) -> void:
	var at := (_plates[i]["node"] as Node3D).position
	var here: Vector2 = stage.call("project", at)
	for post in _posts.size():
		var goal: Vector2 = stage.call("project", _on_post(post).origin)
		if here.distance_to(goal) < 210.0:
			_pick(i)
			return
	note_slip("drag")
	_home(i)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	for plate in _plates:
		var node: Node3D = plate["node"]
		var c: Vector2 = stage.call("project", node.position)
		var edge: Vector2 = stage.call("project", node.position + stage.camera.global_basis.x * 0.56 * SIZE)
		var r := maxf(118.0, absf(edge.x - c.x) + 14.0)
		var button: Button = plate["button"]
		button.position = c - Vector2(r, r)
		button.size = Vector2(r, r) * 2.0
	for i in _ghosts.size():
		if _ghosts[i].visible:
			var on := _part == "place" and _round >= 1 and _new[i] == str(_current.get("correct", ""))
			_ghosts[i].scale = Vector3.ONE * (1.0 + (0.07 * sin(_clock * 4.0) if on else 0.0))


## A hand shows the first touch, and the first way to a post.
func _draw_hand(ci: Control, t: float) -> void:
	if not extra.is_empty() and not _round_locked and _round >= 1:   # the post that waits
		var at: Vector2 = stage.call("project", _on_post(_new.find(str(_current.get("correct", "")))).origin)
		ci.draw_arc(at, 84.0 + 5.0 * sin(t * 4.0), 0.0, TAU, 48, Color(1.0, 0.80, 0.25, 0.9), 8.0, true)
		for k in 3:
			ci.draw_circle(at + Vector2(-26.0 + 26.0 * k, 0.0), 6.0 + 2.0 * sin(t * 4.0 + k), Color(1.0, 0.93, 0.70, 0.95))
	if _still < (2.2 if _part == "meet" else 6.0) or _round_locked or _part == "pick" or _drag >= 0:
		return
	if not extra.is_empty():   # one after the other goes up to the post: how, never which
		var each := _plates.filter(func(p: Dictionary) -> bool: return int(p["post"]) < 0)
		if _round == 1 and _part == "place" and not each.is_empty():
			var from: Vector2 = stage.call("project", (each[int(t * 0.45) % each.size()]["node"] as Node3D).position)
			var to: Vector2 = stage.call("project", _on_post(_new.find(str(_current.get("correct", "")))).origin)
			HandArt.draw(ci, from.lerp(to, smoothstep(0.1, 0.9, fmod(t * 0.45, 1.0))), 1.0, 1.0, 0.0)
		return
	for i in _plates.size():
		var plate := _plates[i]
		if plate["busy"]:
			return
		if (_part == "meet" and not plate["heard"]) or (_part == "place" and _round == 1 and str(plate["id"]) == str(_current.get("correct", ""))):
			var at: Vector2 = stage.call("project", (plate["node"] as Node3D).position)
			if _part == "place":
				at = at.lerp(stage.call("project", _on_post(_new.find(str(plate["id"]))).origin), smoothstep(0.1, 0.9, fmod(t * 0.45, 1.0)))
			else:
				HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
			HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
			return


func _choice_control(letter_id: String) -> Control:
	for plate in _plates:
		if str(plate["id"]) == letter_id:
			return plate["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for plate in _plates:
		out.append(plate["button"])
	return out
