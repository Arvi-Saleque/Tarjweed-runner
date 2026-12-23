extends "res://scripts/learning/activities/stage_activity.gd"
## দোয়েলকে বাড়ি পৌঁছে দাও (guide Doel home) - a real little hedge maze in
## a garden, seen from above. Doel starts at the bottom; at the top of the
## maze stand garden gates, each with a letter. A letter plays; the child
## walks Doel through the maze to the right gate: swipe on the board, use
## the big arrow buttons, or tap the square next to Doel. (Tapping a gate's
## letter is the easy way: Doel finds the path by herself.)
## The right gate opens and Doel goes on to the next garden; at the end she
## reaches her nest. A wrong gate stays shut and Doel hops back a square
## (nothing is lost). Walking into a hedge is only a bump, never a mistake.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const COLS := 7
const ROWS := 5           # the top row holds only the gates
const CELL := 1.7
const Z0 := 4.2
const DIRS: Array[Vector2i] = [Vector2i(0, 1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]

var _bird: Node3D
var _home: Node3D
var _maze_root: Node3D
var _open: Dictionary = {}          # "x,y|x,y" -> true (an opening between two squares)
var _gates: Array[Vector2i] = []
var _cell: Vector2i = Vector2i(3, 0)
var _walking: bool = false
var _queue: Array[Vector2i] = []
var _pad: Array[Button] = []
var _press_at: Vector2 = Vector2.ZERO
var _pressing: bool = false
var _bumps: int = 0


class Arrow extends Control:
	var dir: Vector2i = Vector2i.ZERO
	func _draw() -> void:
		var c := size * 0.5
		var d := Vector2(dir.x, -dir.y)
		var side := Vector2(-d.y, d.x)
		draw_circle(c, size.x * 0.46, Color(1, 1, 1, 0.85))
		draw_arc(c, size.x * 0.46, 0.0, TAU, 32, Color("2F7D3B"), 5.0)
		draw_colored_polygon(PackedVector2Array([c + d * 30.0, c - d * 16.0 + side * 24.0, c - d * 16.0 - side * 24.0]), Color("2F7D3B"))


func _ready() -> void:
	if game_title.is_empty():
		game_title = "দোয়েলের বাড়ি"
	if not mission_mode:
		rounds_total = 5
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "maze")
	stage.call("look", Vector3(0.0, 13.5, 9.6), Vector3(0.0, 0.0, 0.9), 50.0)
	_maze_root = Node3D.new()
	stage.world.add_child(_maze_root)
	_bird = stage.call("add_doel", _world(_cell), 3.6, PI) as Node3D
	_home = Node3D.new()
	_home.position = Vector3(0, 0, Z0 - CELL * float(ROWS) - 2.6)
	stage.world.add_child(_home)
	stage.call("add_village", "mango", Vector3.ZERO, 0.6, 0.0, _home)
	stage.call("add_mesh", Props3D.nest(6), Vector3(0, 2.4, 0.4), 1.2, 0.0, _home)


func _build_scene() -> void:
	super._build_scene()
	# The arrow pad (bottom right), big enough for small fingers.
	var spots := {Vector2i(0, 1): Vector2(1390, 560), Vector2i(0, -1): Vector2(1390, 760), Vector2i(-1, 0): Vector2(1290, 660), Vector2i(1, 0): Vector2(1490, 660)}
	for dir: Vector2i in spots.keys():
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.size = Vector2(104, 104)
		button.position = spots[dir] - Vector2(52, 52)
		for style_name in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var art := Arrow.new()
		art.dir = dir
		art.size = button.size
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(art)
		button.pressed.connect(step.bind(dir))
		_root.add_child(button)
		_pad.append(button)


func _world(cell: Vector2i) -> Vector3:
	return Vector3((float(cell.x) - float(COLS - 1) * 0.5) * CELL, 0.0, Z0 - float(cell.y) * CELL)


func _key(a: Vector2i, b: Vector2i) -> String:
	return ("%d,%d|%d,%d" % [a.x, a.y, b.x, b.y]) if (a.x < b.x or (a.x == b.x and a.y < b.y)) else ("%d,%d|%d,%d" % [b.x, b.y, a.x, a.y])


func is_open(a: Vector2i, b: Vector2i) -> bool:
	return _open.has(_key(a, b))


## A new garden: a perfect maze (every square reachable, one way to each)
## on the lower rows, and one gate above the top row for each answer.
func _build_maze(count: int) -> void:
	for child in _maze_root.get_children():
		child.queue_free()
	_open.clear()
	_gates.clear()
	var rows := ROWS - 1
	var seen := {}
	var stack: Array[Vector2i] = [Vector2i(COLS / 2, 0)]
	seen[stack[0]] = true
	while not stack.is_empty():
		var at: Vector2i = stack[stack.size() - 1]
		var next: Array[Vector2i] = []
		for d in DIRS:
			var n := at + d
			if n.x >= 0 and n.x < COLS and n.y >= 0 and n.y < rows and not seen.has(n):
				next.append(n)
		if next.is_empty():
			stack.pop_back()
			continue
		var pick: Vector2i = next[randi() % next.size()]
		_open[_key(at, pick)] = true
		seen[pick] = true
		stack.append(pick)
	for i in count:
		var x := int(round(float(i) * float(COLS - 1) / float(maxi(1, count - 1)))) if count > 1 else COLS / 2
		var gate := Vector2i(x, rows)
		_gates.append(gate)
		_open[_key(gate, gate + Vector2i(0, -1))] = true
	_build_hedges()


func _is_cell(c: Vector2i) -> bool:
	return (c.x >= 0 and c.x < COLS and c.y >= 0 and c.y < ROWS - 1) or _gates.has(c)


func _build_hedges() -> void:
	var hedge_mat: Material = stage.call("plain", Color("2F7D3B"))
	var top_mat: Material = stage.call("plain", Color("3E9A48"))
	for y in range(-1, ROWS + 1):
		for x in range(-1, COLS + 1):
			var c := Vector2i(x, y)
			if _is_cell(c):
				# A soft path square.
				var tile := MeshInstance3D.new()
				var plane := PlaneMesh.new()
				plane.size = Vector2(CELL * 0.98, CELL * 0.98)
				tile.mesh = plane
				tile.position = _world(c) + Vector3(0, 0.015, 0)
				tile.material_override = stage.call("plain", Color("D9C08E") if not _gates.has(c) else Color("F2D58A"))
				_maze_root.add_child(tile)
				# A hedge on each closed side.
				for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
					var n: Vector2i = c + d
					if _is_cell(n) and is_open(c, n):
						continue
					_hedge(_world(c).lerp(_world(n), 0.5), d.x == 0, hedge_mat, top_mat)
			else:
				for d: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
					var n: Vector2i = c + d
					if _is_cell(n):
						_hedge(_world(c).lerp(_world(n), 0.5), d.x == 0, hedge_mat, top_mat)


func _hedge(at: Vector3, along_x: bool, mat: Material, top_mat: Material) -> void:
	var wall := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(CELL + 0.3, 0.9, 0.34) if along_x else Vector3(0.34, 0.9, CELL + 0.3)
	wall.mesh = box
	wall.position = at + Vector3(0, 0.45, 0)
	wall.material_override = mat
	_maze_root.add_child(wall)
	var top := MeshInstance3D.new()
	var cap := BoxMesh.new()
	cap.size = box.size + Vector3(0.06, -0.7, 0.06)
	top.mesh = cap
	top.position = Vector3(0, 0.5, 0)
	top.material_override = top_mat
	wall.add_child(top)


func _start_round(question: Dictionary) -> void:
	_build_maze((question.get("choices", []) as Array).size())
	_cell = Vector2i(COLS / 2, 0)
	_queue.clear()
	_walking = false
	_bird.position = _world(_cell)
	_bird.rotation.y = PI
	super._start_round(question)


func _spawn_thing(index: int, _count: int, _letter_id: String) -> Node3D:
	# A garden gate: two posts and a wooden door over the gate square.
	var gate := Node3D.new()
	gate.position = _world(_gates[index]) + Vector3(0, 0, -0.3)
	_maze_root.add_child(gate)
	for side: float in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.22, 1.6, 0.22)
		post.mesh = box
		post.position = Vector3(side * CELL * 0.42, 0.8, 0)
		post.material_override = stage.call("plain", Color("8A5E36"))
		gate.add_child(post)
	var door := MeshInstance3D.new()
	var leaf := BoxMesh.new()
	leaf.size = Vector3(CELL * 0.8, 1.0, 0.1)
	door.mesh = leaf
	door.position = Vector3(0, 0.6, 0)
	door.material_override = stage.call("plain", Color("C98E52"))
	door.name = "Door"
	gate.add_child(door)
	return gate


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 2.2, -0.4)


# =============================================================================
# Walking
# =============================================================================

## One square in `dir` (x right, y up the maze). A hedge is a bump.
func step(dir: Vector2i) -> void:
	if _round_locked or _current.is_empty():
		return
	if _walking:
		if _queue.size() < 2:
			_queue.append(dir)
		return
	_too_early()  # a first step stops Doel's line; walking itself is free
	var to := _cell + dir
	if not _is_cell(to) or not is_open(_cell, to):
		_bump(dir)
		return
	_hop(to)


