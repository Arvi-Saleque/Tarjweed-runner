extends Control
## Settings - a Bangla settings card in the same look as the kids' screens.
##
## Three tabs, so no page is crowded:
##   শব্দ        music and game sounds (on/off and how loud), and the
##               nature sound behind the game (birds, pond or both);
##   ছবি         picture quality and the place the run goes through;
##   বড়দের জন্য  open every stage (behind a small sum), keyboard keys.
## Opened from the main menu and from the pause menu; closes itself and
## saves on "ঠিক আছে" or the round close button.

const ControlsManager = preload("res://scripts/input/controls_manager.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const GameFeatures = preload("res://scripts/game_features.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const COL_TAB := Color("E9DDBE")
const COL_ROW := Color("F6EED8")
const COL_BLUE := Color("3F7FA8")
const COL_RED := Color("C8553D")
const COL_TAN := Color("B9783A")

const GRAPHICS_NAMES_BN := {
	"low": "হালকা (দ্রুত চলে)",
	"medium": "মাঝারি",
	"high": "সুন্দর (ভারী)",
}
const BACKGROUND_NAMES_BN := {
	"mixed": "পাখি আর পুকুর",
	"birds": "সকালের পাখি",
	"pond": "পুকুরের ব্যাঙ",
}
const ACTION_NAMES_BN := {
	"move_left": ["বাঁয়ে যাও", "এক লেন বাঁয়ে"],
	"move_right": ["ডানে যাও", "এক লেন ডানে"],
	"jump": ["লাফ দাও", "বাধার ওপর দিয়ে"],
	"slide": ["নিচু হও", "বাধার নিচ দিয়ে"],
	"blast": ["ছোড়ো", "দুবার চাপো"],
	"bridge": ["সাঁকো বানাও", "চেপে ধরে রাখো"],
	"pause": ["থামাও", "খেলা থামাও বা চালাও"],
}

var _overlay: ColorRect
var _root: Control
var _panel: PanelContainer
var _tab_buttons: Array[Button] = []
var _pages: Array[Control] = []
var _music_toggle: Button
var _sfx_toggle: Button
var _music_slider: HSlider
var _sfx_slider: HSlider
var _graphics_btn: Button
var _background_btn: Button
var _scene_btn: Button
var _parent_unlock_btn: Button
var _math_gate: Control
var _binding_buttons: Dictionary = {}
var _listening_action: String = ""
var _hint: Label

var _music_enabled: bool = true
var _sfx_enabled: bool = true


func _ready() -> void:
	ControlsManager.ensure_controls_ready()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_enabled = SaveManager.get_setting("music_enabled", true)
	_sfx_enabled = SaveManager.get_setting("sfx_enabled", true)
	_build()
	_show_tab(0)
	_animate_in()
	AudioManager.play_ui_sound(AudioManager.ui_open)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and _root:
		KidUI.fit_root(self, _root)


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.0))
	_overlay = get_child(0) as ColorRect

	_panel = PanelContainer.new()
	_panel.position = Vector2(230, 38)
	_panel.custom_minimum_size = Vector2(1140, 800)
	_panel.size = Vector2(1140, 800)
	_panel.pivot_offset = Vector2(570, 400)
	var card := KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36, 34)
	card.content_margin_top = 14
	card.content_margin_bottom = 18
	card.shadow_color = Color(0, 0, 0, 0.25)
	card.shadow_size = 20
	_panel.add_theme_stylebox_override("panel", card)
	_root.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_panel.add_child(vbox)

	# Header: title in the middle, round close button on the right.
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	vbox.add_child(header)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(80, 0)
	header.add_child(spacer)
	var title := KidUI.make_label("⚙  সেটিংস", 46, KidUI.COL_DARK_GREEN)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := KidUI.make_button("✕", 36, Vector2(76, 76), COL_RED)
	KidUI.apply_candy_style(close, COL_RED, 38)
	close.pressed.connect(_on_close_pressed)
	header.add_child(close)

	# Tabs
	var tabs := HBoxContainer.new()
	tabs.alignment = BoxContainer.ALIGNMENT_CENTER
	tabs.add_theme_constant_override("separation", 14)
	vbox.add_child(tabs)
	var tab_names: Array[String] = ["♪  শব্দ", "☀  ছবি", "★  বড়দের জন্য"]
	for i in tab_names.size():
		var tab := KidUI.make_button(tab_names[i], 30, Vector2(300, 64), COL_TAB)
		tab.pressed.connect(func():
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			_show_tab(i)
		)
		tabs.add_child(tab)
		_tab_buttons.append(tab)

	# Pages share one area; only the chosen tab's page shows.
	var page_area := PanelContainer.new()
	page_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_area.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 1, 1, 0.55), Color(0, 0, 0, 0), 0, 26, 22))
	vbox.add_child(page_area)
	_pages.append(_build_sound_page())
	_pages.append(_build_picture_page())
	_pages.append(_build_grown_up_page())
	for page in _pages:
		page_area.add_child(page)

	# Bottom: a short message line and the big "ঠিক আছে" button.
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 16)
	vbox.add_child(bottom)
	_hint = KidUI.make_label("", 24, KidUI.COL_SOFT)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom.add_child(_hint)
	var done := KidUI.make_button("✓  ঠিক আছে", 32, Vector2(280, 74))
	done.pressed.connect(_on_close_pressed)
	bottom.add_child(done)


