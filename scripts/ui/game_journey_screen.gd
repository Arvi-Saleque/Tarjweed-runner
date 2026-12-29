extends Control
## GameJourneyScreen - "গেমের যাত্রা" in the grown-ups' corner: the whole game at a glance for a
## parent, on three pages:
##   রাজ্যের পথ   the Noorani Qaida's 17 lessons as 17 Worlds: where the child is, and for each what it
##               teaches, its Qaida pages, its missions and games, whether it is open, how far;
##   ছয় ধাপ     how one mission goes, step by step;
##   পরামর্শ      how the game teaches, its rules, the other places, and how a parent can help.
## Everything about the Worlds is read from the curriculum, so this page stays true as the game
## grows; nothing can be opened from here. "আবার দেখাও" lets Doel show the ways of playing once more.

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HouseRoom = preload("res://scripts/ui/house_room.gd")
const Pictures = preload("res://scripts/ui/family_pictures.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const WorldPopup = preload("res://scripts/ui/world_popup.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

const SOFT := Color("4C6A5E")
const BROWN := Color("8A5A10")
const TABS := [["path", "রাজ্যের পথ"], ["steps", "ছয় ধাপ"], ["tips", "পরামর্শ"]]
const PANEL := Rect2(70, 196, 1460, 610)

## How one mission goes: [step, name, what the child does, what it learns by it].
const MISSION_STEPS: Array = [
	["intro", "পরিচয়", "দোয়েল নতুন হরফ দেখায় আর শোনায়। কার্ড ছুঁলে আবার শোনা যায়।", "হরফের চেহারা আর আওয়াজ একসাথে"],
	["practice", "খেলা", "মজার খেলায় শুনে শুনে চেনা। ভুল হলে শাস্তি নেই, আবার শোনানো হয়।", "শুনে চেনার অনুশীলন"],
	["run", "অভিযান", "পছন্দের বাহনে দৌড়। যে হরফ শোনা যায়, সেই পথে যেতে হয়।", "তাড়াতাড়ি চিনতে পারা"],
	["special", "চ্যালেঞ্জ", "আরেকটা খেলা, একটু অন্যভাবে: টানা, ঘষা বা আঁকা।", "হাতের কাজ আর চেনা একসাথে"],
	["check", "নিজে নিজে", "কোনো সাহায্য ছাড়া ছোট যাচাই, কোনো তাড়া নেই।", "শিশু একা পারছে কি না বোঝা"],
	["celebrate", "উৎসব", "তারা, দোয়েলের প্রশংসা, আর গ্রামে একটা নতুন জিনিস।", "নিজের কাজের আনন্দ"],
]

## [picture, heading, lines]: opened one at a time.
const TIPS: Array = [
	["i_book2", "গেমটি কীভাবে শেখায়", [
		"তাজবীদ রানার নূরানী কায়দা ধরে আরবি পড়া শেখায়। কায়দার ১৭টা সবক গেমে ১৭টা রাজ্য।",
		"প্রতিটা রাজ্যে কয়েকটা ছোট অভিযান। একটা শেষ হলে পরেরটা খোলে, পুরো রাজ্য শেষ হলে পরের রাজ্য।",
		"আরবি উচ্চারণ শুধু যাচাই করা রেকর্ডিং থেকে। যে সবকের রেকর্ডিং শিক্ষক এখনো শোনেননি, তা শিশুদের জন্য বন্ধ থাকে।"]],
	["i_key", "শেখার নিয়ম", [
		"আগে নিজে চেষ্টা: উত্তর আগে দেখানো হয় না।",
		"সাহায্য নিয়ে পারা আর নিজে পারা আলাদা হিসাব হয়। কোনো হরফ \"পাকা\" হয় শুধু নিজে নিজে ঠিক হলে।",
		"পুরোনো হরফ যেন ভুলে না যায়: @@REV@@ দোয়েলের রিভিশন অভিযান আসে।",
		"প্রতিদিন অল্প সময়: বড়দের সেটিংসে খেলার সময়ের সীমা দেওয়া যায়। সময় শেষে দোয়েল বিদায় জানায়।"]],
	["i_home", "গ্রামের অন্য জায়গাগুলো", [
		"আমার কায়দা (মক্তব): বইয়ের মতো পাতা। ঘর ছুঁলে সেটা পড়ে শোনায়, ▶ চাপলে পুরো সারি।",
		"মানচিত্র: প্রতিটা রাজ্যের অভিযান একটা পথে সাজানো। জ্বলজ্বলে ঘরটা পরের অভিযান।",
		"আমার গ্রাম: প্রতিটা অভিযানের পর গ্রামে একটা স্থায়ী বদল আসে। শিশু সেখানে হেঁটে বেড়াতে পারে।",
		"আমার সংগ্রহ: প্রতিটা অভিযানে একটা জিনিস। কঠিন হরফ পাকা হলে সোনালি তারা।",
		"খেলাঘর: শেখা হরফ দিয়ে যখন খুশি খেলা।"]],
	["s_heart", "ভুল করলে কীভাবে সাহায্য করবেন", [
		"গেমে শাস্তি নেই: ভুল হলে দোয়েল নরমভাবে আবার শোনায়। হাত ফসকে যাওয়া ভুল ধরা হয় না।",
		"কিছুক্ষণ চুপ থাকলে বা দুবার ভুল হলে দোয়েল নিজেই সাহায্য করতে আসে। আপনি আগে উত্তর বলে দেবেন না।",
		"\"ভুল ও পরামর্শ\" পাতায় দেখুন কোন হরফ কঠিন লাগছে, সেগুলো নিয়ে বাস্তবে একটু খেলুন।"]],
	["i_family", "বড়দের করণীয়", [
		"প্রথম কয়েক দিন শিশুর পাশে বসুন। দোয়েলের কথা শেষ হলে শিশুকে নিজে চাপতে দিন।",
		"রোজ ১০ থেকে ১৫ মিনিটই যথেষ্ট। লম্বা সময়ের চেয়ে রোজ একটু করে খেলা ভালো।"]],
	["i_mic", "শিশুর সঙ্গে কীভাবে খেলবেন", [
		"হরফ শুনে শিশুকে জোরে বলতে বলুন। মুখে বলা আর কানে শোনা একসাথে হলে মনে থাকে বেশি।",
		"\"আমার কায়দা\"-য় শিশুর সাথে আসল কায়দার মতো আঙুল রেখে পড়ুন।",
		"\"পরিবারের সাথে\" পাতায় পালা করে খেলা, শিক্ষক সাজা আর ঘরে হরফ খোঁজার খেলা আছে।"]],
]

var tab: String = "path"
var _root: Control
var _right: Control
var _panel: Control
var _body: Control
var _tabs: Dictionary = {}
var _open_tip: int = 0
var _toast: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(HouseRoom.new())
	_root = KidUI.make_screen(self, Color(0.20, 0.10, 0.02, 0.10))
	resized.connect(_fit)
	_build()
	_fit()
	show_tab("path")
	KidUI.open_screen(self, _root)


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x > 0.0:
		var spare := _root.position / _root.scale.x
		_right.position = Vector2(spare.x, -spare.y)


func _build() -> void:
	var ribbon := Kit.ribbon("গেমের যাত্রা", 720.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(440, 6)
	_root.add_child(ribbon)
	_right = Control.new()
	_right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	_panel = Control.new()
	_panel.position = PANEL.position
	_panel.size = PANEL.size
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(Kit.patch("panel", PANEL.size + Vector2(44, 44), Vector2(-22, -14)))
	_root.add_child(_panel)
	for i in TABS.size():
		var button: Button = Kit.PressButton.new()
		button.name = "Tab_%s" % TABS[i][0]
		button.size = Vector2(404, 78)
		button.position = Vector2(174.0 + 424.0 * float(i), 128)
		button.add_child(button.get("face"))
		button.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			show_tab(str(TABS[i][0])))
		_root.add_child(button)
		_tabs[TABS[i][0]] = button
	var again: Button = Kit.PillButton.new().setup("আবার দেখাও", "green", Vector2(430, 84), 42)
	again.name = "ShowToursAgain"
	again.position = Vector2(585, 812)
	var doel := TextureRect.new()
	doel.texture = load("res://assets/premium/characters/sprites/doel_happy.png")
	doel.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	doel.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	doel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	doel.position = Vector2(22, -6)
	doel.size = Vector2(88, 84)
	(again.get("face") as Control).add_child(doel)
	(again.get("word") as Label).position.x = 60.0
	(again.get("word") as Label).size.x = 360.0
	again.pressed.connect(_show_tours_again)
	_root.add_child(again)


func show_tab(id: String) -> void:
	tab = id
	for key: String in _tabs:
		var face := (_tabs[key] as Button).get("face") as Control
		for old in face.get_children():
			old.free()
		var on := key == id
		face.add_child(Kit.patch("pill_green" if on else "pill_cream", Vector2(420, 102 if on else 96), Vector2(-8, -8 if on else -7)))
		var word := Kit.label(str(TABS.filter(func(t: Array) -> bool: return t[0] == key)[0][1]), 42, Color.WHITE if on else Kit.INK, Color(0, 0, 0, 0.3) if on else Color.TRANSPARENT)
		word.size = Vector2(404, 72)
		face.add_child(word)
	if _body:
		_panel.remove_child(_body)
		_body.queue_free()
	_body = Control.new()
	_body.name = "Body"
	_body.size = PANEL.size
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_body)
	match id:
		"path":
			_fill_path()
		"steps":
			_fill_steps()
		"tips":
			_fill_tips()


