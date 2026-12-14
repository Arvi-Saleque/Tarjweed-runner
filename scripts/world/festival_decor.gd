extends Node3D
## FestivalDecor - the road dressed for a festival (scripts/family/festival.gd).
##
##   ramadan  - glowing lanterns on bamboo poles on both sides, a crescent
##              moon in the sky
##   eid_*    - the poles carry paper-flag strings across the road, with
##              lanterns too, and the moon
##   boishakh - red, white and yellow paper flags across the road, a red-white
##              kite on top of each pole, no moon (a daytime fair)
##   bijoy    - a Bangladesh flag on top of each pole and a string of small
##              red-and-green flags across the road, no moon
##
## Built from simple shapes, nothing to catch. The poles scroll toward the
## runner and loop back. Added by ListenHUD only on festival days.

const StoryArt = preload("res://scripts/story/story_art.gd")

const PAIRS := 6
const SPACING := 16.0
const SIDE_X := 5.0
const END_Z := 14.0
const LANTERN_COLORS: Array[Color] = [Color("F2C94C"), Color("E86A8A"), Color("6FCF97"), Color("F2994A")]
const FLAG_COLORS: Array[Color] = [Color("E53935"), Color("FDD835"), Color("43A047"), Color("1E88E5"), Color("FB8C00")]
const BOISHAKH_COLORS: Array[Color] = [Color("CC1C21"), Color("FBF7EE"), Color("F2B33D"), Color("CC1C21"), Color("FBF7EE")]
const BD_GREEN := Color("006A4E")
const BD_RED := Color("F42A41")

var kind: String = ""

var _pairs: Array[Node3D] = []
var _lanterns: Array[Node3D] = []
var _wavers: Array[Node3D] = []
var _time: float = 0.0


func _ready() -> void:
	if kind.is_empty():
		queue_free()
		return
	for i in PAIRS:
		var pair := _build_pair(i)
		pair.position.z = END_Z - SPACING * float(i + 1)
		add_child(pair)
		_pairs.append(pair)
	if _is_islamic():
		add_child(_build_moon())


func _is_islamic() -> bool:
	return kind == "ramadan" or kind == "eid_fitr" or kind == "eid_adha"


func _process(delta: float) -> void:
	_time += delta
	var speed := GameManager.current_speed if GameManager.is_playing() else 0.0
	for pair in _pairs:
		pair.position.z += speed * delta
		if pair.position.z > END_Z:
			pair.position.z -= SPACING * float(PAIRS)
	for i in _lanterns.size():
		_lanterns[i].rotation.z = 0.12 * sin(_time * 2.0 + float(i))
	for i in _wavers.size():
		_wavers[i].rotation.y = 0.18 * sin(_time * 2.6 + float(i))


# =============================================================================
# Shapes
# =============================================================================

func _material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.8
	if glow > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = glow
	return material


