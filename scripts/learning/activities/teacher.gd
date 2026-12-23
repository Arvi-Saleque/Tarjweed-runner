extends "res://scripts/ui/mini_games/mini_game.gd"
## আজ তুমি শিক্ষক (today you are the teacher) - Doel is the pupil today. A
## letter plays; Doel holds up a card, sometimes the right letter and
## sometimes a look-alike. The child is the teacher: "ঠিক" (right) or
## "ভুল" (not right). When Doel was wrong and the child caught it, the child
## shows Doel the fix: three letter cards come up and the child puts the
## right one on Doel's slate (drag it there, or tap it). A wrong card only
## slides back. The class is a bright little maktab. Judging is a yes/no, so
## a lucky guess is half the time right: these answers count as practice
## only, never as proof that a letter is known (Mastery SKILL_PRACTICE).

const StoryArt = preload("res://scripts/story/story_art.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")

var _shown_id: String = ""
var _board: Board
var _yes: Button
var _no: Button
var _reveal: float = 0.0
var _cards: Array[Button] = []
var _card_ids: Array[String] = []
var _fixing: bool = false
var _drag_card: int = -1
var _drag_from: Vector2 = Vector2.ZERO
var _drag_grab: Vector2 = Vector2.ZERO
var _drag_moved: bool = false
const SLATE := Rect2(740, 230, 300, 300)
## দোয়েলের ভুল ধরো (World 2): Doel writes two letters together, sometimes
## right, sometimes wrong: letters that should hold hands written apart, or
## a joining stroke after ا د ذ ر ز و (which never join the next letter).
## Both are real letters and real Unicode joining controls (ZWNJ, kashida),
## so nothing is drawn by hand.
var joined_mode: bool = false
var _texts: Dictionary = {}   # card id -> the group as Doel wrote it


class Board extends Control:
	var game: Object
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		if game:
			game.call("_draw_board", self, t)


func _ready() -> void:
	joined_mode = activity_id == "wrongjoin"
	if joined_mode:
		if game_title.is_empty():
			game_title = "দোয়েলের ভুল ধরো"
		var shapes: Array[String] = []
		for id in pool_override:
			var base := ListenManager.base_id(id)
			if ListenManager.is_connector(base):
				shapes.append(id if id.contains("@") else ListenManager.form_item(base, "initial"))
		if shapes.is_empty():
			shapes.assign(["02_ba@initial", "24_mim@initial", "23_lam@initial"])
		pool_override = shapes
	if game_title.is_empty():
		game_title = "দোয়েলের ভুল হরকত" if activity_id == "wrongmark" else "আজ তুমি শিক্ষক"
	if not mission_mode:
		rounds_total = 6
	skill = Mastery.SKILL_PRACTICE
	super._ready()
	# One Doel only: the helper is the pupil holding up the card.
	_doel.call("set_home", Vector2(570, 480), 1.6)
	# A name shown in place of a missing recording sits under the slate.
	_name_hint.position = Vector2(600, 560)


func _build_scene() -> void:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	StagePresets.build(stage, "maktab")
	_board = Board.new()
	_board.game = self
	_board.size = BASE_SIZE
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_board)
	_yes = _judge_button("ঠিক ✓", Color("2D7A3D"))
	_yes.position = Vector2(560, 690)
	_yes.pressed.connect(_judge.bind(true))
	_no = _judge_button("ভুল ✗", Color("C2553A"))
	_no.position = Vector2(900, 690)
	_no.pressed.connect(_judge.bind(false))


func _judge_button(text: String, color: Color) -> Button:
	var button := make_button(text, 40, Vector2(280, 120))
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, make_style(color if state != "hover" else color.lightened(0.1), color.darkened(0.3), 4, 30))
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	_root.add_child(button)
	return button


## Half the time Doel shows the right letter, else a look-alike.
func _start_round(question: Dictionary) -> void:
	var correct := str(question.get("correct", ""))
	_reveal = 0.0
	_clear_cards()
	_fixing = false
	_yes.visible = true
	_no.visible = true
	if joined_mode:
		_make_joined_round(correct)
		return
	if randf() < 0.5:
		_shown_id = correct
	else:
		var others := Mastery.confusable(correct, _pool)
		if others.is_empty():
			others = _pool.filter(func(id: String) -> bool: return id != correct)
		_shown_id = str(others[randi() % others.size()]) if not others.is_empty() else correct


