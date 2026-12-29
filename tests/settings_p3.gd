extends Node
## Pictures, films and checks of the settings, the first-time hands, the pause menu and the ways about
## the game (P3 scene 13).
##   SET_DIR=<folder> SET_WANT=pages|games|run|village|rules|pause|fit|cost|film|first_film  SET_LEVEL=low|medium|high
##   godot --path . --resolution 1600x900 res://tests/settings_p3.tscn

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const SettingsPopup = preload("res://scripts/ui/settings_popup.gd")
const AboutPopup = preload("res://scripts/ui/about_popup.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _page: Control
var _frame: SubViewport
var _passed: int = 0
var _failed: int = 0


func _env(key: String, other: String) -> String:
	return OS.get_environment(key) if OS.has_environment(key) else other


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_run.call_deferred()


func _run() -> void:
	# Stay over the scene changes.
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	process_mode = Node.PROCESS_MODE_ALWAYS
	GraphicsSettings.set_level(_env("SET_LEVEL", "high"))
	GraphicsSettings.apply_rendering(root)
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	seed(13)
	for want in _env("SET_WANT", "rules").split(","):
		await call("_" + want)
	_drop()
	await _wait(0.3)
	print("settings_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(what: String, ok: bool, more: Variant = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("CHECK FAIL: ", what, " ", more)


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true).timeout


func _shot(shot_name: String) -> void:
	if not OS.has_environment("SET_DIR"):
		return
	await RenderingServer.frame_post_draw
	(_frame if _frame else get_viewport()).get_texture().get_image().save_png("%s/%s%s.png" % [OS.get_environment("SET_DIR"), OS.get_environment("SET_TAG"), shot_name])


func _drop() -> void:
	if is_instance_valid(_page):
		_page.free()


func _show(node: Control) -> Control:
	_drop()
	_page = node
	(_frame if _frame else get_tree().root).add_child(node)
	return node


func _back_key() -> void:
	for down: bool in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = down
		Input.parse_input_event(key)


func _tap_at(at: Vector2) -> void:
	at *= Vector2(get_tree().root.size) / get_tree().root.get_visible_rect().size
	for down: bool in [true, false]:
		var tap := InputEventMouseButton.new()
		tap.button_index = MOUSE_BUTTON_LEFT
		tap.pressed = down
		tap.position = at
		tap.global_position = at
		Input.parse_input_event(tap)
		await get_tree().process_frame


func _find(node_name: String) -> Control:
	return _page.find_child(node_name, true, false) as Control


func _press(node_name: String) -> void:
	(_find(node_name) as Button).pressed.emit()


# =============================================================================
# Pictures
# =============================================================================

func _pages() -> void:
	_show(SettingsPopup.new())
	await _wait(2.8)
	await _shot("01_settings")
	_press("About")
	await _wait(0.8)
	await _shot("02_about")
	_page.get_node("About").call("close")
	await _wait(0.4)
	var in_run := SettingsPopup.new()
	in_run.in_run = true
	_show(in_run)
	await _wait(0.8)
	await _shot("03_settings_in_run")


## The first time of every game: where to listen, then what to touch.
func _games() -> void:
	Tutorial.force_on = true
	var pools := {"join": ["02_ba", "03_ta", "25_nun", "28_ya", "12_sin"], "door": ["mq_01", "mq_02", "mq_03", "mq_04"], "factory": ["02_ba^fatha", "02_ba^kasra", "02_ba^damma", "03_ta^fatha", "03_ta^kasra", "03_ta^damma"]}
	var only := _env("SET_GAMES", "")
	for id: String in MissionScreen.ACTIVITIES:
		if not only.is_empty() and not only.split(",").has(id):
			continue
		Tutorial.reset_all()
		var game := Control.new()
		game.set_script(load(MissionScreen.ACTIVITIES[id]))
		var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
		if id in ["join", "morph", "jtrain", "missing", "separate", "bridge", "family", "wrongjoin"]:
			pool.assign(pools["join"])
		elif id in ["door", "path", "stars", "mqtrain", "mqseparate"]:
			pool.assign(pools["door"])
		elif id in ["factory", "compare", "road", "missingh", "wrongmark", "selfread", "pair"]:
			pool.assign(pools["factory"])
		game.set("pool_override", pool)
		game.set("mission_mode", true)
		game.set("activity_id", id)
		game.set("frame_title", "প্রথমবার")
		_show(game)
		await _wait(1.6)
		await _shot("g_%s_1" % id)
		await _wait(3.0)
		await _shot("g_%s_2" % id)
	Tutorial.force_on = false


func _start_run(first: bool = false) -> void:
	SaveManager.set_setting("letters_tutorial_done", not first)
	SaveManager.set_setting("weather_choice", "sun")
	GameManager.current_mode = "listen"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 1
	ListenManager.mission_run = {"id": "w1_m02", "title": "হাটে পার্সেল পৌঁছাও", "kind": "delivery", "focus": ["23_lam", "03_ta"], "earlier": ["01_alif", "02_ba"],
		"config": {"lanes": 3, "correct_needed": 6, "speed": 8.5, "gate_gap": 60.0, "similar_chance": 0.3, "review_earlier": true, "with_earlier": true}}
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await _wait(2.0)


func _hud() -> Control:
	for node in get_tree().root.find_children("*", "Control", true, false):
		if node.get_script() == load("res://scripts/ui/listen_hud.gd"):
			return node
	return null


func _menu() -> CanvasLayer:
	for node in get_tree().root.find_children("*", "CanvasLayer", true, false):
		if node.get_script() == load("res://scripts/ui/pause_menu.gd"):
			return node
	return null


# =============================================================================
# The run
# =============================================================================

func _run_first() -> void:
	_drop()
	Tutorial.force_on = true
	Tutorial.reset_all()
	await _start_run(true)
	var hud := _hud()
	var wait := 0.0
	while hud.get_node_or_null("FirstTime") == null and wait < 12.0:
		await _wait(0.2)
		wait += 0.2
	var hint := hud.get_node_or_null("FirstTime") as Control
	_check("first run: a hand shows how to steer", hint != null)
	if hint:
		var all: Rect2 = hint.call("pointed")
		await _wait(0.5)
		await _shot("30_run_steer")
		var cards: Array = hud.get("_cards")
		_check("first run: it goes under all three letters, not under one", all.size.x > (cards[2] as Control).position.x - (cards[0] as Control).position.x, all)
		_check("first run: it can be skipped", hint.find_child("Skip", true, false) != null)
		ListenManager.request_lane(0)
		await _wait(0.5)
		_check("first run: after the first steering it has gone for good", hud.get_node_or_null("FirstTime") == null and Tutorial.seen("way_steer"))
	Tutorial.force_on = false
	get_tree().current_scene.queue_free()
	await _wait(0.2)


func _pause() -> void:
	_drop()
	MissionSession.clear()
	MissionSession.start(Curriculum.mission("w1_m02"), [] as Array[String])
	MissionSession.step = "run"
	MissionSession.awaiting_run = true
	await _start_run()
	await _wait(2.0)
	var stars := JSON.stringify(SaveManager.get_setting(Journey.KEY))
	GameManager.pause_game()
	await _wait(0.6)
	var menu := _menu()
	await _shot("40_pause")
	var names := ["Resume", "Restart", "Sound", "Map", "Home"]
	_check("pause: five ways", names.all(func(n: String) -> bool: return menu.find_child(n, true, false) != null))
	var before := [GameManager.distance, GameManager.play_time, ListenManager.get_correct_count()]
	await _wait(1.0)
	_check("pause: nothing moves on", [GameManager.distance, GameManager.play_time, ListenManager.get_correct_count()] == before)
	(menu.find_child("Sound", true, false) as Button).pressed.emit()
	await _wait(0.5)
	await _shot("41_pause_sound")
	_check("pause: the sound opens over it", menu.get("_over") != null)
	(menu.get("_over") as Control).call("close")
	await _wait(0.5)
	for way: Array in [["Restart", "নতুন করে"], ["Map", "মানচিত্রে"], ["Home", "বাড়ি"]]:
		(menu.find_child(way[0], true, false) as Button).pressed.emit()
		await _wait(0.5)
		var ask := menu.get("_over") as Control
		if way[0] == "Home":
			await _shot("42_pause_ask")
		_check("pause: %s asks first" % way[0], ask != null and ask.name == &"ConfirmPopup" and GameManager.current_state == GameManager.GameState.PAUSED)
		(ask.find_child("No", true, false) as Button).pressed.emit()
		await _wait(0.4)
		_check("pause: %s: \"no\" stays in the run" % way[0], GameManager.current_state == GameManager.GameState.PAUSED and MissionSession.is_active())
	_back_key()
	await _wait(0.5)
	_check("pause: Back plays on from the same place", GameManager.is_playing() and not get_tree().paused and GameManager.distance >= float(before[0]) and GameManager.distance < float(before[0]) + 20.0, GameManager.distance)
	_check("pause: the menu has gone", not menu.visible)
	# The phone takes the screen away.
	GameManager.notification(NOTIFICATION_APPLICATION_PAUSED)
	await _wait(0.3)
	_check("another app: the run waits at the pause menu", GameManager.current_state == GameManager.GameState.PAUSED and menu.visible)
	# Restart: twice tapped, once done.
	var old := get_tree().current_scene
	(menu.find_child("Restart", true, false) as Button).pressed.emit()
	await _wait(0.4)
	var yes := (menu.get("_over") as Control).find_child("Yes", true, false) as Button
	yes.pressed.emit()
	yes.pressed.emit()
	await _wait(3.0)
	_check("restart: a new run of the same mission", get_tree().current_scene != old and GameManager.is_playing() and ListenManager.is_mission_run() and ListenManager.get_correct_count() == 0 and not get_tree().paused)
	# The map.
	GameManager.pause_game()
	await _wait(0.4)
	menu = _menu()
	(menu.find_child("Map", true, false) as Button).pressed.emit()
	await _wait(0.4)
	((menu.get("_over") as Control).find_child("Yes", true, false) as Button).pressed.emit()
	await _wait(3.5)
	var hub := get_tree().current_scene.find_child("HomeHub", true, false)
	_check("map: the map of this World is open", hub != null and hub.has_node("JourneyMap") and str(hub.get_node("JourneyMap").get("world_id")) == "letters" and not get_tree().paused)
	_check("map: the mission is not half open", not MissionSession.is_active() and not hub.has_node("Mission"))
	# Home.
	MissionSession.start(Curriculum.mission("w1_m02"), [] as Array[String])
	MissionSession.awaiting_run = true
	await _start_run()
	GameManager.pause_game()
	await _wait(0.4)
	menu = _menu()
	(menu.find_child("Home", true, false) as Button).pressed.emit()
	await _wait(0.4)
	((menu.get("_over") as Control).find_child("Yes", true, false) as Button).pressed.emit()
	await _wait(3.0)
	hub = get_tree().current_scene.find_child("HomeHub", true, false)
	_check("home: home, and nothing over it", hub != null and not hub.has_node("JourneyMap") and not hub.has_node("Mission") and not get_tree().paused)
	_check("leaving a run changes no star", JSON.stringify(SaveManager.get_setting(Journey.KEY)) == stars)
	get_tree().current_scene.queue_free()
	await _wait(0.2)


# =============================================================================
# The village
# =============================================================================

func _village() -> void:
	Tutorial.force_on = true
	Tutorial.reset_all()
	var village := Control.new()
	village.set_script(load("res://scripts/ui/my_village.gd"))
	_show(village)
	await _wait(2.5)
	var first := village.get("_teaching") as Control
	_check("village: the first visit shows how to walk", first != null and first.part() == 0)
	if first == null:
		Tutorial.force_on = false
		return
	await _shot("50_village_walk")
	var world: Node = village.get("_view").world
	var from: Vector3 = world.hero.position
	var root: Control = village.get("_root")
	await _tap_at(root.global_position + (first.call("pointed") as Rect2).get_center() * root.scale.x)
	await _wait(1.6)
	_check("village: a touch where the hand is: the hero walks", (world.hero.position as Vector3).distance_to(from) > 0.8 and first.part() == 1, first.part())
	await _shot("51_village_touch")
	for i in 12:   # (the two are still walking)
		if first.part() != 1:
			break
		await _tap_at(root.global_position + (first.call("pointed") as Rect2).get_center() * root.scale.x)
		await _wait(0.4)
	_check("village: then touching, then looking round", first.part() == 2, first.part())
	await _shot("52_village_look")
	village.get("_view").set("turn", 0.4)
	await _wait(0.4)
	_check("village: then it has gone for good", not is_instance_valid(first) and Tutorial.seen("way_village"))
	Tutorial.force_on = false


# =============================================================================
# Rules
# =============================================================================

func _rules() -> void:
	# 1 Three sounds, each on its own, kept.
	_show(SettingsPopup.new())
	await _wait(0.6)
	var bus := func(bus_name: String) -> float:
		var i := AudioServer.get_bus_index(bus_name)
		return 0.0 if AudioServer.is_bus_mute(i) else snappedf(db_to_linear(AudioServer.get_bus_volume_db(i)), 0.01)
	for one: Array in [["Voice", "Voice", ["SFX", "Doel"]], ["Game", "SFX", ["Voice", "Doel"]], ["DoelSound", "Doel", ["Voice", "SFX"]]]:
		var others: Array = (one[2] as Array).map(func(b: String) -> float: return bus.call(b))
		var slide := _find(one[0])
		slide.call("_show", 0.5)
		slide.emit_signal("changed", 0.5)
		_check("sound: %s at a half, the others as before" % one[0], absf(bus.call(one[1]) - 0.5) < 0.02 and (one[2] as Array).map(func(b: String) -> float: return bus.call(b)) == others, bus.call(one[1]))
	_find("Game").emit_signal("changed", 0.0)
	_check("sound: the game silent, the lesson and Doel heard", bus.call("SFX") == 0.0 and bus.call("Music") == 0.0 and bus.call("Voice") > 0.4 and bus.call("Doel") > 0.4)
	_find("Voice").emit_signal("changed", 0.02)
	_check("sound: nearly nothing is off", bus.call("Voice") == 0.0)
	SaveManager.set_setting("voice_volume", 0.0)
	SaveManager.set_setting("doel_volume", 0.5)
	AudioManager.call("_apply_saved_settings")
	_check("sound: after a new start it is as it was left", bus.call("Voice") == 0.0 and absf(bus.call("Doel") - 0.5) < 0.02 and not AudioManager.is_sfx_enabled())
	SaveManager.clear_setting("doel_volume")
	SaveManager.set_setting("voice_volume", 0.7)
	AudioManager.call("_apply_saved_settings")
	_check("sound: in an old save Doel is as loud as the voices were", absf(bus.call("Doel") - 0.7) < 0.02)
	AudioManager.set_game_volume(1.0)
	_check("sound: Doel speaks on her own channel", true if VoiceLines.play("right_1") <= 0.0 else (get_tree().root.get_node("DoelVoice") as AudioStreamPlayer).bus == &"Doel")
	VoiceLines.stop()

	# 2 A listening game while the lessons are silent.
	AudioManager.set_voice_volume(0.0)
	var game := Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES["fishing"]))
	game.set("pool_override", ["01_alif", "02_ba", "24_mim"] as Array[String])
	game.set("mission_mode", true)
	_show(game)
	await _wait(0.8)
	_check("silent lessons: the game offers to switch them on", _find("SoundOn") != null)
	await _shot("60_sound_on")
	_press("SoundOn")
	await _wait(0.2)
	_check("silent lessons: one tap and they are heard", AudioManager.get_voice_volume() > 0.9 and _find("SoundOn") == null)

	# 3 Pictures.
	_show(SettingsPopup.new())
	await _wait(0.4)
	for level in ["low", "high"]:
		_press("Pick_" + level)
		_check("pictures: %s is kept" % level, str(SaveManager.get_setting(GraphicsSettings.SETTING_KEY)) == level)
	# 4 About: true and complete.
	_press("About")
	await _wait(0.4)
	var about := _page.get_node("About")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	_check("about: the version is the one that is exported", presets.is_empty() or presets.contains("version/name=\"%s\"" % AboutPopup.VERSION))
	(about.find_child("Thanks", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("about: the thanks open", about.has_node("Credits"))
	_back_key()
	await _wait(0.4)
	_check("about: Back closes one page", is_instance_valid(about) and not about.has_node("Credits"))
	_back_key()
	await _wait(0.4)
	_check("about: and then the next", not _page.has_node("About") and not _page.is_queued_for_deletion())

	# 5 The hand of the first time.
	Tutorial.force_on = true
	Tutorial.reset_all()
	await _first_time_rules()
	Tutorial.force_on = false

	# 6 Leaving a mission half-way.
	await _leaving_rules()


func _new_game(id: String) -> Control:
	var game := Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[id]))
	game.set("pool_override", ["01_alif", "02_ba", "24_mim", "23_lam"] as Array[String])
	game.set("mission_mode", true)
	game.set("activity_id", id)
	return _show(game)


