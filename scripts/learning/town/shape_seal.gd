extends "res://scripts/learning/town/shape_build.gd"
## নিজের সিলমোহর (2.9) - first the child chooses its wax. Then Doel names a face, the child takes the seal that carries it, and presses it into the
## soft wax itself: the print stands there, always the right way round. The last seal is its own and is kept ("my_seal").

const HEAD := preload("res://assets/premium/ui/play/T_TownSealhead.webp")
const SHEET := preload("res://assets/premium/ui/play/T_TownLetter.webp")
const BLANKS := [preload("res://assets/premium/ui/play/T_TownWaxblank.webp"), preload("res://assets/premium/ui/play/T_TownWaxblankB.webp"), preload("res://assets/premium/ui/play/T_TownWaxblankC.webp")]
const PRINTS := [preload("res://assets/premium/ui/play/T_TownWax.webp"), preload("res://assets/premium/ui/play/T_TownWaxB.webp"), preload("res://assets/premium/ui/play/T_TownWaxC.webp")]
const KEY := "my_seal"

var _colour := -1
var _pots: Array[Tile] = []
var _wax: Tile
var _hold: Tile                        # the seal in the hand, over the wax
var _waits := false
var _made: Array[Control] = []
var _t := 0.0


func _ready() -> void:
	game_title = "নিজের সিলমোহর"
	rounds = 4
	kinds = ["room"]
	answer_art = HEAD
	answer_size = Vector2(118, 193)
	letter_at = Vector2(0.5, 0.708)
	letter_room = Vector2(0.52, 0.27)
	gap = 230.0
	first_line = ""
	super._ready()


func _build_thing() -> void:
	add_picture(SHEET, Rect2(470, 262, 720, 400))
	for i in 3:
		var pot := Tile.new().setup(BLANKS[i], Vector2(190, 190))
		pot.put(Vector2(830 + 230 * (1 - i), 460))
		pot.pressed.connect(_choose.bind(i))
		board.add_child(pot)
		_pots.append(pot)
	_wax = Tile.new().setup(BLANKS[0], Vector2(250, 250))
	_wax.put(Vector2(830, 470))
	_wax.visible = false
	_wax.pressed.connect(_press_down)
	board.add_child(_wax)
	if not just.is_empty():                # (the little adventure is short: the wax is there already)
		_colour = randi() % 3
		_wax.visible = true
		for pot in _pots:
			pot.visible = false


func _start_round(question: Dictionary) -> void:
	super(question)
	_waits = false
	if _wax.letter:
		_wax.letter.queue_free()
		_wax.letter = null
	if _colour < 0:
		_busy = true
		_retask("মোমের রং বাছো")
		for tile in _answers:
			tile.visible = false
		return
	_wax.picture.texture = BLANKS[_colour]
	_wax.modulate.a = 1.0
	_melt()


