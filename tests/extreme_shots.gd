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
const ExtremeMapsScript = preload("res://scripts/extreme/extreme_maps.gd")
const PlaneRig = preload("res://scripts/extreme/plane_rig.gd")
const ExtremeGarageScript = preload("res://scripts/extreme/extreme_garage.gd")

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
	if OS.get_environment("EXTREME_SHOTS") == "storm_probe":
		_storm_probe.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "skies":
		_sky_shots.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase6":
		_phase6_shots.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "perf":
		_perf_survey.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase5":
		_phase5_shots.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "phase5":
		_phase5_video.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "phase4":
		_phase4_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase4":
		_phase4_shots.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "themes":
		_theme_shots.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "phase3":
		_phase3_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase3":
		_phase3_shots.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "phase2b":
		_phase2b_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase2b":
		_phase2b_shots.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "phase2":
		_phase2_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "phase2":
		_phase2_shots.call_deferred()
	elif OS.get_environment("EXTREME_VIDEO") == "1":
		_video.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "rides":
		_rides.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "bend":
		_bend.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "arcade":
		_arcade.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "home":
		_home_shots.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "launcher":
		_launcher_shots.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "look":
		_look.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "popups":
		_popups.call_deferred()
	elif OS.get_environment("EXTREME_SHOTS") == "maps":
		_maps.call_deferred()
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
		if player.get("plane_rig") != null:
			_fly(player)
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


## The home screen without the festival story, and the garage
## (EXTREME_SHOTS=home).
func _home_shots() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(5)
	var home := _home()
	await _seconds(2.5)
	await _shot("40_home")
	home.call("_open_garage")
	await _seconds(2.0)
	await _shot("41_garage")
	get_tree().quit(0)


## The start screen with each ride and level, and its settings window
## (EXTREME_SHOTS=launcher).
func _launcher_shots() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_ride("car")
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	var list := [["car", "extreme"], ["car", "hard"], ["runner", "nightmare"], ["bike", "hard"], ["boat", "extreme"]]
	for entry: Array in list:
		launch.call("_pick_ride", str(entry[0]))
		launch.call("_pick_difficulty", str(entry[1]))
		await _seconds(1.4)
		await _shot("30_launcher_%s_%s" % [entry[0], entry[1]])
	launch.call("_open_settings")
	await _seconds(0.5)
	await _shot("31_launcher_settings")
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
	var only := OS.get_environment("EXTREME_RIDES_ONLY")
	var list := [
		["runner", "village", 6.0, "11_runner_village_noon"],
		["runner", "sundarbans", 100.0, "12_runner_sundarbans_storm"],
		["bike", "tea_garden", 6.0, "13_bike_tea_garden_noon"],
		["bike", "village_road", 66.0, "14_bike_village_road_sunset"],
		["boat", "haor", 6.0, "15_boat_haor_noon"],
		["boat", "guava_canal", 150.0, "16_boat_guava_canal_night"],
	]
	for entry: Array in list:
		if not only.is_empty() and not only.contains(str(entry[0])):
			continue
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


## Turns, hills, tunnels and bridges on every ride (EXTREME_SHOTS=bend);
## also prints anything in the world that could not be drawn bent.
func _bend() -> void:
	_settings()
	var Track = load("res://scripts/extreme/extreme_track.gd")
	var Bend = load("res://scripts/extreme/extreme_bend.gd")
	Track.first_turn = 40.0
	var only := OS.get_environment("EXTREME_BEND_ONLY")
	var list := [
		["car", "marine_drive"], ["car", "village_road"], ["runner", "village"], ["runner", "sundarbans"],
		["bike", "tea_garden"], ["bike", "village_road"], ["boat", "haor"], ["boat", "guava_canal"],
	]
	for entry: Array in list:
		var tag := "%s_%s" % [entry[0], entry[1]]
		if not only.is_empty() and not only.contains(tag):
			continue
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 0.0
		await _start_run()
		for i in 4:
			await _autopilot(3.0)
			await _shot("bend_%s_%d" % [tag, i])
		var flat := 0
		var gen := get_tree().get_first_node_in_group("world_generator")
		var container: Node = gen.get_node("ChunkContainer") if gen else null
		var kinds := {}
		if container:
			for node in container.find_children("*", "GeometryInstance3D", true, false):
				var gi := node as GeometryInstance3D
				if not gi.is_visible_in_tree():
					continue
				var mats: Array = []
				if gi.material_override:
					mats.append(gi.material_override)
				elif gi is MeshInstance3D and (gi as MeshInstance3D).mesh:
					var mi := gi as MeshInstance3D
					for s in mi.mesh.get_surface_count():
						mats.append(mi.get_active_material(s))
				elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh and (gi as MultiMeshInstance3D).multimesh.mesh:
					var mm := (gi as MultiMeshInstance3D).multimesh.mesh
					for s in mm.get_surface_count():
						mats.append(mm.surface_get_material(s))
				for m in mats:
					var ok := false
					if m is ShaderMaterial and (m as ShaderMaterial).shader and (m as ShaderMaterial).shader.code.contains("_xb_offset"):
						ok = true
					if not ok:
						flat += 1
						var k := "%s/%s/%s" % [gi.get_class(), m.get_class() if m else "null", gi.name]
						kinds[k] = int(kids_get(kinds, k)) + 1
		print("BEND %s flat=%d unhandled=%s" % [tag, flat, str(Bend.unhandled)])
		for k in kinds:
			print("  FLAT %s x%d" % [k, kinds[k]])
		GameManager.go_to_menu()
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.5)
	Track.first_turn = Track.FIRST_TURN
	get_tree().quit(0)


