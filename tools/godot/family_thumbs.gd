extends Control
## Takes the pictures for পরিবারের সাথে and গেমের যাত্রা of the game's own villagers and islands.
##   godot --path . --rendering-method gl_compatibility --resolution 1280x768 res://tools/godot/family_thumbs.tscn
## Run it again when they change. Writes T_Faces.png and T_Worlds.png (FamilyPictures).

const Pictures = preload("res://scripts/ui/family_pictures.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Animals = preload("res://scripts/world/animals.gd")
const WorldIsles = preload("res://scripts/learning/premium/world_isles.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	DirAccess.make_dir_recursive_absolute(Pictures.DIR)
	await _faces()
	await _worlds()
	GraphicsSettings.set_level(level)
	get_tree().quit()


func _stage(box: Vector2) -> Control:
	var stage: Control = Stage3D.new()
	stage.set("stretch_shrink", 1)
	stage.size = box
	add_child(stage)
	return stage


func _faces() -> void:
	var sheet := Image.create_empty(Pictures.FACE.x * Pictures.FACES.size(), Pictures.FACE.y, false, Image.FORMAT_RGB8)
	var i := 0
	for who: String in Pictures.FACES:
		var stage := _stage(Vector2(Pictures.FACE) * 2.0)
		stage.call("set_mood", "clear")
		stage.sun.rotation_degrees = Vector3(-30.0, -24.0, 0.0)
		stage.sun.shadow_enabled = false
		stage.env.background_mode = Environment.BG_COLOR
		stage.env.background_color = [Color("BFE7D2"), Color("BFDDF2"), Color("FBE3A8"), Color("E6D2F3"), Color("DDE7C2"), Color("F9CFC8")][i]
		stage.env.fog_enabled = false
		stage.env.glow_enabled = false
		stage.env.ambient_light_energy = 0.9
		var life: Node3D = Animals.new()
		stage.world.add_child(life)
		var one: Dictionary = life.call("add", Pictures.FACES[who], Vector3.ZERO, "stay", {"yaw": 0.12, "clips": ["idle"], "first": "idle"})
		life.call("ready_up")
		var tall := 1.62 if not Animals.CHILDREN.has(Pictures.FACES[who]) else 1.12
		tall *= float(one["size"])
		stage.call("look", Vector3(0.0, tall * 0.87, 4.0), Vector3(0.0, tall * 0.845, 0.0), 8.8 if tall > 1.3 else 8.4)
		await get_tree().create_timer(0.25 if i < 5 else 0.55).timeout   # (nobody blinks)
		await RenderingServer.frame_post_draw
		var shot: Image = stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(Pictures.FACE.x, Pictures.FACE.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, Pictures.FACE), Vector2i(Pictures.FACE.x * i, 0))
		stage.queue_free()
		i += 1
	sheet.save_png(Pictures.DIR + "T_Faces.png")
	print("faces: ", sheet.get_size())


func _worlds() -> void:
	var sheet := Image.create_empty(Pictures.WORLD.x * 2, Pictures.WORLD.y * 4, false, Image.FORMAT_RGB8)
	var stage := _stage(Vector2(Pictures.WORLD) * 2.0)
	var river: Node = WorldIsles.new()
	add_child(river)
	river.call("setup", stage)
	for i in WorldIsles.ISLES.size():
		river.call("set_state", i, "open")
		var at: Vector3 = WorldIsles.ISLES[i]["at"]
		var k: float = WorldIsles.ISLES[i]["size"]
		stage.call("look", at + Vector3(1.5, 7.4, 19.0) * k, at + Vector3(0.0, 2.6, -0.6) * k, 38.0)
		await get_tree().create_timer(0.5).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(Pictures.WORLD.x, Pictures.WORLD.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, Pictures.WORLD), Vector2i(i % 2, i / 2) * Pictures.WORLD)
	sheet.save_png(Pictures.DIR + "T_Worlds.png")
	print("worlds: ", sheet.get_size())
