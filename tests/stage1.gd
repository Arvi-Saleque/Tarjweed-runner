extends Control
## Test only: the scenes and games of stage 1, played by a bot, in pictures or as a film.
##   S1_WANT=opening|signs|dot_board|...   which one
##   S1_OUT=<folder> S1_SHOTS=2,5,9        pictures after so many seconds
##   S1_LEVEL=low|medium|high              the graphics
##   S1_SLOW=1                             the bot waits between its moves (for a film)

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const PATHS := {"opening": "res://scripts/learning/stages/opening.gd", "signs": "res://scripts/learning/activities/signs.gd",
	"dot_board": "res://scripts/learning/activities/dot_board.gd",
	"sand_trace": "res://scripts/learning/activities/sand_trace.gd",
	"three_fish": "res://scripts/learning/activities/three_fish.gd", "three_ghats": "res://scripts/learning/activities/three_ghats.gd",
	"story_book": "res://scripts/learning/stages/story_book.gd", "ending": "res://scripts/learning/stages/ending.gd", "ant_path": "res://scripts/learning/activities/ant_path.gd", "ant_food": "res://scripts/learning/activities/ant_food.gd"}
const SCENES: Array[String] = ["opening", "story_book", "story_who", "story_hudhud", "know_hudhud", "story_news", "dot_hunt", "story_birds", "birds_end", "ending", "canal_open", "canal_end", "boat_open", "boat_end", "night_open", "night_end", "bridge_open", "bridge_end", "story_two", "good_deeds", "fifteen", "map_open", "map_end", "gate_open", "kite_found", "kite_make", "sky_view", "story_sun", "story_letter", "train_end", "story_council", "sweet_gift", "story_gift", "letters29", "story_throne", "story_glass", "water_light", "cards_blown", "story_wind", "library_old", "story_aqsa", "fair_eve", "story_farewell", "invite", "feast_fair", "feast_letters", "feast_story", "feast_certificate", "next_land", "story_works", "picture_book", "fair_day", "way_choose", "cart_cross", "fair_lights", "all_letters"]

var game: Control
var _bot: Node
var want: String = ""
var t := 0.0
var _shots: Array[float] = []
var _next := 1.2
var _done := false


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level(OS.get_environment("S1_LEVEL") if OS.has_environment("S1_LEVEL") else "high")
	HeroProfile.save_profile(OS.get_environment("S1_HERO") if OS.has_environment("S1_HERO") else "bd_salwar", 1, "")
	want = OS.get_environment("S1_WANT")
	if OS.has_environment("S1_SPEED"):   # (pictures at the same moments, only sooner)
		Engine.time_scale = float(OS.get_environment("S1_SPEED"))
	for s in OS.get_environment("S1_SHOTS").split(",", false):
		_shots.append(float(s))
	game = Control.new()
	game.set_script(load(PATHS[want] if PATHS.has(want) else str(preload("res://scripts/learning/mission_screen.gd").ACTIVITIES.get(want, preload("res://scripts/learning/mission_screen.gd").SCENES.get(want, "")))))
	if not (game.get_script() as GDScript).can_instantiate():   # (it does not compile: nobody waits for it)
		print("STUCK %s does not compile" % want)
		get_tree().quit(1)
		return
	if OS.has_environment("S1_WON"):   # a child that has done all levels before S1_FROM, with a reading room of its own
		for entry in preload("res://scripts/learning/curriculum.gd").STAGE1:
			if str(entry["id"]) == OS.get_environment("S1_FROM"):
				break
			preload("res://scripts/learning/journey.gd").complete(entry, 3)
		SaveManager.set_setting("my_library", [1, 2, 0])
	for entry in preload("res://scripts/learning/curriculum.gd").STAGE1:   # told what its level tells it (S1_FROM=s1_l05)
		if OS.has_environment("S1_FROM") and str(entry["id"]) == OS.get_environment("S1_FROM"):
			var told: Dictionary = (entry.get("set", {}) as Dictionary).get(want, {})
			for key: String in told:
				game.set(key, told[key])
	if not SCENES.has(want):
		var letters: Array[String] = []
		letters.assign(Array((OS.get_environment("S1_LETTERS") if OS.has_environment("S1_LETTERS") else "01_alif,02_ba").split(",")))
		game.set("pool_override", letters)
		if want == "look_again":
			game.set("letters", ["04_tha", "09_dhal", "17_zaa"])
		game.set("mission_mode", true)
		game.set("activity_id", want)
		game.set("finale", OS.has_environment("S1_FINALE"))
		var steps: Array[String] = []   # (the row of steps moves the task down, as in the whole level)
		steps.assign(["story", "signs", "trace", "check", "celebrate"])
		game.set("frame_steps", steps)
		game.set("frame_step", "signs")
		if OS.has_environment("S1_WHERE"):
			game.set("where", OS.get_environment("S1_WHERE"))
		game.set("frame_title", "রহস্যময় চিনির দানা")
		for entry in preload("res://scripts/learning/curriculum.gd").STAGE1:   # (its own level's name and number)
			if OS.has_environment("S1_FROM") and str(entry["id"]) == OS.get_environment("S1_FROM"):
				game.set("frame_title", str(entry["title"]))
				preload("res://scripts/learning/premium/game_frame.gd").level = preload("res://scripts/learning/curriculum.gd").mission_index(str(entry["id"])) + 1
		if not OS.has_environment("S1_FRESH"):   # (else as a child sees it that has never played)
			Tutorial.mark("game_" + want)
		else:
			Tutorial.force_on = true
	game.connect("finished", func(result: Variant = null) -> void:
		print("FINISHED %s after %.1f s: %s" % [want, t, result])
		_done = true
		await get_tree().create_timer(0.3).timeout
		get_tree().quit())
	_bot = preload("res://tests/stage1_bot.gd").new()
	_bot.alone = false
	add_child(_bot)
	var before := Time.get_ticks_usec()
	add_child(game)
	if OS.has_environment("S1_PERF"):
		_measure(before)


