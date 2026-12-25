extends Control
## আমার কায়দা (My Qaida) - the family's Noorani Qaida as a plain reading
## page, beside the adventures: lesson by lesson, rows right to left as in
## the book, in the game's own look (never the book's page images).
##
##  - touch a cell: hear it; touch a row's speaker: hear the row, cell by cell
##  - repeat 1, 3 or 5 times; bigger or smaller Arabic
##  - learning colours (each cell its own colour) or plain black
##  - opens where the child stopped (lesson and row)
##  - a teacher or parent marks a lesson "heard" (behind the grown-ups' gate)
## Everything is in the game: no network, no account.
##
## Lessons come from QaidaBook; 1-4 are filled in, 5-17 are listed for
## later. A lesson whose recordings the teacher has not signed off yet is
## shown only in development previews (debug builds).

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")

const KEY := "my_qaida"
const PAGE := Rect2(40, 110, 1230, 770)
const CELL_COLORS: Array[Color] = [Color("C0392B"), Color("1E7D3A"), Color("B9770E"), Color("8E3B9A"), Color("1F5FA8"), Color("111111")]
const FONT_SIZES: Array[int] = [56, 68, 80, 96, 112]

var lesson: int = 1
var _root: Control
var _page: Control
var _rows_box: VBoxContainer
var _scroll: ScrollContainer
var _banner: Label
var _verify_label: Label
var _repeat_buttons: Array[Button] = []
var _colour_button: Button
var _cells: Array = []          # per row: [Button]
var _row_sounds: Array = []     # per row: [[sounds per cell]]
var _player: AudioStreamPlayer
var _play_id: int = 0
var _toast: Label


static func _data() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(KEY, {})
	return (saved as Dictionary).duplicate(true) if saved is Dictionary else {}


static func _save(data: Dictionary) -> void:
	SaveManager.set_setting(KEY, data)


static func setting(name: String, fallback: Variant) -> Variant:
	return _data().get(name, fallback)


static func set_setting(name: String, value: Variant) -> void:
	var data := _data()
	data[name] = value
	_save(data)


## A lesson can be read: built, and either signed off or a preview.
static func lesson_status(num: int) -> String:
	if num > 7:
		return "soon"
	if num <= 2:
		return "open"
	return "open" if _lesson_ready(num) else ("preview" if QaidaBook.preview_enabled() else "waiting")


static func _lesson_ready(num: int) -> bool:
	for row: Dictionary in QaidaBook.rows_of(num):
		for cell: Dictionary in row["cells"]:
			if not bool(cell.get("ready", false)):
				return false
	return true


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.05, 0.08, 0.06, 0.82))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_player = AudioStreamPlayer.new()
	_player.bus = AudioManager.BUS_VOICE
	add_child(_player)
	add_child(preload("res://scripts/learning/play_clock.gd").new())
	var last: Dictionary = setting("last", {}) as Dictionary if setting("last", {}) is Dictionary else {}
	lesson = clampi(int(last.get("lesson", 1)), 1, 17)
	if lesson_status(lesson) in ["soon", "waiting"]:
		lesson = 1
	_build()
	KidUI.open_screen(self, _root)
	# Doel greets after the screen has opened (the first time: a short tour).
	if Tutorial.due("qaida"):
		start_tour.call_deferred()
		return
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		if is_inside_tree():
			VoiceLines.play("qaida_hello"))


