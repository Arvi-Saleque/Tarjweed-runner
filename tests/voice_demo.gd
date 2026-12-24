extends "res://tests/premium_demo.gd"
## A short tour for the voice review video (not part of the game; left out
## of every export): Doel's recorded Bangla lines on the map, in the first
## letters' intro, in a mini-game and at the celebration, then the owner's
## harakat recordings in World 4 and in My Qaida. Run in a window:
##   xvfb-run -a godot --rendering-method gl_compatibility --path . --resolution 1600x900 \
##     res://tests/voice_demo.tscn --write-movie voice.avi --fixed-fps 30
## Saves are put back afterwards.


func _run() -> void:
	var keep := {}
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY]:
		keep[key] = SaveManager.get_setting(key, {})
	SaveManager.set_setting("letters_tutorial_done", true)
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.reload()
	MissionSession.clear()
	# 1 Home, then the map: "আসসালামু আলাইকুম..."
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _seconds(5.0)
	var hub := get_tree().root.find_child("HomeHub", true, false) as Control
	_root_of = hub.get("_root") as Control
	var gate: Control = (hub.get("_badges") as Dictionary)["road"]
	await tap(gate.position + Vector2(59, 59))
	await _seconds(2.0)
	hub.get_node("Worlds").call("_on_go")
	await _seconds(7.5)
	var map := hub.get_node_or_null("JourneyMap") as Control
	if map:
		map.queue_free()
	await _seconds(0.4)
	# 2 The first mission's intro: story line, "নতুন বন্ধু হরফ", each letter.
	_root_of = hub.get("_root") as Control
	MissionSession.clear()
	var screen: Control = hub.call("_open_mission", Curriculum.MISSIONS[0])
	await _seconds(24.0)
	screen.queue_free()
	MissionSession.clear()
	await _seconds(0.4)
	menu.queue_free()
	await _seconds(0.2)
	# 3 A mini-game: Doel's start line, a miss ("আরেকবার শোনো") and a right answer.
	await _play_game("fishing")
	# 4 The celebration: "তুমি নিজে নিজেই পেরেছ!", the mission's ending, the prize.
	MissionSession.clear()
	MissionSession.start(Curriculum.MISSIONS[0], [])
	MissionSession.results["check"] = {"rounds": 5, "mistakes": 0}
	MissionSession.step = "celebrate"
	var done := Control.new()
	done.set_script(MissionScreen)
	done.set("mission", Curriculum.MISSIONS[0])
	get_tree().root.add_child(done)
	await _seconds(13.0)
	done.queue_free()
	MissionSession.clear()
	await _seconds(0.4)
	# 5 World 4: the harakat, in the owner's own voice.
	var w4 := Curriculum.mission("w4_m01")
	MissionSession.start(w4, [])
	var harakat := Control.new()
	harakat.set_script(MissionScreen)
	harakat.set("mission", w4)
	get_tree().root.add_child(harakat)
	await _seconds(26.0)
	harakat.queue_free()
	MissionSession.clear()
	await _seconds(0.4)
	# 6 My Qaida, lesson 4: Doel's hello, then one row read aloud.
	var qaida := Control.new()
	qaida.set_script(load("res://scripts/learning/my_qaida.gd"))
	get_tree().root.add_child(qaida)
	await _seconds(3.5)
	qaida.call("_show_lesson", 4)
	await _seconds(1.5)
	qaida.call("_play_row", 0)
	await _seconds(12.0)
	qaida.queue_free()
	for key in keep.keys():
		SaveManager.set_setting(str(key), keep[key])
	Mastery.reload()
	print("voice_demo: done")
	get_tree().quit()
