extends "res://scripts/learning/town/shape_build.gd"
## চাঁদের গাড়ি (2.15) - on the model of the moon the child drives a toy car over hills and craters: where the finger goes the car goes, dust behind it. Three signs stand
## there; at the one that is asked for the car stops and takes its tablet into the box. Nothing can go wrong on the way.

const TownMoon = preload("res://scripts/learning/town/town_moon.gd")
const SPOTS := [[Vector2(5.6, 0.4), Vector2(0.6, -2.4), Vector2(-5.8, -0.2)], [Vector2(6.2, -2.0), Vector2(0.4, 0.8), Vector2(-5.4, -2.4)], [Vector2(3.6, -2.2), Vector2(-1.8, -0.4), Vector2(-7.0, 0.6)], [Vector2(6.4, 1.0), Vector2(2.2, -2.0), Vector2(-3.6, -2.2)]]

var _ground: Control
var _at := Vector2(0.0, 5.4)            # the car, and where it goes to
var _goal := Vector2(0.0, 5.4)
var _turn := 0.0
var _to: Tile
var _held := false
var _dust := 0.0
var _rolled := 0.0
var _marked := 0.0
var _t2 := 0.0
var _lean := 0.0
var _go_on: Button


func _ready() -> void:
	game_title = "চাঁদের গাড়ি"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_rover"
	done_wait = 1.9
	answer_size = Vector2(212, 132)
	letter_room = Vector2(0.60, 0.66)
	answer_art = preload("res://assets/premium/ui/play/T_TownSign.webp")
	fixed_places = true
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = TownMoon.build(stage)
	_scene3d = stage
	_doel3d = place.doel
	board = Control.new()
	board.size = BASE_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(board)
	_build_board()


func _build_board() -> void:
	_ground = Control.new()
	_ground.position = Vector2(0, 200)
	_ground.size = Vector2(1600, 700)
	_ground.gui_input.connect(_on_ground)
	_ground.draw.connect(func() -> void:       # the posts of the signs
		for tile in _answers:
			if is_instance_valid(tile) and tile.visible:
				var foot: Vector2 = (stage.call("project", _spot3(tile)) as Vector2) - _ground.position
				var top := tile.middle() - _ground.position
				_ground.draw_line(foot, top, Color(0.45, 0.28, 0.12, tile.modulate.a), 13.0, true)
				_ground.draw_line(foot, top, Color(0.95, 0.72, 0.26, tile.modulate.a), 7.0, true))
	board.add_child(_ground)


## The signs stay on their spots on the moon (the car drives there), only the letters on them go from one to the other.
func _mix_answers() -> int:
	return _mix_faces(_answers)


func _spot3(tile: Tile) -> Vector3:
	var spot: Vector2 = tile.get_meta("spot")
	return Vector3(spot.x, place.ground(spot.x, spot.y), spot.y)


func _start_round(question: Dictionary) -> void:
	super(question)
	_to = null
	var spots: Array = SPOTS[(_round - 1) % SPOTS.size()]
	for i in _answers.size():
		var tile := _answers[i]
		tile.carries = false
		tile.set_meta("spot", spots[i])
		tile.put((stage.call("project", _spot3(tile)) as Vector2) - Vector2(0, 104))
		tile.hop()
	_goal = _at


func _on_ground(event: InputEvent) -> void:
	if _busy or _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
	elif not (event is InputEventMouseMotion and _held):
		return
	_to = null
	var there: Vector3 = stage.call("ground_point", (event as InputEventMouse).position + _ground.position)
	_goal = Vector2(there.x, there.z).limit_length(9.4)


