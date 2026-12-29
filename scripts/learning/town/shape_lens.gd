extends "res://scripts/learning/town/shape_game.gd"
## ছোট্ট গোয়েন্দা (2.9) - on the seal maker's table lie an old map and things with seals on them. From afar the letters are only a shadow: the child
## leads the glass over them, and in the glass the letter stands large and clear. When it is the one Doel has named, a touch takes it.

const WOOD := preload("res://assets/premium/ui/play/T_WoodBed.webp")
const PAPER := preload("res://assets/premium/ui/play/T_PaperBed.webp")
const WAX := preload("res://assets/premium/ui/play/T_TownWax.webp")
const GLASS := preload("res://assets/premium/ui/play/T_TownGlass.webp")
const LENS := Vector2(0.366, 0.378)     # the middle of the lens on the picture
const GLASS_SIZE := Vector2(410, 410)
const Table = preload("res://scripts/learning/town/shape_table.gd")
const SPOTS := [Vector2(470, 360), Vector2(740, 372), Vector2(1000, 392), Vector2(1200, 500), Vector2(890, 580), Vector2(590, 620), Vector2(760, 790)]
const REST := Vector2(1190, 770)       # where the glass lies between the rounds, clear of all seals


## Only the lens and the handle are the glass: what lies beside it can be touched.
class Glass extends Control:
	func _has_point(at: Vector2) -> bool:
		var eye := size * Vector2(0.366, 0.378)
		return at.distance_to(eye) < 138.0 or Geometry2D.get_closest_point_to_segment(at, eye + Vector2(95, 95), size * 0.98).distance_to(at) < 34.0


var _seals: Array[Tile] = []
var _glass: Control
var _big: Tile
var _under: Tile                       # the seal the glass stands over
var _asked: Array[String] = []
var _held := false
var _moved := 0.0
var _got: Array[TextureRect] = []


func _ready() -> void:
	game_title = "ছোট্ট গোয়েন্দা"
	super._ready()
	for form in ["medial", "final", "initial"]:
		for letter in letters.slice(0, 2):
			_asked.append(ListenManager.form_item(letter, form))
	_asked.shuffle()
	_asked = _asked.slice(0, 5)
	rounds_total = _asked.size()


func _under_head() -> bool:
	return true


func _build_board() -> void:
	add_picture(WOOD, Rect2(330, 222, 1000, 668))
	var map := add_picture(PAPER, Rect2(400, 268, 700, 480))
	map.rotation = -0.03
	var lines := Control.new()
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.draw.connect(_draw_map.bind(lines))
	map.add_child(lines)
	add_picture(preload("res://assets/premium/ui/play/T_TownLetter.webp"), Rect2(930, 470, 330, 205)).rotation = 0.09
	add_picture(preload("res://assets/premium/ui/rewards/R_compass.png"), Rect2(1090, 250, 150, 150))
	add_picture(preload("res://assets/premium/ui/rewards/R_town_kitab.png"), Rect2(360, 700, 180, 180))
	_glass = Glass.new()
	_glass.size = GLASS_SIZE
	_glass.mouse_filter = Control.MOUSE_FILTER_STOP
	_glass.gui_input.connect(_on_glass)
	board.add_child(_glass)
	_big = Tile.new().setup(WAX, Vector2(268, 268))
	_big.put(GLASS_SIZE * LENS)
	_big.still = true
	_big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glass.add_child(_big)
	add_picture(GLASS, Rect2(Vector2.ZERO, GLASS_SIZE), _glass)


