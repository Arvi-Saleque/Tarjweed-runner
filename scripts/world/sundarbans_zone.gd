extends RefCounted
## SundarbansZone - which chunks of a nature run are the Sundarbans stretch.
##
## Kept apart from Sundarbans (the planner) so the rice fields can ask "is this
## chunk in the forest?" without loading the forest's meshes.
##
## A run starts in the village. From FIRST_CHUNK on, every CYCLE chunks the
## road passes LENGTH chunks of mangrove forest: about 160 m, so a Letters
## level (roughly 300 m) shows village, forest and village again.

const FIRST_CHUNK: int = 7
const CYCLE: int = 24
const LENGTH: int = 8


static func is_zone(chunk_index: int) -> bool:
	if not GameManager.is_nature_theme():
		return false
	if chunk_index < FIRST_CHUNK:
		return false
	return posmod(chunk_index - FIRST_CHUNK, CYCLE) < LENGTH


## The first forest chunk, where the signboard stands.
static func is_entry(chunk_index: int) -> bool:
	return is_zone(chunk_index) and posmod(chunk_index - FIRST_CHUNK, CYCLE) == 0