func _build_sound_page() -> Control:
	var page := _make_page()
	_music_toggle = _add_switch_row(page, "♪", "গান", _music_enabled, _on_music_toggled)
	_music_slider = _add_volume_slider(_music_toggle.get_parent(), SaveManager.get_setting("music_volume", 0.8), _on_music_volume_changed)
	_sfx_toggle = _add_switch_row(page, "♫", "খেলার শব্দ", _sfx_enabled, _on_sfx_toggled)
	_sfx_slider = _add_volume_slider(_sfx_toggle.get_parent(), SaveManager.get_setting("sfx_volume", 0.8), _on_sfx_volume_changed)
	_background_btn = _add_choice_row(page, "❀", "প্রকৃতির শব্দ", _background_text(), _on_background_pressed)
	return page


func _build_picture_page() -> Control:
	var page := _make_page()
	_graphics_btn = _add_choice_row(page, "☀", "ছবির মান", _graphics_text(GraphicsSettings.get_level()), _on_graphics_pressed)
	if GameFeatures.LETTERS_ONLY:
		_scene_btn = _add_choice_row(page, "⛰", "খেলার জায়গা", ScenePlace.get_choice_name(), _on_scene_pressed)
	var note := KidUI.make_label("ফোন ধীরে চললে \"হালকা\" বেছে নাও। জায়গা বদলালে পরের খেলা থেকে দেখা যাবে।", 24, KidUI.COL_SOFT)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.custom_minimum_size = Vector2(980, 0)
	page.add_child(note)
	return page


func _build_grown_up_page() -> Control:
	var page := _make_page()
	page.add_theme_constant_override("separation", 10)
	if GameFeatures.LETTERS_ONLY:
		_parent_unlock_btn = _add_choice_row(page, "★", "সব স্টেজ", _parent_unlock_text(), _open_math_gate)

	# Keyboard keys only matter on a computer; a phone or tablet hides them.
	if OS.has_feature("mobile"):
		return page
	var keys_title := KidUI.make_label("কিবোর্ডের বাটন (কম্পিউটারে খেলার জন্য)", 24, KidUI.COL_DARK_GREEN)
	keys_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	page.add_child(keys_title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 6)
	page.add_child(grid)
	for action_info in ControlsManager.get_actions():
		grid.add_child(_make_binding_cell(action_info))
	var reset := KidUI.make_button("আগের বাটনে ফেরাও", 22, Vector2(300, 54), COL_TAN)
	reset.pressed.connect(_on_reset_controls_pressed)
	# The reset button takes the last grid cell (7 keys leave one free).
	var reset_cell := CenterContainer.new()
	reset_cell.add_child(reset)
	grid.add_child(reset_cell)
	return page


func _make_page() -> VBoxContainer:
	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 14)
	return page


## A row with a round sign, a name and an on/off switch. Returns the switch;
## its parent row is where a volume slider can be added.
func _add_switch_row(page: Control, icon: String, title: String, enabled: bool, callback: Callable) -> Button:
	var row := _make_row(page, icon, title)
	var toggle := KidUI.make_button("", 28, Vector2(150, 64))
	toggle.toggle_mode = true
	toggle.button_pressed = enabled
	_paint_switch(toggle, enabled)
	toggle.toggled.connect(func(on: bool):
		_paint_switch(toggle, on)
		callback.call(on)
	)
	row.add_child(toggle)
	return toggle


