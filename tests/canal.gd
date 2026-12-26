extends Control
## Test only: the canal of levels 1.5 and 1.6 from the game's own eye.
##   CANAL_OUT=<folder> [CANAL_LEVEL=low|high] [CANAL_DUSK=0..1]
##   CANAL_MIRROR=1 takes the picture its water mirrors (assets/premium/canal/T_CanalMirror.png); run it
##   again after a change of CANAL_PLACES or CANAL_VIEW (as tests/pond_mirror.tscn does for the pond).

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level(OS.get_environment("CANAL_LEVEL") if OS.has_environment("CANAL_LEVEL") else "high")
	var stage := Stage3D.new()
	if OS.has_environment("CANAL_MIRROR"):
		await _mirror(stage)
		get_tree().quit()
		return
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var canal := Canal.build(stage)
	if OS.has_environment("CANAL_DUSK"):
		canal.dusk(float(OS.get_environment("CANAL_DUSK")))
	stage.add_hero(Vector3(-3.3, 0.2, 4.6), 0.9, ["Squat"] as Array[String], 1.35, "salwar", 1)
	stage.add_doel(canal.doel_home, canal.doel_size, canal.doel_turn)
	var boat := preload("res://scripts/learning/stage/row_boat.gd").build(stage, canal, Vector3(-0.6, 0.0, 0.2), -PI * 0.5 + 0.3)
	canal.boat.visible = false
	boat.row(5.0)
	for k in 2:
		boat.load_up(canal.put("bamboo_bundle", Vector3(1.0, 0.2, 3.0), 1.0, 0.0, canal))
	canal.life.add("boatman", Vector3(2.0, 0.2, 4.0), "stay", {"face": 20, "size": 1.1, "clips": ["talk", "wave", "sit_talk", "give"]})
	canal.life.ready_up()
	for i in 90:
		await get_tree().process_frame
	for shot: Array in [["view", canal.view[0], canal.view[1], canal.view[2]], ["far", Vector3(2.0, 2.6, 4.0), Vector3(5.0, 0.8, -8.0), 38.0], ["top", Vector3(0.0, 6.4, 3.6), Vector3(0.0, 0.0, -1.4), 42.0], ["boat", Vector3(1.6, 1.7, 3.6), Vector3(-0.5, 0.6, 0.2), 36.0], ["back", Vector3(-3.6, 2.0, 1.0), Vector3(1.0, 0.7, -0.4), 40.0], ["jetty", Vector3(1.4, 2.2, 8.4), Vector3(4.2, 0.6, 0.0), 40.0]]:
		stage.look(shot[1], shot[2], shot[3])
		canal._still(1.0 if shot[0] == "view" else 0.0)
		for i in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("CANAL_OUT").path_join("canal_%s.png" % shot[0]))
	print("draws %d triangles %d" % [stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)])
	get_tree().quit()


func _mirror(stage: Control) -> void:
	var canvas := SubViewport.new()
	canvas.size = Vector2i(roundi(1000.0 * Canal.MIRROR_SHAPE), 1000)
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(canvas)
	stage.size = canvas.size
	canvas.add_child(stage)
	var canal := Canal.build(stage)
	for part: String in ["Land", "Water", "Life", "Track"]:
		canal.get_node(part).visible = false
	for pad: Node3D in canal.lilies:
		pad.visible = false
	canal.boat.visible = false
	var flip := func(p: Vector3) -> Vector3: return Vector3(p.x, 2.0 * Canal.WATER_Y - p.y, p.z)
	stage.look(flip.call(Canal.CANAL_VIEW[0]), flip.call(Canal.CANAL_VIEW[1]), Canal.CANAL_VIEW[2])
	stage.env.fog_enabled = false
	for i in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var picture: Image = stage.viewport.get_texture().get_image()
	picture.convert(Image.FORMAT_RGB8)
	picture.resize(768, 320, Image.INTERPOLATE_LANCZOS)
	picture.flip_y()
	picture.save_png(ProjectSettings.globalize_path(Canal.CANAL + "T_CanalMirror.png"))
	print("canal_mirror: done")
