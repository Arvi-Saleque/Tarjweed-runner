extends Node3D
## SkyClouds - painted clouds high over the land, and what closes the view.
##
## Clouds and horizon are a few cards that follow the camera along the road, so
## they sit still like real far-away things: three draw calls, no shadows.
##
## They are kept inside the camera's far plane (200 m, player.tscn), so they
## are never cut off.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")

const COUNTS: Dictionary = {"low": 4, "medium": 6, "high": 8}
const X_SPAN: float = 110.0
const HEIGHT_RANGE: Vector2 = Vector2(24.0, 38.0)
const AHEAD_RANGE: Vector2 = Vector2(70.0, 140.0)

## Colour the clouds are multiplied by (time of day: peach at evening, dark
## blue at night). Set before the node enters the tree.
var tint: Color = Color.WHITE
var place: String = ""
## What closes the view: [model, width, height, shade]. The sea has none.
const HORIZONS: Dictionary = {
	"classic": ["treeline", 3.4, 3.4, Color(1.0, 1.0, 1.0)], "village": ["treeline", 3.4, 3.4, Color(1.0, 1.0, 1.0)],
	"ghat": ["treeline", 2.6, 2.6, Color(0.92, 1.0, 1.0)], "fair": ["treeline", 3.4, 3.4, Color(1.0, 1.0, 0.94)],
	"guava": ["treeline", 4.0, 4.4, Color(0.80, 0.96, 0.80)], "sundarbans": ["treeline", 4.4, 5.2, Color(0.62, 0.74, 0.56)],
	"tea": ["blue_hill", 2.2, 0.90, Color(0.84, 1.0, 0.74)], "haor": ["blue_hill", 2.6, 1.10, Color(1.0, 1.0, 1.0)],
}


func _ready() -> void:
	var level: String = GraphicsSettings.get_level()
	var count: int = int(COUNTS.get(level, 6))

	# Two of the painted clouds, a draw call each.
	for which in 2:
		var spots: Array = []
		for i in range(which, count, 2):
			# Spread evenly across the sky, then jitter, so clouds don't bunch up.
			var x: float = lerpf(-X_SPAN, X_SPAN, (float(i) + randf_range(0.2, 0.8)) / float(count))
			var s: float = randf_range(3.2, 5.6)
			spots.append([Transform3D(Basis.from_scale(Vector3(s, s * randf_range(0.8, 1.05), s)), Vector3(x, randf_range(HEIGHT_RANGE.x, HEIGHT_RANGE.y), -randf_range(AHEAD_RANGE.x, AHEAD_RANGE.y))), tint])
		_add_cards("Clouds%d" % which, NatureMeshes.cloud_mesh(which * 2 + randi() % 2), spots)
	_add_horizon()


## The land where the road ends: hills or woods in the haze, one draw call.
func _add_horizon() -> void:
	if place.begins_with("town") and preload("res://scripts/world/town_run.gd").on_coast():
		# What one saw from the boat: the lighthouse, the arches of the great bridge, an island in the mist.
		var far := Color(0.95, 0.98, 1.0) * Color(tint.r, tint.g, tint.b)
		if preload("res://scripts/world/town_run.gd").look(preload("res://scripts/adventure/adventure_mode.gd").town()).get("wood", false):      # (hills with a fall)
			_add_cards("Horizon", PremiumMeshes.get_mesh("town_hills"), [[Transform3D(Basis.from_scale(Vector3.ONE * 2.4), Vector3(0.0, -2.0, -180.0)), far]])
			_add_cards("Hills", PremiumMeshes.get_mesh("wood_falls"), [[Transform3D(Basis.from_scale(Vector3.ONE * 4.2), Vector3(-17.0, -2.0, -150.0)), far]])
			return
		_add_cards("Horizon", PremiumMeshes.get_mesh("isle_arches"), [[Transform3D(Basis.from_scale(Vector3.ONE * 3.2), Vector3(-46.0, -1.0, -170.0)), far]])
		_add_cards("Hills", PremiumMeshes.get_mesh("isle_misty"), [[Transform3D(Basis.from_scale(Vector3.ONE * 3.6), Vector3(58.0, -1.0, -190.0)), far]])
		_add_cards("Light", PremiumMeshes.get_mesh("lighthouse"), [[Transform3D(Basis.from_scale(Vector3.ONE * 2.2), Vector3(14.0, -1.0, -176.0)), far]])
		return
	if place.begins_with("town"):
		# The town on its hill at the end of the street, blue hills behind.
		var haze := Color(0.93, 0.97, 1.0) * Color(tint.r, tint.g, tint.b)
		_add_cards("Horizon", PremiumMeshes.get_mesh("town_far"), [[Transform3D(Basis.from_scale(Vector3.ONE * 1.35), Vector3(0.0, -1.0, -150.0)), haze]])
		var hills: Array = []
		for x: float in [-190.0, 0.0, 190.0]:
			hills.append([Transform3D(Basis.from_scale(Vector3(1.3, 1.5, 1.0)), Vector3(x, -1.0, -215.0)), haze])
		_add_cards("Hills", PremiumMeshes.get_mesh("town_hills"), hills)
		return
	if not HORIZONS.has(place):
		return
	var look: Array = HORIZONS[place]
	var hills: bool = look[0] == "blue_hill"
	var step: float = (24.0 if hills else 8.0) * float(look[1])
	var spots: Array = []
	var x: float = -240.0
	while x < 240.0 + step:
		var turn := Basis(Vector3.UP, -PI * 0.5) if hills else Basis.IDENTITY
		spots.append([Transform3D(turn.scaled(Vector3(look[1], look[2], look[1])), Vector3(x, -1.0, -172.0)), (look[3] as Color) * Color(tint.r, tint.g, tint.b)])
		x += step * 0.985
	_add_cards("Horizon", NatureMeshes.get_mesh(look[0]), spots)


func _add_cards(what: String, mesh: Mesh, spots: Array) -> void:
	if spots.is_empty():
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	multimesh.instance_count = spots.size()
	for i in spots.size():
		multimesh.set_instance_transform(i, spots[i][0])
		multimesh.set_instance_color(i, spots[i][1])
	var instance := MultiMeshInstance3D.new()
	instance.name = what
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		global_position = Vector3(0.0, 0.0, camera.global_position.z)
