extends "res://scripts/learning/activities/lost_signs.gd"
## পথে নিশান বসাই (level 1.15) - at the crossing of the new way three posts wait. When their signs stand, the
## driver of the cart will find the way round the ants' house.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")


func _ready() -> void:
	super._ready()
	game_title = "পথে নিশান বসাই"


func _make_place() -> void:
	Garden.bare = Rect2(-5.0, 9.0, 10.0, 6.0)
	yard = Garden.build(stage, false, true)
	Garden.bare = Rect2()
	yard.set("view", [Vector3(0.0, 2.35, 18.4), Vector3(0.0, 1.2, 9.7), 38.0])


func _depth() -> float:
	return 11.0


func _after() -> bool:
	if _shown:
		return false
	_shown = true
	_doel.call("say", "flags_done", "", 4.0)
	stage.call("act", _hero, "Celebrate", 1.6)
	for post in _posts:
		yard.call("sparkle", post.position + Vector3(0.0, 1.6, 0.4), 18)
	get_tree().create_timer(4.2).timeout.connect(_finish)
	return true
