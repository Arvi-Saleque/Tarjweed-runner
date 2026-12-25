extends Control
## Takes the six pictures for the shelf of গল্পের বই (ShelfPage) of the stories' own places.
##   godot --path . --rendering-method gl_compatibility --resolution 1120x680 res://tools/godot/story_thumbs.tscn

const StoryStage = preload("res://scripts/story/story_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const ONE := Vector2i(560, 340)
const KINDS: Array[String] = ["letters_home", "ghat", "tea", "forest", "fair", "beach"]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	var sheet := Image.create_empty(ONE.x * 2, ONE.y * 3, false, Image.FORMAT_RGB8)
	for i in KINDS.size():
		var place := StoryStage.new().setup(KINDS[i], i + 1)
		place.low_part = 0.03
		add_child(place)
		await get_tree().create_timer(1.6).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = place.stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.resize(ONE.x, ONE.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, ONE), Vector2i(i % 2, i / 2) * ONE)
		place.queue_free()
		await get_tree().process_frame
	sheet.save_webp(ProjectSettings.globalize_path("res://assets/premium/ui/album/T_Stories.webp"), true, 0.92)
	GraphicsSettings.set_level(level)
	print("stories: done")
	get_tree().quit()
