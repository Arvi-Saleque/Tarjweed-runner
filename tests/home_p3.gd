extends Node
## Pictures and a short film of the P3 home screen (not part of the game).
##   HOME_DIR=<folder> HOME_WANT=home,exit,places,rides,film,back,pages,use,cost
## ("pages": a picture of every popup; "use": what each one does; "cost": time and
## memory with each popup open, and after it is closed.)
##   godot --path . --resolution 1920x1080 res://tests/home_p3.tscn
## "back" also checks what the phone's Back does; the last line says how
## many checks passed. HOME_LEVEL=low|medium|high, HOME_HERO=<outfit>.

const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const RewardsPopup = preload("res://scripts/ui/rewards_popup.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")

var _dir: String
var _hub: Control
var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	_dir = OS.get_environment("HOME_DIR")
	_run.call_deferred()


func _run() -> void:
	var level := OS.get_environment("HOME_LEVEL")
	if not level.is_empty():
		GraphicsSettings.set_level(level)
	var outfit := OS.get_environment("HOME_HERO")
	HeroProfile.save_profile(outfit if not outfit.is_empty() else "bd_salwar", 1, "আয়েশা")
	for i in 3:
		Journey.complete(Curriculum.MISSIONS[i], 3 - (i % 2))
	var wants := OS.get_environment("HOME_WANT").split(",")
	for want in wants:
		await _open()
		match want:
			"home":
				await _wait(1.6)
				await _shot("home")
				await _wait(4.5)
				await _shot("home_calm")
			"exit":
				await _wait(1.0)
				_hub.call("_ask_exit")
				await _wait(1.2)
				await _shot("exit")
			"places":
				for place in ["maktab", "road", "field"]:
					var village := _hub.get("_village") as Node
					(_hub.get("_root") as Control).modulate.a = 0.0
					village.call("visit", place)
					await _wait(0.8)
					await _shot("place_" + place)
					village.call("come_home")
					await _wait(0.8)
			"rides":
				for mode in AdventureMode.MODES:
					AdventureMode.set_mode(mode)
					_hub.call("_refresh")
					await _wait(0.5)
					await _shot("ride_" + mode)
				AdventureMode.set_mode(AdventureMode.RUNNER)
			"film":
				await _film()
			"pages":
				await _pages()
			"cost":
				await _cost()
			"use":
				await _use()
				await _wipe_for_real()
			"back":
				await _back()
		_hub.queue_free()
		await _wait(0.2)
	print("home_p3: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _open() -> void:
	_hub = Control.new()
	_hub.set_script(load("res://scripts/ui/main_menu_screen.gd"))
	add_child(_hub)
	await _wait(0.1)
	_hub = _hub.get_node("HomeHub")


## Every page of scene 01, as a child or a parent opens it.
func _pages() -> void:
	await _wait(0.5)
	_hub.call("_toggle_rides")
	await _wait(1.3)
	await _shot("01b_ride")
	_hub.get_node("RidePopup").call("close")
	await _wait(0.4)
	_hub.call("_open_settings")
	await _wait(0.8)
	await _shot("01c_settings")
	var settings := _hub.get_node("SettingsPopup")
	(settings.find_child("About", true, false) as Button).pressed.emit()
	await _wait(0.7)
	await _shot("01c_about")
	settings.get_node("About").call("close")
	await _wait(0.4)
	(settings.find_child("Last", true, false) as Button).pressed.emit()
	await _wait(0.6)
	var corner := settings.get_node("GrownUpCorner")
	corner.get_node("Gate").call("_type", "5")
	await _wait(0.2)
	await _shot("01d_gate")
	_pass_gate(corner)
	await _wait(0.8)
	await _shot("01e_corner")
	for page: Array in [["_open_time", "time"], ["_open_speed", "speed"], ["_open_learning_settings", "learning"], ["_open_settings", "more"]]:
		corner.call(page[0])
		await _wait(0.6)
		await _shot("01e_" + str(page[1]))
		if page[1] == "more":
			corner.get_child(corner.get_child_count() - 1).call("_show_tab", 1)
			await _wait(0.3)
			await _shot("01e_more2")
			corner.get_child(corner.get_child_count() - 1).call("_show_tab", 2)
			await _wait(0.3)
			await _shot("01e_more3")
		corner.get_child(corner.get_child_count() - 1).call("close")
		await _wait(0.4)
	corner.call("_ask_wipe")
	await _wait(0.4)
	_pass_gate(corner)
	await _wait(0.6)
	await _shot("01e_wipe")
	corner.get_node("WipePopup").call("close")
	await _wait(0.4)
	corner.call("close")
	await _wait(0.4)
	settings.call("close")
	await _wait(0.4)
	_hub.call("_open_help")
	for i in 3:
		await _wait(1.4)
		await _shot("01g_help%d" % (i + 1))
		if i < 2:
			(_hub.get_node("HelpPopup").find_child("Next", true, false) as Button).pressed.emit()
	_hub.get_node("HelpPopup").call("close")
	await _wait(0.4)
	_hub.call("_open_rewards")
	await _wait(1.6)
	await _shot("01h_rewards")


## Types the right answer, as a parent does.
func _pass_gate(corner: Node) -> void:
	var gate := corner.get_node("Gate")
	gate.set("_typed", "")
	for digit in str(gate.get("_answer")):
		(gate.find_child("Key_%s" % digit, true, false) as Button).pressed.emit()
	(gate.find_child("Sure", true, false) as Button).pressed.emit()


## A child, then a parent, goes through all of scene 01.
func _film() -> void:
	var root := _hub.get("_root") as Control
	await _wait(2.6)
	await _tap(root.get_node("Right/Sound"), 0.9)
	await _tap(root.get_node("Right/Sound"), 0.9)
	await _tap((_hub.get("_badges") as Dictionary)["maktab"], 2.2)
	_back_key()
	await _wait(1.3)
	# A ride.
	await _tap(_hub.get("_ride_button"), 1.6)
	await _tap(_hub.get_node("RidePopup").find_child("Ride_boat", true, false), 2.2)
	# Settings.
	await _tap(root.get_node("Right/Settings"), 1.2)
	var settings := _hub.get_node("SettingsPopup")
	var voice := settings.find_child("Voice", true, false) as Control
	for i in 24:
		voice.call("_show", 1.0 - 0.45 * sin(PI * float(i + 1) / 24.0))
		await _wait(0.04)
	await _tap(settings.find_child("Pick_medium", true, false), 0.7)
	await _tap(settings.find_child("Pick_high", true, false), 0.7)
	await _tap(settings.find_child("About", true, false), 1.4)
	_back_key()
	await _wait(0.6)
	# The lock: one wrong answer, then the right one.
	await _tap(settings.find_child("Last", true, false), 1.0)
	var corner := settings.get_node("GrownUpCorner")
	var gate := corner.get_node("Gate")
	for key in ["Key_2", "Key_1", "Sure"]:
		await _tap(gate.find_child(key, true, false), 0.25)
	await _wait(0.8)
	for digit in str(gate.get("_answer")):
		await _tap(gate.find_child("Key_%s" % digit, true, false), 0.25)
	await _tap(gate.find_child("Sure", true, false), 1.5)
	# The parent corner.
	await _tap(corner.find_child("ToolsButton", true, false), 1.0)
	await _tap(corner.find_child("Tile_speed", true, false), 1.0)
	await _tap(corner.get_node("Choice").find_child("Pick_medium", true, false), 0.9)
	await _tap(corner.get_node("Choice").find_child("Done", true, false), 0.8)
	await _tap(corner.find_child("Tile_more", true, false), 1.0)
	await _tap(corner.get_node("MoreSettings").find_child("Pick_1", true, false), 1.0)
	_back_key()
	await _wait(0.6)
	await _tap(corner.find_child("Wipe", true, false), 0.8)
	gate = corner.get_node("Gate")
	for digit in str(gate.get("_answer")):
		await _tap(gate.find_child("Key_%s" % digit, true, false), 0.15)
	await _tap(gate.find_child("Sure", true, false), 1.8)
	await _tap(corner.get_node("WipePopup").find_child("Everything", true, false), 0.8)
	await _tap(corner.get_node("ConfirmPopup").find_child("No", true, false), 0.7)
	_back_key()
	await _wait(0.5)
	_back_key()
	await _wait(0.8)
	# Help and rewards.
	await _tap(root.get_node("Right/Help"), 2.6)
	await _tap(_hub.get_node("HelpPopup").find_child("Next", true, false), 2.6)
	await _tap(_hub.get_node("HelpPopup").find_child("Next", true, false), 2.8)
	await _tap(_hub.get_node("HelpPopup").find_child("Done", true, false), 0.8)
	await _tap(root.get_node("Left/Stars"), 3.0)
	_back_key()
	await _wait(0.8)
	# Out? No, on with the game.
	await _tap(root.get_node("Right/Exit"), 2.4)
	await _tap(_hub.get_node("ExitPopup").find_child("Stay", true, false), 1.0)
	await _tap(_hub.get("_play"), 2.0)
	AdventureMode.set_mode(AdventureMode.RUNNER)


## Presses a button as a finger does: down, a moment, up. The hand's place
## shows as a soft ring.
func _tap(button: Button, after: float, really: bool = true) -> void:
	var ring := ColorRect.new()
	var at := button.get_global_rect().get_center()
	var code := Shader.new()
	code.code = "shader_type canvas_item;\nvoid fragment() { float d = distance(UV, vec2(0.5)); COLOR = vec4(1.0, 1.0, 1.0, 0.55 * smoothstep(0.5, 0.44, d)); }"
	ring.material = ShaderMaterial.new()
	(ring.material as ShaderMaterial).shader = code
	ring.size = Vector2(70, 70)
	ring.position = at - ring.size * 0.5
	ring.z_index = 100
	add_child(ring)
	await _wait(0.18)
	button.button_down.emit()
	await _wait(0.16)
	button.button_up.emit()
	if really:
		button.pressed.emit()
	ring.queue_free()
	await _wait(after)


func _back_key() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_GO_BACK_REQUEST)


