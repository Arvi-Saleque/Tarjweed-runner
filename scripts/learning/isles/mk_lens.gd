extends "res://scripts/learning/isles/mk_game.gd"
## হরফের গোয়েন্দা (3.2) - one large murakkab on the old sheet, and a glass one can move over it. Doel names a letter: where in there is it? What lies under the glass
## shines; a touch on the right part shows the letter as it is alone. The font itself says where one letter ends and the next begins.

const GLASS := preload("res://assets/premium/ui/play/T_TownGlass.webp")
const LENS := Vector2(0.366, 0.378)
const GLASS_SIZE := Vector2(430, 430)
var _word: Control
var _glass: TextureRect
var _asked: Array = []                 # [murakkab, which letter]
var _found: Tile
var _held := false


func _ready() -> void:
	game_title = "হরফের গোয়েন্দা"
	eye = SHED
	super._ready()
	var mine := items.duplicate()
	mine.shuffle()
	var gone := {}
	for i in 5:                            # (in no fixed turn, so that it is no pattern; a letter that was not asked yet comes first)
		var one: String = mine[i % mine.size()]
		var spot := Positions.pick(one, range(Murakkab.letters(one).size()), gone.get(one, []))
		gone[one] = gone.get(one, []) + [spot]
		_asked.append([one, spot])
	_asked.shuffle()
	rounds_total = _asked.size()


func _build_board() -> void:
	sheet(Rect2(330, 232, 1000, 620))


func _make_question(_count: int) -> Dictionary:
	return {"correct": _asked[_round - 1][0], "choices": []}


func _start_round(question: Dictionary) -> void:
	for one: Variant in [_word, _found]:
		if is_instance_valid(one):
			(one as Node).queue_free()
	_busy = false
	_word = word(str(question["correct"]), Vector2(765, 540), Vector2(620, 400), 440.0)      # (room at its right for the letter that comes out, and for the glass)
	_word.connect("touched", _touch)
	_word.call("listen", true)
	if _glass == null:
		_glass = add_picture(GLASS, Rect2(Vector2(1050, 596), GLASS_SIZE))
	board.move_child(_glass, -1)
	_glass.create_tween().tween_property(_glass, "position", Vector2(1050, 596), 0.4)
	task("হরফটা কোথায়? ছুঁয়ে দেখাও")
	_doel.call("say", "mk_lens" if _round == 1 else "mk_where", "", 2.6)


func _letter() -> String:
	return Murakkab.letters(str(_current["correct"]))[int(_asked[_round - 1][1])]


func _ask_again() -> void:
	if _round >= 1:
		name_it(_letter())


## The glass goes with the finger; what is under it shines.
func _input(event: InputEvent) -> void:
	if _busy or _round_locked or not is_instance_valid(_word) or _glass == null:
		return
	if event is InputEventMouseButton:
		_held = (event as InputEventMouseButton).pressed
	if event is InputEventMouseMotion and _held or event is InputEventMouseButton and _held:
		var at: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouse).position
		if not Rect2(330, 232, 1000, 640).has_point(at):
			return
		_glass.position = at - GLASS_SIZE * LENS
		var under: int = _word.call("letter_at", at - _word.position)
		for i in (_word.get("letters") as Array).size():
			_word.call("paint", i, Color("B5541C") if i == under else MkWord.INK)


func _touch(i: int) -> void:
	if _busy or _round_locked or i < 0:
		return
	var item := str(_current["correct"])
	var right := int(_asked[_round - 1][1])
	answered(item, right, i == right, true)
	if i != right:
		mark(item, false, "")
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		name_it(Murakkab.letters(item)[i])
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	mark(item, true)
	for k in (_word.get("letters") as Array).size():
		_word.call("paint", k, MkWord.SHINE if k == i else MkWord.INK)
	var from: Vector2 = _word.position + (_word.call("middle_of", i) as Vector2)
	joy(from)
	_found = new_tile(_letter(), from, 190.0)       # how it looks when it is alone
	_found.still = true
	_found.scale = Vector2.ONE * 0.3
	var out := create_tween().set_parallel()
	out.tween_property(_found, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	out.tween_property(_found, "position", Vector2(1212, 344) - _found.size * 0.5, 0.6)
	await hear(_letter())
	await wait(1.0)
	_round_done()


## (Doel points at the part itself.)
func _choice_control(_item: String) -> Control:
	return _word.get("_pieces")[int(_asked[_round - 1][1])] if is_instance_valid(_word) else null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or not is_instance_valid(_word):
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", _word.position + (_word.call("middle_of", int(_asked[_round - 1][1])) as Vector2), Vector2.ZERO]
