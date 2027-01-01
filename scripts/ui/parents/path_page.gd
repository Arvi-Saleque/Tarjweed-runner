extends "res://scripts/ui/parents/parent_page.gd"
## "শেখার পথ": the three stages, one at a time: how many letters (shapes, murakkab) stand on which of the six steps, and what goes well in which kind of question. The way in the game (levels, stars) stands
## apart, in one line, for stars are no proof of knowing. "সব হরফ দেখুন" leads to every single one.

const Facts = preload("res://scripts/learning/parent_facts.gd")
const AllLessons = preload("res://scripts/ui/parents/all_lessons.gd")
const Positions = preload("res://scripts/learning/isles/mk_positions.gd")
const TAB := Vector2(410, 74)

var world: String = ""
var _page: Control
var _tabs: Dictionary = {}
var _tab: Vector2 = TAB


func _init() -> void:
	box = Vector2(1500, 776)
	title = "শেখার পথ"
	name = "PathPage"


func _fill() -> void:
	var i := 0
	var ids := StageBook.ids()
	_tab = Vector2(minf(TAB.x, (1280.0 - 25.0 * (ids.size() - 1)) / ids.size()), TAB.y)      # (more stages: narrower tabs in the same row)
	for id: String in ids:
		var tab: Button = Kit.PressButton.new()
		tab.name = "Tab_%s" % id
		tab.size = _tab
		tab.position = Vector2(110.0 + (_tab.x + 25.0) * i, 52)
		tab.add_child(tab.get("face"))
		tab.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			show_stage(id))
		panel.add_child(tab)
		_tabs[id] = tab
		i += 1
	var here := Journey.current_world()
	show_stage(world if not world.is_empty() else (here if _tabs.has(here) else "letters"))


func show_stage(id: String) -> void:
	world = id
	var n := 0
	for key: String in _tabs:
		n += 1
		var face := (_tabs[key] as Button).get("face") as Control
		for old in face.get_children():
			old.free()
		var on := key == id
		face.add_child(Kit.patch("pill_green" if on else "pill_cream", _tab + Vector2(14, 30 if on else 18), Vector2(-7, -8 if on else -5)))
		var word := Kit.label(Lang.f("স্টেজ %s: %s", [KidUI.bn(n), StageBook.of(key).things()]) if ids_fit() else Lang.f("স্টেজ %s", KidUI.bn(n)), 34, Color.WHITE if on else Kit.INK)
		word.size = _tab - Vector2(0, 6)
		face.add_child(word)
	if _page:
		_page.queue_free()
	_page = Control.new()
	_page.name = "Stage"
	_page.position = Vector2(40, 142)
	_page.size = Vector2(box.x - 80.0, box.y - 160.0)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_page)
	panel.move_child(_page, 1)
	if not Journey.world_unlocked(id):
		_page.add_child(Kit.pic("i_lock", Vector2(130, 130), Vector2(_page.size.x * 0.5 - 65.0, 130)))
		var shut := words(Journey.why_shut(id), 38, Rect2(0, 280, _page.size.x, 70), SOFT, false)
		shut.name = "Closed"
		_page.add_child(shut)
		return
	var items := Report.items_of(id)
	var steps := Facts.steps_of(items)
	_page.add_child(_steps_block(Rect2(0, 0, 690, 470), items.size(), steps, StageBook.of(id).things()))
	match id:
		"letters": _letters(items)
		"joined": _joined(items)
		"murakkab": _murakkab(items)
		_: _other_stage(id, items)
	_page.add_child(Kit.patch("row", Vector2(704, 122), Vector2(-7, 484)))
	_page.add_child(Kit.pic("star", Vector2(56, 56), Vector2(20, 512)))
	var stars := 0
	for entry: Dictionary in Curriculum.missions_of(id):
		stars += Journey.stars(str(entry["id"]))
	var game := words(Lang.f("গেমে এগিয়েছে: লেভেল %s / %s, তারা %s", [KidUI.bn(Journey.done_count(id)), KidUI.bn(Curriculum.missions_of(id).size()), KidUI.bn(stars)]), 30, Rect2(90, 494, 590, 50))
	game.name = "Game"
	_page.add_child(game)
	_page.add_child(words("তারা মানে খেলা শেষ হয়েছে। কতটা শিখেছে, সেটা উপরে।", 23, Rect2(90, 542, 590, 40), SOFT))
	var all: Button = Kit.PillButton.new().setup(Lang.f("সব %s একটা একটা করে", StageBook.of(id).things()), "green", Vector2(690, 96), 36, "s_arrow", true)
	all.name = "All"
	all.position = Vector2(724, 496)
	all.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		var page := AllLessons.new()
		page.world = id
		over(page))
	_page.add_child(all)


