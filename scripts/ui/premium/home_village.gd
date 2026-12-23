extends Node
## HomeVillage - the living village behind the home screen (premium
## prototype). One calm 3D picture, built once from the low-poly kit and a
## few shapes made here, with small things always moving: ducks paddle round
## the pond, ripples spread, butterflies flit over the flowers, the trees
## sway, clouds drift, Doel flies between the gate and the maktab roof, and
## the child's own hero waits on the road.
##
## Three places can be tapped (home_hub puts a round picture over each):
##   maktab  -> আমার কায়দা (the book)
##   field   -> খেলাঘর (the play corner)
##   road    -> the adventure map (the road runs off to the gate)
## plus little surprises: a duck quacks and dives, Doel hops, the hero jumps.
##
## Cheap on purpose (2 GB phones): grass and flowers are MultiMeshes, every
## prop shares the kit's one vertex-colour material, no lights but the sun,
## and Stage3D already draws at half size with no shadows on Low.

const Props3D = preload("res://scripts/learning/stage/props3d.gd")
const VM = preload("res://scripts/world/village_meshes.gd")
const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## Which way the hero faces on the road (and turns back to after Doel spoke).
const HERO_YAW := 0.25

## Where the tappable places stand (their picture floats above).
const ANCHORS := {
	"maktab": Vector3(-6.6, 4.6, -4.2),
	"field": Vector3(6.9, 3.4, -2.6),
	"road": Vector3(1.6, 3.6, -13.0),
}
const POND := Vector3(-6.2, 0.02, 3.4)
const POND_SIZE := Vector2(5.6, 3.0)
const HERO_AT := Vector3(1.9, 0.0, 3.2)
const GATE_AT := Vector3(1.6, 0.0, -13.0)

var stage: Control
var hero: Node3D
var doel: Node3D
var t: float = 0.0
var _ducks: Array = []        # [node, phase, speed, radius, dive]
var _butterflies: Array = []  # [node, center, phase, speed, color]
var _ripples: Array = []      # [node, age]
var _clouds: Array[Node3D] = []
var _ripple_wait: float = 0.6
var _doel_from: Vector3
var _doel_to: Vector3
var _doel_f: float = 1.0
var _doel_rest: float = 2.0
var _doel_spot: int = 0
var _hero_busy: float = 0.0
var _swing: Node3D
var _ball: Node3D
var _ball_v: Vector3 = Vector3.ZERO
var _flag: MeshInstance3D
var _smoke: Array[MeshInstance3D] = []
const DOEL_SPOTS: Array[Vector3] = [
	Vector3(2.55, 2.55, -12.9),   # the gate's top
	Vector3(-6.6, 4.05, -4.2),    # the maktab's dome
	Vector3(2.7, 1.25, 3.0),      # near the hero
	Vector3(7.8, 2.45, -2.3),     # the swing's bar
]


func setup(target: Control) -> void:
	stage = target
	stage.call("look", Vector3(0.0, 5.4, 15.5), Vector3(0.0, 1.3, -2.0), 42.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("78BA4C"), Vector2(160, 160))
	_build_far()
	_build_road()
	_build_maktab()
	_build_field()
	_build_pond()
	_build_trees()
	_build_meadow()
	_build_gate()
	_build_life()
	stage.call("join_still", self)


# =============================================================================
# Building
# =============================================================================

