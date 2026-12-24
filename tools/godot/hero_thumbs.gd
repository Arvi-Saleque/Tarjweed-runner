extends Node
## Takes the pictures for "আমার হিরো" of the game's own child models: every
## outfit in its own colour, and the two faces of the tabs.
##   godot --path . --rendering-method gl_compatibility res://tools/godot/hero_thumbs.tscn
## Run it again when an outfit's model changes. Writes T_HeroThumbs.png.

const Kit = preload("res://scripts/ui/kit/kit.gd")
const Pictures = preload("res://scripts/ui/hero_pictures.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	var level := GraphicsSettings.get_level()
	GraphicsSettings.set_level("high")
	var sheet := Image.create_empty(Pictures.SHEET.x, Pictures.SHEET.y, false, Image.FORMAT_RGBA8)
	for id: String in Pictures.PLACES:
		var place: Rect2i = Pictures.PLACES[id]
		var face := id.begins_with("face_")
		var view: Control = Kit.Portrait.new().setup(Vector2(place.size), false, true)
		view.stage.size = Vector2(place.size) * 2.0
		add_child(view)
		view.stage.env.ambient_light_energy = 0.66
		view.stage.sun.light_energy *= 0.72
		var hero: Node3D = view.hero(["Idle"] as Array[String], 0.0, id.trim_prefix("face_"))
		hero.call("set_face", "smile")
		if face:
			view.stage.call("look", Vector3(0.0, 1.42, 4.0), Vector3(0.0, 1.36, 0.0), 13.0)
		else:
			view.stage.call("look", Vector3(0.0, 1.10, 6.2), Vector3(0.0, 0.90, 0.0), 18.5)
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		var shot: Image = view.stage.viewport.get_texture().get_image()
		shot.convert(Image.FORMAT_RGBA8)
		_unmix(shot)
		shot.resize(place.size.x, place.size.y, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, place.size), place.position)
		view.queue_free()
	sheet.save_png(Pictures.FILE)
	print("hero_thumbs: ", sheet.get_size())
	GraphicsSettings.set_level(level)
	get_tree().quit()


## The picture's edges are already mixed with black: back to plain colours.
func _unmix(shot: Image) -> void:
	for y in shot.get_height():
		for x in shot.get_width():
			var c := shot.get_pixel(x, y)
			if c.a > 0.0 and c.a < 1.0:
				shot.set_pixel(x, y, Color(minf(1.0, c.r / c.a), minf(1.0, c.g / c.a), minf(1.0, c.b / c.a), c.a))
