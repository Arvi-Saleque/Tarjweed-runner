extends Node3D
## Weather - the sky of a letter run: রোদ (sun), বৃষ্টি (rain) or ঝড় (storm).
## ListenManager picks the run's weather when it starts (WeatherChoice:
## Settings can fix one, otherwise the difficulty decides how wild it gets).
##
## Rain: falling drops around the runner, little splashes on the path, a grey
## sky, more mist and a soft rain sound. Storm: heavier slanted rain, leaves
## blowing across the path, and now and then a soft lightning flash with a
## far, quiet rumble. Never frightening: no loud thunder, no shaking screen.
##
## The drops are drawn in the world near the runner (who stays at x≈lane, z=0),
## so they cost the same on any track length. Low graphics: fewer drops, no
## splashes or leaves.

const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const WeatherChoice = preload("res://scripts/settings/weather_choice.gd")
const Chime = preload("res://scripts/world/chime.gd")
const RoadFX = preload("res://scripts/world/road_fx.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")

var _weather: String = ""
var _rain: CPUParticles3D
var _splash: CPUParticles3D
var _leaves: CPUParticles3D
var _sound: AudioStreamPlayer
var _flash_timer: float = 0.0
var _player: Node3D
## Extreme Adventure drives the weather itself (set_weather), with its own
## lightning; this node then ignores the letters game's weather choice.
var extreme_driven: bool = false


func _ready() -> void:
	add_to_group("weather")
	GameManager.game_started.connect(_on_game_started)
	GameManager.game_over_triggered.connect(_on_game_over)
	if GameManager.is_playing() and not extreme_driven:
		_apply(ListenManager.run_weather)
		_maybe_shower()


func _on_game_started() -> void:
	if extreme_driven:
		return
	_apply.call_deferred(ListenManager.run_weather)
	_maybe_shower.call_deferred()


var _showered := false


func _maybe_shower() -> void:
	if not _showered and WeatherChoice.in_breeze() and ListenManager.run_weather == WeatherChoice.SUN and WeatherChoice.get_choice() == WeatherChoice.AUTO:
		_showered = true
		_shower()


## A short shower on the way (3.17): it is sunny; clouds draw up, a little rain falls, and it grows clear again. Everything softly: no picture ever jumps.
const SHOWER := [3.0, 8.0]                 # after so many seconds, so long


func _shower() -> void:
	var env_fx := get_tree().get_first_node_in_group("environment_effects")
	var sky := func(f: float) -> void:
		if is_instance_valid(env_fx):
			env_fx.call("set_weather", 0.38 * f, 1.0 + 0.18 * f)
	var go := create_tween()
	go.tween_interval(SHOWER[0])
	go.tween_method(sky, 0.0, 1.0, 3.0)
	go.tween_callback(func() -> void:
		_build_rain(false)
		_rain.preprocess = 0.0             # (the first drops fall from above, they do not stand in the air at once)
		_rain.direction = Vector3(0.30, -1.0, 0.15)
		_sound.volume_db = -40.0
		create_tween().tween_property(_sound, "volume_db", -15.0, 1.6))
	go.tween_interval(SHOWER[1])
	go.tween_callback(func() -> void:
		for drops in [_rain, _splash]:
			if is_instance_valid(drops):
				drops.emitting = false
		if is_instance_valid(_sound):
			create_tween().tween_property(_sound, "volume_db", -40.0, 2.0))
	go.tween_method(sky, 1.0, 0.0, 4.0)
	go.tween_callback(_clear)


## Extreme: change the weather (sun, rain or storm) right now.
func set_weather(weather: String) -> void:
	_apply(weather)


func _on_game_over() -> void:
	if _sound:
		var tween := create_tween()
		tween.tween_property(_sound, "volume_db", -40.0, 1.2)


func _exit_tree() -> void:
	# The road materials are shared with the menus: leave them dry.
	RoadFX.set_wet(0.0)
	NatureMeshes.set_wet(0.0)
	RoadFX.set_lamp(0.0, 0.0)


