extends Control
## TEST ONLY: a map of its own: the signals Home listens to, and world_id.

signal closed
signal back_requested(world: String)
signal mission_requested(entry: Dictionary)
signal stage_map_requested
signal village_requested
signal collection_requested
var world_id := ""
