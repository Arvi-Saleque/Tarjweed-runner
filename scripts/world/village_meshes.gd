extends RefCounted
## VillageMeshes - Low-poly Bangladesh village props built in code.
##
## Coconut palm, palmyra (taal) palm, banana clump, mango, jackfruit and
## krishnachura trees, a bamboo clump, clay yard, a pond bank with a brick
## ghat, water lilies (shapla) and an egret (bok). Houses, haystack and boat
## are real models from PremiumMeshes. Everything else is made here from simple shapes, so there
## are no model files or textures to load. Clouds for the sky are built here
## too (get_cloud_mesh), with their own unshaded material.
##
## Each prop is one mesh with vertex colours and flat normals. All of them use
## the paddy field's rice material (vertex colour, double sided), so they add
## no new shader for the phone to compile, and every copy of a prop can be drawn
## in one call with a MultiMesh.

const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")

# --- Colours (sRGB) ---
# A colour's alpha marks a painted surface for NatureFX's props shader (Medium/
# High): 0.9 mud plaster and clay, 0.8 corrugated tin, 0.7 straw. The props are
# opaque, so the alpha is never drawn as see-through.
const PALM_TRUNK_A: Color = Color(0.55, 0.45, 0.33)
const PALM_TRUNK_B: Color = Color(0.46, 0.37, 0.27)
const PALM_FROND_BASE: Color = Color(0.27, 0.50, 0.16)
const PALM_FROND_TIP: Color = Color(0.46, 0.67, 0.22)
const PALM_FROND_DRY: Color = Color(0.62, 0.55, 0.28)
const COCONUT_GREEN: Color = Color(0.42, 0.50, 0.16)
const COCONUT_BROWN: Color = Color(0.45, 0.32, 0.18)

const TAAL_TRUNK_A: Color = Color(0.30, 0.27, 0.23)
const TAAL_TRUNK_B: Color = Color(0.25, 0.22, 0.19)
const TAAL_LEAF: Color = Color(0.24, 0.44, 0.20)
const TAAL_LEAF_LIGHT: Color = Color(0.33, 0.54, 0.24)
const TAAL_LEAF_DRY: Color = Color(0.58, 0.50, 0.28)
const TAAL_STALK: Color = Color(0.36, 0.40, 0.22)

const BANANA_STEM: Color = Color(0.44, 0.54, 0.24)
const BANANA_STEM_DARK: Color = Color(0.36, 0.40, 0.20)
const BANANA_LEAF_BASE: Color = Color(0.34, 0.62, 0.18)
const BANANA_LEAF_TIP: Color = Color(0.50, 0.74, 0.24)
const BANANA_LEAF_DRY: Color = Color(0.56, 0.50, 0.26)
const BANANA_FLOWER: Color = Color(0.45, 0.16, 0.26)



const YARD_EDGE: Color = Color(0.66, 0.53, 0.38, 0.9)
const YARD_CENTER: Color = Color(0.76, 0.63, 0.47, 0.9)


const MANGO_BARK_A: Color = Color(0.33, 0.25, 0.18)
const MANGO_BARK_B: Color = Color(0.27, 0.20, 0.14)
const MANGO_LEAF_TOP: Color = Color(0.27, 0.49, 0.16)
const MANGO_LEAF_BOTTOM: Color = Color(0.12, 0.28, 0.09)

const JACK_BARK_A: Color = Color(0.36, 0.29, 0.20)
const JACK_BARK_B: Color = Color(0.30, 0.24, 0.16)
const JACK_LEAF_TOP: Color = Color(0.20, 0.42, 0.14)
const JACK_LEAF_BOTTOM: Color = Color(0.08, 0.23, 0.08)
const JACK_FRUIT: Color = Color(0.56, 0.60, 0.21)

const BAMBOO_CULM_A: Color = Color(0.54, 0.58, 0.27)
const BAMBOO_CULM_B: Color = Color(0.44, 0.48, 0.22)
const BAMBOO_LEAF_TOP: Color = Color(0.52, 0.68, 0.25)
const BAMBOO_LEAF_BOTTOM: Color = Color(0.28, 0.43, 0.14)

