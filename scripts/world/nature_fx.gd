extends RefCounted
## NatureFX - The living, hand-painted look of the village (nature theme).
##
## Everything here is built in code: four small shaders, no texture files and
## no new assets, so there is nothing extra to download or license.
##
## - Props shader: the village props and the rice keep their vertex colours,
##   and get wind (trees, palms, bamboo, banana and rice sway, leaves rustle,
##   gusts roll across the paddy) and a hand-painted finish (soft colour
##   patches, plaster strokes on mud walls, ribs and rust on tin, straw
##   strands). Mud walls, tin and straw are marked by the vertex colour alpha
##   in VillageMeshes (WALL_CODE_*).
## - Water shader: ponds, flooded paddy plots and the Sundarbans creek get
##   moving ripples, a warm sky reflection at a low angle and (High) small sun
##   sparkles. It is opaque and reads no screen or depth texture, so it stays
##   cheap on phones.
## - Ground shader: hand-painted grass beside the road (High adds tiny wild
##   flowers), a painted earth road with worn lanes (High adds pebbles) and
##   wet Sundarbans mud with shiny puddles.
## - Flap shader: wing beats for the birds and butterflies (WildlifeMotion).
##
## Which parts are on comes from GraphicsSettings: Low keeps the old simple
## materials (only the golden light and sky colours change there), Medium
## turns on wind, water, painted ground, birds and a few butterflies, and High
## adds sparkles, flowers, pebbles and more butterflies.
##
## Every shader here is drawn once by ShaderWarmup before play, so the phone
## compiles it while the scene fades in, not in the middle of a run.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const KitMeshes = preload("res://scripts/world/kit_meshes.gd")

## Vertex colour alpha codes used by VillageMeshes for painted surfaces.
const WALL_CODE_EARTH: float = 0.9
const WALL_CODE_TIN: float = 0.8
const WALL_CODE_STRAW: float = 0.7

## Wind per prop kind: [bend per metre^2 of height, max bend, leaf rustle,
## height where rustle starts]. Kinds not listed stand still.
const KIND_WIND: Dictionary = {
	"coconut": [0.0060, 0.45, 0.05, 4.5],
	"taal": [0.0045, 0.40, 0.04, 5.0],
	"banana": [0.0200, 0.25, 0.06, 1.2],
	"mango": [0.0035, 0.25, 0.04, 2.2],
	"jackfruit": [0.0035, 0.25, 0.035, 2.2],
	"krishnachura": [0.0040, 0.28, 0.045, 2.5],
	"bamboo": [0.0070, 0.55, 0.05, 3.0],
	"sundari": [0.0035, 0.25, 0.04, 2.0],
	"keora": [0.0045, 0.30, 0.045, 2.0],
	"golpata": [0.0300, 0.22, 0.06, 0.8],
	"garan": [0.0150, 0.18, 0.05, 0.8],
}
const RICE_WIND: Array = [0.30, 0.10, 0.025, 0.12]

const NOISE_LIB: String = """
float fx_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float fx_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = fx_hash(i);
	float b = fx_hash(i + vec2(1.0, 0.0));
	float c = fx_hash(i + vec2(0.0, 1.0));
	float d = fx_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec3 fx_srgb_to_linear(vec3 c) {
	return mix(pow((c + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
}
"""

