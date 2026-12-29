extends "res://scripts/learning/isles/mk_pick.gd"
## আমার নৌকা (3.18) - the boat of one's own on the water. At every buoy a question; then a touch on the sail turns it into the wind, and off it goes to the next. No race, no clock: it
## only sails when the child sets the sail.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
var eye_own := true
var _curve := Curve3D.new()
var _f := 0.0
var _set := false                          # the sail waits for a touch
var _marks: Control
var _boat: Node3D
var _jib := 0.0                            # how the sail stands
var _wake := 0.0
var _moving := false


func _ready() -> void:
	game_title = "আমার নৌকা"
	first_line = "mk_sailing"
	task_text = "শুনে ঠিকটা ছোঁও"
	hero_at = Vector3(-0.6, 0.0, 6.4)
	hero_turn = 1.2
	doel_at = Vector3(0.4, 0.0, 6.8)
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"dial": 1, "toy": 1, "tight": 0, "mill": 0}
	super._build_scene()
	place.own["held"] = true
	for k in SailsIsle.COURSE.size():
		var way := (SailsIsle.COURSE[mini(k + 1, SailsIsle.COURSE.size() - 1)] - SailsIsle.COURSE[maxi(k - 1, 0)]) * 0.2
		_curve.add_point(SailsIsle.COURSE[k], -way, way)
	_boat = place.own["toy"]
	_boat.scale = Vector3.ONE * 1.7
	var pennant := place.put("sail_flag", Vector3(0.05, 1.50, 0.0), 0.30, 0.0, _boat) as MeshInstance3D      # (it flies as all the flags of 3.17 do)
	pennant.material_override = stage.call("plain", Color("E2483F"))
	pennant.name = "Pennant"
	_go(0.0)


func _go(f: float) -> void:
	var long := _curve.get_baked_length()
	var at_ := _curve.sample_baked(long * f)
	var way := _curve.sample_baked(minf(long, long * f + 0.5)) - _curve.sample_baked(maxf(0.0, long * f - 0.5))
	_boat.position = at_ + Vector3(0.0, 0.05 * sin(_clock * 1.9), 0.0)
	_boat.rotation = Vector3(0.05 * sin(_clock * 1.4), atan2(-way.z, way.x), 0.04 * sin(_clock * 1.7))
	(_boat.get_node("Pennant") as Node3D).rotation = Vector3(0.10 * sin(_clock * 3.4), -_boat.rotation.y + 0.16 * sin(_clock * 1.7), 0.0)
	(_boat.get_child(1) as Node3D).rotation.y = _jib + (0.05 if _moving else 0.10) * sin(_clock * (2.2 if _moving else 3.6))      # (full of wind it stands firm, before it flutters)
	SailsIsle.breeze(place, at_ + Vector3(0.0, 2.0, -0.4), 0.55)
	stage.call("look", at_ + Vector3(1.2, 4.0, 8.4), at_ + Vector3(0.2, 1.5, 0.0), 44.0)


func _build_board() -> void:
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(func() -> void:
		if _set:
			_marks.draw_arc(_sail(), 96.0 + 6.0 * sin(_clock * 5.0), 0.0, TAU, 50, Color("FFE08A"), 9.0, true))
	board.add_child(_marks)


func _sail() -> Vector2:
	return stage.camera.unproject_position(_boat.position + Vector3(0.0, 1.45, 0.0))


func _process(delta: float) -> void:
	super._process(delta)
	if _boat:
		_go(_f)
		_wake -= delta
		if _moving and _wake <= 0.0:          # (rings that grow behind it: the wake)
			_wake = 0.22
			var back := _boat.position - _boat.basis.x.normalized() * 0.9
			place.ring(back, 0.75, 1.5)
		_marks.queue_redraw()


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	task("পালটা ছুঁয়ে ঘোরাও")
	if _round == 1:                         # (what one has learned at the dial is what makes the boat go)
		await say("c18_flag", 3.6)
		if not is_inside_tree():
			return
		_doel.call("say", "mk_sailing_set", "", 2.8)
	_set = true
	while _set and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	create_tween().tween_property(self, "_jib", 0.5 if _round % 2 else -0.4, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_moving = true
	if _round == 1:
		_doel.call("say", "c18_sails", "", 2.6)
	var on := create_tween()
	on.tween_property(self, "_f", float(_round) / rounds_total, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	_moving = false
	if _round == rounds_total and is_inside_tree():
		await say("c18_there", 2.8)


func _input(event: InputEvent) -> void:
	if _set and event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
		if at_.distance_to(_sail()) < 150.0:
			_set = false


func right_move() -> Array:
	if _set:
		return ["tap", _sail(), Vector2.ZERO]
	return super.right_move()
