extends Control
## WorldSelect - "শেখার জগৎ": every stage an island in the river
## (WorldIsles, one 3D picture). Home's map picture opens it. Tapping an
## island (or its number) chooses it: Doel flies there, the panel below shows
## its name and how many missions are done, and "চলো" opens the mission map of
## that World.
##
## Two kinds of locks: a stage that waits for the one before it (its island is seen, a little pale, with number and lock), and what is not made yet: soft clouds with a small golden lock, no number, no
## name. Those are only places (WorldIsles.count); no save, no star and no "open everything" can open them, because there is nothing here that they could open. A new stage takes the first of them by itself
## as soon as its StageDef says is_ready().
##
## What is open, done and next comes from Journey and Curriculum; nothing is
## counted or saved here.

signal closed
signal world_requested(id: String)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const WorldIsles = preload("res://scripts/learning/premium/world_isles.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")

const PANEL := Rect2(330, 728, 940, 156)
const BAR := 400.0
const GO := Vector2(322, 112)

## The stages, in their order. (The older Worlds that some saves know, harakat and so on, are not islands any more: they would tell what is still to come. What was learned there stays in the save.)
var _worlds: Array[String] = StageBook.ids() if Curriculum.stage2_on() else Journey.worlds()
## The World to show first ("" = the one the child is in): back from its map.
var first_world: String = ""

var _root: Control
var _stage: Control
var _isles: Node
var _left: Control
var _right: Control
var _low: Control
var _numbers: Array[Button] = []
var _badges: Array[Control] = []
var _name: Label
var _count: Label
var _hint: Label
var _bar: Control
var _fill: NinePatchRect
var _go: Button
var _chosen: int = -1
var _leaving: bool = false
var _flight: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_stage = Stage3D.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_isles = WorldIsles.new()
	add_child(_isles)
	_isles.setup(_stage, _worlds)
	_root = KidUI.make_screen(self, Color.TRANSPARENT)
	_build()
	resized.connect(_fit)
	_fit()
	for i in _worlds.size():
		_isles.set_state(i, state_of(i))
	_choose(maxi(0, _worlds.find(first_world if not first_world.is_empty() else Journey.current_world())), true)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.2)


## "locked", "open", "current" (the one to go on with) or "done".
func state_of(i: int) -> String:
	if i >= _worlds.size():
		return "locked"
	var id := _worlds[i]
	if not Journey.world_unlocked(id):
		return "locked"
	if Journey.world_done(id):
		return "done"
	return "current" if id == Journey.current_world() else "open"


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	var taps := Control.new()
	taps.name = "Taps"
	taps.position = Vector2(-1000, -500)
	taps.size = Vector2(3600, 1900)
	taps.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_tap(event.position + taps.position))
	_root.add_child(taps)
	for i in _isles.count():
		_root.add_child(_number(i) if i < _worlds.size() else _secret(i))

	var ribbon := Kit.ribbon("শেখার জগৎ", 660, 62)
	_low = Control.new()
	_left = Control.new()
	_right = Control.new()
	for edge: Control in [_left, _right, _low]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	ribbon.name = "Ribbon"
	(ribbon.get_node("Title") as Control).position.y = 1.0
	ribbon.position = Vector2(470, 10)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_leave)
	_left.add_child(back)
	var close: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	close.name = "Close"
	close.position = Vector2(1478, 18)
	close.pressed.connect(_leave)
	_right.add_child(close)
	_build_panel()


