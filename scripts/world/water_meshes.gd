extends RefCounted
## WaterMeshes - low-poly props for the boat's places, built in code.
##
## Barishal's guava canal (বরিশালের পেয়ারা বাগান): guava trees heavy with
## pale green fruit, a bamboo sanko (footbridge) arching over the canal, a
## floating-market boat piled with guavas, raised orchard beds.
## Tanguar Haor (টাঙ্গুয়ার হাওর): hijol trees standing in the water, a raised
## island (kanda) for a homestead, reeds, and far blue hills.
## Both: ducks swimming in a small flock.
##
## Same rules as VillageMeshes and PlaceMeshes: one mesh per prop with vertex
## colours and flat normals, the shared rice material, so every copy of a prop
## in a chunk is one MultiMesh draw.

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")

const KINDS: Array[String] = [
	"guava_tree", "guava_bed", "sanko", "market_boat", "duck_flock",
	"hijol", "kanda", "reeds", "blue_hill", "bank_mud",
]
const NO_SHADOW_KINDS: Array[String] = ["duck_flock", "bank_mud", "blue_hill", "guava_bed"]
const FAR_KINDS: Array[String] = ["blue_hill", "hijol", "kanda", "guava_tree", "sanko"]

## The sanko's deck: highest over the middle of the canal, so a boat (and the
## camera behind it) passes under. y = SANKO_BASE + SANKO_RISE * (1 - (x/SANKO_HALF)^2)
const SANKO_HALF: float = 7.6
const SANKO_BASE: float = 0.35
const SANKO_RISE: float = 4.3

const GUAVA_BARK: Color = Color(0.55, 0.44, 0.36)
const GUAVA_BARK_DARK: Color = Color(0.44, 0.34, 0.27)
const GUAVA_LEAF_TOP: Color = Color(0.46, 0.66, 0.24)
const GUAVA_LEAF_BOTTOM: Color = Color(0.24, 0.42, 0.14)
const GUAVA_FRUIT: Color = Color(0.74, 0.86, 0.36)
const GUAVA_FRUIT_RIPE: Color = Color(0.90, 0.88, 0.40)
const BED_SOIL: Color = Color(0.40, 0.31, 0.21)
const BED_GRASS: Color = Color(0.34, 0.52, 0.18)
const BAMBOO: Color = Color(0.70, 0.60, 0.34)
const BAMBOO_DARK: Color = Color(0.52, 0.44, 0.24)
const HULL: Color = Color(0.36, 0.25, 0.16)
const HULL_DARK: Color = Color(0.26, 0.18, 0.12)
const BASKET: Color = Color(0.72, 0.56, 0.30)
const DUCK_WHITE: Color = Color(0.96, 0.95, 0.90)
const DUCK_BROWN: Color = Color(0.52, 0.38, 0.24)
const DUCK_BEAK: Color = Color(0.95, 0.62, 0.18)
const HIJOL_BARK: Color = Color(0.32, 0.27, 0.22)
const HIJOL_LEAF_TOP: Color = Color(0.30, 0.52, 0.20)
const HIJOL_LEAF_BOTTOM: Color = Color(0.14, 0.30, 0.12)
const KANDA_EARTH: Color = Color(0.50, 0.40, 0.26)
const KANDA_GRASS: Color = Color(0.38, 0.56, 0.20)
const REED_STEM: Color = Color(0.52, 0.58, 0.30)
const REED_TOP: Color = Color(0.82, 0.76, 0.56)
const HILL_NEAR: Color = Color(0.38, 0.50, 0.56)
const HILL_FAR: Color = Color(0.50, 0.60, 0.68)
const MUD: Color = Color(0.40, 0.32, 0.22)
const MUD_WET: Color = Color(0.30, 0.25, 0.18)

static var _meshes: Dictionary = {}


static func has_kind(kind: String) -> bool:
	return KINDS.has(kind)


