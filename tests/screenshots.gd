extends Node
## Screenshots for pull requests (not part of the game; left out of every
## export). Opens the kid screens and two short letter runs (a storm, then
## rain), takes a picture of each and prints it into the log as base64
## between "SHOT <name> BEGIN" and "SHOT <name> END" lines, so a reviewer
## can see the screens without a phone. Needs a display (CI uses xvfb).
## Run: godot --rendering-method gl_compatibility --path . res://tests/screenshots.tscn
## With SHOTS_ONLY=menus set, only the home, map, level cards and play
## corner are taken (a quick look while working on the menus).
## With SHOTS_ONLY=run set, only a sunny village run, its pause card and the
## end-of-run card are taken (a quick look while working on the 3D look).

const SHOT_SIZE := Vector2i(960, 540)
const CHUNK: int = 8000

var _count: int = 0


func _ready() -> void:
	# Stay alive while the game scene is swapped in and out.
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	# A stand-in current scene, so change_scene_to_file frees that, not us.
	var stand_in := Node.new()
	stand_in.name = "StandIn"
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_run.call_deferred()


func _run() -> void:
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	var PlayDifficulty: Script = load("res://scripts/settings/play_difficulty.gd")
	await _frames(10)

	if OS.get_environment("SHOTS_ONLY") == "adventure":
		# Each entry is mode:place:vehicle, e.g. car:marine_drive:jeep.
		var AdventureModeScript: Script = load("res://scripts/adventure/adventure_mode.gd")
		var CatalogScript: Script = load("res://scripts/adventure/vehicle_catalog.gd")
		var list: String = OS.get_environment("SHOTS_MODES")
		if list.is_empty():
			list = "car:marine_drive:jeep,boat:guava_canal:dingi,boat:haor:sail,bike:tea_garden:bicycle"
		SaveManager.set_setting("weather_choice", "sun")
		for entry: String in list.split(","):
			var parts: PackedStringArray = entry.split(":")
			AdventureModeScript.set("override_mode", parts[0])
			AdventureModeScript.set("override_place", parts[1] if parts.size() > 1 else "")
			CatalogScript.set("override_vehicle", parts[2] if parts.size() > 2 else "")
			await _run_adventure(entry.replace(":", "_"))
		AdventureModeScript.set("override_mode", "")
		AdventureModeScript.set("override_place", "")
		CatalogScript.set("override_vehicle", "")
		print("screenshots: %d pictures" % _count)
		get_tree().quit(0)
		return

	if OS.get_environment("SHOTS_ONLY") == "run":
		HeroProfile.call("save_profile", "bd_panjabi", 0, "")
		SaveManager.set_setting("weather_choice", "sun")
		await _run_game("sun")
		HeroProfile.call("save_profile", "bd_salwar", 1, "")
		SaveManager.set_setting("weather_choice", "rain")
		await _run_game("girl_rain")
		print("screenshots: %d pictures" % _count)
		get_tree().quit(0)
		return

	if OS.get_environment("SHOTS_ONLY") == "garage":
		# The home screen with each travel mode chosen, and the garage tabs.
		for mode in ["car", "boat", "bike", "runner"]:
			SaveManager.set_setting("adventure_mode", mode)
			await _screen("home_mode_%s" % mode, "res://scripts/ui/home_hub.gd", {}, 60)
		for mode in ["car", "bike", "boat"]:
			await _screen("garage_%s" % mode, "res://scripts/ui/garage_screen.gd", {"start_mode": mode}, 50)
		SaveManager.set_setting("adventure_mode", "runner")
		print("screenshots: %d pictures" % _count)
		get_tree().quit(0)
		return

	PlayDifficulty.call("set_id", "medium")
	await _screen("home_medium", "res://scripts/ui/home_hub.gd", {}, 40)
	PlayDifficulty.call("set_id", "hard")
	await _screen("home_hard", "res://scripts/ui/home_hub.gd", {}, 40)
	await _screen("world_map", "res://scripts/ui/world_map.gd", {}, 40)
	await _screen("stage_sheet", "res://scripts/ui/stage_sheet.gd", {"stage": 1, "level": 2}, 30)
	await _screen("stage_sheet_review", "res://scripts/ui/stage_sheet.gd", {"stage": 5, "level": 1, "icon_kind": "fair", "stage_color": Color("D9577A")}, 30)
	await _screen("stage_sheet_forms", "res://scripts/ui/stage_sheet.gd", {"stage": 6, "level": 1, "icon_kind": "beach", "stage_color": Color("2BA7C9")}, 30)
	if OS.get_environment("SHOTS_ONLY") == "menus":
		await _screen("play_corner", "res://scripts/ui/mini_games/play_corner.gd", {}, 30)
		print("screenshots: %d pictures" % _count)
		get_tree().quit(0)
		return
	await _screen("my_bag", "res://scripts/ui/my_bag.gd", {}, 30)
	await _screen("parent_gate", "res://scripts/ui/parent_gate.gd", {}, 20)
	var corner := Control.new()
	corner.set_script(load("res://scripts/ui/grown_up_corner.gd"))
	get_tree().root.add_child(corner)
	await _frames(5)
	for child in corner.get_children():
		if child.has_signal("passed") or child.has_signal("cancelled"):
			child.queue_free()
	if corner.has_method("_build"):
		corner.call("_build")
	await _frames(25)
	await _shot("grown_up_corner")
	corner.queue_free()
	await _screen("play_corner", "res://scripts/ui/mini_games/play_corner.gd", {}, 30)
	await _screen("firefly_catch", "res://scripts/ui/mini_games/firefly_catch.gd", {}, 70)
	await _screen("butterfly_catch", "res://scripts/ui/mini_games/butterfly_catch.gd", {}, 110)
	var settings := Control.new()
	settings.set_script(load("res://scripts/ui/settings.gd"))
	get_tree().root.add_child(settings)
	await _frames(10)
	settings.call("_show_tab", 1)
	await _frames(15)
	await _shot("settings_pictures")
	settings.queue_free()
	await _frames(3)

	# Pohela Boishakh and Bijoy Dibosh (the grown-ups' "show me" setting):
	# the map, two story pages and the hero maker with every gift colour.
	# A sunny Bijoy Dibosh run with the flags on the road comes after the
	# other runs.
	var Festival: Script = load("res://scripts/family/festival.gd")
	for gift in ["eid_gold", "eid_emerald", "boishakh_red", "bijoy_flag"]:
		Festival.call("give_gift", gift)
	for kind in ["boishakh", "bijoy"]:
		SaveManager.set_setting("festival_override", kind)
		Festival.call("mark_story_seen", kind)   # the map without the story on top
		await _screen("home_%s" % kind, "res://scripts/ui/home_hub.gd", {}, 40)
	await _screen("story_boishakh_mela", "res://scripts/ui/story_scene.gd", {"pages": Festival.call("get_pages", "boishakh").slice(1, 2)}, 30)
	await _screen("story_bijoy_flag", "res://scripts/ui/story_scene.gd", {"pages": Festival.call("get_pages", "bijoy").slice(1, 2)}, 30)
	await _screen("hero_maker_gift_colours", "res://scripts/ui/hero_creator.gd", {}, 30)
	SaveManager.set_setting("festival_override", "auto")

	# Two short letter runs: a storm, then rain (loaded the way the game
	# loads a level, with change_scene_to_file).
	for weather in ["storm", "rain"]:
		SaveManager.set_setting("weather_choice", weather)
		await _run_game(weather)
	SaveManager.set_setting("festival_override", "bijoy")
	SaveManager.set_setting("weather_choice", "sun")
	await _run_game("bijoy")
	SaveManager.set_setting("festival_override", "auto")

	print("screenshots: %d pictures" % _count)
	get_tree().quit(0)


