extends Control
## StageMap - the village path map that opens from Play (Letters mode).
##
## Six stops along one path: গ্রাম, ঘাট, চা বাগান, বন, মেলা, সৈকত (letter
## shapes), each with a little picture of its place. The stop the child
## plays now wears a bobbing "তুমি এখানে" (you are here) tag; later stops show
## but stay locked until the one before is finished. Under the map: the
## chosen stage's letters, its 5 levels with stars, a big "খেলো" (play)
## button, "আমার হিরো" (the hero maker), the letter picture album and
## "গল্প শোনো" (the stage's story again). "খেলাঘর" opens the mini-games.
## On the map itself: the doel's nest (top left, "নতুন!" when something
## waits to go in it) and "আমার গ্রাম", the village to decorate.
## The first time the map opens, the hero maker opens by itself.
## Everything is built in code (no new art files).

const KidUI = preload("res://scripts/ui/kid_ui.gd")

signal closed
signal start_requested(stage: int, level: int)

const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const LetterGardenScript = preload("res://scripts/ui/letter_garden.gd")
const ParentReportScript = preload("res://scripts/ui/parent_report.gd")
const PlayCornerScript = preload("res://scripts/ui/mini_games/play_corner.gd")
const HeroCreatorScript = preload("res://scripts/ui/hero_creator.gd")
const LetterAlbumScript = preload("res://scripts/ui/letter_album.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const FamilyCornerScript = preload("res://scripts/ui/family_corner.gd")
const FestivalBadgeScript = preload("res://scripts/ui/festival_badge.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Festival = preload("res://scripts/family/festival.gd")
const DoelNestScreenScript = preload("res://scripts/ui/doel_nest_screen.gd")
const MyVillageScript = preload("res://scripts/ui/my_village.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const STOP_ICONS: Array[String] = ["village", "ghat", "tea", "forest", "fair", "beach"]
## Letters the forms stage shows on the map, each as start, middle, end.
const FORMS_PREVIEW_IDS: Array[String] = ["02_ba", "05_jim", "18_ain", "27_ha"]

const BASE_SIZE := Vector2(1600.0, 900.0)
const VillageBackdropScript = preload("res://scripts/ui/village_backdrop.gd")
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]

const COL_DARK_GREEN := Color("1E5128")
const COL_TEXT_SOFT := Color("5F604F")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_PATH := Color("D9B47A")
const COL_PATH_EDGE := Color("A9834C")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const COL_LOCKED := Color("9A9A8E")
const COL_SELECTED := Color("FFF1BF")
## One colour per stop: field green, river blue, tea green, forest, fair pink, sea.
const STOP_COLORS: Array[Color] = [
	Color("6FB24A"), Color("3E8ED0"), Color("2E9C6A"), Color("3F6B34"), Color("D9577A"), Color("2BA7C9"),
]
const STOP_POINTS: Array[Vector2] = [
	Vector2(170, 400), Vector2(422, 250), Vector2(674, 395), Vector2(926, 245), Vector2(1178, 390), Vector2(1430, 255),
]
const STOP_SIZE := 128.0

var _stage_root: Control
var _stop_buttons: Array[Button] = []
var _stop_styles: Array[StyleBoxFlat] = []
var _here_tag: Control
var _here_tween: Tween
var _stage_title: Label
var _letters_label: Label
var _level_box: HBoxContainer
var _level_buttons: Array[Button] = []
var _play_button: Button
var _hero_button: Button
var _album_button: Button
var _festival_badge: Control
var _map_title: Label
var _nest_new_tag: Control
var _nest_tween: Tween
var _selected_stage: int = 1
var _selected_level: int = 1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_selected_stage = clampi(GameManager.current_listen_stage, 1, ListenManager.get_stage_count())
	if not ListenManager.is_stage_unlocked(_selected_stage):
		_selected_stage = ListenManager.get_unlocked_stage()
	_selected_level = _default_level_for(_selected_stage)
	if GameManager.current_listen_stage == _selected_stage \
			and ListenManager.is_level_unlocked(_selected_stage, GameManager.current_listen_level):
		_selected_level = GameManager.current_listen_level
	_build()
	_layout()
	_refresh()
	if not HeroProfile.is_created():
		_open_hero_creator.call_deferred()
	else:
		_maybe_show_festival_story.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout()


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	# The same living village as the main menu, a little calmer here.
	var bg := Control.new()
	bg.set_script(VillageBackdropScript)
	bg.set("calm", true)
	add_child(bg)

	var wash := ColorRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.05, 0.10, 0.03, 0.10)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(wash)

	_stage_root = Control.new()
	_stage_root.size = BASE_SIZE
	_stage_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage_root)

	# Title ribbon
	var title_panel := PanelContainer.new()
	title_panel.position = Vector2(560, 26)
	title_panel.size = Vector2(480, 76)
	title_panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 4, 30))
	title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage_root.add_child(title_panel)
	_map_title = _make_bangla_label("অক্ষরের গ্রাম", 40, COL_DARK_GREEN)
	title_panel.add_child(_map_title)

	# Festival moons on the ribbon and the Ramadan lanterns under it.
	_festival_badge = Control.new()
	_festival_badge.set_script(FestivalBadgeScript)
	_festival_badge.position = Vector2(560, 26)
	_festival_badge.size = Vector2(480, 76)
	_stage_root.add_child(_festival_badge)

	var back := _make_button("ফিরে যাও", 26, Vector2(190, 64))
	back.position = Vector2(36, 32)
	back.pressed.connect(_close)
	_stage_root.add_child(back)

	var play_corner := _make_button("খেলাঘর", 26, Vector2(190, 64))
	play_corner.position = Vector2(246, 32)
	play_corner.pressed.connect(_open_play_corner)
	_stage_root.add_child(play_corner)

	var garden := _make_button("অক্ষরের বাগান", 26, Vector2(250, 64))
	garden.position = Vector2(1314, 32)
	garden.pressed.connect(_open_garden)
	_stage_root.add_child(garden)

	var grown_ups := _make_button("বড়দের জন্য", 22, Vector2(170, 54))
	grown_ups.position = Vector2(1120, 37)
	grown_ups.pressed.connect(_open_parent_report)
	_stage_root.add_child(grown_ups)

	_build_path()
	_build_stops()
	_build_map_spots()
	_build_bottom_panel()


