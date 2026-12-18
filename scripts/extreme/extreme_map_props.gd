extends RefCounted
## ExtremeMapProps - the obstacles and the roadside pieces of the Phase 2
## Extreme maps, built from CC0 models (Kenney Nature, Fantasy Town, Racing,
## Food, Pirate and Watercraft kits; Quaternius airplanes, air balloon,
## clouds and the city bus), and
## the plane's obstacles in the sky: hot-air balloons, cloud walls, rock
## peaks rising out of the cloud sea, kites and the turbo rings.
##
## ExtremeProps.build() hands every kind it doesn't know to build_into().
## model() is also used by the map dressing (ExtremeMapDress) and the
## launcher's preview (ExtremeStage).

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const ExtremeMapDress = preload("res://scripts/extreme/extreme_map_dress.gd")

const KIT := "res://assets/premium/environment/kenney_maps/"
const SKY := "res://assets/premium/environment/quaternius_sky/"
## Phase 4's sky maps: Quaternius seagull, eagle, tall ship, cruise ship.
const SKY_MAPS := "res://assets/premium/environment/sky_maps/"
## The water (or street) under the Phase 4 sky maps: what stands up to
## block a height rises from here.
const SKY_WATER_Y := ExtremeMaps.SKY_WATER_Y
const SKY_STREET_Y := ExtremeMaps.SKY_STREET_Y
## Quaternius Nature MegaKit river stones (grey, textured).
const MEGA_ROCKS: Array[String] = [
	"res://assets/world/quaternius_nature/rocks/Rock_Medium_1.gltf",
	"res://assets/world/quaternius_nature/rocks/Rock_Medium_2.gltf",
	"res://assets/world/quaternius_nature/rocks/Rock_Medium_3.gltf",
]
const BRICK := Color(0.93, 0.52, 0.36)
const BALLOON_COLORS: Array = [
	[Color("E8413C"), Color("FFD23F")], [Color("2E86DE"), Color("FFFFFF")],
	[Color("27AE60"), Color("F1C40F")], [Color("8E44AD"), Color("FF9FF3")],
	[Color("FF7F27"), Color("FFFFFF")], [Color("16A3B8"), Color("FFE066")],
]
const KITE_COLORS: Array = [
	[Color("FF3D7F"), Color("FFD23F")], [Color("2EC4B6"), Color("FF9F1C")],
	[Color("6A4CFF"), Color("FFFFFF")], [Color("E71D36"), Color("2EC4B6")],
]

## Every kind built here (ExtremeProps asks has()).
const KINDS: Array[String] = [
	"haystack", "log_stack", "wood_cart", "fence",
	"brick_wall", "brick_pile", "fallen_pillar", "ruin_block",
	"barrier_wall", "pineapple_pile", "big_log", "hill_rock", "bamboo_clump", "landslide",
	"coral_rock", "dinghy",
	"fair_stall", "fair_bench", "mangrove_log", "tea_hedge", "bamboo_fallen", "pine_log",
	"balloon", "cloud_wall", "cloud_tower", "peak_low", "peak_mid", "kite", "ring",
	"storm_peak_low", "storm_peak_mid",
	"bus", "palm_fallen", "guava_boat", "houseboat", "stone_pile", "stone_boat", "lantern_boat",
	"gull_flock", "eagle", "storm_puff", "storm_wall", "mist_wall", "sail_low", "sail_mid",
	"ship_low", "ship_mid", "mangrove_low", "mangrove_mid", "roof_low", "roof_mid", "tower_block",
	"sky_lantern",
]
## Dhaka's buses: [roof and upper side, lower side].
const BUS_COLORS: Array = [
	[Color("C8312A"), Color("8E1E1A")], [Color("2E8B57"), Color("1F5E3B")], [Color("2F6DB5"), Color("1E4A7E")],
	[Color("E0A526"), Color("A87612")], [Color("E8E4D8"), Color("B03A2E")],
]

static var _aabbs: Dictionary = {}
static var _scenes: Dictionary = {}
static var _materials: Dictionary = {}
static var _balloon_shader: Shader


static func has(kind: String) -> bool:
	return KINDS.has(kind)


## How far a boat obstacle sits down in the water (the water is at -0.12).
const FLOAT_Y := -0.16


