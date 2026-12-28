extends "res://scripts/learning/stages/story_who.gd"
## StoryThrone - the throne that came in the blink of an eye (level 1.16): Surah an-Naml, ayat 38-40. It begins at the
## canal by night: three fireflies draw a dot, a short and a long line of light (what this level is about). Then the
## queen's hall with her empty throne, another empty hall, a blink, and the throne stands there. Nobody is in either
## hall; no spell, no smoke and no rays: how it came is only told.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Hall = preload("res://scripts/learning/stage/quiet_hall.gd")
const WHAT := [["ask116_1", [5, "সিংহাসন", true, "name_throne"], [6, "চিঠি", false, "name_letter"], [7, "উপহারের বাক্স", false, "name_gift"]]]
const NIGHT := [Vector3(-0.6, 3.0, 11.2), Vector3(0.3, 1.7, -3.0), 44.0]
const NEAR_CHILD := [Vector3(-1.0, 2.0, 8.8), Vector3(-0.2, 1.7, 1.0), 42.0]
const SEAT_NEAR := [Vector3(1.3, 1.9, 4.3), Vector3(0.0, 1.75, -0.3), 38.0]
const SEAT_ALL := [Vector3(-1.6, 2.4, 7.6), Vector3(0.0, 1.8, -0.4), 42.0]
## The three lines of light on the board of 1600 x 900: [from, how long].
const LIGHTS := [[Vector2(800, 236), 0.0], [Vector2(860, 316), 120.0], [Vector2(1080, 396), 560.0]]

var _night_stage: Control
var _night: Node3D
var _hero: Node3D
var _queens_stage: Control
var _far: Node3D
var _drawn: Array[float] = [0.0, 0.0, 0.0]
var _show_light: float = 0.0


func _build() -> void:
	questions = WHAT
	sheet = "res://assets/premium/ui/play/T_StoryCards3.webp"
	views = {"far": [Vector3(0.0, 2.6, 8.8), Vector3(0.0, 1.7, -0.6), 44.0], "near": [Vector3(0.4, 2.3, 7.2), Vector3(0.0, 1.7, -0.5), 42.0], "side": [Vector3(2.4, 2.2, 6.6), Vector3(0.0, 1.7, -0.5), 42.0],
		"sky": [Vector3(-1.4, 2.5, 8.0), Vector3(0.0, 1.8, -0.6), 44.0], "water": [Vector3(-0.8, 2.6, 8.6), Vector3(0.0, 1.8, -0.6), 44.0]}
	tale = [[], ["throne_3", 9.0, "near", "side"], ["throne_learn", 4.4, "side", "sky", "দোয়েল"]]
	super._build()


func _land(stage: Control) -> void:
	_far = Hall.build(stage, "far")


func _first_place() -> void:
	_queens_stage = _stage()
	Hall.build(_queens_stage, "throne")
	_night_stage = _stage()
	_night = Canal.build(_night_stage)
	_night.call("night", 1.0)
	_night.call("send_away", "butterfly")
	_hero = _night.call("add_hero", Vector3(-2.7, 0.2, 4.7), 0.9, 1.34, "Squat")
	_night_stage.call("add_doel", Vector3(-0.9, 0.2, 5.2), 2.2, 2.75)
	_night.call("put", "kid_book", Vector3(-1.95, 0.24, 5.35), 1.5, 0.5, _night)
	_night.call("add_glows", [Vector3(-5.6, 1.1, 4.2), Vector3(2.0, 0.8, 4.4), Vector3(3.2, 1.4, 3.6), Vector3(-4.6, 2.0, 2.0), Vector3(5.0, 1.0, 4.4)], 0.36)


func _lead_in() -> void:
	for one: Control in [_valley_stage, _queens_stage]:
		one.visible = false
		one.call("freeze", true)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(1080, 930))   # (under the lines of light)
	_look(_night_stage, NIGHT, NEAR_CHILD, 5.0)
	await _wait(1.2)
	_show_light = 1.0
	for k in 3:
		var draw := create_tween()
		draw.tween_method(func(f: float) -> void: _drawn[k] = f, 0.0, 1.0, [0.3, 0.5, 1.5][k])
		await draw.finished
		if _over:
			return
	await _say("s116_open", 6.0)
	await _say("s116_blink", 5.0)
	if _over:
		return
	create_tween().tween_property(self, "_show_light", 0.0, 0.3)
	await _change(_night_stage, _queens_stage, Color("F6ECD0"))
	_look(_queens_stage, SEAT_NEAR, SEAT_ALL, 7.0)
	await _tell("ইমাম", "throne_1", 6.0)
	if _over:
		return
	_hush_teller()
	await _change(_queens_stage, _valley_stage, Color("F6ECD0"))
	_look(_valley_stage, views["far"], views["near"], 7.0)
	await _tell("ইমাম", "throne_2", 6.6)
	if _over:
		return
	_hush_teller()
	await _blink()


## The eye closes and opens: two dark lids, a fifth of a second.
func _blink() -> void:
	await _wait(0.5)
	var lids: Array[ColorRect] = []
	for k in 2:
		var lid := ColorRect.new()
		lid.color = Color("2A1A10")
		lid.size = Vector2(size.x, size.y * 0.5 + 2.0)
		lid.position = Vector2(0.0, -lid.size.y if k == 0 else size.y)
		lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(lid)
		lids.append(lid)
	var close := create_tween().set_parallel()
	close.tween_property(lids[0], "position:y", 0.0, 0.10)
	close.tween_property(lids[1], "position:y", size.y * 0.5, 0.10)
	await close.finished
	_far.call("appear")
	await get_tree().process_frame
	await get_tree().process_frame
	var open := create_tween().set_parallel()
	open.tween_property(lids[0], "position:y", -lids[0].size.y, 0.12)
	open.tween_property(lids[1], "position:y", size.y, 0.12)
	await open.finished
	for lid in lids:
		lid.queue_free()
	await _wait(0.9)


func _draw_touch(ci: Control, t: float) -> void:
	super._draw_touch(ci, t)
	if _show_light <= 0.0:
		return
	for k in 3:
		if _drawn[k] > 0.0:
			var from: Vector2 = LIGHTS[k][0]
			light_line(ci, from, from - Vector2(float(LIGHTS[k][1]) * _drawn[k], 0.0), t, _show_light)


## A line of light with its firefly at the end (the milestone of level 1.15 has the same).
static func light_line(ci: Control, from: Vector2, at: Vector2, t: float, strong: float = 1.0) -> void:
	for k in 3:
		ci.draw_line(from, at, Color(1.0, 0.86, 0.36, [0.16, 0.38, 1.0][k] * strong), [30.0, 16.0, 6.0][k], true)
	var glow := 0.75 + 0.25 * sin(t * 9.0)
	for k in 3:
		ci.draw_circle(at, [34.0, 20.0, 9.0][k] * glow, Color(1.0, 0.94, 0.55, [0.20, 0.45, 1.0][k] * strong), true, -1.0, true)
