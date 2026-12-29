extends "res://scripts/learning/isles/mk_check.gd"
## তারার চাবি (3.30) - the child builds the eighth part itself: the drawing in the blue book, the golden points under the press, the stones in the colour it chooses, the shaft with its teeth.
## The murakkab are those this child needs (Revision); why, is said to nobody. One may try as often as one likes.

const InventIsle = preload("res://scripts/learning/isles/invent_isle.gd")
const KITE := preload("res://assets/premium/ui/play/T_KeyKite.webp")
const STONE := preload("res://assets/premium/ui/play/T_KeyStone.webp")
const SHAFT := preload("res://assets/premium/ui/play/T_KeyShaft.webp")
const BOOK_ := preload("res://assets/premium/ui/play/T_TownBook.webp")
const HEAD := Vector2(800, 470)
## Told by the level: "plan", "frame", "gems" or "shaft".
var part := "plan"
var _show_key: Control
var _have := 0.0                          # how many of this part are there (points, stones; the shaft: 0 .. 1)
var _choosing := false
var _swatches: Array[Tile] = []
var _bowl: Array[Tile] = []
signal _chosen
signal _placed


func _ready() -> void:
	practice = true
	practice_line = "mk_key_" + part
	game_title = {"plan": "চাবির নকশা", "frame": "সোনালি কাঠামো", "gems": "তারার নকশা", "shaft": "চাবির শেষ অংশ"}[part]
	at = "workshop"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"memories_all": 1, "key": 0, "steps": 0, "alive": 0}
	super._build_scene()


func _build_board() -> void:
	super._build_board()
	_show_key = Control.new()
	_show_key.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_show_key.visible = false
	_show_key.draw.connect(_draw_key)
	board.add_child(_show_key)


func _points() -> float:
	return _have if part == "frame" else (0.0 if part == "plan" else 8.0)


func _stones() -> float:
	return _have if part == "gems" else (8.0 if part == "shaft" else 0.0)


## The key as far as it is built; on the page of the book the drawing of it.
func _draw_key() -> void:
	if part == "plan":
		_show_key.draw_texture_rect(BOOK_, Rect2(330, 250, 940, 560), false)
		var ink := Color("2B5C8A")
		for k in 8:                            # the star on the left page, point by point
			if k < 8.0 * clampf(_have * 1.6, 0.0, 1.0):
				_kite_line(Vector2(560, 520), k, ink)
		if _have > 0.62:                       # and the whole key on the right one
			for k in 8:
				_kite_line(Vector2(1030, 420), k, ink, 0.62)
			_show_key.draw_rect(Rect2(1022, 508, 16, 190), ink, false, 5.0)
			for y: float in [640.0, 676.0]:
				_show_key.draw_rect(Rect2(1038, y, 46, 14), ink, false, 5.0)
		return
	_show_key.draw_circle(HEAD, 262.0, Color(0.36, 0.12, 0.24, 0.92), true, -1.0, true)      # (a velvet cloth on the bench)
	_show_key.draw_arc(HEAD, 262.0, 0.0, TAU, 72, Color("E8A92B"), 9.0, true)
	if part == "shaft":
		var y := lerpf(330.0, 0.0, _have)
		_show_key.draw_texture_rect(SHAFT, Rect2(HEAD + Vector2(-52.0, 40.0 + y), Vector2(136, 286)), false)
	var hue: Color = InventIsle.GEMS[InventIsle.gem()]
	for k in 8:
		var turn := TAU * k / 8.0
		var size_ := Vector2(84, 213) if part != "shaft" else Vector2(62, 157)
		_show_key.draw_set_transform(HEAD - (Vector2.ZERO if part != "shaft" else Vector2(0, 60)), turn)
		var f := clampf(_stones() - k, 0.0, 1.0)
		if f > 0.0:
			_show_key.draw_texture_rect(STONE, Rect2(-size_.x * 0.5, -size_.y - 4.0 - 40.0 * (1.0 - f), size_.x, size_.y), false, Color(hue.lightened(0.18), f))
		f = clampf(_points() - k, 0.0, 1.0)
		if f > 0.0:
			_show_key.draw_texture_rect(KITE, Rect2(-size_.x * 0.5, -size_.y - 4.0, size_.x, size_.y), false, Color(1, 1, 1, f))
		else:
			_show_key.draw_polyline(PackedVector2Array([Vector2(0, -30), Vector2(-36, -92), Vector2(0, -186), Vector2(36, -92), Vector2(0, -30)]), Color(1, 1, 1, 0.22), 4.0, true)
	_show_key.draw_set_transform(Vector2.ZERO)
	_show_key.draw_circle(HEAD - (Vector2.ZERO if part != "shaft" else Vector2(0, 60)), 26.0, Color("E8A92B"), true, -1.0, true)
	_show_key.draw_circle(HEAD - (Vector2(3, 3) if part != "shaft" else Vector2(3, 63)), 17.0, Color("FFE08A"), true, -1.0, true)


func _kite_line(c: Vector2, k: int, ink: Color, s := 1.0) -> void:
	var a := -PI * 0.5 + TAU * k / 8.0
	var p := func(t: float, q: float) -> Vector2: return c + Vector2.from_angle(t) * q * s
	_show_key.draw_polyline(PackedVector2Array([p.call(a, 24.0), p.call(a + 0.39, 70.0), p.call(a, 134.0), p.call(a - 0.39, 70.0), p.call(a, 24.0)]), ink, 5.0, true)


