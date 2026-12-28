extends "res://scripts/learning/town/shape_build.gd"
## জ্ঞানের চাকা (2.24, final check 2 of 4) - the great wheel has a field for every quarter of the town. The child turns it; it comes to rest at a quarter where it has not been yet
## (each comes once, nothing is luck), and a question comes from there, with the letters that were learned there.

const WHEEL := preload("res://assets/premium/ui/play/T_TownFeastwheel.webp")
const STAND := preload("res://assets/premium/ui/play/T_TownWheelstand.webp")
const Keys = preload("res://scripts/learning/town/town_keys.gd")
const HAND := preload("res://assets/premium/ui/play/T_TownPointer.webp")
const AT := Vector2(610, 440)
const FIELDS := [["town_boat", ["02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha"], "room"], ["town_kitab", ["12_sin", "13_shin", "05_jim", "03_ta"], "who"], ["pot", ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain"], "room"],
	["town_wheel", ["20_fa", "21_qaf"], "where"], ["town_skytube", ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"], "room"], ["library", ["22_kaf", "24_mim", "27_ha", "28_ya", "29_hamza"], "who"]]

var _wheel: Control
var _order := [0, 1, 2, 3, 4, 5]
var _turn := 0.0
var _spun := false
var _spinning := false
var _handle: Tile
var _shown: TextureRect
var _name: Control                     # the name of the quarter the wheel has stopped at
var _t := 0.0


func _ready() -> void:
	game_title = "জ্ঞানের চাকা"
	assessment = true
	rounds = 6
	first_line = "sh_wheel6"
	show_at = Vector2(1080, 396)
	show_size = 186.0
	super._ready()
	_order.shuffle()
	_plan.clear()
	for k: int in _order:
		var items: Array[String] = []
		for letter: String in FIELDS[k][1]:
			for form in ListenManager.real_forms(letter):
				items.append(ListenManager.form_item(letter, form))
		items.shuffle()
		items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
		_plan.append([FIELDS[k][2] if ListenManager.base_id(items[0]) != "29_hamza" else "who", items[0]])


func _build_thing() -> void:
	add_picture(STAND, Rect2(AT.x - 190, AT.y + 10, 380, 232))
	_wheel = Control.new()
	_wheel.position = AT
	_wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_wheel)
	add_picture(WHEEL, Rect2(-226, -226, 452, 452), _wheel)
	for i in 6:
		var icon := add_picture(CHIP, Rect2(0, 0, 124, 124), _wheel)      # (a white plate behind every sign, so it reads on its field)
		icon.name = "Icon%d" % i
		icon.pivot_offset = Vector2(62, 62)
		add_picture(load("res://assets/premium/ui/rewards/R_%s.png" % FIELDS[i][0]), Rect2(17, 17, 90, 90), icon).name = "Sign"
	add_picture(HAND, Rect2(AT.x - 36, AT.y - 262, 72, 66))
	_handle = new_tile("", Vector2(1080, 560), 150.0, CHIP)
	add_picture(preload("res://assets/premium/ui/play/T_TownCrank.webp"), Rect2(27, 27, 96, 96), _handle)
	_handle.pressed.connect(_spin)


func _start_round(question: Dictionary) -> void:
	super(question)
	_spun = false
	_spinning = false
	for tile in _answers:
		tile.visible = false
	if is_instance_valid(_face):
		_face.visible = false
	if is_instance_valid(_shown):
		_shown.queue_free()
	if is_instance_valid(_name):
		_name.queue_free()
	_handle.visible = true
	_retask("হাতল ছুঁয়ে চাকা ঘোরাও")


func _ask_again() -> void:
	if _spun:
		super()
	else:
		_doel.call("say", "sh_wheel6" if _round == 1 else "sh_wheel6_more", "", 3.0)


## (Field i has its middle at i sixths round, the first at the top.)
func _spin() -> void:
	if _spun or _spinning or _busy or _round_locked:
		return
	_spinning = true
	var i: int = _order[_round - 1]
	var to := -TAU * i / 6.0
	while to < _turn + TAU * 1.6:
		to += TAU
	AudioManager.play_ui_sound(AudioManager.ui_open)
	create_tween().tween_property(_handle, "rotation", _handle.rotation + TAU, 0.6).set_trans(Tween.TRANS_BACK)
	var go := create_tween()
	go.tween_property(self, "_turn", to, 2.0).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		_spinning = false
		_spun = true
		_handle.visible = false
		for tile in _answers:
			tile.visible = true
			if kind_now() != "where":
				tile.hop()
		if kind_now() != "room" and is_instance_valid(_face):
			_face.visible = true
			_face.hop()
		else:
			_shown = add_picture(load("res://assets/premium/ui/rewards/R_%s.png" % FIELDS[i][0]), Rect2(965, 262, 230, 230))
		_name = Control.new()
		_name.position = Vector2(900, 484 if kind_now() == "room" else 214)
		_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_name.add_child(Kit.patch("pill_cream", Vector2(360, 76), Vector2.ZERO))
		var words := Kit.label(str(Keys.PLACES[i][1]), 36, Kit.GREEN)
		words.position = Vector2(0, 8)
		words.size = Vector2(360, 56)
		_name.add_child(words)
		board.add_child(_name)
		var item := str(_current["correct"])
		_retask({"where": "এটা কোন ঘরে বসে?", "who": "এটা কার চেহারা?"}.get(kind_now(), {"initial": "শুরুর চেহারাটা দাও", "medial": "মাঝের চেহারাটা দাও", "final": "শেষের চেহারাটা দাও"}.get(ListenManager.form_of(item), "ঠিক চেহারাটা দাও")))
		_round_started = _clock - 2.0
		_ask_again())


func _grow(_i: int, from: Vector2) -> void:
	joy(from)
	var i: int = _order[_round - 1]
	send(str(_current["correct"]), from, AT + Vector2(0, -160), 0.5, func(tile: Tile) -> void:
		tile.queue_free()
		var plate := _wheel.get_node("Icon%d" % i) as TextureRect
		plate.self_modulate = Color(1.0, 0.86, 0.42)      # this quarter is done: its plate is gold and wears a star
		(plate.get_node("Sign") as Control).modulate.a = 0.75
		add_picture(preload("res://assets/premium/ui/rewards/R_star.png"), Rect2(70, 70, 58, 58), plate)
		plate.scale = Vector2.ONE * 1.5
		create_tween().tween_property(plate, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		joy(AT + Vector2(0, -150))
		AudioManager.play_ui_sound(AudioManager.ui_sparkle))


func _all_done() -> float:
	_doel.call("say_next", "sh_wheel6_done", "", 3.0)
	return 2.0


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _wheel == null:
		return
	(_wheel.get_child(0) as Control).pivot_offset = Vector2(226, 226)
	(_wheel.get_child(0) as Control).rotation = _turn
	for i in 6:
		(_wheel.get_node("Icon%d" % i) as Control).position = Vector2.from_angle(-PI * 0.5 + _turn + TAU * i / 6.0) * 142.0 - Vector2(62, 62)
	_handle.glow = 0.6 + 0.4 * sin(_t * 4.0) if not _spun and not _spinning else 0.0
	_handle.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _spinning:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return super() if _spun else ["tap", _handle.middle(), Vector2.ZERO]
