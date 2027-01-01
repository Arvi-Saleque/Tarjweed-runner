extends "res://scripts/ui/kit/popup.gd"
## ConfirmPopup - a grown-up is asked once more: green keeps things as they
## are, red does it.

signal agreed

var text: String = ""
var note: String = ""
var yes: String = "হ্যাঁ"
var no: String = "না, থাক"
## Asked of the child itself (leaving a level or a run): a picture on each button, for whoever cannot read yet: go on playing, or out of the door.
var leaving: bool = false


func _init(question: String = "", more: String = "", yes_text: String = "হ্যাঁ") -> void:
	box = Vector2(980, 540)
	name = "ConfirmPopup"
	text = question
	note = more
	yes = yes_text


func _fill() -> void:
	var ask := Kit.label(text, 58)
	ask.position = Vector2(60, 56)
	ask.size = Vector2(box.x - 120, 100)
	panel.add_child(ask)
	var more := Kit.label(note, 36, Color("4C6A5E"))
	more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	more.add_theme_constant_override("line_spacing", -14)
	more.position = Vector2(80, 156)
	more.size = Vector2(box.x - 160, 190)
	panel.add_child(more)
	var stay: Button = Kit.PillButton.new().setup(no, "green", Vector2(360, 116), 46, "s_play" if leaving else "")
	stay.name = "No"
	stay.position = Vector2(110, 368)
	stay.pressed.connect(close)
	panel.add_child(stay)
	var go: Button = Kit.PillButton.new().setup(yes, "red", Vector2(360, 116), 46, "s_leave" if leaving else "")
	go.name = "Yes"
	go.position = Vector2(510, 368)
	go.pressed.connect(func() -> void:
		if not _closing:
			agreed.emit()
			close())
	panel.add_child(go)
