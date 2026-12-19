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
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const PlaneRig = preload("res://scripts/extreme/plane_rig.gd")
const ExtremeGarage = preload("res://scripts/extreme/extreme_garage.gd")
## Real pictures of each map, taken in the game (tests/extreme_shots.gd).
const MAP_PICS := "res://assets/premium/ui/extreme_maps/%s.jpg"

## Rides that are ready to play. The others show "শীঘ্রই" for now.
const READY_RIDES: Array[String] = ["runner", "car", "bike", "boat", "plane"]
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
var _place_box: GridContainer
var _theme_box: GridContainer
var _garage_button: Button
var _garage_layer: Control
var _plane_buttons: Dictionary = {}
var _paint_buttons: Dictionary = {}
var _garage_title: Label
var _garage_box: Control
var _garage_ride: String = ""
var _fps_button: Button
var _quality_button: Button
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


## A small flat pill for the twelve theme chips (the Kenney panel's
## corners need a button about 50 px tall, too tall for four rows here).
func _skin_chip(chip: Button, tint: Color, chosen: bool) -> void:
	var edge := COL_GOLD if chosen else Color(1.0, 1.0, 1.0, 0.18)
	var normal := KidUI.make_style(tint, edge, 3 if chosen else 1, 12, 6)
	normal.content_margin_top = 2
	normal.content_margin_bottom = 2
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = tint.lightened(0.12)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = tint.darkened(0.15)
	chip.add_theme_stylebox_override("normal", normal)
	chip.add_theme_stylebox_override("hover", hover)
	chip.add_theme_stylebox_override("pressed", pressed)
	chip.add_theme_stylebox_override("focus", StyleBoxEmpty.new())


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
	var y := 150.0
	for ride in ExtremeMode.RIDES:
		var ready := READY_RIDES.has(ride)
		var card := _kenney_button("", 20, Vector2(36, y), Vector2(344, 116))
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", ride)
		icon.position = Vector2(12, 12)
		icon.size = Vector2(110, 92)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon)
		var name_label := _left(_label(ExtremeMode.ride_name(ride), 34, COL_TEXT))
		name_label.position = Vector2(132, 2)
		name_label.size = Vector2(200, 48)
		card.add_child(name_label)
		var line := _left(_label(str(ExtremeMode.RIDE_LINES.get(ride, "")) if ready else "শীঘ্রই আসছে", 17, COL_DIM, 4))
		line.position = Vector2(132, 48)
		line.size = Vector2(204, 62)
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
		y += 128.0

	# Map cards (a real picture of each map), the time of day, then the
	# records, down the right side.
	var place_title := _left(_label("কোথায়?", 28, COL_GOLD))
	place_title.position = Vector2(1214, 144)
	place_title.size = Vector2(340, 44)
	_root.add_child(place_title)
	_place_box = GridContainer.new()
	_place_box.columns = 2
	_place_box.position = Vector2(1210, 190)
	_place_box.add_theme_constant_override("h_separation", 10)
	_place_box.add_theme_constant_override("v_separation", 10)
	_root.add_child(_place_box)
	var theme_title := _left(_label("সময় ও আবহাওয়া", 24, COL_GOLD, 4))
	theme_title.position = Vector2(1214, 522)
	theme_title.size = Vector2(340, 38)
	_root.add_child(theme_title)
	# Twelve themes (time of day, weather, seasons, festivals): three
	# small chips a row, four rows, above the records.
	_theme_box = GridContainer.new()
	_theme_box.columns = 3
	_theme_box.position = Vector2(1210, 560)
	_theme_box.add_theme_constant_override("h_separation", 6)
	_theme_box.add_theme_constant_override("v_separation", 5)
	_root.add_child(_theme_box)
	for theme: String in ExtremeMaps.THEMES:
		var chip := _kenney_button(str(ExtremeMaps.THEME_SHORT.get(theme, ExtremeMaps.THEME_NAMES[theme])), 17, Vector2.ZERO, Vector2(112, 33))
		chip.custom_minimum_size = Vector2(112, 33)
		chip.add_theme_constant_override("outline_size", 4)
		_skin_chip(chip, TINT_CARD, false)
		chip.tooltip_text = str(ExtremeMaps.THEME_NAMES[theme])
		chip.set_meta("theme", theme)
		chip.pressed.connect(_pick_theme.bind(theme))
		_theme_box.add_child(chip)
	var rec_panel := Panel.new()
	rec_panel.position = Vector2(1210, 718)
	rec_panel.size = Vector2(350, 136)
	rec_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rec_panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.06, 0.05, 0.07, 0.72), COL_GOLD, 2, 22))
	_root.add_child(rec_panel)
	_records_title = _left(_label("", 22, COL_GOLD, 4))
	_records_title.position = Vector2(1230, 720)
	_records_title.size = Vector2(320, 36)
	_root.add_child(_records_title)
	_records = _left(_label("", 20, COL_TEXT, 4))
	_records.position = Vector2(1230, 756)
	_records.size = Vector2(320, 90)
	_records.add_theme_constant_override("line_spacing", -4)
	_records.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_records.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_records)

	# The garage of the chosen ride (not for the runner).
	_garage_button = _kenney_button("গ্যারেজ", 26, Vector2(640, 150), Vector2(320, 76))
	KenneySkin.skin_button(_garage_button, "grey_rect_flat", Color(0.24, 0.48, 0.85))
	_garage_button.pressed.connect(_open_garage)
	_root.add_child(_garage_button)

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
	_build_garage()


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
	panel.position = Vector2(440, 130)
	panel.size = Vector2(720, 660)
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.1, 0.08, 0.11, 0.96), COL_EMBER, 3, 28))
	_settings_layer.add_child(panel)
	var title := _label("শব্দ ও এফেক্ট", 36, COL_TEXT)
	title.position = Vector2(440, 146)
	title.size = Vector2(720, 56)
	_settings_layer.add_child(title)
	_sound_button = _kenney_button("", 26, Vector2(480, 216), Vector2(640, 84))
	_sound_button.pressed.connect(_cycle_sound)
	_settings_layer.add_child(_sound_button)
	_shake_button = _kenney_button("", 23, Vector2(480, 314), Vector2(312, 84))
	_shake_button.pressed.connect(_cycle_shake)
	_settings_layer.add_child(_shake_button)
	_flash_button = _kenney_button("", 23, Vector2(808, 314), Vector2(312, 84))
	_flash_button.pressed.connect(_toggle_flash)
	_settings_layer.add_child(_flash_button)
	_haptic_button = _kenney_button("", 23, Vector2(480, 412), Vector2(312, 84))
	_haptic_button.pressed.connect(_toggle_haptics)
	_settings_layer.add_child(_haptic_button)
	var minus := _kenney_button("−", 34, Vector2(808, 412), Vector2(84, 84))
	KenneySkin.skin_button(minus, "grey_square_flat", TINT_CARD)
	minus.pressed.connect(_change_volume.bind(-0.1))
	_settings_layer.add_child(minus)
	_volume_label = _label("", 23, COL_TEXT, 4)
	_volume_label.position = Vector2(892, 412)
	_volume_label.size = Vector2(144, 76)
	_settings_layer.add_child(_volume_label)
	var plus := _kenney_button("+", 34, Vector2(1036, 412), Vector2(84, 84))
	KenneySkin.skin_button(plus, "grey_square_flat", TINT_CARD)
	plus.pressed.connect(_change_volume.bind(0.1))
	_settings_layer.add_child(plus)
	_fps_button = _kenney_button("", 23, Vector2(480, 510), Vector2(312, 84))
	_fps_button.pressed.connect(_toggle_fps)
	_settings_layer.add_child(_fps_button)
	# The graphics level (the same one as in the main Settings), here too so
	# the phone test can switch it between runs.
	_quality_button = _kenney_button("", 23, Vector2(808, 510), Vector2(312, 84))
	_quality_button.pressed.connect(_cycle_quality)
	_settings_layer.add_child(_quality_button)
	var done := _kenney_button("ঠিক আছে", 30, Vector2(640, 668), Vector2(320, 96))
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
	# Up to four maps: two big cards a row; five or six: three smaller ones;
	# seven to nine: three rows of three short cards (the same width, so
	# they still fit above the theme chips).
	var small := places.size() > 4
	var compact := places.size() > 6
	_place_box.columns = 3 if small else 2
	_place_box.add_theme_constant_override("v_separation", 8 if compact else 10)
	for place in places:
		_place_box.add_child(_map_card(str(place), str(place) == chosen, small, compact))
	var theme := ExtremeMaps.get_theme(chosen)
	for chip: Button in _theme_box.get_children():
		var key := str(chip.get_meta("theme", ""))
		var col: Color = ExtremeMaps.THEME_COLORS.get(key, TINT_CHOSEN)
		_skin_chip(chip, col.darkened(0.15) if key == theme else TINT_CARD, key == theme)
	_garage_button.visible = ride != "runner"
	_garage_button.text = garage_name(ride)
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
		_records.text = "স্কোর %s  ·  %s মি\nটিকে থাকা %s  ·  রান %s" % [
			KidUI.bn(int(rec.get("score", 0))), KidUI.bn(int(rec.get("distance", 0))),
			_bn_any(ExtremeMode.format_time(float(rec.get("time", 0.0)))), KidUI.bn(int(rec.get("runs", 0))),
		]
	_sound_button.text = "শব্দ: %s" % str(ExtremeMode.SOUND_NAMES.get(ExtremeMode.get_sound(), ""))
	_shake_button.text = "ক্যামেরা কাঁপা: %s" % SHAKE_NAMES[clampi(ExtremeMode.get_shake(), 0, 2)]
	_flash_button.text = "বিদ্যুৎ চমক: %s" % ("চালু" if ExtremeMode.get_flash() else "বন্ধ")
	_haptic_button.text = "ভাইব্রেশন: %s" % ("চালু" if ExtremeMode.get_haptics() else "বন্ধ")
	_fps_button.text = "FPS দেখাও: %s" % ("চালু" if ExtremeMode.get_fps() else "বন্ধ")
	_quality_button.text = "ছবির মান: %s" % str(QUALITY_NAMES.get(GraphicsSettings.get_level(), ""))
	_refresh_garage()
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