const FLAME_BARK: Color = Color(0.40, 0.34, 0.28)
const FLAME_RED: Color = Color(0.93, 0.29, 0.10)
const FLAME_DEEP: Color = Color(0.80, 0.19, 0.08)
const FLAME_LIGHT: Color = Color(0.99, 0.47, 0.14)
const FLAME_FEATHER: Color = Color(0.30, 0.45, 0.14)

const EGRET_WHITE: Color = Color(0.97, 0.97, 0.95)
const EGRET_SHADE: Color = Color(0.82, 0.83, 0.82)
const EGRET_BEAK: Color = Color(0.93, 0.74, 0.18)
const EGRET_LEG: Color = Color(0.12, 0.12, 0.11)

const LILY_PAD_A: Color = Color(0.20, 0.45, 0.15)
const LILY_PAD_B: Color = Color(0.29, 0.53, 0.19)
const SHAPLA_WHITE: Color = Color(0.98, 0.96, 0.94)
const SHAPLA_PINK: Color = Color(0.96, 0.66, 0.78)
const SHAPLA_HEART: Color = Color(0.98, 0.80, 0.20)

const POND_MUD_WET: Color = Color(0.33, 0.26, 0.17)
const POND_MUD: Color = Color(0.47, 0.38, 0.25, 0.9)
const POND_GRASS: Color = Color(0.38, 0.54, 0.21)
const BRICK_SIDE: Color = Color(0.60, 0.26, 0.17)
const BRICK_TOP: Color = Color(0.70, 0.37, 0.25)
const PLASTER_TOP: Color = Color(0.74, 0.68, 0.60)

const SUNDARI_BARK_A: Color = Color(0.30, 0.27, 0.24)
const SUNDARI_BARK_B: Color = Color(0.25, 0.22, 0.20)
const SUNDARI_LEAF_TOP: Color = Color(0.18, 0.38, 0.15)
const SUNDARI_LEAF_BOTTOM: Color = Color(0.07, 0.19, 0.07)
const KEORA_BARK: Color = Color(0.42, 0.38, 0.32)
const KEORA_LEAF_TOP: Color = Color(0.42, 0.56, 0.30)
const KEORA_LEAF_BOTTOM: Color = Color(0.22, 0.34, 0.17)
const GOLPATA_BASE: Color = Color(0.25, 0.42, 0.13)
const GOLPATA_TIP: Color = Color(0.45, 0.60, 0.20)
const GOLPATA_DRY: Color = Color(0.55, 0.47, 0.24)
const GARAN_STEM: Color = Color(0.36, 0.28, 0.21)
const GARAN_LEAF_TOP: Color = Color(0.30, 0.50, 0.18)
const GARAN_LEAF_BOTTOM: Color = Color(0.13, 0.27, 0.09)
const ROOT_A: Color = Color(0.34, 0.29, 0.22)
const ROOT_B: Color = Color(0.43, 0.37, 0.28)
const CROC_TOP: Color = Color(0.27, 0.31, 0.18)
const CROC_SIDE: Color = Color(0.36, 0.39, 0.23)
const CROC_BELLY: Color = Color(0.58, 0.55, 0.37)
const CROC_EYE: Color = Color(0.85, 0.72, 0.20)
const SIGN_WOOD: Color = Color(0.40, 0.27, 0.16)
const SIGN_BOARD: Color = Color(0.10, 0.36, 0.20)
const SIGN_BOARD_EDGE: Color = Color(0.86, 0.72, 0.30)


## Pond water size (half widths along local X and Z). VillageScenery builds the
## water surface to match; the "pond" mesh is the bank and the ghat around it.
const POND_RX: float = 3.2
const POND_RZ: float = 4.2

const KINDS: Array[String] = [
	"coconut", "taal", "banana", "house_mud", "house_tin", "haystack", "yard", "boat",
	"mango", "jackfruit", "bamboo", "krishnachura", "egret", "shapla", "pond",
	"sundari", "keora", "golpata", "garan", "roots", "crocodile", "sign",
]

