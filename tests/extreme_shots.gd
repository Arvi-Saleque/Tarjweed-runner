extends Node
## Pictures and a short video of Extreme Mode for the pull request (not part
## of the game; left out of every export). Needs a display (xvfb).
##
## Pictures: EXTREME_OUT=/some/folder godot --rendering-method gl_compatibility
##   --path . res://tests/extreme_shots.tscn
##   Saves home / launcher / run at noon / sunset rain / storm night / end
##   screen as PNG files in that folder.
## Video: add EXTREME_VIDEO=1 and --write-movie out.avi --fixed-fps 30:
##   home screen, the Extreme button, the launcher, then one car run that
##   speeds through the phases (calm noon to storm at night) and ends.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")

var _out: String = ""


func _ready() -> void:
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	stand_in.name = "StandIn"
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_out = OS.get_environment("EXTREME_OUT")
	if OS.get_environment("EXTREME_VIDEO") == "1":
		_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "rides":
		_rides.call_deferred()
	else:
		_pictures.call_deferred()


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	# Small steps, so one long loading frame doesn't end the wait early.
	var left := value
	while left > 0.0:
		await get_tree().create_timer(minf(left, 0.1), true, false, true).timeout
		left -= 0.1


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image == null or image.is_empty():
		print("SHOT %s FAILED" % name)
		return
	image.resize(1280, 720, Image.INTERPOLATE_BILINEAR)
	var path := _out.path_join("%s.png" % name)
	var err := image.save_png(path)
	print("SHOT %s -> %s (%d)" % [name, path, err])


func _settings() -> void:
	SaveManager.set_setting("weather_choice", "sun")
	ExtremeMode.set_enabled(true)
	ExtremeMode.set_ride("car")
	ExtremeMode.set_place("car", "marine_drive")
	ExtremeMode.set_sound(ExtremeMode.SOUND_CINEMATIC)
	ExtremeMode.time_offset = 0.0
	# Some earlier runs, so the records panel shows real numbers.
	if int(ExtremeMode.get_record("car").get("runs", 0)) == 0:
		ExtremeMode.submit_run("car", 4180, 2950, 112.0)


func _home() -> Control:
	var home := Control.new()
	home.set_script(load("res://scripts/ui/home_hub.gd"))
	get_tree().root.add_child(home)
	return home


func _start_run() -> Node:
	GameManager.current_mode = ExtremeMode.MODE
	GameManager.current_visual_theme = "nature"
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _seconds(1.5)
	var director := get_tree().get_first_node_in_group("extreme_director")
	if director:
		director.set("god_mode", true)
	return director


## Steers the car round whatever is ahead (so the pictures look like play).
func _autopilot(seconds: float, step_time: float = 0.0) -> void:
	var left := seconds
	while left > 0.0:
		await get_tree().process_frame
		var dt := get_process_delta_time()
		left -= dt
		if step_time > 0.0:
			ExtremeMode.time_offset += step_time * dt
		var player := get_tree().get_first_node_in_group("player")
		if player == null or not GameManager.is_playing():
			continue
		var lane: int = int(player.get("current_lane"))
		var blocked := [false, false, false]
		for h in get_tree().get_nodes_in_group("extreme_hazards"):
			var n := h as Node3D
			var kind: String = str(n.get("kind"))
			if kind != "block" and kind != "gap" and kind != "low" and kind != "high":
				continue
			var z := n.global_position.z
			if z > 2.0 or z < -GameManager.current_speed * 0.9:
				continue
			for l in 3:
				if n.call("covers_x", GameManager.LANE_POSITIONS[l], 0.3):
					blocked[l] = true
		if blocked[lane]:
			var best := lane
			for l in [lane - 1, lane + 1, lane - 2, lane + 2]:
				if l >= 0 and l < 3 and not blocked[l]:
					best = l
					break
			if best != lane:
				player.call("_switch_lane", signi(best - lane))


func _pictures() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(2.5)
	await _shot("01_home_extreme_button")
	home.call("_open_extreme")
	await _seconds(1.2)
	await _shot("02_extreme_launcher")
	home.queue_free()
	await _frames(3)

	var director: Node = await _start_run()
	await _autopilot(9.0)
	await _shot("03_car_noon")
	ExtremeMode.time_offset = 66.0
	await _autopilot(6.0)
	await _shot("04_car_sunset_rain")
	ExtremeMode.time_offset = 150.0
	if director:
		director.call("_activate", "shield")
	await _autopilot(7.0)
	await _shot("05_car_storm_night")
	if director:
		director.set("god_mode", false)
		var powers: Dictionary = director.get("powers")
		for key: String in powers:
			powers[key] = 0.0
		director.set("crash_reason", "ট্রাকের সাথে ধাক্কা")
		director.call("_end_run")
	await _seconds(2.2)
	await _shot("06_game_over")
	ExtremeMode.time_offset = 0.0
	GameManager.go_to_menu()
	get_tree().quit(0)


## One picture for each ride and place (EXTREME_SHOTS=rides).
func _rides() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_ride("runner")
	home.call("_open_extreme")
	await _seconds(1.2)
	await _shot("10_launcher_all_rides")
	home.queue_free()
	await _frames(3)
	var list := [
		["runner", "village", 6.0, "11_runner_village_noon"],
		["runner", "sundarbans", 100.0, "12_runner_sundarbans_storm"],
		["bike", "tea_garden", 6.0, "13_bike_tea_garden_noon"],
		["bike", "village_road", 66.0, "14_bike_village_road_sunset"],
		["boat", "haor", 6.0, "15_boat_haor_noon"],
		["boat", "guava_canal", 150.0, "16_boat_guava_canal_night"],
	]
	for entry: Array in list:
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = float(entry[2])
		await _start_run()
		await _autopilot(8.0)
		await _shot(str(entry[3]))
		ExtremeMode.time_offset = 0.0
		GameManager.go_to_menu()
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.5)
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


func _video() -> void:
	_settings()
	await _frames(3)
	var home := _home()
	await _seconds(3.0)
	home.call("_open_extreme")
	await _seconds(3.5)
	home.queue_free()
	var director: Node = await _start_run()
	# Run time moves 7x faster than the clock: ~25 s of video covers the
	# calm start, rising speed, rain, storm, fog and night.
	await _autopilot(7.0, 0.0)
	await _autopilot(22.0, 7.0)
	if director:
		director.set("god_mode", false)
		var powers: Dictionary = director.get("powers")
		for key: String in powers:
			powers[key] = 0.0
		GameManager.trigger_game_over()
	await _seconds(4.0)
	ExtremeMode.time_offset = 0.0
	GameManager.go_to_menu()
	get_tree().quit(0)
