extends "res://scripts/learning/town/shape_game.gd"
## একই হরফ, সব চেহারা - eight leaves lie in the book; the child looks for every face of one letter. Nobody says how many there
## are: the empty places above count them. A leaf that is somebody else says its own name and turns over.

const SPOTS := 8

var _leaves: Array[Tile] = []
var _slots: Array[Tile] = []
var _left: Array[String] = []


func _ready() -> void:
	game_title = "সব চেহারা খুঁজি"
	super._ready()
	rounds_total = clampi(letters.size() + 1, 3, 4)


func _start_round(question: Dictionary) -> void:
	clear(_leaves)
	clear(_slots)
	_busy = false
	var letter := str(question["correct"])
	_retask("একই হরফের সব চেহারা ছোঁও")
	_left = all_forms(letter)
	if letter == "29_hamza":           # (all seven faces of the book)
		_left.assign(ListenManager.HAMZA_FORMS.keys().map(func(f: String) -> String: return ListenManager.form_item(letter, f)))
	var items: Array[String] = _left.duplicate()
	for one in _strangers(letter):
		if items.size() >= SPOTS:
			break
		if _fits_choice(one, items, false):
			items.append(one)
	items.shuffle()
	for i in items.size():
		var leaf := new_tile(items[i], Vector2(MID - 324.0 + 216.0 * (i % 4), 574.0 + 190.0 * (i / 4)), 176.0)
		leaf.pressed.connect(_on_leaf.bind(leaf))
		_leaves.append(leaf)
	for i in _left.size():
		var slot := new_tile("", Vector2(MID + (i - (_left.size() - 1) * 0.5) * minf(142.0, 900.0 / _left.size()), 392.0), 122.0, CHIP)
		slot.still = true
		slot.modulate = Color(1, 1, 1, 0.75)
		_slots.append(slot)


## Others first from the letters of this level (their joined faces), then plain letters one knows.
func _strangers(letter: String) -> Array[String]:
	var out: Array[String] = []
	for other in letters:
		if other != letter:
			out.append_array(all_forms(other))
	out.shuffle()
	var known := others.duplicate()
	known.shuffle()
	return out + known


func _ask_again() -> void:
	ask("sh_find_all", str(_current.get("correct", "")), 3.0)


func _on_leaf(leaf: Tile) -> void:
	if _busy or _round_locked or leaf.still:
		return
	var letter := str(_current["correct"])
	if ListenManager.base_id(leaf.item) != letter:
		mark(_left[0], false, leaf.item)
		leaf.shake()
		name_it(leaf.item)             # (it says who it is)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(leaf.item, true)
	leaf.still = true
	_left.erase(leaf.item)
	var slot := _slots[_slots.size() - _left.size() - 1]
	var go := create_tween()
	go.tween_property(leaf, "position", slot.middle() - leaf.size * 0.5, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT)
	go.parallel().tween_property(leaf, "scale", Vector2.ONE * 0.62, 0.45)
	go.tween_callback(func() -> void:
		letter_on(slot, leaf.item)
		slot.modulate = Color.WHITE
		slot.hop()
		leaf.visible = false
		AudioManager.play_coin_sound())
	if _left.is_empty():
		_round_locked = true
		_doel.call("hide_help")
		var done := create_tween()
		done.tween_interval(0.8)
		done.tween_callback(func() -> void:
			_doel.call("say", "sh_all_one", "", 2.6)
			name_it(letter)                # (all its faces are found: now its name, once)
			joy(Vector2(MID, 360)))
		done.tween_interval(2.4)
		done.tween_callback(_round_done)


func _choice_control(_letter: String) -> Control:
	for leaf in _leaves:
		if not leaf.still and _left.has(leaf.item):
			return leaf
	return null


func right_move() -> Array:
	var leaf := _choice_control("") as Tile
	return ["tap", leaf.middle(), Vector2.ZERO] if leaf and not _round_locked and not _busy else ["", Vector2.ZERO, Vector2.ZERO]