## Builds `kind` into root (origin: the middle of the lane on the ground,
## or for the plane the middle of its cell). False if the kind isn't ours.
static func build_into(root: Node3D, kind: String, rng: RandomNumberGenerator) -> bool:
	match kind:
		"haystack":
			var hay := MeshInstance3D.new()
			hay.mesh = VillageMeshes.get_mesh("haystack")
			if hay.mesh != null:
				var aabb := hay.mesh.get_aabb()
				var s := 1.8 / maxf(aabb.size.y, 0.01)
				hay.scale = Vector3.ONE * s
				hay.position = Vector3(-(aabb.position.x + aabb.size.x * 0.5) * s, -aabb.position.y * s, -(aabb.position.z + aabb.size.z * 0.5) * s)
				hay.rotation.y = rng.randf() * TAU
				root.add_child(hay)
			else:
				root.add_child(model(KIT + "k_log_stack.glb", Vector3(1.7, 1.3, 1.3)))
		"log_stack":
			root.add_child(model(KIT + "k_log_stack.glb", Vector3(1.8, 1.25, 1.3)))
		"wood_cart":
			var cart := model(KIT + "ft_cart.glb", Vector3(1.75, 1.6, 0.0))
			cart.rotation.y = PI * 0.5 + rng.randf_range(-0.2, 0.2)
			root.add_child(cart)
		"fence":
			root.add_child(model(KIT + "k_fence_simple.glb", Vector3(1.9, 1.05, 0.0)))
		"brick_wall":
			root.add_child(model(KIT + "ft_wallBroken.glb", Vector3(1.85, 2.2, 0.7), BRICK))
		"brick_pile":
			root.add_child(model(KIT + "ft_wallHalf.glb", Vector3(1.8, 1.3, 0.9), BRICK))
		"ruin_block":
			root.add_child(model(KIT + "ft_wallArch.glb", Vector3(1.85, 2.4, 0.8), BRICK.lightened(0.08)))
		"fallen_pillar":
			var pillar := model(KIT + "ft_pillarStone.glb", Vector3(0.0, 1.85, 0.0), Color(0.95, 0.78, 0.66))
			var lie := Node3D.new()
			lie.rotation.z = PI * 0.5
			lie.position = Vector3(0.92, 0.42, 0.0)
			lie.add_child(pillar)
			root.add_child(lie)
		"barrier_wall":
			root.add_child(model(KIT + "rk_barrierWall.glb", Vector3(1.85, 0.0, 0.0)))
		"pineapple_pile":
			for i in 5:
				var p := model(KIT + "fk_pineapple.glb", Vector3(0.0, 0.85, 0.0))
				var a := float(i) / 5.0 * TAU
				p.position = Vector3(cos(a) * 0.5, 0.0 if i < 4 else 0.5, sin(a) * 0.4) if i < 4 else Vector3(0, 0.55, 0)
				p.rotation.y = rng.randf() * TAU
				root.add_child(p)
			root.add_child(model(KIT + "k_log_stack.glb", Vector3(1.6, 0.45, 1.1)))
		"big_log":
			root.add_child(model(KIT + "k_log_large.glb", Vector3(1.85, 0.0, 0.0)))
		"hill_rock":
			var hill := model(MEGA_ROCKS[rng.randi() % MEGA_ROCKS.size()], Vector3(1.8, 1.7, 1.5))
			hill.rotation.y = rng.randf() * TAU
			root.add_child(hill)
		"bamboo_clump":
			for i in 3:
				var b := model(KIT + "k_crops_bambooStageB.glb", Vector3(0.0, rng.randf_range(2.2, 2.8), 0.0))
				b.position = Vector3(float(i - 1) * 0.55, 0.0, rng.randf_range(-0.25, 0.25))
				root.add_child(b)
		"landslide":
			# A heap of fallen hill rock (Quaternius rocks, not a flat block).
			var big_rock := model(MEGA_ROCKS[rng.randi() % MEGA_ROCKS.size()], Vector3(1.9, 1.5, 1.6))
			big_rock.rotation.y = rng.randf() * TAU
			root.add_child(big_rock)
			for i in 3:
				var small := model(MEGA_ROCKS[rng.randi() % MEGA_ROCKS.size()], Vector3(0.0, rng.randf_range(0.35, 0.55), 0.0))
				small.position = Vector3(rng.randf_range(-0.8, 0.8), 0.0, 0.7 + rng.randf() * 0.3)
				small.rotation.y = rng.randf() * TAU
				root.add_child(small)
		"coral_rock":
			root.add_child(model(KIT + "pk_formation_rock.glb", Vector3(1.7, 1.5, 1.4), Color(0.98, 0.82, 0.78)))
		"dinghy":
			var boat := model(KIT + "pk_boat_small.glb", Vector3(0.0, 0.0, 3.6))
			boat.rotation.y = rng.randf_range(-0.15, 0.15)
			root.add_child(boat)
		"fair_stall":
			# A fair stall pushed out into the lane, its counter to the rider.
			var stall_file: String = ["ft_stallRed.glb", "ft_stallGreen.glb", "ft_stall.glb"][rng.randi() % 3]
			var stall := model(KIT + stall_file, Vector3(1.85, 0.0, 0.0))
			stall.rotation.y = PI
			root.add_child(stall)
		"fair_bench":
			# A stall bench with stools stacked on it.
			root.add_child(model(KIT + "ft_stallBench.glb", Vector3(1.85, 0.95, 1.0)))
			for i in 2:
				var stool := model(KIT + "ft_stallStool.glb", Vector3(0.0, 0.5, 0.0))
				stool.position = Vector3(-0.45 + float(i) * 0.9, 0.95, 0.0)
				stool.rotation.y = rng.randf() * TAU
				root.add_child(stool)
		"mangrove_log":
			# A dark, muddy fallen trunk with its old stump beside it.
			root.add_child(model(KIT + "k_log_large.glb", Vector3(1.85, 0.0, 0.0), Color(0.62, 0.55, 0.48)))
			var stump := model(KIT + "k_stump_old.glb", Vector3(0.0, 0.9, 0.0), Color(0.6, 0.52, 0.45))
			stump.position = Vector3(0.7 * (1.0 if rng.randf() < 0.5 else -1.0), 0.0, 0.45)
			root.add_child(stump)
		"tea_hedge":
			# A row of tea bushes cut square, right across the lane.
			var hedge := model(KIT + "ft_hedge.glb", Vector3(1.85, 1.15, 0.9))
			# Dark tea leaves over an earth bank (the kit's hedge sits in pale stone).
			_repaint(hedge, {"foliage": Color(0.16, 0.38, 0.12), "stone": Color(0.4, 0.29, 0.19)})
			root.add_child(hedge)
		"bamboo_fallen":
			# Bamboo poles fallen across the lane, piled up.
			for i in 4:
				var pole := model(KIT + "k_crops_bambooStageB.glb", Vector3(0.0, 2.3, 0.0))
				var lie := Node3D.new()
				lie.rotation = Vector3(0.0, rng.randf_range(-0.12, 0.12), PI * 0.5)
				lie.position = Vector3(1.1, 0.22 + float(i % 2) * 0.32 + float(i / 2) * 0.28, rng.randf_range(-0.3, 0.3))
				lie.add_child(pole)
				root.add_child(lie)
		"pine_log":
			root.add_child(model(KIT + "k_log_large.glb", Vector3(1.85, 0.0, 0.0), Color(0.78, 0.68, 0.6)))
			var top := model(KIT + "k_tree_pineSmallA.glb", Vector3(0.0, 1.1, 0.0))
			top.position = Vector3(-0.6, 0.0, -0.3)
			root.add_child(top)
		"balloon":
			root.add_child(balloon(rng.randi()))
		"cloud_wall":
			_cloud_wall(root, rng)
		"cloud_tower":
			_cloud_tower(root, rng)
		"peak_low":
			_peak(root, ExtremeMaps.PLANE_ALTS[0] + 0.9, rng)
		"peak_mid":
			_peak(root, ExtremeMaps.PLANE_ALTS[1] + 0.9, rng)
		"storm_peak_low":
			_peak(root, ExtremeMaps.PLANE_ALTS[0] + 0.9, rng, STORM_ROCK)
		"storm_peak_mid":
			_peak(root, ExtremeMaps.PLANE_ALTS[1] + 0.9, rng, STORM_ROCK)
		"kite":
			_kite(root, rng)
		"ring":
			_ring(root)
		"bus":
			# A Dhaka city bus in the lane, its back to the rider.
			var colors: Array = BUS_COLORS[rng.randi() % BUS_COLORS.size()]
			var bus := model(KIT + "qp_bus.glb", Vector3(0.0, 0.0, 1.8))
			_repaint(bus, {"Top": colors[0], "Bottom": colors[1], "Material": Color(0.18, 0.18, 0.2)})
			bus.rotation.y = PI * 0.5
			root.add_child(bus)
			var tail := _mat("bus_tail", Color("FF3B2F"), 2.4)
			for side in [-1.0, 1.0]:
				var lamp := MeshInstance3D.new()
				var box := BoxMesh.new()
				box.size = Vector3(0.22, 0.14, 0.04)
				lamp.mesh = box
				lamp.material_override = tail
				lamp.position = Vector3(0.7 * side, 0.55, 2.16)
				root.add_child(lamp)
		"palm_fallen":
			# A palm blown down across the lane by the sea wind.
			var palm := model(KIT + "pk_palm_detailed_long.glb", Vector3(0.0, 2.6, 0.0))
			var lie := Node3D.new()
			lie.rotation = Vector3(0.0, rng.randf_range(-0.15, 0.15), -PI * 0.5)
			lie.position = Vector3(-1.0, 0.32, 0.0)
			lie.add_child(palm)
			root.add_child(lie)
		"guava_boat":
			# A country boat loaded high with green guavas.
			var boat := model(KIT + "wc_rowboat.glb", Vector3(1.6, 0.0, 0.0))
			_repaint(boat, {"Wood": [Color(0.46, 0.3, 0.18), Color(0.2, 0.42, 0.62)][rng.randi() % 2]})
			boat.position.y = FLOAT_Y
			root.add_child(boat)
			for i in 14:
				var g := model(KIT + "fk_apple.glb", Vector3(0.0, 0.3, 0.0))
				_repaint(g, {"red": Color(0.52, 0.74, 0.22), "green": Color(0.3, 0.5, 0.18), "brown": Color(0.36, 0.26, 0.16)})
				g.position = Vector3(rng.randf_range(-0.45, 0.45), 0.3 + float(i / 7) * 0.22 + rng.randf() * 0.08, rng.randf_range(-1.0, 1.0))
				root.add_child(g)
		"houseboat":
			# A Kaptai houseboat drifting across the lane.
			var house := model(KIT + ["wc_houseboat.glb", "wc_houseboat_red.glb"][rng.randi() % 2], Vector3(1.85, 0.0, 0.0))
			_repaint(house, {"Green_metal": [Color(0.22, 0.5, 0.38), Color(0.7, 0.2, 0.16)][rng.randi() % 2], "Wood": Color(0.6, 0.42, 0.26)})
			house.position.y = FLOAT_Y
			root.add_child(house)
		"stone_pile":
			# Stones heaped up in the river (Jaflong's stone collectors pile them).
			for i in 5:
				var big := i == 0
				var r := model(MEGA_ROCKS[rng.randi() % MEGA_ROCKS.size()], Vector3(1.6, 1.2, 1.3) if big else Vector3(0.0, rng.randf_range(0.45, 0.7), 0.0))
				if not big:
					r.position = Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.0, 0.5), rng.randf_range(-0.6, 0.6))
				r.rotation.y = rng.randf() * TAU
				root.add_child(r)
		"stone_boat":
			# A long boat sitting low, full of river stones.
			var sboat := model(KIT + "wc_rowboat.glb", Vector3(1.6, 0.0, 0.0))
			_repaint(sboat, {"Wood": Color(0.36, 0.26, 0.18)})
			sboat.position.y = FLOAT_Y - 0.08
			root.add_child(sboat)
			for i in 6:
				var st := model(MEGA_ROCKS[rng.randi() % MEGA_ROCKS.size()], Vector3(0.0, rng.randf_range(0.28, 0.42), 0.0))
				st.position = Vector3(rng.randf_range(-0.35, 0.35), 0.28 + rng.randf() * 0.1, -1.0 + float(i) * 0.4)
				st.rotation.y = rng.randf() * TAU
				root.add_child(st)
		"lantern_boat":
			# A boat with a lit lantern on its bow, crossing the river at night.
			var lboat := model(KIT + "wc_rowboat.glb", Vector3(1.6, 0.0, 0.0))
			_repaint(lboat, {"Wood": Color(0.34, 0.24, 0.16)})
			lboat.position.y = FLOAT_Y
			root.add_child(lboat)
			var lantern := model(KIT + "ft_lantern.glb", Vector3(0.0, 0.75, 0.0))
			_override_all(lantern, _mat("lantern_glow", Color(1.0, 0.74, 0.34), 2.6))
			lantern.position = Vector3(0.0, 0.3, 0.95)
			root.add_child(lantern)
			var glow := OmniLight3D.new()
			glow.light_color = Color(1.0, 0.72, 0.36)
			glow.light_energy = 1.2
			glow.omni_range = 4.0
			glow.position = Vector3(0.0, 1.0, 0.95)
			root.add_child(glow)
		# --- Phase 4 sky maps (the plane) ---
		"gull_flock":
			_gulls(root, rng)
		"eagle":
			var eagle := model(SKY_MAPS + "eagle.glb", Vector3(2.4, 0.0, 0.0))
			eagle.position.y = -0.3
			eagle.rotation = Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.25, 0.25), rng.randf_range(-0.25, 0.25))
			root.add_child(eagle)
		"storm_puff":
			_storm_puff(root, rng)
		"storm_wall":
			_cloud_wall(root, rng, _mat("storm_cloud", Color(0.36, 0.38, 0.46), 0.05), _mat("storm_core", Color(0.28, 0.3, 0.38)))
			_storm_glow(root, Vector3(rng.randf_range(-1.5, 1.5), 0.0, 0.0))
		"mist_wall":
			_cloud_wall(root, rng, _mat("mist_cloud", Color(0.78, 0.84, 0.78), 0.12), _mat("mist_core", Color(0.66, 0.74, 0.68), 0.08))
		"sail_low":
			_rise(root, _sailboat(rng, 0), SKY_WATER_Y)
		"sail_mid":
			_rise(root, _sailboat(rng, 1), SKY_WATER_Y)
		"ship_low":
			_rise(root, _ship(rng, 0), SKY_WATER_Y)
		"ship_mid":
			_rise(root, _ship(rng, 1), SKY_WATER_Y)
		"mangrove_low":
			_mangrove(root, rng, ExtremeMaps.PLANE_ALTS[0] + 0.9)
		"mangrove_mid":
			_mangrove(root, rng, ExtremeMaps.PLANE_ALTS[1] + 0.9)
		"roof_low":
			_night_tower(root, rng, ExtremeMaps.PLANE_ALTS[0] + 0.9)
		"roof_mid":
			_night_tower(root, rng, ExtremeMaps.PLANE_ALTS[1] + 0.9)
		"tower_block":
			_night_tower(root, rng, ExtremeMaps.PLANE_ALTS[2] + 1.2)
		"sky_lantern":
			_sky_lanterns(root, rng)
		_:
			return false
	return true