func _bump(dir: Vector2i) -> void:
	_bumps += 1
	note_slip("bump")
	var base := _world(_cell)
	var push := Vector3(dir.x, 0, -dir.y) * 0.3
	var tween := create_tween()
	tween.tween_property(_bird, "position", base + push, 0.08)
	tween.tween_property(_bird, "position", base, 0.12)


func _hop(to: Vector2i) -> void:
	_walking = true
	var from := _world(_cell)
	var goal := _world(to)
	_bird.rotation.y = atan2(goal.x - from.x, goal.z - from.z) - PI * 0.5
	_cell = to
	var tween := create_tween()
	tween.tween_property(_bird, "position", from.lerp(goal, 0.5) + Vector3(0, 0.5, 0), 0.1)
	tween.tween_property(_bird, "position", goal, 0.1)
	tween.tween_callback(_landed)


func _landed() -> void:
	_walking = false
	var gate := _gates.find(_cell)
	if gate >= 0:
		_queue.clear()
		if _waiting_for_sound():
			_step_back()
		super._on_item_pressed(gate)
		return
	if not _queue.is_empty():
		step(_queue.pop_front())


## The easy way: tap a gate's letter and Doel finds the path there.
func _on_item_pressed(index: int) -> void:
	if _round_locked or index < 0 or index >= _gates.size():
		return
	if _cell == _gates[index]:
		super._on_item_pressed(index)
		return
	var route := _route(_cell, _gates[index])
	if route.size() < 2:
		return
	_queue.clear()
	for k in range(1, route.size()):
		_queue.append(route[k] - route[k - 1])
	if not _walking:
		step(_queue.pop_front())


## For tests: Doel is at a gate at once and picks it (no walking).
func _bot_gate(index: int) -> void:
	if _round_locked or index < 0 or index >= _gates.size():
		return
	_queue.clear()
	_cell = _gates[index]
	_bird.position = _world(_cell)
	super._on_item_pressed(index)


func _route(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var back := {from: from}
	var todo: Array[Vector2i] = [from]
	while not todo.is_empty():
		var at: Vector2i = todo.pop_front()
		if at == to:
			break
		for d in DIRS:
			var n := at + d
			if _is_cell(n) and is_open(at, n) and not back.has(n):
				back[n] = at
				todo.append(n)
	var out: Array[Vector2i] = []
	if not back.has(to):
		return out
	var c := to
	while c != from:
		out.push_front(c)
		c = back[c]
	out.push_front(from)
	return out


## Swipes on the board, and taps on the square next to Doel.
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	var button := event as InputEventMouseButton
	var p := _to_board(button.global_position)
	if button.pressed:
		_pressing = true
		_press_at = p
		return
	if not _pressing:
		return
	_pressing = false
	var d := p - _press_at
	if d.length() > 50.0:
		if absf(d.x) > absf(d.y):
			step(Vector2i(1 if d.x > 0 else -1, 0))
		else:
			step(Vector2i(0, 1 if d.y < 0 else -1))
		return
	# A tap: towards the tapped square, when it is next to Doel.
	var here := screen_at(_world(_cell))
	var t := p - here
	if t.length() > 40.0 and t.length() < 230.0:
		if absf(t.x) > absf(t.y):
			step(Vector2i(1 if t.x > 0 else -1, 0))
		else:
			step(Vector2i(0, 1 if t.y < 0 else -1))


func _on_right(index: int) -> void:
	_release_bubble(index, _items[index].position + Vector2(0, -50), 0.3)
	var gate := _things[index]
	var door := gate.get_node_or_null("Door") as Node3D if gate else null
	var tween := create_tween()
	if door:
		tween.tween_property(door, "position:y", 2.2, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void:
		sparkle(_world(_cell) + Vector3(0, 0.8, 0), Color("FFE27A"), 10)
		AudioManager.play_coin_sound())
	tween.tween_property(_bird, "position", _world(_cell) + Vector3(0, 1.2, -CELL), 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.3)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	_step_back()


## The gate stays shut: Doel hops back a square.
func _step_back() -> void:
	get_tree().create_timer(0.35).timeout.connect(func() -> void:
		if not _round_locked and _gates.has(_cell):
			_hop(_cell + Vector2i(0, -1)))


func _avoid_controls() -> Array[Control]:
	var out := super._avoid_controls()
	for button in _pad:
		out.append(button)
	return out


func _finish() -> void:
	var nest := _home.position + Vector3(0, 2.6, 0.4)
	var tween := create_tween()
	tween.tween_property(_bird, "position", nest, 0.9).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(func() -> void: sparkle(nest, Color("FFD54A"), 18))
	tween.tween_interval(0.8)
	tween.tween_callback(_finish_now)


func _restart() -> void:
	_cell = Vector2i(COLS / 2, 0)
	_bird.position = _world(_cell)
	_bumps = 0
	super._restart()


func _finish_now() -> void:
	super._finish()