const PROP_SHADER: String = """
shader_type spatial;
render_mode cull_disabled;

uniform float sway_scale = 0.0;
uniform float sway_max = 0.3;
uniform float flutter = 0.0;
uniform float flutter_height = 2.0;
uniform float painted = 1.0;
// Art kit models: soft ground shade low down, a rim of sky light and light
// through the leaves, like a picture-book toy diorama.
uniform float kit_soft = 0.0;

varying vec3 local_pos;
varying vec3 world_pos;

%s

void vertex() {
	local_pos = VERTEX;
	if (sway_scale > 0.0) {
		vec3 origin = MODEL_MATRIX[3].xyz;
		float h = max(VERTEX.y, 0.0);
		// Gusts roll across the land: the phase follows the world position.
		float phase = TIME * 1.35 - origin.x * 0.13 - origin.z * 0.29;
		float gust = 0.65 + 0.35 * sin(TIME * 0.53 + origin.z * 0.045);
		float bend = min(sway_scale * h * h, sway_max) * gust;
		vec2 off = vec2(0.8, 0.6) * (sin(phase) * 0.8 + 0.3) * bend;
		float rustle = flutter * smoothstep(flutter_height * 0.5, flutter_height * 1.5, h)
			* sin(TIME * 5.3 + dot(VERTEX, vec3(3.1, 2.3, 4.7)) * 3.0);
		vec3 world_off = vec3(off.x + rustle, rustle * 0.5, off.y - rustle);
		mat3 m = mat3(MODEL_MATRIX);
		float s2 = max(dot(m[0], m[0]), 0.0001);
		VERTEX += (transpose(m) * world_off) / s2;
	}
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = fx_srgb_to_linear(COLOR.rgb);
	}
}

void fragment() {
	vec3 albedo = COLOR.rgb;
	if (painted > 0.5) {
		float broad = fx_noise(world_pos.xz * 0.11 + vec2(world_pos.y * 0.07));
		albedo *= mix(0.91, 1.08, broad);
		float code = COLOR.a;
		if (code < 0.95) {
			vec2 lp = vec2(local_pos.x + local_pos.z, local_pos.y);
			if (code > 0.85) {
				// Mud plaster: soft horizontal hand strokes and blotches.
				float stroke = fx_noise(lp * vec2(1.6, 10.0));
				float blot = fx_noise(lp * 0.9 + vec2(7.0));
				albedo *= 0.87 + 0.20 * stroke + 0.10 * (blot - 0.5);
			} else if (code > 0.75) {
				// Corrugated tin: ribs and a little rust.
				float rib = sin(lp.x * 26.0);
				float rust = smoothstep(0.58, 0.82, fx_noise(lp * vec2(1.2, 2.4) + vec2(3.0)));
				albedo *= 0.91 + 0.09 * rib;
				albedo = mix(albedo, albedo * vec3(1.25, 0.78, 0.58), rust * 0.6);
			} else {
				// Straw: fine strands.
				float strand = fx_noise(lp * vec2(9.0, 22.0));
				albedo *= 0.82 + 0.32 * strand;
			}
		}
	}
	if (kit_soft > 0.5) {
		albedo *= mix(0.72, 1.0, smoothstep(0.0, 1.6, local_pos.y));
		RIM = 0.22;
		RIM_TINT = 0.6;
		BACKLIGHT = albedo * 0.12;
	}
	ALBEDO = albedo;
	ROUGHNESS = 0.95;
	SPECULAR = 0.25;
}
"""