## One map card: its picture, its name, a gold edge when chosen.
func _map_card(map_id: String, on: bool, small: bool = false, compact: bool = false) -> Button:
	var card_size := Vector2(110, 158) if small else Vector2(170, 160)
	if compact:
		card_size = Vector2(110, 104)
	var card := _kenney_button("", 18, Vector2.ZERO, card_size)
	card.custom_minimum_size = card_size
	var accent: Color = ExtremeMaps.info(map_id).get("accent", TINT_CHOSEN)
	KenneySkin.skin_button(card, "grey_rect_flat", accent.darkened(0.1) if on else TINT_CARD)
	var pic := TextureRect.new()
	pic.position = Vector2(6, 6)
	pic.size = Vector2(card_size.x - 12, 52 if compact else (76 if small else 88))
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path := MAP_PICS % map_id
	if ResourceLoader.exists(path):
		pic.texture = load(path)
	card.add_child(pic)
	var name_label := _label(("✓ " if on else "") + ExtremeMaps.name_of(map_id, true), 14 if compact else (16 if small else 18), COL_TEXT, 4)
	name_label.position = Vector2(3, 58 if compact else (84 if small else 98))
	name_label.size = Vector2(card_size.x - 6, 44 if compact else (72 if small else 58))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_constant_override("line_spacing", -6)
	card.add_child(name_label)
	card.pressed.connect(_pick_place.bind(map_id))
	return card