func _build_path() -> void:
	# Wide sandy edge first, then the lighter path on top.
	for pass_index in 2:
		var line := Line2D.new()
		line.width = 46.0 if pass_index == 0 else 34.0
		line.default_color = COL_PATH_EDGE if pass_index == 0 else COL_PATH
		line.joint_mode = Line2D.LINE_JOINT_ROUND
		line.begin_cap_mode = Line2D.LINE_CAP_ROUND
		line.end_cap_mode = Line2D.LINE_CAP_ROUND
		line.antialiased = true
		var points := PackedVector2Array()
		for i in STOP_POINTS.size() - 1:
			var a: Vector2 = STOP_POINTS[i]
			var b: Vector2 = STOP_POINTS[i + 1]
			var mid := (a + b) * 0.5 + Vector2(0, 40 if i % 2 == 0 else -40)
			for step in 12:
				var t := float(step) / 12.0
				points.append(a.lerp(mid, t).lerp(mid.lerp(b, t), t))
		points.append(STOP_POINTS[STOP_POINTS.size() - 1])
		line.points = points
		_stage_root.add_child(line)


func _build_stops() -> void:
	for i in ListenManager.get_stage_count():
		var stage := i + 1
		var center: Vector2 = STOP_POINTS[i]

		var button := Button.new()
		button.position = center - Vector2(STOP_SIZE, STOP_SIZE) * 0.5
		button.size = Vector2(STOP_SIZE, STOP_SIZE)
		button.focus_mode = Control.FOCUS_NONE
		var style := _make_style(STOP_COLORS[i], COL_CREAM, 6, int(STOP_SIZE * 0.5))
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(state, style)
		button.pressed.connect(_on_stop_pressed.bind(stage))
		_stage_root.add_child(button)
		_stop_buttons.append(button)
		_stop_styles.append(style)

		var icon := Control.new()
		icon.set_script(MapIconScript)
		icon.set("kind", STOP_ICONS[i % STOP_ICONS.size()])
		icon.name = "Icon"
		icon.position = Vector2(STOP_SIZE * 0.5 - 40, 10)
		icon.size = Vector2(80, 80)
		button.add_child(icon)

		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(-10, -10)
		badge.size = Vector2(50, 50)
		badge.add_theme_stylebox_override("panel", _make_style(COL_DARK_GREEN, COL_CREAM, 3, 25))
		badge.add_child(_make_bangla_label(_bn(stage), 30, Color.WHITE))
		button.add_child(badge)

		# Stars sit on a small pill across the bottom edge of the circle, so
		# the text is never cut by the round shape.
		var stars := _make_bangla_label("", 20, Color.WHITE)
		stars.name = "Stars"
		stars.position = Vector2(STOP_SIZE * 0.5 - 56, STOP_SIZE - 20)
		stars.size = Vector2(112, 34)
		stars.add_theme_stylebox_override("normal", _make_style(COL_DARK_GREEN, COL_CREAM, 3, 17))
		button.add_child(stars)

		var name_label := _make_bangla_label(str(ListenManager.get_stage_info(stage).get("place", "")), 28, COL_DARK_GREEN)
		name_label.position = center + Vector2(-110, STOP_SIZE * 0.5 + 20)
		name_label.size = Vector2(220, 40)
		var name_bg := _make_style(Color(1, 0.98, 0.9, 0.85), Color(0, 0, 0, 0), 0, 16)
		name_label.add_theme_stylebox_override("normal", name_bg)
		_stage_root.add_child(name_label)

	# "You are here" tag; moved over the current stop in _refresh().
	_here_tag = PanelContainer.new()
	_here_tag.size = Vector2(170, 48)
	_here_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_here_tag as PanelContainer).add_theme_stylebox_override("panel", _make_style(COL_GOLD, Color.WHITE, 3, 22))
	_here_tag.add_child(_make_bangla_label("তুমি এখানে", 24, Color.WHITE))
	_stage_root.add_child(_here_tag)


