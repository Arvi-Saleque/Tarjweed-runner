extends Control
## StageSheet - the card that opens when a stop on the home path is tapped.
##
## A wooden storybook board: the place's name on a ribbon in its colour,
## its letters on cream tiles (dark ink, the clearest for young eyes), its
## five levels as big glossy medallions with three stars under each, "গল্প শোনো" (the stop's story again) and a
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
const MEDAL_SIZE := 156.0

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
	# The storybook board, with the place's name on a ribbon in its colour.
	var board := KidUI.make_board(Vector2(1300, 780))
	board.position = Vector2(150, 76)
	_root.add_child(board)
	var panel := Control.new()
	panel.name = "Panel"
	panel.position = board.position
	panel.size = board.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(panel)

	var info := ListenManager.get_stage_info(stage)
	var ribbon := KidUI.make_ribbon(str(info.get("place", "")), 620, stage_color.darkened(0.1), 46)
	ribbon.position = Vector2(340, -58)
	panel.add_child(ribbon)
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", icon_kind)
	icon.position = Vector2(-26, -50)
	icon.size = Vector2(150, 150)
	panel.add_child(icon)
	var close := KidUI.make_close_button(84)
	close.position = Vector2(1236, -40)
	close.pressed.connect(_close)
	panel.add_child(close)

	# The place's letters, each on its own tile: dark ink on cream.
	var forms := ListenManager.is_forms_stage(stage)
	var glyphs := _letter_glyphs()
	# A long list (the review fair) goes on two rows of smaller tiles.
	var two_rows := glyphs.size() > 9
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 12)
	row.add_theme_constant_override("v_separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var per_row := int(ceil(glyphs.size() / 2.0)) if two_rows else glyphs.size()
	var tile_size := Vector2(128, 138)
	var font := 86
	if forms:
		tile_size = Vector2(250, 138)
		font = 64
	elif two_rows:
		tile_size = Vector2(84, 76)
		font = 54
	var row_w := per_row * tile_size.x + (per_row - 1) * 12.0
	row.position = Vector2((1300.0 - row_w) * 0.5, 70 if two_rows else 92)
	row.size = Vector2(row_w + 1.0, 170)
	row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	panel.add_child(row)
	for glyph in glyphs:
		row.add_child(KidUI.make_letter_tile(glyph, tile_size, font, stage_color))

	# Five level medallions, each with its three stars under it.
	var row_x: float = (1300.0 - (MEDAL_SIZE * 5.0 + 50.0 * 4.0)) * 0.5
	var medal_y := 318.0 if two_rows else 280.0
	for i in ListenManager.get_level_count():
		var lv := i + 1
		var medal := Button.new()
		medal.focus_mode = Control.FOCUS_NONE
		medal.position = Vector2(row_x + float(i) * (MEDAL_SIZE + 50.0), medal_y)
		medal.size = Vector2(MEDAL_SIZE, MEDAL_SIZE)
		var medal_style := KidUI.make_candy_style(stage_color, int(MEDAL_SIZE * 0.5), false)
		medal_style.border_color = KidUI.COL_CREAM
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			medal.add_theme_stylebox_override(state, medal_style)
		medal.pressed.connect(_on_medal_pressed.bind(lv))
		medal.mouse_entered.connect(func(): AudioManager.play_ui_sound(AudioManager.ui_hover))
		panel.add_child(medal)
		_medals.append(medal)
		_medal_styles.append(medal_style)
		KidUI.add_shine(medal, int(MEDAL_SIZE * 0.5))

		var number := KidUI.make_label(KidUI.bn(lv), 76, Color.WHITE)
		number.name = "Number"
		number.add_theme_color_override("font_outline_color", stage_color.darkened(0.45))
		number.add_theme_constant_override("outline_size", 10)
		number.position = Vector2(0, 4)
		number.size = Vector2(MEDAL_SIZE, MEDAL_SIZE - 12)
		medal.add_child(number)
		var lock := Control.new()
		lock.name = "Lock"
		lock.set_script(MapIconScript)
		lock.set("kind", "lock")
		lock.set("draw_badge", false)
		lock.position = Vector2(MEDAL_SIZE * 0.5 - 40, MEDAL_SIZE * 0.5 - 46)
		lock.size = Vector2(80, 80)
		medal.add_child(lock)
		var stars := HBoxContainer.new()
		stars.name = "Stars"
		stars.alignment = BoxContainer.ALIGNMENT_CENTER
		stars.add_theme_constant_override("separation", 2)
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars.position = Vector2(medal.position.x - 10, medal_y + MEDAL_SIZE + 10)
		stars.size = Vector2(MEDAL_SIZE + 20, 52)
		for k in 3:
			stars.add_child(KidUI.make_star(52 if k == 1 else 44, false))
		panel.add_child(stars)
		medal.set_meta("stars", stars)

	# Bottom: the story (orange, round) and the big green play.
	var story_pages := _story_pages()
	if not story_pages.is_empty():
		var story := KidUI.make_round_button("story", 130, KidUI.COL_FUN, true)
		story.position = Vector2(80, 580)
		story.pressed.connect(_open_story)
		panel.add_child(story)
		var story_label := KidUI.make_label("গল্প", 28, KidUI.COL_DARK_GREEN)
		story_label.position = Vector2(80, 712)
		story_label.size = Vector2(130, 40)
		panel.add_child(story_label)

	var play_holder := Control.new()
	play_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_holder.position = Vector2(420, 576)
	play_holder.size = Vector2(460, 150)
	panel.add_child(play_holder)
	_play = KidUI.make_glossy_button("", 56, Vector2(460, 150), KidUI.COL_BUTTON, 52)
	_play.pressed.connect(_on_play_pressed)
	play_holder.add_child(_play)
	KidUI.breathe(play_holder, 0.035, 1.8)
	KidUI.open_screen(self, _root)


func _refresh() -> void:
	for i in _medals.size():
		var lv := i + 1
		var medal := _medals[i]
		var open := ListenManager.is_level_unlocked(stage, lv)
		var stars := ListenManager.get_stage_level_stars(stage, lv)
		var style := _medal_styles[i]
		style.bg_color = stage_color if open else KidUI.COL_LOCKED
		style.border_color = Color("FFD54A") if lv == level else KidUI.COL_CREAM
		style.border_width_left = 10 if lv == level else 4
		style.border_width_right = style.border_width_left
		style.border_width_top = style.border_width_left
		medal.get_node("Number").visible = open
		medal.get_node("Lock").visible = not open
		var row := medal.get_meta("stars") as Control
		row.visible = open
		for k in row.get_child_count():
			row.get_child(k).set("filled", k < stars)
		medal.pivot_offset = medal.size * 0.5
		medal.scale = Vector2(1.1, 1.1) if lv == level else Vector2.ONE
	_play.text = "▶  খেলো %s" % KidUI.bn(level)


func _letter_glyphs() -> PackedStringArray:
	var glyphs: PackedStringArray = []
	if ListenManager.is_forms_stage(stage):
		for letter_id in FORMS_PREVIEW_IDS:
			var forms: Dictionary = ListenManager.get_letter_forms(letter_id)
			glyphs.append("%s %s %s" % [forms.get("initial", ""), forms.get("medial", ""), forms.get("final", "")])
		return glyphs
	for letter in ListenManager.get_stage_letters(stage):
		var text := str(letter.get("letter", ""))
		if not glyphs.has(text):
			glyphs.append(text)
	return glyphs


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
	story.set("number", stage)
	story.set("last_button_text", "ঠিক আছে")
	add_child(story)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
