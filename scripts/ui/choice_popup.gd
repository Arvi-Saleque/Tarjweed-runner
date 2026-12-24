extends "res://scripts/ui/kit/popup.gd"
## ChoicePopup - a page of one to three questions with a few answers each
## (how fast the run is, how long a child plays, age and Arabic level). What
## is tapped counts at once. Each group is a dictionary:
##   "title", "ids", "names", "notes" (id -> one line, may be left out),
##   "chosen" and "set" (a Callable that gets the id).

var groups: Array = []
var intro: String = ""


func _init(page_title: String = "", page_groups: Array = [], page_intro: String = "") -> void:
	title = page_title
	groups = page_groups
	intro = page_intro
	box = Vector2(1120, 170.0 + 236.0 * float(groups.size()) + (70.0 if not intro.is_empty() else 0.0) + 84.0)


func _fill() -> void:
	var y := 74.0
	if not intro.is_empty():
		var top := Kit.label(intro, 32, Color("4C6A5E"))
		top.position = Vector2(50, y - 6)
		top.size = Vector2(box.x - 100, 60)
		panel.add_child(top)
		y += 64.0
	for group: Dictionary in groups:
		var head := Kit.label(str(group["title"]), 42)
		head.position = Vector2(50, y)
		head.size = Vector2(box.x - 100, 62)
		panel.add_child(head)
		var note := Kit.label("", 30, Color("8A5A10"))
		note.position = Vector2(50, y + 160)
		note.size = Vector2(box.x - 100, 50)
		var notes: Dictionary = group.get("notes", {})
		note.text = str(notes.get(group["chosen"], ""))
		var keys: Control = Kit.Segments.new().setup(box.x - 120, group["ids"], group["names"], str(group["chosen"]), 92.0, 40)
		keys.position = Vector2(60, y + 64)
		keys.connect("picked", func(id: String) -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			note.text = str(notes.get(id, ""))
			(group["set"] as Callable).call(id)
			SaveManager.save_now())
		panel.add_child(keys)
		panel.add_child(note)
		y += 236.0
	var done: Button = Kit.PillButton.new().setup("ঠিক আছে", "green", Vector2(340, 104), 44, "s_check")
	done.name = "Done"
	done.position = Vector2((box.x - 340.0) * 0.5, box.y - 142.0)
	done.pressed.connect(close)
	panel.add_child(done)
