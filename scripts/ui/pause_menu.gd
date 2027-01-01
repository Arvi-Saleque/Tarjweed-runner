extends CanvasLayer
## PauseMenu - "একটু থামি": the run stands still. A big green "আবার শুরু করি", and four
## smaller ways: from the start again, the sound, the map and home. What would lose the
## run asks once more first. The phone's Back plays on.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const SettingsPopup = preload("res://scripts/ui/settings_popup.gd")
const HelpPopup = preload("res://scripts/ui/help_popup.gd")
const ConfirmPopup = preload("res://scripts/ui/confirm_popup.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const BOX := Vector2(940, 610)

var _page: Control
var _root: Control
var _panel: Control
var _over: Control          # a page over this one
var _leaving: bool = false


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	GameManager.game_paused.connect(_on_game_paused)
	GameManager.game_resumed.connect(_on_game_resumed)


func _build() -> void:
	_page = Control.new()
	_page.name = "Page"
	add_child(_page)
	_root = KidUI.make_screen(_page, Color(0.02, 0.09, 0.07, 0.55))
	_page.resized.connect(func() -> void: KidUI.fit_root(_page, _root))
	_panel = Control.new()
	_panel.size = BOX
	_panel.position = (KidUI.BASE_SIZE - BOX) * 0.5 + Vector2(0, 26)
	_root.add_child(_panel)
	_panel.add_child(Kit.patch("panel", BOX + Vector2(44, 44), Vector2(-22, -14)))
	var ribbon := Kit.ribbon("একটু থামি", 600.0, 58)
	ribbon.position = Vector2((BOX.x - 600.0) * 0.5, -62)
	_panel.add_child(ribbon)
	var go: Button = Kit.PillButton.new().setup("আবার শুরু করি", "green", Vector2(760, 148), 66, "s_play")
	go.name = "Resume"
	go.pivot_offset = go.size * 0.5
	go.position = Vector2((BOX.x - 760.0) * 0.5, 76)
	go.pressed.connect(_on_resume_pressed)
	_panel.add_child(go)
	KidUI.breathe(go, 0.02, 1.8).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	var ways := [["Restart", "i_restore", "নতুন করে খেলি", _on_restart], ["Sound", "i_sound", "আওয়াজ", _on_settings_pressed],
		["Map", "i_map", "মানচিত্র", _on_map], ["Home", "i_home", "বাড়ি ফিরি", _on_menu_pressed]]
	for i in ways.size():
		var tile: Button = Kit.Tile.new().setup(Vector2(406, 142), str(ways[i][1]), str(ways[i][2]))
		tile.name = str(ways[i][0])
		tile.position = Vector2(56.0 + 422.0 * float(i % 2), 256.0 + 158.0 * float(i / 2))
		tile.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			(ways[i][3] as Callable).call())
		_panel.add_child(tile)


func _input(event: InputEvent) -> void:
	# (A page over this menu closes first, by itself.)
	if not visible or _leaving or is_instance_valid(_over):
		return
	if event.is_action_pressed("pause"):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()


func _on_game_paused() -> void:
	if _page == null:
		_build()
	visible = true
	_page.modulate.a = 1.0
	ListenManager.hush_letter()
	AudioManager.play_ui_sound(AudioManager.ui_open)
	KidUI.fit_root(_page, _root)
	KidUI.open_screen(_page, _root)


func _on_game_resumed() -> void:
	if _page == null:
		return
	var fade := create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_property(_page, "modulate:a", 0.0, 0.15)
	fade.tween_callback(func() -> void:
		if not GameManager.current_state == GameManager.GameState.PAUSED:
			visible = false)


func _on_resume_pressed() -> void:
	if _leaving:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	GameManager.resume_game()
	# The letter of the gate ahead was cut off: it is said once more.
	ListenManager.replay_current_letter()


func _show_over(page: Control) -> void:
	if is_instance_valid(_over) and not _over.is_queued_for_deletion():
		page.free()
		return
	_over = page
	add_child(page)


func _on_settings_pressed() -> void:
	var page := SettingsPopup.new()
	page.in_run = true
	page.help_wanted.connect(func() -> void:
		var help := HelpPopup.new()
		help.with_tour = false
		page.over(help))
	_show_over(page)


# =============================================================================
# Ways that end the run
# =============================================================================

func _ask(question: String, yes: String, then: Callable) -> void:
	var more := "এই দৌড়টা এখনো শেষ হয়নি, তাই এর হিসাব থাকবে না। আগে যা শেখা হয়েছে আর জমানো সব তারা থাকবে।"
	var sure := ConfirmPopup.new(question, more, yes)
	sure.set("leaving", true)
	sure.agreed.connect(then)
	_show_over(sure)


func _on_restart() -> void:
	_ask("নতুন করে খেলব?", "নতুন করে", func() -> void: _leave("res://scenes/game.tscn"))


func _on_map() -> void:
	_ask("মানচিত্রে যাব?", "মানচিত্রে", func() -> void:
		if MissionSession.is_active():
			GameManager.open_journey_map_on_menu = Curriculum.world_of(MissionSession.active)
			MissionSession.clear()
		else:
			GameManager.open_stage_map_on_menu = true
		_leave("res://scenes/main_menu.tscn"))


func _on_menu_pressed() -> void:
	_ask("বাড়ি ফিরব?", "বাড়ি", func() -> void:
		MissionSession.clear()
		_leave("res://scenes/main_menu.tscn"))


func _leave(scene: String) -> void:
	if _leaving:
		return
	_leaving = true
	GameManager.leave_run()
	SceneManager.change_scene(scene)