## Doel's tour of the book (the first time): the lessons on the right, a
## letter to touch, and a row's ▶.
func start_tour() -> Control:
	var steps: Array = [{"line": "qaida_hello", "gesture": "look"}]
	var lessons := _root.find_child("Lesson_%d" % lesson, true, false) as Control
	if lessons:
		steps.append({"target": lessons.get_parent().get_parent(), "line": "tut_qaida_lessons", "gesture": "look"})
	if not _cells.is_empty() and not (_cells[0] as Array).is_empty():
		var row: Array = _cells[0]
		steps.append({"target": row[row.size() - 1], "line": "tut_qaida_cell"})
	var speaker := _root.find_child("PlayRow", true, false) as Control
	if speaker:
		steps.append({"target": speaker, "line": "tut_qaida_row"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "qaida"
	tour.steps = steps
	add_child(tour)
	return tour


func _build() -> void:
	var board := KidUI.make_board(Vector2(1560, 860))
	board.position = Vector2(20, 30)
	_root.add_child(board)
	var ribbon := KidUI.make_ribbon("আমার কায়দা", 460, KidUI.COL_RIBBON, 40)
	ribbon.position = Vector2(570, 0)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(76.0)
	close.position = Vector2(1500, 16)
	close.pressed.connect(_close)
	_root.add_child(close)
	_build_lessons()
	_page = Panel.new()
	_page.position = PAGE.position
	_page.size = PAGE.size
	_page.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF4"), KidUI.COL_PANEL_LINE, 4, 26))
	_root.add_child(_page)
	_build_tools()
	_show_lesson(lesson)


func _build_lessons() -> void:
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(1290, 110)
	scroll.size = Vector2(270, 770)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(scroll)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	list.custom_minimum_size = Vector2(250, 0)
	scroll.add_child(list)
	for entry in QaidaBook.LESSONS:
		var num := int(entry["num"])
		var status := lesson_status(num)
		var text := "সবক %s · %s" % [KidUI.bn(num), str(entry["bn"])]
		if status == "soon":
			text += " (শীঘ্রই)"
		elif status == "preview":
			text += " (প্রিভিউ)"
		elif status == "waiting":
			text += " (যাচাই বাকি)"
		var color := KidUI.COL_BUTTON if status == "open" else (Color("8A6BB8") if status == "preview" else KidUI.COL_LOCKED)
		var button := KidUI.make_button(text, 20, Vector2(250, 40), color)
		button.name = "Lesson_%d" % num
		button.clip_text = true
		if status in ["open", "preview"]:
			button.pressed.connect(_show_lesson.bind(num))
		list.add_child(button)


func _build_tools() -> void:
	var bar := HBoxContainer.new()
	bar.position = PAGE.position + Vector2(20, 14)
	bar.add_theme_constant_override("separation", 10)
	_root.add_child(bar)
	bar.add_child(_tool("A−", func() -> void: _font_step(-1), "FontDown"))
	bar.add_child(_tool("A+", func() -> void: _font_step(1), "FontUp"))
	var rep := KidUI.make_label("বার:", 22, KidUI.COL_INK)
	bar.add_child(rep)
	for n in [1, 3, 5]:
		var b := _tool(KidUI.bn(n), _set_repeat.bind(n), "Repeat%d" % n)
		_repeat_buttons.append(b)
		bar.add_child(b)
	_colour_button = _tool("রঙিন", _toggle_colour, "Colour")
	bar.add_child(_colour_button)
	var verify := _tool("শিক্ষক যাচাই", _verify, "Verify")
	verify.custom_minimum_size = Vector2(170, 52)
	bar.add_child(verify)
	_verify_label = KidUI.make_label("", 18, Color("2D7A3D"))
	_verify_label.position = PAGE.position + Vector2(20, 72)
	_verify_label.size = Vector2(600, 30)
	_verify_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_root.add_child(_verify_label)
	_banner = KidUI.make_label("", 22, KidUI.COL_DARK_GREEN)
	# Right of the tools (they end near x 760), so a long lesson name wraps
	# instead of running under the teacher's button.
	_banner.position = PAGE.position + Vector2(740, 12)
	_banner.size = Vector2(470, 84)
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_root.add_child(_banner)
	_toast = KidUI.make_label("", 24, Color.WHITE)
	_toast.add_theme_stylebox_override("normal", KidUI.make_style(Color(0.15, 0.2, 0.15, 0.9), Color(0, 0, 0, 0), 0, 20))
	_toast.position = Vector2(450, 800)
	_toast.size = Vector2(700, 56)
	_toast.visible = false
	_root.add_child(_toast)
	_refresh_tools()


func _tool(text: String, action: Callable, node_name: String) -> Button:
	var b := KidUI.make_button(text, 22, Vector2(70, 52), KidUI.COL_WOOD)
	b.name = node_name
	b.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		action.call())
	return b


func _refresh_tools() -> void:
	var rep := int(setting("repeat", 1))
	for i in _repeat_buttons.size():
		var b := _repeat_buttons[i]
		b.modulate = Color(1, 1, 1) if [1, 3, 5][i] == rep else Color(1, 1, 1, 0.55)
	_colour_button.text = "রঙিন" if bool(setting("colour", true)) else "কালো"


# =============================================================================
# The page
# =============================================================================

func _show_lesson(num: int) -> void:
	_stop()
	lesson = num
	var info := QaidaBook.lesson(num)
	var pages := str(info.get("pages", ""))
	for d in 10:
		pages = pages.replace(str(d), KidUI.bn(d))
	_banner.text = "সবক %s: %s · পাতা %s" % [KidUI.bn(num), str(info.get("book", "")), pages]
	if lesson_status(num) == "preview":
		_banner.text += "\nপ্রিভিউ: রেকর্ডিং শিক্ষকের যাচাইয়ের অপেক্ষায়"
	var verified: Dictionary = setting("verified", {}) as Dictionary if setting("verified", {}) is Dictionary else {}
	_verify_label.text = ("✓ শিক্ষক/অভিভাবক শুনেছেন (%s দিন আগে)" % KidUI.bn(maxi(0, Mastery.today() - int(verified[str(num)])))) if verified.has(str(num)) else ""
	if _scroll:
		_scroll.queue_free()
	_scroll = ScrollContainer.new()
	_scroll.name = "Rows"
	_scroll.position = PAGE.position + Vector2(16, 110)
	_scroll.size = PAGE.size - Vector2(32, 126)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(_scroll)
	_rows_box = VBoxContainer.new()
	_rows_box.add_theme_constant_override("separation", 8)
	_rows_box.custom_minimum_size = Vector2(_scroll.size.x - 20.0, 0)
	_scroll.add_child(_rows_box)
	_cells.clear()
	_row_sounds.clear()
	var font_size := FONT_SIZES[clampi(int(setting("font", 2)), 0, FONT_SIZES.size() - 1)]
	var colour := bool(setting("colour", true))
	var note := str(QaidaBook.BOOK_NOTES.get(num, ""))
	if not note.is_empty():
		# The book's own instruction for the teacher, above the rows.
		var note_label := KidUI.make_label("বইয়ের নির্দেশ: " + note, 20, Color("6B4E2E"))
		note_label.name = "BookNote"
		note_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		note_label.custom_minimum_size = Vector2(_scroll.size.x - 40.0, 0)
		_rows_box.add_child(note_label)
	var rows := QaidaBook.rows_of(num)
	# Every cell is as tall as the lesson's tallest letter with its marks: a mark
	# below a letter would otherwise lie under the next row.
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := Rect2()
	for row: Dictionary in rows:
		for cell: Dictionary in row["cells"]:
			var one := LessonCard.ink_of(font, str(cell["text"]), 100)
			ink = one if ink.size == Vector2.ZERO else ink.merge(one)
	var top := 9.0 - ink.position.y * font_size / 100.0
	var tall := maxf(font_size + 30.0, ink.size.y * font_size / 100.0 + 18.0)
	var k := 0
	for r in rows.size():
		var row: Dictionary = rows[r]
		var line := HBoxContainer.new()
		line.name = "Row_%d" % r
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_theme_constant_override("separation", 8)
		_rows_box.add_child(line)
		var cells: Array[Button] = []
		var sounds: Array = []
		var cell_data: Array = row["cells"]
		# Right to left: the first cell sits at the right end, next to the
		# row's speaker.
		var speaker := KidUI.make_button("▶", 24, Vector2(58, tall), KidUI.COL_BUTTON)
		speaker.name = "PlayRow"
		speaker.pressed.connect(_play_row.bind(r))
		for c in range(cell_data.size() - 1, -1, -1):
			var cell: Dictionary = cell_data[c]
			var button := _make_cell(str(cell["text"]), font_size, CELL_COLORS[k % CELL_COLORS.size()] if colour else Color("111111"), bool(cell.get("ready", false)), tall, top)
			button.name = "Cell_%d" % c
			button.pressed.connect(_play_cell.bind(r, c))
			line.add_child(button)
			k += 1
		line.add_child(speaker)
		for c in cell_data.size():
			sounds.append(_sounds_of(cell_data[c]))
		for c in cell_data.size():
			cells.append(line.get_child(cell_data.size() - 1 - c) as Button)
		_cells.append(cells)
		_row_sounds.append(sounds)
	_remember(-1)
	# Back to where the child stopped in this lesson.
	var last: Dictionary = setting("last", {}) as Dictionary if setting("last", {}) is Dictionary else {}
	if int(last.get("lesson", 0)) == num:
		_scroll_to_row.call_deferred(int(last.get("row", 0)))


## top: where the text's line begins, so that all letters of a row stand on one line.
func _make_cell(text: String, font_size: int, color: Color, ready: bool, tall: float, top: float) -> Button:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var width := maxf(float(font_size) * 1.3, font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 36.0)
	var button := KidUI.make_button("", 10, Vector2(width, tall), Color("FFF8E6"))
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, KidUI.make_style(Color("FFF8E6") if state != "hover" else Color("FFF0C8"), Color("D8C29A"), 2, 14, 4))
	var label := Label.new()
	label.text = text
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.name = "Text"
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color if ready or QaidaBook.preview_enabled() else color)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.offset_top = top
	button.add_child(label)
	if not ready:
		# A small dot: this cell's recording is not in the game yet.
		var dot := ColorRect.new()
		dot.color = Color("E8892B")
		dot.size = Vector2(10, 10)
		dot.position = Vector2(6, 6)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.name = "NoAudio"
		button.add_child(dot)
	return button


