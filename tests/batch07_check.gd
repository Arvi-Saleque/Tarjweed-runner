extends "res://tests/audit_questions.gd"
## Batch 07: "auto" pictures (a slow phone gets lighter ones, only when Home opens, never against a choice made by hand), and in 3.28 the sound button says the one letter that is asked for, not all nine.
##   godot --headless --path . res://tests/batch07_check.tscn
## With B7_ROUNDS=30 (a window, alone): Home - level - Home over and over, what stays in memory.  B7_OUT=<file .csv>

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	await get_tree().process_frame
	if OS.has_environment("B7_ROUNDS"):
		await _rounds(int(OS.get_environment("B7_ROUNDS")))
	else:
		_auto()
		await _one_letter()
	print("batch07_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(1, _failed))


func _play(seconds: float, frame: float) -> void:
	for i in int(seconds / frame):
		GraphicsSettings.watch(frame)


func _auto() -> void:
	SaveManager.set_setting("graphics_quality", "auto")
	check(GraphicsSettings.get_choice() == "auto" and GraphicsSettings.get_level() == GraphicsSettings.detect_default_level(), "auto begins with what the device should manage")
	var progress := JSON.stringify([SaveManager.get_setting("learning_journey"), SaveManager.get_setting("hero_profile")])
	GraphicsSettings.set_level("medium")
	check(GraphicsSettings.get_level() == "medium" and GraphicsSettings.get_choice() == "medium", "chosen by hand")
	GraphicsSettings.watch_here = true
	_play(60.0, 0.1)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "medium", "what was chosen by hand stays, however slow it is")
	GraphicsSettings.set_level("auto")
	SaveManager.set_setting("graphics_auto", "high")
	GraphicsSettings._auto = ""
	_play(120.0, 1.0 / 30.0)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "high", "30 pictures a second are enough")
	_play(21.0, 0.1)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "high", "one slow stretch changes nothing")
	_play(21.0, 1.0 / 60.0)
	_play(21.0, 0.1)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "high", "nor two with a good one between them")
	_play(42.0, 0.1)
	check(GraphicsSettings.get_level() == "high", "nothing changes in the middle of a game")
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "medium", "Home opens: one level lower")
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "medium", "and only once")
	_play(42.0, 2.0)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "medium", "loading does not count")
	_play(42.0, 0.1)
	GraphicsSettings.settle()
	_play(84.0, 0.1)
	GraphicsSettings.settle()
	check(GraphicsSettings.get_level() == "low", "down to low, and no further")
	GraphicsSettings._auto = ""
	check(GraphicsSettings.get_level() == "low", "what was found out is kept for the next time")
	check(JSON.stringify([SaveManager.get_setting("learning_journey"), SaveManager.get_setting("hero_profile")]) == progress, "progress and hero are not touched")
	GraphicsSettings.watch_here = false


func _one_letter() -> void:
	Journey.keep_place("s3_l28", "mk_groups", {})
	screen = Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", Curriculum.mission("s3_l28").duplicate(true))
	screen.set("show_level", true)
	add_child(screen)
	Engine.time_scale = 6.0
	var game: Node = null
	for i in 400:
		await get_tree().create_timer(0.3).timeout
		game = screen.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n.get_script() and (n.get_script() as Script).resource_path.ends_with("mk_groups.gd")).pop_front()
		if game and int(game.get("_round")) == 1 and not game.get("_busy") and not (game.get("_tiles") as Array).is_empty():
			break
	Engine.time_scale = 1.0
	check(game != null and not game.get("_busy"), "3.28 plays")
	if game == null:
		return
	ListenManager.speech.hush()             # (as the button does: whoever speaks stops, what waits is forgotten)
	game.call("_ask_again")
	var player: AudioStreamPlayer = ListenManager.get("_voice_player")
	for i in 120:                           # (one voice at a time: it may have to wait a breath)
		if player.playing:
			break
		await get_tree().process_frame
	check(player.playing and player.stream.get_length() < 3.0, "the sound button says one letter (%.1f s), not all nine" % (player.stream.get_length() if player.stream else 0.0))
	screen.free()


func _mb() -> Array:
	return [OS.get_static_memory_usage() / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]


## Home - a level of stage 1, 2, 3 - Home; the living book, the grown-ups' page in between.
func _rounds(many: int) -> void:
	GraphicsSettings.set_level("low")
	GraphicsSettings.apply_rendering(get_tree().root)
	Past.fresh()
	Past.give([22, 24, 32], 0.9, [3])
	var home: Node = null
	var out := ["round,after,static_mb,texture_mb,buffer_mb,objects,resources,nodes,orphans"]
	var places := [["s1_l04", "ant_help"], ["s2_l11", "shape_dials"], ["s3_l14", "mk_whirl"], ["s3_l32", "isle_open"], ["s1_l07", "letter_lamp"], ["s2_l24", "town_done"]]
	for i in many:
		home = load("res://scenes/main_menu.tscn").instantiate()
		get_tree().root.add_child(home)
		await get_tree().create_timer(1.0).timeout
		var hub := home.find_child("HomeHub", true, false)
		if i % 3 == 2:
			hub.call("_open_corner")
			await get_tree().create_timer(0.6).timeout
		out.append("%d,home,%s" % [i + 1, ",".join(_mb().map(func(v: float) -> String: return "%.1f" % v))])
		home.free()
		var one: Array = places[i % places.size()]
		var entry := Curriculum.mission(one[0])
		var step: String = one[1] if (entry["steps"] as Array).has(one[1]) else str(entry["steps"][1])
		Journey.keep_place(one[0], step, {"check": {"rounds": 6, "mistakes": 1, "stars": 2}})
		screen = Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", entry.duplicate(true))
		screen.set("show_level", true)
		add_child(screen)
		await get_tree().create_timer(1.6).timeout
		out.append("%d,%s %s,%s" % [i + 1, one[0], step, ",".join(_mb().map(func(v: float) -> String: return "%.1f" % v))])
		screen.free()
		await get_tree().process_frame
	if OS.has_environment("B7_OUT"):
		FileAccess.open(OS.get_environment("B7_OUT"), FileAccess.WRITE).store_string("\n".join(out) + "\n")
	print("\n".join(out))
