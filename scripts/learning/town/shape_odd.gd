extends "res://scripts/learning/town/shape_game.gd"
## কে আলাদা? - carved panels in a row: all show the same shape, and one is its look-alike (a dot more, a dot less). The child finds the
## one that is different; then the others and the odd one say their names, one after the other.

var _tiles: Array[Tile] = []
var _odd: Tile


func _ready() -> void:
	game_title = "কে আলাদা?"
	super._ready()
	rounds_total = 5


func _make_question(_count: int) -> Dictionary:
	var odd: String = letters[(_round - 1) % letters.size()]
	var forms := ListenManager.real_forms(odd)
	var form: String = forms[(_round - 1 + (_round - 1) / 3) % forms.size()]
	return {"correct": ListenManager.form_item(odd, form), "choices": []}


func _start_round(question: Dictionary) -> void:
	clear(_tiles)
	_busy = false
	_retask("কে সবার থেকে আলাদা?")
	var item := str(question["correct"])
	var twins := letters.filter(func(l: String) -> bool: return l != ListenManager.base_id(item))
	var same := ListenManager.form_item(twins.pick_random(), ListenManager.form_of(item))
	var many := 4 if _round < 3 else 6
	var at := randi() % many
	for i in many:
		var row := i / 3 if many == 6 else 0
		var column := i % 3 if many == 6 else i
		var tile := new_tile(item if i == at else same, Vector2(MID + (column - (1.0 if many == 6 else 1.5)) * 256.0, (450.0 + 246.0 * row) if many == 6 else 560.0), 222.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)
	_odd = _tiles[at]


func _ask_again() -> void:
	ask("sh_odd", "", 2.6)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	if tile != _odd:
		mark(item, false, tile.item)
		tile.shake()
		_doel.call("say", dots_line(), "", 2.6)
		if _round_misses >= help_after():
			_give_hint()
		return
	mark(item, true)
	_round_locked = true
	_doel.call("hide_help")
	tile.hop()
	tile.picture.modulate = Color(1.0, 0.92, 0.55)
	joy(tile.middle())
	name_it(item)
	var on := create_tween()
	on.tween_interval(1.6)
	on.tween_callback(func() -> void:
		for one in _tiles:
			if one != _odd:
				one.hop()
		name_it(_tiles.filter(func(t: Tile) -> bool: return t != _odd)[0].item))
	on.tween_interval(1.6)
	on.tween_callback(_round_done)


func _choice_control(_letter: String) -> Control:
	return _odd


func right_move() -> Array:
	return ["tap", _odd.middle(), Vector2.ZERO] if is_instance_valid(_odd) and not _round_locked and not _busy else ["", Vector2.ZERO, Vector2.ZERO]