## Hills, paddy and the far houses: a calm back of the picture.
func _build_far() -> void:
	for k in 7:
		var hill := MeshInstance3D.new()
		var dome := SphereMesh.new()
		dome.radius = 9.0 + 3.0 * float(k % 3)
		dome.height = dome.radius * 0.9
		dome.is_hemisphere = true
		dome.radial_segments = 16
		dome.rings = 6
		hill.mesh = dome
		hill.position = Vector3(-42.0 + 14.0 * float(k), -1.2, -42.0 - 5.0 * float(k % 2))
		hill.scale = Vector3(1.4, 0.55, 1.0)
		hill.material_override = stage.call("plain", Color("6FA85A").lerp(Color("9CC3A0"), 0.35 + 0.15 * float(k % 2)))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.world.add_child(hill)
	# Golden-green paddy behind the village, in soft strips.
	for r in 3:
		var strip := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(70, 4.0)
		strip.mesh = plane
		strip.position = Vector3(0, 0.012 + 0.002 * float(r), -20.0 - 4.4 * float(r))
		strip.material_override = stage.call("plain", [Color("B7D45C"), Color("9CC64E"), Color("C8D86A")][r])
		strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.world.add_child(strip)
	_scatter("kit_grass", 90, Rect2(-30, -32, 60, 13), 0.55, 0.75, 17)
	stage.call("add_village", "house_tin", Vector3(-12.0, 0, -15.5), 0.85, 0.5)
	stage.call("add_village", "house_mud", Vector3(9.5, 0, -16.0), 0.85, -0.4)
	stage.call("add_village", "haystack", Vector3(12.8, 0, -14.0), 0.9)
	stage.call("add_village", "haystack", Vector3(-15.5, 0, -13.0), 0.75)
	for entry in [["coconut", -19.0, -18.0], ["taal", 17.0, -19.0], ["kit_round_tree_a", -5.5, -21.0], ["kit_round_tree_b", 7.0, -22.0],
			["krishnachura", 22.0, -12.0], ["bamboo", -23.0, -10.0], ["kit_tree_b", -9.0, -24.0], ["coconut", 13.5, -24.0]]:
		_add_tree(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), 1.05)
	var smoke_from := Vector3(-12.0, 3.0, -15.5)
	for k in 4:
		var puff := stage.call("add_mesh", Props3D.puff(Color(1, 1, 1)), smoke_from, 0.4, 0.0) as MeshInstance3D
		puff.material_override = stage.call("plain", Color(1, 1, 1, 0.55))
		puff.set_meta("k", k)
		_smoke.append(puff)
	for k in 5:
		var cloud := stage.call("add_kit", ["kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d"][k % 4],
			Vector3(-34.0 + 17.0 * float(k), 15.0 + 2.5 * float(k % 2), -46.0 - 5.0 * float(k % 3)), 2.8) as Node3D
		if cloud:
			cloud.set_meta("speed", 0.35 + 0.15 * float(k % 3))
			_clouds.append(cloud)


## The sandy road: it starts near the child and winds back to the gate.
func _build_road() -> void:
	var points: Array[Vector3] = [Vector3(2.6, 0, 10.0), Vector3(1.9, 0, 5.0), Vector3(0.4, 0, 0.5),
		Vector3(1.4, 0, -4.5), Vector3(3.0, 0, -8.5), Vector3(1.6, 0, -13.5), Vector3(-0.5, 0, -19.0)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edge := Color("B89564")
	var sand := Color("E2C690")
	var steps := 60
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_el := Vector3.ZERO
	var prev_er := Vector3.ZERO
	for i in steps + 1:
		var f := float(i) / float(steps) * float(points.size() - 1)
		var seg := mini(int(f), points.size() - 2)
		var u := f - float(seg)
		var p := _catmull(points, seg, u)
		var ahead := _catmull(points, seg, minf(u + 0.05, 1.0)) - p if u < 0.99 else p - _catmull(points, seg, u - 0.05)
		var side := Vector3(-ahead.z, 0, ahead.x).normalized()
		var width := lerpf(1.7, 0.9, float(i) / float(steps))
		var l := p + side * width + Vector3(0, 0.03, 0)
		var r := p - side * width + Vector3(0, 0.03, 0)
		var el := p + side * (width + 0.35) + Vector3(0, 0.02, 0)
		var er := p - side * (width + 0.35) + Vector3(0, 0.02, 0)
		if i > 0:
			var shade := sand.lerp(Color("D6B57C"), 0.5 + 0.5 * sin(float(i) * 0.7))
			VM._quad(st, prev_r, r, l, prev_l, shade)
			VM._quad(st, prev_l, l, el, prev_el, edge)
			VM._quad(st, er, r, prev_r, prev_er, edge)
		prev_l = l
		prev_r = r
		prev_el = el
		prev_er = er
	st.generate_normals()
	var road := stage.call("add_mesh", st.commit(), Vector3.ZERO, 1.0) as MeshInstance3D
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Stepping stones from the road to the maktab.
	for k in 5:
		var stone := stage.call("add_kit", "kit_rock_flat", Vector3(-0.8 - 1.2 * float(k), 0.0, 0.2 - 0.85 * float(k)), 0.55, float(k)) as MeshInstance3D
		if stone:
			stone.material_override = stage.call("plain", Color("C9C2B4"))


static func _catmull(pts: Array[Vector3], seg: int, u: float) -> Vector3:
	var p0 := pts[maxi(seg - 1, 0)]
	var p1 := pts[seg]
	var p2 := pts[mini(seg + 1, pts.size() - 1)]
	var p3 := pts[mini(seg + 2, pts.size() - 1)]
	var u2 := u * u
	var u3 := u2 * u
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)


