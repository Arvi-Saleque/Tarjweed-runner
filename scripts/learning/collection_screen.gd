extends Control
## CollectionScreen - "আমার সংগ্রহ": what the child has earned by learning, on the shelves of
## a village home. Three pages:
##   জিনিস          one thing from every mission, eight on a page; one not earned yet is a
##                  shadow with a lock and its mission's number;
##   সোনালি তারা   a star for every letter that was hard once and is known well now;
##   অক্ষর বন্ধুরা    the 28 letters from right to left, each with up to three leaves for how
##                  well the child knows it. A tap says it.
## A thing can be looked at from near. What is won is only read here (Rewards, Mastery).

signal closed

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const HouseRoom = preload("res://scripts/ui/house_room.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const LessonSound = preload("res://scripts/ui/lesson_sound.gd")
const ThingPopup = preload("res://scripts/ui/thing_popup.gd")

const LEAVES := {"new": 0, "learning": 1, "weak": 1, "good": 2, "mastered": 3}
const TABS := [["things", "জিনিস"], ["stars", "সোনালি তারা"], ["friends", "অক্ষর বন্ধুরা"]]
const PER_PAGE := 8
const CARD := Vector2(330, 266)

var tab: String = "things"
var page: int = 0
var _root: Control
var _left: Control
var _right: Control
var _body: Control
var _tabs: Dictionary = {}
var _things: Array[String] = []
var _back: Button
var _next: Button
var _foot: Label
var _lit: Button           # the letter that is heard now
var _press_x: float = INF
var _turning: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(HouseRoom.new())
	_root = KidUI.make_screen(self, Color(0.20, 0.10, 0.02, 0.10))
	resized.connect(_fit)
	for id in Rewards.collection_ids():
		if id.begins_with("c_"):
			_things.append(id)
	_build()
	_fit()
	page = first_page()
	show_tab("things")
	Rewards.mark_seen("collect")
	KidUI.open_screen(self, _root)


## The page with what came last: the newest new thing, else the last one won.
func first_page() -> int:
	var best := 0
	for i in _things.size():
		if Rewards.is_new(_things[i]):
			best = i
	if best == 0 and not (not _things.is_empty() and Rewards.is_new(_things[0])):
		for i in _things.size():
			if Rewards.has(_things[i]):
				best = i
	return best / PER_PAGE


func pages() -> int:
	return maxi(1, ceili(float(_things.size()) / float(PER_PAGE)))


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_right.position = Vector2(spare.x, -spare.y)
	# (The arrows go a little out on a wide screen, not to its very edge.)
	_back.position.x = 18.0 - minf(spare.x, 110.0)
	_next.position.x = 1474.0 + minf(spare.x, 110.0)


func _build() -> void:
	var ribbon := Kit.ribbon("আমার সংগ্রহ", 760.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 10)
	_root.add_child(ribbon)
	_root.add_child(Kit.pic("i_chest", Vector2(150, 150), Vector2(376, -4)))
	_left = Control.new()
	_right = Control.new()
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1478, 18)
	cross.pressed.connect(_close)
	_right.add_child(cross)
	for i in TABS.size():
		var button: Button = Kit.PressButton.new()
		button.name = "Tab_%s" % TABS[i][0]
		button.size = Vector2(320, 80)
		button.position = Vector2(304.0 + 336.0 * float(i), 150)
		button.add_child(button.get("face"))
		button.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_switch)
			show_tab(str(TABS[i][0])))
		_root.add_child(button)
		_tabs[TABS[i][0]] = button
	_body = Control.new()
	_body.name = "Body"
	_body.size = Vector2(1600, 640)
	_body.position = Vector2(0, 244)
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_body)
	_back = _arrow("Back", -1)
	_next = _arrow("Next", 1)
	_foot = Kit.label("", 31)
	_foot.name = "Foot"
	_foot.position = Vector2(200, 827)
	_foot.size = Vector2(1200, 50)
	_root.add_child(_foot)


