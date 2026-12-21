extends Control
## ParentReport - "শেখার হিসাব", a grown-ups' page opened from the stage map.
##
## A small multiplication question keeps children out (same idea as the
## Settings unlock). Then it shows how far the child has come: stages done,
## stars, letters learned, the letters that need more practice and the ones
## they know well, and every letter with how often it was picked right.
## Counts come from finished levels (ListenManager letter stats).
## Top right: "খেলার সময়", the play time before the calm goodbye card
## (10 / 15 / 20 minutes or no limit; a bit shorter at night).

const KidUI = preload("res://scripts/ui/kid_ui.gd")

const BASE_SIZE := Vector2(1600.0, 900.0)
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const COL_DARK_GREEN := Color("1E5128")
const COL_TEXT_SOFT := Color("5F604F")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOOD := Color("3CA55C")
const COL_OK := Color("E3A41E")
const COL_WEAK := Color("D9534F")
const COL_NONE := Color("B8B4A6")
## A letter counts as learned with at least this many right answers and
## this share of right answers.
const LEARNED_RIGHT: int = 3
const LEARNED_SHARE: float = 0.7
const PlayTime = preload("res://scripts/story/play_time.gd")
const Festival = preload("res://scripts/family/festival.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")

## Opened from the grown-ups' corner, which already asked its question.
var skip_gate: bool = false

var _root: Control
var _gate: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var wash := ColorRect.new()
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	wash.color = Color(0.05, 0.08, 0.04, 0.78)
	add_child(wash)
	_root = Control.new()
	_root.size = BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	resized.connect(_layout)
	_layout()
	if skip_gate:
		_build_report()
	else:
		_build_gate()


# =============================================================================
# Grown-ups' question
# =============================================================================

func _build_gate() -> void:
	var a := randi_range(6, 9)
	var b := randi_range(6, 9)
	var answer := a * b
	var choices: Array[int] = [answer]
	for offset: int in [a, -b, 10, -10, b + 1]:
		var wrong: int = answer + offset
		if wrong > 0 and not choices.has(wrong) and choices.size() < 3:
			choices.append(wrong)
	choices.shuffle()

	_gate = Panel.new()
	_gate.position = Vector2(500, 250)
	_gate.size = Vector2(600, 380)
	_gate.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 5, 30))
	_root.add_child(_gate)

	var heading := _make_bangla_label("বড়দের জন্য", 34, COL_DARK_GREEN)
	heading.position = Vector2(0, 26)
	heading.size = Vector2(600, 50)
	_gate.add_child(heading)
	var question := _make_bangla_label("%s × %s = কত?" % [_bn(a), _bn(b)], 44, COL_DARK_GREEN)
	question.position = Vector2(0, 92)
	question.size = Vector2(600, 64)
	_gate.add_child(question)
	for i in choices.size():
		var choice: int = choices[i]
		var btn := _make_button(_bn(choice), 36, Vector2(150, 80))
		btn.position = Vector2(55 + 170 * i, 184)
		btn.pressed.connect(_on_gate_choice.bind(choice == answer))
		_gate.add_child(btn)
	var cancel := _make_button("বাতিল", 26, Vector2(180, 60))
	cancel.position = Vector2(210, 294)
	cancel.pressed.connect(_close)
	_gate.add_child(cancel)


func _on_gate_choice(is_right: bool) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if not is_right:
		_close()
		return
	_gate.queue_free()
	_gate = null
	_build_report()


# =============================================================================
# Report
# =============================================================================

