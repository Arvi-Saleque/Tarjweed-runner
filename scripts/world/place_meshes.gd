extends RefCounted
## PlaceMeshes - Low-poly props for the new Letters places, built in code.
##
## The ghat, jetty, tea stall, sail boat, fair stalls, wheel and flags are real
## models now: get_mesh hands them over from PremiumMeshes.
##
## River ghat (নদীর ঘাট): lift net (vesal), kash flowers, water hyacinth.
## Tea garden (চা বাগান): terraced rows of tea bushes, shade trees and far
## tea hills.
## Sea beach (সমুদ্র সৈকত): jhau (casuarina) trees, beach umbrellas, a
## painted fishing boat, shells, red crabs and surf foam.
## Village fair (মেলা): strings of light bulbs, a balloon seller.
##
## Same rules as VillageMeshes: one mesh per prop with vertex colours and flat
## normals, the shared rice material (no new shader), so every copy of a prop
## in a chunk is one MultiMesh draw. Bulbs and lanterns use one small unshaded
## glow material instead, so they shine at night.

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")

const KINDS: Array[String] = [
	"ghat_steps", "jetty", "lift_net", "tea_stall", "kash", "hyacinth", "sail_boat",
	"tea_terrace_a", "tea_terrace_b", "shade_tree", "tea_hill",
	"jhau", "umbrella", "sea_boat", "shells", "crab", "surf",
	"stall", "stall_b", "stall_c", "stall_lights", "wheel_stand", "wheel", "bulbs", "flags", "balloons", "lantern",
]
## Kinds drawn with the unshaded glow material.
const GLOW_KINDS: Array[String] = ["stall_lights", "bulbs", "lantern"]
## Kinds that lie flat and never cast shadows.
const NO_SHADOW_KINDS: Array[String] = ["hyacinth", "shells", "crab", "surf", "stall_lights", "bulbs", "lantern", "flags"]
## Big kinds that should be seen from far away.
const FAR_KINDS: Array[String] = ["tea_hill", "jhau", "shade_tree", "wheel_stand", "sail_boat", "tea_terrace_a", "tea_terrace_b"]

## Tea terraces: row spacing and rise, so planners can stand trees on them.
const TERRACE_STEP_X: float = 2.3
const TERRACE_STEP_Y: float = 0.5
const TERRACE_ROWS: int = 10
const TERRACE_LENGTH: float = 10.0
## Nagordola: wheel hub height and radius.
const WHEEL_HUB_Y: float = 7.2

const BAMBOO: Color = Color(0.62, 0.52, 0.30)
const BAMBOO_DARK: Color = Color(0.48, 0.40, 0.22)
const NET: Color = Color(0.72, 0.70, 0.62)
const WOOD: Color = Color(0.45, 0.31, 0.19)
const WOOD_LIGHT: Color = Color(0.58, 0.42, 0.26)
const KASH_STEM: Color = Color(0.58, 0.62, 0.36)
const KASH_FLOWER: Color = Color(0.97, 0.96, 0.92)
const HYACINTH_LEAF: Color = Color(0.22, 0.50, 0.18)
const HYACINTH_FLOWER: Color = Color(0.70, 0.58, 0.92)

const TEA_TOP: Color = Color(0.36, 0.62, 0.20)
const TEA_SIDE: Color = Color(0.18, 0.40, 0.12)
const TEA_SOIL: Color = Color(0.45, 0.33, 0.22, 0.9)
const TEA_SOIL_TOP: Color = Color(0.40, 0.46, 0.22)
const SHADE_BARK: Color = Color(0.70, 0.68, 0.62)
const SHADE_LEAF_TOP: Color = Color(0.40, 0.62, 0.24)
const SHADE_LEAF_BOTTOM: Color = Color(0.20, 0.38, 0.14)
const HILL_LIGHT: Color = Color(0.36, 0.58, 0.22)
const HILL_DARK: Color = Color(0.22, 0.42, 0.16)

