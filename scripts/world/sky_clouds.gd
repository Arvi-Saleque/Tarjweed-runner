extends Node3D
## SkyClouds - A few soft low-poly clouds high over the village (nature theme).
##
## The procedural sky used on phones has no clouds, which leaves an empty blue
## band over the fields. This draws a handful of puffy clouds far ahead and to
## the sides, all in one MultiMesh (one draw call, unshaded, no shadows). The
## group follows the camera along the road, so the clouds sit still in the sky
## like real far-away clouds; nothing else changes per frame.
##
## They are kept inside the camera's far plane (200 m, player.tscn), so they
## are never cut off.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")

const COUNTS: Dictionary = {"low": 4, "medium": 6, "high": 8}
const X_SPAN: float = 110.0
const HEIGHT_RANGE: Vector2 = Vector2(24.0, 38.0)
const AHEAD_RANGE: Vector2 = Vector2(70.0, 140.0)

## Colour the clouds are multiplied by (time of day: peach at evening, dark
## blue at night). Set before the node enters the tree.
var tint: Color = Color.WHITE


func _ready() -> void:
	var level: String = GraphicsSettings.get_level()
	var count: int = int(COUNTS.get(level, 6))

	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = VillageMeshes.get_cloud_mesh()
	multimesh.instance_count = count
	for i in count:
		# Spread evenly across the sky, then jitter, so clouds don't bunch up.
		var x: float = lerpf(-X_SPAN, X_SPAN, (float(i) + randf_range(0.2, 0.8)) / float(count))
		var pos := Vector3(x, randf_range(HEIGHT_RANGE.x, HEIGHT_RANGE.y), -randf_range(AHEAD_RANGE.x, AHEAD_RANGE.y))
		var s: float = randf_range(0.8, 1.5)
		var basis := Basis(Vector3.UP, randf_range(-0.4, 0.4)).scaled(Vector3(s, s * randf_range(0.8, 1.1), s))
		multimesh.set_instance_transform(i, Transform3D(basis, pos))

	var instance := MultiMeshInstance3D.new()
	instance.name = "Clouds"
	instance.multimesh = multimesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not tint.is_equal_approx(Color.WHITE):
		var material := (multimesh.mesh.surface_get_material(0) as StandardMaterial3D).duplicate() as StandardMaterial3D
		material.albedo_color = tint
		instance.material_override = material
	add_child(instance)


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		global_position = Vector3(0.0, 0.0, camera.global_position.z)
