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
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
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
var _close_button: Control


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
	if Tutorial.due("map"):
		start_tour.call_deferred()


## Doel's map tour (the first time the map opens): the road of missions,
## the glowing next one, and the way back home.
func start_tour() -> Control:
	if _doel:
		_doel.call("hush")
	var next := _nodes.get(Journey.next_mission_id(world_id), null) as Control
	var steps: Array = [{"line": "tut_map_hello", "gesture": "look"}]
	if next:
		steps.append({"target": next, "line": "tut_map_next"})
	if has_node("PlayNext") or _root.has_node("PlayNext"):
		steps.append({"target": _root.get_node("PlayNext"), "line": "tut_map_play"})
	if _close_button:
		steps.append({"target": _close_button, "line": "tut_map_close"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "map"
	tour.host_doel = _doel
	tour.steps = steps
	add_child(tour)
	return tour


func _build() -> void:
	if _storybook():
		_build_storybook()
		_add_doel(Vector2(1556, 650), 0.62, Vector2(-600, -40))
		return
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
	_close_button = close

	_build_worlds(_root, 120.0)
	_build_path()
	_build_suggestion()
	_build_bottom()
	_add_doel(Vector2(1290, 770))


func _add_doel(home: Vector2, bird_scale: float = 0.9, bubble_offset: Vector2 = Vector2(-640, -14)) -> void:
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("home", home)
	_doel.set("bird_scale", bird_scale)
	_doel.set("bubble_offset", bubble_offset)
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
func _build_worlds(parent: Control, y: float) -> void:
	var x := 100.0
	for world in Curriculum.WORLDS:
		var id := str(world["id"])
		var open := Curriculum.is_world_available(id)
		var preview := Curriculum.is_world_preview(id)
		var badge := Button.new()
		badge.focus_mode = Control.FOCUS_NONE
		badge.size = Vector2(72, 74)
		badge.position = Vector2(x, y)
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
		parent.add_child(badge)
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


# =============================================================================
# World 1 as a storybook map (premium prototype)
# =============================================================================

## Mission points along the road through the five places of World 1.
const STORY_POINTS: Array[Vector2] = [Vector2(150, 770), Vector2(290, 715), Vector2(430, 772), Vector2(575, 708),
	Vector2(985, 752), Vector2(1115, 690), Vector2(1240, 748), Vector2(1350, 668), Vector2(1450, 515), Vector2(1300, 448),
	Vector2(1150, 500), Vector2(1000, 438), Vector2(640, 470), Vector2(490, 410), Vector2(340, 465), Vector2(190, 410), Vector2(310, 245)]

const StorybookLandScript = preload("res://scripts/learning/premium/storybook_land.gd")
const SoftUI = preload("res://scripts/ui/premium/soft_ui.gd")

var _worlds_box: Control


func _storybook() -> bool:
	return world_id == Curriculum.WORLD_LETTERS and Curriculum.missions_of(world_id).size() == STORY_POINTS.size()


func _build_storybook() -> void:
	var missions := Curriculum.missions_of(world_id)
	var next_id := Journey.next_mission_id(world_id)
	var here := 0
	for i in missions.size():
		if str(missions[i]["id"]) == next_id:
			here = i
		elif Journey.is_done(str(missions[i]["id"])) and next_id.is_empty():
			here = i
	# The painted land never changes: it is drawn once into a texture (one
	# draw call a frame); only its small moving layer stays live.
	var bake := SubViewport.new()
	bake.size = Vector2i(KidUI.BASE_SIZE)
	bake.transparent_bg = false
	bake.disable_3d = true
	bake.render_target_update_mode = SubViewport.UPDATE_ONCE
	_root.add_child(bake)
	var land := Control.new()
	land.set_script(StorybookLandScript)
	land.size = KidUI.BASE_SIZE
	land.name = "Land"
	var road: PackedVector2Array = StorybookLandScript.smooth(STORY_POINTS)
	land.set("road", road)
	land.set("reached", float(here) / float(STORY_POINTS.size() - 1))
	var live := Control.new()
	live.name = "LandLive"
	live.size = KidUI.BASE_SIZE
	live.mouse_filter = Control.MOUSE_FILTER_IGNORE
	land.set("animated_parent", live)
	bake.add_child(land)
	var picture := TextureRect.new()
	picture.name = "LandPicture"
	picture.texture = bake.get_texture()
	picture.size = KidUI.BASE_SIZE
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(picture)
	_root.add_child(live)
	# Top: the World's name on a small soft pill, the Worlds button, close.
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style := KidUI.make_style(Color(1, 1, 1, 0.9), Color("2E8B45"), 4, 34, 10)
	pill_style.content_margin_left = 34
	pill_style.content_margin_right = 34
	pill_style.shadow_color = Color(0, 0, 0, 0.15)
	pill_style.shadow_size = 8
	pill_style.shadow_offset = Vector2(0, 4)
	pill.add_theme_stylebox_override("panel", pill_style)
	pill.add_child(KidUI.make_label(str(Curriculum.world(world_id).get("name", "হরফের রাজ্য")), 38, Color("1E5128")))
	pill.position = Vector2(620, 18)
	_root.add_child(pill)
	pill.resized.connect(func() -> void: pill.position.x = 800.0 - pill.size.x * 0.5)
	var worlds_button: Button = SoftUI.OrbButton.new().setup("world", Color("2E86C1"), 96.0)
	worlds_button.name = "Worlds"
	worlds_button.position = Vector2(26, 18)
	worlds_button.pressed.connect(_toggle_worlds)
	_root.add_child(worlds_button)
	var close := KidUI.make_close_button(84.0)
	close.position = Vector2(1490, 20)
	close.pressed.connect(_close)
	_root.add_child(close)
	_close_button = close
	# The road's missions.
	for i in missions.size():
		var entry: Dictionary = missions[i]
		var id := str(entry["id"])
		var node := StoryNode.new()
		node.name = "Mission_%s" % id
		node.state = "done" if Journey.is_done(id) else ("here" if i == here else ("open" if Journey.is_unlocked(id) else "locked"))
		node.stars = Journey.stars(id)
		node.number = i + 1
		node.chest = bool(entry.get("chapter_end", false))
		node.color = CHAPTER_COLORS.get(int(entry["chapter"]), KidUI.COL_BUTTON)
		node.setup(STORY_POINTS[i])
		if node.state == "locked":
			node.pressed.connect(_wiggle.bind(node))
		else:
			node.pressed.connect(_open_mission.bind(entry))
		_root.add_child(node)
		_nodes[id] = node
		if node.state == "here":
			_here = Control.new()
			_here.set_script(MapIconScript)
			_here.set("kind", "hero")
			_here.set("draw_badge", false)
			_here.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_here.size = Vector2(78, 78)
			_here.position = STORY_POINTS[i] + Vector2(34, -96)
			_root.add_child(_here)
			KidUI.bob(_here, 10.0, 1.0)
	# The next thing to play (a mission or Doel's revision), bottom right.
	# Doel's revision (when old letters are due) gets its own round ▶ at
	# the bottom right; otherwise the glowing stop on the road is the one
	# thing to press.
	var entry_next := Journey.recommended(world_id)
	if str(entry_next.get("id", "")) != next_id:
		var play: Button = SoftUI.PlayOrb.new()
		play.name = "PlayNext"
		play.size = Vector2(176, 176)
		play.position = Vector2(1384, 712)
		play.set("base_color", Color("2E86C1"))
		play.pressed.connect(_open_mission.bind(entry_next))
		_root.add_child(play)
	# Four small round doors, top right (pictures only).
	var doors := [["collection", "treasure", KidUI.COL_FUN], ["village", "my_village", Color("4C9A3F")],
		["stages", "map", KidUI.COL_WOOD], ["qaida", "story", Color("6A4C9C")]]
	for i in doors.size():
		var info: Array = doors[i]
		var orb: Button = SoftUI.OrbButton.new().setup(str(info[1]), info[2], 78.0)
		orb.name = "Bottom_%s" % info[0]
		orb.position = Vector2(1048 + 92.0 * float(i), 26)
		orb.pressed.connect(_on_bottom.bind(str(info[0])))
		_root.add_child(orb)
		if info[0] == "collection" and Rewards.has_new("collect"):
			KidUI.add_new_tag(orb, Vector2(48, -12))
		if info[0] == "village" and Rewards.has_new("village"):
			KidUI.add_new_tag(orb, Vector2(48, -12))
	# The Worlds (hidden until the round button is pressed).
	_worlds_box = Control.new()
	_worlds_box.name = "WorldsBox"
	_worlds_box.visible = false
	_worlds_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_worlds_box)
	var shade := Panel.new()
	shade.position = Vector2(80, 110)
	shade.size = Vector2(1440, 110)
	var shade_style := KidUI.make_style(Color(1, 1, 1, 0.94), Color("2E86C1"), 4, 40, 0)
	shade_style.shadow_color = Color(0, 0, 0, 0.2)
	shade_style.shadow_size = 12
	shade.add_theme_stylebox_override("panel", shade_style)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_worlds_box.add_child(shade)
	_build_worlds(_worlds_box, 128.0)


func _toggle_worlds() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_worlds_box.visible = not _worlds_box.visible
	if _worlds_box.visible:
		_worlds_box.modulate.a = 0.0
		_worlds_box.create_tween().tween_property(_worlds_box, "modulate:a", 1.0, 0.2)


## One stop on the storybook road: a gold medal with stars (done), a big
## green orb that breathes with a ripple (here), a cream stone (open but
## later), a small grey stone (locked). Chapter ends carry a little chest.
class StoryNode extends Button:
	const KidUIRef = preload("res://scripts/ui/kid_ui.gd")
	const D = preload("res://scripts/ui/premium/soft_draw.gd")
	var state: String = "locked"
	var stars: int = 0
	var number: int = 1
	var chest: bool = false
	var color: Color = Color("2FA35A")
	var t: float = 0.0
	var press: float = 0.0
	func setup(at: Vector2) -> void:
		var d := 132.0 if state == "here" else (96.0 if state != "locked" else 70.0)
		size = Vector2(d, d)
		position = at - size * 0.5
		pivot_offset = size * 0.5
		flat = true
		focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button_down.connect(func() -> void: press = 1.0)
		if chest:
			var icon := Control.new()
			icon.set_script(load("res://scripts/ui/map_icon.gd"))
			icon.set("kind", "treasure")
			icon.set("draw_badge", false)
			icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			icon.size = Vector2(46, 46)
			icon.position = Vector2(d - 30, -18)
			add_child(icon)
	func _process(delta: float) -> void:
		t += delta
		press = move_toward(press, 0.0, delta * 5.0)
		if state == "here":
			scale = Vector2.ONE * (1.0 + 0.05 * sin(t * 3.0) - 0.08 * press)
		else:
			scale = Vector2.ONE * (1.0 - 0.08 * press)
		if state == "here" or press > 0.0:
			queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5
		var ink := D.Paint.new()
		ink.soft_shadow(c + Vector2(0, r * 0.8), r * 0.85, 0.3)
		var font: Font = UITheme.font_bangla if UITheme.font_bangla else ThemeDB.fallback_font
		match state:
			"here":
				for k in 2:
					var f := fmod(t * 0.7 + 0.5 * float(k), 1.0)
					draw_arc(c, r * (0.8 + 0.5 * f), 0.0, TAU, 40, Color(1, 1, 1, 0.7 * (1.0 - f)), 6.0, true)
				ink.disc(c, r * 0.8, Color("FFC94A"))
				ink.glossy_disc(c, r * 0.7, Color("2FA35A"))
				ink.rounded_triangle(c + Vector2(r * 0.06, 0), r * 0.62, Color.WHITE)
				ink.put(self)
			"done":
				ink.disc(c, r * 0.8, Color.WHITE)
				ink.glossy_disc(c, r * 0.7, Color("F2B84B"))
				ink.put(self)
				_num(font, c, r * 0.62, Color.WHITE, Color("A86A10"))
				for k in 3:
					var a := PI * 0.5 + (float(k) - 1.0) * 0.55
					var p := c + Vector2(cos(a), sin(a)) * r * 0.86
					_star(ink, p, r * 0.2, k < stars)
				ink.put(self)
			"open":
				ink.disc(c, r * 0.72, Color.WHITE)
				ink.glossy_disc(c, r * 0.64, color)
				ink.put(self)
				_num(font, c, r * 0.6, Color.WHITE, color.darkened(0.45))
			_:
				ink.disc(c, r * 0.7, Color("E9E2CF"))
				ink.disc(c + Vector2(0, -r * 0.08), r * 0.6, Color("F7F2E4"))
				ink.disc(c + Vector2(-r * 0.22, -r * 0.25), r * 0.12, Color(1, 1, 1, 0.8))
				ink.put(self)
	func _num(font: Font, c: Vector2, s: float, fill: Color, outline: Color) -> void:
		var text := KidUIRef.bn(number)
		var fs := int(s)
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var p := c + Vector2(-w * 0.5, fs * 0.36)
		draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, outline)
		draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, fill)
	func _star(ink: D.Paint, p: Vector2, r: float, filled: bool) -> void:
		var pts := PackedVector2Array()
		for i in 10:
			var a := -PI * 0.5 + TAU * float(i) / 10.0
			pts.append(p + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
		# A fan from the middle: the star has dents.
		var fan := PackedVector2Array([p])
		fan.append_array(pts)
		fan.append(pts[0])
		ink.shape(fan, Color("FFD54A") if filled else Color(1, 1, 1, 0.6))
		for i in 10:
			ink.bar(pts[i], pts[(i + 1) % 10], 2.0, Color("B8740F") if filled else Color(0.5, 0.45, 0.35, 0.6))
