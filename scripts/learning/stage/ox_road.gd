extends RefCounted
## OxRoad - the village road the bullock cart takes (level 1.15) and the cart itself. The road runs along the fields,
## round a wide bend and back; four times it parts and comes together again (FORKS). All of it lies in one place
## (PresetStage "roads"), whose painted paths are made from the same numbers (tools/blender/places/roads.py).

const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const ROW := 9.0                       # z of the way there ...
const BACK := -7.0                     # ... and back
const WEST := -19.0
const BEND := 8.0                      # x where the bend begins; its middle is (BEND, 1), its radius 8
const RADIUS := 8.0
const FORKS: Array[float] = [5.0, 16.0, 54.2, 65.2]
const PART := 10.0                     # so long a parting is
const WIDE := 3.1
const ANTS := 39.6                     # where the ants cross: the middle of the bend
const END := 78.0


## The middle of the road at s metres, and which way it runs there.
static func at(s: float) -> Transform3D:
	var long := BEND - WEST
	var round_ := PI * RADIUS
	if s < long:
		return _look(Vector3(WEST + s, 0.0, ROW), Vector3.RIGHT)
	if s < long + round_:
		var a := (s - long) / RADIUS
		return _look(Vector3(BEND + RADIUS * sin(a), 0.0, 1.0 + RADIUS * cos(a)), Vector3(cos(a), 0.0, -sin(a)))
	return _look(Vector3(BEND - (s - long - round_), 0.0, BACK), Vector3.LEFT)


static func _look(pos: Vector3, way: Vector3) -> Transform3D:
	return Transform3D(Basis(Vector3(-way.z, 0.0, way.x), Vector3.UP, -way), pos)   # (x: to the right, -z: ahead)


## The same on one arm of a parting: -1 the left, 0 the middle, 1 the right one.
static func on(s: float, arm: float) -> Vector3:
	var here := at(s)
	for fork in FORKS:
		var u := (s - fork) / PART
		if u > 0.0 and u < 1.0:
			return here.origin + here.basis.x * arm * WIDE * smoothstep(0.0, 0.36, u) * (1.0 - smoothstep(0.64, 1.0, u))
	return here.origin