func _first_time_rules() -> void:
	# The hand visits every choice, not the right one more often.
	var visits := {}
	var game := _new_game("detective")
	await _wait(0.6)
	var first := game.get("_first_hand") as Control
	_check("first time: a hand, at the speaker first", first != null and first.part() == 0 and (first.call("pointed") as Rect2).intersects(game.call("_on_board", game.get("_again"))))
	first.go_on()
	var places: Array = []
	for i in 390:
		await get_tree().process_frame
		first.set("_t", float(i) * 0.1)
		if first.part() == 1:
			places = game.call("_first_places")
			var at := (first.call("pointed") as Rect2).get_center()
			for k in places.size():
				if (places[k] as Rect2).get_center().distance_to(at) < 2.0:
					visits[k] = int(visits.get(k, 0)) + 1
	_check("first time: every choice as often as the others", visits.size() == places.size() and places.size() >= 2 and (visits.values().max() - visits.values().min()) <= 26, visits)
	_check("first time: nothing is counted while it shows", int(game.get("_mistakes")) == 0 and (game.get("_results") as Dictionary).is_empty())
	_press("Skip")
	await _wait(0.2)
	_check("first time: \"এড়িয়ে যাই\" ends it", not is_instance_valid(first) and Tutorial.seen("way_touch"))
	game = _new_game("hideseek")
	await _wait(0.5)
	_check("first time: not again for a game played the same way", not is_instance_valid(game.get("_first_hand")))
	game = _new_game("fishing")
	await _wait(0.5)
	_check("first time: but for another way of playing", is_instance_valid(game.get("_first_hand")))
	game = _new_game("fishing")
	await _wait(0.5)
	_check("first time: left without playing, it comes again", is_instance_valid(game.get("_first_hand")))
	game.call("_answer", "nothing")
	await _wait(0.2)
	_check("first time: the first try ends it", not is_instance_valid(game.get("_first_hand")) and Tutorial.seen("game_fishing"))
	Tutorial.reset_all()
	Tutorial.mark("game_fishing")
	game = _new_game("fishing")
	await _wait(0.4)
	_check("first time: who had seen this game before is not shown again", not is_instance_valid(game.get("_first_hand")))


