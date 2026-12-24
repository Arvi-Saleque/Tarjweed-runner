extends Control
## StoryScene - shows story pages: a big drawn picture and one or two lines
## of Bangla under it, for a grown-up to read aloud (or the child to look
## at). "পরের পাতা" turns the page; "বাদ দাও" skips the rest.
## Works while the game is paused (process mode always).
##
## Set `pages` (from StoryData.get_pages) before adding to the tree.

signal finished

const StoryArt = preload("res://scripts/story/story_art.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

const PICTURE_RECT := Rect2(Vector2(250, 40), Vector2(1100, 560))

var pages: Array = []
var last_button_text: String = "চলো খেলি"

var _root: Control
var _picture: Control
var _text_label: Label
var _next_button: Button
var _dots: Label
var _index: int = 0
var _time: float = 0.0
var _done: bool = false


class PictureCanvas extends Control:
	const Art = preload("res://scripts/story/story_art.gd")
	var kind: String = ""
	var time: float = 0.0

	func _draw() -> void:
		Art.draw_scene(self, kind, Rect2(Vector2.ZERO, size), time)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = KidUI.make_screen(self, Color(0.04, 0.08, 0.05, 0.85))
	resized.connect(func(): KidUI.fit_root(self, _root))
	if pages.is_empty():
		_finish.call_deferred()
		return
	_build()
	_show_page(0)


func _build() -> void:
	var frame := Panel.new()
	frame.position = PICTURE_RECT.position - Vector2(12, 12)
	frame.size = PICTURE_RECT.size + Vector2(24, 24)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", KidUI.make_style(KidUI.COL_CREAM, KidUI.COL_PANEL_LINE, 6, 26))
	_root.add_child(frame)

	_picture = PictureCanvas.new()
	_picture.position = PICTURE_RECT.position
	_picture.size = PICTURE_RECT.size
	_picture.clip_contents = true
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_picture)

	var text_panel := PanelContainer.new()
	text_panel.position = Vector2(150, 630)
	text_panel.size = Vector2(1300, 140)
	text_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_panel.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF5"), KidUI.COL_PANEL_LINE, 4, 24, 18))
	_root.add_child(text_panel)
	_text_label = KidUI.make_label("", 34, KidUI.COL_DARK_GREEN)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.custom_minimum_size = Vector2(1240, 104)
	text_panel.add_child(_text_label)

	_dots = KidUI.make_label("", 30, Color("FFF1BF"))
	_dots.position = Vector2(650, 790)
	_dots.size = Vector2(300, 60)
	_root.add_child(_dots)

	var skip := KidUI.make_button("বাদ দাও", 24, Vector2(170, 64), Color("7C7C72"))
	skip.position = Vector2(150, 788)
	skip.pressed.connect(_finish)
	_root.add_child(skip)

	_next_button = KidUI.make_button("পরের পাতা ▶", 32, Vector2(300, 84))
	_next_button.position = Vector2(1150, 780)
	_next_button.pressed.connect(_on_next)
	_root.add_child(_next_button)


func _process(delta: float) -> void:
	if _picture == null:
		return
	_time += delta
	_picture.set("time", _time)
	_picture.queue_redraw()


func _show_page(index: int) -> void:
	_index = clampi(index, 0, pages.size() - 1)
	var page: Array = pages[_index]
	_picture.set("kind", str(page[0]))
	_picture.queue_redraw()
	_text_label.text = HeroProfile.fill_name(str(page[1]))
	_next_button.text = last_button_text if _index >= pages.size() - 1 else "পরের পাতা ▶"
	var dots := ""
	for i in pages.size():
		dots += "● " if i == _index else "○ "
	_dots.text = dots.strip_edges()
	_text_label.modulate.a = 0.0
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_text_label, "modulate:a", 1.0, 0.35)


func _on_next() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _index >= pages.size() - 1:
		_finish()
	else:
		_show_page(_index + 1)


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


## The phone's Back (see SceneManager).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
