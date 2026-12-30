extends Node
## Batch 08.7: into the run of a level and out of it again, by the real screens (Home, level, curtain, 3D run, Home), as a player does it. A run that does not begin is what the owner met in 3.05: title, Doel, and nothing
## behind them, for ever.
##   RW_LEVELS=s3_l05,...  (all levels with a run when empty)  RW_PART=0/5  RW_WAYS=leave,win (short), tale,skip,home,map,again,language (all the ways a player can take), bumps_home, bumps_again (too many bumps, and one of the two buttons of that page: the owner in 3.05, 2026-12-30), broken (the run cannot be opened: a card offers it again), play (the whole run: every gate, its last card, the next step)
##   RW_SLOW=300  every frame takes at least so many ms (a slow phone, a busy computer)  RW_LANG=bn|en  RW_LEVEL=low|medium|high  RW_DIR=<pictures>
##   godot --path . res://tests/run_way.tscn        (headless works too, without pictures)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Past = preload("res://tests/learn_past.gd")
const JourneyMap = preload("res://scripts/learning/journey_map.gd")

var _passed := 0
var _failed := 0


func check(ok: bool, what: String) -> bool:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)
	return ok


func _ready() -> void:
	for one in OS.get_cmdline_user_args():      # (in a browser there is no environment: "-- RW_LEVELS=s3_l05 RW_WAYS=play")
		if one.begins_with("RW_") and "=" in one:
			OS.set_environment(one.get_slice("=", 0), one.get_slice("=", 1))
	_run.call_deferred()


func _process(_delta: float) -> void:
	if OS.has_environment("RW_SLOW"):
		OS.delay_msec(int(OS.get_environment("RW_SLOW")))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _until(what: Callable, seconds: float) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end:
		if what.call():
			return true
		await get_tree().process_frame
	return false


func _hub() -> Node:
	return get_tree().root.find_child("HomeHub", true, false)


func _in_run() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path.ends_with("game.tscn") and get_tree().get_first_node_in_group("player") != null and not SceneManager.get("_is_transitioning")


func _at_level() -> bool:
	var hub := _hub()
	return hub != null and hub.get_node_or_null("Mission") != null and not SceneManager.get("_is_transitioning")


func _shot(what: String) -> void:
	if OS.has_environment("RW_DIR"):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("RW_DIR").path_join(what + ".jpg"), 0.85)


func _home() -> void:
	get_tree().paused = false
	await _until(func() -> bool: return not SceneManager.get("_is_transitioning"), 5.0)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _until(func() -> bool: return _hub() != null, 5.0)
	await _wait(0.3)


## Taps "Go" as long as a card asks how one wants to ride (stages 1 and 2).
func _go_along() -> void:
	var hub := _hub()
	var screen := hub.get_node_or_null("Mission") if hub else null
	var go := screen.find_child("Go", true, false) as BaseButton if screen else null
	if go and go.is_visible_in_tree():
		go.pressed.emit()


func _comes(what: String, seconds: float = 9.0) -> bool:
	var end := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < end and not _in_run():
		_go_along()
		await _wait(0.25)
	return check(_in_run(), what)


