extends Control
## ExtremeLaunch - the Extreme Adventure start screen, opened from the
## flame button on the home screen. It looks like a game's start screen, not
## a settings page: the chosen ride stands in 3D on a wet road with its
## headlights on (ExtremeStage), the sky follows the chosen level, and the
## few choices sit around it: rides on the left, place and records on the
## right, the level and one big START button at the bottom. Sound and
## effects sit behind the gear.
##
## It is a different world from the children's screens on purpose (dark
## ember colours instead of green wood), so nobody mistakes it for a
## letters level, and it says who it is for. A grown-up can hide the whole
## mode in the grown-ups' corner.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const KenneySkin = preload("res://scripts/ui/kenney_skin.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const ExtremeStageScript = preload("res://scripts/extreme/extreme_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## Rides that are ready to play. The others show "শীঘ্রই" for now.
const READY_RIDES: Array[String] = ["runner", "car", "bike", "boat"]
const GAME_SCENE := "res://scenes/game.tscn"
const COL_EMBER := Color("FF7A1A")
const COL_TEXT := Color("FFF3E6")
const COL_DIM := Color(1, 0.93, 0.85, 0.72)
const COL_GOLD := Color("FFC94A")
const COL_OUTLINE := Color("1A0804")
## Tints for the grey Kenney pieces: a dark card, and orange when chosen.
const TINT_CARD := Color(0.34, 0.3, 0.36, 0.9)
const TINT_CHOSEN := Color(1.0, 0.56, 0.22, 1.0)
const SHAKE_NAMES: Array[String] = ["বন্ধ", "হালকা", "পুরো"]

var _root: Control
var _stage: Node3D
var _ride_cards: Dictionary = {}
var _place_box: VBoxContainer
var _records_title: Label
var _records: Label
var _settings_layer: Control
var _sound_button: Button
var _shake_button: Button
var _flash_button: Button
var _haptic_button: Button
var _volume_label: Label
var _diff_buttons: Dictionary = {}
var _shown_ride: String = ""


func _ready() -> void:
	if not READY_RIDES.has(ExtremeMode.get_ride()):
		ExtremeMode.set_ride(READY_RIDES[0])
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# The 3D stage fills the screen behind everything.
	var box := SubViewportContainer.new()
	box.stretch = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(box)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.msaa_3d = Viewport.MSAA_DISABLED if GraphicsSettings.get_level() == "low" else Viewport.MSAA_2X
	box.add_child(viewport)
	_stage = Node3D.new()
	_stage.set_script(ExtremeStageScript)
	viewport.add_child(_stage)
	# Dark at the top and bottom edges, so the words read on any sky.
	add_child(_shade(true))
	add_child(_shade(false))
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	KidUI.fit_root(self, _root)
	_build()
	_refresh()
	KidUI.open_screen(self, _root)


func _shade(top: bool) -> TextureRect:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(0.03, 0.02, 0.03, 0.78))
	gradient.set_color(1, Color(0.03, 0.02, 0.03, 0.0))
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.5, 0.0 if top else 1.0)
	tex.fill_to = Vector2(0.5, 1.0 if top else 0.0)
	tex.width = 8
	tex.height = 128
	var rect := TextureRect.new()
	rect.texture = tex
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
	rect.anchor_bottom = 0.22 if top else 1.0
	rect.anchor_top = 0.0 if top else 0.62
	rect.offset_top = 0
	rect.offset_bottom = 0
	return rect


func _label(text: String, size: int, color: Color, outline: int = 6) -> Label:
	var label := KidUI.make_label(text, size, color)
	if outline > 0:
		label.add_theme_constant_override("outline_size", outline)
		label.add_theme_color_override("font_outline_color", COL_OUTLINE)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _left(label: Label) -> Label:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label


func _kenney_button(text: String, size: int, at: Vector2, button_size: Vector2) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.text = text
	button.position = at
	button.size = button_size
	button.add_theme_font_size_override("font_size", size)
	button.add_theme_color_override("font_color", COL_TEXT)
	button.add_theme_color_override("font_hover_color", COL_TEXT)
	button.add_theme_color_override("font_pressed_color", COL_TEXT)
	button.add_theme_constant_override("outline_size", 5)
	button.add_theme_color_override("font_outline_color", COL_OUTLINE)
	KenneySkin.skin_button(button, "grey_rect_flat", TINT_CARD)
	return button


