extends "res://scripts/learning/town/shape_build.gd"
## শেষ দরজা (2.24, final check 4 of 4) - behind the stage stands a golden door with five dark lamps. Five questions, about the faces this child still knows least; every right one
## lights a lamp, and the door opens to the feast.

const SHUT := preload("res://assets/premium/ui/play/T_TownLastdoor.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownLastdoorOpen.webp")
const AT := Rect2(512, 210, 636, 470)

var _door: TextureRect
var _lamps: Control
var _lit := 0
var _light: Control                    # what shines behind the door
var _beam := 0.0
var _open := false


func _ready() -> void:
	game_title = "শেষ দরজা"
	assessment = true
	rounds = 5
	first_line = "sh_lastdoor"
	show_at = Vector2(400, 500)
	show_size = 170.0
	super._ready()
	for one: Array in _plan:
		if ListenManager.is_connector(one[1]) and ListenManager.base_id(one[1]) != "29_hamza":
			var side := Mastery.weaker_side(one[1])
			if not side.is_empty():
				one[0] = "where" if side == "place" else "who"


func _build_thing() -> void:
	_light = Rays.new()
	_light.size = Vector2(1700, 1700)
	_light.position = AT.get_center() + Vector2(0, 30)
	_light.scale = Vector2.ZERO
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_light)
	_door = add_picture(SHUT, AT)
	_door.pivot_offset = Vector2(AT.size.x * 0.5, AT.size.y)
	_lamps = Control.new()
	_lamps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamps.draw.connect(func() -> void:
		for i in _lit:
			if not _open:
				var keyhole := AT.get_center() + Vector2(0, 40)      # every lit lamp sends a ray to the lock
				var way := (keyhole - lamp(i)).normalized()
				var wide := Vector2(-way.y, way.x)
				_lamps.draw_polygon(PackedVector2Array([lamp(i), keyhole + wide * 26.0, keyhole - wide * 26.0]), PackedColorArray([Color(1.0, 0.9, 0.5, 0.75), Color(1.0, 0.86, 0.4, 0.10 + 0.5 * _beam), Color(1.0, 0.86, 0.4, 0.10 + 0.5 * _beam)]))
			_lamps.draw_circle(lamp(i), 38.0, Color(1.0, 0.86, 0.4, 0.35), true, -1.0, true)
			_lamps.draw_circle(lamp(i), 21.0, Color("FFE27A"), true, -1.0, true)
			_lamps.draw_circle(lamp(i), 11.0, Color("FFF8DA"), true, -1.0, true))
	board.add_child(_lamps)


## The seat of lamp i, from the right to the left (as ui_lastdoor has them).
static func lamp(i: int) -> Vector2:
	var a := PI * (0.14 + 0.18 * i)
	return Vector2(AT.get_center().x + 2.86 * cos(a) * 77.2, AT.get_center().y - (3.1 + 2.30 * sin(a) - 2.95) * 77.2)


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, lamp(i), 0.25, func(tile: Tile) -> void:
		tile.queue_free()
		_lit = i + 1
		_lamps.queue_redraw()
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		joy(lamp(i)))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	for i in 5:                              # all five once more, one after the other
		on.tween_callback(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_sparkle)
			joy(lamp(i)))
		on.tween_interval(0.16)
	on.tween_method(func(f: float) -> void:
		_beam = f
		_lamps.queue_redraw(), 0.0, 1.0, 0.5)
	on.tween_property(_door, "scale", Vector2(1.03, 0.95), 0.12)
	on.tween_callback(func() -> void:
		_open = true
		var open := add_picture(OPEN, AT)        # (it comes through softly: no jump from shut to open)
		open.pivot_offset = _door.pivot_offset
		board.move_child(open, _door.get_index() + 1)
		open.modulate.a = 0.0
		open.scale = Vector2(0.97, 1.0)
		var wide := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		wide.tween_property(open, "modulate:a", 1.0, 0.7)
		wide.tween_property(open, "scale", Vector2.ONE, 0.9)
		_lamps.queue_redraw()
		create_tween().tween_property(_door, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(_light, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_shine()
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_doel.call("say", "fw_door1", "", 2.2)
		_doel.call("say_next", "fw_door2", "", 3.2)
		joy(AT.get_center()))
	on.tween_interval(1.4)
	on.tween_property(board, "pivot_offset", Vector2(830, 470), 0.0)
	on.tween_property(board, "scale", board.scale * 1.5, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	on.parallel().tween_property(board, "modulate:a", 0.0, 1.6)
	return 6.0


## A warm light that spreads from the door and stays near it (never a flash: everything can still be seen), grains of gold that float out of it, the head of the
## game goes, the child looks up, and Doel flies once round.
func _shine() -> void:
	var glow := Shine.new()
	glow.position = AT.get_center() + Vector2(0, 50)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(glow)
	create_tween().tween_property(glow, "much", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
	for id: Control in [_edge_top, _edge_left, _edge_right, _tray]:
		if is_instance_valid(id):
			create_tween().tween_property(id, "modulate:a", 0.0, 0.8)
	if _child3d:
		create_tween().tween_property(_child3d, "rotation:y", PI * 0.42, 0.6).set_trans(Tween.TRANS_SINE)
	if _doel3d:
		var from := _doel3d.position
		var turn := _doel3d.rotation.y
		Stage3D.play_anim(_doel3d, ["Fly"] as Array[String])
		var fly := create_tween()
		fly.tween_method(func(f: float) -> void:
			var a := TAU * f
			_doel3d.position = from + Vector3(-1.9 * (1.0 - cos(a)), 1.5 * sin(PI * f), -1.5 * sin(a))
			_doel3d.rotation.y = turn + a, 0.0, 1.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


class Shine extends Control:
	var much := 0.0
	var _t := 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		for k in 7:
			draw_circle(Vector2.ZERO, (150.0 + 62.0 * k) * (0.5 + 0.5 * much), Color(1.0, 0.86, 0.46, 0.055 * much))
		for k in 26:
			var age := fposmod(_t * 0.28 + k * 0.618, 1.0)
			var at := Vector2.from_angle(-PI * (0.08 + 0.84 * fposmod(k * 0.381, 1.0))) * (70.0 + 420.0 * age) + Vector2(18.0 * sin(_t * 1.3 + k), 120.0 - 40.0 * age)
			draw_circle(at, 3.0 + 3.0 * absf(sin(k * 1.7)), Color(1.0, 0.90, 0.52, sin(PI * age) * 0.9 * much), true, -1.0, true)