func _build_report() -> void:
	var panel := Panel.new()
	panel.position = Vector2(50, 24)
	panel.size = Vector2(1500, 852)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 6, 34))
	_root.add_child(panel)

	var title := _make_bangla_label("শেখার হিসাব", 42, COL_DARK_GREEN)
	title.position = Vector2(100, 36)
	title.size = Vector2(560, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_root.add_child(title)
	var back := KidUI.make_close_button(68.0)
	back.position = Vector2(1456, 36)
	back.pressed.connect(_close)
	_root.add_child(back)

	var time_button := _make_button("", 22, Vector2(300, 60))
	time_button.position = Vector2(1130, 40)
	time_button.text = "খেলার সময়: %s" % PlayTime.get_option_label(PlayTime.get_limit_minutes())
	time_button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		PlayTime.cycle_limit()
		time_button.text = "খেলার সময়: %s" % PlayTime.get_option_label(PlayTime.get_limit_minutes()))
	_root.add_child(time_button)

	# Festivals follow the phone's date. Grown-ups can preview one here, or
	# turn festivals off.
	var festival_button := _make_button("", 22, Vector2(400, 60))
	festival_button.position = Vector2(710, 40)
	festival_button.text = "উৎসব: %s" % Festival.get_override_label(Festival.get_override())
	festival_button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		festival_button.text = "উৎসব: %s" % Festival.get_override_label(Festival.cycle_override()))
	_root.add_child(festival_button)

	var detail_button := _make_button("প্রতিটা হরফের হিসাব", 22, Vector2(300, 60))
	detail_button.name = "MasteryButton"
	detail_button.position = Vector2(390, 40)
	detail_button.pressed.connect(_open_mastery)
	_root.add_child(detail_button)
	# The simple summary opens first: what to do today, in a few lines.
	_open_summary.call_deferred()

	var stats: Dictionary = ListenManager.get_letter_stats()
	var letters: Array[Dictionary] = ListenManager.get_all_letters()
	var learned: int = 0
	var rows: Array[Dictionary] = []
	for entry in letters:
		var id: String = str(entry.get("id", ""))
		var s: Variant = stats.get(id, {})
		var right: int = int((s as Dictionary).get("right", 0)) if s is Dictionary else 0
		var wrong: int = int((s as Dictionary).get("wrong", 0)) if s is Dictionary else 0
		var total: int = right + wrong
		var share: float = float(right) / float(total) if total > 0 else 0.0
		if right >= LEARNED_RIGHT and share >= LEARNED_SHARE:
			learned += 1
		rows.append({"entry": entry, "right": right, "wrong": wrong, "total": total, "share": share})

	var stages_done: int = 0
	var stars: int = 0
	for stage in range(1, ListenManager.get_stage_count() + 1):
		if ListenManager.is_stage_complete(stage):
			stages_done += 1
		stars += ListenManager.get_stage_stars(stage)
	var max_stars: int = ListenManager.get_stage_count() * ListenManager.get_level_count() * 3

	# Three big numbers.
	var facts: Array = [
		["স্টেজ শেষ", "%s / %s" % [_bn(stages_done), _bn(ListenManager.get_stage_count())]],
		["তারা", "%s / %s" % [_bn(stars), _bn(max_stars)]],
		["শেখা অক্ষর", "%s / ২৮" % _bn(learned)],
	]
	for i in facts.size():
		var box := Panel.new()
		box.position = Vector2(110 + 470 * i, 112)
		box.size = Vector2(440, 110)
		box.add_theme_stylebox_override("panel", _make_style(Color("F3E6C4"), Color(COL_PANEL_LINE, 0.5), 2, 22))
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(box)
		var value := _make_bangla_label(str(facts[i][1]), 44, COL_DARK_GREEN)
		value.position = Vector2(0, 8)
		value.size = Vector2(440, 60)
		box.add_child(value)
		var label := _make_bangla_label(str(facts[i][0]), 24, COL_TEXT_SOFT)
		label.position = Vector2(0, 66)
		label.size = Vector2(440, 36)
		box.add_child(label)

	# Needs practice: most misses first, at least one miss.
	var weak: Array = rows.filter(func(r: Dictionary) -> bool: return int(r["wrong"]) > 0 and float(r["share"]) < 0.8)
	weak.sort_custom(func(x: Dictionary, y: Dictionary) -> bool:
		if float(x["share"]) == float(y["share"]):
			return int(x["wrong"]) > int(y["wrong"])
		return float(x["share"]) < float(y["share"]))
	var strong: Array = rows.filter(func(r: Dictionary) -> bool: return int(r["right"]) >= LEARNED_RIGHT and float(r["share"]) >= 0.8)
	strong.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return int(x["right"]) > int(y["right"]))
	_add_letter_row("আরও অনুশীলন দরকার", weak.slice(0, 7), COL_WEAK, "এখনও কোনো ভুল জমেনি", Vector2(110, 244))
	_add_letter_row("ভালো পারে", strong.slice(0, 7), COL_GOOD, "আরও কয়েকটা লেভেল খেললে দেখা যাবে", Vector2(820, 244))

	# Every letter, right to left, coloured by how often it was right.
	var all_title := _make_bangla_label("সব অক্ষর (ঠিক / মোট)", 26, COL_DARK_GREEN)
	all_title.position = Vector2(110, 440)
	all_title.size = Vector2(640, 40)
	all_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_root.add_child(all_title)
	var teacher := Certificates.get_teacher_stats()
	var family_line := _make_bangla_label("পরিবারের সাথে: শিক্ষক হয়ে %s বার (%sটা অক্ষর) · ঘরে খুঁজে পেয়েছে %sটা" % [
		_bn(int(teacher["sessions"])), _bn(int(teacher["letters"])), _bn(HomeHunt.get_found_count())], 22, COL_TEXT_SOFT)
	family_line.position = Vector2(750, 444)
	family_line.size = Vector2(740, 36)
	family_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_root.add_child(family_line)
	var columns: int = 14
	var cell := Vector2(98, 150)
	for i in rows.size():
		var r: Dictionary = rows[i]
		var col: int = columns - 1 - (i % columns)
		var row: int = i / columns
		var color: Color = COL_NONE
		if int(r["total"]) > 0:
			color = COL_GOOD if float(r["share"]) >= 0.8 else (COL_OK if float(r["share"]) >= 0.5 else COL_WEAK)
		var tile := Panel.new()
		tile.position = Vector2(118 + col * cell.x, 486 + row * (cell.y + 10))
		tile.size = cell - Vector2(8, 0)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_theme_stylebox_override("panel", _make_style(Color(color, 0.18), color, 3, 16))
		_root.add_child(tile)
		var glyph := _make_arabic_label(str((r["entry"] as Dictionary).get("letter", "")), 52)
		glyph.position = Vector2(0, 4)
		glyph.size = Vector2(cell.x - 8, 80)
		tile.add_child(glyph)
		var count_text := "%s / %s" % [_bn(int(r["right"])), _bn(int(r["total"]))] if int(r["total"]) > 0 else "—"
		var count := _make_bangla_label(count_text, 22, COL_DARK_GREEN)
		count.position = Vector2(0, 86)
		count.size = Vector2(cell.x - 8, 30)
		tile.add_child(count)
		var name_label := _make_bangla_label(str((r["entry"] as Dictionary).get("bangla", "")), 16, COL_TEXT_SOFT)
		name_label.position = Vector2(0, 114)
		name_label.size = Vector2(cell.x - 8, 28)
		tile.add_child(name_label)

	var tip_text := "লাল অক্ষরগুলো শিশুর সাথে মুখে মুখে বলুন। হরফের রাজ্যে মিশন %s / %s · আজ রিভিশনের হরফ %s টা" % [
		_bn(Journey.done_count("letters")), _bn(Curriculum.MISSIONS.size()), _bn(Mastery.due_letters().size())]
	if Journey.done_count("joined") > 0:
		# Every World the child has started: missions passed, items due today.
		var parts: Array[String] = []
		var short := {"letters": "হরফ", "joined": "রূপ", "muqattaat": "রহস্য", "harakat": "হরকত",
			"tanween": "তানবীন", "mashq_harakat": "শব্দ", "khari": "খাড়া হরকত"}
		var due_parts: Array[String] = []
		for w in Curriculum.MISSION_WORLDS:
			if w != "letters" and Journey.done_count(w) == 0 and not Journey.world_unlocked(w):
				continue
			parts.append("%s %s / %s" % [str(Curriculum.world(w).get("name", "")), _bn(Journey.done_count(w)), _bn(Curriculum.missions_of(w).size())])
			due_parts.append("%s %s" % [str(short[w]), _bn(Mastery.due_letters(-999999, w).size())])
		tip_text = "%s · রিভিশন: %s" % [" · ".join(parts), ", ".join(due_parts)]
	var tip := _make_bangla_label(tip_text, 22, COL_TEXT_SOFT)
	tip.position = Vector2(110, 818)
	tip.size = Vector2(1120, 40)
	_root.add_child(tip)
	var summary_button := _make_button("সহজ সারাংশ", 22, Vector2(230, 52))
	summary_button.name = "SummaryButton"
	summary_button.position = Vector2(1250, 808)
	summary_button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_open_summary())
	_root.add_child(summary_button)


