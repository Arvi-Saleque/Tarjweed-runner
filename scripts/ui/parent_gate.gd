extends Control
## ParentGate - "বড়দের জন্য": a small multiplication question that keeps
## young children out of grown-up pages. One right answer emits `passed`;
## a wrong answer or "বাতিল" emits `cancelled`. Either way the gate frees
## itself. The question is new every time.

signal passed
signal cancelled

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")

## What the grown-up is about to open, shown under the heading.
var subtitle: String = "বড়দের কোণা"

var _root: Control
var _answered: bool = false


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.04, 0.08, 0.05, 0.72))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()


func _build() -> void:
	var a := randi_range(6, 9)
	var b := randi_range(6, 9)
	var answer := a * b
	var choices: Array[int] = [answer]
	for offset: int in [a, -b, 10, -10, b + 1]:
		var wrong: int = answer + offset
		if wrong > 0 and not choices.has(wrong) and choices.size() < 3:
			choices.append(wrong)
	choices.shuffle()

	var panel := Panel.new()
	panel.position = Vector2(490, 210)
	panel.size = Vector2(620, 470)
	var style := KidUI.make_style(KidUI.COL_CREAM, Color("3F7FA8"), 6, 34)
	style.shadow_color = Color(0, 0, 0, 0.3)
	style.shadow_size = 18
	panel.add_theme_stylebox_override("panel", style)
	_root.add_child(panel)

	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", "grownups")
	icon.position = Vector2(30, 24)
	icon.size = Vector2(96, 96)
	panel.add_child(icon)

	var heading := KidUI.make_label("বড়দের জন্য", 38, KidUI.COL_DARK_GREEN)
	heading.position = Vector2(130, 26)
	heading.size = Vector2(360, 54)
	panel.add_child(heading)
	var sub := KidUI.make_label(subtitle, 24, KidUI.COL_SOFT)
	sub.position = Vector2(130, 78)
	sub.size = Vector2(360, 36)
	panel.add_child(sub)

	var close := KidUI.make_close_button()
	close.position = Vector2(530, 18)
	close.pressed.connect(_cancel)
	panel.add_child(close)

	var question := KidUI.make_label("%s × %s = কত?" % [KidUI.bn(a), KidUI.bn(b)], 50, KidUI.COL_DARK_GREEN)
	question.position = Vector2(0, 140)
	question.size = Vector2(620, 70)
	panel.add_child(question)
	for i in choices.size():
		var choice: int = choices[i]
		var btn := KidUI.make_button(KidUI.bn(choice), 40, Vector2(160, 96), Color("3F7FA8"))
		btn.position = Vector2(50 + 180 * i, 240)
		btn.pressed.connect(_on_choice.bind(choice == answer))
		panel.add_child(btn)
	var note := KidUI.make_label("ঠিক উত্তর দিলে বড়দের সব জিনিস খুলবে।", 22, KidUI.COL_SOFT)
	note.position = Vector2(0, 370)
	note.size = Vector2(620, 40)
	panel.add_child(note)
	KidUI.pop_in(panel)


func _on_choice(is_right: bool) -> void:
	if _answered:
		return
	_answered = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if is_right:
		passed.emit()
	else:
		cancelled.emit()
	queue_free()


func _cancel() -> void:
	if _answered:
		return
	_answered = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	cancelled.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_cancel()

