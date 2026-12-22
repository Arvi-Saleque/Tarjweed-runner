extends Control
## GameJourneyScreen - "গেমের যাত্রা" in the grown-ups' corner: the whole
## game at a glance for a parent. What the child learns, in which order and
## how: the Noorani Qaida's 17 lessons as 17 Worlds (what each teaches, its
## Qaida pages, its missions and games, whether it is open yet, how far this
## child has come), how one mission goes, the other places in the village,
## the learning rules, and how a parent can help. Everything about the
## Worlds is read from the curriculum, so this page stays true as the game
## grows. A button shows Doel's tours to the child again.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")

const INK := Color("1F3F60")
const SOFT := Color("40566B")
const WIDTH := 1300.0

## How one mission goes: [icon, name, what happens].
const MISSION_STEPS: Array = [
	["story", "১. পরিচয়", "দোয়েল নতুন হরফ (বা হরকত, শব্দ) দেখায় আর শোনায়। শিশু কার্ড ছুঁয়ে আবার শুনতে পারে।"],
	["playhouse", "২. খেলা", "একটা মজার খেলায় শুনে শুনে চেনার অনুশীলন। ভুল হলে শাস্তি নেই, আবার শোনানো হয়।"],
	["map", "৩. অভিযান (দৌড়)", "পছন্দের বাহনে চড়ে দৌড়। যে হরফ শোনা যায়, সেই পথে যেতে হয়। ডানে-বাঁয়ে আঙুল টানলে বা কার্ডে চাপ দিলে পথ বদলায়।"],
	["flame", "৪. চ্যালেঞ্জ", "আরেকটা খেলা, একটু অন্যভাবে: হাতে কাজ (টানা, ঘষা, আঁকা) আর চেনা একসাথে।"],
	["certificate", "৫. নিজে নিজে", "কোনো সাহায্য ছাড়া ছোট যাচাই। এখানেই বোঝা যায় শিশু নিজে পারছে কি না।"],
	["treasure", "৬. উৎসব", "তারা, দোয়েলের প্রশংসা, আর শিশুর গ্রামে একটা নতুন জিনিস (সাঁকো, বাসা, পুকুর ইত্যাদি)।"],
]

const PLACES: Array = [
	["story", "আমার কায়দা (মক্তব)", "বইয়ের মতো পাতা। সবক বেছে ঘর ছুঁলে সেটা পড়ে শোনায়, ▶ চাপলে পুরো সারি। আপনি শিশুর সাথে বসে পড়তে পারেন।"],
	["map", "মানচিত্র (পথ)", "প্রতিটা রাজ্যের অভিযানগুলো একটা পথে সাজানো। জ্বলজ্বলে ঘরটা পরের অভিযান। ওপরের গোল বোতামে অন্য রাজ্য।"],
	["my_village", "আমার গ্রাম", "প্রতিটা অভিযানের পর গ্রামে একটা স্থায়ী বদল আসে। শিশু নিজের বানানো গ্রাম দেখতে পায়।"],
	["treasure", "আমার সংগ্রহ", "প্রতিটা অভিযানে একটা সংগ্রহের জিনিস। দুর্বল হরফ পাকা হলে সোনালি তারা।"],
	["playhouse", "খেলার মাঠ", "শেখা হরফ দিয়ে যখন খুশি খেলার কোণা।"],
	["help", "দোয়েলের ? বোতাম", "হোমের ওপরে। চাপলে দোয়েল আবার দেখিয়ে দেয় কোথায় কী আছে।"],
]

const RULES: Array = [
	"শাস্তি নেই: ভুল হলে দোয়েল নরমভাবে আবার শোনায়। হাত ফসকে যাওয়া (টানতে গিয়ে পড়ে যাওয়া) ভুল ধরা হয় না।",
	"আগে নিজে চেষ্টা: উত্তর আগে দেখানো হয় না। কিছুক্ষণ চুপ থাকলে বা দুবার ভুল হলে দোয়েল উড়ে গিয়ে দেখিয়ে দেয়।",
	"সাহায্য নিয়ে পারা আর নিজে পারা আলাদা হিসাব হয়। কোনো হরফ \"পাকা\" হয় শুধু নিজে নিজে ঠিক হলে।",
	"পুরনো হরফ ভুলে না যায়: ০, ১, ৩, ৭, ১৪ আর ৩০ দিন পর পর দোয়েলের রিভিশন অভিযান আসে।",
	"প্রতিদিন অল্প সময়: বড়দের কোণায় খেলার সময়ের সীমা দেওয়া যায়। সময় শেষে দোয়েল বিদায় জানায়।",
	"আরবি উচ্চারণ শুধু যাচাই করা রেকর্ডিং থেকে। যে সবকের রেকর্ডিং শিক্ষক এখনো শোনেননি, তা শিশুদের জন্য বন্ধ থাকে।",
]

