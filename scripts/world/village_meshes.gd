extends RefCounted
## VillageMeshes - Low-poly Bangladesh village props built in code.
##
## Coconut palm, palmyra (taal) palm, banana clump, mango, jackfruit and
## krishnachura trees, a bamboo clump, tin-roof houses, haystack, clay yard, a
## pond bank with a brick ghat, water lilies (shapla), an egret (bok) and a
## country boat (nouka). Everything is made here from simple shapes, so there
## are no model files or textures to load. Clouds for the sky are built here
## too (get_cloud_mesh), with their own unshaded material.
##
## Each prop is one mesh with vertex colours and flat normals. All of them use
## the paddy field's rice material (vertex colour, double sided), so they add
## no new shader for the phone to compile, and every copy of a prop can be drawn
## in one call with a MultiMesh.

const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")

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

const PLINTH_SIDE: Color = Color(0.50, 0.38, 0.27, 0.9)
const PLINTH_TOP: Color = Color(0.60, 0.47, 0.34, 0.9)
const MUD_WALL: Color = Color(0.68, 0.54, 0.39, 0.9)
const MUD_WALL_DARK: Color = Color(0.62, 0.48, 0.34, 0.9)
const TIN_WALL_A: Color = Color(0.27, 0.50, 0.48, 0.8)
const TIN_WALL_B: Color = Color(0.22, 0.43, 0.42, 0.8)
const TIN_ROOF_A: Color = Color(0.66, 0.68, 0.70, 0.8)
const TIN_ROOF_B: Color = Color(0.53, 0.55, 0.58, 0.8)
const RUST_ROOF_A: Color = Color(0.56, 0.34, 0.21, 0.8)
const RUST_ROOF_B: Color = Color(0.46, 0.27, 0.17, 0.8)
const RIDGE_CAP: Color = Color(0.38, 0.38, 0.40)
const DOOR: Color = Color(0.33, 0.21, 0.13)
const WINDOW_FRAME: Color = Color(0.20, 0.36, 0.56)
const WINDOW_DARK: Color = Color(0.13, 0.11, 0.09)

const HAY_A: Color = Color(0.83, 0.67, 0.33, 0.7)
const HAY_B: Color = Color(0.74, 0.58, 0.27, 0.7)
const BAMBOO: Color = Color(0.52, 0.42, 0.24)

const YARD_EDGE: Color = Color(0.66, 0.53, 0.38, 0.9)
const YARD_CENTER: Color = Color(0.76, 0.63, 0.47, 0.9)

const BOAT_HULL: Color = Color(0.19, 0.15, 0.12)
const BOAT_RIM: Color = Color(0.45, 0.32, 0.19)
const BOAT_PLANK: Color = Color(0.52, 0.38, 0.23)
const BOAT_CANOPY_A: Color = Color(0.58, 0.45, 0.27, 0.7)
const BOAT_CANOPY_B: Color = Color(0.48, 0.36, 0.21, 0.7)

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

const CLOUD_TOP: Color = Color(1.0, 0.97, 0.91)
const CLOUD_BOTTOM: Color = Color(0.95, 0.80, 0.74)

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
static var _cloud_mesh: ArrayMesh = null


static func get_mesh(kind: String) -> ArrayMesh:
	if _meshes.has(kind):
		return _meshes[kind]

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Smooth group -1 gives flat (faceted) normals, the low-poly look.
	st.set_smooth_group(-1)
	match kind:
		"coconut":
			_build_coconut(st)
		"taal":
			_build_taal(st)
		"banana":
			_build_banana(st)
		"house_mud":
			_build_house(st, false)
		"house_tin":
			_build_house(st, true)
		"haystack":
			_build_haystack(st)
		"yard":
			_build_yard(st)
		"boat":
			_build_boat(st)
		"mango":
			_build_mango(st)
		"jackfruit":
			_build_jackfruit(st)
		"bamboo":
			_build_bamboo(st)
		"krishnachura":
			_build_krishnachura(st)
		"egret":
			_build_egret(st)
		"shapla":
			_build_shapla(st)
		"pond":
			_build_pond(st)
		"sundari":
			_build_sundari(st)
		"keora":
			_build_keora(st)
		"golpata":
			_build_golpata(st)
		"garan":
			_build_garan(st)
		"roots":
			_build_roots(st)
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


## A puffy low-poly cloud about 20 m across, warm cream on top and peach
## underneath, lit like late afternoon (golden hour). Unshaded, so the sun can't make it look dirty, but fog still
## softens it with distance.
static func get_cloud_mesh() -> ArrayMesh:
	if _cloud_mesh != null:
		return _cloud_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var puffs: Array = [
		[Vector3(0.0, 0.0, 0.0), Vector3(7.0, 2.6, 4.0)],
		[Vector3(5.2, -0.3, 0.6), Vector3(4.6, 2.1, 3.3)],
		[Vector3(-5.6, -0.4, -0.4), Vector3(4.8, 2.0, 3.2)],
		[Vector3(1.6, 2.0, 0.2), Vector3(4.0, 2.4, 3.0)],
		[Vector3(-2.2, 1.5, 0.9), Vector3(3.6, 2.0, 2.8)],
	]
	for i in puffs.size():
		var puff: Array = puffs[i]
		_clump(st, puff[0], puff[1], CLOUD_TOP, CLOUD_BOTTOM, 71 + i, 8, 4)
	st.generate_normals()
	_cloud_mesh = st.commit()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cloud_mesh.surface_set_material(0, material)
	return _cloud_mesh


