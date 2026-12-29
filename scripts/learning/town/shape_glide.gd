extends "res://scripts/learning/town/shape_build.gd"
## আকাশে দোয়েল (2.14) - the child flies Doel over the town at night: where the finger goes she flies. Three golden rings hang in the air, a face in each; she goes through the
## one that is asked for (or it is touched, and she finds the way herself). Below lie the fountain, the wheel and the library that the child knows. Nothing to bump into.

const TownAir = preload("res://scripts/learning/town/town_air.gd")
const RING := preload("res://assets/premium/ui/play/T_TownRing.webp")
const PLATE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const REST := Vector2(830, 740)
const SPOTS := [Vector2(1160, 470), Vector2(830, 420), Vector2(500, 470)]

var _aim := REST
var _deep := 4.8                       # how far before the eye she flies
var _held := false
var _t := 0.0
var _trail: Control
var _past: Array[Vector2] = []           # where she was, the newest first
var _next := 0.0


func _ready() -> void:
	game_title = "আকাশে দোয়েল"
	kinds = ["room", "room", "who"]
	first_line = "sh_glide"
	answer_size = Vector2(250, 250)
	show_at = Vector2(190, 470)
	show_size = 180.0
	fixed_places = true
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = TownAir.build(stage)
	_scene3d = stage
	_doel3d = place.doel
	stage.call("play_anim", _doel3d, ["Fly"] as Array[String])
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	if not frame_steps.is_empty():
		board.scale = Vector2.ONE * 0.872
		board.position = Vector2(102.4, 115.2)
	_build_board()


func _build_board() -> void:
	var air := Control.new()
	air.position = Vector2(-120, 200)
	air.size = Vector2(1840, 740)
	air.gui_input.connect(_on_air.bind(air))
	board.add_child(air)
	_trail = Control.new()
	_trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_trail.draw.connect(func() -> void:
		for i in _past.size():
			var f := 1.0 - float(i) / 22.0
			_trail.draw_circle(_past[i] + Vector2(7.0 * sin(i * 1.9 + _t * 4.0), 5.0 * i), 9.0 * f, Color(1.0, 0.86, 0.45, 0.5 * f), true, -1.0, true))
	board.add_child(_trail)


func _thing_with(item: String, _i: int) -> Tile:
	var tile := Tile.new().setup(RING, answer_size)
	tile.item = item
	add_picture(PLATE, Rect2(answer_size * 0.16, answer_size * 0.68), tile)
	tile.letter = make_letter(letter_text(item), answer_size * 0.5, answer_size * Vector2(0.48, 0.41), Kit.INK)
	tile.add_child(tile.letter)
	return tile


func _start_round(question: Dictionary) -> void:
	super(question)
	for i in _answers.size():
		var tile := _answers[i]
		tile.carries = false
		tile.put(SPOTS[i])
		tile.gui_input.connect(_on_air.bind(tile))
		tile.scale = Vector2.ONE * 0.2          # (they come nearer out of the night)
		tile.modulate.a = 0.0
		var come := create_tween().set_parallel()
		come.tween_property(tile, "scale", Vector2.ONE, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		come.tween_property(tile, "modulate:a", 1.0, 0.4)


## Doel follows the finger, also where it lies on a ring; let go over a ring, she flies through it.
func _on_air(event: InputEvent, on: Control) -> void:
	if _busy or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
		var at := on.position + (event as InputEventMouseButton).position
		if _held:
			_aim = at
			return
		_aim = REST
		for tile in _answers:
			if on != tile and is_instance_valid(tile) and tile.middle().distance_to(at) < 125.0:
				_answer_tile(tile)
				return
	elif event is InputEventMouseMotion and _held:
		_aim = on.position + (event as InputEventMouseMotion).position


func _answer_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_held = false
	if not _right(tile):                     # she turns before it and comes back
		_aim = tile.middle()
		var back := create_tween()
		back.tween_interval(0.5)
		back.tween_callback(func() -> void: _aim = REST)
	super(tile)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	hold = true
	_aim = from
	var ring := _thing_with(str(_current["correct"]), 0)
	ring.put(from)
	ring.still = true
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(ring)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var go := create_tween()
	go.tween_property(self, "_deep", 7.0, 0.55)
	go.parallel().tween_property(place, "pace", 5.0, 0.5)
	go.tween_callback(func() -> void: joy(from))
	go.tween_property(ring, "scale", Vector2.ONE * 2.6, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.parallel().tween_property(ring, "modulate:a", 0.0, 0.55)
	go.tween_callback(func() -> void:
		ring.queue_free()
		_aim = REST
		if i == rounds_total - 1:
			_doel.call("say", "sh_glide_done", "", 2.8))
	go.tween_property(self, "_deep", 4.8, 0.6)
	go.parallel().tween_property(place, "pace", 0.5, 1.0)
	go.tween_interval(2.2 if i == rounds_total - 1 else 0.0)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _doel3d == null or not is_instance_valid(_doel3d):
		return
	var seen: Vector2 = board.get_transform() * (_aim + Vector2(8.0 * sin(_t * 1.7), 10.0 * sin(_t * 2.3)))
	var to: Vector3 = place.rig.to_local(stage.camera.project_position(seen * Vector2(stage.viewport.size) / BASE_SIZE, _deep))
	var way := to - _doel3d.position
	_doel3d.position += way * (1.0 - exp(-6.0 * delta))
	_next -= delta
	if _next <= 0.0 and _trail:
		_next = 0.04
		_past.push_front(board.get_transform().affine_inverse() * (stage.call("project", _doel3d.global_position) as Vector2) + Vector2(0, 26))
		_past = _past.slice(0, 22)
		_trail.queue_redraw()
	_doel3d.rotation.x = lerpf(_doel3d.rotation.x, clampf(way.x * 1.5, -0.95, 0.95), 1.0 - exp(-6.0 * delta))