func _run_game(weather: String) -> void:
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 2
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _frames(3)
	var game: Node = get_tree().current_scene
	await _seconds(1.5)
	_skip_cards()
	await _seconds(1.2)
	_skip_cards()
	await _shot("run_%s_start" % weather)
	await _seconds(4.0)
	_skip_cards()
	await _shot("run_%s_path" % weather)
	await _seconds(5.0)
	await _shot("run_%s_later" % weather)
	# The level-end screen.
	var hud := _find_listen_hud(game)
	if hud and hud.has_method("_show_level_panel") and weather == "rain":
		hud.call("_show_level_panel", 2, 3, false)
		await _seconds(1.5)
		await _shot("level_done")
	if weather == "sun":
		GameManager.pause_game()
		await _seconds(0.8)
		await _shot("pause_card")
		GameManager.resume_game()
		await _seconds(0.5)
		GameManager.trigger_game_over()
		await _seconds(3.5)
		await _shot("run_end_card")
	get_tree().paused = false
	await _frames(5)


## A short vehicle run: the start, the path a little later and one more.
func _run_adventure(name: String) -> void:
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 2
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _frames(3)
	await _seconds(1.5)
	_skip_cards()
	await _seconds(1.2)
	_skip_cards()
	await _shot("adv_%s_start" % name)
	await _seconds(4.0)
	_skip_cards()
	await _shot("adv_%s_path" % name)
	await _seconds(4.0)
	_skip_cards()
	await _shot("adv_%s_later" % name)
	# A side look at the hero in the seat (the camera rig stops following).
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var cam := get_viewport().get_camera_3d()
	if player and cam:
		var rig := cam.get_parent()
		while rig and not (rig.get_script() and str(rig.get_script().resource_path).ends_with("camera_rig.gd")):
			rig = rig.get_parent()
		if rig:
			rig.set_process(false)
		for side in [Vector3(3.2, 1.3, 0.6), Vector3(-2.2, 1.6, -3.0)]:
			cam.global_position = player.global_position + side
			cam.look_at(player.global_position + Vector3(0, 0.7, 0))
			await _frames(2)
			await _shot("adv_%s_side%d" % [name, 0 if side.x > 0 else 1])
		if rig:
			rig.set_process(true)
	get_tree().paused = false
	await _frames(5)


