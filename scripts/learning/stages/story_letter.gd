extends "res://scripts/learning/stages/story_who.gd"
## StoryLetter - the news is looked into, and the hoopoe carries a letter (level 1.13): Surah an-Naml, ayat 27-28. It
## begins at the station of the village: the train brings the postman's bag, the child touches it and a letter looks
## out. Then the land of the birds: a plain rolled letter lies on a stone, the hoopoe takes it and flies. What was in it
## is not shown; who gave it is only told. The village's letters are a game of their own (post_man.gd).

const Train = preload("res://scripts/learning/activities/train_stage.gd")
const TrainSet = preload("res://scripts/learning/stage/train_set.gd")
const WHO_FLEW := [["ask113_1", [0, "হুদহুদ", true, "name_hudhud"], [3, "দোয়েল", false, "name_doel"], [4, "বক", false, "name_egret"]]]
const WIDE := [Vector3(-2.4, 3.2, 12.0), Vector3(0.6, 1.5, -0.6), 44.0]
const NEAR_BAG := [Vector3(0.9, 1.9, 7.4), Vector3(0.7, 0.75, 2.4), 40.0]
const BAG := Vector3(0.75, 0.0, 2.6)
const STONE := Vector3(-0.2, 0.0, 0.5)

var _rail_stage: Control
var _rail: Node3D
var _train: Node3D
var _hero: Node3D
var _bag: Node3D
var _note: Node3D
var _bird: Node3D
var _roll: Node3D


func _build() -> void:
	questions = WHO_FLEW
	sheet = "res://assets/premium/ui/play/T_StoryCards3.webp"
	views = LAND.merged({"stones": [Vector3(-3.2, 2.2, 7.0), Vector3(-0.6, 1.0, 0.0), 40.0], "roll": [Vector3(0.8, 1.5, 4.3), Vector3(0.2, 0.34, 0.5), 40.0], "away": [Vector3(-0.8, 2.4, 9.6), Vector3(1.4, 3.6, -8.0), 44.0]})
	tale = [[], ["letter_1", 7.4, "stones", "roll"], ["letter_2", 9.0, "roll", "away"], ["letter_learn", 4.6, "away", "sky", "দোয়েল"]]
	super._build()


