extends "res://scripts/ui/mini_games/mini_game.gd"
## আজ তুমি শিক্ষক (today you are the teacher) - Doel is the pupil today. A
## letter plays; Doel holds up a card, sometimes the right letter and
## sometimes a look-alike. The child is the teacher: "ঠিক" (right) or
## "ভুল" (not right). When Doel was wrong, Doel then shows the right card,
## so the child sees it. Judging is a yes/no, so a lucky guess is half the
## time right: these answers count as practice only, never as proof that a
## letter is known (Mastery SKILL_PRACTICE).

const StoryArt = preload("res://scripts/story/story_art.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")

var _shown_id: String = ""
var _board: Board
var _yes: Button
var _no: Button
var _reveal: float = 0.0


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
	if game_title.is_empty():
		game_title = "আজ তুমি শিক্ষক"
	if not mission_mode:
		rounds_total = 6
	skill = Mastery.SKILL_PRACTICE
	super._ready()


func _build_scene() -> void:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	StagePresets.build(stage, "yard")
	_board = Board.new()
	_board.game = self
	_board.size = BASE_SIZE
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_board)
	_yes = _judge_button("ঠিক ✓", Color("2D7A3D"))
	_yes.position = Vector2(420, 700)
	_yes.pressed.connect(_judge.bind(true))
	_no = _judge_button("ভুল ✗", Color("C2553A"))
	_no.position = Vector2(900, 700)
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
	if randf() < 0.5:
		_shown_id = correct
	else:
		var others := Mastery.confusable(correct, _pool)
		if others.is_empty():
			others = _pool.filter(func(id: String) -> bool: return id != correct)
		_shown_id = str(others[randi() % others.size()]) if not others.is_empty() else correct


func _draw_board(ci: Control, t: float) -> void:
	if _current.is_empty():
		return
	var c := Vector2(800, 420)
	# Doel, big, holding up the card.
	StoryArt.doel(ci, c + Vector2(-230, 60), 1.6, "happy", t)
	var card := Rect2(c + Vector2(-60, -190), Vector2(300, 300))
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
	StoryArt.letter_glyph(ci, shown, card.get_center(), 190.0, Color("1E5128"))
	StoryArt.draw_text(ci, "দোয়েল কি ঠিক কার্ড দেখাল?", Vector2(560, 160), 34.0, Color("1E5128"))


func _choice_control(_letter_id: String) -> Control:
	return _yes if _shown_id == str(_current.get("correct", "")) else _no


func _judge(says_right: bool) -> void:
	if _round_locked or _current.is_empty():
		return
	var correct := str(_current.get("correct", ""))
	var doel_was_right := _shown_id == correct
	var child_right := says_right == doel_was_right
	# Judging counts as practice for the heard letter (never as mastery).
	Mastery.record(correct, Mastery.SKILL_PRACTICE, child_right, _round_hinted, "", false, "teacher")
	if child_right:
		if not _round_missed:
			_count(correct, true)
		_round_locked = true
		AudioManager.play_coin_sound()
		_doel.call("say", "teacher_right" if doel_was_right else "teacher_fix", "", 1.8)
		var tween := create_tween()
		if not doel_was_right:
			tween.tween_property(self, "_reveal", 1.0, 0.3)
			tween.tween_callback(ListenManager.play_letter_sound.bind(correct))
			tween.tween_interval(1.4)
		else:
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
