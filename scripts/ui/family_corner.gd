extends Control
## FamilyCorner - "পরিবারের সাথে": the things a child does with a grown-up.
##
##   দুজনে খেলি       - choose how the next runs are played (scripts/family/
##                      family_play.gd): alone, taking turns, or the grown-up
##                      says the letter and the child picks the path
##   আজ তুমি শিক্ষক   - the child names letters, the grown-up checks
##   ঘরে খুঁজে দেখো   - a letter hunt at home, away from the screen
##   হাতেখড়ি সনদ     - the certificates of finished stages
## Opened from the stage map. Everything is drawn in code.

signal closed
signal mode_changed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const TeacherModeScript = preload("res://scripts/ui/teacher_mode.gd")
const HomeHuntScript = preload("res://scripts/ui/home_hunt_card.gd")
const CertificateScript = preload("res://scripts/ui/certificate_card.gd")

const CARDS: Array = [
	["together", "দুজনে খেলি", "বড়দের সাথে পালা করে দৌড়াও"],
	["teacher", "আজ তুমি শিক্ষক", "তুমি অক্ষর বলবে, বড়রা শিখবে"],
	["hunt", "ঘরে খুঁজে দেখো", "ঘরে অক্ষরের মতো জিনিস খোঁজো"],
	["certificate", "হাতেখড়ি সনদ", "শেষ করা স্টেজের সনদ"],
]

var _root: Control
var _sub: Control
var _time: float = 0.0
var _canvases: Array[Control] = []


class CardPicture extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var kind: String = ""
	var time: float = 0.0

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var s := size.y / 520.0
		match kind:
			"together":
				Art.draw_scene(self, "_", rect, time)
				Art.hero(self, rect.position + Vector2(size.x * 0.34, size.y * 0.95), 1.3 * s, time, true)
				Art.grown_up(self, rect.position + Vector2(size.x * 0.70, size.y * 0.95), 1.2 * s, time)
			"teacher":
				Art.draw_scene(self, "teacher", rect, time)
			"hunt":
				Art.draw_scene(self, "_", rect, time)
				Art.hero(self, rect.position + Vector2(size.x * 0.32, size.y * 0.95), 1.3 * s, time)
				var lens := rect.position + Vector2(size.x * 0.66, size.y * 0.42)
				Art.letter_glyph(self, "ه", lens, 90.0 * s, Color("1E5128"), 0.0, true)
				draw_arc(lens, 90.0 * s, 0.0, TAU, 32, Color("5E3B1A"), 12.0 * s)
				draw_line(lens + Vector2(64, 64) * s, lens + Vector2(130, 140) * s, Color("5E3B1A"), 20.0 * s)
			"certificate":
				Art.draw_scene(self, "_", rect, time)
				var paper := Rect2(rect.position + Vector2(size.x * 0.18, size.y * 0.14), Vector2(size.x * 0.64, size.y * 0.62))
				draw_rect(paper, Color("FFF8E1"))
				draw_rect(paper, Color("C9A227"), false, 10.0 * s)
				Art.letter_glyph(self, "ا ب م", paper.get_center() + Vector2(0, -10 * s), 80.0 * s, Color("1E5128"))
				draw_circle(paper.position + paper.size - Vector2(30, 30) * s, 34.0 * s, Color("E45A5A"))
				Art.doel(self, rect.position + Vector2(size.x * 0.82, size.y * 0.84), 0.8 * s, "happy", time)


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.82))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_build()


func _build() -> void:
	var title := KidUI.make_label("পরিবারের সাথে", 48, KidUI.COL_CREAM)
	title.position = Vector2(400, 30)
	title.size = Vector2(800, 70)
	_root.add_child(title)

	var back := KidUI.make_button("ফিরে যাও", 26, Vector2(190, 64))
	back.position = Vector2(40, 32)
	back.pressed.connect(_close)
	_root.add_child(back)

	for i in CARDS.size():
		var info: Array = CARDS[i]
		var card := Button.new()
		card.position = Vector2(60 + 380 * i, 140)
		card.size = Vector2(340, 560)
		card.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus"]:
			var bg := KidUI.COL_CREAM if state != "hover" else Color("FFF1BF")
			card.add_theme_stylebox_override(state, KidUI.make_style(bg, KidUI.COL_PANEL_LINE, 5, 30))
		card.pressed.connect(_on_card.bind(str(info[0])))
		_root.add_child(card)

		var picture := CardPicture.new()
		picture.kind = str(info[0])
		picture.position = Vector2(16, 16)
		picture.size = Vector2(308, 300)
		picture.clip_contents = true
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(picture)
		_canvases.append(picture)

		var name_label := KidUI.make_label(str(info[1]), 34, KidUI.COL_DARK_GREEN)
		name_label.position = Vector2(0, 330)
		name_label.size = Vector2(340, 60)
		card.add_child(name_label)
		var sub := KidUI.make_label(str(info[2]), 22, KidUI.COL_SOFT)
		sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sub.position = Vector2(20, 392)
		sub.size = Vector2(300, 80)
		card.add_child(sub)
		if str(info[0]) == "together" and FamilyPlay.is_together():
			var now := KidUI.make_label("এখন: %s" % FamilyPlay.get_mode_label(), 22, Color("2F5D8A"))
			now.position = Vector2(0, 480)
			now.size = Vector2(340, 50)
			card.add_child(now)

	var note := KidUI.make_label("বড়রা পাশে বসে খেললে শেখা আরও মজার হয়।", 26, Color("FFF1BF"))
	note.position = Vector2(200, 740)
	note.size = Vector2(1200, 60)
	_root.add_child(note)


