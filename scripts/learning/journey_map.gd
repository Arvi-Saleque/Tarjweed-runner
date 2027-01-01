extends Control
## JourneyMap - the living map of one Learning World (opened from an island
## of "শেখার জগৎ"). The missions stand along a country road that is moved
## with a finger; the child's own hero waits at the next one, Doel beside.
##
## A tap on a number chooses it: the hero walks there and the panel below
## tells its number, its name and its letters. "চলো" starts it ("আবার খেলি"
## when it is done). A locked one can be looked at; the panel says what opens
## it. Coming back from a mission the new stars land one by one, the next
## lock opens and the hero walks on; a tap skips all that.
##
## The 3D road is MapWorld. What is done, open and next comes from Journey.

signal closed
signal back_requested(world: String)
signal mission_requested(entry: Dictionary)
signal stage_map_requested
signal village_requested
signal collection_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const MapWorld = preload("res://scripts/learning/premium/map_world.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const DailyButton = preload("res://scripts/learning/premium/daily_button.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")

const PANEL := Rect2(322, 728, 956, 156)
const GO := Vector2(330, 112)
const LETTERS := Vector2(250, 104)
const SLIP := 16.0            # a finger that moved less than this has tapped
## Hello of a World nobody has begun yet.
const HELLO := {"letters": "journey_hello", "joined": "w2_hello", "muqattaat": "w3_hello", "harakat": "w4_hello",
	"tanween": "w5_hello", "mashq_harakat": "w6_hello", "khari": "w7_hello"}

## What the map showed last: World -> {"stars": {id: n}, "next": id}. What is
## more than this when the map opens again has just been earned.
static var _seen: Dictionary = {}
## The World whose map a mission was started from ("" = from Home): that map
## opens again when the mission ends, also after the run (another scene).
static var return_to: String = ""

## The World shown. Empty: the World the child is in now.
var world_id: String = ""

var _root: Control
var _stage: Control
var _map: Node
var _nodes: Dictionary = {}   # mission id -> MapNode
var _order: Array[Control] = []
var _missions: Array[Dictionary] = []
var _current: int = -1        # the next mission (-1: the World is finished)
var _selected: int = 0
var _doel: Control            # Doel's words (the bird itself is in the 3D)
var _close_button: Control
var _way_back: Button
var _left: Control
var _right: Control
var _low: Control
var _low_left: Control
var _low_right: Control
var _number: Label
var _title: Label
var _letters: Control
var _hint: Label
var _go: Button
var _go_word: Label
var _anew: Button            # only with "--open", for testing
var _held: bool = false
var _moved: float = 0.0
var _pull: float = 0.0        # the finger's speed, pixels a second
var _show: Tween              # the celebration
var _show_end: Callable
var _leaving: bool = false
var _banner: Control          # "লেভেল ৪ শেষ!" while the stars land


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if world_id.is_empty():
		world_id = Journey.current_world()
	_missions = Curriculum.missions_of(world_id)
	_current = Curriculum.mission_index(Journey.next_mission_id(world_id)) if not Journey.world_done(world_id) else -1
	_stage = Stage3D.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_map = MapWorld.new()
	add_child(_map)
	_map.setup(_stage, world_id)
	_root = KidUI.make_screen(self, Color.TRANSPARENT)
	_build()
	resized.connect(_fit)
	_fit()
	var earned := _earned()
	_selected = _current if _current >= 0 else _missions.size() - 1
	if earned.is_empty():
		_map.look_at_x(_map.node_point(_selected).x)
		_map.stand_at(_selected)
		_say_hello()
	else:
		_celebrate(earned)
	_remember(world_id)
	_show_selected()
	# (Back from a mission there is nothing under this page to fade from.)
	if return_to.is_empty():
		KidUI.open_screen(self, null)
	if Tutorial.due("map") and not _show_running():   # (else after the stars: see _celebrate)
		start_tour.call_deferred()


## Doel's map tour (the first time the map opens): the road of missions,
## the glowing next one, and the way back home.
func start_tour() -> Control:
	_doel.call("hush")
	var next := _nodes.get(Journey.next_mission_id(world_id), null) as Control
	var steps: Array = [{"line": "tut_map_hello", "gesture": "look"}]
	if next:
		steps.append({"target": next, "line": "tut_map_next"})
	steps.append({"target": _go, "line": "tut_map_play"})
	steps.append({"target": _close_button, "line": "tut_map_close"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "map"
	tour.host_doel = _doel
	tour.steps = steps
	add_child(tour)
	return tour


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	# One finger for everything on the road: it moves the road, or taps.
	var finger := Control.new()
	finger.name = "Finger"
	finger.position = Vector2(-1000, -500)
	finger.size = Vector2(3600, 1900)
	finger.gui_input.connect(_on_finger)
	_root.add_child(finger)
	for i in _missions.size():
		var id := str(_missions[i]["id"])
		var node := MapNode.new().setup(i, _state(i), Journey.stars(id))
		node.name = "Mission_%s" % id
		node.pressed.connect(select.bind(i))
		_root.add_child(node)
		_nodes[id] = node
		_order.append(node)
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("show_bird", false)
	_doel.set("bubble_offset", Vector2(-240, -385))
	_doel.set("bubble_width", 440.0)
	_root.add_child(_doel)

	_left = _edge()
	_right = _edge()
	_low = _edge()
	_low_left = _edge()
	_low_right = _edge()
	var ribbon := Kit.ribbon(str(Curriculum.world(world_id).get("name", "")), 660, 58)
	ribbon.name = "Ribbon"
	var title := ribbon.get_node("Title") as Label
	if Kit.font().get_string_size(Lang.t(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, 58).x > 470.0:
		title.add_theme_font_size_override("font_size", 48)
	(ribbon.get_node("Title") as Control).position.y = 1.0
	ribbon.position = Vector2(470, 10)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_back)
	_left.add_child(back)
	var close: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	close.name = "Close"
	close.position = Vector2(1478, 18)
	close.pressed.connect(_close)
	_right.add_child(close)
	_close_button = close
	_build_panel()
	_build_doors()
	_build_daily()
	_build_way_back()
	_build_anew()


func _edge() -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(node)
	return node


func _build_panel() -> void:
	var panel := Control.new()
	panel.name = "Panel"
	panel.position = PANEL.position
	panel.size = PANEL.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_low.add_child(panel)
	panel.add_child(Kit.patch("card", PANEL.size + Vector2(24, 24), Vector2(-12, -8)))
	_number = Kit.label("", 48)
	_number.name = "Number"
	_number.position = Vector2(20, 6)
	_number.size = Vector2(312, 66)
	panel.add_child(_number)
	_title = Kit.label("", 32, Kit.GREEN)
	_title.name = "Title"
	_title.position = Vector2(20, 76)
	_title.size = Vector2(312, 58)
	panel.add_child(_title)
	_letters = Control.new()
	_letters.name = "Letters"
	_letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letters.position = Vector2(336, 18)
	_letters.size = LETTERS
	panel.add_child(_letters)
	_hint = Kit.label("", 30, Color("8A5A10"))
	_hint.add_theme_constant_override("line_spacing", -16)
	_hint.name = "Hint"
	_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint.position = Vector2(350, 14)
	_hint.size = Vector2(236, 118)
	panel.add_child(_hint)
	var line := ColorRect.new()
	line.color = Color(Kit.GOLD, 0.55)
	line.position = Vector2(594, 28)
	line.size = Vector2(3, PANEL.size.y - 56)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)
	_go = Kit.PressButton.new()
	_go.name = "Go"
	_go.size = GO
	_go.position = Vector2(608, 20)
	var face := _go.get("face") as Control
	_go.add_child(face)
	for art in ["tab_on", "tab_off"]:
		var back := Kit.patch(art, GO + Vector2(20, 20), Vector2(-10, -7))
		back.name = art
		face.add_child(back)
	_go_word = Kit.label("", 66, Color.WHITE, Color(0, 0.20, 0.12, 0.6))
	_go_word.name = "Word"
	face.add_child(_go_word)
	var sign := Kit.pic("s_arrow", Vector2(92, 92))
	sign.name = "Sign"
	face.add_child(sign)
	_go.pressed.connect(_on_go)
	panel.add_child(_go)
	KidUI.breathe(_go, 0.02, 2.2)


## For whoever tests the game (all levels open, "--open"): plays the chosen level as if for the first time. A child never sees it.
func _build_anew() -> void:
	if not Curriculum.stage3_open():
		return
	_anew = Kit.PillButton.new().setup("নতুন করে", "blue", Vector2(250, 84), 40)
	_anew.name = "Anew"
	_anew.position = Vector2(1190, 24)
	_anew.pressed.connect(func() -> void:
		var entry := Curriculum.mission(str(_missions[_selected]["id"]))
		if _leaving or entry.is_empty():
			return
		Journey.start_anew(entry)
		_forget_shown(str(entry["id"]))
		_open_mission(_missions[_selected]))
	_right.add_child(_anew)


## (The stars this map has shown of a level that begins anew.)
func _forget_shown(_id: String) -> void:
	pass


## A small arrow at the edge where the chosen mission is, when the road was moved
## away from it: back there with one tap.
func _build_way_back() -> void:
	_way_back = Kit.RoundButton.new().setup("green", 88.0, "s_arrow", 0.66)
	_way_back.name = "WayBack"
	(_way_back.get("mark") as Control).pivot_offset = Vector2.ONE * 88.0 * 0.33
	_way_back.visible = false
	_way_back.pressed.connect(func() -> void:
		_finish_show()
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_map.glide(_map.node_point(_selected).x, 0.7))
	var tag := Kit.label("", 34)
	tag.name = "Tag"
	tag.position = Vector2(12, 78)
	tag.size = Vector2(64, 40)
	_way_back.add_child(Kit.patch("pill_cream", Vector2(100, 88), Vector2(-6, 58)))
	_way_back.add_child(tag)
	_root.add_child(_way_back)


func _place_way_back() -> void:
	var far: float = _map.node_point(_selected).x - _map.eye_x
	var gone: bool = absf(far) > _map.half_view() + 0.4 and not _show_running()
	if gone and not _way_back.visible:
		(_way_back.get_node("Tag") as Label).text = KidUI.bn(_selected + 1)
		KidUI.pop_in(_way_back)
	_way_back.visible = gone
	if gone:
		(_way_back.get("mark") as Control).rotation = 0.0 if far > 0.0 else PI
		_way_back.position = Vector2(1486.0 + KidUI.room(_root).x if far > 0.0 else 26.0 - KidUI.room(_root).x, 226)


## Four small doors at the bottom left, and Doel's revision when it is time.
func _build_doors() -> void:
	var doors := [["collection", "i_chest", "আমার সংগ্রহ"], ["village", "i_home", "আমার গ্রাম"], ["stages", "i_field", "দৌড়ের মাঠ"], ["qaida", "i_book", "আমার কায়দা"]]
	for i in doors.size():
		var info: Array = doors[i]
		var door: Button = Kit.RoundButton.new().setup("cream", 98.0, str(info[1]), 0.80)
		door.name = "Bottom_%s" % info[0]
		door.tooltip_text = str(info[2])
		door.position = Vector2(24.0 + 112.0 * float(i % 2), 668.0 + 110.0 * float(i / 2))
		door.pressed.connect(_on_bottom.bind(str(info[0])))
		_low_left.add_child(door)
		if info[0] == "collection" and Rewards.has_new("collect"):
			_new_tag(door)
		if info[0] == "village" and (Rewards.has_new("village") or Rewards.has_new("milestone")):
			_new_tag(door)
	var advice := Journey.recommended(world_id)
	if bool(advice.get("revision", false)) and Daily.sign_for(world_id).is_empty():      # (else the little adventure stands there: one button for old friends, not two)
		var again: Button = Kit.RoundButton.new().setup("purple", 128.0, "s_play", 0.66)
		again.name = "PlayNext"
		again.position = Vector2(1440, 712)
		again.pressed.connect(_open_mission.bind(advice))
		var word := Kit.label("রিভিশন", 30)
		word.position = Vector2(-26, 116)
		word.size = Vector2(180, 44)
		again.add_child(Kit.patch("pill_cream", Vector2(156, 60), Vector2(-14, 112)))
		again.add_child(word)
		_low_right.add_child(again)
		KidUI.breathe(again, 0.05, 1.6)


## The little adventure of the day, for whoever likes: small, at the side, never in front of "চলো".
func _build_daily() -> void:
	var button := DailyButton.make(world_id, 104.0)
	if button == null:
		return
	button.position = Vector2(1442, 716)
	button.pressed.connect(func() -> void:
		var entry := Daily.open(world_id)
		if not entry.is_empty():
			_open_mission(entry))
	_low_right.add_child(button)


func _new_tag(door: Control) -> void:
	var small := Control.new()
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	small.scale = Vector2.ONE * 0.62
	small.position = Vector2(46, -12)
	door.add_child(small)
	KidUI.add_new_tag(small, Vector2.ZERO)


## The board of 1600x900 in the middle; the road fills the whole screen.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	var s := _root.scale.x
	if s <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_low.position = Vector2(0, spare.y)
	_low_left.position = Vector2(-spare.x, spare.y)
	_low_right.position = spare
	(_root.get_node("Ribbon") as Control).position.y = 10.0 - spare.y
	_map.frame(size)


func _process(delta: float) -> void:
	_place_nodes()
	_place_way_back()
	_step_aside(delta)


func _place_nodes() -> void:
	var s := _root.scale.x
	for i in _order.size():
		var node := _order[i]
		var foot: Vector3 = _map.node_point(i)
		var at: Vector2 = (_map.spot(foot + Vector3(0, 0.95, 0)) - _root.position) / s
		node.visible = at.x > -spare_x() - 140.0 and at.x < 1740.0 + spare_x()
		if node.visible:
			var big: float = _map.pixels(foot) / 74.0 / s
			node.scale = Vector2.ONE * clampf(big, 0.72, 1.12)
			node.position = at - node.size * 0.5
	var bird: Vector2 = (_map.spot(_map.doel.position) - _root.position) / s
	_doel.call("set_home", bird)
	# (Nobody talks from outside the picture.)
	_doel.modulate.a = 1.0 if bird.x > -spare_x() and bird.x < 1600.0 + spare_x() else 0.0


## A number the hero is walking behind turns to glass for that moment.
func _step_aside(delta: float) -> void:
	var walks: bool = _map.is_walking()
	var body: Rect2 = _map.hero_rect() if walks else Rect2()
	for node in _order:
		var glass := walks and node.visible and body.intersects(Rect2(node.global_position + node.size * node.get_global_transform().get_scale() * 0.08, node.size * node.get_global_transform().get_scale() * 0.84))
		node.modulate.a = move_toward(node.modulate.a, 0.30 if glass else 1.0, delta * 6.0)


func spare_x() -> float:
	return _root.position.x / _root.scale.x


# =============================================================================
# What the missions are
# =============================================================================

## "current" (the next one to pass), "done", "open" or "locked".
func _state(i: int) -> String:
	var id := str(_missions[i]["id"])
	if i == _current:
		return "current"
	if Journey.is_done(id):
		return "done"
	return "open" if Journey.is_unlocked(id) else "locked"


func _can_play(i: int) -> bool:
	return Journey.is_unlocked(str(_missions[i]["id"]))


## A number was tapped: look at it, and walk there if it is open.
func select(i: int) -> void:
	_finish_show()
	AudioManager.play_ui_sound(AudioManager.ui_click if _can_play(i) else AudioManager.ui_release)
	var again := i == _selected
	_selected = i
	_show_selected()
	(_order[i] as MapNode).hop()
	if not _can_play(i):
		(_order[i] as MapNode).wiggle()
		return
	if not _map.sees(i):
		_map.glide(_map.node_point(i).x, 0.7)
	if not again:
		_map.walk_to(i)


func _show_selected() -> void:
	for k in _order.size():
		(_order[k] as MapNode).mark(k == _selected)
	var entry := _missions[_selected]
	var open := _can_play(_selected)
	_number.text = Lang.f("লেভেল %s", KidUI.bn(_selected + 1))
	_title.text = str(entry.get("title", ""))
	var big := 34
	while big > 20 and Kit.font().get_string_size(Lang.t(_title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > _title.size.x - 6.0:
		big -= 1
	_title.add_theme_font_size_override("font_size", big)
	for tile in _letters.get_children():
		tile.free()
	_letters.visible = open
	_hint.visible = not open
	if _anew:
		var picked := str(entry.get("id", ""))
		_anew.visible = Journey.is_done(picked) or not Journey.place(picked).is_empty()
	if open:
		_show_letters(entry)
	else:
		_hint.text = _what_opens(_selected)
	var face := _go.get("face") as Control
	(face.get_node("tab_on") as Control).visible = open
	(face.get_node("tab_off") as Control).visible = not open
	var again := open and _state(_selected) == "done"
	_go_word.text = "আবার খেলি" if again else "চলো"
	_go_word.add_theme_font_size_override("font_size", 44 if again else 66)
	_go_word.position = Vector2(18 if again else 36, 0)
	_go_word.size = Vector2(224 if again else 156, GO.y - 16)
	var sign := face.get_node("Sign") as TextureRect
	sign.texture = Kit.piece("s_lock" if not open else "s_arrow")
	sign.size = Vector2.ONE * (66.0 if again else 96.0)
	sign.position = Vector2(247 if again else 202, 18 if again else 4)


## The letters (or shapes, or words) of a mission, as the lesson writes them.
func _show_letters(entry: Dictionary) -> void:
	var from: Array = entry.get("new", []) if not (entry.get("new", []) as Array).is_empty() else entry.get("review", [])
	var texts: Array[String] = []
	for id in from:
		var text := str(ListenManager.get_letter(str(id)).get("letter", ""))
		if not text.is_empty() and not texts.has(text):
			texts.append(text)
	if texts.is_empty():
		var topic := Kit.label(str(Curriculum.world(world_id).get("topic", "")), 26)
		topic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		topic.add_theme_constant_override("line_spacing", -14)
		topic.size = LETTERS
		_letters.add_child(topic)
		return
	# Few and large, so that a child can read them: three letters at most, and
	# of whole words only as many as there is room for.
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var room := LETTERS.x
	for text in texts.slice(0, 3):
		var big := 46
		var wide := _tile_width(font, text, big)
		while _letters.get_child_count() == 0 and big > 30 and wide > room:
			big -= 2
			wide = _tile_width(font, text, big)
		if wide > room:
			break
		var tile := KidUI.make_letter_tile(text, Vector2(wide, 92), big, Kit.GOLD)
		(tile.get_node("Letter") as Label).add_theme_font_size_override("font_size", big)
		tile.size = tile.custom_minimum_size
		_letters.add_child(tile)
		room -= wide + 7.0
	# In the middle of their place, and in Arabic order: the first at the right.
	var x := LETTERS.x - (room + 7.0) * 0.5
	for tile: Control in _letters.get_children():
		x -= tile.custom_minimum_size.x
		tile.position = Vector2(x, 6)
		x -= 7.0


static func _tile_width(font: Font, text: String, big: int) -> float:
	return maxf(62.0, font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x + 28.0)


func _what_opens(i: int) -> String:
	if i <= 0 or not Journey.world_unlocked(world_id):
		return "আগের জগৎ শেষ করলে খুলবে"
	var before := str(_missions[i - 1]["id"])
	if Journey.is_done(before):
		return Lang.f("লেভেল %s-এ %sটি তারা পেলে খুলবে", [KidUI.bn(i), KidUI.bn(Journey.PASS_STARS)])
	return Lang.f("আগে লেভেল %s শেষ করো", KidUI.bn(i))


func _on_go() -> void:
	_finish_show()
	if _can_play(_selected):
		_open_mission(_missions[_selected])
		return
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_hint.pivot_offset = _hint.size * 0.5
	_hint.scale = Vector2.ONE * 1.12
	_hint.create_tween().tween_property(_hint, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _open_mission(entry: Dictionary) -> void:
	if _leaving:
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	return_to = world_id
	_remember(world_id)
	mission_requested.emit(entry)


func _say_hello() -> void:
	var line: String = HELLO.get(world_id, "journey_hello")
	if Journey.revision_due(world_id):
		line = "journey_revision"
	elif Journey.done_count(world_id) > 0:
		line = "journey_next"
	_doel.call("say", line, "", 4.0)


# =============================================================================
# One finger: moving the road, or a tap
# =============================================================================

func _on_finger(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_held = true
			_moved = 0.0
			_pull = 0.0
			_map.drag(0.0)
			var under := _node_at(event.position)
			if under:
				under.press(true)
		elif _held:
			_held = false
			for node: MapNode in _order:
				node.press(false)
			if _moved < SLIP:
				if _show_running():
					_finish_show()
					return
				var tapped := _node_at(event.position)
				if tapped:
					tapped.pressed.emit()
			else:
				_map.fling(_pull)
	elif event is InputEventMouseMotion and _held:
		var way: float = event.relative.x * _root.scale.x
		_moved += absf(event.relative.x)
		if _moved >= SLIP:
			_finish_show()
			for node: MapNode in _order:
				node.press(false)
			_map.drag(way)
			_pull = lerpf(_pull, event.velocity.x * _root.scale.x, 0.35)


## The number under a finger (`at` in the finger area's own coordinates).
func _node_at(at: Vector2) -> MapNode:
	var p := at + Vector2(-1000, -500)
	var best: MapNode = null
	var near := 1.0
	for node: MapNode in _order:
		if node.visible:
			var far := p.distance_to(node.position + node.size * 0.5) / (node.size.x * 0.62 * node.scale.x)
			if far < near:
				near = far
				best = node
	return best


# =============================================================================
# Back from a mission: stars, the lock, on to the next
# =============================================================================

static func _snapshot(world: String) -> Dictionary:
	var stars := {}
	for entry in Curriculum.missions_of(world):
		stars[str(entry["id"])] = Journey.stars(str(entry["id"]))
	return {"stars": stars, "next": Journey.next_mission_id(world)}


static func _remember(world: String) -> void:
	_seen[world] = _snapshot(world)


## A mission begins. When it was started from a map (or follows one that was),
## the map of its own World opens after it, and shows what it brought.
static func left_for(entry: Dictionary) -> void:
	if bool(entry.get("revision", false)) or bool(entry.get("daily", false)):
		return
	var world := Curriculum.world_of(entry)
	_remember(world)   # (whatever the level brings from here on, the map will show)
	if not return_to.is_empty():
		return_to = world


## What this map has not shown yet: {"at": mission, "from": stars before,
## "to": stars now, "open": mission that has just opened or -1}. Empty when
## nothing is new, or when more than one mission changed (a restored save).
func _earned() -> Dictionary:
	if not _seen.has(world_id):
		return {}
	var old: Dictionary = _seen[world_id]
	var now := _snapshot(world_id)
	var changed: Array[String] = []
	for id: String in now["stars"]:
		if int(now["stars"][id]) != int((old["stars"] as Dictionary).get(id, 0)):
			changed.append(id)
	if changed.size() != 1 or int(now["stars"][changed[0]]) < int(old["stars"][changed[0]]):
		return {}
	var at := Curriculum.mission_index(changed[0])
	return {"at": at, "from": int(old["stars"][changed[0]]), "to": int(now["stars"][changed[0]]),
		"open": _current if _current > 0 and str(old["next"]) != str(now["next"]) else -1}


func _celebrate(earned: Dictionary) -> void:
	var at: int = earned["at"]
	var open: int = earned["open"]
	var node := _order[at] as MapNode
	var then := _selected
	_selected = at   # the panel speaks of the mission just done, until the next one opens
	node.show_stars(earned["from"])
	_map.look_at_x(_map.node_point(at).x)
	_map.stand_at(at)
	if open >= 0:
		(_order[open] as MapNode).show_state("locked")
	# What is done, in large letters; the panel comes with the next level.
	_low.visible = false
	_banner = Kit.ribbon(Lang.f("লেভেল %s শেষ!", KidUI.bn(at + 1)), 900, 78)
	_banner.name = "Banner"
	_banner.position = Vector2(350, 690)
	_root.add_child(_banner)
	KidUI.pop_in(_banner)
	# Everything as it is in the end; a tap jumps there.
	_show_end = func() -> void:
		_drop_banner()
		node.show_stars(earned["to"])
		if open >= 0:
			(_order[open] as MapNode).show_state("current")
		_selected = then
		_show_selected()
		_map.stand_at(_selected)
		_map.glide(_map.node_point(_selected).x, 0.0)
	_show = create_tween()
	_show.tween_interval(0.55)
	_show.tween_callback(_map.act.bind("Victory", 2.4))
	for k in range(int(earned["from"]), int(earned["to"])):
		_show.tween_callback(node.land_star.bind(k))
		_show.tween_interval(0.42)
	_show.tween_interval(0.7)
	if open >= 0:
		var next := _order[open] as MapNode
		_show.tween_callback(_map.glide.bind(_map.node_point(open).x, 0.9))
		_show.tween_interval(1.0)
		_show.tween_callback(func() -> void:
			_drop_banner()
			next.unlock()
			_selected = open
			_show_selected())
		_show.tween_interval(1.0)
		_show.tween_callback(_map.walk_to.bind(open))
		_show.tween_interval(1.6)
		_show.tween_callback(func() -> void: _map.act("Happy", 1.4))
	_show.tween_callback(func() -> void:
		_show_end = Callable()
		_drop_banner()
		if _selected != then:
			_selected = then
			_show_selected()
		if Tutorial.due("map"):
			start_tour()
		else:
			_say_hello())


func _drop_banner() -> void:
	_low.visible = true
	if _banner:
		_banner.queue_free()
		_banner = null


func _show_running() -> bool:
	return _show_end.is_valid()


## Skips what is left of the celebration.
func _finish_show() -> void:
	if not _show_running():
		return
	_show.kill()
	var end := _show_end
	_show_end = Callable()
	end.call()
	if Tutorial.due("map") and not _leaving:
		start_tour.call_deferred()


# =============================================================================
# Doors and leaving
# =============================================================================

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


## ← and the phone's Back: the islands again, this World chosen.
func _back() -> void:
	if _leaving:
		return
	back_requested.emit(world_id)
	_end(back_requested.get_connections().is_empty())


## ✕: Home.
func _close() -> void:
	if not _leaving:
		_end(true)


func _end(tell: bool) -> void:
	_leaving = true
	return_to = ""
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if tell:
		closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()


# =============================================================================
# One number on the road
# =============================================================================

## Green with stars (done), gold and glowing (the next one), cream (open),
## grey stone with a lock (still closed). The road's finger presses it.
class MapNode extends Button:
	const D := 114.0
	const LOOK := {"done": "disc_green", "current": "disc_gold", "open": "disc_cream", "locked": "disc_stone"}
	var index: int = 0
	var state: String = ""
	var stars: int = 0
	var face: Control
	var _disc: TextureRect
	var _digit: Label
	var _glow: TextureRect
	var _ring: TextureRect
	var _plate: Control
	var _star_pics: Array[TextureRect] = []
	var _lock: Control
	var _t: float = 0.0

	func setup(i: int, new_state: String, new_stars: int) -> MapNode:
		index = i
		size = Vector2(D, D)
		pivot_offset = size * 0.5
		flat = true
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_meta("no_feel", true)
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var art := size * 176.0 / 148.0
		_glow = Kit.pic("glow", size * 3.0, size * -1.0)
		_glow.modulate = Color(1.0, 0.90, 0.30, 1.0)
		add_child(_glow)
		_ring = Kit.pic("ring", art * 1.16, (size - art * 1.16) * 0.5)
		add_child(_ring)
		add_child(Kit.pic("disc_lip", art, (size - art) * 0.5))
		face = Control.new()
		face.size = size
		face.pivot_offset = size * 0.5
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(face)
		_disc = Kit.pic("disc_cream", art, (size - art) * 0.5)
		face.add_child(_disc)
		_digit = Kit.label(KidUI.bn(i + 1), 74 if i < 9 else 62)
		_digit.size = Vector2(D, D * 0.84)
		face.add_child(_digit)
		_plate = Control.new()
		_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_plate.position = Vector2(D * 0.5 - 56.0, D - 8.0)
		_plate.add_child(Kit.patch("pill_cream", Vector2(112, 92), Vector2(0, -14)))
		(_plate.get_child(0) as Control).scale *= Vector2(1.0, 0.66)
		for k in 3:
			var star := Kit.pic("star", Vector2(34, 34), Vector2(9.0 + 30.0 * k, 0))
			star.pivot_offset = star.size * 0.5
			_plate.add_child(star)
			_star_pics.append(star)
		add_child(_plate)
		_lock = Control.new()
		_lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_lock.position = Vector2(D - 34.0, D - 36.0)
		_lock.size = Vector2(62, 62)
		_lock.pivot_offset = Vector2(31, 31)
		_lock.add_child(Kit.pic("disc_green", Vector2(62, 62)))
		_lock.add_child(Kit.pic("i_lock", Vector2(40, 40), Vector2(11, 10)))
		add_child(_lock)
		stars = new_stars
		show_state(new_state)
		return self

	## Another number than its place in the row (the quarters of the town count on).
	func setup_number(number: int) -> void:
		_digit.text = KidUI.bn(number)
		_digit.add_theme_font_size_override("font_size", 74 if number < 10 else 62)

	## A picture instead of a number (the quarters on the map of the town).
	func setup_picture(piece: String) -> void:
		_digit.visible = false
		_plate.visible = false
		_lock.visible = false
		face.add_child(Kit.pic(piece, size * 0.62, size * 0.17))

	func show_state(new_state: String) -> void:
		state = new_state
		_disc.texture = Kit.piece(LOOK[state])
		_digit.add_theme_color_override("font_color", Color.WHITE if state == "done" else (Color("5E5A50") if state == "locked" else Kit.INK))
		_glow.visible = state == "current"
		_lock.visible = state == "locked"
		show_stars(stars)

	func show_stars(count: int) -> void:
		stars = count
		_plate.visible = count > 0 or state == "done"
		for k in 3:
			_star_pics[k].modulate = Color.WHITE if k < count else Color(0.62, 0.60, 0.55, 0.55)

	func mark(on: bool) -> void:
		_ring.visible = on

	func press(down: bool) -> void:
		face.position.y = 6.0 if down else 0.0

	func hop() -> void:
		face.scale = Vector2.ONE * 1.14
		face.create_tween().tween_property(face, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	func wiggle() -> void:
		var tween := _lock.create_tween()
		for way: float in [0.35, -0.35, 0.2, 0.0]:
			tween.tween_property(_lock, "rotation", way, 0.08)

	## One more star flies in and lands on the plate.
	func land_star(k: int) -> void:
		AudioManager.play_coin_sound()
		show_stars(k + 1)
		var star := _star_pics[k]
		star.scale = Vector2.ONE * 5.0
		star.modulate.a = 0.0
		star.rotation = -1.6
		star.position.y = -190.0
		var fly := star.create_tween().set_parallel()
		fly.tween_property(star, "modulate:a", 1.0, 0.10)
		fly.tween_property(star, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		fly.tween_property(star, "position:y", 0.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.tween_property(star, "rotation", 0.0, 0.38)

	## The lock shakes, springs open and is gone; the stone turns to gold.
	func unlock() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		var tween := _lock.create_tween()
		for way: float in [0.3, -0.3, 0.3, -0.2]:
			tween.tween_property(_lock, "rotation", way, 0.06)
		tween.tween_property(_lock, "scale", Vector2.ONE * 1.5, 0.12)
		tween.parallel().tween_property(_lock, "position:y", _lock.position.y - 30.0, 0.18)
		tween.tween_property(_lock, "modulate:a", 0.0, 0.16)
		tween.tween_callback(func() -> void:
			show_state("current")
			hop())

	func _process(delta: float) -> void:
		if state == "current":
			_t += delta
			_glow.modulate.a = 0.80 + 0.20 * sin(_t * 2.6)
			face.scale = Vector2.ONE * (1.0 + 0.03 * sin(_t * 2.6)) if face.scale.x < 1.05 else face.scale
