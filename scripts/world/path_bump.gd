extends Node3D
## PathBump - a soft bump in one lane between two letter gates (only on
## মাঝারি and কঠিন). Which one fits the weather: a খড়ের গাদা (hay bale)
## in the sun, a কাদা-পানি (muddy puddle) in the rain, a fallen ডাল
## (branch with leaves) in a storm. All are low (under 0.6 m), so a jump
## clears them. Running into one makes the runner wobble and slow for a
## moment: no life, no star, no "wrong" is ever lost to a bump.

const HAY := "hay"
const PUDDLE := "puddle"
const BRANCH := "branch"
const HALF_WIDTH: float = 0.85
const HALF_DEPTH: float = 0.55
## A jump this high (runner's feet) clears the bump.
const CLEAR_HEIGHT: float = 0.45

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

var kind: String = HAY
var _done: bool = false


func _ready() -> void:
	add_to_group("listen_bumps")
	match kind:
		PUDDLE:
			_build_puddle()
		BRANCH:
			_build_branch()
		_:
			_build_hay()


func _build_hay() -> void:
	var bale := MeshInstance3D.new()
	bale.mesh = _box("bale", Vector3(1.3, 0.5, 0.75))
	bale.position.y = 0.25
	bale.material_override = _mat("hay", Color("E2B94E"))
	add_child(bale)
	# Two twine bands and loose straw on top.
	for x in [-0.33, 0.33]:
		var band := MeshInstance3D.new()
		band.mesh = _box("band", Vector3(0.06, 0.52, 0.77))
		band.position = Vector3(x, 0.25, 0)
		band.material_override = _mat("twine", Color("9C6B2E"))
		add_child(band)
	for i in 5:
		var straw := MeshInstance3D.new()
		straw.mesh = _box("straw", Vector3(0.5, 0.03, 0.05))
		straw.position = Vector3(randf_range(-0.45, 0.45), 0.52, randf_range(-0.25, 0.25))
		straw.rotation.y = randf_range(-1.2, 1.2)
		straw.material_override = _mat("straw", Color("F2D27A"))
		add_child(straw)


func _build_puddle() -> void:
	var mud := MeshInstance3D.new()
	mud.mesh = _cylinder("mud", 0.82, 0.06)
	mud.scale = Vector3(1.0, 1.0, 0.75)
	mud.position.y = 0.03
	mud.material_override = _mat("mud", Color("6E4B2A"))
	add_child(mud)
	var water := MeshInstance3D.new()
	water.mesh = _cylinder("water", 0.66, 0.02)
	water.scale = Vector3(1.0, 1.0, 0.7)
	water.position.y = 0.07
	var mat := _mat("water", Color(0.42, 0.55, 0.62))
	mat.metallic = 0.3
	mat.roughness = 0.08
	water.material_override = mat
	add_child(water)
	# A little mud lip, so it reads as something to jump over.
	for i in 6:
		var lump := MeshInstance3D.new()
		lump.mesh = _sphere("lump", 0.16)
		var angle := TAU * float(i) / 6.0
		lump.position = Vector3(cos(angle) * 0.8, 0.05, sin(angle) * 0.58)
		lump.scale = Vector3(1.2, 0.55, 1.0)
		lump.material_override = _mat("mud", Color("6E4B2A"))
		add_child(lump)


func _build_branch() -> void:
	var log_mesh := MeshInstance3D.new()
	log_mesh.mesh = _cylinder("log", 0.14, 1.5)
	log_mesh.rotation.z = PI * 0.5
	log_mesh.rotation.y = 0.2
	log_mesh.position.y = 0.15
	log_mesh.material_override = _mat("bark", Color("6B4428"))
	add_child(log_mesh)
	for i in 7:
		var leaf := MeshInstance3D.new()
		leaf.mesh = _sphere("leaf", 0.2)
		leaf.position = Vector3(randf_range(-0.7, 0.7), randf_range(0.2, 0.42), randf_range(-0.2, 0.2))
		leaf.scale = Vector3(1.3, 0.7, 1.0)
		leaf.material_override = _mat("leaf_%d" % (i % 2), Color("4E8F33") if i % 2 == 0 else Color("6FB24A"))
		add_child(leaf)


func _physics_process(_delta: float) -> void:
	if _done or not GameManager.is_playing():
		return
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player == null:
		return
	var here := global_position
	var target := player.global_position
	var dz := here.z - target.z
	if dz > HALF_DEPTH:
		_done = true   # passed
		return
	if dz < -HALF_DEPTH or absf(here.x - target.x) > HALF_WIDTH:
		return
	if target.y - here.y > CLEAR_HEIGHT:
		return   # jumped over
	_done = true
	if player.has_method("soft_bump"):
		player.call("soft_bump", self)
	_squash()


## The bump squashes a little when it is run into.
func _squash() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(1.15, 0.6, 1.15), 0.08)
	tween.tween_property(self, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)


static func _box(key: String, box_size: Vector3) -> BoxMesh:
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = box_size
		_meshes[key] = mesh
	return _meshes[key]


static func _cylinder(key: String, radius: float, height: float) -> CylinderMesh:
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = 14
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


static func _sphere(key: String, radius: float) -> SphereMesh:
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 8
		mesh.rings = 4
		_meshes[key] = mesh
	return _meshes[key]


static func _mat(key: String, color: Color) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.85
		_materials[key] = mat
	return _materials[key]
