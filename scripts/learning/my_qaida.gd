extends Control
## আমার কায়দা (My Qaida) - the family's Noorani Qaida as a plain reading page, beside the
## adventures: lesson by lesson, rows right to left as in the book, in the game's own look
## (never the book's page images), in the hall of the maktab.
##
##  - touch a card: hear it; the ▶ at the right end of a row: hear the row, card by card
##    (it becomes a pause; the two round buttons on top pause and stop too)
##  - repeat 1, 3 or 7 times; bigger or smaller Arabic: a long row then goes on in a second line
##  - learning colours (each card its own colour) or plain black
##  - opens where the child stopped (lesson and row)
##  - শিক্ষক গাইড: the book's own note for the teacher; there a teacher or parent marks a
##    lesson "heard" (behind the grown-ups' gate)
## Everything is in the game: no network, no account.
##
## Lessons come from QaidaBook; 1-7 are filled in, 8-17 are listed for later. A lesson whose
## recordings the teacher has not signed off yet is shown only in development previews (debug
## builds).

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const QaidaGuide = preload("res://scripts/ui/qaida_guide.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")

const KEY := "my_qaida"
const READ := Rect2(36, 150, 1170, 728)
const LIST := Rect2(1228, 150, 336, 728)
## The rows, on the reading panel; a row's cards are WIDE, its ▶ stands right of them.
const ROWS := Rect2(20, 174, 1126, 538)
const WIDE := 990.0
const GAP := 14.0
const CELL_COLORS: Array[Color] = [Color("C0392B"), Color("1E7D3A"), Color("B9770E"), Color("8E3B9A"), Color("1F5FA8"), Color("111111")]
const PLAIN := Color("111111")
const FONT_SIZES: Array[int] = [64, 80, 98, 118, 140]
## Whole words are written smaller than single letters: a row of the book stays one row.
const WORDY := {2: 0.90, 3: 0.65, 6: 0.75}
const REPEATS: Array[int] = [1, 3, 7]

var lesson: int = 1
var _root: Control
var _right: Control
var _hall: Control
var _hall_wait: int = 0
var _read: Control
var _rows_box: Control
var _scroll: ScrollContainer
var _banner: Label
var _state_label: Label
var _lesson_buttons: Dictionary = {}   # lesson -> Button
var _pause: Button
var _halt: Button
var _cells: Array = []          # per row: [Button], the first one stands on the right
var _row_sounds: Array = []     # per row: [[sounds per cell]]
var _player: AudioStreamPlayer
var _play_id: int = 0
var _playing_row: int = -1      # the row that is being heard, -1: only a card or nothing
var _sounding: bool = false
var _paused: bool = false
var _glow: Panel
var _lit: Button
var _follow: Tween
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


## 1, 3 or 7. (Before P3 the most was 5: whoever had chosen that hears the most now too.)
static func repeats() -> int:
	var n := int(setting("repeat", 1))
	return 1 if n < 2 else (3 if n < 5 else 7)


static func _last() -> Dictionary:
	var last: Variant = setting("last", {})
	return last if last is Dictionary else {}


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
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_hall = Stage3D.new()
	_hall.name = "Hall"
	_hall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_hall)
	MaktabStage.build(_hall, true)
	_hall.call("join_still")
	_root = KidUI.make_screen(self, Color(1.0, 0.97, 0.88, 0.10))
	_player = AudioStreamPlayer.new()
	_player.bus = AudioManager.BUS_VOICE
	add_child(_player)
	ListenManager.speech.also(_player)
	add_child(preload("res://scripts/learning/play_clock.gd").new())
	lesson = clampi(int(_last().get("lesson", 1)), 1, 17)
	if lesson_status(lesson) in ["soon", "waiting"]:
		lesson = 1
	_build()
	resized.connect(_fit)
	_fit()
	KidUI.open_screen(self, _root)
	# Doel greets after the screen has opened (the first time: a short tour).
	if Tutorial.due("qaida"):
		start_tour.call_deferred()
		return
	get_tree().create_timer(0.4).timeout.connect(func() -> void:
		if is_inside_tree() and not _sounding:
			VoiceLines.play_next("qaida_hello"))