## The doel's nest (top left) and "আমার গ্রাম" (right, under the sea stop).
func _build_map_spots() -> void:
	var nest := _make_map_spot("nest", "দোয়েলের বাসা", Vector2(36, 112), Vector2(150, 144))
	nest.pressed.connect(_open_nest)
	_nest_new_tag = PanelContainer.new()
	_nest_new_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_nest_new_tag.position = Vector2(92, -6)
	_nest_new_tag.size = Vector2(76, 36)
	(_nest_new_tag as PanelContainer).add_theme_stylebox_override("panel", _make_style(Color("E5534B"), Color.WHITE, 3, 18))
	_nest_new_tag.add_child(_make_bangla_label("নতুন!", 20, Color.WHITE))
	nest.add_child(_nest_new_tag)

	var village := _make_map_spot("my_village", "আমার গ্রাম", Vector2(1318, 402), Vector2(160, 150))
	village.pressed.connect(_open_my_village)


func _make_map_spot(kind: String, title: String, pos: Vector2, spot_size: Vector2) -> Button:
	var button := Button.new()
	button.position = pos
	button.size = spot_size
	button.focus_mode = Control.FOCUS_NONE
	var clear := StyleBoxEmpty.new()
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(state, clear)
	_stage_root.add_child(button)

	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", kind)
	var icon_size := minf(spot_size.x, spot_size.y - 40.0)
	icon.position = Vector2((spot_size.x - icon_size) * 0.5, 0)
	icon.size = Vector2(icon_size, icon_size)
	button.add_child(icon)

	var label := _make_bangla_label(title, 22, COL_DARK_GREEN)
	label.position = Vector2(-10, spot_size.y - 38)
	label.size = Vector2(spot_size.x + 20, 36)
	label.add_theme_stylebox_override("normal", _make_style(Color(1, 0.98, 0.9, 0.9), Color(0, 0, 0, 0), 0, 14))
	button.add_child(label)
	return button


