extends Node
## Tutorial check (not part of the game; left out of every export).
## Plays Doel's "how to play" tours with the game's own screens and checks
## them: each tour shows once, every lit thing is on the screen, the child's
## own last tap does the real thing, বাদ দাও ends a tour, the first time of
## a game shows the hand at once, and the grown-ups' "গেমের যাত্রা" lists all
## 17 Worlds. TUT_SHOTS=<dir> also saves a picture of every tour step.
## Prints one "CHECK" line per item and "tutorial_check: N passed, M failed".
## Run: xvfb-run -a godot --rendering-method gl_compatibility --path . \
##   --resolution 1600x900 res://tests/tutorial_check.tscn

const Tutorial = preload("res://scripts/learning/tutorial.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _passed: int = 0
var _failed: int = 0
var _shots: String = ""
var _shot_n: int = 0
var _keep: Dictionary = {}


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t).timeout


func _shot(label: String) -> void:
	if _shots.is_empty():
		return
	await RenderingServer.frame_post_draw
	_shot_n += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s.png" % [_shots, _shot_n, label])


func _fresh() -> void:
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.forget()
	MissionSession.clear()
	Tutorial.reset_all()


func _run() -> void:
	_shots = OS.get_environment("TUT_SHOTS")
	for key in [Journey.KEY, Rewards.KEY, Mastery.KEY, Tutorial.KEY]:
		_keep[key] = SaveManager.get_setting(key, {})
	SaveManager.set_setting("letters_tutorial_done", true)
	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	HeroProfile.call("save_profile", "bd_salwar", 1, "আয়েশা")
	_check_basics()
	_fresh()
	Tutorial.force_on = true
	await _check_home_tour()
	await _check_mission_tour()
	await _check_game_first_time()
	await _check_run_tour()
	await _check_map_tour()
	await _check_qaida_tour()
	Tutorial.force_on = false
	await _check_journey_screen()
	VoiceLines.stop()
	for key in _keep.keys():
		SaveManager.set_setting(str(key), _keep[key])
	Mastery.forget()
	print("tutorial_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check_basics() -> void:
	_check("tours are off in a test scene", not Tutorial.active())
	Tutorial.force_on = true
	_check("a test can turn the tours on", Tutorial.active())
	Tutorial.reset_all()
	_check("a tour not seen is due", Tutorial.due("home"))
	Tutorial.mark("home")
	_check("a seen tour is not due again", not Tutorial.due("home") and Tutorial.seen("home"))
	Tutorial.reset_all()
	_check("a grown-up can show every tour again", Tutorial.seen_count() == 0)
	Tutorial.force_on = false
	var missing: Array[String] = []
	var tour_lines := 0
	for row: Array in VoiceLines.all_lines():
		if str(row[0]).begins_with("tut_"):
			tour_lines += 1
			if str(row[1]).strip_edges().is_empty():
				missing.append(str(row[0]))
	_check("Doel's tour lines have their words (%d lines)" % tour_lines, tour_lines >= 25 and missing.is_empty(), str(missing))


## Every step's lit thing is on the board, and the tour reaches its end.
func _walk(tour: Control, name: String, expect_go: bool) -> void:
	var steps: Array = tour.get("steps")
	var off: Array[String] = []
	var board := Rect2(Vector2.ZERO, KidUI.BASE_SIZE).grow(4.0)
	var unknown: Array[String] = []
	for i in steps.size():
		await _seconds(0.45)
		if not is_instance_valid(tour):
			break
		var step: Dictionary = steps[i]
		if VoiceLines.text(str(step.get("line", ""))).is_empty():
			unknown.append(str(step.get("line", "")))
		var rect: Rect2 = tour.call("lit_rect")
		if step.has("target") and (rect.size == Vector2.ZERO or not board.encloses(rect)):
			off.append("%s:%s" % [str(step.get("line", "")), str(rect)])
		await _shot("%s_%d_%s" % [name, i + 1, str(step.get("line", ""))])
		if i < steps.size() - 1:
			tour.call("advance")
	_check("%s tour: %d steps, every line known" % [name, steps.size()], unknown.is_empty(), str(unknown))
	_check("%s tour: every lit thing is on the screen" % name, off.is_empty(), str(off))
	if is_instance_valid(tour):
		_check("%s tour: the last step %s" % [name, "waits for the child's own tap" if expect_go else "is Doel's"],
			bool(tour.call("is_waiting_for_go")) == expect_go)


func _check_home_tour() -> void:
	var menu := (load("res://scenes/main_menu.tscn") as PackedScene).instantiate()
	get_tree().root.add_child(menu)
	await _seconds(1.2)
	var hub := get_tree().root.find_child("HomeHub", true, false) as Control
	var tour := hub.get_node_or_null("CoachOverlay") as Control if hub else null
	_check("home: a child who has not played gets Doel's tour", tour != null)
	if tour == null:
		menu.queue_free()
		return
	await _walk(tour, "home", true)
	# The child's own tap on Play: the tour ends and the first mission opens.
	tour.call("advance")
	await _seconds(0.8)
	_check("home: the child's tap on Play starts the first mission", hub.find_child("MissionScreen*", true, false) != null or _mission_open())
	_check("home: the tour is seen (it does not come back)", Tutorial.seen("home") and not is_instance_valid(tour))
	VoiceLines.stop()
	# The ? button plays it again.
	for child in hub.get_children():
		if child.get_script() == MissionScreen:
			child.queue_free()
	MissionSession.clear()
	await _seconds(0.4)
	var help := hub.find_child("Help", true, false) as Button
	_check("home: Doel's ? button is there", help != null)
	if help:
		# Three small pages first; the tour is a button on the last one.
		help.pressed.emit()
		await _seconds(0.5)
		var pages := hub.get_node_or_null("HelpPopup")
		_check("home: the ? button opens the help pages", pages != null)
		for i in 2:
			(pages.find_child("Next", true, false) as Button).pressed.emit()
			await _seconds(0.2)
		(pages.find_child("Tour", true, false) as Button).pressed.emit()
		await _seconds(0.5)
		var again := hub.get_node_or_null("CoachOverlay")
		_check("home: help's last page plays the tour again", again != null)
		if again:
			var skip := again.find_child("Skip", true, false) as Button
			skip.pressed.emit()
			await _seconds(0.3)
			_check("home: এড়িয়ে যাই ends the tour", not is_instance_valid(again))
	menu.queue_free()
	await _seconds(0.4)


func _mission_open() -> bool:
	for node in get_tree().root.find_children("*", "Control", true, false):
		if node.get_script() == MissionScreen:
			return true
	return false


func _check_mission_tour() -> void:
	VoiceLines.stop()
	MissionSession.clear()
	var m := Curriculum.MISSIONS[0]
	MissionSession.start(m, [])
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", m)
	get_tree().root.add_child(screen)
	await _seconds(1.0)
	var tour := screen.get_node_or_null("CoachOverlay") as Control
	_check("mission: the first mission shows its steps first", tour != null)
	if tour:
		var steps: Array = tour.get("steps")
		_check("mission: three things, no lecture", steps.size() == 3, str(steps.size()))
		_check("mission: the letters wait for the tour", str(screen.get("_doel").get("last_line")) != "%s_intro" % str(m["id"]), str(screen.get("_doel").get("last_line")))
		await _walk(tour, "mission", false)
		tour.call("advance")
		await _seconds(0.6)
		_check("mission: after the tour the mission's story starts", str(screen.get("_doel").get("last_line")) == "%s_intro" % str(m["id"]), str(screen.get("_doel").get("last_line")))
	_check("mission: the tour is seen", Tutorial.seen("mission"))
	screen.queue_free()
	MissionSession.clear()
	VoiceLines.stop()
	await _seconds(0.4)


func _check_game_first_time() -> void:
	var game := Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES["fishing"])))
	var pool: Array[String] = ["01_alif", "02_ba", "24_mim"]
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("rounds_total", 2)
	game.set("activity_id", "fishing")
	game.set("intro_line", "act_fishing")
	get_tree().root.add_child(game)
	await _seconds(2.6)
	var gesture := game.find_child("Gesture", true, false)
	_check("game: the first time, the hand shows the move at once", gesture != null and float(gesture.get("hint_after")) < 3.1 and is_instance_valid(game.get("_first_hand")))
	_check("game: Doel says to do it like the hand", str(game.get("_doel").get("last_line")) in ["tut_watch_hand", "act_fishing"], str(game.get("_doel").get("last_line")))
	await _seconds(1.6)
	await _shot("game_first_fishing")
	_check("game: not seen before the child has tried", not Tutorial.seen("game_fishing"))
	(game.find_child("Skip", true, false) as Button).pressed.emit()
	_check("game: it is seen after the first time", Tutorial.seen("game_fishing"))
	game.queue_free()
	VoiceLines.stop()
	await _seconds(0.3)
	var again := Control.new()
	again.set_script(load(str(MissionScreen.ACTIVITIES["fishing"])))
	again.set("pool_override", pool)
	again.set("mission_mode", true)
	again.set("activity_id", "fishing")
	get_tree().root.add_child(again)
	await _seconds(0.8)
	var gesture2 := again.find_child("Gesture", true, false)
	_check("game: the next time the hand waits as usual", gesture2 != null and float(gesture2.get("hint_after")) > 3.0)
	again.queue_free()
	await _seconds(0.3)