const JHAU_BARK: Color = Color(0.36, 0.28, 0.22)
const JHAU_TOP: Color = Color(0.30, 0.46, 0.26)
const JHAU_BOTTOM: Color = Color(0.16, 0.30, 0.16)
const UMBRELLA_COLORS: Array[Color] = [Color(0.95, 0.30, 0.25), Color(0.98, 0.84, 0.25), Color(0.20, 0.55, 0.85), Color(0.98, 0.97, 0.94)]
const SEA_BOAT_HULL: Color = Color(0.16, 0.36, 0.58)
const SEA_BOAT_BAND: Color = Color(0.95, 0.78, 0.22)
const SEA_BOAT_RED: Color = Color(0.82, 0.22, 0.18)
const SHELL_A: Color = Color(0.98, 0.90, 0.82)
const SHELL_B: Color = Color(0.96, 0.70, 0.60)
const STARFISH: Color = Color(0.95, 0.55, 0.25)
const CRAB_RED: Color = Color(0.86, 0.18, 0.12)
const FOAM: Color = Color(0.97, 0.98, 0.98)

const BULB_COLORS: Array[Color] = [Color(1.0, 0.85, 0.35), Color(1.0, 0.45, 0.35), Color(0.45, 0.85, 1.0), Color(0.55, 1.0, 0.45), Color(1.0, 0.55, 0.90)]
const FLAG_COLORS: Array[Color] = [Color(0.95, 0.25, 0.25), Color(0.98, 0.82, 0.20), Color(0.20, 0.65, 0.35), Color(0.25, 0.50, 0.90), Color(0.95, 0.50, 0.80)]
const WIRE: Color = Color(0.20, 0.18, 0.16)

static var _meshes: Dictionary = {}
static var _glow_material: StandardMaterial3D = null


static func has_kind(kind: String) -> bool:
	return KINDS.has(kind)


