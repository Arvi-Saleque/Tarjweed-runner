extends Control
## CertificateCard - "হাতেখড়ি সনদ" for a finished stage: cream paper in an emerald and golden frame
## (tools/ui/certificate.py), the child's name (or "ছোট্ট বন্ধু"), the stage, its letters from right to
## left and the day it was first finished; the child's own hero is glad on it, and Doel. All words are
## written by the game from what is saved. It stays on the phone: nothing is printed, shared or sent.
## A touch on the paper takes the buttons away, so that a grown-up can take a clean screenshot; another
## brings them back. The first time, the letters come one by one and the seal is pressed on.
## Set `stage` before adding the node.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const PAPER := preload("res://assets/premium/ui/certificate/T_Certificate.png")
const SEAL := preload("res://assets/premium/ui/certificate/T_Seal.png")
const BROWN := Color("7A4A12")

var stage: int = 1

var _root: Control
var _paper: Control
var _buttons: Control
var _seal: TextureRect
var _tiles: Array[Control] = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var ground := ColorRect.new()
	ground.color = Color("043B29")
	ground.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)
	if not Certificates.was_shown(stage):
		Certificates.mark_shown(stage)
		_reveal()


func _build() -> void:
	_paper = Control.new()
	_paper.name = "Paper"
	_paper.size = KidUI.BASE_SIZE
	_paper.mouse_filter = Control.MOUSE_FILTER_STOP
	_paper.gui_input.connect(_on_paper)
	_root.add_child(_paper)
	var sheet := _picture(PAPER, Rect2(Vector2.ZERO, KidUI.BASE_SIZE))
	_paper.add_child(sheet)

	_word("হাতেখড়ি সনদ", 84, Rect2(420, 150, 760, 116), Color("0B5A3C")).name = "Heading"
	_word("প্রাপক", 32, Rect2(600, 260, 400, 46), BROWN)
	var child_name := HeroProfile.get_hero_name()
	if child_name.is_empty():
		child_name = "ছোট্ট বন্ধু"
	_paper.add_child(Kit.patch("card", Vector2(640, 128), Vector2(480, 306)))
	var name_label := _word(child_name, 72, Rect2(510, 306, 580, 108), Color("0B5A3C"))
	name_label.name = "ChildName"
	_shrink(name_label, 72, 560.0)
	var line := _word(_stage_line(), 34, Rect2(440, 428, 720, 96), BROWN)
	line.name = "Line"
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_constant_override("line_spacing", -14)
	_lay_letters(Rect2(452, 532, 700, 194))
	_word("তারিখ: %s" % Certificates.get_date_bn(stage), 32, Rect2(500, 742, 600, 50), BROWN).name = "Date"

	# The child's own hero, glad, and Doel; taken once.
	var hero: Control = Kit.Portrait.new().setup(Vector2(400, 600), false)
	hero.name = "Hero"
	hero.position = Vector2(66, 222)
	_paper.add_child(hero)
	hero.set("_wait", 24)
	hero.call("hero", ["Celebrate", "Idle"] as Array[String], 0.22)
	(hero.get("stage") as Control).call("look", Vector3(0.0, 1.12, 5.4), Vector3(0.0, 0.98, 0.0), 25.5)
	var doel: Control = Kit.Portrait.new().setup(Vector2(260, 260), false)
	doel.name = "Doel"
	doel.position = Vector2(1218, 506)
	_paper.add_child(doel)
	var bird := doel.get("stage") as Control
	bird.call("add_doel", Vector3.ZERO, 1.0, -0.65)
	bird.call("add_village", "thing_leaf", Vector3(0.05, -0.03, 0.02), 0.42, 0.3)
	bird.call("look", Vector3(0.0, 0.24, 1.2), Vector3(0.0, 0.145, 0.0), 26.0)
	_seal = _picture(SEAL, Rect2(1214, 176, 290, 290))
	_seal.name = "Seal"
	_seal.pivot_offset = Vector2(145, 116)
	_paper.add_child(_seal)

	_buttons = Control.new()
	_buttons.name = "Buttons"
	_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_buttons)
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1484, 16)
	cross.pressed.connect(_close)
	_buttons.add_child(cross)
	_buttons.add_child(Kit.patch("pill_cream", Vector2(820, 70), Vector2(390, 808)))
	var note := Kit.label("বড়দের জন্য: কাগজে ছুঁলে বোতাম সরে যায়, তখন screenshot নিন", 28, Color("8A5A10"))
	note.name = "Note"
	note.position = Vector2(400, 808)
	note.size = Vector2(800, 56)
	_buttons.add_child(note)