# =============================================================================
# TREES
# =============================================================================

## Coconut palm, about 7 m tall: a curved ringed trunk leaning to local +X,
## eleven arching fronds and a few coconuts under the crown.
static func _build_coconut(st: SurfaceTool) -> void:
	var height: float = 7.0
	var lean: float = 1.3
	var segments: int = 8
	var prev: Array[Vector3] = []
	for i in segments + 1:
		var t: float = float(i) / float(segments)
		var center := Vector3(lean * t * t, height * t, 0.0)
		var radius: float = 0.32 if i == 0 else lerpf(0.23, 0.15, t)
		var ring := _ring(center, radius, 6)
		if i > 0:
			_tube(st, prev, ring, PALM_TRUNK_A if i % 2 == 0 else PALM_TRUNK_B)
		prev = ring

	var top := Vector3(lean, height, 0.0)
	_cap(st, prev, top + Vector3(0.0, 0.28, 0.0), PALM_FROND_BASE)

	var frond_count: int = 11
	for k in frond_count:
		var angle: float = TAU * float(k) / float(frond_count) + (0.28 if k % 2 == 1 else 0.0)
		var upper: bool = k % 2 == 0
		var dry: bool = k == 5
		_leaf(
			st,
			top + Vector3(0.0, 0.18, 0.0),
			angle,
			3.1 if upper else 3.5,
			0.45 if upper else 0.10,
			1.5 if upper else 2.2,
			0.48,
			0.35,
			PALM_FROND_DRY.darkened(0.15) if dry else PALM_FROND_BASE,
			PALM_FROND_DRY if dry else PALM_FROND_TIP,
			5
		)

	for k in 4:
		var angle: float = TAU * float(k) / 4.0 + 0.4
		var pos := top + Vector3(cos(angle) * 0.30, -0.32 - 0.12 * float(k % 2), sin(angle) * 0.30)
		_blob(st, pos, Vector3(0.17, 0.19, 0.17), COCONUT_BROWN if k == 2 else COCONUT_GREEN)


## Palmyra (taal) palm, about 11 m tall: a straight dark trunk and a round
## crown of fan-shaped leaves, a few of them dry.
static func _build_taal(st: SurfaceTool) -> void:
	var height: float = 9.0
	var profile: Array[Vector2] = [
		Vector2(0.0, 0.36), Vector2(0.10, 0.29), Vector2(0.35, 0.24),
		Vector2(0.70, 0.27), Vector2(0.90, 0.24), Vector2(1.0, 0.23),
	]
	var prev: Array[Vector3] = []
	for i in profile.size():
		var p: Vector2 = profile[i]
		var ring := _ring(Vector3(0.0, height * p.x, 0.0), p.y, 6)
		if i > 0:
			_tube(st, prev, ring, TAAL_TRUNK_A if i % 2 == 0 else TAAL_TRUNK_B)
		prev = ring

	var top := Vector3(0.0, height, 0.0)
	_cap(st, prev, top + Vector3(0.0, 0.35, 0.0), TAAL_TRUNK_B)

	# Three rings of fans: drooping, level and upright.
	var rings: Array = [
		{"elev": -30.0, "count": 6, "offset": 0.0},
		{"elev": 12.0, "count": 7, "offset": 0.45},
		{"elev": 52.0, "count": 5, "offset": 0.2},
	]
	var idx: int = 0
	for ring_info: Dictionary in rings:
		var elev: float = deg_to_rad(float(ring_info["elev"]))
		var count: int = int(ring_info["count"])
		for k in count:
			var az: float = TAU * float(k) / float(count) + float(ring_info["offset"])
			var dir := Vector3(cos(elev) * cos(az), sin(elev), cos(elev) * sin(az)).normalized()
			var base := top + Vector3(0.0, 0.2, 0.0)
			var fan_center := base + dir * 1.55
			_stick(st, base, fan_center, 0.04, TAAL_STALK)
			var color: Color = TAAL_LEAF if idx % 3 != 1 else TAAL_LEAF_LIGHT
			if float(ring_info["elev"]) < 0.0 and k % 3 == 0:
				color = TAAL_LEAF_DRY
			_fan(st, fan_center, dir, 1.3, color)
			idx += 1


## Banana clump: three short stems with wide paddle leaves and one purple bud.
static func _build_banana(st: SurfaceTool) -> void:
	var stems: Array = [
		{"pos": Vector2(0.0, 0.0), "height": 2.3, "radius": 0.13, "leaves": 5},
		{"pos": Vector2(0.42, 0.18), "height": 1.75, "radius": 0.10, "leaves": 4},
		{"pos": Vector2(-0.22, 0.36), "height": 1.3, "radius": 0.08, "leaves": 3},
	]
	var leaf_idx: int = 0
	for stem_info: Dictionary in stems:
		var p: Vector2 = stem_info["pos"]
		var h: float = float(stem_info["height"])
		var r: float = float(stem_info["radius"])
		var base := Vector3(p.x, 0.0, p.y)
		var mid := base + Vector3(0.0, h * 0.55, 0.0)
		var top := base + Vector3(0.0, h, 0.0)
		var ring0 := _ring(base, r * 1.15, 5)
		var ring1 := _ring(mid, r, 5, 0.3)
		var ring2 := _ring(top, r * 0.75, 5)
		_tube(st, ring0, ring1, BANANA_STEM_DARK)
		_tube(st, ring1, ring2, BANANA_STEM)

		var leaves: int = int(stem_info["leaves"])
		for k in leaves:
			var angle: float = TAU * float(k) / float(leaves) + float(leaf_idx) * 0.7
			var dry: bool = leaf_idx % 6 == 4
			_leaf(
				st,
				top,
				angle,
				1.55 + 0.25 * float(k % 2),
				0.75,
				1.65,
				0.30,
				0.10,
				BANANA_LEAF_DRY if dry else BANANA_LEAF_BASE,
				BANANA_LEAF_DRY.lightened(0.1) if dry else BANANA_LEAF_TIP,
				5
			)
			leaf_idx += 1

	# Hanging flower bud on the tallest stem.
	_stick(st, Vector3(0.0, 2.2, 0.0), Vector3(0.38, 1.75, 0.10), 0.025, BANANA_STEM)
	_blob(st, Vector3(0.40, 1.58, 0.10), Vector3(0.11, 0.20, 0.11), BANANA_FLOWER)


# =============================================================================
# HOUSES, HAYSTACK, YARD
# =============================================================================

## Village house on a raised mud plinth with a corrugated tin roof. The door
## side faces local +Z. Mud walls with a silver roof, or painted tin walls
## with a rusty roof.
static func _build_house(st: SurfaceTool, painted_tin: bool) -> void:
	var w: float = 4.4
	var d: float = 3.2
	var plinth_h: float = 0.35
	var wall_h: float = 2.1
	var wall_top: float = plinth_h + wall_h
	var ridge_y: float = wall_top + 1.05
	var hw: float = w * 0.5
	var hd: float = d * 0.5

	# Raised mud plinth and a front step.
	_box(st, Vector3(0.0, plinth_h * 0.5, 0.15), Vector3(w + 0.6, plinth_h, d + 1.1), PLINTH_SIDE, PLINTH_TOP)
	_box(st, Vector3(-0.6, plinth_h * 0.25, hd + 0.9), Vector3(1.0, plinth_h * 0.5, 0.4), PLINTH_SIDE, PLINTH_TOP)

	var wall_a: Color = TIN_WALL_A if painted_tin else MUD_WALL
	var wall_b: Color = TIN_WALL_B if painted_tin else MUD_WALL
	var strips: int = 10 if painted_tin else 1
	_wall(st, Vector3(-hw, 0.0, hd), Vector3(hw, 0.0, hd), plinth_h, wall_top, strips, wall_a, wall_b)
	_wall(st, Vector3(hw, 0.0, -hd), Vector3(-hw, 0.0, -hd), plinth_h, wall_top, strips, wall_a, wall_b)
	_wall(st, Vector3(hw, 0.0, hd), Vector3(hw, 0.0, -hd), plinth_h, wall_top, maxi(1, int(strips * 0.75)), wall_a, wall_b)
	_wall(st, Vector3(-hw, 0.0, -hd), Vector3(-hw, 0.0, hd), plinth_h, wall_top, maxi(1, int(strips * 0.75)), wall_a, wall_b)
	# A darker band at the bottom of mud walls, where rain splashes.
	if not painted_tin:
		_wall(st, Vector3(-hw - 0.01, 0.0, hd + 0.01), Vector3(hw + 0.01, 0.0, hd + 0.01), plinth_h, plinth_h + 0.35, 1, MUD_WALL_DARK, MUD_WALL_DARK)

	# Gable ends.
	var gable: Color = wall_b if painted_tin else MUD_WALL
	for x: float in [-hw, hw]:
		_tri(st, Vector3(x, wall_top, -hd), Vector3(x, wall_top, hd), Vector3(x, ridge_y, 0.0), gable)

	# Corrugated roof: alternating light and dark strips with an overhang.
	var roof_a: Color = RUST_ROOF_A if painted_tin else TIN_ROOF_A
	var roof_b: Color = RUST_ROOF_B if painted_tin else TIN_ROOF_B
	var over_x: float = 0.35
	var over_z: float = 0.55
	var slope: float = (ridge_y - wall_top) / hd
	var lift: float = 0.04
	var eave_y: float = wall_top - slope * over_z + lift
	var roof_strips: int = 18
	for i in roof_strips:
		var x0: float = lerpf(-hw - over_x, hw + over_x, float(i) / float(roof_strips))
		var x1: float = lerpf(-hw - over_x, hw + over_x, float(i + 1) / float(roof_strips))
		var color: Color = roof_a if i % 2 == 0 else roof_b
		for zs: float in [1.0, -1.0]:
			_quad(st,
				Vector3(x0, ridge_y + lift, 0.0),
				Vector3(x1, ridge_y + lift, 0.0),
				Vector3(x1, eave_y, zs * (hd + over_z)),
				Vector3(x0, eave_y, zs * (hd + over_z)),
				color)
	_box(st, Vector3(0.0, ridge_y + lift + 0.04, 0.0), Vector3(w + over_x * 2.0, 0.08, 0.22), RIDGE_CAP, RIDGE_CAP)

	# Door and window on the front, a window at the back.
	var fz: float = hd + 0.02
	_quad(st, Vector3(-1.05, plinth_h, fz), Vector3(-0.15, plinth_h, fz), Vector3(-0.15, plinth_h + 1.75, fz), Vector3(-1.05, plinth_h + 1.75, fz), DOOR)
	_window(st, Vector3(1.15, plinth_h + 1.2, fz), 1.0)
	_window(st, Vector3(-0.6, plinth_h + 1.2, -fz), -1.0)


