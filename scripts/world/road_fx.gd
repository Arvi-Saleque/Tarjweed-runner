extends RefCounted
## RoadFX - materials for Marine Drive's paved road (the car benchmark):
## soft-grained asphalt with worn tyre lines, red-and-white kerbs and a
## grass verge. All work in the Compatibility renderer.

const ASPHALT_SHADER: String = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 base_color : source_color = vec3(0.30, 0.31, 0.34);
uniform vec3 worn_color : source_color = vec3(0.36, 0.36, 0.38);
varying vec3 world_pos;
// How far the world has slid toward the camera (see set_scroll), so the
// stripes and grain travel with the road.
uniform float scroll = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz - vec2(0.0, scroll);
	float grain = noise(p * 9.0) * 0.5 + noise(p * 31.0) * 0.5;
	float patches = noise(p * 0.35);
	// Lighter, smoother bands where the tyres run (two per lane).
	float lane = fract((world_pos.x + 1.0) / 2.0);
	float tyre = smoothstep(0.16, 0.06, abs(lane - 0.25)) + smoothstep(0.16, 0.06, abs(lane - 0.75));
	vec3 col = mix(base_color, worn_color, clamp(tyre * 0.55 + patches * 0.25, 0.0, 1.0));
	col *= 0.92 + grain * 0.14;
	// A touch darker toward the kerbs.
	col *= mix(0.86, 1.0, smoothstep(4.0, 2.8, abs(world_pos.x)));
	ALBEDO = col;
	ROUGHNESS = 0.78 - tyre * 0.12;
	SPECULAR = 0.35;
}
"""

const KERB_SHADER: String = """
shader_type spatial;
uniform vec3 red : source_color = vec3(0.85, 0.24, 0.20);
uniform vec3 white : source_color = vec3(0.95, 0.93, 0.88);
varying vec3 world_pos;
// How far the world has slid toward the camera (see set_scroll), so the
// stripes and grain travel with the road.
uniform float scroll = 0.0;
varying vec3 world_normal;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float stripe = step(0.5, fract((world_pos.z - scroll) / 2.0));
	vec3 col = mix(red, white, stripe);
	// Top faces a little lighter, sides a little darker: reads as a block.
	col *= mix(0.82, 1.04, clamp(world_normal.y, 0.0, 1.0));
	ALBEDO = col;
	ROUGHNESS = 0.55;
}
"""

const VERGE_SHADER: String = """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 grass_a : source_color = vec3(0.36, 0.62, 0.25);
uniform vec3 grass_b : source_color = vec3(0.50, 0.70, 0.28);
uniform vec3 sand : source_color = vec3(0.90, 0.81, 0.62);
uniform float side = -1.0;
varying vec3 world_pos;
// How far the world has slid toward the camera (see set_scroll), so the
// stripes and grain travel with the road.
uniform float scroll = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = world_pos.xz - vec2(0.0, scroll);
	float n = noise(p * 0.45) * 0.6 + noise(p * 2.2) * 0.4;
	vec3 col = mix(grass_a, grass_b, n);
	// The verge melts into the sand at its outer edge, with a ragged line.
	float d = abs(world_pos.x);
	float edge = smoothstep(10.5, 13.5, d + (noise(p * 0.6) - 0.5) * 3.0);
	col = mix(col, sand, edge);
	ALBEDO = col;
	ROUGHNESS = 0.95;
}
"""

static var _cache: Dictionary = {}


static func _material(key: String, code: String) -> ShaderMaterial:
	if _cache.has(key):
		return _cache[key]
	var shader := Shader.new()
	shader.code = code
	var material := ShaderMaterial.new()
	material.shader = shader
	_cache[key] = material
	return material


static func asphalt() -> ShaderMaterial:
	return _material("asphalt", ASPHALT_SHADER)


static func kerb() -> ShaderMaterial:
	return _material("kerb", KERB_SHADER)


static func verge() -> ShaderMaterial:
	return _material("verge", VERGE_SHADER)


## The road's chunks move toward the camera while the shaders work in world
## space: pass how far they have moved so the pattern moves with them.
static func set_scroll(value: float) -> void:
	for key: String in _cache.keys():
		(_cache[key] as ShaderMaterial).set_shader_parameter("scroll", value)
