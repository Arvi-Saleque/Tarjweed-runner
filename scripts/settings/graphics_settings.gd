extends RefCounted
## GraphicsSettings — Low / Medium / High graphics quality.
##
## The level is saved in SaveManager settings ("graphics_quality"). On the very
## first launch it is picked from the device: desktop gets High, phones are
## picked by RAM (2-3 GB -> Low, 4-5 GB -> Medium, 6 GB+ -> High).
##
## Assets are shared by every phone (one Play Store app), so High on a phone
## brings back shadows, glow, view distance and the road detail maps, but not
## the 4K HDR sky, which is left out of the Android export.
##
## The village's living details (NatureFX) follow the level too: Low keeps the
## old plain materials, Medium adds wind, rippling water, painted ground, birds
## and a few butterflies, High adds water sparkles, flowers and pebbles and
## more butterflies.

const SETTING_KEY: String = "graphics_quality"
const LEVELS: Array[String] = ["low", "medium", "high"]

const GIB: float = 1024.0 * 1024.0 * 1024.0
const LOW_RAM_LIMIT_GIB: float = 3.0     # below this: Low (2-3 GB phones)
const MEDIUM_RAM_LIMIT_GIB: float = 5.0  # below this: Medium (4-5 GB phones)

## shadow_distance 0 means "use the theme's own distance".
const PROFILES: Dictionary = {
	"low": {
		"shadow_atlas_size": 1024,
		"soft_shadows": false,
		"shadow_distance": 50.0,
		"glow": false,
		"view_distance": 80.0,
		"initial_chunks": 6,
		"render_scale": 0.8,
		"detail_maps": false,
		"hdr_sky": false,
		# Nature look (NatureFX, WildlifeMotion).
		"wind": false,
		"fancy_water": false,
		"painted": false,
		"fine_detail": false,
		"birds": false,
		"butterflies": 0,
	},
	"medium": {
		"shadow_atlas_size": 2048,
		"soft_shadows": false,
		"shadow_distance": 70.0,
		"glow": false,
		"view_distance": 100.0,
		"initial_chunks": 7,
		"render_scale": 1.0,
		"detail_maps": false,
		"hdr_sky": false,
		# Nature look (NatureFX, WildlifeMotion).
		"wind": true,
		"fancy_water": true,
		"painted": true,
		"fine_detail": false,
		"birds": true,
		"butterflies": 5,
	},
	"high": {
		"shadow_atlas_size": 2048,
		"soft_shadows": true,
		"shadow_distance": 0.0,
		"glow": true,
		"view_distance": 120.0,
		"initial_chunks": 8,
		"render_scale": 1.0,
		"detail_maps": true,
		"hdr_sky": true,
		# Nature look (NatureFX, WildlifeMotion).
		"wind": true,
		"fancy_water": true,
		"painted": true,
		"fine_detail": true,
		"birds": true,
		"butterflies": 10,
	},
}


## Browser build only: changes laid over PROFILES. A browser draws through
## WebGL 2 on a single thread, so each extra object and shadow pass costs more
## than in the phone app. Low (phone browsers' default) drops the sun's shadow
## and draws a little less far; Medium (computer browsers' default) keeps the
## shadow but over a shorter distance.
const WEB_OVERRIDES: Dictionary = {
	"low": {"sun_shadows": false, "view_distance": 70.0, "initial_chunks": 5},
	"medium": {"shadow_distance": 45.0, "view_distance": 90.0, "initial_chunks": 6},
	"high": {},
}
## Browser build only: about how many pixels the 3D world is drawn at, per
## level. A browser canvas uses the screen's full pixel density (a phone is
## often 2.5 million pixels), so the 3D view is scaled down to this budget and
## stretched to fit. Menus and text stay sharp.
const WEB_3D_PIXEL_BUDGET: Dictionary = {"low": 800000.0, "medium": 1200000.0, "high": 1800000.0}
const WEB_MIN_RENDER_SCALE: float = 0.5

static var _web_profiles: Dictionary = {}


