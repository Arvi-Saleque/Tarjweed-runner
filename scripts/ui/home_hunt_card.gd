extends Control
## HomeHuntCard - "ঘরে খুঁজে দেখো": one small thing to find at home, away from the screen. The child's
## own hero looks around the room of the house with আম্মু; on a card is a letter the child has met,
## and under it what to look for. "পেয়েছি!" when it is found; "অন্যটা" gives another hunt. No camera,
## no microphone, nothing about the home is kept: only a count for the grown-ups' page.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const FamilyRoom = preload("res://scripts/ui/family_room.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")

var _root: Control
var _right_edge: Control
var _room: Control
var _hunt: Dictionary = {}
var _letter_label: Label
var _text_label: Label
var _found_button: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_room = FamilyRoom.new().setup("hunt")
	add_child(_room)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_build()
	_fit()
	_new_hunt()
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right_edge.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon("ঘরে খুঁজে দেখো", 760.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 12)
	_root.add_child(ribbon)
	_right_edge = Control.new()
	_right_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right_edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right_edge.add_child(cross)

	var card := Rect2(110, 162, 420, 366)
	_root.add_child(Kit.patch("panel", card.size + Vector2(44, 44), card.position - Vector2(22, 14)))
	_letter_label = KidUI.make_arabic_label("", 214, Color("12392B"))
	_letter_label.name = "Letter"
	_letter_label.position = card.position + Vector2(10, -10)
	_letter_label.size = card.size - Vector2(20, 10)
	_letter_label.pivot_offset = _letter_label.size * 0.5
	_root.add_child(_letter_label)

	var words := Rect2(110, 562, 780, 166)
	_root.add_child(Kit.patch("panel", words.size + Vector2(44, 44), words.position - Vector2(22, 14)))
	_text_label = Kit.label("", 38)
	_text_label.name = "Words"
	_text_label.text_direction = Control.TEXT_DIRECTION_LTR   # (a line may begin with an Arabic letter)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_constant_override("line_spacing", -14)
	_text_label.position = words.position + Vector2(20, 6)
	_text_label.size = words.size - Vector2(40, 12)
	_root.add_child(_text_label)

	_found_button = Kit.PillButton.new().setup("পেয়েছি!", "green", Vector2(400, 116), 52, "s_check")
	_found_button.name = "Found"
	_found_button.position = Vector2(110, 762)
	_found_button.pressed.connect(_on_found)
	_root.add_child(_found_button)
	var other: Button = Kit.PillButton.new().setup("অন্যটা", "blue", Vector2(340, 116), 48, "s_again_white")
	other.name = "Other"
	other.position = Vector2(550, 762)
	other.pressed.connect(_on_other)
	_root.add_child(other)
	_root.add_child(Kit.patch("pill_cream", Vector2(660, 64), Vector2(920, 816)))
	var note := Kit.label("বড়দের জন্য: পেলে \"পেয়েছি\" চাপুন। কোনো ছবি তোলা হয় না", 24, Color("8A5A10"))
	note.name = "Note"
	note.position = Vector2(930, 815)
	note.size = Vector2(640, 52)
	_root.add_child(note)


func _new_hunt() -> void:
	_hunt = HomeHunt.pick(str(_hunt.get("text", "")))
	_letter_label.text = str(_hunt.get("letter", ""))
	_say(str(_hunt.get("text", "")), Kit.INK)
	_found_button.disabled = false
	_found_button.modulate.a = 1.0
	KidUI.pop_in(_letter_label, false)
	_room.call("play", "look")


func _say(text: String, color: Color) -> void:
	_text_label.text = text
	_text_label.add_theme_color_override("font_color", color)
	var size_now := 38
	while size_now > 26 and Kit.font().get_multiline_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_CENTER, _text_label.size.x, size_now).y * 0.82 > _text_label.size.y:
		size_now -= 2
	_text_label.add_theme_font_size_override("font_size", size_now)


func _on_found() -> void:
	if _found_button.disabled:
		return
	HomeHunt.add_found()
	AudioManager.play_coin_sound()
	_found_button.disabled = true
	_found_button.modulate.a = 0.55
	_say(Lang.f("%s খুঁজে পেয়েছ! আরেকটা খুঁজবে?", HeroProfile.get_praise()), Kit.GREEN)
	KidUI.pop_in(_text_label, false)
	KidUI.add_confetti(_root, 60)
	_room.call("play", "glad")


func _on_other() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_new_hunt()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
