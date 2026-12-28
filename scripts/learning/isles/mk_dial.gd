extends "res://scripts/learning/isles/mk_check.gd"
## কম্পাসের চাকা (3.28) - the great compass has three rings, each with one sun among its marks. Every right answer frees a ring; the picture in the blue book shows how they belong: the three
## suns in one line under the red mark. The needle takes no notice of the rings, for a needle always shows to the north.

const CloudIsle = preload("res://scripts/learning/isles/cloud_isle.gd")
const Mirrors = preload("res://scripts/learning/isles/mk_mirrors.gd")
const PAGE_ := preload("res://assets/premium/ui/play/T_TownBook.webp")
const HUES: Array[Color] = [Color(0.30, 0.56, 0.66), Color(0.80, 0.46, 0.36), Color(0.36, 0.52, 0.44)]
var _grip: Control
var _plan: Control
var _off := 0
var _solving := false
signal _set


func _ready() -> void:
	practice = true
	practice_line = "mk_dial"
	game_title = "কম্পাসের চাকা"
	at = "cloud_top"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"path": 1, "lift": 1, "car": 1, "compass": 0, "hour": 1.0}
	super._build_scene()


## The page of the blue book: the compass as it should be.
func _draw_plan() -> void:
	_plan.draw_texture_rect(PAGE_, Rect2(0, 0, 400, 270), false)
	var c := Vector2(200, 138)
	_plan.draw_circle(c, 104.0, Color("E8A92B"), true, -1.0, true)
	_plan.draw_circle(c, 95.0, Color("FFF8E6"), true, -1.0, true)
	for k in 3:
		var r := 82.0 - 24.0 * k
		_plan.draw_arc(c, r, 0.0, TAU, 60, Color(HUES[k], 0.55), 21.0, true)
		var sun := c - Vector2(0.0, r)
		_plan.draw_circle(sun, 10.5, Color("2466B2"), true, -1.0, true)
		_plan.draw_circle(sun, 7.5, Color("FFD652"), true, -1.0, true)
	_plan.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -112), c + Vector2(9, -112), c + Vector2(0, -96)]), Color("C2262A"))
	_plan.draw_arc(c, 82.0 - 24.0 * (_round - 1), 0.0, TAU, 60, Color("2FC2A8"), 5.0, true)


func _right_one(_tile: Tile) -> void:
	if _round > 3:
		return
	await wait(0.7)
	if not is_inside_tree():
		return
	for one: Control in [_paper] + _show + _tiles:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	stage.call("look", CloudIsle.COMPASS + Vector3(-0.9, 2.7, 5.6), CloudIsle.COMPASS + Vector3(-0.9, 2.30, 0.0), 47.0)
	place.hero.visible = false
	place.doel.visible = false
	var k := _round - 1
	_off = CloudIsle.OFF[k]
	task("বইয়ের মতো করে চাকা ঘোরাও")
	_plan = Control.new()
	_plan.position = Vector2(70, 430)
	_plan.size = Vector2(400, 270)
	_plan.draw.connect(_draw_plan)
	board.add_child(_plan)
	_grip = Mirrors.Grip.new()
	_grip.size = Vector2(520, 430)
	_grip.position = board.get_transform().affine_inverse() * (stage.camera.unproject_position((place.own["face"] as Node3D).global_position) as Vector2) - Vector2(260, 190)
	board.add_child(_grip)
	_grip.connect("turned", _turn)
	if _round == 1:
		_doel.call("say", "mk_dial_turn", "", 3.6)
	_solving = true
	if _off != 0:
		await _set
	_solving = false
	if not is_inside_tree():
		return
	AudioManager.play_impact()
	joy(Vector2(860, 480))
	place.sparkle(CloudIsle.COMPASS + Vector3(0.0, 3.2, 0.5), 16)
	clear([_grip])
	if _round == rounds_total:
		await say("mk_dial_north", 3.8)
	else:
		await wait(1.0)
	clear([_plan])
	place.hero.visible = true
	place.doel.visible = true
	stage.call("look", eye[0], eye[1], eye[2])


## (To the right: clockwise.)
func _turn(way: int) -> void:
	if not _solving:
		return
	_off = wrapi(_off - way, -4, 4)
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var one := place.own["rings"][_round - 1] as Node3D
	var go := one.create_tween()
	go.tween_property(one, "rotation:z", one.rotation.z - way * PI / 4.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		if _off == 0 and _solving:
			_set.emit())


func _start_round(question: Dictionary) -> void:
	_paper.modulate.a = 1.0
	super._start_round(question)


func right_move() -> Array:
	if not _solving:
		return super.right_move()
	if _off == 0 or not is_instance_valid(_grip):
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _grip.position + Vector2(_grip.size.x * (0.8 if _off > 0 else 0.2), _grip.size.y * 0.84), Vector2.ZERO]
