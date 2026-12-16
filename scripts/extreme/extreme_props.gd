extends RefCounted
## ExtremeProps - the look of every Extreme hazard and pick-up, built from
## the game's own CC0 kit meshes (Kenney / Quaternius rocks and logs), the
## code-built Bangladeshi vehicles (VehicleBuilder: CNG, pickup, rickshaw,
## dingi) and a few simple code shapes (barriers, cones, ramps, bamboo
## poles, waves). Shared meshes and materials are cached, so a busy row
## costs a handful of draw calls.
##
## Every prop: front is -Z, ground (or the water line) is y = 0, centred on
## x = 0 for one lane (about 1.7 m wide). The hazard's size for collision
## lives in ExtremeHazard, not here, so a prop can be a little smaller or
## bigger than its hit box without changing fairness.

const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const ExtremeMapProps = preload("res://scripts/extreme/extreme_map_props.gd")

static var _materials: Dictionary = {}
static var _meshes: Dictionary = {}

const TRAFFIC_COLORS: Array[Color] = [
	Color("2E86AB"), Color("F2C14E"), Color("E4572E"), Color("76B041"), Color("F5F5F5"), Color("7E57C2"),
]


# =============================================================================
# Hazards
# =============================================================================

## kind -> a Node3D. `ride` picks the look (runner, car, bike, boat).
static func build(kind: String, ride: String, rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	root.name = "Prop_%s" % kind
	match kind:
		"rock":
			_kit(root, ["kit_rock_large_a", "kit_rock_large_c", "kit_rock_1", "kit_rock_5"][rng.randi() % 4], Vector3(1.6, 1.5, 1.3), rng)
		"boulder":
			_kit(root, ["kit_rock_large_a", "kit_rock_large_c"][rng.randi() % 2], Vector3(1.8, 2.0, 1.6), rng)
		"log":
			_log(root, 1.8)
		"log_wide":
			_log(root, 5.6)
		"stump":
			_kit(root, "kit_stump", Vector3(1.0, 0.7, 1.0), rng)
		"bamboo_low":
			_bamboo_gate(root, 1.9)
		"bamboo_low_wide":
			_bamboo_gate(root, 5.8)
		"pit":
			_pit(root, 1.9, 3.2, ride)
		"pit_wide":
			_pit(root, 6.2, 3.6, ride)
		"broken_bridge":
			_broken_bridge(root)
		"barrier":
			_barrier(root)
		"cones":
			_cones(root)
		"oil":
			_oil(root)
		"mud":
			_mud(root)
		"ramp":
			_ramp(root)
		"traffic":
			_traffic(root, rng, false)
		"truck":
			_traffic(root, rng, true)
		"rickshaw":
			_vehicle(root, {"kind": "rickshaw", "color": TRAFFIC_COLORS[rng.randi() % TRAFFIC_COLORS.size()], "trim": 0})
		"cart":
			_vehicle(root, {"kind": "pickup", "color": Color("8A5A34"), "trim": 0})
		"boat":
			_vehicle(root, {"kind": ["dingi", "painted", "fishing"][rng.randi() % 3], "color": TRAFFIC_COLORS[rng.randi() % TRAFFIC_COLORS.size()], "trim": rng.randi() % 3})
		"float_log":
			_float_log(root)
		"float_tree":
			_float_tree(root, rng)
		"water_rock":
			_kit(root, ["kit_rock_large_a", "kit_rock_large_c"][rng.randi() % 2], Vector3(1.7, 1.4, 1.5), rng)
			_foam_ring(root, 1.1)
		"wave":
			_wave(root, 1.9)
		"wave_wide":
			_wave(root, 3.9)
		"bank":
			_bank(root, ride)
		"plank":
			_plank(root)
		"current":
			_current(root)
		"hyacinth":
			_hyacinth(root, rng)
		"flood":
			_flood_lane(root)
		"flood_sheet":
			_flood_sheet(root)
		"warn_ring":
			_warn_ring(root)
		"giant_wave":
			_wave(root, 3.9)
			root.scale = Vector3(1.0, 1.7, 1.3)
		"pillar":
			_pillar(root)
		"bridge_deck":
			_bridge_deck(root)
		_:
			# The Phase 2 maps' own obstacles and the plane's (CC0 models).
			if not ExtremeMapProps.build_into(root, kind, rng):
				_part(root, _box(Vector3(1.5, 1.2, 1.0)), _mat("default", Color("A04030")), Vector3(0, 0.6, 0))
	return root


## A sign at the side of the path before a bend: a yellow board with arrows.
static func bend_sign(direction: int) -> Node3D:
	var root := Node3D.new()
	_part(root, _cyl(0.06, 1.6), _mat("pole", Color("5A5A60"), 0.6), Vector3(0, 0.8, 0))
	var board := _part(root, _box(Vector3(1.1, 0.75, 0.06)), _mat("sign_yellow", Color("F7C531"), 0.5), Vector3(0, 1.75, 0))
	for i in 2:
		var chevron := _part(root, _prism(0.26, 0.34, 0.03), _mat("sign_black", Color("1C1C1C"), 0.5), Vector3((-0.2 + 0.36 * i) * float(direction), 1.75, 0.045))
		chevron.rotation.z = -PI * 0.5 * float(direction)
	board.name = "Board"
	return root


# =============================================================================
# Pick-ups (power-ups)
# =============================================================================

const PICKUP_COLORS := {
	"nitro": Color("FF6A1A"),
	"shield": Color("3FA9F5"),
	"magnet": Color("E5384B"),
	"slowmo": Color("9B6BFF"),
}


static func pickup(kind: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Pickup_%s" % kind
	var color: Color = PICKUP_COLORS.get(kind, Color.WHITE)
	var spin := Node3D.new()
	spin.name = "Spin"
	spin.position.y = 1.15
	root.add_child(spin)
	# A glowing ring with the power-up's sign inside.
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.42
	torus.outer_radius = 0.56
	torus.rings = 24
	torus.ring_segments = 8
	ring.mesh = torus
	ring.rotation.x = PI * 0.5
	ring.material_override = _glow_mat("pickup_ring_%s" % kind, color, 2.2)
	spin.add_child(ring)
	var core := _glow_mat("pickup_core_%s" % kind, color.lightened(0.35), 1.4)
	match kind:
		"nitro":
			# A flame: two stacked cones.
			_part(spin, _cone(0.20, 0.55), core, Vector3(0, 0.0, 0))
			_part(spin, _cone(0.11, 0.32), _glow_mat("pickup_white", Color("FFF4C2"), 1.8), Vector3(0, -0.06, 0.06))
		"shield":
			var shield := _part(spin, _prism(0.5, 0.56, 0.1), core, Vector3(0, -0.02, 0))
			shield.rotation.z = PI
		"magnet":
			for side in [-1.0, 1.0]:
				_part(spin, _box(Vector3(0.13, 0.42, 0.13)), core, Vector3(0.16 * side, 0.04, 0))
				_part(spin, _box(Vector3(0.14, 0.11, 0.14)), _glow_mat("pickup_white", Color("FFF4C2"), 1.8), Vector3(0.16 * side, -0.2, 0))
			_part(spin, _box(Vector3(0.45, 0.13, 0.13)), core, Vector3(0, 0.25, 0))
		"slowmo":
			_part(spin, _cyl(0.24, 0.07), core, Vector3(0, 0, 0)).rotation.x = PI * 0.5
			_part(spin, _box(Vector3(0.04, 0.18, 0.04)), _glow_mat("pickup_white", Color("FFF4C2"), 1.8), Vector3(0, 0.07, 0.05))
			_part(spin, _box(Vector3(0.13, 0.04, 0.04)), _glow_mat("pickup_white", Color("FFF4C2"), 1.8), Vector3(0.06, 0, 0.05))
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 1.2
	light.omni_range = 3.0
	light.position.y = 1.2
	root.add_child(light)
	return root


# =============================================================================
# Builders
# =============================================================================

static func _kit(root: Node3D, kind: String, fit: Vector3, rng: RandomNumberGenerator) -> void:
	var mesh: ArrayMesh = KitMeshes.get_mesh(kind)
	if mesh == null:
		_part(root, _box(fit * 0.9), _mat("rock_grey", Color("7D7A74"), 0.9), Vector3(0, fit.y * 0.45, 0))
		return
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	var aabb := mesh.get_aabb()
	var s := Vector3(
		fit.x / maxf(aabb.size.x, 0.01),
		fit.y / maxf(aabb.size.y, 0.01),
		fit.z / maxf(aabb.size.z, 0.01))
	inst.scale = s
	inst.position = Vector3(-(aabb.position.x + aabb.size.x * 0.5) * s.x, -aabb.position.y * s.y, -(aabb.position.z + aabb.size.z * 0.5) * s.z)
	var holder := Node3D.new()
	holder.rotation.y = rng.randf_range(-0.5, 0.5)
	holder.add_child(inst)
	root.add_child(holder)


static func _log(root: Node3D, width: float) -> void:
	var bark := _mat("bark", Color("6B4A2B"), 0.95)
	var cut := _mat("log_cut", Color("D9B27C"), 0.9)
	var trunk := _part(root, _cyl(0.36, width), bark, Vector3(0, 0.36, 0))
	trunk.rotation.z = PI * 0.5
	for side in [-1.0, 1.0]:
		var end := _part(root, _cyl(0.33, 0.04), cut, Vector3(width * 0.5 * side, 0.36, 0))
		end.rotation.z = PI * 0.5
	# A couple of broken branch stubs.
	var stub := _part(root, _cyl(0.08, 0.5), bark, Vector3(width * 0.18, 0.7, -0.05))
	stub.rotation.z = 0.6


static func _bamboo_gate(root: Node3D, width: float) -> void:
	var bamboo := _mat("bamboo", Color("C9A25A"), 0.7)
	var rope := _mat("rope", Color("8A6A3A"), 0.9)
	# Two posts and a low bamboo bar at chest height (slide under it).
	for side in [-1.0, 1.0]:
		_part(root, _cyl(0.09, 2.0), bamboo, Vector3(width * 0.5 * side, 1.0, 0))
	for i in 2:
		var bar := _part(root, _cyl(0.1, width + 0.2), bamboo, Vector3(0, 1.25 + 0.24 * i, 0))
		bar.rotation.z = PI * 0.5
	# Hanging leaves / cloth so it reads from far away.
	var flag := _mat("gate_flag", Color("D9433A"), 0.8)
	var count := int(width / 0.8)
	for i in count:
		var x := -width * 0.5 + 0.4 + i * 0.8
		_part(root, _box(Vector3(0.24, 0.3, 0.02)), flag, Vector3(x, 1.02, 0.02))
	_part(root, _box(Vector3(width, 0.03, 0.03)), rope, Vector3(0, 1.18, 0))


static func _pit(root: Node3D, width: float, depth: float, ride: String) -> void:
	# A dark hole with broken earth edges (water below in the Sundarbans).
	var hole := _part(root, _box(Vector3(width, 0.05, depth)), _mat("pit_dark", Color("1A120C"), 1.0), Vector3(0, 0.012, 0))
	hole.name = "Hole"
	var rim := _mat("pit_rim", Color("6E4E2E"), 1.0)
	for side in [-1.0, 1.0]:
		_part(root, _box(Vector3(width + 0.2, 0.12, 0.25)), rim, Vector3(0, 0.05, depth * 0.5 * side))
	if ride == "runner":
		var water := _part(root, _box(Vector3(width * 0.94, 0.02, depth * 0.9)), _mat("pit_water", Color(0.10, 0.22, 0.24), 0.2), Vector3(0, 0.03, 0))
		water.name = "Water"
	# Warning sticks with red cloth at the near edge.
	var stick := _mat("stick", Color("5E3B22"), 0.9)
	var cloth := _mat("warn_cloth", Color("E53935"), 0.7)
	for side in [-1.0, 1.0]:
		_part(root, _cyl(0.04, 1.0), stick, Vector3(width * 0.5 * side, 0.5, depth * 0.5 + 0.2))
		_part(root, _box(Vector3(0.22, 0.16, 0.02)), cloth, Vector3(width * 0.5 * side + 0.11, 0.9, depth * 0.5 + 0.2))


static func _broken_bridge(root: Node3D) -> void:
	# The end of a bamboo-and-plank bridge with a gap after it.
	var plank := _mat("plank", Color("8A5A34"), 0.85)
	for i in 6:
		_part(root, _box(Vector3(6.2, 0.08, 0.32)), plank, Vector3(0, 0.04, 1.9 + i * 0.38))
	_part(root, _box(Vector3(6.4, 0.04, 3.4)), _mat("bridge_water", Color(0.12, 0.26, 0.30), 0.15), Vector3(0, -0.02, 0))
	var bamboo := _mat("bamboo", Color("C9A25A"), 0.7)
	for side in [-1.0, 1.0]:
		_part(root, _cyl(0.07, 1.4), bamboo, Vector3(3.2 * side, 0.4, 1.9))
		_part(root, _cyl(0.07, 1.4), bamboo, Vector3(3.2 * side, 0.4, -1.9))
	# Broken planks hanging into the gap.
	var broken := _part(root, _box(Vector3(1.4, 0.06, 0.9)), plank, Vector3(-1.6, -0.25, 1.4))
	broken.rotation.x = 0.7


static func _barrier(root: Node3D) -> void:
	var stripe_w := _mat("barrier_white", Color("F4F4F2"), 0.5)
	var stripe_r := _mat("barrier_red", Color("E2372C"), 0.5)
	var leg := _mat("barrier_leg", Color("3A3A40"), 0.6)
	for side in [-1.0, 1.0]:
		_part(root, _box(Vector3(0.1, 1.1, 0.5)), leg, Vector3(0.75 * side, 0.55, 0))
	for i in 5:
		_part(root, _box(Vector3(0.32, 0.36, 0.1)), stripe_r if i % 2 == 0 else stripe_w, Vector3(-0.64 + i * 0.32, 0.95, 0))
		_part(root, _box(Vector3(0.32, 0.24, 0.1)), stripe_w if i % 2 == 0 else stripe_r, Vector3(-0.64 + i * 0.32, 0.5, 0))
	var lamp := _part(root, _sphere(0.08), _glow_mat("barrier_lamp", Color("FFB300"), 3.0), Vector3(0.6, 1.2, 0))
	lamp.name = "Blink"
	_cones(root, 0.9)


static func _cones(root: Node3D, z_offset: float = 0.0) -> void:
	var cone_mat := _mat("cone_orange", Color("FF6F1A"), 0.5)
	var band := _mat("cone_band", Color("F7F7F7"), 0.5)
	for x in [-0.55, 0.0, 0.55]:
		_part(root, _cone(0.2, 0.7), cone_mat, Vector3(x, 0.35, z_offset))
		_part(root, _cyl(0.13, 0.1), band, Vector3(x, 0.42, z_offset))
		_part(root, _box(Vector3(0.44, 0.05, 0.44)), _mat("cone_base", Color("2A2A2A"), 0.8), Vector3(x, 0.025, z_offset))


static func _oil(root: Node3D) -> void:
	var oil := StandardMaterial3D.new()
	oil.albedo_color = Color(0.04, 0.04, 0.06)
	oil.roughness = 0.04
	oil.metallic = 0.6
	_part(root, _cyl(0.85, 0.02), oil, Vector3(0, 0.02, 0)).scale = Vector3(1.0, 1.0, 1.6)
	_part(root, _cyl(0.4, 0.021), _mat("oil_sheen", Color(0.25, 0.18, 0.40), 0.05, 0.5), Vector3(0.25, 0.022, 0.3))


static func _mud(root: Node3D) -> void:
	var mud := _mat("mud", Color("4E3523"), 0.35)
	_part(root, _cyl(0.9, 0.04), mud, Vector3(0, 0.02, 0)).scale = Vector3(1.0, 1.0, 1.8)
	var puddle := _mat("mud_water", Color(0.36, 0.28, 0.20), 0.05)
	_part(root, _cyl(0.45, 0.045), puddle, Vector3(-0.2, 0.03, 0.4))
	_part(root, _cyl(0.3, 0.045), puddle, Vector3(0.35, 0.03, -0.5))


static func _ramp(root: Node3D) -> void:
	var wedge := MeshInstance3D.new()
	wedge.mesh = _wedge(1.7, 0.75, 2.6)
	wedge.material_override = _mat("ramp_wood", Color("C98A3E"), 0.8)
	root.add_child(wedge)
	var stripe := _mat("ramp_stripe", Color("FFD23F"), 0.5)
	for side in [-1.0, 1.0]:
		var edge := _part(root, _box(Vector3(0.12, 0.06, 2.75)), stripe, Vector3(0.8 * side, 0.4, 0))
		edge.rotation.x = atan2(0.75, 2.6)
	# Arrows on the face.
	for i in 2:
		var arrow := _part(root, _prism(0.5, 0.36, 0.02), _mat("ramp_arrow", Color("FFFFFF"), 0.5), Vector3(0, 0.22 + 0.3 * i, 0.55 - 0.9 * i))
		arrow.rotation.x = -PI * 0.5 + atan2(0.75, 2.6)


## Kenney Car Kit cars for the traffic (their own colours), with the
## code-built CNG mixed in so the road still looks like Bangladesh.
const TRAFFIC_CARS: Array[String] = ["sedan", "taxi", "van", "hatchback-sports", "suv", "police", "sedan-sports", "suv-luxury"]
const TRAFFIC_BIG: Array[String] = ["truck", "delivery", "garbage-truck", "firetruck"]


static func _traffic(root: Node3D, rng: RandomNumberGenerator, big: bool) -> void:
	var kinds: Array = ["pickup", "cng"] if big else ["jeep", "mini", "cng", "sports"]
	var info := {
		"kind": kinds[rng.randi() % kinds.size()],
		"color": TRAFFIC_COLORS[rng.randi() % TRAFFIC_COLORS.size()],
		"trim": rng.randi() % 3,
	}
	var kit_model := ""
	if info["kind"] != "cng" or rng.randf() < 0.4:
		var pool: Array[String] = TRAFFIC_BIG if big else TRAFFIC_CARS
		kit_model = pool[rng.randi() % pool.size()]
		if ResourceLoader.exists(VehicleBuilder.CAR_KIT_DIR + kit_model + ".glb"):
			info = {"kind": "sports", "car_kit": kit_model, "premium": true, "own_colour": true}
		else:
			kit_model = ""
	_vehicle(root, info)
	if not kit_model.is_empty():
		# Tail lights face the player.
		var kit_tail := _glow_mat("tail", Color("FF3B2F"), 2.4)
		for side in [-1.0, 1.0]:
			_part(root, _box(Vector3(0.22, 0.1, 0.04)), kit_tail, Vector3(0.52 * side, 0.62, 1.4 if not big else 1.62))
		return
	if big:
		# A load of crates on the pickup (reads as a small truck).
		var crate := _mat("crate", Color("A77B4B"), 0.9)
		_part(root, _box(Vector3(1.2, 0.7, 1.2)), crate, Vector3(0, 1.4, 0.75))
	# Tail lights face the player.
	var tail := _glow_mat("tail", Color("FF3B2F"), 2.4)
	for side in [-1.0, 1.0]:
		_part(root, _box(Vector3(0.2, 0.1, 0.04)), tail, Vector3(0.55 * side, 0.75, 1.32))


static func _vehicle(root: Node3D, info: Dictionary) -> void:
	var body: Node3D = VehicleBuilder.build(info)
	# Same direction as the player: the back faces the camera.
	root.add_child(body)
	root.set_meta("wheels", body.get_meta("wheels", []))


static func _float_log(root: Node3D) -> void:
	var trunk := _part(root, _cyl(0.4, 1.9), _mat("wet_bark", Color("4A3524"), 0.5), Vector3(0, 0.12, 0))
	trunk.rotation.z = PI * 0.5
	trunk.rotation.y = 0.35
	_foam_ring(root, 1.2)


static func _float_tree(root: Node3D, rng: RandomNumberGenerator) -> void:
	_float_log(root)
	var leaves := _mat("float_leaves", Color("3F7A32"), 0.8)
	for i in 4:
		_part(root, _sphere(0.42 + rng.randf() * 0.2), leaves, Vector3(-0.7 + i * 0.45, 0.45 + rng.randf() * 0.2, rng.randf_range(-0.3, 0.3)))


static func _foam_ring(root: Node3D, radius: float) -> void:
	var foam := _mat("foam", Color(0.92, 0.96, 1.0, 0.75), 0.3)
	foam.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_part(root, _cyl(radius, 0.02), foam, Vector3(0, 0.03, 0))


static func _wave(root: Node3D, width: float) -> void:
	# A tall breaking crest of water with foam on top.
	var water := _mat("wave_water", Color(0.16, 0.42, 0.55, 0.92), 0.1)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var crest := MeshInstance3D.new()
	crest.mesh = _wave_mesh(width)
	crest.material_override = water
	root.add_child(crest)
	var foam := _mat("wave_foam", Color(0.95, 0.98, 1.0), 0.4)
	var top := _part(root, _cyl(0.14, width), foam, Vector3(0, 1.45, -0.2))
	top.rotation.z = PI * 0.5
	for i in int(width / 0.5):
		_part(root, _sphere(0.18), foam, Vector3(-width * 0.5 + 0.25 + i * 0.5, 1.5, -0.25 + 0.1 * (i % 2)))


static func _bank(root: Node3D, ride: String) -> void:
	# A long low bank of mud and reeds (boat) or a cliff wall (bike / runner).
	if ride == "boat":
		_part(root, _box(Vector3(1.9, 0.5, 1.0)), _mat("bank_mud", Color("6A5236"), 1.0), Vector3(0, 0.15, 0))
		var reed := _mat("reed", Color("7FA545"), 0.9)
		for i in 6:
			_part(root, _cyl(0.04, 1.4), reed, Vector3(-0.75 + i * 0.3, 0.9, -0.2 + 0.15 * (i % 3)))
	else:
		_part(root, _box(Vector3(1.9, 1.6, 1.0)), _mat("cliff", Color("8D8478"), 1.0), Vector3(0, 0.8, 0))
		_part(root, _box(Vector3(2.0, 0.2, 1.05)), _mat("cliff_grass", Color("5E8C3A"), 1.0), Vector3(0, 1.62, 0))


static func _plank(root: Node3D) -> void:
	# One lane of a narrow bamboo bridge over water (the sides are gaps).
	var plank := _mat("plank", Color("8A5A34"), 0.85)
	_part(root, _box(Vector3(1.5, 0.1, 1.0)), plank, Vector3(0, 0.05, 0))
	var bamboo := _mat("bamboo", Color("C9A25A"), 0.7)
	for side in [-1.0, 1.0]:
		var rail := _part(root, _cyl(0.04, 1.0), bamboo, Vector3(0.8 * side, 0.55, 0))
		rail.rotation.x = PI * 0.5
		_part(root, _cyl(0.04, 0.6), bamboo, Vector3(0.8 * side, 0.3, 0))


static func _current(root: Node3D) -> void:
	var glow := _glow_mat("current_arrow", Color(0.55, 0.92, 1.0), 1.4)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color.a = 0.8
	for i in 3:
		var arrow := _part(root, _prism(0.8, 0.6, 0.02), glow, Vector3(0, 0.06, 1.2 - i * 1.2))
		arrow.rotation.x = -PI * 0.5


static func _hyacinth(root: Node3D, rng: RandomNumberGenerator) -> void:
	var leaf := _mat("hyacinth_leaf", Color("3E8C3A"), 0.8)
	var flower := _mat("hyacinth_flower", Color("B08AE0"), 0.7)
	for i in 7:
		var p := Vector3(rng.randf_range(-0.8, 0.8), 0.08, rng.randf_range(-1.2, 1.2))
		_part(root, _sphere(0.28), leaf, p).scale = Vector3(1.0, 0.45, 1.0)
		if i % 2 == 0:
			_part(root, _sphere(0.1), flower, p + Vector3(0, 0.2, 0))


static func _flood_lane(root: Node3D) -> void:
	# Deep muddy water in one lane, with ripples.
	var water := _mat("flood_deep", Color(0.36, 0.42, 0.40, 0.9), 0.08)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_part(root, _box(Vector3(1.9, 0.04, 2.6)), water, Vector3(0, 0.06, 0))
	var ripple := _mat("flood_ripple", Color(0.85, 0.92, 0.95, 0.6), 0.2)
	ripple.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in 3:
		_part(root, _cyl(0.25 + i * 0.22, 0.01), ripple, Vector3(0.2 * (i - 1), 0.09, -0.4 + i * 0.4))


static func _flood_sheet(root: Node3D) -> void:
	# Shallow flood water over the whole road and its sides (looks only).
	var water := _mat("flood_sheet", Color(0.42, 0.52, 0.50, 0.55), 0.05)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_part(root, _box(Vector3(16.0, 0.02, 9.0)), water, Vector3(0, 0.035, 0))


static func _warn_ring(root: Node3D) -> void:
	# A red warning mark where a rock will land (glows in rain and at night).
	var glow := _glow_mat("warn_ring", Color(1.0, 0.18, 0.1), 2.4)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.albedo_color.a = 0.85
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.72
	torus.outer_radius = 0.9
	torus.rings = 24
	torus.ring_segments = 6
	ring.mesh = torus
	ring.material_override = glow
	ring.position.y = 0.06
	ring.scale = Vector3(1.0, 0.15, 1.0)
	ring.name = "WarnRing"
	root.add_child(ring)
	var cross := _part(root, _box(Vector3(1.3, 0.02, 0.16)), glow, Vector3(0, 0.07, 0))
	cross.rotation.y = PI * 0.25
	var cross2 := _part(root, _box(Vector3(1.3, 0.02, 0.16)), glow, Vector3(0, 0.07, 0))
	cross2.rotation.y = -PI * 0.25


static func _bridge_deck(root: Node3D) -> void:
	# An old road bridge across the river, on top of the pillar row.
	var concrete := _mat("deck_concrete", Color("A8A196"), 0.9)
	_part(root, _box(Vector3(60.0, 1.0, 6.0)), concrete, Vector3(0, 6.9, 0))
	var rail := _mat("deck_rail", Color("D9534F"), 0.6)
	for side in [-1.0, 1.0]:
		_part(root, _box(Vector3(60.0, 0.8, 0.15)), rail, Vector3(0, 7.8, 2.9 * side))
	var lamp := _glow_mat("deck_lamp", Color(1.0, 0.85, 0.5), 2.4)
	for i in 5:
		_part(root, _box(Vector3(0.3, 0.2, 0.3)), lamp, Vector3(-12.0 + i * 6.0, 6.35, 0))
	# Banks where the bridge lands, far to the sides.
	for side in [-1.0, 1.0]:
		_part(root, _box(Vector3(2.0, 7.4, 6.0)), concrete, Vector3(29.0 * side, 3.2, 0))


static func _pillar(root: Node3D) -> void:
	# A brick and concrete bridge pillar standing in the river.
	var concrete := _mat("pillar_concrete", Color("9A938A"), 0.9)
	_part(root, _box(Vector3(1.5, 7.0, 1.2)), concrete, Vector3(0, 3.0, 0))
	_part(root, _box(Vector3(1.8, 0.4, 1.5)), _mat("pillar_cap", Color("7C756C"), 0.9), Vector3(0, 0.1, 0))
	var stripe := _glow_mat("pillar_stripe", Color(1.0, 0.75, 0.1), 1.2)
	for i in 3:
		_part(root, _box(Vector3(1.52, 0.18, 1.22)), stripe, Vector3(0, 0.6 + i * 0.6, 0))
	_foam_ring(root, 1.0)


# =============================================================================
# Meshes and materials
# =============================================================================

static func _part(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.material_override = material
	inst.position = pos
	parent.add_child(inst)
	return inst


static func _mat(key: String, color: Color, roughness: float = 0.8, metallic: float = 0.0) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = roughness
		mat.metallic = metallic
		_materials[key] = mat
	return _materials[key]


static func _glow_mat(key: String, color: Color, energy: float) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = energy
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_materials[key] = mat
	return _materials[key]


static func _box(size: Vector3) -> BoxMesh:
	var key := "box_%s" % size
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	return _meshes[key]


static func _cyl(radius: float, height: float) -> CylinderMesh:
	var key := "cyl_%s_%s" % [radius, height]
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 12
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


static func _cone(radius: float, height: float) -> CylinderMesh:
	var key := "cone_%s_%s" % [radius, height]
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.01
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 12
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


static func _sphere(radius: float) -> SphereMesh:
	var key := "sphere_%s" % radius
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 10
		mesh.rings = 6
		_meshes[key] = mesh
	return _meshes[key]


## A flat triangle (arrow head / chevron), pointing +Y, `depth` thick.
static func _prism(width: float, height: float, depth: float) -> PrismMesh:
	var key := "prism_%s_%s_%s" % [width, height, depth]
	if not _meshes.has(key):
		var mesh := PrismMesh.new()
		mesh.size = Vector3(width, height, depth)
		_meshes[key] = mesh
	return _meshes[key]


## A ramp: low at the near end (+Z), `height` high at the far end (-Z).
static func _wedge(width: float, height: float, length: float) -> ArrayMesh:
	var key := "wedge_%s_%s_%s" % [width, height, length]
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw := width * 0.5
	var hl := length * 0.5
	var a := Vector3(-hw, 0, hl)
	var b := Vector3(hw, 0, hl)
	var c := Vector3(hw, height, -hl)
	var d := Vector3(-hw, height, -hl)
	var e := Vector3(-hw, 0, -hl)
	var f := Vector3(hw, 0, -hl)
	for tri in [[a, c, b], [a, d, c], [e, f, c], [e, c, d], [a, e, d], [b, c, f]]:
		for v: Vector3 in tri:
			st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


## A curling wave crest: a ribbon that rises from the water and leans
## forward (toward the player).
static func _wave_mesh(width: float) -> ArrayMesh:
	var key := "wave_%s" % width
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile: Array[Vector2] = [Vector2(1.0, 0.0), Vector2(0.5, 0.6), Vector2(0.0, 1.15), Vector2(-0.25, 1.45), Vector2(0.15, 1.5), Vector2(-0.9, 0.0)]
	var hw := width * 0.5
	for i in profile.size() - 1:
		var p0: Vector2 = profile[i]
		var p1: Vector2 = profile[i + 1]
		var a := Vector3(-hw, p0.y, p0.x)
		var b := Vector3(hw, p0.y, p0.x)
		var c := Vector3(hw, p1.y, p1.x)
		var d := Vector3(-hw, p1.y, p1.x)
		for v in [a, b, c, a, c, d]:
			st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh
