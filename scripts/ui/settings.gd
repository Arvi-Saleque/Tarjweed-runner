extends "res://scripts/ui/kit/popup.gd"
## Settings - "আরও সেটিংস": what a grown-up sets now and then.
##   শব্দ         nature and game sounds, each on its own (on/off, how loud),
##                and which nature is heard;
##   খেলার জায়গা  the place the run goes through and the weather;
##   কিবোর্ড       keyboard keys (only on a computer).
## Opened from অভিভাবক কর্নার and, in a run, from the settings of the pause
## menu. Everything counts at once.

const ControlsManager = preload("res://scripts/input/controls_manager.gd")
const GameFeatures = preload("res://scripts/game_features.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const WeatherChoice = preload("res://scripts/settings/weather_choice.gd")
const ROW := Vector2(1010, 106)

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

var _tabs: Control
var _pages: Array[Control] = []
var _scene_btn: Button
var _weather_btn: Button
var _binding_buttons: Dictionary = {}
var _listening_action: String = ""
var _hint: Label


func _init() -> void:
	box = Vector2(1110, 742)
	title = "আরও সেটিংস"
	name = "MoreSettings"


func _fill() -> void:
	ControlsManager.ensure_controls_ready()
	var words := ["Sound" if Lang.is_en() else "শব্দ", "খেলার জায়গা"]
	if _has_keys_page():
		words.append("কিবোর্ড")
	_tabs = Kit.Segments.new().setup(300.0 * float(words.size()), range(words.size()), words, "0", 82.0, 38)
	_tabs.position = Vector2((box.x - _tabs.size.x) * 0.5, 62)
	_tabs.connect("picked", func(id: String) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_switch)
		_show_tab(int(id)))
	panel.add_child(_tabs)
	_hint = Kit.label("", 28, Color("8A5A10"))
	_hint.position = Vector2(50, 522)
	_hint.size = Vector2(ROW.x, 48)
	panel.add_child(_hint)
	_pages = [_sound_page(), _place_page()]
	if _has_keys_page():
		_pages.append(_keys_page())
	for page in _pages:
		page.position = Vector2(50, 166)
		page.mouse_filter = Control.MOUSE_FILTER_IGNORE
		panel.add_child(page)
	var done: Button = Kit.PillButton.new().setup("ঠিক আছে", "green", Vector2(340, 104), 44, "s_check")
	done.name = "Done"
	done.position = Vector2((box.x - 340.0) * 0.5, 594)
	done.pressed.connect(close)
	panel.add_child(done)
	_show_tab(0)


## Keyboard keys only matter on a computer; a phone or tablet hides the tab.
func _has_keys_page() -> bool:
	return not OS.has_feature("mobile")


func _sound_page() -> Control:
	var page := Control.new()
	_sound_row(page, 0, "প্রকৃতির শব্দ", "Nature", AudioManager.is_music_enabled(), AudioManager.get_music_volume(), AudioManager.set_music_enabled, AudioManager.set_music_volume)
	_sound_row(page, 1, "খেলার শব্দ", "Game", AudioManager.is_sfx_enabled(), AudioManager.get_sfx_volume(), AudioManager.set_sfx_enabled, AudioManager.set_sfx_volume)
	var row := Kit.row(ROW, "i_photo", "প্রকৃতি")
	row.position.y = 236
	page.add_child(row)
	var choice := str(SaveManager.get_setting(AudioManager.BACKGROUND_SETTING_KEY, AudioManager.BACKGROUND_MIXED))
	var ids: Array = BACKGROUND_NAMES_BN.keys()
	var pick: Control = Kit.Segments.new().setup(690, ids, ids.map(func(id: String) -> String: return str(BACKGROUND_NAMES_BN[id])), choice if ids.has(choice) else "mixed", 84.0, 30)
	pick.name = "Background"
	pick.position = Vector2(ROW.x - 710, 7)
	pick.connect("picked", func(id: String) -> void:
		AudioManager.set_background_sound(id)
		_set_hint(str({"mixed": "মেনুতে পাখি, খেলার সময় পুকুর।", "birds": "সবসময় সকালের পাখির ডাক।", "pond": "সবসময় পুকুরের ব্যাঙ আর পাখি।"}.get(id, "")))
		AudioManager.play_ui_sound(AudioManager.ui_switch))
	row.add_child(pick)
	return page


