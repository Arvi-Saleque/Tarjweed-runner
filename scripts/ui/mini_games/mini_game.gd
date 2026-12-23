extends Control
## MiniGame - shared base of the play-corner games (খেলাঘর): জোনাকি ধরো,
## নৌকা বাইচ and আঙুলে আঁকো.
##
## A game is a few short rounds. Each round a letter's sound plays and the
## child finds it. A miss is never punished and the right answer is never
## coloured in: the letter plays again and the child tries again. After two
## misses (or a long quiet spell) Doel offers help and, when asked, flies
## over to point at it; that round then counts as helped. Nothing is timed.
## Letters come from the stages the child has reached (or the mission's own
## letters); due and weak letters come up more (Mastery). At the end the
## right/wrong counts go to the saved letter stats (letter garden,
## grown-ups' report) and every first try to the per-letter mastery.
##
## Subclasses override _build_scene() and _start_round(question), call
## _answer(letter_id) when the child picks and _round_done() when its
## animation has finished, and may override _choice_control(letter_id) so
## Doel can point at an answer.
##
## In a mission (mission_mode) the game takes its letters from pool_override
## and, instead of its own end card, emits finished(result) and closes.

signal closed
signal finished(result: Dictionary)

const Mastery = preload("res://scripts/learning/mastery.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const VoiceLinesScript = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const SoftUIScript = preload("res://scripts/ui/premium/soft_ui.gd")
const BASE_SIZE := Vector2(1600.0, 900.0)
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const COL_SOFT := Color("5F604F")
const LOOK_ALIKE_CHANCE: float = 0.5

var game_title: String = ""
var rounds_total: int = 8
## Mission use: the letters to play (empty = the stages reached).
var pool_override: Array[String] = []
var mission_mode: bool = false
## A learning check: no help from Doel, nothing changes after a miss.
var assessment: bool = false
## Which skill a right answer shows (Mastery.SKILL_*).
var skill: String = "audio"
## The opening line Doel says (VoiceLines id), "" for none.
var intro_line: String = ""
## Which activity this is (for Mastery's cross-activity recall); the
## mission screen sets it, else it comes from the script's file name.
var activity_id: String = ""
## A first tap sooner than this after the sound starts cannot have been a
## listened answer: it is a likely guess and earns nothing (no blame).
const QUICK_TAP := 0.35
var _sound_at: float = -10.0
## Answers are taken from here on: the round's letter has been heard.
var _open_at: float = -10.0
var _letter_said: bool = false
var _doel: Control
var _round_hinted: bool = false
var _round_misses: int = 0
var _round_started: float = 0.0
var _help_offered: bool = false
var _hints_total: int = 0
var _clock: float = 0.0

var _root: Control
var _pool: Array[String] = []
var _recent: Array[String] = []
var _results: Dictionary = {}   # letter id -> {"right", "wrong"}
var _round: int = 0
var _mistakes: int = 0
## Hand slips (a drag let go in the wrong place): counted apart, never as a
## learning mistake and never in the stars.
var _slips: int = 0
var _round_missed: bool = false
var _round_locked: bool = false
var _current: Dictionary = {}   # {"correct": id, "choices": [ids]}
var _progress_label: Label
var _again: Button
## Text grows on small screens (a 960x540 phone shows the board at 0.6x,
## so a 26 px label would read as 16 px): 1.0 on big screens, up to 1.35.
var text_boost: float = 1.0
var _name_hint: Label
var _end_panel: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_pool = pool_override.duplicate() if not pool_override.is_empty() else ListenManager.get_reached_letter_ids()
	if activity_id.is_empty():
		activity_id = str(get_script().resource_path.get_file().get_basename())

	_root = Control.new()
	_root.size = BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.clip_contents = true
	add_child(_root)

	_build_scene()
	_build_header()
	_doel = Control.new()
	_doel.name = "DoelHelper"
	_doel.set_script(DoelHelperScript)
	_root.add_child(_doel)
	_doel.connect("help_requested", _give_hint)
	_doel.set("avoid_source", _avoid_rects)
	if not intro_line.is_empty():
		_doel.call("say", intro_line)
	# The first time a child meets this game: the hand shows the move at once.
	if Tutorial.due("game_" + activity_id):
		Tutorial.mark("game_" + activity_id)
		if _first_time_hand():
			_doel.call("say_next", "tut_watch_hand", "", 3.0)
	_layout()
	resized.connect(_layout)
	_next_round.call_deferred()


func _layout() -> void:
	if _root == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_root.scale = Vector2(scale_value, scale_value)
	_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5
	var boost := clampf(0.8 / maxf(scale_value, 0.01), 1.0, 1.35)
	if absf(boost - text_boost) > 0.01:
		text_boost = boost
		_apply_text_boost()


## Small screens: the header, Doel's words and help grow a little.
func _apply_text_boost() -> void:
	if _again:
		_again.set("base_scale", minf(text_boost, 1.2))
		_again.scale = Vector2.ONE * minf(text_boost, 1.2)
	if _progress_label:
		_progress_label.add_theme_font_size_override("font_size", int(30.0 * text_boost))
	if _doel:
		_doel.call("set_text_boost", text_boost)


# =============================================================================
# For subclasses
# =============================================================================

## Builds the backdrop and the game's pieces inside _root.
## A game with a hands-on move shows it at once the first time (true).
func _first_time_hand() -> bool:
	return false


func _build_scene() -> void:
	pass


## Shows a new round. question = {"correct": id, "choices": [ids, shuffled]}.
func _start_round(_question: Dictionary) -> void:
	pass


## How many answers a round offers (age setting; one more later on for
## the middle age).
func _choice_count() -> int:
	var count: int = AgePreset.choices()
	if count == 3 and _round > 3:
		count = 4
	return clampi(count, 2, maxi(2, _pool.size()))


## The control showing `letter_id` this round, for Doel to point at.
func _choice_control(_letter_id: String) -> Control:
	return null


## The child picked a letter. Returns true when it is the right one. A miss
## plays the letter again; only the first try of a round counts in the stats.
func _answer(letter_id: String) -> bool:
	if _round_locked or _current.is_empty():
		return false
	var correct_id: String = str(_current.get("correct", ""))
	var is_right: bool = letter_id == correct_id
	var quick: bool = not _round_missed and _clock - _sound_at < QUICK_TAP
	if is_right:
		if not _round_missed:
			_count(correct_id, true)
		Mastery.record(correct_id, skill if not _round_missed else Mastery.SKILL_PRACTICE, true, _round_hinted, "", not _round_missed, activity_id, quick)
		_round_locked = true
		_doel.call("hide_help")
		_doel.call("set_mood", "cheer", 1.2)
		if _round_missed or randf() < 0.35:
			_doel.call("say", VoiceLinesScript.pick_right(), "", 1.6)
		AudioManager.play_coin_sound()
	else:
		Mastery.record(correct_id, skill if not _round_missed else Mastery.SKILL_PRACTICE, false, _round_hinted, letter_id, not _round_missed, activity_id, quick)
		if not _round_missed:
			_round_missed = true
			_mistakes += 1
			_count(correct_id, false)
		_round_misses += 1
		_doel.call("set_mood", "think", 1.4)
		# Slow down: a short pause, then the right sound again.
		_doel.call("say", VoiceLinesScript.pick_try_again(), "", 1.8)
		get_tree().create_timer(0.7).timeout.connect(_say_again_after_miss.bind(_round))
		if _round_misses >= 2 and not assessment and not _round_hinted:
			_give_hint()
	return is_right


## True while the round's letter waits for Doel's line to end (a praise line
## can be 3 s long): the child has not heard the letter yet.
func _waiting_for_sound() -> bool:
	return _clock < _open_at


## Every pick asks this first. A pick before the letter was heard is not an
## answer (no "try again", no mistake, nothing recorded): Doel stops at once
## and the letter plays, so the tap never feels dead.
func _too_early() -> bool:
	if not _waiting_for_sound():
		return false
	if _clock < _sound_at:
		_doel.call("hush")
		ListenManager.play_letter_sound(str(_current.get("correct", "")))
		_sound_at = _clock
		_open_at = _clock + QUICK_TAP
	return true


## A hand slip: the thing glides back and the child simply tries again. It
## is not a wrong answer (no letter is recorded, no "try again" line).
func note_slip(_kind: String = "") -> void:
	_slips += 1
	_round_started = _clock
	if _doel:
		_doel.call("set_mood", "think", 0.8)


## Rects Doel's speech bubble should keep clear of (the things to tap).
## Where Doel sits to point at an answer (global rect): above it, unless
## that would cover the board or the Arabic, then beside or below it.
func hint_perch(global_rect: Rect2) -> Vector2:
	var a := _to_board(global_rect.position)
	var r := Rect2(a, _to_board(global_rect.end) - a)
	var c := r.get_center()
	var spots: Array[Vector2] = [
		Vector2(c.x - 30.0, r.position.y - 86.0),
		Vector2(r.position.x - 80.0, c.y - 20.0),
		Vector2(r.end.x + 80.0, c.y - 20.0),
		Vector2(c.x - 30.0, r.end.y + 70.0),
	]
	var avoid := _avoid_rects()
	for spot in spots:
		if bird_rect(spot).intersects(r):
			continue
		var clear := true
		for zone in avoid:
			if zone.intersects(bird_rect(spot)):
				clear = false
				break
		if clear and Rect2(Vector2.ZERO, KidUI.BASE_SIZE).encloses(bird_rect(spot)):
			return spot
	return spots[0]


## The space Doel's body takes when it sits at `spot` (board coordinates).
static func bird_rect(spot: Vector2) -> Rect2:
	return Rect2(spot - Vector2(70, 55), Vector2(140, 105))


func _avoid_rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for control in _avoid_controls():
		if control != null and is_instance_valid(control) and control.visible:
			var gr := control.get_global_rect()
			var a := _to_board(gr.position)
			out.append(Rect2(a, _to_board(gr.end) - a))
	return out


func _avoid_controls() -> Array[Control]:
	return []


func _to_board(global_pos: Vector2) -> Vector2:
	return _root.get_global_transform().affine_inverse() * global_pos


func _say_again_after_miss(round_at_miss: int) -> void:
	if is_inside_tree() and not _round_locked and _round == round_at_miss:
		_say_current()


func _say_twice(correct_id: String) -> void:
	if is_inside_tree() and str(_current.get("correct", "")) == correct_id and not _round_locked:
		ListenManager.play_letter_sound(correct_id)


## Doel points at the right answer (asked for, or after two misses).
func _give_hint() -> void:
	if assessment or _round_locked or _current.is_empty():
		return
	if not _round_hinted:
		_round_hinted = true
		_hints_total += 1
	var target := _choice_control(str(_current.get("correct", "")))
	if target != null and is_instance_valid(target):
		var rect := target.get_global_rect()
		_doel.call("perch_at", hint_perch(rect), _to_board(rect.get_center()))
	else:
		_doel.call("say", "intro_tap_letter")
	_say_current()


func _process(delta: float) -> void:
	_clock += delta
	if assessment or _round_locked or _help_offered or _current.is_empty() or _end_panel != null:
		return
	if _clock - _round_started > AgePreset.hint_seconds():
		_help_offered = true
		_doel.call("offer_help")


## The round's animation is over: next round, or the end card.
func _round_done() -> void:
	_next_round()


# =============================================================================
# Rounds
# =============================================================================

func _next_round() -> void:
	if not is_inside_tree():
		return
	if _round >= rounds_total:
		_finish()
		return
	_round += 1
	_round_missed = false
	_round_locked = false
	_round_hinted = false
	_round_misses = 0
	_help_offered = false
	_letter_said = false
	_open_at = _clock
	_round_started = _clock
	if _doel:
		_doel.call("go_home")
		_doel.call("hide_help")
	_progress_label.text = "%s / %s" % [_bn(_round), _bn(rounds_total)]
	_current = _make_question(_choice_count())
	_start_round(_current)
	# Doel stays on top of the round's things (so it can point at them).
	if _doel:
		_root.move_child(_doel, _root.get_child_count() - 1)
	_say_current()


func _say_current() -> void:
	var correct_id: String = str(_current.get("correct", ""))
	# The letter waits for Doel's spoken line; taps before it sounds are not counted.
	var wait: float = ListenManager.doel_voice_left()
	_sound_at = _clock + wait
	var has_audio: bool = ListenManager.play_letter_sound(correct_id)
	# Only the round's first time: a repeat (after a miss, a hint) never
	# holds up a child who has heard the letter already.
	if has_audio and wait > 0.0 and not _letter_said:
		_open_at = _sound_at + QUICK_TAP
	_letter_said = true
	if has_audio and AgePreset.say_twice():
		get_tree().create_timer(1.7 + wait).timeout.connect(_say_twice.bind(correct_id))
	# No recording: show the letter's Bangla name instead.
	_name_hint.text = "" if has_audio else str(ListenManager.get_letter(correct_id).get("bangla", ""))
	_name_hint.visible = not has_audio


func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var choices: Array[String] = [correct_id]
	if randf() < LOOK_ALIKE_CHANCE:
		var twins: Array[String] = []
		for other in Mastery.confusable(correct_id, _pool):
			if _fits_choice(other, choices):
				twins.append(other)
		twins.shuffle()
		if not twins.is_empty():
			choices.append(twins[0])
	var others: Array[String] = _pool.duplicate()
	others.shuffle()
	for candidate in others:
		if choices.size() >= count:
			break
		if _fits_choice(candidate, choices):
			choices.append(candidate)
	choices.shuffle()
	return {"correct": correct_id, "choices": choices}


## May `candidate` join this round's answers? Never twice, never the same
## look, and when the child picks by the sound (the letter's name), never
## two shapes of one letter (بـ and ـب both sound "ba": both would be right).
func _fits_choice(candidate: String, choices: Array[String], by_sound: bool = true) -> bool:
	if candidate.is_empty() or choices.has(candidate):
		return false
	var text := letter_text(candidate)
	var sound := ListenManager.sound_id(candidate)
	for other in choices:
		if letter_text(other) == text:
			return false
		if by_sound and ListenManager.sound_id(other) == sound:
			return false
	return true


## Due, weak and new letters come up more (Mastery); the last two are skipped.
func _pick_correct() -> String:
	var picked: String = Mastery.pick(_pool, _recent)
	_recent.append(picked)
	while _recent.size() > mini(2, _pool.size() - 1):
		_recent.pop_front()
	return picked


func _count(letter_id: String, is_right: bool) -> void:
	var entry: Dictionary = _results.get(letter_id, {"right": 0, "wrong": 0})
	var key := "right" if is_right else "wrong"
	entry[key] = int(entry.get(key, 0)) + 1
	_results[letter_id] = entry


func _finish() -> void:
	ListenManager.record_letter_results(_results)
	_results = {}
	var stars: int = 3
	if _mistakes > 2:
		stars = 1
	elif _mistakes > 0:
		stars = 2
	if mission_mode:
		SaveManager.save_now()
		finished.emit({"stars": stars, "mistakes": _mistakes, "hints": _hints_total, "rounds": _round, "slips": _slips})
		queue_free()
		return
	_show_end_panel(stars)


# =============================================================================
# Header and end card
# =============================================================================

func _build_header() -> void:
	var back := KidUI.make_close_button()
	back.position = Vector2(1494, 24)
	back.pressed.connect(_close)
	_root.add_child(back)

	# The game's name on a small soft pill (Doel says it aloud too).
	var title_panel := PanelContainer.new()
	title_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title_style := make_style(Color(1, 1, 1, 0.9), Color(0, 0, 0, 0), 0, 34)
	title_style.content_margin_left = 34
	title_style.content_margin_right = 34
	title_style.content_margin_top = 4
	title_style.content_margin_bottom = 6
	title_style.shadow_color = Color(0, 0, 0, 0.14)
	title_style.shadow_size = 10
	title_style.shadow_offset = Vector2(0, 4)
	title_panel.add_theme_stylebox_override("panel", title_style)
	_root.add_child(title_panel)
	title_panel.add_child(make_bangla_label(game_title, 34, Color("1E3A2A")))
	title_panel.position = Vector2(620, 26)
	var center_title := func() -> void: title_panel.position.x = 800.0 - title_panel.size.x * 0.5
	title_panel.resized.connect(center_title)
	center_title.call_deferred()

	# Rounds as little dots under the name (filled as they are played).
	var dots := RoundDots.new()
	dots.owner_game = self
	dots.position = Vector2(600, 96)
	dots.size = Vector2(400, 34)
	_root.add_child(dots)
	_progress_label = make_bangla_label("", 30, COL_DARK_GREEN)
	_progress_label.visible = false
	_root.add_child(_progress_label)

	# Hear it again: a round ear-and-sound button (no words to read).
	var again: Button = SoftUIScript.OrbButton.new().setup("sound_on", Color("2E86C1"), 108.0)
	again.name = "Again"
	_again = again
	again.position = Vector2(30, 20)
	again.pressed.connect(func() -> void:
		VoiceLinesScript.stop()
		_say_current())
	_root.add_child(again)

	_name_hint = make_bangla_label("", 40, COL_DARK_GREEN)
	_name_hint.position = Vector2(600, 130)
	_name_hint.size = Vector2(400, 60)
	_name_hint.add_theme_stylebox_override("normal", make_style(Color(1, 0.98, 0.9, 0.9), Color(0, 0, 0, 0), 0, 20))
	_name_hint.visible = false
	_root.add_child(_name_hint)


## The rounds of a game as a row of small round dots.
class RoundDots extends Control:
	var owner_game: Object
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		if owner_game == null:
			return
		var total := maxi(1, int(owner_game.get("rounds_total")))
		var done := clampi(int(owner_game.get("_round")) - 1, 0, total)
		var gap := minf(34.0, 380.0 / float(total))
		var x0 := size.x * 0.5 - gap * float(total - 1) * 0.5
		for i in total:
			var c := Vector2(x0 + gap * float(i), size.y * 0.5)
			draw_circle(c + Vector2(0, 2), 10.0, Color(0, 0, 0, 0.15))
			draw_circle(c, 10.0, Color.WHITE)
			if i < done:
				draw_circle(c, 7.0, Color("F2B84B"))
			elif i == done:
				draw_circle(c, 7.0, Color("2FA35A"))


func _show_end_panel(stars: int) -> void:
	_end_panel = Control.new()
	_end_panel.size = BASE_SIZE
	_end_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_end_panel)

	var dim := ColorRect.new()
	dim.size = BASE_SIZE
	dim.color = Color(0.05, 0.12, 0.06, 0.5)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_end_panel.add_child(dim)

	var panel := PanelContainer.new()
	panel.position = Vector2(470, 220)
	panel.size = Vector2(660, 420)
	panel.add_theme_stylebox_override("panel", make_style(COL_CREAM, COL_DARK_GREEN, 8, 36))
	_end_panel.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 22)
	panel.add_child(vbox)
	vbox.add_child(make_bangla_label("দারুণ খেলেছ!", 52, COL_DARK_GREEN))

	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 18)
	vbox.add_child(stars_row)
	for i in 3:
		var star := TextureRect.new()
		star.texture = UITheme.icon_star
		star.custom_minimum_size = Vector2(80, 80)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.modulate = Color.WHITE if i < stars else Color(0.35, 0.35, 0.35, 0.6)
		stars_row.add_child(star)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	vbox.add_child(buttons)
	var again := make_button("আবার খেলি", 30, Vector2(220, 80))
	again.pressed.connect(_restart)
	buttons.add_child(again)
	var back := make_button("খেলাঘরে ফিরি", 30, Vector2(260, 80))
	back.pressed.connect(_close)
	buttons.add_child(back)

	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(0.75, 0.75)
	var tween := create_tween()
	tween.tween_property(panel, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _restart() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_slips = 0
	if _end_panel:
		_end_panel.queue_free()
		_end_panel = null
	_round = 0
	_mistakes = 0
	_next_round()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLinesScript.stop()
	# Counts from an unfinished game still help the garden and the report.
	ListenManager.record_letter_results(_results)
	_results = {}
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


# =============================================================================
# Helpers (also used by the games)
# =============================================================================

func make_arabic_label(text: String, size: int, color: Color = COL_DARK_GREEN) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.text_direction = Control.TEXT_DIRECTION_RTL
	if UITheme.font_arabic:
		label.add_theme_font_override("font", UITheme.font_arabic)
	label.add_theme_font_size_override("font_size", fit_arabic_size(text, size))
	label.add_theme_color_override("font_color", color)
	return label


## A joined shape (بـ ـبـ) is wider than a lone letter: it is drawn a
## little smaller, the same in both directions, so it stays inside its
## bubble or card and is never squeezed.
static func fit_arabic_size(text: String, size: int, max_width_ratio: float = 1.25) -> int:
	if text.length() <= 1 or text.contains(" "):
		return size
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var room := float(size) * max_width_ratio
	if width <= room or width <= 0.0:
		return size
	return int(maxf(float(size) * 0.45, float(size) * room / width))


func make_bangla_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_bangla:
		label.add_theme_font_override("font", UITheme.font_bangla)
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func make_button(text: String, size: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.size = min_size
	button.focus_mode = Control.FOCUS_NONE
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", size)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, Color.WHITE)
	button.add_theme_stylebox_override("normal", make_style(COL_BUTTON, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("hover", make_style(COL_BUTTON_HOVER, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("pressed", make_style(COL_DARK_GREEN, COL_DARK_GREEN, 3, 22))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button


func make_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func letter_text(letter_id: String) -> String:
	return str(ListenManager.get_letter(letter_id).get("letter", ""))


func _bn(value: int) -> String:
	var text := str(value)
	var out := ""
	for ch in text:
		out += BN_DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out