# =============================================================================
# রাজ্যের পথ
# =============================================================================

func _fill_path() -> void:
	# Where the child is now.
	var here := Journey.current_world()
	var info := Curriculum.world(here)
	var now := Control.new()
	now.name = "Now"
	now.mouse_filter = Control.MOUSE_FILTER_IGNORE
	now.position = Vector2(30, 34)
	_body.add_child(now)
	now.add_child(Kit.patch("card", Vector2(604, 560), Vector2(-12, -10)))
	now.add_child(world_picture(here, Vector2(544, 300), Vector2(18, 16)))
	now.add_child(line(str(info.get("name", "")), 46, Rect2(20, 318, 540, 66), Kit.INK, false))
	var done := Journey.done_count(here)
	var all := Curriculum.missions_of(here).size()
	now.add_child(line("%s / %s" % [KidUI.bn(done), KidUI.bn(all)], 38, Rect2(24, 384, 130, 54), Kit.INK, false))
	now.add_child(Kit.patch("groove", Vector2(390, 40), Vector2(160, 392)))
	if done > 0:
		now.add_child(Kit.patch("fill", Vector2(maxf(36.0, 378.0 * float(done) / float(maxi(all, 1))), 28), Vector2(166, 398)))
	var next := Journey.next_mission_id(here)
	var words := Lang.f("এখন শিখছে: %s", str(info.get("topic", "")))
	now.add_child(line(words, 28, Rect2(20, 440, 540, 44), SOFT, false))
	now.add_child(line(Lang.f("পরের অভিযান: %s", str(Curriculum.mission(next).get("title", ""))) if not next.is_empty() else "এই রাজ্যের সব অভিযান শেষ!", 28, Rect2(20, 484, 540, 44), BROWN, false))
	# All seventeen.
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = Vector2(650, 30)
	scroll.size = Vector2(784, 552)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(scroll)
	var list := Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	list.custom_minimum_size = Vector2(760, 108.0 * float(Curriculum.WORLDS.size()) + 10.0)
	scroll.add_child(list)
	var y := 6.0
	for world: Dictionary in Curriculum.WORLDS:
		list.add_child(_world_row(world, y, str(world["id"]) == here))
		y += 108.0
	var at := Curriculum.WORLDS.find_custom(func(w: Dictionary) -> bool: return str(w["id"]) == here)
	scroll.set_deferred("scroll_vertical", int(maxf(0.0, 108.0 * float(at - 1))))