## The group Doel writes this round (the answer letter joins its partner).
func _make_joined_round(correct: String) -> void:
	_texts.clear()
	var base := ListenManager.base_id(correct)
	var partner := "03_ta" if base != "03_ta" else "02_ba"
	for id in _pool:
		var b := ListenManager.base_id(id)
		if b != base and randf() < 0.6:
			partner = b
			break
	var loner := ""
	if randf() < 0.4:
		var loners: Array[String] = ListenManager.NON_CONNECTORS.duplicate()
		loner = loners[randi() % loners.size()]
	var right_text := ListenManager.joined_text([base, partner])
	var apart := str(ListenManager.get_letter(base).get("letter", "")) + ListenManager.ZWNJ + str(ListenManager.get_letter(partner).get("letter", ""))
	_texts[correct] = right_text
	_texts["wrong:apart"] = apart
	if not loner.is_empty():
		# With a letter that never joins: written right it stands alone;
		# Doel's wrong one pulls a joining stroke out of it.
		var loner_glyph := str(ListenManager.get_letter(loner).get("letter", ""))
		_texts[correct] = loner_glyph + right_text
		_texts["wrong:apart"] = loner_glyph + apart
		_texts["wrong:loner"] = loner_glyph + ListenManager.TATWEEL + right_text
	if randf() < 0.5:
		_shown_id = correct
	else:
		_shown_id = "wrong:loner" if _texts.has("wrong:loner") and randf() < 0.6 else "wrong:apart"


func letter_text(letter_id: String) -> String:
	if _texts.has(letter_id):
		return str(_texts[letter_id])
	return super.letter_text(letter_id)


func _draw_board(ci: Control, t: float) -> void:
	if _current.is_empty():
		return
	var card := SLATE
	var box := StyleBoxFlat.new()
	box.bg_color = Color("FFFDF3")
	box.border_color = Color("9B7445")
	box.set_border_width_all(6)
	box.set_corner_radius_all(24)
	box.shadow_color = Color(0, 0, 0, 0.25)
	box.shadow_size = 10
	ci.draw_style_box(box, card)
	var shown := letter_text(_shown_id)
	if _reveal > 0.0:
		shown = letter_text(str(_current.get("correct", "")))
	StoryArt.letter_glyph(ci, shown, card.get_center(), 190.0 if not joined_mode else 150.0, Color("1E5128"))
	var pill := StyleBoxFlat.new()
	pill.bg_color = Color(1, 0.98, 0.9, 0.95)
	pill.border_color = Color("9B7445")
	pill.set_border_width_all(3)
	pill.set_corner_radius_all(26)
	ci.draw_style_box(pill, Rect2(480, 118, 640, 64))
	var ask := "দোয়েল কি ঠিক কার্ড দেখাল?"
	if joined_mode:
		ask = "দোয়েল কি ঠিক করে জুড়েছে?"
	elif activity_id == "wrongmark":
		ask = "দোয়েল কি ঠিক হরকত দেখাল?"
	StoryArt.draw_text(ci, "এবার ঠিক কার্ডটা দোয়েলের বোর্ডে দাও" if _fixing else ask, Vector2(520, 164), 34.0, Color("1E5128"))
	if _fixing:
		ci.draw_arc(card.get_center(), 175.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 40, Color(1, 0.9, 0.4, 0.8), 6.0)


func _choice_control(letter_id: String) -> Control:
	if _fixing:
		var index := _card_ids.find(letter_id)
		return _cards[index] if index >= 0 else null
	return _yes if _shown_id == str(_current.get("correct", "")) else _no


## Doel's bubble keeps off the slate, so the letter is never covered.
func _avoid_rects() -> Array[Rect2]:
	var out := super._avoid_rects()
	out.append(SLATE)
	out.append(Rect2(480, 118, 640, 64))
	return out


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = [_yes, _no]
	for card in _cards:
		out.append(card)
	return out


