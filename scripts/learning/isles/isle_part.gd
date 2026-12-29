extends "res://scripts/learning/stages/scene.gd"
## IslePart - a part of the great bridge at the end of an island: given (Hakim Chacha a golden wheel in 3.4, Rayhan a golden pulley in 3.8) or found. The blue book opens and
## the part sets itself into its place among eight. It is won once; who plays the level again sees the book as it is.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
## Island -> who gives what, where, and what is said (the giver, then Doel).
const GIFTS := {
	1: {"who": "hakim", "name": "হাকিম চাচা", "model": "isle_gear", "size": 0.62, "at": Vector3(13.6, 0.95, -0.7), "giver": [Vector3(14.6, 0.0, -1.3), -0.75], "hero": [Vector3(12.5, 0.0, -1.0), 0.9], "doel": Vector3(11.3, 0.0, -0.3),
		"view": [Vector3(15.9, 3.1, 5.0), Vector3(13.3, 1.1, -1.4), 38.0], "says": "c4_part", "doel_says": "c4_first", "decks": 6},
	2: {"who": "rayhan", "name": "রায়হান", "model": "isle_pulley", "size": 0.66, "at": Vector3(14.0, 3.35, -3.9), "giver": [Vector3(15.0, 2.45, -4.3), -0.75], "hero": [Vector3(13.0, 2.5, -4.2), 0.9], "doel": Vector3(11.9, 2.5, -3.6),
		"view": [Vector3(15.6, 5.4, 2.4), Vector3(13.9, 3.5, -4.4), 38.0], "says": "c8_thanks", "doel_says": "c8_together", "state": {"cable": 1, "bridge": 1}},
	3: {"who": "", "model": "isle_wheel3", "size": 0.62, "at": Vector3(-6.0, 1.05, 7.4), "giver": [], "hero": [Vector3(-7.2, 0.0, 7.2), 0.75], "doel": Vector3(-8.3, 0.0, 8.0),
		"view": [Vector3(-4.6, 2.9, 12.6), Vector3(-5.6, 1.3, 6.6), 40.0], "says": "c12_part", "doel_says": "c12_third", "state": {"bed": 1, "wheel": 1, "spokes": 1, "water": 1}},
	4: {"who": "", "area": "clock", "model": "isle_gear4", "size": 0.60, "at": Vector3(41.6, 1.35, -0.6), "giver": [], "hero": [Vector3(40.2, 0.0, 0.0), 0.8], "doel": Vector3(39.0, 0.0, 0.8), "opens": true,
		"view": [Vector3(39.8, 2.9, 5.2), Vector3(41.2, 1.5, -1.2), 42.0], "says": "c16_part", "doel_says": "c16_four", "state": {"dusk": 1}},
	5: {"who": "", "area": "mill", "model": "isle_wing", "size": 0.62, "at": Vector3(0.9, 1.25, 1.7), "giver": [], "hero": [Vector3(-0.5, 0.0, 1.5), 0.7], "doel": Vector3(-1.8, 0.0, 2.2),
		"view": [Vector3(0.6, 2.7, 6.6), Vector3(0.6, 1.5, 0.6), 42.0], "says": "c20_part", "doel_says": "c20_five"},
	6: {"who": "", "area": "lantern", "model": "isle_prism", "size": 0.60, "at": Vector3(1.4, 1.25, 1.5), "giver": [], "hero": [Vector3(-0.1, 0.0, 1.4), 0.7], "doel": Vector3(-1.4, 0.0, 2.1),
		"view": [Vector3(0.8, 2.8, 6.4), Vector3(0.7, 1.5, 0.2), 42.0], "says": "c24_part", "doel_says": "c24_six"},
	7: {"who": "", "model": "isle_rudder", "size": 0.56, "at": Vector3(15.6, 14.0, -12.1), "giver": [], "hero": [Vector3(14.2, 13.3, -12.5), 0.6], "doel": Vector3(13.2, 13.3, -11.8),
		"view": [Vector3(15.2, 15.3, -8.9), Vector3(14.8, 14.7, -13.4), 52.0], "says": "c28_part", "doel_says": "c28_seven", "state": {"path": 1, "lift": 1, "car": 1, "compass": 1, "hour": 1.0}},
	8: {"who": "", "model": "", "size": 0.62, "at": Vector3(-7.7, 1.45, 3.0), "giver": [], "hero": [Vector3(-9.2, 0.0, 2.6), 0.8], "doel": Vector3(-10.4, 0.0, 3.6),
		"view": [Vector3(-6.4, 2.9, 8.6), Vector3(-8.4, 1.5, 2.2), 42.0], "says": "c30_place", "doel_says": "c30_eight", "state": {"memories_all": 1, "key": 0, "steps": 0, "alive": 0}},
}