func _part(mesh: Mesh, material: Material, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.position = pos
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _build_pair(index: int) -> Node3D:
	var pair := Node3D.new()
	var bamboo := _material(Color("B8934A"))
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.09
	pole_mesh.height = 4.2
	for side in [-1.0, 1.0]:
		_part(pole_mesh, bamboo, Vector3(SIDE_X * side, 2.1, 0.0), pair)
		if _is_islamic():
			var color: Color = LANTERN_COLORS[(index * 2 + int(side > 0.0)) % LANTERN_COLORS.size()]
			var holder := Node3D.new()
			holder.position = Vector3(SIDE_X * side - 0.35 * side, 4.0, 0.0)
			pair.add_child(holder)
			_build_lantern(holder, color)
			_lanterns.append(holder)
		elif kind == "bijoy":
			_build_pole_flag(pair, Vector3(SIDE_X * side, 4.2, 0.0), side)
		elif kind == "boishakh":
			_build_kite(pair, Vector3(SIDE_X * side, 4.45, 0.0), index + int(side > 0.0))
	match kind:
		"ramadan":
			pass
		"bijoy":
			_build_flags(pair, index, [BD_GREEN, BD_RED], true)
		"boishakh":
			_build_flags(pair, index, BOISHAKH_COLORS)
		_:
			_build_flags(pair, index)
	return pair


## A hanging lantern: a string, a cap and a glowing body.
func _build_lantern(holder: Node3D, color: Color) -> void:
	var string_mesh := BoxMesh.new()
	string_mesh.size = Vector3(0.02, 0.35, 0.02)
	_part(string_mesh, _material(Color("5E3B1A")), Vector3(0, -0.17, 0), holder)
	var cap := CylinderMesh.new()
	cap.top_radius = 0.06
	cap.bottom_radius = 0.18
	cap.height = 0.12
	_part(cap, _material(Color("8A5A12")), Vector3(0, -0.4, 0), holder)
	var body := CylinderMesh.new()
	body.top_radius = 0.18
	body.bottom_radius = 0.14
	body.height = 0.42
	body.radial_segments = 8
	_part(body, _material(color, 1.6), Vector3(0, -0.67, 0), holder)


## Paper flags on a string across the road (Eid, Pohela Boishakh), or
## small Bangladesh flags (Bijoy Dibosh: `bd_flags`).
func _build_flags(pair: Node3D, index: int, colors: Array[Color] = FLAG_COLORS, bd_flags: bool = false) -> void:
	var rope := BoxMesh.new()
	rope.size = Vector3(SIDE_X * 2.0, 0.03, 0.03)
	_part(rope, _material(Color("F4F1E6")), Vector3(0, 3.7, 0), pair)
	var flag := PrismMesh.new()
	flag.size = Vector3(0.36, 0.42, 0.02)
	var count := 11
	for i in count:
		var x := -SIDE_X + 0.45 + (SIDE_X * 2.0 - 0.9) * float(i) / float(count - 1)
		var y := 3.45 - 0.08 * sin(PI * float(i) / float(count - 1))
		if bd_flags:
			_build_small_bd_flag(pair, Vector3(x, y + 0.04, 0.0), 0.4)
			continue
		var color: Color = colors[(i + index) % colors.size()]
		var node := _part(flag, _material(color), Vector3(x, y, 0), pair)
		node.rotation.z = PI   # point down


## A flat Bangladesh flag hanging from the string: a green card (10:6) with
## the red disc on both faces, a little toward the left (hoist) side.
func _build_small_bd_flag(parent: Node3D, top_center: Vector3, width: float) -> Node3D:
	var holder := Node3D.new()
	holder.position = top_center
	parent.add_child(holder)
	var height := width * 0.6
	var cloth := BoxMesh.new()
	cloth.size = Vector3(width, height, 0.02)
	_part(cloth, _material(BD_GREEN), Vector3(0, -height * 0.5, 0), holder)
	var disc := CylinderMesh.new()
	disc.top_radius = width * 0.2
	disc.bottom_radius = width * 0.2
	disc.height = 0.03
	disc.radial_segments = 20
	var red := _material(BD_RED)
	var node := _part(disc, red, Vector3(-width * 0.05, -height * 0.5, 0), holder)
	node.rotation.x = PI * 0.5
	return holder


## A flag on top of a pole, flying away from the road (Bijoy Dibosh).
func _build_pole_flag(pair: Node3D, pole_top: Vector3, side: float) -> void:
	var holder := Node3D.new()
	holder.position = pole_top
	pair.add_child(holder)
	var flag := _build_small_bd_flag(holder, Vector3(0.45 * side, 0.0, 0.0), 0.9)
	if side < 0.0:
		flag.rotation.y = PI   # hoist side stays at the pole
	_wavers.append(holder)


## A red-and-white paper kite (ঘুড়ি) on top of a pole (Pohela Boishakh).
func _build_kite(pair: Node3D, pos: Vector3, index: int) -> void:
	var holder := Node3D.new()
	holder.position = pos
	pair.add_child(holder)
	var kite := BoxMesh.new()
	kite.size = Vector3(0.5, 0.5, 0.02)
	var color: Color = BOISHAKH_COLORS[0] if index % 2 == 0 else Color("F2B33D")
	var node := _part(kite, _material(color), Vector3.ZERO, holder)
	node.rotation.z = PI * 0.25   # a diamond
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.04, 0.7, 0.03)
	_part(stripe, _material(BOISHAKH_COLORS[1]), Vector3.ZERO, holder)
	var tail := BoxMesh.new()
	tail.size = Vector3(0.03, 0.5, 0.02)
	_part(tail, _material(BOISHAKH_COLORS[1]), Vector3(0, -0.55, 0), holder)
	_wavers.append(holder)


## A crescent moon high on the left, always far ahead.
func _build_moon() -> Node3D:
	var outline := StoryArt.crescent_points(Vector2.ZERO, 1.0)
	var indices := Geometry2D.triangulate_polygon(outline)
	var vertices := PackedVector3Array()
	for i in indices:
		var p: Vector2 = outline[i]
		vertices.append(Vector3(p.x, -p.y, 0.0))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var mesh := ArrayMesh.new()
	if not vertices.is_empty():
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("FFE08A")
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.disable_fog = true
	var moon := MeshInstance3D.new()
	moon.mesh = mesh
	moon.material_override = material
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon.position = Vector3(-26.0, 30.0, -150.0)
	moon.scale = Vector3.ONE * 6.0
	moon.rotation.z = 0.5
	return moon
