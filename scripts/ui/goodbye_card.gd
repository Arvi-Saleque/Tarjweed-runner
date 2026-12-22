extends Control
## GoodbyeCard - the calm goodbye after today's play time (PlayTime).
##
## Shown at a level end, never in the middle of a level. The doel yawns
## (sleeps, at night) and says "আজ অনেক শিখলে, <name>! কাল আবার দেখা হবে।"
## No sad faces, no countdown. "ঠিক আছে" goes back to the menu; a small
## grown-ups' button gives five more minutes and continues as usual.

signal closed(more_time: bool)

const PlayTime = preload("res://scripts/story/play_time.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")

var _root: Control
var _canvas: Control
var _time: float = 0.0
var _done: bool = false


class SceneCanvas extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var kind: String = "doel_yawn"
	var time: float = 0.0

	func _draw() -> void:
		Art.draw_scene(self, kind, Rect2(Vector2.ZERO, size), time)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = KidUI.make_screen(self, Color(0.03, 0.05, 0.10, 0.82))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_build()
	# Doel greets after the screen has opened.
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		if is_inside_tree():
			VoiceLines.play("goodbye"))


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(250, 40)
	panel.size = Vector2(1100, 820)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	_canvas = SceneCanvas.new()
	_canvas.position = Vector2(290, 80)
	_canvas.size = Vector2(1020, 440)
	_canvas.clip_contents = true
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canvas.set("kind", "night_sleep" if PlayTime.is_night() else "doel_yawn")
	_root.add_child(_canvas)

	var line := KidUI.make_label("আজ অনেক শিখলে, %s! কাল আবার দেখা হবে।" % HeroProfile.get_call_name(), 38, KidUI.COL_DARK_GREEN)
	line.position = Vector2(290, 540)
	line.size = Vector2(1020, 64)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(line)

	var sub_text := "দোয়েল এখন ঘুমাতে যাচ্ছে। তুমিও একটু বিশ্রাম নাও।" if PlayTime.is_night() \
			else "দোয়েল হাই তুলছে, এবার একটু বিশ্রাম। বাইরে খেলো, খাতায় লেখো!"
	var sub := KidUI.make_label(sub_text, 26, KidUI.COL_SOFT)
	sub.position = Vector2(290, 606)
	sub.size = Vector2(1020, 50)
	_root.add_child(sub)

	var ok := KidUI.make_button("ঠিক আছে", 38, Vector2(320, 96))
	ok.position = Vector2(640, 680)
	ok.pressed.connect(_close.bind(false))
	_root.add_child(ok)

	var more := KidUI.make_button("বড়দের জন্য: আরও ৫ মিনিট", 20, Vector2(300, 56), Color("7C7C72"))
	more.position = Vector2(1020, 790)
	more.pressed.connect(_on_more)
	_root.add_child(more)

	KidUI.pop_in(_canvas)


func _process(delta: float) -> void:
	_time += delta
	if _canvas:
		_canvas.set("time", _time)
		_canvas.queue_redraw()


## A small multiplication question keeps the extra time for grown-ups.
func _on_more() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _root.has_node("Gate"):
		return
	var a := randi_range(3, 9)
	var b := randi_range(3, 9)
	var answer := a * b
	var gate := Panel.new()
	gate.name = "Gate"
	gate.position = Vector2(500, 300)
	gate.size = Vector2(600, 300)
	gate.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, KidUI.COL_DARK_GREEN, 5, 28))
	_root.add_child(gate)
	var question := KidUI.make_label("বড়দের জন্য: %s × %s = ?" % [KidUI.bn(a), KidUI.bn(b)], 34, KidUI.COL_DARK_GREEN)
	question.position = Vector2(0, 30)
	question.size = Vector2(600, 60)
	gate.add_child(question)
	var options: Array[int] = [answer, answer + a, maxi(1, answer - b)]
	options.shuffle()
	for i in options.size():
		var button := KidUI.make_button(KidUI.bn(options[i]), 32, Vector2(150, 90))
		button.position = Vector2(55 + 170 * i, 120)
		button.pressed.connect(_on_gate_answer.bind(options[i] == answer))
		gate.add_child(button)
	var cancel := KidUI.make_button("থাক", 22, Vector2(140, 50), Color("7C7C72"))
	cancel.position = Vector2(230, 232)
	cancel.pressed.connect(gate.queue_free)
	gate.add_child(cancel)


func _on_gate_answer(is_right: bool) -> void:
	var gate := _root.get_node_or_null("Gate")
	if gate:
		gate.queue_free()
	if is_right:
		PlayTime.give_more(5)
		_close(true)


func _close(more_time: bool) -> void:
	if _done:
		return
	_done = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit(more_time)
	queue_free()
