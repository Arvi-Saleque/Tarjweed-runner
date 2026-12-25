extends Node3D
## VillageChunks - the still scenery of "আমার গ্রাম" in squares of 16 m. Only the squares round the child are
## built, a few milliseconds a frame, and those left far behind are given back. Each square is joined into a
## few meshes: what is large near (the full models), what is large far off (the light models), and the small
## things that nobody sees from afar. The engine leaves out whole squares that are not in the picture.

const StaticBatch = preload("res://scripts/world/static_batch.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const SIDE := 16.0
## Metres to a square's middle: built within, given back beyond, small things and full models seen up to.
const RANGES := {"low": [44.0, 62.0, 24.0, 0.0], "medium": [64.0, 88.0, 34.0, 26.0], "high": [84.0, 200.0, 44.0, 38.0]}

var stage: Control
var _rows: Dictionary = {}      # square -> [[set, model, place, size, turn, small], ...]
var _built: Dictionary = {}     # square -> its node
var _range: Array
var _wait: float = 0.0


func setup(target: Control) -> void:
	stage = target
	_range = RANGES.get(GraphicsSettings.get_level(), RANGES["high"])


func add(what: String, model: String, at: Vector3, size: float, turn: float, small: bool = false) -> void:
	var square := Vector2i(floori(at.x / SIDE), floori(at.z / SIDE))
	if not _rows.has(square):
		_rows[square] = []
	(_rows[square] as Array).append([what, model, at, size, turn, small])


static func _middle(square: Vector2i) -> Vector3:
	return Vector3((float(square.x) + 0.5) * SIDE, 0.0, (float(square.y) + 0.5) * SIDE)


## Builds what is near `eye` for at most so many milliseconds (0: all of it now).
func follow(eye: Vector3, delta: float, most: float = 5.0) -> void:
	_wait -= delta
	if _wait > 0.0:
		return
	var start := Time.get_ticks_usec()
	var todo: Array = []
	for square: Vector2i in _rows:
		var d := _middle(square).distance_to(Vector3(eye.x, 0.0, eye.z))
		if d < float(_range[0]) and not _built.has(square):
			todo.append([d, square])
		elif d > float(_range[1]) and _built.has(square):
			(_built[square] as Node3D).queue_free()
			_built.erase(square)
	todo.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for one: Array in todo:
		_build(one[1])
		if most > 0.0 and Time.get_ticks_usec() - start > int(most * 1000.0):
			return
	if todo.is_empty():
		_wait = 0.4


func built() -> int:
	return _built.size()


func _build(square: Vector2i) -> void:
	var node := Node3D.new()
	node.position = _middle(square)
	add_child(node)
	_built[square] = node
	var full := float(_range[3])
	var parts := {"near": Node3D.new(), "small": Node3D.new()}
	if full > 0.0:
		parts["far"] = Node3D.new()
	for part: String in parts:
		(parts[part] as Node3D).name = part.capitalize()
		node.add_child(parts[part])
	for row: Array in _rows[square]:
		var into: Node3D = parts["small" if row[5] else "near"]
		_put(row, row[1], into, node.position)
		if full > 0.0 and not row[5]:
			_put(row, _light(row[0], row[1]), parts["far"], node.position)
	for part: String in parts:
		var holder: Node3D = parts[part]
		if holder.get_child_count() == 0:
			continue
		StaticBatch.bake(holder)
		for joined in holder.get_children():
			var mesh := joined as MeshInstance3D
			if mesh == null or mesh.is_queued_for_deletion():
				continue
			if part == "small":
				mesh.visibility_range_end = float(_range[2])
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			elif part == "near" and full > 0.0:
				mesh.visibility_range_end = full
			elif part == "far":
				mesh.visibility_range_begin = full
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _put(row: Array, model: String, into: Node3D, middle: Vector3) -> void:
	stage.call("add_village" if row[0] == "village" else "add_nature", model, (row[2] as Vector3) - middle, row[3], row[4], into)


## The light model of a thing, if there is one.
static func _light(what: String, model: String) -> String:
	var path := "res://assets/premium/%s/%s_low.glb" % ["village" if what == "village" else "nature", model]
	return model + "_low" if ResourceLoader.exists(path) else model