const WATER_SHADER: String = """
shader_type spatial;
render_mode cull_disabled;

uniform vec4 deep_color : source_color = vec4(0.14, 0.32, 0.30, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.30, 0.52, 0.47, 1.0);
uniform vec4 sky_color : source_color = vec4(0.98, 0.84, 0.66, 1.0);
uniform float ripple_scale = 1.0;
uniform float ripple_speed = 1.0;
uniform float ripple_strength = 0.30;
uniform vec2 flow = vec2(0.0, 0.0);
uniform float reflect_amount = 0.55;
uniform float sparkle = 0.0;
// How shiny: still ponds are glassy; the boat's wide water is a little
// rougher, so the sky does not turn it white.
uniform float gloss_roughness = 0.12;
uniform float gloss_specular = 0.6;
// How far the world has slid toward the camera: the boat's own canal keeps
// its ripples on the water, so they flow past the boat (0 = still water).
uniform float scroll = 0.0;
// Benchmark places: painted white wave crests and a bluer far water.
uniform float crest_amount = 0.0;
uniform vec4 far_color : source_color = vec4(0.30, 0.55, 0.72, 1.0);
uniform float far_amount = 0.0;

varying vec3 world_pos;

%s

vec3 fx_wave(vec2 p, vec2 d, float freq, float speed, float amp, float t) {
	float x = dot(p, d) * freq + t * speed;
	return vec3(d * (freq * amp * cos(x)), amp * sin(x));
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wp = world_pos.xz - vec2(0.0, scroll);
	vec2 p = wp * ripple_scale - flow * TIME;
	float t = TIME * ripple_speed;
	vec3 w = fx_wave(p, vec2(0.944, 0.330), 1.9, 1.6, 0.30, t);
	w += fx_wave(p, vec2(-0.514, 0.857), 2.7, 2.1, 0.20, t);
	w += fx_wave(p, vec2(0.287, -0.958), 4.3, 2.9, 0.12, t);
	w += fx_wave(p, vec2(-0.981, -0.196), 6.1, 3.7, 0.08, t);
	// Small, irregular ripples on top of the swell (two layers of noise
	// drifting different ways), so the water never looks like a pattern.
	vec2 d1 = wp * 1.35 + vec2(TIME * 0.21, TIME * 0.13) - flow * TIME;
	vec2 d2 = wp * 2.9 + vec2(-TIME * 0.17, TIME * 0.27) - flow * TIME;
	float e = 0.05;
	float h1 = fx_noise(d1) + fx_noise(d2) * 0.5;
	float hx = fx_noise(d1 + vec2(e, 0.0)) + fx_noise(d2 + vec2(e, 0.0)) * 0.5;
	float hz = fx_noise(d1 + vec2(0.0, e)) + fx_noise(d2 + vec2(0.0, e)) * 0.5;
	vec2 detail = vec2(hx - h1, hz - h1) / e;
	float dist_cam = length(world_pos.xz - INV_VIEW_MATRIX[3].xz);
	// Fade the small ripples with distance (they would only shimmer).
	detail *= 0.12 * (1.0 - smoothstep(18.0, 60.0, dist_cam));
	vec3 n = normalize(vec3(-w.x * ripple_strength - detail.x, 1.0, -w.y * ripple_strength - detail.y));

	vec3 cam = INV_VIEW_MATRIX[3].xyz;
	vec3 to_cam = normalize(cam - world_pos);
	float fres = pow(1.0 - clamp(dot(n, to_cam), 0.0, 1.0), 3.0);
	float band = clamp(0.5 + w.z * 0.8, 0.0, 1.0);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, band);
	// Light shining through the thin tops of the waves: a clear green-blue.
	col += vec3(0.02, 0.10, 0.08) * smoothstep(0.25, 0.55, w.z) * (1.0 - fres);
	col *= 0.92 + 0.16 * fx_noise(wp * 0.08 + vec2(TIME * 0.02));
	col = mix(col, sky_color.rgb, clamp(fres * reflect_amount, 0.0, 0.85));
	if (far_amount > 0.0) {
		float dist = length(world_pos.xz - cam.xz);
		col = mix(col, far_color.rgb, smoothstep(12.0, 70.0, dist) * far_amount);
	}
	if (crest_amount > 0.0) {
		// Short soft white strokes on the tops of the bigger waves.
		vec2 q = wp * 0.55 - flow * TIME * 0.6;
		float breakup = 0.5 + 0.5 * sin(q.x * 1.3 + 2.0 * sin(q.y * 0.9 + q.x * 0.4));
		float crest = smoothstep(0.36, 0.48, w.z) * smoothstep(0.35, 0.9, breakup);
		crest *= smoothstep(0.3, 0.7, fx_noise(q * 1.7 + vec2(TIME * 0.3)));
		col = mix(col, vec3(0.94, 0.98, 1.0), crest * crest_amount);
	}

	vec3 glint = vec3(0.0);
	if (sparkle > 0.0) {
		vec2 g = wp * 2.2 - flow * TIME * 2.2;
		vec2 cell = floor(g);
		float h = fx_hash(cell);
		vec2 f = fract(g) - 0.5 - (vec2(fx_hash(cell + vec2(7.1)), fx_hash(cell + vec2(3.3))) - 0.5) * 0.6;
		float twinkle = sin(TIME * (2.0 + h * 3.0) + h * 40.0);
		float dot_shape = smoothstep(0.12, 0.0, length(f));
		glint = vec3(1.0, 0.92, 0.74) * step(0.86, h) * smoothstep(0.55, 1.0, twinkle) * dot_shape * sparkle;
	}

	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = gloss_roughness;
	SPECULAR = gloss_specular;
	EMISSION = glint * 2.0;
}
"""

