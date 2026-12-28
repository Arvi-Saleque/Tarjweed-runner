extends "res://scripts/learning/town/book_scene.gd"
## তিন ভাইয়ের বাক্স (2.2) - three boxes stand on the landing, a brother lives in each. A touch opens them one by one; they look alike but
## for their dots. Then the wind mixes all their faces.

const BOXES := [Vector3(1.9, 0.0, 0.6), Vector3(0.0, 0.0, 0.4), Vector3(-1.9, 0.0, 0.6)]

var _nodes: Array[Node3D] = []
var _signs: Array[Control] = []
var _next_box := 0


func _build() -> void:
	stage = _stage()
	place = TownArea.new()
	place.hide_things = ["town_box"]
	place.setup(stage, "port")
	place.hero.position = Vector3(-4.2, 0.0, 1.9)
	place.hero.rotation.y = 0.9
	place.doel.position = Vector3(3.9, 0.0, 2.0)
	place.doel.rotation.y = PI
	for i in 3:
		_nodes.append(place.put("town_box", BOXES[i], 1.75, [-0.18, 0.0, 0.18][i], stage.world))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 300))
	_doel.set("bubble_offset", Vector2(-205, -190))
	_doel.set("avoid_source", func() -> Array[Rect2]:
		var out: Array[Rect2] = []
		for one in _signs:
			out.append(Rect2(one.position, one.size))
		return out)
	_look(stage, [Vector3(0.6, 4.4, 14.0), Vector3(0.0, 1.8, 0.0), 38.0], [Vector3(0.0, 3.4, 9.6), Vector3(0.0, 1.35, 0.4), 38.0], 3.0)
	await _say("box_1", 4.0)
	for i in 3:
		if _over:
			return
		_next_box = i
		_calls = true
		if i == 0:
			_doel.call("say", "box_2", "", 2.6)
		await _wait_for_touch()
		_calls = false
		_open(i)
		await _wait(1.7)
	await _say("box_3", 4.6)
	for one: Array in [["box_ask_1", 0], ["box_ask_3", 2]]:   # (whom do the dots belong to? A wrong box only shakes its sign)
		_wanted = one[1]
		_doel.call("say", one[0], "", 3.0)
		while _wanted >= 0 and not _over:
			await _wait_for_touch()
		if _over:
			return
		place.call("cheer", "Celebrate", 1.2)
		await _wait(1.6)
	# Away with the wind: all their faces fly about.
	for one in _signs:
		var fly := create_tween()
		fly.tween_property(one, "position", one.position + Vector2(randf_range(-500, 500), -700), 1.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		fly.parallel().tween_property(one, "rotation", randf_range(-3, 3), 1.4)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	stage.call("act", place.hero, "Think", 2.0)
	await _say("box_4", 4.0)
	_end(finished)


var _calls := false
var _wanted := -1


## The test's bot asks for this.
func right_move() -> Array:
	if not _can_touch:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _on_board(stage, BOXES[_next_box if _wanted < 0 else _wanted] + Vector3(0.0, 0.7, 0.4)), Vector2.ZERO]


var board: Control:
	get: return _root


func _try_touch(at: Vector2) -> void:
	if _wanted < 0:
		super(at)
		return
	for i in 3:
		if absf(_on_board(stage, BOXES[i]).x - at.x) > 130.0:
			continue
		ListenManager.play_letter_sound(str(letters[i]))
		var sign_ := _signs[i]
		if i != _wanted:
			var shake := create_tween()
			for a: float in [0.12, -0.10, 0.0]:
				shake.tween_property(sign_, "rotation", a, 0.09)
			_doel.call("say", "sh_look_dots", "", 2.4)
			return
		_wanted = -1
		sign_.call("hop")
		AudioManager.play_coin_sound()
		_touched.emit(at)


func _open(i: int) -> void:
	var old := _nodes[i]
	_nodes[i] = place.put("town_box_open", old.position, 1.75, old.rotation.y, stage.world)
	old.queue_free()
	place.sparkle(old.position + Vector3(0.0, 1.2, 0.2), 18)
	place.add_glow(old.position + Vector3(0.0, 1.15, 0.1), Vector2(2.6, 2.6), Color("FFC65A"), false, stage.world, 0.8)
	place.call("cheer", "Celebrate", 0.9)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var tile: Control = ShapeGame.Tile.new().setup(ShapeGame.CHIP, Vector2(210, 210))
	tile.set("still", true)
	tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.position = _on_board(stage, old.position + Vector3(0.0, 2.5, 0.0)) - Vector2(105, 105)
	_root.add_child(tile)
	_root.move_child(tile, 1)
	var letter := str(letters[i])
	var face := write(str(ListenManager.get_letter(letter).get("letter", "")), Vector2.ZERO, Vector2(118, 104))
	face.reparent(tile, false)
	face.position += Vector2(105, 105)
	# The letter comes up out of its box.
	var there := tile.position
	tile.pivot_offset = Vector2(105, 105)
	tile.position = _on_board(stage, old.position + Vector3(0.0, 1.0, 0.0)) - Vector2(105, 105)
	tile.scale = Vector2.ONE * 0.2
	var rise := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	rise.tween_property(tile, "position", there, 0.8)
	rise.tween_property(tile, "scale", Vector2.ONE, 0.8)
	_signs.append(tile)
	ListenManager.play_letter_sound(letter)


func _draw_touch(ci: Control, t: float) -> void:
	if _calls:
		_draw_call(ci, _on_board(stage, BOXES[_next_box] + Vector3(0.0, 0.7, 0.4)), t, 52.0)
