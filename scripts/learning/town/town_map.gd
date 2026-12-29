extends Control
## TownMap - the whole town of books seen from above (stage 2): one river, one golden road through the seven quarters.
## A tap on a quarter: the hero walks there along the road, the eye comes down, and the quarter's own page opens (TownPage).
## A shut quarter can be looked at; its lock says no. Everything fits on the screen, so nothing has to be moved or zoomed.

signal closed
signal area_requested(area: String)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const MapNode = preload("res://scripts/learning/journey_map.gd").MapNode
const Plan = preload("res://scripts/learning/town/town_plan.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const EYE := [Vector3(0.8, 27.0, 26.0), Vector3(0.8, 0.0, -1.7), 39.0]
## Where the hero stands for a quarter (on the road), and where its sign hangs.
const AT := {"port": Vector3(-12.2, 0.1, 8.6), "market": Vector3(-2.2, 0.1, 8.9), "crafts": Vector3(10.0, 0.1, 9.0), "garden": Vector3(9.4, 0.1, -0.6),
	"stars": Vector3(-8.9, 0.1, -1.6), "library": Vector3(-0.5, 0.1, -5.9), "feast": Vector3(12.0, 0.1, -10.0)}
## The road's own points (tools/blender/village/town_things.py, ROAD), in the order one walks.
const ROAD: Array[Vector2] = [Vector2(-13.0, 7.6), Vector2(-8.2, 9.2), Vector2(-2.2, 8.6), Vector2(4.2, 9.6), Vector2(10.0, 8.6), Vector2(14.6, 4.8), Vector2(13.4, 0.6), Vector2(8.6, -1.0),
	Vector2(3.2, 1.6), Vector2(-3.4, 2.4), Vector2(-8.6, -0.4), Vector2(-9.2, -3.6), Vector2(-5.4, -5.8), Vector2(-0.5, -6.0), Vector2(4.4, -6.2), Vector2(8.6, -8.6), Vector2(13.0, -10.6)]
## The road's point nearest to each quarter.
const STOP := {"port": 0, "market": 2, "crafts": 4, "garden": 7, "stars": 11, "library": 13, "feast": 16}
## [set, model, x, z, size, turn, (height)]
const THINGS := [
	["village", "town_map_land", 0.0, 0.0, 1.0, 0.0],
	["village", "town_gate", -13.4, 6.6, 0.46, 0.35], ["village", "town_box", -11.2, 7.2, 0.8, 0.4], ["village", "town_pot", -15.2, 9.0, 0.7, 0.0],
	["village", "town_stall", -4.0, 6.6, 0.50, 0.25], ["village", "town_ink_stall", -1.2, 6.3, 0.50, -0.05], ["village", "town_house_b", -2.6, 4.7, 0.55, 0.1], ["village", "town_book_pile", 0.4, 7.4, 0.7, 0.2],
	["village", "town_kiln", 9.3, 6.4, 0.60, 0.0], ["village", "town_wood_stall", 12.4, 6.6, 0.50, -0.3], ["village", "town_vases", 7.4, 7.6, 0.75, 0.2],
	["village", "town_fountain", 8.6, -3.0, 0.52, 0.0], ["village", "town_pavilion", 12.6, -2.6, 0.46, 0.0], ["village", "town_pier", 5.4, -2.0, 0.40, -0.2, -0.2],
	["village", "town_dome", -11.2, -4.4, 0.58, 0.25], ["village", "town_astrolabe", -8.0, -4.6, 0.72, 0.0], ["village", "town_star_globe", -13.4, -2.4, 0.6, 0.2],
	["village", "town_hill", -0.5, -15.2, 0.31, 0.0],
	["village", "town_stage", 13.0, -12.8, 0.62, -0.10], ["village", "fair_tent", 9.4, -13.4, 0.52, 0.2], ["village", "fair_tent", 16.6, -12.6, 0.52, -0.2], ["village", "town_flags", 13.0, -14.0, 0.95, 0.0, 3.4],
	["village", "town_house_a", -7.0, 6.4, 0.42, 0.4], ["village", "town_house_b", 15.6, 7.6, 0.45, -0.6], ["village", "town_house_a", 4.8, 6.6, 0.42, -0.1],
	["village", "town_arcade", -15.2, -8.0, 0.55, 0.3],
	["village", "town_blooms", -9.4, 5.4, 0.9, 0.0], ["village", "town_blooms", 2.2, 5.0, 0.9, 1.0], ["village", "town_blooms", 6.0, 3.6, 1.0, 2.0], ["village", "town_blooms", -6.4, -2.4, 1.0, 0.5],
	["village", "town_blooms", 3.4, -4.4, 0.9, 0.5], ["village", "town_blooms", -4.6, -8.0, 1.0, 1.4], ["village", "town_blooms", 5.0, -8.6, 1.0, 2.4], ["village", "town_blooms", 17.4, -9.4, 1.0, 0.4], ["village", "town_blooms", -1.4, 0.4, 0.9, 0.4],
]
const TREES := [[-10.6, 3.6, 1.0], [-6.0, 1.6, 1.1], [-3.2, -0.6, 0.9], [0.6, 0.0, 1.1], [3.4, 4.2, 0.9], [5.6, 0.8, 0.8], [16.6, 2.0, 1.1], [17.2, -4.4, 1.2], [-15.6, 1.2, 1.1], [-13.0, 3.4, 0.9], [-15.4, -11.8, 1.2],
	[-12.6, -9.6, 1.0], [-9.0, -10.0, 1.1], [6.8, -11.6, 1.0], [7.6, -16.4, 1.2], [12.2, -17.4, 1.2], [17.6, -16.0, 1.2], [-9.6, -14.6, 1.2], [-14.0, -16.0, 1.2], [19.6, 4.8, 1.2], [19.6, -0.6, 1.1], [18.8, 9.8, 1.0], [6.2, 10.8, 0.7], [-7.0, 10.9, 0.7], [1.4, 11.0, 0.7]]
const CYPRESS := [[-4.0, 1.0, 0.7], [2.0, -1.6, 0.6], [4.6, 1.8, 0.7], [-11.8, 0.6, 0.7], [15.6, -7.4, 0.8], [10.6, -6.6, 0.7], [7.2, -5.6, 0.7], [-6.8, -8.4, 0.8], [-13.8, -6.0, 0.7], [-16.0, 5.4, 0.7], [16.8, 5.6, 0.7]]

## Test only: stars of the levels done, by number.
var preview: Dictionary = {}
var _stage: Control
var _root: Control
var _nodes: Dictionary = {}
var _hero: Node3D
var _doel: Node3D
var _at: String = "port"
var _path: Array[Vector3] = []
var _then: Callable
var _wait := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_stage = Stage3D.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_fill()
	_root = KidUI.make_screen(self, Color.TRANSPARENT)
	_build()
	resized.connect(_fit)
	_fit()


func _fill() -> void:
	_stage.set_mood("clear")
	_stage.sun.rotation_degrees = Vector3(-48.0, -40.0, 0.0)
	_stage.sun.light_color = Color("FFEBC8")
	_stage.add_water(Vector3(0.0, -0.5, 0.0), Vector2(110.0, 80.0), false, Color("0E7F96"), Color("49C4C0"), false)
	for one: Array in THINGS:
		_stage.add_village(one[1], Vector3(one[2], one[6] if one.size() > 6 else 0.05, one[3]), one[4], one[5])
	for i in TREES.size():
		var tree: Array = TREES[i]
		_stage.add_nature("tree_round" if i % 3 else "mango", Vector3(tree[0], 0.0, tree[1]), float(tree[2]) * 0.62, float(i))
	for one: Array in CYPRESS:
		_stage.add_village("town_cypress", Vector3(one[0], 0.0, one[1]), one[2], 0.0)
	var wheel := _stage.add_village("town_wheel", Vector3(5.4, 0.86, -2.0), 0.40, -0.2) as Node3D
	_stage.spin(wheel, Vector3.BACK, 0.6)
	var boat := _stage.add_village("town_boat", Vector3(-17.6, -0.45, 10.6), 0.62, 0.5) as Node3D
	_stage.bob(boat, 0.05, 0.9)
	_hero = _stage.add_hero(Vector3.ZERO, 0.0, ["Idle"] as Array[String], 1.5)
	_doel = _stage.add_doel(Vector3.ZERO, 3.0)
	_stage.join_still(self)


func _build() -> void:
	for one in Plan.AREAS:
		var id := str(one["id"])
		var node := MapNode.new().setup(0, _state(id), 0)
		node.name = "Area_%s" % id
		node.mouse_filter = Control.MOUSE_FILTER_STOP
		node.setup_picture({"done": "star", "current": "s_play"}.get(_state(id), "i_lock"))
		node.pressed.connect(choose.bind(id))
		_root.add_child(node)
		_nodes[id] = node
		var words := str(one["name"])
		var wide := Kit.font().get_string_size(Lang.t(words), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 56.0
		var pill := Kit.patch("pill_cream", Vector2(wide, 74), Vector2(57.0 - wide * 0.5, 104))
		node.add_child(pill)
		node.move_child(pill, 0)
		var name_label := Kit.label(words, 34)
		name_label.position = Vector2(57.0 - wide * 0.5, 110)
		name_label.size = Vector2(wide, 50)
		node.add_child(name_label)
	var ribbon := Kit.ribbon("জ্ঞানের নগরী", 660, 58)
	ribbon.name = "Ribbon"
	(ribbon.get_node("Title") as Control).position.y = 1.0
	ribbon.position = Vector2(470, 10)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		closed.emit())
	_root.add_child(back)
	if _state("feast") == "done":              # the stage is over: its farewell can be seen again
		var again: Button = Kit.PillButton.new().setup("বিদায়ের মুহূর্ত আবার দেখি", "blue", Vector2(560, 96), 34)
		again.name = "Farewell"
		again.position = Vector2(30, 786)
		again.pressed.connect(show_farewell)
		_root.add_child(again)
	for id: String in AT:
		if _state(id) == "current":
			_at = id
	_hero.position = AT[_at]
	_doel.position = AT[_at] + Vector3(1.5, 0.1, 0.5)
	_doel.rotation.y = PI


## The farewell of the town once more, over the map (which stands still meanwhile). It changes nothing that is saved.
func show_farewell() -> void:
	if has_node("Farewell"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var show_ := Control.new()
	show_.set_script(load("res://scripts/learning/town/town_farewell.gd"))
	show_.name = "Farewell"
	show_.set("replay", true)
	for way: String in ["finished", "closed"]:
		show_.connect(way, func() -> void:
			_stage.freeze(false)
			_stage.visible = true
			_root.visible = true)
	_stage.freeze(true)
	_stage.visible = false
	_root.visible = false
	add_child(show_)


func _stars(number: int) -> int:
	return int(preview.get(number, 0)) if not preview.is_empty() else Journey.stars(Plan.level_id(number))


## "current" (its levels are being played), "done", or "locked".
func _state(id: String) -> String:
	var first := Plan.first(id)
	var many: int = (Plan.area(id)["levels"] as Array).size()
	if _stars(first + many) >= Journey.PASS_STARS:
		return "done"
	return "current" if first == 0 or preload("res://scripts/learning/curriculum.gd").stage2_open() or _stars(first) >= Journey.PASS_STARS else "locked"


func _fit() -> void:
	KidUI.fit_root(self, _root)
	var wide := size.x / maxf(1.0, size.y)
	var fov := float(EYE[2])
	if wide < 16.0 / 9.0:
		fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(fov) * 0.5) * (16.0 / 9.0) / wide))
	_stage.look(EYE[0], EYE[1], fov)
	var spare := _root.position / maxf(0.001, _root.scale.x)
	(_root.get_node("Back") as Control).position = Vector2(22, 18) - spare
	(_root.get_node("Ribbon") as Control).position.y = 10.0 - spare.y