func _leaving_rules() -> void:
	MissionSession.clear()
	for way in ["Back", "Close", "key"]:
		var screen := Control.new()
		screen.set_script(MissionScreen)
		screen.set("mission", Curriculum.mission("w1_m02"))
		var out := {"closed": 0, "home": 0}
		screen.connect("closed", func() -> void: out["closed"] += 1)
		screen.connect("home_requested", func() -> void: out["home"] += 1)
		_show(screen)
		await _wait(0.4)
		screen.call("_show_step", "practice")
		await _wait(0.3)
		if way == "key":
			_back_key()
		else:
			_press(way)
			_press(way)
		await _wait(0.4)
		_check("mission: %s half-way asks first, once" % way, screen.find_children("ConfirmPopup*", "", true, false).size() == 1 and out["closed"] == 0)
		await _shot("61_leave_mission")
		(screen.get_node("ConfirmPopup").find_child("No", true, false) as Button).pressed.emit()
		await _wait(0.4)
		_check("mission: %s: staying keeps the step" % way, MissionSession.step == "practice" and out["closed"] == 0 and not screen.has_node("ConfirmPopup"))
		if way == "key":
			_back_key()
		else:
			_press(way)
		await _wait(0.4)
		(screen.get_node("ConfirmPopup").find_child("Yes", true, false) as Button).pressed.emit()
		await _wait(0.6)
		_check("mission: %s: leaving leaves, once" % way, out["closed"] == 1 and out["home"] == (1 if way == "Close" else 0) and not MissionSession.is_active(), out)