## The round-3 features (EXTREME_SHOTS=arcade): the level picker, a curved
## road, an event warning and the event itself, Nitro's trail, night with
## the headlight, a tunnel or bridge, and the end screen with a record.
func _arcade() -> void:
	_settings()
	var Track = load("res://scripts/extreme/extreme_track.gd")
	var Events = load("res://scripts/extreme/extreme_events.gd")
	var only := OS.get_environment("EXTREME_ARCADE_ONLY")
	Track.first_turn = 60.0
	ExtremeMode.set_difficulty("nightmare")
	await _frames(5)
	if only.is_empty() or only.contains("launcher"):
		var home := _home()
		await _seconds(2.0)
		home.call("_open_extreme")
		await _seconds(1.2)
		await _shot("a01_launcher_levels")
		home.queue_free()
		await _frames(3)
	var list := [["car", "marine_drive", "storm"], ["runner", "village", "rockfall"], ["boat", "haor", "giant_wave"], ["bike", "tea_garden", "flood"]]
	for entry: Array in list:
		var ride := str(entry[0])
		if not only.is_empty() and not only.contains(ride):
			continue
		ExtremeMode.set_ride(ride)
		ExtremeMode.set_place(ride, str(entry[1]))
		ExtremeMode.time_offset = 40.0
		var records: Dictionary = ExtremeMode.get_records()
		records.erase(ExtremeMode.record_key(ride, "nightmare"))
		SaveManager.set_setting(ExtremeMode.KEY_RECORDS, records)
		var director: Node = await _start_run()
		await _autopilot(4.0)
		await _shot("a_%s_1_curve" % ride)
		# An event right now: the warning, then the event itself.
		var t: float = GameManager.play_time + ExtremeMode.time_offset
		var kind := str(entry[2])
		var plan: Array = Events.schedule
		plan.clear()
		plan.append({"kind": kind, "start": t + 2.6, "end": t + 18.0})
		plan.append({"kind": "night", "start": t + 19.0, "end": t + 40.0})
		await _autopilot(0.9)
		await _shot("a_%s_2_warning" % ride)
		await _autopilot(5.5)
		await _shot("a_%s_3_%s" % [ride, kind])
		if director:
			director.call("_activate", "nitro")
		await _autopilot(1.2)
		await _shot("a_%s_4_nitro" % ride)
		await _autopilot(16.0)
		await _shot("a_%s_5_night" % ride)
		# A tunnel or a bridge (laid on the long straights).
		var gen := get_tree().get_first_node_in_group("world_generator")
		var container: Node3D = gen.get_node("ChunkContainer") if gen else null
		var waited := 0.0
		var got := false
		while container and waited < 40.0 and ride != "boat":
			var piece: Dictionary = Track.piece_at(container.position.z + 30.0)
			if not piece.is_empty():
				await _autopilot(0.6)
				await _shot("a_%s_6_%s" % [ride, str(piece["kind"])])
				got = true
				break
			await _autopilot(0.25)
			waited += 0.25
		if not got:
			print("SHOT no piece for %s" % ride)
		if director and ride == "car":
			director.set("god_mode", false)
			var powers: Dictionary = director.get("powers")
			for key: String in powers:
				powers[key] = 0.0
			director.set("crash_reason", "ট্রাকের সাথে ধাক্কা")
			director.call("_end_run")
			await _seconds(1.9)
			await _shot("a_%s_7_game_over" % ride)
		GameManager.go_to_menu()
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.5)
	Track.first_turn = Track.FIRST_TURN
	ExtremeMode.time_offset = 0.0
	get_tree().quit(0)


func kids_get(d: Dictionary, k: String) -> int:
	return int(d.get(k, 0))


func _video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(3.0)
	home.call("_open_extreme")
	await _seconds(3.0)
	# A short look at the start screen: each ride and level.
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		for entry: Array in [["boat", "hard"], ["runner", "nightmare"], ["bike", "hard"], ["car", "extreme"]]:
			launch.call("_pick_ride", str(entry[0]))
			launch.call("_pick_difficulty", str(entry[1]))
			await _seconds(2.2)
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


## The visual batch (EXTREME_SHOTS=look): wet road in rain, headlights and
## tail lights at night, the nitro flame.
func _look() -> void:
	_settings()
	await _frames(5)
	var director: Node = await _start_run()
	ExtremeMode.time_offset = 66.0
	await _autopilot(9.0)
	await _shot("20_rain_wet_road")
	ExtremeMode.time_offset = 150.0
	await _autopilot(8.0)
	await _shot("21_storm_night_headlights")
	if director:
		director.call("_activate", "nitro")
	await _autopilot(1.2)
	await _shot("22_night_nitro")
	ExtremeMode.time_offset = 6.0
	await _autopilot(4.0)
	if director:
		director.call("_activate", "nitro")
	await _autopilot(1.0)
	await _shot("23_day_nitro")
	GameManager.go_to_menu()
	get_tree().quit(0)



## Where the words that pop up during a run sit (EXTREME_SHOTS=popups): a
## near-miss word and an event warning shown together, in the rain.
func _popups() -> void:
	_settings()
	ExtremeMode.set_difficulty("nightmare")
	await _frames(5)
	var director: Node = await _start_run()
	ExtremeMode.time_offset = 50.0
	await _autopilot(6.0)
	if director:
		director.emit_signal("event_banner", "রাতের লড়াই!", "হেডলাইটের আলোয় পথ দেখো", Color("9DB8FF"), true)
		director.emit_signal("popup", "একচুলের জন্য! +88", Color("FF9E3D"))
	await _autopilot(0.25)
	await _shot("30_popups")
	if director:
		director.emit_signal("popup", "ভেঙে বেরিয়ে গেলে! +120", Color("FF6A1A"))
		director.emit_signal("popup", "লাফ! +40", Color("8CF29A"))
	await _autopilot(0.3)
	await _shot("31_popups_queue")
	GameManager.go_to_menu()
	get_tree().quit(0)


