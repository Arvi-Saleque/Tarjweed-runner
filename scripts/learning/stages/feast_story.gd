extends "res://scripts/learning/stages/scene.gd"
## The stories of Sulaiman (alaihis salam) come to their end (level 1.22): in the maktab lie five closed cards. A finger turns one, and Doel
## says once more what that story taught, in the very words of its own level. No new story, no question; nobody of the
## stories is shown.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const SHEETS := ["res://assets/premium/ui/play/T_StoryCards.webp", "res://assets/premium/ui/play/T_StoryCards2.webp", "res://assets/premium/ui/play/T_StoryCards3.webp"]
const VIEW := [Vector3(0.1, 3.35, 10.7), Vector3(0.1, 2.05, 2.4), 44.0]
## [sheet, picture (tools/godot/story_cards.gd), words, Doel's line].
const LESSONS := [[1, 3, "নিয়ামত পেলে শুকরিয়া", "gift_learn"], [0, 6, "ছোট প্রাণীর প্রতিও দয়া", "deed_done"], [2, 0, "খবর শুনলে আগে যাচাই", "letter_learn"],
	[1, 6, "শেখা জিনিস দিয়ে ভালো কাজ", "works_learn"], [2, 11, "ইবাদত শুধু আল্লাহর", "glass_learn"]]
const CARD := Vector2(288, 356)

var _maktab: Control
var _cards: Array[Button] = []
var _turned: Array[bool] = [false, false, false, false, false]
var _busy: bool = false


func _build() -> void:
	_maktab = _stage()
	MaktabStage.build(_maktab, true)
	_maktab.call("join_still")
	MaktabStage.of(_maktab).call("settle")
	MaktabStage.of(_maktab).call("seat_doel")


func _more() -> void:
	for i in 5:
		var card: Button = Kit.CardButton.new().setup(CARD, false)
		card.name = "Lesson_%d" % i
		card.position = Vector2(800.0 + (CARD.x + 20.0) * (i - 2.5) + 10.0, 168.0 + (18.0 if i % 2 == 1 else 0.0))
		card.pivot_offset = CARD * 0.5
		(card.get("face") as Control).add_child(Kit.pic("star", Vector2(150, 150), Vector2(69, 96)))
		card.pressed.connect(_turn.bind(i))
		_root.add_child(card)
		_cards.append(card)
	_root.move_child(_touch, -1)           # (the hand shows itself over the cards; it takes no touch)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(300, 700))
	_doel.set("bubble_offset", Vector2(330, -20))
	_doel.call("set_bubble_width", 520.0)
	_look(_maktab, VIEW, VIEW, 0.01)
	for card in _cards:
		KidUI.pop_in(card)
	await _wait(0.8)
	_can_touch = true
	while not _over and is_inside_tree() and (_turned.has(false) or _busy):
		await get_tree().process_frame
	if _over or not is_inside_tree():
		return
	_can_touch = false
	MaktabStage.of(_maktab).call("cheer")
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(640, 756)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _turn(i: int) -> void:
	if _over or _busy or not (_can_touch or _turned[i]):
		return
	_busy = true
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var card := _cards[i]
	if not _turned[i]:
		var flip := create_tween()
		flip.tween_property(card, "scale:x", 0.03, 0.18).set_trans(Tween.TRANS_SINE)
		flip.tween_callback(_show_picture.bind(i))
		flip.tween_property(card, "scale:x", 1.0, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		await flip.finished
	_turned[i] = true
	await _say(LESSONS[i][3], 3.4)
	_busy = false


func _show_picture(i: int) -> void:
	var card := _cards[i]
	var face := card.get("face") as Control
	for old in face.get_children():
		if old is TextureRect:
			old.queue_free()
	card.call("set_on", true)
	var part := AtlasTexture.new()
	part.atlas = load(SHEETS[LESSONS[i][0]])
	part.region = Rect2((int(LESSONS[i][1]) % 3) * 480 + 20, (int(LESSONS[i][1]) / 3) * 360, 440, 360)
	var picture := TextureRect.new()
	picture.texture = part
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.position = Vector2(18, 18)
	picture.size = Vector2(252, 206)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.add_child(picture)
	face.add_child(Kit.rim(Rect2(picture.position, picture.size), 20.0, Color("E0A62B"), 4.0))
	face.move_child(card.get("tick"), -1)
	var words := Kit.label(LESSONS[i][2], 34)
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_constant_override("line_spacing", -14)
	words.position = Vector2(14, 230)
	words.custom_minimum_size = Vector2(260, 110)
	words.size = Vector2(260, 110)
	face.add_child(words)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch and not _busy and _turned.has(false):
		_draw_call(ci, _fly_at(), t)


## The next card that is still closed (the hand's place, and the bot's).
func _fly_at() -> Vector2:
	return _cards[maxi(0, _turned.find(false))].position + CARD * 0.5