## The round number of an island, with its lock, or its tick and stars.
func _number(i: int) -> Button:
	var d := 98.0 if i < 4 else 88.0
	var state := state_of(i)
	var button: Button = Kit.RoundButton.new().setup("cream", d)
	button.name = "World_%s" % _worlds[i]
	button.pivot_offset = Vector2(d, d) * 0.5
	var digit := Kit.label(KidUI.bn(i + 1), int(d * 0.66))
	digit.size = Vector2(d, d * 0.84)
	(button.get("face") as Control).add_child(digit)
	button.pressed.connect(_choose.bind(i))
	_numbers.append(button)
	var badge := Control.new()
	badge.name = "Badge"
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(button.get("face") as Control).add_child(badge)
	match state:
		"locked":
			badge.add_child(Kit.pic("disc_green", Vector2(60, 60), Vector2(d - 30.0, d - 32.0)))
			badge.add_child(Kit.pic("i_lock", Vector2(38, 38), Vector2(d - 19.0, d - 22.0)))
		"done":
			badge.add_child(Kit.pic("disc_cream", Vector2(66, 66), Vector2(d - 40.0, -20.0)))
			var tick := Kit.pic("s_check", Vector2(50, 50), Vector2(d - 32.0, -13.0))
			tick.modulate = Color("E89A10")
			badge.add_child(tick)
	var stars := 0
	for mission: Dictionary in Curriculum.missions_of(_worlds[i]):
		stars += Journey.stars(str(mission["id"]))
	if stars > 0:
		var pill := Control.new()
		pill.name = "Stars"
		pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pill.scale = Vector2.ONE * 0.86
		pill.position = Vector2(d * 0.5 - 50.0, d - 7.0)
		pill.add_child(Kit.patch("pill_cream", Vector2(116, 90), Vector2(0, -10)))
		pill.add_child(Kit.pic("star", Vector2(42, 42), Vector2(12, 8)))
		var count := Kit.label(KidUI.bn(stars), 32)
		count.position = Vector2(50, 4)
		count.size = Vector2(56, 48)
		pill.add_child(count)
		(button.get("face") as Control).add_child(pill)
	_badges.append(badge)
	return button


## The lock in the clouds: a small golden one on a cream disc, no number and no name. It breathes a little.
func _secret(i: int) -> Button:
	var d := 78.0 if i < 4 else 66.0
	var button: Button = Kit.RoundButton.new().setup("cream", d)
	button.name = "Secret_%d" % (i + 1 - _worlds.size())
	button.pivot_offset = Vector2(d, d) * 0.5
	(button.get("face") as Control).add_child(Kit.pic("i_lock", Vector2(d, d) * 0.60, Vector2(d * 0.20, d * 0.13)))
	button.pressed.connect(_choose.bind(i))
	KidUI.breathe(button, 0.035, 2.6 + 0.3 * (i % 3))
	_numbers.append(button)
	return button


func _build_panel() -> void:
	var panel := Control.new()
	panel.name = "Panel"
	panel.position = PANEL.position
	panel.size = PANEL.size
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_low.add_child(panel)
	panel.add_child(Kit.patch("card", PANEL.size + Vector2(24, 24), Vector2(-12, -8)))
	_name = Kit.label("", 54)
	_name.name = "Name"
	_name.position = Vector2(36, 4)
	_name.size = Vector2(520, 76)
	panel.add_child(_name)
	_bar = Control.new()
	_bar.name = "Bar"
	_bar.position = Vector2(42, 90)
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_bar)
	_bar.add_child(Kit.patch("groove", Vector2(BAR, 44)))
	_fill = Kit.patch("fill", Vector2(BAR - 12.0, 32), Vector2(6, 6))
	_bar.add_child(_fill)
	_count = Kit.label("", 36)
	_count.name = "Count"
	_count.position = Vector2(BAR + 8.0, -12)
	_count.size = Vector2(112, 54)
	_bar.add_child(_count)
	_hint = Kit.label("", 32, Color("8A5A10"))
	_hint.name = "Hint"
	_hint.position = Vector2(30, 76)
	_hint.size = Vector2(536, 64)
	panel.add_child(_hint)
	var line := ColorRect.new()
	line.color = Color(Kit.GOLD, 0.55)
	line.position = Vector2(576, 28)
	line.size = Vector2(3, PANEL.size.y - 56)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(line)
	_go = Kit.PressButton.new()
	_go.name = "Go"
	_go.size = GO
	_go.position = Vector2(594, 20)
	_go.pivot_offset = GO * 0.5
	var face := _go.get("face") as Control
	_go.add_child(face)
	for art in ["tab_on", "tab_off"]:
		var back := Kit.patch(art, GO + Vector2(20, 20), Vector2(-10, -7))
		back.name = art
		face.add_child(back)
	var word := Kit.label("চলো", 66, Color.WHITE, Color(0, 0.20, 0.12, 0.6))
	word.position = Vector2(36, 0)
	word.size = Vector2(150, GO.y - 16)
	face.add_child(word)
	var sign := Kit.pic("s_arrow", Vector2(100, 100), Vector2(194, 3))
	sign.name = "Sign"
	face.add_child(sign)
	_go.pressed.connect(_on_go)
	panel.add_child(_go)
	KidUI.breathe(_go, 0.02, 2.2)


