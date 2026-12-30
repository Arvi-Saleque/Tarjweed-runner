extends "res://scripts/learning/isles/mk_game.gd"
## দড়ির গোলকধাঁধা (3.8) - letters on the heads of posts, three on the right and three on the left. One hears two names and ties a rope from the first letter to the last, with two
## touches or in one stroke of the finger. The joined shape stands apart on its own leaf. Rope by rope the fallen part of the bridge hangs safely again.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
const PEG := preload("res://assets/premium/ui/play/T_IsleAnchor.webp")
const ROPE := Color("D9A955")
var _pegs: Array[Tile] = []              # right ones first, then left ones
var _from := -1
var _finger := Vector2.INF
var _to := -1
var _made: Control
var _lines: Control


func _ready() -> void:
	game_title = "দড়ির গোলকধাঁধা"
	if at.is_empty():
		at = "cliff"
	super._ready()
	rounds_total = items.size()


func _build_scene() -> void:
	TownArea.next_state = {"cable": 1, "bridge": 0}
	super._build_scene()


func _build_board() -> void:
	sheet(Rect2(MID - 190, 640, 380, 236))
	_lines = Control.new()
	_lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lines.draw.connect(_draw_rope)
	board.add_child(_lines)


func _start_round(question: Dictionary) -> void:
	clear(_pegs)
	if is_instance_valid(_made):
		_made.queue_free()
	_from = -1
	_to = -1
	_finger = Vector2.INF
	_busy = false
	task("প্রথমে ডানেরটা, তারপর বাঁয়েরটা")
	var ids := Murakkab.letters(str(question["correct"]))
	for side in 2:
		var bag: Array[String] = [ids[0] if side == 0 else ids[-1]]
		bag.append_array(rivals(bag[0], ids, 2))
		bag.shuffle()
		for i in 3:
			var peg := new_tile(bag[i], Vector2(MID + (410.0 if side == 0 else -410.0) + (0.0 if i == 1 else (-34.0 if side == 0 else 34.0)), 326.0 + 206.0 * i), 186.0, PEG)
			peg.still = true
			peg.mouse_filter = Control.MOUSE_FILTER_IGNORE      # (the whole board listens: a stroke may begin on one post and end on another)
			_pegs.append(peg)
	board.move_child(_lines, -1)
	_lines.modulate.a = 1.0
	_lines.queue_redraw()
	if _round == 1:
		_doel.call("say", "mk_ropes", "", 4.4)


func _peg_at(at_: Vector2) -> int:
	for i in _pegs.size():
		if is_instance_valid(_pegs[i]) and _pegs[i].middle().distance_to(at_) < 104.0:
			return i
	return -1


func _input(event: InputEvent) -> void:
	if _busy or _round_locked or _pegs.is_empty() or not event is InputEventMouse:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouse).position
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var peg := _peg_at(at_)
		if (event as InputEventMouseButton).pressed:
			if peg >= 0:
				_touch(peg)
		else:
			if peg >= 3 and _from >= 0 and _finger != Vector2.INF:
				_touch(peg)
			_finger = Vector2.INF
			_lines.queue_redraw()
	elif event is InputEventMouseMotion and _from >= 0 and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		if at_.distance_to(_pegs[_from].middle()) > 110.0:
			_finger = at_
			_lines.queue_redraw()


func _touch(i: int) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	var peg := _pegs[i]
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var due := 0 if _from < 0 else ids.size() - 1
	if i < 3 and _from >= 0:                 # (another one on the right: that is the first now)
		_from = -1
		due = 0
	if i >= 3 and _from < 0:
		peg.shake()
		_doel.call("say", "mk_right_first", "", 2.4)
		return
	answered(item, due, peg.item == ids[due], true, false, peg.item)
	if peg.item != ids[due]:
		mark(item, false, "")
		_finger = Vector2.INF
		peg.shake()
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		name_it(ids[due])
		if _round_misses >= help_after():
			_give_hint()
		return
	_doel.call("hide_help")
	peg.hop()
	name_it(peg.item)
	if due == 0:
		_from = i
		_lines.queue_redraw()
		return
	_to = i
	_finger = Vector2.INF
	_lines.queue_redraw()
	_round_locked = true
	mark(item, true)
	_tie.call_deferred(item)


func _tie(item: String) -> void:
	await wait(0.6)
	BambooIsle.raise_deck(place, 0.0, mini(4, ceili(4.0 * _round / rounds_total)))
	create_tween().tween_property(_lines, "modulate:a", 0.0, 0.4)      # (the rope goes over to the bridge: nothing lies across the writing)
	await wait(0.4)
	_made = word(item, Vector2(MID, 752), Vector2(300, 170), 190.0)
	_made.set("gap", 150.0)
	_made.call("set_apart", 1.0)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await (_made.call("join", 0.7) as Tween).finished
	if not is_inside_tree():
		return
	_made.call("hop")
	joy(Vector2(MID, 752))
	await hear(item)
	await wait(0.9)
	_round_done()


## The rope: from post to post, or from the first post to the finger. It hangs through a little.
func _draw_rope() -> void:
	if _from < 0 or not is_instance_valid(_pegs[_from]):
		return
	var a := _pegs[_from].middle()
	_lines.draw_arc(a, 98.0, 0.0, TAU, 40, ROPE.lightened(0.3), 9.0, true)
	var b := _pegs[_to].middle() if _to >= 0 else _finger
	if b == Vector2.INF:
		return
	var way := (b - a).normalized()
	a += way * 92.0
	if _to >= 0:
		b -= way * 92.0
	var line := PackedVector2Array()
	for k in 17:
		var f := k / 16.0
		line.append(a.lerp(b, f) + Vector2(0.0, 34.0 * sin(f * PI)))
	_lines.draw_polyline(line, ROPE.darkened(0.35), 20.0, true)
	_lines.draw_polyline(line, ROPE, 13.0, true)
	for k in range(0, 16):
		_lines.draw_line(line[k] + Vector2(-4, -5), line[k] + Vector2(5, 5), ROPE.darkened(0.25), 3.0, true)


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for i in _pegs.size():
		if is_instance_valid(_pegs[i]) and (i < 3) == (_from < 0) and _pegs[i].item == (ids[0] if _from < 0 else ids[-1]):
			return _pegs[i]
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var peg := _choice_control("") as Tile
	return ["tap", peg.middle(), Vector2.ZERO] if peg else ["", Vector2.ZERO, Vector2.ZERO]


## The whole board listens, not the posts: first those on the right, then those on the left.
func _first_places() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i in _pegs.size():
		if is_instance_valid(_pegs[i]) and (i < 3) == (_from < 0):
			out.append(_on_board(_pegs[i]))
	return out
