extends "res://scripts/learning/isles/mk_game.gd"
## মুরাক্কাবের সাথে দেখা - the first joined letters of a level: two letters by themselves, each named; they come together and change their shape; then the child takes
## them apart and joins them again with its own finger. Nothing is asked and nothing counted here.

## Told by the level: what Doel says over the two letters; a line for the end; ask how many letters there are.
var line: String = "mk_two"
var after: String = ""
## Which letter shines while that is said (-1: the last, 99: none).
var shows := -1
var count := false
var _word: Control
var _guides: Array[TextureRect] = []     # the fire flies of 3.21: one for every letter
var _want := ""                          # "open" | "join": what the finger is to do now
signal _did


func _ready() -> void:
	game_title = "হরফের বন্ধুত্ব"
	if str(line) == "mk_two_lam_ba":
		eye = SHED
	super._ready()
	rounds_total = items.size()


func _build_board() -> void:
	sheet(Rect2(330, 250, 1000, 560))


func _start_round(question: Dictionary) -> void:
	_busy = true
	_help_offered = true                   # (the story goes by itself: nothing to help with until the finger is asked for)
	if is_instance_valid(_word):
		_word.queue_free()
	_word = word(str(question["correct"]), Vector2(MID, 520), Vector2(520, 300), 300.0)
	_word.set("gap", minf(380.0, 860.0 / (_word.get("letters") as Array).size()))
	_word.connect("touched", _on_touch)
	_story.call_deferred()


func _story() -> void:
	var item := str(_current["correct"])
	if count:                              # (first the whole: how many are in there?)
		task("ভেতরে কয়টা হরফ?")
		_word.call("hop")
		await say("mk_how_many", 2.8)
		await _ask("open", "ছুঁয়ে খুলে দেখো")
		await say(line, 3.4)
		await name_all(_word)
	else:
		_word.call("set_apart", 1.0)
		task(Lang.f("%s হরফ", MANY[(_word.get("letters") as Array).size()]))
		_word.call("hop")
		await say(line, 2.8)
		await name_all(_word)
		task("দেখো, কী হয়!")
		await say("mk_see_join", 3.0)
		await _joined()
		if GameFrame.level <= 4:             # (the word is new; later one knows it)
			await say("mk_is_called", 3.6)
		await _ask("open", "ছুঁয়ে আলাদা করো")
		await name_all(_word)
	await _ask("join", "আবার জুড়ে দাও")
	if not after.is_empty():
		if shows < 99:
			_word.call("paint", posmod(shows, (_word.get("letters") as Array).size()), MkWord.SHINE)
		await say(after, 3.2)
	await hear(item)
	for guide in _guides:
		guide.create_tween().tween_property(guide, "modulate:a", 0.0, 0.5)
	if is_inside_tree():
		joy(Vector2(MID, 520))
		await wait(1.3)
		_round_done()


## On the island of the fire flies (five letters for the first time): one of them sits down over each letter as it is named, from the right to the left, and stays. When the letters come
## together they fly along; when all is joined they go.
const FLY := preload("res://assets/premium/ui/play/T_GlowFly.webp")


func _on_name(node: Control, i: int) -> void:
	if area != "glow" or GameFrame.level != 21:
		return
	if _guides.size() != (node.get("letters") as Array).size():
		for k in (node.get("letters") as Array).size():
			var fly := add_picture(FLY, Rect2(MID + 560.0, 250.0 + 40.0 * k, 116, 116))
			fly.modulate.a = 0.0
			_guides.append(fly)
	var guide := _guides[i]
	guide.modulate = Color.WHITE
	var go := guide.create_tween()
	go.tween_property(guide, "position", _over(node, i), 0.45).set_trans(Tween.TRANS_SINE)
	if i == 0:
		for k in range(1, _guides.size()):
			_guides[k].modulate = Color(1, 1, 1, 0.45)
			_guides[k].create_tween().tween_property(_guides[k], "position", _over(node, k) - Vector2(0, 26), 0.6).set_trans(Tween.TRANS_SINE)


func _over(node: Control, i: int) -> Vector2:
	return node.position + (node.call("middle_of", i) as Vector2) - Vector2(58, 226)


func _joined() -> void:
	if not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await (_word.call("join", 0.9) as Tween).finished
	_word.call("hop")
	AudioManager.play_coin_sound()


## The child does it: a touch is enough.
func _ask(what: String, words: String) -> void:
	if not is_inside_tree():
		return
	task(words)
	_doel.call("say", "mk_open_it" if what == "open" else "mk_join_it", "", 2.4)
	_want = what
	_busy = false
	_help_offered = false
	_round_started = _clock
	_word.call("listen", true)
	await _did
	_word.call("listen", false)
	_busy = true
	_help_offered = true
	_doel.call("hide_help")
	if what == "open":
		AudioManager.play_ui_sound(AudioManager.ui_open)
		await (_word.call("apart", 0.8) as Tween).finished
	else:
		await _joined()


func _on_touch(_i: int) -> void:
	if not _want.is_empty():
		_want = ""
		_did.emit()


func _process(delta: float) -> void:
	super(delta)
	for i in _guides.size():                 # (they stay over their letters, also while these move, and tremble a little)
		if is_instance_valid(_word) and _guides[i].modulate.a > 0.9:
			_guides[i].position = _guides[i].position.lerp(_over(_word, i) + Vector2(5.0 * sin(_clock * 2.3 + i), 6.0 * sin(_clock * 3.1 + i * 1.7)), minf(1.0, delta * 5.0))
	if is_instance_valid(_word) and not _want.is_empty():      # (it breathes: it can be touched)
		_word.scale = Vector2.ONE * (1.0 + 0.03 * sin(_clock * 4.0))


func _choice_control(_item: String) -> Control:
	return _word


func right_move() -> Array:
	return ["tap", _word.position + (_word.call("middle_of", 0) as Vector2), Vector2.ZERO] if not _want.is_empty() else ["", Vector2.ZERO, Vector2.ZERO]
