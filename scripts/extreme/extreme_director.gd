extends Node
## ExtremeDirector - runs an Extreme Adventure run: hits and near misses,
## power-ups, combo and score, the sky and weather over time, camera feel,
## vibration, records and the end of the run.
##
## It checks every hazard against the player with exact boxes each frame
## (see ExtremeHazard), so the result is the same at any speed and frame
## rate. Nothing here touches the letters game (ListenManager's learning
## data, stars, stages) - only ListenManager.run_weather, the run's weather
## that the player's steering already reads, and it is put back afterwards.

signal popup(text: String, color: Color)
signal phase_changed(index: int, title: String)
signal powers_changed
signal score_changed(score: int, multiplier: float, combo: int)
signal run_finished(result: Dictionary)
## A random event is coming (warning) or has started.
signal event_banner(title: String, line: String, color: Color, warning: bool)

const ExtremeSkyScript = preload("res://scripts/extreme/extreme_sky.gd")
const AutoScaleScript = preload("res://scripts/extreme/extreme_auto_scale.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeSpawner = preload("res://scripts/extreme/extreme_spawner.gd")
const WeatherScript = preload("res://scripts/world/weather.gd")
const RideLightsScript = preload("res://scripts/vfx/ride_lights.gd")
const Chime = preload("res://scripts/world/chime.gd")
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const ExtremeTrack = preload("res://scripts/extreme/extreme_track.gd")
const HazardScript = preload("res://scripts/extreme/extreme_hazard.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const ThemeFXScript = preload("res://scripts/extreme/extreme_theme_fx.gd")

const POWER_TIME := {"nitro": 4.0, "shield": 15.0, "magnet": 10.0, "slowmo": 5.0}
const POWER_NAMES := {"nitro": "নাইট্রো", "shield": "ঢাল", "magnet": "চুম্বক", "slowmo": "স্লো মোশন"}
const POWER_COLORS := {
	"nitro": Color("FF6A1A"), "shield": Color("3FA9F5"), "magnet": Color("E5384B"), "slowmo": Color("9B6BFF"),
}
const COMBO_WINDOW := 4.0
const NEAR_MISS_POINTS := 50
const CLEAN_POINTS := 30
const RAMP_POINTS := 40
const RING_POINTS := 30
const SMASH_POINTS := 60
const PICKUP_POINTS := 100
const COIN_POINTS := 10
const PERFECT_POINTS := 1500
const GRACE_TIME := 1.6

var ride: String = "car"
var score: int = 0
var bonus: float = 0.0
var combo: int = 0
var combo_timer: float = 0.0
var multiplier: float = 1.0
var max_multiplier: float = 1.0
var near_misses: int = 0
var coins: int = 0
var smashed: int = 0
var powers: Dictionary = {"nitro": 0.0, "shield": 0.0, "magnet": 0.0, "slowmo": 0.0}
var phase: int = -1
var _top_shown: bool = false
var run_time: float = 0.0
var crash_reason: String = ""
var result: Dictionary = {}

var _player: CharacterBody3D
var _camera_rig: Node
var _env_fx: Node
var _speed_lines: Node
var _weather: Node3D
var _audio: Node
var _weather_now: String = ""
var _sky_timer: float = 0.0
var _flash_timer: float = 7.0
var _over: bool = false
var _shield_bubble: MeshInstance3D
## For the check scene: set true and the director never ends the run.
var god_mode: bool = false
## Spare lives left (Hard has one: a crash knocks the thing away instead).
var spare: int = 0
var spares_used: int = 0
var events_seen: int = 0
var perfect_runs: int = 0
var difficulty: String = "extreme"
var _grace: float = 0.0
var _event_warned: float = -1.0
var _event_started: float = -1.0
var _event_kind: String = ""
var _perfect_from: float = -1.0
var _perfect_until: float = -1.0
var _perfect_broken: bool = false
var _bend: Node
var _headlight: SpotLight3D
var _ride_lights: Node3D
var top_speed_seen: float = 0.0
var _nitro_fx: Node3D
var _nitro_sparks: CPUParticles3D
var _theme_fx: Node3D


func _ready() -> void:
	if not GameManager.is_extreme_mode():
		queue_free()
		return
	add_to_group("extreme_director")
	process_mode = Node.PROCESS_MODE_PAUSABLE
	ride = ExtremeMode.get_ride()
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over_triggered.connect(_on_game_over)
	GameManager.coin_collected.connect(_on_coin)
	# The run's own weather node (sun, rain, storm), driven from here.
	_weather = Node3D.new()
	_weather.name = "ExtremeWeather"
	_weather.set_script(WeatherScript)
	_weather.set("extreme_driven", true)
	get_parent().add_child.call_deferred(_weather)
	ListenManager.run_weather = "sun"
	# Phones: a lower 3D resolution while a heavy scene drops under 50 FPS.
	var auto_scale := Node.new()
	auto_scale.set_script(AutoScaleScript)
	auto_scale.add_to_group("extreme_auto_scale")
	add_child(auto_scale)


func _exit_tree() -> void:
	ListenManager.run_weather = "sun"
	GameManager.extreme_speed_scale = 1.0


func _on_game_started() -> void:
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	_camera_rig = get_tree().get_first_node_in_group("camera_rig")
	_env_fx = get_tree().get_first_node_in_group("environment_effects")
	_speed_lines = get_tree().get_first_node_in_group("speed_lines")
	_audio = get_tree().get_first_node_in_group("extreme_audio")
	_bend = get_tree().get_first_node_in_group("extreme_bend")
	ExtremeMode.configure()
	difficulty = ExtremeMode.current_difficulty()
	spare = int(ExtremeMode.rules()["spare"])
	spares_used = 0
	top_speed_seen = 0.0
	events_seen = 0
	perfect_runs = 0
	_grace = 0.0
	_event_warned = -1.0
	_event_started = -1.0
	_event_kind = ""
	_perfect_from = -1.0
	_top_shown = false
	if _camera_rig:
		_camera_rig.set("shake_scale", [0.0, 0.5, 1.0][clampi(ExtremeMode.get_shake(), 0, 2)])
		# A wider view at top speed: the road rushes past at the edges.
		_camera_rig.set("max_fov", 84.0 if difficulty == "nightmare" else 82.0)
	if _speed_lines:
		_speed_lines.set("max_alpha", 0.55)
	score = 0
	bonus = 0.0
	combo = 0
	multiplier = 1.0
	max_multiplier = 1.0
	near_misses = 0
	coins = 0
	smashed = 0
	for key: String in powers:
		powers[key] = 0.0
	phase = -1
	run_time = 0.0
	_over = false
	_weather_now = ""
	_sky_timer = 0.0
	ExtremeSkyScript.warm()
	_update_sky(true)
	# A season or festival theme's own touches (petals, moon, fireworks).
	if is_instance_valid(_theme_fx):
		_theme_fx.queue_free()
	_theme_fx = Node3D.new()
	_theme_fx.set_script(ThemeFXScript)
	get_parent().add_child(_theme_fx)


func curve_time() -> float:
	return GameManager.play_time + ExtremeMode.time_offset


func _process(delta: float) -> void:
	if _over or not GameManager.is_playing() or _player == null:
		return
	run_time += delta
	top_speed_seen = maxf(top_speed_seen, GameManager.current_speed)
	var t := curve_time()

	# Phase banner (+ a bonus for reaching it).
	var new_phase := ExtremeMode.phase_for_time(t)
	if new_phase != phase:
		if phase >= 0:
			bonus += 250.0 * new_phase
			_haptic(40)
			if _camera_rig:
				_camera_rig.call("kick_fov", 4.0)
		phase = new_phase
		phase_changed.emit(phase, ExtremeMode.PHASE_NAMES[phase])

	# The top level: from here the run stays at its fastest and tightest.
	if not _top_shown and curve_time() >= ExtremeMode.top_time():
		_top_shown = true
		popup.emit("সর্বোচ্চ গতি! এখন একটা ভুলেই শেষ", Color("FF3B1F"))
		if _camera_rig:
			_camera_rig.call("kick_fov", 6.0)
		_haptic(120)

	if _grace > 0.0:
		_grace -= delta
	_update_powers(delta)
	_check_hazards()
	_update_combo(delta)
	_update_bend_roll()
	_update_events()
	_update_nitro_trail(delta)

	# Score: distance, plus the multiplier on the distance run while it is up.
	bonus += GameManager.current_speed * delta * (multiplier - 1.0)
	score = int(GameManager.distance + bonus)
	score_changed.emit(score, multiplier, combo)

	_sky_timer -= delta
	if _sky_timer <= 0.0:
		_sky_timer = 0.1
		_update_sky(false)
	_update_lightning(delta)


# =============================================================================
# Hazards
# =============================================================================

func _check_hazards() -> void:
	var px: float = _player.position.x
	var py: float = _player.position.y
	var lane_x: float = GameManager.LANE_POSITIONS[int(_player.get("current_lane"))]
	var speed: float = maxf(GameManager.current_speed, 1.0)
	var invincible: bool = bool(_player.get("_is_invincible"))
	var plane: bool = ExtremeMode.current_ride() == "plane"
	for node in get_tree().get_nodes_in_group("extreme_hazards"):
		var h := node as Node3D
		if h == null:
			continue
		if bool(h.get("done")):
			if plane:
				_shrink_passed(h)
			continue
		var z: float = h.global_position.z
		var half_depth: float = float(h.get("half_depth"))
		if z < -speed * 1.2 - half_depth:
			continue
		var kind: String = str(h.get("kind"))
		# Was the player lined up with it in the last moments (near miss)?
		if z > -speed * 0.7 and h.call("covers_x", lane_x, 0.2) and (not plane or h.call("covers_y", py, 0.6)):
			h.set("threatened", true)
		if z - half_depth > 0.6:
			_passed(h, kind, px)
			continue
		var margin_z: float = 0.1 if kind == "gap" else 0.45
		if absf(z) > half_depth + margin_z:
			continue
		var margin_x: float = 0.45 if kind == "pickup" else 0.3
		if kind == "gap":
			margin_x = -0.2
		if not h.call("covers_x", px, margin_x):
			continue
		# The plane: only what is at its height (balloons, cloud walls, peaks).
		if plane and not h.call("covers_y", py, 0.0 if kind != "pickup" and kind != "ring" else 0.25):
			continue
		match kind:
			"ring":
				h.set("done", true)
				GameManager.current_speed += 3.0
				if _speed_lines:
					_speed_lines.call("burst", 1.0)
				_combo_up()
				_award(RING_POINTS, "রিং! +%d", Color("FFC93D"))
				_haptic(40)
			"pickup":
				h.set("done", true)
				_activate(str(h.get("pickup_kind")))
			"ramp":
				if py < 0.6:
					h.set("done", true)
					_player.call("extreme_launch", 13.4)
					_award(RAMP_POINTS, "র‍্যাম্প! +%d", Color("FFD54A"))
					_haptic(60)
			"slow":
				h.set("done", true)
				_slow(str(h.get("prop_kind")))
			"boost":
				h.set("done", true)
				GameManager.current_speed += 4.0
				if _speed_lines:
					_speed_lines.call("burst", 1.2)
				_award(20, "স্রোত! +%d", Color("6FE3FF"))
				_haptic(60)
			"low":
				if py < float(h.get("height")) - 0.15:
					_hit(h, invincible)
			"high":
				if not bool(_player.call("is_sliding")):
					_hit(h, invincible)
			"gap":
				if py < 0.25:
					_gap(h)
			_:
				_hit(h, invincible)
		if _over:
			return


## The plane: an obstacle it has passed would sweep past the camera, which
## sits behind and above it, and fill a third of the screen for a moment
## (a white cloud tower or a ship's sails in the next lane). Once it is
## behind the plane it can't be hit any more, so it shrinks away over the
## next few metres and is hidden before it reaches the camera.
func _shrink_passed(h: Node3D) -> void:
	if h.has_meta("knocked") or not h.visible:
		return
	var past: float = h.global_position.z - float(h.get("half_depth")) - 0.6
	if past <= 0.0:
		return
	if not h.has_meta("full_scale"):
		h.set_meta("full_scale", h.scale)
	var s := clampf(1.0 - past / 2.5, 0.0, 1.0)
	if s <= 0.02:
		h.hide()
	else:
		h.scale = (h.get_meta("full_scale") as Vector3) * s


func _passed(h: Node3D, kind: String, px: float) -> void:
	h.set("done", true)
	match kind:
		"block":
			# Close by in the next lane, after being lined up with it.
			if bool(h.get("threatened")) and absf(px - h.global_position.x) < float(h.get("half_width")) + 1.7:
				near_misses += 1
				_combo_up()
				_award(NEAR_MISS_POINTS, "একচুলের জন্য! +%d", Color("FF9E3D"))
				_haptic(25)
				if _audio:
					_audio.call("whoosh")
		"low", "high", "gap":
			if h.call("covers_x", px, 0.3):
				_combo_up()
				var word: String = "স্লাইড! +%d" if kind == "high" else "লাফ! +%d"
				_award(CLEAN_POINTS, word, Color("8CF29A"))


func _hit(h: Node3D, invincible: bool) -> void:
	if powers["nitro"] > 0.0:
		# Nitro smashes through.
		h.set("done", true)
		smashed += 1
		_combo_up()
		_award(SMASH_POINTS, "ভেঙে বেরিয়ে গেলে! +%d", Color("FF6A1A"))
		_knock_away(h)
		if _camera_rig:
			_camera_rig.call("shake", 0.22, 6.0)
		_haptic(60)
		return
	if invincible or god_mode or _grace > 0.0:
		h.set("done", true)
		return
	if powers["shield"] > 0.0:
		h.set("done", true)
		powers["shield"] = 0.0
		powers_changed.emit()
		_player.call("extreme_shield_hit", h)
		_knock_away(h)
		popup.emit("ঢাল বাঁচাল!", POWER_COLORS["shield"])
		if _camera_rig:
			_camera_rig.call("shake", 0.18, 6.0)
		_haptic(120)
		_break_combo()
		_mistake()
		return
	if spare > 0:
		# Hard: a spare life. The thing is knocked away, a short safe time.
		h.set("done", true)
		_use_spare()
		_knock_away(h)
		return
	h.set("done", true)
	crash_reason = _reason_for(str(h.get("prop_kind")), str(h.get("kind")))
	_player.call("extreme_crash", h)
	_end_run()


func _gap(h: Node3D) -> void:
	if _grace > 0.0 or (spare > 0 and powers["nitro"] <= 0.0 and powers["shield"] <= 0.0 and not god_mode):
		if _grace <= 0.0:
			_use_spare()
		h.set("done", true)
		_player.call("extreme_launch", 12.0)
		return
	if powers["nitro"] > 0.0 or powers["shield"] > 0.0 or god_mode:
		# A protected ride is thrown over the gap (the Shield is used up).
		if powers["nitro"] <= 0.0 and not god_mode:
			powers["shield"] = 0.0
			powers_changed.emit()
			popup.emit("ঢাল বাঁচাল!", POWER_COLORS["shield"])
			_mistake()
		h.set("done", true)
		_player.call("extreme_launch", 12.0)
		return
	h.set("done", true)
	crash_reason = "খাদে পড়ে গেছ" if ride != "boat" else "ডুবে গেছ"
	_player.call("extreme_fall")
	_end_run()


func _slow(prop_kind: String) -> void:
	GameManager.current_speed *= 0.8
	_break_combo()
	_mistake()
	var word := "কাদা!"
	match prop_kind:
		"oil":
			word = "তেলে পিছলে গেলে!"
		"hyacinth":
			word = "কচুরিপানা!"
		"flood":
			word = "গভীর পানি!"
	popup.emit(word, Color("C9A56B"))
	_player.call("soft_bump", null)
	if _camera_rig:
		_camera_rig.call("shake", 0.1, 6.0)
	_haptic(40)


func _knock_away(h: Node3D) -> void:
	h.set_meta("knocked", true)
	var tween := h.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var side := 1.0 if h.global_position.x >= _player.position.x else -1.0
	tween.tween_property(h, "position", h.position + Vector3(side * 5.0, 2.5, -2.0), 0.45)
	tween.parallel().tween_property(h, "rotation", Vector3(0.8, 0.0, side * 1.4), 0.45)
	tween.tween_callback(h.hide)


func _reason_for(prop_kind: String, kind: String) -> String:
	match prop_kind:
		"traffic", "truck", "rickshaw", "cart":
			return "গাড়ির সাথে ধাক্কা"
		"barrier", "cones":
			return "রাস্তার কাজের বেড়ায় ধাক্কা"
		"boat":
			return "নৌকার সাথে ধাক্কা"
		"bank":
			return "পাড়ে আটকে গেলে"
		"wave":
			return "বড় ঢেউয়ে উল্টে গেলে"
		"float_log", "float_tree":
			return "ভাসমান গাছে ধাক্কা"
		"giant_wave":
			return "বিশাল ঢেউয়ে উল্টে গেলে"
		"pillar":
			return "সেতুর পিলারে ধাক্কা"
		"boulder":
			if ride != "boat":
				return "পড়ন্ত পাথরে ধাক্কা"
	if kind == "high":
		return "বাঁশে মাথা ঠুকে গেল"
	if kind == "low":
		return "গাছের গুঁড়িতে হোঁচট"
	return "পাথরে ধাক্কা"


# =============================================================================
# Power-ups, combo, score
# =============================================================================

func _activate(kind: String) -> void:
	if not POWER_TIME.has(kind):
		return
	powers[kind] = float(POWER_TIME[kind])
	_combo_up()
	bonus += PICKUP_POINTS
	popup.emit("%s!" % POWER_NAMES[kind], POWER_COLORS[kind])
	_haptic(60)
	if _audio:
		_audio.call("power_up")
	match kind:
		"nitro":
			if _speed_lines:
				_speed_lines.call("burst", POWER_TIME["nitro"])
			if _camera_rig:
				_camera_rig.call("kick_fov", 6.0)
		"shield":
			_show_shield(true)
	_apply_speed_scale()
	powers_changed.emit()


func _update_powers(delta: float) -> void:
	var changed := false
	for key: String in powers:
		var left: float = powers[key]
		if left > 0.0:
			left = maxf(left - delta, 0.0)
			powers[key] = left
			if left == 0.0:
				changed = true
	if changed:
		_apply_speed_scale()
		powers_changed.emit()
	if powers["shield"] <= 0.0 and _shield_bubble != null and _shield_bubble.visible:
		_show_shield(false)
	if _shield_bubble != null and _shield_bubble.visible:
		var pulse := 1.0 + sin(run_time * 6.0) * 0.04
		_shield_bubble.scale = Vector3.ONE * pulse
	if powers["magnet"] > 0.0:
		for coin in get_tree().get_nodes_in_group("coins"):
			var c := coin as Node3D
			if c == null:
				continue
			var d: Vector3 = c.global_position - _player.global_position
			if d.z > -18.0 and d.z < 1.0 and absf(d.x) < 6.5:
				c.set("_player_ref", _player)
				c.set("_magnetized", true)


func _apply_speed_scale() -> void:
	var scale := 1.0
	if powers["nitro"] > 0.0:
		scale *= 1.4
	if powers["slowmo"] > 0.0:
		scale *= 0.65
	GameManager.extreme_speed_scale = scale
	if _audio:
		_audio.call("set_slowmo", powers["slowmo"] > 0.0)


## Nitro: two flickering exhaust flames behind the ride (blue-white at the
## nozzle, orange, then gone), a warm glow on the road and orange sparks
## that fly back past the camera while nitro lasts. Additive and soft, so
## it never washes out to white.
const NITRO_FLAME_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float strength = 1.0;
varying float along;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
void vertex() {
	along = UV.y;
}
void fragment() {
	// along: 0 at the nozzle .. 1 at the tip.
	float n = noise(vec2(UV.x * 6.0, UV.y * 5.0 - TIME * 14.0));
	float body = pow(1.0 - along, 1.3) * smoothstep(0.0, 0.05, along);
	body *= 0.55 + n * 0.75;
	float face = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 1.2);
	vec3 core = vec3(0.35, 0.62, 1.0);
	vec3 hot = vec3(1.0, 0.50, 0.10);
	vec3 tip = vec3(0.90, 0.16, 0.03);
	vec3 col = mix(core, hot, smoothstep(0.06, 0.26, along));
	col = mix(col, tip, smoothstep(0.45, 0.95, along));
	ALBEDO = col * 1.25;
	ALPHA = clamp(body * mix(0.35, 1.0, face) * strength, 0.0, 1.0) * 0.9;
}
"""

func _update_nitro_trail(delta: float) -> void:
	var on: bool = powers["nitro"] > 0.0
	if _nitro_fx == null:
		if not on:
			return
		_nitro_fx = Node3D.new()
		_nitro_fx.name = "NitroTrail"
		_player.add_child(_nitro_fx)
		var shader := Shader.new()
		shader.code = NITRO_FLAME_SHADER
		var flame_mat := ShaderMaterial.new()
		flame_mat.shader = shader
		for side in [-1.0, 1.0]:
			var flame := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.17
			cone.bottom_radius = 0.03
			cone.height = 2.0
			cone.radial_segments = 12
			cone.rings = 2
			cone.cap_top = false
			cone.cap_bottom = false
			flame.mesh = cone
			flame.material_override = flame_mat
			# Wide end at the exhaust, narrow tip pointing back (+z).
			flame.rotation = Vector3(-PI * 0.5, 0.0, 0.0)
			flame.position = Vector3(side * 0.34, 0.42, 1.35 + cone.height * 0.5)
			flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_nitro_fx.add_child(flame)
		# Warm light from the flames on the road behind.
		var glow := OmniLight3D.new()
		glow.light_color = Color(1.0, 0.5, 0.15)
		glow.light_energy = 1.6
		glow.omni_range = 4.0
		glow.position = Vector3(0.0, 0.5, 2.0)
		glow.shadow_enabled = false
		_nitro_fx.add_child(glow)
		var spark_mat := StandardMaterial3D.new()
		spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		spark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		spark_mat.vertex_color_use_as_albedo = true
		spark_mat.albedo_color = Color(1.0, 0.55, 0.18, 0.9)
		_nitro_sparks = CPUParticles3D.new()
		_nitro_sparks.amount = 48
		_nitro_sparks.lifetime = 0.4
		_nitro_sparks.local_coords = false
		_nitro_sparks.position = Vector3(0, 0.42, 1.5)
		_nitro_sparks.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_nitro_sparks.emission_box_extents = Vector3(0.4, 0.12, 0.1)
		_nitro_sparks.direction = Vector3(0, 0.15, 1)
		_nitro_sparks.spread = 10.0
		_nitro_sparks.gravity = Vector3(0, -4.0, 0)
		_nitro_sparks.initial_velocity_min = 16.0
		_nitro_sparks.initial_velocity_max = 26.0
		var ramp := Gradient.new()
		ramp.set_color(0, Color(1.0, 0.85, 0.45, 1.0))
		ramp.set_color(1, Color(0.9, 0.25, 0.05, 0.0))
		_nitro_sparks.color_ramp = ramp
		var spark := BoxMesh.new()
		spark.size = Vector3(0.035, 0.035, 0.45)
		spark.material = spark_mat
		_nitro_sparks.mesh = spark
		_nitro_fx.add_child(_nitro_sparks)
	_nitro_fx.visible = on
	_nitro_sparks.emitting = on
	if on:
		var flick := 0.8 + 0.2 * sin(run_time * 37.0) + 0.08 * sin(run_time * 91.0)
		_nitro_fx.scale = _nitro_fx.scale.lerp(Vector3(1, 1, flick), clampf(delta * 20.0, 0.0, 1.0))


func _show_shield(on: bool) -> void:
	if _shield_bubble == null and on:
		_shield_bubble = MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.25
		sphere.height = 2.3
		_shield_bubble.mesh = sphere
		var mat := StandardMaterial3D.new()
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(0.3, 0.7, 1.0, 0.16)
		mat.emission_enabled = true
		mat.emission = Color(0.3, 0.7, 1.0)
		mat.emission_energy_multiplier = 0.6
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_shield_bubble.material_override = mat
		_shield_bubble.position = Vector3(0.0, 0.95, 0.0)
		_player.add_child(_shield_bubble)
	if _shield_bubble:
		_shield_bubble.visible = on


func _combo_up() -> void:
	combo += 1
	combo_timer = COMBO_WINDOW
	multiplier = 1.0 + float(mini(combo, 16)) / 4.0
	max_multiplier = maxf(max_multiplier, multiplier)


func _break_combo() -> void:
	combo = 0
	combo_timer = 0.0
	multiplier = 1.0


func _update_combo(delta: float) -> void:
	if combo_timer > 0.0:
		combo_timer -= delta
		if combo_timer <= 0.0:
			_break_combo()


func _award(points: int, text: String, color: Color) -> void:
	var gained := int(round(float(points) * multiplier))
	bonus += gained
	popup.emit(text % gained, color)


func _on_coin(_value: int) -> void:
	coins += 1
	var golden := ExtremeEvents.is_active(curve_time(), "golden")
	bonus += COIN_POINTS * multiplier * (3.0 if golden else 1.0)
	if combo > 0:
		combo_timer = COMBO_WINDOW


func _update_bend_roll() -> void:
	if _camera_rig == null:
		return
	# The camera leans into the track's real turns and looks a little into
	# them and up or down the hills ahead (ExtremeBend draws the road).
	var roll := 0.0
	var look := Vector2.ZERO
	if _bend:
		var k: float = float(_bend.get("curvature_here"))
		roll = -clampf(k * 900.0, -7.0, 7.0) * PI / 180.0
		look = Vector2(float(_bend.get("look_offset")) * 0.45, float(_bend.get("slope_ahead")) * 6.0)
	_camera_rig.set("extreme_roll", roll)
	_camera_rig.set("extreme_look", look)


# =============================================================================
# Random events, the perfect run, the spare life
# =============================================================================

func _update_events() -> void:
	var t := curve_time()
	var next: Dictionary = ExtremeEvents.next_after(t - 0.01)
	if not next.is_empty():
		var start: float = next["start"]
		if start - t <= ExtremeEvents.WARNING and not is_equal_approx(_event_warned, start) and start > t:
			_event_warned = start
			var kind: String = next["kind"]
			event_banner.emit(ExtremeEvents.title(kind), ExtremeEvents.line(kind), ExtremeEvents.color(kind), true)
			if _audio:
				_audio.call("event_warning")
			_haptic(50)
	var now: Dictionary = ExtremeEvents.at(t)
	if now.is_empty():
		_event_kind = ""
	elif not is_equal_approx(_event_started, float(now["start"])):
		_event_started = float(now["start"])
		_event_kind = str(now["kind"])
		events_seen += 1
		event_banner.emit(ExtremeEvents.title(_event_kind), ExtremeEvents.line(_event_kind), ExtremeEvents.color(_event_kind), false)
		if _camera_rig:
			_camera_rig.call("kick_fov", 3.0)
		if _event_kind == "perfect":
			_perfect_from = float(now["start"])
			_perfect_until = float(now["end"])
			_perfect_broken = false
	if _perfect_from >= 0.0 and t >= _perfect_until:
		_perfect_from = -1.0
		if not _perfect_broken:
			perfect_runs += 1
			bonus += PERFECT_POINTS
			popup.emit("নিখুঁত দৌড়! +%d" % PERFECT_POINTS, Color("7CFF8A"))
			if _audio:
				_audio.call("power_up")
			_haptic(90)
	# Night and storm: headlights on, and the glowing danger lines in front
	# of every obstacle, so nothing is ever hidden in the dark.
	var dark := ExtremeMode.daylight_for_time(t) > 1.35 or _weather_now == "storm" or ExtremeMode.fog_for_time(t) > 0.45
	HazardScript.glow_on = dark
	var night_event: bool = _env_fx != null and float(_env_fx.get("extreme_dark")) > 0.15
	_set_headlight(ExtremeMode.daylight_for_time(t) > 1.2 or _weather_now == "storm" or _weather_now == "rain" or night_event)


## A mistake ends the perfect-run challenge.
func _mistake() -> void:
	if _perfect_from >= 0.0 and not _perfect_broken:
		_perfect_broken = true
		popup.emit("নিখুঁত দৌড় ভাঙল", Color("C8C8C8"))


func _use_spare() -> void:
	spare -= 1
	spares_used += 1
	_grace = GRACE_TIME
	_break_combo()
	_mistake()
	GameManager.current_speed *= 0.85
	popup.emit("বেঁচে গেলে! আর কোনো সুযোগ নেই", Color("FFB02E"))
	if _camera_rig:
		_camera_rig.call("shake", 0.28, 5.0)
	_haptic(160)
	if _player and _player.has_method("soft_bump"):
		_player.call("soft_bump", null)
	powers_changed.emit()


func _set_headlight(on: bool) -> void:
	if _player == null:
		return
	if _headlight == null:
		if not on:
			return
		_headlight = SpotLight3D.new()
		_headlight.name = "ExtremeHeadlight"
		_headlight.light_color = Color(1.0, 0.95, 0.82)
		_headlight.light_energy = 0.0
		_headlight.spot_range = 70.0
		_headlight.spot_angle = 24.0
		_headlight.spot_attenuation = 0.6
		_headlight.shadow_enabled = false
		_headlight.position = Vector3(0.0, 1.5, -0.8)
		_headlight.rotation = Vector3(deg_to_rad(-9.0), 0.0, 0.0)
		_player.add_child(_headlight)
		_ride_lights = RideLightsScript.new()
		_ride_lights.call("setup", _player)
		_player.add_child(_ride_lights)
	_headlight.light_energy = move_toward(_headlight.light_energy, 3.2 if on else 0.0, 0.08)
	_headlight.visible = _headlight.light_energy > 0.01
	_ride_lights.call("set_amount", _headlight.light_energy / 3.2)


# =============================================================================
# Sky and weather
# =============================================================================

func _update_sky(force: bool) -> void:
	var t := curve_time()
	var weather := ExtremeMode.weather_for_time(t)
	if weather != _weather_now or force:
		_weather_now = weather
		ListenManager.run_weather = weather
		if _weather and _weather.is_inside_tree():
			_weather.call("set_weather", weather)
		elif _weather:
			_weather.call_deferred("set_weather", weather)
		if _audio:
			_audio.call("set_weather", weather)
	if _env_fx:
		var night_w := 0.0
		var ev: Dictionary = ExtremeEvents.at(t)
		if str(ev.get("kind", "")) == "night":
			night_w = clampf(minf(t - float(ev["start"]), float(ev["end"]) - t) / 3.0, 0.0, 1.0)
		var d := ExtremeMode.daylight_for_time(t)
		# Every night is properly dark (the headlights light the road); the
		# night event is darker still.
		_env_fx.set("extreme_dark", maxf(night_w, 0.55 * clampf(d - 1.0, 0.0, 1.0)))
		var look: Array = ExtremeMaps.theme_sky(ExtremeMaps.current_theme(), d)
		if not look.is_empty():
			# A season or a festival: its own sky (ExtremeMaps.theme_sky).
			_env_fx.call("apply_time_mix", look[0], look[1], look[2])
		elif d < 0.0:
			# A morning map theme: soft dawn light easing to noon.
			_env_fx.call("apply_time_mix", "morning", "noon", clampf(d + 1.0, 0.0, 1.0))
		elif d <= 1.0:
			_env_fx.call("apply_time_mix", "noon", "evening", d)
		else:
			_env_fx.call("apply_time_mix", "evening", "night", d - 1.0)
		var fog_now: float = float(_env_fx.get("extreme_fog"))
		_env_fx.set("extreme_fog", move_toward(fog_now, ExtremeMode.fog_for_time(t), 0.02))


func _update_lightning(delta: float) -> void:
	if _weather_now != "storm":
		return
	_flash_timer -= delta
	if _flash_timer > 0.0:
		return
	_flash_timer = randf_range(5.0, 9.0)
	if ExtremeMode.get_flash() and _env_fx:
		_env_fx.call("weather_flash", 0.85)
	if _camera_rig:
		_camera_rig.call("shake", 0.08, 3.0)
	get_tree().create_timer(0.6, false).timeout.connect(func() -> void:
		if is_inside_tree() and _audio:
			_audio.call("thunder"))


# =============================================================================
# End of the run
# =============================================================================

func _end_run() -> void:
	if _over:
		return
	_over = true
	_haptic(220)
	if _camera_rig:
		_camera_rig.call("shake", 0.35, 3.5)
	_show_shield(false)
	GameManager.extreme_speed_scale = 1.0
	GameManager.trigger_game_over()


func _on_game_over() -> void:
	_over = true
	if crash_reason.is_empty():
		crash_reason = "রান শেষ"
	score = int(GameManager.distance + bonus)
	var distance := int(GameManager.distance)
	var record := ExtremeMode.submit_run(ride, score, distance, run_time, difficulty)
	result = {
		"ride": ride,
		"score": score,
		"distance": distance,
		"time": run_time,
		"coins": coins,
		"near_misses": near_misses,
		"smashed": smashed,
		"max_multiplier": max_multiplier,
		"reason": crash_reason,
		"new_score": bool(record.get("score", false)),
		"new_distance": bool(record.get("distance", false)),
		"new_time": bool(record.get("time", false)),
		"before": record.get("before", {}),
		"phase": phase,
		"difficulty": difficulty,
		"events": events_seen,
		"perfect": perfect_runs,
		"spares_used": spares_used,
		"top_speed": ExtremeMode.display_speed(top_speed_seen, ride),
	}
	run_finished.emit(result)


func _haptic(ms: int) -> void:
	if ExtremeMode.get_haptics():
		Input.vibrate_handheld(ms)
