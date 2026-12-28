extends "res://scripts/learning/isles/mk_pick.gd"
## হরফের গোয়েন্দা, বনে (3.5) - bamboo signs stand among the stones by the stream, and leaves have grown over them. A touch moves the leaves aside; the sign one hears is the
## one to touch. A squirrel sits by: after every find it runs a little further, towards the great tree.

const LEAVES := preload("res://assets/premium/ui/play/T_IsleLeaves.webp")
const SIGN := preload("res://assets/premium/ui/play/T_IsleSign.webp")
const PLACES := [Vector2(520, 420), Vector2(1100, 470), Vector2(800, 690), Vector2(560, 700), Vector2(1140, 720), Vector2(850, 420)]
var _scout: Node3D
## Every one of the first two once more (not in the short game of a memory, 3.29).
var more := true


func _ready() -> void:
	game_title = "হরফের গোয়েন্দা"
	first_line = "mk_leaves"
	task_text = "শুনে ফলকটা খোঁজো"
	if at.is_empty():
		at = "stream"
	veil = LEAVES
	super._ready()
	if more:
		items = items + [items[0], items[1 % items.size()]]
	rounds_total = items.size()


func _build_scene() -> void:
	super._build_scene()
	_scout = place.put("wood_squirrel", Vector3(2.4, 0.0, 4.6), 1.5, 0.5)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(300, 164), SIGN, Vector2(0.56, 0.52))


func _start_round(question: Dictionary) -> void:
	spots.assign(PLACES.slice(0, 3) if _round % 2 else PLACES.slice(3, 6))
	super._start_round(question)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	var next := Vector3(2.4 - 1.5 * _round, 0.0, 4.6 - 0.9 * _round)      # (it does not know the answers, only the way)
	var from := _scout.position
	var hops := create_tween()
	hops.tween_method(func(f: float) -> void: _scout.position = from.lerp(next, f) + Vector3(0.0, 0.35 * absf(sin(f * PI * 3.0)), 0.0), 0.0, 1.0, 0.9)
	await wait(0.7)