func _check_run_tour() -> void:
	MissionSession.clear()
	var m := Curriculum.MISSIONS[0]
	MissionSession.start(m, [])
	MissionSession.step = "run"
	var screen := Control.new()
	screen.set_script(MissionScreen)
	screen.set("mission", m)
	get_tree().root.add_child(screen)
	await _seconds(0.8)
	var tour := screen.get_node_or_null("CoachOverlay") as Control
	_check("run: the first run card shows how to steer", tour != null)
	if tour:
		var steps: Array = tour.get("steps")
		_check("run: the hand swipes (left, right)", steps.size() >= 2 and str((steps[1] as Dictionary).get("gesture", "")) == "swipe")
		await _walk(tour, "run", true)
		var skip := tour.find_child("Skip", true, false) as Button
		skip.pressed.emit()
	_check("run: the tour is seen", Tutorial.seen("run"))
	screen.queue_free()
	MissionSession.clear()
	VoiceLines.stop()
	await _seconds(0.4)


func _check_map_tour() -> void:
	var map := Control.new()
	map.set_script(load("res://scripts/learning/journey_map.gd"))
	get_tree().root.add_child(map)
	await _seconds(1.0)
	var tour := map.get_node_or_null("CoachOverlay") as Control
	_check("map: the first map shows its tour", tour != null)
	if tour:
		await _walk(tour, "map", false)
		tour.call("advance")
		await _seconds(0.3)
	_check("map: the tour is seen", Tutorial.seen("map"))
	map.queue_free()
	VoiceLines.stop()
	await _seconds(0.4)