## The hall is drawn a few times and then stands still, for nothing.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_right.position = Vector2(spare.x, -spare.y)
	_hall.call("freeze", false)
	MaktabStage.of(_hall).call("settle")
	_hall_wait = 12


func _process(_delta: float) -> void:
	if _hall_wait > 0:
		_hall_wait -= 1
		if _hall_wait == 0:
			_hall.call("freeze", true)


## Doel's tour of the book (the first time): the lessons on the right, a
## letter to touch, and a row's ▶.
func start_tour() -> Control:
	var steps: Array = [{"line": "qaida_hello", "gesture": "look"}]
	steps.append({"target": _root.find_child("LessonList", true, false), "line": "tut_qaida_lessons", "gesture": "look"})
	if not _cells.is_empty() and not (_cells[0] as Array).is_empty():
		steps.append({"target": _cells[0][0], "line": "tut_qaida_cell"})
	var speaker := _root.find_child("PlayRow", true, false) as Control
	if speaker:
		steps.append({"target": speaker, "line": "tut_qaida_row"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "qaida"
	tour.steps = steps
	add_child(tour)
	return tour


# =============================================================================
# The two panels
# =============================================================================

func _build() -> void:
	_read = _panel(READ, "Reading")
	_panel(LIST, "LessonList")
	var ribbon := Kit.ribbon("আমার কায়দা", 780.0, 62)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(410, 12)
	(ribbon.get_node("Title") as Control).position.y -= 5.0
	_root.add_child(ribbon)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	_build_tools()
	_build_lessons()
	_toast = Kit.label("", 32, Color.WHITE)
	_toast.name = "Toast"
	var look := KidUI.make_style(Color(0.06, 0.24, 0.19, 0.94), Kit.GOLD, 3, 30)
	_toast.add_theme_stylebox_override("normal", look)
	_toast.position = READ.position + Vector2(READ.size.x * 0.5 - 340.0, READ.size.y - 96.0)
	_toast.size = Vector2(680, 66)
	_toast.visible = false
	_root.add_child(_toast)
	_show_lesson(lesson)


func _panel(area: Rect2, panel_name: String) -> Control:
	var node := Control.new()
	node.name = panel_name
	node.position = area.position
	node.size = area.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(Kit.patch("panel", area.size + Vector2(44, 44), Vector2(-22, -14)))
	_root.add_child(node)
	return node


func _build_tools() -> void:
	for step: Array in [["FontDown", "A−", -1, 22.0], ["FontUp", "A+", 1, 126.0]]:
		var key: Button = Kit.PressButton.new()
		key.name = step[0]
		key.size = Vector2(96, 86)
		key.position = Vector2(step[3], 24)
		var face := key.get("face") as Control
		key.add_child(face)
		face.add_child(Kit.patch("key_cream", key.size + Vector2(12, 14), Vector2(-6, -4)))
		var word := Kit.label(step[1], 42)
		word.size = key.size - Vector2(0, 8)
		face.add_child(word)
		key.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			_font_step(step[2]))
		_read.add_child(key)
	_line(238.0)
	_read.add_child(Kit.pic("s_again", Vector2(62, 62), Vector2(252, 34)))
	_word("বার", Rect2(312, 24, 76, 82))
	var times: Control = Kit.Segments.new().setup(264.0, REPEATS, REPEATS.map(func(n: int) -> String: return KidUI.bn(n)), str(repeats()), 84.0, 42)
	times.name = "Repeat"
	times.position = Vector2(392, 24)
	times.connect("picked", func(id: String) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_set_repeat(int(id)))
	_read.add_child(times)
	_line(676.0)
	_word("রঙিন", Rect2(690, 24, 112, 82))
	var colour: Button = Kit.Switch.new().setup(bool(setting("colour", true)))
	colour.name = "Colour"
	colour.position = Vector2(804, 22)
	colour.connect("changed", func(on: bool) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_set_colour(on))
	_read.add_child(colour)
	_line(974.0)
	_pause = Kit.RoundButton.new().setup("green", 78.0, "s_pause", 0.72)
	_pause.name = "Pause"
	_pause.position = Vector2(988, 26)
	_pause.pressed.connect(func() -> void: _set_paused(not _paused))
	_read.add_child(_pause)
	_halt = Kit.RoundButton.new().setup("red", 78.0, "s_stop", 0.66)
	_halt.name = "Stop"
	_halt.position = Vector2(1072, 26)
	_halt.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_stop())
	_read.add_child(_halt)
	_banner = Kit.label("", 38)
	_banner.name = "LessonName"
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_banner.position = Vector2(30, 116)
	_banner.size = Vector2(1110, 54)
	_read.add_child(_banner)
	_state_label = Kit.label("", 28, Color("8A5A10"))
	_state_label.name = "LessonState"
	_state_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_state_label.position = Vector2(600, 118)
	_state_label.size = Vector2(534, 50)
	_read.add_child(_state_label)
	_show_transport()


