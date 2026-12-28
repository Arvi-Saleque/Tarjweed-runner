extends RefCounted
## RoadFX - materials for Marine Drive's paved road (the car benchmark):
## soft-grained asphalt with worn tyre lines, red-and-white kerbs and a
## grass verge. All work in the Compatibility renderer.
##
## Rain makes them wet (set_wet): darker, glossy asphalt with puddles that
## ripple and mirror the sky and the lights. At night the ride's headlights
## throw two warm pools of light on the road ahead (set_lamp), drawn by the
## road itself so they show on phones too, where real lights are cheap.

const ASPHALT_SHADER: String = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 base_color : source_color = vec3(0.30, 0.31, 0.34);
uniform vec3 worn_color : source_color = vec3(0.36, 0.36, 0.38);
varying vec3 world_pos;
// How far the world has slid toward the camera (see set_scroll), so the
// stripes and grain travel with the road.
uniform float scroll = 0.0;
// 0 dry .. 1 soaked (rain, storm).
uniform float wet = 0.0;
// Headlights: x = ride's x, y = brightness 0..1.
uniform vec4 lamp = vec4(0.0);
// The sky's colour near the horizon, which a wet road mirrors.
uniform vec3 sky_tint : source_color = vec3(0.6, 0.66, 0.75);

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
	float rough = 0.78 - tyre * 0.12;
	float spec = 0.35;
	float puddle = 0.0;
	if (wet > 0.001) {
		// Water pools in the low patches and in the tyre ruts.
		float low = noise(p * 0.21) * 0.7 + noise(p * 0.83) * 0.3;
		puddle = smoothstep(0.50, 0.64, low + tyre * 0.10) * smoothstep(0.35, 0.9, wet);
		col *= mix(1.0, 0.52, wet);
		col *= 1.0 - puddle * 0.35;
		rough = mix(rough, 0.16, wet);
		rough = mix(rough, 0.02, puddle);
		spec = mix(spec, 0.75, wet);
		// Rain rings in the puddles.
		vec2 q = p * 1.7;
		vec2 cell = floor(q);
		vec2 f = fract(q) - 0.5;
		float h = hash(cell);
		float age = fract(TIME * 1.4 + h);
		float ring = smoothstep(0.03, 0.0, abs(length(f) - age * 0.3)) * (1.0 - age) * puddle;
		col += vec3(0.07) * ring * wet;
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = spec;
	vec3 glow = vec3(0.0);
	if (wet > 0.001) {
		// The sky mirrored in the wet road, strongest far ahead (low angle).
		float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);
		glow += sky_tint * fres * (wet * 0.35 + puddle * 0.45);
	}
	EMISSION = glow;
	if (lamp.y > 0.001) {
		// Two soft pools of headlight on the road ahead of the ride.
		float ahead = -world_pos.z;
		float along = smoothstep(1.0, 5.0, ahead) * (1.0 - smoothstep(16.0, 42.0, ahead));
		float spread = 0.5 + ahead * 0.09;
		float dl = (world_pos.x - (lamp.x - 0.42)) / spread;
		float dr = (world_pos.x - (lamp.x + 0.42)) / spread;
		float pool = (exp(-dl * dl * 1.4) + exp(-dr * dr * 1.4)) * 0.6;
		pool *= along * lamp.y * (0.85 + grain * 0.3);
		vec3 warm = vec3(1.0, 0.88, 0.66);
		// On a wet road the light also shines back off the water.
		EMISSION += warm * pool * (col * 3.4 + vec3(0.08) + vec3(0.40) * (wet * 0.6 + puddle));
	}
}
"""

const KERB_SHADER: String = """
shader_type spatial;
uniform vec3 red : source_color = vec3(0.85, 0.24, 0.20);
uniform vec3 white : source_color = vec3(0.95, 0.93, 0.88);
uniform float wet = 0.0;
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
	ALBEDO = col * mix(1.0, 0.72, wet);
	ROUGHNESS = mix(0.55, 0.2, wet);
	SPECULAR = mix(0.5, 0.7, wet);
}
"""

const VERGE_SHADER: String = """
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 grass_a : source_color = vec3(0.36, 0.62, 0.25);
uniform vec3 grass_b : source_color = vec3(0.50, 0.70, 0.28);
uniform vec3 sand : source_color = vec3(0.90, 0.81, 0.62);
uniform float side = -1.0;
uniform float wet = 0.0;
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
	ALBEDO = col * mix(1.0, 0.68, wet);
	ROUGHNESS = mix(0.95, 0.6, wet);
}
"""

## The streets of the town of books (stage 2): worn stone slabs, laid in rows
## across the road. "kerb" draws the same stone in one long row.
const STREET_SHADER: String = """
shader_type spatial;
uniform vec3 pale : source_color = vec3(0.90, 0.80, 0.64);
uniform vec3 warm : source_color = vec3(0.80, 0.66, 0.50);
uniform vec3 joint : source_color = vec3(0.60, 0.47, 0.34);
uniform vec2 slab = vec2(1.0, 0.8);
uniform float scroll = 0.0;
uniform float wet = 0.0;
uniform vec3 sky_tint : source_color = vec3(0.6, 0.66, 0.75);
varying vec3 world_pos;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = vec2(world_pos.x + 0.5, mod(world_pos.z - scroll, 4000.0)) / slab;
	p.x += 0.5 * mod(floor(p.y), 2.0);
	vec2 cell = floor(p);
	vec2 f = abs(fract(p) - 0.5) * slab;
	float edge = min(slab.x * 0.5 - f.x, slab.y * 0.5 - f.y);
	// Far away the joints are finer than a pixel: they fade into the stone.
	float far = smoothstep(14.0, 46.0, length(VERTEX));
	vec3 stone = mix(pale, warm, hash(cell) * 0.8);
	vec3 col = mix(mix(joint, stone, smoothstep(0.015, 0.05, edge)), mix(pale, warm, 0.45), far);
	ALBEDO = col * mix(1.0, 0.70, wet);
	ROUGHNESS = mix(0.92, 0.35, wet);
	SPECULAR = mix(0.15, 0.5, wet);
	EMISSION = sky_tint * pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0) * wet * 0.3;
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


