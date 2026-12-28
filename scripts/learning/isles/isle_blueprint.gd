extends "res://scripts/learning/stages/scene.gd"
## IsleBlueprint - what lay in the old box (3.2): a plan. It goes into the blue book, and the book shows the eight islands and eight empty places. Hakim Chacha
## tells what the storm did. All of it is made up.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")
const HAKIM := "হাকিম চাচা"
var stage: Control
var place: Node3D
var _plan: Node3D


func _build() -> void:
	stage = _stage()
	place = TownArea.new()
	place.setup(stage, "coral")
	stage.call("look", Vector3(-0.5, 2.7, -6.6), Vector3(-2.5, 1.35, -1.4), 50.0)
	TownArea.CoralIsle.indoors(place)
	place.hero.position = Vector3(-3.5, 0.1, -2.5)
	place.hero.rotation.y = 1.2
	place.doel.position = Vector3(-5.35, 1.12, -2.3)
	place.put("low_table", Vector3(-1.9, 0.1, -2.5), 1.7)
	place.put("town_box_open", Vector3(-2.35, 1.42, -2.45), 0.62, PI)
	place.put("town_open_book", Vector3(-1.3, 1.02, -2.5), 0.34, PI)
	_plan = place.put("town_oldmap", Vector3(-2.35, 1.5, -2.4), 0.22, PI)
	_plan.visible = false


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 930))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == "hakim":
			who["pos"] = Vector3(-0.35, 0.1, -3.1)
			who["home"] = who["pos"]
			who["yaw"] = deg_to_rad(-100.0)
	await _wait(0.5)
	_plan.visible = true
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	place.sparkle(Vector3(-2.35, 1.9, -2.4), 14)
	var up := create_tween()
	up.tween_property(_plan, "position", Vector3(-2.0, 2.1, -2.9), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.parallel().tween_property(_plan, "scale", Vector3.ONE * 0.42, 0.9)
	await _say("c2_plan", 3.6)
	var into := create_tween()
	into.tween_property(_plan, "position", Vector3(-1.3, 1.5, -2.6), 0.6)
	into.parallel().tween_property(_plan, "scale", Vector3.ONE * 0.05, 0.6)
	await _wait(0.7)
	if _over or not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var book := IsleBook.new()
	book.bare = true
	add_child(book)
	move_child(book, _root.get_index())
	_root.move_to_front()
	_veil.move_to_front()
	_doel.call("set_home", Vector2(250, 800))
	_doel.set("bubble_offset", Vector2(-190, -150))
	for line: Array in [["c2_once", 5.0], ["c2_storm", 4.4], ["c2_parts", 5.0]]:
		await _caption(HAKIM, line[0], line[1])
	_hush_teller()
	await _caption("দোয়েল", "c2_go", 3.8)
	await _wait(0.4)
	_end(finished)