func _build_bottom_panel() -> void:
	var panel := PanelContainer.new()
	panel.position = Vector2(80, 560)
	panel.size = Vector2(1440, 316)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 5, 34))
	_stage_root.add_child(panel)

	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 28)
	margin.add_child(row)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 8)
	row.add_child(left)

	_stage_title = _make_bangla_label("", 32, COL_DARK_GREEN)
	_stage_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left.add_child(_stage_title)

	_letters_label = Label.new()
	_letters_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_letters_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_letters_label.custom_minimum_size = Vector2(0, 76)
	_letters_label.text_direction = Control.TEXT_DIRECTION_RTL
	if UITheme.font_arabic:
		_letters_label.add_theme_font_override("font", UITheme.font_arabic)
	_letters_label.add_theme_color_override("font_color", COL_DARK_GREEN)
	left.add_child(_letters_label)

	_level_box = HBoxContainer.new()
	_level_box.add_theme_constant_override("separation", 12)
	left.add_child(_level_box)
	for level in range(1, ListenManager.get_level_count() + 1):
		var button := _make_button("", 20, Vector2(170, 92))
		button.pressed.connect(_on_level_pressed.bind(level))
		_level_box.add_child(button)
		_level_buttons.append(button)

	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_theme_constant_override("separation", 16)
	right.custom_minimum_size = Vector2(300, 0)
	row.add_child(right)

	right.add_theme_constant_override("separation", 10)
	_play_button = _make_button("খেলো", 52, Vector2(300, 112))
	_play_button.pressed.connect(_on_play_pressed)
	right.add_child(_play_button)

	var small_row := HBoxContainer.new()
	small_row.add_theme_constant_override("separation", 10)
	right.add_child(small_row)
	_hero_button = _make_button("আমার হিরো", 21, Vector2(145, 60))
	_hero_button.pressed.connect(_open_hero_creator)
	small_row.add_child(_hero_button)
	_album_button = _make_button("অ্যালবাম", 21, Vector2(145, 60))
	_album_button.pressed.connect(_open_album)
	small_row.add_child(_album_button)

	var story_row := HBoxContainer.new()
	story_row.add_theme_constant_override("separation", 10)
	right.add_child(story_row)
	var story_button := _make_button("গল্প শোনো", 21, Vector2(145, 58))
	story_button.pressed.connect(_open_story)
	story_row.add_child(story_button)
	var family_button := _make_button("পরিবার", 21, Vector2(145, 58))
	family_button.pressed.connect(_open_family_corner)
	story_row.add_child(family_button)


func _layout() -> void:
	if _stage_root == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_stage_root.scale = Vector2(scale_value, scale_value)
	_stage_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5


# =============================================================================
# State
# =============================================================================

