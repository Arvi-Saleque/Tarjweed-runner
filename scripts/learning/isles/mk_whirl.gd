extends "res://scripts/learning/isles/mk_pick.gd"
## ঘুরতে থাকা হরফ (3.10) - five murakkab go slowly round with the wheel and always stand upright. One hears the names and touches the one that has them; the button in the middle
## stops the wheel for as long as one likes. Nothing depends on being quick.

const WHEEL := preload("res://assets/premium/ui/play/T_TownWaterwheel.webp")
const CENTRE := Vector2(830, 556)
const FAR := 236.0
var _wheel: TextureRect
var _stop: Control
var _still := false
var _a := 0.0


func _ready() -> void:
	game_title = "ঘুরতে থাকা হরফ"
	first_line = "mk_whirl"
	if at.is_empty():
		at = "mill"
	spots.assign([CENTRE, CENTRE, CENTRE, CENTRE, CENTRE])
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"bed": 1, "wheel": 1, "water": 0}
	super._build_scene()


func _build_board() -> void:
	_wheel = add_picture(WHEEL, Rect2(CENTRE - Vector2(300, 300), Vector2(600, 600)))
	_wheel.pivot_offset = Vector2(300, 300)
	_stop = Kit.RoundButton.new().setup("cream", 124.0, "", 0.6)
	_stop.position = CENTRE - Vector2(62, 62)
	_stop.connect("pressed", func() -> void:
		_still = not _still
		AudioManager.play_ui_sound(AudioManager.ui_click))
	var sign_ := Control.new()                # two bars: stop; a triangle: go on
	sign_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sign_.draw.connect(func() -> void:
		if _still:
			sign_.draw_colored_polygon(PackedVector2Array([Vector2(48, 36), Vector2(90, 60), Vector2(48, 84)]), Kit.GREEN)
		else:
			for x: float in [44.0, 68.0]:
				sign_.draw_rect(Rect2(x, 38, 14, 46), Kit.GREEN))
	_stop.add_child(sign_)
	_stop.set_meta("sign", sign_)
	board.add_child(_stop)


func _thing(id: String, where: Vector2) -> Tile:
	return word_tile(id, where, Vector2(190, 132), TILE, Vector2(0.72, 0.60))


func _process(delta: float) -> void:
	super._process(delta)
	if _wheel == null:
		return
	if not _still and not _round_locked:
		_a += delta * 0.16
	_wheel.rotation = _a
	(_stop.get_meta("sign") as Control).queue_redraw()
	for i in _things.size():
		if is_instance_valid(_things[i]) and not _things[i].still:
			_things[i].put(CENTRE + Vector2.from_angle(_a + TAU * i / _things.size()) * FAR)


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	tile.still = true
	tile.hop()
	await hear(id)
	await wait(0.6)