static func _window(st: SurfaceTool, center: Vector3, facing: float) -> void:
	var fr := Vector2(0.42, 0.38)
	var gl := Vector2(0.32, 0.28)
	var z1: float = center.z + 0.012 * facing
	_quad(st,
		Vector3(center.x - fr.x, center.y - fr.y, center.z), Vector3(center.x + fr.x, center.y - fr.y, center.z),
		Vector3(center.x + fr.x, center.y + fr.y, center.z), Vector3(center.x - fr.x, center.y + fr.y, center.z),
		WINDOW_FRAME)
	_quad(st,
		Vector3(center.x - gl.x, center.y - gl.y, z1), Vector3(center.x + gl.x, center.y - gl.y, z1),
		Vector3(center.x + gl.x, center.y + gl.y, z1), Vector3(center.x - gl.x, center.y + gl.y, z1),
		WINDOW_DARK)
	# Middle bar.
	var z2: float = center.z + 0.02 * facing
	_quad(st,
		Vector3(center.x - 0.03, center.y - gl.y, z2), Vector3(center.x + 0.03, center.y - gl.y, z2),
		Vector3(center.x + 0.03, center.y + gl.y, z2), Vector3(center.x - 0.03, center.y + gl.y, z2),
		WINDOW_FRAME)


## Straw stack (kher-er gada) wound round a bamboo pole, about 3 m tall.
static func _build_haystack(st: SurfaceTool) -> void:
	var profile: Array[Vector2] = [
		Vector2(0.0, 0.85), Vector2(0.35, 1.05), Vector2(1.15, 1.0),
		Vector2(1.85, 0.78), Vector2(2.45, 0.42), Vector2(2.80, 0.12),
	]
	var prev: Array[Vector3] = []
	for i in profile.size():
		var p: Vector2 = profile[i]
		var ring := _ring(Vector3(0.0, p.x, 0.0), p.y, 9, 0.17 * float(i))
		if i > 0:
			_tube(st, prev, ring, HAY_A if i % 2 == 1 else HAY_B)
		prev = ring
	_cap(st, prev, Vector3(0.0, 2.95, 0.0), HAY_B)
	_stick(st, Vector3(0.0, 2.6, 0.0), Vector3(0.0, 3.55, 0.0), 0.05, BAMBOO)


## Swept clay yard (uthan): a flat oval, lighter in the middle. 9 m by 7 m.
static func _build_yard(st: SurfaceTool) -> void:
	var y: float = 0.025
	var segments: int = 14
	var center := Vector3(0.0, y, 0.0)
	for i in segments:
		var a0: float = TAU * float(i) / float(segments)
		var a1: float = TAU * float(i + 1) / float(segments)
		var p0 := Vector3(cos(a0) * 4.6, y, sin(a0) * 3.6)
		var p1 := Vector3(cos(a1) * 4.6, y, sin(a1) * 3.6)
		_tri_colors(st, center, p0, p1, YARD_CENTER, YARD_EDGE, YARD_EDGE)


# =============================================================================
# BOAT
# =============================================================================