## The maktab: a small white school with a green dome, an arched door, a
## board with the first letters, and reading mats on the porch.
func _build_maktab() -> void:
	var root := Node3D.new()
	root.position = Vector3(-6.6, 0, -4.2)
	root.rotation.y = 0.35
	stage.world.add_child(root)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall := Color("F6F0E2")
	var trim := Color("2E8B57")
	VM._box(st, Vector3(0, 0.15, 0), Vector3(4.6, 0.3, 3.6), Color("C9B79A"), Color("DCCDB2"))
	VM._box(st, Vector3(0, 1.45, 0), Vector3(4.0, 2.3, 3.0), wall, wall)
	VM._box(st, Vector3(0, 2.68, 0), Vector3(4.3, 0.18, 3.3), trim, trim.lightened(0.15))
	# Arched door and two round-topped windows (dark on the front wall).
	VM._box(st, Vector3(0, 1.05, 1.51), Vector3(0.95, 1.5, 0.04), Color("6B4226"), Color("6B4226"))
	Props3D._ball(st, Vector3(0, 1.8, 1.515), Vector3(0.475, 0.42, 0.02), Color("6B4226"), 10, 4)
	for x: float in [-1.35, 1.35]:
		VM._box(st, Vector3(x, 1.45, 1.51), Vector3(0.6, 0.7, 0.04), Color("3B6EA5"), Color("3B6EA5"))
		Props3D._ball(st, Vector3(x, 1.8, 1.515), Vector3(0.3, 0.26, 0.02), Color("3B6EA5"), 8, 4)
	# The dome on a little drum, and a crescent on a stick.
	VM._box(st, Vector3(0, 2.95, 0), Vector3(1.5, 0.4, 1.5), wall, wall)
	Props3D._ball(st, Vector3(0, 3.2, 0), Vector3(0.95, 0.95, 0.95), Color("3FA66B"), 12, 7)
	VM._stick(st, Vector3(0, 4.05, 0), Vector3(0, 4.55, 0), 0.04, Color("E3B23C"))
	Props3D._ball(st, Vector3(0, 4.62, 0), Vector3(0.12, 0.12, 0.05), Color("F2C94C"), 8, 4)
	# Two small corner towers.
	for x: float in [-1.85, 1.85]:
		VM._box(st, Vector3(x, 1.9, 1.35), Vector3(0.36, 3.4, 0.36), wall, wall)
		Props3D._ball(st, Vector3(x, 3.75, 1.35), Vector3(0.24, 0.3, 0.24), Color("3FA66B"), 8, 4)
	# Reading mats on the porch.
	VM._box(st, Vector3(-0.9, 0.32, 2.15), Vector3(1.1, 0.03, 0.6), Color("C0392B"), Color("D35445"))
	VM._box(st, Vector3(0.9, 0.32, 2.15), Vector3(1.1, 0.03, 0.6), Color("2E7D9A"), Color("3B92B0"))
	st.generate_normals()
	var body := MeshInstance3D.new()
	body.mesh = st.commit()
	body.material_override = KitMeshes.plain_material()
	root.add_child(body)
	# The board by the door: the first letters of the Qaida.
	var board := stage.call("add_mesh", Props3D.board(), Vector3(2.75, 0, 1.6), 1.15, -0.25, root) as Node3D
	var label := Label3D.new()
	label.text = "ا ب ت"
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
	label.font_size = 96
	label.pixel_size = 0.004
	label.modulate = Color("1E3A2A")
	label.outline_size = 0
	label.position = Vector3(0, 1.07, 0.07)
	board.add_child(label)
	_add_tree("krishnachura", Vector3(-10.0, 0, -6.0), 1.0)
	stage.call("add_bush", Vector3(-3.6, 0, -2.6), 1.0, Color("4E9A3A"))
	stage.call("add_bush", Vector3(-9.4, 0, -2.0), 1.1, Color("3E8E41"))