func _build() -> void:
	# Title, top left.
	var flame := Control.new()
	flame.set_script(MapIconScript)
	flame.set("kind", "flame")
	flame.position = Vector2(34, 20)
	flame.size = Vector2(80, 80)
	flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(flame)
	var title := _left(_label("এক্সট্রিম অ্যাডভেঞ্চার", 56, COL_TEXT, 10))
	title.position = Vector2(124, 16)
	title.size = Vector2(800, 80)
	_root.add_child(title)
	var sub := _left(_label("পড়া নেই, শুধু রোমাঞ্চ  ·  কিশোর ও বড়দের জন্য", 24, COL_EMBER))
	sub.position = Vector2(128, 92)
	sub.size = Vector2(900, 38)
	_root.add_child(sub)

	# Gear and close, top right.
	var gear := KidUI.make_round_button("settings", 84, Color(0.3, 0.26, 0.32))
	gear.position = Vector2(1384, 22)
	gear.pressed.connect(_open_settings)
	_root.add_child(gear)
	var close := KidUI.make_close_button(84)
	close.position = Vector2(1488, 22)
	close.pressed.connect(_close)
	_root.add_child(close)

	# Rides, a tall column on the left.
	var y := 156.0
	for ride in ExtremeMode.RIDES:
		var ready := READY_RIDES.has(ride)
		var card := _kenney_button("", 20, Vector2(36, y), Vector2(344, 140))
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", ride)
		icon.position = Vector2(14, 14)
		icon.size = Vector2(118, 100)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon)
		var name_label := _left(_label(ExtremeMode.ride_name(ride), 36, COL_TEXT))
		name_label.position = Vector2(140, 6)
		name_label.size = Vector2(190, 50)
		card.add_child(name_label)
		var line := _left(_label(str(ExtremeMode.RIDE_LINES.get(ride, "")) if ready else "শীঘ্রই আসছে", 18, COL_DIM, 4))
		line.position = Vector2(140, 54)
		line.size = Vector2(194, 70)
		line.add_theme_constant_override("line_spacing", -6)
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		card.add_child(line)
		if not ready:
			card.disabled = true
		else:
			card.pressed.connect(_pick_ride.bind(ride))
		_root.add_child(card)
		_ride_cards[ride] = card
		y += 154.0

	# Place and records, on the right.
	var place_title := _left(_label("কোথায়?", 28, COL_GOLD))
	place_title.position = Vector2(1214, 152)
	place_title.size = Vector2(340, 44)
	_root.add_child(place_title)
	_place_box = VBoxContainer.new()
	_place_box.position = Vector2(1210, 200)
	_place_box.size = Vector2(350, 172)
	_place_box.add_theme_constant_override("separation", 12)
	_root.add_child(_place_box)
	var rec_panel := Panel.new()
	rec_panel.position = Vector2(1210, 392)
	rec_panel.size = Vector2(350, 262)
	rec_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rec_panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.06, 0.05, 0.07, 0.72), COL_GOLD, 2, 22))
	_root.add_child(rec_panel)
	_records_title = _left(_label("", 25, COL_GOLD, 4))
	_records_title.position = Vector2(1232, 402)
	_records_title.size = Vector2(316, 40)
	_root.add_child(_records_title)
	_records = _left(_label("", 23, COL_TEXT, 4))
	_records.position = Vector2(1232, 446)
	_records.size = Vector2(316, 196)
	_records.add_theme_constant_override("line_spacing", -4)
	_records.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_records.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_records)

	# Level: three tiles above START, bottom centre.
	var dx := 412.0
	for diff in ExtremeMode.DIFFICULTIES:
		var button := _kenney_button("", 20, Vector2(dx, 620), Vector2(248, 114))
		button.pressed.connect(_pick_difficulty.bind(diff))
		var name_l := _label(str(ExtremeMode.DIFFICULTY_NAMES[diff]), 32, COL_TEXT)
		name_l.position = Vector2(0, 2)
		name_l.size = Vector2(248, 44)
		button.add_child(name_l)
		var line_l := _label(str(ExtremeMode.DIFFICULTY_LINES[diff]), 15, COL_DIM, 4)
		line_l.position = Vector2(14, 44)
		line_l.size = Vector2(220, 56)
		line_l.add_theme_constant_override("line_spacing", -6)
		line_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line_l.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		button.add_child(line_l)
		_root.add_child(button)
		_diff_buttons[diff] = button
		dx += 262.0

	var start := _kenney_button("▶  এক্সট্রিম রান শুরু", 46, Vector2(500, 752), Vector2(600, 118))
	KenneySkin.skin_button(start, "yellow_rect_gloss", Color(1.0, 0.66, 0.42))
	start.pivot_offset = start.size * 0.5
	start.pressed.connect(_start)
	_root.add_child(start)
	KidUI.breathe(start, 0.025, 1.6)

	_build_settings()