func _pick_theme(theme: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ExtremeMaps.set_theme(ExtremeMode.get_place(ExtremeMode.get_ride()), theme)
	_refresh()


const QUALITY_NAMES := {"low": "কম", "medium": "মাঝারি", "high": "বেশি"}


func _cycle_quality() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var level := GraphicsSettings.next_level(GraphicsSettings.get_level())
	GraphicsSettings.set_level(level)
	GraphicsSettings.apply_rendering(get_viewport(), level)
	_refresh()


func _toggle_fps() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	ExtremeMode.set_fps(not ExtremeMode.get_fps())
	_refresh()


## The garage of the chosen ride (car, bike, boat or plane): up to six
## rides and five paints, in a panel on the left so the ride stays in view
## on the stage while picking. Every Extreme ride is open from the start.
func _build_garage() -> void:
	_garage_layer = Control.new()
	_garage_layer.size = KidUI.BASE_SIZE
	_garage_layer.visible = false
	_root.add_child(_garage_layer)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.25)
	dim.size = KidUI.BASE_SIZE
	dim.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_close_garage())
	_garage_layer.add_child(dim)
	var panel := Panel.new()
	panel.position = Vector2(20, 118)
	panel.size = Vector2(660, 632)
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(0.08, 0.1, 0.16, 0.95), Color(0.36, 0.6, 1.0), 3, 28))
	_garage_layer.add_child(panel)
	_garage_title = _label("", 32, COL_TEXT)
	_garage_title.position = Vector2(20, 126)
	_garage_title.size = Vector2(660, 48)
	_garage_layer.add_child(_garage_title)
	_garage_box = Control.new()
	_garage_box.size = KidUI.BASE_SIZE
	_garage_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_garage_layer.add_child(_garage_box)
	var done := _kenney_button("ঠিক আছে", 28, Vector2(190, 630), Vector2(320, 84))
	KenneySkin.skin_button(done, "grey_rect_flat", TINT_CHOSEN)
	done.pressed.connect(_close_garage)
	_garage_layer.add_child(done)