func _run() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	SaveManager.set_setting("language", OS.get_environment("RW_LANG") if OS.has_environment("RW_LANG") else "bn")
	SaveManager.set_setting("letters_tutorial_done", true)
	preload("res://scripts/settings/graphics_settings.gd").set_level(OS.get_environment("RW_LEVEL") if OS.has_environment("RW_LEVEL") else "low")
	get_tree().current_scene = null
	var all: Array = Curriculum.STAGE1 + Curriculum.STAGE2 + Curriculum.STAGE3
	var part := OS.get_environment("RW_PART").split("/") if OS.has_environment("RW_PART") else PackedStringArray(["0", "1"])
	var want := OS.get_environment("RW_LEVELS").split(",", false)
	var ways := OS.get_environment("RW_WAYS").split(",") if OS.has_environment("RW_WAYS") else PackedStringArray(["leave", "win"])
	var with_run := all.filter(func(e: Dictionary) -> bool: return (e["steps"] as Array).has("run"))
	print("RUNS ", with_run.size(), " ", with_run.map(func(e: Dictionary) -> String: return e["id"]))
	var picked := with_run.filter(func(e: Dictionary) -> bool: return want.has(e["id"])) if not want.is_empty() else range(with_run.size()).filter(func(i: int) -> bool: return i % int(part[1]) == int(part[0])).map(func(i: int) -> Dictionary: return with_run[i])
	for entry: Dictionary in picked:
		var id := str(entry["id"])
		Past.fresh()
		for one: Dictionary in all.slice(0, all.find(entry)):
			Journey.complete(one, 3)
		MissionSession.clear()
		ListenManager.mission_result = {}
		Journey.keep_place(id, "run", {})
		await _home()
		_hub().call("_open_mission", entry)
		if not await _comes("%s: the run begins" % id):
			await _shot(id + "_stands_still")
			continue
		await _wait(1.5)
		await _shot(id + "_run")
		if ways.has("leave"):              # out of the run by its own menu, back into the level: it has to go on
			SceneManager.change_scene("res://scenes/main_menu.tscn")
			await _until(_at_level, 9.0)
			var again := await _comes("%s: left in the middle, the run begins once more" % id)
			await _wait(0.6)
			await _shot(id + ("_after_leaving" if again else "_STUCK"))
			if not again:
				continue
		if ways.has("win"):
			ListenManager.mission_result = {"stars": 3, "right": 6, "wrong": 0}
			SceneManager.change_scene("res://scenes/main_menu.tscn")
			await _until(_at_level, 9.0)
			await _wait(1.0)
			var steps: Array = entry["steps"]
			check(MissionSession.step == steps[steps.find("run") + 1], "%s: after the run comes %s, not %s" % [id, steps[steps.find("run") + 1], MissionSession.step])
			await _shot(id + "_next")
		for way: String in ways:
			if way in ["tale", "skip", "home", "map", "again", "language"]:
				await _by(way, entry)
			elif way == "broken":
				await _broken(entry)
			elif way in ["bumps_home", "bumps_again"]:
				await _bumps(way, entry)
			elif way == "play":
				await _play(entry)
	print("run_way: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(int(_failed > 0))


## One way of a player from the level's first page into the run.
func _by(way: String, entry: Dictionary) -> void:
	var id := str(entry["id"])
	MissionSession.clear()
	ListenManager.mission_result = {}
	Journey.forget_place(id)
	JourneyMap.return_to = "murakkab" if id.begins_with("s3") else ("joined" if id.begins_with("s2") else "letters")
	await _home()
	if way in ["tale", "skip"]:            # from the first step: the tale to its end, or its arrow
		_hub().call("_open_mission", entry)
		await _wait(2.0)
		var steps: Array = entry["steps"]
		var end := Time.get_ticks_msec() + 100000
		while not _in_run() and Time.get_ticks_msec() < end:
			if MissionSession.step == "run" and not SceneManager.get("_is_transitioning") and Time.get_ticks_msec() < end - 12000:
				end = Time.get_ticks_msec() + 12000
			_go_along()
			var screen := _hub().get_node_or_null("Mission") if _hub() else null
			var now: Variant = screen.get("_activity") if screen else null
			if is_instance_valid(now) and MissionSession.step != "run":
				if way == "skip" or steps.find(MissionSession.step) > 0 or not (now as Node).has_method("_play"):
					(now as Node).emit_signal("finished")
				elif (now as Node).get("_can_touch"):
					(now as Node).emit_signal("_touched", Vector2(800, 450))
			await _wait(0.5)
		if not check(_in_run(), "%s by %s: the run begins (step %s)" % [id, way, MissionSession.step]):
			await _shot("%s_%s_STUCK" % [id, way])
		return
	Journey.keep_place(id, "run", {})
	_hub().call("_open_mission", entry)
	if not await _comes("%s by %s: the run begins" % [id, way]):
		return
	await _wait(1.0)
	var menu := get_tree().current_scene.find_child("PauseMenu", true, false)
	GameManager.pause_game()
	await _wait(0.4)
	match way:
		"again":
			menu.call("_leave", "res://scenes/game.tscn")
			await _wait(0.8)
			await _comes("%s: from the pause, once more" % id)
			return
		"language":
			get_tree().change_scene_to_file.call_deferred("res://scenes/main_menu.tscn")
		"home":
			MissionSession.clear()
			menu.call("_leave", "res://scenes/main_menu.tscn")
		"map":
			GameManager.open_journey_map_on_menu = Curriculum.world_of(MissionSession.active)
			MissionSession.clear()
			menu.call("_leave", "res://scenes/main_menu.tscn")
	await _until(func() -> bool: return _hub() != null, 9.0)
	if way == "language":
		await _comes("%s: the language was changed in the run, it goes on" % id)
		return
	# As quick as a finger can be: the level is opened again while the curtain still goes up.
	await get_tree().process_frame
	_hub().call("_open_mission", entry)
	if not await _comes("%s: %s, and at once into the level again" % [id, way]):
		await _shot("%s_%s_STUCK" % [id, way])


var _facts := {}


## The whole run as a child plays it: hears, picks the way (the first gate wrong once), to the last card, taps it, and the next step stands there. What was seen on the way is written down.
func _play(entry: Dictionary) -> void:
	var id := str(entry["id"])
	MissionSession.clear()
	ListenManager.mission_result = {}
	JourneyMap.return_to = "murakkab" if id.begins_with("s3") else ("joined" if id.begins_with("s2") else "letters")
	Journey.keep_place(id, "run", {})
	await _home()
	_hub().call("_open_mission", entry)
	if not await _comes("%s: the run begins" % id, 25.0):
		return
	var asked: Array = []
	var right := [0]
	var wrong := [0]
	var said := [0]
	var on_answer := func(ok: bool, _a: int, _b: int) -> void:
		right[0] += int(ok)
		wrong[0] += int(not ok)
	ListenManager.answer_result.connect(on_answer)
	var last := {}
	var end := Time.get_ticks_msec() + 170000
	var slip := true
	var shot := false
	while Time.get_ticks_msec() < end and ListenManager.mission_result.is_empty():
		var q: Dictionary = ListenManager.get("_current_question")
		if not q.is_empty() and q != last:
			last = q
			asked.append(str(q.get("correct_id", "")))
			var lane := int(q.get("correct_lane", 1))
			if slip:
				lane = (lane + 1) % maxi(2, int((q.get("lanes", q.get("options", [0, 1])) as Array).size()))
				slip = false
			ListenManager.request_lane(lane)
		if ListenManager.is_letter_playing():
			said[0] += 1
		if not shot and asked.size() == 1 and get_viewport().get_camera_3d():
			shot = true
			await _wait(1.2)
			await _shot(id + "_run")
		await _wait(0.1)
	ListenManager.answer_result.disconnect(on_answer)
	var camera := get_viewport().get_camera_3d()
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	var seen := camera != null and hero != null and not camera.is_position_behind(hero.global_position) and get_viewport().get_visible_rect().has_point(camera.unproject_position(hero.global_position))
	check(not ListenManager.mission_result.is_empty(), "%s: the run comes to its end (%d gates, %d right, %d wrong)" % [id, asked.size(), right[0], wrong[0]])
	check(seen, id + ": the child is in the picture")
	check(said[0] > 0, id + ": the letters are heard")
	check(right[0] > 0 and wrong[0] > 0, "%s: right (%d) and wrong (%d) are told apart" % [id, right[0], wrong[0]])
	var wants: Array = (ListenManager.mission_run.get("focus", []) as Array) + (ListenManager.mission_run.get("earlier", []) as Array)
	check(asked.all(func(a: String) -> bool: return wants.has(a)), "%s: only what the level names is asked %s" % [id, asked])
	print("PLAYED %s ride %s place %s gates %d right %d wrong %d asked %s" % [id, MissionSession.ride, ListenManager.mission_run.get("town", "village"), asked.size(), right[0], wrong[0], asked])
	var on: Button = null
	for i in 80:
		on = get_tree().root.find_child("MissionContinue", true, false) as Button
		if on and on.is_visible_in_tree():
			break
		await _wait(0.25)
	if not check(on != null, id + ": the last card of the run"):
		return
	await _wait(0.8)
	on.pressed.emit()
	await _until(_at_level, 25.0)
	await _wait(2.0)
	var steps: Array = entry["steps"]
	check(MissionSession.step == steps[steps.find("run") + 1], "%s: after the run comes %s, not %s" % [id, steps[steps.find("run") + 1], MissionSession.step])
	await _shot(id + "_next")


## Bump after bump, till the page "দারুণ চেষ্টা!" comes, then its button by the finger.
func _bumps(way: String, entry: Dictionary) -> void:
	var id := str(entry["id"])
	MissionSession.clear()
	ListenManager.mission_result = {}
	JourneyMap.return_to = "murakkab" if id.begins_with("s3") else ("joined" if id.begins_with("s2") else "letters")
	Journey.keep_place(id, "run", {})
	await _home()
	_hub().call("_open_mission", entry)
	if not await _comes("%s: the run begins" % id):
		return
	await _wait(1.0)
	for i in 12:
		GameManager.consume_life()
		await _wait(0.05)
	var button: Button = null
	for i in 40:
		button = get_tree().root.find_child("Home" if way == "bumps_home" else "Main", true, false) as Button
		if button and button.is_visible_in_tree():
			break
		await _wait(0.2)
	if not check(button != null, id + ": the page after too many bumps"):
		return
	await _wait(0.8)
	await _shot(id + "_bumps")
	button.pressed.emit()
	if way == "bumps_again":
		await _wait(0.8)
		await _comes(id + ": once more after the bumps")
		return
	await _until(func() -> bool: return _hub() != null and not SceneManager.get("_is_transitioning"), 9.0)
	await _wait(3.0)
	await _shot(id + "_bumps_home")
	check(_hub() != null and _hub().get_node_or_null("Mission") == null and not MissionSession.is_active(), id + ": home means Home, not an empty level")
	check(str(Journey.place(id).get("step", "")) == "run", id + ": and the level waits at its run")
	_hub().call("_open_mission", entry)
	await _comes(id + ": the level goes on at its run")


## The scene of the run does not come: no empty screen, a card with "চলো", and then it goes on.
func _broken(entry: Dictionary) -> void:
	var id := str(entry["id"])
	MissionSession.clear()
	Journey.keep_place(id, "run", {})
	await _home()
	SceneManager.set("_is_transitioning", true)      # (as if somebody else changed the scene for ever)
	SceneManager.set("_going_to", "res://scenes/game.tscn")
	_hub().call("_open_mission", entry)
	await _wait(1.0)
	SceneManager.set("_is_transitioning", false)
	SceneManager.set("_going_to", "")
	var screen := _hub().get_node("Mission")
	var go: BaseButton = null
	for i in 40:
		go = screen.find_child("Go", true, false) as BaseButton
		if go:
			break
		await _wait(0.2)
	await _wait(0.6)
	await _shot(id + "_card")
	if check(go != null and not MissionSession.awaiting_run, id + ": a card offers the run again") :
		go.pressed.emit()
		await _comes(id + ": and it comes")
	check(Journey.stars(id) == 0 and (MissionSession.results.get("run", {}) as Dictionary).is_empty(), id + ": nothing was given for it")