## The old map on the parchment (700 x 480): a river, roads, houses, hills, no writing.
func _draw_map(on: Control) -> void:
	var ink := Color(0.45, 0.28, 0.13, 0.42)
	for side: float in [-9.0, 9.0]:
		var river := PackedVector2Array()
		for k in 40:
			var f := k / 39.0
			river.append(Vector2(40.0 + 620.0 * f, 330.0 - 190.0 * f + 38.0 * sin(f * 9.0) + side))
		on.draw_polyline(river, Color(0.24, 0.48, 0.56, 0.45), 4.0, true)
	for road: Array in [[Vector2(90, 90), Vector2(300, 170), Vector2(360, 400)], [Vector2(300, 170), Vector2(600, 380)]]:
		for i in road.size() - 1:
			on.draw_dashed_line(road[i], road[i + 1], ink, 4.0, 16.0)
	for at: Vector2 in [Vector2(90, 90), Vector2(150, 110), Vector2(360, 400), Vector2(410, 385), Vector2(600, 380)]:
		on.draw_rect(Rect2(at - Vector2(15, 12), Vector2(30, 24)), ink, false, 3.0)
		on.draw_polyline(PackedVector2Array([at + Vector2(-20, -12), at + Vector2(0, -30), at + Vector2(20, -12)]), ink, 3.0, true)
	for at: Vector2 in [Vector2(470, 80), Vector2(530, 66), Vector2(590, 84)]:
		on.draw_polyline(PackedVector2Array([at + Vector2(-34, 24), at + Vector2(0, -24), at + Vector2(34, 24)]), ink, 4.0, true)
	for w: float in [0.0, PI * 0.25]:
		for k in 4:
			var a := w + k * PI * 0.5
			on.draw_line(Vector2(210, 380), Vector2(210, 380) + Vector2.from_angle(a) * (44.0 if w == 0.0 else 26.0), ink, 4.0, true)
	on.draw_arc(Vector2(210, 380), 30.0, 0.0, TAU, 28, ink, 3.0, true)


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1], "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_seals)
	_busy = false
	_under = null
	_big.visible = false
	var item := str(question["correct"])
	var letter := ListenManager.base_id(item)
	var form := ListenManager.form_of(item)
	_retask({"initial": "শুরুর চেহারাটা খোঁজো", "medial": "মাঝের চেহারাটা খোঁজো", "final": "শেষের চেহারাটা খোঁজো"}[form])
	var items: Array[String] = [item]
	for f in ListenManager.real_forms(letter):
		if f != form:
			items.append(ListenManager.form_item(letter, f))
	for other in letters:
		if other != letter:
			items.append(ListenManager.form_item(other, form))
	items = items.slice(0, 5)
	items.shuffle()
	var spots := SPOTS.duplicate()
	spots.shuffle()
	for i in items.size():
		var seal := Tile.new().setup(WAX, Vector2(112, 112))
		seal.put(spots[i])
		seal.item = items[i]
		seal.letter = make_letter(letter_text(items[i]), Vector2(56, 56), Vector2(50, 44), Color(0.30, 0.22, 0.16, 0.20))
		seal.add_child(seal.letter)
		seal.pressed.connect(_look_at.bind(seal))
		board.add_child(seal)
		_seals.append(seal)
	_glass.move_to_front()
	create_tween().tween_property(_glass, "position", REST - GLASS_SIZE * LENS, 0.4).set_trans(Tween.TRANS_SINE)


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	if _round == 1 and not _round_missed and _clock - _round_started < 1.0:
		_doel.call("say", "sh_lens", "", 3.6)
		_doel.call("say_next", ROOM_ASKS[ListenManager.form_of(item)], "", 2.4)
		name_it(item)
		return
	ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.6)


## A touch on a seal brings the glass there.
func _look_at(seal: Tile) -> void:
	_glass.move_to_front()             # (a thing that is touched comes to the front: the glass stays over it)
	if _busy or _round_locked:
		return
	if seal == _under:
		_take()
		return
	_busy = true
	var go := create_tween()
	go.tween_property(_glass, "position", seal.middle() - GLASS_SIZE * LENS, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		_busy = false
		_see())


func _on_glass(event: InputEvent) -> void:
	if _round_locked or _busy:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		if (event as InputEventMouseButton).pressed:
			_held = true
			_moved = 0.0
		elif _held:
			_held = false
			if _moved < 18.0 and _under:
				_take()
	elif event is InputEventMouseMotion and _held:
		var way := (event as InputEventMouseMotion).relative
		_moved += way.length()
		if _moved >= 18.0:
			_glass.position = (_glass.position + way).clamp(Vector2(330, 222) - GLASS_SIZE * LENS, Vector2(1330, 890) - GLASS_SIZE * LENS)
			_see()


## What stands in the glass now.
func _see() -> void:
	var eye := _glass.position + GLASS_SIZE * LENS
	var near: Tile = null
	for seal in _seals:
		if seal.middle().distance_to(eye) < 78.0 and (near == null or seal.middle().distance_to(eye) < near.middle().distance_to(eye)):
			near = seal
	if near == _under and (near == null) == (not _big.visible):
		return
	_under = near
	_big.visible = near != null
	if near:
		_big.item = near.item
		if _big.letter:
			_big.letter.queue_free()
		_big.letter = make_letter(letter_text(near.item), _big.size * 0.5, _big.size * Vector2(0.50, 0.44), Kit.INK)
		_big.add_child(_big.letter)
		_big.hop()
		AudioManager.play_ui_sound(AudioManager.ui_click)


func _take() -> void:
	var item := str(_current["correct"])
	if _under.item != item:
		mark(item, false, _under.item)
		_big.shake()
		if ListenManager.base_id(_under.item) != ListenManager.base_id(item):
			name_it(_under.item)
			_doel.call("say", dots_line(), "", 2.4)
		else:
			_doel.call("say", "sh_look_arm", "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	name_it(item)
	joy(_glass.position + GLASS_SIZE * LENS)
	var print_ := add_picture(WAX, Rect2(_under.position, _under.size))     # (its print is kept at the right)
	var small := make_letter(letter_text(item), Vector2(56, 56), Vector2(56, 50), Kit.INK)
	print_.add_child(small)
	_got.append(print_)
	_under.visible = false
	var fly := create_tween()
	fly.tween_interval(0.8)
	fly.tween_property(print_, "position", Vector2(1362, 236 + 92 * (_got.size() - 1)), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	fly.tween_interval(0.5)
	fly.tween_callback(_round_done)


## (Nor on what is won already, at the right.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	out.append(Rect2(1355, 230, 120, 100.0 * _got.size()))
	return out


func _choice_control(item: String) -> Control:
	for seal in _seals:
		if seal.item == item:
			return seal if _under != seal else _glass
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var to := _choice_control(str(_current["correct"]))
	if to == null:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _glass.position + GLASS_SIZE * LENS if to == _glass else (to as Tile).middle(), Vector2.ZERO]
