extends Control
## LevelIntro - "নতুন অক্ষর", the page that opens a level the first time it is played, before the maktab of
## the village (StoryStage), with Doel.
##
## Stages 1-4: the new letters of the level on large cards from right to left (LessonCard, as in the
## lessons), one after another; each is written, says its sound and glows. Stage 6 (letter forms): a
## few example letters, each in its four shapes (alone, start, middle, end, from right to left), with
## the shape this level asks for marked in gold.
## Touching a card says it again. "চলো খেলি" closes the page; the game waits underneath (the tree is
## paused, and it is not drawn) until then.

signal finished

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const LessonSound = preload("res://scripts/ui/lesson_sound.gd")
const FORM_KEYS: Array[String] = ["isolated", "initial", "medial", "final"]
const FORM_LABELS: Array[String] = ["একা", "শুরুতে", "মাঝে", "শেষে"]
const STEP_SECONDS: float = 1.7

var intro: Dictionary = {}

var _root: Control
var _picture: Control
var _tiles: Array[Dictionary] = []   # {"id", "control", "glow" (forms only)}
var _play_button: Button
var _sequence_tween: Tween
var _done: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	KidUI.hide_world(self)
	_picture = StoryStage.new().setup("new_letters")
	_picture.set("low_part", 0.04)
	add_child(_picture)
	_root = KidUI.make_screen(self, Color(1.0, 0.98, 0.88, 0.10))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)
	# Let the page appear, then say each letter once.
	_sequence_tween = create_tween()
	_sequence_tween.tween_interval(0.7)
	for i in _tiles.size():
		_sequence_tween.tween_callback(_say_tile.bind(i))
		_sequence_tween.tween_interval(STEP_SECONDS)
	_sequence_tween.tween_callback(_calm)
	_sequence_tween.tween_callback(func() -> void: KidUI.breathe(_play_button, 0.05, 1.0))
	LessonSound.offer(_root, Vector2(1290, 150), func() -> void: _say_tile(0))