func _find_listen_hud(node: Node) -> Node:
	if node == null:
		return null
	if node.has_method("_show_level_panel"):
		return node
	for child in node.get_children():
		var found := _find_listen_hud(child)
		if found:
			return found
	return null


## Story pages and the level's intro card wait for a tap: close them.
func _skip_cards() -> void:
	var hud := _find_listen_hud(get_tree().current_scene)
	if hud == null:
		return
	for child in hud.get_children():
		if child.has_signal("finished"):
			child.emit_signal("finished")
			if is_instance_valid(child):
				child.queue_free()
	if GameManager.is_playing():
		get_tree().paused = false


func _screen(name: String, path: String, values: Dictionary, frames: int) -> void:
	var node := Control.new()
	node.set_script(load(path))
	for key in values.keys():
		node.set(key, values[key])
	get_tree().root.add_child(node)
	await _frames(frames)
	await _shot(name)
	if is_instance_valid(node):
		node.queue_free()
	await _frames(2)


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		print("SHOT %s FAILED" % name)
		return
	print("PERF %s draw_calls=%d primitives=%d objects=%d fps=%d" % [name,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
		Engine.get_frames_per_second()])
	image.resize(SHOT_SIZE.x, SHOT_SIZE.y, Image.INTERPOLATE_BILINEAR)
	var data := Marshalls.raw_to_base64(image.save_png_to_buffer())
	print("SHOT %s BEGIN" % name)
	var i := 0
	while i < data.length():
		print("B64 " + data.substr(i, CHUNK))
		i += CHUNK
	print("SHOT %s END" % name)
	_count += 1


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	await get_tree().create_timer(value, true, false, true).timeout
