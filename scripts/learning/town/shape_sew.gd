extends "res://scripts/learning/town/shape_locks.gd"
## পাল সেলাই (2.3) - a torn sail lies on the wooden table: four equal breadths of cloth, from right to left one for every room of a letter. The
## child lays the right face into each, red thread runs along the seam, and when all are sewn the sail fills with wind.

const WOOD := preload("res://assets/premium/ui/play/T_WoodBed.webp")
const CLOTHS := [preload("res://assets/premium/ui/play/T_TownClothA.webp"), preload("res://assets/premium/ui/play/T_TownClothB.webp")]
const BREADTH := Vector2(196, 245)
const SEWN_AT := Vector2(800, 452)

var _thread: Control
var _stitch: Array[float] = [0.0, 0.0, 0.0]    # how far each seam is sewn, right to left
var _swell := 0.0


func _ready() -> void:
	game_title = "পাল সেলাই"
	letter_at = Vector2(0.5, 0.5)
	letter_room = Vector2(0.58, 0.42)
	first_line = "sh_sew"
	task = "ঠিক টুকরা দিয়ে পাল সেলাই করো"
	super._ready()


func _build_board() -> void:
	add_picture(WOOD, Rect2(336, 226, 928, 508))
	for form in FORMS:
		var i := FORMS.find(form)
		var cloth := Tile.new().setup(CLOTHS[i % 2], BREADTH)
		cloth.put(SEWN_AT + Vector2((1.5 - i) * BREADTH.x, 0.0))
		cloth.pressed.connect(_on_lock.bind(form))
		var word := Kit.label(ROOM_NAMES[form], 34, Color("4A2511"))
		word.name = "Name"
		word.position = Vector2(-20, BREADTH.y + 8.0)
		word.size = Vector2(BREADTH.x + 40.0, 46)
		cloth.add_child(word)
		board.add_child(cloth)
		_locks[form] = cloth
	_thread = Control.new()
	_thread.size = BASE_SIZE
	_thread.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_thread.draw.connect(_draw_thread)
	board.add_child(_thread)


## A breadth that is missing is only a shadow of itself.
func _dress(cloth: Tile, sewn: bool) -> void:
	cloth.picture.self_modulate = Color.WHITE if sewn else Color(0.42, 0.27, 0.16, 0.42)
	if not sewn:
		return
	for i in 3:
		var right: Tile = _locks[FORMS[i]]
		var left: Tile = _locks[FORMS[i + 1]]
		var whole := (right == cloth or not right.item.is_empty()) and (left == cloth or not left.item.is_empty())
		if whole and _stitch[i] == 0.0:
			create_tween().tween_method(func(f: float) -> void:
				_stitch[i] = f
				_thread.queue_redraw(), 0.01, 1.0, 1.1)


func _piece(item: String, at: Vector2) -> Tile:
	var tile := Tile.new().setup(CLOTHS[(_tiles.size()) % 2], Vector2(126, 157))
	tile.put(at + Vector2(0, -4))
	board.add_child(tile)
	_on_plate(tile, item)
	return tile


func _start_round(question: Dictionary) -> void:
	_stitch.assign([0.0, 0.0, 0.0])
	_swell = 0.0
	for form: String in _locks:
		var cloth: Tile = _locks[form]
		cloth.position = cloth.home
		cloth.scale = Vector2.ONE
		cloth.modulate.a = 1.0
		(cloth.get_node("Name") as Control).visible = true
	_thread.visible = true
	_thread.position = Vector2.ZERO
	_thread.modulate.a = 1.0
	_thread.queue_redraw()
	super(question)


## Red cross stitches down each seam; above, the yard the sail hangs on.
func _draw_thread() -> void:
	var wide := BREADTH.x * 2.0
	var top := SEWN_AT.y - BREADTH.y * 0.5 - 14.0
	_thread.draw_line(Vector2(SEWN_AT.x - wide - 34.0, top), Vector2(SEWN_AT.x + wide + 34.0, top), Color("5B3318"), 24.0, true)
	_thread.draw_line(Vector2(SEWN_AT.x - wide - 32.0, top - 4.0), Vector2(SEWN_AT.x + wide + 32.0, top - 4.0), Color("8A5428"), 9.0, true)
	for i in 3:
		var x := SEWN_AT.x + (1.0 - i) * BREADTH.x
		var many := int(ceil(_stitch[i] * 9.0))
		for k in many:
			var y := SEWN_AT.y - BREADTH.y * 0.5 + 20.0 + k * (BREADTH.y - 40.0) / 8.0
			_thread.draw_line(Vector2(x - 13, y - 7), Vector2(x + 13, y + 7), Color("7E1414"), 9.0, true)
			_thread.draw_line(Vector2(x - 12, y - 7), Vector2(x + 12, y + 6), Color("E23B30"), 6.0, true)
		if _stitch[i] > 0.0 and _stitch[i] < 1.0:      # the needle goes in and out down the seam, the thread behind it
			var f := _stitch[i] * 9.0
			var eye := Vector2(x + 34.0 * cos(f * PI), SEWN_AT.y - BREADTH.y * 0.5 + 10.0 + _stitch[i] * (BREADTH.y - 30.0))
			var way := Vector2(-0.55 * signf(cos(f * PI)), 0.84)
			_thread.draw_line(eye, Vector2(x, eye.y - 16.0), Color("E23B30"), 5.0, true)
			_thread.draw_line(eye + Vector2(3, 5), eye + way * 74.0 + Vector2(3, 5), Color(0, 0, 0, 0.18), 9.0, true)
			_thread.draw_line(eye, eye + way * 74.0, Color("8E99A6"), 8.0, true)
			_thread.draw_line(eye - Vector2(2, 0), eye + way * 70.0 - Vector2(2, 0), Color("F4F8FB"), 3.0, true)


## The wind takes it: the breadths swing one after the other, then the sail is hoisted out of the picture.
func _open() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	for tile in _tiles:
		create_tween().tween_property(tile, "modulate:a", 0.0, 0.3)
	_thread.move_to_front()
	joy(SEWN_AT)
	_doel.call("say", "sh_sew_done" if _round < rounds_total else "sh_sew_all", "", 2.6)
	name_it(str(_current["correct"]))
	for i in 4:
		var cloth: Tile = _locks[FORMS[i]]
		(cloth.get_node("Name") as Control).visible = false
		var swing := create_tween()
		swing.tween_interval(0.10 * i)
		for k in 3:
			swing.tween_property(cloth, "scale", Vector2(1.0, 1.10), 0.26).set_trans(Tween.TRANS_SINE)
			swing.tween_property(cloth, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_SINE)
	var up := create_tween()
	up.tween_interval(2.0)
	up.tween_method(func(f: float) -> void:
		for form: String in _locks:
			var cloth: Tile = _locks[form]
			cloth.position.y = cloth.home.y - 700.0 * f * f
		_thread.position.y = -700.0 * f * f, 0.0, 1.0, 0.7)
	up.tween_interval(0.2)
	up.tween_callback(_round_done)