func _first_place() -> void:
	_rail_stage = _stage()
	Train.bare = Rect2(-3.4, 0.0, 8.0, 8.0)
	_rail = Train.build(_rail_stage)
	Train.bare = Rect2()
	_train = TrainSet.build(_rail, Vector3(-19.0, 0.0, 0.0), ["car_coach_red", "car_coach_blue", "car_coach_red", "car_flowers"])
	_hero = _rail.call("add_hero", Vector3(-1.0, 0.0, 2.7), 0.9, 1.12)
	_rail_stage.call("add_doel", Vector3(1.95, 0.0, 2.9), 1.8, 2.8)
	_bag = _rail.call("put", "post_bag", BAG, 1.0, 0.0, _rail)
	_bag.visible = false
	_note = _rail.call("put", "envelope", Vector3(0.0, 0.75, 0.0), 0.45, 0.0, _bag)
	_note.rotation.x = PI * 0.5 - 0.2
	_note.visible = false


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 420))
	_look(_rail_stage, WIDE, WIDE, 0.01)
	TrainSet.sound("whistle", 0.02)
	_rail.call("signal_go", true)
	create_tween().tween_property(_train, "position:x", 2.6, 4.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _wait(3.4)
	TrainSet.sound("steam")
	_rail.call("signal_go", false)
	# The bag comes down from the train.
	_bag.visible = true
	create_tween().tween_method(func(f: float) -> void: _bag.position = Vector3(0.45, 1.0, 0.7).lerp(BAG, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	_look(_rail_stage, WIDE, NEAR_BAG, 2.2)
	_doel.call("say", "letter_go", "", 4.4)
	await _wait(1.2)
	await _wait_for_touch()
	if _over:
		return
	AudioManager.play_coin_sound()
	_note.visible = true
	_rail.call("sparkle", BAG + Vector3(0.0, 1.0, 0.2), 18)
	_rail_stage.call("act", _hero, "Surprise", 1.4)
	var up := create_tween()
	up.tween_property(_note, "position", Vector3(0.0, 1.45, 0.35), 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(_note, "scale", Vector3.ONE * 0.8, 0.7)
	await _say("letter_in", 4.6)
	if not _over:
		await _change(_rail_stage, _valley_stage, Color("F6ECD0"))


func _bag_at() -> Vector2:
	return _on_board(_rail_stage, BAG + Vector3(0.0, 0.6, 0.0))


func _book_at() -> Vector2:      # (for the bot: where a finger is wanted)
	return _bag_at()


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_bag_at()) < 300.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _bag_at(), t, 60.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _roll and _roll.top_level:
		var hold := _roll.get_parent() as Node3D
		var ahead := _bird.global_basis.x.normalized()
		_roll.global_transform = Transform3D(Basis(ahead.cross(Vector3.UP).normalized(), Vector3.UP, -ahead).scaled(Vector3.ONE * 0.72), hold.global_position + ahead * 0.26 - Vector3(0.0, 0.10, 0.0))


## Birds on the stones, she among them; the letter lies before her.
func _land(stage: Control) -> void:
	super._land(stage)
	var flock := Animals.new()
	stage.world.add_child(flock)
	for one: Array in [[-3.4, -0.5, "egret"], [-1.9, 0.0, "sparrow"], [2.0, -0.2, "egret"], [3.4, -0.9, "sparrow"]]:
		stage.call("add_nature", "rock_a", Vector3(one[0], 0.0, one[1]), 0.62, one[0] * 1.3)
		flock.call("add", one[2], Vector3(one[0], 0.40, one[1]), "stay", {"size": 2.6 if one[2] == "sparrow" else 1.25, "yaw": -0.25 * one[0], "clips": ["idle", "look", "idle"], "near": 0.0})
	flock.call("ready_up")
	stage.call("add_nature", "rock_a", STONE, 0.78, 0.6)
	_bird = stage.call("add_hudhud", STONE + Vector3(-0.15, 0.51, 0.0), 2.6, -0.7)
	Stage3D.play_anim(_bird, ["Idle"] as Array[String])
	_roll = stage.call("add_village", "letter_roll", STONE + Vector3(0.62, 0.0, 0.75), 1.0, 0.35)
	_roll.position.y = 0.32
	(stage.call("add_nature", "rock_b", STONE + Vector3(0.62, 0.0, 0.75), 0.42, 0.3) as Node3D)


func _told(line: String) -> void:
	if line == "letter_1":
		_valley_stage.call("act", _bird, "HeadTilt", 2.0)
		return
	if line != "letter_2":
		return
	_look(_valley_stage, views["roll"], views["roll"], 0.01)
	await _wait(1.6)
	if _over:
		return
	# She hops to it, takes it in her beak, and is gone over the hills.
	var hop := create_tween()
	var from := _bird.position
	var near := _roll.position + Vector3(-0.62, -0.02, 0.35)
	hop.tween_method(func(f: float) -> void: _bird.position = from.lerp(near, f) + Vector3(0.0, 0.35 * sin(PI * f), 0.0), 0.0, 1.0, 0.5)
	hop.tween_callback(func() -> void: _valley_stage.call("act", _bird, "Peck", 0.9))
	hop.tween_interval(0.7)
	hop.tween_callback(func() -> void:
		var bones := _bird.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hold := BoneAttachment3D.new()
		hold.bone_name = "beak_low"
		bones.add_child(hold)
		_roll.reparent(hold, false)
		_roll.top_level = true)      # (it keeps a size of its own; _process lays it across the beak)
	hop.tween_property(_bird, "rotation:y", -0.35, 0.3)
	hop.tween_interval(1.1)          # (she stands there with it: this is what is told)
	hop.tween_callback(func() -> void:
		_look(_valley_stage, views["roll"], views["away"], 4.6)
		Stage3D.play_anim(_bird, ["Fly"] as Array[String]))
	hop.tween_method(func(f: float) -> void:   # first across before us, then away over the hills
		var g := maxf(0.0, f - 0.35) / 0.65
		var next := near + Vector3(2.6 * sin(minf(1.0, f * 1.6) * PI * 0.5) + 6.0 * g * g, 1.3 * minf(1.0, f * 2.4) + 5.2 * g * g, -34.0 * g * g)
		var way := next - _bird.position
		if way.length() > 0.002:
			_bird.rotation.y = lerp_angle(_bird.rotation.y, atan2(-way.z, way.x), 0.10)
		_bird.position = next, 0.0, 1.0, 5.4)
