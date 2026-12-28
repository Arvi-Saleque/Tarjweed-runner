extends "res://scripts/ui/mini_games/mini_game.gd"
## কায়দার পাতা (levels 1.16 to 1.20) - a large open page of the Qaida in the maktab, its boxes read from the
## right. The page is the same as in the book; what is done with it changes (mode):
##   dots   the boxes hold only nuktas, above or below a line: "two above" - touch them all (page 3). First only the
##          boxes with dots above lie there, then those with dots below come to them, at last the whole sheet is free
##   find   a letter is heard, it is somewhere on the page (page 7)
##   fill   some boxes are empty; a letter is heard and goes there from below (page 7)
##   tan    page 5: three tables, letters whose name has no pull, a little, much; each is touched and heard, and
##          under it grows a line as long as the name is drawn out. Four come at a time; at last the whole page
##   six    page 6: the two tables, with and without a nukta; touched and heard, then the whole page
##   hard   the eight letters this child finds hardest (Mastery), large: heard and found, each once
##   read   box after box shines: the child says it itself, then touches it and hears whether it was so (page 7)
## In dots a wrong box only shakes. Nothing is timed.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
## How many, above (a) or below (b); as the book has them.
const DOTS: Array[String] = ["1b", "2a", "1a", "2b", "1b", "2a", "3a", "1b", "3a", "1a", "1b", "2a", "2a", "2b", "1a", "3a", "1b", "2a", "3a", "2b"]
const MIXED := [
	["12_sin", "03_ta", "17_zaa", "22_kaf", "05_jim", "28_ya", "18_ain", "23_lam", "27_ha", "01_alif", "13_shin", "08_dal", "29_hamza", "06_hha", "14_sad", "09_dhal", "24_mim", "19_ghain",
		"26_waw", "20_fa", "25_nun", "02_ba", "15_dad", "10_ra", "07_kha", "16_taa", "11_zay", "21_qaf", "04_tha"],
	["05_jim", "14_sad", "24_mim", "18_ain", "03_ta", "10_ra", "27_ha", "04_tha", "17_zaa", "13_shin", "09_dhal", "19_ghain", "23_lam", "16_taa", "08_dal", "20_fa", "12_sin", "29_hamza",
		"15_dad", "07_kha", "21_qaf", "02_ba", "26_waw", "11_zay", "06_hha", "22_kaf", "28_ya", "25_nun", "01_alif"],
]
## The printed tables: [heading, Doel's line, the letters from the right, four in a row]; "" is an empty place.
const TABLES := {
	"tan": [
		["নাম উচ্চারণ করতে কোনো টান হয় না", "tan_none", ["01_alif", "29_hamza"]],
		["নাম উচ্চারণ করতে সামান্য টান হয়", "tan_little", ["02_ba", "03_ta", "04_tha", "06_hha", "07_kha", "10_ra", "11_zay", "16_taa", "17_zaa", "20_fa", "27_ha", "28_ya"]],
		["নাম উচ্চারণ করতে বেশি টান হয়", "tan_long", ["05_jim", "08_dal", "09_dhal", "12_sin", "13_shin", "14_sad", "15_dad", "18_ain", "19_ghain", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw"]]],
	"six": [
		["নুকতাযুক্ত হরফ", "six_with", ["02_ba", "03_ta", "04_tha", "05_jim", "07_kha", "09_dhal", "11_zay", "13_shin", "15_dad", "17_zaa", "19_ghain", "20_fa", "21_qaf", "25_nun", "28_ya"]],
		["নুকতাবিহীন হরফ", "six_bare", ["01_alif", "06_hha", "08_dal", "10_ra", "12_sin", "14_sad", "16_taa", "18_ain", "22_kaf", "23_lam", "24_mim", "26_waw", "", "27_ha", "29_hamza"]]],
}
const PAGE := Rect2(300, 292, 1000, 566)
const LINES := {"dots": {"1a": "page_1a", "1b": "page_1b", "2a": "page_2a", "2b": "page_2b", "3a": "page_3a"}}
const WHOLE := {"dots": "page_whole", "tan": "tan_whole", "six": "six_whole"}
## dots: what is asked, one after the other (the boxes with dots below come with the fourth).
const DOT_ORDER: Array[String] = ["1a", "2a", "3a", "1b", "2b"]
const GROUP := 4                       # so many come at a time

var mode: String = "find"
var many: int = 0                      # how many are looked for (0: as many as usual)
var which: int = 0                     # which of the two mixed pages
var _cells: Array[Dictionary] = []     # {what, button, face, label, done}
var _tiles: Array[Dictionary] = []     # fill: what lies below {id, button}
var _left: int = 0                     # boxes still to be touched in this round
var _hole: int = -1
var _holes: Array[int] = []
var _at: int = 0                       # read: the box that shines
var _heard: bool = false
var _order: Array[String] = []
var _mine: Array[String] = []           # hard: the letters of this page
var _head: Label                       # tan, six: the heading of the table
var _free: bool = false                 # the whole sheet lies there, everything may be touched
var _touched: int = 0


func _ready() -> void:
	game_title = "কায়দার পাতা"
	if activity_id.begins_with("page_"):   # (page_dots, page_sort ...: the step says what is done with the page)
		mode = activity_id.trim_prefix("page_")
	match mode:
		"dots":
			for id: String in LINES["dots"]:
				asks[id] = LINES["dots"][id]
			rounds_total = 5
		"find":
			rounds_total = 10
		"fill":
			rounds_total = 8
		"hard":
			_mine.assign(MIXED[0])
			_mine.shuffle()
			_mine.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
			_mine.resize(many if many > 0 else 8)
			_mine.shuffle()
			_order = _mine.duplicate()
			_order.shuffle()
			rounds_total = 8
		"read":
			rounds_total = 1
		"tan", "six":
			for i in (TABLES[mode] as Array).size():
				asks[str(i)] = TABLES[mode][i][1]
			rounds_total = (TABLES[mode] as Array).size()
	if many > 0:
		rounds_total = many
	var keep := rounds_total
	super._ready()
	rounds_total = keep
	_retask({"dots": "শুনে সব ঘর ছোঁও", "find": "শুনে হরফটা খোঁজো", "fill": "শুনে খালি ঘরে বসাও", "read": "নিজে পড়ো, তারপর ছোঁও", "hard": "শুনে হরফটা খোঁজো", "tan": "ছুঁয়ে নাম শোনো", "six": "ছুঁয়ে নাম শোনো"}[mode])


func _build_scene() -> void:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	MaktabStage.build(stage, true)
	stage.call("join_still")
	MaktabStage.of(stage).call("settle")
	stage.call("look", Vector3(0.1, 3.0, 10.2), Vector3(0.1, 2.3, 0.0), 46.0)
	_scene3d = stage
	var paper := Kit.patch("panel", PAGE.size + Vector2(70, 66), PAGE.position - Vector2(35, 26))
	_root.add_child(paper)
	if mode in ["tan", "six"]:   # (each table is laid when its turn comes)
		_head = make_bangla_label("", 46, Color("0C5A3A"))
		_head.position = PAGE.position + Vector2(0, -6)
		_head.size = Vector2(PAGE.size.x, 60)
		_root.add_child(_head)
	else:
		_lay(DOTS if mode == "dots" else (_mine if mode == "hard" else MIXED[which]), (3 if mode == "hard" and _mine.size() <= 6 else 4) if mode in ["dots", "hard"] else 6, PAGE)
	if mode == "dots":   # (first only the dots above)
		for one in _cells:
			(one["button"] as Button).visible = str(one["what"]).ends_with("a")


## The boxes of a table, from the right.
func _lay(what: Array, wide: int, area: Rect2) -> void:
	for one in _cells:
		(one["button"] as Button).queue_free()
	_cells.clear()
	var rows := ceili(what.size() / float(wide))
	var size_ := Vector2(area.size.x / wide, (area.size.y - (96.0 if mode == "fill" else 0.0)) / rows)
	for i in what.size():
		if str(what[i]).is_empty():
			continue
		var box := Vector2(area.end.x - size_.x * (i % wide + 1), area.position.y + size_.y * (i / wide))
		_cells.append(_cell(_cells.size(), str(what[i]), Rect2(box + Vector2(5, 5), size_ - Vector2(10, 10))))


func _cell(i: int, what: String, area: Rect2) -> Dictionary:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_NONE
	button.position = area.position
	button.size = area.size
	button.pivot_offset = area.size * 0.5
	button.pressed.connect(_touch.bind(i))
	_root.add_child(button)
	var one := {"what": what, "button": button, "done": false, "label": null}
	if mode == "dots":
		var art := Pattern.new()
		art.what = what
		art.size = area.size
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(art)
	else:
		var tan := mode == "tan"
		one["label"] = make_letter(letter_text(what), area.size * Vector2(0.5, 0.42 if tan else 0.5), area.size * Vector2(0.60, 0.58 if tan else 0.70))
		button.add_child(one["label"])
		if tan:
			one["pull"] = _pull(_pull_of(what), Rect2(24, area.size.y - 26, area.size.x - 48, 16), button)
	_dress(one, "plain")
	return one


## plain, gold (done), glow (now), empty
func _dress(one: Dictionary, look: String) -> void:
	var fill: Color = {"plain": Color("FFFDF3"), "gold": Color("FFE9A8"), "glow": Color("DFF3D8"), "empty": Color("EFE3C4")}[look]
	var rim: Color = {"plain": Color("D9BE7C"), "gold": Color("E0A62B"), "glow": Color("2F8F4A"), "empty": Color("C9A75A")}[look]
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		(one["button"] as Button).add_theme_stylebox_override(state, make_style(fill, rim, 6 if look == "glow" else 3, 14))


func _pull(how: int, area: Rect2, on: Control) -> Pull:
	var line := Pull.new()
	line.how = how
	line.position = area.position
	line.size = area.size
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	on.add_child(line)
	return line


## How far a name is drawn out: a dot, a short line, a long one. It grows from the right while the name is heard.
class Pull extends Control:
	var how: int = 0
	var grown: float = 0.0:
		set(value):
			grown = value
			queue_redraw()
	func _draw() -> void:
		var thick := minf(size.y, 14.0)
		var long: float = size.x * [0.0, 0.34, 1.0][how]
		var from := Vector2(size.x * 0.5 + long * 0.5, size.y * 0.5)
		for part: Array in [[1.0, Color(0.05, 0.35, 0.22, 0.14)], [grown, Color("C98A12")]]:
			if float(part[0]) <= 0.0:
				continue
			var to := from - Vector2(long * float(part[0]), 0)
			draw_circle(from, thick * 0.5, part[1])
			if how > 0:
				draw_line(from, to, part[1], thick, true)
				draw_circle(to, thick * 0.5, part[1])


func _grow(one: Dictionary) -> void:
	if one.has("pull"):
		(one["pull"] as Pull).grown = 0.0
		create_tween().tween_property(one["pull"], "grown", 1.0, [0.15, 0.45, 1.1][(one["pull"] as Pull).how])


## The book's own dots: small diamonds, one over two, above or below a line.
class Pattern extends Control:
	var what: String = "1a"
	func _draw() -> void:
		var c := size * 0.5
		var r := size.y * 0.085
		draw_line(c - Vector2(size.x * 0.32, 0), c + Vector2(size.x * 0.32, 0), Color("1F5A3C"), 6.0, true)
		var up := -1.0 if what.ends_with("a") else 1.0
		var y := c.y + up * size.y * 0.20
		var spots: Array[Vector2] = []
		match int(what.left(1)):
			1: spots = [Vector2(c.x, y)]
			2: spots = [Vector2(c.x - r * 1.15, y), Vector2(c.x + r * 1.15, y)]
			3: spots = [Vector2(c.x - r * 1.15, y + r * 0.5), Vector2(c.x + r * 1.15, y + r * 0.5), Vector2(c.x, y - r * 1.45)]
		for p in spots:
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r, 0), p + Vector2(0, r), p + Vector2(-r, 0)]), Color("0B6B43"))


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.call("set_home", Vector2(125, 780))
		_doel.call("set_bubble_width", 250.0)
		_doel.set("bubble_offset", Vector2(-105, -330))).call_deferred()


