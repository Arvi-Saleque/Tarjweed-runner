extends "res://scripts/learning/stages/scene.gd"
## ShedPlay - in the shed of Hakim Chacha (3.2) things want to be touched: the gears turn, the handle lifts, the little water wheel runs. Nothing is asked. One is
## in the shed itself: outside lie the jetty one has mended, the boat and the sea.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const VIEW := [Vector3(-0.9, 2.7, -6.6), Vector3(-2.5, 1.35, -0.6), 52.0]
const THINGS := {"gears": Vector3(-3.35, 1.5, -2.2), "handle": Vector3(-1.75, 1.75, -1.7), "wheel": Vector3(-0.2, 1.45, -2.2)}

var stage: Control
var place: Node3D
var _gears: Array = []
var _handle: Node3D
var _weight: Node3D
var _wheel: Node3D
var _done := {}


func _build() -> void:
	stage = _stage()
	place = TownArea.new()
	place.setup(stage, "coral")
	stage.call("look", VIEW[0], VIEW[1], VIEW[2])
	TownArea.CoralIsle.indoors(place)
	place.hero.position = Vector3(-4.6, 0.1, -3.4)
	place.hero.rotation.y = 1.0
	place.doel.position = Vector3(-5.35, 1.12, -2.3)
	place.put("low_table", Vector3(-3.35, 0.1, -2.2), 1.35)
	place.put("low_table", Vector3(-0.2, 0.1, -2.2), 1.35)
	for one: Array in [[-0.32, 0.0, 0.52, 1.0], [0.30, 0.18, 0.40, -1.3]]:
		var cog := place.put("town_gear", THINGS["gears"] + Vector3(one[0], one[1], 0.0), one[2], 0.0) as Node3D
		_gears.append([cog, one[3]])
	_handle = place.put("town_pulley", Vector3(-1.75, 2.75, -1.7), 0.42) as Node3D
	_weight = place.put("jute_bag", Vector3(-1.75, 0.55, -1.7), 0.6) as Node3D
	place.put("town_pier", THINGS["wheel"] + Vector3(0.0, -0.66, 0.0), 0.22)
	_wheel = place.put("town_wheel", THINGS["wheel"], 0.21) as Node3D
	place.put("magnifier", Vector3(-3.9, 0.86, -1.8), 0.4, 0.6)
	place.put("town_scrolls", Vector3(-4.9, 0.1, -5.6), 0.8, 0.6)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	for who: Dictionary in place.life.get("list"):
		if who["kind"] == "hakim":
			who["pos"] = Vector3(0.55, 0.1, -3.4)
			who["home"] = who["pos"]
			who["yaw"] = deg_to_rad(-120.0)
	await _tell("হাকিম চাচা", "c2_touch", 3.6)
	_hush_teller()
	while _done.size() < THINGS.size() and not _over and is_inside_tree():
		_can_touch = true
		_touch.mouse_filter = Control.MOUSE_FILTER_STOP
		var at: Vector2 = await _touched
		var best := ""
		var near := 190.0
		for id: String in THINGS:
			var far := _on_board(stage, THINGS[id]).distance_to(at)
			if far < near:
				near = far
				best = id
		if not best.is_empty():
			_work(best)
	_can_touch = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	await _wait(1.6)
	await _say("c2_fun", 2.8)
	_end(finished)


## (For the bot of the tests: what it should touch now.)
func touch_here() -> Vector2:
	for id: String in THINGS:
		if not _done.has(id):
			return _on_board(stage, THINGS[id])
	return Vector2(800, 450)


func _work(id: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	place.sparkle(THINGS[id], 10)
	stage.call("act", place.hero, "Celebrate", 1.2)
	place.act("hakim", "wave")
	if not _done.has(id):
		match id:
			"gears":
				for one: Array in _gears:
					stage.call("spin", one[0], Vector3.BACK, one[1])
			"wheel":
				stage.call("spin", _wheel, Vector3.BACK, 1.4)
	if id == "handle":
		var up := _weight.create_tween()
		up.tween_property(_weight, "position:y", 1.35, 0.9).set_trans(Tween.TRANS_SINE)
		up.tween_property(_weight, "position:y", 0.55, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_done[id] = true


func _draw_touch(ci: Control, t: float) -> void:
	if not _can_touch:
		return
	for id: String in THINGS:
		if not _done.has(id):
			_draw_call(ci, _on_board(stage, THINGS[id]), t, 44.0)
			return