## Told by the level: the island the part is from.
var island: int = 1
var stage: Control
var place: Node3D
var _wheel: Node3D


func _build() -> void:
	var gift: Dictionary = GIFTS[island]
	stage = _stage()
	TownArea.next_decks = int(gift.get("decks", -1))
	TownArea.next_state = (gift.get("state", {}) as Dictionary).duplicate()
	place = TownArea.new()
	place.setup(stage, str(gift.get("area", Plan.AREAS[island - 1]["id"])))
	stage.call("look", gift["view"][0], gift["view"][1], gift["view"][2])
	place.hero.position = gift["hero"][0]
	place.hero.rotation.y = gift["hero"][1]
	place.doel.position = gift["doel"]
	if not str(gift["who"]).is_empty() and not (place.life.get("list") as Array).any(func(one: Dictionary) -> bool: return one["kind"] == gift["who"]):
		preload("res://scripts/learning/stage/stage_life.gd").add(place.life, [gift["who"], gift["giver"][0], "stay", {"face": rad_to_deg(gift["giver"][1]), "size": 1.42, "clips": ["look", "wave"]}, true])
	_wheel = place.put(gift["model"], gift["at"], gift["size"], -0.5 if island == 1 else 0.3) if island < 8 else TownArea.InventIsle.key(place, gift["at"], gift["size"])
	_wheel.visible = false


func _play() -> void:
	var gift: Dictionary = GIFTS[island]
	var fresh := Plan.win_part(island)     # (saved before anything is shown: whoever leaves now, or goes on with →, has it)
	_doel.set("show_bird", false)
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == gift["who"] and not str(gift["who"]).is_empty():
			who["pos"] = gift["giver"][0]
			who["home"] = who["pos"]
			who["yaw"] = gift["giver"][1]
	await _wait(0.7)
	if gift.get("opens", false):           # (the door of the small compartment goes open first)
		create_tween().tween_property(place.own["door"], "rotation:y", -1.9, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_ui_sound(AudioManager.ui_open)
		await _wait(0.9)
	if not str(gift["who"]).is_empty():
		place.act(gift["who"], "give" if gift["who"] == "hakim" else "wave")      # (the children have no clip for giving)
	_wheel.visible = true
	place.add_glow(gift["at"] + Vector3(0.0, 0.4, -0.2), Vector2(2.6, 2.6), Color("FFD97A"), false, null, 0.8)
	place.sparkle(gift["at"] + Vector3(0.0, 0.45, 0.0), 18)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var full := _wheel.scale
	_wheel.scale = full * 0.05
	create_tween().tween_property(_wheel, "scale", full, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	stage.call("act", place.hero, "Celebrate", 1.8)
	if str(gift["who"]).is_empty():        # (found, not given: Doel tells)
		_doel.call("set_home", Vector2(800, 330))
		_doel.set("bubble_offset", Vector2(-210, -190))
		await _say(gift["says"], 3.6)
	else:
		await _tell(gift["name"], gift["says"], 5.2)
		_hush_teller()
	if _over or not is_inside_tree():
		return
	_wheel.visible = false
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var book := IsleBook.new()
	book.bare = true
	book.hide_part = island if fresh else 0
	add_child(book)
	move_child(book, _root.get_index())
	_root.move_to_front()
	_veil.move_to_front()
	await _wait(1.0)
	if fresh and is_instance_valid(book) and not _over:
		book.land_part(island)
	await _wait(2.6 if fresh else 1.0)
	_doel.call("set_home", Vector2(250, 800))
	_doel.set("bubble_offset", Vector2(-190, -150))
	await _caption("দোয়েল", gift["doel_says"], 3.6)
	await _wait(0.4)
	_end(finished)
