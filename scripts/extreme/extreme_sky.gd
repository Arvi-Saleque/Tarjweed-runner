extends RefCounted
## ExtremeSky — real photographed skies (HDRI panoramas) for Extreme runs.
##
## Drop Poly Haven "Pure Sky" HDRIs into assets/premium/sky/hdri/ with their
## own download names (for example kloofendal_48d_partly_cloudy_puresky_2k.hdr)
## and Extreme picks them up; with no files the procedural sky stays, so the
## game never depends on them. Low graphics uses the 1K files, Medium and High
## the 2K ones (each falls back to the other size when only one is there).
##
## The sky shader blends two skies for the time of day (noon to sunset to
## night) and a third, overcast one for rain, storm and fog. It only paints
## the background: the light on the world still comes from the sun and the
## ambient colour that EnvironmentEffects sets, so phones need no radiance
## maps. The panorama is turned so its own sun sits where the game's sun is.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const DIR := "res://assets/premium/sky/hdri/"

## The five skies and, for each, the Poly Haven names it accepts (first found
## wins) and how bright it is drawn (night skies are photographed very dark).
const SLOTS := {
	"day": {"names": ["kloofendal_48d_partly_cloudy_puresky", "qwantani_noon_puresky"], "energy": 1.15},
	"sunset": {"names": ["qwantani_sunset_puresky"], "energy": 1.0},
	"dusk": {"names": ["qwantani_dusk_1_puresky"], "energy": 1.2},
	"night": {"names": ["qwantani_night_puresky"], "energy": 2.5},
	"overcast": {"names": ["kloofendal_overcast_puresky"], "energy": 1.0},
}

## EnvironmentEffects' time presets → the sky that suits each.
const PRESET_SLOT := {
	"morning": "dusk", "winter_dawn": "dusk",
	"noon": "day", "spring_day": "day", "autumn_day": "day", "winter_day": "day",
	"monsoon_day": "overcast",
	"evening": "sunset", "iftar": "sunset",
	"night": "night", "eid_night": "night",
}

const SHADER := """
shader_type sky;
uniform sampler2D sky_a : filter_linear, repeat_enable;
uniform sampler2D sky_b : filter_linear, repeat_enable;
uniform sampler2D sky_o : filter_linear, repeat_enable;
uniform float blend = 0.0;
uniform float cloudy = 0.0;
uniform float energy_a = 1.0;
uniform float energy_b = 1.0;
uniform float energy_o = 1.0;
uniform float yaw_a = 0.0;
uniform float yaw_b = 0.0;
uniform float yaw_o = 0.0;
uniform float brightness = 1.0;

void sky() {
	// SKY_COORDS: the panorama's own coordinates for this view direction.
	vec2 uv = SKY_COORDS;
	vec3 col = textureLod(sky_a, vec2(uv.x + yaw_a, uv.y), 0.0).rgb * energy_a;
	if (blend > 0.001) {
		col = mix(col, textureLod(sky_b, vec2(uv.x + yaw_b, uv.y), 0.0).rgb * energy_b, blend);
	}
	if (cloudy > 0.001) {
		col = mix(col, textureLod(sky_o, vec2(uv.x + yaw_o, uv.y), 0.0).rgb * energy_o, cloudy);
	}
	COLOR = col * brightness;
}
"""

static var _textures: Dictionary = {}   # path -> Texture2D
static var _yaws: Dictionary = {}       # path -> float (turns, 0..1)
static var _material: ShaderMaterial
static var _cloudy: float = 0.0
## Tests can set this to pretend a graphics level.
static var level_override: String = ""


## The panorama file for a slot at the current graphics level, or "".
static func path_for(slot: String) -> String:
	var spec: Dictionary = SLOTS.get(slot, {})
	var level := level_override if not level_override.is_empty() else GraphicsSettings.get_level()
	var sizes: Array = ["1k", "2k"] if level == "low" else ["2k", "1k"]
	for base: String in spec.get("names", []):
		for size: String in sizes:
			for ext: String in ["hdr", "exr"]:
				var path := "%s%s_%s.%s" % [DIR, base, size, ext]
				if ResourceLoader.exists(path):
					return path
	return ""


## True when every slot this run can need has a file.
static func has_slot(slot: String) -> bool:
	return not path_for(slot).is_empty()


## Starts loading the skies in the background, so the first sunset does not
## stall the run. Call when a run starts.
static func warm() -> void:
	for slot: String in SLOTS:
		var path := path_for(slot)
		if path.is_empty() or _textures.has(path):
			continue
		ResourceLoader.load_threaded_request(path, "Texture2D")


