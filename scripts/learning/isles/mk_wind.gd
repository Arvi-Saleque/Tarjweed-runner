extends "res://scripts/learning/isles/mk_pick.gd"
## বাতাস কোন দিকে? (3.17) - the right murakkab frees the arrow of the brass dial; then one looks where the wind sock, the flags and the ribbons fly, and turns the arrow, touch by touch,
## until it points the same way. The wind changes from time to time, and everything in the air follows it.

const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
var _turning := false
var _marks: Control
var _blow := 0.0                           # which way the wind blows now


func _ready() -> void:
	game_title = "বাতাস কোন দিকে?"
	first_line = "mk_wind"
	task_text = "শুনে ঠিকটা ছোঁও"
	at = "dial"
	spots.assign([Vector2(MID + 350, 790), Vector2(MID + 10, 790), Vector2(MID - 330, 790)])
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"dial": 0, "toy": 0, "tight": 0, "mill": 0}
	super._build_scene()
	for k in 4:
		SailsIsle.ribbon(place, k)
	place.own["wind"] = 0.0
	SailsIsle.breeze(place, SailsIsle.DIAL + Vector3(1.6, 3.0, 0.6))


func _build_board() -> void:
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_mark)
	board.add_child(_marks)


func _dial() -> Vector2:
	return stage.camera.unproject_position(SailsIsle.DIAL + Vector3(0.0, 1.7, 0.1))


func _draw_mark() -> void:
	if _turning:
		_marks.draw_arc(_dial(), 128.0 + 6.0 * sin(_clock * 5.0), 0.0, TAU, 60, Color("FFE08A"), 9.0, true)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks:
		_marks.queue_redraw()
	if place and place.own.has("wind"):
		place.own["wind"] = lerp_angle(float(place.own["wind"]), _blow, minf(1.0, delta * 2.2))


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	_blow = [PI, 0.0, PI, 0.0][(_round - 1) % 4]
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await wait(1.4)
	if not is_inside_tree():
		return
	task("তীরটা ঘুরিয়ে মেলাও")
	_doel.call("say", "mk_wind_turn", "", 3.2)
	_turning = true
	while _turning and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	joy(_dial())
	await wait(0.8)
	if _round == rounds_total:
		await say("c17_unseen", 2.8)
		await say("c17_flags", 3.2)


func _input(event: InputEvent) -> void:
	if not _turning or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if at_.distance_to(_dial()) > 190.0:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var arrow: Node3D = place.own["arrow"]
	var step := PI * 0.25
	var to := (roundf(arrow.rotation.z / step) + 1.0) * step
	arrow.create_tween().tween_property(arrow, "rotation:z", to, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if absf(angle_difference(to, _blow)) < 0.2:
		_turning = false
		AudioManager.play_impact()


func right_move() -> Array:
	if _turning:
		return ["tap", _dial(), Vector2.ZERO]
	return super.right_move()
