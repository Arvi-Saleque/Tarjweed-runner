extends "res://scripts/learning/activities/tap_activity.gd"
## নুকতা বসাও (letter-dot builder) - many Arabic letters share one body and
## differ only by their dots (ب ت ث, ج ح خ, د ذ ...). A letter plays; the
## slate shows its body without dots, and the child picks the card with the
## right dots. The dots fly onto the body and the whole letter appears.
## Only letters with a dotted family take part; the cards offer the
## family's other dot patterns (and an empty card), so the choice is about
## the dots and nothing else.

## letter id -> [body without dots, dot pattern] (see ActivityArt.dot_pattern)
const SHAPES := {
	"02_ba": ["\u066E", "1b"], "03_ta": ["\u066E", "2a"], "04_tha": ["\u066E", "3a"],
	"25_nun": ["\u06BA", "1a"], "28_ya": ["\u0649", "2b"],
	"05_jim": ["\u062D", "1m"], "06_hha": ["\u062D", "none"], "07_kha": ["\u062D", "1a"],
	"08_dal": ["\u062F", "none"], "09_dhal": ["\u062F", "1a"],
	"10_ra": ["\u0631", "none"], "11_zay": ["\u0631", "1a"],
	"12_sin": ["\u0633", "none"], "13_shin": ["\u0633", "3a"],
	"14_sad": ["\u0635", "none"], "15_dad": ["\u0635", "1a"],
	"16_taa": ["\u0637", "none"], "17_zaa": ["\u0637", "1a"],
	"18_ain": ["\u0639", "none"], "19_ghain": ["\u0639", "1a"],
	"20_fa": ["\u06A1", "1a"], "21_qaf": ["\u066F", "2a"],
}
const PATTERNS: Array[String] = ["none", "1a", "2a", "3a", "1b", "2b"]
const FAKE := "dots:"

var _slate_text: String = ""
var _solved: float = 0.0
var _built: int = 0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "নুকতা বসাও"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _build_scene() -> void:
	# Only letters with a dotted family; at least ب and ت.
	var keep: Array[String] = []
	for id in _pool:
		if SHAPES.has(id):
			keep.append(id)
	if keep.size() < 2:
		for id in ["02_ba", "03_ta"]:
			if not keep.has(id):
				keep.append(id)
	_pool = keep
	super._build_scene()


func _pattern_of(id: String) -> String:
	if id.begins_with(FAKE):
		return id.substr(FAKE.length())
	return str((SHAPES.get(id, ["", "none"]) as Array)[1])


func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var body := str((SHAPES[correct_id] as Array)[0])
	var choices: Array[String] = [correct_id]
	var used: Array[String] = [_pattern_of(correct_id)]
	count = maxi(2, count)
	# Real letters with the same body first (their dots are the real choice).
	for id in SHAPES.keys():
		if choices.size() >= count:
			break
		var pattern := _pattern_of(str(id))
		if str((SHAPES[id] as Array)[0]) == body and not used.has(pattern):
			choices.append(str(id))
			used.append(pattern)
	var fill := PATTERNS.duplicate()
	fill.shuffle()
	for pattern in fill:
		if choices.size() >= count:
			break
		if not used.has(pattern):
			choices.append(FAKE + pattern)
			used.append(pattern)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


func _start_round(question: Dictionary) -> void:
	_solved = 0.0
	_slate_text = str((SHAPES.get(str(question.get("correct", "")), ["", ""]) as Array)[0])
	super._start_round(question)
	for item in _items:
		var label := item.get_node_or_null("Letter")
		if label:
			label.visible = false


func _item_size() -> Vector2:
	return Vector2(220, 200)


func _item_positions(count: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var w := _item_size().x
	var gap := (BASE_SIZE.x - float(count) * w) / float(count + 1)
	for i in count:
		out.append(Vector2(gap + (w + gap) * float(i), 610.0))
	return out


func _draw_backdrop(ci: Control, t: float) -> void:
	ci.draw_rect(Rect2(Vector2.ZERO, BASE_SIZE), Color("F6E7C1"))
	# A maktab wall and a wooden slate.
	ci.draw_rect(Rect2(0, 560, BASE_SIZE.x, 340), Color("C9935A"))
	StoryArt.maktab(ci, Vector2(190, 560), 0.7, true)
	var slate := Rect2(500, 140, 600, 380)
	ci.draw_rect(slate.grow(18), StoryArt.WOOD)
	ci.draw_rect(slate, Color("2F4A3A"))
	var center := slate.get_center() + Vector2(0, 10)
	if _solved > 0.5:
		var full := letter_text(str(_current.get("correct", "")))
		ci.draw_circle(center, 150.0, Color(1, 0.95, 0.6, 0.18 * _solved))
		StoryArt.letter_glyph(ci, full, center, 230.0, Color("FFF3C4"))
	else:
		StoryArt.letter_glyph(ci, _slate_text, center, 230.0, Color(1, 1, 1, 0.92))
		# A soft "?" bubble beside the body (it never shows where the dots go).
		ci.draw_circle(slate.position + Vector2(540, 60), 34.0, Color(1, 1, 1, 0.16 + 0.06 * sin(t * 3.0)))
		StoryArt.draw_text(ci, "?", slate.position + Vector2(528, 76), 44.0, Color(1, 1, 1, 0.8))
	# Letters built so far.
	StoryArt.draw_text(ci, "বানানো হলো: %s" % KidUI.bn(_built), Vector2(1140, 505), 30.0, StoryArt.WOOD_DARK)


func _draw_item(ci: Control, _index: int, letter_id: String, open: float, _t: float) -> void:
	var rect := Rect2(Vector2(10, 10), _item_size() - Vector2(20, 20))
	ci.draw_rect(rect, Color("FFFDF3"))
	ci.draw_rect(rect, Color("9B7445"), false, 4.0)
	if open < 0.5:
		ActivityArt.dot_pattern(ci, rect.get_center() + Vector2(0, 6), 1.3, _pattern_of(letter_id), Color("1E5128"))


func _on_right(index: int) -> void:
	var tween := create_tween()
	tween.tween_property(_items[index], "position", Vector2(690, 260), 0.45).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(_items[index], "modulate:a", 0.0, 0.45)
	tween.tween_property(self, "_solved", 1.0, 0.3)
	tween.tween_callback(func() -> void:
		_built += 1
		ListenManager.play_letter_sound(str(_current.get("correct", ""))))
	tween.tween_interval(1.2)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_built = 0
	super._restart()
