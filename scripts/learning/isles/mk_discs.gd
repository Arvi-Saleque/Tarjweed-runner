extends "res://scripts/learning/isles/mk_game.gd"
## বাঁশের ধাঁধা (3.5) - canes bar the way. Two wheels of bamboo stand before them; every touch turns a wheel on to its next letter. When both show the letters one hears, from
## the right, the green button opens a part of the way. The letters stay upright while the wheels turn.

const DISC := preload("res://assets/premium/ui/play/T_IsleDisc.webp")
const FACES := 3
var _discs: Array[Tile] = []
var _turned: Array[int] = []
var _ring: Array = []                  # the letters of each wheel
var _go: Tile
var _made: Control
var _canes: Control
var _gone := 0.0


func _ready() -> void:
	game_title = "বাঁশের ধাঁধা"
	super._ready()
	var again := items.duplicate()
	again.shuffle()
	items = items + again.slice(0, 1)
	rounds_total = items.size()


func _build_board() -> void:
	_canes = Control.new()
	_canes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_canes.draw.connect(_draw_canes)
	board.add_child(_canes)
	_go = Tile.new().setup(CHIP, Vector2(170, 170))
	_go.put(Vector2(MID, 790))
	var tick := Kit.pic("s_check", Vector2(100, 100), Vector2(35, 32))
	tick.modulate = Kit.GREEN
	_go.add_child(tick)
	_go.pressed.connect(_try)
	board.add_child(_go)


## Eleven canes; with every puzzle some more of them have gone aside.
func _draw_canes() -> void:
	for k in 11:
		var side := -1.0 if k < 5 or k == 5 and _round % 2 else 1.0
		var x := 400.0 + 86.0 * k + side * 760.0 * smoothstep(0.0, 1.0, clampf(_gone * 5.5 - absf(k - 5.0), 0.0, 1.0))
		var hue := Color("6FA53A").lerp(Color("A9CF52"), 0.5 + 0.5 * sin(k * 2.3))
		_canes.draw_rect(Rect2(x - 27.0, 222.0, 54.0, 640.0), hue)
		_canes.draw_rect(Rect2(x - 21.0, 222.0, 12.0, 640.0), hue.lightened(0.28))
		for j in 5:
			var y := 268.0 + 132.0 * j + 26.0 * (k % 3)
			_canes.draw_rect(Rect2(x - 31.0, y, 62.0, 11.0), hue.darkened(0.28))
			_canes.draw_rect(Rect2(x - 31.0, y + 11.0, 62.0, 4.0), hue.lightened(0.35))


func _start_round(question: Dictionary) -> void:
	clear(_discs)
	if is_instance_valid(_made):
		_made.queue_free()
	_turned.clear()
	_ring.clear()
	_busy = false
	_go.visible = true
	task("ঘুরিয়ে হরফ মেলাও")
	var ids := Murakkab.letters(str(question["correct"]))
	for i in ids.size():
		var letters_ := [ids[i]] + rivals(ids[i], ids, FACES - 1)
		letters_.shuffle()
		if letters_[0] == ids[i]:              # (it never begins with the right one)
			letters_.push_back(letters_.pop_front())
		_ring.append(letters_)
		_turned.append(0)
		var disc := Tile.new().setup(DISC, Vector2(300, 300))
		disc.picture.pivot_offset = disc.size * 0.5
		disc.put(Vector2(MID + ((ids.size() - 1) * 0.5 - i) * 350.0, 520))
		letter_on(disc, letters_[0])
		disc.pressed.connect(_turn.bind(i))
		board.add_child(disc)
		_discs.append(disc)
	if _round == 1:
		_doel.call("say", "mk_discs", "", 4.0)


func _turn(i: int) -> void:
	if _busy or _round_locked:
		return
	_turned[i] = (_turned[i] + 1) % (_ring[i] as Array).size()
	var disc := _discs[i]
	disc.picture.create_tween().tween_property(disc.picture, "rotation", disc.picture.rotation + TAU / FACES, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	letter_on(disc, _ring[i][_turned[i]])
	name_it(_ring[i][_turned[i]])


func _shown(i: int) -> String:
	return _ring[i][_turned[i]]


func _try() -> void:
	if _busy or _round_locked:
		return
	var item := str(_current["correct"])
	var ids := Murakkab.letters(item)
	var wrong := -1
	for i in ids.size():
		answered(item, i, _shown(i) == ids[i], true, true)      # (a disc says the name of what it shows: that is help)
		if _shown(i) != ids[i] and wrong < 0:
			wrong = i
	if wrong >= 0:
		mark(item, false, "")
		_discs[wrong].shake()
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.6)
		name_it(item)
		if _round_misses >= help_after():
			_give_hint()
		return
	_round_locked = true
	_doel.call("hide_help")
	mark(item, true)
	_let_through.call_deferred(item)


func _let_through(item: String) -> void:
	_go.visible = false
	for disc in _discs:
		disc.letter.visible = false
		create_tween().tween_property(disc, "modulate:a", 0.0, 0.4)
	sheet(Rect2(MID - 300, 400, 600, 240)).name = "Leaf"
	_made = word(item, Vector2(MID, 520), Vector2(460, 200), 210.0)
	_made.set("gap", 350.0)
	_made.call("set_apart", 1.0)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await (_made.call("join", 0.8) as Tween).finished
	if not is_inside_tree():
		return
	_made.call("hop")
	joy(Vector2(MID, 520))
	await hear(item)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var from := _gone
	create_tween().tween_method(func(f: float) -> void:
		_gone = f
		_canes.queue_redraw(), from, float(_round) / rounds_total * 1.2, 0.8)
	await wait(1.1)
	if board.has_node("Leaf"):
		board.get_node("Leaf").free()
	_round_done()


func _choice_control(_item: String) -> Control:
	var ids := Murakkab.letters(str(_current.get("correct", "")))
	for i in _discs.size():
		if is_instance_valid(_discs[i]) and i < ids.size() and _shown(i) != ids[i]:
			return _discs[i]
	return _go


func right_move() -> Array:
	if _busy or _round_locked or _round == 0 or _discs.is_empty():
		return ["", Vector2.ZERO, Vector2.ZERO]
	return ["tap", (_choice_control("") as Tile).middle(), Vector2.ZERO]
