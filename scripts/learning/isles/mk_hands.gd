extends "res://scripts/learning/isles/mk_game.gd"
## কার হাত কে ধরবে? (3.9) - the rule of the six letters, seen and tried out instead of learned by heart. First a murakkab with a gap in it: one looks where the two hold hands and
## where not. Then the six themselves: each holds the hand at its right and leaves the one at its left. Then three times: who of these does not hold the left hand?

const SIX := ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]
const OTHERS := ["02_ba", "05_jim", "12_sin", "18_ain", "20_fa", "22_kaf", "23_lam", "24_mim", "28_ya"]
const GOLDEN := Color("E8A92B")
const REST := Color("A98A5C")
var _word: Control
var _tiles: Array[Tile] = []
var _marks: Control                      # hands and gaps, drawn over the leaf
var _seen := {}
var _shown := ""                         # the letter in the middle
var _right := 0.0                        # how far each friend has come (0..1)
var _left := 0.0
var _gap := false                        # the question of the gap is open
var _pulse := false


func _ready() -> void:
	game_title = "কার হাত কে ধরবে?"
	clean_board = true
	super._ready()
	rounds_total = 5


func _build_board() -> void:
	sheet(Rect2(330, 240, 1000, 400))
	_marks = Control.new()
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	board.add_child(_marks)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks:
		_marks.queue_redraw()


func _start_round(_question: Dictionary) -> void:
	clear(_tiles)
	if is_instance_valid(_word):
		_word.queue_free()
	_shown = ""
	_busy = true
	if _round == 1:
		_gap_story.call_deferred()
	elif _round == 2:
		_six_story.call_deferred()
	else:
		_who()


func _make_question(_count: int) -> Dictionary:
	return {"correct": str(items[0]), "choices": []}


# 1: a murakkab with a gap ---------------------------------------------------------------------

func _gap_story() -> void:
	task("দেখো, কে কার হাত ধরে")
	_help_offered = true
	_word = word(str(items[0]), Vector2(MID, 430), Vector2(620, 290), 330.0)
	_word.call("hop")
	await hear(str(items[0]))
	for i in (_word.get("letters") as Array).size():
		_word.call("paint", i, MkWord.SHINE if i < 2 else MkWord.INK)
	await say("mk_hand_right", 4.0)
	for i in (_word.get("letters") as Array).size():
		_word.call("paint", i, MkWord.SHINE if i > 0 else MkWord.INK)
	_pulse = true
	await say("mk_hand_left", 4.0)
	_pulse = false
	if not is_inside_tree():
		return
	for i in (_word.get("letters") as Array).size():
		_word.call("paint", i, MkWord.INK)
	task("ফাঁকাটা কোথায়? ছুঁয়ে দেখাও")
	_doel.call("say", "mk_where_gap", "", 2.6)
	_gap = true
	_busy = false
	_help_offered = false
	_round_started = _clock


## Where letter i ends and the next begins, on the board.
func _border(i: int) -> Vector2:
	var a: Vector2 = _word.call("middle_of", i)
	var b: Vector2 = _word.call("middle_of", i + 1)
	return _word.position + (a + b) * 0.5


func _input(event: InputEvent) -> void:
	if not _gap or _busy or _round_locked or not event is InputEventMouseButton or not (event as InputEventMouseButton).pressed:
		return
	var at_: Vector2 = board.get_global_transform().affine_inverse() * (event as InputEventMouseButton).position
	if not Rect2(330, 240, 1000, 400).has_point(at_):
		return
	var best := 0
	for i in (_word.get("letters") as Array).size() - 1:
		if absf(_border(i).x - at_.x) < absf(_border(best).x - at_.x):
			best = i
	if not Murakkab.gaps(str(items[0])).has(best):
		mark(str(items[0]), false, "")
		_doel.call("say", "mk_hold_here", "", 2.4)
		if _round_misses >= help_after():
			_give_hint()
			_pulse = true
		return
	_gap = false
	_round_locked = true
	_doel.call("hide_help")
	mark(str(items[0]), true)
	_pulse = true
	_gap_found.call_deferred(best)


func _gap_found(i: int) -> void:
	joy(_border(i))
	await say("mk_same_word", 3.8)
	_pulse = false
	_round_done()


# 2: the six -----------------------------------------------------------------------------------

func _six_story() -> void:
	task("ছয়টা হরফ ছুঁয়ে দেখো")
	_busy = false
	_seen.clear()
	for i in SIX.size():
		var tile := new_tile(SIX[i], Vector2(MID + (2.5 - i) * 162.0, 766), 148.0)
		tile.pressed.connect(_try.bind(tile))
		_tiles.append(tile)
	_doel.call("say", "mk_six", "", 3.8)


func _try(tile: Tile) -> void:
	if _busy:
		return
	_busy = true
	tile.hop()
	_seen[tile.item] = true
	tile.modulate = Color(1, 1, 1, 0.62)
	name_it(tile.item)
	await _hold(tile.item)
	if _seen.size() == SIX.size() and is_inside_tree():
		_round_locked = true
		joy(Vector2(MID, 440))
		await say("mk_six_done", 3.8)
		_round_done()
		return
	_busy = false