## The line at the bottom, on a cream pill as wide as its words.
func _say_below(text: String) -> void:
	_foot.text = text
	var old := _root.get_node_or_null("FootPill")
	if old:
		old.free()
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 31).x + 80.0
	var pill := Kit.patch("pill_cream", Vector2(wide, 88), Vector2(800.0 - wide * 0.5, 811))
	pill.name = "FootPill"
	_root.add_child(pill)
	_root.move_child(pill, _foot.get_index())


func _arrow(arrow_name: String, step: int) -> Button:
	var button: Button = Kit.RoundButton.new().setup("green", 108.0, "s_arrow", 0.62)
	button.name = arrow_name
	button.position = Vector2(18, 480)
	if step < 0:
		(button.get("mark") as TextureRect).flip_h = true
	button.pressed.connect(func() -> void: turn(step))
	_root.add_child(button)
	return button


func show_tab(id: String) -> void:
	tab = id
	for key: String in _tabs:
		var face := (_tabs[key] as Button).get("face") as Control
		for old in face.get_children():
			old.free()
		var on := key == id
		if on:
			var tail := Kit.pic("tail", Vector2(54, 45), Vector2(133, 66))
			tail.modulate = Color("0B7A4F")
			face.add_child(tail)
		face.add_child(Kit.patch("pill_green" if on else "pill_cream", Vector2(336, 102 if on else 98), Vector2(-8, -7)))
		var word := Kit.label(str(TABS.filter(func(t: Array) -> bool: return t[0] == key)[0][1]), 40, Color.WHITE if on else Kit.INK, Color(0, 0, 0, 0.3) if on else Color.TRANSPARENT)
		word.size = Vector2(320, 74)
		face.add_child(word)
	_fill()