# =============================================================================
# Rounds
# =============================================================================

func _pick_correct() -> String:
	match mode:
		"dots":
			return DOT_ORDER[_round - 1]
		"tan", "six":
			return str(_round - 1)
	if _order.is_empty():   # what went worst comes first, then the others
		_order.assign(MIXED[which])
		_order.shuffle()
		_order.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		var first := _order.slice(0, rounds_total)
		first.shuffle()
		_order = first
	return _order.pop_front()


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct() if mode != "read" else str(_cells[0]["what"]), "choices": []}


static func _pull_of(letter: String) -> int:
	return (TABLES["tan"] as Array).find_custom(func(table: Array) -> bool: return (table[2] as Array).has(letter))


func _fits(what: String, ask: String) -> bool:
	if mode in ["tan", "six"]:
		return true   # (any box of the table that lies there)
	return what == ask


func _start_round(question: Dictionary) -> void:
	var ask := str(question["correct"])
	match mode:
		"tan", "six":
			var table: Array = TABLES[mode][int(ask)]
			_head.text = table[0]
			var few: bool = (table[2] as Array).size() < 4
			_lay(table[2], 2 if few else 4, Rect2(PAGE.position + Vector2(220 if few else 0, 62), PAGE.size - Vector2(440 if few else 0, 62)))
			_left = _cells.size()
			for i in range(GROUP, _cells.size()):
				(_cells[i]["button"] as Button).visible = false
		"dots":
			if ask == "1b":
				var k := 0
				for one in _cells:
					if not (one["button"] as Button).visible:
						(one["button"] as Button).visible = true
						_pop(one["button"], 0.06 * k)
						k += 1
			_left = _cells.filter(func(one: Dictionary) -> bool: return not one["done"] and _fits(one["what"], ask)).size()
		"fill":
			_open_hole(ask)
		"read":
			_at = 0
			_shine()


