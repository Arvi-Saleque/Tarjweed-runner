extends "res://scripts/learning/journey_map.gd"
## TownPage - choosing a level in one quarter of the town of books (stage 2). The banner, the numbers, the panel and "চলো"
## are the ones of the map of stage 1; only the place is another (TownArea), and nothing has to be moved to see it all.
## The arrow at the top left leads back to the whole town.

const Plan = preload("res://scripts/learning/town/town_plan.gd")
const TownArea = preload("res://scripts/learning/town/town_area.gd")
const BIG := 1.52            # a number here against one on the road

## Whose quarters these are (stage 3 has its own plan, IslePlan).
var plan: GDScript = Plan
var area: String = "port"
## Test only: stars of the levels done, by number; the first one not in it is the next.
var preview: Dictionary = {}
var _first: int = 0
## Level number -> the stars this page has shown already; what is more has just been won.
static var _shown: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	world_id = "joined" if plan == Plan else str(plan.get_script_constant_map().get("WORLD", "murakkab"))
	_first = plan.first(area)
	var number := _first
	for one: Dictionary in plan.area(area)["levels"]:
		number += 1
		var entry := one.duplicate()
		entry["id"] = plan.level_id(number)
		_missions.append(entry)
	_current = -1
	for i in _missions.size():
		if _stars(i) < Journey.PASS_STARS:
			_current = i if _can_play(i) else -1
			break
	_stage = Stage3D.new()
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_map = TownArea.new()
	_map.setup(_stage, area)
	_root = KidUI.make_screen(self, Color.TRANSPARENT)
	_build()
	resized.connect(_fit)
	_fit()
	_selected = _current if _current >= 0 else (_missions.size() - 1 if _stars(_missions.size() - 1) > 0 else 0)
	_map.stand_at(_selected)
	_show_selected()
	if preview.is_empty():
		_won()


func _stars(i: int) -> int:
	var number := _first + i + 1
	return int(preview.get(number, 0)) if not preview.is_empty() else Journey.stars(plan.level_id(number))


## Back from a level: its stars land, the next lock opens, the hero walks on.
func _won() -> void:
	var old := _shown.duplicate()
	for i in _missions.size():
		_shown[plan.level_id(_first + i + 1)] = _stars(i)
	for i in _missions.size():
		var before := int(old.get(plan.level_id(_first + i + 1), _stars(i)))
		if _stars(i) <= before:
			continue
		var opens := _current == i + 1 and before < Journey.PASS_STARS
		var node := _order[i] as MapNode
		node.show_state("done")
		node.show_stars(before)
		if opens:
			(_order[_current] as MapNode).show_state("locked")
			_map.stand_at(i)
		var show := create_tween()
		show.tween_interval(0.7)
		for k in range(before, _stars(i)):
			show.tween_callback(node.land_star.bind(k))
			show.tween_interval(0.42)
		show.tween_callback(func() -> void: _map.cheer("Celebrate", 1.6))
		if opens:
			show.tween_interval(0.9)
			show.tween_callback((_order[_current] as MapNode).unlock)
			show.tween_interval(0.8)
			show.tween_callback(_map.walk_to.bind(_current))
		elif _current < 0 and i == _missions.size() - 1 and before < Journey.PASS_STARS and area != "feast":
			show.tween_interval(2.6)
			show.tween_callback(_area_done)
		return


## The quarter is done: out to the town, where the next one has opened.
func _area_done() -> void:
	town_requested.emit()


func _open_mission(entry: Dictionary) -> void:
	super(entry if bool(entry.get("daily", false)) else Curriculum.mission(str(entry["id"])))      # (a place on this map holds only a part of its level)


func _forget_shown(id: String) -> void:
	_shown[id] = 0


func _can_play(i: int) -> bool:
	if preview.is_empty():
		var id := str(_missions[i]["id"])
		return not Curriculum.mission(id).is_empty() and Journey.is_unlocked(id)   # (not every level is built yet)
	return _first + i == 0 or i == 0 or _stars(i - 1) >= Journey.PASS_STARS


func _state(i: int) -> String:
	if i == _current:
		return "current"
	return "done" if _stars(i) > 0 else ("open" if _can_play(i) else "locked")


func _build() -> void:
	super()
	var title := (_root.get_node("Ribbon") as Control).get_node("Title") as Label
	title.text = str(plan.area(area)["name"])
	var big := 58
	while big > 36 and Kit.font().get_string_size(Lang.t(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > 450.0:      # (it stays on the ribbon)
		big -= 2
	title.add_theme_font_size_override("font_size", big)
	_close_button.visible = false     # (one way back: the arrow, to the whole town)
	for i in _order.size():
		var node := _order[i] as MapNode
		node.setup_number(_first + i + 1)
		node.show_stars(_stars(i))
		node.show_state(_state(i))


func _build_doors() -> void:
	pass


func _place_way_back() -> void:
	pass


func _place_nodes() -> void:
	super()
	for node in _order:
		node.scale = Vector2.ONE * (BIG if _order.size() < 4 else 1.36)


func _show_selected() -> void:
	super()
	_number.text = Lang.f("লেভেল %s", KidUI.bn(_first + _selected + 1))


func _show_letters(entry: Dictionary) -> void:
	if entry.has("new"):
		super(entry)
		return
	var page := Kit.label(Lang.f("কায়দার\nপাতা %s", KidUI.bn(int(entry["page"]))), 34)
	page.add_theme_constant_override("line_spacing", -14)
	page.size = LETTERS
	_letters.add_child(page)


func _what_opens(i: int) -> String:
	if preview.is_empty() and Curriculum.mission(str(_missions[i]["id"])).is_empty() and (i == 0 or _stars(i - 1) >= Journey.PASS_STARS):
		return "এই লেভেলটা বানানো হচ্ছে"
	return Lang.f("আগে লেভেল %s শেষ করো", KidUI.bn(_first + i))


func _back() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	town_requested.emit()


signal town_requested