func _line(x: float) -> void:
	var line := ColorRect.new()
	line.color = Color(0.62, 0.50, 0.28, 0.45)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.position = Vector2(x, 34)
	line.size = Vector2(2, 64)
	_read.add_child(line)


func _word(text: String, at: Rect2) -> void:
	var word := Kit.label(text, 38)
	word.position = at.position
	word.size = at.size
	_read.add_child(word)


func _build_lessons() -> void:
	var board := _root.get_node("LessonList") as Control
	var scroll := ScrollContainer.new()
	scroll.name = "Lessons"
	scroll.position = Vector2(14, 22)
	scroll.size = Vector2(LIST.size.x - 32.0, 574)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	Kit.slim_bar(scroll)
	board.add_child(scroll)
	var list := Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	list.custom_minimum_size = Vector2(286, 112.0 * QaidaBook.LESSONS.size() + 6.0)
	scroll.add_child(list)
	for entry in QaidaBook.LESSONS:
		var num := int(entry["num"])
		var status := lesson_status(num)
		var button: Button = Kit.PressButton.new()
		button.name = "Lesson_%d" % num
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.size = Vector2(272, 100)
		button.position = Vector2(6, 4.0 + 112.0 * float(num - 1))
		var face := button.get("face") as Control
		button.add_child(face)
		for on in [false, true]:
			var back := Kit.patch("pill_green" if on else "pill_cream", button.size + Vector2(12, 14), Vector2(-6, -4))
			back.name = "On" if on else "Off"
			face.add_child(back)
		var title := Kit.label(Lang.f("সবক %s", KidUI.bn(num)), 38)
		title.name = "Title"
		title.position = Vector2(10, 2)
		title.size = Vector2(208, 54)
		face.add_child(title)
		var under := Kit.label(str(entry["bn"]), 25)
		under.name = "Under"
		under.position = Vector2(10, 48)
		under.size = Vector2(208, 40)
		face.add_child(under)
		var mark := Kit.pic("s_lock" if status in ["soon", "waiting"] else "s_arrow", Vector2(44, 44), Vector2(216, 24))
		mark.name = "Mark"
		face.add_child(mark)
		if status == "preview":
			var tag := Kit.label("প্রিভিউ", 18, Color.WHITE)
			tag.name = "Preview"
			tag.add_theme_stylebox_override("normal", KidUI.make_style(Color("8A6BB8"), Color("F4ECFF"), 2, 14, 8))
			tag.position = Vector2(192, 4)
			tag.size = Vector2(80, 26)
			face.add_child(tag)
			mark.position.y += 12.0
		button.set_meta("status", status)
		button.pressed.connect(_on_lesson.bind(num))
		list.add_child(button)
		_lesson_buttons[num] = button
	var guide: Button = Kit.PillButton.new().setup("শিক্ষক গাইড", "green", Vector2(300, 96), 34)
	guide.name = "Guide"
	guide.position = Vector2(18, 610)
	var word := guide.get("word") as Label
	word.position.x = 66
	word.size.x = 222
	(guide.get("face") as Control).add_child(Kit.pic("i_book", Vector2(62, 62), Vector2(16, 13)))
	guide.pressed.connect(_open_guide)
	board.add_child(guide)


func _on_lesson(num: int) -> void:
	match lesson_status(num):
		"soon":
			_show_toast("এই সবক এখনো তৈরি হচ্ছে")
		"waiting":
			_show_toast("এই সবকের আওয়াজ যাচাই হচ্ছে")
		_:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			_show_lesson(num)


