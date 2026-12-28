extends "res://scripts/learning/town/shape_build.gd"
## গিয়ারের কারখানা (2.12) - eight gears are missing in the wooden machine. All are of one size, so only the letter tells which is right. Each that is set grips the
## one beside it and they turn together, every second one the other way; the letters stay upright. At the end the whole row runs.

const COG := preload("res://assets/premium/ui/play/T_TownCog.webp")
const FACE := preload("res://assets/premium/ui/play/T_TownCogface.webp")
const FRONT := preload("res://assets/premium/ui/play/T_TownCogboard.webp")
const BIG := 138.0

var _wheels: Array[TextureRect] = []
var _old: Array[TextureRect] = []
var _pegs: Control
var _angle := 0.0
var _speed := 0.0
var _bulb: Control
var _on := 0.0


func _ready() -> void:
	game_title = "গিয়ারের কারখানা"
	first_line = "sh_gears"
	answer_size = Vector2(178, 178)
	show_at = Vector2(830, 350)
	show_size = 144.0
	super._ready()


func _thing_with(item: String, _i: int) -> Tile:
	return cog_tile(item, answer_size.x)


## A gear with a letter on its middle.
func cog_tile(item: String, wide: float) -> Tile:
	var tile := Tile.new().setup(COG, Vector2(wide, wide))
	tile.picture.pivot_offset = tile.size * 0.5
	tile.item = item
	add_picture(FACE, Rect2(tile.size * 0.17, tile.size * 0.66), tile)
	if not item.is_empty():
		tile.letter = make_letter(letter_text(item), tile.size * 0.5, tile.size * Vector2(0.46, 0.40), Kit.INK)
		tile.add_child(tile.letter)
	return tile


func _build_thing() -> void:
	add_picture(FRONT, Rect2(330, 214, 1000, 452))
	for x: float in [470.0, 640.0, 1020.0, 1190.0]:      # what still stands in the machine: it turns only at the end
		var old := add_picture(COG, Rect2(x - 78.0, 272.0, 156, 156))
		old.pivot_offset = Vector2(78, 78)
		old.modulate = Color(0.80, 0.70, 0.56)
		_old.append(old)
	_bulb = Control.new()                  # a little lamp of glass in the middle: dark, then lit
	_bulb.position = Vector2(830, 318)
	_bulb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bulb.draw.connect(func() -> void:
		var glass := Color("4A3A2E").lerp(Color("FFE27A"), _on)
		if _on > 0.0:
			for k in 4:
				_bulb.draw_circle(Vector2.ZERO, (52.0 + 22.0 * k) * _on, Color(1.0, 0.86, 0.36, 0.13), true, -1.0, true)
		_bulb.draw_circle(Vector2(0, 4), 40.0, Color("8A5A14"), true, -1.0, true)
		_bulb.draw_circle(Vector2(0, 0), 36.0, Color("F2B63C"), true, -1.0, true)
		_bulb.draw_circle(Vector2(0, 0), 28.0, glass, true, -1.0, true)
		_bulb.draw_circle(Vector2(-9, -10), 7.0, Color(1, 1, 1, 0.35 + 0.5 * _on), true, -1.0, true))
	board.add_child(_bulb)
	_pegs = Control.new()
	_pegs.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pegs.draw.connect(func() -> void:
		for i in rounds:
			if i >= _wheels.size():
				_pegs.draw_circle(peg(i), 56.0, Color(0, 0, 0, 0.30 if i > _wheels.size() else 0.44), true, -1.0, true)
				_pegs.draw_circle(peg(i), 13.0, Color("8A5A14"), true, -1.0, true)
				_pegs.draw_circle(peg(i), 9.0, Color("F2B63C"), true, -1.0, true))
	board.add_child(_pegs)


## The axle of gear i, from the right to the left; neighbours just grip each other.
static func peg(i: int) -> Vector2:
	return Vector2(830.0 + (3.5 - i) * 108.0, 522.0 + (27.0 if i % 2 else -27.0))


## How far gear i is turned when the first one is turned by `angle`: a tooth always meets a gap.
static func turn_of(i: int, angle: float) -> float:
	for k in i:
		angle = 2.0 * (peg(k + 1) - peg(k)).angle() + PI + PI / 12.0 - angle
	return angle


## The old gears shine again when they turn.
var old_glow := 0.0:
	set(value):
		old_glow = value
		for one in _old:
			one.modulate = Color(0.80, 0.70, 0.56).lerp(Color.WHITE, value)


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, peg(i), BIG / answer_size.x, func(tile: Tile) -> void:
		var item := tile.item
		tile.queue_free()
		var set_ := cog_tile(item, BIG)
		set_.put(peg(i))
		set_.still = true
		board.add_child(set_)
		_wheels.append(set_.picture)
		_pegs.queue_redraw()
		AudioManager.play_impact()
		joy(peg(i))
		if i < rounds_total - 1:
			create_tween().tween_property(self, "_angle", _angle + PI / 3.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT))


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(0.8)
	on.tween_callback(func() -> void:
		_doel.call("say", "sh_gears_done", "", 3.0)
		AudioManager.play_ui_sound(AudioManager.ui_open))
	on.tween_property(self, "_speed", 2.4, 1.0)
	on.parallel().tween_method(func(f: float) -> void:
		_on = f
		_bulb.queue_redraw(), 0.0, 1.0, 0.5)
	on.parallel().tween_property(self, "old_glow", 1.0, 0.8)
	return 3.4


func _process(delta: float) -> void:
	super(delta)
	_angle += _speed * delta
	for i in _old.size():
		_old[i].rotation += _speed * delta * (0.6 if i % 2 else -0.6)
	for i in _wheels.size():
		_wheels[i].rotation = turn_of(i, _angle)
