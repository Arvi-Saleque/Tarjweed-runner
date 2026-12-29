extends Control
## GoodbyeCard - "আজকের মতো বিদায়", the calm goodbye after today's play time (PlayTime).
##
## It comes between two parts of a level, at the end of a run or on Home, never in the middle of something. By day Doel waves to the child in the yard at evening light; at night (PlayTime.is_night) she
## sleeps in her nest under the moon, with fireflies over the pond. A kind word, what was really done today (only what is written down, nothing when there is nothing), and "আজকের মতো শেষ". No sad faces,
## no countdown, nothing about streaks. Two small doors for grown-ups, each behind their sum: more time for today (5, 10 or 15 minutes), and their own corner.

signal closed(more_time: bool)
## A grown-up wants the corner for grown-ups (only where somebody listens: Home).
signal corner_requested

const PlayTime = preload("res://scripts/story/play_time.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const StoryStage = preload("res://scripts/story/story_stage.gd")
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const ChoicePopup = preload("res://scripts/ui/choice_popup.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")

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
			VoiceLines.play("time_rest" if VoiceLines.has_audio("time_rest") else "goodbye"))


func _build() -> void:
	var ribbon := Kit.ribbon("আজকের মতো বিদায়", 760.0, 58)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 6)
	_root.add_child(ribbon)
	var words := Rect2(260, 500, 1080, 226)
	_root.add_child(Kit.patch("panel", words.size + Vector2(44, 44), words.position - Vector2(22, 14)))
	var line := Kit.label(Lang.f("আজ তুমি অনেক সুন্দর চেষ্টা করেছ, %s!", HeroProfile.get_call_name()), 46)
	line.name = "Line"
	line.position = words.position + Vector2(24, 6)
	line.size = Vector2(words.size.x - 48.0, 78)
	var wide := Kit.font().get_string_size(Lang.t(line.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x
	line.add_theme_font_size_override("font_size", int(minf(46.0, 46.0 * line.size.x / maxf(wide, 1.0))))
	_root.add_child(line)
	var sub := Kit.label("দোয়েল এখন ঘুমাতে যাচ্ছে। আবার দেখা হবে, ইনশাআল্লাহ।" if night else "আবার দেখা হবে, ইনশাআল্লাহ। এবার একটু বিশ্রাম নাও, বাইরে খেলো!", 32, Color("8A5A10"))
	sub.name = "Sub"
	sub.position = words.position + Vector2(24, 80)
	sub.size = Vector2(words.size.x - 48.0, 56)
	_root.add_child(sub)
	var done := today()
	for i in done.size():
		var x := words.get_center().x + (float(i) - (done.size() - 1) * 0.5) * 340.0
		_root.add_child(Kit.patch("pill_cream", Vector2(330, 80), Vector2(x - 165.0, words.position.y + 142.0)))
		_root.add_child(Kit.pic(str(done[i][0]), Vector2(50, 50), Vector2(x - 146.0, words.position.y + 153.0)))
		var fact := Kit.label(str(done[i][1]), 28)
		fact.name = "Fact_%d" % i
		fact.position = Vector2(x - 92.0, words.position.y + 150.0)
		fact.size = Vector2(244, 56)
		_root.add_child(fact)
	var ok: Button = Kit.PillButton.new().setup("আজকের মতো শেষ", "green", Vector2(480, 122), 52)
	ok.name = "Ok"
	ok.position = Vector2(560, 758)
	ok.pivot_offset = ok.size * 0.5
	ok.pressed.connect(_close.bind(false))
	_root.add_child(ok)
	_small("More", "বড়দের জন্য: বাড়তি সময়", Vector2(1120, 792), _on_more)
	if not corner_requested.get_connections().is_empty():
		_small("Corner", "বড়দের জন্য: অভিভাবক কর্নার", Vector2(60, 792), _on_corner)


## What was really done today, at most three: [picture, words]. Nothing is made up: what is nought is not said.
static func today() -> Array:
	PlayLog.flush()
	var day := Mastery.today()
	var row := PlayLog.day(day)
	var out: Array = []
	var new_ := Mastery.met_on(day)
	if new_ > 0:
		out.append(["i_book", Lang.f("নতুন বন্ধু %sটা", KidUI.bn(new_))])
	if int(row["right"]) > 0:
		out.append(["star", Lang.f("নিজে পেরেছ %sটা", KidUI.bn(int(row["right"])))])
	if int(row["back"]) > 0:
		out.append(["i_book2", Lang.f("ঝালাই হলো %sটা", KidUI.bn(int(row["back"])))])
	return out


## A small door for grown-ups.
func _small(called: String, says: String, at: Vector2, then: Callable) -> void:
	var door: Button = Kit.PressButton.new()
	door.name = called
	door.size = Vector2(420, 78)
	door.position = at
	var face := door.get("face") as Control
	door.add_child(face)
	face.add_child(Kit.patch("pill_cream", door.size + Vector2(12, 12), Vector2(-6, -4)))
	var text := Kit.label(says, 27, Color("8A5A10"))
	text.size = door.size - Vector2(0, 8)
	face.add_child(text)
	door.pressed.connect(then)
	_root.add_child(door)


func _on_corner() -> void:
	_gate("অভিভাবক কর্নার", func() -> void:
		_done = true
		corner_requested.emit()
		queue_free())


## The grown-ups' sum keeps the extra time for grown-ups. Then: how much, for today.
func _on_more() -> void:
	_gate("আজকের জন্য বাড়তি সময়", func() -> void:
		var ids: Array = PlayTime.MORE.map(func(m: int) -> String: return str(m))
		var chosen := [ids[0], false]             # (how much, and whether "ঠিক আছে" was touched: the red cross gives nothing)
		var page: Control = ChoicePopup.new("আজকের জন্য বাড়তি সময়", [{"title": "আর কতক্ষণ খেলবে?", "ids": ids, "names": PlayTime.MORE.map(func(m: int) -> String: return PlayTime.get_option_label(m)),
			"chosen": ids[0], "set": func(id: String) -> void: chosen[0] = id}], "এটা শুধু আজকের জন্য। কাল আবার আগের মতো।")
		page.name = "MoreTime"
		page.connect("closed", func() -> void:
			if chosen[1]:
				PlayTime.give_more(int(chosen[0]))
				_close(true))
		add_child(page)
		(page.find_child("Done", true, false) as Button).button_down.connect(func() -> void: chosen[1] = true))


func _gate(about: String, then: Callable) -> void:
	if has_node("Gate"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.set("subtitle", about)
	gate.connect("passed", then)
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
	if event.is_action_pressed("ui_cancel") and not has_node("Gate") and not has_node("MoreTime"):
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