func _world_row(info: Dictionary, y: float, here: bool) -> Button:
	var id := str(info["id"])
	var row: Button = Kit.PressButton.new()
	row.name = "World_%s" % id
	row.size = Vector2(740, 98)
	row.position = Vector2(8, y)
	row.mouse_filter = Control.MOUSE_FILTER_PASS
	row.set("depth", 3.0)
	var face := row.get("face") as Control
	row.add_child(face)
	face.add_child(Kit.patch("row", row.size + Vector2(14, 12), Vector2(-7, -4)))
	if here:
		var mint := Panel.new()
		mint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mint.size = row.size - Vector2(0, 4)
		mint.add_theme_stylebox_override("panel", KidUI.make_style(Color("CFF3D6"), Color("2FA45C"), 4, 26))
		face.add_child(mint)
	face.add_child(world_picture(id, Vector2(118, 74), Vector2(14, 10)))
	face.add_child(line("%s. %s" % [KidUI.bn(int(info["num"])), Lang.t(str(info["name"]))], 33, Rect2(148, 2, 440, 54)))
	var status := _status(id)
	var under := line(str(status[1]), 22, Rect2(148, 50, 440, 38), status[2])
	under.name = "Status"
	under.clip_text = true
	face.add_child(under)
	match str(status[3]):
		"done":
			var tick: Control = Kit.RoundButton.new().setup("green", 54.0, "s_check", 0.74)
			tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tick.position = Vector2(606, 18)
			face.add_child(tick)
		"soon", "closed":
			face.add_child(Kit.pic("i_lock", Vector2(56, 56), Vector2(604, 16)))
	var arrow := Kit.pic("s_arrow", Vector2(46, 46), Vector2(676, 22))
	arrow.modulate = Kit.INK
	face.add_child(arrow)
	row.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		add_child(WorldPopup.new().show_world(self, id)))
	return row


