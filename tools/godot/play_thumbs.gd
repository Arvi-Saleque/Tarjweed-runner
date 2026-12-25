extends Control
## Takes the pictures of the four games of খেলাঘর, of their own places and models.
##   godot --path . --rendering-method gl_compatibility --resolution 1280x768 res://tools/godot/play_thumbs.tscn
## Run it again when they change. Writes T_Games.png (GamePictures). ONLY=<n>: only that one, to $TEMP.

const Pictures = preload("res://scripts/ui/mini_games/game_pictures.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const VehicleModel = preload("res://scripts/adventure/vehicle_model.gd")
const Firefly = preload("res://scripts/ui/mini_games/firefly_catch.gd")
const Butterfly = preload("res://scripts/ui/mini_games/butterfly_catch.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

var _stage: Control


func _ready() -> void:
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	DirAccess.make_dir_recursive_absolute(Pictures.FILE.get_base_dir())
	var only := int(OS.get_environment("ONLY")) if OS.has_environment("ONLY") else -1
	var sheet := Image.create_empty(Pictures.ONE.x * 2, Pictures.ONE.y * 2, false, Image.FORMAT_RGB8)
	for i in Pictures.GAMES.size():
		if only >= 0 and i != only:
			continue
		_stage = Stage3D.new()
		_stage.set("stretch_shrink", 1)
		_stage.size = Vector2(Pictures.ONE) * 2.0
		add_child(_stage)
		call("_" + Pictures.GAMES[i])
		await get_tree().create_timer(0.5 if i == 3 else 1.1).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = _stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(Pictures.ONE.x, Pictures.ONE.y, Image.INTERPOLATE_LANCZOS)
		if only >= 0:
			shot.save_png("%s/play_%d.png" % [OS.get_environment("TEMP"), i])
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, Pictures.ONE), Vector2i(i % 2, i / 2) * Pictures.ONE)
		_stage.queue_free()
	if only < 0:
		sheet.save_png(Pictures.FILE)
		print("games: ", sheet.get_size())
	GraphicsSettings.set_level(level)
	get_tree().quit()


func _put(set_name: String, model: String, at: Vector3, s: float = 1.0, turn: float = 0.0) -> Node3D:
	var node := _stage.call("add_" + set_name, model, at, s, turn) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


## A little animal of the games: its mesh with the look the game gives it.
func _fly(model: String, code: String, at: Vector3, s: float, turn: Vector3, own: float, tint: Color = Color.WHITE) -> void:
	var body := MeshInstance3D.new()
	body.mesh = PlaceStage.model(model, "res://assets/premium/games/")
	var look := PlaceStage.made(code)
	look.set_shader_parameter("own", own)
	look.set_shader_parameter("tint", tint)
	body.material_override = look
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.position = at
	body.rotation = turn
	body.scale = Vector3.ONE * s
	_stage.world.add_child(body)


## A soft round light in the air.
func _light(at: Vector3, wide: float, color: Color) -> void:
	var dot := GradientTexture2D.new()
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.gradient = Gradient.new()
	dot.gradient.offsets = PackedFloat32Array([0.0, 0.18, 1.0])
	dot.gradient.colors = PackedColorArray([color, Color(color, 0.45), Color(color, 0.0)])
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	look.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	look.albedo_texture = dot
	look.disable_fog = true
	var node := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(wide, wide)
	node.mesh = quad
	node.material_override = look
	node.position = at
	_stage.world.add_child(node)


func _firefly() -> void:
	var place := PresetStage.build(_stage, "night")
	# (The moon out from behind the trees.)
	for node: Node in place.get_children():
		if node is MeshInstance3D and (node as MeshInstance3D).mesh is QuadMesh and (node as Node3D).position.y > 6.0:
			(node as Node3D).position += Vector3(-3.4, 2.6, 0.0)
	_stage.call("look", Vector3(4.6, 2.5, 4.6), Vector3(4.0, 2.45, -6.0), 44.0)
	_put("village", "house_mud_a", Vector3(6.4, 0.0, -11.0), 1.05, -0.35)
	for one: Array in [[Vector3(5.6, 0.05, -1.4), 1.25, 0.3], [Vector3(3.6, 0.05, -2.2), 1.0, 1.8], [Vector3(6.2, 0.05, -4.0), 0.9, 2.2], [Vector3(4.4, 0.05, -4.6), 0.8, 0.9]]:
		_put("nature", "lily", one[0], one[1], one[2])
	for one: Array in [[Vector3(3.75, 3.05, 0.6), 0.34, 0.5], [Vector3(5.2, 2.35, 0.9), 0.36, -0.5], [Vector3(4.2, 1.75, 0.9), 0.30, 0.3], [Vector3(2.6, 2.2, -2.0), 0.30, -0.3], [Vector3(5.7, 3.7, -2.0), 0.30, 0.4]]:
		_light(one[0] + Vector3(0, -0.12, 0), 3.4 * float(one[1]), Color(1.0, 0.86, 0.30, 0.8))
		_fly("firefly", Firefly.FLY_SHADER, one[0], one[1], Vector3(0.2, one[2], 0.0), one[1] * 9.0)