const GROUND_SHADER: String = """
shader_type spatial;

// 0 grass, 1 earth road, 2 wet mud.
uniform int ground_mode = 0;
uniform vec4 color_a : source_color = vec4(0.25, 0.45, 0.16, 1.0);
uniform vec4 color_b : source_color = vec4(0.45, 0.62, 0.22, 1.0);
uniform vec4 color_c : source_color = vec4(0.66, 0.62, 0.32, 1.0);
uniform float detail = 0.0;
uniform vec3 lanes = vec3(-2.0, 0.0, 2.0);
// Rain: 0 dry .. 1 soaked (set_wet).
uniform float rain_wet = 0.0;

varying vec3 world_pos;

%s

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz;
	float broad = fx_noise(p * 0.05) * 0.65 + fx_noise(p * 0.13 + vec2(11.0)) * 0.35;
	vec3 col;
	float rough = 0.95;
	if (ground_mode == 0) {
		col = mix(color_a.rgb, color_b.rgb, smoothstep(0.25, 0.75, broad));
		float dry = smoothstep(0.6, 0.85, fx_noise(p * 0.08 + vec2(31.0)));
		col = mix(col, color_c.rgb, dry * 0.5);
		col *= 0.86 + 0.20 * fx_noise(p * vec2(0.45, 1.6));
		col *= 0.93 + 0.12 * fx_noise(p * 2.6 + vec2(5.0));
		if (detail > 0.5) {
			// Tiny wild flowers: yellow, white and pink dots.
			vec2 g = p * 1.6;
			vec2 cell = floor(g);
			float h = fx_hash(cell);
			vec2 f = fract(g) - 0.5 - (vec2(fx_hash(cell + vec2(5.3)), fx_hash(cell + vec2(1.7))) - 0.5) * 0.6;
			float petal = smoothstep(0.09, 0.05, length(f)) * step(0.9, h);
			vec3 flower = h > 0.97 ? vec3(0.95, 0.62, 0.72) : (h > 0.935 ? vec3(0.96, 0.95, 0.90) : vec3(0.98, 0.84, 0.22));
			col = mix(col, flower, petal);
		}
	} else if (ground_mode == 1) {
		col = mix(color_a.rgb, color_b.rgb, smoothstep(0.2, 0.8, broad));
		float d = min(min(abs(p.x - lanes.x), abs(p.x - lanes.y)), abs(p.x - lanes.z));
		float worn = smoothstep(0.9, 0.2, d + (fx_noise(p * vec2(0.8, 0.25)) - 0.5) * 0.5);
		col = mix(col, color_c.rgb, worn * 0.45);
		col *= 0.88 + 0.18 * fx_noise(p * vec2(1.8, 0.35));
		col *= 0.93 + 0.12 * fx_noise(p * 3.1 + vec2(2.0));
		if (detail > 0.5) {
			// Small pebbles, some darker, some lighter.
			vec2 g = p * 2.4;
			vec2 cell = floor(g);
			float h = fx_hash(cell);
			vec2 f = fract(g) - 0.5 - (vec2(fx_hash(cell + vec2(2.9)), fx_hash(cell + vec2(8.1))) - 0.5) * 0.6;
			float stone = smoothstep(0.1, 0.06, length(f * vec2(1.0, 1.4))) * step(0.82, h);
			col = mix(col, col * (h > 0.91 ? 1.25 : 0.7), stone);
		}
	} else {
		float wet = smoothstep(0.45, 0.7, broad);
		col = mix(color_b.rgb, color_a.rgb, wet);
		col *= 0.9 + 0.16 * fx_noise(p * vec2(0.6, 2.2));
		rough = mix(0.85, 0.18, wet);
	}
	float spec = ground_mode == 2 ? 0.5 : 0.25;
	if (rain_wet > 0.001) {
		if (ground_mode == 1) {
			// A wet earth road: darker, with shining puddles in the hollows.
			float puddle = smoothstep(0.56, 0.68, broad + fx_noise(p * 0.7) * 0.2) * smoothstep(0.3, 0.9, rain_wet);
			col *= mix(1.0, 0.62, rain_wet);
			col = mix(col, col * 0.55, puddle);
			rough = mix(mix(rough, 0.38, rain_wet), 0.03, puddle);
			spec = mix(spec, 0.7, max(rain_wet * 0.6, puddle));
		} else {
			col *= mix(1.0, 0.8, rain_wet);
			rough = mix(rough, 0.6, rain_wet);
		}
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = spec;
}
"""

