extends "res://scripts/learning/stages/story_book.gd"
## StoryTwo - the end of the true story (level 1.9): Surah an-Naml, ayah 19. First the child lays three
## pictures of the first part in their order; then the book opens again. What Sulaiman (alaihis
## salam) did and asked of Allah is only told, in the approved words (VoiceLines story19_*): the
## eye sees the valley, the ants at peace, the light. No picture of a smile, of a prayer, of
## anybody. The two questions at the end are about the child's own day.

const SECOND := "res://assets/premium/ui/play/T_StoryCards2.webp"
const ASK := [
	["ask19_1", [3, "আলহামদুলিল্লাহ বলব", true], [4, "ভুলে যাব", false], [5, "নষ্ট করব", false]],
	["ask19_2", [6, "সাহায্য করব", true], [7, "ভয় দেখাব", false], [8, "চলে যাব", false]],
]

var _row: Array[Dictionary] = []     # the three pictures: {button, place}
var _next_one: int = 0
signal _laid


func _build() -> void:
	questions = ASK
	sheet = SECOND
	super._build()


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(300, 560))
	_doel.set("bubble_offset", Vector2(-60, -300))
	_look(_maktab, NEAR, NEAR, 0.01)
	_look(_valley_stage, VALLEY["wide"], VALLEY["wide"], 0.01)
	_look(_maktab, [Vector3(1.8, 2.6, 9.0), Vector3(1.6, 1.5, 2.4), 42.0], NEAR, 3.0)
	await _wait(1.0)
	_room.call("show_card", 0.0)
	await _tell("ইমাম", "story19_1", 6.4)
	_hush_teller()
	if _over:
		return
	await _lay_in_order()
	if _over:
		return
	_look(_maktab, NEAR, OVER, 1.8)
	await _wait(1.2)
	_room.call("rest_card")
	_doel.call("say", "story14_open", "", 3.4)
	await _wait_for_touch()
	if _over:
		return
	_doel.call("hush")
	await _pop_up()
	if _over:
		return
	await _wait(1.8)
	_look(_maktab, OVER, INTO, 1.7)
	await _wait(1.1)
	await _change(_maktab, _valley_stage, Color("f6ecd0"))
	if _over:
		return
	for ant in _folk:
		_stroll(ant)
	_stroll(_caller)
	# The eye only wanders over the peaceful valley while the words are heard.
	for part: Array in [["story19_2", "wide", "row", 8.0], ["story19_3", "row", "home", 8.0], ["story19_4", "home", "wide", 6.4], ["story19_5", "wide", "ask", 6.4]]:
		_look(_valley_stage, VALLEY[part[1]], VALLEY[part[2]], part[3])
		await _tell("ইমাম", part[0], part[3])
		if _over:
			return
	_hush_teller()
	await _wait(0.8)
	for i in questions.size():
		if _over:
			return
		await _ask(i)
	if not _over:
		_end(finished)


## Three pictures of the first part; touched in the order in which it happened they go up into their places.
func _lay_in_order() -> void:
	var page := Control.new()
	page.name = "Order"
	page.size = KidUI.BASE_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)
	_root.move_child(page, _doel.get_index())
	page.add_child(Kit.patch("panel", Vector2(1080, 120), Vector2(260, 122)))
	var words := Kit.label(VoiceLines.text("order19"), 42)
	words.position = Vector2(290, 128)
	words.size = Vector2(1020, 84)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page.add_child(words)
	VoiceLines.play_next("order19")
	for k in 3:
		var slot := Kit.patch("card", Vector2(300, 225), Vector2(290 + 360.0 * k, 262))
		slot.modulate = Color(1, 1, 1, 0.55)
		page.add_child(slot)
		var number := Kit.label(KidUI.bn(k + 1), 90)
		number.position = Vector2(290 + 360.0 * k, 300)
		number.size = Vector2(300, 140)
		number.modulate.a = 0.6
		page.add_child(number)
	var order := [0, 1, 2]
	while order == [0, 1, 2]:
		order.shuffle()
	_row.clear()
	_next_one = 0
	for i in 3:
		var card: Button = Kit.CardButton.new().setup(Vector2(340, 262), false)
		card.position = Vector2(220.0 + 410.0 * i, 560)
		var part := AtlasTexture.new()
		part.atlas = load(SECOND)
		part.region = Rect2(order[i] * 480, 0, 480, 360)
		var picture := TextureRect.new()
		picture.texture = part
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.position = Vector2(18, 18)
		picture.size = Vector2(304, 226)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		(card.get("face") as Control).add_child(picture)
		card.pressed.connect(_lay.bind(i))
		page.add_child(card)
		card.pivot_offset = Vector2(170, 131)
		_row.append({"button": card, "place": order[i]})
	await _laid
	await _wait(1.0)
	_row.clear()
	page.queue_free()


func _lay(i: int) -> void:
	var card: Button = _row[i]["button"]
	if int(_row[i]["place"]) < _next_one:
		return
	if int(_row[i]["place"]) != _next_one:
		_doel.call("say", VoiceLines.pick_try_again(), "", 1.6)
		var no := create_tween()
		for a: float in [0.05, -0.05, 0.03, 0.0]:
			no.tween_property(card, "rotation", a, 0.08)
		return
	AudioManager.play_coin_sound()
	var up := create_tween()
	up.tween_property(card, "position", Vector2(270.0 + 360.0 * _next_one, 246), 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_next_one += 1
	if _next_one == 3:
		_doel.call("say", VoiceLines.pick_right(), "", 1.6)
		_laid.emit()