## The six steps: one bar for all, and a line for each with its number (never by the colour alone).
func _steps_block(area: Rect2, all: int, steps: Dictionary, what: String) -> Control:
	var b := block(area, Lang.f("%s: %sটার মধ্যে %sটা দেখেছে", [what, KidUI.bn(all), KidUI.bn(all - int(steps[""]))]), "i_book")
	b.name = "Steps"
	var wide := area.size.x - 56.0
	var x := 28.0
	b.add_child(Kit.patch("groove", Vector2(wide + 8.0, 42), Vector2(24, 80)))
	for step: String in ["steady", "recognised", "developing", "practising", "introduced", "revise"]:
		var part := wide * float(steps[step]) / maxf(1.0, all)
		if part > 0.0:
			var bar := ColorRect.new()
			bar.color = Facts.STEP_COLORS[step]
			bar.position = Vector2(x, 87)
			bar.size = Vector2(maxf(3.0, part), 26)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(bar)
			x += part
	const SAYS := {"steady": "কয়েক দিন ধরে নিজে পারছে", "recognised": "কয়েকবার নিজে পেরেছে", "developing": "নিজে পারতে শুরু করেছে", "practising": "সাহায্য নিয়ে পারে", "introduced": "শুধু দেখেছে", "revise": "ভুলেছে, বা অনেক দিন দেখেনি"}
	var y := 138.0
	for step: String in SAYS:
		var dot := Panel.new()
		var paint := StyleBoxFlat.new()
		paint.bg_color = Facts.STEP_COLORS[step]
		paint.set_corner_radius_all(8)
		dot.add_theme_stylebox_override("panel", paint)
		dot.position = Vector2(30, y + 10)
		dot.size = Vector2(28, 28)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(dot)
		var number := words(KidUI.bn(int(steps[step])), 34, Rect2(70, y, 74, 48))
		number.name = "Step_%s" % step
		b.add_child(number)
		b.add_child(words(Facts.STEP_NAMES[step], 31, Rect2(146, y, 240, 48)))
		b.add_child(words(SAYS[step], 23, Rect2(414, y + 5, 272, 44), SOFT))
		y += 53.0
	return b


## A line "how it goes": name, a bar, the numbers in words; "not asked yet" where nothing is known.
func _line(into: Control, y: float, text: String, n: Vector2i) -> void:
	into.add_child(words(text, 29, Rect2(26, y, 260, 46)))
	var all := n.x + n.y
	if all == 0:
		into.add_child(words("এখনো জিজ্ঞেস করা হয়নি", 25, Rect2(290, y + 2, 380, 44), Color("9A9482")))
		return
	into.add_child(Kit.patch("groove", Vector2(190, 32), Vector2(286, y + 8)))
	into.add_child(Kit.patch("fill", Vector2(maxf(28.0, 180.0 * float(n.x) / all), 22), Vector2(291, y + 13)))
	into.add_child(words(Lang.f("%s বারে %s", [KidUI.bn(all), KidUI.bn(n.x)]), 25, Rect2(486, y + 3, 198, 42), BROWN))


func _letters(items: Array[String]) -> void:
	var b := block(Rect2(724, 0, 690, 470), "কীভাবে চেনে", "i_sound")
	b.name = "How"
	var right_ := words("কতবারে কতবার নিজে", 22, Rect2(440, 20, 236, 38), SOFT)
	right_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_child(right_)
	_line(b, 82, "শুনে চেনা", Facts.ear(items))
	_line(b, 138, "দেখে চেনা", Facts.eye(items))
	var dots := Facts.mixed_by_dots()
	b.add_child(words("নুকতা", 29, Rect2(26, 194, 260, 46)))
	var asked := Facts.ear(items) + Facts.eye(items)
	b.add_child(words(Lang.f("ভাই-হরফ গুলিয়েছে %s বার", KidUI.bn(dots)) if dots > 0 else ("নুকতার ভাইদের গোলায়নি" if asked.x + asked.y > 0 else "এখনো জিজ্ঞেস করা হয়নি"), 26, Rect2(286, 196, 390, 44), BROWN))
	var pen := Facts.writing()
	b.add_child(words("লেখার খেলা", 29, Rect2(26, 250, 260, 46)))
	b.add_child(words(Lang.f("%sটার মধ্যে %sটা শেষ", [KidUI.bn(pen.y), KidUI.bn(pen.x)]), 26, Rect2(286, 252, 390, 44), BROWN))
	b.add_child(words("(হাতের লেখা কেমন, সেটা গেম বিচার করে না।)", 23, Rect2(26, 296, 640, 40), SOFT))
	_again(b, items, 344)
	_page.add_child(b)


## Is there room for the word of the stage beside its number?
func ids_fit() -> bool:
	return _tab.x >= 300.0