# =============================================================================
# Shapes and cost
# =============================================================================

func _fit() -> void:
	_frame = SubViewport.new()
	_frame.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_frame)
	for box: Vector2i in [Vector2i(1600, 900), Vector2i(2400, 1080), Vector2i(1440, 1080)]:
		_frame.size = box
		_show(SettingsPopup.new())
		await _wait(1.6)
		_look_over("%s settings" % box)
		await _shot("fit_%dx%d" % [box.x, box.y])
		_press("About")
		await _wait(0.4)
		_look_over("%s about" % box)
		var in_run := SettingsPopup.new()
		in_run.in_run = true
		_show(in_run)
		await _wait(0.4)
		_look_over("%s settings in a run" % box)


func _look_over(where: String) -> void:
	var screen := Rect2(Vector2.ZERO, _frame.size).grow(1.0)
	var bad: Array[String] = []
	for label: Label in _page.find_children("*", "Label", true, false):
		if not label.is_visible_in_tree() or label.text.is_empty() or label.autowrap_mode != TextServer.AUTOWRAP_OFF:
			continue
		if not screen.encloses(label.get_global_rect()):
			bad.append("off the screen: " + label.text)
		if label.get_theme_font("font").get_multiline_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, label.get_theme_font_size("font_size")).x > label.size.x + 2.0:
			bad.append("too wide: " + label.text)
	_check(where, bad.is_empty(), bad)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	var start := Time.get_ticks_msec()
	_show(SettingsPopup.new())
	await RenderingServer.frame_post_draw
	print("OPEN settings %d ms" % (Time.get_ticks_msec() - start))
	await _wait(2.0)
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	while times.size() < 700:
		await get_tree().process_frame
		times.append((Time.get_ticks_usec() - last) / 1000.0)
		last = Time.get_ticks_usec()
	times.sort()
	print("COST settings draws %d tris %d median %.2f p95 %.2f ms textures %.0f MB" % [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), times[350], times[665], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
	for scene in ["res://scenes/game.tscn", "res://scenes/main_menu.tscn"]:
		_drop()
		start = Time.get_ticks_msec()
		SceneManager.change_scene(scene)
		await SceneManager.transition_finished
		print("CHANGE %s %d ms" % [scene, Time.get_ticks_msec() - start])


# =============================================================================
# The films
# =============================================================================

var _finger: Control


class Finger extends Control:
	var down: float = 0.0
	func _process(_delta: float) -> void:
		queue_redraw()
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 34.0 - 8.0 * down, Color(1, 1, 1, 0.55), true, -1.0, true)
		draw_arc(Vector2.ZERO, 34.0 - 8.0 * down, 0.0, TAU, 32, Color(0.05, 0.3, 0.2, 0.9), 4.0, true)