## Warm wax drips on the sheet, drop by drop, and runs together to a round pool.
func _melt() -> void:
	var ink: Color = [Color("C22B2B"), Color("2F5FC0"), Color("1F8A5B")][_colour]
	_wax.scale = Vector2.ONE * 0.12
	var pool := create_tween()
	for k in 3:
		pool.tween_callback(func() -> void:
			var drop := Control.new()
			drop.mouse_filter = Control.MOUSE_FILTER_IGNORE
			drop.position = _wax.middle() - Vector2(0, 230)
			drop.draw.connect(func() -> void:
				drop.draw_circle(Vector2.ZERO, 17.0, ink, true, -1.0, true)
				drop.draw_colored_polygon(PackedVector2Array([Vector2(-15, -8), Vector2(0, -44), Vector2(15, -8)]), ink)
				drop.draw_circle(Vector2(-5, -4), 5.0, Color(1, 1, 1, 0.6), true, -1.0, true))
			board.add_child(drop)
			var fall := create_tween()
			fall.tween_property(drop, "position:y", _wax.middle().y, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			fall.tween_callback(drop.queue_free))
		pool.tween_interval(0.26)
		pool.tween_property(_wax, "scale", Vector2(1.06, 0.96) * [0.45, 0.75, 1.0][k], 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pool.tween_property(_wax, "scale", Vector2.ONE, 0.15)


func _ask_again() -> void:
	if _colour < 0:
		ask("sh_seal_wax", "", 2.8)
	elif _waits:
		ask("sh_seal_press", "", 2.6)
	else:
		super()


func _choose(i: int) -> void:
	if _colour >= 0:
		return
	_colour = i
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	var gone := create_tween().set_parallel()
	for k in 3:
		if k != i:
			gone.tween_property(_pots[k], "modulate:a", 0.0, 0.3)
	gone.tween_property(_pots[i], "position", Vector2(830, 470) - _pots[i].size * 0.5, 0.4).set_trans(Tween.TRANS_SINE)
	gone.chain().tween_callback(func() -> void:
		for pot in _pots:
			pot.visible = false
		_wax.visible = true
		_wax.picture.texture = BLANKS[_colour]
		_melt()
		_busy = false
		_round_started = _clock
		_retask({"initial": "শুরুর সিলটা নাও", "medial": "মাঝের সিলটা নাও", "final": "শেষের সিলটা নাও"}[ListenManager.form_of(str(_current["correct"]))])
		for tile in _answers:
			tile.visible = true
			tile.hop()
		_ask_again())


func _grow(_i: int, from: Vector2) -> void:
	hold = true
	_hold = send(str(_current["correct"]), from, _wax.middle() + Vector2(0, -150), 1.25, func(_tile: Tile) -> void:
		_waits = true
		_retask("মোমের উপর চাপ দাও")
		_ask_again())


func _press_down() -> void:
	if not _waits:
		return
	_waits = false
	var item := str(_current["correct"])
	var at := _wax.middle() + Vector2(0, -52) - _hold.size * 0.5
	var go := create_tween()
	go.tween_property(_hold, "position", at, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		_wax.scale = Vector2(1.12, 0.94)
		create_tween().tween_property(_wax, "scale", Vector2.ONE, 0.3)
		_wax.picture.texture = PRINTS[_colour]
		_wax.letter = make_letter(letter_text(item), _wax.size * 0.5, _wax.size * Vector2(0.46, 0.40), Kit.INK)
		_wax.add_child(_wax.letter))
	go.tween_interval(0.35)
	go.tween_property(_hold, "position", at + Vector2(0, -210), 0.4).set_trans(Tween.TRANS_SINE)
	go.parallel().tween_property(_hold, "modulate:a", 0.0, 0.4)
	go.tween_callback(func() -> void:
		_hold.queue_free()
		name_it(item)
		joy(_wax.middle()))
	go.tween_interval(1.1)
	go.tween_callback(func() -> void:
		var copy := add_picture(PRINTS[_colour], Rect2(_wax.position, _wax.size))
		copy.add_child(make_letter(letter_text(item), _wax.size * 0.5, _wax.size * Vector2(0.46, 0.40), Kit.INK))
		_wax.modulate.a = 0.0
		var side := create_tween()
		side.tween_property(copy, "position", Vector2(1235, 214 + 112 * _made.size()), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
		side.parallel().tween_property(copy, "scale", Vector2.ONE * 0.44, 0.5)
		_made.append(copy)
		if _built == rounds_total:
			if just.is_empty():            # (the child's own seal is the one of 2.9)
				SaveManager.set_setting(KEY, {"item": item, "wax": _colour})
				_doel.call("say", "sh_seal_mine", "", 2.8))
	go.tween_interval(0.7 if _built < rounds_total else 2.6)
	go.tween_callback(_round_done)


## (Nor on what is won already, at the right.)
func _word_rects() -> Array[Rect2]:
	var out := super._word_rects()
	out.append(Rect2(1300, 280, 130, 112.0 * _made.size()))
	return out


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _wax:
		_wax.glow = 0.6 + 0.4 * sin(_t * 4.0) if _waits else 0.0
		_wax.queue_redraw()


func right_move() -> Array:
	if _colour < 0 and _round == 1 and not _pots.is_empty():
		return ["tap", _pots[1].middle(), Vector2.ZERO]
	if _waits:
		return ["tap", _wax.middle(), Vector2.ZERO]
	return super()
