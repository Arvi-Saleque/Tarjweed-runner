extends "res://scripts/ui/kit/popup.gd"
## HelpPopup - "কীভাবে খেলবে?": three small scenes with Doel and the child's
## own hero, almost no words: listen first, pick the right letter, win stars
## and go on. Doel says a line she already has on every page. The last page
## can also show the child round the village (the old home tour).

signal tour_wanted

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const SCENE := Vector2(1010, 400)
const FLOOR := 372.0
## Text, Doel's line, hero's clips, Doel's clips, Doel's x, hero's x.
const PAGES: Array = [
	["আগে শোনো", "intro_mq_tap", ["Think", "Idle"], ["Talk", "Idle"], 214.0, 812.0],
	["সঠিক অক্ষর বেছে নাও", "tut_run_how", ["Point", "Idle"], ["Talk", "Idle"], 928.0, 128.0],
	["তারা জিতে এগিয়ে যাও", "tut_home_stars", ["Victory", "Clap", "Happy"], ["Celebrate", "Happy", "Talk"], 862.0, 176.0],
]

## In a run there is no village to be shown round in.
var with_tour: bool = true
var page: int = 0
var _stage: Control
var _view: Control
var _hero: Node3D
var _doel: Node3D
var _props: Control
var _word: Label
var _dots: Array[TextureRect] = []
var _next: Button
var _done: Button
var _tour: Button


func _init() -> void:
	box = Vector2(1110, 700)
	title = "কীভাবে খেলবে?"
	name = "HelpPopup"
	closed.connect(VoiceLines.stop)


func _fill() -> void:
	# A strip of village grass, the things of the page, then the two friends.
	_props = Control.new()
	_props.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_props.position = Vector2(50, 60)
	panel.add_child(_props)
	_view = Kit.Portrait.new().setup(SCENE, false, true)
	_view.position = Vector2(50, 60)
	panel.add_child(_view)
	_stage = _view.get("stage")
	var cam: Camera3D = _stage.get("camera")
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.0
	cam.position = Vector3(0, 0, 6)
	cam.rotation = Vector3.ZERO
	_hero = _stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], 0.92)
	_doel = _stage.call("add_doel", Vector3.ZERO, 2.35, 0.0)

	var plate := Kit.patch("pill_cream", Vector2(760, 104), Vector2((box.x - 760.0) * 0.5, 458))
	panel.add_child(plate)
	_word = Kit.label("", 54)
	_word.position = Vector2((box.x - 760.0) * 0.5, 456)
	_word.size = Vector2(760, 92)
	panel.add_child(_word)
	for i in PAGES.size():
		var dot := Kit.pic("dot_off", Vector2(44, 44), Vector2(box.x * 0.5 - 82.0 + 56.0 * float(i), 596))
		panel.add_child(dot)
		_dots.append(dot)
	_next = Kit.PillButton.new().setup("পরের ধাপ", "green", Vector2(330, 104), 44, "s_arrow", true)
	_next.name = "Next"
	_next.position = Vector2(box.x - 394, 566)
	_next.pressed.connect(_go_on)
	panel.add_child(_next)
	_done = Kit.PillButton.new().setup("বুঝেছি", "green", Vector2(330, 104), 44, "s_check")
	_done.name = "Done"
	_done.position = _next.position
	_done.pressed.connect(close)
	panel.add_child(_done)
	_tour = Kit.PillButton.new().setup("সব আবার দেখাও", "green", Vector2(390, 104), 42, "s_turn_left")
	_tour.name = "Tour"
	_tour.position = Vector2(56, 566)
	_tour.pressed.connect(func() -> void:
		if not _closing:
			# Doel goes round the village now, and every game shows its way once more.
			Tutorial.reset_all()
			close()
			tour_wanted.emit())
	panel.add_child(_tour)
	show_page(0)


func show_page(index: int) -> void:
	page = index
	var info: Array = PAGES[index]
	_word.text = str(info[0])
	KidUI.pop_in(_word)
	for i in _dots.size():
		_dots[i].texture = Kit.piece("dot_on" if i == index else "dot_off")
	var last := index == PAGES.size() - 1
	_tour.visible = last and with_tour
	_next.visible = not last
	_done.visible = last
	_put(_hero, Vector2(float(info[5]), FLOOR), -0.35 if float(info[5]) > SCENE.x * 0.5 else 0.45)
	_put(_doel, Vector2(float(info[4]), FLOOR - (0.0 if index == 0 else 64.0)), -0.75 if float(info[4]) < SCENE.x * 0.5 else -2.1)
	_stage.call("play_anim", _hero, _names(info[2]))
	_stage.call("play_anim", _doel, _names(info[3]))
	_set_scene(index)
	ListenManager.speech.hush()
	VoiceLines.play(str(info[1]))


func _names(list: Array) -> Array[String]:
	var out: Array[String] = []
	out.assign(list)
	return out


func _put(who: Node3D, at: Vector2, yaw: float) -> void:
	if who == null:
		return
	var unit := 2.0 / SCENE.y
	who.position = Vector3((at.x - SCENE.x * 0.5) * unit, (SCENE.y * 0.5 - at.y) * unit, 0.0)
	who.rotation.y = yaw


func _set_scene(index: int) -> void:
	for child in _props.get_children():
		child.queue_free()
	match index:
		0:
			_props.add_child(Kit.pic("i_speaker", Vector2(240, 320), Vector2(396, 64)))
			for left in [true, false]:
				var wave := Kit.pic("i_waves", Vector2(104, 130), Vector2(296.0 if left else 632.0, 140))
				wave.flip_h = left
				_props.add_child(wave)
				KidUI.breathe(wave, 0.10, 0.9)
		1:
			# Letters of the child's own next lesson, from right to left; the
			# middle one is heard.
			var letters := _letters()
			for i in 3:
				var card: Button = Kit.CardButton.new().setup(Vector2(168, 214), i == 1)
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.position = Vector2(604.0 - 190.0 * float(i), 96.0 if i != 1 else 66.0)
				var letter := KidUI.make_arabic_label(letters[i], 118, Kit.INK)
				letter.size = Vector2(168, 196)
				(card.get("face") as Control).add_child(letter)
				_props.add_child(card)
				if i == 1:
					KidUI.breathe(card, 0.05, 1.4)
		2:
			for i in 3:
				var star := Kit.pic("star", Vector2(190, 190) * (1.0 if i != 1 else 1.3), Vector2(276.0 + 162.0 * float(i) - (28.0 if i == 1 else 0.0), 128.0 if i != 1 else 36.0))
				_props.add_child(star)
				KidUI.pop_in(star)
				KidUI.bob(star, 10.0, 1.4 + 0.15 * float(i))
			var bar := Kit.patch("groove", Vector2(500, 44), Vector2(262, 336))
			_props.add_child(bar)
			var fill := Kit.patch("fill", Vector2(60, 32), Vector2(268, 342))
			_props.add_child(fill)
			fill.create_tween().tween_property(fill, "size:x", 360.0 * Kit.R.SCALE, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


static func _letters() -> Array[String]:
	var out: Array[String] = []
	var next: Dictionary = Journey.recommended()
	for id in (next.get("new", []) as Array) + (next.get("review", []) as Array) + ["01_alif", "02_ba", "24_mim"]:
		var letter := str(ListenManager.get_letter(str(id)).get("letter", ""))
		if letter.length() == 1 and not out.has(letter):
			out.append(letter)
	return out


func _go_on() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	show_page(mini(page + 1, PAGES.size() - 1))
