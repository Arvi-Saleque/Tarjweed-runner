extends RefCounted
## Props3D - a low-poly ball and a splash ring, built in code. Everything else that stood here
## is a model now (assets/premium, tools/blender).

const VM = preload("res://scripts/world/village_meshes.gd")

static var _cache: Dictionary = {}


## A ball made of a low-poly ring stack (for heads, balloons, fruit).
static func _ball(st: SurfaceTool, center: Vector3, radius: Vector3, color: Color, sides: int = 8, rings: int = 5) -> void:
	var prev: Array[Vector3] = []
	for r in range(rings + 1):
		var a := PI * float(r) / float(rings)
		var y := cos(a) * radius.y
		var rr := sin(a)
		var ring: Array[Vector3] = []
		for k in sides:
			var b := TAU * float(k) / float(sides)
			ring.append(center + Vector3(cos(b) * rr * radius.x, y, sin(b) * rr * radius.z))
		if r > 0:
			var shade := color.darkened(0.10 * float(r) / float(rings))
			for k in sides:
				var a0: Vector3 = prev[k]
				var a1: Vector3 = prev[(k + 1) % sides]
				var b0: Vector3 = ring[k]
				var b1: Vector3 = ring[(k + 1) % sides]
				VM._tri(st, a0, b0, a1, shade)
				VM._tri(st, a1, b0, b1, shade)
		prev = ring


## A splash ring that grows and fades (returns the node; caller frees it).
static func splash_ring() -> TorusMesh:
	if not _cache.has("splash"):
		var torus := TorusMesh.new()
		torus.inner_radius = 0.18
		torus.outer_radius = 0.24
		torus.rings = 16
		torus.ring_segments = 4
		_cache["splash"] = torus
	return _cache["splash"]
