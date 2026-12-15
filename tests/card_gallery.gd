extends Node3D
## Renders a row of floating letter cards close up (idle, then after a
## right answer and after a wrong one) and saves pictures: a quick look at
## the cards without a full run.
## Run: godot --rendering-method gl_compatibility --path . res://tests/card_gallery.tscn
## Env OUT=/path/prefix (pictures OUT_idle.png, OUT_right.png, OUT_wrong.png)

const GateScript = preload("res://scripts/world/listen_gate.gd")


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.80, 0.92)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.9)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 40)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.72, 0.55, 0.36)
	ground.material_override = gm
	add_child(ground)
	var out := OS.get_environment("OUT")
	if out.is_empty():
		out = "/tmp/cards"
	var rows: Array[Node3D] = []
	var sets: Array = [
		[{"letter": "ب"}, {"letter": "ـبـ"}, {"letter": "بَ"}],
		[{"letter": "ت"}, {"letter": "تُ"}, {"letter": "ثٌ"}],
	]
	for i in sets.size():
		var row := Node3D.new()
		row.set_script(GateScript)
		row.position = Vector3(0, 0, -6.0 * i)
		add_child(row)
		row.call("setup", {"letters": sets[i]})
		rows.append(row)
	var cam := Camera3D.new()
	cam.fov = 50
	cam.position = Vector3(0.0, 2.2, 5.2)
	add_child(cam)
	cam.look_at(Vector3(0, 2.4, -2.0))
	for k in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "_idle.png")
	rows[0].call("show_result", 1, 1)
	rows[1].call("show_result", 0, 2)
	for k in 9:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "_result.png")
	for k in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out + "_after.png")
	print("saved ", out)
	get_tree().quit()
