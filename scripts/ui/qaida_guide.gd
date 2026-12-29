extends "res://scripts/ui/kit/popup.gd"
## QaidaGuide - "শিক্ষক গাইড" of আমার কায়দা: for the grown-up beside the child. What the book
## itself says about this lesson, how the page is used, how many of its recordings are in the
## game, and the mark "a teacher has heard the child read this", behind the grown-ups' gate.

## The mark was put or taken away.
signal marked

const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")

var lesson: int = 1
var _mark_note: Label
var _verify: Button


func _init() -> void:
	title = "শিক্ষক গাইড"
	box = Vector2(1080, 640)


## (Loaded here, not on top: the page opens this popup.)
func _page() -> GDScript:
	return load("res://scripts/learning/my_qaida.gd")


func _fill() -> void:
	var info := QaidaBook.lesson(lesson)
	_text(Lang.f("সবক %s · %s", [KidUI.bn(lesson), str(info.get("book", ""))]), 44, Rect2(60, 70, 960, 60)).name = "Lesson"
	var note := str(QaidaBook.BOOK_NOTES.get(lesson, ""))
	var y := 140.0
	if not note.is_empty():
		var said := _text(Lang.t("বইয়ের নির্দেশ: ") + Lang.t(note), 29, Rect2(60, y, 960, 170), Color("6B4E2E"))
		said.name = "BookNote"
		y += 176.0
	var ready := 0
	var all := 0
	for row: Dictionary in QaidaBook.rows_of(lesson):
		for cell: Dictionary in row["cells"]:
			all += 1
			ready += 1 if bool(cell.get("ready", false)) else 0
	var lines: Array[String] = ["একটা ঘর ছুঁলে সেটাই শোনা যায়, ডানের গোল বোতামে পুরো সারি।",
		"প্রতিটা ১, ৩ বা ৭ বার শোনানো যায়। শিশু সাথে সাথে পড়বে।",
		Lang.f("রেকর্ডিং আছে: %sটি ঘরের মধ্যে %sটির।", [KidUI.bn(all), KidUI.bn(ready)])]
	for one in lines:
		_text(one, 31, Rect2(60, y, 960, 48))
		y += 50.0
	_mark_note = _text("", 31, Rect2(60, 548, 560, 60), Color("007A4C"))
	_mark_note.name = "MarkNote"
	_show_mark()


func _text(text: String, size: int, area: Rect2, color: Color = Kit.INK) -> Label:
	var node := Kit.label(text, size, color)
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	node.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_constant_override("line_spacing", -int(size * 0.35))
	node.position = area.position
	node.size = area.size
	panel.add_child(node)
	return node


func _show_mark() -> void:
	var on: bool = _page().is_verified(lesson)
	_mark_note.text = "শিক্ষক এই সবক শুনেছেন" if on else "শিশুর পড়া শুনে এখানে জানান"
	if _verify:
		_verify.free()
	_verify = Kit.PillButton.new().setup("যাচাই তুলে নিন" if on else "শিক্ষক যাচাই", "red" if on else "green", Vector2(360, 92), 38)
	_verify.name = "Verify"
	_verify.position = Vector2(box.x - 420.0, 524)
	_verify.pressed.connect(_ask)
	panel.add_child(_verify)


func _ask() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "শিক্ষক যাচাই")
	gate.connect("passed", func() -> void:
		_page().mark_verified(lesson, not _page().is_verified(lesson))
		_show_mark()
		marked.emit())
	add_child(gate)