func _say_current() -> void:
	if mode != "read":
		super._say_current()


func _pop(button: Button, later: float) -> void:
	button.scale = Vector2.ONE * 0.1
	create_tween().tween_property(button, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(later)


## The next four, when these have all been heard.
func _next_group() -> void:
	var there := _cells.filter(func(one: Dictionary) -> bool: return (one["button"] as Button).visible)
	if there.size() >= _cells.size() or there.any(func(one: Dictionary) -> bool: return not one["done"]):
		return
	for i in range(there.size(), mini(_cells.size(), there.size() + GROUP)):
		(_cells[i]["button"] as Button).visible = true
		_pop(_cells[i]["button"], 0.5 + 0.08 * (i - there.size()))


## At the end: the sheet as the book has it, all at once, and everything may be touched again.
func _finish() -> void:
	if _free or not WHOLE.has(mode):
		super._finish()
		return
	_free = true
	_round_locked = false
	_retask("যেটা ইচ্ছা ছোঁও")
	_doel.call("say", WHOLE[mode], "", 3.6)
	if mode != "dots":
		_lay_whole()
	for one in _cells:
		_dress(one, "gold")
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 50, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(1342, 758)
	go.pressed.connect(func() -> void: super._finish())
	go.visible = false
	_root.add_child(go)
	await get_tree().create_timer(3.0).timeout
	if is_inside_tree():
		go.visible = true
		KidUI.breathe(go, 0.03, 1.6)


## Page 5: the two short tables at the right, the long one at the left. Page 6: its two tables side by side.
func _lay_whole() -> void:
	for one in _cells:
		(one["button"] as Button).queue_free()
	_cells.clear()
	_head.visible = false
	var tables: Array = TABLES[mode]
	var half := PAGE.size.x * 0.5
	var high := (PAGE.size.y + 10.0 - (72.0 if mode == "tan" else 36.0)) / 4.0
	var y := PAGE.position.y - 8.0
	for n in tables.size():
		var left := n == tables.size() - 1
		if left:
			y = PAGE.position.y - 8.0
		var x := PAGE.end.x - (half + 12.0 if left else 0.0)
		var words := make_bangla_label(["টান নেই", "সামান্য টান", "বেশি টান"][n] if mode == "tan" else str(tables[n][0]), 28, Color("0C5A3A"))
		words.position = Vector2(x - half + 12.0, y)
		words.size = Vector2(half - 12.0, 36)
		_root.add_child(words)
		y += 36.0
		var list: Array = tables[n][2]
		var wide := (half - 12.0) / 4.0
		for i in list.size():
			if not str(list[i]).is_empty():
				_cells.append(_cell(_cells.size(), str(list[i]), Rect2(x - wide * (i % 4 + 1) + 4.0, y + high * (i / 4) + 3.0, wide - 8.0, high - 6.0)))
				if _cells[-1].has("pull"):
					(_cells[-1]["pull"] as Pull).grown = 1.0
		y += high * ceili(list.size() / 4.0)


## fill: this letter's box is empty now, and three letters wait below the page.
func _open_hole(ask: String) -> void:
	for one in _tiles:
		(one["button"] as Button).queue_free()
	_tiles.clear()
	_hole = _cells.find_custom(func(one: Dictionary) -> bool: return one["what"] == ask)
	(_cells[_hole]["label"] as Control).visible = false
	_dress(_cells[_hole], "empty")
	KidUI.breathe(_cells[_hole]["button"], 0.05, 1.2)
	var out: Array[String] = [ask]
	for other in Mastery.confusable(ask, _pool):
		if out.size() < 2 and _fits_choice(other, out):
			out.append(other)
	var rest: Array = MIXED[which].duplicate()
	rest.shuffle()
	for other: String in rest:
		if out.size() < 3 and _fits_choice(other, out):
			out.append(other)
	out.shuffle()
	for i in out.size():
		var button := Button.new()
		button.focus_mode = Control.FOCUS_NONE
		button.size = Vector2(150, 92)
		button.position = Vector2(PAGE.get_center().x + (1 - i) * 190.0 - 75.0, PAGE.end.y - 86.0)
		button.pivot_offset = button.size * 0.5
		button.add_child(make_letter(letter_text(out[i]), button.size * 0.5, button.size * Vector2(0.6, 0.74)))
		button.pressed.connect(_drop.bind(i))
		_root.add_child(button)
		var one := {"id": out[i], "button": button}
		_dress(one, "plain")
		KidUI.pop_in(button)
		_tiles.append(one)


func _drop(i: int) -> void:
	if _round_locked or _too_early() or i >= _tiles.size():
		return
	var button: Button = _tiles[i]["button"]
	if not _answer(str(_tiles[i]["id"])):
		_shake(button)
		return
	ListenManager.play_letter_sound(str(_tiles[i]["id"]))
	var cell: Dictionary = _cells[_hole]
	var to: Vector2 = (cell["button"] as Button).position + (cell["button"] as Button).size * 0.5 - button.size * 0.5
	var fly := create_tween()
	fly.tween_property(button, "position", to, 0.45).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		button.visible = false
		(cell["label"] as Control).visible = true
		_gild(cell))
	fly.tween_interval(0.9)
	fly.tween_callback(_round_done)


