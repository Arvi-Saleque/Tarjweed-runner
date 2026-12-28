extends "res://scripts/learning/isles/mk_pick.gd"
## পানির পথ তৈরি করো (3.9) - the garden from above: the channel of stone from the mill has five holes. The murakkab one hears brings a piece of channel; it lies askew, and every touch
## turns it a quarter, until the way goes on. At the end a jug of water shows that the way is right. (Which stone fits is about water, not about the joining of letters.)

const CELL := 126.0
const FROM := Vector2(326, 232)
## The way, cell by cell, and which cells are holes.
const PATH: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 1), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(6, 1), Vector2i(6, 2), Vector2i(7, 2)]
const HOLES := [2, 5, 8, 11, 14]
var _field: Control
var _laid := 0
var _askew := 0                          # quarter turns the piece lies wrong
var _turning := false
var _spin := 0.0
var _run := 0.0                          # how far the water of the jug has come


func _ready() -> void:
	game_title = "পানির পথ"
	first_line = "mk_canal"
	task_text = "শুনে ঠিকটা ছোঁও"
	spots.assign([Vector2(MID + 340, 780), Vector2(MID, 780), Vector2(MID - 340, 780)])
	super._ready()


func _build_board() -> void:
	_field = Control.new()
	_field.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_field.draw.connect(_draw_field)
	board.add_child(_field)


func _process(delta: float) -> void:
	super._process(delta)
	if _field:
		_field.queue_redraw()


func _mid(k: int) -> Vector2:
	return FROM + (Vector2(PATH[k]) + Vector2(0.5, 0.5)) * CELL


## Where a piece opens: the two ways out of cell k.
func _ends(k: int) -> Array[Vector2]:
	var a := Vector2(PATH[k - 1] - PATH[k]) if k > 0 else Vector2(-1, 0)
	var b := Vector2(PATH[k + 1] - PATH[k]) if k < PATH.size() - 1 else Vector2(1, 0)
	return [a, b]


func _taken(id: String, tile: Tile) -> void:
	shine(tile)
	name_it(id)
	for one in _things:
		if one != tile:
			create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	var k: int = HOLES[_laid]
	tile.still = true
	var go := tile.create_tween().set_parallel()
	go.tween_property(tile, "position", _mid(k) - tile.size * 0.5, 0.6).set_trans(Tween.TRANS_CUBIC)
	go.tween_property(tile, "scale", Vector2.ONE * 0.3, 0.6)
	go.tween_property(tile, "modulate:a", 0.0, 0.2).set_delay(0.45)
	await go.finished
	if not is_inside_tree():
		return
	AudioManager.play_impact()
	var straight := is_equal_approx(_ends(k)[0].dot(_ends(k)[1]), -1.0)
	_askew = 1 if straight else [1, 2, 3][_laid % 3]
	_spin = 0.0
	_turning = true
	task("ছুঁয়ে ঘোরাও")
	_doel.call("say", "mk_turn_piece" if _round < 3 else "", "", 2.6)
	while _turning and is_inside_tree():
		await get_tree().process_frame
	if not is_inside_tree():
		return
	_laid += 1
	joy(_mid(k))
	await wait(0.7)
	if _round == rounds_total:
		_doel.call("say", "mk_jug", "", 2.8)
		var pour := create_tween()
		pour.tween_property(self, "_run", 1.0, 3.6)
		await pour.finished
		joy(_mid(PATH.size() - 1))
		await say("mk_canal_done", 2.8)


func _input(event: InputEvent) -> void:
	if not _turning or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if at_.distance_to(_mid(HOLES[_laid])) > CELL * 0.9 or _spin > 0.0:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_spin = 0.001
	var go := create_tween()
	go.tween_property(self, "_spin", 1.0, 0.22)
	go.tween_callback(func() -> void:
		_spin = 0.0
		_askew = (_askew + 3) % 4
		var straight := is_equal_approx(_ends(HOLES[_laid])[0].dot(_ends(HOLES[_laid])[1]), -1.0)
		if _askew == 0 or straight and _askew == 2:
			AudioManager.play_impact()
			_turning = false)


func _piece(k: int, turn: float, lift: float = 0.0) -> void:
	var c := _mid(k) - Vector2(0, lift)
	var half := CELL * 0.5
	var ends := _ends(k)
	var a := c + ends[0].rotated(turn) * half
	var b := c + ends[1].rotated(turn) * half
	var line := PackedVector2Array()
	for i in 9:                              # (a bend is round)
		var f := i / 8.0
		line.append(a.lerp(c, f).lerp(c.lerp(b, f), f))
	for one: Array in [[Color("7F858C"), 84.0], [Color("B9BEC2"), 74.0], [Color("8A6A42"), 46.0]]:
		_field.draw_polyline(line, one[0], one[1], true)


func _draw_field() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("C79A62")
	box.border_color = Color("8C6A33")
	box.set_border_width_all(10)
	box.set_corner_radius_all(30)
	_field.draw_style_box(box, Rect2(FROM - Vector2(20, 14), Vector2(8, 3) * CELL + Vector2(40, 28)))
	for k in 24:                             # cracks and withered plants
		var p := FROM + Vector2(fmod(k * 173.0, 980.0) + 14.0, fmod(k * 97.0, 350.0) + 16.0)
		_field.draw_line(p, p + Vector2(22, 9).rotated(k * 1.3), Color("A67C48"), 3.0, true)
	for k in PATH.size():
		var hole := HOLES.find(k)
		if hole < 0 or hole < _laid:
			_piece(k, 0.0)
		elif hole == _laid:
			var r := Rect2(_mid(k) - Vector2.ONE * CELL * 0.44, Vector2.ONE * CELL * 0.88)
			_field.draw_rect(r, Color("9A7040"))
			if _turning:
				_piece(k, (_askew - smoothstep(0.0, 1.0, _spin)) * PI * 0.5, 6.0)
			_field.draw_rect(r.grow(3.0 + 3.0 * sin(_clock * 4.0)), Color("FFE08A"), false, 7.0)
		else:
			_field.draw_rect(Rect2(_mid(k) - Vector2.ONE * CELL * 0.44, Vector2.ONE * CELL * 0.88), Color("9A7040"))
	if _run > 0.0:                           # the water of the jug
		var line := PackedVector2Array()
		var far := _run * PATH.size()
		for k in PATH.size():
			var ends := _ends(k)
			var c := _mid(k)
			for i in 5:
				var f := i / 5.0
				if k + f <= far:
					line.append((c + ends[0] * CELL * 0.5).lerp(c, f).lerp(c.lerp(c + ends[1] * CELL * 0.5, f), f))
		if line.size() > 1:
			_field.draw_polyline(line, Color("2B9CC4"), 38.0, true)
			_field.draw_polyline(line, Color("7FDCEF"), 22.0, true)


func right_move() -> Array:
	if _turning:
		return ["tap", _mid(HOLES[_laid]), Vector2.ZERO]
	return super.right_move()