# =============================================================================
# Models
# =============================================================================

## A model fitted into a box: size x (across), y (up), z (along); a zero
## means "any" (scaled with the others, keeping its proportions; with one
## number given the model keeps its shape). Centred on x and z, standing
## on y = 0. tint (if not white) multiplies every colour of the model.
static func model(path: String, fit: Vector3, tint: Color = Color.WHITE) -> Node3D:
	var holder := Node3D.new()
	holder.name = "M_" + path.get_file().get_basename()
	var scene := _scene(path)
	if scene == null:
		return holder
	var node := scene.instantiate() as Node3D
	var aabb: AABB = _aabbs[path]
	var size := aabb.size
	var given: Array[float] = []
	for i in 3:
		if fit[i] > 0.0:
			given.append(fit[i] / maxf(size[i], 0.001))
	var uniform := 1.0
	if not given.is_empty():
		uniform = given.min()
	var s := Vector3.ONE * uniform
	if given.size() == 3:
		s = Vector3(fit.x / maxf(size.x, 0.001), fit.y / maxf(size.y, 0.001), fit.z / maxf(size.z, 0.001))
	node.scale = s
	node.position = Vector3(-(aabb.position.x + size.x * 0.5) * s.x, -aabb.position.y * s.y, -(aabb.position.z + size.z * 0.5) * s.z)
	# Always: some kits (Fantasy Town) come fully metallic, which draws
	# black without reflections; the copies are matte.
	_tint(node, path, tint)
	holder.add_child(node)
	return holder


