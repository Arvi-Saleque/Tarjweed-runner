extends Node2D
## Test only: the way of the hand (SandTrace.STROKES) drawn over every letter, for the eye:
##   STROKES_OUT=<folder> godot --path . --resolution 1400x1000 res://tests/strokes.tscn

const Sand = preload("res://scripts/learning/activities/sand_trace.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("F6EFDC"))
	scale = Vector2.ONE * 0.8
	var i := 0
	for letter: Dictionary in ListenManager.get_all_letters() + ([ListenManager.HAMZA] as Array[Dictionary]):
		_letter(str(letter["id"]), str(letter["letter"]), Vector2(i % 7, i / 7) * 250.0)
		i += 1
	await get_tree().process_frame
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("STROKES_OUT").path_join("strokes.png"))
	get_tree().quit()


func _letter(id: String, text: String, at: Vector2) -> void:
	var mesh := Letters3D.mesh(text)
	var all := mesh.get_aabb()
	var part := Letters3D.parts(text)
	var k := minf(200.0 / all.size.x, 190.0 / all.size.y)
	k = minf(k, 260.0)
	var node := MeshInstance2D.new()
	node.mesh = mesh
	node.scale = Vector2(k, -k)
	var middle := all.get_center()
	node.position = at + Vector2(125, 125) + Vector2(-middle.x * k, middle.y * k)
	node.modulate = Color(0.1, 0.45, 0.3, 0.45)
	add_child(node)
	var to := func(p: Vector3) -> Vector2: return node.position + Vector2(p.x * k, -p.y * k)
	var body: AABB = part["box"]
	var a: Vector2 = to.call(Vector3(body.position.x, body.end.y, 0.0))
	var b: Vector2 = to.call(Vector3(body.end.x, body.position.y, 0.0))
	var box := Line2D.new()
	box.width = 1.0
	box.default_color = Color(0, 0, 0, 0.35)
	box.points = PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y), a])
	add_child(box)
	for f in [0.25, 0.5, 0.75]:
		for grid in 2:
			var line := Line2D.new()
			line.width = 0.6
			line.default_color = Color(0, 0, 0, 0.22)
			line.points = PackedVector2Array([Vector2(lerpf(a.x, b.x, f), a.y), Vector2(lerpf(a.x, b.x, f), b.y)] if grid == 0 else [Vector2(a.x, lerpf(a.y, b.y, f)), Vector2(b.x, lerpf(a.y, b.y, f))])
			add_child(line)
	var name_ := Label.new()
	name_.text = id
	name_.position = at + Vector2(6, 2)
	name_.add_theme_color_override("font_color", Color.BLACK)
	add_child(name_)
	if not Sand.STROKES.has(id):
		return
	for stroke: PackedVector2Array in Sand.strokes_of(id):
		var hand := Line2D.new()
		hand.width = 4.0
		for p in stroke:
			hand.add_point(a + p * (b - a))
		hand.default_color = Color(0.9, 0.2, 0.1)
		add_child(hand)
		var start := Polygon2D.new()
		var w := hand.points[0]
		start.polygon = PackedVector2Array([w + Vector2(-6, -6), w + Vector2(6, -6), w + Vector2(6, 6), w + Vector2(-6, 6)])
		start.color = Color(0.1, 0.2, 0.9)
		add_child(start)
