extends Control
## HomeHuntCard - "ঘরে খুঁজে দেখো": one small thing to find at home.
##
## Shows a letter the child has met and something to look for. A grown-up
## presses "পেয়েছি" when it's found; "অন্যটা" gives another hunt. Nothing is
## photographed or recorded, only a count for the grown-ups' page.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")

var _root: Control
var _hunt: Dictionary = {}
var _letter_label: Label
var _text_label: Label
var _praise_label: Label
var _found_button: Button
var _picture: Control
var _time: float = 0.0


class Picture extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var time: float = 0.0

	func _draw() -> void:
		var s := size.y / 300.0
		Art.hero(self, Vector2(size.x * 0.4, size.y * 0.95), s, time)
		Art.doel(self, Vector2(size.x * 0.78, size.y * 0.3), 0.7 * s, "happy", time)


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.12, 0.06, 0.88))
	resized.connect(func(): KidUI.fit_root(self, _root))
	_build()
	_new_hunt()


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(160, 50)
	panel.size = Vector2(1280, 800)
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 34))
	_root.add_child(panel)

	var title := KidUI.make_label("ঘরে খুঁজে দেখো!", 42, KidUI.COL_DARK_GREEN)
	title.position = Vector2(160, 74)
	title.size = Vector2(1280, 60)
	_root.add_child(title)

	var back := KidUI.make_button("ফিরে যাও", 24, Vector2(170, 60), Color("7C7C72"))
	back.position = Vector2(190, 74)
	back.pressed.connect(_close)
	_root.add_child(back)

	var card := Panel.new()
	card.position = Vector2(230, 170)
	card.size = Vector2(360, 360)
	card.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, Color("E89A2C"), 8, 40))
	_root.add_child(card)
	_letter_label = KidUI.make_arabic_label("", 200, KidUI.COL_DARK_GREEN)
	_letter_label.position = Vector2(230, 160)
	_letter_label.size = Vector2(360, 340)
	_root.add_child(_letter_label)

	_text_label = KidUI.make_label("", 36, Color("2F5D8A"))
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.position = Vector2(640, 180)
	_text_label.size = Vector2(740, 230)
	_root.add_child(_text_label)

	_picture = Picture.new()
	_picture.position = Vector2(860, 400)
	_picture.size = Vector2(320, 180)
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_picture)

	_praise_label = KidUI.make_label("", 36, Color("2E7D32"))
	_praise_label.position = Vector2(160, 560)
	_praise_label.size = Vector2(1280, 60)
	_root.add_child(_praise_label)

	_found_button = KidUI.make_button("পেয়েছি!", 40, Vector2(360, 120))
	_found_button.position = Vector2(440, 650)
	_found_button.pressed.connect(_on_found)
	_root.add_child(_found_button)

	var other := KidUI.make_button("অন্যটা", 34, Vector2(300, 120), Color("3E8ED0"))
	other.position = Vector2(860, 650)
	other.pressed.connect(_on_other)
	_root.add_child(other)

	var note := KidUI.make_label("বড়দের জন্য: খুঁজে পেলে \"পেয়েছি\" চাপুন। কোনো ছবি তোলা হয় না।", 22, KidUI.COL_SOFT)
	note.position = Vector2(160, 790)
	note.size = Vector2(1280, 40)
	_root.add_child(note)


func _process(delta: float) -> void:
	_time += delta
	if _picture:
		_picture.set("time", _time)
		_picture.queue_redraw()


func _new_hunt() -> void:
	_hunt = HomeHunt.pick(str(_hunt.get("text", "")))
	_letter_label.text = str(_hunt.get("letter", ""))
	_text_label.text = str(_hunt.get("text", ""))
	_praise_label.text = ""
	_found_button.disabled = false
	KidUI.pop_in(_letter_label, false)


func _on_found() -> void:
	HomeHunt.add_found()
	AudioManager.play_coin_sound()
	_found_button.disabled = true
	_praise_label.text = "%s খুঁজে পেয়েছ! আরেকটা খুঁজবে?" % HeroProfile.get_praise()
	KidUI.pop_in(_praise_label, false)


func _on_other() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_new_hunt()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
