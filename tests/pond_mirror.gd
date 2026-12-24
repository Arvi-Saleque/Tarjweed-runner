extends Node
## Takes the picture the pond's water mirrors (assets/premium/fishing/T_PondMirror.png): the far
## bank and the sky, seen from under the water by the camera's mirror image. Run it again after
## a change of PondStage's PLACES or VIEW:
##   godot --rendering-method gl_compatibility --path . --resolution 1600x900 res://tests/pond_mirror.tscn

const PondStage = preload("res://scripts/learning/activities/pond_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	GraphicsSettings.set_level("high")
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	var canvas := SubViewport.new()
	canvas.size = Vector2i(roundi(1000.0 * PondStage.MIRROR_SHAPE), 1000)
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(canvas)
	stage.size = canvas.size
	canvas.add_child(stage)
	var pond := PondStage.build(stage)
	for part: String in ["Land", "Water", "Life"]:
		pond.get_node(part).visible = false
	for pad: Node3D in pond.get("lilies"):
		pad.visible = false
	var flip := func(p: Vector3) -> Vector3: return Vector3(p.x, 2.0 * PondStage.WATER_Y - p.y, p.z)
	stage.call("look", flip.call(PondStage.VIEW[0]), flip.call(PondStage.VIEW[1]), PondStage.VIEW[2])
	stage.env.fog_enabled = false
	for i in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var picture: Image = stage.viewport.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.resize(768, 320, Image.INTERPOLATE_LANCZOS)
	picture.flip_y()
	picture.save_png(ProjectSettings.globalize_path(PondStage.DIR + "T_PondMirror.png"))
	print("pond_mirror: done")
	get_tree().quit()