const FLAP_SHADER: String = """
shader_type spatial;
render_mode cull_disabled;

uniform float body_half_width = 0.05;

%s

void vertex() {
	// INSTANCE_CUSTOM: x = beat speed, y = beat size, z = phase.
	float w = max(abs(VERTEX.x) - body_half_width, 0.0);
	float s = sin(TIME * INSTANCE_CUSTOM.x + INSTANCE_CUSTOM.z);
	VERTEX.y += w * s * INSTANCE_CUSTOM.y;
	VERTEX.x -= sign(VERTEX.x) * w * abs(s) * INSTANCE_CUSTOM.y * 0.35;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = fx_srgb_to_linear(COLOR.rgb);
	}
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
"""

static var _shaders: Dictionary = {}
static var _materials: Dictionary = {}
static var _materials_level: String = ""


# --- Which parts are on ---

static func is_nature() -> bool:
	return GameManager.is_nature_theme()


static func _flag(key: String) -> bool:
	return bool(GraphicsSettings.get_profile().get(key, false))


static func wind_enabled() -> bool:
	return is_nature() and _flag("wind")


static func fancy_water_enabled() -> bool:
	return is_nature() and _flag("fancy_water")


static func painted_enabled() -> bool:
	return is_nature() and _flag("painted")


static func fine_detail_enabled() -> bool:
	return is_nature() and _flag("fine_detail")


static func birds_enabled() -> bool:
	return is_nature() and _flag("birds")


static func butterfly_count() -> int:
	if not is_nature():
		return 0
	return int(GraphicsSettings.get_profile().get("butterflies", 0))


# --- Materials ---

## Materials are cached per graphics level, so a level change in Settings
## takes effect at the next run.
static func _cache() -> Dictionary:
	var level: String = GraphicsSettings.get_level()
	if level != _materials_level:
		_materials.clear()
		_materials_level = level
	return _materials


static func _get_shader(key: String, code: String) -> Shader:
	if _shaders.has(key):
		return _shaders[key]
	var shader := Shader.new()
	shader.code = code % NOISE_LIB
	_shaders[key] = shader
	return shader


## Material for one village prop kind, or null to keep the mesh's own plain
## material (Low, or the cyber theme).
static func get_prop_material(kind: String) -> Material:
	if PremiumMeshes.has_kind(kind):
		return null  # a real model with its own painted material
	var wind: bool = wind_enabled()
	var painted: bool = painted_enabled()
	if not wind and not painted:
		return null
	var params: Array = (KIND_WIND.get(kind, KitMeshes.WIND.get(kind, [])) as Array) if wind else []
	var soft: bool = kind.begins_with("kit_")
	var key: String = "prop_%s" % (kind if not params.is_empty() else ("kit_still" if soft else "still"))
	var cache: Dictionary = _cache()
	if cache.has(key):
		return cache[key]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("prop", PROP_SHADER)
	material.set_shader_parameter("painted", 1.0 if painted else 0.0)
	material.set_shader_parameter("kit_soft", 1.0 if soft else 0.0)
	if not params.is_empty():
		material.set_shader_parameter("sway_scale", params[0])
		material.set_shader_parameter("sway_max", params[1])
		material.set_shader_parameter("flutter", params[2])
		material.set_shader_parameter("flutter_height", params[3])
	cache[key] = material
	return material