## The sign was touched: the car drives there first.
func _answer_tile(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_to = tile
	_goal = (tile.get_meta("spot") as Vector2) + Vector2(0.0, 1.3)


func _keeps_tile() -> bool:
	return true


func _grow(i: int, from: Vector2) -> void:
	var box: Vector2 = (stage.call("project", place.car.global_position + Vector3(0.0, 1.0, 0.0)) as Vector2)
	send(str(_current["correct"]), from, box, 0.25, func(tile: Tile) -> void:
		tile.queue_free()
		AudioManager.play_impact()
		joy(box)
		var kept: Node3D = place.put("town_seal_wood", Vector3(-0.26 + 0.26 * (i % 3), 1.10 + 0.17 * (i / 3), 0.66), 0.30, 0.2 * (i % 3 - 1), place.body)      # (the tablets pile up in the box)
		kept.rotation.x = -PI * 0.5
		if i == rounds_total - 1:
			_doel.call("say", "sh_rover_done", "", 2.8))


func _all_done() -> float:
	return 1.8


## All six are found: now the child may drive about as it likes, until it presses the green button.
func _round_done() -> void:
	if _built < rounds_total or _go_on:
		super()
		return
	_round_locked = false
	_busy = false
	_retask("যেখানে খুশি চালাও")
	_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
	_go_on.name = "Go"
	_go_on.position = Vector2(1330, 770)
	_go_on.pressed.connect(func() -> void:
		if not _round_locked:
			_round_locked = true
			_round_done())
	board.add_child(_go_on)


func _process(delta: float) -> void:
	super(delta)
	if place == null or place.car == null or not is_instance_valid(place.car):
		return
	var way := _goal - _at
	if way.length() > 0.12:
		var step := minf(way.length(), 5.2 * delta)
		_at += way.normalized() * step
		_turn = lerp_angle(_turn, atan2(-way.x, -way.y), 1.0 - exp(-7.0 * delta))
		_dust += delta
		_rolled += step
		if _rolled - _marked > 0.26:
			_marked = _rolled
			place.mark(_at, _turn)
		if _dust > 0.09:
			_dust = 0.0
			var back := Vector3(_at.x + sin(_turn) * 0.9, 0.0, _at.y + cos(_turn) * 0.9)
			place.puff(back + Vector3(randf_range(-0.4, 0.4), place.ground(back.x, back.z) + 0.15, 0.0), Vector3(0.0, 0.5, 0.0), 0.34, 0.9, Color(0.80, 0.80, 0.88, 0.7))
	elif _to != null or not _held and not _busy and not _round_locked:
		var there := _to
		if there == null:                      # it was driven to a sign by hand
			for tile in _answers:
				if is_instance_valid(tile) and tile.visible and (tile.get_meta("spot", Vector2.INF) as Vector2).distance_to(_at) < 1.5 and tile.get_meta("asked", Vector2.INF) != _goal:
					there = tile
		_to = null
		if there != null and is_instance_valid(there):
			there.set_meta("asked", _goal)
			super._answer_tile(there)
	var h: float = place.ground(_at.x, _at.y)
	place.car.position = Vector3(_at.x, h, _at.y)
	var ahead := Vector2(-sin(_turn), -cos(_turn)) * 0.7
	var side := Vector2(cos(_turn), -sin(_turn)) * 0.5
	place.car.rotation = Vector3(atan2(place.ground(_at.x + ahead.x, _at.y + ahead.y) - place.ground(_at.x - ahead.x, _at.y - ahead.y), 1.4), _turn, atan2(place.ground(_at.x + side.x, _at.y + side.y) - place.ground(_at.x - side.x, _at.y - side.y), 1.0))
	# Wheels turn, the body rocks on its springs, Doel leans against the bend.
	for wheel: Node3D in place.wheels:
		wheel.rotation.x = -_rolled / 0.33 * (1.0 if wheel.position.x > 0.0 else -1.0)
	var fast := clampf(way.length(), 0.0, 1.0)
	_t2 += delta
	place.body.position.y = 0.035 * fast * sin(_t2 * 17.0) + 0.012 * sin(_t2 * 2.0)
	place.body.rotation.z = 0.030 * fast * sin(_t2 * 11.0)
	_lean = lerpf(_lean, clampf(wrapf(atan2(-way.x, -way.y) - _turn, -PI, PI), -0.6, 0.6) * fast, 1.0 - exp(-5.0 * delta))
	_doel3d.rotation.x = -_lean * 0.7
	_ground.queue_redraw()


func right_move() -> Array:
	if _go_on:
		return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO] if not _round_locked else ["", Vector2.ZERO, Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO] if _to != null else super()
