extends Control
## ExtremeLaunch - the Extreme Adventure start screen, opened from the
## flame button on the home screen. One look, one big button: pick a ride
## and a place, see your records, set the sound and effects, and go.
##
## It is a different world from the children's screens on purpose (dark
## ember colours instead of green wood), so nobody mistakes it for a
## letters level, and it says who it is for. A grown-up can hide the whole
## mode in the grown-ups' corner.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")

## Rides that are ready to play. The others show "শীঘ্রই" for now.
const READY_RIDES: Array[String] = ["runner", "car", "bike", "boat"]
const GAME_SCENE := "res://scenes/game.tscn"
const COL_BG_TOP := Color("1A0F14")
const COL_BG_BOTTOM := Color("4A1A0C")
const COL_EMBER := Color("FF7A1A")
const COL_CARD := Color(1, 1, 1, 0.07)
const COL_TEXT := Color("FFF3E6")
const COL_DIM := Color(1, 0.93, 0.85, 0.62)
const SHAKE_NAMES: Array[String] = ["বন্ধ", "হালকা", "পুরো"]

var _root: Control
var _ride_cards: Dictionary = {}
var _place_row: HBoxContainer
var _records: Label
var _sound_button: Button
var _shake_button: Button
var _flash_button: Button
var _haptic_button: Button
var _volume_label: Label
var _diff_buttons: Dictionary = {}


func _ready() -> void:
	if not READY_RIDES.has(ExtremeMode.get_ride()):
		ExtremeMode.set_ride(READY_RIDES[0])
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.texture = _gradient()
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	KidUI.fit_root(self, _root)
	_build()
	_refresh()
	KidUI.open_screen(self, _root)


func _gradient() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, COL_BG_TOP)
	gradient.set_color(1, COL_BG_BOTTOM)
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 16
	tex.height = 256
	return tex


func _label(text: String, size: int, color: Color) -> Label:
	return KidUI.make_label(text, size, color)


func _dark_button(text: String, size: int, min_size: Vector2) -> Button:
	var button := KidUI.make_button(text, size, min_size, Color(0.22, 0.16, 0.2))
	return button


func _build() -> void:
	var flame := Control.new()
	flame.set_script(MapIconScript)
	flame.set("kind", "flame")
	flame.position = Vector2(500, 28)
	flame.size = Vector2(92, 92)
	flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(flame)
	var title := _label("এক্সট্রিম অ্যাডভেঞ্চার", 66, COL_TEXT)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color("2A0A04"))
	title.position = Vector2(560, 26)
	title.size = Vector2(620, 96)
	_root.add_child(title)
	var sub := _label("পড়া নেই, শুধু রোমাঞ্চ  ·  কিশোর ও বড়দের জন্য", 28, COL_EMBER)
	sub.position = Vector2(300, 118)
	sub.size = Vector2(1000, 44)
	_root.add_child(sub)
	var tags := _label("বাঁকা রাস্তা  ·  সেতু-সুড়ঙ্গ  ·  হঠাৎ ঝড়, বন্যা, পাথর ধস  ·  হাই স্কোর", 22, COL_DIM)
	tags.position = Vector2(300, 154)
	tags.size = Vector2(1000, 36)
	_root.add_child(tags)

	var close := KidUI.make_close_button(76)
	close.position = Vector2(1490, 24)
	close.pressed.connect(_close)
	_root.add_child(close)

	# Rides.
	var x := 150.0
	for ride in ExtremeMode.RIDES:
		var ready := READY_RIDES.has(ride)
		var card := Button.new()
		card.focus_mode = Control.FOCUS_NONE
		card.position = Vector2(x, 196)
		card.size = Vector2(300, 196)
		card.add_theme_stylebox_override("normal", KidUI.make_style(COL_CARD, Color(1, 1, 1, 0.18), 3, 26))
		card.add_theme_stylebox_override("hover", KidUI.make_style(Color(1, 1, 1, 0.12), COL_EMBER, 3, 26))
		card.add_theme_stylebox_override("pressed", KidUI.make_style(Color(1, 1, 1, 0.16), COL_EMBER, 3, 26))
		card.add_theme_stylebox_override("disabled", KidUI.make_style(Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.08), 3, 26))
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", ride)
		icon.position = Vector2(95, 10)
		icon.size = Vector2(110, 96)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon)
		var name_label := _label(ExtremeMode.ride_name(ride), 36, COL_TEXT)
		name_label.position = Vector2(0, 104)
		name_label.size = Vector2(300, 50)
		card.add_child(name_label)
		var line := _label(str(ExtremeMode.RIDE_LINES.get(ride, "")) if ready else "শীঘ্রই আসছে", 20, COL_DIM)
		line.position = Vector2(0, 148)
		line.size = Vector2(300, 34)
		card.add_child(line)
		if not ready:
			card.disabled = true
			card.modulate = Color(1, 1, 1, 0.45)
		else:
			card.pressed.connect(_pick_ride.bind(ride))
		_root.add_child(card)
		_ride_cards[ride] = card
		x += 330.0

	# Level: Hard, Extreme, Nightmare.
	var diff_title := _label("লেভেল", 26, COL_DIM)
	diff_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	diff_title.position = Vector2(150, 414)
	diff_title.size = Vector2(150, 62)
	_root.add_child(diff_title)
	var dx := 290.0
	for diff in ExtremeMode.DIFFICULTIES:
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.position = Vector2(dx, 404)
		button.size = Vector2(380, 80)
		button.pressed.connect(_pick_difficulty.bind(diff))
		var name_l := _label(str(ExtremeMode.DIFFICULTY_NAMES[diff]), 30, COL_TEXT)
		name_l.position = Vector2(0, 4)
		name_l.size = Vector2(380, 40)
		button.add_child(name_l)
		var line_l := _label(str(ExtremeMode.DIFFICULTY_LINES[diff]), 19, COL_DIM)
		line_l.position = Vector2(0, 44)
		line_l.size = Vector2(380, 30)
		button.add_child(line_l)
		_root.add_child(button)
		_diff_buttons[diff] = button
		dx += 395.0

	# Place.
	var place_title := _label("কোথায়?", 26, COL_DIM)
	place_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	place_title.position = Vector2(150, 504)
	place_title.size = Vector2(200, 50)
	_root.add_child(place_title)
	_place_row = HBoxContainer.new()
	_place_row.position = Vector2(280, 500)
	_place_row.add_theme_constant_override("separation", 16)
	_root.add_child(_place_row)

	# Records.
	var rec_panel := Panel.new()
	rec_panel.position = Vector2(150, 576)
	rec_panel.size = Vector2(620, 152)
	rec_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rec_panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.08, 0.07, 0.09, 0.6), Color("FFC94A"), 2, 22))
	_root.add_child(rec_panel)
	var rec_title := _label("সেরা রেকর্ড", 26, Color("FFC94A"))
	rec_title.position = Vector2(150, 582)
	rec_title.size = Vector2(620, 40)
	_root.add_child(rec_title)
	_records = _label("", 23, COL_TEXT)
	_records.position = Vector2(170, 618)
	_records.size = Vector2(580, 106)
	_records.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_records)

	# Settings: sound and effects.
	var set_panel := Panel.new()
	set_panel.position = Vector2(800, 500)
	set_panel.size = Vector2(650, 228)
	set_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_panel.add_theme_stylebox_override("panel", KidUI.make_style(COL_CARD, Color(1, 1, 1, 0.16), 2, 22))
	_root.add_child(set_panel)
	_sound_button = _dark_button("", 24, Vector2(610, 56))
	_sound_button.position = Vector2(820, 516)
	_sound_button.pressed.connect(_cycle_sound)
	_root.add_child(_sound_button)
	_shake_button = _dark_button("", 22, Vector2(300, 56))
	_shake_button.position = Vector2(820, 584)
	_shake_button.pressed.connect(_cycle_shake)
	_root.add_child(_shake_button)
	_flash_button = _dark_button("", 22, Vector2(300, 56))
	_flash_button.position = Vector2(1130, 584)
	_flash_button.pressed.connect(_toggle_flash)
	_root.add_child(_flash_button)
	_haptic_button = _dark_button("", 22, Vector2(300, 56))
	_haptic_button.position = Vector2(820, 652)
	_haptic_button.pressed.connect(_toggle_haptics)
	_root.add_child(_haptic_button)
	var minus := _dark_button("−", 30, Vector2(64, 56))
	minus.position = Vector2(1130, 652)
	minus.pressed.connect(_change_volume.bind(-0.1))
	_root.add_child(minus)
	_volume_label = _label("", 22, COL_TEXT)
	_volume_label.position = Vector2(1196, 652)
	_volume_label.size = Vector2(170, 56)
	_root.add_child(_volume_label)
	var plus := _dark_button("+", 30, Vector2(64, 56))
	plus.position = Vector2(1366, 652)
	plus.pressed.connect(_change_volume.bind(0.1))
	_root.add_child(plus)

	var start := KidUI.make_glossy_button("▶  এক্সট্রিম রান শুরু", 50, Vector2(640, 108), COL_EMBER, 34)
	start.position = Vector2(480, 752)
	start.pressed.connect(_start)
	_root.add_child(start)
	KidUI.breathe(start, 0.025, 1.6)


