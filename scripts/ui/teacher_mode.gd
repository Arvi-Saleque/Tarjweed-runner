extends Control
## TeacherMode - "আজ তুমি শিক্ষক": the child teaches a grown-up, in the room of the house. The child's
## own hero stands with a teacher's stick at the board, the grown-up sits before it and listens.
##
## A letter the child has met shows big. The child says its name; the grown-up (who sees the name in a
## small line meant for them) presses "ঠিক বলেছে!". "শুনে নিই" plays the letter and shows its name, so
## the child can say it again; "পরেরটা" goes on. After LETTERS_PER_LESSON letters, a thank-you. No
## score, nothing lost, nothing recorded: only the grown-up listens.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const FamilyRoom = preload("res://scripts/ui/family_room.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Certificates = preload("res://scripts/family/certificates.gd")

const LETTERS_PER_LESSON := 7
const BOARD := Rect2(520, 158, 560, 446)

var _root: Control
var _right_edge: Control
var _room: Control
var _letters: Array[Dictionary] = []
var _index: int = 0
var _taught: int = 0
var _board: Control
var _letter_label: Label
var _name_label: Label
var _grown_up_label: Label
var _count_label: Label
var _buttons: Control
var _right_button: Button
var _finished: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_room = FamilyRoom.new().setup("teacher")
	add_child(_room)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_pick_letters()
	_build()
	_fit()
	_show_letter()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare: Vector2 = KidUI.room(_root)
		_right_edge.position = Vector2(spare.x, -spare.y)


func _pick_letters() -> void:
	var ids := ListenManager.get_reached_letter_ids()
	if ids.is_empty():
		for letter_id in ListenManager.get_stage_info(1).get("letters", []):
			ids.append(str(letter_id))
	ids.shuffle()
	for i in mini(LETTERS_PER_LESSON, ids.size()):
		_letters.append(ListenManager.get_letter(ids[i]))


func _build() -> void:
	var ribbon := Kit.ribbon("আজ তুমি শিক্ষক", 760.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 12)
	_root.add_child(ribbon)
	_right_edge = Control.new()
	_right_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right_edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)

	_board = Control.new()
	_board.name = "Board"
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.position = BOARD.position
	_board.size = BOARD.size
	_board.pivot_offset = BOARD.size * 0.5
	_board.add_child(Kit.patch("panel", BOARD.size + Vector2(44, 44), Vector2(-22, -14)))
	_root.add_child(_board)
	_letter_label = KidUI.make_arabic_label("", 236, Color("12392B"))
	_letter_label.name = "Letter"
	_letter_label.position = Vector2(20, -10)
	_letter_label.size = Vector2(BOARD.size.x - 40.0, 370)
	_board.add_child(_letter_label)
	_name_label = Kit.label("", 46, Kit.GREEN)
	_name_label.name = "LetterName"
	_name_label.position = Vector2(20, 356)
	_name_label.size = Vector2(BOARD.size.x - 40.0, 76)
	_board.add_child(_name_label)
	_count_label = Kit.label("", 30, Color("8A5A10"))
	_count_label.name = "Count"
	_count_label.position = Vector2(24, 12)
	_count_label.size = Vector2(110, 44)
	_board.add_child(_count_label)

	_buttons = Control.new()
	_buttons.name = "Buttons"
	_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_buttons)
	# The name is for the grown-up, small and out of the child's middle.
	_buttons.add_child(Kit.patch("pill_cream", Vector2(980, 74), Vector2(310, 632)))
	_grown_up_label = Kit.label("", 30, Color("8A5A10"))
	_grown_up_label.name = "ForGrownUps"
	_grown_up_label.position = Vector2(330, 631)
	_grown_up_label.size = Vector2(940, 60)
	_buttons.add_child(_grown_up_label)
	var hear: Button = Kit.PillButton.new().setup("শুনে নিই", "blue", Vector2(360, 116), 46, "s_sound_white")
	hear.name = "Hear"
	hear.position = Vector2(170, 740)
	hear.pressed.connect(_on_hear)
	_buttons.add_child(hear)
	_right_button = Kit.PillButton.new().setup("ঠিক বলেছে!", "green", Vector2(460, 126), 52, "s_check")
	_right_button.name = "Right"
	_right_button.position = Vector2(570, 734)
	_right_button.pressed.connect(_on_right)
	_buttons.add_child(_right_button)
	var next: Button = Kit.PillButton.new().setup("পরেরটা", "cream", Vector2(360, 116), 46)
	next.name = "Next"
	next.position = Vector2(1070, 740)
	(next.get("word") as Label).add_theme_color_override("font_color", Kit.INK)
	(next.get("word") as Label).add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
	next.pressed.connect(_on_next)
	_buttons.add_child(next)