func _sound_row(page: Control, index: int, text: String, key: String, on: bool, volume: float, turn: Callable, loud: Callable) -> void:
	var row := Kit.row(ROW, "i_sound", text)
	row.position.y = 118.0 * float(index)
	page.add_child(row)
	var slide: Control = Kit.Loudness.new().setup(360, volume, 0.0)
	slide.name = key + "Volume"
	slide.position = Vector2(ROW.x - 560, 5)
	slide.connect("changed", func(value: float) -> void: loud.call(value))
	slide.connect("released", func() -> void: AudioManager.play_ui_sound(AudioManager.ui_click))
	row.add_child(slide)
	var knob: Button = Kit.Switch.new().setup(on)
	knob.name = key
	knob.position = Vector2(ROW.x - 176, 7)
	knob.connect("changed", func(is_on: bool) -> void:
		turn.call(is_on)
		AudioManager.play_ui_sound(AudioManager.ui_switch))
	row.add_child(knob)


func _place_page() -> Control:
	var page := Control.new()
	if GameFeatures.LETTERS_ONLY:
		_scene_btn = _choice_row(page, 0, "i_map", "খেলার জায়গা", ScenePlace.get_choice_name(), func() -> void:
			ScenePlace.cycle_choice()
			(_scene_btn.get("word") as Label).text = ScenePlace.get_choice_name()
			_set_hint("নতুন জায়গা পরের খেলা থেকে দেখা যাবে।"))
		_weather_btn = _choice_row(page, 1, "i_photo", "আবহাওয়া", WeatherChoice.get_choice_name(), func() -> void:
			WeatherChoice.cycle_choice()
			(_weather_btn.get("word") as Label).text = WeatherChoice.get_choice_name()
			_set_hint("নতুন আবহাওয়া পরের খেলা থেকে দেখা যাবে।"))
	return page


## A name and a green button with the choice; a tap goes to the next one.
func _choice_row(page: Control, index: int, picture: String, text: String, value: String, next: Callable) -> Button:
	var row := Kit.row(ROW, picture, text)
	row.position.y = 118.0 * float(index)
	page.add_child(row)
	var button: Button = Kit.PillButton.new().setup(value, "green", Vector2(500, 88), 36)
	button.position = Vector2(ROW.x - 520, 7)
	button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		next.call())
	row.add_child(button)
	return button


func _keys_page() -> Control:
	var page := GridContainer.new()
	page.columns = 2
	page.size = Vector2(ROW.x, 340)
	page.add_theme_constant_override("h_separation", 14)
	page.add_theme_constant_override("v_separation", 8)
	for action_info in ControlsManager.get_actions():
		page.add_child(_make_binding_cell(action_info))
	var reset := KidUI.make_button("আগের বাটনে ফেরাও", 24, Vector2(320, 60), Kit.GREEN)
	reset.pressed.connect(_on_reset_controls_pressed)
	# The reset button takes the last grid cell (7 keys leave one free).
	var reset_cell := CenterContainer.new()
	reset_cell.add_child(reset)
	page.add_child(reset_cell)
	return page


func _make_binding_cell(action_info: Dictionary) -> Control:
	var action_name := String(action_info.get("action", ""))
	var names: Array = ACTION_NAMES_BN.get(action_name, [String(action_info.get("label", action_name)), ""])
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(500, 0)
	var cell_style := KidUI.make_style(Color("FFFAEE"), Color(0, 0, 0, 0), 0, 18, 14)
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
	var button := KidUI.make_button("", 20, Vector2(160, 50), Kit.GREEN)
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


func _show_tab(index: int) -> void:
	for i in _pages.size():
		_pages[i].visible = i == index
	_tabs.call("choose", str(index))
	if index != 2 and _listening_action != "":
		_listening_action = ""
		_refresh_binding_buttons()
	_set_hint("")


func _set_hint(text: String) -> void:
	_hint.text = text


func _begin_rebind(action: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _listening_action == action:
		_listening_action = ""
		_set_hint("")
		_refresh_binding_buttons()
		return
	_listening_action = action
	var names: Array = ACTION_NAMES_BN.get(action, [action, ""])
	_set_hint(Lang.f("\"%s\"-এর জন্য কিবোর্ডের একটা বাটন চাপো...", str(names[0])))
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
		_set_hint(Lang.f("\"%s\" এখন %s বাটনে।", [str(names[0]), ControlsManager.get_binding_display(_listening_action)]))
		_listening_action = ""
		_refresh_binding_buttons()
		AudioManager.play_ui_sound(AudioManager.ui_click)
		get_viewport().set_input_as_handled()


func close() -> void:
	SaveManager.save_now()
	super.close()


func _on_close_pressed() -> void:
	close()