## The board of 1600x900 in the middle; the river fills the whole screen and
## the round buttons go out to its edges.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	var s := _root.scale.x
	if s <= 0.0:
		return
	var spare: Vector2 = KidUI.room(_root)
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_low.position = Vector2(0, spare.y)
	(_root.get_node("Ribbon") as Control).position.y = 10.0 - spare.y
	_isles.frame(size)


func _process(_delta: float) -> void:
	for i in _numbers.size():
		var at: Vector2 = (_isles.anchor(i) - _root.position) / _root.scale.x
		_numbers[i].position = at - _numbers[i].size * 0.5


# =============================================================================
# Choosing
# =============================================================================

## A finger on an island: the nearest one, if it is near enough.
func _tap(at: Vector2) -> void:
	var best := -1
	var near := 1.0
	for i in _numbers.size():
		var from: Vector2 = at - (_isles.middle(i) - _root.position) / _root.scale.x
		var far := (from / Vector2(185, 140)).length()
		if far < near:
			near = far
			best = i
	if best >= 0:
		_choose(best)


func _choose(i: int, at_once: bool = false) -> void:
	if not at_once:
		AudioManager.play_ui_sound(AudioManager.ui_click if state_of(i) != "locked" else AudioManager.ui_release)
	if i == _chosen:
		return
	_chosen = i
	_isles.select(i, at_once)
	if i >= _worlds.size():
		_choose_secret()
		return
	var id := _worlds[i]
	var open := Journey.world_unlocked(id)
	_name.text = str(Curriculum.world(id)["name"])
	_bar.visible = open
	_hint.visible = not open
	if not open:
		_hint.text = Lang.f("আগে “%s” শেষ করো", Curriculum.world(_worlds[i - 1])["name"]) if Curriculum.is_world_available(id) and not Journey.world_done(_worlds[i - 1]) else "এই জগৎ শিগগিরই আসছে"
	(_go.get("face").get_node("tab_on") as Control).visible = open
	(_go.get("face").get_node("tab_off") as Control).visible = not open
	(_go.get("face").get_node("Sign") as TextureRect).texture = Kit.piece("s_arrow" if open else "s_lock")
	var all := Curriculum.missions_of(id).size()
	var done := Journey.done_count(id)
	_count.text = "%s/%s" % [KidUI.bn(done), KidUI.bn(all)]
	var part := float(done) / maxf(1.0, float(all))
	_fill.visible = done > 0
	var wide := maxf(44.0, (BAR - 12.0) * part) * Kit.R.SCALE
	_fill.size.x = 44.0 * Kit.R.SCALE
	create_tween().tween_property(_fill, "size:x", wide, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if not at_once:
		_numbers[i].scale = Vector2.ONE * 1.14
		_numbers[i].create_tween().tween_property(_numbers[i], "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## In the clouds: what is there stays a secret.
func _choose_secret() -> void:
	_name.text = "রহস্যময় জগৎ"
	_bar.visible = false
	_hint.visible = true
	_hint.text = "এই জগৎ শিগগিরই আসছে"
	(_go.get("face").get_node("tab_on") as Control).visible = false
	(_go.get("face").get_node("tab_off") as Control).visible = true
	(_go.get("face").get_node("Sign") as TextureRect).texture = Kit.piece("s_lock")


func _on_go() -> void:
	if _leaving:
		return
	if _chosen >= _worlds.size() or not Journey.world_unlocked(_worlds[_chosen]):
		# Still closed: the line says how it opens; it nods at the child.
		AudioManager.play_ui_sound(AudioManager.ui_release)
		_hint.pivot_offset = _hint.size * 0.5
		_hint.scale = Vector2.ONE * 1.12
		_hint.create_tween().tween_property(_hint, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	# The eye flies to the island, then its map opens; a tap skips the flight.
	_leaving = true
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_root.create_tween().tween_property(_root, "modulate:a", 0.0, 0.22)
	_flight = _isles.fly_in(_chosen, 0.85)
	_flight.finished.connect(_arrive)


func _arrive() -> void:
	if _flight == null:
		return
	_flight.kill()
	_flight = null
	world_requested.emit(_worlds[_chosen])
	_end()


func _input(event: InputEvent) -> void:
	if _flight and (event is InputEventMouseButton or event.is_action("ui_cancel")) and event.is_pressed():
		get_viewport().set_input_as_handled()
		_arrive()


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	closed.emit()
	_end()


func _end() -> void:
	var end := create_tween()
	end.tween_property(self, "modulate:a", 0.0, 0.2)
	end.tween_callback(queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_leave()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		_leave()
