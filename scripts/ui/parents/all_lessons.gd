extends "res://scripts/ui/parents/parent_page.gd"
## "সব পাঠ": every World of the Qaida and how each of its letters, shapes and words
## stands: learnt, needs practice, not learnt yet. The lists come from the
## curriculum, the marks from the child's own answers. A tap on a card tells more.

const ItemPage = preload("res://scripts/ui/parents/item_page.gd")
const TAB := Vector2(330, 74)

var world: String = ""
var _tabs: Dictionary = {}
var _page: Control


func _init() -> void:
	box = Vector2(1500, 776)
	title = "সব পাঠ"
	name = "AllLessons"


func _fill() -> void:
	var y := 62.0
	for id in Report.worlds():
		var tab: Button = Kit.PressButton.new()
		tab.name = "Tab_%s" % id
		tab.size = TAB
		tab.position = Vector2(40, y)
		tab.add_child(tab.get("face"))
		tab.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			show_world(id))
		panel.add_child(tab)
		_tabs[id] = tab
		y += TAB.y + 9.0
	show_world(Journey.current_world() if world.is_empty() else world)


## Open to this child: made, and it has come so far (or the grown-ups have opened everything).
static func _is_open(id: String) -> bool:
	return Curriculum.is_world_available(id) and Journey.world_unlocked(id)


func show_world(id: String) -> void:
	world = id
	for key: String in _tabs:
		var face := (_tabs[key] as Button).get("face") as Control
		for old in face.get_children():
			old.free()
		var on := key == id
		face.add_child(Kit.patch("pill_green" if on else "pill_cream", TAB + Vector2(14, 30 if on else 18), Vector2(-7, -8 if on else -5)))
		var open := _is_open(key)
		var word := Kit.label(str(Report.SHORT[key]), 33, Color.WHITE if on else (Kit.INK if open else Color("8A8574")))
		word.size = TAB - Vector2(0 if open else 56, 6)
		face.add_child(word)
		if not open:
			var lock := Kit.pic("i_lock", Vector2(44, 44), Vector2(TAB.x - 60.0, 12))
			face.add_child(lock)
	if _page:
		_page.queue_free()
	_page = Control.new()
	_page.name = "World"
	_page.position = Vector2(400, 56)
	_page.size = Vector2(box.x - 440.0, box.y - 90.0)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_page)
	panel.move_child(_page, 1)
	var info: Dictionary = Curriculum.world(id)
	_page.add_child(words(str(info.get("name", "")), 46, Rect2(0, 0, 620, 64)))
	_page.add_child(words(str(info.get("topic", "")), 30, Rect2(0, 58, 700, 44), SOFT))
	if not _is_open(id):
		var made := str(info.get("status", "")) == Curriculum.STATUS_PLAYABLE
		_page.add_child(Kit.pic("i_lock", Vector2(150, 150), Vector2(_page.size.x * 0.5 - 75.0, 210)))
		var soon := words(Journey.why_shut(id) if made else "এই পাঠ এখনো তৈরি হচ্ছে।", 40, Rect2(0, 380, _page.size.x, 70), SOFT, false)
		soon.name = "Closed"
		_page.add_child(soon)
		return
	var items := Report.items_of(id)
	var counts := Report.counts(items)
	var done := words(Lang.f("মিশন %s / %s", [KidUI.bn(Journey.done_count(id)), KidUI.bn(Curriculum.missions_of(id).size())]), 36, Rect2(_page.size.x - 330.0, 4, 320, 56), BROWN)
	done.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	done.name = "Missions"
	_page.add_child(done)
	var x := 0.0
	for state: String in [Report.GOOD, Report.PRACTICE, Report.NEW]:
		var sign := mark(state, 34.0)
		sign.position = Vector2(x, 116)
		_page.add_child(sign)
		var text := "%s: %s" % [Lang.t(Report.STATUS_NAMES[state]), KidUI.bn(int(counts[state]))]
		var word := words(text, 30, Rect2(x + 44.0, 108, 400, 48))
		word.name = "Count_%s" % state
		_page.add_child(word)
		x += 76.0 + Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
	_page.add_child(_grid(items, Rect2(-8, 166, _page.size.x + 16.0, _page.size.y - 166.0)))


## The cards from right to left. Only those on the screen are made, the others as
## they are scrolled to: a World may have eighty.
func _grid(items: Array[String], area: Rect2) -> Control:
	var wide := items.size() > 0 and items[0].begins_with("wd_")
	var columns := 5 if wide else (7 if items.size() <= 28 else 8)
	var gap := 12.0
	var cell := Vector2((area.size.x - 26.0 - gap * float(columns - 1)) / float(columns), 128.0)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.position = area.position
	scroll.size = area.size
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var table := Control.new()
	table.mouse_filter = Control.MOUSE_FILTER_PASS
	table.custom_minimum_size = Vector2(area.size.x - 16.0, ceilf(float(items.size()) / float(columns)) * (cell.y + gap) + 14.0)
	scroll.add_child(table)
	var made := {}
	var fill := func() -> void:
		for i in items.size():
			var y := 6.0 + (cell.y + gap) * float(i / columns)
			if made.has(i) or y > float(scroll.scroll_vertical) + area.size.y + cell.y or y + cell.y * 2.0 < float(scroll.scroll_vertical):
				continue
			made[i] = true
			var card: Button = ItemCard.new().setup(items[i], cell, _short_name(items[i]), Report.status(items[i]), false)
			card.mouse_filter = Control.MOUSE_FILTER_PASS
			card.position = Vector2(6.0 + (cell.x + gap) * float(columns - 1 - i % columns), y)
			card.connect("tapped", func(id: String) -> void:
				AudioManager.play_ui_sound(AudioManager.ui_click)
				var page: Control = ItemPage.new().setup(id)
				over(page))
			table.add_child(card)
	fill.call()
	scroll.get_v_scroll_bar().value_changed.connect(func(_v: float) -> void: fill.call())
	return scroll


static func _short_name(id: String) -> String:
	return "" if id.begins_with("wd_") or id.begins_with("mq_") else str(ListenManager.get_letter(id).get("bangla", ""))
