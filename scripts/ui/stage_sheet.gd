extends Control
## StageSheet - the card that opens when a stop on the home path is tapped.
##
## It shows the stop's picture and name, its letters, its five levels as big
## round medallions with stars, "গল্প শোনো" (the stop's story again) and a
## big green "▶ খেলো" that plays the chosen level. The round red ✕ (top
## right) closes it. A locked level shows a lock and can't be picked.

signal closed
signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
## Letters the forms stage shows, each as start, middle, end.
const FORMS_PREVIEW_IDS: Array[String] = ["02_ba", "05_jim", "18_ain", "27_ha"]
const MEDAL_SIZE := 168.0

var stage: int = 1
var stage_color: Color = Color("6FB24A")
var icon_kind: String = "village"
var level: int = 1

var _root: Control
var _medals: Array[Button] = []
var _medal_styles: Array[StyleBoxFlat] = []
var _play: Button


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.04, 0.10, 0.05, 0.55))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	if not ListenManager.is_level_unlocked(stage, level):
		level = maxi(1, ListenManager.get_unlocked_level_in(stage))
	_build()
	_refresh()


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(170, 70)
	panel.size = Vector2(1260, 760)
	var style := KidUI.make_style(KidUI.COL_CREAM, stage_color.darkened(0.15), 8, 40)
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 20
	panel.add_theme_stylebox_override("panel", style)
	_root.add_child(panel)

	# Header: the stop's picture, number and name.
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", icon_kind)
	icon.position = Vector2(36, 26)
	icon.size = Vector2(130, 130)
	panel.add_child(icon)
	var info := ListenManager.get_stage_info(stage)
	var title := KidUI.make_label(str(info.get("place", "")), 54, KidUI.COL_DARK_GREEN)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.position = Vector2(190, 30)
	title.size = Vector2(800, 70)
	panel.add_child(title)
	var sub := KidUI.make_label("স্টেজ %s · %s" % [KidUI.bn(stage), str(info.get("name", ""))], 28, KidUI.COL_SOFT)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.position = Vector2(190, 100)
	sub.size = Vector2(800, 44)
	panel.add_child(sub)
	var close := KidUI.make_close_button()
	close.position = Vector2(1160, 22)
	close.pressed.connect(_close)
	panel.add_child(close)

	# The stop's letters, big.
	var letters_bg := Panel.new()
	letters_bg.position = Vector2(40, 172)
	letters_bg.size = Vector2(1180, 128)
	letters_bg.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, Color(stage_color, 0.6), 4, 28))
	panel.add_child(letters_bg)
	var letters := KidUI.make_arabic_label(_letters_text(), 74 if not ListenManager.is_forms_stage(stage) else 54, KidUI.COL_DARK_GREEN)
	letters.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	letters_bg.add_child(letters)

	# Five level medallions.
	var row_x: float = (1260.0 - (MEDAL_SIZE * 5.0 + 34.0 * 4.0)) * 0.5
	for i in ListenManager.get_level_count():
		var lv := i + 1
		var medal := Button.new()
		medal.focus_mode = Control.FOCUS_NONE
		medal.position = Vector2(row_x + float(i) * (MEDAL_SIZE + 34.0), 330)
		medal.size = Vector2(MEDAL_SIZE, MEDAL_SIZE)
		var medal_style := KidUI.make_style(stage_color, KidUI.COL_CREAM, 6, int(MEDAL_SIZE * 0.5))
		medal_style.shadow_color = Color(0, 0, 0, 0.18)
		medal_style.shadow_size = 8
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			medal.add_theme_stylebox_override(state, medal_style)
		medal.pressed.connect(_on_medal_pressed.bind(lv))
		medal.mouse_entered.connect(func(): AudioManager.play_ui_sound(AudioManager.ui_hover))
		panel.add_child(medal)
		_medals.append(medal)
		_medal_styles.append(medal_style)

		var number := KidUI.make_label(KidUI.bn(lv), 62, Color.WHITE)
		number.name = "Number"
		number.add_theme_color_override("font_outline_color", stage_color.darkened(0.4))
		number.add_theme_constant_override("outline_size", 8)
		number.position = Vector2(0, 12)
		number.size = Vector2(MEDAL_SIZE, 90)
		medal.add_child(number)
		var lock := Control.new()
		lock.name = "Lock"
		lock.set_script(MapIconScript)
		lock.set("kind", "lock")
		lock.set("draw_badge", false)
		lock.position = Vector2(MEDAL_SIZE * 0.5 - 40, 22)
		lock.size = Vector2(80, 80)
		medal.add_child(lock)
		var stars := KidUI.make_label("", 30, Color("FFE07A"))
		stars.name = "Stars"
		stars.add_theme_color_override("font_outline_color", Color(0.3, 0.2, 0.0, 0.8))
		stars.add_theme_constant_override("outline_size", 6)
		stars.position = Vector2(0, 104)
		stars.size = Vector2(MEDAL_SIZE, 44)
		medal.add_child(stars)
		var name_label := KidUI.make_label(ListenManager.get_level_name(stage, lv), 22, KidUI.COL_DARK_GREEN)
		name_label.position = Vector2(medal.position.x - 20, 506)
		name_label.size = Vector2(MEDAL_SIZE + 40, 36)
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		panel.add_child(name_label)

	# Bottom: story (orange, a fun extra) and the big green play.
	var story_pages := _story_pages()
	if not story_pages.is_empty():
		var story := KidUI.make_picture_button("story", "গল্প শোনো", Vector2(230, 170), KidUI.COL_FUN, 26)
		story.position = Vector2(60, 566)
		story.pressed.connect(_open_story)
		panel.add_child(story)

	_play = KidUI.make_button("", 50, Vector2(440, 140))
	_play.position = Vector2(410, 584)
	_play.pressed.connect(_on_play_pressed)
	panel.add_child(_play)
	KidUI.pop_in(panel)


