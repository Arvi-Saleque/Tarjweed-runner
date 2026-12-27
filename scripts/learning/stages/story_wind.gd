extends "res://scripts/learning/stages/story_who.gd"
## StoryWind - the wind that was made to serve (level 1.18): Surah Saba, ayah 12. It begins where 1.17 ended: the wind carries
## one card over the whole village into a mango tree. Then the wide earth, from a morning by the palms over hills, sand
## and sea to an evening in a green valley. Nobody rides on the wind and no road of the true story is shown.

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const Wide = preload("res://scripts/learning/stage/wide_land.gd")
const WHOSE := [["ask118_1", [-1, "আল্লাহ", true, "name_allah_gave"], [-1, "সাবার রানি", false, "name_queen_gave"]]]
## The card's way over the village (the land lies at -5.96 there).
const FLIGHT: Array[Vector3] = [Vector3(-15.0, 3.2, -9.0), Vector3(-10.5, 0.6, -12.4), Vector3(-4.0, -1.2, -9.4), Vector3(2.6, -0.4, -9.8), Vector3(9.0, -1.6, -6.4), Vector3(14.0, 0.4, -4.0)]
const TREE := Vector3(1.7, 0.0, 0.2)
const TWIG := Vector3(0.30, 2.30, 2.75)
const TO_TREE := [Vector3(-2.6, 2.7, 9.4), Vector3(0.6, 2.2, 0.4), 44.0]
const AT_TREE := [Vector3(-1.2, 2.2, 7.4), Vector3(0.3, 1.75, 0.6), 42.0]

var _sky_stage: Control
var _tree_stage: Control
var _orchard: Node3D
var _hero: Node3D
var _card: Node3D
var _stuck: Node3D
var _wide: Node3D
var _flown: float = -1.0


func _build() -> void:
	questions = WHOSE
	line_no = "ask115_no"
	var p: Vector3 = Wide.PALMS
	var h: Vector3 = Wide.HILLS
	var s: Vector3 = Wide.SEA
	var v: Vector3 = Wide.VALLEY
	views = {"far": [p + Vector3(-1.6, 1.6, 7.4), p + Vector3(0.4, 3.4, -4.0), 44.0], "palms": [p + Vector3(1.2, 2.4, 6.0), p + Vector3(0.6, 3.6, -5.0), 44.0],
		"hills": [h + Vector3(1.0, 12.0, -16.0), h + Vector3(0.0, 5.0, 20.0), 50.0], "over": [h + Vector3(-1.0, 13.0, 26.0), h + Vector3(1.0, 6.0, 66.0), 50.0],
		"shore": [s + Vector3(-13.0, 5.0, 16.0), s + Vector3(6.0, 0.6, -8.0), 48.0], "sea": [s + Vector3(-2.0, 9.0, 4.0), s + Vector3(16.0, 0.0, -26.0), 50.0],
		"green": [v + Vector3(-4.0, 6.4, 26.0), v + Vector3(1.0, 2.0, -6.0), 46.0], "sky": [v + Vector3(-1.0, 5.2, 21.0), v + Vector3(1.0, 2.6, -8.0), 46.0], "water": [v + Vector3(0.0, 5.0, 20.0), v + Vector3(1.0, 2.6, -8.0), 46.0]}
	tale = [[], ["wind_1", 6.6, "far", "palms"], ["wind_2", 5.6, "hills", "over"], ["wind_3", 4.4, "green", "sky"]]
	super._build()


func _land(stage: Control) -> void:
	_wide = Wide.build(stage)


func _first_place() -> void:
	_sky_stage = _stage()
	var sky := Preset.build(_sky_stage, "sky")
	Preset.whole_village(sky)
	_card = _sign(_sky_stage, "م", 0.62, sky)
	_tree_stage = _stage()
	_orchard = Preset.build(_tree_stage, "orchard")
	_tree_stage.call("add_nature", "mango", TREE, 1.15, 0.6, _orchard)
	_orchard.call("shade", _orchard.get_child(_orchard.get_child_count() - 1), 5.0)
	_hero = _orchard.call("add_hero", Vector3(-1.75, 0.0, 2.5), 1.0, 1.15)
	_tree_stage.call("add_doel", Vector3(-0.5, 0.0, 3.0), 1.7, 0.7)
	_stuck = _sign(_tree_stage, "م", 0.46, _orchard)
	_stuck.position = TWIG + Vector3(-5.0, 2.6, 1.0)


func _sign(stage: Control, letter: String, size: float, parent: Node3D) -> Node3D:
	var card: Node3D = Letters3D.sign(stage, letter, size)
	parent.add_child(card)
	return card


## Along the way through FLIGHT, 0 to 1.
static func on_way(f: float) -> Vector3:
	var k := clampf(f, 0.0, 0.9999) * (FLIGHT.size() - 1)
	var i := int(k)
	return FLIGHT[i].cubic_interpolate(FLIGHT[i + 1], FLIGHT[maxi(i - 1, 0)], FLIGHT[mini(i + 2, FLIGHT.size() - 1)], k - i)


func _process(delta: float) -> void:
	super._process(delta)
	if _flown < 0.0 or _flown > 1.0:
		return
	_flown += delta / 5.6
	var at := on_way(_flown)
	_card.position = at
	_card.rotation = Vector3(-0.15 + 0.35 * sin(_t * 2.6), 0.5 * sin(_t * 1.7), 0.4 * sin(_t * 2.1))
	var behind := on_way(_flown - 0.10)
	_sky_stage.call("look", Vector3(behind.x - 1.2, at.y + 2.0, at.z + 6.2), at + Vector3(0.6, -0.9, -2.0), 50.0)


func _lead_in() -> void:
	for one: Control in [_valley_stage, _tree_stage]:
		one.visible = false
		one.call("freeze", true)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1100, 420))
	_eye_on = _sky_stage
	_flown = 0.0
	await _wait(5.2)
	if _over:
		return
	await _change(_sky_stage, _tree_stage, Color("EAF6FF"))
	_flown = 2.0
	_look(_tree_stage, TO_TREE, AT_TREE, 3.0)
	var from := _stuck.position
	var land := create_tween()
	land.tween_method(func(f: float) -> void:
		_stuck.position = from.lerp(TWIG, f) + Vector3(0.0, 0.5 * sin(TAU * f), 0.0)
		_stuck.rotation = Vector3(0.0, TAU * (1.0 - f), 0.6 * sin(f * 9.0) * (1.0 - f) + 0.16 * f), 0.0, 1.0, 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	land.tween_callback(func() -> void: _orchard.call("sparkle", TWIG, 12))
	await _wait(0.8)
	_tree_stage.call("act", _hero, "Point", 1.8)
	await _say("s118_open", 5.2)
	if _over:
		return
	for k in 14:   # the wind again
		_orchard.call("puff", Vector3(-5.0, 0.6 + 0.2 * k, 3.4 - 0.4 * k), Vector3(5.5, 0.3, 0.0), 0.28, 1.8, Color(1.0, 1.0, 1.0, 0.4))
	await _say("s118_wind", 5.6)
	if not _over:
		await _change(_tree_stage, _valley_stage, Color("FFF3CF"))


## Morning and evening were a month's way each: between the two halves of the line the sea lies below.
func _told(line: String) -> void:
	if line == "wind_2":
		await _wait(3.0)
		if not _over:
			_look(_valley_stage, views["shore"], views["sea"], 3.2)
	elif line == "wind_3":
		_wide.call("evening")