func _gild(one: Dictionary) -> void:
	one["done"] = true
	_dress(one, "gold")
	var button: Button = one["button"]
	_joy_at(button.position + button.size * 0.5)
	var beat := create_tween()
	beat.tween_property(button, "scale", Vector2.ONE * 1.12, 0.12)
	beat.tween_property(button, "scale", Vector2.ONE, 0.2)


func _shake(button: Control) -> void:
	var no := create_tween()
	for a: float in [0.06, -0.06, 0.03, 0.0]:
		no.tween_property(button, "rotation", a, 0.07)


func _touch(i: int) -> void:
	var one: Dictionary = _cells[i]
	if _free:
		_doel.call("hush")
		if mode == "dots":
			VoiceLinesScript.play("dot_" + str(one["what"]))
		else:
			ListenManager.play_letter_sound(str(one["what"]))
			_grow(one)
		_joy_at((one["button"] as Button).position + (one["button"] as Button).size * 0.5)
		return
	if mode == "read":
		_read(i)
		return
	if _round_locked or _current.is_empty() or mode == "fill" or _too_early():
		return
	var ask := str(_current["correct"])
	if mode in ["tan", "six"]:
		ListenManager.play_letter_sound(str(one["what"]))
		_grow(one)
		if one["done"]:
			return
		_gild(one)
		Mastery.record(str(one["what"]), Mastery.SKILL_PRACTICE, true, false, "", true, activity_id, false)
		_round_started = _clock
		_left -= 1
		_next_group()
		if _left <= 0:
			_answer(ask)
			get_tree().create_timer(2.2).timeout.connect(_round_done)
		return
	if mode in ["find", "hard"]:
		if not _answer(str(one["what"])):
			_shake(one["button"])
			return
		ListenManager.play_letter_sound(ask)
		_gild(one)
		get_tree().create_timer(1.3).timeout.connect(_round_done)
		return
	if one["done"]:
		return
	if not _fits(str(one["what"]), ask):
		_answer("no")
		_shake(one["button"])
		return
	_gild(one)
	AudioManager.play_coin_sound()
	_round_started = _clock   # (still at it: no help is offered)
	_left -= 1
	if _left <= 0:
		_answer(ask)
		get_tree().create_timer(1.6).timeout.connect(_round_done)


