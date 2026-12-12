extends RefCounted
## SundarbansZone - which chunks of a nature run are the Sundarbans stretch.
##
## Kept apart from Sundarbans (the planner) so the rice fields can ask "is this
## chunk in the forest?" without loading the forest's meshes.
##
## A run starts in the village. From FIRST_CHUNK on, every CYCLE chunks the
## road passes LENGTH chunks of mangrove forest: about 160 m, so a Letters
## level (roughly 300 m) shows village, forest and village again.

const ScenePlace = preload("res://scripts/world/scene_place.gd")

const FIRST_CHUNK: int = 7
const CYCLE: int = 24
const LENGTH: int = 8


static func is_zone(chunk_index: int) -> bool:
	if not GameManager.is_nature_theme():
		return false
	# A Letters run shows one place the whole way (ScenePlace): all forest
	# in the Sundarbans, no forest anywhere else.
	var place: String = ScenePlace.current_place()
	if place == ScenePlace.PLACE_SUNDARBANS:
		return true
	if place != ScenePlace.PLACE_CLASSIC:
		return false
	if chunk_index < FIRST_CHUNK:
		return false
	return posmod(chunk_index - FIRST_CHUNK, CYCLE) < LENGTH


## The first forest chunk, where the signboard stands.
static func is_entry(chunk_index: int) -> bool:
	if GameManager.is_nature_theme() and ScenePlace.current_place() == ScenePlace.PLACE_SUNDARBANS:
		return chunk_index == 2
	return is_zone(chunk_index) and posmod(chunk_index - FIRST_CHUNK, CYCLE) == 0
