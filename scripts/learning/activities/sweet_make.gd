extends "res://scripts/learning/activities/medals.gd"
## মিষ্টির কারিগর (level 1.14) - at the sweet maker's table: the child rolls the dough flat with the pin, hears a letter
## and touches its wooden mould; it is pressed into the dough. Has the letter a dot, the child sets a round sweet where
## it belongs. The print becomes the seal on the lid of a box: no letter is eaten, broken or dropped.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VIEW := [Vector3(0.0, 4.9, 6.9), Vector3(0.0, 0.88, 1.10), 44.0]
const TOP := 0.72
const DOUGH := Vector3(-0.35, TOP, 2.45)
const BOX := Vector3(2.35, TOP, 2.35)
const PULL := 420.0                    # so far the finger goes for one pass of the pin

var _dough: Node3D
var _disc: Node3D
var _pin: Node3D
var _box: Node3D
var _lid: Node3D
var _gesture: Control
var _rolled: float = 0.0               # 0 a lump .. 1 flat
var _rolling: bool = false
var _way: float = 0.0
var _last := Vector2.ZERO
var _done_boxes: int = 0
var _board: Control


func _ready() -> void:
	game_title = "মিষ্টির কারিগর"
	many = 3
	choices = 3
	task_find = "শুনে ছাঁচ বসাও"
	super._ready()


func _make_place() -> void:
	Fair.bare = Rect2(-6.0, -2.0, 12.0, 9.0)
	place = Fair.build(stage)
	Fair.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	var table := place.call("put", "low_table", Vector3(0.0, 0.0, 2.1), 1.0, 0.0, place) as Node3D
	table.scale = Vector3(4.3, TOP / 0.81, 3.5)
	Fair.tint(table, Color(1.0, 0.86, 0.80))
	place.call("shade", table, 1.9)
	_hero = place.call("add_hero", Vector3(-1.9, 0.0, -0.55), 0.4, 1.30)
	_pin = place.call("put", "rolling_pin", DOUGH + Vector3(0.0, 0.34, 0.75), 0.95, 0.0, place)
	_dough = place.call("put", "sweet_dough", DOUGH, 1.0, 0.0, place)
	_disc = Node3D.new()
	_disc.position = DOUGH
	place.add_child(_disc)
	_box = Node3D.new()
	place.add_child(_box)
	_board = Control.new()
	_board.size = BASE_SIZE
	_board.gui_input.connect(_on_pin)
	_root.add_child(_board)
	_gesture = GestureLayer.new()
	_gesture.size = BASE_SIZE


func _build_header() -> void:
	super._build_header()
	_root.add_child(_gesture)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(1.6, 0.0, -0.5), 1.9, 3.6)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1330, 330))
	_doel.set("bubble_offset", Vector2(-160, -80))


func _medal_size() -> float:
	return 0.70


## The moulds lie in a row behind the dough, their faces up.
func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3(-0.35 + (0.5 * (n - 1) - i) * 1.55, TOP, 1.12))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	place.call("put", "sweet_mould", Vector3.ZERO, 1.0, PI, node)   # (the handle away from the child)
	var on := Node3D.new()
	on.position = Vector3(0.0, 0.14, 0.0)
	on.rotation.x = -PI * 0.5
	node.add_child(on)
	return on


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_rolled = 0.0 if _round == 1 else 0.35   # (the first lump is the child's work alone)
	_rolling = true
	_way = 0.0
	_shape()
	_dough.visible = true
	for one in _disc.get_children():
		one.queue_free()
	_pin.visible = true
	_pin.rotation = Vector3.ZERO
	_pin.position = DOUGH + Vector3(0.0, 0.36, 0.75)
	_new_box()
	_retask("বেলন দিয়ে বেলো")


func _say_current() -> void:
	if _rolling:
		_name_hint.visible = false
		_open_at = _clock + 0.3
		return
	super._say_current()


