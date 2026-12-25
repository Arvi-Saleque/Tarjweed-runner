extends Control
## Takes the 28 photographs of ছবির অ্যালবাম (LetterPictures): places of the village with the thing
## whose shape helps to remember the letter, all of the game's own models.
##   godot --path . --rendering-method gl_compatibility --resolution 1280x896 res://tools/godot/album_pictures.tscn
## Writes assets/premium/ui/album/A_<nn>.webp and T_NestThings.png (for দোয়েলের বাসা). ONLY=<n,n>: only those, to $TEMP/album.

const Pictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const PondStage = preload("res://scripts/learning/activities/pond_stage.gd")
const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## letter -> [place, light ("" as the place has it), eye, look, angle, things]
## thing: ["village" / "nature", model, place, size, turn]   ["fish", kind, place, size, turn (3)]
##   ["life", kind, clip, place, size, turn]   ["star" / "drop" / "fly", place, size]   ["doel", place, size, turn]
const SCENES := {
	1: ["field", "morning", Vector3(1.4, 1.5, 6.2), Vector3(0.5, 2.6, -4.0), 48.0, [["village", "flag_pole", Vector3(0.0, 0.0, 0.0), 1.5, 0.0], ["village", "kite_red", Vector3(2.4, 4.4, -2.0), 1.3, 0.4], ["nature", "rice_b", Vector3(-1.4, -0.1, 1.4), 1.0, 0.0], ["nature", "flower_yellow", Vector3(0.7, 0.0, 1.6), 1.4, 0.0]]],
	2: ["riverbank", "", Vector3(0.0, 2.3, 4.2), Vector3(0.0, 0.85, -2.6), 42.0, [["village", "nouka", Vector3(0.0, 0.10, -2.6), 0.62, 0.0], ["fish", "lal", Vector3(0.0, 0.34, 0.6), 0.55, Vector3(0.0, 0.0, 0.10)]]],
	3: ["riverbank", "evening", Vector3(-2.0, 2.0, 4.0), Vector3(-1.4, 1.75, -2.6), 44.0, [["village", "nouka", Vector3(-1.4, 0.10, -2.6), 0.62, PI], ["life", "egret", "fly", Vector3(-2.5, 2.2, -2.2), 1.2, 1.2], ["life", "egret", "fly", Vector3(-0.5, 2.6, -2.2), 1.2, 1.2]]],
	4: ["riverbank", "night", Vector3(1.0, 2.0, 4.2), Vector3(1.0, 1.55, -2.6), 44.0, [["village", "nouka", Vector3(1.0, 0.10, -2.6), 0.62, 0.0], ["star", Vector3(-0.2, 3.0, -2.2), 1.3], ["star", Vector3(1.0, 3.45, -2.2), 1.3], ["star", Vector3(2.2, 3.0, -2.2), 1.3]]],
	5: ["riverbank", "", Vector3(7.0, 1.7, 3.6), Vector3(7.4, 1.25, -2.0), 40.0, [["village", "big_hook", Vector3(7.6, 0.45, 0.6), 1.05, 0.0], ["fish", "rui", Vector3(7.25, 0.95, 0.75), 0.9, Vector3(0.0, 0.0, 0.5)]]],
	6: ["valley", "clear", Vector3(-0.6, 1.9, -1.4), Vector3(-0.2, 1.15, -8.0), 42.0, [["village", "big_hook", Vector3(0.10, 0.35, -4.6), 1.1, 0.0], ["nature", "lily", Vector3(1.5, 0.05, -6.0), 1.3, 0.4], ["nature", "lily", Vector3(-1.9, 0.05, -6.4), 1.2, 1.4]]],
	7: ["riverbank", "rain", Vector3(-5.0, 1.8, 3.4), Vector3(-4.8, 1.5, -3.0), 42.0, [["village", "big_hook", Vector3(-4.4, 0.30, 0.3), 1.05, 0.0], ["drop", Vector3(-5.05, 2.25, 0.3), 0.75]]],
	8: ["valley", "clear", Vector3(0.0, 4.6, 2.0), Vector3(0.0, 3.4, -16.0), 46.0, [["nature", "tea_hill", Vector3(2.0, -0.4, -30.0), 0.42, 0.4]]],
	9: ["valley", "evening", Vector3(3.0, 4.2, 1.0), Vector3(1.0, 4.0, -16.0), 46.0, [["nature", "forest_hill", Vector3(2.0, -1.2, -26.0), 0.62, 0.0], ["life", "egret", "fly", Vector3(1.6, 5.2, -6.0), 1.4, -1.2]]],
	10: ["yard", "", Vector3(-2.6, 2.2, 5.0), Vector3(0.0, 1.1, 0.0), 40.0, [["village", "slide", Vector3(0.0, 0.0, 0.0), 1.0, 0.5], ["nature", "flower_red", Vector3(-1.5, 0.0, 1.7), 1.4, 0.0], ["nature", "flower_yellow", Vector3(1.4, 0.0, 1.6), 1.4, 0.0]]],
	11: ["orchard", "", Vector3(2.4, 2.2, 5.4), Vector3(0.0, 1.55, 0.0), 42.0, [["village", "slide", Vector3(0.0, 0.0, 0.0), 1.0, -0.5], ["village", "play_ball", Vector3(0.2, 2.75, 0.0), 1.0, 0.4]]],
	12: ["riverbank", "", Vector3(3.0, 1.2, 0.6), Vector3(1.6, 0.75, -5.0), 46.0, [["village", "sail_boat", Vector3(1.0, 0.0, -3.4), 0.55, 0.6]]],
	13: ["riverbank", "rain", Vector3(-3.0, 1.4, 0.8), Vector3(-2.6, 1.2, -5.0), 46.0, [["drop", Vector3(-3.3, 1.75, -1.6), 0.70], ["drop", Vector3(-2.75, 2.10, -1.6), 0.70], ["drop", Vector3(-2.2, 1.75, -1.6), 0.70]]],
	14: ["valley", "clear", Vector3(0.6, 1.0, -4.6), Vector3(0.0, 0.42, -8.0), 38.0, [["life", "duck", "swim", Vector3(0.0, -0.42, -7.2), 2.1, 1.3], ["nature", "lily", Vector3(-1.3, 0.05, -7.4), 0.9, 0.4], ["nature", "lily", Vector3(1.4, 0.05, -8.6), 0.9, 2.4]]],
	15: ["riverbank", "", Vector3(4.4, 1.2, 0.4), Vector3(4.6, 0.75, -3.4), 40.0, [["life", "duck", "swim", Vector3(4.4, -0.38, -2.2), 2.0, -1.2], ["fly", Vector3(4.55, 1.35, -1.8), 0.62]]],
	16: ["riverbank", "", Vector3(-6.0, 2.4, 4.0), Vector3(-6.2, 1.35, -2.4), 42.0, [["village", "nouka", Vector3(-5.6, 0.10, -2.2), 0.56, 0.0], ["village", "bamboo_tall", Vector3(-6.9, 0.0, -1.2), 1.15, 0.0]]],
	17: ["riverbank", "evening", Vector3(8.0, 2.4, 4.0), Vector3(7.8, 1.45, -2.4), 42.0, [["village", "nouka", Vector3(8.3, 0.10, -2.2), 0.56, PI], ["village", "bamboo_tall", Vector3(7.0, 0.0, -1.2), 1.15, 0.0], ["life", "sparrow", "fly", Vector3(8.4, 2.35, -1.0), 2.2, 0.7]]],
	18: ["riverbank", "", Vector3(-1.4, 1.5, 4.0), Vector3(-1.5, 1.05, 0.0), 40.0, [["life", "egret", "idle", Vector3(-1.6, 0.0, 0.7), 1.7, 1.25], ["nature", "kash", Vector3(-3.0, 0.0, -0.6), 0.9, 0.0], ["nature", "kash", Vector3(0.0, 0.0, -0.8), 0.9, 1.0]]],
	19: ["night", "", Vector3(4.2, 1.5, 2.0), Vector3(4.4, 2.35, -6.0), 46.0, [["life", "egret", "idle", Vector3(3.5, 0.0, -1.2), 1.8, 1.25], ["nature", "kash", Vector3(2.4, 0.0, -2.2), 0.9, 0.0]]],
	20: ["yard", "", Vector3(0.3, 1.75, 2.6), Vector3(0.0, 1.02, 0.0), 36.0, [["village", "low_table", Vector3(0.0, -0.18, 0.0), 1.0, 0.0], ["village", "tea_cup", Vector3(0.0, 0.63, 0.06), 0.62, -0.3], ["drop", Vector3(0.0, 1.46, 0.06), 0.42]]],
	21: ["lane", "", Vector3(0.0, 1.7, -3.2), Vector3(0.0, 1.15, -6.4), 40.0, [["village", "low_table", Vector3(0.0, 0.0, -5.8), 1.0, 0.0], ["village", "tea_bowl", Vector3(0.0, 0.82, -5.6), 0.56, 0.2], ["drop", Vector3(-0.22, 1.62, -5.6), 0.40], ["drop", Vector3(0.22, 1.62, -5.6), 0.40]]],
	22: ["yard", "", Vector3(-1.8, 1.7, 4.0), Vector3(0.0, 0.85, 0.0), 36.0, [["village", "little_chair", Vector3(0.0, 0.0, 0.0), 1.05, 0.5], ["nature", "flower_pink", Vector3(1.2, 0.0, 0.3), 1.4, 0.0], ["nature", "flower_yellow", Vector3(-1.2, 0.0, 0.4), 1.4, 0.0]]],
	23: ["lane", "rain", Vector3(0.6, 1.5, 4.6), Vector3(0.2, 1.75, 0.0), 42.0, [["village", "hand_umbrella", Vector3(0.2, 0.35, 0.6), 1.0, 0.0], ["drop", Vector3(-1.6, 2.5, 0.4), 0.45], ["drop", Vector3(1.9, 2.2, 0.4), 0.45], ["drop", Vector3(-1.2, 1.2, 0.4), 0.40]]],
	24: ["valley", "clear", Vector3(-0.4, 1.3, -4.4), Vector3(0.0, 0.75, -8.0), 40.0, [["fish", "koi", Vector3(0.0, 0.80, -6.8), 0.95, Vector3(0.0, 0.0, 0.18)], ["nature", "lily", Vector3(-1.4, 0.05, -7.6), 1.0, 0.4], ["nature", "lily", Vector3(1.6, 0.05, -8.0), 1.0, 1.4]]],
	25: ["orchard", "", Vector3(-0.2, 1.5, 2.8), Vector3(0.0, 0.52, 0.0), 38.0, [["village", "marble_bowl", Vector3(0.0, 0.0, 0.0), 0.85, 0.0], ["nature", "flower_red", Vector3(-1.3, 0.0, -0.4), 1.3, 0.0], ["nature", "flower_purple", Vector3(1.3, 0.0, -0.5), 1.3, 0.0]]],
	26: ["orchard", "morning", Vector3(-0.3, 1.0, 2.7), Vector3(0.0, 0.52, 0.0), 38.0, [["village", "snail", Vector3(0.0, 0.0, 0.0), 0.85, 0.15], ["nature", "fern", Vector3(-1.6, 0.0, -1.0), 0.8, 0.0], ["nature", "flower_yellow", Vector3(1.4, 0.0, -0.4), 1.3, 0.0]]],
	27: ["lane", "", Vector3(-7.4, 1.75, -1.4), Vector3(-7.4, 1.08, -5.6), 38.0, [["village", "low_table", Vector3(-7.4, 0.0, -3.9), 1.0, 0.0], ["village", "sweet_plate", Vector3(-7.4, 0.82, -3.7), 0.56, 0.0]]],
	28: ["yard", "", Vector3(-0.6, 1.15, 3.2), Vector3(0.0, 0.62, 0.0), 38.0, [["life", "duck", "idle", Vector3(0.0, 0.16, -0.25), 1.7, 1.25], ["village", "two_eggs", Vector3(0.0, 0.0, 0.72), 0.70, 0.0], ["village", "great_nest_2", Vector3(0.0, 0.0, -0.25), 0.62, 0.0]]],
}