## The simple summary (opens first): how many letters are known well, which
## need practice, the pair the child mixes up most, right answers alone vs
## with help, one suggested activity for today, and the pronunciation check
## (a grown-up plays a letter, the child says it, the grown-up marks it).
func _open_summary() -> void:
	var layer := Control.new()
	layer.name = "SummaryPage"
	layer.size = BASE_SIZE
	_root.add_child(layer)
	var panel := Panel.new()
	panel.size = Vector2(1500, 852)
	panel.position = Vector2(50, 24)
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 6, 34))
	layer.add_child(panel)
	var title := _make_bangla_label("আজকের সহজ সারাংশ", 38, COL_DARK_GREEN)
	title.position = Vector2(100, 40)
	title.size = Vector2(700, 56)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	layer.add_child(title)
	var more := _make_button("পুরো হিসাব দেখুন", 22, Vector2(260, 60))
	more.name = "FullReport"
	more.position = Vector2(1170, 40)
	more.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		layer.queue_free())
	layer.add_child(more)
	var y := 120.0
	for line in summary_lines():
		var row := _make_bangla_label("•  " + str(line), 27, COL_DARK_GREEN)
		row.position = Vector2(110, y)
		row.size = Vector2(1360, 46)
		row.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		layer.add_child(row)
		y += 54.0
	_build_pron_check(layer, y + 16.0)


