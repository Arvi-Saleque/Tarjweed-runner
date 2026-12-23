extends Node
## Test only: every place of the learning games by itself, without a game, seen from near: left, middle and right.
##   SHOT_DIR=<folder> SHOT_TAG=<tag> SHOT_LEVEL=low|medium|high SHOT_ONLY=pond,yard,...  -> <tag>_tour_<place>.png (three pictures in one)

const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PLACES: Array[String] = ["pond", "treasure", "station", "fair", "market", "yard", "lane", "orchard", "valley", "riverbank", "sky", "maze", "night", "cave", "field"]
const VIEWS := [[Vector3(-3.0, 2.4, 4.6), Vector3(-10.0, 1.2, -7.0)], [Vector3(0.0, 2.6, 3.0), Vector3(0.0, 1.2, -11.0)], [Vector3(3.0, 2.4, 4.6), Vector3(10.0, 1.2, -7.0)]]


func _arg(name: String, fallback: String) -> String:
	var value := OS.get_environment(name)
	return fallback if value.is_empty() else value


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level(_arg("SHOT_LEVEL", "high"))
	GraphicsSettings.apply_rendering(get_tree().root)
	for kind in PLACES:
		if not _arg("SHOT_ONLY", "").is_empty() and not kind in _arg("SHOT_ONLY", "").split(","):
			continue
		var stage: Control = Stage3DScript.new()
		stage.size = Vector2(1920, 1080)
		get_tree().root.add_child(stage)
		match kind:
			"pond":
				load("res://scripts/learning/activities/pond_stage.gd").build(stage)
			"treasure":
				load("res://scripts/learning/activities/treasure_stage.gd").build(stage)
			_:
				StagePresets.build(stage, kind)
		var sheet := Image.create_empty(2400, 450, false, Image.FORMAT_RGB8)
		for k in 3:
			var down := Vector3(0.0, -6.0 if kind == "sky" else 0.0, 0.0)
			stage.call("look", VIEWS[k][0] + down, VIEWS[k][1] + down, 52.0)
			await get_tree().create_timer(0.7).timeout
			await RenderingServer.frame_post_draw
			var picture := get_viewport().get_texture().get_image()
			picture.convert(Image.FORMAT_RGB8)
			picture.resize(800, 450, Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(picture, Rect2i(0, 0, 800, 450), Vector2i(800 * k, 0))
		sheet.save_png("%s/%s_tour_%s.png" % [_arg("SHOT_DIR", "user://shots"), _arg("SHOT_TAG", "now"), kind])
		stage.queue_free()
		await get_tree().process_frame
	print("place_tour: done")
	get_tree().quit()