## Country boat (nouka), 5.6 m long along local X, with upswept ends, three
## thwarts, a straw canopy (chhoi) and a bamboo pole. Origin at the waterline.
static func _build_boat(st: SurfaceTool) -> void:
	var length: float = 5.6
	var beam: float = 0.66
	var sections: int = 12
	var prev: Array[Vector3] = []
	for i in sections + 1:
		var t: float = float(i) / float(sections)
		var x: float = (t - 0.5) * length
		var e: float = absf(2.0 * t - 1.0)
		var half_w: float = beam * pow(sin(PI * t), 0.8)
		var rim_y: float = 0.42 + 0.60 * pow(e, 3.0)
		var keel_y: float = -0.16 + 0.52 * pow(e, 2.5)
		var mid_y: float = lerpf(keel_y, rim_y, 0.35)
		var section: Array[Vector3] = [
			Vector3(x, rim_y, -half_w),
			Vector3(x, mid_y, -half_w * 0.82),
			Vector3(x, keel_y, 0.0),
			Vector3(x, mid_y, half_w * 0.82),
			Vector3(x, rim_y, half_w),
		]
		if i > 0:
			for j in 4:
				var color: Color = BOAT_RIM if j == 0 or j == 3 else BOAT_HULL
				# Outer top panels show a lighter wooden band under the rim.
				_quad(st, prev[j], section[j], section[j + 1], prev[j + 1], color)
		prev = section

	# Thwarts (seat planks).
	for x: float in [-1.5, 0.0, 1.5]:
		var t: float = x / length + 0.5
		var half_w: float = beam * pow(sin(PI * t), 0.8)
		_box(st, Vector3(x, 0.36, 0.0), Vector3(0.22, 0.05, half_w * 1.9), BOAT_PLANK, BOAT_PLANK)

	# Straw canopy over the middle: a half tube made of bands.
	var canopy_len: float = 1.8
	var radius: float = 0.62
	var arc_steps: int = 7
	for k in arc_steps:
		var a0: float = PI * float(k) / float(arc_steps)
		var a1: float = PI * float(k + 1) / float(arc_steps)
		var y0: float = 0.38 + sin(a0) * radius
		var y1: float = 0.38 + sin(a1) * radius
		var z0: float = cos(a0) * radius
		var z1: float = cos(a1) * radius
		_quad(st,
			Vector3(-canopy_len * 0.5 + 0.3, y0, z0), Vector3(canopy_len * 0.5 + 0.3, y0, z0),
			Vector3(canopy_len * 0.5 + 0.3, y1, z1), Vector3(-canopy_len * 0.5 + 0.3, y1, z1),
			BOAT_CANOPY_A if k % 2 == 0 else BOAT_CANOPY_B)

	# Bamboo pole (lagi) lying along the boat.
	_stick(st, Vector3(-2.3, 0.52, 0.18), Vector3(2.0, 0.62, -0.22), 0.035, BAMBOO)


# =============================================================================
# BANGLADESHI TREES
# =============================================================================

## Mango tree (aam gachh), about 7 m tall: a short thick trunk, three main
## branches and a broad, dense dark-green dome.
static func _build_mango(st: SurfaceTool) -> void:
	var trunk: Array[Vector2] = [Vector2(0.0, 0.36), Vector2(0.9, 0.29), Vector2(2.3, 0.24)]
	_trunk(st, trunk, MANGO_BARK_A, MANGO_BARK_B)
	for end: Vector3 in [Vector3(1.4, 3.7, 0.6), Vector3(-1.3, 3.8, -0.7), Vector3(-0.3, 3.9, 1.3)]:
		_stick(st, Vector3(0.0, 2.1, 0.0), end, 0.12, MANGO_BARK_B)
	var crowns: Array = [
		[Vector3(0.0, 4.6, 0.0), Vector3(2.8, 1.9, 2.8)],
		[Vector3(1.6, 4.1, 0.9), Vector3(1.8, 1.4, 1.7)],
		[Vector3(-1.6, 4.2, -0.7), Vector3(1.8, 1.5, 1.8)],
		[Vector3(-0.5, 4.0, 1.7), Vector3(1.6, 1.3, 1.5)],
		[Vector3(0.4, 5.9, -0.3), Vector3(1.9, 1.3, 1.9)],
	]
	for i in crowns.size():
		var crown: Array = crowns[i]
		_clump(st, crown[0], crown[1], MANGO_LEAF_TOP, MANGO_LEAF_BOTTOM, 11 + i, 7, 4)


## Jackfruit tree (kathal gachh), about 8 m tall: taller and darker than the
## mango, with big green fruits hanging straight off the trunk.
static func _build_jackfruit(st: SurfaceTool) -> void:
	var trunk: Array[Vector2] = [Vector2(0.0, 0.38), Vector2(1.0, 0.31), Vector2(3.0, 0.26), Vector2(4.3, 0.20)]
	_trunk(st, trunk, JACK_BARK_A, JACK_BARK_B)
	for end: Vector3 in [Vector3(1.2, 4.3, 0.5), Vector3(-1.1, 4.5, -0.6)]:
		_stick(st, Vector3(0.0, 3.2, 0.0), end, 0.10, JACK_BARK_B)
	var crowns: Array = [
		[Vector3(0.0, 5.1, 0.0), Vector3(2.2, 2.3, 2.2)],
		[Vector3(0.1, 7.0, -0.1), Vector3(1.5, 1.3, 1.5)],
		[Vector3(1.4, 4.5, 0.6), Vector3(1.3, 1.1, 1.3)],
		[Vector3(-1.3, 4.7, -0.8), Vector3(1.4, 1.2, 1.3)],
	]
	for i in crowns.size():
		var crown: Array = crowns[i]
		_clump(st, crown[0], crown[1], JACK_LEAF_TOP, JACK_LEAF_BOTTOM, 23 + i, 7, 4)
	# Fruits on the trunk, the jackfruit's give-away.
	_blob(st, Vector3(0.40, 1.7, 0.05), Vector3(0.21, 0.33, 0.21), JACK_FRUIT)
	_blob(st, Vector3(-0.30, 2.4, 0.24), Vector3(0.19, 0.30, 0.19), JACK_FRUIT.darkened(0.08))
	_blob(st, Vector3(0.08, 3.0, -0.34), Vector3(0.18, 0.28, 0.18), JACK_FRUIT)