static func _scene(path: String) -> PackedScene:
	if _scenes.has(path):
		return _scenes[path]
	var scene: PackedScene = null
	if ResourceLoader.exists(path):
		scene = load(path) as PackedScene
	_scenes[path] = scene
	if scene != null:
		var probe := scene.instantiate() as Node3D
		_aabbs[path] = _merged_aabb(probe, Transform3D.IDENTITY)
		probe.free()
	return scene


static func _merged_aabb(node: Node, xform: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	var here := xform
	if node is Node3D:
		here = xform * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out = here * (node as MeshInstance3D).mesh.get_aabb()
		first = false
	for child in node.get_children():
		var sub := _merged_aabb(child, here)
		if sub.size == Vector3.ZERO:
			continue
		if first:
			out = sub
			first = false
		else:
			out = out.merge(sub)
	return out


## Sets the colour of the surfaces whose material has one of the given names.
static func _repaint(node: Node, colors: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var mname := src.resource_name if src != null else ""
			if colors.has(mname):
				var key := "repaint|%s|%s" % [mname, (colors[mname] as Color).to_html()]
				if not _materials.has(key):
					var mat := StandardMaterial3D.new()
					mat.albedo_color = colors[mname]
					mat.roughness = 0.9
					_materials[key] = mat
				mi.set_surface_override_material(i, _materials[key])
	for child in node.get_children():
		_repaint(child, colors)


static func _tint(node: Node, path: String, tint: Color) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var key := "%s|%d|%s|%s" % [path, i, str(mi.name), tint.to_html()]
			if not _materials.has(key):
				var src := mi.mesh.surface_get_material(i)
				var mat: StandardMaterial3D
				if src is StandardMaterial3D:
					mat = (src as StandardMaterial3D).duplicate()
				else:
					mat = StandardMaterial3D.new()
				# Kenney's pale colours, repainted by material name.
				var base := mat.albedo_color
				var named := src != null and path.contains("kenney_maps/") and ExtremeMapDress.KENNEY_PALETTE.has(src.resource_name)
				if named:
					base = ExtremeMapDress.KENNEY_PALETTE[src.resource_name]
				mat.albedo_color = base * tint * (1.25 if named and tint != Color.WHITE else 1.0)
				if mat.metallic > 0.5:
					mat.metallic = 0.0
					mat.roughness = 0.85
				_materials[key] = mat
			mi.set_surface_override_material(i, _materials[key])
	for child in node.get_children():
		_tint(child, path, tint)


static func _mat(key: String, color: Color, emission: float = 0.0, unshaded: bool = false) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.9
		if emission > 0.0:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = emission
		if unshaded:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if color.a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials[key] = mat
	return _materials[key]


# =============================================================================
# The sky (plane)
# =============================================================================

## A hot-air balloon with coloured stripes, centred on its cell (the
## envelope's middle at y = 0, the basket below it).
static func balloon(seed_value: int) -> Node3D:
	var colors: Array = BALLOON_COLORS[posmod(seed_value, BALLOON_COLORS.size())]
	var holder := model(SKY + "air_balloon.glb", Vector3(0.0, 2.5, 0.0))
	holder.position.y = -1.45
	var mat := ShaderMaterial.new()
	mat.shader = _get_balloon_shader()
	mat.set_shader_parameter("color_a", colors[0])
	mat.set_shader_parameter("color_b", colors[1])
	_override_all(holder, mat)
	var root := Node3D.new()
	root.name = "Balloon"
	root.add_child(holder)
	return root


static func _get_balloon_shader() -> Shader:
	if _balloon_shader == null:
		_balloon_shader = Shader.new()
		_balloon_shader.code = """
shader_type spatial;
uniform vec4 color_a : source_color = vec4(0.9, 0.25, 0.23, 1.0);
uniform vec4 color_b : source_color = vec4(1.0, 0.82, 0.25, 1.0);
varying vec3 local_pos;
void vertex() { local_pos = VERTEX; }
void fragment() {
	float a = atan(local_pos.z, local_pos.x);
	float stripe = step(0.5, fract(a / 6.2831853 * 8.0));
	vec3 col = mix(color_a.rgb, color_b.rgb, stripe);
	// The basket and the ropes under the envelope are wicker brown.
	float basket = 1.0 - smoothstep(-1.35, -1.05, local_pos.y);
	col = mix(col, vec3(0.45, 0.3, 0.17), basket);
	ALBEDO = col;
	ROUGHNESS = 0.7;
}
"""
	return _balloon_shader


static func _override_all(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		(node as MeshInstance3D).material_override = mat
	for child in node.get_children():
		_override_all(child, mat)


static func cloud(index: int, fit: Vector3) -> Node3D:
	var names := ["cloud_1.glb", "cloud_3.glb", "cloud_5.glb", "cloud_8.glb"]
	var holder := model(SKY + str(names[posmod(index, names.size())]), fit)
	_override_all(holder, _mat("cloud_white", Color(0.97, 0.98, 1.0), 0.25))
	return holder


## A wall of cloud over one whole height (all three lanes).
static func _cloud_wall(root: Node3D, rng: RandomNumberGenerator, puff: Material = null, core_mat: Material = null) -> void:
	for i in 3:
		var c := cloud(rng.randi(), Vector3(2.9, 2.2, 2.0))
		if puff != null:
			_override_all(c, puff)
		c.position = Vector3(float(i - 1) * 2.05, -1.1, rng.randf_range(-0.3, 0.3))
		c.rotation.y = rng.randf_range(-0.3, 0.3)
		root.add_child(c)
	# A grey core, so it reads as solid even where the puffs thin out.
	var core := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(6.2, 1.5, 1.2)
	core.mesh = box
	core.material_override = core_mat if core_mat != null else _mat("cloud_core", Color(0.82, 0.85, 0.9), 0.15)
	root.add_child(core)


## A storm cloud tower over every height of one lane.
static func _cloud_tower(root: Node3D, rng: RandomNumberGenerator) -> void:
	var base := ExtremeMaps.PLANE_ALTS[0] - 1.2
	var top := ExtremeMaps.PLANE_ALTS[2] + 1.2
	var y := base
	var i := 0
	while y < top:
		var c := cloud(rng.randi(), Vector3(2.2, 1.9, 1.8))
		c.position = Vector3(rng.randf_range(-0.15, 0.15), y, 0.0)
		root.add_child(c)
		y += 1.5
		i += 1
	var core := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(1.5, top - base, 1.1)
	core.mesh = box
	core.position.y = (top + base) * 0.5
	core.material_override = _mat("cloud_storm", Color(0.62, 0.66, 0.74), 0.1)
	root.add_child(core)


## A rock peak rising out of the cloud sea far below, its top at top_y.
## Wet dark slate, for the storm's peaks (bare, no bush on top).
const STORM_ROCK := Color(0.15, 0.16, 0.19)


static func _peak(root: Node3D, top_y: float, rng: RandomNumberGenerator, tint: Color = Color(0.44, 0.54, 0.38)) -> void:
	var names := ["k_stone_tallA.glb", "k_stone_tallC.glb", "k_stone_tallF.glb"]
	var depth := 22.0
	var rock := model(KIT + str(names[rng.randi() % names.size()]), Vector3(2.1, top_y + depth, 2.0), tint)
	rock.position.y = -depth
	root.add_child(rock)
	if tint == STORM_ROCK:
		return
	# A little green on top (Sajek's hills are wooded to the top).
	var bush := model(KIT + "k_plant_bushLarge.glb", Vector3(1.3, 0.0, 0.0))
	bush.position.y = top_y - 0.35
	root.add_child(bush)


## A kite on its string: a two-colour diamond with a ribbon tail.
static func _kite(root: Node3D, rng: RandomNumberGenerator) -> void:
	var colors: Array = KITE_COLORS[rng.randi() % KITE_COLORS.size()]
	var spin := Node3D.new()
	spin.name = "Kite"
	root.add_child(spin)
	var body := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.25, 1.25)
	body.mesh = quad
	body.rotation.z = PI * 0.25
	body.material_override = _mat("kite_a_%s" % colors[0].to_html(), colors[0], 0.35)
	spin.add_child(body)
	var inner := MeshInstance3D.new()
	var quad2 := QuadMesh.new()
	quad2.size = Vector2(0.62, 0.62)
	inner.mesh = quad2
	inner.position.z = 0.01
	inner.rotation.z = PI * 0.25
	inner.material_override = _mat("kite_b_%s" % colors[1].to_html(), colors[1], 0.35)
	spin.add_child(inner)
	# The cross sticks.
	for r in [0.0, PI * 0.5]:
		var stick := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.04, 1.7, 0.04)
		stick.mesh = b
		stick.rotation.z = r
		stick.position.z = 0.02
		stick.material_override = _mat("kite_stick", Color(0.35, 0.24, 0.14))
		spin.add_child(stick)
	# The tail.
	for i in 4:
		var bow := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.28, 0.14)
		bow.mesh = q
		bow.position = Vector3(sin(float(i) * 1.3) * 0.15, -1.0 - float(i) * 0.32, 0.0)
		bow.material_override = _mat("kite_b_%s" % colors[1].to_html(), colors[1], 0.35)
		spin.add_child(bow)
	# Its string runs down out of sight.
	var string := MeshInstance3D.new()
	var line := BoxMesh.new()
	line.size = Vector3(0.015, 9.0, 0.015)
	string.mesh = line
	string.position = Vector3(0.0, -4.6, 0.4)
	string.rotation.x = 0.12
	string.material_override = _mat("kite_string", Color(0.95, 0.95, 0.9, 0.7))
	root.add_child(string)