static func get_level() -> String:
	var saved: String = str(SaveManager.get_setting(SETTING_KEY, ""))
	if LEVELS.has(saved):
		return saved
	var detected: String = detect_default_level()
	SaveManager.set_setting(SETTING_KEY, detected)
	return detected


static func set_level(level: String) -> void:
	if not LEVELS.has(level):
		return
	SaveManager.set_setting(SETTING_KEY, level)


static func next_level(level: String) -> String:
	var idx: int = LEVELS.find(level)
	return LEVELS[(idx + 1) % LEVELS.size()]


static func get_profile(level: String = "") -> Dictionary:
	var resolved: String = level if LEVELS.has(level) else get_level()
	if not OS.has_feature("web"):
		return PROFILES[resolved]
	if not _web_profiles.has(resolved):
		var merged: Dictionary = (PROFILES[resolved] as Dictionary).duplicate()
		merged.merge(WEB_OVERRIDES.get(resolved, {}), true)
		_web_profiles[resolved] = merged
	return _web_profiles[resolved]


## Browser build only: 3D render scale that keeps the drawn pixels near the
## level's budget, never above the level's own render_scale.
static func web_render_scale(level: String = "") -> float:
	var resolved: String = level if LEVELS.has(level) else get_level()
	var cap: float = float(get_profile(resolved).get("render_scale", 1.0))
	var window: Vector2i = DisplayServer.window_get_size()
	var pixels: float = float(window.x) * float(window.y)
	if pixels <= 0.0:
		return cap
	var budget: float = float(WEB_3D_PIXEL_BUDGET.get(resolved, 1200000.0))
	return clampf(sqrt(budget / pixels), WEB_MIN_RENDER_SCALE, cap)


## True when the game runs inside a phone or tablet browser (web build).
static func is_mobile_web() -> bool:
	return OS.has_feature("web_android") or OS.has_feature("web_ios")


static func detect_default_level() -> String:
	# Browser build: it always runs on the Compatibility (WebGL 2) renderer,
	# like the phone app. Phone browsers start on Low, computer browsers on
	# Medium. Players can still change it in Settings.
	if OS.has_feature("web"):
		return "low" if is_mobile_web() else "medium"
	if not OS.has_feature("mobile"):
		return "high"
	var memory: Dictionary = OS.get_memory_info()
	var physical: float = float(memory.get("physical", -1))
	if physical <= 0.0:
		return "low"
	var gib: float = physical / GIB
	if gib < LOW_RAM_LIMIT_GIB:
		return "low"
	if gib < MEDIUM_RAM_LIMIT_GIB:
		return "medium"
	return "high"


## Applies the parts that can change at once: shadow atlas, soft shadows and
## 3D render scale. Glow, sky, view distance and detail maps are read when a
## run starts.
static func apply_rendering(viewport: Viewport, level: String = "") -> void:
	var profile: Dictionary = get_profile(level)
	var atlas_size: int = int(profile.get("shadow_atlas_size", 2048))
	# SOFT_VERY_LOW matches the project's original soft shadow setting.
	var shadow_quality: RenderingServer.ShadowQuality = RenderingServer.SHADOW_QUALITY_HARD
	if bool(profile.get("soft_shadows", false)):
		shadow_quality = RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW
	RenderingServer.directional_shadow_atlas_set_size(atlas_size, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(shadow_quality)
	RenderingServer.positional_soft_shadow_filter_set_quality(shadow_quality)
	if viewport:
		viewport.positional_shadow_atlas_size = atlas_size
		var render_scale: float = float(profile.get("render_scale", 1.0))
		if OS.has_feature("web"):
			render_scale = web_render_scale(level)
		viewport.scaling_3d_scale = render_scale


static func get_display_name(level: String) -> String:
	return level.to_upper()


## Short-lived point lights (blast flash, projectile glow). On the phone's
## Compatibility renderer every new light makes each lit object near it draw
## again, and the first one compiles new light shaders mid-run, which is the
## stutter seen at the double-tap blast. Phones, browsers (same renderer) and
## desktop Low skip them; the effects keep their emissive glow.
static func dynamic_effect_lights_enabled() -> bool:
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return false
	return get_level() != "low"
