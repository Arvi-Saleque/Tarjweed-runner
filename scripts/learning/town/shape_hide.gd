extends "res://scripts/learning/town/shape_build.gd"
## লুকোচুরি (2.19) - the six friends play hide and seek in the library. A thing giggles: the clock, the box, the lantern, the steps, the curtain, the globe. The child
## touches it, three scrolls jump out, and the one that is called is the friend; the others were only peeping. The found one sits down at its place.

const PALS := [preload("res://assets/premium/ui/play/T_TownPalA.webp"), preload("res://assets/premium/ui/play/T_TownPalB.webp"), preload("res://assets/premium/ui/play/T_TownPalC.webp"),
	preload("res://assets/premium/ui/play/T_TownPalD.webp"), preload("res://assets/premium/ui/play/T_TownPalE.webp"), preload("res://assets/premium/ui/play/T_TownPalF.webp")]
const SIX: Array[String] = ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]
## [picture, size]: they stand in one row; below them is the shelf where the found friends sit.
const PLACES := [
	[preload("res://assets/premium/ui/play/T_TownClock.webp"), Vector2(168, 184)], [preload("res://assets/premium/ui/play/T_TownBox.webp"), Vector2(188, 165)],
	[preload("res://assets/premium/ui/play/T_TownBluelamp.webp"), Vector2(130, 181)], [preload("res://assets/premium/ui/play/T_TownStairs.webp"), Vector2(172, 187)],
	[preload("res://assets/premium/ui/play/T_TownCurtain.webp"), Vector2(155, 186)], [preload("res://assets/premium/ui/play/T_TownStarglobe.webp"), Vector2(148, 185)],
]
const PLANK := preload("res://assets/premium/ui/play/T_TownPlank.webp")
const SHELF_Y := 642.0
const SEAT := Vector2(140, 200)

var _places: Array[Tile] = []
var _open := false
var _t := 0.0
var _found: Array[Tile] = []           # the friends that sit on the shelf (or in the train)


func _ready() -> void:
	if game_title.is_empty():               # (the train and the stage have their own)
		game_title = "লুকোচুরি"
	rounds = 6
	kinds = ["room"]
	first_line = "sh_hide"
	hides = ["town_scrolls"]
	answer_size = Vector2(155, 221)
	letter_at = Vector2(0.5, 0.73)
	letter_room = Vector2(0.50, 0.28)
	tray_at = Rect2(420, 686, 820, 200)
	gap = 270.0
	super._ready()
	_plan = _six_plan(0)


## Every friend once; alone and at the end take turns.
func _six_plan(first: int) -> Array:
	var out: Array = []
	var six := SIX.duplicate()
	six.shuffle()
	for i in 6:
		out.append(["room", six[i] if (SIX.find(six[i]) + first) % 2 == 0 else ListenManager.form_item(six[i], "final")])
	return out


static func colour_of(letter: String) -> int:
	var i := SIX.find(ListenManager.base_id(letter))
	return i if i >= 0 else absi(letter.hash()) % 6


func _thing_with(item: String, i: int) -> Tile:
	answer_art = PALS[colour_of(item)]
	return super(item, i)


func _build_board() -> void:
	for i in PLACES.size():
		var one: Array = PLACES[i]
		var place_ := Tile.new().setup(one[0], one[1])
		place_.position = Vector2(_column(i), 408.0) - Vector2((one[1] as Vector2).x * 0.5, (one[1] as Vector2).y)
		place_.home = place_.position
		place_.pivot_offset = Vector2((one[1] as Vector2).x * 0.5, (one[1] as Vector2).y)
		place_.pressed.connect(_look_behind.bind(i))
		board.add_child(place_)
		_places.append(place_)
	for i in 6:                            # who is still missing: six pale shadows on a shelf
		add_picture(PALS[i], Rect2(Vector2(_column(i), SHELF_Y) - SEAT * Vector2(0.5, 1.0), SEAT)).modulate = Color(0.10, 0.05, 0.02, 0.42)
	add_picture(PLANK, Rect2(200, SHELF_Y - 8.0, 1260, 24))


func _column(i: int) -> float:
	return MID + 530.0 - 212.0 * i


func _start_round(question: Dictionary) -> void:
	super(question)
	_open = false
	_retask("কে হাসে? ছুঁয়ে দেখো")
	for tile in _answers:
		tile.visible = false
		tile.carries = false


func _ask_again() -> void:
	if _open:
		super()
	else:
		_doel.call("say", first_line if _round == 1 else "sh_hide_who", "", 3.0)


func _look_behind(i: int) -> void:
	if _busy or _round_locked or _open:
		return
	var there := _places[i]
	if i != _round - 1:
		there.shake()
		return
	_open = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	there.hop()
	var item := str(_current["correct"])
	_retask({"isolated": "একা চেহারাটা খোঁজো", "final": "শেষের চেহারাটা খোঁজো"}[ListenManager.form_of(item)])
	for tile in _answers:
		var to := tile.position
		tile.visible = true
		tile.position = there.middle() - tile.size * 0.5
		tile.scale = Vector2.ONE * 0.3
		var out := create_tween()
		out.tween_property(tile, "position", to, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		out.parallel().tween_property(tile, "scale", Vector2.ONE, 0.55)
	_round_started = _clock
	super._ask_again()


func _grow(i: int, from: Vector2) -> void:
	send(str(_current["correct"]), from, Vector2(_column(i), SHELF_Y - SEAT.y * 0.5), SEAT.x / answer_size.x, func(tile: Tile) -> void:
		joy(tile.middle())
		_sit(tile))


## A friend that has found its place: it jumps for joy, and from then on it sways a little.
func _sit(tile: Tile) -> void:
	_found.append(tile)
	_jump(tile)


func _jump(tile: Tile) -> void:
	var up := create_tween()
	var foot := tile.position.y
	for h: float in [34.0, 16.0]:
		up.tween_property(tile, "position:y", foot - h, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(tile, "position:y", foot, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _all_done() -> float:
	var on := create_tween()
	on.tween_interval(1.4)
	on.tween_callback(func() -> void: _doel.call("say", "sh_hide_done", "", 2.8))
	for i in 6:                              # all six are there: one after the other jumps
		on.tween_callback(func() -> void:
			if i < _found.size():
				_jump(_found[i]))
		on.tween_interval(0.14)
	return 2.6


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for i in _places.size():
		var calls := i == _round - 1 and not _open and not _round_locked
		_places[i].glow = 0.7 + 0.3 * sin(_t * 5.0) if calls else 0.0
		if calls:
			_places[i].rotation = 0.045 * sin(_t * 13.0) * maxf(0.0, sin(_t * 2.0))
		_places[i].queue_redraw()
	for k in _found.size():
		_found[k].rotation = 0.045 * sin(_t * 2.4 + k * 1.3)


func _choice_control(item: String) -> Control:
	return super(item) if _open else (_places[_round - 1] if _round > 0 and _places.size() >= _round else null)


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return super() if _open else ["tap", _places[_round - 1].middle(), Vector2.ZERO]
