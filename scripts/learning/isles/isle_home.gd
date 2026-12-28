extends Control
## IsleHome - stage 3 as Home opens it, in the place of the JourneyMap (the same signals). So far there is one island. Whoever comes for the first time goes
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

static var shown: bool = false
var world_id: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var first_time := not shown and Journey.done_count(Curriculum.WORLD_MURAKKAB) == 0 and JourneyMap.return_to.is_empty() and Journey.place("s3_l01").is_empty()
	shown = true
	var page := IslePage.new()
	add_child(page)
	page.connect("town_requested", func() -> void:
		JourneyMap.return_to = ""
		closed.emit()
		queue_free())
	page.connect("mission_requested", func(entry: Dictionary) -> void: mission_requested.emit(entry))
	if first_time:
		mission_requested.emit.call_deferred(Curriculum.mission("s3_l01"))


## (Asked by the bot of the tests, as of the JourneyMap.)
func _show_running() -> bool:
	return false