static var _meshes: Dictionary = {}


static func get_mesh(kind: String) -> ArrayMesh:
	if PremiumMeshes.has_kind(kind):
		return PremiumMeshes.get_mesh(kind)
	if NatureMeshes.has_alias(kind):
		return NatureMeshes.get_alias(kind)
	if _meshes.has(kind):
		return _meshes[kind]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Smooth group -1 gives flat (faceted) normals, the low-poly look.
	st.set_smooth_group(-1)
	match kind:
		"egret":
			_build_egret(st)
		"crocodile":
			_build_crocodile(st)
		"sign":
			_build_sign(st)
		_:
			push_warning("VillageMeshes: unknown kind '%s'" % kind)
			return null
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	_meshes[kind] = mesh
	return mesh


# =============================================================================
# TREES
# =============================================================================

# =============================================================================
# YARD
# =============================================================================

# =============================================================================
# BOAT
# =============================================================================

# =============================================================================
# BANGLADESHI TREES
# =============================================================================

# =============================================================================
# WATER LIFE
# =============================================================================

## Egret (bok), about 0.95 m tall, standing and facing local +X: a white body,
## an S-shaped neck, a yellow beak and thin black legs.
static func _build_egret(st: SurfaceTool) -> void:
	_clump(st, Vector3(0.0, 0.56, 0.0), Vector3(0.24, 0.13, 0.11), EGRET_WHITE, EGRET_SHADE, 61, 6, 3)
	# Tail.
	_tri(st, Vector3(-0.18, 0.60, 0.07), Vector3(-0.42, 0.52, 0.0), Vector3(-0.18, 0.60, -0.07), EGRET_SHADE)
	# Neck in an S, then the head.
	_stick(st, Vector3(0.16, 0.62, 0.0), Vector3(0.24, 0.74, 0.0), 0.035, EGRET_WHITE)
	_stick(st, Vector3(0.24, 0.74, 0.0), Vector3(0.18, 0.86, 0.0), 0.03, EGRET_WHITE)
	_stick(st, Vector3(0.18, 0.86, 0.0), Vector3(0.24, 0.93, 0.0), 0.028, EGRET_WHITE)
	_blob(st, Vector3(0.26, 0.94, 0.0), Vector3(0.06, 0.05, 0.045), EGRET_WHITE)
	_stick(st, Vector3(0.30, 0.94, 0.0), Vector3(0.45, 0.91, 0.0), 0.014, EGRET_BEAK)
	# Legs.
	for z: float in [-0.04, 0.04]:
		_stick(st, Vector3(0.0, 0.47, z), Vector3(0.02, 0.0, z * 1.4), 0.012, EGRET_LEG)


static func _flower(st: SurfaceTool, base: Vector3, color: Color) -> void:
	var petals: int = 7
	for k in petals:
		var a: float = TAU * float(k) / float(petals)
		var a0: float = a - 0.32
		var a1: float = a + 0.32
		var tip := base + Vector3(cos(a) * 0.17, 0.17, sin(a) * 0.17)
		_tri(st, base + Vector3(cos(a0) * 0.05, 0.03, sin(a0) * 0.05), tip, base + Vector3(cos(a1) * 0.05, 0.03, sin(a1) * 0.05), color if k % 2 == 0 else color.darkened(0.06))
	_blob(st, base + Vector3(0.0, 0.06, 0.0), Vector3(0.04, 0.03, 0.04), SHAPLA_HEART)


# =============================================================================
# SUNDARBANS (mangrove forest)
# =============================================================================

