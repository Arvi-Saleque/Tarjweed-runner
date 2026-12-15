extends Node3D
## Renders every art-kit model (assets/Kit) with the game's painted material
## and saves a picture, so the kit can be checked at a glance.
## Run: godot --rendering-method gl_compatibility --path . res://tests/kit_gallery.tscn
## Env OUT=/path/out.png

const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.78, 0.88, 0.95)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.85, 0.88, 0.95)
	e.ambient_light_energy = 0.6
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(80, 60)
	ground.mesh = plane
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.56, 0.70, 0.40)
	ground.material_override = gm
	add_child(ground)
	var kinds: Array = KitMeshes.KINDS.keys()
	if OS.get_environment("KINDS") != "":
		kinds = Array(OS.get_environment("KINDS").split(","))
	var per_row := 9
	for i in kinds.size():
		var kind: String = kinds[i]
		var mesh: ArrayMesh = KitMeshes.get_mesh(kind)
		if mesh == null:
			print("missing ", kind)
			continue
		var node := MeshInstance3D.new()
		node.mesh = mesh
		var fx: Material = NatureFX.get_prop_material(kind)
		if fx != null:
			node.material_override = fx
		var aabb := mesh.get_aabb()
		var k: float = 1.0
		if aabb.size.y > 3.0:
			k = 3.0 / aabb.size.y
		node.scale = Vector3.ONE * k
		@warning_ignore("integer_division")
		node.position = Vector3(-14.0 + (i % per_row) * 3.5, 0.0, -float(i / per_row) * 4.5)
		add_child(node)
		var label := Label3D.new()
		label.text = kind.trim_prefix("kit_")
		label.font_size = 48
		label.pixel_size = 0.006
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = node.position + Vector3(0.0, -0.4, 1.2)
		add_child(label)
	var cam := Camera3D.new()
	cam.fov = 45
	add_child(cam)
	cam.position = Vector3(0.0, 9.0, 12.0)
	cam.look_at(Vector3(0.0, 0.5, -7.0))
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var out := OS.get_environment("OUT")
	if out.is_empty():
		out = "/tmp/kit.png"
	get_viewport().get_texture().get_image().save_png(out)
	print("saved ", out)
	get_tree().quit()
