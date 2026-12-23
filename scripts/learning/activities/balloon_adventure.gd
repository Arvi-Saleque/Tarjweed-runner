extends "res://scripts/learning/activities/stage_activity.gd"
## বেলুনের অভিযান (balloon adventure) - over a colourful village fair
## (stalls, flags, the big wheel) the child flies their own hot-air balloon.
## Little balloons float ahead at different heights, each with a letter.
## A letter plays; the child holds their balloon and moves it up or down,
## then lets go: it sails forward and collects the letter at that height
## (or the child just taps the letter: the balloon flies over by itself).
## A wrong letter only bobs away and comes back; the balloon drifts home.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50"), Color("2EC4B6")]
const SHIP_X := -6.0
const LETTER_X := 3.8
const TOP_Y := 5.6
const LOW_Y := 1.0

var _ship: Node3D
var _tied: Array[Node3D] = []
var _flying: bool = false
var _arm_waits: int = 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "বেলুনের অভিযান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "fair")
	_ship = Node3D.new()
	_ship.position = Vector3(SHIP_X, 3.4, -1.0)
	stage.world.add_child(_ship)
	stage.call("add_mesh", Props3D.balloon(Color("E2373E")), Vector3(0, 0.5, 0), 2.2, 0.0, _ship)
	stage.call("add_mesh", Props3D.balloon(Color("F2B233")), Vector3(0, 0.6, 0.02), 1.9, 0.6, _ship)
	stage.call("add_mesh", Props3D.basket(), Vector3(0, -0.7, 0), 0.8, 0.0, _ship)


func _lane_y(index: int, count: int) -> float:
	if count <= 1:
		return (TOP_Y + LOW_Y) * 0.5
	return lerpf(TOP_Y, LOW_Y, float(index) / float(count - 1))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var palette := COLORS.duplicate()
	palette.shuffle()
	var balloon := stage.call("add_mesh", Props3D.balloon(palette[index % palette.size()]),
		Vector3(LETTER_X + 1.6 * float(index % 2), _lane_y(index, count), -1.0), 1.5) as Node3D
	stage.call("bob", balloon, 0.12, 1.1 + 0.2 * float(index), float(index))
	return balloon


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(-1.4, 0.4, 0.6)


func _start_round(question: Dictionary) -> void:
	_arm_waits = 0
	super._start_round(question)
	_arm_steer.call_deferred()


## Hold the balloon, move it up or down, let go to fly forward.
func _arm_steer() -> void:
	if _round_locked or _flying or not is_inside_tree():
		return
	# The letters fade in first: wait (up to about a second) until every one
	# is on screen, so the balloon's range reaches the top and bottom letter.
	if _arm_waits < 8:
		for r in bubble_rects():
			if r.position.x < -1000.0:
				_arm_waits += 1
				get_tree().create_timer(0.15).timeout.connect(_arm_steer)
				return
	_arm_waits = 0
	var top := screen_at(Vector3(SHIP_X, TOP_Y, -1.0)).y
	var low := screen_at(Vector3(SHIP_X, LOW_Y, -1.0)).y
	# The balloon can reach the height of every letter on screen.
	for r in bubble_rects():
		if r.position.x > -1000.0:
			top = minf(top, r.get_center().y)
			low = maxf(low, r.get_center().y)
	gesture.call("start_steer", func() -> Vector2: return screen_at(_ship.position + Vector3(0, 0.4, 0)),
		Vector2(0, 1), top, low, _let_go, _steer_to, "balloon", _tap_letter)


func _screen_to_height(v: float) -> float:
	var top := screen_at(Vector3(SHIP_X, TOP_Y, -1.0)).y
	var low := screen_at(Vector3(SHIP_X, LOW_Y, -1.0)).y
	return lerpf(TOP_Y, LOW_Y, clampf((v - top) / maxf(1.0, low - top), 0.0, 1.0))


func _steer_to(v: float) -> void:
	_ship.position.y = _screen_to_height(v) - 0.4


func _let_go(v: float) -> void:
	# The letter whose bubble is nearest the balloon's height on screen.
	var rects := bubble_rects()
	var best := -1
	for i in rects.size():
		if rects[i].position.x < -1000.0:
			continue
		if best < 0 or absf(rects[i].get_center().y - v) < absf(rects[best].get_center().y - v):
			best = i
	_fly_to(best)


func _tap_letter(p: Vector2) -> void:
	var rects := bubble_rects()
	for i in rects.size():
		if rects[i].grow(10.0).has_point(p):
			_fly_to(i)
			return


func _fly_to(index: int) -> void:
	if _flying or index < 0 or index >= _things.size() or _things[index] == null:
		return
	if _too_early():
		return  # before the flight: the balloon stays in the child's hand
	_flying = true
	gesture.call("stop")
	var goal := _things[index].position + Vector3(-1.4, -0.4, 0)
	var tween := create_tween()
	tween.tween_property(_ship, "position", goal, 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void:
		_flying = false
		_on_item_pressed(index))


func _drift_home() -> void:
	var tween := create_tween()
	tween.tween_property(_ship, "position", Vector3(SHIP_X, _ship.position.y, -1.0), 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_arm_steer)


func _on_right(index: int) -> void:
	var balloon := _things[index]
	stage.call("unbob", balloon)
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.3)
	var target := _ship.position + Vector3(1.0 + 0.4 * float(_tied.size() % 3), 2.0 + 0.5 * float(_tied.size() / 3), 0.4)
	var tween := create_tween()
	tween.tween_property(balloon, "position", target, 0.5).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(balloon, "scale", Vector3.ONE * 0.7, 0.5)
	tween.tween_callback(func() -> void:
		var idx := _things.find(balloon)
		if idx >= 0:
			_things[idx] = null
		balloon.reparent(_ship)
		_tied.append(balloon)
		sparkle(_ship.position + Vector3(0, 2.0, 0))
		AudioManager.play_coin_sound())
	tween.tween_property(_ship, "position", Vector3(SHIP_X, 3.4, -1.0), 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	_drift_home()


func _restart() -> void:
	for balloon in _tied:
		if is_instance_valid(balloon):
			balloon.queue_free()
	_tied.clear()
	_flying = false
	_ship.position = Vector3(SHIP_X, 3.4, -1.0)
	super._restart()
