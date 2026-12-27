extends Control
## Test only: the yard of stage 1 from the game's own eye (YARD_OUT=<folder>, YARD_LEVEL=low|medium|high).

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level(OS.get_environment("YARD_LEVEL") if OS.has_environment("YARD_LEVEL") else "high")
	var stage := Stage3D.new()
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var yard := Yard.build(stage)
	var girl := stage.add_hero(Vector3(-1.5, 0.0, 5.2), 0.9, ["SquatPoint"] as Array[String], 1.0, "salwar", 1)
	stage.add_doel(Vector3(1.4, 0.0, 5.4), 3.0, 2.7)
	stage.add_village("sign_pole", Vector3(-1.5, 0, 2.2))
	stage.add_village("sign_pole", Vector3(1.9, 0, 2.2))
	stage.add_village("sign_plate", Vector3(-1.5, 1.16, 2.2))
	stage.add_village("sign_plate", Vector3(1.9, 1.16, 2.2))
	for i in 12:
		await get_tree().process_frame
	for shot: Array in [["view", yard.view[0], yard.view[1], yard.view[2]], ["low", Vector3(0.3, 1.25, 9.0), Vector3(0.0, 0.95, 0.0), 34.0]]:
		stage.look(shot[1], shot[2], shot[3])
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("YARD_OUT").path_join("yard_%s.png" % shot[0]))
	print("draws %d triangles %d %s" % [stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), girl != null])
	get_tree().quit()
