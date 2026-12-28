extends "res://scripts/learning/town/shape_build.gd"
## জলচাকা মেরামত (2.10) - the great wheel has lost its eight paddles: the four faces of one letter and the four of the other, as they stand in the
## Qaida's rows. Each one that is found is fixed, and the wheel turns by an eighth. (The paddles hang upright, so a letter never stands on its
## head.) When all are on the child pulls the lever: water falls and the wheel goes round, slowly or fast, as the child likes.

const WHEEL := preload("res://assets/premium/ui/play/T_TownWaterwheel.webp")
const PADDLE := preload("res://assets/premium/ui/play/T_TownPaddle.webp")
const LEVER := preload("res://assets/premium/ui/play/T_TownCrank.webp")
const HUB := Vector2(830, 446)
const FAR := 196.0

var _wheel: TextureRect
var _hung: Array[Tile] = []
var _turn := 0.0
var _speed := 0.0
var _water: Control
var _lever: Tile
var _go_on: Button
var _free := false                     # all is mended: the child plays with the lever
var _pulls := 0
var _t := 0.0
var _slot: Control


func _ready() -> void:
	game_title = "জলচাকা মেরামত"
	rounds = 8
	kinds = ["room"]
	answer_art = PADDLE
	answer_size = Vector2(190, 143)
	letter_room = Vector2(0.60, 0.60)
	first_line = "sh_paddles"
	super._ready()
	_plan.clear()
	for letter in letters.slice(0, 2):
		for item in all_forms(letter):
			_plan.append(["room", item])


func _build_thing() -> void:
	_water = Control.new()
	_water.size = BASE_SIZE
	_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_water.draw.connect(_draw_water)
	board.add_child(_water)
	_wheel = add_picture(WHEEL, Rect2(HUB - Vector2(208, 208), Vector2(416, 416)))
	_wheel.pivot_offset = Vector2(208, 208)
	_slot = Control.new()
	_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slot.draw.connect(func() -> void:
		_slot.draw_circle(Vector2.ZERO, 40.0 + 6.0 * sin(_t * 4.0), Color(1.0, 0.85, 0.35, 0.65), true, -1.0, true))
	_slot.position = HUB + Vector2(FAR, 0.0)
	board.add_child(_slot)


## The place of paddle i: the next free one always stands at the right.
func _place_of(i: int) -> Vector2:
	var a := (_built - i) * TAU / 8.0 + _turn
	return HUB + Vector2(cos(a), sin(a)) * FAR


func _hang() -> void:
	for i in _hung.size():
		if is_instance_valid(_hung[i]) and not _hung[i].get_meta("flying", false):
			_hung[i].position = _place_of(i) - _hung[i].size * 0.5
	_wheel.rotation = _built * TAU / 8.0 + _turn


func _grow(i: int, from: Vector2) -> void:
	_built -= 1                        # (the wheel turns only when the paddle hangs)
	var tile := send(str(_current["correct"]), from, HUB + Vector2(FAR, 0.0), 0.50, func(tile: Tile) -> void:
		AudioManager.play_impact()
		joy(tile.middle())
		tile.set_meta("flying", false)
		_built = i + 1
		_turn = -TAU / 8.0
		create_tween().tween_property(self, "_turn", 0.0, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	tile.set_meta("flying", true)
	_hung.append(tile)
	if i == rounds_total - 1:
		hold = true
		_slot.visible = false
		var on := create_tween()
		on.tween_interval(1.7)
		on.tween_callback(_give_lever)


func _give_lever() -> void:
	_retask("হাতলটা টানো")
	_doel.call("say", "sh_paddles_pull", "", 2.8)
	_free = true
	_lever = Tile.new().setup(LEVER, Vector2(170, 170))
	_lever.put(Vector2(830, 788))
	_lever.pressed.connect(_pull)
	board.add_child(_lever)
	_lever.hop()


func _pull() -> void:
	_pulls += 1
	AudioManager.play_impact()
	create_tween().tween_property(_lever, "rotation", _lever.rotation + TAU / 3.0, 0.4).set_trans(Tween.TRANS_BACK)
	var step := _pulls % 3               # little water, much water, none
	create_tween().tween_property(self, "_speed", [0.0, 0.7, 2.1][step], 0.9)
	_retask(["পানি বন্ধ", "একটু পানি", "অনেক পানি"][step])
	if _pulls == 1:
		joy(HUB)
		_doel.call("say", "sh_paddles_done", "", 4.0)
		_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
		_go_on.name = "Go"
		_go_on.position = Vector2(1040, 738)
		_go_on.pressed.connect(func() -> void:
			if not _free:
				return
			_free = false
			_round_done())
		board.add_child(_go_on)


func _draw_water() -> void:
	if _speed <= 0.02:
		return
	var wide := 16.0 + 26.0 * minf(1.0, _speed / 2.0)
	var x := HUB.x + 236.0
	_water.draw_line(Vector2(x + 190.0, 250), Vector2(x, 262), Color("A98A5C"), 46.0, true)
	_water.draw_line(Vector2(x + 190.0, 246), Vector2(x, 258), Color("5CC3E0"), wide * 0.8, true)
	_water.draw_line(Vector2(x, 258), Vector2(x - 6.0, 660), Color(0.36, 0.76, 0.88, 0.85), wide, true)
	for k in 12:
		var f := fmod(k / 12.0 + _t * (0.5 + 0.4 * _speed), 1.0)
		_water.draw_circle(Vector2(x - 3.0 + sin(k * 5.0) * wide * 0.4, lerpf(262.0, 656.0, f)), 6.0, Color(1, 1, 1, 0.85), true, -1.0, true)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _wheel == null:
		return
	if _free or _speed > 0.0:
		_turn += _speed * delta
	_hang()
	_water.queue_redraw()
	_slot.queue_redraw()
	if _lever:
		_lever.glow = 0.6 + 0.4 * sin(_t * 4.0) if _free and _pulls == 0 else 0.0
		_lever.queue_redraw()


func right_move() -> Array:
	if _free:
		var to: Control = _lever if _pulls < 2 or _go_on == null else _go_on
		return ["tap", to.position + to.size * 0.5, Vector2.ZERO]
	return super()
