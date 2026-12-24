extends "res://scripts/learning/activities/place_activity.gd"
## বেলুনের অভিযান (balloon adventure) - over a colourful village fair
## (stalls, flags, the big wheel) the child flies their own hot-air balloon.
## Little balloons float ahead at different heights, each with a letter.
## A letter plays; the child holds their balloon and moves it up or down,
## then lets go: it sails forward and collects the letter at that height
## (or the child just taps the letter: the balloon flies over by itself).
## A wrong letter only bobs away and comes back; the balloon drifts home.
## Balloons that are won stay tied to the basket.

const FairStage = preload("res://scripts/learning/activities/fair_stage.gd")
const DIR := "res://assets/premium/fair/"
const COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50"), Color("2EC4B6")]
const SHIP_X := -6.0
const LETTER_X := 3.8
const TOP_Y := 5.6
const LOW_Y := 1.0

## Where the balloon waits, and its basket seen from it.
const SHIP_HOME := Vector3(SHIP_X, 3.4, -1.0)
const FLOOR := -1.15
const RIM := Vector3(0.45, -0.52, 0.20)

var _ship: Node3D
var _tied: Array[Node3D] = []
var _flying: bool = false
var _arm_waits: int = 0
var _palette: Array[Color] = []
var _hero: Node3D
var _strings: ImmediateMesh
var _swing: float = 0.0            # the basket swings after a turn
var _last: Vector3 = SHIP_HOME


func _ready() -> void:
	if game_title.is_empty():
		game_title = "বেলুনের অভিযান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	place = FairStage.build(stage)
	_lower(105.0)
	_ship = Node3D.new()
	_ship.position = SHIP_HOME
	stage.world.add_child(_ship)
	place.call("put", "hot_balloon", Vector3(0, 1.45, 0), 1.0, 0.0, _ship)
	place.call("put", "balloon_basket", Vector3(0, FLOOR, 0), 1.0, 0.0, _ship)
	_hero = place.call("add_hero", Vector3.ZERO, 0.75, 0.78)
	if _hero:
		_hero.reparent(_ship, false)
		_hero.position = Vector3(0, FLOOR + 0.06, 0)
	_strings = ImmediateMesh.new()
	var lines := MeshInstance3D.new()
	lines.mesh = _strings
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color("FFF6E0")
	lines.material_override = look
	lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ship.add_child(lines)


func _lane_y(index: int, count: int) -> float:
	if count <= 1:
		return (TOP_Y + LOW_Y) * 0.5
	return lerpf(TOP_Y, LOW_Y, float(index) / float(count - 1))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	# No colour belongs to a letter: they are dealt anew every round.
	if index == 0:
		_palette = COLORS.duplicate()
		_palette.shuffle()
	var look := StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.albedo_color = _palette[index % _palette.size()].lightened(0.10)
	look.roughness = 0.22
	look.rim_enabled = true
	look.rim = 0.5
	var balloon: Node3D = place.call("part", "letter_balloon", look, Vector3(LETTER_X - 0.8 + 2.9 * float(index % 2), _lane_y(index, count), -1.0), stage.world, DIR)
	balloon.scale = Vector3.ONE * 0.05
	create_tween().tween_property(balloon, "scale", Vector3.ONE * 1.55, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.07 * float(index))
	stage.call("bob", balloon, 0.12, 1.1 + 0.2 * float(index), float(index))
	return balloon


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(-1.4, 0.4, 0.6)


func _bubble_root(_index: int) -> Vector3:
	return Vector3(-0.7, 0.1, 0.4)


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
	_clear_others(index)
	var n := _tied.size()
	var target := _ship.position + Vector3(1.15 + 0.52 * float(n % 3), 0.35 + 0.55 * float(n / 3) + 0.16 * float(n % 2), 0.25 - 0.12 * float(n % 2))
	var tween := create_tween()
	tween.tween_property(balloon, "position", target, 0.5).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(balloon, "scale", Vector3.ONE * 0.72, 0.5)
	tween.tween_callback(func() -> void:
		var idx := _things.find(balloon)
		if idx >= 0:
			_things[idx] = null
		balloon.reparent(_ship)
		_tied.append(balloon)
		_show_letter(index, func() -> Vector3: return _ship.position + Vector3(1.5, 1.35, 0.4))
		sparkle(_ship.position + Vector3(1.2, 0.6, 0.4), Color("FFD54A"), 24)
		place.call("rejoice", _ship.position + Vector3(0.0, -0.9, 0.0))
		if _hero:
			stage.call("act", _hero, "Celebrate", 1.5)
		AudioManager.play_coin_sound())
	tween.tween_property(_ship, "position", SHIP_HOME, 1.1).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void: _hide_letter(0.25))
	tween.tween_interval(0.15)
	tween.tween_callback(_round_done)


## The basket swings under the balloon; strings hold what is won.
func _process(delta: float) -> void:
	super._process(delta)
	if _ship == null:
		return
	var speed := (_ship.position.x - _last.x) / maxf(delta, 0.001)
	_last = _ship.position
	_swing = lerpf(_swing, clampf(-speed * 0.035, -0.22, 0.22), minf(1.0, delta * 4.0))
	_ship.rotation.z = _swing + 0.02 * sin(_clock * 1.3)
	_strings.clear_surfaces()
	if _tied.is_empty():
		return
	_strings.surface_begin(Mesh.PRIMITIVE_LINES)
	for k in _tied.size():
		if is_instance_valid(_tied[k]):
			_tied[k].rotation.z = 0.10 * sin(_clock * 1.7 + float(k) * 1.3) - _swing
			_strings.surface_add_vertex(_tied[k].position + Vector3(0.0, -0.45, 0.0))
			_strings.surface_add_vertex(RIM)
	_strings.surface_end()


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	# It only bobs away a little, and comes back.
	var balloon := _things[index]
	stage.call("unbob", balloon)
	var home := balloon.position
	var off := create_tween()
	off.tween_property(balloon, "position", home + Vector3(0.7, 0.35, -0.3), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	off.tween_property(balloon, "position", home, 0.6).set_trans(Tween.TRANS_SINE)
	off.tween_callback(func() -> void:
		if is_instance_valid(balloon) and _things.has(balloon):
			stage.call("bob", balloon, 0.12, 1.2, float(index)))
	_drift_home()


func _restart() -> void:
	for balloon in _tied:
		if is_instance_valid(balloon):
			balloon.queue_free()
	_tied.clear()
	_flying = false
	_ship.position = SHIP_HOME
	super._restart()
