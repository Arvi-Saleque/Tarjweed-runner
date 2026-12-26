extends Node3D
## TrainSet - the green engine with its wheels, rods, smoke and coloured coaches as one thing that rolls (scenes of
## levels 1.12, 1.13 and 1.17). Made as in the alphabet train; it looks to +x. Move it by position.x.

const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const DIR := "res://assets/premium/train/"
const SOUNDS := "res://assets/Audio/Gameplay/train/%s.ogg"
const RAIL := 0.22
const FIRST := -2.16
const LONG := 1.57
const BIG: Array[float] = [-0.051, -0.467, -0.883]
const SMALL: Array[float] = [0.716, 0.294]

var place: Node3D
var coaches: Array[Node3D] = []
var smoking: bool = true
var _wheels: Array = []        # [node, radius]
var _rods: Array[Node3D] = []
var _last: float = 0.0
var _chuff: float = 0.0
var _wait: float = 0.0


static func build(into: Node3D, at: Vector3, cars: Array) -> Node3D:
	var set_: Node3D = new()
	set_.set("place", into)
	into.add_child(set_)
	set_.position = Vector3(at.x, RAIL, at.z)
	set_.call("_fill", cars)
	return set_


func _fill(cars: Array) -> void:
	_last = position.x
	var look: Material = place.call("plain")
	place.call("part", "engine", look, Vector3.ZERO, self, DIR)
	_shade(self, 0.0, 2.9)
	for x in BIG:
		_wheels.append([place.call("part", "wheel_big", look, Vector3(x, 0.194, 0.0), self, DIR), 0.194])
	for x in SMALL:
		_wheels.append([place.call("part", "wheel_small", look, Vector3(x, 0.134, 0.0), self, DIR), 0.134])
	for side: float in [1.0, -1.0]:
		_rods.append(place.call("part", "rod_side", look, Vector3(BIG[1], 0.194, 0.555 * side), self, DIR))
	for k in cars.size():
		coaches.append(coach(place, str(cars[k]), Vector3(FIRST - LONG * k, 0.0, 0.0), self, _wheels))


static func coach(place_: Node3D, kind: String, at: Vector3, on: Node3D, wheels: Array = []) -> Node3D:
	var car := Node3D.new()
	car.position = at
	on.add_child(car)
	place_.call("put", kind, Vector3.ZERO, 1.0, 0.0, car)
	for x: float in [-0.42, 0.42]:
		wheels.append([place_.call("part", "wheel_small", place_.call("plain"), Vector3(x, 0.134, 0.0), car, DIR), 0.134])
	_shade(car, 0.0, 1.9)
	return car


static func _shade(under: Node3D, x: float, long: float) -> void:
	var shade := MeshInstance3D.new()
	shade.mesh = NatureMeshes.shadow_mesh()
	shade.scale = Vector3(long, 1.0, 1.7)
	shade.position = Vector3(x + 0.12, 0.075 - RAIL, -0.1)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.add_child(shade)


static func sound(what: String, pitch: float = 0.04) -> void:
	AudioManager.play_sfx(load(SOUNDS % what), pitch)


func _process(delta: float) -> void:
	var way := position.x - _last
	_last = position.x
	if absf(way) < 5.0 and way != 0.0:
		for one: Array in _wheels:
			(one[0] as Node3D).rotation.z -= way / float(one[1])
		_chuff += absf(way)
		if _chuff > 0.9 and smoking:
			_chuff = 0.0
			sound("chuff", 0.08)
		var turn: float = (_wheels[0][0] as Node3D).rotation.z
		for rod in _rods:
			rod.position.x = BIG[1] + 0.085 * cos(turn)
			rod.position.y = 0.194 + 0.085 * sin(turn)
	_wait -= delta
	if smoking and _wait <= 0.0:
		_wait = 0.14 if absf(way) > 0.002 else 0.5
		place.call("puff", position + Vector3(0.515, 1.66, 0.0), Vector3(-1.4 if absf(way) > 0.002 else -0.1, 1.3, 0.0), 0.6, 1.5, Color(1, 1, 1, 0.8))