func _show_finger() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 90
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	_finger = Finger.new()
	_finger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_finger.position = Vector2(900, 700)
	layer.add_child(_finger)
	AudioManager.start_menu_music(0.5)


func _slide(to: Vector2, seconds: float = 0.45) -> void:
	var go := create_tween()
	go.tween_property(_finger, "position", to, seconds).set_trans(Tween.TRANS_SINE)
	await go.finished


func _touch(what: Variant, wait: float) -> void:
	var button := what as Button
	if button == null or not is_instance_valid(button):
		print("CHECK FAIL: film: no button ", what)
		return
	await _slide(button.get_global_rect().get_center())
	_finger.set("down", 1.0)
	button.button_down.emit()
	await _wait(0.1)
	button.button_up.emit()
	button.pressed.emit()
	_finger.set("down", 0.0)
	await _wait(wait)


func _any(node_name: String) -> Button:
	var found: Button = null
	for node in get_tree().root.find_children(node_name, "Button", true, false):
		if (node as Button).is_visible_in_tree() and not node.is_queued_for_deletion():
			found = node
	return found


func _pause_button() -> Button:
	for node in get_tree().root.find_children("*", "", true, false):
		if "_pause_btn" in node and node.get("_pause_btn") != null:
			return node.get("_pause_btn")
	return null


