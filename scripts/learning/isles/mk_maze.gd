extends "res://scripts/learning/isles/mk_pick.gd"
## পানির গোলকধাঁধা (3.12) - the blue book shows the whole valley, small as a toy. Every right murakkab frees one gate in it; a touch on the gate lets the water run on: to the flume, the
## wheel, the channel, the garden. Only in the book: outside everything is still dry.

const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
## Where the gate of each step is (in the valley) and how far the water runs after it.
const GATES := [[Vector3(8.6, 6.4, -8.8), 1.0], [Vector3(-6.4, 5.4, -2.4), 2.05], [Vector3(-3.4, 0.4, 1.6), 3.0], [Vector3(-1.0, 0.4, 5.0), 4.0]]
var _gate := false
var _marks: Control
var eye_own := true


func _ready() -> void:
	game_title = "পানির গোলকধাঁধা"
	first_line = "mk_maze"
	task_text = "শুনে ঠিকটা ছোঁও"
	eye = [Vector3(-0.6, 16.0, 24.4), Vector3(-0.6, 4.6, -2.4), 57.0]
	hero_at = Vector3(0.0, -60.0, 0.0)       # (nobody stands in a book)
	doel_at = Vector3(0.0, -60.0, 0.0)
	spots.assign([Vector2(MID + 330, 776), Vector2(MID, 776), Vector2(MID - 330, 776)])
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"bed": 1, "wheel": 1, "spokes": 1, "water": 0}
	super._build_scene()


func _build_board() -> void:
	var page := Control.new()                 # the rim of the open book round the picture
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.draw.connect(func() -> void:
		var paper := Color("FFF6DC")
		for one: Rect2 in [Rect2(-400, -400, 2400, 614), Rect2(-400, 866, 2400, 400), Rect2(-400, 180, 520, 1000), Rect2(1480, 180, 920, 1000)]:
			page.draw_rect(one, Color("8A5E38"))                 # (the table under it)
		for y: float in [40.0, 130.0, 884.0]:
			page.draw_line(Vector2(-400, y), Vector2(2000, y), Color("77502F"), 5.0)
		for grown: Array in [[84.0, Color("1F6F72")], [68.0, Color("E8A92B")], [60.0, Color("FFF3D2")]]:      # its cover, a golden line, the page
			page.draw_rect(Rect2(120, 214, 1360, 652).grow(float(grown[0]) * 0.5), grown[1], false, 0.0 + float(grown[0]))
		for c: Vector2 in [Vector2(92, 192), Vector2(1508, 192), Vector2(92, 880), Vector2(1508, 880)]:
			page.draw_circle(c, 11.0, Color("2FA79B"), true, -1.0, true)
			page.draw_circle(c, 5.0, Color("FFE08A"), true, -1.0, true)
		for grown: Array in [[16.0, paper], [4.0, Color("E8A92B")]]:
			page.draw_rect(Rect2(120, 214, 1360, 652).grow(float(grown[0]) * 0.5), grown[1], false, grown[0]))
	board.add_child(page)
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_gate)
	board.add_child(_marks)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks:
		_marks.queue_redraw()


func _gate_at() -> Vector2:
	return stage.camera.unproject_position(GATES[_round - 1][0])


func _draw_gate() -> void:
	if not _gate:
		return
	var c := _gate_at()
	var r := 58.0 + 6.0 * sin(_clock * 5.0)
	_marks.draw_circle(c, r, Color(1.0, 0.98, 0.88, 0.94), true, -1.0, true)
	_marks.draw_arc(c, r, 0.0, TAU, 40, Color("E8A92B"), 8.0, true)
	_marks.draw_circle(c + Vector2(0, 10), 18.0, Color("3FA9DC"), true, -1.0, true)      # a drop
	_marks.draw_colored_polygon(PackedVector2Array([c + Vector2(-16, 3), c + Vector2(0, -28), c + Vector2(16, 3)]), Color("3FA9DC"))


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	task("ফোঁটাটা ছুঁয়ে পানি ছাড়ো")
	_gate = true
	if _round == 1:
		_doel.call("say", "mk_maze_gate", "", 2.8)
	while _gate and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var run := create_tween()
	run.tween_method(func(f: float) -> void: FallsIsle.water(place, f), float(place.own["water"]), float(GATES[_round - 1][1]), 1.8)
	await run.finished
	joy(_gate_at() if _round <= GATES.size() else Vector2(MID, 500))
	await wait(0.8)
	if _round == rounds_total and is_inside_tree():
		await say("mk_maze_done", 3.0)


func _input(event: InputEvent) -> void:
	if _gate and event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
		if at_.distance_to(_gate_at()) < 100.0:
			_gate = false


func right_move() -> Array:
	if _gate:
		return ["tap", _gate_at(), Vector2.ZERO]
	return super.right_move()
