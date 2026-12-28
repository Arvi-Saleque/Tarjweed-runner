extends "res://scripts/learning/town/town_area.gd"
## FarewellHarbour - the river port in the night of the farewell (2.24): lanterns, lit windows, the moon, light that lies on the water; the people of the town on the
## quay, each waving in its own time; and the little boat with the child and Doel, that sails away along its way. Who speaks, and where the eye is, says TownFarewell.

## Who has come: [kind, where, looks (degrees), size, waves]. All of them were met in the levels.
const CROWD := [
	["student_girl", Vector3(1.5, 0, 4.7), 40, 1.42, true], ["visitor_child", Vector3(0.45, 0, 5.15), 45, 1.42, true], ["student_boy", Vector3(-0.7, 0, 4.7), 45, 1.42, true],
	["scribe", Vector3(0.7, 0, 3.0), 40, 1.42, true], ["craftsman", Vector3(-1.7, 0, 3.4), 50, 1.42, true], ["mother", Vector3(2.0, 0, 2.7), 30, 1.42, true], ["elder", Vector3(-0.7, 0, 2.3), 40, 1.42, false],
]
## The way of the boat over the water, and how it lies at the quay.
const WAY: Array[Vector3] = [Vector3(7.7, 0, 6.3), Vector3(10.4, 0, 7.6), Vector3(15.5, 0, 7.6), Vector3(22.0, 0, 5.0), Vector3(30.0, 0, 0.0), Vector3(40.0, 0, -7.0)]
const WATER := -0.52
const SPEED := 2.3

var boat: Node3D
var sailing := false
## The bird goes by itself: 0 beside the child on land, 1 beside the boat, 2 ahead of it.
var bird := 0
var _way := Curve3D.new()
var _gone := 0.0                       # metres sailed
var _fast := 0.0
var _clock_ := 0.0
var _wake := 0.0
var _next: Dictionary = {}             # kind -> seconds until it waves again
var _greets := false


static func build_night(into: Control) -> Node3D:
	var here := new()
	here.hide_things = ["town_hills"]
	here.setup(into, "port")
	here.dress()
	return here


func dress() -> void:
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.52, 0.58, 0.86)
	stage.env.ambient_light_energy = 1.0
	stage.sun.light_energy = 0.55
	stage._sky_material.ground_horizon_color = Color("22305A")
	stage._sky_material.ground_bottom_color = Color("101B3C")
	_bored = 999.0
	add_stars(self)
	bright(put("crescent", Vector3(-15.0, 15.5, -41.0), 3.2), 1.0)
	add_glow(Vector3(-15.0, 16.8, -41.4), Vector2(12.0, 12.0), Color("FFF2C0"), false, null, 0.5)
	for one: Array in [[-1.9, 5.5, 0.8], [3.3, 6.1, 0.55], [-4.6, 4.6, 0.6], [5.0, 2.4, 0.8], [-7.6, 2.6, 0.7]]:
		put("town_starlamp", Vector3(one[0], 0.0, one[1]), one[2], 0.3 * float(one[0]))
		add_glow(Vector3(one[0], 0.75 * float(one[2]) + 0.1, float(one[1]) + 0.2), Vector2.ONE * 4.0 * float(one[2]), Color("FFC65A"), false, null, 0.9)
	# Windows with somebody at home, and lamps far back in the streets: one draw.
	var windows: Array = []
	for one: Vector3 in [Vector3(-9.7, 3.6, -3.1), Vector3(-11.4, 3.6, -2.2), Vector3(-9.7, 6.3, -3.3), Vector3(-15.2, 3.4, 0.2), Vector3(-5.6, 3.2, -8.0), Vector3(-4.1, 3.2, -8.6), Vector3(-7.0, 3.4, -16.6), Vector3(-5.0, 3.6, -26.0),
			Vector3(7.6, 3.4, -27.6), Vector3(9.4, 3.4, -27.4), Vector3(3.2, 3.0, -7.3), Vector3(7.3, 4.2, -2.5), Vector3(-1.0, 6.6, -62.0), Vector3(1.4, 9.4, -63.0), Vector3(4.4, 5.6, -61.0), Vector3(-4.4, 5.0, -61.0)]:
		windows.append(one)
	var lit := add_glows(windows, 2.3)
	lit.custom_aabb = AABB(Vector3(-40, -4, -80), Vector3(80, 30, 100))
	# The same lamps once more on the water, long and soft; and little lights that swim there.
	for one: Array in [[-1.9, 9.2, 1.0], [3.3, 9.6, 1.2], [9.8, 8.6, 0.9], [12.6, 4.6, 1.0], [16.0, -1.0, 1.1], [15.0, 11.0, 0.8]]:
		add_glow(Vector3(one[0], WATER + 0.03, one[1]), Vector2(0.9, 4.6) * float(one[2]), Color("FF9A2E"), true, null, 0.8)
	var swim: Array = []
	for k in (8 if _low else 14):
		swim.append(Vector3(10.0 + 2.1 * k, WATER + 0.25 + 0.5 * (k % 3), 10.5 - 1.1 * k + 4.0 * sin(k * 2.4)))
	add_glows(swim, 0.7).custom_aabb = AABB(Vector3(-5, -4, -40), Vector3(80, 20, 70))
	for one: Array in CROWD:
		preload("res://scripts/learning/stage/stage_life.gd").add(life, [one[0], one[1], "stay", {"face": one[2], "size": one[3], "clips": ["look", "idle"]}, true])
		_next[one[0]] = randf_range(0.2, 1.6)
	boat = Node3D.new()
	add_child(boat)
	put("town_rowboat", Vector3.ZERO, 1.2, 0.0, boat)
	put("town_starlamp", Vector3(0.0, 0.62, -1.75), 0.24, 0.0, boat)
	add_glow(Vector3(0.0, 0.85, -1.7), Vector2(1.9, 1.9), Color("FFC65A"), false, boat, 0.9)
	for p in WAY:
		_way.add_point(p)
	for i in range(1, WAY.size() - 1):       # (round at the corners)
		var along := (WAY[i + 1] - WAY[i - 1]) / 6.0
		_way.set_point_in(i, -along)
		_way.set_point_out(i, along)
	_float()