## The summary as plain lines (also read by the tests).
static func summary_lines() -> Array[String]:
	var good := 0
	var weak: Array[String] = []
	var helped := Vector2i.ZERO
	var best_pair := ["", "", 0]
	var pron_todo := 0
	for entry: Dictionary in ListenManager.get_all_letters():
		var id := str(entry["id"])
		var st := Mastery.state(id)
		if st == Mastery.STATE_GOOD or st == Mastery.STATE_MASTERED:
			good += 1
		elif st == Mastery.STATE_WEAK:
			weak.append(id)
		helped += Mastery.alone_and_helped(id)
		var conf: Variant = Mastery.get_record(id).get("conf", {})
		if conf is Dictionary:
			for other in (conf as Dictionary).keys():
				if int(conf[other]) > int(best_pair[2]):
					best_pair = [id, str(other), int(conf[other])]
		if Mastery.pron(id).is_empty() and Mastery.attempts(id) > 0:
			pron_todo += 1
	var out: Array[String] = []
	out.append("২৮টির মধ্যে %sটি হরফ ভালোভাবে চেনে।" % _bn_static(good))
	if weak.is_empty():
		out.append("এখন কোনো হরফে বাড়তি অনুশীলন লাগছে না।")
	else:
		out.append("%sটি হরফে আরও অনুশীলন দরকার: %s" % [_bn_static(weak.size()), ", ".join(weak.slice(0, 6).map(func(i: String) -> String: return str(ListenManager.get_letter(i).get("bangla", ""))))])
	if int(best_pair[2]) >= 2:
		out.append("%s আর %s মাঝেমধ্যে গুলিয়ে ফেলছে।" % [str(ListenManager.get_letter(str(best_pair[0])).get("bangla", "")), str(ListenManager.get_letter(str(best_pair[1])).get("bangla", ""))])
	out.append("নিজে নিজে ঠিক: %s বার, দোয়েলের সাহায্যে ঠিক: %s বার।" % [_bn_static(helped.x), _bn_static(helped.y)])
	out.append("আজকের প্রস্তাবিত অনুশীলন: %s" % suggested_activity(weak, str(best_pair[0]), str(best_pair[1])))
	out.append("উচ্চারণের যাচাই বাকি: %sটি হরফ (নিচে দেখুন)।" % _bn_static(pron_todo) if pron_todo > 0 else "উচ্চারণ যাচাই: যে হরফগুলো খেলেছে সবগুলো দেখা হয়েছে।")
	return out


## One activity for today: the dot game when the mix-up is between dot
## sisters (ب ت ث...), else a game the weak letters were not found in yet.
static func suggested_activity(weak: Array[String], a: String, b: String) -> String:
	var dots = load("res://scripts/learning/activities/letter_dots.gd")
	if not a.is_empty() and dots.SHAPES.has(a) and dots.SHAPES.has(b) and str(dots.SHAPES[a][0]) == str(dots.SHAPES[b][0]):
		return str(Curriculum.ACTIVITY_NAMES["dots"])
	if weak.is_empty():
		var next := Journey.next_mission_id(Journey.current_world())
		return "পরের মিশন: %s" % str(Curriculum.mission(next).get("title", "")) if not next.is_empty() else "পছন্দের যেকোনো খেলা"
	var used := {}
	for id in weak:
		for act in Mastery.activities_of(id):
			used[str(act)] = true
	for act in Curriculum.REVISION_ACTIVITIES:
		if not used.has(act):
			return str(Curriculum.ACTIVITY_NAMES.get(act, act))
	return str(Curriculum.ACTIVITY_NAMES["detective"])


