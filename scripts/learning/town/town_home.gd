extends Control
## TownHome - stage 2 as Home opens it, in the place of the JourneyMap (the same signals): the whole town, and in it the quarter
## one is in. Back from a level the quarter's page comes first (its stars land there); a quarter that is done leads to the town.

signal closed
signal back_requested(world: String)
signal mission_requested(entry: Dictionary)
signal stage_map_requested
signal village_requested
signal collection_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const JourneyMap = preload("res://scripts/learning/journey_map.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const TownMap = preload("res://scripts/learning/town/town_map.gd")
const TownPage = preload("res://scripts/learning/town/town_page.gd")
const Plan = preload("res://scripts/learning/town/town_plan.gd")

static var shown: bool = false
## The quarter whose level was started last.
static var last_area: String = ""

var world_id: String = ""
var _page: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shown = true
	if not JourneyMap.return_to.is_empty():
		open_area(last_area if not last_area.is_empty() else Plan.area_last_played())
	else:
		open_town()


func open_town() -> void:
	_swap(TownMap.new())
	_page.connect("closed", func() -> void:
		JourneyMap.return_to = ""
		closed.emit()
		queue_free())
	_page.connect("area_requested", open_area)


func open_area(area: String) -> void:
	var page := TownPage.new()
	page.area = area
	_swap(page)
	page.connect("town_requested", open_town)
	page.connect("mission_requested", func(entry: Dictionary) -> void:
		last_area = area
		mission_requested.emit(entry))


func _swap(page: Control) -> void:
	var old := _page
	_page = page
	add_child(page)
	if old:
		page.modulate.a = 0.0
		var fade := create_tween()
		fade.tween_property(page, "modulate:a", 1.0, 0.3)
		fade.tween_callback(old.queue_free)


## (Asked by the bot of the tests, as of the JourneyMap.)
func _show_running() -> bool:
	return false
