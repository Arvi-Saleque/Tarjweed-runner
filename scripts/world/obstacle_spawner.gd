extends RefCounted
## ObstacleSpawner - what each chunk of the run holds.
##
## This is the children's learning game: a chunk holds only the letter gates
## and the soft, friendly things around them (listen_gate.gd). The old
## endless-run blocks, giant rocks, rivers and quiz/voice rows are gone.


static func spawn_obstacles(chunk: Node3D, chunk_length: float, _generator: Node3D) -> void:
	preload("res://scripts/world/listen_gate.gd").spawn_for_chunk(chunk, chunk_length)