func _boat_race() -> void:
	var place := PresetStage.build(_stage, "riverbank")
	_stage.call("look", Vector3(2.6, 3.1, 4.6), Vector3(0.1, 1.15, -3.0), 40.0)
	for one: Array in [["bd_panjabi", Color("F4B63C"), Color("D9442F"), Vector3(0.45, 0.10, -1.35), 1.0], ["bd_salwar", Color("37A66B"), Color("F2C230"), Vector3(-1.5, 0.08, -3.9), 0.92]]:
		var hull: Node3D = VehicleModel.build(Node3D.new(), "dingi", one[1], one[2])
		hull.rotation.y = -PI * 0.5 + 0.30
		hull.scale = Vector3.ONE * 0.95 * one[4]
		hull.position = one[3]
		_stage.world.add_child(hull)
		var hero: Node3D = _stage.call("add_hero", one[3] + Vector3(-0.1, -0.16, 0.0), 0.75, ["Rowing"] as Array[String], 1.25 * float(one[4]), one[0])
		for found: Node in hull.find_children("*", "GeometryInstance3D", true, false) + hero.find_children("*", "GeometryInstance3D", true, false):
			(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in 3:
			place.call("ring", one[3] + Vector3(-1.3 + 0.9 * float(k), -0.06, 0.35), 1.0 + 0.2 * float(k), 3.0)
	_put("village", "race_flag", Vector3(1.6, 0.3, -5.4), 1.2)
	_put("village", "bunting", Vector3(-1.6, 0.0, -6.6), 1.0)


func _butterfly() -> void:
	PresetStage.build(_stage, "field")
	_stage.call("look", Vector3(0.0, 2.3, 5.4), Vector3(0.0, 1.5, -2.0), 40.0)
	for one: Array in [["village", "tall_flowers", Vector3(-1.1, 0.0, 1.6), 1.0, 0.3], ["village", "tall_flowers", Vector3(1.1, 0.0, 1.3), 1.05, 1.2], ["nature", "bush_hibiscus", Vector3(-1.4, 0.0, 0.3), 0.95, 0.5], ["nature", "bush_pink", Vector3(1.5, 0.0, 0.0), 1.0, 1.5],
		["nature", "flower_yellow", Vector3(0.1, 0.0, 1.9), 1.5, 0.0], ["nature", "flower_red", Vector3(-0.35, 0.0, 1.4), 1.5, 0.8], ["nature", "flower_pink", Vector3(0.5, 0.0, 1.6), 1.5, 1.8], ["nature", "flower_purple", Vector3(0.0, 0.0, 0.8), 1.6, 2.4]]:
		_put(one[0], one[1], one[2], one[3], one[4])
	_fly("butterfly", Butterfly.FLY_SHADER, Vector3(-0.50, 2.36, 1.6), 0.44, Vector3(0.25, 0.35, -0.30), 1.0, Color("FFB21A"))
	_fly("butterfly", Butterfly.FLY_SHADER, Vector3(0.56, 1.70, 1.7), 0.38, Vector3(0.25, -0.40, 0.28), 2.4, Color("4FB0FF"))
	_fly("butterfly", Butterfly.FLY_SHADER, Vector3(0.62, 2.72, 0.0), 0.32, Vector3(0.25, -0.2, 0.1), 0.2, Color("FF6FAE"))


func _trace() -> void:
	_stage.call("set_mood", "clear")
	_stage.env.fog_enabled = false
	_stage.env.glow_enabled = false
	_stage.env.ambient_light_color = Color(0.92, 0.84, 0.76)
	_stage.env.ambient_light_energy = 1.05
	_stage.sun.rotation_degrees = Vector3(-34.0, 28.0, 0.0)
	_stage.sun.light_color = Color("FFEBCB")
	_stage.sun.light_energy *= 0.60
	_stage.sun.shadow_enabled = false
	_put("village", "house_room", Vector3(1.4, 0.0, -1.6))
	_put("village", "letter_easel", Vector3(0.06, 0.02, -0.40), 1.26)
	_stage.call("add_hero", Vector3(-0.62, 0.0, 0.62), 1.12, ["Point"] as Array[String], 0.98, "bd_salwar")
	_stage.call("look", Vector3(0.0, 1.75, 5.2), Vector3(-0.04, 1.10, 0.0), 24.0)
	# The game's own letter in its own font: faint, and written over from the right as far as
	# the finger has come.
	var page := SubViewport.new()
	page.size = Vector2i(512, 512)
	page.transparent_bg = true
	page.disable_3d = true
	add_child(page)
	for part: Array in [[0.0, Color(1, 1, 1, 0.5)], [215.0, Color("FFD24A")]]:
		var cut := Control.new()
		cut.clip_contents = true
		cut.position = Vector2(part[0], 0)
		cut.size = Vector2(512.0 - float(part[0]), 512)
		page.add_child(cut)
		var letter := Label.new()
		letter.text = "ب"
		letter.add_theme_font_override("font", UITheme.font_arabic)
		letter.add_theme_font_size_override("font_size", 330)
		letter.add_theme_color_override("font_color", part[1])
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.position = Vector2(-float(part[0]), -130)
		letter.size = Vector2(512, 640)
		cut.add_child(letter)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_texture = page.get_texture()
	var sheet := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.55, 1.55)
	sheet.mesh = quad
	sheet.material_override = look
	sheet.position = Vector3(0.20, 1.17, -0.30)
	_stage.world.add_child(sheet)