## A stage after the third: the lines it gives itself (StageDef.facts), and what wants to be looked at again.
func _other_stage(id: String, items: Array[String]) -> void:
	var b := block(Rect2(724, 0, 690, 470), "কীভাবে চেনে", "i_sound")
	b.name = "How"
	var right_ := words("কতবারে কতবার নিজে", 22, Rect2(440, 20, 236, 38), SOFT)
	right_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_child(right_)
	var y := 82.0
	for line: Array in StageBook.of(id).facts().slice(0, 5):
		_line(b, y, line[0], line[1])
		y += 52.0
	_again(b, items, 350)
	_page.add_child(b)


## What wants to be looked at again: a few cards to touch and hear.
func _again(into: Control, items: Array, y: float) -> void:
	var those: Array = items.filter(func(id: String) -> bool: return Mastery.standing(id) == "revise").slice(0, 4)
	if those.is_empty():
		into.add_child(words("এখন কোনোটা আলাদা করে ঝালাই লাগছে না।", 27, Rect2(26, y + 24, 640, 46), SOFT))
		return
	into.add_child(words("আবার\nদেখা দরকার", 26, Rect2(26, y + 14, 190, 90), BROWN, true, true))
	var x := 214.0
	for id: String in those:
		var card: Button = ItemCard.new().setup(id, Vector2(108, 104), "", "", false)
		card.position = Vector2(x, y + 4)
		card.pressed.connect(func() -> void: ListenManager.play_letter_sound(id, true))
		into.add_child(card)
		x += 117.0


func _joined(items: Array[String]) -> void:
	var b := block(Rect2(724, 0, 690, 470), "কোন রূপ কেমন চেনে", "i_book2")
	b.name = "How"
	var right_ := words("কতবারে কতবার নিজে", 22, Rect2(440, 20, 236, 38), SOFT)
	right_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_child(right_)
	var y := 82.0
	var shapes := Facts.forms()
	for form: String in shapes:
		_line(b, y, Facts.FORM_NAMES[form], shapes[form]["alone"])
		y += 54.0
	_line(b, y, "হাত ধরার নিয়ম", Facts.alone_in(items, ["joining"]))
	b.add_child(words("আলিফ, দাল, যাল, রা, যা আর ওয়াও পরেরটার হাত ধরে না।", 24, Rect2(26, y + 50, 640, 42), SOFT))
	_again(b, items, 356)
	_page.add_child(b)


func _murakkab(items: Array[String]) -> void:
	var b := block(Rect2(724, 0, 690, 470), "ভেতরের হরফগুলো", "i_photo")
	b.name = "How"
	var right_ := words("কতবারে কতবার নিজে", 22, Rect2(440, 20, 236, 38), SOFT)
	right_.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.add_child(right_)
	var p := Facts.positions()
	var facts := [["নিজে পেরেছে", p["alone"]], ["সাহায্যে", p["helped"]], ["ভুল হয়েছে", p["wrong"]], ["বাকি", p["untouched"] + p["revise"]]]
	b.add_child(words(Lang.f("১৬২টা মুরাক্কাবের ভেতরে মোট %sটা হরফ, একটা একটা করে:", KidUI.bn(p["of"])), 25, Rect2(26, 68, 650, 42), SOFT))
	for i in facts.size():
		var x := 20.0 + 165.0 * i
		b.add_child(Kit.patch("pill_cream", Vector2(160, 84), Vector2(x, 112)))
		var number := words(KidUI.bn(int(facts[i][1])), 36, Rect2(x, 110, 160, 50), Kit.INK, false)
		number.name = "Spots_%d" % i
		b.add_child(number)
		b.add_child(words(str(facts[i][0]), 22, Rect2(x, 152, 160, 34), SOFT, false))
	_line(b, 206, "শুনে", Facts.ear(items))
	_line(b, 254, "দেখে", Facts.eye(items))
	_line(b, 302, "নিজে সাজানো", Facts.alone_in(items, ["sequence"]))
	var hard := Facts.hard_positions(4)
	if hard.is_empty():
		_again(b, items, 350)
	else:
		b.add_child(words("ভেতরের\nকঠিন হরফ", 26, Rect2(26, 366, 190, 90), BROWN, true, true))
		var x := 200.0
		for one in hard.slice(0, 4):
			var card: Button = ItemCard.new().setup(one["id"], Vector2(114, 108), Lang.f("%s নম্বর", KidUI.bn(int(one["spot"]) + 1)), "", false)
			card.position = Vector2(x, 354)
			card.pressed.connect(func() -> void: ListenManager.play_letter_sound(one["id"], true))
			b.add_child(card)
			x += 121.0
	_page.add_child(b)
