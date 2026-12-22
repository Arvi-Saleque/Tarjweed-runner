extends Control
## JourneyMap - "হরফের রাজ্য", the map of the first Learning World (opened
## from the home screen's "পথ"). Seventeen missions wind across the page in
## the four places of the letter stages and the kingdom's fair; the child's
## hero stands at the next one. A done mission shows its stars and can be
## played again; a locked one wiggles. On the right Doel suggests what to
## play now: the next mission, or a short revision when old letters are due.
## Along the top: the nine Worlds (the later ones wait, "শীঘ্রই").
## Under the map: আমার সংগ্রহ, আমার গ্রাম and দৌড়ের মাঠ (the stage map).

signal closed
signal mission_requested(entry: Dictionary)
signal stage_map_requested
signal village_requested
signal collection_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const PageScript = preload("res://scripts/ui/world_map_page.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")

const BOARD_RECT := Rect2(40, 50, 1520, 820)
const NODE_SIZE := 104.0
const CHAPTER_ICONS := {1: "village", 2: "ghat", 3: "tea", 4: "forest", 5: "fair",
	6: "village", 7: "ghat", 8: "tea", 9: "ghat", 10: "forest", 11: "fair", 12: "story",
	13: "forest", 14: "fair", 15: "village", 16: "ghat", 17: "tea", 18: "forest", 19: "fair"}
const CHAPTER_COLORS := {1: Color("6FB24A"), 2: Color("3E8ED0"), 3: Color("2E9C6A"), 4: Color("3F6B34"), 5: Color("D9577A"),
	6: Color("2E86AB"), 7: Color("3C6FC0"), 8: Color("2E9C9C"), 9: Color("3E8ED0"), 10: Color("3F6B34"), 11: Color("D9577A"),
	12: Color("8A6BB8"), 13: Color("6A4C9C"), 14: Color("B0569E"), 15: Color("D98E1F"), 16: Color("C9772B"),
	17: Color("B5651D"), 18: Color("7A9A2E"), 19: Color("D9577A")}

## The World shown: "letters" (হরফের রাজ্য) or "joined" (হরফের বন্ধুত্ব).
## Empty: the World the child is in now.
var world_id: String = ""

var _root: Control
var _nodes: Dictionary = {}   # mission id -> Button
var _doel: Control
var _here: Control


static func node_points(count: int = 17) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var xs := [150.0, 344.0, 538.0, 732.0, 926.0, 1120.0]
	for i in 6:
		out.append(Vector2(xs[i], 300.0 + (18.0 if i % 2 else 0.0)))
	for i in 6:
		out.append(Vector2(xs[5 - i], 490.0 + (18.0 if i % 2 else 0.0)))
	var last := maxi(5, count - 12)
	for i in last:
		var x: float = xs[i] + 40.0 if last <= 5 else lerpf(190.0, 1110.0, float(i) / float(last - 1))
		out.append(Vector2(x, 680.0 + (18.0 if i % 2 else 0.0)))
	return out


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if world_id.is_empty():
		world_id = Journey.current_world()
	_root = KidUI.make_screen(self, Color(0.04, 0.10, 0.05, 0.5))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	KidUI.open_screen(self, _root)


func _build() -> void:
	var board := KidUI.make_board(BOARD_RECT.size)
	board.position = BOARD_RECT.position
	_root.add_child(board)
	var page := Control.new()
	page.set_script(PageScript)
	page.set("points", node_points(Curriculum.missions_of(world_id).size()))
	page.size = KidUI.BASE_SIZE
	page.set("clip", BOARD_RECT.grow(-28))
	_root.add_child(page)

	var ribbon := KidUI.make_ribbon(str(Curriculum.world(world_id).get("name", "হরফের রাজ্য")), 560, KidUI.COL_RIBBON, 44)
	ribbon.position = Vector2(520, 6)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(80.0)
	close.position = Vector2(1490, 20)
	close.pressed.connect(_close)
	_root.add_child(close)

	_build_worlds()
	_build_path()
	_build_suggestion()
	_build_bottom()

	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("home", Vector2(1290, 770))
	_doel.set("bird_scale", 0.9)
	_doel.set("bubble_offset", Vector2(-640, -14))
	_doel.set("bubble_width", 560.0)
	_root.add_child(_doel)
	var line := "journey_hello"
	if Journey.revision_due(world_id):
		line = "journey_revision"
	elif Journey.done_count(world_id) > 0:
		line = "journey_next"
	elif world_id == Curriculum.WORLD_JOINED:
		line = "w2_hello"
	elif world_id == Curriculum.WORLD_MUQ:
		line = "w3_hello"
	elif world_id == Curriculum.WORLD_HARAKAT:
		line = "w4_hello"
	elif world_id == Curriculum.WORLD_TANWEEN:
		line = "w5_hello"
	elif world_id == Curriculum.WORLD_WORDS:
		line = "w6_hello"
	elif world_id == Curriculum.WORLD_KHARI:
		line = "w7_hello"
	_doel.call("say", line, "", 4.0)


