extends "res://scripts/learning/activities/ant_path.gd"
## পিঁপড়াদের নিরাপদ পথ (level 1.21) - down among the grass, as in 1.4: the ants' way home is broken in places. By its name the
## right stone is chosen and lies down in the hole, twice; over a puddle goes the leaf whose letter has no dot; the grain of
## sugar whose name is heard feeds them; and where the way parts, one half under the wheels of the cart, one through safe grass,
## the child draws the safe one with its finger. No ant is ever harmed: on the wrong way nobody walks.

const HandArt = preload("res://scripts/ui/hand_art.gd")
const KINDS := ["stone", "stone", "leaf", "sugar", "draw"]
const STOPS: Array[float] = [-5.4, -3.1, -0.9, 1.2, 2.9]
const BARE := ["06_hha", "08_dal", "10_ra", "12_sin", "14_sad", "16_taa", "18_ain", "22_kaf", "23_lam", "24_mim", "26_waw", "27_ha"]
const DOTTED := ["02_ba", "03_ta", "05_jim", "07_kha", "09_dhal", "13_shin", "19_ghain", "20_fa", "25_nun"]

var _gap: Node3D
var _pieces: Array[Dictionary] = []    # {id, node, at}
var _laid: Array[Vector3] = []         # what lies over the holes now: the ants walk on it
var _drawing: bool = false
var _dots: Array[Vector3] = []         # the safe way, to be drawn
var _bad: Array[Vector3] = []          # the other one
var _next_dot: int = 0
var _finger := Vector2.INF
var _line: Node2D
var _pad: Control
var _still: float = 0.0
var _low_eye: float = 0.0


class Lines extends Node2D:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_lines", self, t)


func _ready() -> void:
	super._ready()
	game_title = "পিঁপড়াদের নিরাপদ পথ"
	rounds_total = KINDS.size()
	_eye = STOPS[0] - 1.6


func _build_scene() -> void:
	super._build_scene()
	ants.lift = _over
	var wheel: Node3D = stage.call("add_village", "cart_wheel", ants.on_ground(9.0, 1.1) + Vector3(0.0, 1.3, 0.0), 2.0, 0.9)
	wheel.name = "Wheel"
	_pad = Control.new()
	_pad.name = "Pad"
	_pad.size = BASE_SIZE
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.gui_input.connect(_on_pad)
	_root.add_child(_pad)
	_line = Lines.new()
	_line.set("game", self)
	_root.add_child(_line)


## How high one walks over a stone or a leaf that has been laid.
func _over(x: float, z: float) -> float:
	for at in _laid:
		var d := Vector2(x - at.x, z - at.z).length()
		if d < 0.95:
			return ants.height(x, z) + 0.26 * smoothstep(0.95, 0.6, d)
	return NAN


## From a little above the ants, not from the sky.
func _aim() -> void:
	var z := _mid(_eye)
	stage.look(Vector3(_eye + 0.2, 5.4, z + 6.4).lerp(Vector3(4.9, 6.6, 6.2), _low_eye), Vector3(_eye + 0.7, 0.0, z + 0.35).lerp(Vector3(5.4, 0.6, -3.4), _low_eye), 44.0)


func _kind() -> String:
	return KINDS[(_round - 1) % KINDS.size()]


func _choice_count() -> int:
	return 3


func _make_question(count: int) -> Dictionary:
	match _kind():
		"leaf":
			var some := BARE.duplicate()
			some.shuffle()
			some.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
			var others := DOTTED.duplicate()
			others.shuffle()
			var out: Array[String] = [some[0], others[0], others[1]]
			out.shuffle()
			return {"correct": some[0], "choices": out}
		"draw":
			return {"correct": "safe", "choices": ["safe"]}
	var made := super._make_question(count)
	return made


func _pick_correct() -> String:            # (the weakest of all 29 first, as everywhere)
	var picked: String = Mastery.pick(_pool, _recent)
	_recent.append(picked)
	return picked


