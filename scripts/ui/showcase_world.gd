extends Node3D
## ShowcaseWorld - a small living 3D diorama for the home screen: the
## child's hero in the chosen car, bike or boat (or running), with the world
## gliding past, a soft sky, sun shadows and a slow cinematic camera.
##
##   car:    Cox's Bazar Marine Drive (palms, kerbs, the sea)
##   bike:   a village lane (round trees, bamboo, flowers)
##   boat:   Tanguar Haor (lilies, shapla, leaping fish)
##   runner: the village lane, the hero running
##
## Build it inside a SubViewport with own_world_3d (HomeDiorama does this)
## and call show_mode(). The world loops every PERIOD metres, so it can run
## for ever without new nodes.

const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const RoadFX = preload("res://scripts/world/road_fx.gd")
const JumpingFish = preload("res://scripts/world/jumping_fish.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const VehicleRigScript = preload("res://scripts/adventure/vehicle_rig.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const ThemeRegistryScript = preload("res://scripts/theme/theme_registry.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const PERIOD: float = 24.0
const SPEEDS := {"car": 7.0, "bike": 4.5, "boat": 3.0, "runner": 4.0, "plane": 6.0}
const PlaneRigScript = preload("res://scripts/adventure/plane_rig.gd")
## Where the camera sits and looks for each mode (the hero stays on the
## right of the screen, clear of the big play button).
const SHOTS := {
	"car": [Vector3(-3.0, 2.3, -9.4), Vector3(3.1, 0.55, 0.4)],
	"bike": [Vector3(-2.4, 1.9, -7.4), Vector3(1.9, 0.6, 0.3)],
	"boat": [Vector3(-3.4, 2.6, -10.0), Vector3(2.6, 0.45, 0.6)],
	"runner": [Vector3(-2.0, 1.7, -6.4), Vector3(1.6, 0.6, 0.3)],
	"plane": [Vector3(-3.2, 3.2, -8.0), Vector3(1.6, 1.9, 0.3)],
}
const COL_GRASS := Color("6DB34A")
## Only these kinds cast sun shadows in the picture.
const SHADOW_KINDS: Array[String] = ["kit_palm_tall", "kit_palm_bend", "kit_palm_short", "kit_round_tree_a", "kit_round_tree_b", "kit_bush_b", "kit_bush_leafy"]
const COL_SAND := Color("D2B886")
const COL_LANE := Color("C9A272")

var mode: String = ""
var _scroller: Node3D
var _actor: Node3D
var _rig: Node3D
var _camera: Camera3D
var _sun: DirectionalLight3D
var _env: Environment
var _time: float = 0.0
var _speed: float = 4.0
var _dolly: float = 0.0
var _clouds: Node3D


func _ready() -> void:
	_build_sky_and_light()
	_camera = Camera3D.new()
	_camera.fov = 40.0
	_camera.near = 0.1
	_camera.far = 260.0
	add_child(_camera)


## Builds the diorama for "car", "bike", "boat" or "runner".
func show_mode(new_mode: String) -> void:
	if new_mode == mode and _scroller != null:
		return
	mode = new_mode
	for node: Node in [_scroller, _actor]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	_scroller = Node3D.new()
	_scroller.name = "Scroller"
	add_child(_scroller)
	_speed = float(SPEEDS.get(mode, 4.0))
	match mode:
		AdventureMode.CAR:
			_build_marine_drive()
		AdventureMode.BOAT:
			_build_haor()
		_:
			_build_village_lane()
	_build_actor()
	_dolly = 1.0


func _process(delta: float) -> void:
	if _scroller == null:
		return
	_time += delta
	var travelled := _time * _speed
	_scroller.position.z = fposmod(travelled, PERIOD)
	if mode == AdventureMode.CAR:
		RoadFX.set_scroll(fposmod(travelled, 4000.0))
	# A slow cinematic drift; after a mode change the camera eases in.
	_dolly = maxf(0.0, _dolly - delta * 0.8)
	var ease_in := _dolly * _dolly * (3.0 - 2.0 * _dolly)
	var shot: Array = SHOTS.get(mode, SHOTS["runner"])
	var from: Vector3 = shot[0]
	var target: Vector3 = shot[1]
	var sway := Vector3(sin(_time * 0.21) * 0.45, sin(_time * 0.33) * 0.12, cos(_time * 0.17) * 0.3)
	var pull := Vector3(-1.2, 0.8, -2.6) * ease_in
	_camera.position = from + sway + pull
	_camera.look_at(target + Vector3(sin(_time * 0.27) * 0.1, 0.0, 0.0))
	if _clouds:
		_clouds.position.z = sin(_time * 0.03) * 18.0


# =============================================================================
# Sky, sun, colour
# =============================================================================

func _build_sky_and_light() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("2F7DCC")
	sky_material.sky_horizon_color = Color("A8D2EC")
	sky_material.ground_horizon_color = Color("A8D2EC")
	sky_material.sky_curve = 0.12
	sky_material.ground_bottom_color = Color("9DBFA0")
	sky_material.sun_angle_max = 20.0
	var sky := Sky.new()
	sky.sky_material = sky_material
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	_env.sky = sky
	# Same light recipe as the game (scenes/game.tscn), a touch warmer.
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.ambient_light_color = Color(0.78, 0.82, 0.86)
	_env.ambient_light_energy = 0.5
	_env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 1.0
	_env.tonemap_white = 6.0
	_env.fog_enabled = true
	_env.fog_light_color = Color(0.80, 0.87, 0.93)
	_env.fog_light_energy = 0.8
	_env.fog_density = 0.0035
	_env.fog_sky_affect = 0.0
	var world_env := WorldEnvironment.new()
	world_env.environment = _env
	add_child(world_env)

	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-38.0, 148.0, 0.0)
	_sun.light_color = Color("FFF1D8")
	_sun.light_energy = 1.15
	_sun.light_indirect_energy = 0.5
	_sun.shadow_enabled = GraphicsSettings.get_level() != "low"
	_sun.shadow_blur = 1.6
	_sun.directional_shadow_max_distance = 30.0
	add_child(_sun)

	# Big still ground under everything, so nothing ends in the sky.
	var base := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(400, 400)
	base.mesh = plane
	base.position = Vector3(0.0, -0.06, 0.0)
	base.material_override = _plain(Color("74B552"))
	base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(base)


