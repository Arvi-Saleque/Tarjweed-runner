extends "res://scripts/learning/stages/story_who.gd"
## StoryAqsa - Bayt al-Maqdis (level 1.20; an-Nasai 693). It begins in the reading room as the child has made it: from the old
## picture book a small town of stone stands up. The eye goes into the picture, the child turns the town with a finger.
## It is a drawn old town, no likeness of the masjid or of what was built then; nobody is in it. The first line tells
## of the place today, the others of long ago.

const Room = preload("res://scripts/learning/stage/reading_room.gd")
const TO_WHOM := [["ask120_1", [-1, "আল্লাহর কাছে", true, "name_to_allah"], [-1, "মানুষের কাছে", false, "name_to_people"]]]
const TABLE := Vector3(0.3, 0.0, 1.3)
const IN := [Vector3(-1.6, 2.5, 7.2), Vector3(0.2, 1.3, -0.6), 46.0]
const AT_BOOK := [Vector3(0.3, 2.35, 4.1), Vector3(0.3, 1.12, 1.1), 42.0]
const DEEP := [Vector3(0.3, 1.62, 2.75), Vector3(0.3, 1.16, 1.0), 38.0]
const BIG := 5.0                       # the town in the picture

var _room_stage: Control
var _library: Node3D
var _hero: Node3D
var _page: Node3D
var _small: Node3D
var _town: Node3D
var _turn: float = 0.0
var _spin: float = 0.0
var _free: bool = false                # the finger may turn it
var _turned: float = 0.0
var _named: bool = false


func _build() -> void:
	questions = TO_WHOM
	line_no = "ask120_no"
	views = {"far": [Vector3(-6.0, 7.0, 21.0), Vector3(0.0, 2.6, 0.0), 44.0], "round": [Vector3(5.0, 6.2, 17.0), Vector3(0.0, 3.0, 0.0), 42.0],
		"over": [Vector3(-2.6, 7.4, 13.0), Vector3(0.0, 3.4, -1.0), 44.0], "gate": [Vector3(1.4, 6.0, 12.4), Vector3(0.0, 3.6, -0.6), 40.0],
		"sky": [Vector3(0.0, 6.4, 18.6), Vector3(0.0, 2.2, 0.0), 44.0], "water": [Vector3(0.0, 6.6, 19.2), Vector3(0.0, 2.2, 0.0), 44.0]}
	tale = [[], ["aqsa_1", 7.4, "far", "round"], ["aqsa_2", 7.4, "round", "over"], ["aqsa_3", 9.0, "over", "gate"]]
	super._build()