static func _bn_static(value: int) -> String:
	var digits := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
	var out := ""
	for ch in str(value):
		out += digits[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


## Pronunciation check: tiles for the letters the child has played. A grown-
## up taps ▶ to hear the letter, the child says it, and the grown-up taps the
## tile to mark it (যাচাই বাকি -> শুদ্ধ বলে -> উচ্চারণ অনুশীলন).
func _build_pron_check(layer: Control, top: float) -> void:
	var head := _make_bangla_label("উচ্চারণ যাচাই (শিশু নিজে বলবে, আপনি কানে শুনে চিহ্ন দিন)", 24, COL_TEXT_SOFT)
	head.position = Vector2(110, top)
	head.size = Vector2(1360, 40)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	layer.add_child(head)
	var played: Array[String] = []
	for entry: Dictionary in ListenManager.get_all_letters():
		if Mastery.attempts(str(entry["id"])) > 0:
			played.append(str(entry["id"]))
	if played.is_empty():
		var none := _make_bangla_label("আগে কয়েকটা মিশন খেললে এখানে হরফগুলো আসবে।", 22, COL_TEXT_SOFT)
		none.position = Vector2(110, top + 50)
		none.size = Vector2(1360, 40)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		layer.add_child(none)
		return
	var cell := Vector2(132, 140)
	for i in mini(played.size(), 20):
		var id := played[i]
		var tile := Button.new()
		tile.name = "Pron_" + id
		tile.position = Vector2(110 + (i % 10) * (cell.x + 6), top + 48 + (i / 10) * (cell.y + 8))
		tile.size = cell
		tile.focus_mode = Control.FOCUS_NONE
		_style_pron_tile(tile, id)
		tile.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			var order := ["", "ok", "practice"]
			Mastery.set_pron(id, str(order[(order.find(Mastery.pron(id)) + 1) % order.size()]))
			_style_pron_tile(tile, id))
		layer.add_child(tile)
		var glyph := _make_arabic_label(str(ListenManager.get_letter(id).get("letter", "")), 46)
		glyph.position = Vector2(6, 4)
		glyph.size = Vector2(76, 70)
		glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(glyph)
		var play := _make_button("▶", 18, Vector2(44, 44))
		play.position = Vector2(cell.x - 52, 8)
		play.pressed.connect(func() -> void: ListenManager.play_letter_sound(id))
		tile.add_child(play)


func _style_pron_tile(tile: Button, id: String) -> void:
	var state := Mastery.pron(id)
	var color := COL_NONE if state.is_empty() else (COL_GOOD if state == "ok" else COL_WEAK)
	for st in ["normal", "hover", "pressed"]:
		tile.add_theme_stylebox_override(st, _make_style(Color(color, 0.18), color, 3, 16))
	var status := tile.get_node_or_null("Status") as Label
	if status == null:
		status = _make_bangla_label("", 18, COL_DARK_GREEN)
		status.name = "Status"
		status.position = Vector2(0, tile.size.y - 50)
		status.size = Vector2(tile.size.x, 44)
		status.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(status)
	status.text = str(Mastery.PRON_NAMES.get(state, ""))


