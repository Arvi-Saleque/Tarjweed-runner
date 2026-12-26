extends "res://scripts/learning/stages/scene.gd"
## Level 1.12 ends high in the sky: with the kite the child looks down on its village, may look about with a
## finger, and sees a coloured train come to the station: the next level.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Train = preload("res://scripts/learning/activities/train_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const EYE := Vector3(0.0, 9.6, 9.0)

var _sky_stage: Control
var _sky: Node3D
var _rail_stage: Control
var _rail: Node3D
var _kite: Node3D
var _turn: float = 0.0
var _free: bool = false
var _moved: float = 0.0
var _engine: Node3D


func _build() -> void:
	_rail_stage = _stage()
	_rail = Train.build(_rail_stage)
	_engine = _train(_rail)
	_sky_stage = _stage()
	_sky = Preset.build(_sky_stage, "sky")
	_sky.call("add_effects")
	for one: Array in [["fair_tent", Vector3(-9.0, -5.95, -15.0), 1.1], ["fair_tent", Vector3(-11.8, -5.95, -17.0), 0.9], ["station", Vector3(6.4, -5.95, -13.0), 0.85]]:
		_sky.call("put", one[0], one[1], one[2], 0.0, _sky)
	_kite = Kite.build(_sky, 1.7)


## The engine and three coaches, one node that moves.
func _train(on: Node3D) -> Node3D:
	var train := Node3D.new()
	on.add_child(train)
	var engine := MeshInstance3D.new()
	engine.mesh = on.call("model", "engine", "res://assets/premium/train/")
	engine.material_override = on.call("plain")
	engine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	train.add_child(engine)
	for k in 3:
		on.call("put", ["car_coach_red", "car_coach_blue", "car_flowers"][k], Vector3(-3.7 - 3.3 * k, 0.0, 0.0), 1.0, 0.0, train)
	return train


func _more() -> void:
	_touch.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT and _free:
			var by := (event as InputEventMouseMotion).relative.x * 0.0012
			_turn = clampf(_turn - by, -0.42, 0.42)
			_moved += absf(by))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1060, 480))
	_doel.set("bubble_offset", Vector2(-60, -280))
	_rail_stage.visible = false
	_rail_stage.call("freeze", true)
	_aim(0.0)
	await _wait(1.4)
	_free = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	await _say("s112_end_1", 4.4)
	var waited := 0.0
	while not _over and is_inside_tree() and waited < 4.0:   # a while to look about
		await get_tree().process_frame
		waited += get_process_delta_time()
	_free = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _over:
		return
	await _change(_sky_stage, _rail_stage, Color("EAF6FF"), func() -> void:
		_look(_rail_stage, [Vector3(-3.4, 2.6, 10.6), Vector3(0.6, 1.6, 0.0), 44.0], [Vector3(1.4, 2.4, 9.8), Vector3(0.4, 1.4, 0.0), 44.0], 5.0)
		create_tween().tween_property(_engine, "position:x", 2.6, 4.4).from(-17.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT))
	await _wait(3.4)
	await _say("s112_end_2", 4.4)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 744)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _aim(turn: float) -> void:
	var way := Vector3(0.0, -0.44, -1.0).rotated(Vector3.UP, turn)
	_sky_stage.call("look", EYE, EYE + way * 10.0, 52.0)
	var right := way.cross(Vector3.UP).normalized()
	_kite.position = EYE + way.normalized() * 5.6 - right * (1.5 + 0.2 * sin(_t * 0.9)) - Vector3(0.0, 1.05 + 0.12 * sin(_t * 1.3), 0.0)
	_kite.rotation = Vector3(-0.7, turn, 0.18 + 0.12 * sin(_t * 1.1))


func _process(delta: float) -> void:
	super._process(delta)
	if _sky_stage and _sky_stage.visible and _kite:
		_aim(_turn + (0.16 * sin(_t * 0.35) if _moved < 0.02 else 0.0))


func _draw_touch(ci: Control, t: float) -> void:
	if _free and _moved < 0.05:
		HandArt.draw(ci, Vector2(800.0 + 160.0 * sin(t * 1.4), 560.0), 1.0, 1.0, 0.0)
