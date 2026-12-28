extends "res://scripts/learning/activities/place_stage.gd"
## TownMoon - the learned man's model of the moon on his terrace (2.15): grey ground with craters in a round frame, and the little toy car that runs on it, Doel at the wheel.

const CRATERS := [[-4.6, -1.2, 1.5, 0.50], [3.9, 1.5, 1.2, 0.38], [5.4, -3.8, 1.7, 0.55], [-0.9, -5.4, 1.3, 0.42], [-6.8, 3.2, 1.1, 0.32], [7.8, 3.0, 0.9, 0.26], [-3.0, 5.6, 0.8, 0.22], [1.0, -1.6, 0.7, 0.20]]

var car: Node3D
var body: Node3D
var wheels: Array[Node3D] = []
var _track: MultiMeshInstance3D
var _marks := 0


## The marks of its wheels in the dust: the newest 160 stay.
func mark(at: Vector2, turn: float) -> void:
	if _track == null:
		_track = MultiMeshInstance3D.new()
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		var sheet := PlaneMesh.new()
		sheet.size = Vector2(0.24, 0.17)
		many.mesh = sheet
		many.instance_count = 160
		for i in 160:
			many.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0, -20, 0)))
		_track.multimesh = many
		var look := StandardMaterial3D.new()
		look.albedo_color = Color(0.36, 0.37, 0.50)
		look.roughness = 1.0
		_track.material_override = look
		_track.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_track)
	for side: float in [-1.0, 1.0]:
		var x := at.x + cos(turn) * 0.63 * side
		var z := at.y - sin(turn) * 0.63 * side
		var up := Vector3(ground(x - 0.1, z) - ground(x + 0.1, z), 0.2, ground(x, z - 0.1) - ground(x, z + 0.1)).normalized()
		var ahead := Vector3(-sin(turn), 0.0, -cos(turn))
		var right := ahead.cross(up).normalized()
		_track.multimesh.set_instance_transform(_marks, Transform3D(Basis(right, up, up.cross(right) * -1.0), Vector3(x, ground(x, z) + 0.035, z)))
		_marks = (_marks + 1) % 160


static func build(into: Control) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


## The same as moon_ground in tools/blender/village/town_things.py.
func ground(x: float, z: float) -> float:
	var h := 0.16 * sin(0.62 * x + 1.0) * cos(0.5 * z) + 0.08 * sin(1.3 * x + 0.7 * z)
	for one: Array in CRATERS:
		var q := Vector2(x - float(one[0]), z - float(one[1])).length() / float(one[2])
		h += (float(one[3]) * (q * q - 1.0) if q < 1.0 else 0.0) + float(one[3]) * 0.5 * exp(-pow((q - 1.0) / 0.20, 2.0))
	return h


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "night")
	stage.env.ambient_light_color = Color(0.62, 0.66, 0.90)
	stage.env.ambient_light_energy = 1.1
	stage.sun.light_energy = 0.8
	put("town_moonfield", Vector3.ZERO)
	put("town_terrace", Vector3(0.0, -0.75, -4.0), 1.3)
	put("town_dome", Vector3(10.4, -0.75, -14.0), 1.2, -0.4)
	put("town_star_globe", Vector3(-10.2, -0.75, -12.4), 1.4, 0.2)
	put("town_astrolabe", Vector3(-3.6, -0.75, -14.0), 1.3)
	for at: Vector3 in [Vector3(-9.0, 0.42, -6.6), Vector3(9.0, 0.42, -6.6), Vector3(0.0, 0.42, -11.2)]:
		put("town_starlamp", at, 0.9)
		add_glow(at + Vector3(0.0, 0.7, 0.2), Vector2(3.4, 3.4), Color("FFC65A"), false, null, 0.7)
	add_stars(self)
	bright(put("crescent", Vector3(15.0, 11.0, -46.0), 3.4), 1.0)
	add_effects()
	stage.call("join_still", self)
	car = Node3D.new()
	add_child(car)
	body = Node3D.new()                    # (rocks on its springs; its front looks to -z)
	car.add_child(body)
	put("town_rover_body", Vector3.ZERO, 1.05, PI, body)
	for side: float in [-1.0, 1.0]:
		for z: float in [-0.68, 0.0, 0.68]:
			wheels.append(put("town_rover_wheel", Vector3(side * 0.63, 0.315, z * 1.05), 1.05, 0.0 if side > 0.0 else PI, car))
	doel = stage.call("add_doel", Vector3(0.0, 0.88, 0.05), 1.5, PI * 0.5, body)
	stage.call("look", Vector3(0.0, 8.6, 14.6), Vector3(0.0, 0.0, -3.2), 40.0)