## Bamboo clump (basher jhar), 7-9 m tall: a dozen thin culms that splay out
## and arch over at the top, with feathery leaf sprays along the upper half.
static func _build_bamboo(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var culms: int = 12
	for k in culms:
		var a: float = TAU * float(k) / float(culms) + rng.randf_range(-0.2, 0.2)
		var out := Vector3(cos(a), 0.0, sin(a))
		var base: Vector3 = out * rng.randf_range(0.15, 0.6)
		var height: float = rng.randf_range(6.6, 8.8)
		var lean: float = rng.randf_range(1.0, 2.4)
		var points: Array[Vector3] = []
		for s in 5:
			var t: float = float(s) / 4.0
			# Rises, splays out, then the tip nods over.
			points.append(base + out * (lean * t * t + 0.9 * pow(t, 4.0)) + Vector3.UP * (height * t - 0.6 * pow(t, 4.0)))
		for s in 4:
			_stick(st, points[s], points[s + 1], 0.075 * (1.0 - 0.15 * float(s)), BAMBOO_CULM_A if (s + k) % 2 == 0 else BAMBOO_CULM_B)
		for s: int in [2, 3, 4]:
			var size: float = 0.75 + 0.25 * float(s - 2)
			var center: Vector3 = points[s] + out * 0.35
			_clump(st, center, Vector3(0.95, 0.45, 0.95) * size, BAMBOO_LEAF_TOP, BAMBOO_LEAF_BOTTOM, 101 + k * 3 + s, 5, 3)


## Krishnachura (flame tree), about 5.5 m tall: a short trunk that splits into
## wide branches under a flat, spreading umbrella of flame-red flowers over
## feathery green leaves.
static func _build_krishnachura(st: SurfaceTool) -> void:
	var trunk: Array[Vector2] = [Vector2(0.0, 0.30), Vector2(1.0, 0.24), Vector2(2.0, 0.21)]
	_trunk(st, trunk, FLAME_BARK, FLAME_BARK.darkened(0.12))
	var arms: int = 5
	for k in arms:
		var a: float = TAU * float(k) / float(arms) + 0.3
		_stick(st, Vector3(0.0, 1.9, 0.0), Vector3(cos(a) * 2.2, 3.7, sin(a) * 2.2), 0.10, FLAME_BARK)
	_clump(st, Vector3(0.0, 4.4, 0.0), Vector3(2.9, 0.95, 2.9), FLAME_RED, FLAME_FEATHER, 31, 8, 3)
	for k in arms:
		var a: float = TAU * float(k) / float(arms) + 0.3
		var top: Color = FLAME_RED if k % 2 == 0 else FLAME_DEEP
		_clump(st, Vector3(cos(a) * 2.4, 4.0 + 0.15 * float(k % 2), sin(a) * 2.4), Vector3(1.8, 0.8, 1.8), top, FLAME_FEATHER, 41 + k, 7, 3)
	_clump(st, Vector3(0.7, 5.1, 0.4), Vector3(1.3, 0.55, 1.3), FLAME_LIGHT, FLAME_RED, 51, 6, 3)
	_clump(st, Vector3(-1.1, 4.9, -0.6), Vector3(1.1, 0.5, 1.1), FLAME_LIGHT, FLAME_DEEP, 52, 6, 3)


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


## Water lilies (shapla), about 1.4 m across: notched round pads lying on the
## water and two flowers, one white and one pink. Origin at the water line.
static func _build_shapla(st: SurfaceTool) -> void:
	var pads: Array = [
		[Vector2(0.0, 0.0), 0.34], [Vector2(0.55, 0.20), 0.28], [Vector2(-0.45, 0.30), 0.30],
		[Vector2(0.20, -0.55), 0.26], [Vector2(-0.35, -0.42), 0.24],
	]
	for i in pads.size():
		var pad: Array = pads[i]
		var c: Vector2 = pad[0]
		var r: float = float(pad[1])
		var center := Vector3(c.x, 0.01, c.y)
		var segments: int = 9
		var notch: int = i % segments
		for k in segments:
			if k == notch:
				continue
			var a0: float = TAU * float(k) / float(segments) + float(i)
			var a1: float = TAU * float(k + 1) / float(segments) + float(i)
			_tri(st, Vector3(c.x + cos(a0) * r, 0.01, c.y + sin(a0) * r), Vector3(c.x + cos(a1) * r, 0.01, c.y + sin(a1) * r), center, LILY_PAD_A if i % 2 == 0 else LILY_PAD_B)
	_flower(st, Vector3(0.05, 0.02, 0.02), SHAPLA_WHITE)
	_flower(st, Vector3(-0.42, 0.02, 0.28), SHAPLA_PINK)


static func _flower(st: SurfaceTool, base: Vector3, color: Color) -> void:
	var petals: int = 7
	for k in petals:
		var a: float = TAU * float(k) / float(petals)
		var a0: float = a - 0.32
		var a1: float = a + 0.32
		var tip := base + Vector3(cos(a) * 0.17, 0.17, sin(a) * 0.17)
		_tri(st, base + Vector3(cos(a0) * 0.05, 0.03, sin(a0) * 0.05), tip, base + Vector3(cos(a1) * 0.05, 0.03, sin(a1) * 0.05), color if k % 2 == 0 else color.darkened(0.06))
	_blob(st, base + Vector3(0.0, 0.06, 0.0), Vector3(0.04, 0.03, 0.04), SHAPLA_HEART)


## Pond bank (pukur par) around an oval of POND_RX by POND_RZ: wet mud at the
## water, a raised earth lip, then grass sloping down to the ground. A brick
## ghat with steps into the water and low plastered walls sits on the local -X
## side, which VillageScenery turns toward the road.
static func _build_pond(st: SurfaceTool) -> void:
	var segments: int = 18
	var rings: Array = [
		{"d": -0.15, "y": 0.06, "color": POND_MUD_WET},
		{"d": 0.35, "y": 0.16, "color": POND_MUD},
		{"d": 1.25, "y": 0.02, "color": POND_GRASS},
	]
	var points: Array = []
	for ring: Dictionary in rings:
		var row: Array[Vector3] = []
		for i in segments:
			var a: float = TAU * float(i) / float(segments)
			var d: float = float(ring["d"])
			row.append(Vector3(cos(a) * (POND_RX + d), float(ring["y"]), sin(a) * (POND_RZ + d)))
		points.append(row)
	for r in rings.size() - 1:
		var inner: Array = points[r]
		var outer: Array = points[r + 1]
		var ci: Color = rings[r]["color"]
		var co: Color = rings[r + 1]["color"]
		for i in segments:
			var j: int = (i + 1) % segments
			_tri_colors(st, outer[i], outer[j], inner[j], co, co, ci)
			_tri_colors(st, outer[i], inner[j], inner[i], co, ci, ci)

	# Brick ghat: a landing, four steps going down into the water, low walls.
	var edge: float = -POND_RX
	_box(st, Vector3(edge - 1.45, 0.11, 0.0), Vector3(0.7, 0.32, 2.1), BRICK_SIDE, BRICK_TOP)
	for k in 4:
		var top_y: float = 0.27 - 0.085 * float(k)
		var cx: float = edge - 0.9 + 0.42 * float(k)
		_box(st, Vector3(cx, (top_y - 0.06) * 0.5, 0.0), Vector3(0.42, top_y + 0.06, 1.7), BRICK_SIDE, BRICK_TOP)
	for z: float in [-0.95, 0.95]:
		_box(st, Vector3(edge - 0.6, 0.2, z), Vector3(1.9, 0.52, 0.22), BRICK_SIDE, PLASTER_TOP)


# =============================================================================
# SUNDARBANS (mangrove forest)
# =============================================================================

## Sundari tree, about 10 m tall: the tree the Sundarbans is named after. A
## straight slim grey trunk that flares into buttresses at the foot and a
## narrow, dark crown in three tiers.
static func _build_sundari(st: SurfaceTool) -> void:
	var trunk: Array[Vector2] = [
		Vector2(0.0, 0.42), Vector2(0.35, 0.24), Vector2(2.5, 0.19),
		Vector2(5.5, 0.15), Vector2(8.0, 0.11),
	]
	_trunk(st, trunk, SUNDARI_BARK_A, SUNDARI_BARK_B)
	# Buttress fins at the foot.
	for k in 4:
		var a: float = TAU * float(k) / 4.0 + 0.4
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-out.z, 0.0, out.x) * 0.05
		var foot: Vector3 = out * 0.75
		var up := Vector3(0.0, 0.9, 0.0) + out * 0.12
		_tri(st, foot + side, up + side, Vector3.ZERO + side, SUNDARI_BARK_B)
		_tri(st, Vector3.ZERO - side, up - side, foot - side, SUNDARI_BARK_B)
	for end: Vector3 in [Vector3(0.9, 6.2, 0.3), Vector3(-0.8, 6.6, -0.4)]:
		_stick(st, Vector3(0.0, 5.2, 0.0), end, 0.06, SUNDARI_BARK_B)
	var crowns: Array = [
		[Vector3(0.0, 6.4, 0.0), Vector3(1.7, 1.2, 1.6)],
		[Vector3(0.1, 7.9, -0.1), Vector3(1.4, 1.1, 1.3)],
		[Vector3(-0.1, 9.3, 0.1), Vector3(0.9, 0.9, 0.9)],
		[Vector3(1.0, 6.1, 0.4), Vector3(0.9, 0.7, 0.9)],
	]
	for i in crowns.size():
		var crown: Array = crowns[i]
		_clump(st, crown[0], crown[1], SUNDARI_LEAF_TOP, SUNDARI_LEAF_BOTTOM, 201 + i, 7, 4)


