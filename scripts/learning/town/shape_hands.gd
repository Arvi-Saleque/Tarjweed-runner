extends "res://scripts/learning/town/shape_game.gd"
## হরফের হাত ধরাধরি (2.1) - the letter stands large in the middle, and at each side a friend waits. A touch, and they hold hands; another
## touch, and they let go. The letter takes on the face it has with its friends, its dots stay (they shine). First the child tries freely
## until it has seen all four faces; then Doel wishes for three of them. Nothing here is a mistake.

const HOLD := preload("res://assets/premium/ui/rewards/R_rope.png")
const AT := Vector2(MID, 672)
const BIG := 316.0
const FRIEND := 176.0
const FAR := 392.0
## Which hands a face holds: [right (the letter before), left (the letter after)]
const HANDS := {"isolated": [false, false], "initial": [false, true], "medial": [true, true], "final": [true, false]}
const Dots = preload("res://scripts/learning/town/shape_dots.gd")

var _card: Tile
var _friends: Array[Tile] = []         # right, left
var _ropes: Array[Control] = []
var _held: Array[bool] = [false, false]
var _slots: Dictionary = {}            # form -> Tile
var _seen: Array[String] = []
var _wish := ""
var _bare: Label
var _shine := 0.0
var _t := 0.0


func _ready() -> void:
	game_title = "হরফের হাত ধরাধরি"
	super._ready()
	rounds_total = 4


func _first_time_hand() -> bool:
	return false


func _build_board() -> void:
	super._build_board()
	for form in FORMS:
		var slot := new_room(form, Vector2(MID + 330.0 - 220.0 * FORMS.find(form), 300.0), Vector2(128, 154))
		(slot.get_node("Name") as Label).add_theme_font_size_override("font_size", 30)
		(slot.get_node("Name") as Label).position.y = 148.0
		slot.still = true
		_slots[form] = slot
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var line := rope(AT.y, AT.x + side * BIG * 0.40, AT.x + side * (FAR - FRIEND * 0.35))
		line.modulate.a = 0.0
		_ropes.append(line)
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var friend := new_tile("", AT + Vector2(side * FAR, 0.0), FRIEND)
		var face := add_picture(HOLD, Rect2(FRIEND * 0.24, FRIEND * 0.24, FRIEND * 0.52, FRIEND * 0.52), friend)
		face.name = "Face"
		friend.pressed.connect(_toggle.bind(i))
		_friends.append(friend)
	_card = new_tile("", AT, BIG)
	_card.still = true
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _make_question(_count: int) -> Dictionary:
	return {"correct": letters[0], "choices": []}


func _start_round(_question: Dictionary) -> void:
	_busy = false
	if _round == 1:
		_seen.clear()
		_retask("পাশের বন্ধুকে ছোঁও")
		_show_face(false)
		return
	for form: String in _slots:
		letter_on(_slots[form], "")
	_wish = ["medial", "final", "initial"][_round - 2]
	_retask({"initial": "শুরুর চেহারাটা বানাও", "medial": "মাঝের চেহারাটা বানাও", "final": "শেষের চেহারাটা বানাও"}[_wish])


func _ask_again() -> void:
	if _round == 1:
		ask("sh_hands", letters[0], 3.4)
	else:
		ask({"initial": "sh_make_start", "medial": "sh_make_middle", "final": "sh_make_end"}[_wish], "", 3.0)


func _form() -> String:
	return HANDS.find_key(_held)


func _toggle(i: int) -> void:
	if _busy or _round_locked:
		return
	_held[i] = not _held[i]
	var side := 1.0 if i == 0 else -1.0
	_friends[i].home = AT + Vector2(side * (FAR - (46.0 if _held[i] else 0.0)), 0.0) - _friends[i].size * 0.5
	_friends[i].go_home(0.3)
	create_tween().tween_property(_ropes[i], "modulate:a", 1.0 if _held[i] else 0.0, 0.2)
	AudioManager.play_impact() if _held[i] else AudioManager.play_ui_sound(AudioManager.ui_open)
	_show_face(true)


## The face the letter has now; in the first round it also goes up into its room.
func _show_face(spoken: bool) -> void:
	var form := _form()
	var item := ListenManager.form_item(letters[0], form)
	letter_on(_card, item)
	_gold_dots(item)
	_shine = 1.0
	if spoken:
		_card.hop()
		name_it(letters[0])
	if _round == 1:
		if not _seen.has(form):
			_seen.append(form)
			letter_on(_slots[form], item)
			(_slots[form] as Tile).hop()
			if _seen.size() == 2:
				_doel.call("say", "sh_hands_dot", "", 4.0)
			elif _seen.size() == 4:
				_well_done("sh_all_one")
	elif form == _wish:
		letter_on(_slots[form], item)
		(_slots[form] as Tile).hop()
		_well_done({"initial": "sh_is_start", "medial": "sh_is_middle", "final": "sh_is_end"}[form])


## The letter in gold, its bare body in ink over it: so its dots shine (both have the same width in the font).
func _gold_dots(item: String) -> void:
	if not Dots.DOTS.has(ListenManager.base_id(item)) or Dots.DOTS[ListenManager.base_id(item)][1] == 0:
		return
	_card.letter.add_theme_color_override("font_color", Color("D9730D"))
	_bare = _card.letter.duplicate() as Label
	_bare.text = Dots.bare_of(item)
	_bare.position = Vector2.ZERO
	_bare.add_theme_color_override("font_color", Kit.INK)
	_card.letter.add_child(_bare)


func _well_done(line: String) -> void:
	_round_locked = true
	_doel.call("hide_help")
	var on := create_tween()
	on.tween_interval(0.9)
	on.tween_callback(func() -> void:
		_doel.call("say", line, "", 2.8)
		joy(AT + Vector2(0, -90)))
	on.tween_interval(3.0)
	on.tween_callback(_round_done)


## The friend that is to be touched next (in the first round: one that brings a face not seen yet).
func _next_friend() -> int:
	if _round > 1:
		return 0 if HANDS[_wish][0] != _held[0] else 1
	for i in 2:
		var then := _held.duplicate()
		then[i] = not then[i]
		if not _seen.has(HANDS.find_key(then)):
			return i
	return 0


func _choice_control(_letter: String) -> Control:
	return _friends[_next_friend()] if not _friends.is_empty() else null


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	for form: String in _slots:
		var slot: Tile = _slots[form]
		slot.glow = 0.6 + 0.4 * sin(_t * 4.0) if _round > 1 and form == _wish and not _round_locked else 0.0
		slot.queue_redraw()
	for i in _friends.size():
		_friends[i].glow = (0.45 + 0.35 * sin(_t * 3.0 + i * PI)) if _round == 1 and not _round_locked and _seen.size() < 4 else 0.0
		_friends[i].queue_redraw()


func right_move() -> Array:
	if _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _friends[_next_friend()].middle(), Vector2.ZERO]
