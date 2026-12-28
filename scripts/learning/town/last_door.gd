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
			if _door.texture != OPEN:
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
		_door.texture = OPEN
		_lamps.queue_redraw()
		create_tween().tween_property(_door, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		create_tween().tween_property(_light, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_wash()
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_doel.call("say", "sh_lastdoor_done", "", 3.4)
		joy(AT.get_center()))
	on.tween_interval(1.4)
	on.tween_property(board, "pivot_offset", Vector2(830, 470), 0.0)
	on.tween_property(board, "scale", board.scale * 1.5, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	on.parallel().tween_property(board, "modulate:a", 0.0, 1.6)
	return 6.0


## Golden light over everything for a moment.
func _wash() -> void:
	var gold := ColorRect.new()
	gold.color = Color(1.0, 0.88, 0.52, 0.0)
	gold.position = Vector2(-800, -450)
	gold.size = Vector2(3200, 1800)
	gold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(gold)
	var go := create_tween()
	go.tween_property(gold, "color:a", 0.55, 0.25)
	go.tween_property(gold, "color:a", 0.0, 1.0)
	go.tween_callback(gold.queue_free)
