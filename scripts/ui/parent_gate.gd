extends "res://scripts/ui/kit/popup.gd"
## ParentGate - "শুধু অভিভাবকদের জন্য": a small multiplication that keeps
## young children out of grown-up pages. The answer is typed on the page's
## own keys (nothing to guess from). Right: `passed`. Wrong: the page shakes
## softly and asks another one. ✕, a tap outside and Back: `cancelled`;
## nothing opens. Either way the gate frees itself.
## After three wrong answers it rests for half a minute, also when it is closed and
## opened again: trying keys at random leads nowhere.

signal passed
signal cancelled

## What the grown-up is about to open, shown under the question.
var subtitle: String = "অভিভাবক কর্নার"

const TRIES := 3
const REST := 30.0

## Wrong answers so far and when the rest ends. The engine keeps them: a script that comes and
## goes must not have static variables (Godot 4.6 then ends its clean-up at exit too early).
const COUNT := &"gate_wrong"
const REST_UNTIL := &"gate_rest_until"

var _answer: int = 0
var _typed: String = ""
var _question: Label
var _boxes: Array[Label] = []
var _note: Label


func _init() -> void:
	box = Vector2(860, 730)
	title = "শুধু অভিভাবকদের জন্য"
	closed.connect(func() -> void: cancelled.emit())


func _fill() -> void:
	panel.add_child(Kit.pic("i_lock", Vector2(92, 92), Vector2(92, -46)))
	_question = Kit.label("", 72)
	_question.name = "Question"
	_question.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_question.position = Vector2(60, 62)
	_question.size = Vector2(382, 110)
	panel.add_child(_question)
	for i in 2:
		var well := Kit.patch("well", Vector2(104, 112), Vector2(466.0 + 114.0 * float(i), 64))
		panel.add_child(well)
		var digit := Kit.label("", 70)
		digit.position = Vector2(466.0 + 114.0 * float(i), 60)
		digit.size = Vector2(104, 112)
		panel.add_child(digit)
		_boxes.append(digit)
	_note = Kit.label("উত্তরটা লিখুন", 34, Color("4C6A5E"))
	_note.position = Vector2(60, 178)
	_note.size = Vector2(box.x - 120, 52)
	panel.add_child(_note)
	for i in 10:
		var digit := (i + 1) % 10
		var key := _key("key", Vector2(132, 124), Vector2(70.0 + 147.0 * float(i % 5), 240.0 + 138.0 * float(i / 5)))
		key.name = "Key_%d" % digit
		var word := Kit.label(KidUI.bn(digit), 66, Color.WHITE, Color(0, 0, 0, 0.35))
		word.size = Vector2(132, 114)
		(key.get("face") as Control).add_child(word)
		key.pressed.connect(_type.bind(str(digit)))
	var back := _key("key_cream", Vector2(206, 116), Vector2(70, 530))
	back.name = "Erase"
	(back.get("face") as Control).add_child(Kit.pic("s_back", Vector2(92, 92), Vector2(57, 6)))
	back.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_typed = _typed.left(-1)
		_show())
	var sure: Button = Kit.PillButton.new().setup("নিশ্চিত করুন", "green", Vector2(498, 120), 52)
	sure.name = "Sure"
	sure.position = Vector2(292, 528)
	sure.pressed.connect(_check)
	panel.add_child(sure)
	var what := Kit.label(subtitle, 32, Color("8A5A10"))
	what.position = Vector2(60, 648)
	what.size = Vector2(box.x - 120, 50)
	panel.add_child(what)
	_ask()


func _key(art: String, key_size: Vector2, at: Vector2) -> Button:
	var key: Button = Kit.PressButton.new()
	key.size = key_size
	key.position = at
	key.set("depth", 5.0)
	var face := key.get("face") as Control
	face.add_child(Kit.patch(art, key_size + Vector2(20, 28), Vector2(-10, -5)))
	key.add_child(face)
	panel.add_child(key)
	return key


func _ask() -> void:
	var a := randi_range(6, 9)
	var b := randi_range(6, 9)
	_answer = a * b
	_question.text = "%s × %s =" % [KidUI.bn(a), KidUI.bn(b)]
	_typed = ""
	_show()


func _show() -> void:
	for i in 2:
		_boxes[i].text = KidUI.bn(int(_typed[i])) if i < _typed.length() else ""


func _type(digit: String) -> void:
	if resting():
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _typed.length() < 2:
		_typed += digit
		_note.text = "উত্তরটা লিখুন"
		_show()


func _check() -> void:
	if _closing or _typed.is_empty() or resting():
		return
	if int(_typed) == _answer:
		Engine.set_meta(COUNT, 0)
		_closing = true
		AudioManager.play_ui_sound(AudioManager.ui_click)
		passed.emit()
		queue_free()
		return
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_note.text = "মিলল না, আরেকবার দেখুন"
	var wrong := int(Engine.get_meta(COUNT, 0)) + 1
	Engine.set_meta(COUNT, wrong % TRIES)
	if wrong >= TRIES:
		Engine.set_meta(REST_UNTIL, _now() + REST)
	var x := panel.position.x
	var shake := create_tween()
	for step in [14.0, -12.0, 8.0, 0.0]:
		shake.tween_property(panel, "position:x", x + step, 0.06)
	_ask()


static func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0


static func resting() -> bool:
	return _now() < float(Engine.get_meta(REST_UNTIL, 0.0))


func _process(_delta: float) -> void:
	var left := float(Engine.get_meta(REST_UNTIL, 0.0)) - _now()
	if left > 0.0:
		_question.modulate.a = 0.35
		_note.text = Lang.f("একটু পরে আবার চেষ্টা করুন: %s", KidUI.bn(ceili(left)))
	elif _question.modulate.a < 1.0:
		_question.modulate.a = 1.0
		_note.text = "উত্তরটা লিখুন"


## A keyboard types too.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.unicode >= 48 and key.unicode <= 57:
		_type(char(key.unicode))
	elif key.keycode == KEY_BACKSPACE:
		_typed = _typed.left(-1)
		_show()
	elif key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		_check()
	else:
		return
	get_viewport().set_input_as_handled()
