extends Node
## Pictures of Batch 04: the button on Home and on the maps, the ages in the settings. OUT=<folder> godot --path . res://tests/daily_shots.tscn -- --stage2 --stage3

const Past = preload("res://tests/learn_past.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	seed(4)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	for tour in ["home", "mission", "run", "map"]:
		Tutorial.mark(tour)
	Past.give([22, 24, 9], 0.8, [6, 3])
	SaveManager.set_setting("learning_age", "8-10")
	get_tree().root.add_child.call_deferred(Node.new())
	await _shot_home()
	for one: Array in [["letters", "res://scripts/learning/journey_map.gd"], ["joined", "res://scripts/learning/town/town_home.gd"], ["murakkab", "res://scripts/learning/isles/isle_home.gd"]]:
		var map := Control.new()
		map.set_script(load(one[1]))
		map.set("world_id", one[0])
		add_child(map)
		await _shot("map_" + one[0], 3.5)
		if one[0] == "joined" and map.has_method("_open_area"):
			map.call("_open_area", "port")
			await _shot("map_joined_area", 3.0)
		map.queue_free()
	var page: Control = load("res://scripts/learning/learning_settings.gd").new()
	add_child(page)
	await _shot("ages", 1.2)
	get_tree().quit()


func _shot_home() -> void:
	preload("res://scripts/learning/isles/isle_home.gd").shown = true
	preload("res://scripts/learning/town/town_home.gd").shown = true
	var home: Node = load("res://scenes/main_menu.tscn").instantiate()
	add_child(home)
	await _shot("home", 5.0)
	home.queue_free()
	await get_tree().process_frame


func _shot(file: String, after: float) -> void:
	await get_tree().create_timer(after).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(OS.get_environment("OUT").path_join(file + ".jpg"), 0.88)