## What a cell plays, in order: letter ids (their recordings) or items and
## book signs (teacher recordings).
func _sounds_of(cell: Dictionary) -> Array:
	# A lesson 7 cell carries three marks: its three recordings, in order.
	if cell.has("item") and (cell.get("sounds", []) as Array).size() <= 1:
		return [str(cell["item"])]
	return (cell.get("sounds", []) as Array).duplicate()


func _stream_of(sound: String) -> AudioStream:
	if sound.begins_with("l0"):
		var path := QaidaBook.audio_path(sound)
		if not path.is_empty() and (QaidaBook.is_ready(sound) or QaidaBook.preview_enabled()):
			return load(path) as AudioStream
		return null
	return ListenManager.call("_get_letter_stream", sound) as AudioStream


# =============================================================================
# Listening
# =============================================================================

func _play_cell(row: int, col: int) -> void:
	_remember(row)
	_play_sequence([[row, col]])


func _play_row(row: int) -> void:
	_remember(row)
	var list: Array = []
	for c in (_row_sounds[row] as Array).size():
		list.append([row, c])
	_play_sequence(list)


func _play_sequence(cells: Array) -> void:
	_stop()
	VoiceLines.stop()
	_play_id += 1
	var my_id := _play_id
	var times := int(setting("repeat", 1))
	var missing := false
	for _n in times:
		for rc: Array in cells:
			if my_id != _play_id or not is_inside_tree():
				return
			var button: Button = _cells[int(rc[0])][int(rc[1])]
			_highlight(button, true)
			var played := false
			for sound in _row_sounds[int(rc[0])][int(rc[1])]:
				var stream := _stream_of(str(sound))
				if stream == null:
					missing = true
					continue
				_player.stream = stream
				_player.play()
				played = true
				await _player.finished
				if my_id != _play_id or not is_inside_tree():
					return
				await get_tree().create_timer(0.15).timeout
			if not played:
				await get_tree().create_timer(0.5).timeout
			if is_instance_valid(button):
				_highlight(button, false)
			if my_id != _play_id or not is_inside_tree():
				return
			await get_tree().create_timer(0.25).timeout
	if missing:
		_show_toast("এই ঘরের রেকর্ডিং এখনো আসেনি")
		VoiceLines.play("qaida_no_audio")