func _start_round(question: Dictionary) -> void:
	_clear_stones()
	var kind := _kind()
	asks = {} if kind in ["stone", "sugar"] else {"seen": ""}
	_retask({"stone": "নাম শুনে পাথর বসাও", "leaf": "যে হরফে নুকতা নেই", "sugar": "নাম শুনে চিনি দেখাও", "draw": "নিরাপদ পথ আঁকো"}[kind])
	if _round != 2:
		_doel.call("say", {"stone": "aw_start", "leaf": "aw_leaf", "sugar": "aw_sugar", "draw": "aw_draw"}[kind], "", 3.6)
	_still = 0.0
	if kind == "draw":
		_begin_draw()
		return
	var x := STOPS[_round - 1]
	var z := _mid(x)
	if kind != "sugar":
		_gap = stage.call("add_village", "dig_hole" if kind == "stone" else "bump_puddle", ants.on_ground(x, z) + Vector3(0.0, 0.03, 0.0), 0.56 if kind == "stone" else 1.05, 0.3)
		(_gap as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ids.assign(question.get("choices", []))
	for i in _ids.size():
		var at: Vector3 = ants.on_ground(x + (1.40 if _round == 1 else 0.5) + 1.95 * (i - 1), z + (1.95 if _round == 1 else 2.15))   # (at first the dry leaf lies in front)
		var node := Node3D.new()
		ants.add_child(node)
		node.position = at + Vector3(0.0, 0.50 if kind == "leaf" else 0.05, 0.0)   # (a leaf leans to the eye: its front must not lie in the ground)
		match kind:
			"stone":
				_part("letter_stone", node, 1.0, 0.4 * i)
				_write(node, _ids[i], 0.33, 0.70)
				node.rotation.x = 0.50
			"leaf":
				_part("lotus_leaf", node, 0.66, 0.9 * i)
				_part("leaf_medal", node, 0.88, 0.0)   # (green on green is hard to see)
				_write(node, _ids[i], 0.12, 0.72)
				node.rotation.x = 0.46
			"sugar":
				var grain := MeshInstance3D.new()
				grain.mesh = AntWorld._grain_of_sugar()
				grain.material_override = AntWorld.sugar_look(ants.get("_sun"))
				grain.scale = Vector3.ONE * 1.15
				grain.position = Vector3(0.0, 0.32, -0.45)
				grain.name = "Grain"
				node.add_child(grain)
				var plate: Node3D = Letters3D.sign(stage, letter_text(_ids[i]), 0.92)
				node.add_child(plate)
				plate.position = Vector3(0.0, 0.46, 0.42)
				plate.rotation.x = -0.42
		node.scale = Vector3.ONE * 0.05
		create_tween().tween_property(node, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.10 * i)
		_stones.append(node)
		_faces.append(at)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.pressed.connect(_pick.bind(i))
		_root.add_child(button)
		_buttons_.append(button)


func _part(kind: String, on: Node3D, size: float, turn: float) -> void:
	(stage.call("add_village", kind, Vector3.ZERO, size, turn, on) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _write(on: Node3D, id: String, high: float, wide: float) -> void:
	var lay := Node3D.new()
	lay.name = "Lay"
	lay.rotation.x = -PI * 0.5
	lay.position.y = high
	lay.add_child(Letters3D.letter(letter_text(id), Vector2(wide, wide * 0.84)))
	on.add_child(lay)


func _pick(i: int) -> void:
	if _round_locked or _too_early() or i >= _stones.size():
		return
	var node := _stones[i]
	if not _answer(_ids[i]):
		var no := create_tween()
		for a: float in [0.16, -0.14, 0.08, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.09)
		return
	ListenManager.play_letter_sound(_ids[i])
	for k in _stones.size():
		if k != i:
			create_tween().tween_property(_stones[k], "scale", Vector3.ONE * 0.01, 0.4)
	_joy_at(_to_board(stage.get_global_transform() * (stage.call("project", node.position) as Vector2)))
	var x := STOPS[_round - 1]
	var z := _mid(x)
	if _kind() == "sugar":
		_to_sugar(node)
		return
	# The piece goes over the hole and lies there; the ants walk on it.
	_stones.remove_at(i)
	_faces.remove_at(i)
	(_buttons_[i] as Button).queue_free()
	_buttons_.remove_at(i)
	_ids.remove_at(i)
	var from := node.position
	var to: Vector3 = ants.on_ground(x, z) + Vector3(0.0, 0.02, 0.0)
	var lean := node.rotation.x
	var lay := create_tween()
	lay.tween_method(func(f: float) -> void:
		node.position = from.lerp(to, f) + Vector3(0.0, 1.3 * sin(PI * f), 0.0)
		node.rotation.x = lerpf(lean, 0.0, f), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	lay.tween_callback(func() -> void:
		AudioManager.play_impact()
		_laid.append(to)
		_troop_to(x + 1.35))
	lay.tween_property(self, "_eye", STOPS[mini(_round, STOPS.size() - 1)] - 0.5, 1.6).set_trans(Tween.TRANS_SINE)
	lay.tween_interval(0.5)
	lay.tween_callback(_round_done)


func _troop_to(x: float) -> void:
	for k in _troop.size():
		var ant := _troop[k]
		var stop := x - 0.62 * k
		get_tree().create_timer(0.14 * k).timeout.connect(func() -> void:
			if not is_inside_tree():
				return
			var way: Array = []
			var from := (ant["pos"] as Vector3).x
			for f in 5:
				var at := lerpf(from, stop, (f + 1) / 5.0)
				way.append(Vector2(at, _mid(at) + 0.12 * (1 if k % 2 == 0 else -1)))
			ants.walk(ant, way, 2.4))


## They run to the grain, it grows less, and off they go again.
func _to_sugar(node: Node3D) -> void:
	var at := node.position
	for k in _troop.size():
		var a := -1.9 + 0.62 * k
		ants.walk(_troop[k], [Vector2(at.x + 1.05 * cos(a), at.z - 0.45 + 0.75 * sin(a))], 2.6)
	var eat := create_tween()
	eat.tween_interval(1.3)
	eat.tween_property(node.get_node("Grain"), "scale", Vector3.ONE * 0.1, 1.0)
	eat.tween_callback(func() -> void:
		AudioManager.play_coin_sound()
		_troop_to(STOPS[4] - 0.7))
	eat.tween_property(self, "_low_eye", 1.0, 1.7).set_trans(Tween.TRANS_SINE)
	eat.tween_interval(0.3)
	eat.tween_callback(_round_done)


# The way that is drawn ---------------------------------------------------------

func _begin_draw() -> void:
	var from := Vector2(STOPS[4], _mid(STOPS[4]))
	var d: Vector3 = ants.door
	for one: Vector2 in [from, Vector2(3.9, from.y - 0.35), Vector2(4.8, from.y - 1.15), Vector2(5.5, lerpf(from.y, d.z, 0.62)), Vector2(d.x, d.z + 0.55)]:
		_dots.append(ants.on_ground(one.x, one.y) + Vector3(0.0, 0.10, 0.0))
	for one: Vector2 in [from, Vector2(4.4, from.y + 0.55), Vector2(5.8, from.y + 0.85), Vector2(7.3, 1.0)]:
		_bad.append(ants.on_ground(one.x, one.y) + Vector3(0.0, 0.10, 0.0))
	_next_dot = 0
	_drawing = true
	_pad.mouse_filter = Control.MOUSE_FILTER_STOP


func _spot(at: Vector3) -> Vector2:
	return _to_board(stage.get_global_transform() * (stage.call("project", at) as Vector2))


func _on_pad(event: InputEvent) -> void:
	if not _drawing:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_finger = (event as InputEventMouseButton).position if (event as InputEventMouseButton).pressed else Vector2.INF
	elif event is InputEventMouseMotion and _finger != Vector2.INF:
		_finger = (event as InputEventMouseMotion).position
	if _finger == Vector2.INF:
		return
	_still = 0.0
	while _next_dot < _dots.size() and _finger.distance_to(_spot(_dots[_next_dot])) < 84.0:
		_next_dot += 1
		AudioManager.play_ui_sound(AudioManager.ui_click)
	if _next_dot >= _dots.size():
		_drawn()
	elif _next_dot <= 2 and [2, 3].any(func(k: int) -> bool: return _finger.distance_to(_spot(_bad[k])) < 70.0):
		note_slip("way")                   # towards the wheels: nobody goes there
		_finger = Vector2.INF
		_next_dot = 0
		_doel.call("say", "choose_ants", "", 3.6)


func _drawn() -> void:
	_drawing = false
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not _answer("safe"):
		return
	for k in _troop.size():
		var ant := _troop[k]
		var way: Array = []
		for dot in _dots:
			way.append(Vector2(dot.x + 0.1 * (1 if k % 2 == 0 else -1), dot.z))
		way.append(Vector2(ants.door.x + 0.1, ants.door.z - 0.7))
		get_tree().create_timer(0.30 * k).timeout.connect(func() -> void:
			if is_inside_tree():
				ants.walk(ant, way, 2.0, func() -> void: ant["pos"] = Vector3(0, -60, 0)))
	await get_tree().create_timer(3.6).timeout
	if not is_inside_tree():
		return
	_doel.call("say", "aw_home", "", 3.0)
	await get_tree().create_timer(3.2).timeout
	if is_inside_tree():
		_round_done()


func _draw_lines(ci: Node2D, t: float) -> void:
	if _dots.is_empty():
		return
	for k in 2:                            # both ways, dotted
		var way: Array[Vector3] = [_dots, _bad][k]
		var curve := Curve2D.new()
		for i in way.size():
			curve.add_point(_spot(way[i]))
		var long := curve.get_baked_length()
		var step := 0.0
		while step < long:
			ci.draw_circle(curve.sample_baked(step), 6.5, Color(1.0, 0.98, 0.86, 0.85 if _drawing else 0.4), true, -1.0, true)
			step += 28.0
	var done := PackedVector2Array()
	for i in _next_dot:
		done.append(_spot(_dots[i]))
	if _finger != Vector2.INF and _drawing and not done.is_empty():
		done.append(_finger)
	if done.size() > 1:
		ci.draw_polyline(done, Color(1.0, 0.80, 0.22, 0.95), 20.0, true)
	if _drawing and _next_dot < _dots.size():
		var at := _spot(_dots[_next_dot])
		ci.draw_arc(at, 34.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 32, Color(1.0, 0.86, 0.32, 0.95), 7.0, true)
	if _drawing and _still > 2.4:
		var f := fmod(t * 0.4, 1.0)
		var k := f * (_dots.size() - 1)
		var i := mini(int(k), _dots.size() - 2)
		HandArt.draw(ci, _spot(_dots[i]).lerp(_spot(_dots[i + 1]), k - i) + Vector2(8, 18), 1.0, 1.0 - smoothstep(0.88, 1.0, f), 0.0)


func _finish() -> void:
	_home = true                           # (they are at home already)
	super._finish()


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta


## (For the tests: the next place of the safe way on the board.)
func next_spot() -> Vector2:
	return _spot(_dots[_next_dot]) if _drawing and _next_dot < _dots.size() else Vector2.INF
