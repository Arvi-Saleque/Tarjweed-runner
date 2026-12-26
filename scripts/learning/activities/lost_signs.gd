extends "res://scripts/learning/activities/signs.gd"
## হারানো পথের ফলক (level 1.5) - by the jetty stand two posts whose signs are lost. In the
## grass lie four pieces, two of them letters of earlier levels. A name is heard, and its
## sign goes up. When both stand, the way to the bamboo is seen.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")

var _shown: bool = false


func _ready() -> void:
	super._ready()
	game_title = "হারানো ফলক"


func _make_place() -> void:
	yard = Canal.build(stage)
	yard.set("view", [Vector3(0.0, 2.55, 11.7), Vector3(0.0, 1.35, 3.0), 38.0])
	yard.call("_still", 0.0)


## The posts stand by the water, the pieces lie before them.
func _depth() -> float:
	return 4.35


func _after() -> bool:
	if _shown:
		return false
	_shown = true
	_doel.call("say", "lost_done", "", 4.0)
	stage.call("act", _hero, "Celebrate", 1.6)
	for post in _posts:
		yard.call("sparkle", post.position + Vector3(0.0, 1.6, 0.4), 18)
	var a: Array = yard.get("view")
	var b := [Vector3(1.2, 2.9, 8.6), Vector3(4.8, 0.9, -7.6), 36.0]
	var see := create_tween()
	see.tween_interval(0.8)
	see.tween_method(func(f: float) -> void: stage.call("look", (a[0] as Vector3).lerp(b[0], f), (a[1] as Vector3).lerp(b[1], f), lerpf(a[2], b[2], f)), 0.0, 1.0, 2.2).set_trans(Tween.TRANS_SINE)
	see.tween_interval(2.0)
	see.tween_callback(_finish)
	return true
