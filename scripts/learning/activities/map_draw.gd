extends "res://scripts/ui/mini_games/mini_game.gd"
## নকশার পথ আঁকি (level 1.10) - on the painted map two letters lie at the ends of the ways. First they are
## touched and heard. Then one is heard, and the child draws the way to it from the bridge
## with a finger (a tap on the letter does it too); golden steps walk along the way. How the
## finger wanders is no mistake: only where it ends is an answer.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const MAP := Rect2(296, 176, 1008, 709)
## Points of the picture (tools/village_map.py: WAYS).
const TRUNK := [[640, 790], [640, 690], [640, 600]]
const UP := [[640, 600], [655, 500], [640, 385]]
const ENDS := [[[640, 600], [560, 545], [450, 520], [320, 575]], [[640, 600], [720, 545], [830, 520], [955, 575]], [[640, 385], [560, 330], [450, 312], [325, 350]], [[640, 385], [720, 330], [830, 312], [955, 350]]]
const MEDAL := 176.0

var only: Array = []
var _letters: Array[String] = []
var _marks: Array[Dictionary] = []    # {id, button, way, heard, busy}
var _part: String = "meet"
var _order: Array[String] = []
var _paint: Control
var _line := PackedVector2Array()     # what the finger draws
var _steps := PackedVector2Array()    # the way that was right, walked by golden steps
var _walked: float = 0.0
var _drawing: bool = false
var _still: float = 0.0


class Paint extends Control:
	var game: Object
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_ways", self)


func _ready() -> void:
	game_title = "নকশার পথ আঁকি"
	_letters.assign(only if not only.is_empty() else pool_override.slice(0, 2))
	pool_override = _letters.duplicate()
	rounds_total = 4
	super._ready()


func _build_scene() -> void:
	var stage: Control = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	var garden := Garden.build(stage, false, true)
	stage.call("look", Vector3(0.0, 3.4, 18.6), Vector3(0.0, 1.6, 4.0), 44.0)
	_scene3d = stage
	_child3d = garden.call("add_hero", Vector3(-4.0, 0.0, 12.6), 0.6, 1.5)
	var picture := TextureRect.new()
	picture.texture = preload("res://assets/premium/ui/play/T_VillageMap.webp")
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.position = MAP.position
	picture.size = MAP.size
	picture.mouse_filter = Control.MOUSE_FILTER_STOP
	picture.gui_input.connect(_on_map)
	_root.add_child(picture)
	_paint = Paint.new()
	_paint.set("game", self)
	_paint.size = BASE_SIZE
	_paint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_paint)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.call("set_home", Vector2(1420, 760))
		_doel.set("bubble_offset", Vector2(-110, -250))
		_doel.call("set_bubble_width", 260.0)).call_deferred()


static func _on(p: Array) -> Vector2:
	return MAP.position + Vector2(float(p[0]) / 1280.0, float(p[1]) / 900.0) * MAP.size


## The whole way from the bridge to an end, soft through its points.
static func _way_to(end: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for p: Array in TRUNK + (UP.slice(1) if end >= 2 else []) + (ENDS[end] as Array).slice(1):
		points.append(_on(p))
	var out := PackedVector2Array()
	for i in points.size() - 1:
		for k in 10:
			out.append(points[i].cubic_interpolate(points[i + 1], points[maxi(i - 1, 0)], points[mini(i + 2, points.size() - 1)], k / 10.0))
	out.append(points[-1])
	return out


func _put_marks(ids: Array, ends: Array) -> void:
	for one in _marks:
		(one["button"] as Button).queue_free()
	_marks.clear()
	for i in ids.size():
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		button.size = Vector2(MEDAL, MEDAL)
		button.pivot_offset = button.size * 0.5
		var medal := GameFrame.Medal.new()
		medal.size = button.size
		medal.radius = MEDAL * 0.46
		button.add_child(medal)
		button.add_child(make_letter(letter_text(str(ids[i])), button.size * 0.5, button.size * 0.60))
		var way := _way_to(ends[i])
		button.position = way[-1] - button.size * 0.5 + Vector2(0.0, -10.0)
		button.pressed.connect(_pick.bind(i))
		_root.add_child(button)
		KidUI.pop_in(button)
		_marks.append({"id": str(ids[i]), "button": button, "way": way, "heard": false, "busy": false})
	_root.move_child(_paint, _root.get_child_count() - 1)
	if _doel:
		_root.move_child(_doel, _root.get_child_count() - 1)


func _next_round() -> void:
	if _part == "meet":
		_doel.call("say", "map_meet", "", 4.0)
		_retask("হরফ ছুঁয়ে শোনো")
		_put_marks(_letters, [3, 2])
		return
	super._next_round()


func _pick_correct() -> String:
	if _order.is_empty():
		for tries in 20:
			_order = _letters + _letters + _letters
			_order.shuffle()
			var thrice := false
			for i in _order.size() - 2:
				thrice = thrice or (_order[i] == _order[i + 1] and _order[i] == _order[i + 2])
			if not thrice:
				break
	return _order.pop_front()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _letters.duplicate()}


func _start_round(_question: Dictionary) -> void:
	_steps = PackedVector2Array()
	_line = PackedVector2Array()
	_still = 0.0
	var ids := _letters.duplicate()
	ids.shuffle()
	# First the near ends, then the far ones, at last crosswise.
	_put_marks(ids, [[1, 0], [1, 0], [3, 2], [3, 2], [3, 0], [1, 2]][(_round - 1) % 6])