func _new_box() -> void:
	for one in _box.get_children():
		one.queue_free()
	_box.position = BOX + Vector3(3.4, 0.0, 0.0)
	_box.scale = Vector3.ONE
	place.call("put", "sweet_box", Vector3.ZERO, 0.95, 0.0, _box)
	_lid = Node3D.new()
	_lid.position = Vector3(0.0, 0.0, 1.28)
	_box.add_child(_lid)
	place.call("put", "sweet_lid", Vector3.ZERO, 0.95, 0.0, _lid)
	create_tween().tween_property(_box, "position", BOX, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The lump as flat as it has been rolled.
func _shape() -> void:
	var wide := lerpf(0.95, 1.42, _rolled)
	_dough.scale = Vector3(wide, lerpf(1.15, 0.36, _rolled), wide * lerpf(1.0, 0.98, _rolled))


## The pin follows the finger up and down; every pull makes the dough flatter. A touch rolls once by itself.
func _on_pin(event: InputEvent) -> void:
	if not _rolling:
		return
	if event is InputEventMouseButton:
		var button := event as InputEventMouseButton
		if button.pressed:
			_last = button.position
			_way = 0.0
		elif _way < 20.0:
			_one_pass()
	elif event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var by: Vector2 = (event as InputEventMouseMotion).position - _last
		_last = (event as InputEventMouseMotion).position
		_way += by.length()
		_still = 0.0
		_pin.position.z = clampf(_pin.position.z + by.y * 0.006, DOUGH.z - 0.75, DOUGH.z + 0.75)
		_roll(by.length() / PULL * 0.34)


func _one_pass() -> void:
	_still = 0.0
	var to := DOUGH.z + (-0.7 if _pin.position.z > DOUGH.z else 0.7)
	var pass_ := create_tween()
	pass_.tween_property(_pin, "position:z", to, 0.35).set_trans(Tween.TRANS_SINE)
	pass_.tween_callback(_roll.bind(0.34))


func _roll(by: float) -> void:
	if not _rolling:
		return
	_rolled = minf(1.0, _rolled + by)
	_pin.position.y = DOUGH.y + lerpf(0.42, 0.20, _rolled)
	_pin.rotation.x = _pin.position.z * 6.0
	_shape()
	if _rolled < 1.0:
		return
	_rolling = false
	AudioManager.play_coin_sound()
	place.call("sparkle", DOUGH + Vector3(0.0, 0.3, 0.2), 14)
	var aside := create_tween()
	aside.tween_property(_pin, "position", Vector3(-3.0, TOP + 0.14, 2.4), 0.5).set_trans(Tween.TRANS_SINE)
	aside.parallel().tween_property(_pin, "rotation", Vector3(0.0, PI * 0.5, 0.0), 0.5)
	_retask(task_find)
	if _round == 1:
		_doel.call("say", "sm_mould", "", 3.0)
	_say_current()


func _pick(i: int) -> void:
	if not _rolling:
		super._pick(i)


func _bad(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var no := create_tween()
	for a: float in [0.16, -0.14, 0.08, 0.0]:
		no.tween_property(node, "rotation:y", a, 0.1)


## Over the dough, turned round, pressed: the letter stands in it.
func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var id := str(_marks[i]["id"])
	for one in _marks:
		one["busy"] = true
	var from := node.position
	var over := DOUGH + Vector3(0.0, 0.95, 0.0)
	var press := create_tween()
	press.tween_method(func(f: float) -> void:
		node.position = from.lerp(over, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)
		node.rotation.x = PI * f, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	press.tween_property(node, "position:y", DOUGH.y + 0.24, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	press.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_dough.visible = false
		_print(id)
		place.call("puff", DOUGH + Vector3(0.6, 0.1, 0.3), Vector3(0.7, 0.2, 0.2), 0.3, 0.7, Color(1, 0.98, 0.92, 0.8))
		place.call("puff", DOUGH + Vector3(-0.6, 0.1, 0.3), Vector3(-0.7, 0.2, 0.2), 0.3, 0.7, Color(1, 0.98, 0.92, 0.8)))
	press.tween_interval(0.25)
	press.tween_method(func(f: float) -> void:
		node.position = over.lerp(from, f) + Vector3(0.0, -0.7 * (1.0 - f) * (1.0 - f) + 0.4 * sin(PI * f), 0.0)
		node.rotation.x = PI * (1.0 - f), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	press.tween_interval(0.3)
	press.tween_callback(_dots.bind(id))


var _body: Node3D
var _full: Node3D
var _spots: Array[Vector3] = []        # where its dots belong
var _pearls: Array[Node3D] = []


func _print(id: String) -> void:
	place.call("put", "sweet_disc", Vector3.ZERO, 1.16, 0.0, _disc)
	var lay := Node3D.new()
	lay.rotation.x = -PI * 0.5
	lay.position.y = 0.135
	_disc.add_child(lay)
	var text := letter_text(id)
	var parts := Letters3D.parts(text)
	_full = Letters3D.letter(text, Vector2(0.84, 0.78))
	lay.add_child(_full)
	var bare := MeshInstance3D.new()
	bare.mesh = parts["body"]
	bare.material_override = Letters3D.look()
	bare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bare.transform = _full.transform
	lay.add_child(bare)
	_body = bare
	_spots.clear()
	for dot: Array in parts["dots"]:
		_spots.append(place.to_local(lay.to_global(_full.transform * (dot[0] as Vector3))) + Vector3(0.0, 0.06, 0.0))
	_full.visible = _spots.is_empty()
	_body.visible = not _spots.is_empty()


## A letter with dots wants them from the child's own hand.
func _dots(id: String) -> void:
	if not is_inside_tree():
		return
	if _spots.is_empty():
		_seal()
		return
	_doel.call("say", "sm_dot", "", 3.0)
	_retask("নুকতা বসাও")
	for k in _spots.size():
		_pearls.append(place.call("put", "sweet_pearl", Vector3(-1.9, TOP + 0.20, 3.15), 1.35, 0.0, place))
	_next_dot(0, id)


func _next_dot(k: int, id: String) -> void:
	if k >= _spots.size():
		for one in _pearls:
			one.queue_free()
		_pearls.clear()
		_full.visible = true
		_body.visible = false
		ListenManager.play_letter_sound(id)
		get_tree().create_timer(0.8).timeout.connect(_seal)
		return
	var pearl := _pearls[k]
	_root.move_child(_gesture, -1)
	var goal := func() -> Rect2:
		var c: Vector2 = stage.call("project", _spots[k])
		return Rect2(c - Vector2(90, 90), Vector2(180, 180))
	var set_down := func() -> void:
		AudioManager.play_coin_sound()
		var on := create_tween()
		on.tween_property(pearl, "position", _spots[k], 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		on.parallel().tween_property(pearl, "scale", Vector3.ONE * 0.55, 0.35)
		on.tween_interval(0.25)
		on.tween_callback(_next_dot.bind(k + 1, id))
	var follow := func(at: Vector2) -> void:
		_still = 0.0
		pearl.position = stage.call("ground_point", at, TOP + 0.4)
	_gesture.call("start_drag", func() -> Vector2: return stage.call("project", pearl.position), goal, set_down, follow)


## The print goes onto the lid, the lid onto the box, and the box to the others.
func _seal() -> void:
	if not is_inside_tree():
		return
	stage.call("act", _hero, "Clap", 1.2)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	place.call("sparkle", DOUGH + Vector3(0.0, 0.3, 0.2), 20)
	var seal := Node3D.new()
	place.add_child(seal)
	seal.global_transform = _disc.global_transform
	for one in _disc.get_children():
		one.reparent(seal)
	var from := seal.position
	var box := _box
	var lid := _lid
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		seal.global_position = from.lerp(lid.global_position + Vector3(0.0, 0.10, 0.0), f) + Vector3(0.0, 1.0 * sin(PI * f), 0.0)
		seal.scale = Vector3.ONE * lerpf(1.0, 0.72, f), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void:
		seal.reparent(lid)
		AudioManager.play_coin_sound())
	go.tween_interval(0.15)
	go.tween_method(func(f: float) -> void: lid.position = Vector3(0.0, 0.0, 1.28).lerp(Vector3(0.0, 0.42, 0.0), f) + Vector3(0.0, 0.55 * sin(PI * f), 0.0), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void: place.call("sparkle", box.position + Vector3(0.0, 0.6, 0.2), 18))
	go.tween_interval(0.5)
	go.tween_property(box, "position", Vector3(0.5 + 1.15 * _done_boxes, TOP, 0.02), 0.6).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_property(box, "scale", Vector3.ONE * 0.62, 0.6)
	go.tween_callback(func() -> void:
		_done_boxes += 1
		_box = Node3D.new()            # (that one stays where it is)
		place.add_child(_box)
		_round_done())


var _told := false


func _finish() -> void:
	if _told:
		super._finish()
		return
	_told = true
	stage.call("act", _hero, "Celebrate", 1.6)
	_doel.call("say", "sm_end", "", 3.0)
	get_tree().create_timer(3.2).timeout.connect(_finish)


func _teaches_itself() -> bool:
	return true


## While the dough is a lump the hand shows the way of the pin.
func _draw_hand(ci: Control, t: float) -> void:
	if _rolling and _still > 1.6:
		var a: Vector2 = stage.call("project", DOUGH + Vector3(0.0, 0.3, 0.75))
		var b: Vector2 = stage.call("project", DOUGH + Vector3(0.0, 0.3, -0.7))
		HandArt.draw(ci, a.lerp(b, 0.5 + 0.5 * sin(t * 3.0)) + Vector2(40, 20), 1.0, 1.0, 0.0)
	elif not _rolling and _round == 1 and not _round_locked and _still > 3.4:
		for one in _marks:
			var button: Button = one["button"]
			HandArt.draw_ripple(ci, button.position + button.size * 0.5, fmod(t * 0.9, 1.0), 1.3)
