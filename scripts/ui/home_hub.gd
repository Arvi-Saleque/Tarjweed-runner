extends Control
## HomeHub - the one home screen of the letter game (Letters mode).
##
## Everything a child needs is on this one screen, and every other screen
## comes back here with the same round red ✕:
##   - top left: the child's hero with its name and the stars earned
##     (tap to change the hero), and a short hello under it;
##   - top middle: "অক্ষরের গ্রাম" (or the festival greeting);
##   - top right: a sound on/off button and the blue "বড়দের কোণা"
##     (grown-ups' corner, behind a small sum: sound and pictures, the
##     learning report, playing together, play time, unlock all, exit);
##   - middle: the village path with its six places. "তুমি এখানে" sits over
##     the place the child plays now. Tapping an open place opens its card
##     (letters, five levels, story, play); a locked place wiggles;
##   - bottom: a big green "▶ খেলো" that plays the next level straight
##     away, with সহজ / মাঝারি / কঠিন under it; "খেলাঘর" (the mini-games)
##     on the left and "আমার ঝুলি" (my bag: hero, album, garden, nest,
##     my village, stories, certificates) on the right.
## Orange is for fun things, green is for playing, blue is for grown-ups,
## red is for closing. The first time, the hero maker opens by itself.

signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const VillageBackdropScript = preload("res://scripts/ui/village_backdrop.gd")
const StageSheetScript = preload("res://scripts/ui/stage_sheet.gd")
const MyBagScript = preload("res://scripts/ui/my_bag.gd")
const GrownUpCornerScript = preload("res://scripts/ui/grown_up_corner.gd")
const PlayCornerScript = preload("res://scripts/ui/mini_games/play_corner.gd")
const HeroCreatorScript = preload("res://scripts/ui/hero_creator.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const FestivalBadgeScript = preload("res://scripts/ui/festival_badge.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Festival = preload("res://scripts/family/festival.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")

const STOP_ICONS: Array[String] = ["village", "ghat", "tea", "forest", "fair", "beach"]
## One colour per place: field green, river blue, tea green, forest, fair pink, sea.
const STOP_COLORS: Array[Color] = [
	Color("6FB24A"), Color("3E8ED0"), Color("2E9C6A"), Color("3F6B34"), Color("D9577A"), Color("2BA7C9"),
]
const STOP_POINTS: Array[Vector2] = [
	Vector2(176, 440), Vector2(428, 292), Vector2(680, 436), Vector2(932, 288), Vector2(1184, 432), Vector2(1430, 296),
]
const STOP_SIZE := 132.0
const COL_PATH := Color("D9B47A")
const COL_PATH_EDGE := Color("A9834C")
const COL_LOCKED := Color("9A9A8E")

var _root: Control
var _stop_buttons: Array[Button] = []
var _stop_styles: Array[StyleBoxFlat] = []
var _here_tag: Control
var _here_tween: Tween
var _title: Label
var _festival_badge: Control
var _hero_icon: Control
var _hero_name: Label
var _hero_stars: Label
var _hello: Control
var _sound_icon: Control
var _play_holder: Control
var _play: Button
var _play_sub: Label
var _chips: Dictionary = {}
var _bag_tile: Button
var _bag_tag: Control
var _toast: PanelContainer
var _toast_tween: Tween
var _next_stage: int = 1
var _next_level: int = 1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := Control.new()
	backdrop.name = "VillageBackdrop"
	backdrop.set_script(VillageBackdropScript)
	backdrop.set("calm", true)
	add_child(backdrop)
	_root = KidUI.make_screen(self, Color(0.05, 0.10, 0.03, 0.08))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	_refresh()
	if not HeroProfile.is_created():
		_open_hero_creator.call_deferred()
	else:
		_maybe_show_festival_story.call_deferred()


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	_build_path()
	_build_stops()
	_build_top_bar()
	_build_bottom()

	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFF6D8"), KidUI.COL_GOLD, 4, 26, 20))
	_toast.add_child(KidUI.make_label("", 30, KidUI.COL_DARK_GREEN))
	_toast.position = Vector2(440, 548)
	_toast.custom_minimum_size = Vector2(720, 0)
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _build_top_bar() -> void:
	# The hero chip: picture, name and stars. Tap it to change the hero.
	var chip := Button.new()
	chip.position = Vector2(28, 20)
	chip.size = Vector2(360, 108)
	chip.focus_mode = Control.FOCUS_NONE
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var chip_style := KidUI.make_style(Color(1.0, 0.98, 0.91, 0.96), KidUI.COL_PANEL_LINE, 4, 54)
	chip_style.shadow_color = Color(0, 0, 0, 0.15)
	chip_style.shadow_size = 8
	chip_style.shadow_offset = Vector2(0, 4)
	for state in ["normal", "hover", "pressed", "focus"]:
		chip.add_theme_stylebox_override(state, chip_style)
	chip.pressed.connect(_open_hero_creator)
	_root.add_child(chip)
	_hero_icon = Control.new()
	_hero_icon.set_script(MapIconScript)
	_hero_icon.set("kind", "hero")
	_hero_icon.position = Vector2(8, 6)
	_hero_icon.size = Vector2(96, 96)
	chip.add_child(_hero_icon)
	_hero_name = KidUI.make_label("", 32, KidUI.COL_DARK_GREEN)
	_hero_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hero_name.position = Vector2(116, 8)
	_hero_name.size = Vector2(236, 50)
	_hero_name.clip_text = true
	chip.add_child(_hero_name)
	_hero_stars = KidUI.make_label("", 30, Color("C9861A"))
	_hero_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hero_stars.position = Vector2(116, 54)
	_hero_stars.size = Vector2(236, 44)
	chip.add_child(_hero_stars)

	# A short hello under the chip; it fades away by itself.
	var bubble := PanelContainer.new()
	bubble.position = Vector2(40, 146)
	bubble.custom_minimum_size = Vector2(300, 0)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, KidUI.COL_PANEL_LINE, 3, 24, 14))
	var call_name := HeroProfile.get_call_name()
	var hello := "আসসালামু আলাইকুম!"
	if not call_name.is_empty():
		hello = "আসসালামু আলাইকুম,\n%s!" % call_name
	bubble.add_child(KidUI.make_label(hello, 24, KidUI.COL_DARK_GREEN))
	_root.add_child(bubble)
	_hello = bubble
	KidUI.pop_in(bubble, false)
	var fade := bubble.create_tween()
	fade.tween_interval(6.0)
	fade.tween_property(bubble, "modulate:a", 0.0, 0.8)
	fade.tween_callback(bubble.hide)

	# Title ribbon, with the festival moons and lanterns on it.
	var title_panel := PanelContainer.new()
	title_panel.position = Vector2(560, 26)
	title_panel.size = Vector2(480, 80)
	title_panel.custom_minimum_size = Vector2(480, 80)
	title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title_style := KidUI.make_style(Color(1.0, 0.98, 0.91, 0.96), KidUI.COL_GOLD, 5, 34, 18)
	title_style.shadow_color = Color(0, 0, 0, 0.15)
	title_style.shadow_size = 8
	title_style.shadow_offset = Vector2(0, 4)
	title_panel.add_theme_stylebox_override("panel", title_style)
	_root.add_child(title_panel)
	_title = KidUI.make_label("অক্ষরের গ্রাম", 42, KidUI.COL_DARK_GREEN)
	title_panel.add_child(_title)
	_festival_badge = Control.new()
	_festival_badge.set_script(FestivalBadgeScript)
	_festival_badge.position = Vector2(560, 26)
	_festival_badge.size = Vector2(480, 80)
	_root.add_child(_festival_badge)

	# Sound on/off: one tap, a speaker picture.
	var sound := KidUI.make_button("", 20, Vector2(96, 96), Color("5E9CC2"))
	KidUI.apply_candy_style(sound, Color("5E9CC2"), 48)
	sound.position = Vector2(1262, 26)
	sound.pressed.connect(_toggle_sound)
	_root.add_child(sound)
	_sound_icon = Control.new()
	_sound_icon.set_script(MapIconScript)
	_sound_icon.set("draw_badge", false)
	_sound_icon.position = Vector2(12, 10)
	_sound_icon.size = Vector2(72, 72)
	sound.add_child(_sound_icon)

	# Grown-ups' corner: blue, behind a small sum.
	var grown := KidUI.make_picture_button("grownups", "বড়দের কোণা", Vector2(196, 128), KidUI.COL_GROWN_UP, 22)
	grown.position = Vector2(1376, 14)
	grown.pressed.connect(_open_grown_up_corner)
	_root.add_child(grown)


