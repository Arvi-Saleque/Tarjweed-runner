extends "res://scripts/learning/activities/medals.gd"
## দড়ি দিয়ে বাঁধি (level 1.8) - close to the hand lie canes on a wooden table. The finger leads the
## rope over them from knot to knot; then one letter is asked, and the panel is tight. Three
## panels. The rope is a play for the hand, only the letter counts.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VIEW := [Vector3(0.0, 4.5, 7.6), Vector3(0.0, 0.95, 4.35), 40.0]
const TOP := Vector3(0.0, 1.02, 4.3)

var gesture: Control
var _panel: Node3D
var _binding: bool = false


func _ready() -> void:
	game_title = "দড়ি দিয়ে বাঁধি"
	many = 3
	choices = 3
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("dusk", 0.18)
	place.call("send_away", "butterfly")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	var table := place.call("put", "low_table", Vector3(TOP.x, 0.2, TOP.z), 2.0, 0.0, place) as Node3D
	table.scale = Vector3(3.0, 1.0, 2.2)
	gesture = GestureLayer.new()
	gesture.size = BASE_SIZE
	_root.add_child(gesture)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(2.75, 0.2, 5.0), 1.7, 2.75)
	_doel.call("set_home", Vector2(1370, 640))
	_doel.set("bubble_offset", Vector2(-90, -250))


## The rope first; the question comes when the panel is bound.
func _next_round() -> void:
	if _round >= rounds_total:
		super._next_round()
		return
	_set_marks([])
	_new_panel()


func _new_panel() -> void:
	_retask("আঙুল দিয়ে দড়ি টানো")
	if _panel:
		var old := _panel
		var off := create_tween()
		off.tween_property(old, "position:x", 7.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		off.tween_callback(old.queue_free)
	_panel = Node3D.new()
	_panel.position = TOP + Vector3(-7.0, 0.0, 0.0)
	place.add_child(_panel)
	place.call("put", "cane_row", Vector3.ZERO, 1.0, 0.0, _panel)
	var come := create_tween()
	come.tween_property(_panel, "position", TOP, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	come.tween_callback(_lead_rope)


## Zigzag over the canes: [place on the panel].
func _knots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	var n := 5
	for k in n:
		out.append(Vector3(lerpf(-1.3, 1.3, k / float(n - 1)), 0.28, 0.84 if k % 2 == (_round % 2) else -0.84))
	return out


func _lead_rope() -> void:
	_binding = true
	var points := PackedVector2Array()
	var knots := _knots()
	for i in knots.size() - 1:
		for k in 5:
			points.append(stage.call("project", TOP + knots[i].lerp(knots[i + 1], k / 5.0)))
	points.append(stage.call("project", TOP + knots[-1]))
	gesture.call("start_trace", points, Color("E9C98A"), _bound)


func _bound() -> void:
	_binding = false
	var knots := _knots()
	var rope := Node3D.new()
	_panel.add_child(rope)
	var look := StandardMaterial3D.new()
	look.albedo_color = Color("E4C48A")
	look.roughness = 0.9
	for i in knots.size() - 1:
		for d: float in [-0.05, 0.05]:
			var a := knots[i] + Vector3(d, 0.0, 0.0)
			var b := knots[i + 1] + Vector3(d, 0.0, 0.0)
			var piece := MeshInstance3D.new()
			var tube := CylinderMesh.new()
			tube.top_radius = 0.045
			tube.bottom_radius = 0.045
			tube.height = a.distance_to(b)
			tube.radial_segments = 7
			tube.rings = 1
			piece.mesh = tube
			piece.material_override = look
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var up := (b - a).normalized()
			var side := up.cross(Vector3.UP).normalized()
			piece.transform = Transform3D(Basis(side, up, side.cross(up)), (a + b) * 0.5)
			rope.add_child(piece)
	for knot in knots:
		place.call("sparkle", TOP + knot, 5)
	var tight := create_tween()
	tight.tween_property(_panel, "scale", Vector3(0.97, 1.0, 0.92), 0.12)
	tight.tween_property(_panel, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	AudioManager.play_coin_sound()
	tight.tween_callback(func() -> void: super_next())


func super_next() -> void:
	_retask(task_find)
	super._next_round()


func _medal_size() -> float:
	return 0.86


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(-0.55, 0.0, 0.0)), Vector3((0.5 * (n - 1) - i) * 1.42, 1.35, 5.55))


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var on := create_tween()
	on.tween_interval(0.6)
	on.tween_property(node, "position", TOP + Vector3(0.0, 0.45, 0.45), 0.5).set_trans(Tween.TRANS_SINE)
	on.parallel().tween_property(node, "scale", Vector3.ONE * 0.8, 0.5)
	on.tween_interval(0.9)
	on.tween_callback(_round_done)
