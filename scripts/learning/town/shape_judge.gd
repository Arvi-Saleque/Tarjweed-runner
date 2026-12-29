extends "res://scripts/learning/town/shape_game.gd"
## আজ আমি শিক্ষক - Doel is the pupil today. She says "this is the face of ... in the middle" and sets a leaf into that room; the child is the
## teacher and says right or wrong. When Doel was wrong, the child shows her the right face.

var _rooms: Dictionary = {}
var _yes: Tile
var _no: Tile
var _tiles: Array[Tile] = []
var _plan: Array = []                  # [item asked, item Doel puts there]
var _fixing := false


func _ready() -> void:
	game_title = "আজ আমি শিক্ষক"
	super._ready()
	var items: Array[String] = []
	for letter in letters:
		for form in ListenManager.real_forms(letter):
			items.append(ListenManager.form_item(letter, form))
	items.shuffle()
	items.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	rounds_total = 6
	var wrong := [true, true, true, false, false, randf() < 0.5]      # (in another order every time)
	wrong.shuffle()
	for i in rounds_total:
		var item: String = items[i % items.size()]
		var put := item
		if wrong[i]:
			var letter := ListenManager.base_id(item)
			var others_ := ListenManager.real_forms(letter).filter(func(f: String) -> bool: return f != ListenManager.form_of(item))
			put = ListenManager.form_item(letter, others_.pick_random()) if not others_.is_empty() else letter
		_plan.append([item, put])


func _build_board() -> void:
	super._build_board()
	rope(ROOM_Y + 175.0, MID - 350.0, MID + 350.0)
	for i in 3:
		var room := new_room(FORMS[i + 1], Vector2(MID + 350.0 - 350.0 * i, ROOM_Y))
		room.still = true
		_rooms[FORMS[i + 1]] = room


func _make_question(_count: int) -> Dictionary:
	return {"correct": _plan[_round - 1][0], "choices": []}


func _start_round(_question: Dictionary) -> void:
	clear(_tiles)
	_busy = false
	_fixing = false
	_retask("দোয়েল ঠিক বসিয়েছে, না ভুল?")
	var item := str(_plan[_round - 1][0])
	for form: String in _rooms:
		var here := form == ListenManager.form_of(item)
		letter_on(_rooms[form], str(_plan[_round - 1][1]) if here else "")
		(_rooms[form] as Tile).modulate = Color.WHITE if here else Color(1, 1, 1, 0.45)
	(_rooms[ListenManager.form_of(item)] as Tile).hop()
	_yes = _button("ঠিক", MID + 190.0, Color(0.72, 1.0, 0.76), true)
	_no = _button("ভুল", MID - 190.0, Color(1.0, 0.74, 0.70), false)


func _button(word: String, x: float, tint: Color, value: bool) -> Tile:
	var tile := new_tile("", Vector2(x, 762.0), 190.0, CHIP)
	tile.picture.modulate = tint
	var label := Kit.label(word, 56, Kit.GREEN if value else Color("9B1C1C"))
	label.size = tile.size
	label.position = Vector2(0, -6)
	tile.add_child(label)
	tile.pressed.connect(_say.bind(value))
	_tiles.append(tile)
	return tile


func _ask_again() -> void:
	var item := str(_current.get("correct", ""))
	if _fixing:
		ask(ROOM_ASKS[ListenManager.form_of(item)], item, 2.4)
	else:
		ask({"initial": "sh_judge_start", "medial": "sh_judge_middle", "final": "sh_judge_end"}[ListenManager.form_of(item)], item, 2.6)


