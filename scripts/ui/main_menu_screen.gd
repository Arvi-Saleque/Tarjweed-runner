extends Control
## The game's first screen: the children's home (HomeHub: village path, play,
## খেলাঘর, আমার ঝুলি, বড়দের কোণা). This is the children's learning game only;
## the old menu, mode chooser, runner chooser and leaderboard are gone.

const HomeHubScript = preload("res://scripts/ui/home_hub.gd")

var _start_in_progress := false


func _ready() -> void:
	theme = preload("res://ui/theme/nature_theme.tres")
	anchors_preset = Control.PRESET_FULL_RECT
	anchor_right = 1.0
	anchor_bottom = 1.0
	var hub := Control.new()
	hub.name = "HomeHub"
	hub.set_script(HomeHubScript)
	hub.connect("start_requested", _start_from_stage_map)
	add_child(hub)
	AudioManager.fade_in_music(2.0)
	# The home screen already shows the village path, so nothing else opens.
	GameManager.open_stage_map_on_menu = false


func _start_from_stage_map(stage: int, level: int) -> void:
	if _start_in_progress and SceneManager.is_transitioning():      # (two taps; a start that came to nothing may be tried again)
		return
	_start_in_progress = true
	GameManager.current_listen_stage = stage
	GameManager.current_listen_level = level
	var player_name := GameManager.current_player_name
	if player_name.is_empty():
		player_name = SaveManager.get_player_name()
	GameManager.current_mode = "listen"
	GameManager.current_visual_theme = "nature"
	GameManager.apply_menu_setup(player_name, GameManager.current_difficulty_id, GameManager.current_player_variant)
	SceneManager.change_scene("res://scenes/game.tscn")