## The field (মাঠ): a swing, a slide, a little goal and a ball.
func _build_field() -> void:
	var yard := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.5
	disc.bottom_radius = 0.5
	disc.height = 0.02
	disc.radial_segments = 28
	yard.mesh = disc
	yard.scale = Vector3(8.5, 1.0, 5.2)
	yard.position = Vector3(7.4, 0.008, -2.2)
	yard.material_override = stage.call("plain", Color("8FCB5C"))
	yard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(yard)
	# Swing.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var post := Color("D9663B")
	for x: float in [-1.1, 1.1]:
		VM._stick(st, Vector3(x, 0, -0.5), Vector3(x * 0.85, 2.3, 0), 0.07, post)
		VM._stick(st, Vector3(x, 0, 0.5), Vector3(x * 0.85, 2.3, 0), 0.07, post)
	VM._stick(st, Vector3(-1.0, 2.3, 0), Vector3(1.0, 2.3, 0), 0.08, Color("F2C94C"))
	st.generate_normals()
	var frame := stage.call("add_mesh", st.commit(), Vector3(7.8, 0, -2.3), 1.0, 0.25) as Node3D
	_swing = Node3D.new()
	_swing.position = Vector3(0, 2.3, 0)
	frame.add_child(_swing)
	var seat := SurfaceTool.new()
	seat.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM._stick(seat, Vector3(-0.3, 0, 0), Vector3(-0.3, -1.6, 0), 0.02, Color("EEEEEE"))
	VM._stick(seat, Vector3(0.3, 0, 0), Vector3(0.3, -1.6, 0), 0.02, Color("EEEEEE"))
	VM._box(seat, Vector3(0, -1.62, 0), Vector3(0.75, 0.08, 0.32), Color("3B7FC4"), Color("4F95DA"))
	seat.generate_normals()
	stage.call("add_mesh", seat.commit(), Vector3.ZERO, 1.0, 0.0, _swing)
	# Slide.
	var slide := SurfaceTool.new()
	slide.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM._box(slide, Vector3(0, 0.75, 0), Vector3(0.9, 1.5, 0.9), Color("2E9C6A"), Color("F2C94C"))
	VM._stick(slide, Vector3(-0.4, 1.5, 0.45), Vector3(-0.4, 0, 1.6), 0.05, Color("CCCCCC"))
	VM._stick(slide, Vector3(0.4, 1.5, 0.45), Vector3(0.4, 0, 1.6), 0.05, Color("CCCCCC"))
	VM._quad(slide, Vector3(-0.4, 1.5, -0.45), Vector3(0.4, 1.5, -0.45), Vector3(0.45, 0.08, -2.2), Vector3(-0.45, 0.08, -2.2), Color("E85A71"))
	slide.generate_normals()
	stage.call("add_mesh", slide.commit(), Vector3(5.2, 0, -3.6), 1.0, 1.2)
	# A small goal and a ball (the ball rolls when the field is tapped).
	var goal := SurfaceTool.new()
	goal.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM._stick(goal, Vector3(-1.0, 0, 0), Vector3(-1.0, 1.0, 0), 0.05, Color.WHITE)
	VM._stick(goal, Vector3(1.0, 0, 0), Vector3(1.0, 1.0, 0), 0.05, Color.WHITE)
	VM._stick(goal, Vector3(-1.0, 1.0, 0), Vector3(1.0, 1.0, 0), 0.05, Color.WHITE)
	goal.generate_normals()
	stage.call("add_mesh", goal.commit(), Vector3(10.3, 0, -0.6), 1.0, -1.1)
	var ball_st := SurfaceTool.new()
	ball_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	Props3D._ball(ball_st, Vector3(0, 0.22, 0), Vector3(0.22, 0.22, 0.22), Color("FAFAFA"), 10, 6)
	Props3D._ball(ball_st, Vector3(0, 0.43, 0), Vector3(0.07, 0.03, 0.07), Color("222222"), 5, 2)
	ball_st.generate_normals()
	_ball = stage.call("add_mesh", ball_st.commit(), Vector3(7.2, 0, -0.4), 1.0) as Node3D


