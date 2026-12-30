extends Node
## Batch 08.7: pictures and checks of "শেখার জগৎ".   WL_DONE=22,24,32 (levels done of each stage)  WL_PICK=0..6  WL_LEVEL=low|medium|high  WL_LANG=bn|en  WL_OUT=<file.jpg>  WL_BOX=2400x1080
## godot --path . --resolution 1600x900 res://tests/worlds_look.tscn

const Past = preload("res://tests/learn_past.gd")
const WorldSelect = preload("res://scripts/ui/world_select.gd")
const Journey = preload("res://scripts/learning/journey.gd")


func _ready() -> void:
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	preload("res://scripts/settings/graphics_settings.gd").set_level(OS.get_environment("WL_LEVEL") if OS.has_environment("WL_LEVEL") else "medium")
	Past.fresh()
	var done := OS.get_environment("WL_DONE").split(",", false)
	if done.size() == 3:
		Past.give([int(done[0]), int(done[1]), int(done[2])], 1.0, [1])
	if OS.has_environment("WL_LANG"):
		SaveManager.set_setting("language", OS.get_environment("WL_LANG"))
		preload("res://scripts/i18n/lang.gd").use(OS.get_environment("WL_LANG"))
	var page := WorldSelect.new()
	add_child(page)
	await get_tree().create_timer(1.0).timeout
	if OS.has_environment("WL_PICK"):
		page.call("_choose", int(OS.get_environment("WL_PICK")))
	await get_tree().create_timer(2.2).timeout
	var vp := (page.get("_stage") as Object).get("viewport") as SubViewport
	print("DRAWS %d TRIS %d worlds %s" % [vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), page.get("_worlds")])
	if OS.has_environment("WL_OUT"):
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("WL_OUT"), 0.9)
	get_tree().quit()
