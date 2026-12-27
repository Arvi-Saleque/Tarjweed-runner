extends "res://scripts/ui/mini_games/boat_race.gd"
## তিন ঘাট (stage 1.3) - the child rows across to the ghat whose letter is heard; at
## the last one the village maktab stands, where the next level begins.


func _ready() -> void:
	super._ready()
	game_title = "তিন ঘাট"
	rounds_total = 4


func _build_scene() -> void:
	super._build_scene()
	if _flag:
		_flag.visible = false
	_place.call("put", "maktab", Vector3(9.8, 0.55, -13.6), 0.92, -0.42, _place)


func _choice_count() -> int:
	return mini(3, _pool.size())


## Home: past the last ghat, towards the maktab.
func _finish() -> void:
	if _there or not mission_mode:
		super._finish()
		return
	_there = true
	_clear_boards()
	_doel.call("say", "ghat_maktab", "", 4.0)
	var from: Array = [_stage.camera.position, _stage.camera.position + _stage.camera.global_basis.z * -12.0, _stage.camera.fov]
	var to: Array = [Vector3(3.4, 3.0, 4.6), Vector3(8.4, 2.2, -11.0), 40.0]
	var go := create_tween()
	go.tween_property(_boat, "position", Vector2(1120.0, 560.0), 2.2).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_method(func(f: float) -> void:
		_stage.call("look", (from[0] as Vector3).lerp(to[0], f), (from[1] as Vector3).lerp(to[1], f), lerpf(from[2], to[2], f)), 0.0, 1.0, 2.8).set_trans(Tween.TRANS_SINE)
	go.tween_interval(2.0)
	go.tween_callback(_finish)


var _there: bool = false