## The same water at night: deep blue, and so wide that it has no edge.
func _fill_port() -> void:
	super()
	for node in stage.world.get_children():
		if node is MeshInstance3D and (node as MeshInstance3D).mesh is PlaneMesh and absf(node.position.y - WATER) < 0.01:
			node.queue_free()
	stage.call("add_water", Vector3(20.0, WATER, -10.0), Vector2(260.0, 200.0), false, Color("0A3768"), Color("2A78AA"), false)


## Everybody waves, one after the other and again and again.
func greet(on: bool) -> void:
	_greets = on


## The people turn after the boat.
func _turn_after() -> void:
	for one: Dictionary in life.get("list"):
		if _next.has(one["kind"]):
			var to: Vector3 = boat.global_position - (one["pos"] as Vector3)
			one["yaw"] = lerp_angle(float(one["yaw"]), atan2(to.x, to.z), 0.06)


func say_hello(kind: String) -> void:
	act(kind, "wave")
	_next[kind] = randf_range(2.6, 4.4)


## The child gets in: over the gap in one easy step, and sits down with its face to the town.
func board(seconds: float) -> Tween:
	var from := hero.global_position
	var turn := hero.rotation.y
	hero.reparent(boat)
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		var seat := boat.to_global(Vector3(0.0, 0.30, 0.75))
		hero.global_position = from.lerp(seat, f) + Vector3.UP * 1.5 * f * (1.0 - f) * 2.0
		hero.rotation.y = lerp_angle(turn, 0.0, f), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	go.tween_callback(func() -> void:
		Stage3D.play_anim(hero, ["Sit", "Idle"] as Array[String])
		splash(boat.position + Vector3(0.9, 0.0, 0.0), 0.35))
	return go


func boat_yaw(at: float) -> float:
	var a := _way.sample_baked(at)
	var d := _way.sample_baked(minf(at + 0.4, _way.get_baked_length())) - a
	return atan2(-d.x, -d.z) if d.length() > 0.01 else boat.rotation.y


func _float() -> void:
	var p := _way.sample_baked(_gone)
	boat.position = Vector3(p.x, WATER + 0.10 + 0.045 * sin(_clock_ * 1.5), p.z)
	boat.rotation = Vector3(0.022 * sin(_clock_ * 1.1), lerp_angle(boat.rotation.y, boat_yaw(_gone), 0.05) if _clock_ > 0.1 else boat_yaw(0.0), 0.035 * sin(_clock_ * 0.9 + 0.7))


func _process(delta: float) -> void:
	super(delta)
	if boat == null:
		return
	_clock_ += delta
	_fast = move_toward(_fast, SPEED if sailing else 0.0, delta * 0.75)
	_gone = minf(_gone + _fast * delta, _way.get_baked_length() - 0.5)
	_float()
	if sailing:
		_turn_after()
		_wake -= delta * maxf(0.3, _fast)
		if _wake <= 0.0:                     # the trail of the boat
			_wake = 0.85
			var back := boat.global_transform.basis.z.normalized()
			ring(boat.global_position + back * 1.9, 1.25, 2.2)
			ring(boat.global_position - back * 1.6, 0.7, 1.5)
	if _greets:
		for kind: String in _next:
			_next[kind] = float(_next[kind]) - delta
			if float(_next[kind]) <= 0.0:
				say_hello(kind)
	_fly(delta)


func _fly(delta: float) -> void:
	if bird == 0:
		return
	var ahead := -boat.global_transform.basis.z.normalized()
	var side := boat.global_transform.basis.x.normalized()
	var to := boat.global_position + side * (-2.2 - 0.5 * sin(_clock_ * 0.8)) + ahead * (3.4 if bird == 2 else 0.4 + 0.7 * sin(_clock_ * 0.6)) + Vector3.UP * (1.9 + 0.35 * sin(_clock_ * 1.7))
	var way := to - doel.global_position
	doel.global_position = doel.global_position.lerp(to, 1.0 - exp(-2.2 * delta))
	var look := ahead if bird == 1 or way.length() > 1.0 else -ahead     # (ahead of the boat it turns round to the child)
	doel.rotation.y = lerp_angle(doel.rotation.y, atan2(-look.z, look.x), 1.0 - exp(-4.0 * delta))