## Another page of things (the arrows, or a finger across the shelves).
func turn(step: int) -> void:
	if tab != "things" or page + step < 0 or page + step >= pages():
		return
	page += step
	AudioManager.play_ui_sound(AudioManager.ui_switch)
	_fill()
	if _turning and _turning.is_valid():
		_turning.kill()
	_body.position.x = 260.0 * float(step)
	_body.modulate.a = 0.0
	_turning = create_tween().set_parallel()
	_turning.tween_property(_body, "position:x", 0.0, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_turning.tween_property(_body, "modulate:a", 1.0, 0.18)


func _fill() -> void:
	_quiet()
	for old in _body.get_children():
		_body.remove_child(old)
		old.queue_free()
	_back.visible = tab == "things" and page > 0
	_next.visible = tab == "things" and page < pages() - 1
	match tab:
		"things":
			_fill_things()
		"stars":
			_fill_stars()
		"friends":
			_fill_friends()


# =============================================================================
# The pages
# =============================================================================

func _fill_things() -> void:
	var won := _things.filter(func(id: String) -> bool: return Rewards.has(id)).size()
	_say_below(Lang.f("%sটার মধ্যে %sটা পেয়েছ   ·   পাতা %s / %s", [KidUI.bn(_things.size()), KidUI.bn(won), KidUI.bn(page + 1), KidUI.bn(pages())]))
	for k in PER_PAGE:
		var i := page * PER_PAGE + k
		if i >= _things.size():
			break
		var id := _things[i]
		var got := Rewards.has(id)
		var card: Button = Kit.PressButton.new()
		card.name = "Thing_%s" % id
		card.size = CARD
		card.position = Vector2(130.0 + (CARD.x + 7.0) * float(k % 4), 6.0 + (CARD.y + 22.0) * float(k / 4))
		var face := card.get("face") as Control
		card.add_child(face)
		var back := Kit.patch("card", CARD + Vector2(18, 26), Vector2(-9, -9))
		face.add_child(back)
		var art := _picture(Rewards.look_of(id), Vector2(196, 176), Vector2((CARD.x - 196.0) * 0.5, 14))
		face.add_child(art)
		var title := Kit.label(Rewards.name_of(id) if got else Lang.f("মিশন %s", KidUI.bn(mission_number(id))), 36, Kit.INK if got else Color("5D5647"))
		title.name = "Title"
		title.position = Vector2(8, 194)
		title.size = Vector2(CARD.x - 16.0, 56)
		title.add_theme_font_size_override("font_size", int(minf(36.0, 36.0 * (CARD.x - 28.0) / maxf(1.0, Kit.font().get_string_size(Lang.t(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x))))
		face.add_child(title)
		if not got:
			back.modulate = Color(0.86, 0.84, 0.78)
			art.modulate = Color(0.16, 0.20, 0.18, 0.40)
			face.add_child(Kit.pic("i_lock", Vector2(84, 84), Vector2(CARD.x * 0.5 + 34.0, 100)))
			var world := str(Curriculum.world(Curriculum.world_of_id(Rewards.mission_of(id))).get("name", ""))
			title.position.y = 180
			var where := Kit.label(world, 22, Color("7A715E"))
			where.name = "World"
			where.position = Vector2(8, 222)
			where.size = Vector2(CARD.x - 16.0, 34)
			face.add_child(where)
		elif Rewards.is_new(id):
			var tag := Kit.badge()
			tag.position = Vector2(CARD.x - tag.get_combined_minimum_size().x + 1.0, -12.0)
			face.add_child(tag)
		card.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			add_child(ThingPopup.new().show_thing(id, got)))
		_body.add_child(card)


## The mission's number on its own map.
static func mission_number(id: String) -> int:
	return Curriculum.mission_index(Rewards.mission_of(id)) + 1


static func _picture(look: String, box: Vector2, at: Vector2) -> TextureRect:
	var node := TextureRect.new()
	node.name = "Picture"
	node.texture = CollectibleArt.picture(look)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.position = at
	node.size = box
	return node


## The 28 letters in rows of seven, the first at the right: a star where one was won.
func _fill_stars() -> void:
	var letters := _letters()
	var won := letters.filter(func(id: String) -> bool: return Rewards.has(Rewards.STAR_PREFIX + id)).size()
	_say_below(Lang.f("%sটা সোনালি তারা   ·   কঠিন হরফ ভালো করে শিখলে তার তারা আসে", KidUI.bn(won)))
	_shelf()
	for i in letters.size():
		var id := letters[i]
		var got := Rewards.has(Rewards.STAR_PREFIX + id)
		var cell: Button = _cell("Star_" + id, i)
		var face := cell.get("face") as Control
		var star := _picture("star", Vector2(124, 124), Vector2(29, 2))
		face.add_child(star)
		if not got:
			star.modulate = Color(0.30, 0.26, 0.18, 0.20)
		var glyph := _glyph(str(ListenManager.get_letter(id)["letter"]), Vector2(64, 56), Vector2(59, 40), Color("6B3A00") if got else Color(0.35, 0.30, 0.22, 0.75))
		face.add_child(glyph)
		cell.pressed.connect(_say.bind(cell, id))


## The 28 letters with their leaves.
func _fill_friends() -> void:
	_say_below("পাতা যত বেশি, হরফটা তত চেনা   ·   ছুঁলে নাম শোনা যায়")
	_shelf()
	var letters := _letters()
	for i in letters.size():
		var id := letters[i]
		var cell: Button = _cell("Friend_" + id, i)
		var face := cell.get("face") as Control
		face.add_child(_glyph(str(ListenManager.get_letter(id)["letter"]), Vector2(130, 82), Vector2(26, 6), Kit.INK))
		var leaves := int(LEAVES.get(Mastery.state(id), 0))
		for k in 3:
			var leaf := _picture("leaf", Vector2(36, 36), Vector2(33.0 + 40.0 * float(k), 92))
			leaf.name = "Leaf_%d" % k
			if k >= leaves:
				leaf.modulate = Color(0.25, 0.25, 0.20, 0.22)
			face.add_child(leaf)
		cell.pressed.connect(_say.bind(cell, id))
	LessonSound.offer(_body, Vector2(800, 300))


func _letters() -> Array[String]:
	var out: Array[String] = []
	for letter: Dictionary in ListenManager.get_all_letters():
		out.append(str(letter["id"]))
	return out


func _shelf() -> void:
	_body.add_child(Kit.patch("panel", Vector2(1420, 612), Vector2(90, -14)))


func _cell(cell_name: String, i: int) -> Button:
	const BOX := Vector2(182, 134)
	var cell: Button = Kit.PressButton.new()
	cell.name = cell_name
	cell.size = BOX
	cell.pivot_offset = BOX * 0.5
	cell.position = Vector2(124.0 + 194.0 * float(6 - i % 7), 14.0 + 141.0 * float(i / 7))
	cell.set("depth", 3.0)
	var face := cell.get("face") as Control
	cell.add_child(face)
	face.add_child(Kit.patch("card", BOX + Vector2(16, 16), Vector2(-8, -6)))
	_body.add_child(cell)
	return cell


static func _glyph(text: String, room: Vector2, at: Vector2, color: Color) -> Label:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard.ink_of(font, text, 100)
	var big := floorf(minf(100.0 * minf(room.x / maxf(ink.size.x, 1.0), room.y / maxf(ink.size.y, 1.0)), room.y * 1.05) / 4.0) * 4.0
	var node := Label.new()
	node.name = "Letter"
	node.text = text
	node.text_direction = Control.TEXT_DIRECTION_RTL
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_override("font", font)
	node.add_theme_font_size_override("font_size", int(big))
	node.add_theme_color_override("font_color", color)
	node.position = at + room * 0.5 - (ink.position + ink.size * 0.5) * big / 100.0
	return node


# =============================================================================
# One letter is heard at a time
# =============================================================================

func _say(cell: Button, id: String) -> void:
	_quiet()
	if not ListenManager.play_letter_sound(id):
		return
	_lit = cell
	var light := Panel.new()
	light.name = "Light"
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	light.position = Vector2(-5, -4)
	light.size = cell.size + Vector2(10, 8)
	var gold := StyleBoxFlat.new()
	gold.draw_center = false
	gold.border_color = Color("FFC22E")
	gold.set_border_width_all(8)
	gold.set_corner_radius_all(30)
	gold.shadow_color = Color(1.0, 0.76, 0.12, 0.55)
	gold.shadow_size = 14
	light.add_theme_stylebox_override("panel", gold)
	(cell.get("face") as Control).add_child(light)
	cell.z_index = 1
	cell.create_tween().tween_property(cell, "scale", Vector2.ONE * 1.08, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_said_for = 0.0


var _said_for: float = 0.0


func _quiet() -> void:
	ListenManager.hush_letter()
	if is_instance_valid(_lit):
		var light := (_lit.get("face") as Control).get_node_or_null("Light")
		if light:
			light.free()
		_lit.z_index = 0
		_lit.create_tween().tween_property(_lit, "scale", Vector2.ONE, 0.18)
	_lit = null


func _process(delta: float) -> void:
	if _lit == null:
		return
	_said_for += delta
	if _said_for > 0.3 and not ListenManager.is_letter_playing():
		_quiet()


# =============================================================================
# Ways
# =============================================================================

## A finger across the shelves turns the page (a card under it is not opened then).
func _input(event: InputEvent) -> void:
	if tab != "things" or has_node("ThingPopup") or not event is InputEventMouseButton or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		_press_x = event.position.x
	elif _press_x != INF:
		var way: float = (event.position.x - _press_x) / maxf(_root.scale.x, 0.01)
		_press_x = INF
		if absf(way) > 130.0:
			turn(-1 if way > 0.0 else 1)
			get_viewport().set_input_as_handled()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_quiet()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
