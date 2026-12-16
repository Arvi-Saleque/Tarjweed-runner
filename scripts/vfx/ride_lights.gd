extends Node3D
## RideLights - working headlights and tail lights for the player's ride at
## night and in storms (Extreme Adventure).
##
## What it draws, all cheap enough for phones in the Compatibility renderer:
## - two soft light beams in front of the ride (additive cones that fade
##   with distance, so rain and mist seem to catch the light);
## - a bright glow on each headlamp and a red glow on each tail lamp;
## - the pools of light on the road itself (RoadFX.set_lamp), drawn by the
##   road's own shader.
## Where the lamps sit comes from the ride's model: its "lights" meta
## (VehicleBuilder) for the headlamps, its size for the tail lamps.
##
## set_amount(0..1) each frame fades everything in and out together.

const RoadFX = preload("res://scripts/world/road_fx.gd")

const BEAM_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.9, 0.72);
uniform float strength = 0.0;
varying float along;
void vertex() {
	along = UV.y;
}
void fragment() {
	// Bright at the lamp, gone at the far end; softest at the cone's rim.
	float fade = pow(1.0 - along, 1.6) * smoothstep(0.0, 0.06, along);
	float face = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.5);
	ALBEDO = tint * fade * face * strength;
}
"""

const GLOW_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 tint : source_color = vec3(1.0, 0.92, 0.75);
uniform float strength = 0.0;
// The way the lamp points, in world space (zero: seen from every side).
// A headlamp seen from behind the car would glow through its bonnet.
uniform vec3 facing = vec3(0.0);
varying float face_k;
void vertex() {
	vec3 to_cam = normalize(CAMERA_POSITION_WORLD - MODEL_MATRIX[3].xyz);
	face_k = length(facing) < 0.01 ? 1.0 : smoothstep(0.05, 0.55, dot(to_cam, normalize(facing)));
	// Always face the camera.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}
void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float core = smoothstep(0.35, 0.0, d);
	float halo = pow(max(1.0 - d, 0.0), 2.4);
	ALBEDO = tint * (core * 1.4 + halo * 0.55) * strength * face_k;
}
"""

static var _beam_shader: Shader
static var _glow_shader: Shader

var amount: float = 0.0
var _player: Node3D
var _beams: Array[MeshInstance3D] = []
var _heads: Array[MeshInstance3D] = []
var _tails: Array[MeshInstance3D] = []
var _beam_mat: ShaderMaterial
var _head_mat: ShaderMaterial
var _tail_mat: ShaderMaterial
var _built_for: Node = null
## Set by a menu stage (ExtremeStage): the ride to light, and its own road
## material, so the game's shared road is left alone.
var vehicle_node: Node3D = null
var lamp_material: ShaderMaterial = null


func setup(player: Node3D) -> void:
	_player = player
	name = "RideLights"


func set_amount(value: float) -> void:
	amount = clampf(value, 0.0, 1.0)
	_ensure_built()
	visible = amount > 0.005
	if _beam_mat:
		_beam_mat.set_shader_parameter("strength", 0.16 * amount)
		_head_mat.set_shader_parameter("strength", 1.0 * amount)
		_tail_mat.set_shader_parameter("strength", 0.85 * amount)
	var x: float = _player.global_position.x if _player else 0.0
	if lamp_material != null:
		lamp_material.set_shader_parameter("lamp", Vector4(x, amount, 0.0, 0.0))
	else:
		RoadFX.set_lamp(x, amount)


func _exit_tree() -> void:
	if lamp_material == null:
		RoadFX.set_lamp(0.0, 0.0)


func _vehicle() -> Node3D:
	if vehicle_node != null and is_instance_valid(vehicle_node):
		return vehicle_node
	if _player == null:
		return null
	var rig: Variant = _player.get("vehicle_rig")
	if rig is Node and is_instance_valid(rig):
		var v: Variant = (rig as Node).get("vehicle")
		if v is Node3D and is_instance_valid(v):
			return v
	return null


