extends "res://scripts/learning/isles/mk_pick.gd"
## ফলের ঝুড়ি (3.6) - three baskets with a murakkab on each. Doel names the letters; into the right basket the fruit falls.

const BASKET := preload("res://assets/premium/ui/play/T_IsleBasket.webp")


## An orange or a mango.
class Fruit extends Control:
	var hue := Color("FF9A2E")
	func _draw() -> void:
		draw_circle(Vector2(24, 26), 23.0, hue.darkened(0.12), true, -1.0, true)
		draw_circle(Vector2(23, 24), 20.0, hue, true, -1.0, true)
		draw_circle(Vector2(16, 17), 6.0, Color(1, 1, 1, 0.45), true, -1.0, true)
		draw_colored_polygon(PackedVector2Array([Vector2(24, 5), Vector2(40, -3), Vector2(33, 9)]), Color("4C9A3F"))


func _ready() -> void:
	game_title = "ফলের ঝুড়ি"
	first_line = "mk_baskets"
	task_text = "শুনে ঝুড়িটা বাছো"
	if at.is_empty():
		at = "deck"
	spots.assign([Vector2(MID + 330, 660), Vector2(MID, 660), Vector2(MID - 330, 660)])
	super._ready()
	var again := items.duplicate()
	again.reverse()
	items = items + again
	rounds_total = items.size()


func _thing(id: String, where: Vector2) -> Tile:
	var tile := Tile.new().setup(BASKET, Vector2(330, 265))
	tile.put(where)
	tile.item = id
	var face := word(id, Vector2(165, 176), Vector2(150, 84), 110.0, tile)
	face.name = "Word"
	board.add_child(tile)
	return tile


func _taken(id: String, tile: Tile) -> void:
	for i in 2:
		(tile.get_node("Word") as Control).call("paint", i, MkWord.SHINE)
	for k in 5:
		var one := Fruit.new()
		one.hue = [Color("FF9A2E"), Color("FFC23A"), Color("FF7F2A")][k % 3]
		one.size = Vector2(48, 48)
		one.mouse_filter = Control.MOUSE_FILTER_IGNORE
		one.position = Vector2(60.0 + 46.0 * k, -330.0)
		one.show_behind_parent = true
		tile.add_child(one)
		var fall := one.create_tween()
		fall.tween_interval(0.12 * k)
		fall.tween_property(one, "position:y", 52.0 - 10.0 * (k % 2), 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		fall.tween_callback(AudioManager.play_ui_sound.bind(AudioManager.ui_release))
	await hear(id)
	await wait(1.0)