## The pond with lilies, shapla, a little ghat and ducks.
func _build_pond() -> void:
	stage.call("add_water", POND, POND_SIZE, true, Color("1F6E8C"), Color("5FB8C8"))
	for i in 6:
		var a := TAU * float(i) / 6.0 + 0.3
		var p := POND + Vector3(cos(a) * POND_SIZE.x * 0.32, 0.03, sin(a) * POND_SIZE.y * 0.3)
		stage.call("add_kit", "kit_lily_large" if i % 2 == 0 else "kit_lily_small", p, 0.9, float(i))
		if i % 2 == 0:
			stage.call("add_kit", "kit_shapla", p + Vector3(0.2, 0.03, 0.1), 0.28)
	for k in 7:
		var a := TAU * float(k) / 7.0
		stage.call("add_kit", "kit_grass", POND + Vector3(cos(a) * POND_SIZE.x * 0.56, 0, sin(a) * POND_SIZE.y * 0.62), 0.8, float(k))
	for k in 3:
		var duck := stage.call("add_mesh", Props3D.duck(), POND, 1.6) as Node3D
		_ducks.append([duck, TAU * float(k) / 3.0, 0.32 + 0.06 * float(k), 0.55 + 0.12 * float(k), 0.0])
	var boat := stage.call("add_village", "boat", POND + Vector3(1.6, 0.0, -0.6), 0.45, 0.8) as Node3D
	stage.call("bob", boat, 0.03, 1.3)


## Trees round the edges, framing the picture (they sway in the wind).
func _build_trees() -> void:
	var trees := [["coconut", -11.0, 2.5, 1.0], ["banana", -12.4, 4.6, 0.9], ["kit_palm_bend", 12.5, 4.0, 1.1],
		["mango", 12.0, -6.5, 1.0], ["kit_round_tree_a", -13.5, -8.0, 1.2], ["bamboo", -15.5, -1.0, 1.0],
		["kit_round_tree_b", 6.8, -11.5, 1.0], ["jackfruit", 9.0, -10.0, 0.95], ["mango", -3.6, -11.5, 0.9],
		["kit_tree_small", 14.5, -1.5, 1.2], ["banana", 10.8, 1.2, 0.75]]
	for entry in trees:
		_add_tree(str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), float(entry[3]))
	for p: Vector3 in [Vector3(-1.6, 0, 7.0), Vector3(5.4, 0, 5.8), Vector3(-4.2, 0, -7.6), Vector3(9.6, 0, -4.8), Vector3(-12.0, 0, -3.6)]:
		stage.call("add_bush", p, 0.9 + 0.2 * float(int(p.x) % 2), Color("4E9A3A"))


func _add_tree(kind: String, pos: Vector3, s: float) -> void:
	if kind.begins_with("kit_"):
		stage.call("add_kit", kind, pos, s, pos.x * 1.7)
	else:
		stage.call("add_village", kind, pos, s, pos.x * 1.7)


## Grass tufts and flowers all over, as two MultiMeshes (two draw calls).
func _build_meadow() -> void:
	_scatter("kit_grass", 120, Rect2(-16, -11, 32, 22), 0.45, 0.8, 5)
	var flowers := ["kit_flower_red", "kit_flower_yellow", "kit_flower_purple"]
	for i in flowers.size():
		_scatter(str(flowers[i]), 18, Rect2(-14, -6, 28, 15), 0.5, 0.75, 40 + i)


func _scatter(kind: String, count: int, area: Rect2, s_min: float, s_max: float, seed_value: int) -> void:
	if not KitMeshes.has_kind(kind):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = KitMeshes.get_mesh(kind)
	var spots: Array[Transform3D] = []
	for k in count * 2:
		if spots.size() >= count:
			break
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		if _on_path(p):
			continue
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(s_min, s_max))
		spots.append(Transform3D(basis, p))
	mm.instance_count = spots.size()
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = stage.call("prop_material", kind)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(node)


