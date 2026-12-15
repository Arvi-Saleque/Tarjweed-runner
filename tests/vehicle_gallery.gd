extends Node3D
## Renders every adventure vehicle in a row (with each trim / sticker) and
## saves a picture: a quick look at the code-built vehicles.
## Run: godot --rendering-method gl_compatibility --path . res://tests/vehicle_gallery.tscn
## Env OUT=/path/out.png, MODE=car|bike|boat|all

const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")


func _ready() -> void:
	var mode := OS.get_environment("MODE")
	if mode.is_empty():
		mode = "all"
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.80, 0.88, 0.92)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.85, 0.9)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 30)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.55, 0.62, 0.45)
	ground.material_override = gm
	add_child(ground)
	var modes: Array = ["car", "bike", "boat"] if mode == "all" else [mode]
	var row := 0
	for m in modes:
		var col := 0
		for info: Dictionary in VehicleCatalog.get_vehicles(m):
			var look := info.duplicate()
			look["color"] = VehicleCatalog.COLORS[int(info.get("color", 0))]
			look["trim"] = col % 3
			look["sticker"] = VehicleCatalog.STICKERS[(col + 1) % VehicleCatalog.STICKERS.size()]
			look["mode"] = m
			var v := VehicleBuilder.build(look)
			v.position = Vector3(-6.0 + col * 3.2, 0, -row * 4.2)
			v.rotation.y = deg_to_rad(-35)
			add_child(v)
			col += 1
		row += 1
	var cam := Camera3D.new()
	cam.fov = 40
	add_child(cam)
	var rows := modes.size()
	cam.position = Vector3(-1.2, 4.0 + rows * 1.6, 7.5 + rows * 2.0)
	cam.look_at(Vector3(-1.2, 0.6, -(rows - 1) * 2.1))
	for i in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var out := OS.get_environment("OUT")
	if out.is_empty():
		out = "/tmp/vehicles.png"
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()
