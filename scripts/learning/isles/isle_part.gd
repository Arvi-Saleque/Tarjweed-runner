extends "res://scripts/learning/stages/scene.gd"
## IslePart - Hakim Chacha gives the first part of the great bridge (3.4): a golden wheel with a turquoise stone. The blue book opens and the part sets itself into the
## first of eight places. It is won once; who plays the level again sees the book as it is.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
const HAKIM := "হাকিম চাচা"

## Told by the level: the island the part is from.
var island: int = 1
var stage: Control
var place: Node3D
var _wheel: Node3D


func _build() -> void:
	stage = _stage()
	TownArea.next_decks = 6
	place = TownArea.new()
	place.setup(stage, "coral")
	stage.call("look", Vector3(15.9, 3.1, 5.0), Vector3(13.3, 1.1, -1.4), 38.0)
	place.hero.position = Vector3(12.5, 0.0, -1.0)
	place.hero.rotation.y = 0.9
	place.doel.position = Vector3(11.3, 0.0, -0.3)
	_wheel = place.put("isle_gear", Vector3(13.6, 0.95, -0.7), 0.62, -0.5)
	_wheel.visible = false


func _play() -> void:
	_doel.set("show_bird", false)
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == "hakim":
			who["pos"] = Vector3(14.6, 0.0, -1.3)
			who["home"] = who["pos"]
			who["yaw"] = -0.75
	await _wait(0.7)
	place.act("hakim", "give")
	_wheel.visible = true
	place.add_glow(Vector3(13.6, 1.35, -0.9), Vector2(2.6, 2.6), Color("FFD97A"), false, null, 0.8)
	place.sparkle(Vector3(13.6, 1.4, -0.7), 18)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var full := _wheel.scale
	_wheel.scale = full * 0.05
	create_tween().tween_property(_wheel, "scale", full, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	stage.call("act", place.hero, "Celebrate", 1.8)
	await _tell(HAKIM, "c4_part", 5.2)
	_hush_teller()
	if _over or not is_inside_tree():
		return
	var fresh := Plan.win_part(island)     # (saved before it is shown: whoever leaves now has it)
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
	await _caption("দোয়েল", "c4_first", 3.6)
	await _wait(0.4)
	_end(finished)