## Crocodile (kumir) about 3 m long, resting on the mud bank, head toward
## local +X.
static func _build_crocodile(st: SurfaceTool) -> void:
	_clump(st, Vector3(0.0, 0.2, 0.0), Vector3(0.75, 0.18, 0.34), CROC_TOP, CROC_BELLY, 261, 8, 4)
	# Head and long snout.
	_clump(st, Vector3(0.85, 0.17, 0.0), Vector3(0.28, 0.12, 0.20), CROC_TOP, CROC_BELLY, 262, 6, 3)
	_clump(st, Vector3(1.32, 0.11, 0.0), Vector3(0.36, 0.06, 0.10), CROC_SIDE, CROC_BELLY, 263, 6, 3)
	for z: float in [-0.10, 0.10]:
		_blob(st, Vector3(0.88, 0.29, z), Vector3(0.045, 0.04, 0.045), CROC_EYE)
	# Tail, tapering away in a gentle curve.
	var points: Array[Vector3] = [
		Vector3(-0.6, 0.2, 0.0), Vector3(-1.05, 0.15, 0.07), Vector3(-1.45, 0.11, 0.18),
		Vector3(-1.8, 0.07, 0.34),
	]
	var radii: Array[float] = [0.2, 0.14, 0.09, 0.05]
	for i in points.size() - 1:
		var mid: Vector3 = (points[i] + points[i + 1]) * 0.5
		var length: float = points[i].distance_to(points[i + 1]) * 0.62
		_clump(st, mid, Vector3(length, radii[i] * 0.75, radii[i]), CROC_TOP, CROC_SIDE, 264 + i, 5, 3)
	# Ridge of scutes along the back.
	for i in 7:
		var x: float = 0.55 - 0.32 * float(i)
		_cap(st, _ring(Vector3(x, 0.30 - 0.02 * float(i), 0.0), 0.05, 3, 0.5), Vector3(x, 0.40 - 0.03 * float(i), 0.0), CROC_TOP.darkened(0.15))
	# Four splayed legs.
	for leg: Vector3 in [Vector3(0.4, 0.0, 1.0), Vector3(0.4, 0.0, -1.0), Vector3(-0.45, 0.0, 1.0), Vector3(-0.45, 0.0, -1.0)]:
		var hip := Vector3(leg.x, 0.15, leg.z * 0.25)
		var foot := Vector3(leg.x + 0.12, 0.02, leg.z * 0.52)
		_stick(st, hip, foot, 0.06, CROC_SIDE)


## Forest signboard on two posts, about 2.3 m tall, its face to local +Z.
## The words are added as a Label3D by Sundarbans.
static func _build_sign(st: SurfaceTool) -> void:
	for x: float in [-1.0, 1.0]:
		_box(st, Vector3(x, 0.95, 0.0), Vector3(0.12, 1.9, 0.12), SIGN_WOOD, SIGN_WOOD.lightened(0.1))
	_box(st, Vector3(0.0, 1.6, 0.04), Vector3(2.5, 0.95, 0.08), SIGN_BOARD_EDGE, SIGN_BOARD_EDGE)
	_box(st, Vector3(0.0, 1.6, 0.085), Vector3(2.3, 0.78, 0.02), SIGN_BOARD, SIGN_BOARD)


# =============================================================================
# TREE HELPERS
# =============================================================================

## Trunk from (height, radius) pairs, six sided, in alternating bark colours.
static func _trunk(st: SurfaceTool, profile: Array[Vector2], color_a: Color, color_b: Color) -> void:
	var prev: Array[Vector3] = []
	for i in profile.size():
		var p: Vector2 = profile[i]
		var ring := _ring(Vector3(0.0, p.x, 0.0), p.y, 6, 0.2 * float(i))
		if i > 0:
			_tube(st, prev, ring, color_a if i % 2 == 0 else color_b)
		prev = ring
	_cap(st, prev, Vector3(0.0, profile[profile.size() - 1].x + 0.1, 0.0), color_b)


