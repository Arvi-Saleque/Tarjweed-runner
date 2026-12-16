extends Node3D
## Shows the Extreme map and plane models in a grid (size-normalised) and
## saves a picture, to check how each one stands and faces.
## Env DIR=res://folder (default the planes), OUT=/path/out.png

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.78, 0.88, 0.95)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.9, 0.9, 0.95)
	e.ambient_light_energy = 0.7
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	add_child(sun)
	var dirs := OS.get_environment("DIR").split(",") if OS.get_environment("DIR") != "" else PackedStringArray(["res://assets/premium/vehicles/planes/quaternius_airplanes"])
	var files: Array[String] = []
	for d in dirs:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".glb"):
				files.append(d + "/" + f)
	var per_row := 8
	for i in files.size():
		var node := (load(files[i]) as PackedScene).instantiate() as Node3D
		add_child(node)
		var box := _aabb(node)
		var s := 2.0 / maxf(box.size.x, maxf(box.size.y, box.size.z))
		node.scale = Vector3.ONE * s
		var col := i % per_row
		var row := i / per_row
		node.position = Vector3(col * 3.0, 0, -row * 3.6) - Vector3(box.get_center().x, box.position.y, box.get_center().z) * s
		var label := Label3D.new()
		label.text = files[i].get_file().get_basename()
		label.font_size = 40
		label.pixel_size = 0.004
		label.modulate = Color.BLACK
		label.position = Vector3(col * 3.0, -0.35, -row * 3.6 + 1.3)
		add_child(label)
	var cam := Camera3D.new()
	add_child(cam)
	var rows := int(ceil(files.size() / float(per_row)))
	cam.position = Vector3(per_row * 1.5 - 1.5 + 4.0, 7.0 + rows, 7.0)
	cam.look_at(Vector3(per_row * 1.5 - 1.5, 0, -rows * 1.6 + 1.0))
	cam.fov = 55
	await get_tree().create_timer(0.6).timeout
	var img := get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("OUT") if OS.get_environment("OUT") != "" else "/tmp/gallery.png")
	get_tree().quit()


func _aabb(n: Node) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "VisualInstance3D", true, false):
		var vi := c as VisualInstance3D
		var b: AABB = (n as Node3D).global_transform.affine_inverse() * vi.global_transform * vi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out
