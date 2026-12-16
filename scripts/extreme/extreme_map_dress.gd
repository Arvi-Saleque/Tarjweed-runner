extends RefCounted
## ExtremeMapDress - the scenery of Extreme's new maps (Extreme only: the
## letters game never builds these places). One chunk at a time, like
## VillageScenery: everything is batched into one MultiMesh per model.
##
## The models are free CC0 kits: Kenney (Nature, Fantasy Town, Racing,
## Food, Pirate kits) and Quaternius (Nature MegaKit, clouds), plus the
## world's own village models (VillageMeshes, PlaceMeshes, WaterMeshes)
## where a place already has them (mangroves, haystacks, tin houses).
##
##   mustard           yellow mustard fields, haystacks, date palms, a tin-roof farm
##   mahasthangarh     brick ruins of an old citadel: walls, arches, pillars, steps
##   padma             the river on both sides, lamp posts and the long bridge
##   karnaphuli        port lights, the river on one side, green hills on the other
##   madhupur          pineapple beds under sal forest
##   kaptai            the blue lake on one side, steep rock hills on the other
##   sundarbans_canal  a muddy tidal canal between mangroves
##   st_martin         turquoise sea, coral rocks, sand and coconut palms
##   sajek             a sea of cloud below, green ridges and peaks around

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const VillageScenery = preload("res://scripts/world/village_scenery.gd")
const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const KIT := "res://assets/premium/environment/kenney_maps/"
const MEGA := "res://assets/world/quaternius_nature/"
const SKY := "res://assets/premium/environment/quaternius_sky/"
const BRICK := Color(0.74, 0.38, 0.25)
const BRICK_DARK := Color(0.58, 0.29, 0.2)

