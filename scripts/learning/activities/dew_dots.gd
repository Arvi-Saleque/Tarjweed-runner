extends "res://scripts/learning/activities/dot_board.gd"
## শিশিরের ফোঁটা (level 1.2; the Qaida's page of dots) - a cane of bamboo hangs between two posts in the
## morning. Drops of dew lie on a leaf; "two drops below the bamboo": the child puts them there and touches ✓.
## What is right turns into golden-green nuktas. No letter yet: only how many, and above or below.

const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
## As the book has them, the easy ones first: how many, above (a) or below (b).
const ORDER: Array[String] = ["1a", "1b", "2a", "2b", "3a"]
const WIDE := 0.34             # from one dot to the next


func _ready() -> void:
	for id in ORDER:
		asks[id] = "dew_" + id
	super._ready()
	game_title = "শিশিরের ফোঁটা"
	rounds_total = ORDER.size()


func _stand(at: Vector3) -> void:
	_board.position.y = at.y + 1.42   # (lower than the golden board: three drops fit under the task)
	for side: float in [-1.0, 1.0]:
		var post := place.call("put", "sign_pole", at + Vector3(1.62 * side, 0.0, -0.10), 0.95, 0.0, place) as Node3D
		place.call("shade", post, 0.8)
	var cane := place.call("put", "bamboo_tall", Vector3(1.62, 0.0, 0.0), 1.10, 0.0, _board) as Node3D
	cane.rotation.z = PI * 0.5
	cane.scale *= Vector3(0.55, 1.0, 0.55)
	_tray = place.call("put", "lotus_leaf", at + Vector3(0.0, 0.10, 1.75), 1.0, 0.3, place)
	place.call("shade", _tray, 2.2)


## A drop of dew; the nukta it will be waits inside it.
func _gem() -> Node3D:
	var node := Node3D.new()
	place.add_child(node)
	var dot := place.call("put", "dot_gem", Vector3.ZERO, 1.0, 0.0, node) as Node3D
	dot.name = "Dot"
	dot.visible = false
	var ball := SphereMesh.new()
	ball.radius = 0.21
	ball.height = 0.40
	ball.radial_segments = 24
	ball.rings = 12
	var drop := MeshInstance3D.new()
	drop.name = "Drop"
	drop.mesh = ball
	drop.material_override = AntWorld._paint(DROP, {"sun": Vector3(0.6, -0.7, -0.4).normalized()})
	drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(drop)
	return node


## Clear water with a dark rim: it must be seen before the pale sky as well as on the leaf.
const DROP := """
shader_type spatial;
render_mode unshaded, depth_draw_never;
uniform vec3 sun;
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.0 - max(0.0, n.z);
	vec3 l = normalize((VIEW_MATRIX * vec4(-sun, 0.0)).xyz);
	float spark = smoothstep(0.955, 0.985, dot(n, normalize(l + vec3(0.0, 0.0, 1.0))));
	float glow = smoothstep(-0.2, 1.0, -dot(n.xy, normalize(l.xy)));
	vec3 c = mix(vec3(0.10, 0.45, 0.62), vec3(0.72, 0.95, 1.0), glow);
	ALBEDO = mix(c, vec3(1.0), spark);
	ALPHA = clamp(0.45 + 0.35 * pow(edge, 1.6) + 0.25 * glow + spark, 0.0, 1.0);
}
"""


func _pick_correct() -> String:
	return ORDER[clampi(_round - 1, 0, ORDER.size() - 1)]


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": ORDER}


func _start_round(_question: Dictionary) -> void:
	_clear_board()
	_fill_tray(3)


func _places(zone: String, count: int) -> Array[Vector3]:
	var up := 1.0 if zone == "a" else -1.0
	var out: Array[Vector3] = []
	if count == 3:   # as the book draws three: two, and one over them
		for x: float in [0.5, -0.5]:
			out.append(Vector3(x * WIDE, (0.38 if zone == "a" else 0.68) * up, 0.10))
		out.append(Vector3(0.0, (0.68 if zone == "a" else 0.38) * up, 0.10))
		return out
	for i in count:
		out.append(Vector3((0.5 * float(count - 1) - i) * WIDE, 0.40 * up, 0.10))
	return out


func _gem_scale() -> float:
	return 0.31 * SIZE / 0.37


func _middle_line() -> float:
	return 0.0


func _made() -> String:
	var a := _in_zone("a").size()
	var b := _in_zone("b").size()
	return "%da" % a if b == 0 else ("%db" % b if a == 0 else "%da%db" % [a, b])


func _lay(id: String) -> void:
	for i in _gems.size():
		_gems[i]["zone"] = id.right(1) if i < int(id.left(1)) else ""
	_settle()


## The drops become nuktas.
func _complete() -> void:
	for gem in _gems:
		if str(gem["zone"]) == "":
			continue
		var node: Node3D = gem["node"]
		var turn := create_tween()
		turn.tween_interval(0.25)
		turn.tween_callback(func() -> void:
			(node.get_node("Drop") as Node3D).visible = false
			(node.get_node("Dot") as Node3D).visible = true
			place.call("sparkle", node.position + Vector3(0.0, 0.0, 0.2), 10))
		turn.tween_property(node, "scale", node.scale * 1.35, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		turn.tween_property(node, "scale", Vector3.ONE * _gem_scale(), 0.25)
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	_doel.call("say", "count_%d" % int(str(_current["correct"]).left(1)), "", 1.4)
	get_tree().create_timer(2.3).timeout.connect(_round_done)
