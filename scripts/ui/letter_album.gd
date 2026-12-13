extends Control
## LetterAlbum - "অক্ষরের ছবি-অ্যালবাম", opened from the stage map.
##
## Four pages, one per letter stage, seven cards each (right to left, as
## Arabic is read). Each card has a memory picture shaped like its letter
## (scripts/story/letter_pictures.gd). A card stays grey with a "?" until
## the child has picked that letter right twice; then it colours in.
## Tapping a coloured card says the letter and shows what the picture is.

signal closed

const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const PAGE_COUNT := 4
const CARD_SIZE := Vector2(196.0, 330.0)
const PICTURE_SIZE := Vector2(176.0, 176.0)

var page: int = 1

var _root: Control
var _cards_row: HBoxContainer
var _page_title: Label
var _caption: Label
var _count_label: Label
var _prev_button: Button
var _next_button: Button
var _new_ids: Array[String] = []


class PictureView extends Control:
	const Pictures = preload("res://scripts/story/letter_pictures.gd")
	var letter_id: String = ""
	var unlocked: bool = false
	var is_new: bool = false

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		Pictures.draw_picture(self, letter_id, rect, unlocked)
		if is_new:
			draw_circle(Vector2(size.x - 18.0, 18.0), 14.0, Color("E5534B"))


func _ready() -> void:
	_new_ids = LetterPictures.get_new_unlocked()
	page = _first_page_with_new()
	_root = KidUI.make_screen(self, Color(0.06, 0.12, 0.05, 0.75))
	_build()
	_show_page()
	resized.connect(func(): KidUI.fit_root(self, _root))
	LetterPictures.mark_all_seen()


func _first_page_with_new() -> int:
	for p in range(1, PAGE_COUNT + 1):
		for letter_id in ListenManager.get_stage_info(p).get("letters", []):
			if _new_ids.has(str(letter_id)):
				return p
	return 1


func _build() -> void:
	var panel := Panel.new()
	panel.position = Vector2(60, 30)
	panel.size = Vector2(1480, 840)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 36))
	_root.add_child(panel)

	var title := KidUI.make_label("অক্ষরের ছবি-অ্যালবাম", 44, KidUI.COL_DARK_GREEN)
	title.position = Vector2(450, 44)
	title.size = Vector2(700, 60)
	_root.add_child(title)

	var back := KidUI.make_button("ফিরে যাও", 26, Vector2(190, 64))
	back.position = Vector2(96, 50)
	back.pressed.connect(_close)
	_root.add_child(back)

	_count_label = KidUI.make_label("", 24, KidUI.COL_SOFT)
	_count_label.position = Vector2(1180, 60)
	_count_label.size = Vector2(320, 44)
	_root.add_child(_count_label)

	_page_title = KidUI.make_label("", 32, Color("2F5D8A"))
	_page_title.position = Vector2(400, 112)
	_page_title.size = Vector2(800, 50)
	_root.add_child(_page_title)

	_cards_row = HBoxContainer.new()
	_cards_row.position = Vector2(100, 180)
	_cards_row.size = Vector2(1400, CARD_SIZE.y)
	_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_cards_row.add_theme_constant_override("separation", 6)
	_cards_row.layout_direction = Control.LAYOUT_DIRECTION_RTL
	_root.add_child(_cards_row)

	_caption = KidUI.make_label("ছবিতে ছুঁয়ে অক্ষরটা শোনো", 32, KidUI.COL_DARK_GREEN)
	_caption.position = Vector2(200, 540)
	_caption.size = Vector2(1200, 70)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_caption)

	var hint := KidUI.make_label("কোনো অক্ষর দুবার ঠিক ধরলে তার ছবিতে রং আসে।", 24, KidUI.COL_SOFT)
	hint.position = Vector2(200, 620)
	hint.size = Vector2(1200, 44)
	_root.add_child(hint)

	_next_button = KidUI.make_button("পরের পাতা ▶", 28, Vector2(260, 80))
	_next_button.position = Vector2(1200, 730)
	_next_button.pressed.connect(func(): _turn(1))
	_root.add_child(_next_button)

	_prev_button = KidUI.make_button("◀ আগের পাতা", 28, Vector2(260, 80))
	_prev_button.position = Vector2(140, 730)
	_prev_button.pressed.connect(func(): _turn(-1))
	_root.add_child(_prev_button)


func _show_page() -> void:
	for child in _cards_row.get_children():
		child.queue_free()
	var info := ListenManager.get_stage_info(page)
	_page_title.text = "পাতা %s · %s" % [KidUI.bn(page), str(info.get("name", ""))]
	var opened := 0
	for letter_id in LetterPictures.PICTURES.keys():
		if LetterPictures.is_unlocked(str(letter_id)):
			opened += 1
	_count_label.text = "রঙিন ছবি %s / ২৮" % KidUI.bn(opened)
	for letter_id in info.get("letters", []):
		_cards_row.add_child(_make_card(str(letter_id)))
	_prev_button.disabled = page <= 1
	_next_button.disabled = page >= PAGE_COUNT


func _make_card(letter_id: String) -> Control:
	var unlocked := LetterPictures.is_unlocked(letter_id)
	var card := Button.new()
	card.custom_minimum_size = CARD_SIZE
	card.focus_mode = Control.FOCUS_NONE
	var style := KidUI.make_style(Color("FFFDF5"), KidUI.COL_PANEL_LINE if unlocked else Color("C9C6BA"), 4, 20, 6)
	for state in ["normal", "hover", "pressed", "focus"]:
		card.add_theme_stylebox_override(state, style)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 10
	box.offset_right = -10
	box.offset_top = 10
	box.offset_bottom = -8
	box.alignment = BoxContainer.ALIGNMENT_BEGIN
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.layout_direction = Control.LAYOUT_DIRECTION_LTR
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)

	var picture := PictureView.new()
	picture.letter_id = letter_id
	picture.unlocked = unlocked
	picture.is_new = _new_ids.has(letter_id)
	picture.custom_minimum_size = PICTURE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(picture)

	var letter: Dictionary = ListenManager.get_letter(letter_id)
	box.add_child(KidUI.make_label(str(letter.get("bangla", "")), 28, KidUI.COL_DARK_GREEN))
	var caption := KidUI.make_label(LetterPictures.get_caption(letter_id) if unlocked else "এখনো লুকানো", 18, KidUI.COL_SOFT)
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.custom_minimum_size = Vector2(CARD_SIZE.x - 20.0, 0)
	box.add_child(caption)

	card.pressed.connect(_on_card_pressed.bind(letter_id, card))
	return card


func _on_card_pressed(letter_id: String, card: Control) -> void:
	var letter: Dictionary = ListenManager.get_letter(letter_id)
	if not LetterPictures.is_unlocked(letter_id):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_caption.text = "%s এর ছবি এখনো লুকানো। খেলায় দুবার ঠিক ধরো!" % str(letter.get("bangla", ""))
		return
	if not ListenManager.play_letter_sound(letter_id):
		AudioManager.play_ui_sound(AudioManager.ui_click)
	_caption.text = "%s  %s: %s" % [str(letter.get("letter", "")), str(letter.get("bangla", "")), LetterPictures.get_caption(letter_id)]
	card.pivot_offset = card.size * 0.5
	var tween := create_tween()
	tween.tween_property(card, "scale", Vector2(1.06, 1.06), 0.12)
	tween.tween_property(card, "scale", Vector2.ONE, 0.18)


func _turn(step: int) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	page = clampi(page + step, 1, PAGE_COUNT)
	_show_page()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