func _show_choice() -> void:
	for num: int in _lesson_buttons:
		var on := num == lesson
		var button := _lesson_buttons[num] as Button
		var face := button.get("face") as Control
		var shut := str(button.get_meta("status")) in ["soon", "waiting"]
		(face.get_node("On") as Control).visible = on
		(face.get_node("Off") as Control).visible = not on
		(face.get_node("Off") as Control).modulate = Color(0.86, 0.85, 0.80) if shut else Color.WHITE
		(face.get_node("Title") as Label).add_theme_color_override("font_color", Color.WHITE if on else (Color("7C7868") if shut else Kit.INK))
		(face.get_node("Under") as Label).add_theme_color_override("font_color", Color("DDF7E4") if on else (Color("8E8A7A") if shut else Color("8A5A10")))
		var mark := face.get_node("Mark") as TextureRect
		mark.texture = Kit.piece("star" if is_verified(num) else ("s_lock" if shut else "s_arrow"))
		mark.modulate = Color(0.45, 0.43, 0.36) if shut else (Color.WHITE if on or is_verified(num) else Kit.INK)
	var scroll := _root.find_child("Lessons", true, false) as ScrollContainer
	var top := 112.0 * float(lesson - 1)
	if top < scroll.scroll_vertical or top + 112.0 > scroll.scroll_vertical + scroll.size.y:
		scroll.set_deferred("scroll_vertical", int(top - 112.0))


# =============================================================================
# The page
# =============================================================================

