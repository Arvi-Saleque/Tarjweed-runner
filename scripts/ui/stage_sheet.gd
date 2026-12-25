extends Control
## StageSheet - the card of one place of গ্রামের পথ, in that place itself (StoryStage): its name on the
## ribbon, its letters on cream tiles from right to left, its five levels as round numbers with three
## stars under each, "গল্প" (the place's story again) and a big green "খেলি" for the chosen level. The red
## ✕ and the phone's Back go to the map. A locked level shows a lock and can't be picked.

signal closed
signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const ShelfPage = preload("res://scripts/ui/shelf_page.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
## Letters the forms stage shows, each as start, middle, end.
const FORMS_PREVIEW_IDS: Array[String] = ["02_ba", "05_jim", "18_ain", "27_ha"]
## The place of every stage (StoryStage).
const PLACES: Array[String] = ["letters_gone", "ghat", "tea", "forest", "fair", "beach"]
const DISC := 124.0

var stage: int = 1
var level: int = 1

var _root: Control
var _right_edge: Control
var _picture: Control
var _discs: Array[Button] = []
var _play: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not ListenManager.is_level_unlocked(stage, level):
		level = maxi(1, ListenManager.get_unlocked_level_in(stage))
	_picture = StoryStage.new().setup(PLACES[(stage - 1) % PLACES.size()], stage)
	_picture.set("low_part", 0.02)
	_picture.set("aside", 0.24)
	_picture.set("together", true)
	_picture.set("with_letters", false)
	add_child(_picture)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_build()
	_fit()
	_refresh()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right_edge.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon(str(ListenManager.get_stage_info(stage).get("place", "")), 640.0, 62)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(480, 4)
	_root.add_child(ribbon)
	_right_edge = Control.new()
	_right_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right_edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)
	_build_letters(Rect2(560, 150, 960, 236))

	# Five levels, each with its three stars under it.
	var step := 186.0
	for i in ListenManager.get_level_count():
		var lv := i + 1
		var disc: Button = Kit.PressButton.new()
		disc.name = "Level_%d" % lv
		disc.size = Vector2(DISC, DISC)
		disc.pivot_offset = disc.size * 0.5
		disc.position = Vector2(1040.0 + step * (float(i) - 2.0) - DISC * 0.5, 432)
		var art := disc.size * 176.0 / 148.0
		var at := (disc.size - art) * 0.5
		disc.add_child(Kit.pic("disc_lip", art, at))
		var face := disc.get("face") as Control
		disc.add_child(face)
		for color: String in ["green", "cream", "stone"]:
			var plate := Kit.pic("disc_" + color, art, at)
			plate.name = "Disc_" + color
			face.add_child(plate)
		var number := Kit.label(KidUI.bn(lv), 70)
		number.name = "Number"
		number.position = Vector2(0, -8)
		number.size = disc.size
		face.add_child(number)
		var lock := Kit.pic("i_lock", Vector2(78, 78), Vector2(23, 18))
		lock.name = "Lock"
		face.add_child(lock)
		disc.pressed.connect(_on_disc_pressed.bind(lv))
		_root.add_child(disc)
		_discs.append(disc)
		var stars := Control.new()
		stars.name = "Stars_%d" % lv
		stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stars.position = disc.position + Vector2(DISC * 0.5, DISC + 8.0)
		stars.add_child(Kit.patch("pill_cream", Vector2(150, 62), Vector2(-75, -4)))
		for k in 3:
			var star := Kit.pic("star", Vector2(44, 44), Vector2(-66.0 + 44.0 * float(k), 1))
			star.name = "Star_%d" % (k + 1)
			stars.add_child(star)
		_root.add_child(stars)
		disc.set_meta("stars", stars)

	if not ShelfPage.story_pages(stage).is_empty():
		var story: Button = Kit.PillButton.new().setup("গল্প", "cream", Vector2(270, 116), 50)
		story.name = "Story"
		story.position = Vector2(620, 712)
		var word := story.get("word") as Label
		word.add_theme_color_override("font_color", Kit.INK)
		word.add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		word.position.x = 74
		word.size.x = 180
		(story.get("face") as Control).add_child(Kit.pic("i_book2", Vector2(84, 84), Vector2(14, 10)))
		story.pressed.connect(_open_story)
		_root.add_child(story)
	_play = Kit.PillButton.new().setup("খেলি", "green", Vector2(500, 140), 74, "s_play")
	_play.name = "Play"
	_play.position = Vector2(930, 700)
	_play.pivot_offset = _play.size * 0.5
	_play.pressed.connect(_on_play_pressed)
	_root.add_child(_play)
	KidUI.breathe(_play, 0.03, 1.6)