## The plane's autopilot: the nearest free cell (lane and height) ahead.
func _fly(player: Node) -> void:
	var lane: int = int(player.get("current_lane"))
	var alt: int = int(player.get("alt_level"))
	var blocked: Array[bool] = []
	blocked.resize(9)
	var ring := -1
	for h in get_tree().get_nodes_in_group("extreme_hazards"):
		var n := h as Node3D
		if bool(n.get("done")):
			continue
		var z := n.global_position.z
		if z > 1.5 or z < -GameManager.current_speed * 0.75:
			continue
		var kind := str(n.get("kind"))
		for c in 9:
			var on_x: bool = n.call("covers_x", GameManager.LANE_POSITIONS[c % 3], 0.3)
			var al: Array = n.get("alts")
			var on_y: bool = al.is_empty() or al.has(c / 3)
			if on_x and on_y:
				if kind == "ring" or kind == "pickup":
					ring = c
				else:
					blocked[c] = true
	var here := alt * 3 + lane
	var best := here
	if ring >= 0 and not blocked[ring]:
		best = ring
	elif blocked[here]:
		var best_d := 99
		for c in 9:
			if blocked[c]:
				continue
			var d: int = absi(c % 3 - lane) + absi(c / 3 - alt)
			if d < best_d:
				best_d = d
				best = c
	if best % 3 != lane:
		player.call("_switch_lane", signi(best % 3 - lane))
	elif best / 3 != alt:
		player.call("plane_climb", signi(best / 3 - alt))


## Every new map (EXTREME_SHOTS=maps; EXTREME_MAPS_ONLY=a,b to pick).
func _maps() -> void:
	_settings()
	await _frames(5)
	var only := OS.get_environment("EXTREME_MAPS_ONLY")
	var list := [
		["runner", "mustard", 6.0, "40_runner_mustard"],
		["runner", "mahasthangarh", 6.0, "41_runner_mahasthangarh"],
		["car", "padma_bridge", 6.0, "42_car_padma_bridge"],
		["car", "karnaphuli_tunnel", 6.0, "43_car_karnaphuli"],
		["bike", "madhupur", 6.0, "44_bike_madhupur"],
		["bike", "kaptai", 6.0, "45_bike_kaptai"],
		["boat", "sundarbans_canal", 6.0, "46_boat_sundarbans_canal"],
		["boat", "st_martin", 6.0, "47_boat_st_martin"],
		["plane", "sajek_sky", 6.0, "48_plane_sajek"],
		# Phase 2b: the rest of the runner and bike maps.
		["runner", "village", 6.0, "60_runner_mela"],
		["runner", "sundarbans", 6.0, "61_runner_sundarbans"],
		["runner", "madhabkunda", 6.0, "62_runner_madhabkunda"],
		["runner", "firefly_village", 6.0, "63_runner_firefly"],
		["bike", "tea_garden", 6.0, "64_bike_tea_garden"],
		["bike", "paddy_path", 6.0, "65_bike_paddy"],
		["bike", "bamboo_forest", 6.0, "66_bike_bamboo"],
		["bike", "nilgiri", 6.0, "67_bike_nilgiri"],
		# Phase 3: the new car and boat maps.
		["car", "bandarban", 6.0, "80_car_bandarban"],
		["car", "dhaka_city", 6.0, "81_car_dhaka"],
		["car", "sajek_road", 6.0, "82_car_sajek_road"],
		["car", "kuakata", 6.0, "83_car_kuakata"],
		["boat", "guava_canal", 6.0, "84_boat_guava_market"],
		["boat", "kaptai_lake", 6.0, "85_boat_kaptai_lake"],
		["boat", "jaflong", 6.0, "86_boat_jaflong"],
		["boat", "firefly_river", 6.0, "87_boat_firefly_river"],
		# Phase 4: the new plane maps.
		["plane", "padma_sky", 6.0, "100_plane_padma"],
		["plane", "sundarbans_sky", 6.0, "101_plane_sundarbans"],
		["plane", "bay_sky", 6.0, "102_plane_bay"],
		["plane", "storm_sky", 6.0, "103_plane_storm"],
		["plane", "dhaka_night_sky", 6.0, "104_plane_dhaka_night"],
	]
	# The old maps too, for the map card pictures.
	if OS.get_environment("EXTREME_MAPS_ALL") == "1":
		list.append_array([
			["car", "marine_drive", 6.0, "32_car_marine_drive"],
			["car", "village_road", 6.0, "33_car_village_road"],
			["boat", "haor", 6.0, "35_boat_haor"],
		])
	var wait := float(OS.get_environment("EXTREME_MAP_WAIT")) if OS.get_environment("EXTREME_MAP_WAIT") != "" else 7.0
	for entry: Array in list:
		if not only.is_empty() and not only.split(",").has(str(entry[1])):
			continue
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = float(entry[2])
		await _start_run()
		await _autopilot(wait)
		await _shot(str(entry[3]))
		ExtremeMode.time_offset = 0.0
		GameManager.go_to_menu()
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.5)
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 2 start screen (EXTREME_SHOTS=phase2): map cards for each ride,
## the plane with its garage, the theme chips and the FPS setting.
func _phase2_shots() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	for entry: Array in [["runner", "mustard"], ["car", "padma_bridge"], ["bike", "kaptai"], ["boat", "st_martin"], ["plane", "sajek_sky"]]:
		launch.call("_pick_ride", str(entry[0]))
		launch.call("_pick_place", str(entry[1]))
		await _seconds(1.6)
		await _shot("50_launch_%s" % entry[0])
	launch.call("_open_garage")
	for entry: Array in [["small", "sky"], ["private", "sunset"], ["commercial", "forest"]]:
		launch.call("_pick_garage_ride", str(entry[0]))
		launch.call("_pick_garage_paint", str(entry[1]))
		await _seconds(1.4)
		await _shot("51_garage_%s" % entry[0])
	launch.call("_pick_garage_ride", "small")
	launch.call("_pick_garage_paint", "sky")
	launch.call("_close_garage")
	launch.call("_open_settings")
	await _seconds(0.6)
	await _shot("52_settings_fps")
	get_tree().quit(0)