## A turbo ring: fly through it for a burst of speed and points.
static func _ring(root: Node3D) -> void:
	var spin := Node3D.new()
	spin.name = "Spin"
	root.add_child(spin)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.95
	torus.outer_radius = 1.12
	torus.rings = 32
	torus.ring_segments = 10
	ring.mesh = torus
	ring.rotation.x = PI * 0.5
	ring.material_override = _mat("turbo_ring", Color("FFC93D"), 2.4, true)
	spin.add_child(ring)
	var light := OmniLight3D.new()
	light.light_color = Color("FFC93D")
	light.light_energy = 1.0
	light.omni_range = 3.5
	root.add_child(light)


# =============================================================================
# The Phase 4 sky maps (the plane)
# =============================================================================

## Stands a look on the water or the street below (y = base, from the
## plane's ground): the look is built standing on its own y = 0.
static func _rise(root: Node3D, look: Node3D, base: float) -> void:
	look.position.y += base
	root.add_child(look)


## A flock of three gulls in the cell, wings spread, heading away.
static func _gulls(root: Node3D, rng: RandomNumberGenerator) -> void:
	var spots := [Vector3(-0.45, 0.1, 0.0), Vector3(0.4, 0.35, -0.5), Vector3(0.05, -0.35, 0.45)]
	for i in 3:
		var gull := model(SKY_MAPS + "seagull.glb", Vector3(0.95, 0.0, 0.0))
		var hold := Node3D.new()
		hold.position = spots[i] + Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(-0.1, 0.1), 0.0)
		hold.rotation = Vector3(0.0, rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3))
		gull.position.y -= 0.15
		hold.add_child(gull)
		root.add_child(hold)


