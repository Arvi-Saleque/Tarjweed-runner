extends "res://scripts/ui/mini_games/mini_game.gd"
## কায়দার পাতা (levels 1.16, 1.18, 1.19) - a large open page of the Qaida in the maktab, its boxes read from the
## right. The page is the same as in the book; what is done with it changes (mode):
##   dots   the boxes hold only nuktas, above or below a line: "two above" - touch them all (page 3)
##   sort   letters: first all with a nukta are touched, then all without (page 6)
##   find   a letter is heard, it is somewhere on the page (page 7)
##   fill   some boxes are empty; a letter is heard and goes there from below (page 7)
##   hard   the eight letters this child finds hardest (Mastery), large: heard and found, each once
##   read   box after box shines: the child says it itself, then touches it and hears whether it was so (page 7)
## In dots and sort a wrong box only shakes. Nothing is timed.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const Store = preload("res://scripts/learning/activities/ant_store.gd")
## How many, above (a) or below (b); as the book has them.
const DOTS: Array[String] = ["1b", "2a", "1a", "2b", "1b", "2a", "3a", "1b", "3a", "1a", "1b", "2a", "2a", "2b", "1a", "3a", "1b", "2a", "3a", "2b"]
const MIXED := [
	["12_sin", "03_ta", "17_zaa", "22_kaf", "05_jim", "28_ya", "18_ain", "23_lam", "27_ha", "01_alif", "13_shin", "08_dal", "29_hamza", "06_hha", "14_sad", "09_dhal", "24_mim", "19_ghain",
		"26_waw", "20_fa", "25_nun", "02_ba", "15_dad", "10_ra", "07_kha", "16_taa", "11_zay", "21_qaf", "04_tha"],
	["05_jim", "14_sad", "24_mim", "18_ain", "03_ta", "10_ra", "27_ha", "04_tha", "17_zaa", "13_shin", "09_dhal", "19_ghain", "23_lam", "16_taa", "08_dal", "20_fa", "12_sin", "29_hamza",
		"15_dad", "07_kha", "21_qaf", "02_ba", "26_waw", "11_zay", "06_hha", "22_kaf", "28_ya", "25_nun", "01_alif"],
]
const PAGE := Rect2(300, 292, 1000, 566)
const LINES := {"dots": {"1a": "page_1a", "1b": "page_1b", "2a": "page_2a", "2b": "page_2b", "3a": "page_3a"}, "sort": {"with": "page_with", "bare": "page_bare"}}

var mode: String = "find"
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


func _ready() -> void:
	game_title = "কায়দার পাতা"
	if activity_id.begins_with("page_"):   # (page_dots, page_sort ...: the step says what is done with the page)
		mode = activity_id.trim_prefix("page_")
	match mode:
		"dots":
			for id: String in LINES["dots"]:
				asks[id] = LINES["dots"][id]
			rounds_total = 5
		"sort":
			asks = (LINES["sort"] as Dictionary).duplicate()
			rounds_total = 2
		"find":
			rounds_total = 10
		"fill":
			rounds_total = 8
		"hard":
			_mine.assign(MIXED[0])
			_mine.shuffle()
			_mine.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
			_mine.resize(8)
			_mine.shuffle()
			_order = _mine.duplicate()
			_order.shuffle()
			rounds_total = 8
		"read":
			rounds_total = 1
	var keep := rounds_total
	super._ready()
	rounds_total = keep
	_retask({"dots": "শুনে সব ঘর ছোঁও", "sort": "শুনে সব হরফ ছোঁও", "find": "শুনে হরফটা খোঁজো", "fill": "শুনে খালি ঘরে বসাও", "read": "নিজে পড়ো, তারপর ছোঁও", "hard": "শুনে হরফটা খোঁজো"}[mode])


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
	var what: Array = DOTS if mode == "dots" else (_mine if mode == "hard" else MIXED[which])
	var wide := 5 if mode == "dots" else (4 if mode == "hard" else 6)
	var rows := ceili(what.size() / float(wide))
	var size_ := Vector2(PAGE.size.x / wide, (PAGE.size.y - (96.0 if mode == "fill" else 0.0)) / rows)
	for i in what.size():
		var box := Vector2(PAGE.end.x - size_.x * (i % wide + 1), PAGE.position.y + size_.y * (i / wide))   # from the right
		_cells.append(_cell(i, str(what[i]), Rect2(box + Vector2(5, 5), size_ - Vector2(10, 10))))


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
		one["label"] = make_letter(letter_text(what), area.size * 0.5, area.size * Vector2(0.60, 0.70))
		button.add_child(one["label"])
	_dress(one, "plain")
	return one


## plain, gold (done), glow (now), empty
func _dress(one: Dictionary, look: String) -> void:
	var fill: Color = {"plain": Color("FFFDF3"), "gold": Color("FFE9A8"), "glow": Color("DFF3D8"), "empty": Color("EFE3C4")}[look]
	var rim: Color = {"plain": Color("D9BE7C"), "gold": Color("E0A62B"), "glow": Color("2F8F4A"), "empty": Color("C9A75A")}[look]
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		(one["button"] as Button).add_theme_stylebox_override(state, make_style(fill, rim, 6 if look == "glow" else 3, 14))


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
			return ["1a", "1b", "2a", "2b", "3a"][_round - 1]
		"sort":
			return ["with", "bare"][_round - 1]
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


func _fits(what: String, ask: String) -> bool:
	match ask:
		"with":
			return Store._dotted(what)
		"bare":
			return not Store._dotted(what)
	return what == ask


func _start_round(question: Dictionary) -> void:
	var ask := str(question["correct"])
	match mode:
		"dots", "sort":
			_left = _cells.filter(func(one: Dictionary) -> bool: return not one["done"] and _fits(one["what"], ask)).size()
		"fill":
			_open_hole(ask)
		"read":
			_at = 0
			_shine()


func _say_current() -> void:
	if mode != "read":
		super._say_current()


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
	if mode == "read":
		_read(i)
		return
	if _round_locked or _current.is_empty() or mode == "fill" or _too_early():
		return
	var ask := str(_current["correct"])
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
	if mode == "sort":
		ListenManager.play_letter_sound(str(one["what"]))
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
		if not one["done"] and _fits(str(one["what"]), id):
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _cells:
		out.append(one["button"])
	return out
