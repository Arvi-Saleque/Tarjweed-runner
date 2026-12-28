extends "res://scripts/learning/town/shape_game.gd"
## আমার নিজের বই (2.20) - the leaves are all there. The child chooses a cover (the ornament of 2.6 is on it), presses its own seal into it (2.9), and the book is its own and is
## kept ("my_book"). Nothing is asked and nothing can be wrong.

const KEY := "my_book"
const Seal = preload("res://scripts/learning/town/shape_seal.gd")
const COVER := preload("res://assets/premium/ui/play/T_TownBigcover.webp")
const PATTERN := preload("res://assets/premium/ui/play/T_TownPattern.webp")
const OPEN := preload("res://assets/premium/ui/play/T_TownBook.webp")
const LEAF := preload("res://assets/premium/ui/rewards/R_page.png")
const COLOURS: Array[Color] = [Color(1.0, 1.0, 1.0), Color(0.9, 0.78, 1.9), Color(2.9, 0.66, 1.45), Color(5.2, 1.45, 0.45)]     # (the picture is teal: these make it blue, plum and orange)
const AT := Rect2(480, 226, 700, 397)

var _pots: Array[Tile] = []
var _book: Control
var _cover: TextureRect
var _leaves: Control                   # the open book, before it has a cover
var _seal: Tile
var _colour := -1
var _part := 0                         # 0 the leaves come, 1 choose, 2 seal, 3 done
var _go_on: Button
var _t := 0.0


func _ready() -> void:
	game_title = "আমার নিজের বই"
	super._ready()
	rounds_total = 1


func _under_head() -> bool:
	return true


func _build_board() -> void:
	_book = Control.new()
	_book.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(_book)


func _start_round(_question: Dictionary) -> void:
	_busy = false
	_retask("পাতাগুলো জড়ো হচ্ছে")
	_leaves = add_picture(OPEN, AT, _book)
	_leaves.pivot_offset = AT.size * 0.5
	for k in 8:                              # the leaves of all quarters fly together
		var leaf := add_picture(LEAF, Rect2(Vector2(200 + 180 * k, 860 if k % 2 else 180), Vector2(120, 120)), _book)
		leaf.pivot_offset = Vector2(60, 60)
		var come := create_tween()
		come.tween_interval(0.14 * k)
		come.tween_property(leaf, "position", AT.get_center() - Vector2(60 - 6 * k, 60 - 3 * k), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		come.parallel().tween_property(leaf, "scale", Vector2(1.5, 1.5), 0.7)
		come.tween_property(leaf, "modulate:a", 0.0, 0.25)
		come.parallel().tween_property(_leaves, "scale", Vector2.ONE * (1.03 if k % 2 else 0.99), 0.08)
		come.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_click))
	var on := create_tween()
	on.tween_interval(2.1)
	on.tween_callback(_ask_cover)


func _ask_again() -> void:
	ask(["sh_mybook", "sh_mybook_cover", "sh_mybook_seal", "sh_mybook_done"][_part], "", 3.4)


func _ask_cover() -> void:
	_part = 1
	_retask("মলাটের রং বাছো")
	_ask_again()
	for i in 4:
		var pot := Tile.new().setup(COVER, Vector2(190, 108))
		pot.picture.modulate = COLOURS[i]
		pot.put(Vector2(1190 - 240 * i, 750))
		pot.pressed.connect(_choose.bind(i))
		board.add_child(pot)
		pot.hop()
		_pots.append(pot)