func _add_volume_slider(row: Control, value: float, callback: Callable) -> HSlider:
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.custom_minimum_size = Vector2(380, 56)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_style_slider(slider)
	slider.value_changed.connect(callback)
	row.add_child(slider)
	row.move_child(slider, row.get_child_count() - 2)
	return slider


## A row with a round sign, a name and a button that shows the current
## choice; a tap moves to the next choice.
func _add_choice_row(page: Control, icon: String, title: String, value: String, callback: Callable) -> Button:
	var row := _make_row(page, icon, title)
	var button := KidUI.make_button(value, 26, Vector2(440, 64), COL_BLUE)
	button.pressed.connect(callback)
	row.add_child(button)
	return button


func _make_row(page: Control, icon: String, title: String) -> HBoxContainer:
	var holder := PanelContainer.new()
	holder.add_theme_stylebox_override("panel", KidUI.make_style(COL_ROW, Color(0, 0, 0, 0), 0, 22, 16))
	page.add_child(holder)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	holder.add_child(row)
	var badge := PanelContainer.new()
	badge.custom_minimum_size = Vector2(64, 64)
	badge.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFE07A"), Color("C9861A"), 3, 32, 0))
	badge.add_child(KidUI.make_label(icon, 32, KidUI.COL_DARK_GREEN))
	row.add_child(badge)
	var label := KidUI.make_label(title, 32, KidUI.COL_DARK_GREEN)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


func _paint_switch(toggle: Button, on: bool) -> void:
	toggle.text = "চালু" if on else "বন্ধ"
	KidUI.apply_candy_style(toggle, KidUI.COL_BUTTON if on else KidUI.COL_LOCKED, 32)


func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color("D9CBA6")
	track.set_corner_radius_all(10)
	track.content_margin_top = 10.0
	track.content_margin_bottom = 10.0
	slider.add_theme_stylebox_override("slider", track)
	var filled := StyleBoxFlat.new()
	filled.bg_color = KidUI.COL_BUTTON
	filled.set_corner_radius_all(10)
	filled.content_margin_top = 10.0
	filled.content_margin_bottom = 10.0
	slider.add_theme_stylebox_override("grabber_area", filled)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled)
	slider.add_theme_icon_override("grabber", _make_knob(Color("FFD54A")))
	slider.add_theme_icon_override("grabber_highlight", _make_knob(Color("FFE58A")))


## A round slider knob, big enough for a small finger.
func _make_knob(color: Color) -> Texture2D:
	var knob_size := 44
	var image := Image.create(knob_size, knob_size, false, Image.FORMAT_RGBA8)
	var center := Vector2(knob_size, knob_size) * 0.5
	var edge := color.darkened(0.35)
	for y in knob_size:
		for x in knob_size:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(center)
			if d <= 21.0:
				image.set_pixel(x, y, color if d < 17.5 else edge)
			elif d <= 22.0:
				image.set_pixel(x, y, Color(edge, 22.0 - d))
	return ImageTexture.create_from_image(image)


