extends "res://scripts/learning/activities/stage_activity.gd"
## অক্ষরের ট্রেন (alphabet train) - a little railway halt in the fields.
## The engine waits on the track; loose carriages stand on the siding, each
## with a letter bubble. A letter plays; the child drags the right carriage
## to the glowing hook behind the train (or taps it) and it couples on with
## a clank and a puff of steam: the train grows longer with each one. Then
## the child pushes the engine on (drag it forward, or tap it): the train
## toots, chugs off along the line with smoke puffing, and comes round
## again from the other side, ready for the next carriage. At the end the
## child pulls the red lever and the whole train rolls away. A wrong
## carriage only rocks and rolls back; a carriage let go away from the hook
## just rolls back too (a hand slip, not a mistake).

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const CAR_COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50")]
const CAR_LEN := 1.45

var _train: Node3D
var _cars: int = 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "অক্ষরের ট্রেন"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "station")
	_train = Node3D.new()
	_train.position = Vector3(3.5, 0.08, 0)
	stage.world.add_child(_train)
	stage.call("add_mesh", Props3D.train_engine(Color("2E7D4F")), Vector3.ZERO, 1.0, 0.0, _train)


## The hook behind the last carriage: where a carriage is dragged.
func _hook_point() -> Vector3:
	return _train.position + Vector3(-1.4 - CAR_LEN * float(_cars), 0.6, 0)


func _start_round(question: Dictionary) -> void:
	drag_target = rect_at(_hook_point(), 170.0)
	super._start_round(question)


func _process(delta: float) -> void:
	super._process(delta)
	_tick_smoke(delta)
	if _dragging >= 0:
		follow_bubble(_dragging, 0.0, 80.0)
		drag_target = rect_at(_hook_point(), 170.0)


func _drag_returned(index: int) -> void:
	if index < _things.size() and _things[index] and is_instance_valid(_things[index]):
		var car := _things[index]
		create_tween().tween_property(car, "position", car.get_meta("home", car.position), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_backdrop(ci: Control, t: float) -> void:
	# The glowing hook behind the train (where carriages couple on).
	if _round_locked or _train == null:
		return
	var c := screen_at(_hook_point())
	ci.draw_arc(c, 46.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 32, Color(1, 0.95, 0.5, 0.85), 6.0)
	ci.draw_circle(c, 10.0, Color(1, 0.95, 0.5, 0.9))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := (float(index) - float(count - 1) * 0.5) * 3.2
	var car := stage.call("add_mesh", Props3D.train_car(CAR_COLORS[(index + _round * 2) % CAR_COLORS.size()]), Vector3(x, 0.0, 3.2), 1.0) as Node3D
	car.set_meta("home", car.position)
	car.scale = Vector3.ONE * 0.05
	create_tween().tween_property(car, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.05 * float(index))
	return car


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.35, 0.4)


