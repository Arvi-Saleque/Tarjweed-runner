extends CanvasLayer
## PauseMenu — Overlay shown when game is paused.
## Dim background, centered panel with Resume/Settings/Main Menu buttons.

const KidUI = preload("res://scripts/ui/kid_ui.gd")

var _overlay: ColorRect
var _panel: PanelContainer
var _resume_btn: Button
var _settings_btn: Button
var _menu_btn: Button
var _settings_popup: Control = null
var _skin: String = "nature"


func _ready() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_skin = UITheme.get_gameplay_skin()

	_create_overlay()
	_connect_signals()


func _create_overlay() -> void:
	# Dim background
	_overlay = ColorRect.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.05, 0.12, 0.06, 0.6)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP  # Block clicks
	add_child(_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)

	# A cream card in Bangla, like the rest of the kids' screens.
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(460, 0)
	var card := KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 34, 34)
	card.content_margin_top = 26
	card.content_margin_bottom = 30
	card.shadow_color = Color(0, 0, 0, 0.25)
	card.shadow_size = 18
	_panel.add_theme_stylebox_override("panel", card)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(vbox)

	vbox.add_child(KidUI.make_label("একটু থামি", 50, KidUI.COL_DARK_GREEN))
	vbox.add_child(KidUI.make_label("খেলা অপেক্ষা করছে", 24, KidUI.COL_SOFT))

	# Resume is the big, first, obvious choice.
	_resume_btn = KidUI.make_button("▶  খেলা চালাও", 36, Vector2(380, 96))
	_resume_btn.pressed.connect(_on_resume_pressed)
	vbox.add_child(_resume_btn)

	_settings_btn = KidUI.make_button("⚙  সেটিংস", 28, Vector2(380, 74), Color("3F7FA8"))
	_settings_btn.pressed.connect(_on_settings_pressed)
	vbox.add_child(_settings_btn)

	_menu_btn = KidUI.make_button("⌂  মেনুতে যাও", 28, Vector2(380, 74), Color("B9783A"))
	_menu_btn.pressed.connect(_on_menu_pressed)
	vbox.add_child(_menu_btn)

	for button in [_resume_btn, _settings_btn, _menu_btn]:
		button.mouse_entered.connect(func(): AudioManager.play_ui_sound(AudioManager.ui_hover))


func _connect_signals() -> void:
	GameManager.game_paused.connect(_on_game_paused)
	GameManager.game_resumed.connect(_on_game_resumed)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("pause"):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()


func _on_game_paused() -> void:
	visible = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_panel.pivot_offset = _panel.size * 0.5
	# Slide in animation
	_panel.scale = Vector2(0.8, 0.8)
	_panel.modulate.a = 0.0
	_overlay.color.a = 0.0

	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(_overlay, "color:a", 0.6, 0.2)
	tween.parallel().tween_property(_panel, "scale", Vector2.ONE, 0.3)
	tween.parallel().tween_property(_panel, "modulate:a", 1.0, 0.2)


func _on_game_resumed() -> void:
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_panel, "scale", Vector2(0.9, 0.9), 0.15)
	tween.parallel().tween_property(_panel, "modulate:a", 0.0, 0.15)
	tween.parallel().tween_property(_overlay, "color:a", 0.0, 0.15)
	tween.tween_callback(func(): visible = false)


func _on_resume_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	GameManager.resume_game()


func _on_settings_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _settings_popup and is_instance_valid(_settings_popup):
		return
	var SettingsScript: GDScript = load("res://scripts/ui/settings.gd") as GDScript
	if SettingsScript:
		_settings_popup = Control.new()
		_settings_popup.set_script(SettingsScript)
		add_child(_settings_popup)


func _on_menu_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_menu_btn.disabled = true
	_resume_btn.disabled = true
	_settings_btn.disabled = true
	if GameManager.is_pronunciation_mode():
		PronunciationManager.stop_pronunciation_for_menu()
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")
