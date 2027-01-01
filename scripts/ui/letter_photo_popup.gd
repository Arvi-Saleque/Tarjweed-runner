extends "res://scripts/ui/kit/popup.gd"
## LetterPhotoPopup - a photograph of the album, large: the letter, its name, what the picture
## shows, and the letter's own recording once more.

const LetterPictures = preload("res://scripts/story/letter_pictures.gd")

var letter_id: String = ""


func setup(id: String) -> Control:
	letter_id = id
	name = "PhotoPopup"
	box = Vector2(1120, 700)
	return self


func _fill() -> void:
	var entry: Dictionary = ListenManager.get_letter(letter_id)
	var frame := Rect2(34, 34, 760, 532)
	var picture := TextureRect.new()
	picture.name = "Picture"
	picture.texture = LetterPictures.texture(letter_id)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.position = frame.position
	picture.size = frame.size
	panel.add_child(picture)
	panel.add_child(Kit.rim(frame, 30.0, Color("FFF6DF"), 4.0))
	var caption := Kit.label(LetterPictures.get_caption(letter_id), 44)
	caption.name = "Caption"
	caption.position = Vector2(34, 578)
	caption.size = Vector2(760, 84)
	panel.add_child(caption)
	var letter := Label.new()
	letter.name = "Letter"
	letter.text = str(entry.get("letter", ""))
	letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		letter.add_theme_font_override("font", UITheme.font_arabic)
	letter.add_theme_font_size_override("font_size", 190)
	letter.add_theme_color_override("font_color", Color("12392B"))
	letter.position = Vector2(810, 60)
	letter.size = Vector2(286, 300)
	panel.add_child(letter)
	var title := Kit.label(str(entry.get("bangla", "")), 56)
	title.name = "Title"
	title.position = Vector2(810, 366)
	title.size = Vector2(286, 80)
	panel.add_child(title)
	var again: Button = Kit.RoundButton.new().setup("green", 130.0, "s_sound_white", 0.68)
	again.name = "Again"
	again.position = Vector2(888, 476)
	again.pressed.connect(say)
	panel.add_child(again)
	say.call_deferred()


func say() -> void:
	if not ListenManager.play_letter_sound(letter_id, true):
		AudioManager.play_ui_sound(AudioManager.ui_click)


func close() -> void:
	ListenManager.hush_letter()
	super.close()