## Every letter in detail (from the Learning World's records): how well it
## is known, heard and seen right / wrong, how often Doel helped, the
## letter it is mixed up with most, and when it comes back for revision.
func _open_mastery() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var layer := Control.new()
	layer.name = "MasteryPage"
	layer.size = BASE_SIZE
	_root.add_child(layer)
	var panel := Panel.new()
	panel.size = Vector2(1500, 852)
	panel.position = Vector2(50, 24)
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_PANEL_LINE, 6, 34))
	layer.add_child(panel)
	var title := _make_bangla_label("প্রতিটা হরফের হিসাব", 36, COL_DARK_GREEN)
	title.position = Vector2(100, 40)
	title.size = Vector2(700, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	layer.add_child(title)
	var back := KidUI.make_close_button(64.0)
	back.position = Vector2(1456, 36)
	back.pressed.connect(layer.queue_free)
	layer.add_child(back)
	var head := ["হরফ", "অবস্থা", "দক্ষতা", "ঠিক/ভুল", "নিজে/সাহায্যে", "উচ্চারণ", "গুলিয়ে ফেলে", "আবার আসবে"]
	var widths := [60, 112, 72, 110, 110, 54, 82, 100]
	var today := Mastery.today()
	for half in 2:
		var x0 := 84.0 + 722.0 * float(half)
		var x := x0
		for c in head.size():
			var h := _make_bangla_label(str(head[c]), 15, COL_TEXT_SOFT)
			h.position = Vector2(x, 100)
			h.size = Vector2(float(widths[c]), 30)
			layer.add_child(h)
			x += float(widths[c])
		for r in 14:
			var index := half * 14 + r
			var entry: Dictionary = ListenManager.get_all_letters()[index]
			var id := str(entry["id"])
			var rec := Mastery.get_record(id)
			var due_text := "—"
			if not rec.is_empty() and not (rec.get("recent", []) as Array).is_empty():
				var days := int(rec.get("due", today)) - today
				due_text = "আজ" if days <= 0 else "%s দিন পর" % _bn(days)
			var mix := Mastery.top_confusion(id)
			var cells := [
				str(entry["letter"]), Mastery.state_name(id), "%s%%" % _bn(Mastery.score(id)),
				"%s / %s" % [_bn(int(rec.get("ar", 0)) + int(rec.get("vr", 0))), _bn(int(rec.get("aw", 0)) + int(rec.get("vw", 0)))],
				"%s / %s" % [_bn(Mastery.alone_and_helped(id).x), _bn(Mastery.alone_and_helped(id).y)],
				str(Mastery.PRON_NAMES.get(Mastery.pron(id), "")),
				str(ListenManager.get_letter(mix).get("letter", "—")) if not mix.is_empty() else "—",
				due_text,
			]
			x = x0
			var y := 134.0 + 50.0 * float(r)
			if r % 2 == 0:
				var stripe := ColorRect.new()
				stripe.color = Color(0.6, 0.5, 0.3, 0.08)
				stripe.position = Vector2(x0 - 6, y)
				stripe.size = Vector2(706, 48)
				stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
				layer.add_child(stripe)
			for c in cells.size():
				var label: Label = _make_arabic_label(str(cells[c]), 34) if c == 0 or c == 6 and str(cells[c]) != "—" else _make_bangla_label(str(cells[c]), 19, COL_DARK_GREEN)
				label.position = Vector2(x, y)
				label.size = Vector2(float(widths[c]), 46)
				layer.add_child(label)
				x += float(widths[c])
	var note := _make_bangla_label("দক্ষতা: শেষ ১০টা প্রথম চেষ্টা (দোয়েলের ইশারা ছাড়া)। \"পাকা\" হতে দুটো আলাদা খেলায় আর দুটো আলাদা দিনে নিজে নিজে ঠিক হতে হয়। উচ্চারণ বড়রা কানে শুনে ঠিক করেন।", 18, COL_TEXT_SOFT)
	note.position = Vector2(90, 838)
	note.size = Vector2(1420, 30)
	layer.add_child(note)


func _add_letter_row(heading: String, items: Array, color: Color, empty_text: String, at: Vector2) -> void:
	var title := _make_bangla_label(heading, 26, color.darkened(0.2))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.position = at
	title.size = Vector2(670, 40)
	_root.add_child(title)
	if items.is_empty():
		var none := _make_bangla_label(empty_text, 22, COL_TEXT_SOFT)
		none.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		none.position = at + Vector2(0, 60)
		none.size = Vector2(670, 40)
		_root.add_child(none)
		return
	for i in items.size():
		var r: Dictionary = items[i]
		var chip := Panel.new()
		chip.position = at + Vector2(i * 94, 46)
		chip.size = Vector2(86, 128)
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_theme_stylebox_override("panel", _make_style(Color(color, 0.15), color, 3, 16))
		_root.add_child(chip)
		var glyph := _make_arabic_label(str((r["entry"] as Dictionary).get("letter", "")), 50)
		glyph.position = Vector2(0, 2)
		glyph.size = Vector2(86, 78)
		chip.add_child(glyph)
		var count := _make_bangla_label("✓%s ✗%s" % [_bn(int(r["right"])), _bn(int(r["wrong"]))], 20, COL_DARK_GREEN)
		count.position = Vector2(0, 84)
		count.size = Vector2(86, 32)
		chip.add_child(count)


# =============================================================================
# Helpers
# =============================================================================

func _layout() -> void:
	if _root == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_root.scale = Vector2(scale_value, scale_value)
	_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _make_bangla_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _make_arabic_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", COL_DARK_GREEN)
	return label


func _make_button(text: String, font_size: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	KidUI.apply_candy_style(button, COL_BUTTON, 20)
	return button


func _make_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	return style


func _bn(value: int) -> String:
	var out := ""
	for ch in str(value):
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