## Phase 2b start screen (EXTREME_SHOTS=phase2b): the runner's and the
## bike's six map cards each.
func _phase2b_shots() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	for entry: Array in [["runner", "madhabkunda"], ["bike", "nilgiri"]]:
		launch.call("_pick_ride", str(entry[0]))
		launch.call("_pick_place", str(entry[1]))
		await _seconds(1.6)
		await _shot("70_launch_%s" % entry[0])
	get_tree().quit(0)


## Phase 2b video (EXTREME_VIDEO=phase2b, with --write-movie): the runner's
## and the bike's map cards, then a few seconds of each new map.
func _phase2b_video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(1.5)
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		for entry: Array in [["runner", "village"], ["runner", "firefly_village"], ["bike", "paddy_path"], ["bike", "nilgiri"]]:
			launch.call("_pick_ride", str(entry[0]))
			launch.call("_pick_place", str(entry[1]))
			await _seconds(1.4)
	home.queue_free()
	for entry: Array in [["runner", "village"], ["runner", "sundarbans"], ["runner", "madhabkunda"], ["runner", "firefly_village"],
			["bike", "tea_garden"], ["bike", "paddy_path"], ["bike", "bamboo_forest"], ["bike", "nilgiri"]]:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(5.0)
		GameManager.go_to_menu()
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 2 video (EXTREME_VIDEO=phase2, with --write-movie): the start
## screen with the plane and its garage, a plane run over Sajek, then a few
## seconds of each new map.
func _phase2_video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(1.5)
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		for entry: Array in [["runner", "mahasthangarh"], ["car", "padma_bridge"], ["boat", "st_martin"], ["plane", "sajek_sky"]]:
			launch.call("_pick_ride", str(entry[0]))
			launch.call("_pick_place", str(entry[1]))
			await _seconds(1.6)
		launch.call("_open_garage")
		for id: String in ["private", "commercial", "small"]:
			launch.call("_pick_garage_ride", id)
			await _seconds(1.2)
		launch.call("_close_garage")
		await _seconds(0.6)
	home.queue_free()
	ExtremeMode.set_ride("plane")
	ExtremeMode.set_place("plane", "sajek_sky")
	ExtremeMode.time_offset = 0.0
	var director: Node = await _start_run()
	await _autopilot(9.0, 0.0)
	await _autopilot(9.0, 6.0)
	if director:
		director.set("god_mode", false)
		var powers: Dictionary = director.get("powers")
		for key: String in powers:
			powers[key] = 0.0
		GameManager.trigger_game_over()
	await _seconds(2.5)
	GameManager.go_to_menu()
	for entry: Array in [["runner", "mustard"], ["runner", "mahasthangarh"], ["car", "padma_bridge"], ["car", "karnaphuli_tunnel"],
			["bike", "madhupur"], ["bike", "kaptai"], ["boat", "sundarbans_canal"], ["boat", "st_martin"]]:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(4.5)
		GameManager.go_to_menu()
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 3 start screen (EXTREME_SHOTS=phase3): the car's eight and the
## boat's seven map cards.
func _phase3_shots() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	for entry: Array in [["car", "dhaka_city"], ["boat", "guava_canal"]]:
		launch.call("_pick_ride", str(entry[0]))
		launch.call("_pick_place", str(entry[1]))
		await _seconds(1.6)
		await _shot("90_launch_%s" % entry[0])
	get_tree().quit(0)


## Phase 3 video (EXTREME_VIDEO=phase3, with --write-movie): the car's and
## the boat's map cards, then a few seconds of each new map.
func _phase3_video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(1.5)
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		for entry: Array in [["car", "bandarban"], ["car", "dhaka_city"], ["boat", "kaptai_lake"], ["boat", "firefly_river"]]:
			launch.call("_pick_ride", str(entry[0]))
			launch.call("_pick_place", str(entry[1]))
			await _seconds(1.4)
	home.queue_free()
	for entry: Array in [["car", "bandarban"], ["car", "dhaka_city"], ["car", "sajek_road"], ["car", "kuakata"],
			["boat", "guava_canal"], ["boat", "kaptai_lake"], ["boat", "jaflong"], ["boat", "firefly_river"]]:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(5.0)
		GameManager.go_to_menu()
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 4 start screen (EXTREME_SHOTS=phase4): the plane's six map cards,
## the twelve theme chips, and the garage with the three new planes.
func _phase4_shots() -> void:
	_settings()
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	launch.call("_pick_ride", "plane")
	launch.call("_pick_place", "dhaka_night_sky")
	await _seconds(1.6)
	await _shot("110_launch_plane")
	launch.call("_pick_theme", "eid")
	await _seconds(0.6)
	await _shot("111_launch_theme_eid")
	launch.call("_pick_theme", ExtremeMapsScript.default_theme("dhaka_night_sky"))
	launch.call("_open_garage")
	for entry: Array in [["seaplane", "sky"], ["biplane", "sunset"], ["stunt", "forest"]]:
		launch.call("_pick_garage_ride", str(entry[0]))
		launch.call("_pick_garage_paint", str(entry[1]))
		await _seconds(1.4)
		await _shot("112_garage_%s" % entry[0])
	launch.call("_pick_garage_ride", "small")
	launch.call("_pick_garage_paint", "sky")
	launch.call("_close_garage")
	get_tree().quit(0)