## What Doel feels: a sign over her head for a moment, and she hops (glad) or shakes herself (oh!).
func _feel(sign_: String, color: Color, glad: bool) -> void:
	var over: Vector2 = stage.call("project", _doel3d.global_position + Vector3(0.0, 1.5, 0.0))
	var at := board.get_transform().affine_inverse() * over
	var mark_ := Control.new()
	mark_.position = at
	mark_.scale = Vector2.ONE * 0.2
	mark_.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mark_.draw.connect(func() -> void:
		mark_.draw_circle(Vector2.ZERO, 44.0, Color("7A4A08"), true, -1.0, true)
		mark_.draw_circle(Vector2.ZERO, 38.0, color, true, -1.0, true)
		mark_.draw_string(Kit.font(), Vector2(-60, 20), sign_, HORIZONTAL_ALIGNMENT_CENTER, 120, 58, Color("5A3A08")))
	board.add_child(mark_)
	var show_ := create_tween()
	show_.tween_property(mark_, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_.tween_interval(1.1)
	show_.tween_property(mark_, "modulate:a", 0.0, 0.25)
	show_.tween_callback(mark_.queue_free)
	stage.call("act", _doel3d, "WingCelebrate" if glad else "Surprise", 1.3)
	var foot := _doel3d.position
	var turn := _doel3d.rotation.y
	var go := create_tween()
	if glad:                                 # up, once round, and down
		go.tween_property(_doel3d, "position:y", foot.y + 0.9, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		go.parallel().tween_property(_doel3d, "rotation:y", turn + TAU, 0.7)
		go.tween_property(_doel3d, "position:y", foot.y, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		go.tween_property(_doel3d, "rotation:y", turn, 0.0)
	else:
		for a: float in [0.35, -0.35, 0.2, 0.0]:
			go.tween_property(_doel3d, "rotation:y", turn + a, 0.09)


func _is_right() -> bool:
	return _plan[_round - 1][0] == _plan[_round - 1][1]


func _say(value: bool) -> void:
	if _busy or _round_locked or _fixing:
		return
	var item := str(_current["correct"])
	if value != _is_right():
		mark(item, false, str(_plan[_round - 1][1]), "", Skills.ERROR)
		(_yes if value else _no).shake()
		_doel.call("say", "sh_look_arm", "", 2.8)
		if _round_misses >= help_after():
			_give_hint()
		return
	if _is_right():
		_well(item)
		return
	_fixing = true
	_feel("!", Color("FFD75A"), false)
	clear(_tiles)
	_retask("দোয়েলকে ঠিকটা দেখাও")
	_doel.call("say", "sh_judge_thanks", "", 2.4)
	var room: Tile = _rooms[ListenManager.form_of(item)]
	letter_on(room, "")
	var items: Array[String] = []
	var letter := ListenManager.base_id(item)
	for form in ListenManager.real_forms(letter):
		items.append(ListenManager.form_item(letter, form))
	items.shuffle()
	for i in items.size():
		var tile := new_tile(items[i], Vector2(MID + (i - (items.size() - 1) * 0.5) * 230.0, 762.0))
		tile.pressed.connect(func() -> void:
			if _round_locked:
				return
			if tile.item != item:
				mark(item, false, tile.item)
				tile.shake()
				_doel.call("say", "sh_look_arm", "", 2.8)
				return
			tile.visible = false
			letter_on(room, item)
			_well(item))
		_tiles.append(tile)


## (To say yes to what is right is half a guess: that proves nothing. To find the wrong one and put it right does.)
func _well(item: String) -> void:
	_round_locked = true
	mark(item, true, "", "", Skills.PRACTICE if _is_right() else Skills.ERROR)
	_doel.call("hide_help")
	var room: Tile = _rooms[ListenManager.form_of(item)]
	room.hop()
	name_it(item)
	joy(room.middle())
	_feel("♥" if Kit.font().has_char("♥".unicode_at(0)) else "!", Color("B9F2C4"), true)
	var on := create_tween()
	on.tween_interval(1.9)
	on.tween_callback(_round_done)


func _choice_control(item: String) -> Control:
	if not _fixing:
		return _yes if _is_right() else _no
	for tile in _tiles:
		if tile.item == item:
			return tile
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round < 1 or _tiles.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control(str(_current["correct"])) as Tile).middle(), Vector2.ZERO]
