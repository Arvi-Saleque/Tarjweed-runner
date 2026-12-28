extends "res://scripts/learning/town/shape_build.gd"
## শেষ দরজা (2.24, final check 4 of 4) - behind the stage stands a golden door with five dark lamps. Five questions, about the faces this child still knows least; every right one
## lights a lamp, and the door opens to the feast.

const SHUT := preload("res://assets/premium/ui/play/T_TownLastdoor.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownLastdoorOpen.webp")
const AT := Rect2(512, 210, 636, 470)

var _door: TextureRect
var _lamps: Control
var _lit := 0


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
	_door = add_picture(SHUT, AT)
	_lamps = Control.new()
	_lamps.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lamps.draw.connect(func() -> void:
		for i in _lit:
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
	on.tween_callback(func() -> void:
		_door.texture = OPEN
		AudioManager.play_ui_sound(AudioManager.ui_open)
		_doel.call("say", "sh_lastdoor_done", "", 3.4)
		joy(AT.get_center()))
	on.tween_interval(1.4)
	on.tween_property(board, "pivot_offset", Vector2(830, 470), 0.0)
	on.tween_property(board, "scale", board.scale * 1.5, 1.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	on.parallel().tween_property(board, "modulate:a", 0.0, 1.6)
	return 4.6
