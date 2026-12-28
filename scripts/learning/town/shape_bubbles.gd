extends "res://scripts/learning/town/shape_build.gd"
## বুদবুদের অভিযান (2.11) - great bubbles rise out of the fountain, in each a tablet with a face. The right one is popped, and its tablet falls into the box.
## A bubble never flies away for good; the small empty ones may be popped as well, just for joy.

const BUBBLE := preload("res://assets/premium/ui/play/T_TownBubble.webp")
const BOX := preload("res://assets/premium/ui/play/T_TownBox.webp")
const WELL := Vector2(800, 430)        # out of the fountain
const BIG := 244.0

var _small: Array = []                 # [at, r, pace]
var _air: Control
var _born := 0.0
var _t := 0.0
var _box: TextureRect


func _ready() -> void:
	game_title = "বুদবুদের অভিযান"
	kinds = ["room", "who"]
	first_line = "sh_bubbles"
	answer_size = Vector2(BIG, BIG)
	show_at = Vector2(830, 322)
	show_size = 160.0
	gap = 340.0
	tray_at = Rect2(420, 460, 820, 220)     # (no tray is drawn: here they float)
	super._ready()


func _build_board() -> void:
	_air = Control.new()
	_air.position = Vector2(-120, 200)
	_air.size = Vector2(1840, 740)
	_air.gui_input.connect(_on_air)
	_air.draw.connect(_draw_air)
	board.add_child(_air)
	for i in 9:
		_small.append([Vector2(randf_range(100, 1740), randf_range(60, 700)), randf_range(16, 34), randf_range(24, 60)])
	_box = add_picture(BOX, Rect2(730, 706, 214, 187))


func _thing_with(item: String, _i: int) -> Tile:
	var tile := Tile.new().setup(BUBBLE, answer_size)
	tile.item = item
	var plate := add_picture(TILE, Rect2((answer_size - Vector2(150, 150)) * 0.5, Vector2(150, 150)), tile)
	tile.move_child(plate, 0)
	tile.letter = make_letter(letter_text(item), answer_size * 0.5, Vector2(100, 86), Kit.INK)
	tile.add_child(tile.letter)
	tile.move_child(tile.picture, -1)       # (the skin of the bubble lies over its tablet; its middle is clear)
	return tile


func _start_round(question: Dictionary) -> void:
	super(question)
	for tile in _answers:
		tile.carries = false
	_born = 0.0
	create_tween().tween_property(self, "_born", 1.0, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_process(0.0)


func _grow(i: int, from: Vector2) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	joy(from)
	var plate := new_tile(str(_current["correct"]), from, 150.0)
	plate.still = true
	var fall := create_tween()
	fall.tween_property(plate, "scale", Vector2.ONE * 1.12, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fall.tween_interval(0.25)
	fall.tween_property(plate, "position", Vector2(837, 780) - plate.size * 0.5, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	fall.parallel().tween_property(plate, "scale", Vector2.ONE * 0.4, 0.45)
	fall.tween_callback(func() -> void:
		AudioManager.play_impact()
		plate.queue_free()
		_box.pivot_offset = Vector2(107, 187)
		_box.scale = Vector2(1.08, 0.92)
		create_tween().tween_property(_box, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))


func _on_air(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	for one: Array in _small:
		if (one[0] as Vector2).distance_to(event.position) < float(one[1]) + 26.0:
			one[0] = Vector2(randf_range(100, 1740), 780.0)
			AudioManager.play_ui_sound(AudioManager.ui_click)
			return


func _draw_air() -> void:
	for one: Array in _small:
		var r: float = one[1]
		_air.draw_texture_rect(BUBBLE, Rect2((one[0] as Vector2) - Vector2(r, r), Vector2(r, r) * 2.0), false)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _air == null:
		return
	for one: Array in _small:
		one[0] += Vector2(16.0 * sin(_t + float(one[2])), -float(one[2])) * delta
		if (one[0] as Vector2).y < -40.0:
			one[0] = Vector2(randf_range(100, 1740), 790.0)
	_air.queue_redraw()
	for k in _answers.size():
		var tile := _answers[k]
		if not is_instance_valid(tile) or tile.item in FORMS:
			continue
		var there := tile.home + Vector2(9.0 * sin(_t * 0.8 + k * 2.0), 13.0 * sin(_t * 1.1 + k * 1.7))
		tile.position = (WELL - tile.size * 0.5).lerp(there, _born)
		if _born < 1.0:
			tile.scale = Vector2.ONE * lerpf(0.12, 1.0, _born)


func right_move() -> Array:
	return super() if _born >= 1.0 else ["", Vector2.ZERO, Vector2.ZERO]