## The letter in the middle, a friend from each side: the right one takes its hand, the left one only when the letter gives it.
func _hold(id: String) -> void:
	_shown = id
	_right = 0.0
	_left = 0.0
	var come := create_tween()
	come.tween_property(self, "_right", 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	come.tween_callback(AudioManager.play_ui_sound.bind(AudioManager.ui_click))
	come.tween_property(self, "_left", 0.45 if SIX.has(id) else 1.0, 0.5)
	await come.finished
	AudioManager.play_ui_sound(AudioManager.ui_release if SIX.has(id) else AudioManager.ui_sparkle)
	await wait(0.7)


# 3 to 5: who leaves the left hand? ------------------------------------------------------------

func _who() -> void:
	task("কে বাঁয়ের হাত ধরে না?")
	_busy = false
	_right = 0.0
	_left = 0.0
	var many := OTHERS.duplicate()
	many.shuffle()
	var bag: Array = [SIX[[3, 1, 5][_round - 3]], many[0], many[1]]
	bag.shuffle()
	for i in bag.size():
		var tile := new_tile(bag[i], Vector2(MID + (1 - i) * 270.0, 766), 196.0)
		tile.pressed.connect(_pick.bind(tile))
		_tiles.append(tile)


func _pick(tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_busy = true
	name_it(tile.item)
	if not _round_missed:                  # (kept with the letter as the rule it is, not as a letter that is known)
		Mastery.note_rule(tile.item, Skills.JOINING, SIX.has(tile.item))
	if not SIX.has(tile.item):             # (nothing is noted of a letter here: this is about the rule)
		_round_misses += 1
		if not _round_missed:
			_round_missed = true
			_mistakes += 1
		tile.shake()
		await _hold(tile.item)
		_doel.call("say", "mk_both_hands", "", 2.8)
		_busy = false
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	tile.hop()
	await _hold(tile.item)
	joy(Vector2(MID, 440))
	await wait(1.4)
	_round_done()


func _ask_again() -> void:
	if _busy or _round < 1:
		return
	if _gap:
		_doel.call("say", "mk_where_gap", "", 2.6)
	elif _round == 2:
		_doel.call("say", "mk_six", "", 3.8)
	else:
		_doel.call("say", "mk_who_left", "", 2.8)


func _draw_marks() -> void:
	if _pulse and is_instance_valid(_word):
		for i in Murakkab.gaps(str(items[0])):
			var c := _border(i)
			var r := 62.0 + 7.0 * sin(_clock * 5.0)
			for k in 14:
				_marks.draw_arc(c, r, TAU * k / 14.0, TAU * (k + 0.55) / 14.0, 6, GOLDEN, 8.0, true)
	if _shown.is_empty():
		return
	var mid := Vector2(MID, 440)
	for side: float in [1.0, -1.0]:          # a friend from the right, a friend from the left
		var near := _right if side > 0.0 else _left
		var at_ := mid + Vector2(side * lerpf(420.0, 268.0, near), 24.0)
		var held := near > 0.98
		_marks.draw_circle(at_, 62.0, Color("FFFBEA"), true, -1.0, true)
		_marks.draw_arc(at_, 62.0, 0.0, TAU, 40, GOLDEN if held else REST, 7.0, true)
		for e: float in [-18.0, 18.0]:       # two eyes and a smile: only a friend, no letter
			_marks.draw_circle(at_ + Vector2(e, -8.0), 6.0, Kit.INK, true, -1.0, true)
		_marks.draw_arc(at_ + Vector2(0, 4), 20.0, 0.35, PI - 0.35, 14, Kit.INK, 5.0, true)
		var hand := at_ - Vector2(side * 62.0, -8.0)
		var to := mid + Vector2(side * (112.0 if held else 176.0), 32.0)
		_marks.draw_line(hand, to, GOLDEN if held else REST, 20.0, true)
		_marks.draw_circle(to, 14.0, GOLDEN if held else REST, true, -1.0, true)
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := MkWord.LessonCard.ink_of(font, letter_text(_shown), 230)
	_marks.draw_string(font, mid - ink.get_center() + Vector2(0, font.get_ascent(230)), letter_text(_shown), HORIZONTAL_ALIGNMENT_LEFT, -1, 230, MkWord.INK)


func _choice_control(_item: String) -> Control:
	for tile in _tiles:
		if is_instance_valid(tile) and (_round == 2 and not _seen.has(tile.item) or _round > 2 and SIX.has(tile.item)):
			return tile
	return _word if _round == 1 and is_instance_valid(_word) else null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _gap:
		return ["tap", _border(Murakkab.gaps(str(items[0]))[0]), Vector2.ZERO]
	var tile := _choice_control("") as Tile if _round > 1 else null
	return ["tap", tile.middle(), Vector2.ZERO] if tile else ["", Vector2.ZERO, Vector2.ZERO]
