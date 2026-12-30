extends CanvasLayer
## GameOver - the run ended before its goal (too many bumps): a friendly page with the points, the best
## so far, the letters worth hearing once more, and "আবার খেলি" (RunResult). Never a "GAME OVER".

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const RunResult = preload("res://scripts/ui/run_result.gd")

var _page: Control


func _ready() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.game_over_triggered.connect(_on_game_over)


func _on_game_over() -> void:
	# (A moment for the hero to come to a stand.)
	await get_tree().create_timer(1.2).timeout
	if is_instance_valid(_page):
		return
	var score: int = GameManager.score
	var revise: Array = []
	var right := 0
	for letter_id: String in ListenManager.last_run_results:
		var entry: Dictionary = ListenManager.last_run_results[letter_id]
		if int(entry.get("wrong", 0)) > 0:
			revise.append(letter_id)
		elif int(entry.get("right", 0)) > 0:
			right += 1
	_page = RunResult.new().setup({
		"title": "দারুণ চেষ্টা!", "glad": false, "praise": "আরেকবার দৌড়ালেই পারবে!",
		"score": {"value": score, "best": SaveManager.get_high_score(), "new": score > GameManager.previous_high_score and score > 0},
		"chips": [[Lang.f("মুদ্রা: %s", KidUI.bn(GameManager.coins)), Color("D99A1E")], [Lang.f("পথ: %s মিটার", KidUI.bn(int(GameManager.distance))), Color("3F7FA8")]],
		"revise": revise, "learned": right,
		"main": ["আবার খেলি", _on_retry_pressed], "home": _on_menu_pressed,
	})
	add_child(_page)
	# A soft "well done" instead of a fail buzz: no penalty, only another try.
	AudioManager.play_ui_sound(AudioManager.ui_cheer)


func _on_retry_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	SceneManager.change_scene("res://scenes/game.tscn")


func _on_menu_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	# Home means Home (as in the pause menu). The level waits at its run (Journey.keep_place).
	preload("res://scripts/learning/mission_session.gd").clear()
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")
