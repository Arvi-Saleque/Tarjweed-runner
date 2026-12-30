extends Node
## Batch 08.6: what is left over when the game ends, by the ways a real player ends it. Run with --verbose, read the end of the log ("Resource still in use", "Leaked instance").
##   EX_HOW=popup   Home, the red X, "বের হই" (the only place where the game ends itself)
##   EX_HOW=window  Home, the X of the window (a computer)
##   EX_HOW=level   a level with Doel speaking, then the X of the window
##   EX_HOW=test    what the tests do: get_tree().quit() in the middle of a letter
##   EX_HOW=quiet   the same, all sounds stopped and heard out before
## godot --verbose --path . res://tests/ends_check.tscn


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		preload("res://scripts/learning/tutorial.gd").mark(tour)
	SaveManager.set_setting("language", "bn")
	var how := OS.get_environment("EX_HOW")
	get_tree().current_scene = null      # (this node stays over the change of the scene)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await get_tree().create_timer(4.0).timeout
	var hub := get_tree().root.find_child("HomeHub", true, false)
	match how:
		"popup":
			hub.call("_ask_exit")
			await get_tree().create_timer(1.0).timeout
			print("EXIT by the popup")
			hub.get_node("ExitPopup").call("_leave")
		"window":
			print("EXIT by the window")
			get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
			get_tree().quit()
		"level":
			hub.call("_open_mission", preload("res://scripts/learning/curriculum.gd").mission("s1_l01"))
			await get_tree().create_timer(4.0).timeout
			print("EXIT out of a level")
			get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
			get_tree().quit()
		"test":
			ListenManager.play_letter_sound("20_fa")
			await get_tree().create_timer(0.2).timeout
			print("EXIT as a test does")
			get_tree().quit()
		"quiet":
			ListenManager.play_letter_sound("20_fa")
			await get_tree().create_timer(0.2).timeout
			for player: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
				(player as AudioStreamPlayer).stop()
			await get_tree().create_timer(0.3).timeout
			print("EXIT quiet")
			get_tree().quit()