func _process(delta: float) -> void:
	_time += delta
	for canvas in _canvases:
		if is_instance_valid(canvas):
			canvas.set("time", _time)
			canvas.queue_redraw()


func _on_card(kind: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	match kind:
		"together":
			_open_mode_chooser()
		"teacher":
			_open_child(TeacherModeScript)
		"hunt":
			_open_child(HomeHuntScript)
		"certificate":
			_open_certificate_list()


func _open_child(script: Script, values: Dictionary = {}) -> void:
	var screen := Control.new()
	screen.set_script(script)
	for key in values.keys():
		screen.set(key, values[key])
	add_child(screen)


# =============================================================================
# দুজনে খেলি: how to play the next runs
# =============================================================================

func _open_mode_chooser() -> void:
	_close_sub()
	_sub = _make_sub_panel("কীভাবে খেলবে?", Vector2(1100, 700))

	var solo := KidUI.make_button("একা খেলি", 30, Vector2(960, 84))
	solo.position = Vector2(70, 110)
	solo.pressed.connect(_pick_mode.bind(FamilyPlay.SOLO, ""))
	_sub.add_child(solo)

	var turns_label := KidUI.make_label("পালা করে খেলি: একটা অক্ষর তুমি, পরেরটা কে?", 28, KidUI.COL_DARK_GREEN)
	turns_label.position = Vector2(40, 220)
	turns_label.size = Vector2(1020, 50)
	_sub.add_child(turns_label)
	for i in FamilyPlay.PARTNERS.size():
		var name_text: String = FamilyPlay.PARTNERS[i]
		var button := KidUI.make_button(name_text, 28, Vector2(150, 80), Color("3E8ED0"))
		button.position = Vector2(70 + 162 * i, 284)
		button.pressed.connect(_pick_mode.bind(FamilyPlay.TURNS, name_text))
		_sub.add_child(button)

	var says_label := KidUI.make_label("বড়রা অক্ষরের নাম জোরে বলবে, তুমি সেই পথে যাবে", 28, KidUI.COL_DARK_GREEN)
	says_label.position = Vector2(40, 400)
	says_label.size = Vector2(1020, 50)
	_sub.add_child(says_label)
	var says := KidUI.make_button("বড়রা বলবে, আমি দেখাব", 30, Vector2(960, 84), Color("9B51E0"))
	says.position = Vector2(70, 462)
	says.pressed.connect(_pick_mode.bind(FamilyPlay.GROWNUP_SAYS, ""))
	_sub.add_child(says)

	var tip := KidUI.make_label("এরপর ম্যাপে \"খেলো\" চাপলেই এভাবে খেলা হবে। অ্যাপ বন্ধ করলে আবার একা খেলা।", 22, KidUI.COL_SOFT)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.position = Vector2(40, 580)
	tip.size = Vector2(1020, 70)
	_sub.add_child(tip)


func _pick_mode(new_mode: String, partner: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	FamilyPlay.set_mode(new_mode, partner)
	mode_changed.emit()
	_close()


# =============================================================================
# হাতেখড়ি সনদ: list of finished stages
# =============================================================================

func _open_certificate_list() -> void:
	_close_sub()
	_sub = _make_sub_panel("হাতেখড়ি সনদ", Vector2(900, 700))
	var stages := Certificates.get_finished_stages()
	if stages.is_empty():
		var none := KidUI.make_label("প্রথম স্টেজের সাঁকো পার হলে প্রথম সনদ আসবে।", 30, KidUI.COL_DARK_GREEN)
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.position = Vector2(60, 250)
		none.size = Vector2(780, 120)
		_sub.add_child(none)
		return
	for i in stages.size():
		var stage: int = stages[i]
		var text := "স্টেজ %s · %s" % [KidUI.bn(stage), ListenManager.get_stage_name(stage)]
		var button := KidUI.make_button(text, 28, Vector2(760, 76), Color("C9A227"))
		button.position = Vector2(70, 110 + 88 * i)
		button.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			_open_child(CertificateScript, {"stage": stage}))
		_sub.add_child(button)


# =============================================================================
# Helpers
# =============================================================================

func _make_sub_panel(heading: String, panel_size: Vector2) -> Control:
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(holder)
	var dim := ColorRect.new()
	dim.position = Vector2(-2000, -2000)
	dim.size = Vector2(6000, 6000)
	dim.color = Color(0, 0, 0, 0.45)
	holder.add_child(dim)
	var panel := Panel.new()
	panel.position = (KidUI.BASE_SIZE - panel_size) * 0.5
	panel.size = panel_size
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 32))
	holder.add_child(panel)
	var title := KidUI.make_label(heading, 38, KidUI.COL_DARK_GREEN)
	title.position = Vector2(0, 24)
	title.size = Vector2(panel_size.x, 60)
	panel.add_child(title)
	var close := KidUI.make_button("বন্ধ", 24, Vector2(110, 60), Color("7C7C72"))
	close.position = Vector2(panel_size.x - 130, 22)
	close.pressed.connect(_close_sub)
	panel.add_child(close)
	KidUI.pop_in(panel)
	return panel


func _close_sub() -> void:
	if _sub and is_instance_valid(_sub):
		_sub.get_parent().queue_free()
	_sub = null


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if _sub and is_instance_valid(_sub):
			_close_sub()
		else:
			_close()