## The rides and paints of one ride's garage: [{id, name, line}], [{id, name, body, accent}].
static func garage_rides(ride: String) -> Array:
	var out: Array = []
	if ride == "plane":
		for id: String in PlaneRig.PLANE_ORDER:
			var info: Dictionary = PlaneRig.PLANES[id]
			out.append({"id": id, "name": info["name"], "line": info["line"]})
	else:
		for info: Dictionary in ExtremeGarage.get_rides(ride):
			out.append({"id": info["id"], "name": info["name"], "line": info["line"]})
	return out


static func garage_paints(ride: String) -> Array:
	var out: Array = []
	if ride == "plane":
		for id: String in PlaneRig.PAINT_ORDER:
			var paint: Dictionary = PlaneRig.PAINTS[id]
			out.append({"id": id, "name": paint["name"], "body": paint["body"], "accent": paint["accent"]})
	else:
		for id: String in ExtremeGarage.PAINT_ORDER:
			var paint: Dictionary = ExtremeGarage.PAINTS[id]
			out.append({"id": id, "name": paint["name"], "body": paint["color"], "accent": paint["accent"]})
	return out


static func garage_name(ride: String) -> String:
	return str({"car": "গাড়ি গ্যারেজ", "bike": "বাইক গ্যারেজ", "boat": "নৌকা গ্যারেজ", "plane": "বিমান গ্যারেজ"}.get(ride, "গ্যারেজ"))