## Rice tufts: strong sway (gusts roll across the field), no painting (the
## instance colours already vary).
static func get_rice_material() -> Material:
	if not wind_enabled():
		return null
	var cache: Dictionary = _cache()
	if cache.has("rice"):
		return cache["rice"]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("prop", PROP_SHADER)
	material.set_shader_parameter("painted", 0.0)
	material.set_shader_parameter("sway_scale", RICE_WIND[0])
	material.set_shader_parameter("sway_max", RICE_WIND[1])
	material.set_shader_parameter("flutter", RICE_WIND[2])
	material.set_shader_parameter("flutter_height", RICE_WIND[3])
	cache["rice"] = material
	return material


## Sky colour the water reflects (time of day). Golden by default.
const DEFAULT_WATER_SKY: Color = Color(0.98, 0.84, 0.66)
static var _water_sky: Color = DEFAULT_WATER_SKY


## Sets the sky colour reflected by every water material, now and later.
## Moves the ripples of the boat's water with the run (VehicleRig).
static func set_water_scroll(value: float) -> void:
	var cache: Dictionary = _cache()
	for key: String in ["water_canal", "water_haor"]:
		if cache.has(key):
			(cache[key] as ShaderMaterial).set_shader_parameter("scroll", value)


static func set_water_sky(color: Color) -> void:
	_water_sky = color
	var cache: Dictionary = _cache()
	for key in cache.keys():
		if String(key).begins_with("water_"):
			(cache[key] as ShaderMaterial).set_shader_parameter("sky_color", color)


## Water for "pond", "paddy" (flooded rice plot), "creek" (Sundarbans),
## "river" (the ghat) or "sea" (the beach).
static func get_water_material(kind: String) -> Material:
	if not fancy_water_enabled():
		return null
	var key: String = "water_%s" % kind
	var cache: Dictionary = _cache()
	if cache.has(key):
		return cache[key]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("water", WATER_SHADER)
	material.set_shader_parameter("sparkle", 1.0 if fine_detail_enabled() else 0.0)
	material.set_shader_parameter("sky_color", _water_sky)
	match kind:
		"pond":
			material.set_shader_parameter("deep_color", Color(0.10, 0.27, 0.24))
			material.set_shader_parameter("shallow_color", Color(0.22, 0.44, 0.36))
			material.set_shader_parameter("ripple_scale", 0.9)
			material.set_shader_parameter("ripple_speed", 0.7)
			material.set_shader_parameter("ripple_strength", 0.22)
		"paddy":
			material.set_shader_parameter("deep_color", Color(0.26, 0.38, 0.30))
			material.set_shader_parameter("shallow_color", Color(0.42, 0.56, 0.44))
			material.set_shader_parameter("ripple_scale", 1.4)
			material.set_shader_parameter("ripple_speed", 0.8)
			material.set_shader_parameter("ripple_strength", 0.18)
			material.set_shader_parameter("reflect_amount", 0.65)
		"river":
			material.set_shader_parameter("deep_color", Color(0.16, 0.34, 0.40))
			material.set_shader_parameter("shallow_color", Color(0.34, 0.54, 0.56))
			material.set_shader_parameter("flow", Vector2(0.0, 0.18))
			material.set_shader_parameter("ripple_speed", 0.9)
			material.set_shader_parameter("reflect_amount", 0.32)
		"sea":
			material.set_shader_parameter("deep_color", Color(0.08, 0.32, 0.46))
			material.set_shader_parameter("shallow_color", Color(0.24, 0.60, 0.66))
			material.set_shader_parameter("flow", Vector2(-0.22, 0.0))
			material.set_shader_parameter("ripple_scale", 0.7)
			material.set_shader_parameter("ripple_speed", 1.2)
			material.set_shader_parameter("ripple_strength", 0.3)
			material.set_shader_parameter("reflect_amount", 0.35)
			material.set_shader_parameter("crest_amount", 0.7)
			material.set_shader_parameter("far_color", Color(0.30, 0.58, 0.78))
			material.set_shader_parameter("far_amount", 0.5)
		"canal", "haor":
			# The adventure boat's water (WaterPlaces): green-brown canal
			# water in Barishal, clear blue-green haor water.
			if kind == "canal":
				material.set_shader_parameter("deep_color", Color(0.12, 0.26, 0.20))
				material.set_shader_parameter("shallow_color", Color(0.24, 0.40, 0.30))
			else:
				# Deep enough that the noon sun doesn't wash it out pale cyan.
				material.set_shader_parameter("deep_color", Color(0.02, 0.17, 0.25))
				material.set_shader_parameter("shallow_color", Color(0.07, 0.35, 0.40))
				material.set_shader_parameter("crest_amount", 0.45)
				material.set_shader_parameter("far_color", Color(0.20, 0.42, 0.56))
				material.set_shader_parameter("far_amount", 0.45)
			material.set_shader_parameter("ripple_scale", 0.8)
			material.set_shader_parameter("ripple_speed", 0.8)
			material.set_shader_parameter("ripple_strength", 0.22)
			material.set_shader_parameter("reflect_amount", 0.12)
			material.set_shader_parameter("gloss_roughness", 0.55)
			material.set_shader_parameter("gloss_specular", 0.2)
			material.set_shader_parameter("sparkle", 0.45 if fine_detail_enabled() else 0.0)
		"creek":
			material.set_shader_parameter("deep_color", Color(0.16, 0.24, 0.18))
			material.set_shader_parameter("shallow_color", Color(0.30, 0.40, 0.29))
			material.set_shader_parameter("flow", Vector2(0.0, 0.25))
			material.set_shader_parameter("ripple_speed", 1.1)
	cache[key] = material
	return material