func _show_letter() -> void:
	if _index >= _letters.size():
		_show_thanks()
		return
	var letter: Dictionary = _letters[_index]
	_letter_label.text = str(letter.get("letter", ""))
	_name_label.text = ""
	_grown_up_label.text = Lang.f("বড়দের জন্য: এর নাম \"%s\"। শিশু নাম বললে \"ঠিক বলেছে\" চাপুন", str(letter.get("bangla", "")))
	_count_label.text = "%s / %s" % [KidUI.bn(_index + 1), KidUI.bn(_letters.size())]
	_right_button.disabled = false
	_right_button.modulate.a = 1.0
	_letter_label.pivot_offset = _letter_label.size * 0.5
	KidUI.pop_in(_letter_label, false)
	_room.call("play", "teach")


func _on_hear() -> void:
	if _index >= _letters.size():
		return
	var letter: Dictionary = _letters[_index]
	if not ListenManager.play_letter_sound(str(letter.get("id", "")), true):
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_name_label.text = str(letter.get("bangla", ""))
	_room.call("play", "listen")


func _on_right() -> void:
	if _index >= _letters.size() or _right_button.disabled:
		return
	AudioManager.play_coin_sound()
	_taught += 1
	_right_button.disabled = true
	_right_button.modulate.a = 0.55
	_name_label.text = Lang.f("%s শিখিয়ে দিলে!", HeroProfile.get_praise())
	_name_label.add_theme_font_size_override("font_size", int(minf(46.0, 46.0 * 500.0 / maxf(1.0, Kit.font().get_string_size(Lang.t(_name_label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x))))
	_room.call("play", "glad")
	var now := _index
	var tween := create_tween()
	tween.tween_interval(1.5)
	tween.tween_callback(func() -> void:
		if _index == now:   # (not when "পরেরটা" was pressed meanwhile)
			_index += 1
			_show_letter())


func _on_next() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.hush_letter()
	_index += 1
	_show_letter()


func _show_thanks() -> void:
	if _finished:
		return
	_finished = true
	Certificates.add_teacher_session(_taught)
	_board.visible = false
	_buttons.visible = false
	_room.call("play", "feast")
	var line := Lang.f("আজ তুমি বড়দের %sটা অক্ষর শেখালে, %s!", [KidUI.bn(_taught), HeroProfile.get_call_name()])
	if _taught == 0:
		line = "আজ অক্ষরগুলো একসাথে দেখলে। কাল আবার শিক্ষক হবে!"
	else:
		KidUI.add_confetti(_root, 90)
	_root.add_child(Kit.patch("panel", Vector2(1044, 206), Vector2(278, 544)))
	var label := Kit.label(line, 46)
	label.name = "Thanks"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_constant_override("line_spacing", -16)
	label.position = Vector2(330, 562)
	label.size = Vector2(940, 150)
	_root.add_child(label)
	var ok: Button = Kit.PillButton.new().setup("ঠিক আছে", "green", Vector2(340, 110), 48)
	ok.name = "Ok"
	ok.position = Vector2(630, 758)
	ok.pressed.connect(_close)
	_root.add_child(ok)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.hush_letter()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