func _refresh() -> void:
	var current_stage := ListenManager.get_reached_stage()
	for i in _stop_buttons.size():
		var stage := i + 1
		var unlocked := ListenManager.is_stage_unlocked(stage)
		var style := _stop_styles[i]
		style.bg_color = STOP_COLORS[i] if unlocked else COL_LOCKED
		style.border_color = COL_SELECTED if stage == _selected_stage else COL_CREAM
		style.set_border_width_all(10 if stage == _selected_stage else 5)
		var stars_label := _stop_buttons[i].get_node("Stars") as Label
		if unlocked:
			stars_label.text = "★ %s/১৫" % _bn(ListenManager.get_stage_stars(stage))
			(stars_label.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = COL_GOLD.darkened(0.2)
		else:
			stars_label.text = "বন্ধ"
			(stars_label.get_theme_stylebox("normal") as StyleBoxFlat).bg_color = Color("7C7C72")
		_stop_buttons[i].modulate = Color.WHITE if unlocked else Color(1, 1, 1, 0.75)
		var icon := _stop_buttons[i].get_node("Icon") as Control
		icon.set("locked", not unlocked)
		icon.queue_redraw()

	_place_here_tag(current_stage)

	var info := ListenManager.get_stage_info(_selected_stage)
	_stage_title.text = "স্টেজ %s · %s" % [_bn(_selected_stage), str(info.get("name", ""))]
	var letters := ListenManager.get_stage_letters(_selected_stage)
	var glyphs: PackedStringArray = []
	if ListenManager.is_forms_stage(_selected_stage):
		for letter_id in FORMS_PREVIEW_IDS:
			var forms: Dictionary = ListenManager.get_letter_forms(letter_id)
			glyphs.append("%s %s %s" % [forms.get("initial", ""), forms.get("medial", ""), forms.get("final", "")])
		_letters_label.text = "     ".join(glyphs)
		_letters_label.add_theme_font_size_override("font_size", 46)
	else:
		for letter in letters:
			glyphs.append(str(letter.get("letter", "")))
		_letters_label.text = "   ".join(glyphs)
		_letters_label.add_theme_font_size_override("font_size", 58 if letters.size() <= 7 else 40)

	for i in _level_buttons.size():
		var level := i + 1
		var button := _level_buttons[i]
		var unlocked := ListenManager.is_level_unlocked(_selected_stage, level)
		var stars := ListenManager.get_stage_level_stars(_selected_stage, level)
		var star_text := "★".repeat(stars) + "☆".repeat(3 - stars)
		var level_name := ListenManager.get_level_name(_selected_stage, level)
		button.text = "%s. %s\n%s" % [_bn(level), level_name, star_text if unlocked else "বন্ধ"]
		button.disabled = not unlocked
		_set_button_selected(button, level == _selected_level)

	_play_button.disabled = not ListenManager.is_level_unlocked(_selected_stage, _selected_level)
	var hero_name := HeroProfile.get_hero_name()
	_hero_button.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	var has_new_pictures := not LetterPictures.get_new_unlocked().is_empty()
	_album_button.text = "নতুন ছবি!" if has_new_pictures else "অ্যালবাম"
	_set_button_selected(_album_button, has_new_pictures)
	if FamilyPlay.is_together():
		_play_button.text = "খেলো\n%s" % FamilyPlay.get_mode_label()
		_play_button.add_theme_font_size_override("font_size", 30)
	else:
		_play_button.text = "খেলো"
		_play_button.add_theme_font_size_override("font_size", 52)
	var festival := Festival.get_today()
	_map_title.text = Festival.get_greeting(festival) if not festival.is_empty() else "অক্ষরের গ্রাম"
	_festival_badge.set("kind", festival)
	_festival_badge.set("lanterns", Festival.has_gift("ramadan_lantern"))
	_festival_badge.call("refresh")
	_refresh_nest_tag()


func _refresh_nest_tag() -> void:
	var waiting := DoelNest.get_pending_count() > 0
	_nest_new_tag.visible = waiting
	if _nest_tween and _nest_tween.is_valid():
		_nest_tween.kill()
	if waiting:
		_nest_new_tag.pivot_offset = _nest_new_tag.size * 0.5
		_nest_tween = create_tween().set_loops()
		_nest_tween.tween_property(_nest_new_tag, "scale", Vector2(1.12, 1.12), 0.5).set_trans(Tween.TRANS_SINE)
		_nest_tween.tween_property(_nest_new_tag, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_SINE)


func _place_here_tag(stage: int) -> void:
	var index := clampi(stage, 1, STOP_POINTS.size()) - 1
	var base := STOP_POINTS[index] + Vector2(-_here_tag.size.x * 0.5, -STOP_SIZE * 0.5 - 62)
	_here_tag.position = base
	if _here_tween and _here_tween.is_valid():
		_here_tween.kill()
	_here_tween = create_tween().set_loops()
	_here_tween.tween_property(_here_tag, "position:y", base.y - 10, 0.6).set_trans(Tween.TRANS_SINE)
	_here_tween.tween_property(_here_tag, "position:y", base.y, 0.6).set_trans(Tween.TRANS_SINE)


func _default_level_for(stage: int) -> int:
	# The first level without stars yet, else the last one that is open.
	var open := ListenManager.get_unlocked_level_in(stage)
	for level in range(1, open + 1):
		if ListenManager.get_stage_level_stars(stage, level) == 0:
			return level
	return maxi(1, open)


# =============================================================================
# Input
# =============================================================================

func _on_stop_pressed(stage: int) -> void:
	if not ListenManager.is_stage_unlocked(stage):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_stage_title.text = "আগের স্টেজ শেষ করলে এটা খুলবে"
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_selected_stage = stage
	_selected_level = _default_level_for(stage)
	_refresh()


func _on_level_pressed(level: int) -> void:
	if not ListenManager.is_level_unlocked(_selected_stage, level):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_selected_level = level
	_refresh()


func _on_play_pressed() -> void:
	if not ListenManager.is_level_unlocked(_selected_stage, _selected_level):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	start_requested.emit(_selected_stage, _selected_level)


## "তোমার হিরো বানাও": boy or girl, outfit, colour and name.
func _open_hero_creator() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if has_node("HeroCreator"):
		return
	var creator := Control.new()
	creator.name = "HeroCreator"
	creator.set_script(HeroCreatorScript)
	creator.connect("done", func() -> void:
		_refresh()
		_maybe_show_festival_story.call_deferred())
	add_child(creator)


## The letter picture album (one memory picture per letter).
func _open_album() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var album := Control.new()
	album.set_script(LetterAlbumScript)
	album.connect("closed", _refresh)
	add_child(album)


## The chosen stage's story again: its opening pages, and its closing
## pages too once the stage is finished.
func _open_story() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var pages: Array = StoryData.get_pages(_selected_stage, "start").duplicate()
	if ListenManager.is_stage_complete(_selected_stage):
		pages.append_array(StoryData.get_pages(_selected_stage, "end"))
	if pages.is_empty():
		return
	var story := Control.new()
	story.set_script(StorySceneScript)
	story.set("pages", pages)
	story.set("last_button_text", "ঠিক আছে")
	add_child(story)


## "পরিবারের সাথে": play together, the child teaches, home hunts and the
## হাতেখড়ি সনদ.
func _open_family_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var corner := Control.new()
	corner.set_script(FamilyCornerScript)
	corner.connect("closed", _refresh)
	corner.connect("mode_changed", _refresh)
	add_child(corner)


## Once per festival per year: a short story from the doel and a gift
## (lanterns on the map for Ramadan, a new outfit colour for each Eid).
func _maybe_show_festival_story() -> void:
	var kind := Festival.get_today()
	if not Festival.should_show_story(kind) or has_node("FestivalStory"):
		return
	var story := Control.new()
	story.name = "FestivalStory"
	story.set_script(StorySceneScript)
	story.set("pages", Festival.get_pages(kind))
	story.set("last_button_text", "ঠিক আছে")
	story.connect("finished", func() -> void:
		Festival.mark_story_seen(kind)
		_refresh())
	add_child(story)


## "দোয়েলের বাসা": put today's new things in the doel's nest.
func _open_nest() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var nest := Control.new()
	nest.set_script(DoelNestScreenScript)
	nest.connect("closed", _refresh)
	add_child(nest)


## "আমার গ্রাম": the toy box village.
func _open_my_village() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var village := Control.new()
	village.set_script(MyVillageScript)
	village.connect("closed", _refresh)
	add_child(village)


## Opens the letter garden over the map: one flower per letter, bigger the
## more times the child picked it right.
func _open_garden() -> void:
	var garden := Control.new()
	garden.set_script(LetterGardenScript)
	add_child(garden)


## The three mini-games: জোনাকি ধরো, নৌকা বাইচ, আঙুলে আঁকো.
func _open_play_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var corner := Control.new()
	corner.set_script(PlayCornerScript)
	add_child(corner)


## Grown-ups' learning report, behind a small multiplication question.
func _open_parent_report() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var report := Control.new()
	report.set_script(ParentReportScript)
	add_child(report)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


# =============================================================================
# Helpers
# =============================================================================

func _make_bangla_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_button(text: String, size: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", size)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, Color.WHITE)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	KidUI.apply_candy_style(button, COL_BUTTON)
	return button


func _set_button_selected(button: Button, selected: bool) -> void:
	var width := 6 if selected else 3
	for state in ["normal", "hover"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style:
			style.border_color = COL_GOLD if selected else style.bg_color.darkened(0.38)
			style.border_width_left = width
			style.border_width_right = width
			style.border_width_top = width
			# Keep the candy lip under the button.
			style.border_width_bottom = maxi(width, 8)


func _make_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _bn(value: int) -> String:
	var text := str(value)
	var out := ""
	for ch in text:
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