var _stage: Control


func _ready() -> void:
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	var only := OS.get_environment("ONLY").split(",", false)
	var dir := OS.get_environment("TEMP") + "/album/" if not only.is_empty() else ProjectSettings.globalize_path(Pictures.DIR)
	DirAccess.make_dir_recursive_absolute(dir)
	for n: int in SCENES:
		if not only.is_empty() and not only.has(str(n)):
			continue
		await _take(n, dir + "A_%02d.webp" % n)
	if only.is_empty() or only.has("0"):
		await _things(dir)
	GraphicsSettings.set_level(level)
	print("album: done")
	get_tree().quit()


func _take(n: int, file: String) -> void:
	var one: Array = SCENES[n]
	_stage = Stage3D.new()
	_stage.set("stretch_shrink", 1)
	_stage.size = Vector2(Pictures.PICTURE) * 2.0
	add_child(_stage)
	var place := PresetStage.build(_stage, one[0])
	if not str(one[1]).is_empty():
		_stage.call("set_mood", one[1])
	# (At night no white clouds; the moon out from behind the trees.)
	if _stage.get("mood") == "night":
		for drifter: Array in _stage.get("_drifters"):
			(drifter[0] as Node3D).visible = false
		for node: Node in place.get_children():
			if node is MeshInstance3D and (node as MeshInstance3D).mesh is QuadMesh and (node as Node3D).position.y > 6.0:
				(node as Node3D).position = Vector3(11.6, 19.6, -40.0)
				(node as Node3D).scale = Vector3.ONE * 1.3
	var life: Node3D = Animals.new()
	life.set("painted_shadows", true)
	_stage.world.add_child(life)
	for thing: Array in one[5]:
		match str(thing[0]):
			"village", "nature":
				(_stage.call("add_" + str(thing[0]), thing[1], thing[2], thing[3], thing[4]) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				if (thing[2] as Vector3).y < 0.02:
					place.call("shade", _stage.world.get_child(_stage.world.get_child_count() - 1), 1.4)
			"fish":
				_fish(thing[1], thing[2], thing[3], thing[4])
			"star":
				_mesh(PlaceStage.model("star", "res://assets/premium/places/"), _paint(Color("FFD54A"), 0.9), thing[1], thing[2])
			"drop":
				_stage.call("add_village", "water_drop", thing[1], thing[2])
			"fly":
				_mesh(PlaceStage.model("dragonfly", "res://assets/premium/fishing/"), PlaceStage.made(PlaceStage.WING_SHADER), thing[1], thing[2]).rotation = Vector3(0.5, 0.6, 0.0)
			"life":
				life.call("add", thing[1], thing[3], "stay", {"size": thing[4], "yaw": thing[5], "clips": [thing[2]], "first": thing[2]})
	life.call("ready_up")
	_stage.call("look", one[2], one[3], one[4])
	await get_tree().create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	var shot: Image = _stage.viewport.get_texture().get_image()
	shot.convert(Image.FORMAT_RGB8)
	shot.resize(Pictures.PICTURE.x, Pictures.PICTURE.y, Image.INTERPOLATE_LANCZOS)
	shot.save_webp(file, true, 0.92)
	_stage.queue_free()
	await get_tree().process_frame


func _mesh(mesh: Mesh, look: Material, at: Vector3, s: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = look
	node.position = at
	node.scale = Vector3.ONE * s
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stage.world.add_child(node)
	return node


func _paint(color: Color, light: float) -> StandardMaterial3D:
	var look := StandardMaterial3D.new()
	look.albedo_color = color
	look.roughness = 0.2
	look.emission_enabled = true
	look.emission = color
	look.emission_energy_multiplier = light
	return look


func _fish(kind: String, at: Vector3, s: float, turn: Vector3) -> void:
	var look := PlaceStage.made(PondStage.FISH_SHADER)
	look.set_shader_parameter("surface", -50.0)
	look.set_shader_parameter("detail", load("res://assets/premium/nature/T_Ground.png"))
	look.set_shader_parameter("scales", 1.0)
	var node := _mesh(PlaceStage.model(kind, PondStage.DIR), look, at, PondStage.LONG * s)
	node.rotation = Vector3(turn.x, PI * 0.5 + turn.y, 0.0)
	node.rotate_z(turn.z)


## The things for Doel's nest on the tray of her page: one sheet, no background.
func _things(dir: String) -> void:
	var sheet := Image.create_empty(DoelNest.ICON * DoelNest.KINDS.size(), DoelNest.ICON, false, Image.FORMAT_RGBA8)
	for i in DoelNest.KINDS.size():
		_stage = Stage3D.new()
		_stage.set("stretch_shrink", 1)
		_stage.size = Vector2.ONE * DoelNest.ICON * 2.0
		add_child(_stage)
		_stage.viewport.transparent_bg = true
		_stage.env.background_mode = Environment.BG_CLEAR_COLOR
		_stage.env.glow_enabled = false
		_stage.env.fog_enabled = false
		_stage.env.ambient_light_color = Color(0.95, 0.93, 0.90)
		_stage.env.ambient_light_energy = 0.9
		var node: MeshInstance3D = _stage.call("add_village", DoelNest.MODELS[DoelNest.KINDS[i]], Vector3.ZERO, 1.0, 0.45)
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var box := node.get_aabb()
		_stage.call("look", box.get_center() + Vector3(0.0, 1.5, 1.7).normalized() * maxf(box.get_longest_axis_size(), 0.45) * 2.9, box.get_center(), 26.0)
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = _stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		for y in shot.get_height():
			for x in shot.get_width():   # (what is half there was mixed with nothing)
				var c := shot.get_pixel(x, y)
				if c.a > 0.0 and c.a < 1.0:
					shot.set_pixel(x, y, Color(minf(1.0, c.r / c.a), minf(1.0, c.g / c.a), minf(1.0, c.b / c.a), c.a))
		shot.resize(DoelNest.ICON, DoelNest.ICON, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(0, 0, DoelNest.ICON, DoelNest.ICON), Vector2i(DoelNest.ICON * i, 0))
		_stage.queue_free()
		await get_tree().process_frame
	sheet.save_png(dir + "T_NestThings.png")