# =============================================================================
# Reading by oneself
# =============================================================================

func _shine() -> void:
	_heard = false
	_dress(_cells[_at], "glow")
	KidUI.breathe(_cells[_at]["button"], 0.06, 1.1)


## The child has said it and wants to hear it. Whether it was right it hears itself: nothing is written down.
func _read(i: int) -> void:
	if i != _at or _heard:
		if i < _at:   # one that was read may be heard again
			ListenManager.play_letter_sound(str(_cells[i]["what"]))
		return
	_heard = true
	_round_started = _clock
	ListenManager.play_letter_sound(str(_cells[i]["what"]))
	Mastery.record(str(_cells[i]["what"]), Mastery.SKILL_PRACTICE, true, false, "", true, activity_id, false)
	_dress(_cells[i], "gold")
	(_cells[i]["button"] as Button).scale = Vector2.ONE
	await get_tree().create_timer(0.95).timeout
	if not is_inside_tree():
		return
	_at += 1
	if _at < _cells.size():
		_shine()
		return
	_round_locked = true
	_doel.call("say", "page_read_done", "", 3.4)
	await get_tree().create_timer(3.2).timeout
	if is_inside_tree():
		_round_done()



## Doel points at one that is still missing.
func _choice_control(id: String) -> Control:
	if mode == "fill":
		for one in _tiles:
			if str(one["id"]) == id:
				return one["button"]
		return null
	for one in _cells:
		if (one["button"] as Button).visible and not one["done"] and _fits(str(one["what"]), id):
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _cells:
		out.append(one["button"])
	return out