## The child shows the fix: three cards, one goes on Doel's slate.
func _start_fix() -> void:
	_fixing = true
	_round_misses = 0
	_yes.visible = false
	_no.visible = false
	var correct := str(_current.get("correct", ""))
	var ids: Array[String] = [correct, _shown_id]
	if joined_mode:
		for id in _texts.keys():
			if ids.size() < 3 and not ids.has(str(id)):
				ids.append(str(id))
	for id in _pool:
		if ids.size() >= 3 or joined_mode:
			break
		if not ids.has(id):
			ids.append(id)
	ids.shuffle()
	for i in ids.size():
		var card := make_button("", 10, Vector2(170, 170))
		card.size = Vector2(170, 170)
		card.position = Vector2(470 + 230 * i, 640)
		var tint: Color = [Color("FFE9B8"), Color("D7F0FF"), Color("E3F7D2")][i % 3]
		for state in ["normal", "hover", "pressed"]:
			card.add_theme_stylebox_override(state, make_style(tint, Color("9B7445"), 5, 26))
		var label := make_arabic_label(letter_text(ids[i]), 96, COL_DARK_GREEN)
		label.size = card.size
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(label)
		card.pressed.connect(_on_card_pressed.bind(i))
		card.gui_input.connect(_on_card_gui.bind(i))
		_root.add_child(card)
		_cards.append(card)
		_card_ids.append(ids[i])
		card.scale = Vector2(0.5, 0.5)
		card.pivot_offset = card.size * 0.5
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_card_gui(event: InputEvent, index: int) -> void:
	if not _fixing or _round_locked:
		return
	var card := _cards[index]
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_drag_card = index
			_drag_from = card.position
			_drag_grab = _to_board(button.global_position) - card.position
			_drag_moved = false
		elif _drag_card == index:
			_drag_card = -1
			if _drag_moved:
				card.z_index = 0
				if SLATE.grow(80.0).has_point(card.position + card.size * 0.5):
					_place_card(index)
				else:
					note_slip("drag")
					create_tween().tween_property(card, "position", _drag_from, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif event is InputEventMouseMotion and _drag_card == index:
		var p := _to_board((event as InputEventMouseMotion).global_position) - _drag_grab
		if not _drag_moved and p.distance_to(_drag_from) > 14.0:
			_drag_moved = true
			card.z_index = 10
		if _drag_moved:
			card.position = p


func _on_card_pressed(index: int) -> void:
	if _drag_moved:
		_drag_moved = false
		return
	_place_card(index)


func _place_card(index: int) -> void:
	if not _fixing or _round_locked:
		return
	var correct := str(_current.get("correct", ""))
	var picked := _card_ids[index]
	var card := _cards[index]
	Mastery.record(correct, Mastery.SKILL_PRACTICE, picked == correct, _round_hinted, picked, false, "teacher")
	if picked == correct:
		_round_locked = true
		_doel.call("set_mood", "cheer", 1.4)
		_doel.call("say", "teacher_right", "", 1.6)
		AudioManager.play_coin_sound()
		var tween := create_tween()
		tween.tween_property(card, "position", SLATE.get_center() - card.size * 0.5, 0.25).set_trans(Tween.TRANS_SINE)
		tween.tween_property(card, "modulate:a", 0.0, 0.2)
		tween.tween_property(self, "_reveal", 1.0, 0.2)
		tween.tween_callback(ListenManager.play_letter_sound.bind(correct))
		tween.tween_interval(1.3)
		tween.tween_callback(_round_done)
	else:
		_round_misses += 1
		_doel.call("set_mood", "think", 1.4)
		var back := create_tween()
		back.tween_property(card, "rotation", 0.1, 0.08)
		back.tween_property(card, "rotation", -0.1, 0.12)
		back.tween_property(card, "rotation", 0.0, 0.08)
		back.tween_property(card, "position", Vector2(470 + 230 * index, 640), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		get_tree().create_timer(0.7).timeout.connect(_say_current)
		if _round_misses >= 2 and not _round_hinted:
			_give_hint()


func _clear_cards() -> void:
	for card in _cards:
		if is_instance_valid(card):
			card.queue_free()
	_cards.clear()
	_card_ids.clear()


func _judge(says_right: bool) -> void:
	if _round_locked or _fixing or _current.is_empty() or _too_early():
		return
	var correct := str(_current.get("correct", ""))
	var doel_was_right := _shown_id == correct
	var child_right := says_right == doel_was_right
	# Judging counts as practice for the heard letter (never as mastery).
	Mastery.record(correct, Mastery.SKILL_PRACTICE, child_right, _round_hinted, "", false, "teacher")
	if child_right:
		if not _round_missed:
			_count(correct, true)
		AudioManager.play_coin_sound()
		_doel.call("set_mood", "cheer", 1.2)
		if doel_was_right:
			_doel.call("say", "teacher_right", "", 1.8)
		if not doel_was_right:
			# Caught Doel's mistake: now show the fix.
			_doel.call("say", "teacher_fix", "", 1.8)
			_start_fix()
		else:
			_round_locked = true
			var tween := create_tween()
			tween.tween_interval(1.0)
			tween.tween_callback(_round_done)
	else:
		if not _round_missed:
			_round_missed = true
			_mistakes += 1
			_count(correct, false)
		_round_misses += 1
		_doel.call("say", "teacher_try", "", 1.8)
		get_tree().create_timer(0.7).timeout.connect(_say_again_after_miss.bind(_round))
		if _round_misses >= 2 and not _round_hinted:
			_give_hint()