static func street() -> ShaderMaterial:
	return _material("street", STREET_SHADER)


static func kerbstone() -> ShaderMaterial:
	var material := _material("kerbstone", STREET_SHADER)
	material.set_shader_parameter("pale", Color(0.98, 0.91, 0.76))
	material.set_shader_parameter("warm", Color(0.92, 0.82, 0.64))
	material.set_shader_parameter("slab", Vector2(40.0, 1.6))
	return material


static func kerb() -> ShaderMaterial:
	return _material("kerb", KERB_SHADER)


static func verge() -> ShaderMaterial:
	return _material("verge", VERGE_SHADER)


## The road's chunks move toward the camera while the shaders work in world
## space: pass how far they have moved so the pattern moves with them.
static func set_scroll(value: float) -> void:
	for key: String in _cache.keys():
		(_cache[key] as ShaderMaterial).set_shader_parameter("scroll", value)


## Rain on the road: 0 dry, 1 soaked. Every paved-road material follows.
static func set_wet(value: float, sky: Color = Color(0.6, 0.66, 0.75)) -> void:
	for key: String in _cache.keys():
		var m := _cache[key] as ShaderMaterial
		m.set_shader_parameter("wet", value)
		m.set_shader_parameter("sky_tint", sky)


## The ride's headlights on the road ahead: its x and how bright (0..1).
static func set_lamp(x: float, brightness: float) -> void:
	if _cache.has("asphalt"):
		(_cache["asphalt"] as ShaderMaterial).set_shader_parameter("lamp", Vector4(x, brightness, 0.0, 0.0))