func _hear(i: int) -> void:
	var one := _marks[i]
	if one["busy"]:
		return
	one["busy"] = true
	_still = 0.0
	_doel.call("hush")
	var button: Button = one["button"]
	ListenManager.play_letter_sound(str(one["id"]))
	_joy_at(button.position + button.size * 0.5)
	var up := create_tween()
	up.tween_property(button, "scale", Vector2.ONE * 1.35, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_interval(1.3)
	up.tween_property(button, "scale", Vector2.ONE, 0.3)
	up.tween_callback(func() -> void:
		one["busy"] = false
		one["heard"] = true
		if _part == "meet" and _marks.all(func(each: Dictionary) -> bool: return each["heard"]):
			_part = "apart"
			_doel.call("say", "leaf_dot", "", 4.0)
			get_tree().create_timer(4.4).timeout.connect(func() -> void:
				if is_inside_tree():
					_part = "find"
					_doel.call("say", "map_draw", "", 4.0)
					_retask("শুনে পথ আঁকো")
					super_next()))


func super_next() -> void:
	super._next_round()


func _pick(i: int) -> void:
	if i >= _marks.size():
		return
	if _part == "meet":
		_hear(i)
		return
	if _part != "find" or _round_locked or _too_early():
		_line = PackedVector2Array()
		return
	_still = 0.0
	var button: Button = _marks[i]["button"]
	if not _answer(str(_marks[i]["id"])):
		_line = PackedVector2Array()
		var no := create_tween()
		for a: float in [0.12, -0.10, 0.06, 0.0]:
			no.tween_property(button, "rotation", a, 0.09)
		return
	_line = PackedVector2Array()
	_steps = _marks[i]["way"]
	_walked = 0.0
	var walk := create_tween()
	walk.tween_property(self, "_walked", 1.0, 1.7)
	walk.tween_callback(func() -> void:
		ListenManager.play_letter_sound(str(_marks[i]["id"]))
		_joy_at(button.position + button.size * 0.5)
		if _child3d and _scene3d:
			_scene3d.call("act", _child3d, "Celebrate", 1.4))
	walk.tween_property(button, "scale", Vector2.ONE * 1.2, 0.2)
	walk.tween_property(button, "scale", Vector2.ONE, 0.2)
	walk.tween_interval(0.9)
	walk.tween_callback(_round_done)


## After a miss the letters go to the ends of other ways.
func _mix_answers() -> int:
	if _part != "find" or _marks.size() < 2 or _drawing:
		return 0
	var ways: Array = _marks.map(func(one: Dictionary) -> PackedVector2Array: return one["way"])
	var new_ := mix_order(_marks.size())
	for i in _marks.size():
		_marks[i]["way"] = ways[new_[i]]
		var button: Button = _marks[i]["button"]
		create_tween().tween_property(button, "position", (ways[new_[i]] as PackedVector2Array)[-1] - button.size * 0.5 + Vector2(0.0, -10.0), MIX_TIME).set_trans(Tween.TRANS_SINE)
	return _marks.size()


## The finger draws; where it is let go near a letter, that one is meant.
func _on_map(event: InputEvent) -> void:
	if _part != "find" or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var at := MAP.position + (event as InputEventMouseButton).position
		if (event as InputEventMouseButton).pressed:
			_drawing = true
			_line = PackedVector2Array([at])
		elif _drawing:
			_drawing = false
			for i in _marks.size():
				var button: Button = _marks[i]["button"]
				if at.distance_to(button.position + button.size * 0.5) < 150.0 and _line.size() > 4:
					_pick(i)
					return
			_line = PackedVector2Array()
	elif event is InputEventMouseMotion and _drawing:
		var at := MAP.position + (event as InputEventMouseMotion).position
		if _line.is_empty() or _line[-1].distance_to(at) > 8.0:
			_line.append(at)
			_still = 0.0


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta


func _draw_ways(ci: Control) -> void:
	for i in range(0, _line.size(), 3):
		ci.draw_circle(_line[i], 9.0, Color("8A5A14"))
		ci.draw_circle(_line[i], 6.5, Color("FFD45A"))
	if not _steps.is_empty():
		var upto := int(_walked * (_steps.size() - 1))
		for i in range(0, upto + 1, 2):
			ci.draw_circle(_steps[i], 10.0, Color("8A5A14"))
			ci.draw_circle(_steps[i], 7.0, Color("FFD45A"))
		var at := _steps[upto]
		ci.draw_circle(at, 26.0, Color(1.0, 0.85, 0.35, 0.45))
		ci.draw_circle(at, 17.0, Color("0B6B43"))
		ci.draw_arc(at, 17.0, 0.0, TAU, 32, Color("F2B63C"), 5.0, true)
	elif _part == "find" and not _round_locked:
		var start := _on(TRUNK[0])
		var beat := 0.5 + 0.5 * sin(_clock * 4.0)
		ci.draw_arc(start, 30.0 + 6.0 * beat, 0.0, TAU, 40, Color(1.0, 0.80, 0.25, 0.9), 6.0, true)
		if _round == 1 and _still > 2.4 and _line.is_empty():   # the way both have in common
			var both := _way_to(0).slice(0, 22)
			var f := smoothstep(0.1, 0.9, fmod(_clock * 0.45, 1.0))
			HandArt.draw(ci, both[int(f * (both.size() - 1))], 1.0, 1.0, 0.0)
	if _part == "meet" and _still > 2.4:
		for one in _marks:
			if not one["heard"] and not one["busy"]:
				var button: Button = one["button"]
				HandArt.draw(ci, button.position + button.size * 0.6 + Vector2(6, 16.0 * absf(sin(_clock * 3.0))), 1.0, 1.0, 0.0)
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


func _teaches_itself() -> bool:
	return true   # (its own hand touches, then draws the way)