func _ensure_built() -> void:
	var vehicle := _vehicle()
	var key: Node = vehicle if vehicle != null else _player
	if _beam_mat != null and _built_for == key:
		return
	_clear()
	_built_for = key
	if _beam_shader == null:
		_beam_shader = Shader.new()
		_beam_shader.code = BEAM_SHADER
		_glow_shader = Shader.new()
		_glow_shader.code = GLOW_SHADER
	_beam_mat = ShaderMaterial.new()
	_beam_mat.shader = _beam_shader
	_head_mat = ShaderMaterial.new()
	_head_mat.shader = _glow_shader
	_head_mat.set_shader_parameter("facing", Vector3(0, 0, -1) if vehicle != null else Vector3.ZERO)
	_tail_mat = ShaderMaterial.new()
	_tail_mat.shader = _glow_shader
	_tail_mat.set_shader_parameter("tint", Color(1.0, 0.12, 0.08))
	_tail_mat.set_shader_parameter("facing", Vector3(0, 0, 1))

	var heads: Array[Vector3] = []
	var tails: Array[Vector3] = []
	if vehicle != null:
		var box := _local_box(vehicle)
		for lamp: Variant in vehicle.get_meta("lights", []):
			if lamp is Node3D and is_instance_valid(lamp):
				heads.append(_to_player(lamp as Node3D))
		if heads.is_empty():
			var y := box.position.y + box.size.y * 0.42
			heads = [Vector3(box.position.x + box.size.x * 0.22, y, box.position.z), Vector3(box.end.x - box.size.x * 0.22, y, box.position.z)]
		var ty := box.position.y + box.size.y * 0.42
		var back := box.end.z
		if box.size.x > 0.9:
			tails = [Vector3(box.position.x + box.size.x * 0.16, ty, back), Vector3(box.end.x - box.size.x * 0.16, ty, back)]
		else:
			tails = [Vector3((box.position.x + box.end.x) * 0.5, ty, back)]
	else:
		# On foot: a head torch.
		heads = [Vector3(0.0, 1.55, -0.25)]
	for h: Vector3 in heads:
		_heads.append(_glow(h, 0.55 if vehicle != null else 0.6, _head_mat))
		_beams.append(_beam(h))
	for t: Vector3 in tails:
		_tails.append(_glow(t, 0.55, _tail_mat))


func _clear() -> void:
	for node: Node in _beams + _heads + _tails:
		if is_instance_valid(node):
			node.queue_free()
	_beams.clear()
	_heads.clear()
	_tails.clear()


func _to_player(node: Node3D) -> Vector3:
	if _player == null:
		return node.position
	return _player.global_transform.affine_inverse() * node.global_position


## The ride's size in the player's space.
func _local_box(vehicle: Node3D) -> AABB:
	var inv := _player.global_transform.affine_inverse()
	var box := AABB()
	var first := true
	for node: Node in vehicle.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = (inv * mi.global_transform) * mi.mesh.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first:
		box = AABB(Vector3(-0.8, 0.2, -1.2), Vector3(1.6, 1.0, 2.4))
	return box


func _glow(at: Vector3, size: float, material: ShaderMaterial) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	mi.mesh = quad
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = at
	add_child(mi)
	return mi


func _beam(at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.06
	cone.bottom_radius = 1.9
	cone.height = 14.0
	cone.radial_segments = 16
	cone.rings = 1
	cone.cap_top = false
	cone.cap_bottom = false
	mi.mesh = cone
	mi.material_override = _beam_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The cone's narrow end at the lamp, the wide end ahead and a little down.
	var tilt := deg_to_rad(5.0)
	mi.rotation = Vector3(PI * 0.5 - tilt, 0.0, 0.0)
	var forward := Vector3(0.0, -sin(tilt), -cos(tilt))
	mi.position = at + forward * (cone.height * 0.5)
	add_child(mi)
	return mi