func _land(stage: Control) -> void:
	stage.call("set_mood", "morning")
	stage.sun.rotation_degrees = Vector3(-40.0, -38.0, 0.0)
	stage.call("add_ground", Color("C9C98A"), Vector2(200, 200), 0.02)
	_town = stage.call("add_village", "old_city", Vector3.ZERO, BIG, 0.0)
	for one: Array in [["tree_round", -13.0, -4.0, 0.9], ["bush", -11.4, 3.0, 1.0], ["bush", 12.0, 2.0, 1.0], ["tree_round", 13.6, -5.0, 1.0], ["rock_a", 11.0, 6.0, 1.2], ["rock_c", -12.0, 6.6, 1.2], ["grass_a", -9.6, 9.0, 1.0], ["grass_b", 8.8, 9.4, 1.0]]:
		stage.call("add_nature", one[0], Vector3(one[1], 0.0, one[2]), one[3], one[1] * 1.7)
	for k in 6:
		(stage.call("add_nature", "forest_hill", Vector3(-60.0 + 24.0 * k, -2.4, -50.0 - 6.0 * (k % 2)), 0.7 + 0.12 * (k % 3)) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("add_clouds", 6, 15.0, -60.0)


func _first_place() -> void:
	_room_stage = _stage()
	_library = Room.build(_room_stage, true)
	_hero = _library.call("add_hero", Vector3(-1.75, 0.0, 1.7), 0.9, 1.12)
	_room_stage.call("add_doel", Vector3(1.75, 0.0, 2.0), 1.8, 2.9)
	var life: Node3D = _library.get("life")
	life.call("add", "student_girl", Vector3(-3.7, 0.0, -0.9), "stay", {"face": 20, "size": 1.05, "clips": ["look", "idle"]})
	life.call("add", "student_boy", Vector3(3.7, 0.0, -0.8), "stay", {"face": -20, "size": 1.05, "clips": ["look", "idle"]})
	life.call("ready_up")
	_library.call("put", "low_table", TABLE, 1.15, 0.0, _library)
	_page = Node3D.new()
	_page.position = TABLE + Vector3(0.0, 0.95, 0.0)
	_library.add_child(_page)
	_library.call("put", "story_book", Vector3.ZERO, 0.86, 0.0, _page)
	_small = _library.call("put", "old_city", Vector3(0.0, 0.10, -0.02), 0.27, 0.0, _page)
	_small.scale.y = 0.001


func _process(delta: float) -> void:
	super._process(delta)
	if _town and _free:
		_turn += _spin * delta
		_spin = lerpf(_spin, 0.0, minf(1.0, delta * 2.2))
		_town.rotation.y = _turn


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 440.0)
	_doel.call("set_home", Vector2(1120, 930))
	_look(_room_stage, IN, AT_BOOK, 3.4)
	await _wait(1.6)
	if _over:
		return
	_library.call("sparkle", _page.position + Vector3(0.0, 0.3, 0.2), 20)
	create_tween().tween_property(_small, "scale:y", _small.scale.x, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_room_stage.call("act", _hero, "Point", 1.8)
	await _wait(0.8)
	_look(_room_stage, AT_BOOK, DEEP, 6.0)
	await _say("s120_open", 5.8)
	if not _over:
		await _change(_room_stage, _valley_stage, Color("FFF3CF"))


## Before the question the town is the child's to turn, for as long as it likes to (a few seconds at least).
func _told(line: String) -> void:
	if line == "aqsa_3":
		await _wait(0.1)


func _ask(number: int) -> void:
	await _turn_it()
	if not _over:
		await super._ask(number)


func _turn_it() -> void:
	_doel.call("set_home", Vector2(1120, 930))
	_doel.set("bubble_offset", Vector2(-60, -190))
	_doel.call("set_bubble_width", 440.0)
	_free = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	_touch.gui_input.connect(_on_turn)
	_doel.call("say", "aqsa_turn", "", 2.8)
	var since := _t
	while not _over and is_inside_tree() and (_t - since < 5.0 or (_t - since < 14.0 and absf(_spin) > 0.12) or VoiceLines.is_playing()):
		await get_tree().process_frame
	if _over or not is_inside_tree():
		return
	_touch.gui_input.disconnect(_on_turn)
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_free = false
	_doel.call("hush")
	_doel.call("set_home", Vector2(170, 700))
	_doel.set("bubble_offset", Vector2(-140, -120))
	_doel.call("set_bubble_width", 330.0)


func _on_turn(event: InputEvent) -> void:
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var by := (event as InputEventMouseMotion).relative.x * 0.006
		_turn += by
		_turned += absf(by)
		_spin = clampf(by * 30.0, -1.6, 1.6)
	elif event is InputEventMouseButton and not (event as InputEventMouseButton).pressed and not _named and _turned < 0.03:
		_named = true                      # touched, not turned: its name
		_doel.call("say", "name_aqsa", "", 3.2)


func _draw_touch(ci: Control, t: float) -> void:
	super._draw_touch(ci, t)
	if _free and _turned < 0.15:
		var f := 0.5 + 0.5 * sin(t * 1.8)
		HandArt.draw(ci, Vector2(lerpf(560.0, 1040.0, f), 610.0), 1.0, 1.0, 0.0)