func _choose(i: int) -> void:
	if _part < 1 or _part > 2:
		return
	_colour = i
	AudioManager.play_ui_sound(AudioManager.ui_open)
	if _cover == null:
		_cover = add_picture(COVER, AT)
		add_picture(PATTERN, Rect2(AT.position + Vector2(29, 38), Vector2(618, 320)), _cover).position = Vector2(29, 38)
		_cover.pivot_offset = AT.size * 0.5
		_cover.scale = Vector2(0.0, 1.0)     # the open book folds up, and its cover turns to the front
		var shut := create_tween()
		shut.tween_property(_leaves, "scale", Vector2(0.0, 1.0), 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		shut.tween_callback(AudioManager.play_impact)
		shut.tween_property(_cover, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_cover.self_modulate = COLOURS[i]
	joy(AT.get_center())
	if _part == 1:
		_part = 2
		var on := create_tween()
		on.tween_interval(1.4)
		on.tween_callback(_ask_seal)


func _ask_seal() -> void:
	_retask("নিজের সিলটা বসাও")
	_ask_again()
	var kept: Variant = SaveManager.get_setting(Seal.KEY, {})
	var item := str((kept as Dictionary).get("item", "18_ain@initial")) if kept is Dictionary else "18_ain@initial"
	var wax := int((kept as Dictionary).get("wax", 0)) if kept is Dictionary else 0
	_seal = Tile.new().setup(Seal.PRINTS[clampi(wax, 0, 2)], Vector2(190, 190))
	_seal.item = item
	_seal.letter = make_letter(letter_text(item), _seal.size * 0.5, _seal.size * Vector2(0.46, 0.40), Kit.INK)
	_seal.add_child(_seal.letter)
	_seal.carries = true
	_seal.put(Vector2(1290, 560))
	_seal.pressed.connect(_press)
	_seal.dropped.connect(func(_at: Vector2) -> void: _press())
	board.add_child(_seal)
	_seal.hop()


func _press() -> void:
	if _part != 2 or _seal == null:
		return
	_part = 3
	_seal.still = true
	for pot in _pots:
		create_tween().tween_property(pot, "modulate:a", 0.0, 0.4)
		pot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var go := create_tween()
	go.tween_property(_seal, "position", AT.get_center() - _seal.size * 0.5 + Vector2(0, -10), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.tween_property(_seal, "scale", Vector2.ONE * 0.84, 0.12)
	go.tween_callback(func() -> void:
		AudioManager.play_impact()
		joy(AT.get_center())
		SaveManager.set_setting(KEY, {"color": _colour})
		_retask("এটা তোমার বই!")
		_ask_again()
		_seal.reparent(_cover))
	go.tween_interval(0.7)
	# The book turns once round in its beauty (its back is plain), and the seal comes to the front again.
	var show_front := func(front: bool) -> void:
		for part: CanvasItem in _cover.get_children():
			part.visible = front
		_cover.flip_h = not front
	for front: bool in [false, true]:
		go.tween_property(_cover, "scale:x", 0.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		go.tween_callback(show_front.bind(front))
		go.tween_property(_cover, "scale:x", 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	go.tween_callback(func() -> void: joy(AT.get_center()))
	go.tween_interval(0.4)
	go.tween_callback(func() -> void:
		_go_on = Kit.PillButton.new().setup("চলো", "green", Vector2(230, 100), 46, "s_arrow", true)
		_go_on.name = "Go"
		_go_on.position = Vector2(715, 720)
		_go_on.pressed.connect(func() -> void:
			if not _round_locked:
				_round_locked = true
				_round_done())
		board.add_child(_go_on))


## The child's own book, shut, as a picture (the last level shows it again).
static func picture(size_: Vector2) -> Control:
	var node := Control.new()
	node.size = size_
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kept: Variant = SaveManager.get_setting(KEY, {})
	var colour := clampi(int((kept as Dictionary).get("color", 0)), 0, 3) if kept is Dictionary else 0
	for one: Array in [[COVER, Rect2(Vector2.ZERO, size_)], [PATTERN, Rect2(size_ * Vector2(0.041, 0.095), size_ * Vector2(0.883, 0.806))]]:
		var part := TextureRect.new()
		part.texture = one[0]
		part.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		part.position = (one[1] as Rect2).position
		part.size = (one[1] as Rect2).size
		if one[0] == COVER:
			part.modulate = COLOURS[colour]
		part.mouse_filter = Control.MOUSE_FILTER_IGNORE
		node.add_child(part)
	return node


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _seal and _part == 2:
		_seal.glow = 0.6 + 0.4 * sin(_t * 5.0)
		_seal.queue_redraw()


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _go_on:
		return ["tap", _go_on.position + _go_on.size * 0.5, Vector2.ZERO]
	if _part == 1 and _pots.size() == 4:
		return ["tap", _pots[1].middle(), Vector2.ZERO]
	if _part == 2 and _seal:
		return ["tap", _seal.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