static func get_grass_material() -> Material:
	if not painted_enabled():
		return null
	var cache: Dictionary = _cache()
	if cache.has("grass"):
		return cache["grass"]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("ground", GROUND_SHADER)
	material.set_shader_parameter("ground_mode", 0)
	material.set_shader_parameter("color_a", Color(0.27, 0.48, 0.15))
	material.set_shader_parameter("color_b", Color(0.48, 0.66, 0.22))
	material.set_shader_parameter("color_c", Color(0.70, 0.64, 0.30))
	material.set_shader_parameter("detail", 1.0 if fine_detail_enabled() else 0.0)
	cache["grass"] = material
	return material


## Ground beside the road for a Letters place (ScenePlace): sand at the
## beach, trodden earth and dry grass at the fair. null keeps the grass.
## Low gets a plain colour, Medium/High the painted ground.
const PLACE_GROUND: Dictionary = {
	"beach": [Color(0.78, 0.66, 0.46), Color(0.86, 0.75, 0.55), Color(0.72, 0.60, 0.42)],
	"fair": [Color(0.56, 0.47, 0.30), Color(0.47, 0.54, 0.26), Color(0.66, 0.56, 0.38)],
	"tea": [Color(0.22, 0.42, 0.14), Color(0.36, 0.56, 0.18), Color(0.50, 0.50, 0.26)],
	"guava": [Color(0.30, 0.48, 0.16), Color(0.42, 0.58, 0.20), Color(0.46, 0.40, 0.24)],
}


static func get_place_ground_material(place: String) -> Material:
	if not PLACE_GROUND.has(place):
		return null
	var colors: Array = PLACE_GROUND[place]
	var cache: Dictionary = _cache()
	var key: String = "ground_%s" % place
	if cache.has(key):
		return cache[key]
	var material: Material
	if painted_enabled():
		var shader_material := ShaderMaterial.new()
		shader_material.shader = _get_shader("ground", GROUND_SHADER)
		shader_material.set_shader_parameter("ground_mode", 0)
		shader_material.set_shader_parameter("color_a", colors[0])
		shader_material.set_shader_parameter("color_b", colors[1])
		shader_material.set_shader_parameter("color_c", colors[2])
		# Wild flowers only where there is grass.
		shader_material.set_shader_parameter("detail", 1.0 if fine_detail_enabled() and place != "beach" else 0.0)
		material = shader_material
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = (colors[0] as Color).lerp(colors[2], 0.5).darkened(0.15)
		plain.roughness = 1.0
		material = plain
	cache[key] = material
	return material


