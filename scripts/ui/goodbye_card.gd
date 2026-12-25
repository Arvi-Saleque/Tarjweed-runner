extends Control
## GoodbyeCard - "আজকের মতো বিদায়", the calm goodbye after today's play time (PlayTime).
##
## Shown at a level end, never in the middle of a level. By day Doel waves to the child in the yard at
## evening light; at night (PlayTime.is_night) she sleeps in her nest under the moon, with fireflies
## over the pond. "আজ অনেক শিখলে, <name>! কাল আবার দেখা হবে।" No sad faces, no countdown, nothing about
## streaks. "ঠিক আছে" goes back to the menu; a small button for grown-ups gives five more minutes
## (behind their sum) and goes on as usual.

signal closed(more_time: bool)

const PlayTime = preload("res://scripts/story/play_time.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")

var night: bool = PlayTime.is_night()
var _root: Control
var _done: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	KidUI.hide_world(self)
	var picture: Control = StoryStage.new().setup("night_sleep" if night else "doel_yawn")
	picture.name = "Place"
	picture.set("low_part", 0.06)
	add_child(picture)
	if night:
		var flies := Fireflies.new()
		flies.name = "Fireflies"
		flies.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		flies.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(flies)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)
	# Doel says goodbye after the page has opened.
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		if is_inside_tree():
			VoiceLines.play("goodbye"))


func _build() -> void:
	var ribbon := Kit.ribbon("আজকের মতো বিদায়", 760.0, 58)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 6)
	_root.add_child(ribbon)
	var words := Rect2(260, 560, 1080, 172)
	_root.add_child(Kit.patch("panel", words.size + Vector2(44, 44), words.position - Vector2(22, 14)))
	var line := Kit.label("আজ অনেক শিখলে, %s! কাল আবার দেখা হবে।" % HeroProfile.get_call_name(), 46)
	line.name = "Line"
	line.position = words.position + Vector2(24, 12)
	line.size = Vector2(words.size.x - 48.0, 84)
	var wide := Kit.font().get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	line.add_theme_font_size_override("font_size", int(minf(46.0, 46.0 * line.size.x / maxf(wide, 1.0))))
	_root.add_child(line)
	var sub := Kit.label("দোয়েল এখন ঘুমাতে যাচ্ছে। তুমিও একটু বিশ্রাম নাও।" if night else "দোয়েল হাই তুলছে, এবার একটু বিশ্রাম। বাইরে খেলো, খাতায় লেখো!", 32, Color("8A5A10"))
	sub.name = "Sub"
	sub.position = words.position + Vector2(24, 92)
	sub.size = Vector2(words.size.x - 48.0, 60)
	_root.add_child(sub)
	var ok: Button = Kit.PillButton.new().setup("ঠিক আছে", "green", Vector2(420, 122), 58)
	ok.name = "Ok"
	ok.position = Vector2(590, 758)
	ok.pivot_offset = ok.size * 0.5
	ok.pressed.connect(_close.bind(false))
	_root.add_child(ok)
	var more: Button = Kit.PressButton.new()
	more.name = "More"
	more.size = Vector2(400, 74)
	more.position = Vector2(1140, 800)
	var face := more.get("face") as Control
	more.add_child(face)
	face.add_child(Kit.patch("pill_cream", more.size + Vector2(12, 12), Vector2(-6, -4)))
	var text := Kit.label("বড়দের জন্য: আরও ৫ মিনিট", 28, Color("8A5A10"))
	text.size = more.size - Vector2(0, 8)
	face.add_child(text)
	more.pressed.connect(_on_more)
	_root.add_child(more)


## The grown-ups' sum keeps the extra time for grown-ups.
func _on_more() -> void:
	if has_node("Gate"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "আরও ৫ মিনিট")
	gate.connect("passed", func() -> void:
		PlayTime.give_more(5)
		_close(true))
	add_child(gate)


func _close(more_time: bool) -> void:
	if _done:
		return
	_done = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
	closed.emit(more_time)
	queue_free()


## The phone's Back is the same as "ঠিক আছে".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not has_node("Gate"):
		get_viewport().set_input_as_handled()
		_close(false)


## A few slow lights over the pond.
class Fireflies extends Control:
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		for k in 16:
			var s := float(k) * 1.618
			var p := Vector2(fposmod(0.23 * s + 0.03 * sin(t * 0.25 + s), 1.0) * size.x, (0.42 + 0.40 * fposmod(0.37 * s, 1.0) + 0.02 * sin(t * 0.6 + s * 2.0)) * size.y)
			var a := 0.45 + 0.45 * sin(t * 1.4 + s * 3.0)
			draw_circle(p, size.y * 0.014, Color(1.0, 0.92, 0.42, a * 0.28), true, -1.0, true)
			draw_circle(p, size.y * 0.0042, Color(1.0, 0.98, 0.72, a), true, -1.0, true)
