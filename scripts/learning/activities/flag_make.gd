extends "res://scripts/learning/activities/medals.gd"
## কাঠের নিশান বানাই (level 1.15) - at the parting of three ways stand three bare posts. The child puts three planks
## together on the first (the others are nailed at once), hears a letter and sets the right wooden letter onto the
## board; a ya wants its two dots under it, from the child's own hand. So the three signs stand; they are painted next
## (wood_trace) and show the way to the cart after that.

const Garden = preload("res://scripts/learning/activities/garden_stage.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VIEW := [Vector3(0.0, 2.75, 18.2), Vector3(0.0, 1.38, 9.4), 46.0]
const POSTS_Z := 9.6
const UP := 1.80                       # the middle of a board
const PLANKS: Array[String] = ["flag_board_a", "flag_board_b", "flag_board_c"]
const LIE := [Vector3(-2.3, 0.32, 13.4), Vector3(0.0, 0.32, 13.8), Vector3(2.3, 0.32, 13.4)]

var _boards: Array[Node3D] = []
var _gesture: Control
var _building: bool = true
var _said_first: bool = false


func _ready() -> void:
	game_title = "কাঠের নিশান"
	many = 3
	choices = 3
	task_find = "শুনে হরফ বসাও"
	super._ready()


func _make_place() -> void:
	Garden.bare = Rect2(-5.4, 8.4, 10.8, 7.4)
	place = Garden.build(stage, false, true)
	Garden.bare = Rect2()
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	for k in 3:
		var x := -2.7 * (k - 1)        # (the first at the right, as one reads)
		place.call("put", "sign_pole", Vector3(x, 0.0, POSTS_Z - 0.18), 1.42, 0.0, place)
		var board := Node3D.new()
		board.position = Vector3(x, UP, POSTS_Z)
		place.add_child(board)
		_boards.append(board)
	place.call("put", "bamboo_stack", Vector3(-4.7, 0.0, 10.4), 0.8, 0.5, place)
	place.call("put", "paint_tray", Vector3(4.5, 0.0, 12.4), 1.0, -0.4, place)
	_hero = place.call("add_hero", Vector3(-3.75, 0.0, 12.0), 0.8, 1.30)
	_gesture = GestureLayer.new()
	_gesture.size = BASE_SIZE


func _build_header() -> void:
	super._build_header()
	_root.add_child(_gesture)


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(3.7, 0.0, 13.0), 2.0, 2.75)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1340, 690))
	_doel.set("bubble_offset", Vector2(-80, -250))


func _medal_size() -> float:
	return 1.0


## The wooden letters lie before the posts.
func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis.from_euler(Vector3(-0.62, 0.0, 0.0)), Vector3((0.5 * (n - 1) - i) * 2.0, 0.62, 13.0))


func _carry(node: Node3D, _i: int, _id: String) -> Node3D:
	return node


## First the planks; the letters after them.
func _next_round() -> void:
	if _round > 0 or not _building:
		super._next_round()
		return
	_retask("তক্তা জোড়া দাও")
	_doel.call("say", "fm_board", "", 3.2)
	_put_plank(0)


