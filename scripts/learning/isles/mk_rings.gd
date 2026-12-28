extends "res://scripts/learning/isles/mk_make.gd"
## চারটি সোনালি চাকা (3.16) - the writing is made on its own leaf over the desk; then one of the four golden rings glows, and the child turns it round with three touches. Four murakkab,
## four rings: a part of the works moves with each.

const ClockIsle = preload("res://scripts/learning/isles/clock_isle.gd")
const TOUCHES := 3
var _left := 0
var _marks: Control
signal _round_ring


func _ready() -> void:
	game_title = "চারটি সোনালি চাকা"
	first_line = "mk_rings"
	if at.is_empty():
		at = "clock_desk"
	slots_at = Vector2(MID, 380.0)
	place_size = 150.0
	chips_y = 806.0
	chip_size = 134.0
	show_model = 0
	slots_room = 700.0
	chips_room = 880.0
	done_wait = 0.4
	shows_place = true
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"still": 1}
	super._build_scene()


func _build_board() -> void:
	sheet(Rect2(420, 272, 820, 216))
	add_picture(preload("res://assets/premium/ui/play/T_TownTray.webp"), Rect2(370, 724, 920, 166)).name = "Tray"
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_mark)
	board.add_child(_marks)


func _ring_at() -> Vector2:
	return stage.camera.unproject_position(ClockIsle.DESK + Vector3(ClockIsle.RINGS[_round - 1], 1.65, 0.0))


func _draw_mark() -> void:
	if _left > 0:
		_marks.draw_arc(_ring_at(), 74.0 + 6.0 * sin(_clock * 5.0), 0.0, TAU, 40, Color("FFE08A"), 9.0, true)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks:
		_marks.queue_redraw()


func _done(_item: String) -> void:
	_left = TOUCHES
	task("চাকাটা ছুঁয়ে ঘোরাও")
	if _round == 1:
		_doel.call("say", "mk_rings_turn", "", 2.6)
	await _round_ring
	joy(_ring_at())
	place.add_glow(ClockIsle.DESK + Vector3(ClockIsle.RINGS[_round - 1], 1.65, -0.1), Vector2(1.3, 1.3), Color("FFD24A"), false, null, 0.8)
	var cog: Node3D = place.own["cogs"][_round - 1][0]
	cog.create_tween().tween_property(cog, "rotation:z", cog.rotation.z + 1.6, 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_impact()
	await wait(1.0)


func _input(event: InputEvent) -> void:
	if _left <= 0 or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if at_.distance_to(_ring_at()) > 120.0:
		return
	_left -= 1
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var ring: Node3D = place.own["rings"][_round - 1]
	ring.create_tween().tween_property(ring, "rotation:y", TAU * (1.0 - float(_left) / TOUCHES), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _left == 0:
		get_tree().create_timer(0.4).timeout.connect(func() -> void: _round_ring.emit())


func _all_done() -> void:
	await say("mk_rings_done", 2.6)


func right_move() -> Array:
	if _left > 0:
		return ["tap", _ring_at(), Vector2.ZERO]
	return super.right_move()
