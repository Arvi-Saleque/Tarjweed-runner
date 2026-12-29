extends "res://scripts/learning/town/shape_build.gd"
## পানির নিচে গুপ্তধন (2.11) - the storm threw the fountain's tablets into the deep. A little boat floats above, its claw hangs down: the child leads the
## claw with a finger over the tablet that is asked for (or touches the tablet), and it is lifted into the boat. The fish may be touched too.

const DeepStage = preload("res://scripts/learning/activities/deep_stage.gd")
const CLAW := [preload("res://assets/premium/ui/play/T_TownClaw.webp"), preload("res://assets/premium/ui/play/T_TownClawShut.webp")]
const SKIFF := preload("res://assets/premium/ui/play/T_TownSkiff.webp")
const SPOTS := [Vector2(1300, 730), Vector2(1080, 600), Vector2(830, 750), Vector2(580, 610), Vector2(350, 740)]
const REST := Vector2(830, 484)
const DECK := 318.0

var _sea: Control
var _claw: TextureRect
var _boat: TextureRect
var _tip := REST                       # where the claw is (its middle), and where it wants to be
var _aim := REST
var _held := false
var _cargo: Tile
var _t := 0.0


func _ready() -> void:
	game_title = "পানির নিচে গুপ্তধন"
	kinds = ["room"]
	first_line = "sh_deep"
	answer_size = Vector2(178, 178)
	fixed_places = true
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = DeepStage.build(stage)
	stage.callv("look", place.get("view"))
	_scene3d = stage
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	if not frame_steps.is_empty():
		board.scale = Vector2.ONE * 0.872
		board.position = Vector2(102.4, 115.2)
	_build_board()


func _build_header() -> void:              # (nobody stands down here: Doel sits in the boat)
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", true)
		_doel.set("bubble_offset", Vector2(150, 40))).call_deferred()


func _build_board() -> void:
	_sea = Control.new()
	_sea.position = Vector2(-120, 200)
	_sea.size = Vector2(1840, 740)
	_sea.gui_input.connect(_on_sea)
	board.add_child(_sea)
	_boat = add_picture(SKIFF, Rect2(REST.x - 150, DECK - 92, 300, 120))
	var rope_ := Control.new()
	rope_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rope_.draw.connect(func() -> void:
		rope_.draw_line(Vector2(_boat.position.x + 150, DECK + 22), _tip - Vector2(0, 70), Color("5A3A1C"), 9.0, true)
		rope_.draw_line(Vector2(_boat.position.x + 150, DECK + 22), _tip - Vector2(0, 70), Color("C89A5A"), 5.0, true))
	rope_.name = "Rope"
	board.add_child(rope_)
	_claw = add_picture(CLAW[0], Rect2(0, 0, 176, 176))


func _start_round(question: Dictionary) -> void:
	super(question)
	_claw.texture = CLAW[0]
	_aim = REST
	var spots := ([[0, 2, 4], [0, 1, 3], [1, 2, 4], [1, 3, 4], [0, 2, 3]] as Array).pick_random() as Array
	for i in _answers.size():
		var tile := _answers[i]
		tile.carries = false
		tile.put(SPOTS[spots[i]])
		tile.rotation = randf_range(-0.07, 0.07)
		var heap := Control.new()             # its foot lies in the sand
		heap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		heap.draw.connect(func() -> void:
			heap.draw_set_transform(Vector2(89, 176), 0.0, Vector2(1.0, 0.16))
			heap.draw_circle(Vector2.ZERO, 112.0, Color("A9B386"), true, -1.0, true)
			heap.draw_circle(Vector2(0, 14), 96.0, Color("C3C896"), true, -1.0, true))
		tile.add_child(heap)
		tile.hop()
	_claw.move_to_front()


func _keeps_tile() -> bool:
	return false


func _on_sea(event: InputEvent) -> void:
	if _busy or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var at := (event as InputEventMouseButton).position + _sea.position
		_held = event.pressed
		if event.pressed:
			if not _tickle(at):
				_aim = _in_sea(at)
			return
		for tile in _answers:               # the claw was led over a tablet and let go
			if is_instance_valid(tile) and Rect2(tile.position, tile.size).grow(14.0).has_point(at):
				_answer_tile(tile)
				return
	elif event is InputEventMouseMotion and _held:
		_aim = _in_sea((event as InputEventMouseMotion).position + _sea.position)


func _in_sea(at: Vector2) -> Vector2:
	return Vector2(clampf(at.x, 260.0, 1400.0), clampf(at.y - 60.0, 440.0, 700.0))


## A fish that is touched darts away.
func _tickle(at: Vector2) -> bool:
	for one: Array in place.get("_swimmers"):
		var seen: Vector2 = board.get_transform().affine_inverse() * (stage.call("project", (one[0] as Node3D).position) as Vector2)
		if seen.distance_to(at) < 74.0:
			var pace: float = one[2]
			if pace > 2.0:
				return true
			AudioManager.play_ui_sound(AudioManager.ui_sparkle)
			create_tween().tween_method(func(p: float) -> void: one[2] = p, 7.0, pace, 1.5)
			return true
	return false


func _grow(i: int, from: Vector2) -> void:
	hold = true
	_held = false
	_cargo = send(str(_current["correct"]), from, from, 1.0, Callable(), 0.05)
	_claw.move_to_front()
	_aim = from - Vector2(0, 125)
	var go := create_tween()
	go.tween_interval(0.55)
	go.tween_callback(func() -> void:
		_claw.texture = CLAW[1]
		AudioManager.play_impact()
		_cargo.set_meta("held", true)
		_aim = Vector2(REST.x, 430))
	go.tween_interval(0.95)
	go.tween_callback(func() -> void:
		joy(Vector2(REST.x, 540))
		_cargo.set_meta("held", false)
		_claw.texture = CLAW[0])
	go.tween_property(_cargo, "position", Vector2(REST.x - 104.0, DECK - 160.0), 0.35)
	go.parallel().tween_property(_cargo, "scale", Vector2.ONE * 0.25, 0.35)
	go.tween_callback(func() -> void:
		_cargo.queue_free()
		var kept := add_picture(TILE, Rect2(34.0 + 22.0 * (i % 5), 26.0 - 20.0 * (i / 5), 30, 30), _boat)      # (it lies on the deck now)
		kept.rotation = 0.12 * (i % 3 - 1)
		AudioManager.play_impact()
		if i == rounds_total - 1:
			_doel.call("say", "sh_deep_done", "", 2.8))
	go.tween_interval(2.8 if i == rounds_total - 1 else 0.3)
	go.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _claw == null:
		return
	_tip = _tip.lerp(_aim, 1.0 - exp(-7.0 * delta))
	_boat.position = Vector2(lerpf(_boat.position.x, _tip.x - 150.0, 1.0 - exp(-4.0 * delta)), DECK - 92.0 + 4.0 * sin(_t * 1.6))
	_claw.position = _tip - Vector2(88, 72) + Vector2(3.0 * sin(_t * 1.3), 4.0 * sin(_t * 1.9))
	board.get_node("Rope").queue_redraw()
	if not _doel.get("_pointing"):          # (she rides along)
		_doel.call("set_home", board.get_transform() * (_boat.position + Vector2(222, 8)), 0.52)
	if is_instance_valid(_cargo) and _cargo.get_meta("held", false):
		_cargo.position = _tip + Vector2(-89, 36)
