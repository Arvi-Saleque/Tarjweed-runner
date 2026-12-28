extends "res://scripts/learning/town/shape_game.gd"
## পাতার জোড়া - leaves lie face down in the book, two and two the same. The child remembers where a shape was. A leaf that is
## turned says its letter; a pair flies into the book's margin. Trying is not a mistake: nothing is marked as wrong here.

var _leaves: Array[Tile] = []
var _open: Array[Tile] = []


func _ready() -> void:
	game_title = "পাতার জোড়া"
	super._ready()
	rounds_total = 2


func _start_round(_question: Dictionary) -> void:
	clear(_leaves)
	_open.clear()
	_busy = false
	_retask("একই চেহারার দুই পাতা খোঁজো")
	var items: Array[String] = []
	for letter in letters:
		items.append_array(all_forms(letter))
	if letters.size() > 1:
		items.shuffle()
	items = items.slice(0, 3 if _round == 1 else 4)
	var deck: Array[String] = items + items
	deck.shuffle()
	var wide := deck.size() / 2
	for i in deck.size():
		var leaf := new_tile("", Vector2(MID + (i % wide - (wide - 1) * 0.5) * 236.0, 446.0 + 240.0 * (i / wide)), 200.0)
		leaf.set_meta("face", deck[i])
		_cover(leaf)
		leaf.pressed.connect(_on_leaf.bind(leaf))
		_leaves.append(leaf)


func _cover(leaf: Tile) -> void:
	letter_on(leaf, "")
	leaf.set_meta("up", false)
	var back := Kit.pic("star", leaf.size * 0.5, leaf.size * 0.25)
	back.name = "Back"
	leaf.add_child(back)


func _turn(leaf: Tile, up: bool) -> void:
	var half := create_tween()
	half.tween_property(leaf, "scale:x", 0.05, 0.12)
	half.tween_callback(func() -> void:
		var back := leaf.get_node_or_null("Back")
		if back:
			back.free()
		if up:
			letter_on(leaf, str(leaf.get_meta("face")))
			leaf.set_meta("up", true)
		else:
			_cover(leaf))
	half.tween_property(leaf, "scale:x", 1.0, 0.12)


func _ask_again() -> void:
	ask("sh_pairs", "", 3.0)


func _on_leaf(leaf: Tile) -> void:
	if _busy or _round_locked or leaf.still or _open.has(leaf):
		return
	_turn(leaf, true)
	name_it(str(leaf.get_meta("face")))
	_open.append(leaf)
	if _open.size() < 2:
		return
	_busy = true
	var two := _open.duplicate()
	_open.clear()
	var same := str(two[0].get_meta("face")) == str(two[1].get_meta("face"))
	var wait := create_tween()
	wait.tween_interval(0.9)
	wait.tween_callback(func() -> void:
		_busy = false
		if not same:
			for one: Tile in two:
				_turn(one, false)
			return
		mark(str(two[0].get_meta("face")), true)
		for one: Tile in two:
			one.still = true
			one.hop()
		_joy_at((two[0].middle() + two[1].middle()) * 0.5)
		AudioManager.play_coin_sound()
		if _leaves.all(func(l: Tile) -> bool: return l.still):
			_round_locked = true
			joy()
			var on := create_tween()
			on.tween_interval(1.6)
			on.tween_callback(_round_done))


func right_move() -> Array:
	if _busy or _round_locked:
		return ["", Vector2.ZERO, Vector2.ZERO]
	for leaf in _leaves:
		if leaf.still or _open.has(leaf):
			continue
		if _open.is_empty() or _open[0].get_meta("face") == leaf.get_meta("face"):
			return ["tap", leaf.middle(), Vector2.ZERO]
	return ["", Vector2.ZERO, Vector2.ZERO]
