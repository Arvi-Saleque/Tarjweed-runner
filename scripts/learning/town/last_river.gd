extends "res://scripts/learning/town/shape_build.gd"
## স্মৃতির নদী (2.24, final check 1 of 4) - in the evening the child rows once more round the town, in the boat of the first day. Three water gates stand ahead, a face over each;
## through the one that is asked for the boat glides on. Doel does not help here, nothing points at the answer.

const LANES := [5.4, 0.0, -5.4]

var _boat: Node3D
var _gates: Node3D
var _come := 0.0                       # 0 far out, 1 there, 2 passed
var _t := 0.0


func _ready() -> void:
	game_title = "স্মৃতির নদী"
	assessment = true
	rounds = 5
	kinds = ["room", "who", "room"]
	first_line = "sh_river"
	show_at = Vector2(330, 640)
	show_size = 180.0
	answer_size = Vector2(230, 144)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = load("res://scripts/learning/town/town_river.gd").build(stage, true)
	stage.call("set_mood", "evening")
	stage.call("look", Vector3(0.0, 5.2, 17.0), Vector3(0.0, 1.9, -2.0), 42.0)
	_boat = Node3D.new()
	_boat.position = Vector3(0.0, -0.42, 9.6)
	stage.world.add_child(_boat)
	place.put("town_rowboat", Vector3.ZERO, 0.92, 0.0, _boat)
	place.hero.reparent(_boat, false)
	place.hero.position = Vector3(0.0, 0.22, 0.9)
	place.hero.rotation.y = PI
	Stage3D.play_anim(place.hero, ["Sit", "Idle"] as Array[String])
	place.doel.reparent(_boat, false)
	place.doel.position = Vector3(1.15, 0.75, 0.2)
	place.doel.rotation.y = PI * 0.75
	_gates = Node3D.new()
	stage.world.add_child(_gates)
	for x: float in LANES:
		place.put("town_gate", Vector3(x, -0.6, 0.0), 0.66, 0.0, _gates)
		place.add_glow(Vector3(x, 2.4, 0.6), Vector2(3.0, 3.0), Color("FFC65A"), false, _gates, 0.7)
	# What the child knows from the first day comes along with every row of gates: boats with sails, a boat with a lamp, the cargo, lights on the water.
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var sail: Node3D = place.put("town_boat", Vector3(side * 9.7, -0.45, -5.0 - 4.0 * i), 0.62, side * 0.35, _gates)
		stage.call("bob", sail, 0.05, 0.9, float(i))
		place.put("town_rowboat", Vector3(side * 8.9, -0.42, 5.2 + 1.5 * i), 0.62, side * 0.5, _gates)
		place.put("town_starlamp" if i == 0 else "town_box", Vector3(side * 8.9, -0.18, 5.2 + 1.5 * i), 0.36, side * 0.4, _gates)
		if i == 0:
			place.add_glow(Vector3(8.9, 0.5, 5.4), Vector2(2.6, 2.6), Color("FFC65A"), false, _gates, 0.8)
	for k in 8:
		var at := Vector3((7.4 + 0.5 * (k % 3)) * (1.0 if k % 2 else -1.0), -0.34, -10.0 + 2.6 * k)
		place.add_glow(at, Vector2(1.5, 0.7), Color("FFD37A"), false, _gates, 0.85)
	for x: float in [-12.0, -12.4, 11.6, 12.0]:   # the lamps of the quay are lit
		place.add_glow(Vector3(x, 3.1, -4.8 if absf(x) < 12.0 or x == -12.0 else -18.4), Vector2(3.0, 3.0), Color("FFC65A"), false, null, 0.8)
	_scene3d = stage
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	_build_board()


func _build_board() -> void:
	pass


func _start_round(question: Dictionary) -> void:
	super(question)
	for tile in _answers:
		tile.carries = false
	_come = 0.0
	create_tween().tween_property(self, "_come", 1.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_process(0.0)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	hold = true
	joy(from)
	var k := 0
	for n in _answers.size():
		if absf(_answers[n].middle().x - from.x) < 5.0:
			k = n
	var lean := signf(LANES[k] - _boat.position.x)
	var go := create_tween()
	go.tween_property(_boat, "position:x", LANES[k], 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(_boat, "rotation:y", -0.26 * lean, 0.4)
	go.tween_property(_boat, "rotation:y", 0.0, 0.3)
	go.parallel().tween_property(self, "_come", 2.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.tween_property(_boat, "position:x", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	if i == rounds_total - 1:
		go.tween_callback(func() -> void: _doel.call("say", "sh_river_done", "", 2.8))
		go.tween_interval(2.6)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _gates == null:
		return
	_gates.position.z = lerpf(-34.0, -3.4, _come) if _come <= 1.0 else lerpf(-3.4, 22.0, _come - 1.0)
	_gates.visible = _gates.position.z < 9.0       # (behind the boat they are gone)
	_boat.position.y = -0.42 + 0.05 * sin(_t * 1.7)
	for i in _answers.size():
		if not is_instance_valid(_answers[i]) or _answers[i].item in FORMS:
			continue
		var at: Vector2 = stage.call("project", _gates.position + Vector3(LANES[i], 2.35, 0.9))
		_answers[i].position = at - _answers[i].size * 0.5
		_answers[i].home = _answers[i].position
		_answers[i].visible = _come > 0.86 and _come < 1.3


func right_move() -> Array:
	return super() if _come >= 1.0 and _come < 1.01 else ["", Vector2.ZERO, Vector2.ZERO]