func _make_binding_cell(action_info: Dictionary) -> Control:
	var action_name := String(action_info.get("action", ""))
	var names: Array = ACTION_NAMES_BN.get(action_name, [String(action_info.get("label", action_name)), ""])
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(500, 0)
	var cell_style := KidUI.make_style(COL_ROW, Color(0, 0, 0, 0), 0, 18, 14)
	cell_style.content_margin_top = 4
	cell_style.content_margin_bottom = 4
	cell.add_theme_stylebox_override("panel", cell_style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	cell.add_child(row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", -10)
	row.add_child(text_box)
	var name_label := KidUI.make_label(str(names[0]), 22, KidUI.COL_DARK_GREEN)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text_box.add_child(name_label)
	var hint_label := KidUI.make_label(str(names[1]), 16, KidUI.COL_SOFT)
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	text_box.add_child(hint_label)
	var button := KidUI.make_button("", 20, Vector2(160, 50), COL_BLUE)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func(): _begin_rebind(action_name))
	row.add_child(button)
	_binding_buttons[action_name] = button
	_set_key_text(button, ControlsManager.get_binding_display(action_name), false)
	return cell


## Key names (A, Space, Left) read better in the Latin face; "চাপো..." in Bangla.
func _set_key_text(button: Button, text: String, bangla: bool) -> void:
	button.text = text
	var font: Font = UITheme.font_bangla if bangla else UITheme.font_button
	if font:
		button.add_theme_font_override("font", font)


# =============================================================================
# Tabs and texts
# =============================================================================

func _show_tab(index: int) -> void:
	for i in _pages.size():
		_pages[i].visible = i == index
	for i in _tab_buttons.size():
		var chosen := i == index
		KidUI.apply_candy_style(_tab_buttons[i], KidUI.COL_BUTTON if chosen else COL_TAB)
		var text_color := Color.WHITE if chosen else KidUI.COL_DARK_GREEN
		for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			_tab_buttons[i].add_theme_color_override(color_name, text_color)
	if index != 2 and _listening_action != "":
		_listening_action = ""
		_refresh_binding_buttons()
	_set_hint("")


func _set_hint(text: String) -> void:
	if _hint:
		_hint.text = text


func _graphics_text(level: String) -> String:
	return str(GRAPHICS_NAMES_BN.get(level, GraphicsSettings.get_display_name(level)))


func _background_text(choice: String = "") -> String:
	if choice.is_empty():
		choice = str(SaveManager.get_setting(AudioManager.BACKGROUND_SETTING_KEY, AudioManager.BACKGROUND_MIXED))
	return str(BACKGROUND_NAMES_BN.get(choice, AudioManager.get_background_sound_name(choice)))


func _parent_unlock_text() -> String:
	if ListenManager.is_all_unlocked():
		return "আবার আগের মতো করো"
	return "সব খুলে দাও"


# =============================================================================
# Actions
# =============================================================================

func _on_music_toggled(enabled: bool) -> void:
	_music_enabled = enabled
	AudioManager.set_music_enabled(enabled)
	AudioManager.play_ui_sound(AudioManager.ui_switch)


func _on_sfx_toggled(enabled: bool) -> void:
	_sfx_enabled = enabled
	AudioManager.set_sfx_enabled(enabled)
	AudioManager.play_ui_sound(AudioManager.ui_switch)


func _on_music_volume_changed(val: float) -> void:
	AudioManager.set_music_volume(val)


func _on_sfx_volume_changed(val: float) -> void:
	AudioManager.set_sfx_volume(val)


func _on_background_pressed() -> void:
	var choice: String = AudioManager.cycle_background_sound()
	_background_btn.text = _background_text(choice)
	var hints := {
		AudioManager.BACKGROUND_MIXED: "মেনুতে পাখি, খেলার সময় পুকুর।",
		AudioManager.BACKGROUND_BIRDS: "সবসময় সকালের পাখির ডাক।",
		AudioManager.BACKGROUND_POND: "সবসময় পুকুরের ব্যাঙ আর পাখি।",
	}
	_set_hint(str(hints.get(choice, "")))
	AudioManager.play_ui_sound(AudioManager.ui_click)


func _on_graphics_pressed() -> void:
	var level: String = GraphicsSettings.next_level(GraphicsSettings.get_level())
	GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_viewport(), level)
	_graphics_btn.text = _graphics_text(level)
	_set_hint("পুরো বদল পরের খেলা থেকে দেখা যাবে।")
	AudioManager.play_ui_sound(AudioManager.ui_click)


func _on_scene_pressed() -> void:
	ScenePlace.cycle_choice()
	_scene_btn.text = ScenePlace.get_choice_name()
	_set_hint("নতুন জায়গা পরের খেলা থেকে দেখা যাবে।")
	AudioManager.play_ui_sound(AudioManager.ui_click)