## The phone's Back: page by page home, then the question, never out.
func _back() -> void:
	await _wait(0.6)
	_check("the game does not close by itself on Back", not get_tree().quit_on_go_back)
	_back_key()
	await _wait(0.5)
	_check("Back at home asks first", _hub.has_node("ExitPopup"))
	_back_key()
	await _wait(0.5)
	_check("Back again stays in the game", not _hub.has_node("ExitPopup"))
	for page: Array in [["_open_qaida", "MyQaida"], ["_open_map", "JourneyMap"], ["_open_garage", "Garage"], ["_open_collection", "Collection"], ["_toggle_rides", "RidePopup"], ["_open_help", "HelpPopup"], ["_open_rewards", "RewardsPopup"], ["start_home_tour", "CoachOverlay"]]:
		_hub.call(page[0])
		await _wait(0.6)
		var opened := _hub.has_node(str(page[1]))
		_back_key()
		await _wait(0.6)
		if page[1] == "JourneyMap":
			# From a World's map Back goes to the islands first.
			_check("Back on the map: the islands", _hub.has_node("Worlds"))
			await _wait(0.4)
			_back_key()
			await _wait(0.8)
			_check("Back on the islands: home", not _hub.has_node("Worlds"))
		_check("Back closes %s only" % page[1], opened and not _hub.has_node(str(page[1])) and not _hub.has_node("ExitPopup"))
	# Settings lie over the grown-ups' corner: one Back, one page.
	_hub.call("_open_settings")
	await _wait(0.4)
	var first := _hub.get_node("SettingsPopup")
	(first.find_child("Last", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_back_key()
	await _wait(0.5)
	_check("Back at the sum opens nothing", not first.has_node("GrownUpCorner"))
	(first.find_child("Last", true, false) as Button).pressed.emit()
	await _wait(0.4)
	var corner := first.get_node("GrownUpCorner")
	_pass_gate(corner)
	await _wait(0.4)
	corner.call("_open_settings")
	await _wait(0.5)
	var pages := corner.get_child_count()
	_back_key()
	await _wait(0.6)
	_check("Back closes the settings, not the corner under them", is_instance_valid(corner) and corner.get_child_count() == pages - 1)
	_back_key()
	await _wait(0.6)
	_check("Back closes the corner", not is_instance_valid(corner) and is_instance_valid(first))
	_back_key()
	await _wait(0.6)
	_check("Back closes the settings page", not _hub.has_node("SettingsPopup") and not _hub.has_node("ExitPopup"))
	# A place: the camera goes there, and home again when the page closes.
	var stage := _hub.get("_stage") as Control
	var home: Vector3 = stage.get("camera").position
	for place in ["maktab", "road", "field"]:
		_hub.call("_open_place", place)
		await _wait(0.9)
		var near: Vector3 = stage.get("camera").position
		_check("%s: the camera goes there and the page opens" % place, near.distance_to(home) > 4.0 and _hub.call("_has_page"))
		_back_key()
		await _wait(1.2)
		_check("%s: back home, buttons shown" % place, (stage.get("camera").position as Vector3).distance_to(home) < 0.01 and (_hub.get("_root") as Control).modulate.a > 0.99 and not (_hub.get("_shield") as Control).visible)
	# The red button leaves; the green one stays.
	_hub.call("_ask_exit")
	await _wait(0.4)
	(_hub.get_node("ExitPopup").find_child("Stay", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("খেলতে থাকি stays", not _hub.has_node("ExitPopup"))
	# In a run Back pauses, and Back again goes on; never out of the game.
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.current_mode = "listen"
	GameManager.current_listen_stage = 1
	GameManager.current_listen_level = 1
	var game: Node = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	add_child(game)
	# The new-letters card holds the run at first: put it away.
	for i in 3:
		await _wait(0.8)
		for card in game.find_children("*", "Control", true, false):
			if card.has_signal("finished"):
				card.emit_signal("finished")
				card.queue_free()
		if GameManager.is_playing():
			get_tree().paused = false
	await _wait(1.0)
	_back_key()
	await _wait(0.4)
	_check("Back pauses a run", GameManager.current_state == GameManager.GameState.PAUSED and get_tree().paused)
	# The pause menu's settings are the same page; Back closes only them.
	var menu: Node = null
	for node in game.find_children("*", "", true, false):
		if node.has_method("_on_settings_pressed"):
			menu = node
	menu.call("_on_settings_pressed")
	await _wait(0.5)
	var page := menu.get("_over") as Control
	if not _dir.is_empty():
		await _shot("run_settings")
	(page.find_child("Last", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("run: more settings, no parent corner", page.has_node("MoreSettings") and not page.has_node("GrownUpCorner"))
	_back_key()
	await _wait(0.4)
	_check("run: Back closes more settings only", is_instance_valid(page) and not page.has_node("MoreSettings"))
	_back_key()
	await _wait(0.4)
	_check("run: Back closes the settings, still paused", not is_instance_valid(page) and get_tree().paused)
	_back_key()
	await _wait(0.6)
	_check("Back again goes on with the run", GameManager.is_playing())
	game.queue_free()


func _check(what: String, ok: bool) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	print("CHECK %s %s" % ["PASS" if ok else "FAIL", what])


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var tag := OS.get_environment("HOME_TAG")
	get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [_dir, tag, shot_name])
	print("SHOT %s draw_calls=%d" % [shot_name, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])


## What each page does, not how it looks.
func _use() -> void:
	await _wait(0.5)
	# Rides: a tap picks, saves and closes; the garage opens.
	for mode in ["boat", "runner"]:
		_hub.call("_toggle_rides")
		await _wait(0.4)
		(_hub.get_node("RidePopup").find_child("Ride_%s" % mode, true, false) as Button).pressed.emit()
		await _wait(0.9)
		_check("ride: %s is picked and the page closes" % mode, AdventureMode.get_mode() == mode and not _hub.has_node("RidePopup"))
	var saved: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://save_data.json"))
	_check("ride: the choice is in the save file", str(((saved as Dictionary).get("settings", {}) as Dictionary).get("adventure_mode")) == "runner")
	_hub.call("_toggle_rides")
	await _wait(0.4)
	(_hub.get_node("RidePopup").find_child("Ride_garage", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("ride: the garage opens", _hub.has_node("Garage"))
	_hub.get_node("Garage").call("_close")
	await _wait(0.4)

	# Settings: sound, voices, pictures.
	_hub.call("_open_settings")
	await _wait(0.4)
	var settings := _hub.get_node("SettingsPopup")
	(settings.find_child("Game", true, false) as Control).emit_signal("changed", 0.0)
	_check("settings: sound off", not AudioManager.is_music_enabled() and not AudioManager.is_sfx_enabled())
	_check("settings: letters and Doel are still heard", not AudioServer.is_bus_mute(AudioServer.get_bus_index("Voice")) and (ListenManager.get("_voice_player") as AudioStreamPlayer).bus == &"Voice")
	(settings.find_child("Game", true, false) as Control).emit_signal("changed", 1.0)
	_check("settings: sound on", AudioManager.is_music_enabled() and AudioManager.is_sfx_enabled())
	var voice := settings.find_child("Voice", true, false) as Control
	voice.call("_show", 0.0)
	voice.emit_signal("changed", voice.get("value"))
	_check("settings: the lessons can be switched off (and are offered again where one listens)", AudioManager.get_voice_volume() == 0.0 and float(SaveManager.get_setting("voice_volume")) == 0.0)
	AudioManager.set_voice_volume(1.0)
	VoiceLines.play("right_1")
	await get_tree().process_frame
	await get_tree().process_frame
	_check("settings: Doel speaks on a channel of her own", (get_tree().root.get_node("DoelVoice") as AudioStreamPlayer).bus == &"Doel")
	VoiceLines.stop()
	var level_before := GraphicsSettings.get_level()
	(settings.find_child("Pick_low", true, false) as Button).pressed.emit()
	_check("settings: pictures on low", GraphicsSettings.get_level() == "low")
	GraphicsSettings.set_level(level_before)

	# The lock: a wrong answer opens nothing and asks anew; the right one opens.
	var last := settings.find_child("Last", true, false) as Button
	last.pressed.emit()
	await _wait(0.4)
	var corner := settings.get_node("GrownUpCorner")
	var gate := corner.get_node("Gate")
	gate.set("_typed", "11")
	(gate.find_child("Sure", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("lock: a wrong answer opens nothing", is_instance_valid(gate) and corner.get_node_or_null("Hall") == null and str(gate.get("_typed")).is_empty())
	_check("lock: the answer is typed, not picked", gate.find_children("Key_*", "Button", true, false).size() == 10)
	_pass_gate(corner)
	await _wait(0.5)
	corner.call("_open_tools")
	await _wait(0.3)
	_check("corner: nine cards", corner.find_children("Tile_*", "Button", true, false).size() == 9)
	_check("corner: nothing to bring back yet", (corner.find_child("Tile_restore", true, false) as Button).disabled)

	# Answers count at once.
	corner.call("_open_time")
	await _wait(0.3)
	(corner.get_node("Choice").find_child("Pick_20", true, false) as Button).pressed.emit()
	corner.get_node("Choice").call("close")
	await _wait(0.4)
	corner.call("_open_speed")
	await _wait(0.3)
	(corner.get_node("Choice").find_child("Pick_medium", true, false) as Button).pressed.emit()
	corner.get_node("Choice").call("close")
	await _wait(0.4)
	_check("corner: play time and speed are set", PlayTime.get_limit_minutes() == 20 and PlayDifficulty.get_id() == "medium")
	for page: Array in [["_open_lessons", ""], ["_open_trouble", ""], ["_open_history", ""], ["_open_family", ""], ["_open_game_journey", ""], ["_open_learning_settings", ""], ["_open_settings", ""]]:
		var before := corner.get_child_count()
		corner.call(page[0])
		await _wait(0.5)
		var opened := corner.get_child_count() == before + 1
		_back_key()
		await _wait(0.5)
		_check("corner: %s opens and closes" % page[0], opened and corner.get_child_count() == before)
	corner.call("_toggle_all_stages")
	_check("corner: every stage opens", ListenManager.is_all_unlocked())
	corner.call("_toggle_all_stages")

	# Wipe and bring back.
	var stars := VehicleCatalog.total_stars()
	var things := Rewards.got().size()
	var name_before := HeroProfile.get_hero_name()
	corner.call("_ask_wipe")
	await _wait(0.3)
	corner.get_node("Gate").call("close")
	await _wait(0.4)
	_check("wipe: leaving at the sum keeps everything", VehicleCatalog.total_stars() == stars and stars > 0)
	corner.call("_ask_wipe")
	await _wait(0.3)
	_pass_gate(corner)
	await _wait(0.3)
	(corner.get_node("WipePopup").find_child("Everything", true, false) as Button).pressed.emit()
	await _wait(0.5)
	(corner.get_node("ConfirmPopup").find_child("No", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("wipe: না, থাক keeps everything", VehicleCatalog.total_stars() == stars)
	corner.call("_ask_wipe")
	await _wait(0.3)
	_pass_gate(corner)
	await _wait(0.3)
	(corner.get_node("WipePopup").find_child("Everything", true, false) as Button).pressed.emit()
	await _wait(0.5)
	(corner.get_node("ConfirmPopup").find_child("Yes", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("wipe: learning, stars and rewards are gone", VehicleCatalog.total_stars() == 0 and Journey.done_count() == 0 and Rewards.got().is_empty())
	_check("wipe: name, hero, time and speed stay", HeroProfile.get_hero_name() == name_before and HeroProfile.is_created() and PlayTime.get_limit_minutes() == 20 and PlayDifficulty.get_id() == "medium")
	_check("wipe: twice keeps the good copy", ProgressStore.wipe() and ProgressStore.has_backup())
	corner.call("_ask_restore")
	await _wait(0.3)
	(corner.get_node("ConfirmPopup").find_child("Yes", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("restore: everything is back", VehicleCatalog.total_stars() == stars and Rewards.got().size() == things and Journey.done_count() == 3)
	# Bringing back over newer progress swaps the two: nothing is lost.
	Journey.complete(Curriculum.MISSIONS[3], 3)
	var newer := VehicleCatalog.total_stars()
	var swapped := ProgressStore.restore() and VehicleCatalog.total_stars() == stars
	_check("restore: the newer progress is kept in its place", newer > stars and swapped and ProgressStore.restore() and VehicleCatalog.total_stars() == newer)
	ProgressStore.restore()
	corner.call("close")
	await _wait(0.4)
	settings.call("close")
	await _wait(0.4)

	# Help: three pages, then the tour.
	_hub.call("_open_help")
	await _wait(0.4)
	var help := _hub.get_node("HelpPopup")
	for i in 2:
		(help.find_child("Next", true, false) as Button).pressed.emit()
		await _wait(0.2)
	_check("help: three pages, the tour on the last", int(help.get("page")) == 2 and (help.find_child("Tour", true, false) as Button).visible)
	(help.find_child("Tour", true, false) as Button).pressed.emit()
	await _wait(0.5)
	_check("help: Doel shows the village", _hub.has_node("CoachOverlay") and not _hub.has_node("HelpPopup"))
	_back_key()
	await _wait(0.4)

	# Rewards: the real numbers.
	_hub.call("_open_rewards")
	await _wait(0.4)
	var rewards := _hub.get_node("RewardsPopup")
	var next: Dictionary = RewardsPopup.next_vehicle()
	_check("rewards: the child's own stars", (rewards.find_child("Count", true, false) as Label).text.begins_with(KidUI.bn(stars)) and int(next["stars"]) > stars)
	var medals: Array = RewardsPopup.medals()
	_check("rewards: won things and the next to win", medals.size() == 4 and medals.any(func(m: Dictionary) -> bool: return not m["got"]) and medals.all(func(m: Dictionary) -> bool: return m["got"] == Rewards.has(str(m["id"]))))
	(rewards.find_child("All", true, false) as Button).pressed.emit()
	await _wait(0.4)
	_check("rewards: the cabinet is one tap away", _hub.has_node("Collection"))
	_back_key()
	await _wait(0.4)


## The wipe in the real home scene: the whole screen opens anew.
func _wipe_for_real() -> void:
	_hub.get_parent().free()
	get_tree().current_scene = null
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	await _wait(1.0)
	var old := get_tree().current_scene.find_child("HomeHub", true, false)
	old.call("_open_settings")
	await _wait(0.3)
	(old.get_node("SettingsPopup").find_child("Last", true, false) as Button).pressed.emit()
	await _wait(0.3)
	var corner := old.get_node("SettingsPopup/GrownUpCorner")
	_pass_gate(corner)
	await _wait(0.3)
	corner.call("_start_again", ProgressStore.wipe())
	await _wait(2.0)
	_hub = get_tree().current_scene.find_child("HomeHub", true, false)
	_check("wipe: a new home screen with no stars", _hub != null and not is_instance_valid(old) and (_hub.get("_hero_stars") as Label).text == "০")
	_check("wipe: the kept copy is on the device", FileAccess.file_exists("user://progress_backup.json") and ProgressStore.restore() and VehicleCatalog.total_stars() > 0)


func _cost() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _wait(1.5)
	await _row("home")
	for page: Array in [["_toggle_rides", "RidePopup"], ["_open_settings", "SettingsPopup"], ["_open_help", "HelpPopup"], ["_open_rewards", "RewardsPopup"], ["_ask_exit", "ExitPopup"]]:
		_hub.call(page[0])
		await _wait(1.2)
		await _row(str(page[1]))
		_hub.get_node(str(page[1])).call("close")
		await _wait(0.6)
	await _row("home again")


func _row(what: String) -> void:
	var times: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 200:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		times.append(float(now - last) / 1000.0)
		last = now
	times.sort()
	print("COST %s | %d | %.2f | %.2f | %.0f" % [what, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), times[100], times[190],
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0])