# =============================================================================
# Places
# =============================================================================

func _build_marine_drive() -> void:
	# The road, kerbs and verge, long enough for every loop of the scroller.
	var length := PERIOD * 6.0
	var mid := PERIOD * 1.5
	_strip(Vector3(0.0, 0.0, mid), Vector2(8.0, length), RoadFX.asphalt())
	for side: float in [-1.0, 1.0]:
		var kerb := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.32, 0.18, length)
		kerb.mesh = box
		kerb.position = Vector3(side * 4.12, 0.09, mid)
		kerb.material_override = RoadFX.kerb()
		_scroller.add_child(kerb)
	_strip(Vector3(-9.78, 0.012, mid), Vector2(11.0, length), RoadFX.verge())
	_strip(Vector3(-40.0, 0.006, mid), Vector2(50.0, length), _ground("beach", COL_SAND))
	_strip(Vector3(10.0, 0.004, mid), Vector2(12.0, length), _ground("beach", COL_SAND))
	var sea := MeshInstance3D.new()
	var sea_plane := PlaneMesh.new()
	sea_plane.size = Vector2(200.0, 260.0)
	sea_plane.subdivide_width = 8
	sea_plane.subdivide_depth = 8
	sea.mesh = sea_plane
	sea.position = Vector3(115.0, 0.02, 40.0)
	var sea_material: Material = NatureFX.get_water_material("sea")
	sea.material_override = sea_material if sea_material != null else _plain(Color("2E8FB0"))
	sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sea)

	var rng := RandomNumberGenerator.new()
	rng.seed = 1971
	var items := {}
	# Palm avenue on both sides, flower beds by the kerb, trees behind.
	var z := 0.0
	while z < PERIOD:
		_put(items, ["kit_palm_tall", "kit_palm_bend", "kit_palm_tall"][rng.randi() % 3], Vector3(-rng.randf_range(6.6, 7.4), 0.0, z), rng.randf() * TAU, rng.randf_range(0.9, 1.1))
		_put(items, ["kit_palm_bend", "kit_palm_short", "kit_palm_tall"][rng.randi() % 3], Vector3(rng.randf_range(6.2, 8.0), 0.0, z + 3.5), rng.randf() * TAU, rng.randf_range(0.85, 1.05))
		_put(items, ["kit_bush_b", "kit_bush_leafy"][rng.randi() % 2], Vector3(-rng.randf_range(4.9, 5.4), 0.0, z + 1.5), rng.randf() * TAU, rng.randf_range(0.8, 1.0))
		for k in 3:
			_put(items, ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"][rng.randi() % 3], Vector3(-rng.randf_range(4.7, 5.9), 0.0, z + 2.5 + float(k) * 0.9), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		_put(items, ["kit_round_tree_a", "kit_round_tree_b", "kit_tree_small"][rng.randi() % 3], Vector3(-rng.randf_range(11.0, 20.0), 0.0, z + 4.0), rng.randf() * TAU, rng.randf_range(0.85, 1.15))
		_put(items, "kit_grass", Vector3(-rng.randf_range(4.6, 9.0), 0.0, z + 5.0), rng.randf() * TAU, 1.0)
		z += 8.0
	_put(items, "kit_krishnachura", Vector3(-14.0, 0.0, 6.0), 0.4, 1.0)
	_put(items, "kit_radhachura", Vector3(-17.5, 0.0, 18.0), 1.2, 0.95)
	_put(items, "kit_rock_1", Vector3(-34.0, -0.5, 10.0), 0.3, 3.2)
	_put(items, "kit_log", Vector3(10.5, 0.0, 12.0), 1.1, 1.0)
	_instance_items(items)
	_add_clouds(rng)


func _build_village_lane() -> void:
	var length := PERIOD * 6.0
	var mid := PERIOD * 1.5
	var lane_material: Material = NatureFX.get_road_material()
	_strip(Vector3(0.0, 0.0, mid), Vector2(3.6, length), lane_material if lane_material != null else _plain(COL_LANE))
	_strip(Vector3(-11.8, 0.004, mid), Vector2(20.0, length), _ground("guava", COL_GRASS))
	_strip(Vector3(11.8, 0.004, mid), Vector2(20.0, length), _ground("guava", COL_GRASS))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1952
	var items := {}
	var z := 0.0
	while z < PERIOD:
		_put(items, ["kit_round_tree_a", "kit_round_tree_b"][rng.randi() % 2], Vector3(-rng.randf_range(5.0, 7.5), 0.0, z), rng.randf() * TAU, rng.randf_range(0.8, 1.1))
		_put(items, ["kit_round_tree_b", "kit_tree_small", "kit_round_tree_a"][rng.randi() % 3], Vector3(rng.randf_range(4.5, 7.0), 0.0, z + 4.0), rng.randf() * TAU, rng.randf_range(0.8, 1.1))
		_put(items, ["kit_bush_b", "kit_bush_leafy"][rng.randi() % 2], Vector3(-rng.randf_range(2.4, 3.2), 0.0, z + 2.0), rng.randf() * TAU, rng.randf_range(0.7, 0.95))
		_put(items, "kit_bush_leafy", Vector3(rng.randf_range(2.4, 3.2), 0.0, z + 6.0), rng.randf() * TAU, rng.randf_range(0.7, 0.9))
		for k in 4:
			var side := -1.0 if k % 2 == 0 else 1.0
			_put(items, ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"][rng.randi() % 3], Vector3(side * rng.randf_range(2.2, 3.6), 0.0, z + float(k) * 1.8), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		_put(items, "kit_grass", Vector3(-rng.randf_range(2.1, 4.0), 0.0, z + 3.0), rng.randf() * TAU, 1.0)
		_put(items, "kit_grass", Vector3(rng.randf_range(2.1, 4.0), 0.0, z + 7.0), rng.randf() * TAU, 1.0)
		if int(z) % 16 == 0:
			_put(items, ["kit_round_tree_a", "kit_krishnachura", "kit_tree_small"][rng.randi() % 3], Vector3(-rng.randf_range(12.0, 22.0), 0.0, z + 5.0), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		else:
			_put(items, ["kit_round_tree_b", "kit_radhachura", "kit_tree_small"][rng.randi() % 3], Vector3(rng.randf_range(12.0, 22.0), 0.0, z + 1.0), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		z += 8.0
	_instance_items(items)
	_add_clouds(rng)


func _build_haor() -> void:
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(260.0, 260.0)
	plane.subdivide_width = 10
	plane.subdivide_depth = 10
	water.mesh = plane
	water.position = Vector3(0.0, -0.02, 40.0)
	var water_material: Material = NatureFX.get_water_material("haor")
	water.material_override = water_material if water_material != null else _plain(Color("2C8E9A"))
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2024
	var items := {}
	# Lily clusters with pink shapla on both sides of the boat's path.
	var z := 0.0
	while z < PERIOD:
		for side: float in [-1.0, 1.0]:
			var centre := Vector3(side * rng.randf_range(3.0, 8.0), 0.0, z + rng.randf_range(0.0, 4.0))
			for k in 6:
				var offset := Vector3(rng.randf_range(-1.4, 1.4), 0.03, rng.randf_range(-1.4, 1.4))
				_put(items, "kit_lily_large" if k % 2 == 0 else "kit_lily_small", centre + offset, rng.randf() * TAU, rng.randf_range(0.8, 1.2))
			if rng.randf() < 0.85:
				_put(items, "kit_shapla", centre + Vector3(rng.randf_range(-0.6, 0.6), 0.02, rng.randf_range(-0.6, 0.6)), rng.randf() * TAU, rng.randf_range(0.22, 0.3))
		z += 6.0
	# Small green islands with trees further out.
	for i in 3:
		var side := -1.0 if i % 2 == 0 else 1.0
		var pos := Vector3(side * rng.randf_range(14.0, 24.0), 0.0, float(i) * 8.0)
		var island := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.top_radius = rng.randf_range(3.5, 5.0)
		disc.bottom_radius = disc.top_radius + 0.6
		disc.height = 0.5
		disc.radial_segments = 20
		island.mesh = disc
		island.position = pos + Vector3(0.0, -0.1, 0.0)
		island.material_override = _plain(COL_GRASS)
		_scroller.add_child(island)
		_put(items, ["kit_round_tree_a", "kit_round_tree_b"][i % 2], pos + Vector3(0.0, 0.15, 0.0), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		_put(items, "kit_bush_leafy", pos + Vector3(1.6, 0.15, 1.0), rng.randf() * TAU, 0.9)
	_instance_items(items)
	_add_clouds(rng)
	for i in 2:
		var fish := Node3D.new()
		fish.name = "JumpingFish"
		fish.set_script(JumpingFish)
		fish.position = Vector3(-3.0 - float(i) * 2.5, 0.0, 3.0 + float(i) * 6.0)
		fish.rotation.y = 0.5 + float(i) * PI
		add_child(fish)


# =============================================================================
# The hero (and vehicle)
# =============================================================================

func _build_actor() -> void:
	_actor = Node3D.new()
	_actor.name = "Actor"
	add_child(_actor)
	var holder := Node3D.new()
	holder.name = "PlayerModel"
	_actor.add_child(holder)
	if mode == AdventureMode.PLANE:
		# The little plane over the village lane (the same one as in a run).
		var plane := PlaneRigScript.build_model(PlaneRigScript.get_plane(), PlaneRigScript.get_paint())
		if plane:
			holder.add_child(plane)
		holder.position.y = 1.9
		return
	var hero := _load_hero()
	if hero:
		holder.add_child(hero)
	if mode == AdventureMode.RUNNER:
		_play_anim(hero, ["Running_A", "Running_B", "Run"])
		return
	_play_anim(hero, ["Idle"])
	var info := VehicleCatalog.get_info(mode, VehicleCatalog.get_selected(mode)).duplicate()
	info.merge(VehicleCatalog.get_look(mode, VehicleCatalog.get_selected(mode)), true)
	info["mode"] = mode
	_rig = VehicleRigScript.new()
	_rig.set("preview_speed", _speed)
	_rig.call("setup", null, holder, info)


func _load_hero() -> Node3D:
	var outfit := HeroProfile.get_outfit()
	var profile: Dictionary = ThemeRegistryScript.NATURE_PLAYER_VARIANTS.get(outfit, {})
	var scene_path := str(profile.get("base_scene_path", ""))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return null
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return null
	var hero := packed.instantiate() as Node3D
	if hero == null:
		return null
	PlayerOutfits.apply(hero, outfit, HeroProfile.get_color_index())
	hero.rotation.y = PI
	var player_profile: Dictionary = ThemeRegistryScript.get_profile().get("player", {})
	hero.scale = Vector3.ONE * float(player_profile.get("visual_scale", 0.44))
	return hero


func _play_anim(hero: Node3D, names: Array[String]) -> void:
	if hero == null:
		return
	for node: Node in hero.find_children("*", "AnimationPlayer", true, false):
		var player := node as AnimationPlayer
		for wanted in names:
			for anim_name in player.get_animation_list():
				if str(anim_name) == wanted or str(anim_name).ends_with("/" + wanted):
					var anim := player.get_animation(anim_name)
					if anim:
						anim.loop_mode = Animation.LOOP_LINEAR
					player.play(anim_name)
					return


# =============================================================================
# Helpers
# =============================================================================

func _strip(at: Vector3, size: Vector2, material: Material) -> void:
	var strip := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	strip.mesh = plane
	strip.position = at
	strip.material_override = material
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_scroller.add_child(strip)


## Adds one prop to the list, repeated for every loop of the scroller.
func _put(items: Dictionary, kind: String, pos: Vector3, yaw: float, scale_value: float) -> void:
	if not KitMeshes.has_kind(kind):
		return
	if not items.has(kind):
		items[kind] = []
	for copy in range(-1, 4):
		var turn := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * scale_value)
		(items[kind] as Array).append(Transform3D(turn, pos + Vector3(0.0, 0.0, float(copy) * PERIOD)))


func _instance_items(items: Dictionary) -> void:
	for kind: String in items.keys():
		var list: Array = items[kind]
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.use_colors = true
		multimesh.mesh = KitMeshes.get_mesh(kind)
		multimesh.instance_count = list.size()
		for i in list.size():
			multimesh.set_instance_transform(i, list[i])
			multimesh.set_instance_color(i, Color.WHITE)
		var instance := MultiMeshInstance3D.new()
		instance.name = "Kit_%s" % kind
		instance.multimesh = multimesh
		var material: Material = NatureFX.get_prop_material(kind)
		if material != null:
			instance.material_override = material
		instance.visibility_range_end = 110.0
		# Small plants and anything far from the hero cast no shadow (the
		# shadow pass would draw them all a second time).
		if KitMeshes.NO_SHADOW_KINDS.has(kind) or not SHADOW_KINDS.has(kind):
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_scroller.add_child(instance)


func _add_clouds(rng: RandomNumberGenerator) -> void:
	if _clouds and is_instance_valid(_clouds):
		_clouds.queue_free()
	var sky := Node3D.new()
	sky.name = "Clouds"
	add_child(sky)
	_clouds = sky
	for i in 7:
		var kind: String = ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][i % 4]
		if not KitMeshes.has_kind(kind):
			continue
		var cloud := MeshInstance3D.new()
		cloud.mesh = KitMeshes.get_mesh(kind)
		var side := -1.0 if i % 2 == 0 else 1.0
		cloud.position = Vector3(side * rng.randf_range(25.0, 70.0), rng.randf_range(18.0, 30.0), rng.randf_range(20.0, 120.0))
		cloud.rotation.y = rng.randf() * TAU
		cloud.scale = Vector3.ONE * rng.randf_range(2.0, 3.4)
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sky.add_child(cloud)


func _plain(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	material.metallic_specular = 0.1
	return material


func _ground(place: String, fallback: Color) -> Material:
	var material: Material = NatureFX.get_place_ground_material(place)
	return material if material != null else _plain(fallback)
