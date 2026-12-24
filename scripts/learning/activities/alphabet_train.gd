extends "res://scripts/learning/activities/place_activity.gd"
## অক্ষরের ট্রেন (alphabet train) - a little village railway halt (TrainStage).
## The engine waits on the main line; loose carriages stand on the side track,
## each with a letter bubble. A letter plays; the child drags the right carriage
## to the glowing hook behind the train (or taps it) and it couples on with
## a clank and a puff of steam: the train grows longer with each one. Then
## the child pushes the engine on (drag it forward, or tap it): the train
## toots, chugs off along the line with smoke puffing, and comes round
## again from the other side, ready for the next carriage. At the end the
## child pulls the red lever and the whole train rolls away. A wrong
## carriage only rocks and rolls back; a carriage let go away from the hook
## just rolls back too (a hand slip, not a mistake).

const TrainStage = preload("res://scripts/learning/activities/train_stage.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const DIR := "res://assets/premium/train/"
const SOUNDS := "res://assets/Audio/Gameplay/train/%s.ogg"
## Six carriages; which one brings which letter changes every round.
const CARS: Array[String] = ["car_coach_red", "car_mango", "car_coach_blue", "car_flowers", "car_summer", "car_pots"]
const CAR_LEN := 1.57
## The middle of the first carriage, from the middle of the engine.
const FIRST := -2.16
const RAIL := TrainStage.RAIL
const SIDING := 4.2
## The engine as made in tools/blender/train/train.py: axles, wheel sizes, crank.
const BIG: Array[float] = [-0.051, -0.467, -0.883]
const SMALL: Array[float] = [0.716, 0.294]
const BIG_R := 0.194
const SMALL_R := 0.134
const CRANK := 0.085
const ROD := 0.58
const CHIMNEY := Vector3(0.515, 1.66, 0.0)

var _train: Node3D
var _cars: int = 0
var _hero: Node3D
var _turning: Array = []          # [what moves, its last x, [[wheels, radius] ...]]
var _rods: Array[Node3D] = []     # side rod and main rod, left and right
var _smoking: bool = false
var _smoke_wait: float = 0.0
var _chuff_way: float = 0.0       # metres since the last chuff


func _ready() -> void:
	if game_title.is_empty():
		game_title = "অক্ষরের ট্রেন"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _sound(what: String, pitch: float = 0.04) -> void:
	AudioManager.play_sfx(load(SOUNDS % what), pitch)


func _setup_stage() -> void:
	place = TrainStage.build(stage)
	_train = Node3D.new()
	_train.position = Vector3(3.5, RAIL, 0)
	stage.world.add_child(_train)
	_make_engine()
	_hero = place.call("add_hero", Vector3(5.8, 0.0, 5.9), -0.5, 1.12)


# =============================================================================
# The rolling stock
# =============================================================================

func _make_engine() -> void:
	var engine := Node3D.new()
	engine.name = "Engine"
	_train.add_child(engine)
	place.call("part", "engine", TrainStage.plain(), Vector3.ZERO, engine, DIR)
	_shade(engine, 2.9)
	var wheels: Array = []
	for x in BIG:
		wheels.append([place.call("part", "wheel_big", TrainStage.plain(), Vector3(x, BIG_R, 0.0), engine, DIR), BIG_R])
	for x in SMALL:
		wheels.append([place.call("part", "wheel_small", TrainStage.plain(), Vector3(x, SMALL_R, 0.0), engine, DIR), SMALL_R])
	_turning.append([_train, _train.position.x, wheels])
	for side: float in [1.0, -1.0]:
		_rods.append(place.call("part", "rod_side", TrainStage.plain(), Vector3(BIG[1], BIG_R, 0.555 * side), engine, DIR))
		_rods.append(place.call("part", "rod_main", TrainStage.plain(), Vector3(0.0, BIG_R, 0.60 * side), engine, DIR))


## A soft dark spot under what rolls (there are no sun shadows here).
func _shade(under: Node3D, long: float) -> void:
	var shade := MeshInstance3D.new()
	shade.mesh = NatureMeshes.shadow_mesh()
	shade.scale = Vector3(long, 1.0, 1.7)
	shade.position = Vector3(0.12, 0.075 - RAIL, -0.1)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(shade)


## Wheels turn as far as their carriage rolls; the rods follow the cranks.
func _tick_wheels(delta: float) -> void:
	for i in range(_turning.size() - 1, -1, -1):
		var one: Array = _turning[i]
		if not is_instance_valid(one[0]):
			_turning.remove_at(i)
			continue
		var x: float = (one[0] as Node3D).global_position.x
		var way: float = x - float(one[1])
		one[1] = x
		if absf(way) > 5.0 or way == 0.0:
			continue
		for wheel: Array in one[2]:
			(wheel[0] as Node3D).rotation.z -= way / float(wheel[1])
		if one[0] == _train and _smoking:
			_chuff_way += absf(way)
			if _chuff_way > 0.62 + 0.10 * absf(way) / maxf(delta, 0.001):
				_chuff_way = 0.0
				if absf(x) < 12.0:
					_sound("chuff", 0.08)
	var turn: float = (_turning[0][2][0][0] as Node3D).rotation.z
	for k in 2:
		var a := turn + PI * 0.5 * float(k)
		var pin := Vector2(cos(a), sin(a)) * CRANK
		_rods[k * 2].position.x = BIG[1] + pin.x
		_rods[k * 2].position.y = BIG_R + pin.y
		var from := Vector2(BIG[0], BIG_R) + pin
		var to := Vector2(from.x + sqrt(ROD * ROD - pow(0.235 - from.y, 2.0)), 0.235)
		_rods[k * 2 + 1].position = Vector3((from.x + to.x) * 0.5, (from.y + to.y) * 0.5, _rods[k * 2 + 1].position.z)
		_rods[k * 2 + 1].rotation.z = (to - from).angle()


## The hook behind the last carriage: where a carriage is dragged.
func _hook_point() -> Vector3:
	return _train.position + Vector3(FIRST - CAR_LEN * float(_cars), 0.45, 0)


func _start_round(question: Dictionary) -> void:
	drag_target = rect_at(_hook_point(), 170.0)
	super._start_round(question)
	place.call("signal_go", false)
	if _hero:
		stage.call("play_anim", _hero, ["Idle"] as Array[String])


func _process(delta: float) -> void:
	super._process(delta)
	_tick_smoke(delta)
	_tick_wheels(delta)
	if _dragging >= 0:
		follow_bubble(_dragging, 0.5, 80.0)
		drag_target = rect_at(_hook_point(), 170.0)


func _drag_returned(index: int) -> void:
	if index < _things.size() and _things[index] and is_instance_valid(_things[index]):
		var car := _things[index]
		create_tween().tween_property(car, "position", car.get_meta("home", car.position), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_backdrop(ci: Control, t: float) -> void:
	# The glowing hook behind the train (where carriages couple on).
	if _round_locked or _train == null or _shown < 1.0:
		return
	var c := screen_at(_hook_point())
	ci.draw_circle(c, 44.0, Color(1, 0.95, 0.5, 0.16))
	for k in 12:
		var a := TAU * float(k) / 12.0 + t * 0.6
		ci.draw_arc(c, 46.0 + 5.0 * sin(t * 4.0), a, a + 0.34, 5, Color(1, 0.96, 0.62, 0.95), 7.0, true)
	ci.draw_circle(c, 9.0, Color(1, 0.96, 0.62, 0.95))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var car := Node3D.new()
	stage.world.add_child(car)
	(stage.call("add_village", CARS[(index + _round * 2) % CARS.size()], Vector3.ZERO, 1.0, 0.0, car) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_shade(car, 1.9)
	var wheels: Array = []
	for x: float in [-0.42, 0.42]:
		wheels.append([place.call("part", "wheel_small", TrainStage.plain(), Vector3(x, SMALL_R, 0.0), car, DIR), SMALL_R])
	# They roll in along the side track.
	var home := Vector3((float(index) - float(count - 1) * 0.5) * (3.2 if count < 5 else 2.7), RAIL, SIDING)
	car.set_meta("home", home)
	car.position = home + Vector3(12.0, 0, 0)
	_turning.append([car, car.position.x, wheels])
	create_tween().tween_property(car, "position", home, 0.75 + 0.08 * float(index)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	return car


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.72, 0.0)


func _bubble_root(_index: int) -> Vector3:
	return Vector3(0.0, 0.9, 0.0)


# =============================================================================
# A right carriage: on to the line, clank, and off we go
# =============================================================================

func _on_right(index: int) -> void:
	var car := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.3)
	_clear_others(index)   # the line is free to be seen
	_cars += 1
	var slot := _train.position + Vector3(FIRST - CAR_LEN * float(_cars - 1), 0, 0)
	var from := car.position
	var tween := create_tween()
	# Lifted over, set down on the rails with a little bounce, rolled up to the hook.
	tween.tween_method(func(f: float) -> void:
		if is_instance_valid(car):
			car.position = from.lerp(slot + Vector3(-0.55, 0, 0), f) + Vector3(0, 0.95 * sin(PI * f), 0)
			car.rotation.z = 0.10 * sin(TAU * f), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void:
		car.rotation.z = 0.0
		AudioManager.play_ui_sound(AudioManager.ui_click))
	tween.tween_property(car, "position", slot, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_coupled.bind(car, index))
	tween.tween_interval(0.85)
	tween.tween_callback(func() -> void: _hide_letter(0.2))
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


## Whistle, steam at the cylinders, the signal goes up, the flag too.
func _set_off() -> void:
	_sound("whistle", 0.02)
	_sound("steam")
	place.call("signal_go", true)
	place.call("act", "station_master", "signal")
	place.call("act", "visitor_child", "wave")
	if _hero:
		stage.call("play_anim", _hero, ["Wave", "Idle"] as Array[String])
	for k in 6:
		var side := 1.0 if k % 2 == 0 else -1.0
		place.call("puff", _train.position + Vector3(0.6, 0.15, 0.55 * side), Vector3(randf_range(-0.2, 0.9), 0.15, (0.9 + 0.3 * float(k)) * side), 0.45, 1.3, Color(1, 1, 1, 0.75))
	_smoking = true


## The lap: toot, chug off to the right with smoke, come back round from
## the left and stop at the platform again.
func _run_lap() -> void:
	_set_off()
	var stop_x := _home_x()
	var lap := create_tween()
	lap.tween_property(_train, "position:x", stop_x + 26.0, 1.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	lap.tween_callback(func() -> void: _train.position.x = stop_x - 30.0 - CAR_LEN * float(_cars))
	lap.tween_property(_train, "position:x", stop_x, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	lap.tween_callback(func() -> void:
		_smoking = false
		_sound("steam")
		place.call("signal_go", false))
	lap.tween_interval(0.2)
	lap.tween_callback(_round_done)


func _tick_smoke(delta: float) -> void:
	if _train == null:
		return
	_train.position.y = RAIL + (0.012 * absf(sin(_clock * 14.0)) if _smoking else 0.0)
	_smoke_wait -= delta
	if _smoke_wait > 0.0 or absf(_train.position.x) > 14.0:
		return
	_smoke_wait = 0.13 if _smoking else 0.55
	place.call("puff", _train.position + CHIMNEY, Vector3(-1.6 if _smoking else -0.12, 1.5 if _smoking else 0.75, 0.0), 0.62 if _smoking else 0.36, 1.5, Color(1, 1, 1, 0.8))


func _coupled(car: Node3D, index: int) -> void:
	if is_instance_valid(car):
		var idx := _things.find(car)
		if idx >= 0:
			_things[idx] = null
		car.reparent(_train)
		_show_letter(index, func() -> Vector3: return car.global_position + Vector3(0.0, 1.55, 0.0) if is_instance_valid(car) else _train.position)
	AudioManager.play_coin_sound()
	_sound("clank")
	var hook := _train.position + Vector3(FIRST + 0.78 - CAR_LEN * float(_cars - 1), 0.3, 0.4)
	sparkle(hook + Vector3(-0.7, 0.9, 0), Color("FFD54A"), 14)
	for side: float in [-1.0, 1.0]:
		place.call("puff", hook, Vector3(0.7 * side, 0.5, 0.5), 0.42, 0.9, Color(1, 1, 1, 0.7))
	if _hero:
		stage.call("act", _hero, "Clap", 1.6)
	# A clank: the whole train jolts.
	var jolt := create_tween()
	jolt.tween_property(_train, "rotation:z", 0.012, 0.06)
	jolt.tween_property(_train, "rotation:z", -0.008, 0.08)
	jolt.tween_property(_train, "rotation:z", 0.0, 0.1)
	# The whole train shuffles forward a little to make room.
	var nudge := create_tween()
	nudge.tween_property(_train, "position:x", _train.position.x + 0.8, 0.4).set_trans(Tween.TRANS_SINE)


# =============================================================================
# The lever and the departure
# =============================================================================

func _finish() -> void:
	# The child pulls the lever: the train toots and rolls on.
	var lever_at := screen_at(Vector3(-4.9, 1.1, 2.1))
	gesture.call("start_drag", lever_at, Rect2(lever_at + Vector2(-60, 110), Vector2(120, 90)), _depart, Callable(), "lever")


func _depart() -> void:
	var handle: Node3D = place.get("handle")
	create_tween().tween_property(handle, "rotation:z", -0.6, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	AudioManager.play_coin_sound()
	_set_off()
	for kind: String in ["visitor_man", "mother"]:
		place.call("act", kind, "wave")
	place.call("rejoice", Vector3(_train.position.x - 2.0, 1.0, 0.6))
	var go := create_tween()
	go.tween_property(_train, "position:x", _train.position.x + 30.0, 2.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	go.tween_callback(_finish_now)


func _restart() -> void:
	for child in _train.get_children():
		if child.get_index() > 0:
			child.queue_free()
	_train.position = Vector3(3.5, RAIL, 0)
	_smoking = false
	(place.get("handle") as Node3D).rotation.z = 0.5
	_cars = 0
	super._restart()


func _finish_now() -> void:
	_smoking = false
	super._finish()