static func _texture(path: String) -> Texture2D:
	if _textures.has(path):
		return _textures[path]
	var status := ResourceLoader.load_threaded_get_status(path)
	var tex: Texture2D = null
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		tex = ResourceLoader.load_threaded_get(path) as Texture2D
	elif status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return null   # Still loading: the procedural sky stays meanwhile.
	else:
		tex = load(path) as Texture2D
	if tex != null:
		_textures[path] = tex
	return tex


## Turns (0..1) that put the panorama's brightest spot (its sun) at the
## azimuth of `sun_from`. 0 when the image cannot be read.
static func _yaw_for(path: String, tex: Texture2D, sun_from: Vector3) -> float:
	var own := 0.0
	if _yaws.has(path):
		own = _yaws[path]
	else:
		var img := tex.get_image()
		if img != null and not img.is_empty():
			if img.is_compressed():
				img.decompress()
			if not img.is_compressed():
				img.resize(128, 64, Image.INTERPOLATE_BILINEAR)
				var best := -1.0
				for y in 32:   # the upper half: the sky
					for x in 128:
						var c := img.get_pixel(x, y)
						var lum := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
						if lum > best:
							best = lum
							own = (float(x) + 0.5) / 128.0
		_yaws[path] = own
	if sun_from.length() < 0.001:
		return 0.0
	# The shader's u for a direction d is atan(d.x, -d.z)/TAU + 0.5 + yaw.
	var want := atan2(sun_from.x, -sun_from.z) / TAU + 0.5
	return fposmod(own - want, 1.0)


## Paints `env`'s sky for a mix of two time presets. `weather`: 0 clear ..
## 1 overcast; `dark`: Extreme's dark night (0..1). Returns false (and
## changes nothing) when the files are missing, so the caller keeps its
## procedural sky.
static func apply(env: Environment, from_time: String, to_time: String, mix: float, weather: float, dark: float, sun_from: Vector3) -> bool:
	if env == null or env.sky == null:
		return false
	var slot_a: String = PRESET_SLOT.get(from_time, "day")
	var slot_b: String = PRESET_SLOT.get(to_time, slot_a)
	# Fully one side of the mix: only that sky is needed.
	if mix <= 0.001:
		slot_b = slot_a
	elif mix >= 0.999:
		slot_a = slot_b
	var path_a := path_for(slot_a)
	var path_b := path_for(slot_b)
	if path_a.is_empty() or path_b.is_empty():
		return false
	var tex_a := _texture(path_a)
	var tex_b := _texture(path_b)
	if tex_a == null or tex_b == null:
		return false
	var path_o := path_for("overcast")
	var tex_o: Texture2D = _texture(path_o) if not path_o.is_empty() else null
	if _material == null:
		var shader := Shader.new()
		shader.code = SHADER
		_material = ShaderMaterial.new()
		_material.shader = shader
	_cloudy = move_toward(_cloudy, clampf(weather, 0.0, 1.0) if tex_o != null else 0.0, 0.02)
	_material.set_shader_parameter("sky_a", tex_a)
	_material.set_shader_parameter("sky_b", tex_b)
	_material.set_shader_parameter("sky_o", tex_o if tex_o != null else tex_a)
	_material.set_shader_parameter("blend", clampf(mix, 0.0, 1.0) if path_a != path_b else 0.0)
	_material.set_shader_parameter("cloudy", _cloudy)
	_material.set_shader_parameter("energy_a", float(SLOTS[slot_a]["energy"]))
	_material.set_shader_parameter("energy_b", float(SLOTS[slot_b]["energy"]))
	_material.set_shader_parameter("energy_o", float(SLOTS["overcast"]["energy"]))
	_material.set_shader_parameter("yaw_a", _yaw_for(path_a, tex_a, sun_from))
	_material.set_shader_parameter("yaw_b", _yaw_for(path_b, tex_b, sun_from))
	if tex_o != null:
		_material.set_shader_parameter("yaw_o", _yaw_for(path_o, tex_o, sun_from))
	_material.set_shader_parameter("brightness", 1.0 - 0.6 * clampf(dark, 0.0, 1.0))
	if env.sky.sky_material != _material:
		env.sky.sky_material = _material
	return true


## Back to the procedural sky (a theme without files, or tests).
static func reset() -> void:
	_cloudy = 0.0