func _picture(texture: Texture2D, area: Rect2) -> TextureRect:
	var node := TextureRect.new()
	node.texture = texture
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = area.position
	node.size = area.size
	return node


func _word(text: String, size_now: int, area: Rect2, color: Color) -> Label:
	var node := Kit.label(text, size_now, color)
	node.position = area.position
	node.size = area.size
	_paper.add_child(node)
	return node


func _shrink(label: Label, size_now: int, room: float) -> void:
	var wide := Kit.font().get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_now).x
	label.add_theme_font_size_override("font_size", int(minf(float(size_now), float(size_now) * room / maxf(wide, 1.0))))


## The stage's letters from right to left, as large as their number allows.
func _lay_letters(area: Rect2) -> void:
	var texts: Array[String] = []
	for letter in ListenManager.get_stage_letters(stage):
		texts.append(str(letter.get("letter", "")))
	var rows := 1 if texts.size() <= 7 else (2 if texts.size() <= 18 else 3)
	var each := ceili(float(texts.size()) / float(rows))
	var gap := 10.0
	var cell := minf((area.size.x - gap * float(each - 1)) / float(maxi(each, 1)), minf(118.0, (area.size.y - gap * float(rows - 1)) / float(rows)))
	for i in texts.size():
		var row := i / each
		var many := mini(each, texts.size() - row * each)
		var wide := cell * float(many) + gap * float(many - 1)
		var tile := Panel.new()
		tile.name = "Letter_%d" % i
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), Color("D9A53A"), 3 if cell > 70.0 else 2, int(cell * 0.20)))
		tile.size = Vector2(cell, cell)
		tile.pivot_offset = tile.size * 0.5
		tile.position = Vector2(area.get_center().x + wide * 0.5 - cell * float(i % each + 1) - gap * float(i % each), area.position.y + (area.size.y - (cell + gap) * float(rows) + gap) * 0.5 + (cell + gap) * float(row))
		var glyph := Label.new()
		glyph.name = "Text"
		glyph.text = texts[i]
		glyph.text_direction = Control.TEXT_DIRECTION_RTL
		glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			glyph.add_theme_font_override("font", UITheme.font_arabic)
		glyph.add_theme_font_size_override("font_size", int(cell * 0.52))
		glyph.add_theme_color_override("font_color", Color("0B5A3C"))
		glyph.position = Vector2(-cell * 0.3, -cell * 0.35)
		glyph.size = Vector2(cell * 1.6, cell * 1.6)
		tile.add_child(glyph)
		_paper.add_child(tile)
		_tiles.append(tile)


func _stage_line() -> String:
	var stage_name := ListenManager.get_stage_name(stage)
	if ListenManager.is_forms_stage(stage):
		return "\"%s\" শেষ করেছে: শব্দের শুরু, মাঝে আর শেষে অক্ষর চিনতে পারে।" % stage_name
	if bool(ListenManager.get_stage_info(stage).get("review", false)):
		return "\"%s\" শেষ করেছে: কাছাকাছি শব্দের অক্ষরগুলো আলাদা করে চিনতে পারে।" % stage_name
	return "স্টেজ %s, \"%s\" শেষ করেছে। এই অক্ষরগুলো শুনে চিনতে পারে:" % [KidUI.bn(stage), stage_name]


## The first time: the letters come one by one, then the seal is pressed on.
func _reveal() -> void:
	for i in _tiles.size():
		var tile := _tiles[i]
		tile.scale = Vector2.ZERO
		var come := tile.create_tween()
		come.tween_interval(0.5 + 0.10 * float(i))
		come.tween_property(tile, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_seal.modulate.a = 0.0
	_seal.scale = Vector2.ONE * 2.2
	var press := _seal.create_tween()
	press.tween_interval(0.8 + 0.10 * float(_tiles.size()))
	press.tween_property(_seal, "modulate:a", 1.0, 0.12)
	press.parallel().tween_property(_seal, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	press.tween_callback(func() -> void:
		AudioManager.play_coin_sound()
		KidUI.add_confetti(_root, 80))
	press.tween_property(_seal, "scale", Vector2.ONE * 1.06, 0.08)
	press.tween_property(_seal, "scale", Vector2.ONE, 0.16)


func _on_paper(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_buttons.visible = not _buttons.visible


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