## The six new themes on one plane map (EXTREME_SHOTS=themes;
## EXTREME_THEME_MAP picks the map, padma_sky by default).
func _theme_shots() -> void:
	_settings()
	await _frames(5)
	var map_id := OS.get_environment("EXTREME_THEME_MAP")
	if map_id.is_empty():
		map_id = "padma_sky"
	var plane := OS.get_environment("EXTREME_THEME_PLANE")
	if not plane.is_empty():
		PlaneRig.set_plane(plane)
	var wait := float(OS.get_environment("EXTREME_MAP_WAIT")) if OS.get_environment("EXTREME_MAP_WAIT") != "" else 6.0
	var themes := OS.get_environment("EXTREME_THEMES")
	var list: Array = ["spring", "autumn", "winter", "monsoon", "ramadan", "eid"] if themes.is_empty() else Array(themes.split(","))
	var n := 120
	for theme: String in list:
		ExtremeMapsScript.override_theme = theme
		ExtremeMode.set_ride("plane")
		ExtremeMode.set_place("plane", map_id)
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(wait)
		await _shot("%d_theme_%s" % [n, theme])
		n += 1
		ExtremeMode.time_offset = 0.0
		GameManager.go_to_menu()
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.5)
	ExtremeMapsScript.override_theme = ""
	PlaneRig.set_plane("small")
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 4 video (EXTREME_VIDEO=phase4, with --write-movie): the plane's
## map cards, themes and garage, then a few seconds of each new map, the
## stunt plane's roll and two festival themes.
func _phase4_video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(1.5)
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		launch.call("_pick_ride", "plane")
		for id: String in ["padma_sky", "bay_sky", "dhaka_night_sky"]:
			launch.call("_pick_place", id)
			await _seconds(1.2)
		launch.call("_open_garage")
		for id: String in ["seaplane", "biplane", "stunt"]:
			launch.call("_pick_garage_ride", id)
			await _seconds(1.2)
		launch.call("_pick_garage_ride", "small")
		launch.call("_close_garage")
		await _seconds(0.6)
	home.queue_free()
	var runs := [["padma_sky", "", "seaplane"], ["sundarbans_sky", "", "small"], ["bay_sky", "", "biplane"],
			["storm_sky", "", "stunt"], ["dhaka_night_sky", "", "private"], ["padma_sky", "spring", "small"],
			["bay_sky", "eid", "stunt"]]
	for entry: Array in runs:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMapsScript.override_theme = str(entry[1])
		PlaneRig.set_plane(str(entry[2]))
		ExtremeMode.set_ride("plane")
		ExtremeMode.set_place("plane", str(entry[0]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(5.0)
		GameManager.go_to_menu()
	ExtremeMapsScript.override_theme = ""
	PlaneRig.set_plane("small")
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 5 (EXTREME_SHOTS=phase5): the car, bike and boat garages on the
## start screen, then a run on each chosen ride (nobody riding on it).
func _phase5_shots() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	ExtremeMode.set_difficulty("extreme")
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	var picks: Array = [] if OS.get_environment("EXTREME_P5_RUNS_ONLY") == "1" else [
		["car", "padma_bridge", [["race", "own"], ["suv", "blue"], ["pickup", "yellow"]]],
		["bike", "tea_garden", [["motorbike", "own"], ["motorbike", "red"]]],
		["boat", "kaptai_lake", [["speedboat", "own"], ["tug", "own"], ["launch", "own"], ["twin", "black"]]],
	]
	for entry: Array in picks:
		launch.call("_pick_ride", str(entry[0]))
		launch.call("_pick_place", str(entry[1]))
		await _seconds(1.2)
		await _shot("120_launch_%s" % entry[0])
		launch.call("_open_garage")
		for pick: Array in entry[2]:
			launch.call("_pick_garage_ride", str(pick[0]))
			launch.call("_pick_garage_paint", str(pick[1]))
			await _seconds(1.2)
			await _shot("121_garage_%s_%s_%s" % [entry[0], pick[0], pick[1]])
		launch.call("_close_garage")
	home.queue_free()
	var runs := [["car", "dhaka_city", "race", "red", "122_run_car"], ["bike", "tea_garden", "motorbike", "own", "123_run_bike"],
			["boat", "st_martin", "speedboat", "own", "124_run_boat_speed"], ["boat", "kaptai_lake", "launch", "own", "125_run_boat_launch"],
			["runner", "mustard", "", "", "126_run_runner"]]
	for entry: Array in runs:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		if str(entry[0]) != "runner":
			ExtremeGarageScript.select(str(entry[0]), str(entry[2]))
			ExtremeGarageScript.set_paint(str(entry[0]), str(entry[3]))
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(5.0)
		await _shot(str(entry[4]))
		GameManager.go_to_menu()
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 5 video (EXTREME_VIDEO=phase5): garages, then short runs on each
## ride, to hear the new sounds.
func _phase5_video() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	await _frames(3)
	var home := _home()
	await _seconds(1.5)
	home.call("_open_extreme")
	await _seconds(1.5)
	var launch: Node = home.get_node_or_null("ExtremeLaunch")
	if launch:
		for entry: Array in [["car", ["race", "sports", "suv"]], ["bike", ["motorbike"]], ["boat", ["speedboat", "tug", "launch"]]]:
			launch.call("_pick_ride", str(entry[0]))
			await _seconds(0.8)
			launch.call("_open_garage")
			for id: String in entry[1]:
				launch.call("_pick_garage_ride", id)
				await _seconds(1.0)
			launch.call("_close_garage")
	home.queue_free()
	# ride, map, garage pick, theme, seconds, curve time to start at (85 s
	# into the rain theme is a storm).
	var runs := [["car", "dhaka_city", "sports", "", 8.0, 6.0], ["bike", "tea_garden", "motorbike", "", 7.0, 6.0],
			["boat", "st_martin", "speedboat", "", 8.0, 6.0], ["boat", "haor", "tug", "rain", 8.0, 85.0],
			["plane", "bay_sky", "", "", 7.0, 6.0], ["runner", "firefly_village", "", "", 7.0, 6.0]]
	for entry: Array in runs:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		if not str(entry[2]).is_empty():
			ExtremeGarageScript.select(str(entry[0]), str(entry[2]))
		ExtremeMapsScript.override_theme = str(entry[3])
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = float(entry[5])
		await _start_run()
		await _autopilot(float(entry[4]))
		GameManager.go_to_menu()
	ExtremeMapsScript.override_theme = ""
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## Phase 5: how heavy each map is to draw (EXTREME_SHOTS=perf). Prints the
## draw calls, objects, triangles and lights in view for each map, so the
## heaviest maps can be made lighter before the phone test. The numbers count
## work, not speed: the cloud's software renderer says nothing about a phone's
## frame rate. EXTREME_PERF_LEVEL picks the graphics level (default high).
func _perf_survey() -> void:
	_settings()
	var level := OS.get_environment("EXTREME_PERF_LEVEL")
	if level.is_empty():
		level = "high"
	SaveManager.set_setting("graphics_quality", level)
	var only := OS.get_environment("EXTREME_PERF_ONLY")
	# ride, map, theme, curve time.
	var runs := [["car", "dhaka_city", "night", 6.0], ["plane", "dhaka_night_sky", "", 6.0],
		["car", "dhaka_city", "", 6.0], ["car", "karnaphuli_tunnel", "", 6.0], ["car", "padma_bridge", "", 6.0],
		["car", "marine_drive", "", 6.0], ["bike", "tea_garden", "", 6.0], ["boat", "st_martin", "", 6.0],
		["boat", "haor", "rain", 85.0], ["boat", "sundarbans_canal", "", 6.0], ["boat", "firefly_river", "", 6.0],
		["runner", "firefly_village", "", 6.0], ["plane", "bay_sky", "", 6.0], ["plane", "storm_sky", "", 6.0]]
	for entry: Array in runs:
		if not only.is_empty() and not only.split(",").has(str(entry[1])):
			continue
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMapsScript.override_theme = str(entry[2])
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = float(entry[3])
		await _start_run()
		await _autopilot(3.0)
		if not _out.is_empty():
			await _shot("perf_%s_%s%s" % [level, entry[1], ("_" + str(entry[2])) if not str(entry[2]).is_empty() else ""])
		var calls := 0.0
		var objects := 0.0
		var tris := 0.0
		var worst_calls := 0
		var frames := 0
		var left := 2.0
		while left > 0.0:
			await RenderingServer.frame_post_draw
			left -= get_process_delta_time()
			var c := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			calls += c
			worst_calls = maxi(worst_calls, c)
			objects += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME)
			tris += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)
			frames += 1
		var lights := 0
		var shadow_lights := 0
		for node: Node in get_tree().root.find_children("*", "Light3D", true, false):
			var light := node as Light3D
			if light.is_visible_in_tree() and light.light_energy > 0.01:
				lights += 1
				if light.shadow_enabled:
					shadow_lights += 1
		var particles := 0
		for node: Node in get_tree().root.find_children("*", "GPUParticles3D", true, false):
			particles += 1 if (node as Node3D).is_visible_in_tree() else 0
		for node: Node in get_tree().root.find_children("*", "CPUParticles3D", true, false):
			particles += 1 if (node as Node3D).is_visible_in_tree() else 0
		var meshes := get_tree().root.find_children("*", "MeshInstance3D", true, false).size()
		frames = maxi(frames, 1)
		if OS.get_environment("EXTREME_PERF_TOP") == "1":
			_print_heavy_meshes()
		print("PERF %s %s/%s theme=%s calls=%d worst=%d objects=%d tris=%dk lights=%d shadowed=%d particles=%d meshes=%d" % [
			level, entry[0], entry[1], entry[2], int(calls / frames), worst_calls, int(objects / frames),
			int(tris / frames / 1000.0), lights, shadow_lights, particles, meshes])
		GameManager.go_to_menu()
	ExtremeMapsScript.override_theme = ""
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## The meshes with the most triangles in the scene, grouped by what they are.
func _print_heavy_meshes() -> void:
	var groups := {}
	var counts := {}
	for node: Node in get_tree().root.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var tris := 0
		for i in mi.mesh.get_surface_count():
			var arrays: Array = mi.mesh.surface_get_arrays(i)
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				tris += (idx as PackedInt32Array).size() / 3
			else:
				tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		var key := mi.mesh.resource_path
		if key.is_empty():
			var owner_node: Node = mi.owner
			key = (owner_node.scene_file_path if owner_node != null and not owner_node.scene_file_path.is_empty() else str(mi.name))
		groups[key] = int(groups.get(key, 0)) + tris
		counts[key] = int(counts.get(key, 0)) + 1
	for node: Node in get_tree().root.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := node as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null or not mmi.is_visible_in_tree():
			continue
		var mesh: Mesh = mmi.multimesh.mesh
		var per := 0
		for i in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(i)
			var idx = arrays[Mesh.ARRAY_INDEX]
			if idx != null and (idx as PackedInt32Array).size() > 0:
				per += (idx as PackedInt32Array).size() / 3
			else:
				per += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
		var n := mmi.multimesh.visible_instance_count if mmi.multimesh.visible_instance_count >= 0 else mmi.multimesh.instance_count
		var key := "MM %s (%s)" % [mesh.resource_path if not mesh.resource_path.is_empty() else str(mmi.name), str(mmi.get_parent().name)]
		groups[key] = int(groups.get(key, 0)) + per * n
		counts[key] = int(counts.get(key, 0)) + n
	var keys := groups.keys()
	keys.sort_custom(func(a, b) -> bool: return int(groups[a]) > int(groups[b]))
	for i in mini(10, keys.size()):
		print("  HEAVY %dk tris x%d %s" % [int(groups[keys[i]]) / 1000, int(counts[keys[i]]), keys[i]])


