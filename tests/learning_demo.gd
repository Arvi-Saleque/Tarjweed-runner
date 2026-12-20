extends "res://tests/learning_world_check.gd"
## A short tour of the first Learning World for the demo video and the
## screenshots (not part of the game; left out of every export). Uses the
## check's bots. Run in a window:
##   LEARN_SHOTS=<dir> godot --rendering-method gl_compatibility --path . \
##     --resolution 1280x720 res://tests/learning_demo.tscn [--write-movie x.avi --fixed-fps 30]

func _run() -> void:
	_shots_dir = OS.get_environment("LEARN_SHOTS")
	if not _shots_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots_dir)
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	PlayDifficulty.set_id("easy")
	PlayTime.set_limit_minutes(0)
	AgePreset.set_age("6-7")
	if not HeroProfile.is_created():
		HeroProfile.save_profile("", 0, "আয়েশা")
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	Mastery.reload()
	MissionSession.clear()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _seconds(2.5)
	await shot("home")
	var hub := _hub()
	# The kingdom's map.
	hub.call("_open_map", true)
	await _seconds(3.0)
	await shot("journey_map")
	var map := hub.get_node_or_null("JourneyMap")
	if map:
		map.queue_free()
	await _seconds(0.3)
	# Mission 1: intro with the new letters.
	var entry := Curriculum.mission("w1_m01")
	var screen: Node = hub.call("_open_mission", entry)
	await _seconds(4.6)
	await shot("intro_story")
	await _seconds(3.6)
	await shot("intro_letter")
	await _seconds(3.0)
	_press(screen, "Go")
	await _seconds(1.6)
	await shot("practice_card")
	_press(screen, "Go")
	await _seconds(1.2)
	var game: Node = screen.get("_activity")
	if game:
		await shot("practice_firefly")
		await _bot_play(game, "firefly", true)
	while MissionSession.step == "practice":
		await _seconds(0.2)
	# The run in the plane.
	MissionSession.ride = "plane"
	screen.call("_show_step", "run")
	await _seconds(1.6)
	await shot("run_card_plane")
	_press(screen, "Go")
	var t := 0.0
	while not GameManager.is_playing() and t < 10.0:
		await _seconds(0.2)
		t += 0.2
	var last_q: Dictionary = {}
	var shots_taken := 0
	t = 0.0
	while ListenManager.mission_result.is_empty() and t < 120.0:
		var q: Dictionary = ListenManager.get("_current_question")
		if not q.is_empty() and q != last_q:
			last_q = q
			await _seconds(0.9)
			ListenManager.request_lane(int(q.get("correct_lane", 1)))
			shots_taken += 1
			if shots_taken == 2 or shots_taken == 5:
				await shot("run_plane_%d" % shots_taken)
		await _seconds(0.1)
		t += 0.1
	await _seconds(1.8)
	await shot("run_end")
	_press(get_tree().root.find_child("MissionRunEnd", true, false), "MissionContinue")
	await _seconds(2.6)
	hub = _hub()
	screen = hub.get_node_or_null("Mission")
	if screen and MissionSession.step == "special":
		await shot("special_card")
		_press(screen, "Go")
		await _seconds(1.2)
		game = screen.get("_activity")
		if game:
			await _seconds(0.6)
			await shot("special_memory")
			await _bot_play(game, "memory", false)
		while MissionSession.step == "special":
			await _seconds(0.2)
	if screen:
		await _seconds(1.0)
		_press(screen, "Go")
		await _seconds(1.0)
		var check: Node = screen.get("_activity")
		if check:
			await shot("check")
			await _bot_play(check, "check", false)
		while MissionSession.step != "celebrate":
			await _seconds(0.2)
		await _seconds(1.6)
		await shot("celebrate")
		await _seconds(2.5)
		_press(screen, "Village")
		await _seconds(2.0)
		await shot("village_reward")
	# Each new activity for a few seconds.
	var village := hub.get_node_or_null("MyVillage")
	if village:
		village.queue_free()
	var ms := load("res://scripts/learning/mission_screen.gd")
	for id in ["dots", "detective", "fishing", "treasure", "puzzle", "memory"]:
		var activity := Control.new()
		activity.set_script(load(str(ms.ACTIVITIES[id])))
		activity.set("pool_override", ["02_ba", "03_ta", "04_tha", "10_ra", "11_zay", "05_jim", "07_kha"] as Array[String])
		activity.set("mission_mode", true)
		activity.set("rounds_total", 2)
		hub.add_child(activity)
		await _seconds(1.4)
		await shot("activity_%s" % id)
		await _bot_play(activity, id, id == "dots")
		await _seconds(0.6)
		if is_instance_valid(activity):
			activity.queue_free()
	# Collection and the grown-ups' letter page.
	hub.call("_open_collection")
	await _seconds(1.8)
	await shot("collection")
	var coll := hub.get_node_or_null("Collection")
	if coll:
		coll.queue_free()
	var report := Control.new()
	report.set_script(load("res://scripts/ui/parent_report.gd"))
	report.set("skip_gate", true)
	hub.add_child(report)
	await _seconds(1.2)
	report.call("_open_mastery")
	await _seconds(1.4)
	await shot("parent_mastery")
	report.queue_free()
	var settings := Control.new()
	settings.set_script(load("res://scripts/learning/learning_settings.gd"))
	hub.add_child(settings)
	await _seconds(1.2)
	await shot("learning_settings")
	settings.queue_free()
	print("learning_demo: done")
	get_tree().quit(0)
