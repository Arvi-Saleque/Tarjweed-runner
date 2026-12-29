extends RefCounted
## GraphicsSettings — Low / Medium / High graphics quality.
##
## The choice is saved in SaveManager settings ("graphics_quality"): one of the
## three, or "auto" (also while nobody has chosen): desktop gets High, phones Low
## or Medium by memory and processor, and lower when it runs badly (watch, settle).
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
const AUTO := "auto"
const AUTO_KEY := "graphics_auto"          # (what auto has found out about this device)
static var watch_here := false              # (tests: also on a computer)
static var _auto := ""
static var _seen := 0.0
static var _frames := 0
static var _slow := 0
static var _bad := 0

const GIB: float = 1024.0 * 1024.0 * 1024.0
const LOW_RAM_LIMIT_GIB: float = 4.0     # below this: Low (2-3 GB phones)
## Phones never start on High (a child's phone is often an old one); a
## grown-up can still pick High in Settings.

## shadow_distance 0 means "use the theme's own distance".
const PROFILES: Dictionary = {
	"low": {
		"shadow_atlas_size": 1024,
		"soft_shadows": false,
		"shadow_distance": 35.0,
		"glow": false,
		"view_distance": 70.0,
		"initial_chunks": 5,
		"render_scale": 0.75,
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


## What is used now. Chosen by hand: that. Otherwise ("auto", also before anybody chose): what this device is thought to manage, corrected by what was seen (watch).
static func get_level() -> String:
	var saved: String = str(SaveManager.get_setting(SETTING_KEY, ""))
	if LEVELS.has(saved):
		return saved
	if not LEVELS.has(_auto):
		var kept := str(SaveManager.get_setting(AUTO_KEY, ""))
		_auto = kept if LEVELS.has(kept) else detect_default_level()
	return _auto


## What stands in the settings: "auto", or the level somebody chose.
static func get_choice() -> String:
	var saved: String = str(SaveManager.get_setting(SETTING_KEY, ""))
	return saved if LEVELS.has(saved) else AUTO


## Auto looks at how the game really runs: PlayClock tells every frame of play. A stretch of 20 s in which one frame in four took longer than 1/24 s is a slow one; two such stretches after each other, and the
## level below is used from the next time Home opens (settle), never in the middle of something. Auto only goes down: a frame of a phone never tells how much more it could do, and going up and down
## again would be worse than either. A grown-up can choose more by hand. Loading (over half a second) does not count, nor does a computer (there one looks at it oneself).
static func watch(delta: float) -> void:
	if delta > 0.5 or get_choice() != AUTO or not (watch_here or OS.has_feature("mobile") or OS.has_feature("web")):
		return
	_seen += delta
	_frames += 1
	if delta > 1.0 / 24.0:
		_slow += 1
	if _seen < 20.0:
		return
	_bad = _bad + 1 if _slow * 4 > _frames else 0
	_seen = 0.0
	_frames = 0
	_slow = 0


## Home opens: now the pictures may change, nobody is in the middle of anything.
static func settle() -> void:
	if _bad < 2 or get_choice() != AUTO:
		return
	_bad = 0
	var now := LEVELS.find(get_level())
	if now <= 0:
		return
	_auto = LEVELS[now - 1]
	SaveManager.set_setting(AUTO_KEY, _auto)


static func set_level(level: String) -> void:
	if LEVELS.has(level) or level == AUTO:
		SaveManager.set_setting(SETTING_KEY, level)


static func get_profile(level: String = "") -> Dictionary:
	var resolved: String = level if LEVELS.has(level) else get_level()
	return PROFILES[resolved]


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
	if gib < LOW_RAM_LIMIT_GIB or OS.get_processor_count() < 6:      # (little memory, or an old processor with much of it)
		return "low"
	return "medium"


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
		viewport.scaling_3d_scale = float(profile.get("render_scale", 1.0))


## Short-lived point lights (blast flash, projectile glow). On the phone's
## Compatibility renderer every new light makes each lit object near it draw
## again, and the first one compiles new light shaders mid-run, which is the
## stutter seen at the double-tap blast. Phones, browsers (same renderer) and
## desktop Low skip them; the effects keep their emissive glow.
static func dynamic_effect_lights_enabled() -> bool:
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return false
	return get_level() != "low"