## Model key -> [file, {material name: colour}].
const MODELS := {
	"flower_y_a": [KIT + "k_flower_yellowA.glb", {}],
	"flower_y_b": [KIT + "k_flower_yellowB.glb", {}],
	"flower_y_c": [KIT + "k_flower_yellowC.glb", {}],
	"bush_large": [KIT + "k_plant_bushLarge.glb", {}],
	"palm_tall": [KIT + "k_tree_palmTall.glb", {}],
	"palm_long": [KIT + "pk_palm_detailed_long.glb", {}],
	"fence": [KIT + "k_fence_simple.glb", {}],
	"log_stack": [KIT + "k_log_stack.glb", {}],
	"cart": [KIT + "ft_cart.glb", {}],
	"wall": [KIT + "ft_wall.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_broken": [KIT + "ft_wallBroken.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_half": [KIT + "ft_wallHalf.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_arch": [KIT + "ft_wallArch.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"pillar": [KIT + "ft_pillarStone.glb", {"stone": Color(0.82, 0.6, 0.46), "stoneDark": BRICK}],
	"stairs": [KIT + "ft_stairsStone.glb", {"stone": BRICK, "stoneDark": BRICK_DARK}],
	"stall": [KIT + "ft_stall.glb", {}],
	"lantern": [KIT + "ft_lantern.glb", {}],
	"rock_wide": [KIT + "ft_rockWide.glb", {}],
	"rock_large": [KIT + "ft_rockLarge.glb", {}],
	"lamp_modern": [KIT + "rk_lightPostModern.glb", {"grey": Color(0.55, 0.58, 0.62)}],
	"lamp_large": [KIT + "rk_lightPostLarge.glb", {}],
	"rail_double": [KIT + "rk_railDouble.glb", {}],
	"barrier": [KIT + "rk_barrierWall.glb", {}],
	"overhead": [KIT + "rk_overheadLights.glb", {}],
	"pineapple": [KIT + "fk_pineapple.glb", {}],
	"cliff_rock": [KIT + "k_cliff_large_rock.glb", {}],
	"cliff_block": [KIT + "k_cliff_block_rock.glb", {}],
	"stone_a": [KIT + "k_stone_tallA.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	"stone_c": [KIT + "k_stone_tallC.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	"stone_f": [KIT + "k_stone_tallF.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	"rock_b": [KIT + "k_rock_largeB.glb", {}],
	"rock_d": [KIT + "k_rock_largeD.glb", {}],
	"bamboo": [KIT + "k_crops_bambooStageB.glb", {}],
	"bamboo_young": [KIT + "k_crops_bambooStageA.glb", {}],
	"coral_big": [KIT + "pk_formationLarge_rock.glb", {}],
	"coral": [KIT + "pk_formation_rock.glb", {}],
	"dinghy": [KIT + "pk_boat_small.glb", {}],
	"tree_common_1": [MEGA + "trees/CommonTree_1.gltf", {}],
	"tree_common_2": [MEGA + "trees/CommonTree_2.gltf", {}],
	"bush_common": [MEGA + "plants/Bush_Common.gltf", {}],
	"bush_flowers": [MEGA + "plants/Bush_Common_Flowers.gltf", {}],
	"grass_tall": [MEGA + "plants/Grass_Common_Tall.gltf", {}],
	"fern": [MEGA + "plants/Fern_1.gltf", {}],
	"rock_mega_1": [MEGA + "rocks/Rock_Medium_1.gltf", {}],
	"rock_mega_2": [MEGA + "rocks/Rock_Medium_2.gltf", {}],
	"cloud_1": [SKY + "cloud_1.glb", {}],
	"cloud_3": [SKY + "cloud_3.glb", {}],
	"cloud_5": [SKY + "cloud_5.glb", {}],
	"cloud_8": [SKY + "cloud_8.glb", {}],
}
## Kenney kits ship very pale material colours (they look washed out and
## blue-white under our sun), so their materials are repainted by name.
const KENNEY_PALETTE := {
	"grass": Color(0.32, 0.55, 0.2),
	"leafsGreen": Color(0.24, 0.5, 0.18),
	"leaves": Color(0.28, 0.52, 0.22),
	"colorYellow": Color(0.98, 0.78, 0.1),
	"yellow": Color(0.8, 0.58, 0.14),
	"green": Color(0.22, 0.46, 0.16),
	"woodBark": Color(0.44, 0.3, 0.2),
	"wood": Color(0.6, 0.42, 0.26),
	"woodDark": Color(0.42, 0.28, 0.18),
	"woodInner": Color(0.84, 0.68, 0.48),
	"stone": Color(0.6, 0.6, 0.57),
	"stoneDark": Color(0.44, 0.44, 0.43),
	"dirt": Color(0.55, 0.4, 0.27),
	"sand": Color(0.9, 0.82, 0.62),
	"grey": Color(0.64, 0.66, 0.68),
	"red": Color(0.78, 0.2, 0.17),
	"roof": Color(0.42, 0.25, 0.2),
	"pylon": Color(0.86, 0.7, 0.2),
}
const CLOUD_KEYS: Array[String] = ["cloud_1", "cloud_3", "cloud_5", "cloud_8"]
## Tall things seen from further away.
const FAR_KEYS: Array[String] = ["tree_common_1", "tree_common_2", "palm_tall", "palm_long", "cliff_rock", "stone_a", "stone_c", "stone_f", "lamp_modern", "lamp_large", "cloud_1", "cloud_3", "cloud_5", "cloud_8", "coral_big"]

## Side ground colours (painted ground in NatureFX style) for land maps.
const GROUND := {
	"mustard": Color(0.78, 0.68, 0.18),
	"mahasthangarh": Color(0.52, 0.55, 0.28),
	"padma": Color(0.74, 0.68, 0.52),
	"karnaphuli": Color(0.36, 0.5, 0.26),
	"madhupur": Color(0.33, 0.47, 0.2),
	"kaptai": Color(0.34, 0.5, 0.22),
}
## Water colours [deep, shallow, far].
const WATER := {
	"padma": [Color(0.12, 0.3, 0.36), Color(0.3, 0.46, 0.46), Color(0.42, 0.58, 0.66)],
	"karnaphuli": [Color(0.1, 0.26, 0.32), Color(0.24, 0.4, 0.42), Color(0.36, 0.52, 0.6)],
	"kaptai": [Color(0.04, 0.3, 0.42), Color(0.12, 0.5, 0.58), Color(0.3, 0.55, 0.72)],
	"sundarbans_canal": [Color(0.06, 0.17, 0.13), Color(0.16, 0.28, 0.2), Color(0.3, 0.42, 0.4)],
	"st_martin": [Color(0.02, 0.38, 0.5), Color(0.1, 0.66, 0.68), Color(0.24, 0.6, 0.8)],
}

static var _meshes: Dictionary = {}
static var _sizes: Dictionary = {}
static var _mats: Dictionary = {}


static func handles(scene: String) -> bool:
	return ExtremeMaps.is_new_scene(scene)


# =============================================================================
# Ground
# =============================================================================

## The ground beside the path (and the path itself for the plane).
static func ground(chunk: Node3D, scene: String, chunk_length: float, path_width: float) -> void:
	var half := path_width * 0.5
	match scene:
		"sajek":
			_cloud_sea(chunk, chunk_length)
		"padma":
			_plane(chunk, -120.0, -half - 3.0, chunk_length, -0.35, water_material(scene))
			_plane(chunk, half + 3.0, 120.0, chunk_length, -0.35, water_material(scene))
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 3.2), chunk_length, -0.05, ground_material(scene))
		"karnaphuli":
			_plane(chunk, half + 4.0, 120.0, chunk_length, -0.35, water_material(scene))
			_plane(chunk, half, half + 4.2, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
		"kaptai":
			_plane(chunk, -120.0, -half - 2.0, chunk_length, -0.4, water_material(scene))
			_plane(chunk, -half - 2.2, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, 60.0, chunk_length, -0.05, ground_material(scene))
		"sundarbans_canal", "st_martin":
			_plane(chunk, -120.0, -half, chunk_length, -0.12, water_material(scene))
			_plane(chunk, half, 120.0, chunk_length, -0.12, water_material(scene))
		_:
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, 60.0, chunk_length, -0.05, ground_material(scene))


static func _plane(chunk: Node3D, x_a: float, x_b: float, chunk_length: float, y: float, mat: Material) -> void:
	PlaceScenery._add_plane(chunk, "MapGround", minf(x_a, x_b), maxf(x_a, x_b), chunk_length, y, mat)


static func ground_material(scene: String) -> Material:
	var key := "ground_" + scene
	if _mats.has(key):
		return _mats[key]
	var base: Color = GROUND.get(scene, Color(0.4, 0.55, 0.25))
	var mat: Material
	var painted := NatureFX.get_grass_material()
	if painted is ShaderMaterial:
		var sm := (painted as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("color_a", base.darkened(0.12))
		sm.set_shader_parameter("color_b", base.lightened(0.1))
		sm.set_shader_parameter("color_c", base.lerp(Color(0.62, 0.55, 0.32), 0.45))
		mat = sm
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = base
		plain.roughness = 1.0
		mat = plain
	_mats[key] = mat
	return mat


## Water of a map (the path on water maps, the river or lake beside it).
static func water_material(scene: String) -> Material:
	var key := "water_" + scene
	if _mats.has(key):
		return _mats[key]
	var cols: Array = WATER.get(scene, WATER["padma"])
	var mat: Material
	var fancy := NatureFX.get_water_material("haor")
	if fancy is ShaderMaterial:
		var sm := (fancy as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("deep_color", cols[0])
		sm.set_shader_parameter("shallow_color", cols[1])
		sm.set_shader_parameter("far_color", cols[2])
		if scene == "st_martin":
			sm.set_shader_parameter("crest_amount", 0.7)
			sm.set_shader_parameter("reflect_amount", 0.25)
		mat = sm
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = (cols[1] as Color)
		plain.roughness = 0.25
		plain.metallic = 0.1
		mat = plain
	_mats[key] = mat
	return mat


## Sajek: a soft white sea of cloud far below the plane.
static func _cloud_sea(chunk: Node3D, chunk_length: float) -> void:
	var mat: StandardMaterial3D = _mats.get("cloud_sea")
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.42, 0.62)
		mat.roughness = 1.0
		# Soft patches, so the sea of cloud reads as cloud and not as a white
		# floor (one small noise texture, laid on in world space so the
		# chunks join without a seam).
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = 0.012
		noise.fractal_octaves = 3
		var ramp := Gradient.new()
		ramp.set_color(0, Color(0.5, 0.52, 0.6))
		ramp.set_color(1, Color(1.0, 1.0, 1.0))
		var tex := NoiseTexture2D.new()
		tex.width = 256
		tex.height = 256
		tex.seamless = true
		tex.noise = noise
		tex.color_ramp = ramp
		mat.albedo_texture = tex
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.025, 0.025, 0.025)
		_mats["cloud_sea"] = mat
	PlaceScenery._add_plane(chunk, "CloudSea", -140.0, 140.0, chunk_length, -4.0, mat)


# =============================================================================
# Scenery
# =============================================================================

static func dress(chunk: Node3D, scene: String, chunk_length: float) -> void:
	var root := Node3D.new()
	root.name = "MapDress"
	chunk.add_child(root)
	var idx: int = int(chunk.get("chunk_index"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s_%d" % [scene, idx])
	var level: String = GraphicsSettings.get_level()
	var rich: float = 1.0 if level == "high" else (0.75 if level == "medium" else 0.5)
	var plan := {}
	var village := {"items": {}, "clear": [], "occupied": [], "boats": [], "animals": []}
	var L := chunk_length
	_current_root = root
	match scene:
		"mustard":
			_mustard(plan, village, rng, L, idx, rich)
		"mahasthangarh":
			_ruins(plan, village, rng, L, idx, rich)
		"padma":
			_padma(plan, village, rng, L, idx, rich)
		"karnaphuli":
			_karnaphuli(plan, village, rng, L, idx, rich)
		"madhupur":
			_madhupur(plan, village, rng, L, idx, rich)
		"kaptai":
			_kaptai(plan, village, rng, L, idx, rich)
		"sundarbans_canal":
			_mangroves(plan, village, rng, L, idx, rich)
		"st_martin":
			_st_martin(plan, village, rng, L, idx, rich)
		"sajek":
			_sajek(plan, village, rng, L, idx, rich)
	_build(root, plan, level)
	if not (village["items"] as Dictionary).is_empty():
		var profile: Dictionary = VillageScenery.PROFILES.get(level, VillageScenery.PROFILES["medium"])
		VillageScenery._build_instances(root, village, L, profile)


static func _z(rng: RandomNumberGenerator, L: float) -> float:
	return -rng.randf_range(0.0, L)


static func _v(village: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float) -> void:
	PlaceScenery._add(village, kind, pos, yaw, scale)


# --- Mustard fields ------------------------------------------------------------

static func _mustard(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# A low earth bank by the path, then the field: flowers thick near
		# the path, thinner further out (the painted ground is the field).
		var n := int(46 * rich)
		for i in n:
			var x := side * (4.7 + pow(rng.randf(), 1.6) * 24.0)
			var key: String = ["flower_y_a", "flower_y_b", "flower_y_c"][rng.randi() % 3]
			_put(plan, key, Vector3(x, 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.45, 0.75))
		if rng.randf() < 0.55:
			_v(village, "haystack", Vector3(side * rng.randf_range(9.0, 18.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		if rng.randf() < 0.5:
			_v(village, "taal", Vector3(side * rng.randf_range(12.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		# A line of village trees far behind the field.
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(34.0, 46.0), 0.0, -L * (float(i) + rng.randf()) / 3.0), rng.randf() * TAU, rng.randf_range(6.0, 8.5))
		if posmod(idx + (0 if side < 0 else 3), 6) == 0:
			var hz := -L * 0.5
			_v(village, "house_tin", Vector3(side * 24.0, 0.0, hz), PI * 0.5 * -side, 1.0)
			_put(plan, "cart", Vector3(side * 20.5, 0.0, hz + 3.0), rng.randf() * TAU, 1.3)
		if rng.randf() < 0.35:
			_put(plan, "fence", Vector3(side * 5.6, 0.0, _z(rng, L)), PI * 0.5, 0.9)


# --- Mahasthangarh ruins -------------------------------------------------------

static func _ruins(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# The citadel's old brick walls run along the path, broken here and there.
		var z := 0.0
		while z > -L:
			var key: String = ["wall", "wall_broken", "wall_half", "wall_broken", "wall_arch"][rng.randi() % 5]
			_put(plan, key, Vector3(side * 7.2, 0.0, z - 1.0), PI * 0.5, rng.randf_range(2.6, 3.2))
			z -= rng.randf_range(2.1, 2.6)
		# Pillars, brick steps and fallen stones inside the walls.
		if rng.randf() < 0.7:
			_put(plan, "pillar", Vector3(side * rng.randf_range(5.0, 6.2), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.2, 3.0))
		if rng.randf() < 0.45:
			_put(plan, "stairs", Vector3(side * rng.randf_range(10.0, 14.0), 0.0, _z(rng, L)), (0.0 if side < 0 else PI) + PI * 0.5, rng.randf_range(1.6, 2.2))
		# A second, higher wall ring behind, then old trees on the mound.
		for i in 2:
			var key: String = ["wall", "wall_arch", "wall"][rng.randi() % 3]
			_put(plan, key, Vector3(side * rng.randf_range(15.0, 18.0), 0.0, -L * (float(i) + rng.randf()) * 0.5), PI * 0.5 + rng.randf_range(-0.2, 0.2), rng.randf_range(3.5, 4.5))
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(20.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 9.0))
		for i in int(8 * rich):
			_put(plan, ["grass_tall", "fern", "bush_common"][rng.randi() % 3], Vector3(side * rng.randf_range(4.4, 6.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.9))
		if rng.randf() < 0.4:
			_put(plan, "rock_wide", Vector3(side * rng.randf_range(8.5, 13.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))


# --- Padma river -------------------------------------------------------------

static func _padma(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Lamp posts every 20 m on both sides (lined up across the road).
		_put(plan, "lamp_modern", Vector3(side * 5.2, 0.0, -L * 0.5), PI * 0.5 * side, 4.6)
		# Sand bars (char) with kash grass far out in the river.
		if posmod(idx + (1 if side > 0 else 4), 5) == 0:
			var cx := side * rng.randf_range(30.0, 55.0)
			_put(plan, "rock_wide", Vector3(cx, -0.9, -L * 0.5), rng.randf() * TAU, 1.6)
			for i in int(8 * rich):
				_v(village, "kash", Vector3(cx + rng.randf_range(-6.0, 6.0), -0.3, -L * 0.5 + rng.randf_range(-7.0, 7.0)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		if rng.randf() < 0.22:
			_v(village, "sail_boat", Vector3(side * rng.randf_range(22.0, 60.0), -0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
		for i in int(5 * rich):
			_v(village, "kash", Vector3(side * rng.randf_range(4.8, 6.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.0))


# --- Karnaphuli ---------------------------------------------------------------

static func _karnaphuli(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# The river and the port on the right, the hills of Chattogram on the left.
	_put(plan, "lamp_large", Vector3(5.4, 0.0, -L * 0.5), -PI * 0.5, 5.2)
	_put(plan, "lamp_large", Vector3(-5.4, 0.0, -L * 0.5), PI * 0.5, 5.2)
	if posmod(idx, 3) == 0:
		_put(plan, "overhead", Vector3(0.0, 0.0, -L * 0.25), 0.0, 6.2)
	if rng.randf() < 0.35:
		_v(village, "sea_boat", Vector3(rng.randf_range(16.0, 50.0), -0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.2, 1.7))
	if posmod(idx, 2) == 0:
		_v(village, "tea_hill", Vector3(-rng.randf_range(36.0, 48.0), -1.5, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
	for i in 3:
		_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(-rng.randf_range(8.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
	for i in int(6 * rich):
		_put(plan, ["bush_common", "grass_tall"][rng.randi() % 2], Vector3(-rng.randf_range(5.0, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 1.0))
	_put(plan, "barrier", Vector3(5.0, 0.0, -L * 0.25), PI * 0.5, 0.9)
	_put(plan, "barrier", Vector3(5.0, 0.0, -L * 0.75), PI * 0.5, 0.9)


# --- Madhupur -----------------------------------------------------------------

static func _madhupur(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Pineapple beds in rows beside the path.
		var rows := [5.2, 6.6, 8.0, 9.4, 10.8] if rich > 0.6 else [5.4, 7.4, 9.4]
		for x: float in rows:
			var z := -rng.randf_range(0.2, 1.2)
			while z > -L:
				_put(plan, "pineapple", Vector3(side * (x + rng.randf_range(-0.15, 0.15)), 0.0, z), rng.randf() * TAU, rng.randf_range(0.7, 0.9))
				z -= rng.randf_range(1.3, 1.7)
		# The sal forest behind them: tall straight trees, ferns under them.
		for i in 5:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(14.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.5, 10.0))
		for i in int(6 * rich):
			_put(plan, ["fern", "bush_common"][rng.randi() % 2], Vector3(side * rng.randf_range(12.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.1))
		if rng.randf() < 0.3:
			_put(plan, "log_stack", Vector3(side * rng.randf_range(12.0, 13.5), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)
		if rng.randf() < 0.25:
			_v(village, "bamboo", Vector3(side * rng.randf_range(13.0, 18.0), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)


# --- Kaptai -------------------------------------------------------------------

static func _kaptai(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Left: the lake, its little islands and a boat. Right: steep rock hills.
	if posmod(idx, 4) == 1:
		var ix := -rng.randf_range(26.0, 50.0)
		_v(village, "tea_hill", Vector3(ix, -2.2, -L * 0.5), rng.randf() * TAU, rng.randf_range(0.6, 0.9))
	if rng.randf() < 0.3:
		_v(village, "boat", Vector3(-rng.randf_range(10.0, 30.0), -0.35, _z(rng, L)), rng.randf() * TAU, 1.2)
	for i in int(4 * rich):
		_put(plan, ["bush_common", "grass_tall"][rng.randi() % 2], Vector3(-rng.randf_range(4.4, 5.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))
	# The hill side: a rock face right by the road, then green tops.
	var z := 0.0
	while z > -L:
		var key: String = ["cliff_rock", "stone_a", "stone_c", "stone_f", "cliff_rock"][rng.randi() % 5]
		_put(plan, key, Vector3(rng.randf_range(6.2, 8.0), -0.2, z - 2.0), rng.randf() * TAU, rng.randf_range(5.0, 8.5))
		z -= rng.randf_range(3.2, 4.4)
	for i in 3:
		_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(rng.randf_range(11.0, 22.0), rng.randf_range(2.0, 5.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
	if posmod(idx, 2) == 0:
		_v(village, "tea_hill", Vector3(rng.randf_range(28.0, 40.0), -1.5, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.1, 1.5))
	if rng.randf() < 0.45:
		_put(plan, "bamboo", Vector3(rng.randf_range(4.6, 5.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.6, 3.4))


# --- Sundarbans canal ---------------------------------------------------------

static func _mangroves(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Mud banks with breathing roots, then the mangrove wall.
		_v(village, "bank_mud", Vector3(side * 6.2, -0.05, -L * 0.25), 0.0 if side < 0 else PI, 1.0)
		_v(village, "bank_mud", Vector3(side * 6.2, -0.05, -L * 0.75), 0.0 if side < 0 else PI, 1.0)
		for i in int(6 * rich):
			_v(village, "roots", Vector3(side * rng.randf_range(5.4, 8.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		for i in 4:
			var kind: String = ["sundari", "keora", "garan", "sundari"][rng.randi() % 4]
			_v(village, kind, Vector3(side * rng.randf_range(7.5, 16.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.3))
		for i in 2:
			_v(village, "golpata", Vector3(side * rng.randf_range(7.0, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 0.8))
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(18.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 8.5))


# --- St Martin ----------------------------------------------------------------

static func _st_martin(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Coral rocks in the shallow water near the lanes.
		for i in int(3 * rich) + 1:
			_put(plan, "coral", Vector3(side * rng.randf_range(5.2, 12.0), -0.4, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.6))
		if rng.randf() < 0.4:
			_put(plan, "coral_big", Vector3(side * rng.randf_range(14.0, 28.0), -0.6, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.6, 4.2))
		if rng.randf() < 0.18:
			_put(plan, "dinghy", Vector3(side * rng.randf_range(10.0, 25.0), -0.15, _z(rng, L)), rng.randf() * TAU, 0.9)
	# The island: a sand beach with coconut palms on the left every few chunks.
	if posmod(idx, 3) != 2:
		PlaceScenery._add_plane(_root_of(plan), "Sand", -42.0, -16.0, L, -0.02, _sand())
		for i in 3:
			_put(plan, ["palm_tall", "palm_long"][rng.randi() % 2], Vector3(-rng.randf_range(18.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
		_v(village, "coconut", Vector3(-rng.randf_range(20.0, 36.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
	if rng.randf() < 0.3:
		_v(village, "sea_boat", Vector3(rng.randf_range(18.0, 60.0), -0.3, _z(rng, L)), rng.randf() * TAU, 1.4)


static func _sand() -> Material:
	if not _mats.has("sand"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.93, 0.86, 0.68)
		m.roughness = 1.0
		_mats["sand"] = m
	return _mats["sand"]


# --- Sajek sky ----------------------------------------------------------------

static func _sajek(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Puffs on the cloud sea, ridges of green hills rising out of it on both
	# sides with trees on top, and rock peaks far away.
	for i in int(3 * rich) + 1:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(4.0, 60.0)
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(x, -4.4, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.6, 3.4))
	for side: float in [-1.0, 1.0]:
		# Far green ridges rising out of the cloud sea, well clear of the
		# lanes so the plane always stays the thing in front.
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(46.0, 58.0), -8.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.25))
		if posmod(idx + (1 if side < 0 else 0), 4) == 0:
			_v(village, "blue_hill", Vector3(side * rng.randf_range(64.0, 80.0), -12.0, -L * 0.5), 0.0 if side < 0 else PI, rng.randf_range(1.6, 2.1))
		if rng.randf() < 0.35:
			_put(plan, ["stone_a", "stone_c", "stone_f"][rng.randi() % 3], Vector3(side * rng.randf_range(34.0, 64.0), -8.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(14.0, 22.0))


# =============================================================================
# Batching
# =============================================================================

static var _current_root: Node3D


static func _root_of(_plan: Dictionary) -> Node3D:
	return _current_root


## One model at pos, yaw, `height` metres tall (keeps its proportions).
static func _put(plan: Dictionary, key: String, pos: Vector3, yaw: float, height: float) -> void:
	if not plan.has(key):
		plan[key] = []
	(plan[key] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * height), pos))


static func _build(root: Node3D, plan: Dictionary, level: String) -> void:
	var view := 95.0 if level == "low" else (130.0 if level == "medium" else 170.0)
	for key: String in plan:
		var xforms: Array = plan[key]
		var mesh := mesh_for(key)
		if mesh == null or xforms.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xforms.size()
		for i in xforms.size():
			mm.set_instance_transform(i, xforms[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Map_%s" % key
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if level == "high" and not OS.has_feature("mobile") and FAR_KEYS.has(key) and not CLOUD_KEYS.has(key):
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visibility_range_end = view if FAR_KEYS.has(key) else view * 0.6
		root.add_child(mmi)


## One mesh for a model key: every part merged, 1 m tall, centred on x/z,
## standing on y = 0; matte copies of its materials, recoloured by name.
static func mesh_for(key: String) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var spec: Array = MODELS.get(key, [])
	var mesh: ArrayMesh = null
	if not spec.is_empty() and ResourceLoader.exists(str(spec[0])):
		var scene := load(str(spec[0])) as PackedScene
		if scene != null:
			var node := scene.instantiate()
			var recolor: Dictionary = {}
			if str(spec[0]).begins_with(KIT):
				recolor = KENNEY_PALETTE.duplicate()
			recolor.merge(spec[1], true)
			mesh = _merge(node, recolor)
			node.free()
	_meshes[key] = mesh
	return mesh


static func _merge(node: Node, recolor: Dictionary) -> ArrayMesh:
	var parts: Array = []
	_collect(node, Transform3D.IDENTITY, parts)
	if parts.is_empty():
		return null
	var bb := AABB()
	var first := true
	for p: Array in parts:
		var b: AABB = (p[1] as Transform3D) * (p[0] as Mesh).get_aabb()
		bb = b if first else bb.merge(b)
		first = false
	var s := 1.0 / maxf(bb.size.y, 0.001)
	var fix := Transform3D(Basis().scaled(Vector3.ONE * s), Vector3(-(bb.position.x + bb.size.x * 0.5) * s, -bb.position.y * s, -(bb.position.z + bb.size.z * 0.5) * s))
	# One surface per material.
	var by_mat: Dictionary = {}
	var order: Array = []
	for p: Array in parts:
		var m: Mesh = p[0]
		for i in m.get_surface_count():
			var src: Material = m.surface_get_material(i)
			var mkey: Variant = src if src != null else "none"
			if not by_mat.has(mkey):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				by_mat[mkey] = st
				order.append(mkey)
			(by_mat[mkey] as SurfaceTool).append_from(m, i, fix * (p[1] as Transform3D))
	var out := ArrayMesh.new()
	for mkey: Variant in order:
		var st: SurfaceTool = by_mat[mkey]
		st.set_material(_matte(mkey as Material if mkey is Material else null, recolor))
		st.commit(out)
	return out


static func _collect(node: Node, xform: Transform3D, parts: Array) -> void:
	var here := xform
	if node is Node3D:
		here = xform * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).visible:
		parts.append([(node as MeshInstance3D).mesh, here])
	for child in node.get_children():
		_collect(child, here, parts)


static func _matte(src: Material, recolor: Dictionary) -> Material:
	if src == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.8, 0.8, 0.8)
		return m
	if not (src is StandardMaterial3D):
		return src
	var mat := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
	if mat.metallic > 0.5:
		mat.metallic = 0.0
		mat.roughness = 0.85
	if recolor.has(src.resource_name):
		mat.albedo_color = recolor[src.resource_name]
	return mat