## Keora tree, about 7 m tall: a pale trunk leaning out over the water (local
## +X) with drooping branches and a wide, light grey-green crown. Deer come to
## eat its leaves.
static func _build_keora(st: SurfaceTool) -> void:
	var lean := Vector3(1.6, 0.0, 0.0)
	var segments: int = 5
	var prev: Array[Vector3] = []
	for i in segments + 1:
		var t: float = float(i) / float(segments)
		var center: Vector3 = lean * t * t + Vector3(0.0, 4.6 * t, 0.0)
		var ring := _ring(center, lerpf(0.30, 0.13, t), 6, 0.2 * float(i))
		if i > 0:
			_tube(st, prev, ring, KEORA_BARK if i % 2 == 0 else KEORA_BARK.darkened(0.1))
		prev = ring
	var top: Vector3 = lean + Vector3(0.0, 4.6, 0.0)
	var arms: Array[Vector3] = [Vector3(2.0, -0.6, 0.9), Vector3(1.4, -0.4, -1.4), Vector3(-1.6, -0.3, 0.5), Vector3(0.2, 0.6, 0.0)]
	for arm in arms:
		_stick(st, top - Vector3(0.0, 0.4, 0.0), top + arm, 0.07, KEORA_BARK)
	var crowns: Array = [
		[top + Vector3(0.0, 0.5, 0.0), Vector3(2.2, 1.0, 2.1)],
		[top + Vector3(1.9, -0.7, 0.9), Vector3(1.3, 0.8, 1.2)],
		[top + Vector3(1.3, -0.5, -1.4), Vector3(1.2, 0.8, 1.2)],
		[top + Vector3(-1.5, -0.4, 0.5), Vector3(1.2, 0.8, 1.1)],
	]
	for i in crowns.size():
		var crown: Array = crowns[i]
		_clump(st, crown[0], crown[1], KEORA_LEAF_TOP, KEORA_LEAF_BOTTOM, 221 + i, 7, 3)


