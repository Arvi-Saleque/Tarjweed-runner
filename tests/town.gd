extends Control
## Test only: pictures of the town of books (stage 2).
##   T_AREA=port|market|...  T_DONE=1,2 (levels done)  T_OUT=<file.png>  T_LEVEL=low|high  T_AT=<seconds>  T_TAP=<index of a number to tap first>

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level(OS.get_environment("T_LEVEL") if OS.has_environment("T_LEVEL") else "high")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 1, "")
	var page := Control.new()
	var what := OS.get_environment("T_AREA") if OS.has_environment("T_AREA") else "port"
	var isle: bool = not preload("res://scripts/learning/isles/isle_plan.gd").area(what).is_empty()
	page.set_script(load("res://scripts/learning/isles/isle_page.gd") if isle else load("res://scripts/learning/town/%s.gd" % (what if what in ["town_map", "town_arrival"] else "town_page")))
	if not what.begins_with("town_"):
		page.set("area", what)
	var done := {}
	for n in OS.get_environment("T_DONE").split(",", false):
		done[int(n)] = 3
	if what != "town_arrival":
		page.set("preview", done if not done.is_empty() else {0: 0})
	if isle:                               # (the island shows what is saved)
		for n: int in done:
			preload("res://scripts/learning/journey.gd").complete(preload("res://scripts/learning/curriculum.gd").STAGE3[n - 1], 3)
			for item: String in preload("res://scripts/learning/curriculum.gd").STAGE3[n - 1]["new"]:
				for k in 1 + hash(item) % 3:
					preload("res://scripts/learning/mastery.gd").record(item, "visual", true, false, "", true, "t%d" % k)
		for n: int in done:
			if n % 4 == 0:
				preload("res://scripts/learning/isles/isle_plan.gd").win_part(n / 4)
	add_child(page)
	await get_tree().create_timer(1.0).timeout
	if OS.has_environment("T_TAP"):
		page.call("choose", OS.get_environment("T_TAP")) if what == "town_map" else page.call("select", int(OS.get_environment("T_TAP")))
	if OS.has_environment("T_BOOK"):
		page.call("open_book")
		if OS.get_environment("T_BOOK") == "words":
			page.get_node("Book").set("spread", "words")
			page.get_node("Book").set("leaf_no", int(OS.get_environment("T_LEAF")))
			page.get_node("Book").call("show_spread")
	await get_tree().create_timer(float(OS.get_environment("T_AT")) if OS.has_environment("T_AT") else 1.5).timeout
	var vp := (page.get("_stage") as Object).get("viewport") as SubViewport
	print("DRAWS %d  TRIS %d  %s %s" % [vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), vp.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), what, OS.get_environment("T_LEVEL")])
	get_viewport().get_texture().get_image().save_png(OS.get_environment("T_OUT"))
	get_tree().quit()
