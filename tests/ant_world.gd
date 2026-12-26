extends Control
## Test only: the ant's world in pictures, or as a short film.
##   ANT_OUT=<folder>   pictures from every side, and ant_world.txt with the cost
##   ANT_WANT=film      with --write-movie x.avi --fixed-fps 30: about 24 seconds, then it stops
##   ANT_LEVEL=low|medium|high

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const VIEWS := {"front": [Vector3(-0.3, 1.9, 7.6), Vector3(0.2, 1.75, -2.0), 38.0], "friend": [Vector3(-0.8, 0.95, 4.5), Vector3(-0.9, 0.95, 0.0), 36.0],
	"row": [Vector3(-4.6, 1.15, 2.6), Vector3(0.6, 0.9, -1.6), 44.0], "house": [Vector3(2.2, 1.35, 1.3), Vector3(5.4, 0.95, -3.2), 42.0], "high": [Vector3(0.0, 8.5, 11.0), Vector3(0.0, 0.4, -3.0), 42.0]}
## The film: [second, eye, looks at, angle].
const FILM := [[0.0, Vector3(1.0, 9.0, 9.0), Vector3(0.2, 0.0, -1.0), 44.0], [3.0, Vector3(0.8, 7.0, 8.8), Vector3(0.0, 0.2, -1.0), 42.0], [7.5, Vector3(-0.7, 0.95, 4.8), Vector3(-0.8, 0.95, 0.0), 36.0], [11.5, Vector3(-0.6, 0.95, 4.6), Vector3(-0.8, 0.98, 0.0), 36.0],
	[16.0, Vector3(-3.9, 1.2, 2.7), Vector3(0.8, 0.9, -1.6), 43.0], [21.0, Vector3(1.9, 1.5, 1.9), Vector3(5.2, 1.0, -3.2), 42.0], [24.0, Vector3(2.2, 1.4, 1.4), Vector3(5.4, 1.0, -3.2), 40.0]]

var stage: Control
var ants: Node3D
var t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level(OS.get_environment("ANT_LEVEL") if OS.has_environment("ANT_LEVEL") else "high")
	stage = Stage3D.new()
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ants = AntWorld.new()
	stage.world.add_child(ants)
	ants.fill(stage)
	if OS.get_environment("ANT_WANT") != "film":
		_pictures()
	else:
		_aim_film()


func _process(delta: float) -> void:
	if OS.get_environment("ANT_WANT") != "film":
		return
	t += delta
	_aim_film()
	if t > 8.6 and t < 8.7:
		ants.animals.play(ants.friend, "cheer")
	if t > 10.4 and t < 10.5:
		ants.animals.play(ants.friend, "hold")
	if t > float(FILM[-1][0]):
		get_tree().quit()


func _aim_film() -> void:
	var i := 0
	while i < FILM.size() - 2 and t > float(FILM[i + 1][0]):
		i += 1
	var a: Array = FILM[i]
	var b: Array = FILM[i + 1]
	var f := smoothstep(0.0, 1.0, clampf((t - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0))
	stage.look((a[1] as Vector3).lerp(b[1], f), (a[2] as Vector3).lerp(b[2], f), lerpf(a[3], b[3], f))


func _pictures() -> void:
	var folder := OS.get_environment("ANT_OUT")
	var lines: Array[String] = []
	for i in 20:
		ants.animals._step(0.05)
	for view: String in VIEWS:
		var v: Array = VIEWS[view]
		stage.look(v[0], v[1], v[2])
		for i in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		lines.append("%s draws %d triangles %d" % [view, stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), stage.viewport.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME)])
		if folder != "":
			get_viewport().get_texture().get_image().save_png(folder.path_join("ant_%s.png" % view))
	print("\n".join(lines))
	get_tree().quit()
