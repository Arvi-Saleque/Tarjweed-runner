extends "res://scripts/learning/isles/mk_make.gd"
## চার রঙের দড়ি (3.20) - inside the wind mill: for every murakkab made one of the four coloured ropes wants to be pulled. Three pulls, and outside one arm of the mill spreads its cloth,
## with the pattern of the child's own small boat on it.

const MillIsle = preload("res://scripts/learning/isles/mill_isle.gd")
const PULLS := 3
var _left := 0
var _marks: Control
signal _pulled


func _ready() -> void:
	game_title = "চার রঙের দড়ি"
	first_line = "mk_pull"
	if at.is_empty():
		at = "mill_panel"
	slots_at = Vector2(MID, 640.0)
	place_size = 140.0
	chips_y = 806.0
	chip_size = 134.0
	show_model = 0
	slots_room = 640.0
	chips_room = 880.0
	done_wait = 0.3
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"still": 1}
	super._build_scene()


func _build_board() -> void:
	sheet(Rect2(480, 556, 700, 168)).name = "Leaf"
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166)).name = "Tray"
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(func() -> void:
		if _left > 0:
			_marks.draw_arc(_grip(), 66.0 + 6.0 * sin(_clock * 5.0), 0.0, TAU, 40, Color("FFE08A"), 9.0, true))
	board.add_child(_marks)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks:
		_marks.queue_redraw()


func _grip() -> Vector2:
	return stage.camera.unproject_position((place.own["ropes"][_round - 1] as Node3D).position + Vector3(0.0, 0.25, 0.0))


func _done(_item: String) -> void:
	create_tween().tween_property(_made, "modulate:a", 0.0, 0.3)
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = false
	_left = PULLS
	task("দড়িটা টানো")
	if _round == 1:
		_doel.call("say", "mk_pull_now", "", 2.6)
	await _pulled
	await wait(0.5)
	if not is_inside_tree():
		return
	# a look outside: the arm spreads its cloth
	stage.call("look", MillIsle.OUT + Vector3(-0.8, 6.0, 15.5), MillIsle.OUT + Vector3(0.0, 8.6, 0.0), 46.0)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var k := _round - 1
	create_tween().tween_method(func(f: float) -> void: MillIsle.SailsIsle.spread(place, k, f), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await wait(1.3)
	if _round == 1:
		await say("c20_mine", 3.2)
	else:
		await wait(0.9)
	stage.call("look", eye[0], eye[1], eye[2])
	for one: String in ["Leaf", "Tray"]:
		board.get_node(one).visible = true


func _all_done() -> void:
	joy(Vector2(MID, 420))
	await say("mk_pull_done", 2.6)


func _input(event: InputEvent) -> void:
	if _left <= 0 or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if at_.distance_to(_grip()) > 130.0:
		return
	_left -= 1
	AudioManager.play_ui_sound(AudioManager.ui_release)
	var rope: Node3D = place.own["ropes"][_round - 1]
	var down := rope.create_tween()
	down.tween_property(rope, "position:y", rope.position.y - 0.22, 0.12)
	down.tween_property(rope, "position:y", rope.position.y - 0.06, 0.25).set_trans(Tween.TRANS_BACK)
	if _left == 0:
		get_tree().create_timer(0.4).timeout.connect(func() -> void: _pulled.emit())


func right_move() -> Array:
	if _left > 0:
		return ["tap", _grip(), Vector2.ZERO]
	return super.right_move()
