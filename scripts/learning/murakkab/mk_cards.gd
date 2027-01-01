extends "res://scripts/learning/isles/mk_game.gd"
## জোড়া মেলানোর কার্ড - on one card stands a murakkab, on its partner the same letters apart. Two cards are turned at a time. What belongs together stays open, and the letters take hands before the child's eyes; what does
## not stays open long enough to be read and turns back. The cards never change their place while they lie there. 4 cards at first, then 6, 8, 10, 12. No clock; a wrong pair costs nothing.

const Tools = preload("res://scripts/learning/murakkab/mk_tools.gd")
const TEACHES := "practice"
const BREAKS := true
const BACK := preload("res://assets/premium/ui/play/T_IsleLeaves.webp")
## How many stand side by side, and how large a card is.
const BOARDS := {4: [2, Vector2(330, 250)], 6: [3, Vector2(330, 250)], 8: [4, Vector2(262, 250)], 10: [5, Vector2(214, 240)], 12: [4, Vector2(262, 186)]}
const READ_FOR := 2.4                    # so long two cards that do not belong together stay open

var sizes: Array = [4, 6, 8, 10, 12]
var preview := false
var from_these: Array = []
var _cards: Array[Tile] = []
var _open_: Array[Tile] = []


func _ready() -> void:
	if game_title.is_empty():
		game_title = "জোড়া মেলাই"
	super._ready()
	rounds_total = sizes.size()


func kind_of_game() -> String:
	return "pairs"


func skill_now() -> String:
	return "practice"


func _make_question(_count: int) -> Dictionary:
	return {"correct": "pairs", "choices": []}


func _start_round(_question: Dictionary) -> void:
	clear(_cards)
	_open_.clear()
	_busy = false
	task("কোন দুটো এক? জোড়া মেলাও")
	var many: int = sizes[_round - 1]
	var bag: Array = items.filter(func(id: String) -> bool: return Tools.open_for(id) and Murakkab.letters(id).size() <= 3)
	bag = Tools.for_cards(many / 2, bag)
	if bag.size() < many / 2:
		var more: Array = (from_these if not from_these.is_empty() else met_words()).filter(func(id: String) -> bool: return not bag.has(id) and Murakkab.letters(id).size() <= 3)
		bag = Tools.for_cards(many / 2, bag + more)
	var faces: Array = []
	for id: String in bag:
		faces.append([id, true])
		faces.append([id, false])
	faces.shuffle()
	var wide: int = BOARDS[many][0]
	var box: Vector2 = BOARDS[many][1]
	var rows := ceili(float(faces.size()) / wide)
	for i in faces.size():
		var at_ := Vector2(MID + (i % wide - (wide - 1) * 0.5) * (box.x + 18.0), 560.0 + (i / wide - (rows - 1) * 0.5) * (box.y + 14.0))
		var card := Tile.new().setup(PAPER, box)
		card.put(at_)
		card.item = faces[i][0]
		card.set_meta("whole", faces[i][1])
		var face := word(card.item, box * 0.5, box * (Vector2(0.62, 0.60) if faces[i][1] else Vector2(0.80, 0.52)), 150.0, card)
		face.name = "Word"
		if not faces[i][1]:
			face.set("gap", box.x * 0.80 / Murakkab.letters(card.item).size())
			face.call("set_apart", 1.0)
		face.visible = false
		var back := add_picture(BACK, Rect2(Vector2(-6, -6), box + Vector2(12, 12)), card)
		back.name = "Back"
		card.pressed.connect(_turn.bind(card))
		board.add_child(card)
		_cards.append(card)
	if _round == 1:
		_doel.call("say", "ml_cards", "", 3.6)


func _ask_again() -> void:
	if _round >= 1 and not _round_locked:
		_doel.call("say", "ml_cards", "", 3.4)


func _flip(card: Tile, open: bool) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_release)
	var turn := create_tween()
	turn.tween_property(card, "scale", Vector2(0.04, 1.0), 0.13)
	turn.tween_callback(func() -> void:
		(card.get_node("Word") as Control).visible = open
		(card.get_node("Back") as Control).visible = not open)
	turn.tween_property(card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _turn(card: Tile) -> void:
	if _round_locked or card.still or _open_.has(card):
		return
	if _busy:
		return
	_flip(card, true)
	_open_.append(card)
	if _open_.size() < 2:
		return
	_busy = true
	var a := _open_[0]
	var b := _open_[1]
	var right := a.item == b.item
	if not preview:
		Mastery.record(a.item, "practice", right, _round_hinted, "" if right else b.item, false, activity_id)
	await wait(0.5)
	if not right:
		if a.get_meta("whole") == b.get_meta("whole"):
			_doel.call("say", "ml_one_each", "", 2.6)     # (two of one kind can never be partners)
		await wait(READ_FOR)
		for one in [a, b]:
			if is_instance_valid(one):
				_flip(one, false)
		await wait(0.3)
		_open_.clear()
		_busy = false
		return
	a.still = true
	b.still = true
	var apart := a if not a.get_meta("whole") else b
	joy(apart.middle())
	await (apart.get_node("Word").call("join", 0.7) as Tween).finished
	var face := (a if a.get_meta("whole") else b).get_node("Word") as Control
	await name_all(face)
	for one in [a, b]:
		if is_instance_valid(one):
			for i in (one.get_node("Word").get("letters") as Array).size():
				one.get_node("Word").call("paint", i, MkWord.SHINE)
	_open_.clear()
	_busy = false
	if _cards.all(func(one: Tile) -> bool: return one.still):
		_round_locked = true
		await wait(0.8)
		if is_inside_tree():
			_round_done()


## The partner of the open card, else a card of a pair that is left.
func _choice_control(_item: String) -> Control:
	for card in _cards:
		if is_instance_valid(card) and not card.still and not _open_.has(card) and (_open_.is_empty() or _open_[0].item == card.item):
			return card
	return null


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var card := _choice_control("") as Tile
	return ["tap", card.middle(), Vector2.ZERO] if card else ["", Vector2.ZERO, Vector2.ZERO]


func _mix_answers() -> int:
	return 0
