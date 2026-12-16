extends Node3D
## ExtremeStage - the 3D picture behind the Extreme Adventure start screen
## (ExtremeLaunch): the chosen ride parked on a wet road, its headlights on,
## under a sky that follows the chosen level (Hard: sunset, Extreme: dusk
## rain, Nightmare: a stormy night with lightning). The camera stands in
## front of the ride, low and to one side, and drifts slowly.
##
## It uses its own copies of the road materials, so the game's shared road
## (and the home screen behind) never turns wet or lit by this picture.

const RoadFX = preload("res://scripts/world/road_fx.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const RideLightsScript = preload("res://scripts/vfx/ride_lights.gd")
const ThemeRegistry = preload("res://scripts/theme/theme_registry.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PlaneRig = preload("res://scripts/extreme/plane_rig.gd")

## Sky, light and rain for each level: sky top, horizon, ground, sun colour,
## sun energy, ambient energy, rain (0..1), lightning, wet road.
const MOODS := {
	"hard": {"top": Color("2B3A67"), "horizon": Color("F08A4B"), "ground": Color("3A2630"), "sun": Color("FFB07A"), "sun_energy": 0.9, "ambient": 0.5, "rain": 0.0, "lightning": false, "wet": 0.45, "lamps": 0.6},
	"extreme": {"top": Color("1C2238"), "horizon": Color("7A4E6A"), "ground": Color("1E1A24"), "sun": Color("C9A0FF"), "sun_energy": 0.45, "ambient": 0.32, "rain": 0.7, "lightning": false, "wet": 1.0, "lamps": 0.9},
	"nightmare": {"top": Color("07090F"), "horizon": Color("2A2340"), "ground": Color("0C0B10"), "sun": Color("8FA6FF"), "sun_energy": 0.22, "ambient": 0.18, "rain": 1.0, "lightning": true, "wet": 1.0, "lamps": 1.0},
}
## Where the camera looks from (in front of the ride, low, to its right),
## and the point it looks at: a little to the right, so the ride sits in the
## clear middle of the screen between the left cards and the right panel.
const CAM_FROM := Vector3(3.4, 1.25, -6.6)
const CAM_AT := Vector3(0.2, 0.75, 0.6)

var _env: Environment
var _sky: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _rim: OmniLight3D
var _camera: Camera3D
var _road: ShaderMaterial
var _verge: ShaderMaterial
var _ride_root: Node3D
var _lights: Node3D
var _spot: SpotLight3D
var _rain: CPUParticles3D
var _flash: float = 0.0
var _next_flash: float = 2.5
var _time: float = 0.0
var _mood: Dictionary = MOODS["extreme"]
var _has_lamps: bool = true
## The road and its kerbs (hidden for the boat, which floats on _water).
var _road_parts: Array[Node3D] = []
var _water: MeshInstance3D
## The parked aircraft, so its propeller can turn slowly.
var _plane_model: Node3D
var _plane_prop: Node3D


func _ready() -> void:
	_build_world()
	_build_road()
	_build_roadside()
	_ride_root = Node3D.new()
	_ride_root.name = "Ride"
	add_child(_ride_root)
	_lights = Node3D.new()
	_lights.set_script(RideLightsScript)
	add_child(_lights)
	_lights.call("setup", self)
	_lights.set("lamp_material", _road)
	_spot = SpotLight3D.new()
	_spot.light_color = Color(1.0, 0.9, 0.74)
	_spot.spot_range = 22.0
	_spot.spot_angle = 26.0
	_spot.light_energy = 3.0
	_spot.position = Vector3(0, 0.9, -1.4)
	_spot.rotation_degrees = Vector3(-9, 0, 0)
	add_child(_spot)
	if GraphicsSettings.get_level() != "low":
		_build_rain()
	_camera = Camera3D.new()
	_camera.fov = 38.0
	add_child(_camera)
	_place_camera()
	set_mood("extreme")


func _process(delta: float) -> void:
	_time += delta
	_place_camera()
	if is_instance_valid(_plane_model) and _plane_prop:
		_plane_prop.rotation.z += delta * 9.0
	_lights.call("set_amount", float(_mood.get("lamps", 1.0)) if _has_lamps else 0.0)
	if bool(_mood.get("lightning", false)):
		_next_flash -= delta
		if _next_flash <= 0.0:
			_flash = 1.0
			_next_flash = randf_range(3.0, 6.5)
	_flash = maxf(0.0, _flash - delta * 3.2)
	var flicker := _flash * (0.6 + 0.4 * sin(_time * 60.0))
	_sun.light_energy = float(_mood.get("sun_energy", 0.5)) + flicker * 2.2
	_env.ambient_light_energy = float(_mood.get("ambient", 0.3)) + flicker * 0.8


func _place_camera() -> void:
	var drift := Vector3(sin(_time * 0.21) * 0.45, sin(_time * 0.33) * 0.08, cos(_time * 0.17) * 0.3)
	_camera.position = CAM_FROM + drift
	_camera.look_at(CAM_AT, Vector3.UP)


## The ride to show: a launcher ride id (runner, car, bike, boat, plane).
func show_ride(ride: String) -> void:
	for child in _ride_root.get_children():
		child.queue_free()
	_plane_model = null
	var model: Node3D = null
	# A runner has no lamps: only the road light shines.
	_has_lamps = ride != "runner" and ride != "boat"
	for part in _road_parts:
		part.visible = ride != "boat"
	if _water:
		_water.visible = ride == "boat"
	if ride == "runner":
		model = _hero()
		_lights.set("vehicle_node", null)
	elif ride == "plane":
		# The chosen aircraft, parked on the wet road like on a runway.
		model = PlaneRig.build_model(PlaneRig.get_plane(), PlaneRig.get_paint())
		model.rotation.y = PI * 0.06
		_plane_model = model
		var prop_name := str(PlaneRig.PLANES.get(PlaneRig.get_plane(), {}).get("prop_node", ""))
		_plane_prop = model.find_child(prop_name, true, false) as Node3D if not prop_name.is_empty() else null
		_has_lamps = false
		_lights.set("vehicle_node", null)
	else:
		var mode := ride
		var id := VehicleCatalog.get_selected(mode)
		var info := VehicleCatalog.get_info(mode, id).duplicate()
		info.merge(VehicleCatalog.get_look(mode, id), true)
		info["mode"] = mode
		# The Extreme look (Car Kit cars) even though the run hasn't begun.
		info["premium"] = true
		model = VehicleBuilder.build(info)
		if model != null and bool(model.get_meta("closed", false)) == false and mode != "boat":
			var hero := _hero()
			if hero != null:
				# Riders sit on bikes; the bike's own seat says where.
				var seat: Vector3 = model.get_meta("seat", Vector3(0, 0.8, 0))
				hero.position = seat - Vector3(0, 0.85, 0)
				model.add_child(hero)
	if model == null:
		return
	_ride_root.add_child(model)
	if ride == "plane":
		model.position.y = float(model.get_meta("half_height", 0.6)) + 0.02
	elif ride != "runner":
		_lights.set("vehicle_node", model)
	_verge.set_shader_parameter("wet", float(_mood.get("wet", 0.0)))


## The sky, light and rain for a level (hard, extreme, nightmare).
func set_mood(level: String) -> void:
	_mood = MOODS.get(level, MOODS["extreme"])
	_sky.sky_top_color = _mood["top"]
	_sky.sky_horizon_color = _mood["horizon"]
	_sky.ground_horizon_color = (_mood["horizon"] as Color).darkened(0.35)
	_sky.ground_bottom_color = _mood["ground"]
	_sun.light_color = _mood["sun"]
	_env.fog_light_color = (_mood["horizon"] as Color).darkened(0.25)
	_road.set_shader_parameter("wet", float(_mood["wet"]))
	_road.set_shader_parameter("sky_tint", _mood["horizon"])
	_verge.set_shader_parameter("wet", float(_mood["wet"]))
	if _rain:
		_rain.emitting = float(_mood["rain"]) > 0.0
		var drops := maxi(40, int(420.0 * float(_mood["rain"])))
		if _rain.amount != drops:
			_rain.amount = drops
	_flash = 0.0
	_next_flash = 1.2


func _hero() -> Node3D:
	var profile: Dictionary = ThemeRegistry.get_profile().get("player", {})
	var path := str(profile.get("base_scene_path", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var model := scene.instantiate() as Node3D
	if str(profile.get("style", "")) == "bd_outfit":
		PlayerOutfits.apply(model, str(profile.get("outfit", "")))
	model.rotation.y = PI
	# The same size as in a run.
	model.scale = Vector3.ONE * float(profile.get("visual_scale", 0.5))
	var anim := _find_anim(model)
	if anim:
		for name: String in ["idle", "Idle", "idle_loop"]:
			if anim.has_animation(name):
				anim.play(name)
				break
	return model


func _find_anim(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_anim(child)
		if found:
			return found
	return null


func _build_world() -> void:
	_sky = ProceduralSkyMaterial.new()
	_sky.sky_curve = 0.12
	_sky.ground_curve = 0.05
	_sky.sun_angle_max = 8.0
	var sky := Sky.new()
	sky.sky_material = _sky
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.ambient_light_energy = 0.3
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.tonemap_exposure = 1.05
	_env.fog_enabled = true
	_env.fog_density = 0.018
	_env.fog_sky_affect = 0.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.7
	_env.glow_bloom = 0.08
	var world_env := WorldEnvironment.new()
	world_env.environment = _env
	add_child(world_env)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-24, 150, 0)
	_sun.shadow_enabled = true
	add_child(_sun)
	# A warm light behind the ride, so its outline stands out of the dark.
	_rim = OmniLight3D.new()
	_rim.light_color = Color(1.0, 0.55, 0.25)
	_rim.light_energy = 2.4
	_rim.omni_range = 9.0
	_rim.position = Vector3(-1.5, 2.6, 4.2)
	add_child(_rim)


func _build_road() -> void:
	_road = RoadFX.asphalt().duplicate() as ShaderMaterial
	_verge = RoadFX.verge().duplicate() as ShaderMaterial
	var kerb := RoadFX.kerb().duplicate() as ShaderMaterial
	_road_parts.append(_strip(Vector3(0, 0, -20), Vector2(7.0, 90.0), _road))
	for side in [-1.0, 1.0]:
		_road_parts.append(_strip(Vector3(side * 3.75, 0.02, -20), Vector2(0.5, 90.0), kerb))
		_strip(Vector3(side * 14.0, -0.01, -20), Vector2(20.0, 90.0), _verge)
	# The haor water the boat floats on (the game's own water look).
	var water_mat := NatureFX.get_water_material("haor")
	if water_mat:
		_water = _strip(Vector3(0, 0.04, -20), Vector2(8.4, 90.0), water_mat.duplicate())
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = Color(0.12, 0.26, 0.3)
		plain.roughness = 0.08
		_water = _strip(Vector3(0, 0.04, -20), Vector2(8.4, 90.0), plain)
	_water.visible = false


## Quaternius MegaKit trees, bushes and rocks along both sides of the road,
## so the ride stands in a real place and not on a bare strip.
const ROADSIDE_TREES: Array[String] = [
	"res://assets/world/quaternius_nature/trees/CommonTree_1.gltf",
	"res://assets/world/quaternius_nature/trees/CommonTree_3.gltf",
	"res://assets/world/quaternius_nature/trees/CommonTree_5.gltf",
	"res://assets/world/quaternius_nature/trees/CommonTree_2.gltf",
]
const ROADSIDE_SMALL: Array[String] = [
	"res://assets/world/quaternius_nature/plants/Bush_Common_Flowers.gltf",
	"res://assets/world/quaternius_nature/plants/Bush_Common.gltf",
	"res://assets/world/quaternius_nature/rocks/Rock_Medium_3.gltf",
	"res://assets/world/quaternius_nature/rocks/Rock_Medium_1.gltf",
]


func _build_roadside() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var z := -2.0
	while z < 30.0:
		for side in [-1.0, 1.0]:
			var tree := _scenery(ROADSIDE_TREES[rng.randi() % ROADSIDE_TREES.size()])
			if tree:
				tree.position = Vector3(side * rng.randf_range(6.0, 10.5), 0, z + rng.randf_range(-1.5, 1.5))
				tree.rotation.y = rng.randf() * TAU
				tree.scale = Vector3.ONE * rng.randf_range(0.8, 1.15)
			var small := _scenery(ROADSIDE_SMALL[rng.randi() % ROADSIDE_SMALL.size()])
			if small:
				small.position = Vector3(side * rng.randf_range(4.4, 5.6), 0, z + rng.randf_range(0.0, 3.0))
				small.rotation.y = rng.randf() * TAU
				small.scale = Vector3.ONE * rng.randf_range(0.6, 0.9)
		z += rng.randf_range(4.5, 6.5)


func _scenery(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var node := scene.instantiate() as Node3D
	add_child(node)
	return node


func _strip(at: Vector3, size: Vector2, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	plane.subdivide_depth = 8
	mi.mesh = plane
	mi.material_override = material
	mi.position = at
	add_child(mi)
	return mi


func _build_rain() -> void:
	_rain = CPUParticles3D.new()
	_rain.amount = 420
	_rain.lifetime = 0.9
	_rain.preprocess = 1.0
	_rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain.emission_box_extents = Vector3(7, 0.2, 9)
	_rain.position = Vector3(0.5, 7.0, -4.0)
	_rain.direction = Vector3(0.08, -1, 0)
	_rain.spread = 2.0
	_rain.gravity = Vector3(0, -6, 0)
	_rain.initial_velocity_min = 10.0
	_rain.initial_velocity_max = 13.0
	var drop := QuadMesh.new()
	drop.size = Vector2(0.018, 0.42)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.8, 0.86, 1.0, 0.42)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	drop.material = mat
	_rain.mesh = drop
	add_child(_rain)
