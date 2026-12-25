extends Control
## StoryScene - "গল্পের বই": a story page by page, each a living place of the village (StoryStage) with
## one or two lines of Bangla on a cream panel, for a grown-up to read aloud. Golden arrows go on and
## back, dots show how far; the last page has its own word ("চলো খেলি"). The red ✕ and the phone's Back
## end the story. (There is no recorded voice for the stories, so there is no button to hear one.)
## Works while the game is paused (process mode always); the run under it is not drawn meanwhile.
##
## Set `pages` (from StoryData.get_pages or Festival.get_pages) before adding to the tree, and
## `number`, the stage whose letters are seen in the pictures.

signal finished

const StoryStage = preload("res://scripts/story/story_stage.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const WORDS := Rect2(180, 636, 1240, 196)
const TURN := 0.20

var pages: Array = []
var number: int = 1
var title: String = "গল্পের বই"
var last_button_text: String = "চলো খেলি"

var _root: Control
var _right: Control
var _picture: Control
var _cover: ColorRect
var _text_label: Label
var _next: Button
var _prev: Button
var _end: Button
var _dots: Control
var _index: int = 0
var _turning: bool = false
var _done: bool = false
var _under_was_off: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_under_was_off = get_tree().root.disable_3d
	if pages.is_empty():
		_finish.call_deferred()
		return
	get_tree().root.disable_3d = true
	_cover = ColorRect.new()
	_cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cover.color = Color("FFF6DF")
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_build()
	_fit()
	_show_page(0)
	_uncover()


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon(title, 640.0, 56)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(480, 0)
	_root.add_child(ribbon)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1484, 16)
	cross.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_finish())
	_right.add_child(cross)
	_root.add_child(Kit.patch("panel", WORDS.size + Vector2(44, 44), WORDS.position - Vector2(22, 14)))
	_text_label = Kit.label("", 42)
	_text_label.name = "Words"
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.add_theme_constant_override("line_spacing", -16)
	_text_label.position = WORDS.position + Vector2(74, 8)
	_text_label.size = Vector2(WORDS.size.x - 148.0, 142)
	_root.add_child(_text_label)
	_dots = Control.new()
	_dots.name = "Dots"
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_dots)
	var wide := 40.0 * float(pages.size())
	for i in pages.size():
		_dots.add_child(Kit.pic("dot_off", Vector2(36, 36), Vector2(800.0 - wide * 0.5 + 40.0 * float(i), WORDS.end.y - 44.0)))
	_prev = _arrow("Prev", true, Vector2(WORDS.position.x - 74.0, 680))
	_prev.pressed.connect(turn.bind(-1))
	_next = _arrow("Next", false, Vector2(WORDS.end.x - 44.0, 680))
	_next.pressed.connect(turn.bind(1))
	var words_wide := Kit.font().get_string_size(last_button_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
	_end = Kit.PillButton.new().setup(last_button_text, "green", Vector2(maxf(300.0, words_wide + 110.0), 98), 44)
	_end.name = "End"
	_end.position = Vector2(WORDS.end.x - _end.size.x + 40.0, WORDS.end.y - 46.0)
	_end.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_finish())
	_root.add_child(_end)


func _arrow(node_name: String, left: bool, at: Vector2) -> Button:
	var button: Button = Kit.RoundButton.new().setup("gold", 118.0, "s_leave", 0.74)
	(button.get("mark") as TextureRect).flip_h = not left
	button.name = node_name
	button.position = at
	_root.add_child(button)
	return button


func _show_page(index: int) -> void:
	_index = clampi(index, 0, pages.size() - 1)
	var page: Array = pages[_index]
	if _picture:
		_picture.queue_free()
	_picture = StoryStage.new().setup(str(page[0]), number)
	add_child(_picture)
	move_child(_picture, 0)
	_text_label.text = HeroProfile.fill_name(str(page[1]))
	var last := _index >= pages.size() - 1
	_next.visible = not last
	_end.visible = last
	_prev.visible = _index > 0
	if last:
		KidUI.breathe(_end, 0.03, 1.4)
	for i in _dots.get_child_count():
		(_dots.get_child(i) as TextureRect).texture = Kit.piece("dot_on" if i == _index else "dot_off")
	# A long page is written a little smaller.
	var size_now := 42
	while size_now > 30 and Kit.font().get_multiline_string_size(_text_label.text, HORIZONTAL_ALIGNMENT_CENTER, _text_label.size.x, size_now).y - 16.0 * float(_text_label.get_line_count() - 1) > _text_label.size.y:
		size_now -= 2
	_text_label.add_theme_font_size_override("font_size", size_now)


## The page goes behind a cream leaf for a moment, and the next one comes out of it.
func turn(step: int) -> void:
	if _turning or _done or _index + step < 0 or _index + step >= pages.size():
		return
	_turning = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var away := create_tween().set_parallel()
	away.tween_property(_cover, "modulate:a", 1.0, TURN)
	away.tween_property(_text_label, "modulate:a", 0.0, TURN)
	await away.finished
	if _done:
		return
	_show_page(_index + step)
	_uncover()


func _uncover() -> void:
	_cover.modulate.a = 1.0
	_text_label.modulate.a = 0.0
	var come := create_tween()
	come.tween_interval(0.10)   # (the new place is drawn first)
	come.tween_property(_cover, "modulate:a", 0.0, 0.30)
	come.parallel().tween_property(_text_label, "modulate:a", 1.0, 0.35)
	come.tween_callback(func() -> void: _turning = false)


func _finish() -> void:
	if _done:
		return
	_done = true
	get_tree().root.disable_3d = _under_was_off
	finished.emit()
	queue_free()


func _exit_tree() -> void:
	get_tree().root.disable_3d = _under_was_off


## The phone's Back (see SceneManager).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