## The settings, the sounds each on its own, about, help; then a run that is paused and left.
func _film() -> void:
	_show_finger()
	for i in 4:
		Journey.complete(Curriculum.MISSIONS[i], 3)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _wait(2.5)
	await _touch(_any("Settings"), 2.4)
	var page := get_tree().current_scene.find_child("SettingsPopup", true, false) as Control
	for key in ["Voice", "Game", "DoelSound"]:
		var slide := page.find_child(key, true, false) as Control
		var from := slide.get_global_rect()
		await _slide(Vector2(from.end.x - 30.0, from.get_center().y), 0.4)
		for i in 30:
			var v := 1.0 - 0.6 * sin(PI * float(i + 1) / 30.0)
			slide.call("_show", v)
			slide.emit_signal("changed", v)
			_finger.position.x = from.position.x + from.size.x * (0.08 + 0.84 * v)
			await _wait(0.04)
		slide.emit_signal("released")
		await _wait(1.3)
	await _touch(_any("Pick_low"), 0.8)
	await _touch(_any("Pick_high"), 0.8)
	await _touch(_any("About"), 2.8)
	page.get_node("About").call("close")
	await _wait(0.6)
	await _touch(_any("Help"), 2.8)
	await _touch(_any("Next"), 2.6)
	await _touch(_any("Next"), 2.6)
	await _touch(_any("Done"), 1.0)
	MissionSession.start(Curriculum.mission("w1_m05"), [] as Array[String])
	MissionSession.awaiting_run = true
	await _start_run()
	await _wait(3.0)
	await _touch(_pause_button(), 1.6)
	await _touch(_any("Sound"), 1.6)
	(_menu().get("_over") as Control).call("close")
	await _wait(0.6)
	await _touch(_any("Resume"), 3.0)
	await _touch(_pause_button(), 1.0)
	await _touch(_any("Map"), 1.8)
	await _touch(_any("Yes"), 5.0)
	get_tree().current_scene.queue_free()