## Keeps the scattered grass off the road, the pond, the maktab and the field.
func _on_path(p: Vector3) -> bool:
	if Vector2(p.x - POND.x, (p.z - POND.z) * 1.7).length() < POND_SIZE.x * 0.62:
		return true
	if Vector2(p.x + 6.6, p.z + 4.2).length() < 3.2:
		return true
	if Vector2((p.x - 7.4) * 0.65, p.z + 2.2).length() < 2.6:
		return true
	var road_x := 1.6 + sin(p.z * 0.25) * 1.2
	return absf(p.x - road_x) < 2.0 and p.z > -16.0


## The gate where the road leaves the village: bamboo posts, a bunting of
## flags, and a little pennant that waves.
func _build_gate() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bamboo := Color("C9A35C")
	for x: float in [-1.6, 1.6]:
		VM._stick(st, Vector3(x, 0, 0), Vector3(x, 3.0, 0), 0.11, bamboo)
	VM._stick(st, Vector3(-1.9, 2.75, 0), Vector3(1.9, 2.75, 0), 0.1, bamboo.darkened(0.1))
	var colors := [Color("E85A71"), Color("F2C94C"), Color("3BA7D8"), Color("8DC63F"), Color("F28C28")]
	for k in 7:
		var x := -1.5 + 0.5 * float(k)
		var sag := 2.55 - 0.18 * sin(float(k) / 6.0 * PI)
		VM._tri(st, Vector3(x - 0.18, sag, 0.02), Vector3(x + 0.18, sag, 0.02), Vector3(x, sag - 0.4, 0.02), colors[k % colors.size()])
	st.generate_normals()
	stage.call("add_mesh", st.commit(), GATE_AT, 1.0, 0.0)
	var pole := SurfaceTool.new()
	pole.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM._stick(pole, Vector3.ZERO, Vector3(0, 1.3, 0), 0.03, Color("8A5E36"))
	pole.generate_normals()
	stage.call("add_mesh", pole.commit(), GATE_AT + Vector3(1.6, 3.0, 0), 1.0)
	var flag_st := SurfaceTool.new()
	flag_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	VM._quad(flag_st, Vector3(0, 0, 0), Vector3(0.8, 0.1, 0), Vector3(0.8, 0.5, 0), Vector3(0, 0.6, 0), Color("2E8B45"))
	Props3D._ball(flag_st, Vector3(0.38, 0.3, 0.02), Vector3(0.14, 0.14, 0.02), Color("E8403A"), 8, 3)
	flag_st.generate_normals()
	_flag = stage.call("add_mesh", flag_st.commit(), GATE_AT + Vector3(1.62, 3.6, 0), 1.0) as MeshInstance3D


## The hero on the road, Doel, butterflies.
func _build_life() -> void:
	hero = stage.call("add_hero", HERO_AT, HERO_YAW, ["Wave", "Idle"] as Array[String], 1.25) as Node3D
	_hero_busy = 2.6  # waves hello, then the idle
	doel = stage.call("add_doel", DOEL_SPOTS[2], 3.0, 0.0) as Node3D
	_doel_from = DOEL_SPOTS[2]
	_doel_to = DOEL_SPOTS[2]
	_doel_spot = 2
	var colors := [Color("FFB238"), Color("F06292"), Color("7EC8F2"), Color("FFF176"), Color("BA68C8")]
	for k in 5:
		var fly := _butterfly(colors[k])
		var center := Vector3([-3.5, 4.5, -1.0, 6.0, -9.0][k], 0.8, [5.0, 3.5, -2.0, 1.5, -1.0][k])
		_butterflies.append([fly, center, randf() * TAU, 0.8 + 0.25 * float(k % 3)])


func _butterfly(color: Color) -> Node3D:
	var root := Node3D.new()
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side: float in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.name = "L" if side < 0.0 else "R"
		root.add_child(hinge)
		var wing := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.26, 0.2)
		wing.mesh = quad
		wing.material_override = material
		wing.position = Vector3(side * 0.13, 0, 0)
		wing.rotation.x = -PI * 0.5
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hinge.add_child(wing)
	stage.world.add_child(root)
	return root


