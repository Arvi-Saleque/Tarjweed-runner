extends "res://scripts/learning/stages/story_who.gd"
## StoryWorks - the great works (level 1.19): Surah Saba, ayat 12-13. It begins at the village's unfinished house, where the
## builder has brought boards. Then halls that are being built, a basin like a pool beside a small bowl, cauldrons that
## stand where they stand. The jinn are named by the imam, as in the ayah, and never shown: no shape, shadow or sound;
## nobody at all is at work there. The images (tamathil) and the spring of copper of the ayat are left out.

const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Works = preload("res://scripts/learning/stage/great_works.gd")
const POWER := [["ask119_1", [-1, "আল্লাহ", true, "name_allah_gave"], [-1, "সাবার রানি", false, "name_queen_gave"]]]
const FAR := [Vector3(-3.0, 3.0, 12.4), Vector3(0.0, 1.5, 0.0), 44.0]
const NEAR_BUILDER := [Vector3(-0.2, 2.3, 9.2), Vector3(0.7, 1.35, 1.0), 42.0]

var _home_stage: Control
var _hero: Node3D


func _build() -> void:
	questions = POWER
	line_no = "ask115_no"
	views = {"halls": [Vector3(-6.0, 2.2, 10.0), Vector3(-1.0, 3.4, -4.0), 46.0], "halls2": [Vector3(4.6, 3.4, 8.6), Vector3(0.0, 3.0, -4.0), 46.0],
		"bowl": [Works.BASIN + Vector3(-3.6, 1.7, 7.0), Works.BASIN + Vector3(-3.9, 0.7, 4.0), 36.0], "basin": [Works.BASIN + Vector3(-1.6, 5.4, 13.0), Works.BASIN + Vector3(0.0, 0.5, 0.0), 46.0],
		"pots": [Works.POTS + Vector3(-3.4, 2.4, 9.6), Works.POTS + Vector3(0.6, 1.4, 0.0), 46.0], "sky": [Works.POTS + Vector3(-1.0, 3.4, 12.4), Works.POTS + Vector3(0.6, 1.8, 0.0), 46.0], "water": [Works.POTS + Vector3(-0.6, 3.6, 13.0), Works.POTS + Vector3(0.6, 1.8, 0.0), 46.0]}
	views["far"] = views["halls"]
	tale = [[], ["works_1", 5.4, "halls", "halls2"], ["works_2", 8.6, "bowl", "basin"], ["works_3", 6.0, "pots", "sky"], ["works_learn", 4.4, "sky", "water", "দোয়েল"]]
	super._build()


func _land(stage: Control) -> void:
	Works.build(stage)


func _first_place() -> void:
	_home_stage = _stage()
	var room := Room.build(_home_stage)
	room.call("add_racks")
	room.call("add_maker", Vector3(2.5, 0.0, 3.2), -30.0, ["talk", "wave", "talk"])
	var life: Node3D = room.get("life")
	life.call("add", "student_girl", Vector3(-4.0, 0.0, 1.6), "stay", {"face": 30, "size": 1.05, "clips": ["look", "wave", "look"]})
	life.call("add", "student_boy", Vector3(-3.1, 0.0, 0.9), "stay", {"face": 20, "size": 1.05, "clips": ["look", "idle", "wave"]})
	life.call("ready_up")
	for k in 4:
		room.call("put", "lib_board", Vector3(3.9, 0.06 + 0.08 * k, 2.2), 1.2, 0.3 + 0.08 * (k % 2), room)
	room.call("put", "letter_crate", Vector3(-0.35, 0.0, 3.7), 0.8, 0.15, room)
	_hero = room.call("add_hero", Vector3(-1.7, 0.0, 3.6), 0.55, 1.15)
	_home_stage.call("add_doel", Vector3(0.75, 0.0, 3.9), 1.7, 2.6)


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(560, 330))
	_look(_home_stage, FAR, NEAR_BUILDER, 3.4)
	await _wait(1.2)
	await _tell("মিস্ত্রি", "s119_build", 5.0)
	_hush_teller()
	if _over:
		return
	_home_stage.call("act", _hero, "Celebrate", 1.6)
	await _say("s119_open", 5.4)
	if not _over:
		await _change(_home_stage, _valley_stage, Color("F6ECD0"))


## First the small bowl is seen by itself, then the eye goes back from the great basin; for the pots it goes on.
func _told(line: String) -> void:
	if line == "works_2":
		await _wait(5.4)
		if not _over:
			_look(_valley_stage, views["basin"], views["pots"], 3.4)