## Lumpy low-poly ellipsoid for tree crowns and clouds. Bands shade from
## top_color down to bottom_color, and a seeded jitter on every point makes it
## read as a bunch of leaves rather than a ball. The same seed always gives the
## same shape, so a mesh built twice looks the same.
static func _clump(st: SurfaceTool, center: Vector3, radii: Vector3, top_color: Color, bottom_color: Color, seed_value: int, lon: int, lat: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var top := center + Vector3(0.0, radii.y * rng.randf_range(0.95, 1.1), 0.0)
	var bottom := center - Vector3(0.0, radii.y * 0.85, 0.0)
	var rows: Array = []
	for j in range(1, lat):
		var phi: float = PI * float(j) / float(lat)
		var phase: float = 0.5 * TAU / float(lon) * float(j % 2)
		var row: Array[Vector3] = []
		for i in lon:
			var theta: float = TAU * float(i) / float(lon) + phase
			var k: float = rng.randf_range(0.84, 1.12)
			row.append(center + Vector3(sin(phi) * cos(theta) * radii.x * k, cos(phi) * radii.y * k, sin(phi) * sin(theta) * radii.z * k))
		rows.append(row)

	var bands: int = rows.size() + 1
	# Top cap.
	var first: Array = rows[0]
	for i in lon:
		_tri(st, first[i], first[(i + 1) % lon], top, top_color)
	# Middle bands.
	for j in rows.size() - 1:
		var upper: Array = rows[j]
		var lower: Array = rows[j + 1]
		var color: Color = top_color.lerp(bottom_color, float(j + 1) / float(bands - 1))
		for i in lon:
			var n: int = (i + 1) % lon
			_quad(st, lower[i], lower[n], upper[n], upper[i], color)
	# Bottom cap.
	var last: Array = rows[rows.size() - 1]
	for i in lon:
		_tri(st, last[(i + 1) % lon], last[i], bottom, bottom_color)


# =============================================================================
# SHAPE HELPERS
# =============================================================================

static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	_tri_colors(st, a, b, c, color, color, color)


static func _tri_colors(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.add_vertex(a)
	st.set_color(cb)
	st.add_vertex(b)
	st.set_color(cc)
	st.add_vertex(c)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color) -> void:
	_tri(st, a, b, c, color)
	_tri(st, a, c, d, color)


static func _ring(center: Vector3, radius: float, sides: int, phase: float = 0.0) -> Array[Vector3]:
	var points: Array[Vector3] = []
	for i in sides:
		var a: float = phase + TAU * float(i) / float(sides)
		points.append(center + Vector3(cos(a) * radius, 0.0, sin(a) * radius))
	return points


static func _tube(st: SurfaceTool, lower: Array[Vector3], upper: Array[Vector3], color: Color) -> void:
	var n: int = mini(lower.size(), upper.size())
	for i in n:
		var j: int = (i + 1) % n
		_quad(st, lower[i], lower[j], upper[j], upper[i], color)


static func _cap(st: SurfaceTool, ring: Array[Vector3], apex: Vector3, color: Color) -> void:
	var n: int = ring.size()
	for i in n:
		_tri(st, ring[i], ring[(i + 1) % n], apex, color)


## Thin three-sided stick from a to b.
static func _stick(st: SurfaceTool, a: Vector3, b: Vector3, radius: float, color: Color) -> void:
	var axis: Vector3 = (b - a).normalized()
	var ref: Vector3 = Vector3.UP if absf(axis.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var u: Vector3 = axis.cross(ref).normalized()
	var v: Vector3 = axis.cross(u).normalized()
	var ra: Array[Vector3] = []
	var rb: Array[Vector3] = []
	for i in 3:
		var ang: float = TAU * float(i) / 3.0
		var off: Vector3 = (u * cos(ang) + v * sin(ang)) * radius
		ra.append(a + off)
		rb.append(b + off)
	_tube(st, ra, rb, color)


## Small eight-sided blob (octahedron) for coconuts and the banana bud.
static func _blob(st: SurfaceTool, center: Vector3, radii: Vector3, color: Color) -> void:
	var top := center + Vector3(0.0, radii.y, 0.0)
	var bottom := center - Vector3(0.0, radii.y, 0.0)
	var around: Array[Vector3] = [
		center + Vector3(radii.x, 0.0, 0.0),
		center + Vector3(0.0, 0.0, radii.z),
		center - Vector3(radii.x, 0.0, 0.0),
		center - Vector3(0.0, 0.0, radii.z),
	]
	for i in 4:
		var a: Vector3 = around[i]
		var b: Vector3 = around[(i + 1) % 4]
		_tri(st, a, b, top, color)
		_tri(st, b, a, bottom, color.darkened(0.12))


## Box with a separate top colour. No bottom face.
static func _box(st: SurfaceTool, center: Vector3, size: Vector3, side_color: Color, top_color: Color) -> void:
	var h: Vector3 = size * 0.5
	var c := center
	var p := [
		c + Vector3(-h.x, -h.y, -h.z), c + Vector3(h.x, -h.y, -h.z),
		c + Vector3(h.x, -h.y, h.z), c + Vector3(-h.x, -h.y, h.z),
		c + Vector3(-h.x, h.y, -h.z), c + Vector3(h.x, h.y, -h.z),
		c + Vector3(h.x, h.y, h.z), c + Vector3(-h.x, h.y, h.z),
	]
	_quad(st, p[4], p[5], p[6], p[7], top_color)
	_quad(st, p[3], p[2], p[6], p[7], side_color)
	_quad(st, p[1], p[0], p[4], p[5], side_color)
	_quad(st, p[2], p[1], p[5], p[6], side_color)
	_quad(st, p[0], p[3], p[7], p[4], side_color)


## Vertical wall from p0 to p1 between y0 and y1, cut into vertical strips of
## alternating colour (corrugated tin) when strips > 1.
static func _wall(st: SurfaceTool, p0: Vector3, p1: Vector3, y0: float, y1: float, strips: int, color_a: Color, color_b: Color) -> void:
	for i in strips:
		var a: Vector3 = p0.lerp(p1, float(i) / float(strips))
		var b: Vector3 = p0.lerp(p1, float(i + 1) / float(strips))
		_quad(st,
			Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z),
			Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z),
			color_a if i % 2 == 0 else color_b)