const HELP: Array = [
	"প্রথম কয়েক দিন শিশুর পাশে বসুন। দোয়েলের কথা শেষ হলে শিশুকে নিজে চাপতে দিন।",
	"হরফ শুনে শিশুকে জোরে বলতে বলুন। মুখে বলা আর কানে শোনা একসাথে হলে মনে থাকে বেশি।",
	"\"আমার কায়দা\"-য় শিশুর সাথে আসল কায়দার মতো আঙুল রেখে পড়ুন।",
	"রোজ ১০ থেকে ১৫ মিনিটই যথেষ্ট। লম্বা সময়ের চেয়ে রোজ একটু করে খেলা ভালো।",
	"\"শেখার হিসাব\"-এ দেখুন কোন হরফ কঠিন লাগছে, সেগুলো নিয়ে বাস্তবে একটু খেলুন।",
]

var _root: Control
var _list: VBoxContainer
var _toast: Label


func _ready() -> void:
	_root = KidUI.make_screen(self, Color(0.04, 0.09, 0.14, 0.92))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)


func _build() -> void:
	var board := Panel.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.position = Vector2(70, 110)
	board.size = Vector2(1460, 770)
	var board_style := KidUI.make_style(Color("E9F2FA"), Color("2F5F8F"), 10, 40, 0)
	board.add_theme_stylebox_override("panel", board_style)
	_root.add_child(board)
	var ribbon := KidUI.make_ribbon("গেমের যাত্রা", 640, KidUI.COL_GROWN_UP, 46)
	ribbon.position = Vector2(480, 34)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(84.0)
	close.position = Vector2(1480, 24)
	close.pressed.connect(_close)
	_root.add_child(close)

	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = Vector2(100, 135)
	scroll.size = Vector2(1400, 725)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_root.add_child(scroll)
	_list = VBoxContainer.new()
	_list.name = "List"
	_list.custom_minimum_size = Vector2(WIDTH + 40.0, 0)
	_list.add_theme_constant_override("separation", 14)
	scroll.add_child(_list)

	_para("তাজবীদ রানার নূরানী কায়দা ধরে আরবি পড়া শেখায়। কায়দার ১৭টা সবক গেমে ১৭টা রাজ্য। শিশু রাজ্য থেকে রাজ্যে এগোয়, প্রতিটা রাজ্যে কয়েকটা ছোট অভিযান। প্রতিটা অভিযান শেষ হলে পরেরটা খোলে, আর পুরো রাজ্য শেষ হলে পরের রাজ্য।", 26, INK)
	_para(_progress_line(), 26, Color("1E7D3A"))
	var again := KidUI.make_button("দোয়েলের টিউটোরিয়াল আবার দেখাও", 26, Vector2(560, 70), KidUI.COL_GROWN_UP)
	again.name = "ShowToursAgain"
	again.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	again.pressed.connect(_show_tours_again)
	_list.add_child(again)
	_toast = KidUI.make_label("", 22, Color("1E7D3A"))
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_list.add_child(_toast)

	_heading("রাজ্যের পথ: কোন ক্রমে কী শেখে")
	for info: Dictionary in Curriculum.WORLDS:
		_world_row(info)

	_heading("একটা অভিযান কীভাবে চলে")
	_para("প্রতিটা অভিযানে ছয়টা ধাপ। ওপরের গোল ছবিগুলোতে শিশু দেখে সে এখন কোন ধাপে।", 24, SOFT)
	for step: Array in MISSION_STEPS:
		_icon_row(str(step[0]), str(step[1]), str(step[2]))

	_heading("গ্রামের অন্য জায়গা")
	for place: Array in PLACES:
		_icon_row(str(place[0]), str(place[1]), str(place[2]))

	_heading("শেখার নিয়ম")
	for rule: String in RULES:
		_para("•  " + rule, 24, INK)

	_heading("আপনি কীভাবে সাহায্য করবেন")
	for tip: String in HELP:
		_para("•  " + tip, 24, INK)
	var end := Control.new()
	end.custom_minimum_size = Vector2(10, 30)
	_list.add_child(end)


func _progress_line() -> String:
	var done := Journey.done_count()
	if done == 0:
		return "আপনার শিশু এখনো কোনো অভিযান শেষ করেনি। শুরু হবে \"%s\" দিয়ে।" % str(Curriculum.world(Curriculum.WORLD_LETTERS).get("name", ""))
	var world := Curriculum.world(Journey.current_world())
	return "আপনার শিশু এ পর্যন্ত %sটা অভিযান শেষ করেছে। এখন আছে রাজ্য %s: %s।" % [KidUI.bn(done), KidUI.bn(int(world.get("num", 1))), str(world.get("name", ""))]