## A dark storm puff with a faint purple glow inside.
static func _storm_puff(root: Node3D, rng: RandomNumberGenerator) -> void:
	var c := cloud(rng.randi(), Vector3(2.1, 1.7, 1.8))
	_override_all(c, _mat("storm_cloud", Color(0.36, 0.38, 0.46), 0.05))
	c.position.y = -0.85
	c.rotation.y = rng.randf() * TAU
	root.add_child(c)
	_storm_glow(root, Vector3.ZERO)


static func _storm_glow(root: Node3D, at: Vector3) -> void:
	var core := MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.42
	ball.height = 0.84
	ball.radial_segments = 12
	ball.rings = 6
	core.mesh = ball
	core.position = at
	core.material_override = _mat("storm_glow", Color(0.62, 0.5, 1.0, 0.55), 1.8, true)
	root.add_child(core)


## A river sailboat (Padma's pal tola nouka): its tall sail is what blocks
## the height; size 0 tops out over the lowest height, 1 over the middle.
static func _sailboat(rng: RandomNumberGenerator, size: int) -> Node3D:
	var top: float = ExtremeMaps.PLANE_ALTS[size] + 0.9 - SKY_WATER_Y
	var fit := Vector3(1.6, top, 0.0) if size == 0 else Vector3(1.7, top, 4.6)
	var boat := model(KIT + "qsh_sailboat.glb", fit)
	var sails: Array = [Color(0.93, 0.85, 0.64), Color(0.86, 0.32, 0.22), Color(0.95, 0.72, 0.3), Color(0.92, 0.9, 0.84)]
	_repaint(boat, {"Sail": sails[rng.randi() % sails.size()], "LightWood": Color(0.42, 0.26, 0.15)})
	boat.rotation.y = rng.randf_range(-0.12, 0.12)
	return boat