func _build() -> void:
	var ribbon := Kit.ribbon(str(intro.get("title", "")), 700.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 6)
	_root.add_child(ribbon)
	var subtitle := str(intro.get("subtitle", ""))
	if not subtitle.is_empty():
		var wide := minf(1300.0, Kit.font().get_string_size(Lang.t(subtitle), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 90.0)
		_root.add_child(Kit.patch("pill_cream", Vector2(wide, 72), Vector2(800.0 - wide * 0.5, 130)))
		var words := Kit.label(subtitle, 32, Color("8A5A10"))
		words.name = "Subtitle"
		words.position = Vector2(150, 129)
		words.size = Vector2(1300, 58)
		_root.add_child(words)
	var items: Array = intro.get("items", [])
	if bool(intro.get("forms", false)):
		var tall := minf(176.0, 500.0 / float(maxi(items.size(), 1)) - 14.0)
		for i in items.size():
			var row := _make_forms_row(items[i], Vector2(1120, tall))
			row.position = Vector2(240, 456.0 - (tall + 14.0) * float(items.size()) * 0.5 + (tall + 14.0) * float(i))
			_root.add_child(row)
	else:
		var box := Vector2(320, 420) if items.size() <= 3 else Vector2(minf(300.0, 1300.0 / float(items.size()) - 24.0), 380)
		var gap := 40.0 if items.size() <= 3 else 24.0
		var wide := box.x * float(items.size()) + gap * float(items.size() - 1)
		for i in items.size():
			var card: Button = LessonCard.new().setup(str((items[i] as Dictionary).get("id", "")), box)
			# Arabic order: the first letter on the right.
			card.position = Vector2(800.0 + wide * 0.5 - box.x * float(i + 1) - gap * float(i), 232)
			card.connect("asked", _on_tile_pressed.bind(i))
			_root.add_child(card)
			_tiles.append({"id": str((items[i] as Dictionary).get("id", "")), "control": card})
	_play_button = Kit.PillButton.new().setup("চলো খেলি", "green", Vector2(480, 136), 66, "s_play")
	_play_button.name = "Go"
	_play_button.position = Vector2(560, 722)
	_play_button.pivot_offset = _play_button.size * 0.5
	_play_button.pressed.connect(_close)
	_root.add_child(_play_button)


## One example letter in its four shapes (stage 6). The shape this level asks for is golden.
func _make_forms_row(item: Dictionary, box: Vector2) -> Control:
	var tile: Button = Kit.PressButton.new()
	tile.name = "Forms_%s" % str(item.get("id", ""))
	tile.size = box
	tile.pivot_offset = box * 0.5
	var face := tile.get("face") as Control
	tile.add_child(face)
	face.add_child(Kit.patch("card", box + Vector2(28, 28), Vector2(-14, -10)))
	var glow := Kit.rim(Rect2(Vector2(4, 2), box - Vector2(8, 12)), 34.0, Color("FFC22E"), 4.0)
	glow.modulate.a = 0.0
	face.add_child(glow)
	var name_label := Kit.label(str(item.get("bangla", "")), 40)
	name_label.name = "Name"
	name_label.position = Vector2(box.x - 210.0, 0)
	name_label.size = Vector2(190, box.y - 8.0)
	face.add_child(name_label)
	var forms: Array = item.get("forms", [])
	var focus: String = str(item.get("focus_form", ""))
	var wide := (box.x - 250.0) / 4.0
	for i in mini(forms.size(), FORM_KEYS.size()):
		var is_focus: bool = FORM_KEYS[i] == focus
		# Right to left, as a word is read: alone, start, middle, end.
		var at := Vector2(box.x - 220.0 - wide * float(i + 1), 8)
		if is_focus:
			var gold := Panel.new()
			gold.name = "Focus"
			gold.mouse_filter = Control.MOUSE_FILTER_IGNORE
			gold.position = at + Vector2(6, 2)
			gold.size = Vector2(wide - 12.0, box.y - 26.0)
			gold.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFF0BE"), Color("E3A41E"), 4, 22))
			face.add_child(gold)
		var letter := KidUI.make_arabic_label(str(forms[i]), int(box.y * 0.46), Color("12392B"))
		letter.name = "Form_%s" % FORM_KEYS[i]
		letter.position = at + Vector2(0, -box.y * 0.10)
		letter.size = Vector2(wide, box.y * 0.92)
		face.add_child(letter)
		var under := Kit.label(FORM_LABELS[i], 26, Color("7A4A12") if is_focus else Color("6E6148"))
		under.position = at + Vector2(0, box.y - 62.0)
		under.size = Vector2(wide, 40)
		face.add_child(under)
	var index := _tiles.size()
	tile.pressed.connect(_on_tile_pressed.bind(index))
	_tiles.append({"id": str(item.get("id", "")), "control": tile, "glow": glow})
	return tile


func _calm() -> void:
	for one in _tiles:
		if one.has("glow"):
			(one["glow"] as Control).modulate.a = 0.0
		else:
			(one["control"] as Control).call("calm_down")


func _say_tile(index: int) -> void:
	if _done or index < 0 or index >= _tiles.size():
		return
	_calm()
	var one := _tiles[index]
	ListenManager.play_letter_sound(str(one.get("id", "")))
	var control: Control = one["control"]
	if one.has("glow"):
		(one["glow"] as Control).modulate.a = 1.0
		var tween := create_tween()
		tween.tween_property(control, "scale", Vector2.ONE * 1.03, 0.15)
		tween.tween_property(control, "scale", Vector2.ONE, 0.2)
	else:
		control.call("light_up")
	_picture.call("cheer")


func _on_tile_pressed(index: int) -> void:
	# (The child chooses now: the cards do not go on by themselves over it.)
	if _sequence_tween and _sequence_tween.is_valid():
		_sequence_tween.kill()
	_say_tile(index)


func _close() -> void:
	if _done:
		return
	_done = true
	if _sequence_tween and _sequence_tween.is_valid():
		_sequence_tween.kill()
	ListenManager.hush_letter()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	finished.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_close()