func get_weather() -> String:
	return _weather


func _apply(weather: String) -> void:
	if weather == _weather and _rain != null:
		return
	var first := _weather.is_empty()
	_weather = weather
	_clear()
	if first:
		# A run that starts in the rain starts on a wet road.
		wetness = _wet_target() * 0.85
	var env_fx := get_tree().get_first_node_in_group("environment_effects")
	match weather:
		WeatherChoice.RAIN:
			_build_rain(false)
			if env_fx:
				env_fx.call("set_weather", 0.45, 1.25)
		WeatherChoice.STORM:
			_build_rain(true)
			_build_leaves()
			_flash_timer = randf_range(5.0, 8.0)
			if env_fx:
				env_fx.call("set_weather", 0.7, 1.45)
		_:
			if env_fx:
				env_fx.call("set_weather", 0.0, 1.0)


func _clear() -> void:
	for node in [_rain, _splash, _leaves, _sound]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	_rain = null
	_splash = null
	_leaves = null
	_sound = null


## How wet the ground is now: rises while it rains, dries slowly after.
var wetness: float = 0.0
var _wet_sent: float = -1.0
var _tint_timer: float = 0.0


func _wet_target() -> float:
	if _weather == WeatherChoice.STORM:
		return 1.0
	if _weather == WeatherChoice.RAIN:
		return 0.8
	return 0.0


## The sky near the horizon (the fog colour): what a wet road mirrors.
func _sky_tint() -> Color:
	var env_fx := get_tree().get_first_node_in_group("environment_effects")
	var env: Variant = env_fx.get("_environment") if env_fx else null
	if env is Environment and (env as Environment).fog_enabled:
		return (env as Environment).fog_light_color
	return Color(0.6, 0.66, 0.75)


func _update_wetness(delta: float) -> void:
	var target := _wet_target()
	var rate := 0.12 if target > wetness else 0.05
	wetness = move_toward(wetness, target, rate * delta)
	_tint_timer -= delta
	if absf(wetness - _wet_sent) > 0.004 or (wetness == target and _wet_sent != target) or (wetness > 0.0 and _tint_timer <= 0.0):
		_tint_timer = 0.5
		_wet_sent = wetness
		RoadFX.set_wet(wetness, _sky_tint())
		NatureMeshes.set_wet(wetness)


func _process(delta: float) -> void:
	_update_wetness(delta)
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null:
		# Follow the runner across the lanes (gently, so the rain doesn't jump).
		global_position.x = lerpf(global_position.x, _player.global_position.x, clampf(delta * 3.0, 0.0, 1.0))
		if extreme_driven:
			# Extreme's plane flies high: the rain starts over the plane, not
			# over the ground far below it.
			global_position.y = lerpf(global_position.y, maxf(_player.global_position.y, 0.0), clampf(delta * 3.0, 0.0, 1.0))
	if _weather != WeatherChoice.STORM or not GameManager.is_playing() or extreme_driven:
		return
	_flash_timer -= delta
	if _flash_timer <= 0.0:
		# Never over a letter being said: wait a moment and try again.
		if AudioManager.is_voice_ducked():
			_flash_timer = 1.0
			return
		_flash_timer = randf_range(12.0, 20.0)
		_lightning()


func _lightning() -> void:
	var env_fx := get_tree().get_first_node_in_group("environment_effects")
	if env_fx:
		# One soft glow, no flicker (calmer for young eyes).
		env_fx.call("weather_flash", 0.45)
	# The rumble comes a moment later, far away and quiet.
	get_tree().create_timer(0.9, false).timeout.connect(func():
		if is_inside_tree() and AudioManager.is_sfx_enabled():
			AudioManager.play_sfx(Chime.rumble(), 0.1))


# =============================================================================
# Building
# =============================================================================