## Phase 5 (speed) pictures (EXTREME_SHOTS=phase6): the settings with the
## graphics level, and runs with the speed numbers on.
func _phase6_shots() -> void:
	_settings()
	var festival: GDScript = load("res://scripts/family/festival.gd")
	festival.mark_story_seen(festival.get_today())
	ExtremeMode.set_fps(true)
	SaveManager.set_setting("graphics_quality", "high")
	await _frames(5)
	var home := _home()
	await _seconds(1.0)
	home.call("_open_extreme")
	await _seconds(2.0)
	var launch: Node = home.get_node("ExtremeLaunch")
	launch.call("_open_settings")
	await _seconds(0.8)
	await _shot("130_settings_quality")
	launch.call("_close_settings")
	home.queue_free()
	var runs := [["car", "dhaka_city", "night", "131_run_dhaka_night"], ["plane", "dhaka_night_sky", "", "132_run_dhaka_night_sky"],
		["car", "marine_drive", "", "133_run_marine_hdri"], ["boat", "st_martin", "", "134_run_st_martin_hdri"],
		["plane", "sajek_sky", "", "135_run_sajek_hdri"], ["bike", "tea_garden", "", "136_run_tea_hdri"]]
	for entry: Array in runs:
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMapsScript.override_theme = str(entry[2])
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = 6.0
		await _start_run()
		await _autopilot(4.0)
		await _shot(str(entry[3]))
		GameManager.go_to_menu()
	ExtremeMode.set_fps(false)
	ExtremeMapsScript.override_theme = ""
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## The photographed skies at each time of day (EXTREME_SHOTS=skies). With
## EXTREME_NO_HDRI=1 the same pictures show the old procedural sky.
func _sky_shots() -> void:
	_settings()
	SaveManager.set_setting("graphics_quality", "high")
	# ride, map, theme, curve time, name.
	var runs := [["car", "marine_drive", "auto", 6.0, "1_noon"], ["car", "marine_drive", "golden", 6.0, "2_golden"],
		["car", "marine_drive", "morning", 6.0, "3_dawn"], ["car", "marine_drive", "night", 6.0, "4_night"],
		["car", "marine_drive", "rain", 85.0, "5_storm"], ["plane", "sajek_sky", "auto", 6.0, "6_plane_noon"],
		["plane", "sajek_sky", "golden", 6.0, "7_plane_golden"], ["plane", "bay_sky", "night", 6.0, "8_plane_night"],
		["boat", "st_martin", "golden", 6.0, "9_boat_golden"], ["bike", "tea_garden", "fog", 6.0, "10_bike_fog"]]
	var only := OS.get_environment("EXTREME_SKY_ONLY")
	for entry: Array in runs:
		if not only.is_empty() and not only.split(",").has(str(entry[4])):
			continue
		get_tree().change_scene_to_file("res://tests/extreme_blank.tscn")
		await _seconds(0.3)
		ExtremeMapsScript.override_theme = str(entry[2])
		ExtremeMode.set_ride(str(entry[0]))
		ExtremeMode.set_place(str(entry[0]), str(entry[1]))
		ExtremeMode.time_offset = float(entry[3])
		await _start_run()
		await _autopilot(4.0)
		await _shot("sky_%s" % entry[4])
		GameManager.go_to_menu()
	ExtremeMapsScript.override_theme = ""
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride("car")
	get_tree().quit(0)