func _on_right(index: int) -> void:
	var car := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.3)
	_cars += 1
	var slot := _train.position + Vector3(-1.4 - CAR_LEN * float(_cars - 1), 0, 0)
	var tween := create_tween()
	tween.tween_property(car, "position", Vector3(car.position.x, 0.08, 1.4), 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_property(car, "position", slot + Vector3(-0.4, 0, 0), 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(car, "position", slot, 0.15)
	tween.tween_callback(_coupled.bind(car))
	tween.tween_interval(0.5)
	tween.tween_callback(_arm_go)


## Push the engine on (drag it forward or tap it); the last carriage goes
## straight to the lever instead.
func _arm_go() -> void:
	if not is_inside_tree():
		return
	if _round >= rounds_total:
		_round_done()
		return
	var engine := func() -> Vector2: return screen_at(_train.position + Vector3(0.2, 1.0, 0))
	var ahead := func() -> Rect2:
		var c: Vector2 = screen_at(_train.position + Vector3(2.4, 1.0, 0))
		return Rect2(c - Vector2(80, 80), Vector2(160, 160))
	gesture.call("start_drag", engine, ahead, _run_lap, _pushing, "grab", Color("FFC94A"))


func _pushing(pos: Vector2) -> void:
	var p: Vector3 = stage.call("ground_point", pos, 1.0)
	_train.position.x = clampf(lerpf(_train.position.x, p.x - 0.2, 0.15), _home_x() - 0.2, _home_x() + 1.2)


func _home_x() -> float:
	return 3.5 + 0.8 * float(_cars)


## The lap: toot, chug off to the right with smoke, come back round from
## the left and stop at the platform again.
func _run_lap() -> void:
	AudioManager.play_coin_sound()
	StageLife.act(stage, "station_master", "signal")
	StageLife.act(stage, "visitor_child", "wave")
	_smoking = true
	var stop_x := _home_x()
	var lap := create_tween()
	lap.tween_property(_train, "position:x", stop_x + 26.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	lap.tween_callback(func() -> void: _train.position.x = stop_x - 30.0 - CAR_LEN * float(_cars))
	lap.tween_property(_train, "position:x", stop_x, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lap.tween_callback(func() -> void:
		_smoking = false
		AudioManager.play_ui_sound(AudioManager.ui_click))
	lap.tween_interval(0.2)
	lap.tween_callback(_round_done)


var _smoking: bool = false
var _smoke_wait: float = 0.0


func _tick_smoke(delta: float) -> void:
	if _train == null:
		return
	_train.position.y = 0.08 + (0.03 * absf(sin(_clock * 14.0)) if _smoking else 0.0)
	_smoke_wait -= delta
	if _smoke_wait > 0.0:
		return
	_smoke_wait = 0.12 if _smoking else 0.9
	var puff := stage.call("add_mesh", Props3D.puff(Color(1, 1, 1)), _train.position + Vector3(0.45, 1.5, 0), 0.25, 0.0) as MeshInstance3D
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 1, 1, 0.7)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material_override = material
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.set_meta("v", Vector3(-1.5 if _smoking else 0.0, 1.4, 0.0))
	_fx.append([puff, 0.0, 1.4, "puff", 1.0])


func _coupled(car: Node3D) -> void:
	if is_instance_valid(car):
		var idx := _things.find(car)
		if idx >= 0:
			_things[idx] = null
		car.reparent(_train)
	AudioManager.play_coin_sound()
	sparkle(_train.position + Vector3(-1.4 - CAR_LEN * float(_cars - 1), 1.0, 0))
	# A clank: the whole train jolts.
	var jolt := create_tween()
	jolt.tween_property(_train, "rotation:z", 0.03, 0.06)
	jolt.tween_property(_train, "rotation:z", -0.02, 0.08)
	jolt.tween_property(_train, "rotation:z", 0.0, 0.1)
	# The whole train shuffles forward a little to make room.
	var nudge := create_tween()
	nudge.tween_property(_train, "position:x", _train.position.x + 0.8, 0.4).set_trans(Tween.TRANS_SINE)


func _finish() -> void:
	# The child pulls the lever: the train toots and rolls on.
	var lever_at := screen_at(Vector3(-5.5, 1.4, -2.0))
	gesture.call("start_drag", lever_at, Rect2(lever_at + Vector2(-60, 110), Vector2(120, 90)), _depart, Callable(), "lever")


func _depart() -> void:
	AudioManager.play_coin_sound()
	StageLife.act(stage, "station_master", "signal")
	var go := create_tween()
	go.tween_property(_train, "position:x", _train.position.x + 30.0, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	go.tween_callback(_finish_now)


func _restart() -> void:
	for child in _train.get_children():
		if child.get_index() > 0:
			child.queue_free()
	_train.position = Vector3(3.5, 0.08, 0)
	_cars = 0
	super._restart()


func _finish_now() -> void:
	super._finish()
