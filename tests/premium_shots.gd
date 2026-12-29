extends Node
## Full-resolution pictures of the five premium screens (home, World 1 map,
## first letter intro, fishing, treasure, train, mission completion) with
## draw calls and frame time for each. Not part of the game.
##   PREMIUM_SHOTS=<folder> xvfb-run -a godot --rendering-method gl_compatibility \
##     --path . --resolution 1600x900 res://tests/premium_shots.tscn
## PREMIUM_ONLY=home,map,... picks screens. PREMIUM_TAG=before|after names
## the files. Saves are put back afterwards.

const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")

var _dir := ""
var _tag := "shot"
var _only := ""
var _perf: Array[String] = []


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_dir = OS.get_environment("PREMIUM_SHOTS")
	if _dir.is_empty():
		_dir = "/tmp/premium_shots"
	DirAccess.make_dir_recursive_absolute(_dir)
	if not OS.get_environment("PREMIUM_TAG").is_empty():
		_tag = OS.get_environment("PREMIUM_TAG")
	_only = OS.get_environment("PREMIUM_ONLY")
	# PREMIUM_NOVSYNC=1: frames are not held to the screen's 60 Hz, so
	# frame_ms is the real time of a frame (to compare two builds).
	if OS.get_environment("PREMIUM_NOVSYNC") == "1":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_run.call_deferred()


func _want(name: String) -> bool:
	return _only.is_empty() or name in _only.split(",")


func _run() -> void:
	# PREMIUM_LEVEL=low|medium|high draws at that graphics level (Low is
	# what 2 GB phones get), then puts the saved level back.
	var Graphics: Script = load("res://scripts/settings/graphics_settings.gd")
	var level_before: String = Graphics.call("get_level")
	var level := OS.get_environment("PREMIUM_LEVEL")
	if not level.is_empty():
		Graphics.call("set_level", level)
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	# PREMIUM_HERO=<outfit>[:colour] shoots another hero (default: the girl).
	var hero := OS.get_environment("PREMIUM_HERO").split(":")
	if hero[0].is_empty():
		HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	else:
		HeroProfile.call("save_profile", hero[0], int(hero[1]) if hero.size() > 1 else 0, "আরিফ")
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.forget()
	# Three missions done: the map shows finished, current and later ones.
	for i in 3:
		Journey.complete(Curriculum.MISSIONS[i], 3 - (i % 2))
	await _frames(10)
	if _want("home"):
		await _screen("home", "res://scripts/ui/main_menu_screen.gd", {}, 3.0)
	if _want("map"):
		await _screen("map", "res://scripts/learning/journey_map.gd", {"world_id": "letters"}, 2.5)
	if _want("intro"):
		MissionSession.clear()
		await _screen("intro", "res://scripts/learning/mission_screen.gd", {"mission": Curriculum.MISSIONS[0]}, 3.0)
		MissionSession.clear()
	for act in ["fishing", "treasure", "train"]:
		if _want(act):
			await _activity(act)
	if _want("complete"):
		MissionSession.clear()
		MissionSession.start(Curriculum.MISSIONS[3], [])
		MissionSession.results["check"] = {"rounds": 5, "mistakes": 0}
		MissionSession.step = "celebrate"
		await _screen("complete", "res://scripts/learning/mission_screen.gd", {"mission": Curriculum.MISSIONS[3]}, 3.0)
		MissionSession.clear()
	var f := FileAccess.open("%s/%s_perf.txt" % [_dir, _tag], FileAccess.WRITE)
	f.store_string("\n".join(_perf) + "\n")
	f.close()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.forget()
	Graphics.call("set_level", level_before)
	print("premium_shots: done")
	get_tree().quit()


func _activity(id: String) -> void:
	var game := Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
	var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("rounds_total", 3)
	game.set("activity_id", id)
	game.set("intro_line", "act_%s" % id)
	get_tree().root.add_child(game)
	await _seconds(3.5)
	await _shot(id)
	game.queue_free()
	await _frames(3)


func _screen(name: String, path: String, values: Dictionary, wait: float) -> void:
	var node := Control.new()
	node.set_script(load(path))
	for key in values.keys():
		node.set(key, values[key])
	get_tree().root.add_child(node)
	await _seconds(wait)
	await _shot(name)
	if is_instance_valid(node):
		node.queue_free()
	await _frames(3)


func _shot(name: String) -> void:
	# Frame time over 60 frames (the cloud renders in software: compare
	# before and after here; real phone numbers come from the phone).
	var t0 := Time.get_ticks_usec()
	for i in 60:
		await RenderingServer.frame_post_draw
	var ms := float(Time.get_ticks_usec() - t0) / 60000.0
	var mb := 1024.0 * 1024.0
	var line := "%s %s level=%s draw_calls=%d primitives=%d objects=%d frame_ms=%.2f process_ms=%.2f tex_mb=%.1f buffer_mb=%.1f static_mb=%.1f" % [_tag, name, load("res://scripts/settings/graphics_settings.gd").call("get_level"),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME), ms,
		Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / mb,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / mb,
		Performance.get_monitor(Performance.MEMORY_STATIC) / mb]
	print("PERF ", line)
	_perf.append(line)
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s_%s.png" % [_dir, _tag, name])


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout
