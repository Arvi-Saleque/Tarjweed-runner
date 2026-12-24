extends MultiMeshInstance3D
## CoinBatch - all the coins on the road in one draw call. Every coin still
## spins, bobs and flies by itself: it only writes its place into this list
## instead of carrying a model of its own.

const ROOM := 48
const NOWHERE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

var _free: Array[int] = []
var _piece := Transform3D.IDENTITY


func setup(mesh: Mesh, piece: Transform3D, material: Material) -> void:
	name = "CoinBatch"
	_piece = piece
	material_override = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	_grow()


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # coins also show while the run waits


## A place in the list for one coin.
func take() -> int:
	if _free.is_empty():
		_grow()
	return _free.pop_back()


func give_back(slot: int) -> void:
	multimesh.set_instance_transform(slot, NOWHERE)
	_free.append(slot)


## `at` is the coin's place in this node's own space.
func show_at(slot: int, at: Transform3D) -> void:
	multimesh.set_instance_transform(slot, at * _piece)


func _process(_delta: float) -> void:
	# The road ahead of the runner, in the sliding container's space.
	custom_aabb = AABB(Vector3(-6.0, -0.5, -global_position.z - 140.0), Vector3(12.0, 8.0, 160.0))


func _grow() -> void:
	var old := multimesh.instance_count
	var kept := multimesh.buffer
	multimesh.instance_count = old + ROOM
	kept.resize(multimesh.instance_count * 12)
	multimesh.buffer = kept
	for i in ROOM:
		_free.append(old + ROOM - 1 - i)
