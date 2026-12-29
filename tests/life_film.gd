extends Node
## Test only: films a run for looking at the people and animals beside the road.
## The hero steers itself to the right letters. Run with --write-movie:
##   FILM=village|ghat|tea|sundarbans|fair|beach|guava|haor|car|plane
##   FILM=my_village (the whole story done) or a learning game (fishing, train, teacher, ...)
##   FILM_LEVEL=low|medium|high  FILM_SECONDS=12
##   FILM_ORBIT=1  goes slowly round the rider, close by
##   FILM_SIDE=<x>  looks at that side of the road from its middle, close by

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const STAGES := {"village": 1, "ghat": 2, "tea": 3, "sundarbans": 4, "fair": 5, "beach": 6}
const RIDES := {"guava": ["boat", "guava_canal"], "haor": ["boat", "haor"], "car": ["car", "marine_drive"], "plane": ["plane", ""], "bike": ["bike", "tea_garden"]}

var _eye: Camera3D
var _turn: float = 0.0


func _arg(name: String, fallback: String) -> String:
	var value := OS.get_environment(name)
	return fallback if value.is_empty() else value


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_start.call_deferred()


func _start() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	process_mode = Node.PROCESS_MODE_ALWAYS
	seed(int(_arg("FILM_SEED", "20261223")))
	var film := _arg("FILM", "village")
	GraphicsSettings.set_level(_arg("FILM_LEVEL", "high"))
	GraphicsSettings.apply_rendering(root)
	HeroProfile.save_profile("bd_salwar", 1, "আয়েশা")
	SaveManager.set_setting("weather_choice", "sun")
	SaveManager.set_setting("letters_tutorial_done", true)
	if not STAGES.has(film) and not RIDES.has(film):
		_open_page(film)
		await get_tree().create_timer(float(_arg("FILM_SECONDS", "12"))).timeout
		get_tree().quit()
		return
	SaveManager.set_setting("scene_place", film if STAGES.has(film) else "stage")
	AdventureMode.override_mode = str(RIDES.get(film, ["runner", ""])[0])
	AdventureMode.override_place = str(RIDES.get(film, ["runner", ""])[1])
	GameManager.current_mode = "listen"
	GameManager.current_listen_stage = int(STAGES.get(film, 1))
	GameManager.current_listen_level = 2
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await get_tree().scene_changed
	for i in 12:
		await get_tree().create_timer(0.15).timeout
		for found in get_tree().current_scene.find_children("*", "Control", true, false):
			if is_instance_valid(found) and found.has_signal("finished"):
				found.emit_signal("finished")
				if is_instance_valid(found):
					found.queue_free()
		get_tree().paused = false
	if not (_arg("FILM_SIDE", "") + _arg("FILM_ORBIT", "")).is_empty():
		_eye = Camera3D.new()
		_eye.fov = 60.0
		get_tree().current_scene.add_child(_eye)
		for layer in get_tree().current_scene.find_children("*", "CanvasLayer", true, false):
			(layer as CanvasLayer).visible = false
	await get_tree().create_timer(float(_arg("FILM_SECONDS", "12"))).timeout
	get_tree().quit()


func _open_page(film: String) -> void:
	var page := Control.new()
	if film.begins_with("garage"):
		# garage_car, garage_bike, garage_boat
		page.set_script(load("res://scripts/ui/garage_screen.gd"))
		page.set("start_mode", film.get_slice("_", 1))
	elif film == "my_village":
		var story: Script = load("res://scripts/learning/village/village_story.gd")
		for part: String in ["STORY", "STORY2"]:
			for entry: Array in story.get_script_constant_map()[part]:
				load("res://scripts/learning/rewards.gd").call("grant", str(entry[0]))
		SaveManager.set_setting("my_village", {"pieces": [["hero", 860.0, 450.0], ["cow", 1010.0, 400.0], ["hen", 700.0, 520.0], ["duck", 560.0, 380.0]]})
		page.set_script(load("res://scripts/ui/my_village.gd"))
	else:
		page.set_script(load(str(load("res://scripts/learning/mission_screen.gd").get_script_constant_map()["ACTIVITIES"][film])))
		var pool: Array[String] = ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta"]
		for pair in [["pool_override", pool], ["mission_mode", true], ["rounds_total", 3], ["activity_id", film], ["intro_line", "act_%s" % film]]:
			page.set(pair[0], pair[1])
	get_tree().root.add_child(page)
	if page.has_method("_run_lap"):
		# The train goes round once.
		get_tree().create_timer(3.0).timeout.connect(func() -> void: page.call("_run_lap"))
	if film == "my_village":
		await get_tree().create_timer(0.3).timeout
		for found in page.find_children("*", "", true, false):
			if found.has_method("set_time"):
				found.call("set_time", "day")


func _process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if _eye and not _arg("FILM_ORBIT", "").is_empty():
		_turn += _delta
		var a := 0.5 + _turn * 0.55
		var at: Vector3 = player.global_position + Vector3(0.0, 0.85, 0.0)
		_eye.current = true
		_eye.fov = 45.0
		_eye.global_position = at + Vector3(sin(a) * 4.2, 1.0 + 0.4 * sin(_turn * 0.4), cos(a) * 4.2)
		_eye.look_at(at)
	elif _eye:
		var side := float(_arg("FILM_SIDE", "1"))
		_eye.current = true
		_eye.global_position = Vector3(-signf(side) * 1.0, 2.6, 0.0)
		_eye.look_at(Vector3(side, 1.2, -5.0))
	var next: Node3D
	for row: Node3D in get_tree().get_nodes_in_group("listen_gate_rows"):
		if row.global_position.z < -1.0 and (next == null or row.global_position.z > next.global_position.z):
			next = row
	if next and next.global_position.z > -30.0:
		player.call("move_to_lane", int((next.get_meta("listen_question") as Dictionary).get("correct_lane", 1)))