## Letters mode: a grown-up button that opens every stage (or locks them
## again). A small sum guards it so a child doesn't tap it by chance.
func _open_math_gate() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	if _math_gate and is_instance_valid(_math_gate):
		return
	var a := randi_range(6, 9)
	var b := randi_range(6, 9)
	var answer := a * b
	var choices: Array[int] = [answer]
	for offset in [a, -b, 10, -10, b + 1]:
		var wrong: int = answer + int(offset)
		if wrong > 0 and not choices.has(wrong) and choices.size() < 3:
			choices.append(wrong)
	choices.shuffle()

	var gate := ColorRect.new()
	gate.color = Color(0, 0, 0, 0.55)
	gate.position = Vector2.ZERO
	gate.size = KidUI.BASE_SIZE
	gate.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(gate)
	_math_gate = gate

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gate.add_child(center)

	var box := PanelContainer.new()
	var style := KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 5, 30, 34)
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	box.add_theme_stylebox_override("panel", style)
	center.add_child(box)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 16)
	box.add_child(vbox)
	vbox.add_child(KidUI.make_label("বড়দের জন্য", 30, KidUI.COL_SOFT))
	vbox.add_child(KidUI.make_label("%s × %s = কত?" % [KidUI.bn(a), KidUI.bn(b)], 48, KidUI.COL_DARK_GREEN))

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 16)
	vbox.add_child(row)
	for choice in choices:
		var btn := KidUI.make_button(KidUI.bn(choice), 36, Vector2(130, 80), COL_BLUE)
		btn.pressed.connect(_on_math_choice.bind(choice == answer))
		row.add_child(btn)

	var cancel := KidUI.make_button("বাতিল", 26, Vector2(180, 60), COL_TAN)
	cancel.pressed.connect(_close_math_gate)
	var cancel_row := CenterContainer.new()
	cancel_row.add_child(cancel)
	vbox.add_child(cancel_row)


func _on_math_choice(is_right: bool) -> void:
	_close_math_gate()
	if not is_right:
		_set_hint("উত্তর মেলেনি, স্টেজ যেমন ছিল তেমনই আছে।")
		return
	var unlock := not ListenManager.is_all_unlocked()
	ListenManager.set_all_unlocked(unlock)
	_parent_unlock_btn.text = _parent_unlock_text()
	_set_hint("সব স্টেজ খোলা হলো।" if unlock else "স্টেজ আবার একটা একটা করে খুলবে।")
	AudioManager.play_ui_sound(AudioManager.ui_cheer)


func _close_math_gate() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _math_gate and is_instance_valid(_math_gate):
		_math_gate.queue_free()
	_math_gate = null


func _begin_rebind(action: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _listening_action == action:
		_listening_action = ""
		_set_hint("")
		_refresh_binding_buttons()
		return
	_listening_action = action
	var names: Array = ACTION_NAMES_BN.get(action, [action, ""])
	_set_hint("\"%s\"-এর জন্য কিবোর্ডের একটা বাটন চাপো..." % str(names[0]))
	_refresh_binding_buttons()


func _refresh_binding_buttons() -> void:
	for action in _binding_buttons.keys():
		var button := _binding_buttons[action] as Button
		if button == null:
			continue
		if action == _listening_action:
			_set_key_text(button, "চাপো...", true)
		else:
			_set_key_text(button, ControlsManager.get_binding_display(String(action)), false)


func _on_reset_controls_pressed() -> void:
	ControlsManager.reset_to_defaults()
	_listening_action = ""
	_set_hint("কিবোর্ডের বাটন আগের মতো হলো।")
	_refresh_binding_buttons()
	AudioManager.play_ui_sound(AudioManager.ui_click)


func _input(event: InputEvent) -> void:
	if _listening_action == "":
		return
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
			return
		var keycode: int = int(key_event.physical_keycode) if int(key_event.physical_keycode) != 0 else int(key_event.keycode)
		if keycode == 0:
			return
		ControlsManager.set_binding(_listening_action, keycode)
		var names: Array = ACTION_NAMES_BN.get(_listening_action, [_listening_action, ""])
		_set_hint("\"%s\" এখন %s বাটনে।" % [str(names[0]), ControlsManager.get_binding_display(_listening_action)])
		_listening_action = ""
		_refresh_binding_buttons()
		AudioManager.play_ui_sound(AudioManager.ui_click)
		get_viewport().set_input_as_handled()


# =============================================================================
# Open and close
# =============================================================================

func _animate_in() -> void:
	_panel.scale = Vector2(0.85, 0.85)
	_panel.modulate.a = 0.0
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_property(_overlay, "color:a", 0.55, 0.2)
	tween.parallel().tween_property(_panel, "scale", Vector2.ONE, 0.3)
	tween.parallel().tween_property(_panel, "modulate:a", 1.0, 0.2)


func _animate_out() -> void:
	_listening_action = ""
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_panel, "scale", Vector2(0.9, 0.9), 0.15)
	tween.parallel().tween_property(_panel, "modulate:a", 0.0, 0.15)
	tween.parallel().tween_property(_overlay, "color:a", 0.0, 0.15)
	tween.tween_callback(queue_free)


func _on_close_pressed() -> void:
	SaveManager.save_now()
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_animate_out()