## What makes the plane's storm slow to draw (EXTREME_SHOTS=storm_probe):
## frame time with each kind of thing hidden in turn. On the cloud's software
## renderer frame time follows the pixels drawn, so it shows overdraw.
func _storm_probe() -> void:
	_settings()
	var level := OS.get_environment("EXTREME_PERF_LEVEL")
	SaveManager.set_setting("graphics_quality", "low" if level.is_empty() else level)
	var map := OS.get_environment("EXTREME_PROBE_MAP")
	if map.is_empty():
		map = "storm_sky"
	ExtremeMapsScript.override_theme = OS.get_environment("EXTREME_PROBE_THEME")
	ExtremeMode.set_ride("plane")
	ExtremeMode.set_place("plane", map)
	ExtremeMode.time_offset = 6.0
	await _start_run()
	await _autopilot(3.0)
	if not _out.is_empty():
		await _shot("probe_%s%s" % [map, OS.get_environment("EXTREME_PROBE_TAG")])
		var scale_env := OS.get_environment("EXTREME_PROBE_SCALE")
		if not scale_env.is_empty():
			get_viewport().scaling_3d_scale = float(scale_env)
			await _frames(3)
			await _shot("probe_%s%s_scale%s" % [map, OS.get_environment("EXTREME_PROBE_TAG"), scale_env])
	var root := get_tree().root
	# Every visible thing drawn with blending, by name.
	var seen := {}
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		var gi := node as GeometryInstance3D
		if not gi.is_visible_in_tree():
			continue
		var blended := false
		if gi.material_override is BaseMaterial3D and (gi.material_override as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			blended = true
		if gi.material_override is ShaderMaterial:
			blended = true
		var mesh: Mesh = null
		if gi is MeshInstance3D:
			mesh = (gi as MeshInstance3D).mesh
		elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh:
			mesh = (gi as MultiMeshInstance3D).multimesh.mesh
		elif gi is CPUParticles3D:
			mesh = (gi as CPUParticles3D).mesh
		if mesh:
			for i in mesh.get_surface_count():
				var m := mesh.surface_get_material(i)
				if m is BaseMaterial3D and (m as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					blended = true
				if m is ShaderMaterial:
					blended = true
		if gi is MeshInstance3D:
			for i in (gi as MeshInstance3D).get_surface_override_material_count():
				var om := (gi as MeshInstance3D).get_surface_override_material(i)
				if om is BaseMaterial3D and (om as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
					blended = true
		var key := "%s %s (%s)%s" % [gi.get_class(), str(gi.name).rstrip("0123456789@"), str(gi.get_parent().name).rstrip("0123456789@"), " BLEND" if blended else ""]
		seen[key] = int(seen.get(key, 0)) + 1
	var keys := seen.keys()
	keys.sort()
	for k in keys:
		if str(k).ends_with("BLEND") or str(k).begins_with("CPUParticles") or str(k).begins_with("GPUParticles"):
			print("  DRAWN x%d %s" % [seen[k], k])
	print("PROBE live (running) %.1f ms" % await _frame_ms())
	var cpu := 0.0
	var phys := 0.0
	var worst := 0.0
	for i in 60:
		await get_tree().process_frame
		var p := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		cpu += p
		phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		worst = maxf(worst, p)
	print("PROBE cpu process %.2f ms (worst %.2f) physics %.2f ms objects=%d nodes=%d" % [cpu / 60.0, worst, phys / 60.0,
		Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	# Freeze the run (drawing goes on) so nothing is freed while we measure.
	get_tree().paused = true
	print("PROBE base %.1f ms" % await _frame_ms())
	var env: Environment = get_viewport().world_3d.environment if get_viewport().world_3d.environment else null
	if env == null:
		var we := get_tree().get_first_node_in_group("world_environment")
		if we == null:
			for n in root.find_children("*", "WorldEnvironment", true, false):
				we = n
		if we:
			env = (we as WorldEnvironment).environment
	var groups := {
		"particles": func(n: Node) -> bool: return n is CPUParticles3D or n is GPUParticles3D,
		"map_dress": func(n: Node) -> bool: return n is GeometryInstance3D and str(n.get_parent().name).begins_with("MapDress"),
		"sky_clouds": func(n: Node) -> bool: return n is GeometryInstance3D and (str(n.name).contains("Cloud") or str(n.get_parent().name).contains("Cloud")),
		"cloud_sea": func(n: Node) -> bool: return str(n.name).begins_with("CloudSea"),
		"hazards": func(n: Node) -> bool: return n is GeometryInstance3D and n.get_parent() != null and str(n.get_parent().get_parent().name if n.get_parent().get_parent() else "").contains("Obstacle"),
	}
	for gname: String in groups:
		var hidden: Array = []
		for n: Node in root.find_children("*", "Node3D", true, false):
			if is_instance_valid(n) and (groups[gname] as Callable).call(n) and (n as Node3D).visible:
				(n as Node3D).visible = false
				hidden.append(n)
		print("PROBE without %s (%d hidden) %.1f ms" % [gname, hidden.size(), await _frame_ms()])
		for n: Node3D in hidden:
			if is_instance_valid(n):
				n.visible = true
	if env:
		var fog := env.fog_enabled
		env.fog_enabled = false
		print("PROBE without fog %.1f ms" % await _frame_ms())
		env.fog_enabled = fog
		var vf := env.volumetric_fog_enabled
		print("  env: fog=%s volumetric=%s glow=%s ssao=%s tonemap=%d bg=%d" % [fog, vf, env.glow_enabled, env.ssao_enabled, env.tonemap_mode, env.background_mode])
		var glow := env.glow_enabled
		env.glow_enabled = false
		print("PROBE without glow %.1f ms" % await _frame_ms())
		env.glow_enabled = glow
	var blend_hidden: Array = []
	for n: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if str(n.name).begins_with("Map_storm_cloud") or str(n.get_parent().name).begins_with("Prop_storm_puff"):
			(n as Node3D).visible = false
			blend_hidden.append(n)
	print("PROBE without storm clouds+puffs (%d) %.1f ms" % [blend_hidden.size(), await _frame_ms()])
	for n: Node3D in blend_hidden:
		n.visible = true
	var cam := get_viewport().get_camera_3d()
	if cam:
		print("  camera far=%.0f fov=%.0f" % [cam.far, cam.fov])
	get_tree().paused = false
	GameManager.go_to_menu()
	ExtremeMapsScript.override_theme = ""
	get_tree().quit(0)


func _frame_ms() -> float:
	for i in 5:
		await RenderingServer.frame_post_draw
	var start := Time.get_ticks_usec()
	var frames := 0
	while frames < 20:
		await RenderingServer.frame_post_draw
		frames += 1
	return float(Time.get_ticks_usec() - start) / 1000.0 / frames
