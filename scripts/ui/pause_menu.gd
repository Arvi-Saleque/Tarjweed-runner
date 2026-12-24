extends CanvasLayer
## PauseMenu — Overlay shown when game is paused.
## Dim background and the storybook board: a big round ▶ to play on,
## settings and home as small round buttons beside it.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const SettingsPopup = preload("res://scripts/ui/settings_popup.gd")
const HelpPopup = preload("res://scripts/ui/help_popup.gd")

var _overlay: ColorRect
var _panel: PanelContainer
var _resume_btn: Button
var _settings_btn: Button
var _menu_btn: Button
var _settings_popup: Control = null
var _resume_holder: Control = null
var _breathe: Tween = null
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
	center.offset_top = 40.0
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(center)

	# The storybook board of the level-done card: a wooden frame round a
	# parchment page, with the title on a ribbon. Pictures first, few words:
	# one big round ▶ in the middle, settings and home small beside it.
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(640, 330)
	var card := KidUI.make_style(KidUI.COL_PARCHMENT, KidUI.COL_WOOD, 18, 46)
	card.border_width_bottom = 26
	card.shadow_color = Color(0, 0, 0, 0.4)
	card.shadow_size = 18
	card.shadow_offset = Vector2(0, 10)
	card.content_margin_top = 64
	card.content_margin_bottom = 28
	card.content_margin_left = 34
	card.content_margin_right = 34
	_panel.add_theme_stylebox_override("panel", card)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_panel.add_child(vbox)

	var ribbon_holder := Control.new()
	ribbon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(ribbon_holder)
	var ribbon := KidUI.make_ribbon("একটু থামি", 460.0, Color("3F7FA8"), 44)
	ribbon.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ribbon.offset_left = -ribbon.size.x * 0.5
	ribbon.offset_right = ribbon.size.x * 0.5
	ribbon.offset_top = -150.0
	ribbon.offset_bottom = -150.0 + ribbon.size.y
	ribbon_holder.add_child(ribbon)
	# Room under the ribbon's tails, so they never cover a button.
	var spacer := Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.custom_minimum_size = Vector2(0, 58)
	vbox.add_child(spacer)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 44)
	vbox.add_child(row)

	var settings_box := _make_round_choice("settings", Color("3F7FA8"), 112.0, "সেটিংস")
	_settings_btn = settings_box.get_meta("button")
	_settings_btn.pressed.connect(_on_settings_pressed)
	row.add_child(settings_box)

	# Resume is the big, first, obvious choice; it breathes gently.
	var resume_box := _make_round_choice("play", KidUI.COL_BUTTON, 176.0, "খেলা চালাও")
	_resume_btn = resume_box.get_meta("button")
	_resume_btn.pressed.connect(_on_resume_pressed)
	row.add_child(resume_box)
	_resume_holder = resume_box.get_meta("holder")

	var home_box := _make_round_choice("home", KidUI.COL_WOOD, 112.0, "বাড়ি")
	_menu_btn = home_box.get_meta("button")
	_menu_btn.pressed.connect(_on_menu_pressed)
	row.add_child(home_box)

	for button in [_resume_btn, _settings_btn, _menu_btn]:
		button.mouse_entered.connect(func(): AudioManager.play_ui_sound(AudioManager.ui_hover))


## A round picture button with a small caption under it. The button sits in a
## holder so a breathing tween can scale the holder, not the button.
func _make_round_choice(kind: String, color: Color, diameter: float, caption: String) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 4)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.custom_minimum_size = Vector2(diameter, diameter)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(holder)
	var button := KidUI.make_round_button(kind, diameter, color)
	holder.add_child(button)
	box.add_child(KidUI.make_label(caption, 28 if diameter > 150.0 else 24, color.darkened(0.35)))
	box.set_meta("button", button)
	box.set_meta("holder", holder)
	return box


func _connect_signals() -> void:
	GameManager.game_paused.connect(_on_game_paused)
	GameManager.game_resumed.connect(_on_game_resumed)


func _input(event: InputEvent) -> void:
	# (Settings over this menu close first, by themselves.)
	if not visible or is_instance_valid(_settings_popup):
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
	if _breathe == null and _resume_holder:
		_resume_holder.size = _resume_holder.custom_minimum_size
		_breathe = KidUI.breathe(_resume_holder, 0.05, 1.6)
		_breathe.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)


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
	_settings_popup = SettingsPopup.new()
	_settings_popup.set("in_run", true)
	_settings_popup.connect("help_wanted", func() -> void:
		var help := HelpPopup.new()
		help.with_tour = false
		_settings_popup.call("over", help))
	add_child(_settings_popup)


func _on_menu_pressed() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_menu_btn.disabled = true
	_resume_btn.disabled = true
	_settings_btn.disabled = true
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")
