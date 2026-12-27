extends RefCounted
## The old paper with the way to the fair (levels 1.9 and 1.10) as a thing one can hold:
## the curled sheet (tools/blender/village/stage1.py: paper_map) with the painted map on it.

const Place = preload("res://scripts/learning/activities/place_stage.gd")
const LOOK := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform sampler2D map : source_color, filter_linear_mipmap, repeat_disable;
varying vec2 at;
void vertex() { at = vec2(VERTEX.x / 1.5 + 0.5, VERTEX.z / 1.05 + 0.5); }
void fragment() {
	vec4 c = texture(map, clamp(at, 0.01, 0.99));
	ALBEDO = FRONT_FACING ? mix(vec3(0.86, 0.70, 0.42), c.rgb, c.a) : vec3(0.78, 0.62, 0.38);
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
}
"""


static func build(place: Node3D, on: Node3D, size: float = 1.0) -> Node3D:
	var node := place.call("put", "paper_map", Vector3.ZERO, size, 0.0, on) as MeshInstance3D
	var look: ShaderMaterial = Place.made(LOOK)
	look.set_shader_parameter("map", preload("res://assets/premium/ui/play/T_VillageMap.webp"))
	node.material_override = look
	return node