func _build_path() -> void:
	# Wide sandy edge first, then the lighter path on top.
	for pass_index in 2:
		var line := Line2D.new()
		line.width = 48.0 if pass_index == 0 else 36.0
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
		_root.add_child(line)


func _build_stops() -> void:
	for i in ListenManager.get_stage_count():
		var stage := i + 1
		var center: Vector2 = STOP_POINTS[i % STOP_POINTS.size()]

		var button := Button.new()
		button.position = center - Vector2(STOP_SIZE, STOP_SIZE) * 0.5
		button.size = Vector2(STOP_SIZE, STOP_SIZE)
		button.pivot_offset = Vector2(STOP_SIZE, STOP_SIZE) * 0.5
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var style := KidUI.make_style(STOP_COLORS[i % STOP_COLORS.size()], KidUI.COL_CREAM, 6, int(STOP_SIZE * 0.5))
		style.shadow_color = Color(0, 0, 0, 0.22)
		style.shadow_size = 8
		style.shadow_offset = Vector2(0, 5)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			button.add_theme_stylebox_override(state, style)
		button.pressed.connect(_on_stop_pressed.bind(stage))
		_root.add_child(button)
		_stop_buttons.append(button)
		_stop_styles.append(style)

		var icon := Control.new()
		icon.set_script(MapIconScript)
		icon.set("kind", STOP_ICONS[i % STOP_ICONS.size()])
		icon.name = "Icon"
		icon.position = Vector2(STOP_SIZE * 0.5 - 42, 10)
		icon.size = Vector2(84, 84)
		button.add_child(icon)

		var lock := Control.new()
		lock.set_script(MapIconScript)
		lock.set("kind", "lock")
		lock.set("draw_badge", false)
		lock.name = "Lock"
		lock.position = Vector2(STOP_SIZE * 0.5 - 30, 22)
		lock.size = Vector2(60, 60)
		button.add_child(lock)

		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.position = Vector2(-10, -10)
		badge.size = Vector2(52, 52)
		badge.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_DARK_GREEN, KidUI.COL_CREAM, 3, 26, 6))
		badge.add_child(KidUI.make_label(KidUI.bn(stage), 30, Color.WHITE))
		button.add_child(badge)

		# Stars sit on a small pill across the bottom edge of the circle.
		var stars := KidUI.make_label("", 22, Color.WHITE)
		stars.name = "Stars"
		stars.position = Vector2(STOP_SIZE * 0.5 - 58, STOP_SIZE - 22)
		stars.size = Vector2(116, 36)
		stars.add_theme_stylebox_override("normal", KidUI.make_style(Color("B5831A"), KidUI.COL_CREAM, 3, 18, 4))
		button.add_child(stars)

		var name_label := KidUI.make_label(str(ListenManager.get_stage_info(stage).get("place", "")), 28, KidUI.COL_DARK_GREEN)
		name_label.position = center + Vector2(-112, STOP_SIZE * 0.5 + 22)
		name_label.size = Vector2(224, 42)
		name_label.add_theme_stylebox_override("normal", KidUI.make_style(Color(1, 0.98, 0.9, 0.88), Color(0, 0, 0, 0), 0, 16, 6))
		_root.add_child(name_label)

	# "তুমি এখানে" over the place the child plays now; moved in _refresh().
	_here_tag = PanelContainer.new()
	_here_tag.size = Vector2(172, 50)
	_here_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_here_tag as PanelContainer).add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_GOLD, Color.WHITE, 3, 24, 8))
	_here_tag.add_child(KidUI.make_label("তুমি এখানে", 24, Color.WHITE))
	_root.add_child(_here_tag)


