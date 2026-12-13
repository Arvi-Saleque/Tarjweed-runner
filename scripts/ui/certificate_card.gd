extends Control
## CertificateCard - "হাতেখড়ি সনদ" for a finished stage.
##
## A gold-edged page with the child's name (or "ছোট্ট বন্ধু"), the stage,
## its letters and the day it was first finished. It stays on the phone:
## nothing is printed, shared or sent. Grown-ups can take a screenshot.
## Set `stage` before adding the node.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Certificates = preload("res://scripts/family/certificates.gd")

var stage: int = 1

var _root: Control
var _frame: Control
var _time: float = 0.0


class Frame extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var time: float = 0.0

	func _draw() -> void:
		var gold := Color("D4A33B")
		var deep := Color("8A5A12")
		draw_rect(Rect2(Vector2.ZERO, size), Color("FFF8E7"))
		draw_rect(Rect2(Vector2(10, 10), size - Vector2(20, 20)), gold, false, 10.0)
		draw_rect(Rect2(Vector2(30, 30), size - Vector2(60, 60)), deep, false, 3.0)
		for corner in [Vector2(30, 30), Vector2(size.x - 30, 30), Vector2(30, size.y - 30), Vector2(size.x - 30, size.y - 30)]:
			for i in 8:
				var angle := TAU * float(i) / 8.0 + time * 0.3
				draw_circle(corner + Vector2(cos(angle), sin(angle)) * 18.0, 9.0, Color("E86A8A"))
			draw_circle(corner, 11.0, gold)
		# The hero and the doel stand at the bottom corners.
		Art.hero(self, Vector2(150, size.y - 50), 1.1, time, true)
		Art.doel(self, Vector2(size.x - 150, size.y - 150), 0.9, "happy", time)
		for i in 5:
			var x := size.x * (0.3 + 0.1 * float(i))
			Art.lantern(self, Vector2(x, 40), 0.5, [Color("F2C94C"), Color("E86A8A"), Color("6FCF97")][i % 3], time + float(i))


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.9))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_build()


func _build() -> void:
	_frame = Frame.new()
	_frame.position = Vector2(140, 30)
	_frame.size = Vector2(1320, 720)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_frame)

	var heading := KidUI.make_label("হাতেখড়ি সনদ", 60, Color("8A5A12"))
	heading.position = Vector2(140, 100)
	heading.size = Vector2(1320, 80)
	_root.add_child(heading)

	var child_name := HeroProfile.get_hero_name()
	if child_name.is_empty():
		child_name = "ছোট্ট বন্ধু"
	var name_label := KidUI.make_label(child_name, 56, KidUI.COL_DARK_GREEN)
	name_label.position = Vector2(140, 190)
	name_label.size = Vector2(1320, 80)
	_root.add_child(name_label)

	var line := KidUI.make_label(_stage_line(), 32, Color("2F5D8A"))
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.position = Vector2(340, 280)
	line.size = Vector2(920, 100)
	_root.add_child(line)

	var letters := ListenManager.get_stage_letters(stage)
	var glyphs: Array[String] = []
	for letter in letters:
		glyphs.append(str(letter.get("letter", "")))
	var letter_size := 84 if glyphs.size() <= 7 else (52 if glyphs.size() <= 15 else 40)
	var letters_label := KidUI.make_arabic_label("  ".join(glyphs), letter_size, KidUI.COL_DARK_GREEN)
	letters_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	letters_label.position = Vector2(360, 380)
	letters_label.size = Vector2(880, 200)
	_root.add_child(letters_label)

	var date_label := KidUI.make_label("তারিখ: %s" % Certificates.get_date_bn(stage), 28, KidUI.COL_SOFT)
	date_label.position = Vector2(140, 600)
	date_label.size = Vector2(1320, 50)
	_root.add_child(date_label)

	var note := KidUI.make_label("বড়রা চাইলে ফোনের screenshot নিয়ে রেখে দিতে পারেন।", 22, Color(1, 1, 1, 0.85))
	note.position = Vector2(140, 760)
	note.size = Vector2(1320, 40)
	_root.add_child(note)

	var ok := KidUI.make_button("ঠিক আছে", 34, Vector2(300, 80))
	ok.position = Vector2(650, 806)
	ok.pressed.connect(_close)
	_root.add_child(ok)
	KidUI.pop_in(_frame, true)


func _stage_line() -> String:
	var stage_name := ListenManager.get_stage_name(stage)
	if ListenManager.is_forms_stage(stage):
		return "\"%s\" শেষ করেছে: শব্দের শুরু, মাঝে আর শেষে অক্ষর চিনতে পারে।" % stage_name
	if bool(ListenManager.get_stage_info(stage).get("review", false)):
		return "\"%s\" শেষ করেছে: কাছাকাছি শব্দের অক্ষরগুলো আলাদা করে চিনতে পারে।" % stage_name
	return "স্টেজ %s, \"%s\" শেষ করেছে। এই অক্ষরগুলো শুনে চিনতে পারে:" % [KidUI.bn(stage), stage_name]


func _process(delta: float) -> void:
	_time += delta
	if _frame:
		_frame.set("time", _time)
		_frame.queue_redraw()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