## keep: the row to stay at (after a change of the letters' size); -1: where the child stopped.
func _show_lesson(num: int, keep: int = -1) -> void:
	_stop()
	lesson = num
	_show_choice()
	_show_state()
	if _scroll:
		_scroll.queue_free()
	_scroll = ScrollContainer.new()
	_scroll.name = "Rows"
	_scroll.position = ROWS.position
	_scroll.size = ROWS.size
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	Kit.slim_bar(_scroll)
	_read.add_child(_scroll)
	_rows_box = Control.new()
	_rows_box.name = "Table"
	_rows_box.mouse_filter = Control.MOUSE_FILTER_PASS
	_scroll.add_child(_rows_box)
	_glow = _make_glow()
	_rows_box.add_child(_glow)
	_cells.clear()
	_row_sounds.clear()
	var font_step := clampi(int(setting("font", 2)), 0, FONT_SIZES.size() - 1)
	var font_size := int(float(FONT_SIZES[font_step]) * float(WORDY.get(num, 1.0)))
	(_read.get_node("FontDown") as Control).modulate.a = 0.45 if font_step == 0 else 1.0
	(_read.get_node("FontUp") as Control).modulate.a = 0.45 if font_step == FONT_SIZES.size() - 1 else 1.0
	var colour := bool(setting("colour", true))
	var rows := QaidaBook.rows_of(num)
	# Every card is as tall as the lesson's tallest letter with its marks (a mark below a
	# letter would otherwise lie under the next row), and as wide as its longest word.
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := Rect2()
	var longest := 0.0
	var most := 1
	for row: Dictionary in rows:
		most = maxi(most, (row["cells"] as Array).size())
		for cell: Dictionary in row["cells"]:
			var one := LessonCard.ink_of(font, str(cell["text"]), 100)
			longest = maxf(longest, maxf(one.size.x, font.get_string_size(Lang.t(str(cell["text"])), HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x))
			ink = one if ink.size == Vector2.ZERO else ink.merge(one)
	var tall := maxf(114.0, ink.size.y * font_size / 100.0 + 34.0)
	var top := (tall - 6.0 - ink.size.y * font_size / 100.0) * 0.5 - ink.position.y * font_size / 100.0
	var need := maxf(104.0, longest * font_size / 100.0 + 26.0)
	# As many cards side by side as fit; the rest of a row goes on in the next line, evenly.
	var fit := maxi(1, int((WIDE + GAP) / (need + GAP)))
	var per := most
	if fit < most:
		per = ceili(float(most) / ceilf(float(most) / float(fit)))
	# (Three marks of one letter stand together: a little room before the next letter's.)
	var parted := 26.0 if num in [4, 5] and per > 3 else 0.0
	var wide := clampf((WIDE - parted - GAP * float(per - 1)) / float(per), need, maxf(need, tall * (2.0 if per > 3 else 2.4)))
	var y := 8.0
	var page := int(rows[0]["page"]) if not rows.is_empty() else 0
	var k := 0
	for r in rows.size():
		var row: Dictionary = rows[r]
		if int(row["page"]) != page:
			page = int(row["page"])
			y += _page_mark(page, y)
		var data: Array = row["cells"]
		var lines := ceili(float(data.size()) / float(per))
		var line := Control.new()
		line.name = "Row_%d" % r
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		line.position = Vector2(6, y)
		line.size = Vector2(ROWS.size.x - 30.0, (tall + GAP) * float(lines) - GAP)
		_rows_box.add_child(line)
		y += line.size.y + GAP + (10.0 if lines > 1 else 0.0)
		var cells: Array[Button] = []
		var sounds: Array = []
		for c in data.size():
			var cell: Dictionary = data[c]
			var across := c % per
			# Right to left: the first card stands on the right, beside the row's ▶.
			var x := WIDE - float(across + 1) * wide - float(across) * GAP - (parted if across >= 3 else 0.0)
			var button := _make_cell(str(cell["text"]), font_size, CELL_COLORS[k % CELL_COLORS.size()] if colour else PLAIN, bool(cell.get("ready", false)), Vector2(wide, tall), top)
			button.name = "Cell_%d" % c
			button.position = Vector2(x, (tall + GAP) * float(c / per))
			button.set_meta("nth", k)
			button.pressed.connect(_play_cell.bind(r, c))
			line.add_child(button)
			cells.append(button)
			sounds.append(_sounds_of(cell))
			k += 1
		var speaker: Button = Kit.RoundButton.new().setup("green", 88.0, "s_play", 0.70)
		speaker.name = "PlayRow"
		speaker.mouse_filter = Control.MOUSE_FILTER_PASS
		speaker.position = Vector2(WIDE + 8.0, (line.size.y - 88.0) * 0.5)
		speaker.pressed.connect(_on_row.bind(r))
		line.add_child(speaker)
		_cells.append(cells)
		_row_sounds.append(sounds)
	_rows_box.custom_minimum_size = Vector2(ROWS.size.x - 22.0, y + 6.0)
	_remember(-1)
	# Back to where the child stopped in this lesson.
	var to := keep if keep >= 0 else int(_last().get("row", 0))
	_scroll_to_row.call_deferred(to)


## "পাতা ৪" where the book's next page begins. Returns its height.
func _page_mark(page: int, y: float) -> float:
	for side in 2:
		var line := ColorRect.new()
		line.color = Color(0.72, 0.58, 0.30, 0.45)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.position = Vector2(20.0 + 580.0 * float(side), y + 22.0)
		line.size = Vector2(400, 2)
		_rows_box.add_child(line)
	var word := Kit.label(Lang.f("পাতা %s", KidUI.bn(page)), 28, Color("8A5A10"))
	word.position = Vector2(420, y)
	word.size = Vector2(180, 42)
	_rows_box.add_child(word)
	return 52.0


func _make_glow() -> Panel:
	var node := Panel.new()
	node.name = "Glow"
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var light := StyleBoxFlat.new()
	light.bg_color = Color(1.0, 0.80, 0.20, 0.95)
	light.set_corner_radius_all(26)
	light.shadow_color = Color(1.0, 0.74, 0.10, 0.55)
	light.shadow_size = 16
	node.add_theme_stylebox_override("panel", light)
	node.visible = false
	return node


## What stands over the rows: the lesson, its pages, and how far it is checked.
func _show_state() -> void:
	var info := QaidaBook.lesson(lesson)
	var pages := str(info.get("pages", ""))
	for d in 10:
		pages = pages.replace(str(d), KidUI.bn(d))
	_banner.text = Lang.f("সবক %s · %s · পাতা %s", [KidUI.bn(lesson), str(info.get("book", "")), pages])
	_state_label.text = ""
	if is_verified(lesson):
		var days := maxi(0, Mastery.today() - int((setting("verified", {}) as Dictionary)[str(lesson)]))
		_state_label.text = Lang.f("শিক্ষক শুনেছেন · %s", ("আজ" if days == 0 else Lang.f("%s দিন আগে", KidUI.bn(days))))
	elif lesson_status(lesson) == "preview":
		_state_label.text = "প্রিভিউ: আওয়াজ যাচাই বাকি"
	# A long name gives way to what stands right of it.
	var room := 1110.0 - (Kit.font().get_string_size(Lang.t(_state_label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 30.0 if not _state_label.text.is_empty() else 0.0)
	var long := Kit.font().get_string_size(Lang.t(_banner.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x
	_banner.add_theme_font_size_override("font_size", int(minf(38.0, 38.0 * room / maxf(long, 1.0))))


## top: where the text's line begins, so that all letters of a row stand on one line.
func _make_cell(text: String, font_size: int, color: Color, ready: bool, box: Vector2, top: float) -> Button:
	var button: Button = Kit.PressButton.new()
	button.size = box
	button.pivot_offset = box * 0.5
	button.mouse_filter = Control.MOUSE_FILTER_PASS
	var face := button.get("face") as Control
	button.add_child(face)
	face.add_child(Kit.patch("card", box + Vector2(20, 22), Vector2(-10, -7)))
	var label := Label.new()
	label.name = "Text"
	label.text = text
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.position = Vector2(0, top)
	label.size = Vector2(box.x, 0)
	face.add_child(label)
	if not ready:
		# This card's recording is not in the game yet.
		var mute := Kit.pic("s_sound_off", Vector2(28, 28), Vector2(9, 8))
		mute.name = "NoAudio"
		mute.modulate.a = 0.45
		face.add_child(mute)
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


## A row's button: ▶, then a pause while the row is heard.
func _on_row(row: int) -> void:
	if _sounding and _playing_row == row:
		_set_paused(not _paused)
	else:
		_play_row(row)


func _play_row(row: int) -> void:
	_remember(row)
	var list: Array = []
	for c in (_row_sounds[row] as Array).size():
		list.append([row, c])
	_play_sequence(list, row)


func _play_sequence(cells: Array, row: int = -1) -> void:
	_stop()
	VoiceLines.stop()
	_play_id += 1
	var my_id := _play_id
	_sounding = true
	_playing_row = row
	_show_transport()
	var missing := false
	for _n in repeats():
		for rc: Array in cells:
			var button: Button = _cells[int(rc[0])][int(rc[1])]
			_highlight(button)
			var played := false
			for sound in _row_sounds[int(rc[0])][int(rc[1])]:
				var stream := _stream_of(str(sound))
				if stream == null:
					missing = true
					continue
				_player.stream = stream
				_player.play()
				_player.stream_paused = _paused
				played = true
				await _player.finished
				if my_id != _play_id or not await _rest(0.15, my_id):
					return
			if not played and not await _rest(0.5, my_id):
				return
			_highlight(null)
			if not await _rest(0.25, my_id):
				return
	_stop()
	if missing:
		_show_toast("এই ঘরের রেকর্ডিং এখনো আসেনি")
		VoiceLines.play_next("qaida_no_audio")


## Waits; a pause does not count. False: something else has begun, or nothing is to be heard any more.
func _rest(seconds: float, my_id: int) -> bool:
	var left := seconds
	while left > 0.0 or _paused:
		await get_tree().process_frame
		if my_id != _play_id or not is_inside_tree():
			return false
		if not _paused:
			left -= get_process_delta_time()
	return true


func _set_paused(on: bool) -> void:
	if not _sounding:
		return
	_paused = on
	_player.stream_paused = on
	_show_transport()


## The card that is heard: golden, a little larger, and never outside the page.
func _highlight(button: Button) -> void:
	if is_instance_valid(_lit):
		(_lit.get("face") as Control).modulate = Color.WHITE
		_lit.scale = Vector2.ONE
		_lit.z_index = 0
	_lit = button
	if is_instance_valid(_glow):
		_glow.visible = button != null
	if button == null:
		return
	var line := button.get_parent() as Control
	(button.get("face") as Control).modulate = Color(1.0, 0.95, 0.74)
	button.z_index = 1
	button.create_tween().tween_property(button, "scale", Vector2.ONE * 1.05, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var at := line.position + button.position
	_glow.position = at - Vector2(7, 6)
	_glow.size = button.size + Vector2(14, 12)
	_glow.modulate.a = 0.0
	_glow.create_tween().tween_property(_glow, "modulate:a", 1.0, 0.12)
	var from := float(_scroll.scroll_vertical)
	var to := clampf(from, at.y + button.size.y + 16.0 - _scroll.size.y, maxf(0.0, at.y - 12.0))
	if absf(to - from) > 1.0:
		if _follow:
			_follow.kill()
		_follow = _scroll.create_tween()
		_follow.tween_property(_scroll, "scroll_vertical", int(to), 0.25).set_trans(Tween.TRANS_SINE)


func _show_transport() -> void:
	for one: Button in [_pause, _halt]:
		one.disabled = not _sounding
		one.modulate.a = 1.0 if _sounding else 0.35
	_pause.call("show_sign", "s_play" if _paused else "s_pause")
	for r in _cells.size():
		var line := _rows_box.get_node_or_null("Row_%d" % r)
		if line:
			line.get_node("PlayRow").call("show_sign", "s_pause" if _sounding and r == _playing_row and not _paused else "s_play")


func _exit_tree() -> void:
	# The player has left the tree before this and is silent already: whoever still waits
	# for its sound to end would wait for ever, and keep the recording in memory.
	_play_id += 1
	if _player:
		_player.finished.emit()


func _stop() -> void:
	_play_id += 1
	_sounding = false
	_paused = false
	_playing_row = -1
	if _player:
		_player.stop()
		_player.stream_paused = false
		# Whoever waits for the end of this sound goes on (and sees that it is over).
		_player.finished.emit()
	_highlight(null)
	_show_transport()


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.visible = true
	KidUI.pop_in(_toast)
	var said := text
	get_tree().create_timer(2.2).timeout.connect(func() -> void:
		if is_instance_valid(_toast) and _toast.text == said:
			_toast.visible = false)


# =============================================================================
# Settings, resume, the teacher's guide and mark
# =============================================================================

func _remember(row: int) -> void:
	if row < 0 and int(_last().get("lesson", 0)) == lesson:
		return
	set_setting("last", {"lesson": lesson, "row": maxi(0, row)})


## The row on top of the page now.
func _top_row() -> int:
	for r in _cells.size():
		var line := _rows_box.get_node("Row_%d" % r) as Control
		if line.position.y + line.size.y * 0.5 > float(_scroll.scroll_vertical):
			return r
	return 0


## On leaving: the last row heard, or, if the child has read on since, the one on top.
func _keep_place() -> void:
	if not is_instance_valid(_scroll) or _cells.is_empty():
		return
	var line := _rows_box.get_node_or_null("Row_%d" % int(_last().get("row", 0))) as Control
	if line == null or line.position.y + line.size.y < float(_scroll.scroll_vertical) or line.position.y > float(_scroll.scroll_vertical) + _scroll.size.y:
		_remember(_top_row())


func _scroll_to_row(row: int) -> void:
	var target := _rows_box.get_node_or_null("Row_%d" % row) as Control if is_instance_valid(_rows_box) and row > 0 else null
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(target.position.y - 8.0) if target else 0


func _font_step(step: int) -> void:
	var now := clampi(int(setting("font", 2)), 0, FONT_SIZES.size() - 1)
	var next := clampi(now + step, 0, FONT_SIZES.size() - 1)
	if next == now:
		return
	set_setting("font", next)
	_show_lesson(lesson, _top_row())


func _set_repeat(n: int) -> void:
	set_setting("repeat", n)


func _set_colour(on: bool) -> void:
	set_setting("colour", on)
	for row: Array in _cells:
		for button: Button in row:
			(button.find_child("Text", true, false) as Label).add_theme_color_override("font_color", CELL_COLORS[int(button.get_meta("nth")) % CELL_COLORS.size()] if on else PLAIN)


func _open_guide() -> void:
	_stop()
	VoiceLines.stop()
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var guide := QaidaGuide.new()
	guide.name = "QaidaGuide"
	guide.lesson = lesson
	guide.marked.connect(func() -> void:
		_show_state()
		_show_choice())
	add_child(guide)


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
	_keep_place()
	VoiceLines.stop()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