func _build_rain(heavy: bool) -> void:
	var low := GraphicsSettings.get_level() == "low"
	_rain = CPUParticles3D.new()
	_rain.name = "Rain"
	var drop := BoxMesh.new()
	drop.size = Vector3(0.025, 0.55 if heavy else 0.42, 0.025)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.84, 0.91, 1.0, 0.42)
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	drop.material = mat
	_rain.mesh = drop
	var amount := 420 if heavy else 280
	if low:
		amount = amount / 3
	_rain.amount = amount
	_rain.lifetime = 0.85
	_rain.preprocess = 0.85
	_rain.local_coords = false
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	# Drops start in front of the runner only: none fall right past the
	# camera, where they used to show as big white bars.
	_rain.emission_box_extents = Vector3(9.0, 0.5, 18.0)
	_rain.position = Vector3(0.0, 13.0, -22.0)
	_rain.direction = Vector3(0.35, -1.0, 0.25) if heavy else Vector3(0.05, -1.0, 0.15)
	_rain.spread = 3.0
	_rain.gravity = Vector3(0.0, -6.0, 0.0)
	_rain.initial_velocity_min = 15.0
	_rain.initial_velocity_max = 19.0
	_rain.particle_flag_align_y = true
	_rain.visibility_aabb = AABB(Vector3(-12, -16, -26), Vector3(24, 20, 52))
	_rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_rain)

	if not low:
		_splash = CPUParticles3D.new()
		_splash.name = "Splashes"
		var ring := SphereMesh.new()
		ring.radius = 0.07
		ring.height = 0.03
		ring.radial_segments = 8
		ring.rings = 2
		var smat := StandardMaterial3D.new()
		smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smat.albedo_color = Color(0.9, 0.95, 1.0, 0.55)
		ring.material = smat
		_splash.mesh = ring
		_splash.amount = 90 if heavy else 60
		_splash.lifetime = 0.35
		_splash.local_coords = false
		_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		_splash.emission_box_extents = Vector3(3.4, 0.0, 14.0)
		_splash.position = Vector3(0.0, 0.06, -9.0)
		_splash.direction = Vector3.UP
		_splash.spread = 0.0
		_splash.gravity = Vector3.ZERO
		_splash.initial_velocity_min = 0.0
		_splash.initial_velocity_max = 0.0
		var grow := Curve.new()
		grow.add_point(Vector2(0.0, 0.3))
		grow.add_point(Vector2(1.0, 1.6))
		_splash.scale_amount_curve = grow
		_splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_splash)

	_sound = AudioStreamPlayer.new()
	_sound.name = "RainSound"
	_sound.stream = Chime.rain_loop(heavy)
	_sound.bus = "SFX"
	_sound.volume_db = -9.0 if heavy else -12.0
	add_child(_sound)
	if AudioManager.is_sfx_enabled():
		_sound.play()


func _build_leaves() -> void:
	if GraphicsSettings.get_level() == "low":
		return
	_leaves = CPUParticles3D.new()
	_leaves.name = "BlowingLeaves"
	var leaf := QuadMesh.new()
	leaf.size = Vector2(0.22, 0.14)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	leaf.material = mat
	_leaves.mesh = leaf
	_leaves.amount = 36
	_leaves.lifetime = 2.4
	_leaves.preprocess = 2.4
	_leaves.local_coords = false
	_leaves.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_leaves.emission_box_extents = Vector3(0.5, 1.4, 18.0)
	_leaves.position = Vector3(-8.0, 1.8, -12.0)
	_leaves.direction = Vector3(1.0, 0.15, 0.1)
	_leaves.spread = 18.0
	_leaves.gravity = Vector3(0.0, -0.6, 0.0)
	_leaves.initial_velocity_min = 5.0
	_leaves.initial_velocity_max = 8.0
	_leaves.angular_velocity_min = -300.0
	_leaves.angular_velocity_max = 300.0
	var colors := Gradient.new()
	colors.set_color(0, Color("5E8C2F"))
	colors.set_color(1, Color("B5862F"))
	_leaves.color_initial_ramp = colors
	_leaves.visibility_aabb = AABB(Vector3(-12, -4, -32), Vector3(30, 12, 44))
	_leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_leaves)