# =============================================================================
# Life
# =============================================================================

func _process(delta: float) -> void:
	if stage == null:
		return
	t += delta
	_tick_ducks(delta)
	_tick_butterflies()
	_tick_ripples(delta)
	_tick_doel(delta)
	_tick_listening(delta)
	for cloud in _clouds:
		if is_instance_valid(cloud):
			cloud.position.x += float(cloud.get_meta("speed", 0.4)) * delta
			if cloud.position.x > 48.0:
				cloud.position.x = -48.0
	if _swing:
		_swing.rotation.x = 0.28 * sin(t * 1.6)
	if _flag:
		_flag.rotation.y = 0.25 * sin(t * 3.1)
		_flag.scale.x = 1.0 + 0.08 * sin(t * 5.3)
	for puff in _smoke:
		var k := int(puff.get_meta("k"))
		var f := fmod(t * 0.18 + float(k) * 0.25, 1.0)
		puff.position = Vector3(-12.0 + f * 1.2, 3.1 + f * 3.0, -15.5)
		puff.scale = Vector3.ONE * (0.3 + f * 0.9)
		(puff.material_override as StandardMaterial3D).albedo_color.a = 0.5 * (1.0 - f)
	if _ball and _ball_v.length() > 0.01:
		_ball.position += _ball_v * delta
		_ball.rotate_x(_ball_v.z * delta * 4.0)
		_ball_v = _ball_v.lerp(Vector3.ZERO, delta * 1.4)
	if _hero_busy > 0.0:
		_hero_busy -= delta
		if _hero_busy <= 0.0 and hero:
			stage.call("play_anim", hero, ["Idle"] as Array[String])


## While Doel speaks, its beak moves and the hero turns to look at it.
func _tick_listening(delta: float) -> void:
	var talking := VoiceLines.is_playing()
	if doel and doel.has_method("set_talking"):
		doel.call("set_talking", talking and _doel_f >= 1.0)
	if hero == null or not is_instance_valid(hero):
		return
	var want := HERO_YAW
	if talking and doel and _hero_busy <= 0.0:
		var to := doel.global_position - hero.global_position
		want = atan2(to.x, to.z)  # the model faces +Z
	hero.rotation.y = lerp_angle(hero.rotation.y, want, 1.0 - exp(-4.0 * delta))


func _tick_ducks(delta: float) -> void:
	for entry in _ducks:
		var duck: Node3D = entry[0]
		if not is_instance_valid(duck):
			continue
		var a := float(entry[1]) + t * float(entry[2])
		var r := float(entry[3])
		var p := POND + Vector3(cos(a) * POND_SIZE.x * 0.5 * r, 0.0, sin(a) * POND_SIZE.y * 0.5 * r)
		entry[4] = move_toward(float(entry[4]), 0.0, delta * 0.7)
		var dive := float(entry[4])
		p.y = -0.02 + 0.03 * sin(t * 3.0 + a) - (0.35 * sin(dive * PI) if dive > 0.0 else 0.0)
		duck.position = p
		duck.rotation.y = -a
		duck.rotation.z = 0.9 * sin(dive * PI) if dive > 0.0 else 0.0


func _tick_butterflies() -> void:
	for entry in _butterflies:
		var fly: Node3D = entry[0]
		var c: Vector3 = entry[1]
		var ph := float(entry[2]) + t * float(entry[3])
		var p := c + Vector3(cos(ph) * 1.6, 0.6 + 0.35 * sin(ph * 2.3), sin(ph * 1.3) * 1.2)
		var ahead := c + Vector3(cos(ph + 0.1) * 1.6, 0, sin((ph + 0.1) * 1.3) * 1.2)
		fly.position = p
		fly.rotation.y = atan2(ahead.x - p.x, ahead.z - p.z)
		var flap := 0.9 * sin(t * 18.0 + ph)
		fly.get_node("L").rotation.z = flap
		fly.get_node("R").rotation.z = -flap