## A tall ship in the Bay: its masts and sails block the height.
static func _ship(rng: RandomNumberGenerator, size: int) -> Node3D:
	var top: float = ExtremeMaps.PLANE_ALTS[size] + 0.9 - SKY_WATER_Y
	var fit := Vector3(1.55, top, 0.0) if size == 0 else Vector3(1.6, top, 6.2)
	var ship := model(SKY_MAPS + "tall_ship.glb", fit)
	# The hull sits a little in the water.
	ship.position.y = -top * 0.06
	ship.rotation.y = rng.randf_range(-0.1, 0.1) + (PI if rng.randf() < 0.5 else 0.0)
	return ship


## A Sundarbans tree standing out of the water up to top_y.
static func _mangrove(root: Node3D, rng: RandomNumberGenerator, top_y: float) -> void:
	var names := ["CommonTree_3.gltf", "CommonTree_5.gltf", "CommonTree_1.gltf"]
	var h := top_y - SKY_WATER_Y
	var tree := model("res://assets/world/quaternius_nature/trees/" + str(names[rng.randi() % names.size()]), Vector3(1.95, h, 1.95))
	tree.rotation.y = rng.randf() * TAU
	tree.position.y = SKY_WATER_Y
	root.add_child(tree)
	# Breathing roots round its foot.
	for i in 3:
		var stump := model(KIT + "k_stump_old.glb", Vector3(0.0, 0.5, 0.0), Color(0.5, 0.42, 0.34))
		stump.position = Vector3(rng.randf_range(-0.8, 0.8), SKY_WATER_Y - 0.15, rng.randf_range(-0.8, 0.8))
		root.add_child(stump)