## Sound and effects, in a small window behind the gear.
func _build_settings() -> void:
	_settings_layer = Control.new()
	_settings_layer.size = KidUI.BASE_SIZE
	_settings_layer.visible = false
	_root.add_child(_settings_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.size = KidUI.BASE_SIZE
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_close_settings())
	_settings_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(440, 170)
	panel.size = Vector2(720, 540)
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.1, 0.08, 0.11, 0.96), COL_EMBER, 3, 28))
	_settings_layer.add_child(panel)
	var title := _label("শব্দ ও এফেক্ট", 36, COL_TEXT)
	title.position = Vector2(440, 186)
	title.size = Vector2(720, 56)
	_settings_layer.add_child(title)
	_sound_button = _kenney_button("", 26, Vector2(480, 256), Vector2(640, 84))
	_sound_button.pressed.connect(_cycle_sound)
	_settings_layer.add_child(_sound_button)
	_shake_button = _kenney_button("", 23, Vector2(480, 354), Vector2(312, 84))
	_shake_button.pressed.connect(_cycle_shake)
	_settings_layer.add_child(_shake_button)
	_flash_button = _kenney_button("", 23, Vector2(808, 354), Vector2(312, 84))
	_flash_button.pressed.connect(_toggle_flash)
	_settings_layer.add_child(_flash_button)
	_haptic_button = _kenney_button("", 23, Vector2(480, 452), Vector2(312, 84))
	_haptic_button.pressed.connect(_toggle_haptics)
	_settings_layer.add_child(_haptic_button)
	var minus := _kenney_button("−", 34, Vector2(808, 452), Vector2(84, 84))
	KenneySkin.skin_button(minus, "grey_square_flat", TINT_CARD)
	minus.pressed.connect(_change_volume.bind(-0.1))
	_settings_layer.add_child(minus)
	_volume_label = _label("", 23, COL_TEXT, 4)
	_volume_label.position = Vector2(892, 452)
	_volume_label.size = Vector2(144, 76)
	_settings_layer.add_child(_volume_label)
	var plus := _kenney_button("+", 34, Vector2(1036, 452), Vector2(84, 84))
	KenneySkin.skin_button(plus, "grey_square_flat", TINT_CARD)
	plus.pressed.connect(_change_volume.bind(0.1))
	_settings_layer.add_child(plus)
	var done := _kenney_button("ঠিক আছে", 30, Vector2(640, 586), Vector2(320, 96))
	KenneySkin.skin_button(done, "grey_rect_flat", TINT_CHOSEN)
	done.pressed.connect(_close_settings)
	_settings_layer.add_child(done)


func _open_settings() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_settings_layer.visible = true


func _close_settings() -> void:
	if _settings_layer.visible:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_settings_layer.visible = false


func _refresh() -> void:
	var ride := ExtremeMode.get_ride()
	for key: String in _ride_cards:
		var card: Button = _ride_cards[key]
		if not card.disabled:
			KenneySkin.skin_button(card, "grey_rect_flat", TINT_CHOSEN if key == ride else TINT_CARD)
	for child in _place_box.get_children():
		child.queue_free()
	var places: Array = ExtremeMode.RIDE_PLACES.get(ride, [])
	var chosen := ExtremeMode.get_place(ride)
	for place in places:
		var on: bool = str(place) == chosen
		var chip := _kenney_button(("✓  " if on else "") + ExtremeMode.place_name(ride, str(place)), 24, Vector2.ZERO, Vector2(350, 80))
		chip.custom_minimum_size = Vector2(350, 80)
		KenneySkin.skin_button(chip, "grey_rect_flat", TINT_CHOSEN if on else TINT_CARD)
		chip.pressed.connect(_pick_place.bind(str(place)))
		_place_box.add_child(chip)
	var diff := ExtremeMode.get_difficulty()
	for key: String in _diff_buttons:
		var button: Button = _diff_buttons[key]
		var col: Color = ExtremeMode.DIFFICULTY_COLORS[key]
		KenneySkin.skin_button(button, "grey_rect_flat", col.lerp(Color.WHITE, 0.08) if key == diff else TINT_CARD)
	var rec := ExtremeMode.get_record(ride, diff)
	var level := str(ExtremeMode.DIFFICULTY_NAMES[diff])
	_records_title.text = "সেরা রেকর্ড · %s" % level
	if int(rec.get("runs", 0)) == 0:
		_records.text = "এই লেভেলে এখনো খেলা হয়নি।\nপ্রথম রানেই রেকর্ড!"
	else:
		_records.text = "স্কোর  %s\nদূরত্ব  %s মি\nটিকে থাকা  %s\nমোট রান  %s" % [
			KidUI.bn(int(rec.get("score", 0))), KidUI.bn(int(rec.get("distance", 0))),
			_bn_any(ExtremeMode.format_time(float(rec.get("time", 0.0)))), KidUI.bn(int(rec.get("runs", 0))),
		]
	_sound_button.text = "শব্দ: %s" % str(ExtremeMode.SOUND_NAMES.get(ExtremeMode.get_sound(), ""))
	_shake_button.text = "ক্যামেরা কাঁপা: %s" % SHAKE_NAMES[clampi(ExtremeMode.get_shake(), 0, 2)]
	_flash_button.text = "বিদ্যুৎ চমক: %s" % ("চালু" if ExtremeMode.get_flash() else "বন্ধ")
	_haptic_button.text = "ভাইব্রেশন: %s" % ("চালু" if ExtremeMode.get_haptics() else "বন্ধ")
	_volume_label.text = "আওয়াজ\n%s%%" % KidUI.bn(int(round(ExtremeMode.get_volume() * 100.0)))
	if _stage:
		if ride != _shown_ride:
			_shown_ride = ride
			_stage.call("show_ride", ride)
		_stage.call("set_mood", diff)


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
		if _settings_layer.visible:
			_close_settings()
		else:
			_close()