func _refresh() -> void:
	var ride := ExtremeMode.get_ride()
	for key: String in _ride_cards:
		var card: Button = _ride_cards[key]
		var on: bool = key == ride
		card.add_theme_stylebox_override("normal", KidUI.make_style(Color(1, 0.48, 0.1, 0.18) if on else COL_CARD, COL_EMBER if on else Color(1, 1, 1, 0.18), 5 if on else 3, 26))
	for child in _place_row.get_children():
		child.queue_free()
	var places: Array = ExtremeMode.RIDE_PLACES.get(ride, [])
	var chosen := ExtremeMode.get_place(ride)
	for place in places:
		var on: bool = str(place) == chosen
		var chip := KidUI.make_button(("✓ " if on else "") + ExtremeMode.place_name(ride, str(place)), 24, Vector2(0, 60), COL_EMBER if on else Color(0.22, 0.16, 0.2))
		chip.custom_minimum_size = Vector2(240, 60)
		chip.pressed.connect(_pick_place.bind(str(place)))
		_place_row.add_child(chip)
	var diff := ExtremeMode.get_difficulty()
	for key: String in _diff_buttons:
		var button: Button = _diff_buttons[key]
		var col: Color = ExtremeMode.DIFFICULTY_COLORS[key]
		var on: bool = key == diff
		var bg := Color(col.r, col.g, col.b, 0.32 if on else 0.06)
		button.add_theme_stylebox_override("normal", KidUI.make_style(bg, col if on else Color(1, 1, 1, 0.16), 5 if on else 2, 22))
		button.add_theme_stylebox_override("hover", KidUI.make_style(Color(col.r, col.g, col.b, 0.22), col, 3, 22))
		button.add_theme_stylebox_override("pressed", KidUI.make_style(Color(col.r, col.g, col.b, 0.4), col, 5, 22))
	var rec := ExtremeMode.get_record(ride, diff)
	var level := str(ExtremeMode.DIFFICULTY_NAMES[diff])
	if int(rec.get("runs", 0)) == 0:
		_records.text = "%s লেভেলে এখনো খেলা হয়নি।\nপ্রথম রানেই রেকর্ড!" % level
	else:
		_records.text = "%s: স্কোর %s  ·  %s মি\nটিকে থাকা %s  ·  মোট রান %s" % [
			level, KidUI.bn(int(rec.get("score", 0))), KidUI.bn(int(rec.get("distance", 0))),
			_bn_any(ExtremeMode.format_time(float(rec.get("time", 0.0)))), KidUI.bn(int(rec.get("runs", 0))),
		]
	_sound_button.text = "শব্দ: %s" % str(ExtremeMode.SOUND_NAMES.get(ExtremeMode.get_sound(), ""))
	_shake_button.text = "ক্যামেরা কাঁপা: %s" % SHAKE_NAMES[clampi(ExtremeMode.get_shake(), 0, 2)]
	_flash_button.text = "বিদ্যুৎ চমক: %s" % ("চালু" if ExtremeMode.get_flash() else "বন্ধ")
	_haptic_button.text = "ভাইব্রেশন: %s" % ("চালু" if ExtremeMode.get_haptics() else "বন্ধ")
	_volume_label.text = "আওয়াজ %s%%" % KidUI.bn(int(round(ExtremeMode.get_volume() * 100.0)))


static func _bn_any(text: String) -> String:
	var out := ""
	for ch in text:
		out += KidUI.BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


func _pick_ride(ride: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ExtremeMode.set_ride(ride)
	_refresh()


func _pick_difficulty(diff: String) -> void:
	ExtremeMode.set_difficulty(diff)
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_refresh()


func _pick_place(place: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ExtremeMode.set_place(ExtremeMode.get_ride(), place)
	_refresh()


func _cycle_sound() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	var index := ExtremeMode.SOUNDS.find(ExtremeMode.get_sound())
	ExtremeMode.set_sound(ExtremeMode.SOUNDS[(index + 1) % ExtremeMode.SOUNDS.size()])
	_refresh()


func _cycle_shake() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	ExtremeMode.set_shake((ExtremeMode.get_shake() + 1) % 3)
	_refresh()


func _toggle_flash() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	ExtremeMode.set_flash(not ExtremeMode.get_flash())
	_refresh()


func _toggle_haptics() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	ExtremeMode.set_haptics(not ExtremeMode.get_haptics())
	if ExtremeMode.get_haptics():
		Input.vibrate_handheld(60)
	_refresh()


func _change_volume(step: float) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ExtremeMode.set_volume(clampf(ExtremeMode.get_volume() + step, 0.0, 1.0))
	_refresh()


func _start() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	SaveManager.save_now()
	GameManager.current_mode = ExtremeMode.MODE
	GameManager.current_visual_theme = "nature"
	SceneManager.change_scene(GAME_SCENE)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	SaveManager.save_now()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
