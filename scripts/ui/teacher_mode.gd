extends Control
## TeacherMode - "আজ তুমি শিক্ষক": the child teaches a grown-up.
##
## A letter the child has met shows big. The child says its name; the
## grown-up (who sees the name in a small line meant for them) presses
## "ঠিক বলেছে". "শুনে নিই" plays the letter and shows its name, so the
## child can say it again. After LETTERS_PER_LESSON letters, a thank-you
## page: "আজ তুমি বড়দের ৫টা অক্ষর শেখালে!". No score, nothing lost.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Certificates = preload("res://scripts/family/certificates.gd")

const LETTERS_PER_LESSON := 7

var _root: Control
var _letters: Array[Dictionary] = []
var _index: int = 0
var _taught: int = 0
var _letter_label: Label
var _name_label: Label
var _grown_up_label: Label
var _count_label: Label
var _right_button: Button
var _hear_button: Button
var _next_button: Button
var _picture: Control
var _time: float = 0.0
var _finished: bool = false


class Picture extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var kind: String = "teacher"
	var time: float = 0.0

	func _draw() -> void:
		Art.draw_scene(self, kind, Rect2(Vector2.ZERO, size), time)


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.9))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_pick_letters()
	_build()
	_show_letter()


func _pick_letters() -> void:
	var ids := ListenManager.get_reached_letter_ids()
	if ids.is_empty():
		for letter_id in ListenManager.get_stage_info(1).get("letters", []):
			ids.append(str(letter_id))
	ids.shuffle()
	for i in mini(LETTERS_PER_LESSON, ids.size()):
		_letters.append(ListenManager.get_letter(ids[i]))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(120, 30)
	panel.size = Vector2(1360, 840)
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 34))
	_root.add_child(panel)

	var title := KidUI.make_label("আজ তুমি শিক্ষক! অক্ষরটার নাম বলো", 40, KidUI.COL_DARK_GREEN)
	title.position = Vector2(120, 54)
	title.size = Vector2(1360, 60)
	_root.add_child(title)

	var back := KidUI.make_button("ফিরে যাও", 24, Vector2(170, 60), Color("7C7C72"))
	back.position = Vector2(150, 54)
	back.pressed.connect(_close)
	_root.add_child(back)

	_count_label = KidUI.make_label("", 26, KidUI.COL_SOFT)
	_count_label.position = Vector2(1180, 60)
	_count_label.size = Vector2(260, 50)
	_root.add_child(_count_label)

	var card := Panel.new()
	card.position = Vector2(520, 130)
	card.size = Vector2(560, 400)
	card.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, Color("2F80ED"), 8, 40))
	_root.add_child(card)
	_letter_label = KidUI.make_arabic_label("", 230, KidUI.COL_DARK_GREEN)
	_letter_label.position = Vector2(520, 120)
	_letter_label.size = Vector2(560, 340)
	_root.add_child(_letter_label)
	_name_label = KidUI.make_label("", 44, Color("2F5D8A"))
	_name_label.position = Vector2(520, 450)
	_name_label.size = Vector2(560, 70)
	_root.add_child(_name_label)

	_picture = Picture.new()
	_picture.position = Vector2(160, 160)
	_picture.size = Vector2(330, 340)
	_picture.clip_contents = true
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_picture)

	_grown_up_label = KidUI.make_label("", 24, KidUI.COL_SOFT)
	_grown_up_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_grown_up_label.position = Vector2(1100, 170)
	_grown_up_label.size = Vector2(350, 320)
	_root.add_child(_grown_up_label)

	_hear_button = KidUI.make_button("শুনে নিই", 32, Vector2(300, 100), Color("3E8ED0"))
	_hear_button.position = Vector2(250, 600)
	_hear_button.pressed.connect(_on_hear)
	_root.add_child(_hear_button)

	_right_button = KidUI.make_button("ঠিক বলেছে!", 40, Vector2(380, 120))
	_right_button.position = Vector2(610, 590)
	_right_button.pressed.connect(_on_right)
	_root.add_child(_right_button)

	_next_button = KidUI.make_button("পরেরটা", 32, Vector2(300, 100), Color("7C7C72"))
	_next_button.position = Vector2(1050, 600)
	_next_button.pressed.connect(_on_next)
	_root.add_child(_next_button)

	var note := KidUI.make_label("বড়দের জন্য: শিশু নাম বললে \"ঠিক বলেছে\" চাপুন। না পারলে \"শুনে নিই\" চাপুন।", 22, KidUI.COL_SOFT)
	note.position = Vector2(140, 770)
	note.size = Vector2(1320, 50)
	_root.add_child(note)


func _process(delta: float) -> void:
	_time += delta
	if _picture:
		_picture.set("time", _time)
		_picture.queue_redraw()


func _show_letter() -> void:
	if _index >= _letters.size():
		_show_thanks()
		return
	var letter: Dictionary = _letters[_index]
	_letter_label.text = str(letter.get("letter", ""))
	_name_label.text = ""
	_grown_up_label.text = "বড়দের জন্য:\nএই অক্ষরের নাম \"%s\"" % str(letter.get("bangla", ""))
	_count_label.text = "%s / %s" % [KidUI.bn(_index + 1), KidUI.bn(_letters.size())]
	_right_button.disabled = false
	_letter_label.pivot_offset = _letter_label.size * 0.5
	KidUI.pop_in(_letter_label, false)


func _on_hear() -> void:
	if _index >= _letters.size():
		return
	var letter: Dictionary = _letters[_index]
	if not ListenManager.play_letter_sound(str(letter.get("id", ""))):
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_name_label.text = str(letter.get("bangla", ""))


func _on_right() -> void:
	if _index >= _letters.size():
		return
	AudioManager.play_coin_sound()
	_taught += 1
	_right_button.disabled = true
	_name_label.text = "%s শিখিয়ে দিলে!" % HeroProfile.get_praise()
	var tween := create_tween()
	tween.tween_interval(0.9)
	tween.tween_callback(func() -> void:
		_index += 1
		_show_letter())


func _on_next() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_index += 1
	_show_letter()


func _show_thanks() -> void:
	if _finished:
		return
	_finished = true
	Certificates.add_teacher_session(_taught)
	for node in [_letter_label, _name_label, _grown_up_label, _count_label, _right_button, _hear_button, _next_button]:
		(node as Control).visible = false
	_picture.position = Vector2(400, 140)
	_picture.size = Vector2(800, 430)
	_picture.set("kind", "celebrate")
	var line := "আজ তুমি বড়দের %sটা অক্ষর শেখালে, %s!" % [KidUI.bn(_taught), HeroProfile.get_call_name()]
	if _taught == 0:
		line = "আজ অক্ষরগুলো একসাথে দেখলে। কাল আবার শিক্ষক হবে!"
	var label := KidUI.make_label(line, 38, KidUI.COL_DARK_GREEN)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.position = Vector2(200, 590)
	label.size = Vector2(1200, 110)
	_root.add_child(label)
	var ok := KidUI.make_button("ঠিক আছে", 34, Vector2(300, 90))
	ok.position = Vector2(650, 710)
	ok.pressed.connect(_close)
	_root.add_child(ok)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