## Fills the garage panel for a ride.
func _fill_garage(ride: String) -> void:
	_garage_ride = ride
	for child in _garage_box.get_children():
		child.queue_free()
	_plane_buttons.clear()
	_paint_buttons.clear()
	_garage_title.text = garage_name(ride)
	var rides := garage_rides(ride)
	var i := 0
	for info: Dictionary in rides:
		# One ride gets the whole row; more: two a row, three rows.
		var wide := rides.size() == 1
		var bx := 42.0 + float(i % 2) * 312.0
		var by := 182.0 + float(i / 2) * 98.0
		var bw := 616.0 if wide else 304.0
		var button := _kenney_button("", 20, Vector2(bx, by), Vector2(bw, 88))
		var name_l := _label(str(info["name"]), 25, COL_TEXT)
		name_l.position = Vector2(0, 4)
		name_l.size = Vector2(bw, 38)
		button.add_child(name_l)
		var line_l := _label(str(info["line"]), 16, COL_DIM, 4)
		line_l.position = Vector2(10, 42)
		line_l.size = Vector2(bw - 20, 40)
		line_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.add_child(line_l)
		button.pressed.connect(_pick_garage_ride.bind(str(info["id"])))
		_garage_box.add_child(button)
		_plane_buttons[str(info["id"])] = button
		i += 1
	if rides.size() == 1:
		var note := _label("এই বাহনের একটাই মডেল, নিচে পাঁচটা রং থেকে বেছে নাও।", 18, COL_DIM, 4)
		note.position = Vector2(42, 282)
		note.size = Vector2(616, 40)
		_garage_box.add_child(note)
	var paint_title := _left(_label("রং", 22, COL_GOLD, 4))
	paint_title.position = Vector2(44, 456)
	paint_title.size = Vector2(300, 32)
	_garage_box.add_child(paint_title)
	var px := 38.0
	for paint: Dictionary in garage_paints(ride):
		var button := _kenney_button("", 18, Vector2(px, 492), Vector2(120, 84))
		var swatch := ColorRect.new()
		swatch.color = paint["body"]
		swatch.position = Vector2(10, 14)
		swatch.size = Vector2(34, 40)
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(swatch)
		var stripe := ColorRect.new()
		stripe.color = paint["accent"]
		stripe.position = Vector2(10, 54)
		stripe.size = Vector2(34, 12)
		stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(stripe)
		var name_l := _left(_label(str(paint["name"]), 17, COL_TEXT, 4))
		name_l.position = Vector2(50, 0)
		name_l.size = Vector2(66, 84)
		name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		button.add_child(name_l)
		button.pressed.connect(_pick_garage_paint.bind(str(paint["id"])))
		_garage_box.add_child(button)
		_paint_buttons[str(paint["id"])] = button
		px += 126.0


func _refresh_garage() -> void:
	var ride := ExtremeMode.get_ride()
	if ride == "runner":
		return
	if _garage_ride != ride:
		_fill_garage(ride)
	var chosen := PlaneRig.get_plane() if ride == "plane" else ExtremeGarage.get_selected(ride)
	var paint := PlaneRig.get_paint() if ride == "plane" else ExtremeGarage.get_paint(ride)
	for id: String in _plane_buttons:
		KenneySkin.skin_button(_plane_buttons[id], "grey_rect_flat", Color(0.24, 0.48, 0.85) if id == chosen else TINT_CARD)
	for id: String in _paint_buttons:
		KenneySkin.skin_button(_paint_buttons[id], "grey_rect_flat", Color(0.24, 0.48, 0.85) if id == paint else TINT_CARD)


func _open_garage() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_fill_garage(ExtremeMode.get_ride())
	_garage_layer.visible = true
	_refresh_garage()


func _close_garage() -> void:
	if _garage_layer.visible:
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_garage_layer.visible = false


func _pick_garage_ride(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _garage_ride == "plane":
		PlaneRig.set_plane(id)
	else:
		ExtremeGarage.select(_garage_ride, id)
	_shown_ride = ""
	_refresh()


func _pick_garage_paint(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _garage_ride == "plane":
		PlaneRig.set_paint(id)
	else:
		ExtremeGarage.set_paint(_garage_ride, id)
	_shown_ride = ""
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
		elif _garage_layer.visible:
			_close_garage()
		else:
			_close()