## A Dhaka tower rising out of the night city up to top_y: lit windows and
## a blinking red light on its roof.
static func _night_tower(root: Node3D, rng: RandomNumberGenerator, top_y: float) -> void:
	var h := top_y - SKY_STREET_Y
	# Towers stacked from the Quaternius town houses (Blender): the one
	# whose own shape is nearest a 1.85 m wide block of this height.
	var brick := rng.randf() < 0.55
	var file: String
	if brick:
		file = "tower_brick_8.glb" if h < 10.5 else "tower_brick_13.glb"
	else:
		file = "tower_block_14.glb" if h < 13.0 else "tower_block_14.glb"
	var tower := model(SKY_MAPS + file, Vector3(1.85, h, 2.2))
	tower.position.y = SKY_STREET_Y
	var walls: Array = [Color(0.46, 0.4, 0.42), Color(0.52, 0.36, 0.3), Color(0.4, 0.42, 0.48), Color(0.58, 0.5, 0.42)]
	# Night: the light trims and plaster go dusky too, so only the windows
	# stand out.
	if brick:
		_repaint(tower, {"BrickRed": walls[rng.randi() % walls.size()], "LightGrey": Color(0.3, 0.3, 0.34)})
	else:
		_repaint(tower, {"Beige": walls[rng.randi() % walls.size()], "White": Color(0.34, 0.35, 0.4), "LightBlue": Color(0.3, 0.34, 0.42)})
	_glow_named(tower, "DarkGrey", [Color(1.0, 0.8, 0.45), Color(0.9, 0.94, 1.0), Color(1.0, 0.9, 0.6)][rng.randi() % 3])
	root.add_child(tower)
	var blink := MeshInstance3D.new()
	blink.name = "Blink"
	var ball := SphereMesh.new()
	ball.radius = 0.16
	ball.height = 0.32
	blink.mesh = ball
	blink.position = Vector3(0.0, top_y + 0.15, 0.0)
	blink.material_override = _mat("air_light", Color(1.0, 0.14, 0.1), 4.0, true)
	root.add_child(blink)


## Gives the surfaces with this material name a glow (lit windows).
static func _glow_named(node: Node, mname: String, color: Color) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			if src != null and src.resource_name == mname:
				mi.set_surface_override_material(i, _mat("window_glow_%s" % color.to_html(), color, 1.6))
	for child in node.get_children():
		_glow_named(child, mname, color)


## Two or three paper sky lanterns (fanush, flown over old Dhaka on
## Shakrain night) drifting up, lit from the flame inside.
static func _sky_lanterns(root: Node3D, rng: RandomNumberGenerator) -> void:
	var count := 2 + rng.randi() % 2
	for i in count:
		var lamp := MeshInstance3D.new()
		var paper := CylinderMesh.new()
		paper.top_radius = 0.34
		paper.bottom_radius = 0.26
		paper.height = 0.78
		paper.radial_segments = 10
		paper.rings = 1
		paper.cap_bottom = false
		lamp.mesh = paper
		lamp.material_override = _fanush_material(i)
		lamp.position = Vector3(rng.randf_range(-0.55, 0.55), rng.randf_range(-0.5, 0.3), rng.randf_range(-0.4, 0.4))
		lamp.rotation = Vector3(rng.randf_range(-0.12, 0.12), rng.randf() * TAU, rng.randf_range(-0.12, 0.12))
		root.add_child(lamp)


static var _fanush_shader: Shader


static func _fanush_material(index: int) -> Material:
	var key := "fanush_%d" % (index % 3)
	if _materials.has(key):
		return _materials[key]
	if _fanush_shader == null:
		_fanush_shader = Shader.new()
		_fanush_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 paper : source_color = vec4(1.0, 0.6, 0.25, 1.0);
varying float h;
void vertex() { h = VERTEX.y; }
void fragment() {
	// Brightest low down by the flame, the paper darker towards the top.
	float t = clamp(h / 0.78 + 0.5, 0.0, 1.0);
	vec3 c = mix(paper.rgb * 1.9 + vec3(0.25, 0.15, 0.0), paper.rgb * 0.75, t);
	ALBEDO = c;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = _fanush_shader
	mat.set_shader_parameter("paper", [Color(1.0, 0.58, 0.22), Color(1.0, 0.42, 0.24), Color(1.0, 0.74, 0.3)][index % 3])
	_materials[key] = mat
	return mat
