extends Control
## The little houses, trees and tents that stand on the painted village map of level 1.10, seen from a slant,
## without a ground: MAP_OUT=<file.png>. tools/village_map.py paints the paper under them.
##   godot --rendering-method gl_compatibility --path . --resolution 1280x900 res://tools/godot/map_things.tscn

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
## [set, model, x and y on the picture, size, turn]
const THINGS := [
	["village", "fair_tent", 640, 122, 0.36, 0.0], ["village", "fair_tent", 505, 150, 0.26, 0.4], ["village", "fair_tent", 778, 152, 0.27, -0.4],
	["nature", "mango", 160, 210, 0.36, 0.4], ["nature", "mango", 385, 215, 0.34, 1.9], ["nature", "mango", 900, 205, 0.36, 2.4], ["nature", "mango", 1115, 215, 0.36, 0.9],
	["nature", "mango", 120, 470, 0.36, 1.2], ["nature", "mango", 1165, 470, 0.36, 3.0], ["nature", "mango", 505, 455, 0.30, 0.2], ["nature", "mango", 790, 455, 0.30, 1.7],
	["nature", "mango", 180, 655, 0.33, 2.7], ["nature", "mango", 1100, 655, 0.33, 0.6], ["nature", "coconut", 395, 712, 0.28, 0.3], ["nature", "coconut_b", 885, 712, 0.28, 1.3],
	["village", "house_mud_a", 235, 330, 0.24, 0.3], ["village", "house_tin_a", 1045, 332, 0.24, -0.3], ["village", "house_mud_b", 235, 562, 0.24, 0.3], ["village", "flower_bed", 1040, 560, 0.36, 0.2],
	["nature", "bush_pink", 1000, 590, 0.36, 0.2], ["nature", "bush_hibiscus", 1085, 592, 0.34, 1.2], ["nature", "bush_pink", 540, 560, 0.28, 0.2], ["nature", "bush_hibiscus", 745, 565, 0.28, 1.2], ["nature", "bush_pink", 575, 300, 0.26, 2.0], ["nature", "bush", 712, 300, 0.26, 0.4],
	["nature", "lotus", 330, 800, 0.0, 0.0], ["nature", "lily", 300, 812, 0.42, 0.0], ["nature", "lily", 985, 806, 0.42, 1.0], ["nature", "reed", 430, 760, 0.34, 0.3], ["nature", "reed", 870, 756, 0.34, 1.3],
]
const TILT := 0.87


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var stage := Stage3D.new()
	add_child(stage)
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.set_mood("morning")
	stage.env.background_mode = Environment.BG_CLEAR_COLOR
	stage.env.fog_enabled = false
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.viewport.transparent_bg = true
	stage.sun.shadow_enabled = false
	stage.sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	stage.camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	stage.camera.size = 9.0
	stage.camera.position = Vector3(0.0, 20.0 * sin(TILT), 20.0 * cos(TILT))
	stage.camera.look_at(Vector3.ZERO)
	for one: Array in THINGS:
		if one[4] <= 0.0:
			continue
		var at := Vector3((one[2] - 640.0) / 100.0, 0.0, (one[3] - 450.0) / 100.0 / sin(TILT))
		var node := stage.call("add_village" if one[0] == "village" else "add_nature", one[1], at, one[4], one[5]) as Node3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var span := Node3D.new()
	span.position = Vector3(0.0, 0.0, (775.0 - 450.0) / 100.0 / sin(TILT))
	span.scale = Vector3.ONE * 0.20
	stage.world.add_child(span)
	var place := Garden.new()
	place.set("stage", stage)
	stage.world.add_child(place)
	BridgeSpan.build(place, span)
	for i in 20:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	stage.viewport.get_texture().get_image().save_png(OS.get_environment("MAP_OUT"))
	print("map things painted")
	get_tree().quit()