func _refresh() -> void:
	for i in _medals.size():
		var lv := i + 1
		var medal := _medals[i]
		var open := ListenManager.is_level_unlocked(stage, lv)
		var stars := ListenManager.get_stage_level_stars(stage, lv)
		var style := _medal_styles[i]
		style.bg_color = stage_color if open else KidUI.COL_LOCKED
		style.border_color = Color("FFD54A") if lv == level else KidUI.COL_CREAM
		style.set_border_width_all(12 if lv == level else 6)
		medal.get_node("Number").visible = open
		medal.get_node("Lock").visible = not open
		(medal.get_node("Stars") as Label).text = ("★".repeat(stars) + "☆".repeat(3 - stars)) if open else ""
		medal.pivot_offset = medal.size * 0.5
		medal.scale = Vector2(1.08, 1.08) if lv == level else Vector2.ONE
	_play.text = "▶  খেলো  %s" % KidUI.bn(level)


func _letters_text() -> String:
	var glyphs: PackedStringArray = []
	if ListenManager.is_forms_stage(stage):
		for letter_id in FORMS_PREVIEW_IDS:
			var forms: Dictionary = ListenManager.get_letter_forms(letter_id)
			glyphs.append("%s %s %s" % [forms.get("initial", ""), forms.get("medial", ""), forms.get("final", "")])
		return "     ".join(glyphs)
	for letter in ListenManager.get_stage_letters(stage):
		glyphs.append(str(letter.get("letter", "")))
	return "   ".join(glyphs)


func _story_pages() -> Array:
	var pages: Array = StoryData.get_pages(stage, "start").duplicate()
	if ListenManager.is_stage_complete(stage):
		pages.append_array(StoryData.get_pages(stage, "end"))
	return pages


func _on_medal_pressed(lv: int) -> void:
	if not ListenManager.is_level_unlocked(stage, lv):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		var medal := _medals[lv - 1]
		var tween := create_tween()
		tween.tween_property(medal, "rotation", 0.08, 0.06)
		tween.tween_property(medal, "rotation", -0.08, 0.1)
		tween.tween_property(medal, "rotation", 0.0, 0.06)
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	level = lv
	_refresh()


func _on_play_pressed() -> void:
	if not ListenManager.is_level_unlocked(stage, level):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	start_requested.emit(stage, level)


func _open_story() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var story := Control.new()
	story.set_script(StorySceneScript)
	story.set("pages", _story_pages())
	story.set("last_button_text", "ঠিক আছে")
	add_child(story)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