func _highlight(button: Button, on: bool) -> void:
	if is_instance_valid(button):
		button.modulate = Color(1.0, 0.92, 0.55) if on else Color.WHITE


func _exit_tree() -> void:
	# The player has left the tree before this and is silent already: whoever still waits
	# for its sound to end would wait for ever, and keep the recording in memory.
	_play_id += 1
	if _player:
		_player.finished.emit()


func _stop() -> void:
	_play_id += 1
	if _player and _player.playing:
		_player.stop()
		# Whoever waits for the end of this sound goes on (and sees that it is over).
		_player.finished.emit()
	for row: Array in _cells:
		for b in row:
			_highlight(b, false)


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.visible = true
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		if is_instance_valid(_toast):
			_toast.visible = false)


# =============================================================================
# Settings, resume, the teacher's mark
# =============================================================================

func _remember(row: int) -> void:
	var last: Dictionary = setting("last", {}) as Dictionary if setting("last", {}) is Dictionary else {}
	if row < 0 and int(last.get("lesson", 0)) == lesson:
		return
	set_setting("last", {"lesson": lesson, "row": maxi(0, row)})


func _scroll_to_row(row: int) -> void:
	# The first row: the page's top, with the book's note above the rows.
	var target := _rows_box.get_node_or_null("Row_%d" % row) as Control if _rows_box and row > 0 else null
	if _scroll:
		_scroll.scroll_vertical = int(target.position.y) if target else 0


func _font_step(step: int) -> void:
	set_setting("font", clampi(int(setting("font", 2)) + step, 0, FONT_SIZES.size() - 1))
	_show_lesson(lesson)


func _set_repeat(n: int) -> void:
	set_setting("repeat", n)
	_refresh_tools()


func _toggle_colour() -> void:
	set_setting("colour", not bool(setting("colour", true)))
	_refresh_tools()
	_show_lesson(lesson)


## A teacher or parent heard the child read this lesson (behind the
## grown-ups' gate). A second time takes the mark away.
func _verify() -> void:
	var gate := Control.new()
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "শিক্ষক যাচাই")
	gate.connect("passed", func() -> void:
		mark_verified(lesson, not is_verified(lesson))
		_show_lesson(lesson))
	add_child(gate)


static func is_verified(num: int) -> bool:
	var verified: Variant = setting("verified", {})
	return verified is Dictionary and (verified as Dictionary).has(str(num))


static func mark_verified(num: int, on: bool) -> void:
	var verified: Dictionary = (setting("verified", {}) as Dictionary).duplicate() if setting("verified", {}) is Dictionary else {}
	if on:
		verified[str(num)] = Mastery.today()
	else:
		verified.erase(str(num))
	set_setting("verified", verified)
	SaveManager.save_now()


func _close() -> void:
	_stop()
	VoiceLines.stop()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