## The place's letters on one panel, from right to left; a long list on two rows.
func _build_letters(area: Rect2) -> void:
	var glyphs := _letter_glyphs()
	var forms := ListenManager.is_forms_stage(stage)
	var rows := 2 if glyphs.size() > 9 else 1
	var each := ceili(float(glyphs.size()) / float(rows))
	_root.add_child(Kit.patch("panel", area.size + Vector2(44, 44), area.position - Vector2(22, 14)))
	var gap := 12.0
	var room := area.size - Vector2(48, 44)
	var box := Vector2(minf((room.x - gap * float(each - 1)) / float(each), 230.0 if forms else 150.0), minf((room.y - gap * float(rows - 1)) / float(rows), 170.0))
	for i in glyphs.size():
		var many := mini(each, glyphs.size() - (i / each) * each)
		var wide := box.x * float(many) + gap * float(many - 1)
		var tile := Control.new()
		tile.name = "Tile_%d" % i
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.position = Vector2(area.get_center().x + wide * 0.5 - (box.x + gap) * float(i % each) - box.x, area.position.y + (area.size.y - box.y * float(rows) - gap * float(rows - 1)) * 0.5 + (box.y + gap) * float(i / each))
		tile.size = box
		var plate := Panel.new()
		plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.size = box
		plate.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), Color("D9A53A"), 3, 24))
		tile.add_child(plate)
		var letter := KidUI.make_arabic_label(glyphs[i], int(minf(box.y * 0.62, box.x * (0.25 if forms else 0.72))), Color("12392B"))
		letter.name = "Letter"
		letter.position = Vector2(0, -box.y * 0.20)
		letter.size = Vector2(box.x, box.y * 1.30)
		tile.add_child(letter)
		_root.add_child(tile)


func _refresh() -> void:
	for i in _discs.size():
		var lv := i + 1
		var disc := _discs[i]
		var face := disc.get("face") as Control
		var open := ListenManager.is_level_unlocked(stage, lv)
		var chosen := lv == level and open
		(face.get_node("Disc_green") as Control).visible = chosen
		(face.get_node("Disc_cream") as Control).visible = open and not chosen
		(face.get_node("Disc_stone") as Control).visible = not open
		(face.get_node("Number") as Control).visible = open
		(face.get_node("Number") as Label).add_theme_color_override("font_color", Color.WHITE if chosen else Kit.INK)
		(face.get_node("Lock") as Control).visible = not open
		disc.scale = Vector2.ONE * (1.14 if chosen else 1.0)
		var row := disc.get_meta("stars") as Control
		row.visible = open
		for k in 3:
			(row.get_node("Star_%d" % (k + 1)) as Control).modulate = Color.WHITE if k < ListenManager.get_stage_level_stars(stage, lv) else Color(0.55, 0.52, 0.46, 0.35)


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


func _on_disc_pressed(lv: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if not ListenManager.is_level_unlocked(stage, lv):
		var disc := _discs[lv - 1]
		var tween := create_tween()
		tween.tween_property(disc, "rotation", 0.08, 0.06)
		tween.tween_property(disc, "rotation", -0.08, 0.1)
		tween.tween_property(disc, "rotation", 0.0, 0.06)
		return
	level = lv
	_refresh()


func _on_play_pressed() -> void:
	if not ListenManager.is_level_unlocked(stage, level):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	start_requested.emit(stage, level)


func _open_story() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var story := Control.new()
	story.name = "Story"
	story.set_script(StorySceneScript)
	story.set("pages", ShelfPage.story_pages(stage))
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
