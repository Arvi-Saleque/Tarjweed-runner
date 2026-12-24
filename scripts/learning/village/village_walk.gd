extends RefCounted
## VillageWalk - where one can walk in "আমার গ্রাম" and how to get there. The land comes from T_Walk.png
## (red: ground, green: road); houses, trees and the child's own things are blocked as they are put up, and
## the bridge is a way only once it stands. Ways keep to the roads a little and are drawn straight afterwards.

const Map = preload("res://scripts/learning/village/village_map.gd")
const CELL := 0.5

var grid := AStarGrid2D.new()
var size: Vector2i
var bridge_open: bool = false
var _land: PackedByteArray          # 1 where there is ground
var _count := PackedInt32Array()    # how many things block a cell
var _own: Array[Vector2i] = []      # cells the child's own things block


func _init() -> void:
	var picture: Image = (load(Map.DIR + "T_Walk.png") as Texture2D).get_image()
	if picture.is_compressed():
		picture.decompress()
	picture.convert(Image.FORMAT_RGB8)
	size = picture.get_size()
	var dots := picture.get_data()
	grid.region = Rect2i(Vector2i.ZERO, size)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	_land.resize(size.x * size.y)
	_count.resize(size.x * size.y)
	for i in size.x * size.y:
		var at := Vector2i(i % size.x, i / size.x)
		if dots[i * 3] > 127:
			_land[i] = 1
			if dots[i * 3 + 1] < 128:
				grid.set_point_weight_scale(at, 1.35)
		else:
			grid.set_point_solid(at)


func cell_of(at: Vector3) -> Vector2i:
	return Vector2i(floori((at.x - Map.WALK.x) / CELL), floori((at.z - Map.WALK.y) / CELL))


func place_of(cell: Vector2i) -> Vector3:
	return Vector3(Map.WALK.x + (float(cell.x) + 0.5) * CELL, 0.0, Map.WALK.y + (float(cell.y) + 0.5) * CELL)


func _inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size.x and cell.y < size.y


func is_free(at: Vector3) -> bool:
	var cell := cell_of(at)
	return _inside(cell) and not grid.is_point_solid(cell)


## Ground (not water), whatever may stand on it.
func is_land(at: Vector3) -> bool:
	var cell := cell_of(at)
	return _inside(cell) and _land[cell.y * size.x + cell.x] == 1


func _block(cell: Vector2i, by: int) -> void:
	if not _inside(cell):
		return
	var i := cell.y * size.x + cell.x
	_count[i] += by
	grid.set_point_solid(cell, _count[i] > 0 or _land[i] == 0)


## A box that nobody walks through (turn as in rotation.y); the walker's own half width is added.
func block_box(at: Vector3, half: Vector2, turn: float = 0.0, own: bool = false) -> void:
	var wide := half + Vector2(0.28, 0.28)
	var reach := ceili(wide.length() / CELL)
	var middle := cell_of(at)
	var back := Basis(Vector3.UP, -turn)
	for x in range(-reach, reach + 1):
		for y in range(-reach, reach + 1):
			var cell := middle + Vector2i(x, y)
			var from := back * (place_of(cell) - at)
			if absf(from.x) <= wide.x and absf(from.z) <= wide.y:
				_block(cell, 1)
				if own:
					_own.append(cell)


## The child's own things have moved: [[place, half width], ...].
func set_own(things: Array) -> void:
	for cell in _own:
		_block(cell, -1)
	_own.clear()
	for one: Array in things:
		block_box(one[0], Vector2(one[1], one[1]), 0.0, true)


## The bamboo bridge stands: a way over the water.
func open_bridge() -> void:
	bridge_open = true
	var along := bridge_way()
	var half: float = Map.BRIDGE[2]
	for k in range(-ceili((half + 0.8) / 0.2), ceili((half + 0.8) / 0.2) + 1):
		for side in [-0.35, 0.0, 0.35]:
			var cell := cell_of((Map.BRIDGE[0] as Vector3) + along * 0.2 * float(k) + along.cross(Vector3.UP) * float(side))
			if _inside(cell):
				_land[cell.y * size.x + cell.x] = 1
				grid.set_point_solid(cell, false)
				grid.set_point_weight_scale(cell, 1.0)


static func bridge_way() -> Vector3:
	return Basis(Vector3.UP, Map.BRIDGE[1]) * Vector3.RIGHT


## How high one stands there: the bridge's bow, else the ground.
func height_at(at: Vector3) -> float:
	if not bridge_open:
		return 0.0
	var from := at - (Map.BRIDGE[0] as Vector3)
	var along := bridge_way()
	var k := from.dot(along)
	if absf(from.dot(along.cross(Vector3.UP))) > 1.1 or absf(k) > float(Map.BRIDGE[2]) + 0.15:
		return 0.0
	return 1.09 * pow(maxf(0.0, cos(k / (float(Map.BRIDGE[2]) + 0.15) * PI * 0.5)), 0.72)


## The free place nearest to this one (within `far` metres), or INF.
func nearest_free(at: Vector3, far: float = 7.0) -> Vector3:
	var middle := cell_of(at)
	if _inside(middle) and not grid.is_point_solid(middle):
		return Vector3(at.x, 0.0, at.z)
	var best := Vector3.INF
	var best_d := far
	for r in range(1, ceili(far / CELL) + 1):
		if float(r - 1) * CELL > best_d:
			break
		for k in range(-r, r + 1):
			for cell: Vector2i in [middle + Vector2i(k, -r), middle + Vector2i(k, r), middle + Vector2i(-r, k), middle + Vector2i(r, k)]:
				if _inside(cell) and not grid.is_point_solid(cell):
					var d := place_of(cell).distance_to(Vector3(at.x, 0.0, at.z))
					if d < best_d:
						best_d = d
						best = place_of(cell)
	return best


## The way from here to there as places to walk through (the first is the next one to go to); empty: none.
## near: when it cannot be reached (over the river without a bridge), as near as one gets.
func way(from: Vector3, to: Vector3, near: bool = false) -> PackedVector3Array:
	var out := PackedVector3Array()
	var start := nearest_free(from, 3.0)
	var end := nearest_free(to)
	if start == Vector3.INF or end == Vector3.INF:
		return out
	var cells := grid.get_id_path(cell_of(start), cell_of(end), near)
	if cells.is_empty():
		return out
	var points := PackedVector3Array()
	for cell in cells:
		points.append(place_of(cell))
	points[0] = start
	if cells[-1] == cell_of(end):
		points[-1] = end
	# Straight on as far as one can see, so nobody walks in steps.
	var at := 0
	while at < points.size() - 1:
		var next := at + 1
		for far in range(mini(points.size() - 1, at + 24), at + 1, -1):
			if clear(points[at], points[far]):
				next = far
				break
		out.append(points[next])
		at = next
	return out


## Nothing in between.
func clear(a: Vector3, b: Vector3) -> bool:
	var steps := ceili(a.distance_to(b) / (CELL * 0.2))
	for k in range(1, steps):
		if not is_free(a.lerp(b, float(k) / float(steps))):
			return false
	return true