static func get_road_material() -> Material:
	if not painted_enabled():
		return null
	var cache: Dictionary = _cache()
	if cache.has("road"):
		return cache["road"]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("ground", GROUND_SHADER)
	material.set_shader_parameter("ground_mode", 1)
	material.set_shader_parameter("color_a", Color(0.56, 0.41, 0.27))
	material.set_shader_parameter("color_b", Color(0.70, 0.55, 0.37))
	material.set_shader_parameter("color_c", Color(0.82, 0.70, 0.52))
	material.set_shader_parameter("detail", 1.0 if fine_detail_enabled() else 0.0)
	var lanes: Array[float] = GameManager.LANE_POSITIONS
	material.set_shader_parameter("lanes", Vector3(lanes[0], lanes[1], lanes[2]))
	cache["road"] = material
	return material


## Rain on the ground and the earth road: 0 dry, 1 soaked.
static func set_wet(value: float) -> void:
	if not _shaders.has("ground"):
		return
	var ground: Shader = _shaders["ground"]
	for material: Variant in _materials.values():
		var sm := material as ShaderMaterial
		if sm != null and sm.shader == ground:
			sm.set_shader_parameter("rain_wet", value)


static func get_mud_material() -> Material:
	if not painted_enabled():
		return null
	var cache: Dictionary = _cache()
	if cache.has("mud"):
		return cache["mud"]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("ground", GROUND_SHADER)
	material.set_shader_parameter("ground_mode", 2)
	material.set_shader_parameter("color_a", Color(0.22, 0.19, 0.15))
	material.set_shader_parameter("color_b", Color(0.36, 0.30, 0.22))
	cache["mud"] = material
	return material


## Wing beat material. Vertices further than body_half_width from the
## centre line are wing and move.
static func get_flap_material(body_half_width: float = 0.05) -> Material:
	var key: String = "flap_%.3f" % body_half_width
	var cache: Dictionary = _cache()
	if cache.has(key):
		return cache[key]
	var material := ShaderMaterial.new()
	material.shader = _get_shader("flap", FLAP_SHADER)
	material.set_shader_parameter("body_half_width", body_half_width)
	cache[key] = material
	return material


# --- Warmup ---

## One small object per new material, for ShaderWarmup to draw once before
## play. Props and the flap shader are drawn as MultiMeshes, like in the game.
static func build_warmup_nodes() -> Array[Node3D]:
	var nodes: Array[Node3D] = []
	if not is_nature():
		return nodes
	var quad := QuadMesh.new()
	quad.size = Vector2(0.6, 0.6)

	var prop_materials: Array[Material] = [get_prop_material("mango"), get_rice_material()]
	for material in prop_materials:
		if material != null:
			nodes.append(_warmup_multimesh(quad, material, false))
	# The country boat is a plain mesh with the props shader.
	for material in [get_water_material("pond"), get_grass_material(), get_prop_material("boat")]:
		if material != null:
			var mesh_instance := MeshInstance3D.new()
			mesh_instance.mesh = quad
			mesh_instance.material_override = material
			nodes.append(mesh_instance)
	if birds_enabled() or butterfly_count() > 0:
		nodes.append(_warmup_multimesh(quad, get_flap_material(), true))
	return nodes


static func _warmup_multimesh(mesh: Mesh, material: Material, custom: bool) -> MultiMeshInstance3D:
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.use_custom_data = custom
	multimesh.mesh = mesh
	multimesh.instance_count = 1
	multimesh.set_instance_transform(0, Transform3D.IDENTITY)
	multimesh.set_instance_color(0, Color.WHITE)
	if custom:
		multimesh.set_instance_custom_data(0, Color(10.0, 0.5, 0.0, 0.0))
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = multimesh
	instance.material_override = material
	return instance