func _heading(text: String) -> void:
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(10, 6)
	_list.add_child(gap)
	var label := KidUI.make_label(text, 34, Color("2F5F8F"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_list.add_child(label)


func _para(text: String, font_size: int, color: Color) -> Label:
	var label := KidUI.make_label(text, font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(WIDTH, 0)
	_list.add_child(label)
	return label


func _card() -> HBoxContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, Color("C9DAEA"), 3, 22, 14))
	panel.custom_minimum_size = Vector2(WIDTH, 0)
	_list.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	return row


func _text_column(row: HBoxContainer) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(box)
	return box


func _line(box: VBoxContainer, text: String, font_size: int, color: Color) -> Label:
	var label := KidUI.make_label(text, font_size, color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size = Vector2(WIDTH - 160.0, 0)
	box.add_child(label)
	return label


func _world_row(info: Dictionary) -> void:
	var id := str(info.get("id", ""))
	var row := _card()
	row.name = "World_%s" % id
	var color: Color = info.get("color", KidUI.COL_BUTTON)
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.custom_minimum_size = Vector2(96, 96)
	badge.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	badge.add_theme_stylebox_override("panel", KidUI.make_style(color, color.darkened(0.3), 4, 48, 0))
	badge.add_child(KidUI.make_label(KidUI.bn(int(info.get("num", 0))), 44, Color.WHITE))
	row.add_child(badge)
	var box := _text_column(row)
	var status := _status(id)
	_line(box, "%s  ·  %s" % [str(info.get("name", "")), status[0]], 30, color.darkened(0.35))
	var status_label := box.get_child(box.get_child_count() - 1) as Label
	status_label.name = "Title"
	_line(box, "কী শেখে: %s" % str(info.get("topic", "")), 24, INK)
	var lesson := _lesson_of(id)
	var facts: Array[String] = []
	if not lesson.is_empty():
		facts.append("কায়দা: সবক %s, %s (পাতা %s)" % [KidUI.bn(int(lesson["num"])), str(lesson["book"]), _bn_text(str(lesson["pages"]))])
	var missions := Curriculum.missions_of(id)
	if not missions.is_empty():
		facts.append("অভিযান: %sটা" % KidUI.bn(missions.size()))
	if not facts.is_empty():
		_line(box, "  ·  ".join(facts), 22, SOFT)
	var games := _games_of(missions)
	if not games.is_empty():
		_line(box, "খেলা: %s" % "، ".join(games), 22, SOFT)
	var note := _line(box, str(status[1]), 22, status[2])
	note.name = "Status"


## [short state, one line for the parent, its colour]
func _status(id: String) -> Array:
	var info := Curriculum.world(id)
	var missions := Curriculum.missions_of(id)
	if str(info.get("status", "")) != Curriculum.STATUS_PLAYABLE or missions.is_empty():
		return ["শীঘ্রই", "এই রাজ্য এখনো তৈরি হচ্ছে।", Color("8A8F96")]
	var done := Journey.done_count(id)
	var progress := "%s/%sটা অভিযান শেষ" % [KidUI.bn(done), KidUI.bn(missions.size())]
	if Curriculum.is_world_open(id):
		return ["খোলা", "শিশুদের জন্য খোলা। আপনার শিশু: %s।" % progress, Color("1E7D3A")]
	if Curriculum.is_world_preview(id):
		return ["প্রিভিউ", "তৈরি, তবে শিক্ষকের আরবি রেকর্ডিং যাচাই বাকি। শুধু পরীক্ষার (debug) সংস্করণে খেলা যায়।", Color("B9770E")]
	return ["যাচাই বাকি", "খেলা তৈরি, শিক্ষকের আরবি রেকর্ডিং যাচাই হলেই শিশুদের জন্য খুলবে।", Color("B9770E")]


func _lesson_of(world_id: String) -> Dictionary:
	for entry in QaidaBook.LESSONS:
		if str(entry.get("world", "")) == world_id:
			return entry
	return {}


func _games_of(missions: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for m in missions:
		for step in ["practice", "special"]:
			var name := str(Curriculum.ACTIVITY_NAMES.get(str(m.get(step, "")), ""))
			if not name.is_empty() and not out.has(name):
				out.append(name)
	if out.size() > 8:
		var more := out.size() - 7
		out = out.slice(0, 7)
		out.append("আরও %sটা" % KidUI.bn(more))
	return out


func _icon_row(kind: String, title: String, text: String) -> void:
	var row := _card()
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", kind)
	icon.custom_minimum_size = Vector2(84, 84)
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	var box := _text_column(row)
	_line(box, title, 28, Color("2F5F8F"))
	_line(box, text, 23, INK)


func _bn_text(text: String) -> String:
	var out := ""
	for ch in text:
		out += KidUI.bn(int(ch)) if ch >= "0" and ch <= "9" else ("–" if ch == "-" else ch)
	return out


func _show_tours_again() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	Tutorial.reset_all()
	_toast.text = "ঠিক আছে। হোম, মানচিত্র, প্রথম অভিযান আর প্রতিটা খেলায় দোয়েল আবার দেখিয়ে দেবে।"


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _root and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