static func get_mesh(kind: String) -> ArrayMesh:
	if _meshes.has(kind):
		return _meshes[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	match kind:
		"guava_tree": _build_guava_tree(st)
		"guava_bed": _build_guava_bed(st)
		"sanko": _build_sanko(st)
		"market_boat": _build_market_boat(st)
		"duck_flock": _build_duck_flock(st)
		"hijol": _build_hijol(st)
		"kanda": _build_kanda(st)
		"reeds": _build_reeds(st)
		"blue_hill": _build_blue_hill(st)
		"bank_mud": _build_bank_mud(st)
		_:
			push_warning("WaterMeshes: unknown kind '%s'" % kind)
			return null
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	_meshes[kind] = mesh
	return mesh


## The deck height of the sanko at x (local), for planners and tests.
static func sanko_height(x: float) -> float:
	var t: float = clampf(x / SANKO_HALF, -1.0, 1.0)
	return SANKO_BASE + SANKO_RISE * (1.0 - t * t)


# =============================================================================
# GUAVA CANAL (বরিশালের পেয়ারা বাগান)
# =============================================================================

## A guava tree: a short crooked trunk splitting low into three limbs, a
## wide, rather flat crown of light leaves and pale green guavas hanging
## below it. About 4 m tall.
static func _build_guava_tree(st: SurfaceTool) -> void:
	var profile: Array[Vector2] = [Vector2(0.0, 0.16), Vector2(0.8, 0.13), Vector2(1.3, 0.11)]
	VM._trunk(st, profile, GUAVA_BARK, GUAVA_BARK_DARK)
	var limbs: Array[Vector3] = [Vector3(1.1, 2.6, 0.3), Vector3(-0.9, 2.7, 0.6), Vector3(0.1, 2.8, -1.0)]
	for tip in limbs:
		VM._stick(st, Vector3(0.0, 1.2, 0.0), tip, 0.08, GUAVA_BARK)
	VM._clump(st, Vector3(0.0, 3.1, 0.0), Vector3(2.0, 0.95, 1.9), GUAVA_LEAF_TOP, GUAVA_LEAF_BOTTOM, 41, 10, 4)
	VM._clump(st, Vector3(1.3, 2.9, 0.4), Vector3(1.1, 0.7, 1.1), GUAVA_LEAF_TOP, GUAVA_LEAF_BOTTOM, 43, 8, 3)
	VM._clump(st, Vector3(-1.2, 2.95, -0.5), Vector3(1.1, 0.7, 1.0), GUAVA_LEAF_TOP, GUAVA_LEAF_BOTTOM, 47, 8, 3)
	# Guavas: round fruit hanging under the crown, a few ripening yellow.
	var rng := RandomNumberGenerator.new()
	rng.seed = 53
	for i in 16:
		var a: float = TAU * float(i) / 16.0 + rng.randf_range(-0.2, 0.2)
		var r: float = rng.randf_range(0.8, 2.0)
		var center := Vector3(cos(a) * r, rng.randf_range(2.15, 2.5), sin(a) * r * 0.95)
		var color: Color = GUAVA_FRUIT_RIPE if i % 5 == 0 else GUAVA_FRUIT
		VM._blob(st, center, Vector3(0.13, 0.15, 0.13), color)


## A raised orchard bed: a long low mound of earth with grass on top, about
## 3 m wide and 10 m long (local Z). Narrow ditches of water run between
## beds; the planner lays the water.
static func _build_guava_bed(st: SurfaceTool) -> void:
	var w: float = 1.5
	var top_w: float = 1.25
	var h: float = 0.35
	var l: float = 5.0
	VM._quad(st, Vector3(-top_w, h, l), Vector3(top_w, h, l), Vector3(top_w, h, -l), Vector3(-top_w, h, -l), BED_GRASS)
	VM._quad(st, Vector3(top_w, h, l), Vector3(w, -0.05, l), Vector3(w, -0.05, -l), Vector3(top_w, h, -l), BED_SOIL)
	VM._quad(st, Vector3(-w, -0.05, l), Vector3(-top_w, h, l), Vector3(-top_w, h, -l), Vector3(-w, -0.05, -l), BED_SOIL)


## Sanko: a thin bamboo footbridge arching right over the canal (local X
## across the water), two bamboo poles for the deck, a hand rail on one side
## and crossed bamboo legs standing in the water near the banks.
static func _build_sanko(st: SurfaceTool) -> void:
	var steps: int = 14
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_rail := Vector3.ZERO
	for i in steps + 1:
		var x: float = lerpf(-SANKO_HALF - 1.4, SANKO_HALF + 1.4, float(i) / float(steps))
		var y: float = sanko_height(x) if absf(x) <= SANKO_HALF else SANKO_BASE - 0.1 * (absf(x) - SANKO_HALF)
		var l := Vector3(x, y, -0.12)
		var r := Vector3(x, y, 0.12)
		var rail := Vector3(x, y + 0.95, -0.2)
		if i > 0:
			VM._stick(st, prev_l, l, 0.07, BAMBOO)
			VM._stick(st, prev_r, r, 0.07, BAMBOO_DARK)
			VM._stick(st, prev_rail, rail, 0.045, BAMBOO)
		if i % 2 == 0:
			VM._stick(st, l, rail, 0.035, BAMBOO_DARK)
		prev_l = l
		prev_r = r
		prev_rail = rail
	# Crossed legs near each bank, standing in the water.
	for side: float in [-1.0, 1.0]:
		for x: float in [5.0, 6.9]:
			var top_y: float = sanko_height(x)
			VM._stick(st, Vector3(side * (x - 0.45), -0.6, -0.5), Vector3(side * x, top_y, 0.0), 0.06, BAMBOO_DARK)
			VM._stick(st, Vector3(side * (x + 0.45), -0.6, 0.5), Vector3(side * x, top_y, 0.0), 0.06, BAMBOO_DARK)


## A floating-market boat (ভাসমান হাট): a low wooden dingi with a heap of
## guavas in round bamboo baskets. About 5 m long along local Z.
static func _build_market_boat(st: SurfaceTool) -> void:
	var half_l: float = 2.5
	var half_w: float = 0.62
	var depth: float = 0.42
	# Hull: tapered box with pointed ends.
	var top_ring: Array[Vector3] = [
		Vector3(0.0, depth + 0.18, -half_l), Vector3(half_w, depth, -half_l * 0.55), Vector3(half_w, depth, half_l * 0.55),
		Vector3(0.0, depth + 0.18, half_l), Vector3(-half_w, depth, half_l * 0.55), Vector3(-half_w, depth, -half_l * 0.55),
	]
	var bottom_ring: Array[Vector3] = [
		Vector3(0.0, 0.1, -half_l + 0.4), Vector3(half_w * 0.6, -0.05, -half_l * 0.45), Vector3(half_w * 0.6, -0.05, half_l * 0.45),
		Vector3(0.0, 0.1, half_l - 0.4), Vector3(-half_w * 0.6, -0.05, half_l * 0.45), Vector3(-half_w * 0.6, -0.05, -half_l * 0.45),
	]
	for i in 6:
		var j: int = (i + 1) % 6
		VM._quad(st, bottom_ring[i], bottom_ring[j], top_ring[j], top_ring[i], HULL if i % 2 == 0 else HULL_DARK)
	# Deck boards inside.
	VM._quad(st, Vector3(-half_w * 0.9, depth - 0.12, half_l * 0.5), Vector3(half_w * 0.9, depth - 0.12, half_l * 0.5),
		Vector3(half_w * 0.9, depth - 0.12, -half_l * 0.5), Vector3(-half_w * 0.9, depth - 0.12, -half_l * 0.5), HULL.lightened(0.15))
	# Baskets heaped with guavas.
	var rng := RandomNumberGenerator.new()
	rng.seed = 61
	for z: float in [-1.0, 0.0, 1.0]:
		var ring := VM._ring(Vector3(0.0, depth - 0.12, z), 0.42, 8)
		var top := VM._ring(Vector3(0.0, depth + 0.18, z), 0.5, 8)
		VM._tube(st, ring, top, BASKET)
		for k in 9:
			var a: float = TAU * float(k) / 9.0
			var r: float = 0.28 if k < 8 else 0.0
			VM._blob(st, Vector3(cos(a) * r, depth + 0.24 + (0.1 if k == 8 else 0.0), z + sin(a) * r),
				Vector3(0.12, 0.12, 0.12), GUAVA_FRUIT if rng.randf() < 0.8 else GUAVA_FRUIT_RIPE)


## A flock of five ducks swimming one behind the other, about 2 m long.
static func _build_duck_flock(st: SurfaceTool) -> void:
	var spots: Array[Vector3] = [Vector3(0.0, 0.0, -0.9), Vector3(0.35, 0.0, -0.35), Vector3(-0.3, 0.0, 0.1), Vector3(0.25, 0.0, 0.55), Vector3(-0.15, 0.0, 1.0)]
	for i in spots.size():
		var p: Vector3 = spots[i]
		var body: Color = DUCK_WHITE if i % 3 != 1 else DUCK_BROWN
		var s: float = 1.0 if i == 0 else 0.85
		VM._blob(st, p + Vector3(0.0, 0.08, 0.04) * s, Vector3(0.14, 0.09, 0.22) * s, body)
		VM._blob(st, p + Vector3(0.0, 0.17, 0.12) * s, Vector3(0.05, 0.05, 0.05) * s, body.darkened(0.04))
		VM._blob(st, p + Vector3(0.0, 0.26, -0.13) * s, Vector3(0.07, 0.07, 0.07) * s, body)
		VM._stick(st, p + Vector3(0.0, 0.12, -0.1) * s, p + Vector3(0.0, 0.25, -0.13) * s, 0.04 * s, body)
		VM._blob(st, p + Vector3(0.0, 0.25, -0.22) * s, Vector3(0.03, 0.018, 0.05) * s, DUCK_BEAK)


# =============================================================================
# TANGUAR HAOR (টাঙ্গুয়ার হাওর)
# =============================================================================

## Hijol tree standing in the haor water: a dark trunk flared at the water
## line, a few crooked limbs and a broad, low umbrella crown. About 6 m tall.
static func _build_hijol(st: SurfaceTool) -> void:
	var profile: Array[Vector2] = [Vector2(-0.6, 0.42), Vector2(0.1, 0.3), Vector2(1.6, 0.2), Vector2(3.4, 0.15)]
	VM._trunk(st, profile, HIJOL_BARK, HIJOL_BARK.darkened(0.1))
	VM._stick(st, Vector3(0.0, 3.0, 0.0), Vector3(1.8, 4.4, 0.4), 0.1, HIJOL_BARK)
	VM._stick(st, Vector3(0.0, 3.1, 0.0), Vector3(-1.6, 4.6, -0.5), 0.1, HIJOL_BARK)
	VM._stick(st, Vector3(0.0, 3.2, 0.0), Vector3(0.2, 4.8, 1.6), 0.09, HIJOL_BARK)
	VM._clump(st, Vector3(0.0, 5.0, 0.0), Vector3(3.0, 1.0, 2.7), HIJOL_LEAF_TOP, HIJOL_LEAF_BOTTOM, 71, 11, 4)
	VM._clump(st, Vector3(1.9, 4.7, 0.6), Vector3(1.4, 0.7, 1.3), HIJOL_LEAF_TOP, HIJOL_LEAF_BOTTOM, 73, 8, 3)
	VM._clump(st, Vector3(-1.8, 4.8, -0.7), Vector3(1.4, 0.7, 1.3), HIJOL_LEAF_TOP, HIJOL_LEAF_BOTTOM, 79, 8, 3)


## Kanda: a low raised island of earth in the haor, about 14 by 10 m, for a
## homestead. Grass on top, earth sides sloping into the water.
static func _build_kanda(st: SurfaceTool) -> void:
	var sides: int = 12
	var top_ring: Array[Vector3] = []
	var low_ring: Array[Vector3] = []
	for i in sides:
		var a: float = TAU * float(i) / float(sides)
		var wobble: float = 1.0 + 0.08 * sin(float(i) * 2.7)
		top_ring.append(Vector3(cos(a) * 6.0 * wobble, 0.75, sin(a) * 4.2 * wobble))
		low_ring.append(Vector3(cos(a) * 7.4 * wobble, -0.3, sin(a) * 5.4 * wobble))
	VM._tube(st, low_ring, top_ring, KANDA_EARTH)
	VM._cap(st, top_ring, Vector3(0.0, 0.8, 0.0), KANDA_GRASS)


## A clump of tall reeds (nol-khagra) at the water's edge, feathery tops.
static func _build_reeds(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 83
	for i in 11:
		var a: float = rng.randf() * TAU
		var r: float = rng.randf_range(0.0, 0.6)
		var base := Vector3(cos(a) * r, -0.1, sin(a) * r)
		var tip := base + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(1.6, 2.4), rng.randf_range(-0.3, 0.3))
		VM._stick(st, base, tip, 0.025, REED_STEM)
		VM._blob(st, tip + Vector3(0.0, 0.18, 0.0), Vector3(0.07, 0.24, 0.07), REED_TOP)


## Far blue hills (the hills of Meghalaya seen across the haor): one 24 m
## piece of a long ridge (local Z), front slope facing local -X. Pieces side
## by side make an unbroken range; each piece has one soft hump.
static func _build_blue_hill(st: SurfaceTool) -> void:
	var lon: int = 9
	var lat: int = 6
	var rows: Array = []
	for j in lat:
		var t: float = float(j) / float(lat - 1)
		var row: Array[Vector3] = []
		for i in lon:
			var u: float = float(i) / float(lon - 1)
			var height: float = 26.0 * (0.72 + 0.28 * sin(u * PI))
			row.append(Vector3(lerpf(-22.0, 0.0, t), height * sin(t * PI * 0.5), lerpf(-12.0, 12.0, u)))
		rows.append(row)
	for j in lat - 1:
		var lower: Array = rows[j]
		var upper: Array = rows[j + 1]
		var color: Color = HILL_NEAR.lerp(HILL_FAR, float(j) / float(lat - 1))
		for i in lon - 1:
			VM._quad(st, lower[i], lower[i + 1], upper[i + 1], upper[i], color)


## A muddy bank strip, 1.4 m wide and 10 m long (local Z), sloping from the
## land (local -X) down into the water (+X).
static func _build_bank_mud(st: SurfaceTool) -> void:
	VM._quad(st, Vector3(-0.7, 0.04, 5.0), Vector3(0.0, 0.0, 5.0), Vector3(0.0, 0.0, -5.0), Vector3(-0.7, 0.04, -5.0), MUD)
	VM._quad(st, Vector3(0.0, 0.0, 5.0), Vector3(0.7, -0.12, 5.0), Vector3(0.7, -0.12, -5.0), Vector3(0.0, 0.0, -5.0), MUD_WET)
