extends "res://tests/premium_demo.gd"
## A short video of Doel's tours (not part of the game; left out of every
## export): the home tour ending in the child's own tap on Play, the first
## mission's steps, the first run, a game's first time, the map, My Qaida,
## and the grown-ups' "গেমের যাত্রা". A child's taps are played in, about
## one every few seconds. Run in a window:
##   xvfb-run -a godot --rendering-method gl_compatibility --path . --resolution 1280x720 \
##     res://tests/tutorial_demo.tscn --write-movie tutorial.avi --fixed-fps 20
## Saves are put back afterwards.

const Tutorial = preload("res://scripts/learning/tutorial.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const STEP := 3.4
## With recordings, a step waits for Doel's line to end (plus a moment).
const AFTER_LINE := 0.9


func _run() -> void:
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY, Tutorial.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	SaveManager.set_setting("letters_tutorial_done", true)
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.reload()
	MissionSession.clear()
	Tutorial.reset_all()
	Tutorial.force_on = true
	# 1 The home tour; the child's own tap on Play opens the first mission,
	# whose steps Doel shows next.
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _seconds(1.0)
	var hub := get_tree().root.find_child("HomeHub", true, false) as Control
	await _play_tour(hub.get_node_or_null("CoachOverlay"))
	await _seconds(1.2)
	var mission := _find_mission()
	if mission:
		await _play_tour(mission.get_node_or_null("CoachOverlay"))
		await _seconds(9.0)
		mission.queue_free()
	MissionSession.clear()
	menu.queue_free()
	VoiceLines.stop()
	await _seconds(0.4)
	# TUT_DEMO=short: the home and first-mission tours only.
	if OS.get_environment("TUT_DEMO") == "short":
		_finish(keep)
		return
	# 2 The first run's card: how to steer.
	var m := Curriculum.MISSIONS[0]
	MissionSession.start(m, [])
	MissionSession.step = "run"
	var run := Control.new()
	run.set_script(MissionScreen)
	run.set("mission", m)
	get_tree().root.add_child(run)
	await _seconds(0.6)
	var run_tour := run.get_node_or_null("CoachOverlay")
	if run_tour:
		await _play_tour(run_tour, false)
		run_tour.find_child("Skip", true, false).emit_signal("pressed")
	run.queue_free()
	MissionSession.clear()
	VoiceLines.stop()
	await _seconds(0.4)
	# 3 A game's first time: the hand shows the move at once.
	await _play_game("fishing")
	# 4 The map, and My Qaida.
	var map := Control.new()
	map.set_script(load("res://scripts/learning/journey_map.gd"))
	get_tree().root.add_child(map)
	await _seconds(0.6)
	await _play_tour(map.get_node_or_null("CoachOverlay"))
	map.queue_free()
	await _seconds(0.4)
	var qaida := Control.new()
	qaida.set_script(load("res://scripts/learning/my_qaida.gd"))
	get_tree().root.add_child(qaida)
	await _seconds(0.6)
	await _play_tour(qaida.get_node_or_null("CoachOverlay"))
	qaida.queue_free()
	VoiceLines.stop()
	await _seconds(0.4)
	# 5 The grown-ups' "গেমের যাত্রা", scrolled slowly.
	Tutorial.force_on = false
	var corner := Control.new()
	corner.set_script(load("res://scripts/ui/grown_up_corner.gd"))
	get_tree().root.add_child(corner)
	await _seconds(0.2)
	corner.call("_build")
	await _seconds(2.0)
	corner.call("_open_game_journey")
	await _seconds(3.0)
	var scroll := corner.find_child("Scroll", true, false) as ScrollContainer
	if scroll:
		for k in 60:
			scroll.scroll_vertical += 40
			await _seconds(0.25)
	await _seconds(1.5)
	corner.queue_free()
	_finish(keep)


func _finish(keep: Dictionary) -> void:
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	print("tutorial_demo: done")
	get_tree().quit()


func _find_mission() -> Control:
	for node in get_tree().root.find_children("*", "Control", true, false):
		if node.get_script() == MissionScreen:
			return node as Control
	return null


## A child's taps: one every few seconds; the last "go" step waits a bit
## longer, then the child taps the lit thing.
func _play_tour(tour: Node, finish: bool = true) -> void:
	if tour == null:
		return
	var steps: Array = tour.get("steps")
	for i in steps.size():
		await _seconds(STEP)
		while VoiceLines.is_playing():
			await _seconds(0.2)
		await _seconds(AFTER_LINE)
		if not is_instance_valid(tour):
			return
		if i == steps.size() - 1 and not finish:
			return
		tour.call("advance")