## A child who has never played: the welcome, the first letters, the first game, the first steering.
func _first_film() -> void:
	Tutorial.force_on = true
	Tutorial.reset_all()
	SaveManager.set_setting(Journey.KEY, {})
	_show_finger()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _wait(11.0)
	var tour := get_tree().root.find_child("CoachOverlay", true, false) as Control
	while is_instance_valid(tour) and not bool(tour.call("is_waiting_for_go")):
		await _wait(0.3)
	await _wait(3.4)
	var hub := get_tree().current_scene.find_child("HomeHub", true, false)
	await _slide((hub.get("_play") as Control).get_global_rect().get_center())
	tour.call("advance")
	await _wait(3.0)
	tour = get_tree().root.find_child("CoachOverlay", true, false) as Control
	while is_instance_valid(tour):
		await _wait(0.3)
	await _wait(17.0)
	var screen := hub.get_node("Mission") as Control
	screen.call("_next_step")
	await _wait(3.0)
	await _touch(_any("Go"), 6.5)
	var game: Control = screen.get("_activity")
	for i in 2:
		while bool(game.get("_round_locked")) or bool(game.call("_waiting_for_sound")):
			await _wait(0.3)
		await _wait(1.6)
		var right := str((game.get("_current") as Dictionary).get("correct", ""))
		var control: Control = game.call("_choice_control", right)
		if control:
			await _slide(control.get_global_rect().get_center())
		game.call("_answer", right)
		game.call("_round_done")
		await _wait(1.6)
	screen.queue_free()
	MissionSession.clear()
	await _start_run(true)
	var wait := 0.0
	while _hud().get_node_or_null("FirstTime") == null and wait < 12.0:
		await _wait(0.2)
		wait += 0.2
	await _wait(2.6)
	ListenManager.request_lane(2)
	await _wait(4.0)
	Tutorial.force_on = false
	get_tree().current_scene.queue_free()