## Golpata (nipa palm), about 3.3 m tall: no trunk, just long feathery fronds
## rising straight out of the mud. Its leaves thatch the roofs of the area.
static func _build_golpata(st: SurfaceTool) -> void:
	var fronds: int = 9
	for k in fronds:
		var angle: float = TAU * float(k) / float(fronds) + (0.3 if k % 2 == 1 else 0.0)
		var tall: bool = k % 2 == 0
		var dry: bool = k == 4
		_leaf(
			st,
			Vector3(cos(angle) * 0.15, 0.0, sin(angle) * 0.15),
			angle,
			2.6 if tall else 2.1,
			2.2 if tall else 1.8,
			2.4 if tall else 1.8,
			0.30,
			0.30,
			GOLPATA_DRY.darkened(0.1) if dry else GOLPATA_BASE,
			GOLPATA_DRY if dry else GOLPATA_TIP,
			5
		)


## Garan, a mangrove shrub about 2.6 m tall standing on arched prop roots.
static func _build_garan(st: SurfaceTool) -> void:
	var hub := Vector3(0.0, 0.9, 0.0)
	_stick(st, hub, Vector3(0.05, 1.9, 0.0), 0.08, GARAN_STEM)
	for k in 6:
		var a: float = TAU * float(k) / 6.0 + 0.25
		var out := Vector3(cos(a), 0.0, sin(a))
		var knee: Vector3 = out * 0.45 + Vector3(0.0, 0.75, 0.0)
		_stick(st, hub, knee, 0.045, GARAN_STEM)
		_stick(st, knee, out * 0.8, 0.04, GARAN_STEM)
	_clump(st, Vector3(0.0, 2.0, 0.0), Vector3(1.2, 0.75, 1.1), GARAN_LEAF_TOP, GARAN_LEAF_BOTTOM, 241, 7, 3)
	_clump(st, Vector3(0.5, 1.6, 0.4), Vector3(0.7, 0.5, 0.7), GARAN_LEAF_TOP, GARAN_LEAF_BOTTOM, 242, 6, 3)


## A patch of breathing roots (shwasmul), about 2.4 m across: little spikes
## that the mangrove roots push up through the mud.
static func _build_roots(st: SurfaceTool) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2626
	for i in 26:
		var r: float = sqrt(rng.randf()) * 1.2
		var a: float = rng.randf() * TAU
		var base := Vector3(cos(a) * r, -0.02, sin(a) * r)
		var height: float = rng.randf_range(0.14, 0.38) * (1.0 - 0.35 * r / 1.2)
		var tip: Vector3 = base + Vector3(rng.randf_range(-0.03, 0.03), height, rng.randf_range(-0.03, 0.03))
		_cap(st, _ring(base, rng.randf_range(0.025, 0.04), 3, rng.randf() * TAU), tip, ROOT_A if i % 3 != 0 else ROOT_B)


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
