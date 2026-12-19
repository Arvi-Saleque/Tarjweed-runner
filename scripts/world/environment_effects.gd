extends Node3D
## EnvironmentEffects — Dynamic environment adjustments based on gameplay speed.
## Smoothly ramps fog density and glow intensity as the player accelerates.

const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const SkyCloudsScript = preload("res://scripts/world/sky_clouds.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const WildlifeMotionScript = preload("res://scripts/world/wildlife_motion.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const NightLifeScript = preload("res://scripts/world/night_life.gd")
const DoelCompanionScript = preload("res://scripts/world/doel_companion.gd")
const ExtremeSkyScript = preload("res://scripts/extreme/extreme_sky.gd")

## Golden hour (nature theme): the sun comes from the right and a little
## behind the runner, about 30 degrees up, so shadows fall long across the
## road. The sky is a warm procedural one on every graphics level.
const GOLDEN_SUN_FROM: Vector3 = Vector3(0.80, 0.50, 0.33)
const GOLDEN_SKY_TOP: Color = Color(0.27, 0.47, 0.78)
const GOLDEN_SKY_HORIZON: Color = Color(0.99, 0.80, 0.60)
const GOLDEN_GROUND_BOTTOM: Color = Color(0.30, 0.32, 0.22)

## The 4K HDR sky is heavy (about 70 MB on disk, large in GPU memory). game.tscn
## ships a light procedural sky tuned to the same colours; on High the panorama
## is swapped back in where it exists. The Android export leaves it out, so
## phones always use the procedural sky.
const HDR_SKY_PANORAMA_PATH: String = "res://assets/Environment/Sky/qwantani_noon_puresky_4k.exr"

var _environment: Environment
var _sun_light: DirectionalLight3D
var _road_fill_light: OmniLight3D
var _rim_light: OmniLight3D
var _cyber_particles: CPUParticles3D
var _cyber_streaks: CPUParticles3D
var _theme_id: String = "nature"
var _atmosphere: Dictionary = {}
var _ambient_motion: Dictionary = {}
var _base_fog_density: float = 0.003
var _max_fog_density: float = 0.007
var _base_glow_intensity: float = 0.4
var _max_glow_intensity: float = 0.7
var _target_fog: float = 0.003
# Weather (set by Weather in letter runs): a grey sky in rain or a storm,
# a little more mist, and a soft lightning flash. 0 = clear.
var _weather_dim_target: float = 0.0
var _weather_dim: float = 0.0
var _weather_fog_scale: float = 1.0
var _weather_flash: float = 0.0
var _weather_captured: bool = false
var _weather_base_brightness: float = 1.0
var _weather_base_saturation: float = 1.0
var _weather_base_sun: float = 1.0
var _weather_base_fog_color: Color = Color.WHITE
var _weather_base_shadow: float = 1.0
## Rain and storm haze: a soft blue-grey.
const WEATHER_FOG_COLOR := Color(0.66, 0.71, 0.76)
var _target_glow: float = 0.4
var _light_pulse_time: float = 0.0
var _is_game_over: bool = false
var _graphics: Dictionary = {}
static var _procedural_sky_material: Material = null
static var _original_sky: Sky = null
static var _golden_sky: Sky = null
static var _time_skies: Dictionary = {}

## Time of day for Letters runs (ScenePlace): each stage has its own light.
## "afternoon" is the golden hour above and needs no preset. Values replace
## the theme's atmosphere; sky colours build a sky of their own.
## Play-tests found the levels a little too bright (white sand, water and
## sky glare on a phone): every look is drawn about 7% darker.
const EXPOSURE_SCALE: float = 0.93

const TIME_PRESETS: Dictionary = {
	"morning": {
		# Benchmark look (stage 1, the paddy-field village): a clear deep
		# blue sky, a warm low sun, soft blue-tinted shadows and only a thin
		# morning haze far away, so the village reads crisp and bright.
		"sun_from": Vector3(-0.72, 0.52, 0.46),
		"sky_top": Color(0.24, 0.53, 0.93),
		"sky_horizon": Color(0.90, 0.87, 0.80),
		"ground_bottom": Color(0.30, 0.34, 0.24),
		"sun_color": Color(1.0, 0.91, 0.76),
		"sun_energy": 1.26,
		"ambient_color": Color(0.74, 0.82, 1.0),
		"ambient_energy": 0.84,
		"ambient_from_color": true,
		"fog_color": Color(0.88, 0.91, 0.94),
		"fog_density_base": 0.0026,
		"fog_density_max": 0.0055,
		"exposure": 0.88,
		"adjustment_saturation": 1.26,
		"adjustment_contrast": 1.12,
		"shadow_opacity": 0.78,
		"cloud_tint": Color(1.0, 1.0, 1.0),
	},
	"noon": {
		"sun_from": Vector3(0.30, 0.90, 0.30),
		"sky_top": Color(0.20, 0.47, 0.88),
		"sky_horizon": Color(0.72, 0.86, 0.97),
		"ground_bottom": Color(0.30, 0.34, 0.24),
		"sun_color": Color(1.0, 0.98, 0.92),
		"sun_energy": 1.45,
		"ambient_color": Color(0.88, 0.90, 0.95),
		"ambient_energy": 0.85,
		"fog_color": Color(0.80, 0.88, 0.96),
		"fog_density_base": 0.0028,
		"fog_density_max": 0.006,
		"exposure": 0.98,
		"adjustment_saturation": 1.16,
		"cloud_tint": Color(1.0, 1.05, 1.08),
	},
	"evening": {
		"sun_from": Vector3(0.88, 0.17, 0.44),
		"sky_top": Color(0.20, 0.24, 0.50),
		"sky_horizon": Color(0.98, 0.56, 0.38),
		"ground_bottom": Color(0.20, 0.18, 0.18),
		"sun_color": Color(1.0, 0.60, 0.38),
		"sun_energy": 1.15,
		"ambient_color": Color(0.78, 0.66, 0.70),
		"ambient_energy": 0.80,
		"ambient_from_color": true,
		"fog_color": Color(0.88, 0.58, 0.48),
		"fog_density_base": 0.0045,
		"fog_density_max": 0.008,
		"exposure": 1.04,
		"adjustment_saturation": 1.22,
		"cloud_tint": Color(1.0, 0.70, 0.64),
		"fireflies": true,
	},
	"night": {
		"sun_from": Vector3(-0.45, 0.62, 0.55),
		"sky_top": Color(0.03, 0.05, 0.15),
		"sky_horizon": Color(0.13, 0.17, 0.34),
		"ground_bottom": Color(0.05, 0.06, 0.08),
		"sun_color": Color(0.62, 0.72, 1.0),
		"sun_energy": 0.55,
		"ambient_color": Color(0.50, 0.56, 0.80),
		"ambient_energy": 0.95,
		"ambient_from_color": true,
		"fog_color": Color(0.12, 0.15, 0.28),
		"fog_density_base": 0.0055,
		"fog_density_max": 0.009,
		"exposure": 1.12,
		"adjustment_saturation": 1.10,
		"cloud_tint": Color(0.22, 0.25, 0.40),
		"fireflies": true,
		"stars": true,
	},
}

## Extreme's seasonal and festival themes (ExtremeMaps.theme_sky picks
## them; the letters game never does).
const THEME_PRESETS: Dictionary = {
	"spring_day": {
		# Warm, clear and a little hazy: bright greens, a pink-gold horizon.
		"sun_from": Vector3(-0.5, 0.62, 0.5),
		"sky_top": Color(0.26, 0.55, 0.9),
		"sky_horizon": Color(0.98, 0.84, 0.76),
		"ground_bottom": Color(0.3, 0.36, 0.22),
		"sun_color": Color(1.0, 0.9, 0.74),
		"sun_energy": 1.35,
		"ambient_color": Color(0.9, 0.84, 0.86),
		"ambient_energy": 0.86,
		"fog_color": Color(0.96, 0.86, 0.82),
		"fog_density_base": 0.003,
		"fog_density_max": 0.006,
		"exposure": 0.96,
		"adjustment_saturation": 1.3,
		"cloud_tint": Color(1.0, 0.96, 0.95),
	},
	"autumn_day": {
		# Sharat: the clearest, deepest blue of the year and white clouds.
		"sun_from": Vector3(0.35, 0.8, 0.4),
		"sky_top": Color(0.1, 0.38, 0.92),
		"sky_horizon": Color(0.62, 0.82, 1.0),
		"ground_bottom": Color(0.3, 0.36, 0.24),
		"sun_color": Color(1.0, 0.98, 0.9),
		"sun_energy": 1.5,
		"ambient_color": Color(0.84, 0.9, 1.0),
		"ambient_energy": 0.86,
		"fog_color": Color(0.78, 0.88, 1.0),
		"fog_density_base": 0.0018,
		"fog_density_max": 0.005,
		"exposure": 0.98,
		"adjustment_saturation": 1.24,
		"cloud_tint": Color(1.05, 1.06, 1.1),
	},
	"winter_dawn": {
		# A pale, cold, foggy winter morning.
		"sun_from": Vector3(-0.8, 0.3, 0.5),
		"sky_top": Color(0.56, 0.66, 0.8),
		"sky_horizon": Color(0.9, 0.9, 0.9),
		"ground_bottom": Color(0.36, 0.38, 0.36),
		"sun_color": Color(1.0, 0.9, 0.8),
		"sun_energy": 0.9,
		"ambient_color": Color(0.82, 0.86, 0.94),
		"ambient_energy": 0.95,
		"fog_color": Color(0.9, 0.91, 0.93),
		"fog_density_base": 0.006,
		"fog_density_max": 0.011,
		"exposure": 0.96,
		"adjustment_saturation": 0.9,
		"shadow_opacity": 0.5,
		"cloud_tint": Color(1.0, 1.0, 1.02),
	},
	"winter_day": {
		"sun_from": Vector3(-0.4, 0.55, 0.6),
		"sky_top": Color(0.36, 0.56, 0.86),
		"sky_horizon": Color(0.86, 0.88, 0.9),
		"ground_bottom": Color(0.34, 0.36, 0.3),
		"sun_color": Color(1.0, 0.95, 0.86),
		"sun_energy": 1.2,
		"ambient_color": Color(0.84, 0.88, 0.96),
		"ambient_energy": 0.88,
		"fog_color": Color(0.88, 0.9, 0.93),
		"fog_density_base": 0.0045,
		"fog_density_max": 0.009,
		"exposure": 0.96,
		"adjustment_saturation": 1.0,
		"shadow_opacity": 0.65,
		"cloud_tint": Color(1.0, 1.0, 1.02),
	},
	"monsoon_day": {
		# Borsha: heavy grey-blue cloud, deep greens, soft light.
		"sun_from": Vector3(0.2, 0.85, 0.4),
		"sky_top": Color(0.2, 0.25, 0.33),
		"sky_horizon": Color(0.42, 0.47, 0.52),
		"ground_bottom": Color(0.22, 0.28, 0.22),
		"sun_color": Color(0.86, 0.9, 0.96),
		"sun_energy": 0.6,
		"ambient_color": Color(0.6, 0.66, 0.74),
		"ambient_energy": 0.8,
		"fog_color": Color(0.38, 0.43, 0.48),
		"fog_density_base": 0.0045,
		"fog_density_max": 0.009,
		"exposure": 0.9,
		"adjustment_saturation": 1.08,
		"shadow_opacity": 0.45,
		"cloud_tint": Color(0.55, 0.58, 0.64),
	},
	"iftar": {
		# Just after sunset: a violet-blue sky, an orange glow low in the west.
		"sun_from": Vector3(0.9, 0.08, 0.42),
		"sky_top": Color(0.14, 0.16, 0.42),
		"sky_horizon": Color(0.96, 0.5, 0.34),
		"ground_bottom": Color(0.14, 0.12, 0.16),
		"sun_color": Color(1.0, 0.56, 0.4),
		"sun_energy": 0.8,
		"ambient_color": Color(0.66, 0.56, 0.74),
		"ambient_energy": 0.85,
		"fog_color": Color(0.6, 0.42, 0.52),
		"fog_density_base": 0.004,
		"fog_density_max": 0.008,
		"exposure": 1.06,
		"adjustment_saturation": 1.2,
		"cloud_tint": Color(0.86, 0.6, 0.7),
		"stars": true,
	},
	"eid_night": {
		# A clear festival night: deep blue, a little brighter than a plain
		# night so the fireworks and the moon read.
		"sun_from": Vector3(-0.4, 0.6, 0.6),
		"sky_top": Color(0.04, 0.06, 0.2),
		"sky_horizon": Color(0.2, 0.2, 0.42),
		"ground_bottom": Color(0.06, 0.06, 0.1),
		"sun_color": Color(0.7, 0.76, 1.0),
		"sun_energy": 0.6,
		"ambient_color": Color(0.56, 0.58, 0.84),
		"ambient_energy": 1.0,
		"fog_color": Color(0.14, 0.15, 0.3),
		"fog_density_base": 0.004,
		"fog_density_max": 0.008,
		"exposure": 1.14,
		"adjustment_saturation": 1.16,
		"cloud_tint": Color(0.26, 0.28, 0.46),
		"stars": true,
	},
}


func _ready() -> void:
	add_to_group("environment_effects")
	_graphics = GraphicsSettings.get_profile()
	GraphicsSettings.apply_rendering(get_viewport())
	var world_env: WorldEnvironment = get_parent().get_node_or_null("WorldEnvironment")
	_sun_light = get_parent().get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	_theme_id = GameManager.current_visual_theme
	var theme_profile: Dictionary = ThemeRegistryScript.get_profile(_theme_id)
	_atmosphere = theme_profile.get("atmosphere", {})
	_ambient_motion = theme_profile.get("ambient_motion", {})
	if world_env and world_env.environment:
		_environment = world_env.environment
		_restore_original_environment()
		_apply_theme_environment()
		_target_fog = _base_fog_density
		_target_glow = _base_glow_intensity
		_create_theme_lights()
		_create_theme_particles()
		_create_theme_clouds()

	if GameManager.is_listen_mode():
		var doel := Node3D.new()
		doel.name = "DoelCompanion"
		doel.set_script(DoelCompanionScript)
		add_child(doel)

	GameManager.speed_changed.connect(_on_speed_changed)
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over_triggered.connect(_on_game_over)


func _process(delta: float) -> void:
	if not _environment:
		return
	var fog_goal: float = minf(_target_fog * _weather_fog_scale, MAX_WEATHER_FOG)
	if extreme_fog > 0.0:
		# Extreme fog: thick enough to feel, never so thick a row is hidden
		# until the last second (the spawner adds reaction time in fog).
		fog_goal = minf(fog_goal + extreme_fog * 0.008, 0.017)
	_environment.fog_density = lerpf(_environment.fog_density, fog_goal, delta * 2.0)
	_environment.glow_intensity = lerpf(_environment.glow_intensity, _target_glow, delta * 2.0)
	_update_weather(delta)
	_update_theme_lights(delta)
	_update_theme_particles()


## Weather look for this run. dim: 0 clear .. 1 dark storm sky.
## The Environment resource can be shared between scene loads, so whatever a
## run changed (fog, brightness, saturation) is put back from a first-time
## snapshot before each new run instead of compounding.
const ORIGINAL_ENV_META := "_tr_original_env"
const ORIGINAL_ENV_KEYS := ["fog_density", "adjustment_brightness", "adjustment_saturation",
	"glow_intensity", "fog_light_color", "background_energy_multiplier"]
const MAX_WEATHER_FOG := 0.0115


func _restore_original_environment() -> void:
	if not _environment:
		return
	if _environment.has_meta(ORIGINAL_ENV_META):
		var original: Dictionary = _environment.get_meta(ORIGINAL_ENV_META)
		for key in original.keys():
			_environment.set(key, original[key])
		return
	var snapshot := {}
	for key in ORIGINAL_ENV_KEYS:
		snapshot[key] = _environment.get(key)
	_environment.set_meta(ORIGINAL_ENV_META, snapshot)


func _exit_tree() -> void:
	_restore_original_environment()
	if _sun_light and _weather_captured and is_instance_valid(_sun_light):
		_sun_light.light_energy = _weather_base_sun
		_sun_light.shadow_opacity = _weather_base_shadow


func set_weather(dim: float, fog_scale: float) -> void:
	if _environment == null:
		return
	if not _weather_captured:
		_weather_captured = true
		_weather_base_brightness = _environment.adjustment_brightness
		_weather_base_saturation = _environment.adjustment_saturation
		_weather_base_sun = _sun_light.light_energy if _sun_light else 1.0
		_weather_base_fog_color = _environment.fog_light_color
		_weather_base_shadow = _sun_light.shadow_opacity if _sun_light else 1.0
	_weather_dim_target = clampf(dim, 0.0, 1.0)
	_weather_fog_scale = maxf(fog_scale, 0.1)


## Extreme Adventure: the sky and light glide between two time presets
## ("noon", "evening", "night", "morning") with mix 0..1, every frame, so a
## run goes from noon to sunset to night with no jump. The weather layer
## (rain, storm) stays on top of it.
var _mix_sky: ProceduralSkyMaterial = null

func apply_time_mix(from_time: String, to_time: String, mix: float) -> void:
	if _environment == null:
		return
	var a: Dictionary = TIME_PRESETS.get(from_time, THEME_PRESETS.get(from_time, TIME_PRESETS["noon"]))
	var b: Dictionary = TIME_PRESETS.get(to_time, THEME_PRESETS.get(to_time, a))
	var t := clampf(mix, 0.0, 1.0)
	if _mix_sky == null:
		_mix_sky = ProceduralSkyMaterial.new()
		_mix_sky.sky_curve = 0.13
		_mix_sky.ground_curve = 0.05
		var sky := Sky.new()
		sky.sky_material = _mix_sky
		_environment.sky = sky
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	var horizon: Color = (a["sky_horizon"] as Color).lerp(b["sky_horizon"], t)
	_mix_sky.sky_top_color = (a["sky_top"] as Color).lerp(b["sky_top"], t)
	_mix_sky.sky_horizon_color = horizon
	_mix_sky.ground_bottom_color = (a["ground_bottom"] as Color).lerp(b["ground_bottom"], t)
	_mix_sky.ground_horizon_color = horizon
	_mix_sky.sun_angle_max = lerpf(6.0 if from_time.ends_with("night") else 20.0, 6.0 if to_time.ends_with("night") else 20.0, t)
	_environment.ambient_light_color = (a["ambient_color"] as Color).lerp(b["ambient_color"], t)
	# extreme_dark (Extreme's night event only): a truly dark night.
	_environment.ambient_light_energy = lerpf(float(a["ambient_energy"]), float(b["ambient_energy"]), t) * (1.0 - 0.8 * extreme_dark)
	_environment.tonemap_exposure = lerpf(float(a["exposure"]), float(b["exposure"]), t) * EXPOSURE_SCALE * (1.0 - 0.4 * extreme_dark)
	var fog_color: Color = (a["fog_color"] as Color).lerp(b["fog_color"], t)
	var saturation: float = lerpf(float(a["adjustment_saturation"]), float(b["adjustment_saturation"]), t)
	_base_fog_density = lerpf(float(a["fog_density_base"]), float(b["fog_density_base"]), t)
	_max_fog_density = lerpf(float(a["fog_density_max"]), float(b["fog_density_max"]), t)
	NatureFX.set_water_sky(horizon.lerp(_mix_sky.sky_top_color, 0.3))
	var sun_energy: float = lerpf(float(a["sun_energy"]), float(b["sun_energy"]), t) * (1.0 - 0.75 * extreme_dark)
	var shadow: float = lerpf(float(a.get("shadow_opacity", 1.0)), float(b.get("shadow_opacity", 1.0)), t)
	var sun_dir: Vector3 = (a["sun_from"] as Vector3).lerp(b["sun_from"], t)
	if _sun_light:
		_sun_light.light_color = (a["sun_color"] as Color).lerp(b["sun_color"], t)
		_sun_light.global_transform.basis = Basis.looking_at(-sun_dir.normalized(), Vector3.UP)
	# A photographed sky (Extreme, when its HDRI files are in the project);
	# otherwise the procedural one above.
	var cloudy := maxf(_weather_dim_target, extreme_fog * 0.7)
	if not ExtremeSkyScript.apply(_environment, from_time, to_time, t, cloudy, extreme_dark, sun_dir):
		if _environment.sky.sky_material != _mix_sky:
			_environment.sky.sky_material = _mix_sky
	if _weather_captured:
		# The weather layer works from these, so it darkens the right sky.
		_weather_base_saturation = saturation
		_weather_base_fog_color = fog_color
		_weather_base_sun = sun_energy
		_weather_base_shadow = shadow
	else:
		_environment.adjustment_saturation = saturation
		_environment.fog_light_color = fog_color
		if _sun_light:
			_sun_light.light_energy = sun_energy
			_sun_light.shadow_opacity = shadow


## Extreme: fog on top of the weather (0 none .. 1 thick).
var extreme_fog: float = 0.0
## Extreme: 0 normal .. 1 the dark night of the night event.
var extreme_dark: float = 0.0


## A soft lightning flash (no loud thunder: this is a game for small children).
func weather_flash(strength: float = 1.0) -> void:
	_weather_flash = maxf(_weather_flash, clampf(strength, 0.0, 1.0))


func _update_weather(delta: float) -> void:
	if not _weather_captured:
		return
	_weather_dim = move_toward(_weather_dim, _weather_dim_target, delta * 0.6)
	_weather_flash = move_toward(_weather_flash, 0.0, delta * 2.6)
	_environment.adjustment_brightness = _weather_base_brightness * (1.0 - 0.24 * _weather_dim) + _weather_flash * 0.5
	_environment.adjustment_saturation = _weather_base_saturation * (1.0 - 0.5 * _weather_dim)
	# A greyer, dimmer sky and haze as the clouds come in.
	_environment.background_energy_multiplier = 1.0 - 0.5 * _weather_dim + _weather_flash * 0.4
	_environment.fog_light_color = _weather_base_fog_color.lerp(WEATHER_FOG_COLOR, clampf(_weather_dim * 1.3, 0.0, 1.0))
	if _sun_light:
		_sun_light.light_energy = _weather_base_sun * (1.0 - 0.6 * _weather_dim) + _weather_flash * 1.2
		# Clouds soften the shadows.
		_sun_light.shadow_opacity = _weather_base_shadow * (1.0 - 0.6 * _weather_dim)


func _apply_theme_environment() -> void:
	if _environment == null:
		return

	var background_mode: String = _atmosphere.get("background_mode", "sky")
	if background_mode == "color":
		_environment.background_mode = Environment.BG_COLOR
		_environment.background_color = _atmosphere.get("background_color", Color(0.02, 0.03, 0.05, 1.0))
	else:
		_environment.background_mode = Environment.BG_SKY
		if bool(_atmosphere.get("golden_hour", false)):
			_apply_golden_sky()
		else:
			_restore_original_sky()
			_apply_sky_quality()

	var ambient_source: String = _atmosphere.get("ambient_source", "sky")
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR if ambient_source == "color" else Environment.AMBIENT_SOURCE_SKY
	_environment.ambient_light_color = _atmosphere.get("ambient_color", _environment.ambient_light_color)
	_environment.ambient_light_energy = _atmosphere.get("ambient_energy", _environment.ambient_light_energy)
	_environment.tonemap_exposure = float(_atmosphere.get("exposure", _environment.tonemap_exposure)) * EXPOSURE_SCALE
	_environment.tonemap_white = _atmosphere.get("white", _environment.tonemap_white)
	# Glow is a multi-pass blur; only High keeps it.
	_environment.glow_enabled = bool(_graphics.get("glow", true))
	_environment.glow_strength = _atmosphere.get("glow_strength", _environment.glow_strength)
	_environment.glow_bloom = _atmosphere.get("glow_bloom", _environment.glow_bloom)
	_environment.fog_enabled = true
	_environment.fog_light_color = _atmosphere.get("fog_color", _environment.fog_light_color)
	_environment.fog_light_energy = _atmosphere.get("fog_light_energy", _environment.fog_light_energy)
	_environment.fog_aerial_perspective = _atmosphere.get("fog_aerial", _environment.fog_aerial_perspective)
	_environment.fog_sky_affect = _atmosphere.get("fog_sky_affect", _environment.fog_sky_affect)
	_environment.adjustment_enabled = true
	_environment.adjustment_brightness = _atmosphere.get("adjustment_brightness", _environment.adjustment_brightness)
	_environment.adjustment_contrast = _atmosphere.get("adjustment_contrast", _environment.adjustment_contrast)
	_environment.adjustment_saturation = _atmosphere.get("adjustment_saturation", _environment.adjustment_saturation)

	_base_fog_density = _atmosphere.get("fog_density_base", _environment.fog_density)
	_max_fog_density = _atmosphere.get("fog_density_max", _base_fog_density)
	_base_glow_intensity = _atmosphere.get("glow_base", _environment.glow_intensity)
	_max_glow_intensity = _atmosphere.get("glow_max", _base_glow_intensity)
	_environment.fog_density = _base_fog_density
	_environment.glow_intensity = _base_glow_intensity

	if _sun_light:
		_sun_light.light_color = _atmosphere.get("sun_color", _sun_light.light_color)
		_sun_light.light_energy = _atmosphere.get("sun_energy", _sun_light.light_energy)
		_sun_light.light_indirect_energy = _atmosphere.get("sun_indirect_energy", _sun_light.light_indirect_energy)
		_sun_light.directional_shadow_max_distance = _atmosphere.get("shadow_max_distance", _sun_light.directional_shadow_max_distance)
		var shadow_cap: float = float(_graphics.get("shadow_distance", 0.0))
		if shadow_cap > 0.0:
			_sun_light.directional_shadow_max_distance = minf(_sun_light.directional_shadow_max_distance, shadow_cap)
		if bool(_atmosphere.get("golden_hour", false)):
			# The light shines along its -Z, away from where the sun sits.
			_sun_light.global_transform.basis = Basis.looking_at(-GOLDEN_SUN_FROM.normalized(), Vector3.UP)
	_apply_time_of_day()


## Letters runs: the stage's time of day over the golden-hour base.
func _apply_time_of_day() -> void:
	if not bool(_atmosphere.get("golden_hour", false)):
		return
	var preset: Dictionary = get_time_preset()
	if preset.is_empty():
		NatureFX.set_water_sky(NatureFX.DEFAULT_WATER_SKY)
		return
	var horizon: Color = preset["sky_horizon"]
	NatureFX.set_water_sky(horizon.lerp(preset["sky_top"], 0.3))
	_environment.sky = _get_time_sky(ScenePlace.current_time(), preset)
	if bool(preset.get("ambient_from_color", false)):
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = preset["ambient_color"]
	_environment.ambient_light_energy = preset["ambient_energy"]
	_environment.tonemap_exposure = float(preset["exposure"]) * EXPOSURE_SCALE
	_environment.adjustment_saturation = preset["adjustment_saturation"]
	_environment.adjustment_contrast = preset.get("adjustment_contrast", _environment.adjustment_contrast)
	_environment.fog_light_color = preset["fog_color"]
	_base_fog_density = preset["fog_density_base"]
	_max_fog_density = preset["fog_density_max"]
	_environment.fog_density = _base_fog_density
	if _sun_light:
		_sun_light.light_color = preset["sun_color"]
		_sun_light.light_energy = preset["sun_energy"]
		_sun_light.shadow_opacity = preset.get("shadow_opacity", 1.0)
		var sun_from: Vector3 = preset["sun_from"]
		_sun_light.global_transform.basis = Basis.looking_at(-sun_from.normalized(), Vector3.UP)


## The preset for this run, or {} for the golden afternoon.
static func get_time_preset() -> Dictionary:
	return TIME_PRESETS.get(ScenePlace.current_time(), {})


static func _get_time_sky(time: String, preset: Dictionary) -> Sky:
	if _time_skies.has(time):
		return _time_skies[time]
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = preset["sky_top"]
	material.sky_horizon_color = preset["sky_horizon"]
	material.sky_curve = 0.13
	material.ground_bottom_color = preset["ground_bottom"]
	material.ground_horizon_color = preset["sky_horizon"]
	material.ground_curve = 0.05
	material.sun_angle_max = 20.0 if time != "night" else 6.0
	material.sun_curve = 0.12 if time != "night" else 0.4
	var sky := Sky.new()
	sky.sky_material = material
	_time_skies[time] = sky
	return sky


## Warm late-afternoon sky: deep blue overhead fading to peach at the
## horizon. A sky of its own, so game.tscn's sky stays as it was for the
## other themes. The 4K noon panorama is not used here: it would not match
## the low warm sun.
func _apply_golden_sky() -> void:
	if _environment.sky != _golden_sky and _original_sky == null:
		_original_sky = _environment.sky
	if _golden_sky == null:
		var material := ProceduralSkyMaterial.new()
		material.sky_top_color = GOLDEN_SKY_TOP
		material.sky_horizon_color = GOLDEN_SKY_HORIZON
		material.sky_curve = 0.11
		material.ground_bottom_color = GOLDEN_GROUND_BOTTOM
		material.ground_horizon_color = GOLDEN_SKY_HORIZON
		material.ground_curve = 0.05
		material.sun_angle_max = 25.0
		material.sun_curve = 0.12
		_golden_sky = Sky.new()
		_golden_sky.sky_material = material
	_environment.sky = _golden_sky


func _restore_original_sky() -> void:
	if _original_sky != null and _environment.sky == _golden_sky:
		_environment.sky = _original_sky


func _apply_sky_quality() -> void:
	## High uses the original HDR panorama where it was exported (desktop);
	## otherwise the procedural sky from game.tscn stays.
	if _environment.sky == null:
		return
	var want_hdr: bool = bool(_graphics.get("hdr_sky", false)) and not OS.has_feature("mobile")
	var has_hdr: bool = _environment.sky.sky_material is PanoramaSkyMaterial
	if want_hdr == has_hdr:
		return
	if not want_hdr:
		if _procedural_sky_material:
			_environment.sky.sky_material = _procedural_sky_material
		return
	if not ResourceLoader.exists(HDR_SKY_PANORAMA_PATH):
		return
	var panorama := load(HDR_SKY_PANORAMA_PATH) as Texture2D
	if panorama == null:
		return
	_procedural_sky_material = _environment.sky.sky_material
	var sky_material := PanoramaSkyMaterial.new()
	sky_material.panorama = panorama
	_environment.sky.sky_material = sky_material


func _create_theme_lights() -> void:
	if _theme_id != "cyberprank":
		return
	if _road_fill_light == null:
		_road_fill_light = OmniLight3D.new()
		_road_fill_light.name = "RoadFillLight"
		_road_fill_light.position = Vector3(0.0, 2.2, -0.6)
		_road_fill_light.omni_range = 10.5
		_road_fill_light.shadow_enabled = false
		add_child(_road_fill_light)
	if _rim_light == null:
		_rim_light = OmniLight3D.new()
		_rim_light.name = "RimLight"
		_rim_light.position = Vector3(0.0, 3.1, 3.8)
		_rim_light.omni_range = 8.0
		_rim_light.shadow_enabled = false
		add_child(_rim_light)

	_road_fill_light.light_color = _atmosphere.get("road_fill_color", Color(0.12, 0.90, 1.0, 1.0))
	_road_fill_light.light_energy = _atmosphere.get("road_fill_energy", 0.72)
	_rim_light.light_color = _atmosphere.get("rim_color", Color(0.92, 0.22, 1.0, 1.0))
	_rim_light.light_energy = _atmosphere.get("rim_energy", 0.34)


func _create_theme_particles() -> void:
	if _theme_id != "cyberprank":
		return
	if _cyber_particles == null:
		_cyber_particles = _create_cyber_atmosphere_particles()
		add_child(_cyber_particles)
	if _cyber_streaks == null:
		_cyber_streaks = _create_cyber_light_streaks()
		add_child(_cyber_streaks)


## Soft clouds over the village; the procedural sky on phones has none.
func _create_theme_clouds() -> void:
	if _theme_id != "nature":
		return
	var preset: Dictionary = get_time_preset()
	var clouds: Node3D = SkyCloudsScript.new()
	clouds.name = "SkyClouds"
	clouds.set("tint", preset.get("cloud_tint", Color.WHITE))
	add_child(clouds)
	# Evening and night: fireflies, and stars at night.
	if bool(preset.get("fireflies", false)) or bool(preset.get("stars", false)):
		var night_life: Node3D = NightLifeScript.new()
		night_life.name = "NightLife"
		night_life.set("fireflies", bool(preset.get("fireflies", false)))
		night_life.set("stars", bool(preset.get("stars", false)))
		add_child(night_life)
	# Medium/High: birds taking off beside the road and butterflies, by day.
	if ScenePlace.is_dark():
		return
	if NatureFX.birds_enabled() or NatureFX.butterfly_count() > 0:
		var wildlife: Node3D = WildlifeMotionScript.new()
		wildlife.name = "WildlifeMotion"
		add_child(wildlife)


func _update_theme_lights(delta: float) -> void:
	if _theme_id != "cyberprank":
		return
	_light_pulse_time += delta
	var pulse: float = 0.92 + sin(_light_pulse_time * 2.1) * 0.08
	if _road_fill_light:
		var base_energy: float = _atmosphere.get("road_fill_energy", 0.72)
		_road_fill_light.light_energy = base_energy * pulse
	if _rim_light:
		var rim_energy: float = _atmosphere.get("rim_energy", 0.34)
		_rim_light.light_energy = rim_energy * (0.95 + sin(_light_pulse_time * 1.6 + 0.8) * 0.05)


func _update_theme_particles() -> void:
	if _theme_id != "cyberprank":
		return
	var speed_ratio: float = GameManager.get_speed_ratio()
	if _cyber_particles:
		_cyber_particles.speed_scale = lerpf(0.85, 1.2, speed_ratio)
		_cyber_particles.visible = not _is_game_over
		_cyber_particles.emitting = true
	if _cyber_streaks:
		_cyber_streaks.speed_scale = lerpf(0.9, 1.8, speed_ratio)
		_cyber_streaks.visible = not _is_game_over
		_cyber_streaks.emitting = true


## Cyber ambience particles use CPUParticles3D: a few dozen quads are cheap on
## the CPU and avoid the GPU particle pass and its shader on phones.
func _create_cyber_atmosphere_particles() -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.name = "CyberAtmosphereParticles"
	particles.amount = int(_ambient_motion.get("particle_amount", 36))
	particles.lifetime = 3.2
	particles.one_shot = false
	particles.explosiveness = 0.0
	particles.randomness = 0.55
	particles.fixed_fps = 30
	particles.position = Vector3(0.0, 2.6, -12.0)
	particles.emitting = true
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particles.emission_box_extents = Vector3(12.0, 2.8, 15.0)
	particles.direction = Vector3(0.0, 0.12, 1.0)
	particles.spread = 14.0
	particles.initial_velocity_min = 0.15
	particles.initial_velocity_max = 0.42
	particles.gravity = Vector3.ZERO
	particles.scale_amount_min = 0.14
	particles.scale_amount_max = 0.32
	particles.color = Color(0.40, 0.92, 1.0, 0.26)
	particles.color_ramp = _make_particle_ramp([
		Color(0.10, 0.18, 0.26, 0.00),
		Color(0.16, 0.82, 1.0, 0.20),
		Color(0.92, 0.20, 1.0, 0.10),
		Color(0.06, 0.10, 0.16, 0.00),
	]).gradient

	var quad := QuadMesh.new()
	quad.size = Vector2(0.18, 0.18)
	particles.mesh = quad
	return particles


func _create_cyber_light_streaks() -> CPUParticles3D:
	var streaks := CPUParticles3D.new()
	streaks.name = "CyberLightStreaks"
	streaks.amount = int(_ambient_motion.get("streak_amount", 10))
	streaks.lifetime = 1.05
	streaks.one_shot = false
	streaks.explosiveness = 0.22
	streaks.randomness = 0.32
	streaks.fixed_fps = 30
	streaks.position = Vector3(0.0, 1.2, -14.0)
	streaks.emitting = true
	streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	streaks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	streaks.emission_box_extents = Vector3(6.0, 1.0, 12.0)
	streaks.direction = Vector3(0.0, 0.0, 1.0)
	streaks.spread = 6.0
	streaks.initial_velocity_min = 5.5
	streaks.initial_velocity_max = 8.5
	streaks.gravity = Vector3.ZERO
	streaks.scale_amount_min = 0.24
	streaks.scale_amount_max = 0.48
	streaks.color = Color(0.18, 0.90, 1.0, 0.42)
	streaks.color_ramp = _make_particle_ramp([
		Color(0.00, 0.00, 0.00, 0.00),
		Color(0.14, 0.90, 1.0, 0.34),
		Color(0.96, 0.26, 1.0, 0.20),
		Color(0.00, 0.00, 0.00, 0.00),
	]).gradient

	var quad := QuadMesh.new()
	quad.size = Vector2(0.12, 1.35)
	streaks.mesh = quad
	return streaks


func _make_particle_ramp(colors: Array[Color]) -> GradientTexture1D:
	var gradient := Gradient.new()
	var offsets: PackedFloat32Array = PackedFloat32Array()
	var packed_colors: PackedColorArray = PackedColorArray()
	var count: int = max(colors.size(), 1)
	for idx in count:
		offsets.append(float(idx) / float(max(count - 1, 1)))
		packed_colors.append(colors[idx])
	gradient.offsets = offsets
	gradient.colors = packed_colors

	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	return texture


func _on_speed_changed(_speed: float) -> void:
	var ratio: float = GameManager.get_speed_ratio()
	_target_fog = lerpf(_base_fog_density, _max_fog_density, ratio)
	_target_glow = lerpf(_base_glow_intensity, _max_glow_intensity, ratio)


func _on_game_started() -> void:
	_graphics = GraphicsSettings.get_profile()
	GraphicsSettings.apply_rendering(get_viewport())
	_target_fog = _base_fog_density
	_target_glow = _base_glow_intensity
	_is_game_over = false
	if _environment:
		_environment.fog_density = _base_fog_density
		_environment.glow_intensity = _base_glow_intensity
	_apply_theme_environment()
	_create_theme_lights()
	_create_theme_particles()


func _on_game_over() -> void:
	_target_fog = _max_fog_density * 0.8
	_target_glow = _base_glow_intensity * 0.5
	_is_game_over = true
	if _cyber_streaks:
		_cyber_streaks.emitting = false