## A World's island, or (being made) its number in its own colour.
static func world_picture(id: String, box: Vector2, at: Vector2) -> Control:
	var index := Curriculum.MISSION_WORLDS.find(id)
	var holder := Control.new()
	holder.name = "Picture"
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.position = at
	holder.size = box
	var info := Curriculum.world(id)
	var small := box.y < 120.0
	if index >= 0:
		holder.add_child(Pictures.world(index, box, Vector2.ZERO))
	else:
		var color: Color = info.get("color", Kit.GREEN)
		var back := Panel.new()
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.size = box
		back.add_theme_stylebox_override("panel", KidUI.make_style(color.lerp(Color("FFF6DF"), 0.55), color, 0, 0))
		holder.add_child(back)
		holder.add_child(line(KidUI.bn(int(info.get("num", 0))), 40 if small else 130, Rect2(Vector2.ZERO, box), color.darkened(0.35), false))
	holder.add_child(Kit.rim(Rect2(Vector2.ZERO, box), 16.0 if small else 32.0, Color("E3B95A") if small else Color("FFF6DF"), 3.0))
	return holder


static func line(text: String, size_px: int, area: Rect2, color: Color = Kit.INK, left: bool = true, wrap: bool = false) -> Label:
	var node := Kit.label(text, size_px, color)
	node.position = area.position
	node.size = area.size
	if left:
		node.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x
	if not wrap and wide > area.size.x - 4.0:   # (a long line grows smaller, it is never cut)
		node.add_theme_font_size_override("font_size", int(float(size_px) * (area.size.x - 4.0) / wide))
	if wrap:
		node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		node.add_theme_constant_override("line_spacing", -int(size_px * 0.38))
		node.custom_minimum_size = area.size
		node.set_deferred("size", area.size)
	return node


## [short state, one line for the parent, its colour, "open" / "done" / "closed" / "soon"]
func _status(id: String) -> Array:
	var info := Curriculum.world(id)
	var missions := Curriculum.missions_of(id)
	if str(info.get("status", "")) != Curriculum.STATUS_PLAYABLE or missions.is_empty():
		return ["শীঘ্রই", "এই রাজ্য এখনো তৈরি হচ্ছে।", Color("7A7466"), "soon"]
	var done := Journey.done_count(id)
	var progress := Lang.f("%s/%sটা অভিযান শেষ", [KidUI.bn(done), KidUI.bn(missions.size())])
	if Curriculum.is_world_available(id) and not Journey.world_unlocked(id):
		return ["তালা", Journey.why_shut(id), Color("7A7466"), "closed"]
	if Curriculum.is_world_open(id):
		return ["খোলা", Lang.f("খোলা · %s", progress), Color("1E7D3A"), "done" if done >= missions.size() else "open"]
	if Curriculum.is_world_preview(id):
		return ["প্রিভিউ", Lang.f("রেকর্ডিং যাচাই বাকি · %s", progress), Color("B9770E"), "done" if done >= missions.size() else "open"]
	return ["যাচাই বাকি", "রেকর্ডিং যাচাই হলে খুলবে", Color("B9770E"), "closed"]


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
		out.append(Lang.f("আরও %sটা", KidUI.bn(more)))
	return out


# =============================================================================
# ছয় ধাপ
# =============================================================================

func _fill_steps() -> void:
	const CARD := Vector2(454, 270)
	for i in MISSION_STEPS.size():
		var step: Array = MISSION_STEPS[i]
		var card := Control.new()
		card.name = "Step_%s" % step[0]
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.position = Vector2(30.0 + 474.0 * float(i % 3), 24.0 + 288.0 * float(i / 3))
		card.size = CARD
		_body.add_child(card)
		card.add_child(Kit.patch("card", CARD + Vector2(22, 24), Vector2(-11, -9)))
		card.add_child(Pictures.step(str(step[0]), Vector2(190, 118), Vector2(16, 14)))
		card.add_child(Kit.rim(Rect2(16, 14, 190, 118), 16.0, Color("E3B95A"), 3.0))
		var badge: Control = GameFrame.StepDot.new()
		badge.set("kind", str(GameFrame.STEP_ICONS[step[0]]))
		badge.set("state", "here")
		badge.custom_minimum_size = Vector2(60, 60)
		badge.position = Vector2(222, 16)
		card.add_child(badge)
		card.add_child(line("%s. %s" % [KidUI.bn(i + 1), Lang.t(str(step[1]))], 34, Rect2(222, 78, 222, 56)))
		card.add_child(line(str(step[2]), 25, Rect2(18, 138, CARD.x - 36.0, 84), SOFT, true, true))
		card.add_child(line(Lang.f("শেখে: %s", step[3]), 24, Rect2(18, 222, CARD.x - 36.0, 38), BROWN))