func _process(delta: float) -> void:
	t += delta
	if not _shots.is_empty() and t >= _shots[0]:
		var at: float = _shots.pop_front()
		_picture("%s_%03d" % [want, int(at * 10)])
		if _shots.is_empty() and OS.has_environment("S1_QUICK"):   # only the pictures are wanted
			get_tree().create_timer(0.4).timeout.connect(get_tree().quit)
	if t > 170.0 and not _done:
		print("STUCK %s" % want)
		get_tree().quit(1)
	_next -= delta
	if _next <= 0.0 and not _done and is_instance_valid(game) and not OS.has_environment("S1_STILL"):   # (S1_STILL: nobody touches)
		_next = 0.9 if OS.has_environment("S1_SLOW") else 0.35
		_bot.play(want, game)


func _picture(file: String) -> void:
	await RenderingServer.frame_post_draw
	print("COST %s: %d draws, %d k triangles" % [file, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	get_viewport().get_texture().get_image().save_png(OS.get_environment("S1_OUT").path_join(file + ".png"))
	if OS.has_environment("S1_CLEAN"):   # the place alone, without anything of the page on it
		for one: SubViewport in get_tree().root.find_children("*", "SubViewport", true, false):
			if one.size.x > 600 and (one.get_parent() as CanvasItem).is_visible_in_tree():
				one.get_texture().get_image().save_png(OS.get_environment("S1_OUT").path_join("clean_%s.png" % file))


## S1_PERF=<n>: how long the scene takes to come, what a frame costs, and whether anything stays behind when
## it is opened and closed n times.
func _measure(before: int) -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await RenderingServer.frame_post_draw
	var load_ms := (Time.get_ticks_usec() - before) / 1000.0
	await get_tree().create_timer(3.0).timeout
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	while times.size() < 600:
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - last) / 1000.0)
		last = Time.get_ticks_usec()
	times.sort()
	print("PERF %s load=%.0f median=%.2f p95=%.2f draws=%d tris=%d static=%.0f texture=%.0f video=%.0f" % [want, load_ms, times[300], times[570],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		OS.get_static_memory_usage() / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0])
	set_process(false)
	var how: Script = game.get_script()
	for i in int(OS.get_environment("S1_PERF")):
		game.queue_free()
		await get_tree().create_timer(0.4).timeout
		print("LEFT %s %d static=%.1f objects=%d nodes=%d orphans=%d" % [want, i, OS.get_static_memory_usage() / 1048576.0, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
		game = Control.new()
		game.set_script(how)
		if not SCENES.has(want):
			game.set("pool_override", ["01_alif", "02_ba"] as Array[String])
			game.set("mission_mode", true)
			game.set("activity_id", want)
		add_child(game)
		await get_tree().create_timer(1.2).timeout
	get_tree().quit()
