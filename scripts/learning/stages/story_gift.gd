extends "res://scripts/learning/stages/story_who.gd"
## StoryGift - the queen of Saba sends a gift, and the answer (level 1.15): Surah an-Naml, ayat 35-36. It begins at the
## parting of the village's ways, where a cart with a present stands and knows no sign. Then closed boxes in the
## quiet hall and the wide way over the land; no caravan of people, no number and no kind of gift is claimed.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const Hall = preload("res://scripts/learning/stage/quiet_hall.gd")
const OxCart = preload("res://scripts/learning/stage/ox_cart.gd")
const GAVE := [["ask115_1", [-1, "আল্লাহ", true, "name_allah_gave"], [-1, "সাবার রানি", false, "name_queen_gave"]]]
const FAR := [Vector3(4.4, 3.0, 19.4), Vector3(0.0, 1.2, 11.0), 42.0]
const NEAR_CART := [Vector3(2.6, 2.3, 18.2), Vector3(0.5, 1.15, 12.6), 40.0]
const BOX := [Vector3(1.9, 2.3, 17.4), Vector3(-0.05, 1.45, 14.4), 38.0]

var _my: Control
var _place: Node3D
var _cart: Node3D
var _hero: Node3D
var _hall_stage: Control


func _build() -> void:
	questions = GAVE
	line_no = "ask115_no"
	views = LAND.merged({"road": [Vector3(-1.4, 3.2, 12.0), Vector3(0.6, 2.4, -10.0), 42.0]})
	tale = [[], ["gift_1", 8.0], ["gift_2", 7.6, "road", "sky"], ["gift_learn", 5.0, "sky", "water", "দোয়েল"]]
	super._build()


func _first_place() -> void:
	_hall_stage = _stage()
	Hall.build(_hall_stage, "gifts")
	_my = _stage()
	Garden.bare = Rect2(-5.4, 8.6, 10.8, 7.0)
	_place = Garden.build(_my, false, true)
	Garden.bare = Rect2()
	_cart = OxCart.build(_place, 0.80)
	_cart.call("stand", Vector3(0.0, 0.0, 14.4), Vector3.FORWARD)
	_place.get("life").add("boatman", Vector3(1.5, 0.0, 13.6), "stay", {"size": 1.10, "yaw": 0.5, "clips": ["talk", "look"]})
	_hero = _place.call("add_hero", Vector3(3.7, 0.0, 13.0), 0.5, 1.15)
	_my.call("add_doel", Vector3(2.75, 0.0, 13.9), 1.8, 0.6)
	_place.get("life").call("ready_up")


## A wide trodden way over the land.
func _land(stage: Control) -> void:
	super._land(stage)
	for k in 9:
		stage.call("add_patch", Vector3(-1.0 + 1.4 * sin(k * 0.7), 0.0, 5.0 - 5.0 * k), Vector2(3.0, 7.4))


func _lead_in() -> void:
	for one: Control in [_valley_stage, _hall_stage]:
		one.visible = false
		one.call("freeze", true)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1080, 480))
	_look(_my, FAR, NEAR_CART, 3.4)
	await _wait(1.4)
	await _tell("মিস্ত্রি", "cart_lost", 5.6)
	_hush_teller()
	if _over:
		return
	_look(_my, NEAR_CART, BOX, 1.8)
	_my.call("act", _hero, "Point", 1.6)
	await _say("s115_open", 5.4)
	if _over:
		return
	await _change(_my, _hall_stage, Color("F6ECD0"))
	_look(_hall_stage, [Vector3(-1.2, 1.5, 5.4), Vector3(-0.4, 0.55, 1.4), 38.0], [Vector3(0.6, 2.3, 8.4), Vector3(0.1, 0.95, 0.4), 42.0], 8.0)
	await _tell("ইমাম", "gift_1", 7.4)
	if not _over:
		_hush_teller()
		await _change(_hall_stage, _valley_stage, Color("F6ECD0"))


func _play() -> void:
	var told := tale
	tale = [[]] + tale.slice(2)   # (the first line is told in the hall)
	await super._play()
	tale = told
