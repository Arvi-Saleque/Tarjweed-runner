extends RefCounted
## WaterMeshes - low-poly props for the boat's places, built in code.
##
## Barishal's guava canal (বরিশালের পেয়ারা বাগান): guava trees heavy with
## pale green fruit, raised orchard beds. (The bamboo sanko over the canal and
## the floating-market boat are real models from PremiumMeshes.)
## Tanguar Haor (টাঙ্গুয়ার হাওর): hijol trees standing in the water, a raised
## island (kanda) for a homestead, reeds, and far blue hills.
## Both: ducks swimming in a small flock.
##
## Same rules as VillageMeshes and PlaceMeshes: one mesh per prop with vertex
## colours and flat normals, the shared rice material, so every copy of a prop
## in a chunk is one MultiMesh draw.

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")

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
	if PremiumMeshes.has_kind(kind):
		return PremiumMeshes.get_mesh(kind)
	if NatureMeshes.has_alias(kind):
		return NatureMeshes.get_alias(kind)
	if _meshes.has(kind):
		return _meshes[kind]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	match kind:
		"duck_flock": _build_duck_flock(st)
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

## A muddy bank strip, 1.4 m wide and 10 m long (local Z), sloping from the
## land (local -X) down into the water (+X).
static func _build_bank_mud(st: SurfaceTool) -> void:
	VM._quad(st, Vector3(-0.7, 0.04, 5.0), Vector3(0.0, 0.0, 5.0), Vector3(0.0, 0.0, -5.0), Vector3(-0.7, 0.04, -5.0), MUD)
	VM._quad(st, Vector3(0.0, 0.0, 5.0), Vector3(0.7, -0.12, 5.0), Vector3(0.7, -0.12, -5.0), Vector3(0.0, 0.0, -5.0), MUD_WET)