## The 17 Worlds (one per Qaida lesson) along the top: open ones in their
## colour; a development preview (debug builds) is marked; the rest wait.
func _build_worlds() -> void:
	var x := 100.0
	for world in Curriculum.WORLDS:
		var id := str(world["id"])
		var open := Curriculum.is_world_available(id)
		var preview := Curriculum.is_world_preview(id)
		var badge := Button.new()
		badge.focus_mode = Control.FOCUS_NONE
		badge.size = Vector2(72, 74)
		badge.position = Vector2(x, 120)
		var color: Color = world["color"]
		KidUI.apply_candy_style(badge, color if open else Color("9A9A8E"), 18)
		var label := KidUI.make_label(KidUI.bn(int(world["num"])), 30, Color.WHITE)
		label.position = Vector2(0, 2)
		label.size = Vector2(72, 44)
		badge.add_child(label)
		var reachable := open and Journey.world_unlocked(id)
		var tag := KidUI.make_label("প্রিভিউ" if preview else ("" if open else "শীঘ্রই"), 12, Color.WHITE)
		tag.position = Vector2(0, 44)
		tag.size = Vector2(72, 26)
		badge.add_child(tag)
		badge.name = "World_%s" % id
		badge.tooltip_text = str(world["name"])
		if not reachable:
			badge.modulate = Color(1, 1, 1, 0.75)
			badge.pressed.connect(_wiggle.bind(badge))
		else:
			badge.pressed.connect(_show_world.bind(id))
		if reachable and id == world_id:
			var ring := Panel.new()
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.position = Vector2(-6, -6)
			ring.size = badge.size + Vector2(12, 12)
			var style := KidUI.make_style(Color(0, 0, 0, 0), Color("FFD54A"), 6, 22, 0)
			style.draw_center = false
			ring.add_theme_stylebox_override("panel", style)
			badge.add_child(ring)
		_root.add_child(badge)
		x += 80.0


func _build_path() -> void:
	var points := node_points(Curriculum.missions_of(world_id).size())
	var next_id := Journey.next_mission_id(world_id)
	var chapter_seen := {}
	var missions := Curriculum.missions_of(world_id)
	for i in missions.size():
		var entry: Dictionary = missions[i]
		var id := str(entry["id"])
		var chapter := int(entry["chapter"])
		var color: Color = CHAPTER_COLORS.get(chapter, KidUI.COL_BUTTON)
		var unlocked := Journey.is_unlocked(id)
		var done := Journey.is_done(id)
		var node := Button.new()
		node.name = "Mission_%s" % id
		node.focus_mode = Control.FOCUS_NONE
		node.size = Vector2(NODE_SIZE, NODE_SIZE)
		node.pivot_offset = node.size * 0.5
		node.position = points[i] - node.size * 0.5
		KidUI.apply_candy_style(node, color if unlocked else Color("A8A89C"), int(NODE_SIZE * 0.5))
		var icon := Control.new()
		icon.set_script(MapIconScript)
		icon.set("kind", "treasure" if bool(entry.get("chapter_end", false)) else str(CHAPTER_ICONS.get(chapter, "village")))
		icon.set("locked", not unlocked)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(12, 8)
		icon.size = Vector2(80, 80)
		node.add_child(icon)
		var num := KidUI.make_label(KidUI.bn(i + 1), 26, Color.WHITE)
		num.add_theme_color_override("font_outline_color", color.darkened(0.5))
		num.add_theme_constant_override("outline_size", 6)
		num.position = Vector2(-12, -14)
		num.size = Vector2(44, 40)
		node.add_child(num)
		if done:
			var stars := HBoxContainer.new()
			stars.add_theme_constant_override("separation", 2)
			stars.position = Vector2(8, NODE_SIZE - 6)
			stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for k in 3:
				stars.add_child(KidUI.make_star(28, k < Journey.stars(id)))
			node.add_child(stars)
		if not unlocked:
			var lock := Control.new()
			lock.set_script(MapIconScript)
			lock.set("kind", "lock")
			lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
			lock.position = Vector2(NODE_SIZE - 38, -6)
			lock.size = Vector2(40, 40)
			node.add_child(lock)
			node.pressed.connect(_wiggle.bind(node))
		else:
			node.pressed.connect(_open_mission.bind(entry))
		_root.add_child(node)
		_nodes[id] = node
		if not chapter_seen.has(chapter):
			chapter_seen[chapter] = true
			var flag := KidUI.make_label(str(Curriculum.chapter(chapter).get("name", "")), 20, KidUI.COL_INK)
			flag.add_theme_stylebox_override("normal", KidUI.make_style(Color(1, 0.98, 0.9, 0.92), color, 3, 14, 8))
			flag.position = points[i] + Vector2(-70, -NODE_SIZE * 0.5 - 46)
			flag.size = Vector2(140, 34)
			_root.add_child(flag)
		if id == next_id:
			KidUI.breathe(node, 0.06, 1.4)
			_here = Control.new()
			_here.set_script(MapIconScript)
			_here.set("kind", "hero")
			_here.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_here.size = Vector2(64, 64)
			_here.position = points[i] + Vector2(46, -26)
			_root.add_child(_here)
			KidUI.bob(_here, 8.0, 1.1)