# =============================================================================
# পরামর্শ
# =============================================================================

func _fill_tips() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = Vector2(30, 28)
	scroll.size = Vector2(1404, 556)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_body.add_child(scroll)
	var list := Control.new()
	list.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(list)
	var y := 4.0
	for i in TIPS.size():
		var tip: Array = TIPS[i]
		var open := i == _open_tip
		var head: Button = Kit.PressButton.new()
		head.name = "Tip_%d" % i
		head.size = Vector2(1376, 80)
		head.position = Vector2(4, y)
		head.mouse_filter = Control.MOUSE_FILTER_PASS
		head.set("depth", 2.0)
		var face := head.get("face") as Control
		head.add_child(face)
		face.add_child(Kit.patch("row", head.size + Vector2(14, 12), Vector2(-7, -4)))
		var picture := Kit.pic(str(tip[0]), Vector2(56, 56), Vector2(24, 9))
		if str(tip[0]) == "s_heart":
			picture.modulate = Kit.CORAL
		face.add_child(picture)
		face.add_child(line(str(tip[1]), 38, Rect2(104, 0, 1100, 74), Kit.GREEN.darkened(0.25) if open else Kit.INK))
		var arrow := Kit.pic("s_arrow", Vector2(46, 46), Vector2(1300, 13))
		arrow.modulate = Kit.INK
		arrow.pivot_offset = Vector2(23, 23)
		arrow.rotation = -PI * 0.5 if open else PI * 0.5
		face.add_child(arrow)
		head.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			_open_tip = -1 if _open_tip == i else i
			show_tab.call_deferred("tips"))
		list.add_child(head)
		y += 88.0
		if open:
			for text: String in tip[2]:
				var shown := text.replace("@@REV@@", _revision_days())
				var rows := ceilf(Kit.font().get_string_size(Lang.t(shown), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x * 1.06 / 1230.0)
				var tall := 46.0 * rows + 8.0
				var dot := Kit.pic("dot_on", Vector2(26, 26), Vector2(66, y + 13.0))
				list.add_child(dot)
				var words := line(shown, 30, Rect2(104, y, 1230, tall), Kit.INK, true, true)
				words.vertical_alignment = VERTICAL_ALIGNMENT_TOP
				list.add_child(words)
				y += tall
			y += 10.0
	list.custom_minimum_size = Vector2(1384, y)
	if _open_tip > 2:
		scroll.set_deferred("scroll_vertical", 88 * (_open_tip - 2))


## From the revision's own table: "১, ৩, ৭, ১৪ আর ৩০ দিন পরে".
static func _revision_days() -> String:
	var days: Array = []
	for day in preload("res://scripts/learning/mastery.gd").BOX_DAYS:
		if day > 0:
			days.append(KidUI.bn(day))
	return Lang.f("একই দিনে, তারপর %s আর %s দিন পরে", [", ".join(days.slice(0, -1)), days[-1]])


static func _bn_text(text: String) -> String:
	var out := ""
	for ch in text:
		out += KidUI.bn(int(ch)) if ch >= "0" and ch <= "9" else ("–" if ch == "-" else ch)
	return out


# =============================================================================
# Ways
# =============================================================================

func _show_tours_again() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	Tutorial.reset_all()
	if is_instance_valid(_toast):
		_toast.free()
	var text := "ঠিক আছে! হোম, মানচিত্র, প্রথম অভিযান আর প্রতিটা খেলায় দোয়েল আবার দেখিয়ে দেবে।"
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x + 90.0
	_toast = Control.new()
	_toast.name = "Toast"
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.position = Vector2(800.0 - wide * 0.5, 690)
	_toast.size = Vector2(wide, 90)
	_toast.add_child(Kit.patch("pill_cream", _toast.size + Vector2(12, 14), Vector2(-6, -4)))
	_toast.add_child(line(text, 32, Rect2(0, 0, wide, 82), Color("1E7D3A"), false))
	_root.add_child(_toast)
	KidUI.pop_in(_toast)
	var go := _toast.create_tween()
	go.tween_interval(4.0)
	go.tween_property(_toast, "modulate:a", 0.0, 0.4)
	go.tween_callback(_toast.queue_free)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _root and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
