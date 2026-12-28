extends Node3D
## OxCart - the bullock cart of the fair with its wheels, its ox and the present on the hay (level 1.15). It is put
## somewhere by its place and the way it looks; the wheels turn as far as it goes.

const LONG := 2.5                      # from the axle to the ox

var place: Node3D
var ox: Dictionary
var size: float = 0.8
var _wheels: Array[Node3D] = []
var _hay: float = 0.0


static func build(into: Node3D, size_: float = 0.8) -> Node3D:
	var cart: Node3D = new()
	cart.set("place", into)
	cart.set("size", size_)
	into.add_child(cart)
	cart.call("_fill")
	return cart


func _fill() -> void:
	scale = Vector3.ONE * size
	place.call("put", "fair_cart", Vector3.ZERO, 1.0, 0.0, self)
	for side: float in [-1.0, 1.0]:
		_wheels.append(place.call("put", "cart_wheel", Vector3(0.0, 0.68, 0.92 * side), 1.0, PI * 0.5, self))
	var gift := place.call("put", "gift_chest", Vector3(0.12, 2.24, 0.0), 0.70, PI * 0.5, self) as Node3D
	gift.rotation.z = 0.04
	place.call("shade", self, 3.6)
	ox = place.get("life").add("cow", Vector3.ZERO, "stay", {"size": 1.15 * size, "yaw": PI, "clips": ["idle", "look"], "near": 0.0})


## The axle at `at`, looking along `way`; the ox a little further, turned as the road turns there.
func stand(at: Vector3, way: Vector3, ahead: Vector3 = Vector3.ZERO, ox_way: Vector3 = Vector3.ZERO) -> void:
	position = at
	rotation.y = atan2(way.x, way.z) + PI * 0.5
	ox["pos"] = ahead if ahead != Vector3.ZERO else at + way.normalized() * LONG * size
	var turned := ox_way if ox_way != Vector3.ZERO else way
	ox["yaw"] = atan2(turned.x, turned.z)


func roll(metres: float) -> void:
	for wheel in _wheels:
		wheel.rotation.x += metres / (0.68 * size)


func walk(on: bool) -> void:
	place.get("life").call("play", ox, "walk" if on else "idle")
	ox["wait"] = 999.0 if on else 2.0
