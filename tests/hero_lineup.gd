extends Node3D
## Test only: renders each hero outfit side by side and saves a picture.
## Run: godot --rendering-method gl_compatibility --path . res://tests/hero_lineup.tscn
## Pictures go to user://hero_lineup_*.png (path printed).

const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const ThemeRegistry = preload("res://scripts/theme/theme_registry.gd")

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("BFE3F2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.85, 0.82)
	env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40, 30, 0)
	add_child(light)
	var outfits: Array = PlayerOutfits.BOY_OUTFITS + PlayerOutfits.GIRL_OUTFITS
	var x := -float(outfits.size() - 1) * 1.1
	for outfit in outfits:
		var profile: Dictionary = ThemeRegistry.NATURE_PLAYER_VARIANTS.get(outfit, {})
		var model := (load(str(profile.get("base_scene_path"))) as PackedScene).instantiate() as Node3D
		add_child(model)
		model.position.x = x
		PlayerOutfits.apply(model, outfit, 0)
		for found in model.find_children("*", "AnimationPlayer", true, false):
			if (found as AnimationPlayer).has_animation("Idle"):
				(found as AnimationPlayer).play("Idle")
		x += 2.2
	var cam := Camera3D.new()
	cam.fov = 30
	add_child(cam)
	var close := OS.get_environment("LINEUP_CLOSE") == "1"
	cam.position = Vector3(0, 2.6, 10.5) if close else Vector3(0, 2.0, 16)
	cam.look_at(Vector3(0, 2.0, 0) if close else Vector3(0, 1.4, 0))
	for i in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var path := OS.get_environment("LINEUP_OUT")
	if path.is_empty():
		path = "/tmp/hero_lineup.png"
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
	get_tree().quit(0)