func _put_plank(k: int) -> void:
	if not is_inside_tree():
		return
	if k >= 3:
		_other_boards()
		return
	var plank := Node3D.new()
	plank.position = LIE[k]
	plank.rotation = Vector3(-1.1, 0.0, [0.12, -0.08, 0.10][k])
	place.add_child(plank)
	place.call("put", PLANKS[k], Vector3(0.0, [-0.4, 0.0, 0.4][k], 0.0), 1.15, 0.0, plank)
	var to := _boards[0].position
	_root.move_child(_gesture, -1)
	var goal := func() -> Rect2:
		var c: Vector2 = stage.call("project", to)
		return Rect2(c - Vector2(120, 110), Vector2(240, 220))
	var set_up := func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		var on := create_tween()
		on.tween_property(plank, "position", to + Vector3(0.0, [0.4, 0.0, -0.4][k] * 1.15, 0.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		on.parallel().tween_property(plank, "rotation", Vector3.ZERO, 0.3)
		on.tween_callback(func() -> void:
			plank.reparent(_boards[0])
			place.call("sparkle", to + Vector3(0.0, 0.0, 0.3), 12)
			_put_plank(k + 1))
	var follow := func(at: Vector2) -> void:
		_still = 0.0
		plank.position = stage.call("before", at, 6.4)
		plank.rotation.x = -0.4
	_gesture.call("start_drag", func() -> Vector2: return stage.call("project", plank.position), goal, set_up, follow)


## Two more boards jump onto their posts.
func _other_boards() -> void:
	stage.call("act", _hero, "Clap", 1.2)
	AudioManager.play_coin_sound()
	for n in [1, 2]:
		for k in 3:
			place.call("put", PLANKS[k], Vector3.ZERO, 1.15, 0.0, _boards[n])
		_boards[n].scale = Vector3.ONE * 0.05
		create_tween().tween_property(_boards[n], "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.2 * n)
	_building = false
	var on := create_tween()
	on.tween_interval(1.0)
	on.tween_callback(func() -> void:
		_retask(task_find)
		_doel.call("say", "fm_letter", "", 2.8)
		_next_round())


## What is still to be set lies there.
func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_retask(task_find)


## The wooden letter goes onto the board of this round.
func _good(i: int) -> void:
	var id := str(_marks[i]["id"])
	var node: Node3D = _marks[i]["node"]
	_marks[i]["busy"] = true
	var board := _boards[mini(_round - 1, 2)]
	var from := node.transform
	var to := Transform3D(Basis(), board.position + Vector3(0.05, 0.0, 0.10))
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		node.transform = from.interpolate_with(to, f)
		node.position += Vector3(0.0, 0.5 * sin(PI * f), 0.6 * sin(PI * f)), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		node.visible = false
		_carve(id, board))


## The letter in the board; a dotted one stands bare first.
func _carve(id: String, board: Node3D) -> void:
	var text := letter_text(id)
	var parts := Letters3D.parts(text)
	var face := Node3D.new()
	face.position = Vector3(0.05, 0.0, 0.085)
	board.add_child(face)
	place.call("put", "leaf_medal", Vector3(0.0, 0.0, -0.02), 0.84, 0.0, face).rotation.x = PI * 0.5
	var full := Letters3D.letter(text, Vector2(0.72, 0.66))
	full.position.z += 0.06
	face.add_child(full)
	place.call("sparkle", board.position + Vector3(0.0, 0.0, 0.4), 18)
	var dots: Array = parts["dots"]
	if dots.is_empty():
		_stands(board)
		return
	var bare := MeshInstance3D.new()
	bare.mesh = parts["body"]
	bare.material_override = Letters3D.look()
	bare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bare.transform = full.transform
	face.add_child(bare)
	full.visible = false
	_doel.call("say", "fm_dots", "", 3.2)
	_retask("নুকতা বসাও")
	var spots: Array[Vector3] = []
	for dot: Array in dots:
		spots.append(place.to_local(face.to_global(full.transform * (dot[0] as Vector3))) + Vector3(0.0, 0.0, 0.06))
	_put_dot(0, spots, [], func() -> void:
		full.visible = true
		bare.visible = false
		ListenManager.play_letter_sound(id)
		_stands(board))


func _put_dot(k: int, spots: Array[Vector3], gems: Array, then: Callable) -> void:
	if not is_inside_tree():
		return
	if k >= spots.size():
		for gem: Node3D in gems:
			gem.queue_free()
		then.call()
		return
	var gem := place.call("put", "dot_gem", Vector3(1.6 - 1.0 * k, 0.55, 13.9), 1.9, 0.0, place) as Node3D
	gems.append(gem)
	_root.move_child(_gesture, -1)
	var goal := func() -> Rect2:
		var c: Vector2 = stage.call("project", spots[k])
		return Rect2(c - Vector2(80, 80), Vector2(160, 160))
	var set_down := func() -> void:
		AudioManager.play_coin_sound()
		var on := create_tween()
		on.tween_property(gem, "position", spots[k], 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		on.parallel().tween_property(gem, "scale", Vector3.ONE * 0.5, 0.3)
		on.tween_interval(0.15)
		on.tween_callback(_put_dot.bind(k + 1, spots, gems, then))
	var follow := func(at: Vector2) -> void:
		_still = 0.0
		gem.position = stage.call("before", at, 6.4)
	_gesture.call("start_drag", func() -> Vector2: return stage.call("project", gem.position), goal, set_down, follow)


func _stands(board: Node3D) -> void:
	stage.call("act", _hero, "Celebrate", 1.4)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	var beat := create_tween()
	beat.tween_property(board, "scale", Vector3.ONE * 1.10, 0.15)
	beat.tween_property(board, "scale", Vector3.ONE, 0.25)
	beat.tween_interval(1.0)
	beat.tween_callback(_round_done)


func _teaches_itself() -> bool:
	return true


func _draw_hand(ci: Control, t: float) -> void:
	if _building or _round != 1 or _round_locked or _still < 3.4:
		return
	for one in _marks:
		var button: Button = one["button"]
		HandArt.draw_ripple(ci, button.position + button.size * 0.5, fmod(t * 0.9, 1.0), 1.3)
