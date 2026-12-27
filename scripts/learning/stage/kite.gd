extends RefCounted
## Kite - the red and green kite with the golden star that the child finds, mends and flies (levels 1.11
## and 1.12), and kites that carry letters. Ribbons move in the wind on the graphics chip.

const Place = preload("res://scripts/learning/activities/place_stage.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const COLOURS: Array[String] = ["kite_a", "kite_b", "kite_c", "kite_d"]
const TAILS := [Vector3(0.0, -0.78, 0.0), Vector3(-0.66, 0.06, 0.0), Vector3(0.66, 0.06, 0.0)]
const WIND := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform float own = 0.0;
uniform float still = 0.0;
void vertex() {
	float down = clamp(-VERTEX.y / 1.7, 0.0, 1.0);
	float blow = (1.0 - still);
	VERTEX.x += blow * (0.34 * down * sin(TIME * 3.1 + down * 5.0 + own) + 0.25 * down * down);
	VERTEX.z += blow * 0.26 * down * cos(TIME * 2.6 + down * 4.4 + own * 1.7);
	VERTEX.y += blow * 0.30 * down * down;
	if (!OUTPUT_IS_SRGB) { COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045))); }
}
void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = COLOR.rgb * 0.12;
	ROUGHNESS = 0.7;
}
"""


## torn: without its long tail (as it was found). body: another kite ("kite_a" ...).
static func build(place: Node3D, size: float = 1.0, torn: bool = false, body: String = "kite_star") -> Node3D:
	var kite := Node3D.new()
	place.add_child(kite)
	kite.scale = Vector3.ONE * size
	place.call("put", body, Vector3.ZERO, 1.0, 0.0, kite)
	for k in 3:
		if torn and k == 0:
			continue
		var tail := place.call("put", "kite_ribbon", TAILS[k], [1.0, 0.42, 0.42][k], 0.0, kite) as MeshInstance3D
		tail.name = "Tail%d" % k
		var look: ShaderMaterial = Place.made(WIND)
		look.set_shader_parameter("own", k * 2.1 + size)
		tail.material_override = look
	return kite


## The string from the kite to a hand: a thin line that hangs a little.
static func string(place: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = ImmediateMesh.new()
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_color = Color("FFF6DC")
	look.cull_mode = BaseMaterial3D.CULL_DISABLED
	node.material_override = look
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 24, 40))
	place.add_child(node)
	return node


static func draw_string(node: MeshInstance3D, from: Vector3, to: Vector3, eye: Vector3, sag: float = 0.4, thick: float = 0.012) -> void:
	var mesh := node.mesh as ImmediateMesh
	mesh.clear_surfaces()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 21:
		var f := i / 20.0
		var p := from.lerp(to, f) - Vector3(0.0, sag * sin(PI * f), 0.0)
		var side := (to - from).cross(eye - p).normalized() * thick * (0.6 + 0.12 * eye.distance_to(p))
		mesh.surface_add_vertex(p - side)
		mesh.surface_add_vertex(p + side)
	mesh.surface_end()
