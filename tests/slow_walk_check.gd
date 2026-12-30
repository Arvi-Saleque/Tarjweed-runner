extends Node
## 1.18 on a very slow phone (Batch 08.5): the hero has to come to every card, however long a frame takes. Before, one step could be longer than what was left, and it went to and fro for ever.
## godot --headless --path . res://tests/slow_walk_check.tscn


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)
	var failed := 0
	var tried := 0
	for frame: float in [0.016, 0.05, 0.1, 0.2, 0.25]:
		for place: String in ["mango", "pond", "fair"]:
			var game := Control.new()
			game.set_script(load("res://scripts/learning/activities/letter_search.gd"))
			game.set("pool_override", ["02_ba", "03_ta", "04_tha", "05_jim", "06_hha"] as Array[String])
			game.set("mission_mode", true)
			add_child(game)
			await get_tree().process_frame
			game.set_process(false)
			if place != "mango":
				game.call("_clear_cards")
				game.call("_go_in", place)
			var from: Vector3 = (game.get("_hero") as Node3D).position
			for card: Array in game.get("PLACES")[place]["cards"]:
				(game.get("_hero") as Node3D).position = from
				game.set("_goal", card[2])
				var seconds := 0.0
				while game.get("_goal") != Vector3.INF and seconds < 12.0:
					game.call("_walk", frame)
					seconds += frame
				tried += 1
				if seconds >= 12.0:
					failed += 1
					print("FAIL %s, %.0f ms a frame: the hero never gets to %s" % [place, frame * 1000.0, card[2]])
			game.free()
	print("slow_walk_check: %d passed, %d failed" % [tried - failed, failed])
	get_tree().quit(mini(1, failed))