static func get_mesh(kind: String) -> ArrayMesh:
	if PremiumMeshes.has_kind(kind):
		return PremiumMeshes.get_mesh(kind)
	if _meshes.has(kind):
		return _meshes[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	match kind:
		"lift_net": _build_lift_net(st)
		"kash": _build_kash(st)
		"hyacinth": _build_hyacinth(st)
		"tea_terrace_a": _build_tea_terrace(st, 11)
		"tea_terrace_b": _build_tea_terrace(st, 37)
		"shade_tree": _build_shade_tree(st)
		"tea_hill": _build_tea_hill(st)
		"jhau": _build_jhau(st)
		"umbrella": _build_umbrella(st)
		"sea_boat": _build_sea_boat(st)
		"shells": _build_shells(st)
		"crab": _build_crab(st)
		"surf": _build_surf(st)
		"stall_lights": _build_stall_lights(st)
		"bulbs": _build_bulbs(st)
		"balloons": _build_balloons(st)
		"lantern": _build_lantern(st)
		_:
			push_warning("PlaceMeshes: unknown kind '%s'" % kind)
			return null
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	if GLOW_KINDS.has(kind):
		mesh.surface_set_material(0, get_glow_material())
	else:
		mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	_meshes[kind] = mesh
	return mesh


## Bulbs and lanterns: unshaded vertex colour, so they stay bright at night
## (and bloom on High, where glow is on).
static func get_glow_material() -> StandardMaterial3D:
	if _glow_material == null:
		_glow_material = StandardMaterial3D.new()
		_glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_material.vertex_color_use_as_albedo = true
		_glow_material.vertex_color_is_srgb = true
		_glow_material.albedo_color = Color(1.25, 1.25, 1.25)
		_glow_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	return _glow_material


# =============================================================================
# RIVER GHAT
# =============================================================================

## Lift net (vesal jaal): two crossed bamboo poles hold a square net over the
## water; a long lever pole goes back to the bank. Origin at the bank, net
## out along local +Z.
static func _build_lift_net(st: SurfaceTool) -> void:
	var hub := Vector3(0.0, 2.6, 3.2)
	var corners: Array[Vector3] = [
		Vector3(-1.8, 0.5, 1.6), Vector3(1.8, 0.5, 1.6), Vector3(1.8, 0.5, 4.8), Vector3(-1.8, 0.5, 4.8),
	]
	for c in corners:
		VM._stick(st, hub, c, 0.04, BAMBOO)
	# Net: a slightly sagging square in two triangles per side.
	var sag := Vector3(0.0, 0.15, 3.2)
	for i in 4:
		VM._tri(st, corners[i], corners[(i + 1) % 4], sag, NET)
	# Lever pole to the bank, with a post.
	VM._stick(st, hub, Vector3(0.0, 0.9, -2.2), 0.05, BAMBOO_DARK)
	VM._stick(st, Vector3(0.0, 0.0, -0.4), Vector3(0.0, 1.5, -0.2), 0.06, BAMBOO_DARK)


## Kash flowers (kash phul): a clump of tall grass with white plumes.
static func _build_kash(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	for i in 9:
		var a: float = TAU * float(i) / 9.0 + rng.randf_range(-0.3, 0.3)
		var lean := Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(0.15, 0.45)
		var base := Vector3(cos(a) * 0.12, 0.0, sin(a) * 0.12)
		var top: Vector3 = base + lean + Vector3(0.0, rng.randf_range(1.2, 1.7), 0.0)
		VM._stick(st, base, top, 0.015, KASH_STEM)
		# Plume: a soft white tuft leaning further out.
		VM._clump(st, top + lean * 0.3 + Vector3(0.0, 0.18, 0.0), Vector3(0.09, 0.26, 0.09), KASH_FLOWER, KASH_FLOWER.darkened(0.08), 5 + i, 5, 3)
	for i in 6:
		var a: float = TAU * float(i) / 6.0
		VM._leaf(st, Vector3.ZERO, a, 0.8, 0.9, 0.5, 0.05, 0.2, KASH_STEM.darkened(0.2), KASH_STEM, 3)


## Water hyacinth (kochuripana): a floating mat of round leaves with a few
## pale purple flower spikes.
static func _build_hyacinth(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17
	for i in 10:
		var c := Vector3(rng.randf_range(-0.9, 0.9), 0.04, rng.randf_range(-0.6, 0.6))
		var r: float = rng.randf_range(0.16, 0.24)
		var ring := VM._ring(c, r, 6, rng.randf() * TAU)
		VM._cap(st, ring, c + Vector3(0.0, 0.12, 0.0), HYACINTH_LEAF if i % 2 == 0 else HYACINTH_LEAF.lightened(0.15))
	for i in 3:
		var base := Vector3(rng.randf_range(-0.6, 0.6), 0.1, rng.randf_range(-0.4, 0.4))
		VM._stick(st, base, base + Vector3(0.0, 0.35, 0.0), 0.015, HYACINTH_LEAF)
		VM._clump(st, base + Vector3(0.0, 0.42, 0.0), Vector3(0.07, 0.12, 0.07), HYACINTH_FLOWER, HYACINTH_FLOWER.darkened(0.15), 3 + i, 5, 3)


# =============================================================================
# TEA GARDEN
# =============================================================================

## A terraced hillside of tea, TERRACE_LENGTH along local Z (from 0 to -10)
## and rising away from the road along local +X: soil steps, each with a row
## of round-topped tea bushes clipped to waist height.
static func _build_tea_terrace(st: SurfaceTool, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var length: float = TERRACE_LENGTH
	for i in TERRACE_ROWS:
		var x0: float = float(i) * TERRACE_STEP_X
		var x1: float = x0 + TERRACE_STEP_X
		var y: float = float(i) * TERRACE_STEP_Y
		# Riser (front of the step) and the flat soil top.
		if i > 0:
			VM._quad(st, Vector3(x0, y - TERRACE_STEP_Y, 0.0), Vector3(x0, y - TERRACE_STEP_Y, -length), Vector3(x0, y, -length), Vector3(x0, y, 0.0), TEA_SOIL)
		VM._quad(st, Vector3(x0, y, 0.0), Vector3(x0, y, -length), Vector3(x1, y, -length), Vector3(x1, y, 0.0), TEA_SOIL_TOP)
		# A row of bushes: overlapping clumps along the row.
		var bushes: int = 5
		for b in bushes:
			var z: float = -length * (float(b) + 0.5) / float(bushes) + rng.randf_range(-0.2, 0.2)
			var top: Color = TEA_TOP.lerp(TEA_TOP.lightened(0.12), rng.randf())
			VM._clump(st, Vector3(x0 + TERRACE_STEP_X * 0.45, y + 0.45, z), Vector3(0.85, 0.45, 1.25), top, TEA_SIDE, seed_value + i * 7 + b, 6, 3)
	# Back face so the terraces don't look hollow from far.
	var back_x: float = float(TERRACE_ROWS) * TERRACE_STEP_X
	var back_y: float = float(TERRACE_ROWS - 1) * TERRACE_STEP_Y
	VM._quad(st, Vector3(back_x, 0.0, 0.0), Vector3(back_x, 0.0, -length), Vector3(back_x, back_y, -length), Vector3(back_x, back_y, 0.0), TEA_SOIL)


## Shade tree of the tea garden: a tall pale trunk and a wide, flat, airy
## crown (like the koroi trees in Sylhet), about 9 m tall.
static func _build_shade_tree(st: SurfaceTool) -> void:
	var profile: Array[Vector2] = [Vector2(0.0, 0.2), Vector2(3.0, 0.16), Vector2(6.0, 0.13), Vector2(7.6, 0.10)]
	VM._trunk(st, profile, SHADE_BARK, SHADE_BARK.darkened(0.12))
	VM._stick(st, Vector3(0.0, 6.2, 0.0), Vector3(1.8, 7.8, 0.4), 0.08, SHADE_BARK)
	VM._stick(st, Vector3(0.0, 6.0, 0.0), Vector3(-1.6, 7.6, -0.6), 0.08, SHADE_BARK)
	VM._clump(st, Vector3(0.0, 8.2, 0.0), Vector3(3.6, 0.8, 3.2), SHADE_LEAF_TOP, SHADE_LEAF_BOTTOM, 23, 9, 3)
	VM._clump(st, Vector3(2.0, 8.0, 0.8), Vector3(1.8, 0.6, 1.6), SHADE_LEAF_TOP, SHADE_LEAF_BOTTOM, 29, 7, 3)
	VM._clump(st, Vector3(-1.8, 7.9, -0.9), Vector3(1.8, 0.6, 1.6), SHADE_LEAF_TOP, SHADE_LEAF_BOTTOM, 31, 7, 3)


## A far tea hill: a soft mound about 40 m wide and 14 m tall, striped with
## light and dark green rows of tea that follow the slope.
static func _build_tea_hill(st: SurfaceTool) -> void:
	var lon: int = 14
	var lat: int = 9
	var rx: float = 22.0
	var rz: float = 16.0
	var h: float = 14.0
	var rows: Array = []
	for j in lat:
		var t: float = float(j) / float(lat - 1)
		var r: float = cos(t * PI * 0.5)
		var y: float = sin(t * PI * 0.5) * h
		var row: Array[Vector3] = []
		for i in lon:
			var a: float = TAU * float(i) / float(lon)
			var wobble: float = 1.0 + 0.06 * sin(float(i) * 2.3 + float(j))
			row.append(Vector3(cos(a) * rx * r * wobble, y, sin(a) * rz * r * wobble))
		rows.append(row)
	for j in lat - 1:
		var lower: Array = rows[j]
		var upper: Array = rows[j + 1]
		var color: Color = HILL_LIGHT if j % 2 == 0 else HILL_DARK
		for i in lon:
			var n: int = (i + 1) % lon
			VM._quad(st, lower[i], lower[n], upper[n], upper[i], color)


# =============================================================================
# SEA BEACH
# =============================================================================

## Jhau (casuarina) tree: a thin trunk and a tall, narrow, feathery crown of
## stacked dark-green cones, about 10 m tall.
static func _build_jhau(st: SurfaceTool) -> void:
	var profile: Array[Vector2] = [Vector2(0.0, 0.16), Vector2(4.0, 0.12), Vector2(8.5, 0.06)]
	VM._trunk(st, profile, JHAU_BARK, JHAU_BARK.darkened(0.1))
	var tiers: int = 5
	for i in tiers:
		var t: float = float(i) / float(tiers - 1)
		var y: float = lerpf(3.2, 8.6, t)
		var r: float = lerpf(1.7, 0.5, t)
		var ring := VM._ring(Vector3(0.0, y, 0.0), r, 7, float(i) * 0.4)
		VM._cap(st, ring, Vector3(0.0, y + lerpf(2.4, 1.6, t), 0.0), JHAU_TOP.lerp(JHAU_BOTTOM, 1.0 - t * 0.6))
		VM._cap(st, ring, Vector3(0.0, y - 0.6, 0.0), JHAU_BOTTOM)


## Beach umbrella with two chairs under it. Origin at the pole's foot.
static func _build_umbrella(st: SurfaceTool) -> void:
	VM._stick(st, Vector3(0.0, 0.0, 0.0), Vector3(0.08, 2.3, 0.0), 0.03, Color(0.9, 0.9, 0.9))
	var segments: int = 8
	var apex := Vector3(0.08, 2.55, 0.0)
	for k in segments:
		var a0: float = TAU * float(k) / float(segments)
		var a1: float = TAU * float(k + 1) / float(segments)
		var p0 := Vector3(cos(a0) * 1.5 + 0.08, 2.0, sin(a0) * 1.5)
		var p1 := Vector3(cos(a1) * 1.5 + 0.08, 2.0, sin(a1) * 1.5)
		VM._tri(st, p0, p1, apex, UMBRELLA_COLORS[k % 2 if k % 4 < 2 else 2 + k % 2])
	# Two low chairs facing local +Z.
	for x: float in [-0.6, 0.6]:
		VM._quad(st, Vector3(x - 0.25, 0.25, 0.2), Vector3(x + 0.25, 0.25, 0.2), Vector3(x + 0.25, 0.25, 0.8), Vector3(x - 0.25, 0.25, 0.8), UMBRELLA_COLORS[1])
		VM._quad(st, Vector3(x - 0.25, 0.25, 0.2), Vector3(x + 0.25, 0.25, 0.2), Vector3(x + 0.25, 0.75, 0.0), Vector3(x - 0.25, 0.75, 0.0), UMBRELLA_COLORS[1].darkened(0.1))
		for dx: float in [-0.22, 0.22]:
			VM._stick(st, Vector3(x + dx, 0.0, 0.25), Vector3(x + dx, 0.25, 0.25), 0.015, WOOD)
			VM._stick(st, Vector3(x + dx, 0.0, 0.75), Vector3(x + dx, 0.25, 0.75), 0.015, WOOD)


## Painted sea fishing boat drawn up on the sand: a high curved prow and
## stern, blue hull with yellow and red bands. Along local X.
static func _build_sea_boat(st: SurfaceTool) -> void:
	var length: float = 7.0
	var beam: float = 0.95
	var sections: int = 14
	var prev: Array[Vector3] = []
	for i in sections + 1:
		var t: float = float(i) / float(sections)
		var x: float = (t - 0.5) * length
		var e: float = absf(2.0 * t - 1.0)
		var half_w: float = beam * pow(sin(PI * t), 0.7)
		var rim_y: float = 0.9 + 1.4 * pow(e, 4.0)
		var keel_y: float = 0.0 + 0.6 * pow(e, 2.5)
		var mid_y: float = lerpf(keel_y, rim_y, 0.55)
		var section: Array[Vector3] = [
			Vector3(x, rim_y, -half_w),
			Vector3(x, mid_y, -half_w * 0.9),
			Vector3(x, keel_y, 0.0),
			Vector3(x, mid_y, half_w * 0.9),
			Vector3(x, rim_y, half_w),
		]
		if i > 0:
			for j in 4:
				var color: Color = SEA_BOAT_BAND if j == 0 or j == 3 else SEA_BOAT_HULL
				if i % 4 == 0 and (j == 0 or j == 3):
					color = SEA_BOAT_RED
				VM._quad(st, prev[j], section[j], section[j + 1], prev[j + 1], color)
		prev = section
	for x: float in [-1.8, 0.0, 1.8]:
		VM._box(st, Vector3(x, 0.75, 0.0), Vector3(0.25, 0.06, beam * 1.6), WOOD_LIGHT, WOOD_LIGHT)
	# A small flag on a stick at the prow.
	VM._stick(st, Vector3(3.3, 2.0, 0.0), Vector3(3.3, 3.0, 0.0), 0.02, WOOD)
	VM._tri(st, Vector3(3.3, 3.0, 0.0), Vector3(3.3, 2.65, 0.0), Vector3(3.8, 2.85, 0.0), SEA_BOAT_RED)
	# Rolled net on board.
	VM._blob(st, Vector3(-0.9, 0.9, 0.0), Vector3(0.5, 0.25, 0.4), NET)


## A few sea shells and a starfish on the sand.
static func _build_shells(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 53
	for i in 6:
		var c := Vector3(rng.randf_range(-0.8, 0.8), 0.0, rng.randf_range(-0.8, 0.8))
		var ring := VM._ring(c + Vector3(0.0, 0.01, 0.0), rng.randf_range(0.05, 0.09), 5, rng.randf() * TAU)
		VM._cap(st, ring, c + Vector3(0.0, 0.06, 0.0), SHELL_A if i % 2 == 0 else SHELL_B)
	# Starfish: five thin arms.
	var center := Vector3(0.3, 0.02, -0.2)
	for k in 5:
		var a: float = TAU * float(k) / 5.0
		var tip := center + Vector3(cos(a) * 0.2, 0.0, sin(a) * 0.2)
		var side := Vector3(-sin(a), 0.0, cos(a)) * 0.04
		VM._tri(st, center + side, tip, center - side, STARFISH)
		VM._tri(st, center + side + Vector3(0.0, 0.02, 0.0), tip, center - side + Vector3(0.0, 0.02, 0.0), STARFISH.darkened(0.1))


## Little red crab (lal kakra) on the sand.
static func _build_crab(st: SurfaceTool) -> void:
	VM._blob(st, Vector3(0.0, 0.06, 0.0), Vector3(0.12, 0.05, 0.09), CRAB_RED)
	for side: float in [-1.0, 1.0]:
		for k in 3:
			var x: float = -0.06 + float(k) * 0.06
			VM._stick(st, Vector3(x, 0.05, side * 0.07), Vector3(x + 0.02, 0.0, side * 0.2), 0.008, CRAB_RED.darkened(0.15))
		VM._blob(st, Vector3(0.16, 0.07, side * 0.09), Vector3(0.05, 0.03, 0.04), CRAB_RED.lightened(0.1))
	for z: float in [-0.03, 0.03]:
		VM._stick(st, Vector3(0.08, 0.08, z), Vector3(0.1, 0.13, z), 0.006, Color(0.1, 0.1, 0.1))


## Surf foam: a long wavy white band lying on the water, 20 m along local Z.
static func _build_surf(st: SurfaceTool) -> void:
	var steps: int = 20
	var prev_a := Vector3.ZERO
	var prev_b := Vector3.ZERO
	for i in steps + 1:
		var z: float = -20.0 * float(i) / float(steps)
		var wave: float = sin(float(i) * 0.9) * 0.35 + sin(float(i) * 2.1) * 0.15
		var width: float = 0.5 + 0.25 * sin(float(i) * 1.7)
		var a := Vector3(wave - width, 0.0, z)
		var b := Vector3(wave + width, 0.0, z)
		if i > 0:
			VM._quad(st, prev_a, a, b, prev_b, FOAM)
		prev_a = a
		prev_b = b


# =============================================================================
# VILLAGE FAIR
# =============================================================================

## A row of glowing bulbs along a stall's front edge (same origin as "stall").
static func _build_stall_lights(st: SurfaceTool) -> void:
	var w: float = 3.0
	var d: float = 2.0
	for i in 7:
		var x: float = lerpf(-w * 0.5, w * 0.5, float(i) / 6.0)
		VM._blob(st, Vector3(x, 1.84, d * 0.5 + 0.30), Vector3(0.07, 0.09, 0.07), BULB_COLORS[i % BULB_COLORS.size()])


## A string of coloured bulbs hanging between two bamboo poles 8 m apart
## (along local Z), sagging in the middle.
static func _build_bulbs(st: SurfaceTool) -> void:
	var count: int = 14
	for i in count:
		var t: float = (float(i) + 0.5) / float(count)
		var z: float = -8.0 * t
		var y: float = 3.6 - sin(PI * t) * 0.8
		VM._blob(st, Vector3(0.0, y - 0.1, z), Vector3(0.08, 0.11, 0.08), BULB_COLORS[i % BULB_COLORS.size()])


## Balloon seller's bunch: a tall stick with a cluster of balloons.
static func _build_balloons(st: SurfaceTool) -> void:
	VM._stick(st, Vector3.ZERO, Vector3(0.0, 2.2, 0.0), 0.03, BAMBOO)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 9:
		var a: float = TAU * float(i) / 9.0
		var c := Vector3(cos(a) * 0.35, 2.8 + rng.randf_range(-0.2, 0.4), sin(a) * 0.35)
		VM._stick(st, Vector3(0.0, 2.2, 0.0), c - Vector3(0.0, 0.2, 0.0), 0.006, WIRE)
		VM._clump(st, c, Vector3(0.2, 0.25, 0.2), FLAG_COLORS[i % FLAG_COLORS.size()].lightened(0.15), FLAG_COLORS[i % FLAG_COLORS.size()], 40 + i, 6, 3)


## Hurricane lantern glow (harikel) hung on a bamboo post: drawn as the
## glowing glass only, the post comes from "flags"-style sticks.
static func _build_lantern(st: SurfaceTool) -> void:
	VM._blob(st, Vector3(0.0, 2.1, 0.0), Vector3(0.12, 0.16, 0.12), Color(1.0, 0.80, 0.40))
	VM._blob(st, Vector3(0.0, 2.3, 0.0), Vector3(0.08, 0.05, 0.08), Color(1.0, 0.65, 0.30))
