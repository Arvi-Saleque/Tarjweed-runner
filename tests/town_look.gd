extends Control
## Pictures of the quarters of the town of books as the games see them: LOOK_AREAS=port,market LOOK_DIR=... (needs a window)
func _ready() -> void:
	if OS.has_environment("LOOK_OWN"):      # the child's own things, as the reward page shows them
		await _own()
		get_tree().quit()
		return
	var Stage3D: GDScript = load("res://scripts/learning/stage/stage3d.gd")
	for area: String in OS.get_environment("LOOK_AREAS").split(","):
		var stage: Control = Stage3D.new()
		stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(stage)
		stage.size = get_viewport().get_visible_rect().size
		var place: Node3D = load("res://scripts/learning/town/town_area.gd").new()
		if OS.has_environment("LOOK_BARE"):  # nobody in front, the garden alive: the little scenes of the album (2.24)
			place.set("garden", 3)
		if OS.has_environment("LOOK_FULL"):  # an island of stage 3 with everything mended
			place.set("state", {"bed": 1, "wheel": 1, "spokes": 1, "water": 1, "cable": 1, "bridge": 1, "gate": 1, "giant": 1, "tower": 1, "dial": 1, "toy": 1, "tight": 1, "mill": 1, "walk": 1, "lake": 1, "crystals": 1, "lantern": 1, "points": 4, "path": 1, "lift": 1, "car": 1, "compass": 1, "memories_all": 1, "key": 1, "steps": 1, "alive": 0 if OS.has_environment("LOOK_SHUT") else 1, "memories": [1, 2, 3, 4, 5, 6, 7]})
		place.call("setup", stage, area)
		if OS.has_environment("LOOK_BARE"):
			(place.get("hero") as Node3D).visible = false
			(place.get("doel") as Node3D).visible = false
		var views: Array = [] if area in ["coral", "bamboo", "falls", "cave", "gears", "clock", "sails", "mill", "glow", "crystal", "lantern", "cloud", "invent"] else [[Vector3(0.0, 4.9, 16.4), Vector3(0.0, 2.15, 0.0), 40.0], [Vector3(-0.6, 4.2, 14.0), Vector3(-1.6, 1.8, 0.0), 38.0], [Vector3(2.4, 3.8, 15.6), Vector3(4.2, 1.9, 2.6), 40.0]]
		if area == "coral":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(-0.6, 14.6, 23.6), Vector3(-0.6, 0.0, -0.9), 42.0], [Vector3(-6.4, 3.0, 23.0), Vector3(-5.0, 2.2, 0.0), 44.0], [Vector3(-3.0, 5.2, 17.0), Vector3(-6.6, 0.4, 7.4), 40.0],
				[Vector3(0.4, 2.2, -5.4), Vector3(-6.4, 1.2, 6.0), 46.0], [Vector3(-9.0, 2.8, 9.4), Vector3(-2.6, 1.6, 0.0), 42.0], [Vector3(6.0, 3.4, 12.0), Vector3(10.0, 1.0, 0.0), 42.0]]
		if area == "bamboo":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(-0.4, 15.4, 25.2), Vector3(-0.4, 0.6, -1.8), 42.5], [Vector3(-14.6, 3.2, 13.6), Vector3(-7.0, 2.4, 0.0), 44.0], [Vector3(2.6, 3.4, 9.6), Vector3(-3.6, 4.2, -4.0), 48.0],
				[Vector3(3.6, 7.6, 3.6), Vector3(-2.6, 5.4, -3.6), 44.0], [Vector3(2.2, 7.4, -0.8), Vector3(10.4, 1.2, -2.0), 50.0], [Vector3(5.6, 5.0, 5.4), Vector3(17.0, 2.8, -9.0), 46.0]]
		if area == "falls":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(-0.6, 16.4, 25.4), Vector3(-0.6, 1.2, -2.4), 43.0], [Vector3(-14.6, 3.4, 14.6), Vector3(-3.0, 1.4, 2.0), 46.0], [Vector3(-2.0, 4.4, 14.4), Vector3(-1.4, 0.6, 5.0), 44.0],
				[Vector3(-1.6, 4.0, 6.0), Vector3(-8.2, 2.6, -2.6), 46.0], [Vector3(4.4, 3.2, 8.8), Vector3(9.0, 1.8, -1.6), 46.0], [Vector3(5.0, 8.2, -1.2), Vector3(8.0, 5.8, -9.0), 48.0]]
		if area == "gears":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(0.6, 17.4, 26.6), Vector3(0.8, 1.6, -2.6), 43.0], [Vector3(-13.6, 3.4, 13.6), Vector3(-11.0, 2.6, 2.0), 46.0], [Vector3(-4.0, 3.4, 3.6), Vector3(-5.0, 2.2, -6.0), 48.0],
				[Vector3(9.8, 4.4, 8.0), Vector3(13.8, 2.6, -4.0), 48.0], [Vector3(4.4, 4.0, 4.6), Vector3(11.0, 5.4, -10.0), 50.0], [Vector3(-3.0, 4.0, 13.4), Vector3(1.6, 0.6, 3.0), 48.0]]
		if area == "clock":
			views = [[Vector3(0.0, 4.0, 9.4), Vector3(0.0, 3.0, -2.0), 48.0], [Vector3(-2.6, 3.0, 5.4), Vector3(0.4, 1.7, 0.4), 44.0], [Vector3(38.4, 2.8, 5.6), Vector3(41.0, 1.6, -2.0), 46.0]]
		if area == "sails":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(1.4, 16.2, 26.6), Vector3(1.4, 2.0, -3.0), 43.0], [Vector3(-13.4, 3.6, 13.0), Vector3(-9.0, 1.8, 3.0), 46.0], [Vector3(-4.4, 3.2, 7.4), Vector3(-4.6, 1.8, -1.0), 46.0],
				[Vector3(-5.6, 6.2, -1.6), Vector3(2.0, 4.2, -8.0), 50.0], [Vector3(9.6, 6.6, 3.4), Vector3(14.6, 7.6, -9.0), 50.0], [Vector3(3.0, 3.2, 10.6), Vector3(5.2, 1.6, -4.0), 48.0]]
		if area == "mill":
			views = [[Vector3(0.0, 3.4, 8.4), Vector3(0.0, 2.2, -1.6), 48.0], [Vector3(-0.8, 2.8, 4.4), Vector3(1.2, 1.7, -1.4), 46.0]]
		if area == "glow":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(0.6, 16.0, 26.4), Vector3(0.8, 1.4, -3.0), 43.0], [Vector3(-14.0, 3.6, 14.0), Vector3(-7.0, 1.8, 3.0), 46.0], [Vector3(2.6, 3.4, 11.4), Vector3(8.0, 1.8, 3.6), 48.0],
				[Vector3(0.4, 3.2, 3.6), Vector3(-5.6, 2.0, -5.6), 48.0], [Vector3(4.6, 6.4, 3.4), Vector3(9.8, 7.2, -9.4), 52.0], [Vector3(9.0, 9.4, 0.8), Vector3(10.0, 8.6, -9.0), 46.0]]
		if area == "crystal":
			views = [[Vector3(0.0, 3.0, 7.6), Vector3(0.0, 1.9, -4.0), 50.0], [Vector3(0.0, 5.4, 4.0), Vector3(0.0, 0.2, -5.6), 54.0], [Vector3(0.0, 2.6, -13.0), Vector3(0.0, 1.8, -22.0), 48.0]]
		if area == "lantern":
			views = [[Vector3(0.0, 3.4, 8.6), Vector3(0.0, 2.3, -2.0), 48.0], [Vector3(0.0, 5.2, 7.4), Vector3(0.0, 1.0, -0.4), 48.0], [Vector3(-1.4, 2.6, 3.4), Vector3(0.0, 1.9, -2.2), 44.0]]
		if area == "cloud":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(1.6, 15.4, 34.0), Vector3(1.6, 7.6, -4.0), 43.0], [Vector3(-14.6, 3.4, 14.0), Vector3(-6.0, 2.4, 2.0), 46.0], [Vector3(3.4, 4.0, 11.4), Vector3(5.0, 3.2, -1.0), 50.0],
				[Vector3(-1.0, 11.6, 4.4), Vector3(-3.4, 10.0, -6.0), 50.0], [Vector3(9.0, 16.4, -2.4), Vector3(14.6, 15.0, -13.6), 50.0], [Vector3(15.0, 16.2, -7.6), Vector3(15.0, 15.4, -14.0), 48.0]]
		if area == "invent":
			place.call("stand_at", 1)
			place.call("frame", stage.size)
			views = [[Vector3(0.0, 20.5, 32.5), Vector3(0.0, 1.0, -1.0), 41.0], [Vector3(-2.0, 4.0, 24.0), Vector3(-1.0, 3.0, 6.0), 48.0], [Vector3(-5.0, 3.4, 7.4), Vector3(-10.4, 2.0, -1.4), 48.0],
				[Vector3(5.0, 3.4, 7.4), Vector3(10.4, 2.0, -1.4), 48.0], [Vector3(0.0, 6.6, 4.4), Vector3(0.0, 1.9, -4.6), 48.0], [Vector3(-1.6, 3.6, -0.4), Vector3(0.0, 2.2, -4.4), 44.0]]
		var seen: Dictionary = (load("res://scripts/learning/town/town_area.gd").ISLES.get(area, load("res://scripts/learning/isles/coral_isle.gd")) as GDScript).get_script_constant_map().get("SEEN", {})
		if not seen.is_empty():               # (a region as its games and tales see it, and its map)
			place.call("frame", stage.size)
			views = [load("res://scripts/learning/town/town_area.gd").ISLES[area].EYE] + seen.values()
			for one: String in OS.get_environment("LOOK_AT").split(",", false):
				views = [seen[one]] if views.size() > 1 else views
		for i in views.size():
			stage.call("look", views[i][0], views[i][1], views[i][2])
			if views[i].size() > 5:
				place.get("hero").position = views[i][3]
				place.get("hero").rotation.y = views[i][4]
				place.get("doel").position = views[i][5]
			await get_tree().create_timer(0.7).timeout
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [OS.get_environment("LOOK_DIR"), area, i])
			print("DRAWS %s %d: %d" % [area, i, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		stage.queue_free()
		await get_tree().process_frame
	get_tree().quit()


func _own() -> void:
	var OwnThings: GDScript = load("res://scripts/learning/town/own_things.gd")
	for i in 4:
		SaveManager.set_setting("my_pot", {"tall": 0.25 * i, "wide": 0.8 - 0.2 * i, "neck": 0.7, "glaze": i, "pattern": i + 1, "medals": [["16_taa@initial", 1], ["17_zaa@medial", 4], ["16_taa@final", 0], ["17_zaa@initial", 3]]})
		var show := TextureRect.new()
		show.texture = OwnThings.picture(self, "c_s2_l08")
		show.position = Vector2(310 * i, 150)
		add_child(show)
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("LOOK_DIR") + "/own.png")
	# The same jar put down in "আমার গ্রাম" by the child.
	var stage: Control = (load("res://scripts/learning/stage/stage3d.gd") as GDScript).new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	stage.size = get_viewport().get_visible_rect().size
	var land: Node = (load("res://scripts/learning/village/village_world.gd") as GDScript).new()
	stage.add_child(land)
	land.call("setup", stage)
	land.call("set_time", "morning")
	var jar: Node3D = land.call("add_piece", "pot", 740.0, 400.0)
	stage.call("look", jar.position + Vector3(0.6, 2.4, 5.0), jar.position + Vector3(0, 0.7, 0), 38.0)
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("LOOK_DIR") + "/village.png")
	SaveManager.set_setting("my_sky", {"star": [230, 90], "star_big": [560, 100], "cloud": [390, 150], "moon": [760, 100], "firefly": [140, 300], "streak": [120, 60], "hills": [560, 304]})
	land.call("set_time", "own_night")
	stage.call("look", jar.position + Vector3(0.6, 2.4, 7.0), jar.position + Vector3(0, 2.6, 0), 42.0)
	var prize := TextureRect.new()
	prize.texture = OwnThings.picture(self, "c_s2_l14")
	add_child(prize)
	await get_tree().create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OS.get_environment("LOOK_DIR") + "/village_sky.png")
