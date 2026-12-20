extends RefCounted
## ExtremeSky — real photographed skies (HDRI panoramas) for Extreme runs.
##
## Poly Haven "Pure Sky" HDRIs, under their own download names (for example
## kloofendal_48d_partly_cloudy_puresky_2k.exr). The 1K files ship in
## assets/premium/sky/hdri/; bigger 2K and 4K ones go in
## assets/premium/sky/hdri_local/ on a PC (see its README.txt). A PC on High
## uses 4K, Medium 2K, Low 1K; phones and the browser always 1K. With no
## files the procedural sky stays, so the game never depends on them.
##
## The sky shader blends two skies for the time of day (noon to sunset to
## night) and a third, overcast one for rain, storm and fog. It only paints
## the background: the light on the world still comes from the sun and the
## ambient colour that EnvironmentEffects sets, so phones need no radiance
## maps. The panorama is turned so its own sun sits where the game's sun is.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const DIR := "res://assets/premium/sky/hdri/"
## Big 2K/4K files the player copies in on a PC. Git ignores this folder (the
## files are 20-75 MB) and the phone and web exports leave it out.
const LOCAL_DIR := "res://assets/premium/sky/hdri_local/"

## The five skies and, for each, the Poly Haven names it accepts (first found
## wins).
const SLOTS := {
	"day": {"names": ["kloofendal_48d_partly_cloudy_puresky", "qwantani_noon_puresky"]},
	"sunset": {"names": ["qwantani_sunset_puresky"]},
	"dusk": {"names": ["qwantani_dusk_1_puresky"]},
	"night": {"names": ["qwantani_night_puresky"]},
	"overcast": {"names": ["kloofendal_overcast_puresky"]},
}

## How bright each photo is drawn. Poly Haven evens out the exposure of
## every photo (its night sky is as bright as its noon one), so each gets
## its own scale: picked from the upper half's average brightness so the day
## reads about 0.55, sunset 0.45, dusk 0.4, overcast 0.5 and night 0.06,
## then checked against screenshots.
const ENERGY := {
	"kloofendal_48d_partly_cloudy_puresky": 1.15,
	"qwantani_noon_puresky": 1.15,
	"qwantani_sunset_puresky": 0.53,
	"qwantani_dusk_1_puresky": 0.36,
	"qwantani_night_puresky": 0.12,
	"kloofendal_overcast_puresky": 0.41,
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
	vec3 col;
	if (cloudy > 0.995) {
		// A full storm: only the overcast photo is seen (one texture read).
		col = textureLod(sky_o, vec2(uv.x + yaw_o, uv.y), 0.0).rgb * energy_o;
	} else {
		col = textureLod(sky_a, vec2(uv.x + yaw_a, uv.y), 0.0).rgb * energy_a;
		if (blend > 0.001) {
			col = mix(col, textureLod(sky_b, vec2(uv.x + yaw_b, uv.y), 0.0).rgb * energy_b, blend);
		}
		if (cloudy > 0.001) {
			col = mix(col, textureLod(sky_o, vec2(uv.x + yaw_o, uv.y), 0.0).rgb * energy_o, cloudy);
		}
	}
	COLOR = col * brightness;
}
"""

static var _textures: Dictionary = {}   # path -> Texture2D
static var _yaws: Dictionary = {}       # path -> float (turns, 0..1)
static var _material: ShaderMaterial
static var _cloudy: float = 0.0
static var _sent: Dictionary = {}
## Tests can set this to pretend a graphics level.
static var level_override: String = ""
## Tests (before/after pictures): true keeps the procedural sky.
static var disabled: bool = OS.get_environment("EXTREME_NO_HDRI") == "1"


## The panorama file for a slot at the current graphics level, or "".
static func path_for(slot: String) -> String:
	var spec: Dictionary = SLOTS.get(slot, {})
	var level := level_override if not level_override.is_empty() else GraphicsSettings.get_level()
	for base: String in spec.get("names", []):
		var path := file_for(base, level)
		if not path.is_empty():
			return path
	return ""


## One photo's file for a graphics level. A PC on High takes 4K, on Medium
## 2K, on Low 1K; a phone or the browser always takes 1K. Each falls back to
## the next smaller size, then to a bigger one.
static func file_for(base: String, level: String, small_device: bool = _small_device()) -> String:
	var sizes: Array
	if small_device or level == "low":
		sizes = ["1k", "2k"]
	elif level == "medium":
		sizes = ["2k", "1k"]
	else:
		sizes = ["4k", "2k", "1k"]
	for size: String in sizes:
		for dir: String in [LOCAL_DIR, DIR]:
			for ext: String in ["exr", "hdr"]:
				var path := "%s%s_%s.%s" % [dir, base, size, ext]
				if ResourceLoader.exists(path):
					return path
	return ""


static func _small_device() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web")


## The drawing scale for a panorama file.
static func energy_of(path: String) -> float:
	for base: String in ENERGY:
		if path.get_file().begins_with(base):
			return float(ENERGY[base])
	return 1.0


## True when the slot has a file.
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
	if env == null or env.sky == null or disabled:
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
		_sent.clear()
		var shader := Shader.new()
		shader.code = SHADER
		_material = ShaderMaterial.new()
		_material.shader = shader
	_cloudy = move_toward(_cloudy, clampf(weather, 0.0, 1.0) if tex_o != null else 0.0, 0.02)
	_param("sky_a", tex_a)
	_param("sky_b", tex_b)
	_param("sky_o", tex_o if tex_o != null else tex_a)
	_param("blend", clampf(mix, 0.0, 1.0) if path_a != path_b else 0.0)
	_param("cloudy", _cloudy)
	_param("energy_a", energy_of(path_a))
	_param("energy_b", energy_of(path_b))
	_param("energy_o", energy_of(path_o))
	_param("yaw_a", _yaw_for(path_a, tex_a, sun_from))
	_param("yaw_b", _yaw_for(path_b, tex_b, sun_from))
	if tex_o != null:
		_param("yaw_o", _yaw_for(path_o, tex_o, sun_from))
	_param("brightness", 1.0 - 0.6 * clampf(dark, 0.0, 1.0))
	# The sky's reflection map is drawn again every time the sky changes; on
	# phones and Low a small one is plenty (the world takes its ambient light
	# from a colour, not from the sky).
	var small := _small_device() or (level_override if not level_override.is_empty() else GraphicsSettings.get_level()) == "low"
	var radiance := Sky.RADIANCE_SIZE_32 if small else Sky.RADIANCE_SIZE_128
	if env.sky.radiance_size != radiance:
		env.sky.radiance_size = radiance
	if env.sky.sky_material != _material:
		env.sky.sky_material = _material
	return true


## Sets a sky shader value only when it really changed (by more than a
## step too small to see): every change makes Godot draw the sky's
## reflection map again, and this runs every frame.
static func _param(param: String, value: Variant) -> void:
	if _sent.has(param):
		var old: Variant = _sent[param]
		if value is float and old is float:
			if absf(float(value) - float(old)) < 0.004:
				return
		elif value == old:
			return
	_sent[param] = value
	_material.set_shader_parameter(param, value)


## Back to the procedural sky (a theme without files, or tests).
static func reset() -> void:
	_cloudy = 0.0
