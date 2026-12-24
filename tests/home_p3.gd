extends Node
## Pictures and a short film of the P3 home screen (not part of the game).
##   HOME_DIR=<folder> HOME_WANT=home,exit,places,rides,film,back
##   godot --path . --resolution 1920x1080 res://tests/home_p3.tscn
## "back" also checks what the phone's Back does; the last line says how
## many checks passed. HOME_LEVEL=low|medium|high, HOME_HERO=<outfit>.

const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")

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


func _film() -> void:
	await _wait(2.4)
	for button: String in ["Right/Help", "Right/Sound", "Right/Sound"]:
		await _tap(_hub.get("_root").get_node(button), 0.7, button != "Right/Help")
	for place in ["maktab", "road", "field"]:
		await _tap((_hub.get("_badges") as Dictionary)[place], 2.6)
		for i in 3:
			_back_key()
			await _wait(0.1)
			if not _hub.call("_has_page"):
				break
		await _wait(1.5)
		if _hub.has_node("ExitPopup"):
			_hub.get_node("ExitPopup").call("close")
			await _wait(0.4)
	await _tap(_hub.get("_ride_button"), 0.9)
	_hub.call("_pick_mode", AdventureMode.CAR)
	await _wait(1.6)
	await _tap(_hub.get("_root").get_node("Right/Exit"), 2.6)
	await _tap(_hub.get_node("ExitPopup").find_child("Stay", true, false), 1.0)
	await _tap(_hub.get("_play"), 2.5)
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
	for page: Array in [["_open_qaida", "MyQaida"], ["_open_map", "JourneyMap"], ["_open_garage", "Garage"], ["_open_collection", "Collection"], ["start_home_tour", "CoachOverlay"]]:
		_hub.call(page[0])
		await _wait(0.6)
		var opened := _hub.has_node(str(page[1]))
		_back_key()
		await _wait(0.6)
		_check("Back closes %s only" % page[1], opened and not _hub.has_node(str(page[1])) and not _hub.has_node("ExitPopup"))
	# Settings lie over the grown-ups' corner: one Back, one page.
	_hub.call("_open_grown_up_corner")
	await _wait(0.3)
	var corner := _hub.get_child(_hub.get_child_count() - 1)
	corner.get_child(0).emit_signal("passed")
	corner.get_child(0).queue_free()
	await _wait(0.4)
	corner.call("_open_settings")
	await _wait(0.5)
	var pages := corner.get_child_count()
	_back_key()
	await _wait(0.6)
	_check("Back closes the settings, not the corner under them", is_instance_valid(corner) and corner.get_child_count() == pages - 1)
	_back_key()
	await _wait(0.6)
	_check("Back closes the corner", not is_instance_valid(corner) and not _hub.has_node("ExitPopup"))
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