func _grow(to: float, seconds: float) -> void:
	await create_tween().tween_method(func(f: float) -> void:
		_have = f
		_show_key.queue_redraw(), _have, to, seconds).set_trans(Tween.TRANS_SINE).finished


func _right_one(_tile: Tile) -> void:
	await wait(0.6)
	if not is_inside_tree():
		return
	for one: Control in [_paper] + _show + _tiles:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.25)
	_show_key.visible = true
	_show_key.queue_redraw()
	var last := _round == rounds_total
	_doel.call("hush")                     # (her question is answered)
	match part:
		"plan":
			task("নকশাটা দেখো")
			AudioManager.play_ui_sound(AudioManager.ui_sparkle)
			await _grow(float(_round) / rounds_total, 1.4)
			await wait(1.2)
		"frame":
			task("হাতল ঘুরিয়ে চাপ দাও")
			if _round == 1:
				_doel.call("say", "mk_key_press", "", 2.6)
			await crank(2, Vector2(1290, 700), func(_f: float) -> void: AudioManager.play_impact())
			if is_inside_tree():
				await _grow(8.0 * _round / rounds_total, 0.7)
				await wait(0.9)
		"gems":
			if _round == 1:
				await _choose()
			await _place_stones(8 / rounds_total)
		"shaft":
			task("চাবিটা জুড়ছে")
			await _grow(float(_round) / rounds_total, 1.0)
			AudioManager.play_impact()
			await wait(0.8)
	if not is_inside_tree():
		return
	task("সুন্দর হয়েছে!")
	if last:
		joy(HEAD)
		if part == "shaft":
			await say("c30_pretty", 3.2)
			await say("c30_yours", 3.2)
		else:
			await say("mk_key_%s_done" % part, 2.6)
	# (it stays on the bench until the next question: there is never an empty workshop under words that tell to do something)


## Which stones? Three colours; the island keeps the choice, and the great book is opened with it.
func _choose() -> void:
	task("পাথরের রং বেছে নাও")
	_doel.call("say", "mk_key_colour", "", 2.8)
	_choosing = true
	var names := InventIsle.GEMS.keys()
	for i in names.size():
		var tile := Tile.new().setup(CHIP, Vector2(180, 180))
		tile.put(Vector2(MID + (1 - i) * 230.0, 806))
		var stone := add_picture(STONE, Rect2(58, 26, 62, 128), tile)
		stone.modulate = (InventIsle.GEMS[names[i]] as Color).lightened(0.18)
		tile.pressed.connect(func() -> void:
			if _choosing:
				_choosing = false
				SaveManager.set_setting(InventIsle.GEM_KEY, names[i])
				SaveManager.save_now()
				AudioManager.play_ui_sound(AudioManager.ui_sparkle)
				_chosen.emit())
		board.add_child(tile)
		_swatches.append(tile)
	await _chosen
	clear(_swatches)
	_doel.call("hush")


## The next stones lie in the bowl; a touch (or the hand) brings each to its place in the star.
func _place_stones(many: int) -> void:
	task("পাথর বসাও")
	for i in many:
		var tile := Tile.new().setup(CHIP, Vector2(150, 150))
		tile.put(Vector2(1290 + 0.0, 440 + 170.0 * i))
		var stone := add_picture(STONE, Rect2(50, 22, 50, 106), tile)
		stone.modulate = (InventIsle.GEMS[InventIsle.gem()] as Color).lightened(0.18)
		tile.carries = true
		tile.pressed.connect(_set_stone.bind(tile))
		tile.dropped.connect(func(_at: Vector2) -> void: _set_stone(tile))
		board.add_child(tile)
		_bowl.append(tile)
	while not _bowl.is_empty() and is_inside_tree():
		await _placed
	task("সুন্দর হয়েছে!")
	await wait(0.4)


func _set_stone(tile: Tile) -> void:
	if not _bowl.has(tile) or tile.still:
		return
	tile.still = true
	var to := HEAD + Vector2.from_angle(-PI * 0.5 + TAU * floorf(_have) / 8.0) * 110.0
	var fly := tile.create_tween().set_parallel()
	fly.tween_property(tile, "position", to - tile.size * 0.5, 0.35).set_trans(Tween.TRANS_CUBIC)
	fly.tween_property(tile, "modulate:a", 0.0, 0.15).set_delay(0.25)
	await fly.finished
	if not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_release)
	await _grow(floorf(_have) + 1.0, 0.2)
	_bowl.erase(tile)
	tile.queue_free()
	_placed.emit()


func _start_round(question: Dictionary) -> void:
	_paper.modulate.a = 1.0
	_show_key.visible = false
	super._start_round(question)


func right_move() -> Array:
	if is_instance_valid(crank_handle):
		return crank_move()
	if _choosing and not _swatches.is_empty():
		return ["tap", _swatches[0].middle(), Vector2.ZERO]
	for tile in _bowl:
		if is_instance_valid(tile) and not tile.still:
			return ["tap", tile.middle(), Vector2.ZERO]
	return super.right_move()