func _tick_ripples(delta: float) -> void:
	_ripple_wait -= delta
	if _ripple_wait <= 0.0:
		_ripple_wait = randf_range(0.7, 1.6)
		var a := randf() * TAU
		_ring(POND + Vector3(cos(a) * POND_SIZE.x * 0.3 * randf(), 0.03, sin(a) * POND_SIZE.y * 0.3 * randf()), 0.5)
	for i in range(_ripples.size() - 1, -1, -1):
		var entry: Array = _ripples[i]
		var node: MeshInstance3D = entry[0]
		entry[1] = float(entry[1]) + delta
		var f := float(entry[1]) / 1.8
		if f >= 1.0 or not is_instance_valid(node):
			if is_instance_valid(node):
				node.queue_free()
			_ripples.remove_at(i)
			continue
		node.scale = Vector3.ONE * float(node.get_meta("s")) * lerpf(0.4, 2.4, f)
		(node.material_override as StandardMaterial3D).albedo_color.a = 0.6 * (1.0 - f)


func _ring(at: Vector3, s: float) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = Props3D.splash_ring()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 1, 1, 0.6)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = material
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.position = at
	ring.set_meta("s", s)
	stage.world.add_child(ring)
	_ripples.append([ring, 0.0])


## Doel rests a while, then flies (a hop in an arc) to another spot.
func _tick_doel(delta: float) -> void:
	if doel == null:
		return
	if _doel_f < 1.0:
		_doel_f = minf(1.0, _doel_f + delta / 1.6)
		var f := _doel_f * _doel_f * (3.0 - 2.0 * _doel_f)
		var p := _doel_from.lerp(_doel_to, f)
		p.y += sin(f * PI) * (1.2 + 0.1 * _doel_from.distance_to(_doel_to))
		doel.position = p
		doel.rotation.y = atan2(_doel_to.x - _doel_from.x, _doel_to.z - _doel_from.z) - PI * 0.5
		doel.rotation.z = 0.2 * sin(t * 22.0)
		return
	doel.rotation.z = 0.0
	# Little head-bobs and tail flicks while resting.
	doel.position.y = _doel_to.y + 0.03 * maxf(0.0, sin(t * 5.0))
	doel.rotation.y += 0.0 if fmod(t, 3.0) > 0.2 else 0.04
	_doel_rest -= delta
	if _doel_rest <= 0.0:
		fly_doel((_doel_spot + 1 + randi() % (DOEL_SPOTS.size() - 1)) % DOEL_SPOTS.size())


func fly_doel(spot: int) -> void:
	_doel_spot = spot
	_doel_from = doel.position
	_doel_to = DOEL_SPOTS[spot]
	_doel_f = 0.0
	_doel_rest = randf_range(4.0, 7.0)


# =============================================================================
# Taps
# =============================================================================

## Screen point of a place's picture (home_hub keeps its badge there).
func anchor_screen(place: String) -> Vector2:
	return stage.call("project", ANCHORS.get(place, Vector3.ZERO))


func hero_screen() -> Vector2:
	return stage.call("project", HERO_AT + Vector3(0, 1.0, 0))


func doel_screen() -> Vector2:
	return stage.call("project", doel.position + Vector3(0, 0.4, 0)) if doel else Vector2(-999, -999)


func pond_screen() -> Vector2:
	return stage.call("project", POND)


## A small reaction where the child tapped (before the place opens).
func react(place: String) -> void:
	match place:
		"field":
			if _ball:
				_ball_v = Vector3(randf_range(-1.5, 1.5), 0, -2.5)
		"pond":
			for entry in _ducks:
				if float(entry[4]) <= 0.0:
					entry[4] = 1.0
					var duck: Node3D = entry[0]
					_ring(duck.position + Vector3(0, 0.05, 0), 0.8)
					break
		"hero":
			if hero:
				stage.call("play_anim", hero, ["Jump"] as Array[String], 1.1)
				_hero_busy = 0.9
		"doel":
			fly_doel(2 if _doel_spot != 2 else 0)
		"play":
			if hero:
				stage.call("play_anim", hero, ["Victory", "Jump"] as Array[String], 1.2)
				_hero_busy = 1.2
			fly_doel(2)