func _check_qaida_tour() -> void:
	var qaida := Control.new()
	qaida.set_script(load("res://scripts/learning/my_qaida.gd"))
	get_tree().root.add_child(qaida)
	await _seconds(1.0)
	var tour := qaida.get_node_or_null("CoachOverlay") as Control
	_check("qaida: the first My Qaida shows its tour", tour != null)
	if tour:
		var steps: Array = tour.get("steps")
		_check("qaida: lessons, a letter and a row's ▶", steps.size() >= 4, str(steps.size()))
		await _walk(tour, "qaida", false)
		tour.call("advance")
		await _seconds(0.3)
	_check("qaida: the tour is seen", Tutorial.seen("qaida"))
	qaida.queue_free()
	VoiceLines.stop()
	await _seconds(0.4)


func _check_journey_screen() -> void:
	var corner := Control.new()
	corner.set_script(load("res://scripts/ui/grown_up_corner.gd"))
	get_tree().root.add_child(corner)
	await _seconds(0.3)
	corner.call("_build")
	corner.call("_open_tools")
	await _seconds(0.5)
	var tile_found := false
	for node in corner.find_children("*", "Button", true, false):
		for label in node.find_children("*", "Label", true, false):
			if (label as Label).text == "গেমের যাত্রা":
				tile_found = true
	_check("grown-ups: a \"গেমের যাত্রা\" tile", tile_found)
	await _shot("grownups_corner")
	corner.call("_open_game_journey")
	await _seconds(0.8)
	var screen := corner.get_node_or_null("GameJourney") as Control
	_check("journey: the screen opens", screen != null)
	if screen == null:
		corner.queue_free()
		return
	var rows := screen.find_children("World_*", "", true, false)
	_check("journey: all 17 Worlds in order", rows.size() == Curriculum.WORLDS.size(), str(rows.size()))
	var first_status := (rows[0] as Node).find_child("Status", true, false) as Label if not rows.is_empty() else null
	_check("journey: World 1 shows open for children", first_status != null and first_status.text.contains("খোলা"), first_status.text if first_status else "")
	var last_status := (rows[rows.size() - 1] as Node).find_child("Status", true, false) as Label if not rows.is_empty() else null
	_check("journey: a World not made yet says so", last_status != null and last_status.text.contains("তৈরি হচ্ছে"))
	await _shot("journey_path")
	(rows[0] as Button).pressed.emit()
	await _seconds(0.4)
	var world_popup := screen.get_node_or_null("WorldPopup")
	_check("journey: a World tells its lesson", world_popup != null)
	var text_all := _text_of(world_popup) if world_popup else ""
	if world_popup:
		await _shot("journey_world")
		world_popup.free()
	for tab in ["steps", "tips"]:
		(screen.find_child("Tab_" + tab, true, false) as Button).pressed.emit()
		await _seconds(0.3)
		text_all += _text_of(screen)
		await _shot("journey_" + tab)
	for i in 6:
		screen.set("_open_tip", i)
		screen.call("show_tab", "tips")
		await _seconds(0.1)
		text_all += _text_of(screen)
	for want in ["১. পরিচয়", "৬. উৎসব", "শেখার নিয়ম", "বড়দের করণীয়", "ভুল করলে কীভাবে সাহায্য করবেন", "সবক ১", "আমার কায়দা", "১, ৩, ৭, ১৪ আর ৩০ দিন"]:
		_check("journey: has \"%s\"" % want, text_all.contains(want))
	Tutorial.mark("home")
	var again := screen.find_child("ShowToursAgain", true, false) as Button
	again.pressed.emit()
	_check("journey: the button shows Doel's tours again", Tutorial.seen_count() == 0)
	corner.queue_free()
	await _seconds(0.3)


func _text_of(node: Node) -> String:
	var out := ""
	for label in node.find_children("*", "Label", true, false):
		out += (label as Label).text + "\n"
	return out
