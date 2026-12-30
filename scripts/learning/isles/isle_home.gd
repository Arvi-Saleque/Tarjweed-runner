extends Control
## IsleHome - stage 3 as Home opens it, in the place of the JourneyMap (the same signals): the island where one played last, or where the next level waits. Whoever comes for the first time goes
## straight on in the story, as the boat of stage 2 is still on its way (level 1); the map is for later.

signal closed
signal back_requested(world: String)
signal mission_requested(entry: Dictionary)
signal stage_map_requested
signal village_requested
signal collection_requested

const JourneyMap = preload("res://scripts/learning/journey_map.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const IslePage = preload("res://scripts/learning/isles/isle_page.gd")

const IslePlan = preload("res://scripts/learning/isles/isle_plan.gd")

static var shown: bool = false
## The island of the level just played ("": where the next level waits).
static var last_area: String = ""
var _page: Control
var world_id: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var first_time := not shown and Journey.done_count(Curriculum.WORLD_MURAKKAB) == 0 and JourneyMap.return_to.is_empty() and Journey.place("s3_l01").is_empty()
	shown = true
	_open_island(last_area if not last_area.is_empty() else _where())
	if first_time:
		JourneyMap.return_to = Curriculum.WORLD_MURAKKAB      # (whoever leaves it half-way comes back to these islands, not to the letters)
		mission_requested.emit.call_deferred(Curriculum.mission("s3_l01"))


## The island of the first level that is not passed yet.
func _where() -> String:
	for i in Curriculum.STAGE3.size():
		if not Journey.is_passed(IslePlan.level_id(i + 1)):
			return IslePlan.area_of(i + 1)
	return IslePlan.area_of(Curriculum.STAGE3.size())


func _open_island(id: String) -> void:
	if _page:
		_page.queue_free()
	last_area = ""
	_page = IslePage.new()
	_page.set("area", id)
	add_child(_page)
	_page.connect("island_requested", _open_island)
	_page.connect("town_requested", func() -> void:
		JourneyMap.return_to = ""
		closed.emit()
		queue_free())
	_page.connect("mission_requested", func(entry: Dictionary) -> void:
		last_area = id
		mission_requested.emit(entry))


## (Asked by the bot of the tests, as of the JourneyMap.)
func _show_running() -> bool:
	return false
