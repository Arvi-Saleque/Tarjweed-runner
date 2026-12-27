extends "res://scripts/learning/activities/medals.gd"
## শেষ তিন নিশান (level 1.15) - three flags with the last three letters, ه ء ي, wave at the way to the fair.
## They are met, then found; on the flag that was right a little wind blows.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const VIEW := [Vector3(0.0, 2.7, 18.8), Vector3(0.0, 1.85, 9.0), 40.0]


func _ready() -> void:
	game_title = "শেষ তিন নিশান"
	meet = true
	line_meet = "flag_meet"
	line_apart = ""
	line_find = "flag_find"
	task_meet = "নিশান ছুঁয়ে শোনো"
	task_find = "শুনে নিশান ছোঁও"
	super._ready()


func _make_place() -> void:
	Garden.bare = Rect2(-4.6, 10.0, 9.6, 5.0)
	place = Garden.build(stage, false, true)
	Garden.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	_hero = place.call("add_hero", Vector3(-3.8, 0.0, 12.6), 0.8, 1.30)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.6, 0.0, 13.0), 2.1, 2.75)
	_doel.call("set_home", Vector2(1350, 700))
	_doel.set("bubble_offset", Vector2(-80, -260))


func _medal_size() -> float:
	return 1.18


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), Vector3((0.5 * (n - 1) - i) * 2.2, 0.0, 11.6))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	place.call("put", "sign_pole", Vector3.ZERO, 1.30, 0.0, node)
	place.call("put", ["pole_top_red", "pole_top_blue", "pole_top_green"][(i + _round) % 3], Vector3(0.0, 1.7, -0.1), 1.0, 0.0, node)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.62, 0.20)
	node.add_child(on)
	return on


## What tells them apart; then hamza beside alif, two letters that a child may take for one.
func _tell_apart() -> void:
	_part = "apart"
	_doel.call("say", "flag_diff", "", 4.4)
	await _quiet(1.0)
	if not is_inside_tree():
		return
	_set_marks(["01_alif", "29_hamza"])
	await _quiet(0.7)
	for i in 2:
		if not is_inside_tree():
			return
		ListenManager.play_letter_sound(str(_marks[i]["id"]))
		var node: Node3D = _marks[i]["node"]
		var beat := create_tween()
		beat.tween_property(node, "scale", Vector3.ONE * 1.12, 0.2)
		beat.tween_property(node, "scale", Vector3.ONE, 0.3)
		await get_tree().create_timer(1.3).timeout
	if not is_inside_tree():
		return
	_doel.call("say", "flag_alif", "", 5.0)
	await _quiet(1.0)
	if is_inside_tree():
		super._tell_apart()   # (on: the end, or the questions)


func _quiet(more: float) -> void:
	await get_tree().create_timer(more).timeout
	while is_inside_tree() and VoiceLinesScript.is_playing():
		await get_tree().process_frame


func _good(i: int) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var node: Node3D = _marks[i]["node"]
	var wave := create_tween()
	for a: float in [0.10, -0.08, 0.05, 0.0]:
		wave.tween_property(node, "rotation:z", a, 0.18).set_trans(Tween.TRANS_SINE)
	wave.tween_interval(0.9)
	wave.tween_callback(_round_done)
