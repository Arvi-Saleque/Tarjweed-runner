extends RefCounted
## BridgeSpan - the bamboo bridge over the canal in the pieces a child puts together (levels 1.8 and
## 1.9; tools/blender/village/bridge.py). All pieces stand at the same spot, each has its place in it.

const Place = preload("res://scripts/learning/activities/place_stage.gd")
## In the order in which it is built; what stands on one line comes in one go.
const PARTS := [["br_posts"], ["br_beams"], ["br_deck_a"], ["br_deck_b"], ["br_deck_c"], ["br_rail_l", "br_rail_r"], ["br_trim"]]
const NAMES: Array[String] = ["খুঁটি", "লম্বা বাঁশ", "প্রথম পাটাতন", "মাঝের পাটাতন", "শেষ পাটাতন", "দুই পাশের রেলিং", "ফুলের মালা"]
## Where it stands over the canal: its middle, on the water.
const AT := Vector3(-2.2, -0.10, -1.9)
const HALF := 5.7


## The deck's height at z (of the place).
static func height(z: float) -> float:
	var t := clampf((z - AT.z) / HALF, -1.0, 1.0)
	return AT.y + 0.42 + 1.02 * (1.0 - t * t) + 0.12


## how many: so many of PARTS stand already (-1: all). Returns one Node3D for every entry of PARTS.
static func build(place: Node3D, on: Node3D, how_many: int = -1) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for i in PARTS.size():
		var piece := Node3D.new()
		on.add_child(piece)
		for kind: String in PARTS[i]:
			place.call("put", kind, Vector3.ZERO, 1.0, 0.0, piece)
		piece.visible = how_many < 0 or i < how_many
		out.append(piece)
	return out


## The place where the next piece belongs, as a golden shadow of it.
static func ghost(place: Node3D, on: Node3D, i: int) -> Node3D:
	var out := Node3D.new()
	on.add_child(out)
	var look: ShaderMaterial = Place.made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	float dash = step(0.45, fract((UV.x + UV.y) * 6.0 - TIME * 0.6));
	ALBEDO = vec3(1.0, 0.82, 0.30);
	ALPHA = 0.16 + 0.20 * dash + 0.10 * sin(TIME * 3.0);
}
""")
	for kind: String in PARTS[i]:
		(place.call("put", kind, Vector3.ZERO, 1.0, 0.0, out) as MeshInstance3D).material_override = look
	return out