## Arching leaf or frond: a strip along a curve that rises, then droops, folded
## into a shallow V along its midrib.
static func _leaf(
	st: SurfaceTool,
	base: Vector3,
	angle: float,
	length: float,
	rise: float,
	droop: float,
	width: float,
	fold: float,
	base_color: Color,
	tip_color: Color,
	steps: int
) -> void:
	var dir := Vector3(cos(angle), 0.0, sin(angle))
	var side := Vector3(-dir.z, 0.0, dir.x)
	var prev_c := Vector3.ZERO
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in steps + 1:
		var s: float = float(i) / float(steps)
		var c: Vector3 = base + dir * (length * s) + Vector3.UP * (rise * length * s - droop * s * s)
		var w: float = 0.0
		if i < steps:
			w = width * pow(sin(PI * (s * 0.85 + 0.1)), 0.7)
		var dip := Vector3.UP * (w * fold)
		var l: Vector3 = c + side * w - dip
		var r: Vector3 = c - side * w - dip
		if i > 0:
			var color: Color = base_color.lerp(tip_color, s)
			_quad(st, prev_c, c, l, prev_l, color)
			_quad(st, prev_r, r, c, prev_c, color)
		prev_c = c
		prev_l = l
		prev_r = r


## Palmyra fan leaf: a pleated disc facing outward along dir.
static func _fan(st: SurfaceTool, center: Vector3, dir: Vector3, radius: float, color: Color) -> void:
	var ref: Vector3 = Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.9 else Vector3.RIGHT
	var u: Vector3 = dir.cross(ref).normalized()
	var v: Vector3 = dir.cross(u).normalized()
	var hub: Vector3 = center - dir * 0.18
	var points: int = 10
	var rim: Array[Vector3] = []
	for i in points:
		var a: float = TAU * float(i) / float(points)
		var pleat: bool = i % 2 == 1
		var r: float = radius * (0.84 if pleat else 1.0)
		rim.append(center + (u * cos(a) + v * sin(a)) * r + dir * (0.10 if pleat else 0.0))
	for i in points:
		var shade: Color = color if i % 2 == 0 else color.darkened(0.10)
		_tri(st, hub, rim[i], rim[(i + 1) % points], shade)