func _place() -> void:
	for id: String in _nodes:
		var node := _nodes[id] as Control
		var at: Vector2 = (_stage.project(AT[id] + Vector3(2.0 if id != "feast" else -2.2, 0.4, 1.1)) - _root.position) / _root.scale.x
		node.scale = Vector2.ONE * 0.80
		node.position = at - node.size * 0.5


func choose(id: String) -> void:
	var node := _nodes[id] as MapNode
	node.hop()
	if _state(id) == "locked":
		AudioManager.play_ui_sound(AudioManager.ui_release)
		node.wiggle()
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_then = _enter.bind(id)
	_path.clear()
	var from: int = STOP[_at]
	var to: int = STOP[id]
	for i in range(from, to + signi(to - from), signi(to - from)) if from != to else []:
		_path.append(Vector3(ROAD[i].x, 0.1, ROAD[i].y))
	_path.append(AT[id])
	_at = id
	Stage3D.play_anim(_hero, ["Run" if _path.size() > 3 else "Walk"] as Array[String])


## The eye comes down to the quarter while the page changes.
func _enter(id: String) -> void:
	var at: Vector3 = AT[id]
	var down := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	down.tween_method(func(k: float) -> void:
		_stage.look((EYE[0] as Vector3).lerp(at + Vector3(0.0, 5.0, 9.0), k), (EYE[1] as Vector3).lerp(at + Vector3(0.0, 1.0, -1.0), k), EYE[2]), 0.0, 1.0, 0.7)
	down.tween_callback(area_requested.emit.bind(id))


func _process(delta: float) -> void:
	_place()
	if not _path.is_empty():
		var to := _path[0]
		var way := to - _hero.position
		var step := (9.0 if _path.size() > 2 else 6.0) * delta
		if way.length() <= step:
			_hero.position = to
			_path.pop_front()
			if _path.is_empty():
				Stage3D.play_anim(_hero, ["Idle"] as Array[String])
				create_tween().tween_property(_hero, "rotation:y", 0.0, 0.25)
				if _then.is_valid():
					_then.call()
		else:
			_hero.position += way.normalized() * step
			_hero.rotation.y = lerp_angle(_hero.rotation.y, atan2(way.x, way.z), minf(1.0, delta * 12.0))
	var seat := _hero.position + Vector3(1.5, 1.3 if not _path.is_empty() else 0.1, 0.5)
	if _doel.position.distance_to(seat) > 0.05:
		_doel.rotation.y = 0.0 if seat.x > _doel.position.x + 0.1 else PI
		_doel.position = _doel.position.lerp(seat, minf(1.0, delta * 5.0))