func _build_bottom() -> void:
	# খেলাঘর (left) and আমার ঝুলি (right): orange, the fun things.
	var corner := KidUI.make_picture_button("playhouse", "খেলাঘর", Vector2(290, 250), KidUI.COL_FUN, 32)
	corner.position = Vector2(48, 618)
	corner.pressed.connect(_open_play_corner)
	_root.add_child(corner)

	_bag_tile = KidUI.make_picture_button("bag", "আমার ঝুলি", Vector2(290, 250), KidUI.COL_FUN, 32)
	_bag_tile.position = Vector2(1262, 618)
	_bag_tile.pressed.connect(_open_bag)
	_root.add_child(_bag_tile)

	# The big green play button: the next level, straight away.
	_play_holder = Control.new()
	_play_holder.position = Vector2(520, 596)
	_play_holder.size = Vector2(560, 172)
	_play_holder.pivot_offset = _play_holder.size * 0.5
	_play_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_play_holder)
	_play = KidUI.make_button("", 20, Vector2(560, 172), KidUI.COL_BUTTON)
	KidUI.apply_candy_style(_play, KidUI.COL_BUTTON, 54)
	_play.pressed.connect(_on_play_pressed)
	_play_holder.add_child(_play)
	var big := KidUI.make_label("▶  খেলো", 70, Color.WHITE)
	big.add_theme_color_override("font_outline_color", KidUI.COL_BUTTON.darkened(0.45))
	big.add_theme_constant_override("outline_size", 8)
	big.position = Vector2(0, 8)
	big.size = Vector2(560, 104)
	_play.add_child(big)
	_play_sub = KidUI.make_label("", 26, Color("FFF6D8"))
	_play_sub.position = Vector2(0, 106)
	_play_sub.size = Vector2(560, 44)
	_play.add_child(_play_sub)
	var pulse := _play_holder.create_tween().set_loops()
	pulse.tween_property(_play_holder, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(_play_holder, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE)

	# সহজ / মাঝারি / কঠিন chips under the play button.
	var x := 520.0
	for id in PlayDifficulty.IDS:
		var chip := KidUI.make_button(PlayDifficulty.get_label(id), 28, Vector2(176, 70), PlayDifficulty.get_color(id))
		KidUI.apply_candy_style(chip, PlayDifficulty.get_color(id), 35)
		chip.position = Vector2(x, 796)
		chip.pressed.connect(_on_chip_pressed.bind(id))
		_root.add_child(chip)
		_chips[id] = chip
		x += 192.0


# =============================================================================
# State
# =============================================================================

func _refresh() -> void:
	var current := ListenManager.get_reached_stage()
	var total_stars := 0
	for i in _stop_buttons.size():
		var stage := i + 1
		var unlocked := ListenManager.is_stage_unlocked(stage)
		total_stars += ListenManager.get_stage_stars(stage)
		var style := _stop_styles[i]
		style.bg_color = STOP_COLORS[i % STOP_COLORS.size()] if unlocked else COL_LOCKED
		style.border_color = Color("FFF1BF") if stage == current else KidUI.COL_CREAM
		style.set_border_width_all(10 if stage == current else 6)
		var button := _stop_buttons[i]
		var stars_label := button.get_node("Stars") as Label
		stars_label.text = "★ %s/১৫" % KidUI.bn(ListenManager.get_stage_stars(stage))
		stars_label.visible = unlocked
		var icon := button.get_node("Icon") as Control
		icon.set("locked", not unlocked)
		icon.queue_redraw()
		(button.get_node("Lock") as Control).visible = not unlocked
	_place_here_tag(current)

	# Hero chip.
	var hero_name := HeroProfile.get_hero_name()
	_hero_name.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	_hero_stars.text = "★ %s" % KidUI.bn(total_stars)
	_hero_icon.queue_redraw()

	# The next level to play.
	_next_stage = clampi(current, 1, ListenManager.get_stage_count())
	if not ListenManager.is_stage_unlocked(_next_stage):
		_next_stage = ListenManager.get_unlocked_stage()
	_next_level = _default_level_for(_next_stage)
	var place := str(ListenManager.get_stage_info(_next_stage).get("place", ""))
	if FamilyPlay.is_together():
		_play_sub.text = "%s · লেভেল %s · %s" % [place, KidUI.bn(_next_level), FamilyPlay.get_mode_label()]
	else:
		_play_sub.text = "%s · লেভেল %s" % [place, KidUI.bn(_next_level)]

	# Difficulty chips: the chosen one is bright with a gold ring.
	var chosen := PlayDifficulty.get_id()
	for id in _chips:
		var chip := _chips[id] as Button
		var on: bool = id == chosen
		chip.modulate = Color.WHITE if on else Color(1, 1, 1, 0.62)
		chip.scale = Vector2(1.06, 1.06) if on else Vector2.ONE
		chip.pivot_offset = chip.size * 0.5
		for state in ["normal", "hover"]:
			var style := chip.get_theme_stylebox(state) as StyleBoxFlat
			if style:
				style.border_color = KidUI.COL_GOLD if on else style.bg_color.darkened(0.38)
				style.border_width_left = 6 if on else 0
				style.border_width_right = 6 if on else 0
				style.border_width_top = 6 if on else 0
		chip.text = ("✓ " if on else "") + PlayDifficulty.get_label(id)

	# Sound picture.
	var sound_on := AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled()
	_sound_icon.set("kind", "sound_on" if sound_on else "sound_off")
	_sound_icon.queue_redraw()

	# Something new waits in the bag?
	var has_new := not LetterPictures.get_new_unlocked().is_empty() or DoelNest.get_pending_count() > 0
	if has_new and (_bag_tag == null or not is_instance_valid(_bag_tag)):
		_bag_tag = KidUI.add_new_tag(_bag_tile, Vector2(186, -14))
	elif not has_new and _bag_tag and is_instance_valid(_bag_tag):
		_bag_tag.queue_free()
		_bag_tag = null

	var festival := Festival.get_today()
	_title.text = Festival.get_greeting(festival) if not festival.is_empty() else "অক্ষরের গ্রাম"
	_festival_badge.set("kind", festival)
	_festival_badge.set("lanterns", Festival.has_gift("ramadan_lantern"))
	_festival_badge.set("flags", Festival.has_gift("bijoy_flag"))
	_festival_badge.call("refresh")


func _place_here_tag(stage: int) -> void:
	var index := clampi(stage, 1, STOP_POINTS.size()) - 1
	var base := STOP_POINTS[index] + Vector2(-_here_tag.size.x * 0.5, -STOP_SIZE * 0.5 - 64)
	_here_tag.position = base
	if _here_tween and _here_tween.is_valid():
		_here_tween.kill()
	_here_tween = create_tween().set_loops()
	_here_tween.tween_property(_here_tag, "position:y", base.y - 10, 0.6).set_trans(Tween.TRANS_SINE)
	_here_tween.tween_property(_here_tag, "position:y", base.y, 0.6).set_trans(Tween.TRANS_SINE)


## The first level without stars yet, else the last one that is open.
func _default_level_for(stage: int) -> int:
	var open := ListenManager.get_unlocked_level_in(stage)
	for level in range(1, open + 1):
		if ListenManager.get_stage_level_stars(stage, level) == 0:
			return level
	return maxi(1, open)


func _show_toast(text: String) -> void:
	(_toast.get_child(0) as Label).text = text
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


# =============================================================================
# Input
# =============================================================================

func _on_play_pressed() -> void:
	if not ListenManager.is_level_unlocked(_next_stage, _next_level):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	start_requested.emit(_next_stage, _next_level)


func _on_chip_pressed(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	PlayDifficulty.set_id(id)
	SaveManager.save_now()
	_refresh()
	match id:
		PlayDifficulty.EASY:
			_show_toast("সহজ: ধীরে দৌড়, পথে কোনো বাধা নেই")
		PlayDifficulty.MEDIUM:
			_show_toast("মাঝারি: একটু জোরে, মাঝে মাঝে লাফ দাও!")
		PlayDifficulty.HARD:
			_show_toast("কঠিন: আরো জোরে, অনেক বাধা, লাফ দাও!")


func _on_stop_pressed(stage: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var button := _stop_buttons[stage - 1]
	if not ListenManager.is_stage_unlocked(stage):
		var wiggle := button.create_tween()
		for angle in [0.12, -0.12, 0.08, -0.06, 0.0]:
			wiggle.tween_property(button, "rotation", angle, 0.07)
		_show_toast("আগের জায়গাটা শেষ করলে এটা খুলবে")
		return
	var sheet := Control.new()
	sheet.set_script(StageSheetScript)
	sheet.set("stage", stage)
	sheet.set("stage_color", STOP_COLORS[(stage - 1) % STOP_COLORS.size()])
	sheet.set("icon_kind", STOP_ICONS[(stage - 1) % STOP_ICONS.size()])
	var level := _default_level_for(stage)
	if GameManager.current_listen_stage == stage \
			and ListenManager.is_level_unlocked(stage, GameManager.current_listen_level):
		level = GameManager.current_listen_level
	sheet.set("level", level)
	sheet.connect("closed", _refresh)
	sheet.connect("start_requested", func(s: int, l: int) -> void: start_requested.emit(s, l))
	add_child(sheet)


func _toggle_sound() -> void:
	var turn_on := not (AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled())
	AudioManager.set_music_enabled(turn_on)
	AudioManager.set_sfx_enabled(turn_on)
	SaveManager.save_now()
	if turn_on:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		AudioManager.start_menu_music(0.8)
		_show_toast("শব্দ চালু")
	else:
		_show_toast("শব্দ বন্ধ")
	_refresh()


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


func _open_bag() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var bag := Control.new()
	bag.set_script(MyBagScript)
	bag.connect("closed", _refresh)
	add_child(bag)


func _open_play_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var corner := Control.new()
	corner.set_script(PlayCornerScript)
	corner.connect("closed", _refresh)
	add_child(corner)


func _open_grown_up_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var corner := Control.new()
	corner.set_script(GrownUpCornerScript)
	corner.connect("closed", _refresh)
	corner.connect("changed", _refresh)
	add_child(corner)


## Once per festival per year: a short story from the doel and a gift
## (lanterns for Ramadan, a new outfit colour for each Eid and Pohela
## Boishakh, a small flag on the map for Bijoy Dibosh).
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
