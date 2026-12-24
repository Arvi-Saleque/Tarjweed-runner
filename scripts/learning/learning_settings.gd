extends Control
## LearningSettings - "শেখার ধরন" in বড়দের কোণা: how much help the LEARNING
## gives, apart from the ride's speed (খেলার গতি). Two rows of chips:
## the child's age (answers to pick from, when Doel offers help, how fast
## letters are called) and how much Arabic the child knows already.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")

const AGE_NOTES := {
	"4-5": "দুটো থেকে বাছাই, দোয়েল তাড়াতাড়ি সাহায্য করে, হরফ দুবার বলে, রান একটু ধীরে",
	"6-7": "তিনটে থেকে বাছাই, পরে চারটে; দোয়েল একটু অপেক্ষা করে সাহায্য করে",
	"8-10": "চারটে থেকে বাছাই, সাহায্য আসে দেরিতে, যাচাইয়ে প্রশ্ন একটু বেশি",
}
const LEVEL_NOTES := {
	"new": "প্রতিটা নতুন হরফের পুরো পরিচয়",
	"some": "পরিচয় ছোট, তাড়াতাড়ি খেলায় যায়",
	"reads": "বাছাইয়ে একটা উত্তর বেশি",
}

var _root: Control
var _age_chips: Dictionary = {}
var _level_chips: Dictionary = {}
var _age_note: Label
var _level_note: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root = KidUI.make_screen(self, Color(0.04, 0.09, 0.14, 0.88))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	var board := Panel.new()
	board.position = Vector2(170, 130)
	board.size = Vector2(1260, 640)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_theme_stylebox_override("panel", KidUI.make_style(Color("E9F2FA"), Color("2F5F8F"), 8, 36, 0))
	_root.add_child(board)
	var ribbon := KidUI.make_ribbon("শেখার ধরন", 560, KidUI.COL_GROWN_UP, 44)
	ribbon.position = Vector2(520, 60)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(80.0)
	close.position = Vector2(1360, 100)
	close.pressed.connect(_close)
	_root.add_child(close)
	var intro := KidUI.make_label("এটা শেখার সাহায্য ঠিক করে। রাইডের গতি আলাদা, \"খেলার গতি\" থেকে।", 24, Color("40566B"))
	intro.position = Vector2(200, 200)
	intro.size = Vector2(1200, 40)
	_root.add_child(intro)
	_age_note = _row("শিশুর বয়স", AgePreset.AGES, AgePreset.AGE_NAMES, 270, _age_chips, _on_age)
	_level_note = _row("আরবি কতটা জানে", AgePreset.LEVELS, AgePreset.LEVEL_NAMES, 500, _level_chips, _on_level)
	_refresh()
	KidUI.open_screen(self, _root)


func _row(title: String, ids: Array[String], names: Dictionary, y: float, store: Dictionary, handler: Callable) -> Label:
	var label := KidUI.make_label(title, 32, Color("1F3F60"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.position = Vector2(230, y)
	label.size = Vector2(400, 50)
	_root.add_child(label)
	for i in ids.size():
		var chip := KidUI.make_button(str(names[ids[i]]), 30, Vector2(280, 84), KidUI.COL_GROWN_UP)
		KidUI.apply_candy_style(chip, KidUI.COL_GROWN_UP, 40)
		chip.name = "Chip_%s" % ids[i]
		chip.position = Vector2(230.0 + 300.0 * float(i), y + 56)
		chip.pressed.connect(handler.bind(ids[i]))
		_root.add_child(chip)
		store[ids[i]] = chip
	var note := KidUI.make_label("", 22, Color("40566B"))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	note.position = Vector2(230, y + 150)
	note.size = Vector2(1150, 36)
	_root.add_child(note)
	return note


func _on_age(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AgePreset.set_age(id)
	_refresh()


func _on_level(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AgePreset.set_level(id)
	_refresh()


func _refresh() -> void:
	for id in _age_chips:
		var on: bool = id == AgePreset.get_age()
		(_age_chips[id] as Button).text = ("✓ " if on else "") + str(AgePreset.AGE_NAMES[id])
		(_age_chips[id] as Button).modulate = Color.WHITE if on else Color(1, 1, 1, 0.65)
	for id in _level_chips:
		var on: bool = id == AgePreset.get_level()
		(_level_chips[id] as Button).text = ("✓ " if on else "") + str(AgePreset.LEVEL_NAMES[id])
		(_level_chips[id] as Button).modulate = Color.WHITE if on else Color(1, 1, 1, 0.65)
	_age_note.text = str(AGE_NOTES.get(AgePreset.get_age(), ""))
	_level_note.text = str(LEVEL_NOTES.get(AgePreset.get_level(), ""))


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


## The phone's Back (see SceneManager).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