func _build_suggestion() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.96), KidUI.COL_PANEL_LINE, 4, 30, 16))
	panel.position = Vector2(1210, 220)
	panel.custom_minimum_size = Vector2(320, 320)
	_root.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var entry := Journey.recommended(world_id)
	var revision := bool(entry.get("revision", false))
	if Journey.world_done(world_id) and not revision:
		var wins := {"joined": "সব বন্ধুত্ব জয়!", "muqattaat": "সব রহস্য জয়!", "harakat": "সব হরকত জয়!",
			"tanween": "সব তানবীন জয়!", "mashq_harakat": "সব শব্দ জয়!", "khari": "সব খাড়া হরকত জয়!"}
		box.add_child(KidUI.make_label(str(wins.get(world_id, "পুরো রাজ্য জয়!")), 30, KidUI.COL_DARK_GREEN))
	box.add_child(KidUI.make_label("দোয়েলের রিভিশন" if revision else "পরের অভিযান", 26, KidUI.COL_SOFT))
	var title := KidUI.make_label(str(entry.get("title", "")), 30, KidUI.COL_DARK_GREEN)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size = Vector2(290, 0)
	box.add_child(title)
	var letters := HBoxContainer.new()
	letters.alignment = BoxContainer.ALIGNMENT_CENTER
	letters.add_theme_constant_override("separation", 6)
	box.add_child(letters)
	var shown: Array[String] = []
	for id in (entry.get("new", []) if not (entry.get("new", []) as Array).is_empty() else entry.get("review", [])):
		if shown.size() >= 5 or str(id) == "*":
			continue
		shown.append(str(id))
		letters.add_child(KidUI.make_letter_tile(str(ListenManager.get_letter(str(id)).get("letter", "")), Vector2(54, 62), 36))
	var play := KidUI.make_glossy_button("▶", 56, Vector2(180, 100), KidUI.COL_BUTTON, 50)
	play.name = "PlayNext"
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.pressed.connect(_open_mission.bind(entry))
	box.add_child(play)
	KidUI.breathe(play, 0.05, 1.6)


func _build_bottom() -> void:
	var items := [
		["collection", "treasure", "আমার সংগ্রহ", KidUI.COL_FUN],
		["village", "my_village", "আমার গ্রাম", Color("4C9A3F")],
		["stages", "map", "দৌড়ের মাঠ", KidUI.COL_WOOD],
		["qaida", "story", "আমার কায়দা", Color("6A4C9C")],
	]
	for i in items.size():
		var info: Array = items[i]
		var tile := KidUI.make_picture_button(str(info[1]), str(info[2]), Vector2(200, 150), info[3], 24)
		tile.name = "Bottom_%s" % info[0]
		KidUI.add_shine(tile, 20)
		tile.position = Vector2(110.0 + 128.0 * float(i), 772.0)
		tile.scale = Vector2(0.55, 0.55)
		tile.pressed.connect(_on_bottom.bind(str(info[0])))
		_root.add_child(tile)
		if info[0] == "collection" and Rewards.has_new("collect"):
			KidUI.add_new_tag(tile, Vector2(110, -14))
		if info[0] == "village" and Rewards.has_new("village"):
			KidUI.add_new_tag(tile, Vector2(110, -14))


func _on_bottom(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	match id:
		"collection":
			collection_requested.emit()
		"village":
			village_requested.emit()
		"stages":
			stage_map_requested.emit()
		"qaida":
			open_qaida()


## আমার কায়দা: the book-style reading page, over the map.
func open_qaida() -> Control:
	var screen := Control.new()
	screen.name = "MyQaida"
	screen.set_script(load("res://scripts/learning/my_qaida.gd"))
	add_child(screen)
	return screen


func _open_mission(entry: Dictionary) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	mission_requested.emit(entry)


## Shows another World's map (a World the child has reached).
func _show_world(id: String) -> void:
	if id == world_id:
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	world_id = id
	_nodes.clear()
	for child in _root.get_children():
		child.queue_free()
	_build()


func _wiggle(node: Control) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var tween := create_tween()
	tween.tween_property(node, "rotation", 0.12, 0.08)
	tween.tween_property(node, "rotation", -0.12, 0.12)
	tween.tween_property(node, "rotation", 0.0, 0.08)


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
