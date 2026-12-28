extends "res://scripts/learning/activities/place_stage.gd"
## TownAir - the town of books at night from the air (2.14): the land of the map with its lights lit, and an eye that flies slowly round over it behind Doel. What the
## child has made well again is there: the fountain, the wheel, the lit library.

const Map = preload("res://scripts/learning/town/town_map.gd")
const LIGHTS := [Vector3(-13.4, 1.4, 6.6), Vector3(-4.0, 1.2, 7.2), Vector3(-1.2, 1.2, 6.9), Vector3(9.3, 1.2, 7.0), Vector3(12.4, 1.2, 7.2), Vector3(8.6, 1.2, -3.0), Vector3(12.6, 1.4, -2.6), Vector3(-11.2, 1.6, -4.0), Vector3(-0.5, 2.6, -11.6), Vector3(-2.6, 1.8, -11.4), Vector3(1.8, 1.8, -11.4),
	Vector3(13.0, 1.8, -12.2), Vector3(9.4, 1.6, -13.0), Vector3(16.6, 1.4, -12.2), Vector3(-15.2, 1.8, -7.6), Vector3(4.8, 1.4, 6.8), Vector3(-7.0, 1.4, 6.6), Vector3(15.6, 1.4, 7.8)]

## Everything that flies hangs on this: it looks along -z.
var rig: Node3D
var pace := 0.5
var _along := 0.6


## `still`: seen from above in the evening, as the map shows it, and nobody flies (2.21).
var still := false


static func build(into: Control, stands: bool = false) -> Node3D:
	var here := new() as Node3D
	here.set("still", stands)
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	return here


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "night" if not still else "evening")
	if not still:
		stage.env.ambient_light_color = Color(0.52, 0.58, 0.86)
		stage.env.ambient_light_energy = 0.86
		stage.sun.light_energy = 0.36
	stage.call("add_water", Vector3(0.0, -0.5, 0.0), Vector2(150.0, 130.0), false, Color("0B3A66"), Color("2C7FA8"), false)
	for one: Array in Map.THINGS:
		var node := put(one[1], Vector3(one[2], one[6] if one.size() > 6 else 0.05, one[3]), one[4], one[5])
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.set_meta("kind", one[1])
	for i in Map.TREES.size():
		var tree: Array = Map.TREES[i]
		stage.call("add_nature", "tree_round" if i % 3 else "mango", Vector3(tree[0], 0.0, tree[1]), float(tree[2]) * 0.62, float(i), self)
	for one: Array in Map.CYPRESS:
		put("town_cypress", Vector3(one[0], 0.0, one[1]), one[2])
	stage.call("spin", put("town_wheel", Vector3(5.4, 0.86, -2.0), 0.40, -0.2), Vector3.BACK, 0.6)
	put("town_boat", Vector3(-17.6, -0.45, 10.6), 0.62, 0.5)
	put("town_boat", Vector3(3.0, -0.45, 15.6), 0.56, 2.0)
	for one: Vector3 in LIGHTS:
		add_glow(one, Vector2(2.7, 2.7), Color("FFC65A"), false, null, 0.85)
	if not still:                        # a lit window at every house, moonlight on the water
		for one: Array in Map.THINGS:
			if str(one[1]) in ["town_house_a", "town_house_b", "town_house_c", "town_stall", "town_ink_stall", "town_binder_stall", "town_hill", "town_fountain"]:
				add_glow(Vector3(one[2], 1.5 * float(one[4]) + 0.3, float(one[3]) + 0.9), Vector2(2.0, 2.0) * (1.0 if one[1] != "town_hill" else 4.0), Color("FFC05A") if one[1] != "town_fountain" else Color("8FE8FF"), false, null, 0.9)
		for k in 7:
			add_glow(Vector3(13.0 + 3.0 * k, -0.3, -16.0 - 6.0 * k), Vector2(9.0 + 1.6 * k, 2.2), Color("DCE8FF"), false, null, 0.35)
	add_stars(self)
	bright(put("crescent", Vector3(20.0, 17.0, -56.0), 4.0), 1.0)
	stage.call("join_still", self)
	if still:
		stage.call("look", Map.EYE[0], Map.EYE[1], Map.EYE[2])
		add_effects()
		return
	rig = Node3D.new()
	add_child(rig)
	stage.camera.fov = 46.0
	doel = stage.call("add_doel", Vector3.ZERO, 2.1, PI * 0.5, rig)
	_go(0.0)


func _go(delta: float) -> void:
	_along += delta * pace * 0.14
	rig.position = Vector3(cos(_along) * 12.5, 7.4, sin(_along) * 11.0 + 1.0)
	rig.rotation = Vector3(0.0, PI - _along - 0.75, 0.0)      # (along its way, and in towards the town)
	stage.camera.global_transform = rig.global_transform * Transform3D(Basis(Vector3.RIGHT, -0.36), Vector3(0.0, 0.9, 0.0))


func _process(delta: float) -> void:
	super(delta)
	if rig:
		_go(delta)
