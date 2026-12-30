extends Node
## Leaves nothing behind: loads Home and then every learning game's script, one kind of game a run, and quits.
## The engine itself says "resources still in use at exit" when its clean-up ends too early (see
## MaktabStage.been_in). EXIT_LOAD=<res paths, comma separated>, headless, a few seconds:
##   EXIT_LOAD=scenes/main_menu.tscn,scripts/learning/activities/fishing.gd godot --headless --path . res://tests/exit_check.tscn


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	for path in OS.get_environment("EXIT_LOAD").split(",", false):
		if load("res://" + path) == null:
			print("CHECK FAIL: cannot load ", path)
	print("exit_check: loaded")
	get_tree().quit()
