extends Control
## ListenHUD — HUD for the "Listen & Pick" letter stage.
## - Top: speaker button (plays the letter again), short prompt, level progress
## - Bottom: three big letter cards matching the three lanes (tap = go there)
## - After a miss: a big card with the right letter, "এটা ছিল ..." (that was ...)
## - Level-complete panel with stars and Next / Again / Map buttons
## - "অক্ষর-জাদু": three right in a row turns the last letter into its
##   album picture for a moment (scripts/ui/letter_magic.gd)
## - Story pages at a stage's start and end, the "সাঁকো বানাও" bridge game
##   after a stage's last level, the calm goodbye after today's play time,
##   and the small roadside surprises (scripts/world/path_surprises.gd)

const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_HIGHLIGHT := Color("FFF1BF")
const COL_CORRECT := Color("3CC25B")
const COL_WRONG := Color("E5534B")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const LANE_COLORS: Array[Color] = [Color("2F80ED"), Color("F2994A"), Color("9B51E0")]
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const LevelIntroScript = preload("res://scripts/ui/level_intro.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const BridgeFinaleScript = preload("res://scripts/ui/bridge_finale.gd")
const GoodbyeCardScript = preload("res://scripts/ui/goodbye_card.gd")
const PathSurprisesScript = preload("res://scripts/world/path_surprises.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const StoryData = preload("res://scripts/story/story_data.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Festival = preload("res://scripts/family/festival.gd")
const Certificates = preload("res://scripts/family/certificates.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")
const CertificateCardScript = preload("res://scripts/ui/certificate_card.gd")
const FestivalDecorScript = preload("res://scripts/world/festival_decor.gd")
const LetterMagicScript = preload("res://scripts/ui/letter_magic.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const StarBurstScript = preload("res://scripts/ui/star_burst.gd")
## Right answers in a row for the letter magic, and how often it may come
## in one level (so it stays a surprise).
const MAGIC_STREAK := 3
const MAGIC_PER_LEVEL := 2
## Example letters on the forms stage's "খাতায় লেখো" card.
const COPYBOOK_FORM_LETTERS: Array[String] = ["02_ba", "05_jim", "18_ain"]

var _prompt_label: Label
var _name_label: Label
var _progress_label: Label
var _speaker_btn: Button
var _cards_row: HBoxContainer
var _cards: Array[Button] = []
var _card_labels: Array[Label] = []
var _card_styles: Array[StyleBoxFlat] = []
var _feedback_label: Label
var _hint_panel: PanelContainer
var _hint_letter: Label
var _hint_name: Label
var _hint_tween: Tween
var _flower_lanes: Dictionary = {}   # lane -> true for the flower lane of intro levels
var _overlay: Control
var _shown_lane: int = -1
var _result_lanes: Dictionary = {}   # lane -> Color while a result is shown
var _cards_tween: Tween
var _feedback_tween: Tween
var _festival_greeted: bool = false
var _magic: Control
var _magic_streak: int = 0
var _magic_count: int = 0
var _last_letter_id: String = ""


func _ready() -> void:
	if not GameManager.is_listen_mode():
		visible = false
		set_process(false)
		return

	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Playing together (map > পরিবার): in "বড়রা বলবে" the phone stays quiet.
	ListenManager.prompt_voice_enabled = FamilyPlay.mode != FamilyPlay.GROWNUP_SAYS
	ListenManager.record_letter_stats = true
	FamilyPlay.partner_turn = false

	_create_top_panel()
	_create_cards()
	_create_feedback_label()
	_create_hint_panel()
	_magic = Control.new()
	_magic.set_script(LetterMagicScript)
	add_child(_magic)

	ListenManager.question_changed.connect(_on_question_changed)
	ListenManager.answer_result.connect(_on_answer_result)
	ListenManager.wrong_answer_letter.connect(_on_wrong_answer_letter)
	ListenManager.progress_changed.connect(_on_progress_changed)
	ListenManager.level_completed.connect(_on_level_completed)
	GameManager.game_paused.connect(func(): _cards_row.visible = false)
	GameManager.game_resumed.connect(func(): _cards_row.visible = true)
	GameManager.game_started.connect(_on_game_started)

	_on_progress_changed(0, ListenManager.get_correct_needed_for(GameManager.current_listen_level))
	_set_cards_visible(false, true)
	_add_path_surprises.call_deferred()


func _exit_tree() -> void:
	ListenManager.prompt_voice_enabled = true
	ListenManager.record_letter_stats = true


## The roadside surprises live in the 3D world (the game scene's root).
func _add_path_surprises() -> void:
	var world: Node = get_tree().current_scene
	if not (world is Node3D):
		world = get_parent().get_parent() if get_parent() else null
	if world == null or not (world is Node3D):
		return
	var surprises := Node3D.new()
	surprises.name = "PathSurprises"
	surprises.set_script(PathSurprisesScript)
	world.add_child(surprises)
	var festival := Festival.get_today()
	if not festival.is_empty():
		var decor := Node3D.new()
		decor.name = "FestivalDecor"
		decor.set_script(FestivalDecorScript)
		decor.set("kind", festival)
		world.add_child(decor)


## The first time a level is played, a card shows its new letters (or, on
## the forms stage, a few letters in their four shapes). The run waits.
func _on_game_started() -> void:
	var stage: int = GameManager.current_listen_stage
	var level: int = GameManager.current_listen_level
	# A stage's story opens before its first level, once.
	if level == 1 and StoryData.should_show(stage, "start"):
		get_tree().paused = true
		var story := Control.new()
		story.set_script(StorySceneScript)
		story.set("pages", StoryData.get_pages(stage, "start"))
		story.connect("finished", _on_start_story_finished.bind(stage))
		add_child(story)
		return
	_show_level_intro()


func _on_start_story_finished(stage: int) -> void:
	StoryData.mark_seen(stage, "start")
	_show_level_intro()


func _show_level_intro() -> void:
	var stage: int = GameManager.current_listen_stage
	var level: int = GameManager.current_listen_level
	if not ListenManager.should_show_intro(stage, level):
		_on_intro_finished()
		return
	get_tree().paused = true
	var card := Control.new()
	card.set_script(LevelIntroScript)
	card.set("intro", ListenManager.get_level_intro(stage, level))
	card.connect("finished", _on_intro_finished)
	add_child(card)


func _on_intro_finished() -> void:
	if GameManager.is_playing():
		get_tree().paused = false
	var festival := Festival.get_today()
	if not festival.is_empty() and not _festival_greeted:
		_festival_greeted = true
		_show_feedback(Festival.get_greeting(festival) + "!", Color("E3A41E"))


func _process(delta: float) -> void:
	if GameManager.is_playing() and not get_tree().paused:
		PlayTime.add(delta)
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var lane_value = player.get("current_lane")
	if lane_value == null:
		return
	var lane: int = int(lane_value)
	if lane != _shown_lane:
		_shown_lane = lane
		_refresh_card_styles()


# =============================================================================
# Building
# =============================================================================

func _create_top_panel() -> void:
	var top := CenterContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 14.0
	top.offset_bottom = 170.0
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(640, 140)
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_DARK_GREEN, 6, 28))
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	top.add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(hbox)

	_speaker_btn = Button.new()
	_speaker_btn.custom_minimum_size = Vector2(104, 104)
	_speaker_btn.focus_mode = Control.FOCUS_NONE
	_speaker_btn.icon = UITheme.icon_audio_on
	_speaker_btn.expand_icon = true
	_speaker_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker_btn.add_theme_stylebox_override("normal", _make_style(COL_BUTTON, COL_DARK_GREEN, 4, 52))
	_speaker_btn.add_theme_stylebox_override("hover", _make_style(COL_BUTTON_HOVER, COL_DARK_GREEN, 4, 52))
	_speaker_btn.add_theme_stylebox_override("pressed", _make_style(COL_DARK_GREEN, COL_DARK_GREEN, 4, 52))
	_speaker_btn.add_theme_stylebox_override("disabled", _make_style(Color(0.6, 0.6, 0.6), COL_DARK_GREEN, 4, 52))
	_speaker_btn.pressed.connect(func():
		ListenManager.replay_current_letter()
		_pulse(_speaker_btn)
	)
	hbox.add_child(_speaker_btn)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 2)
	vbox.custom_minimum_size = Vector2(440, 0)
	hbox.add_child(vbox)

	_name_label = _make_bangla_label("", 48, COL_DARK_GREEN)
	_name_label.visible = false
	vbox.add_child(_name_label)

	_prompt_label = _make_bangla_label("শোনো, তারপর সেই অক্ষরের পথে যাও", 28, COL_DARK_GREEN)
	vbox.add_child(_prompt_label)

	_progress_label = _make_bangla_label("", 24, Color("5F604F"))
	vbox.add_child(_progress_label)


func _create_cards() -> void:
	var bottom := CenterContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -230.0
	bottom.offset_bottom = -24.0
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom)

	_cards_row = HBoxContainer.new()
	_cards_row.add_theme_constant_override("separation", 90)
	_cards_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(_cards_row)

	for lane in GameManager.LANE_COUNT:
		var card := Button.new()
		card.custom_minimum_size = Vector2(210, 190)
		card.focus_mode = Control.FOCUS_NONE
		var style := _make_style(COL_CREAM, LANE_COLORS[lane], 8, 30)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			card.add_theme_stylebox_override(state, style)
		card.pressed.connect(_on_card_pressed.bind(lane))
		_cards_row.add_child(card)
		_cards.append(card)
		_card_styles.append(style)

		var label := Label.new()
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			label.add_theme_font_override("font", UITheme.font_arabic)
		label.add_theme_font_size_override("font_size", 104)
		label.add_theme_color_override("font_color", COL_DARK_GREEN)
		card.add_child(label)
		_card_labels.append(label)


## The "that was ..." card shown after a miss: the right letter big, its name under it.
func _create_hint_panel() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_bottom = -120.0
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_hint_panel = PanelContainer.new()
	_hint_panel.custom_minimum_size = Vector2(420, 300)
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_CORRECT, 10, 36))
	_hint_panel.modulate.a = 0.0
	center.add_child(_hint_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 0)
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.add_child(vbox)

	_hint_letter = Label.new()
	_hint_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		_hint_letter.add_theme_font_override("font", UITheme.font_arabic)
	_hint_letter.add_theme_font_size_override("font_size", 150)
	_hint_letter.add_theme_color_override("font_color", COL_DARK_GREEN)
	vbox.add_child(_hint_letter)

	_hint_name = _make_bangla_label("", 44, COL_DARK_GREEN)
	vbox.add_child(_hint_name)


func _create_feedback_label() -> void:
	_feedback_label = _make_bangla_label("", 64, COL_CORRECT)
	_feedback_label.set_anchors_preset(Control.PRESET_CENTER)
	_feedback_label.offset_left = -500.0
	_feedback_label.offset_right = 500.0
	_feedback_label.offset_top = -170.0
	_feedback_label.offset_bottom = -70.0
	_feedback_label.add_theme_color_override("font_outline_color", Color.WHITE)
	_feedback_label.add_theme_constant_override("outline_size", 14)
	_feedback_label.modulate.a = 0.0
	add_child(_feedback_label)


# =============================================================================
# Signals
# =============================================================================

func _on_question_changed(question: Dictionary) -> void:
	if question.is_empty():
		return
	# A new letter is being called: the magic makes room for listening.
	if _magic and _magic.call("is_playing"):
		_magic.call("stop")
	var called: Dictionary = question.get("correct_letter", {})
	_last_letter_id = str(called.get("id", question.get("correct_id", "")))
	_result_lanes.clear()
	_flower_lanes.clear()
	var letters: Array = question.get("letters", [])
	for lane in _card_labels.size():
		var text := ""
		if lane < letters.size():
			var entry: Dictionary = letters[lane]
			text = str(entry.get("letter", ""))
			if bool(entry.get("flower", false)):
				_flower_lanes[lane] = true
		_card_labels[lane].text = text
		# Letter shapes with a joining stroke are wider than a single letter.
		_card_labels[lane].add_theme_font_size_override("font_size", 104 if text.length() <= 1 else 84)
	_refresh_card_styles()
	_set_cards_visible(true)

	var has_audio: bool = bool(question.get("has_audio", false))
	var correct_entry: Dictionary = question.get("correct_letter", {})
	var form_bn: String = str(correct_entry.get("form_bn", ""))
	_speaker_btn.disabled = not has_audio
	if FamilyPlay.mode == FamilyPlay.GROWNUP_SAYS:
		# The grown-up reads the name and says it aloud.
		var said: Dictionary = question.get("correct_letter", {})
		_name_label.text = "জোরে বলুন: %s" % str(said.get("bangla", ""))
		if not form_bn.is_empty():
			_name_label.text += " (শব্দের %s)" % form_bn
		_name_label.visible = true
		_prompt_label.text = "বড়রা নাম বলবে, তুমি সেই পথে যাও"
		_pulse(_name_label)
		return
	if has_audio:
		_name_label.visible = false
		_prompt_label.text = "শোনো, তারপর সেই অক্ষরের পথে যাও"
		if not form_bn.is_empty():
			_prompt_label.text = "শোনো, অক্ষরটা শব্দের %s কেমন দেখায়? সেই পথে যাও" % form_bn
	else:
		# No recording yet for this letter: show its Bangla name instead.
		var correct_letter: Dictionary = question.get("correct_letter", {})
		_name_label.text = str(correct_letter.get("bangla", ""))
		_name_label.visible = true
		_prompt_label.text = "এই অক্ষরের পথে যাও"
	if FamilyPlay.mode == FamilyPlay.TURNS:
		# Only the child's own turns go into the learning report.
		ListenManager.record_letter_stats = not FamilyPlay.partner_turn
		_prompt_label.text = "এবার পালা: %s · %s" % [
			FamilyPlay.get_turn_name(HeroProfile.get_call_name()), _prompt_label.text]
	_pulse(_speaker_btn if has_audio else _name_label)


func _on_answer_result(correct: bool, chosen_lane: int, correct_lane: int) -> void:
	_result_lanes.clear()
	_result_lanes[correct_lane] = COL_CORRECT
	if not correct:
		_result_lanes[chosen_lane] = COL_WRONG
	_refresh_card_styles()
	if correct:
		_magic_streak += 1
		if _magic_streak >= MAGIC_STREAK and _magic_count < MAGIC_PER_LEVEL and not _last_letter_id.is_empty():
			_magic_streak = 0
			_magic_count += 1
			_magic.call("play", _last_letter_id)
	else:
		_magic_streak = 0
	if correct:
		_celebrate_card(correct_lane)
		var praise := HeroProfile.get_praise()
		if FamilyPlay.mode == FamilyPlay.TURNS:
			praise = "সাবাশ, %s!" % FamilyPlay.get_turn_name(HeroProfile.get_call_name())
		_show_feedback(praise, COL_CORRECT)
	FamilyPlay.next_turn()
	_set_cards_visible(false, false, 1.4 if not correct else 0.9)


## After a miss: show the right letter big with "এটা ছিল <name>" (that was ...).
## No red, no shaking; the letter also plays again (ListenManager).
func _on_wrong_answer_letter(letter: Dictionary) -> void:
	if letter.is_empty() or _hint_panel == null:
		return
	_hint_letter.text = str(letter.get("letter", ""))
	_hint_name.text = "এটা ছিল %s" % str(letter.get("bangla", ""))
	var form_bn: String = str(letter.get("form_bn", ""))
	if not form_bn.is_empty() and str(letter.get("form", "")) != ListenManager.FORM_ISOLATED:
		_hint_name.text = "এটা ছিল %s, শব্দের %s" % [str(letter.get("bangla", "")), form_bn]
	_hint_panel.pivot_offset = _hint_panel.size * 0.5
	if _hint_tween and _hint_tween.is_valid():
		_hint_tween.kill()
	_hint_panel.modulate.a = 1.0
	_hint_panel.scale = Vector2(0.7, 0.7)
	_hint_tween = create_tween()
	_hint_tween.tween_property(_hint_panel, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_hint_tween.tween_interval(1.6)
	_hint_tween.tween_property(_hint_panel, "modulate:a", 0.0, 0.4)


func _on_progress_changed(correct_count: int, target: int) -> void:
	var right_word := "দুজনে মিলে ঠিক" if FamilyPlay.mode == FamilyPlay.TURNS else "ঠিক"
	_progress_label.text = "স্টেজ %s · লেভেল %s  |  %s %s/%s" % [
		_bn(GameManager.current_listen_stage), _bn(GameManager.current_listen_level),
		right_word, _bn(correct_count), _bn(target)
	]


func _on_card_pressed(lane: int) -> void:
	ListenManager.request_lane(lane)


## Level end: after a stage's last level comes the bridge game and (once)
## the stage's closing story; then, when today's play time is over, the
## doel's goodbye; otherwise the usual level panel.
func _on_level_completed(level: int, stars: int, is_stage_complete: bool) -> void:
	_set_cards_visible(false, true)
	if _magic:
		_magic.call("stop")
	var stage: int = GameManager.current_listen_stage
	var after := _after_level_extras.bind(level, stars, is_stage_complete)
	if is_stage_complete:
		# The first time a stage is finished, its হাতেখড়ি সনদ comes after
		# the closing story (later it waits in map > পরিবার).
		var first_time := not Certificates.is_remembered(stage)
		Certificates.remember_stage(stage)
		if first_time:
			after = _show_certificate.bind(stage, after)
		var bridge := Control.new()
		bridge.set_script(BridgeFinaleScript)
		bridge.set("stage", stage)
		bridge.connect("finished", _show_end_story.bind(stage, after))
		add_child(bridge)
		return
	after.call()


func _show_end_story(stage: int, after: Callable) -> void:
	if not StoryData.should_show(stage, "end"):
		after.call()
		return
	var story := Control.new()
	story.set_script(StorySceneScript)
	story.set("pages", StoryData.get_pages(stage, "end"))
	story.set("last_button_text", "ঠিক আছে")
	story.connect("finished", func():
		StoryData.mark_seen(stage, "end")
		after.call())
	add_child(story)


func _show_certificate(stage: int, after: Callable) -> void:
	var card := Control.new()
	card.set_script(CertificateCardScript)
	card.set("stage", stage)
	card.connect("closed", after)
	add_child(card)


func _after_level_extras(level: int, stars: int, is_stage_complete: bool) -> void:
	if PlayTime.is_time_up():
		var card := Control.new()
		card.set_script(GoodbyeCardScript)
		card.connect("closed", func(more_time: bool):
			if more_time:
				_show_level_panel(level, stars, is_stage_complete)
			else:
				_go_to_menu_for_today())
		add_child(card)
		return
	_show_level_panel(level, stars, is_stage_complete)


## After the goodbye: back to the main menu (not the map).
func _go_to_menu_for_today() -> void:
	ListenManager.stop_jingle()
	GameManager.open_stage_map_on_menu = false
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")


# =============================================================================
# Cards and feedback
# =============================================================================

func _refresh_card_styles() -> void:
	for lane in _cards.size():
		var style := _card_styles[lane]
		_cards[lane].modulate.a = 0.35 if _flower_lanes.has(lane) else 1.0
		if _result_lanes.has(lane):
			var result_color: Color = _result_lanes[lane]
			style.bg_color = result_color.lightened(0.6)
			style.border_color = result_color
			_set_border(style, 12)
		elif lane == _shown_lane:
			style.bg_color = COL_HIGHLIGHT
			style.border_color = LANE_COLORS[lane]
			_set_border(style, 14)
		else:
			style.bg_color = COL_CREAM
			style.border_color = LANE_COLORS[lane]
			_set_border(style, 8)
		_cards[lane].pivot_offset = _cards[lane].custom_minimum_size * 0.5
		_cards[lane].scale = Vector2(1.08, 1.08) if (lane == _shown_lane and _result_lanes.is_empty()) else Vector2.ONE


func _set_cards_visible(should_show: bool, instant: bool = false, delay: float = 0.0) -> void:
	if _cards_tween and _cards_tween.is_valid():
		_cards_tween.kill()
	for lane in _cards.size():
		_cards[lane].disabled = not should_show or _flower_lanes.has(lane)
	if instant:
		_cards_row.modulate.a = 1.0 if should_show else 0.0
		return
	_cards_tween = create_tween()
	if delay > 0.0:
		_cards_tween.tween_interval(delay)
	_cards_tween.tween_property(_cards_row, "modulate:a", 1.0 if should_show else 0.0, 0.25)


func _show_feedback(text: String, color: Color) -> void:
	_feedback_label.text = text
	_feedback_label.add_theme_color_override("font_color", color)
	_feedback_label.pivot_offset = Vector2(500.0, 50.0)
	if _feedback_tween and _feedback_tween.is_valid():
		_feedback_tween.kill()
	_feedback_label.modulate.a = 1.0
	_feedback_label.scale = Vector2(0.6, 0.6)
	_feedback_tween = create_tween()
	_feedback_tween.tween_property(_feedback_label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_feedback_tween.tween_interval(0.7)
	_feedback_tween.tween_property(_feedback_label, "modulate:a", 0.0, 0.35)


## A right answer: gold stars fly out of the right card, it bounces once,
## and a light chime plays just after the coin sound.
func _celebrate_card(lane: int) -> void:
	if lane < 0 or lane >= _cards.size():
		return
	var card := _cards[lane]
	_pulse(card)
	var burst := StarBurstScript.new()
	add_child(burst)
	burst.burst(card.get_global_rect().get_center() - get_global_rect().position)
	get_tree().create_timer(0.12).timeout.connect(func():
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	)


func _pulse(control: Control) -> void:
	if control == null:
		return
	control.pivot_offset = control.size * 0.5
	var tween := create_tween()
	tween.tween_property(control, "scale", Vector2(1.12, 1.12), 0.12)
	tween.tween_property(control, "scale", Vector2.ONE, 0.16)


# =============================================================================
# Level complete panel
# =============================================================================

func _show_level_panel(level: int, stars: int, is_stage_complete: bool) -> void:
	_overlay = Control.new()
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.05, 0.12, 0.06, 0.55)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(760, 440)
	panel.add_theme_stylebox_override("panel", _make_style(COL_CREAM, COL_DARK_GREEN, 8, 36))
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 22)
	panel.add_child(vbox)

	var stage: int = GameManager.current_listen_stage
	var is_last_stage: bool = stage >= ListenManager.get_stage_count()
	var title_text := "লেভেল %s শেষ!" % _bn(level)
	if is_stage_complete:
		title_text = "অভিনন্দন! সব স্টেজ শেষ!" if is_last_stage else "অভিনন্দন! স্টেজ %s শেষ!" % _bn(stage)
	vbox.add_child(_make_bangla_label(title_text, 52, COL_DARK_GREEN))

	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 18)
	vbox.add_child(stars_row)
	for i in 3:
		var star := TextureRect.new()
		star.texture = UITheme.icon_star
		star.custom_minimum_size = Vector2(84, 84)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.modulate = Color.WHITE if i < stars else Color(0.35, 0.35, 0.35, 0.6)
		stars_row.add_child(star)

	var new_pictures := LetterPictures.get_new_unlocked()
	if not new_pictures.is_empty():
		var glyphs: PackedStringArray = []
		for letter_id in new_pictures:
			glyphs.append(str(ListenManager.get_letter(letter_id).get("letter", "")))
		var album_row := HBoxContainer.new()
		album_row.alignment = BoxContainer.ALIGNMENT_CENTER
		album_row.add_theme_constant_override("separation", 14)
		album_row.add_child(_make_bangla_label("ছবি-অ্যালবামে নতুন ছবি এসেছে:", 26, Color("2F5D8A")))
		var album_letters := Label.new()
		album_letters.text = "  ".join(glyphs)
		album_letters.text_direction = Control.TEXT_DIRECTION_RTL
		if UITheme.font_arabic:
			album_letters.add_theme_font_override("font", UITheme.font_arabic)
		album_letters.add_theme_font_size_override("font_size", 40)
		album_letters.add_theme_color_override("font_color", Color("2F5D8A"))
		album_row.add_child(album_letters)
		vbox.add_child(album_row)

	# A first-time finished level brings something for the doel's nest.
	if DoelNest.get_pending_count() > 0:
		var nest_text := "দোয়েলের বাসার জন্য নতুন জিনিস: %s! ম্যাপে বাসায় বসাও" % \
				DoelNest.item_name(DoelNest.get_next_kind())
		vbox.add_child(_make_bangla_label(nest_text, 26, Color("8A5A2B")))

	if is_stage_complete:
		# A natural place to stop for today; no pressure to keep going.
		vbox.add_child(_make_bangla_label("আজকের মতো দারুণ খেলেছ!", 30, Color("5F604F")))
		vbox.add_child(_make_copybook_card(stage))
	else:
		var coins_text := "কয়েন পেয়েছ: %s" % _bn(GameManager.coins)
		vbox.add_child(_make_bangla_label(coins_text, 28, Color("5F604F")))
		if level == 3:
			# A small thing to find at home ("ঘরে খুঁজে দেখো").
			var hunt := HomeHunt.pick()
			var hunt_label := _make_bangla_label("ঘরে খুঁজে দেখো: %s" % str(hunt.get("text", "")), 24, Color("2F5D8A"))
			hunt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			hunt_label.custom_minimum_size = Vector2(680, 0)
			vbox.add_child(hunt_label)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	vbox.add_child(buttons)

	if not is_stage_complete:
		buttons.add_child(_make_panel_button("পরের লেভেল", func(): _start_level(stage, level + 1)))
	elif not is_last_stage:
		buttons.add_child(_make_panel_button("পরের স্টেজ", func(): _start_level(stage + 1, 1)))
	buttons.add_child(_make_panel_button("আবার খেলি", func(): _start_level(stage, level)))
	buttons.add_child(_make_panel_button("ম্যাপ", _go_to_map))

	panel.pivot_offset = panel.custom_minimum_size * 0.5
	panel.scale = Vector2(0.7, 0.7)
	var tween := create_tween()
	tween.tween_property(panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## "খাতায় লেখো": at the end of a stage, the stage's letters on a lined
## card, so the child writes them in a notebook and shows a grown-up.
func _make_copybook_card(stage: int) -> Control:
	var card := PanelContainer.new()
	var style := _make_style(Color("FFFDF5"), Color("7DA7D9"), 3, 18)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 10
	style.content_margin_bottom = 12
	card.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	card.add_child(box)
	box.add_child(_make_bangla_label("খাতায় লেখো: এই অক্ষরগুলো লিখে বড়দের দেখাও", 26, Color("2F5D8A")))

	var glyphs: PackedStringArray = []
	if ListenManager.is_forms_stage(stage):
		# Forms stage: a few letters in their start, middle and end shapes.
		for letter_id in COPYBOOK_FORM_LETTERS:
			var forms: Dictionary = ListenManager.get_letter_forms(letter_id)
			glyphs.append("%s %s %s" % [forms.get("initial", ""), forms.get("medial", ""), forms.get("final", "")])
	else:
		for letter in ListenManager.get_stage_letters(stage):
			var text := str(letter.get("letter", ""))
			if not glyphs.has(text):
				glyphs.append(text)
	var letters := Label.new()
	letters.text = "   ".join(glyphs)
	letters.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	letters.text_direction = Control.TEXT_DIRECTION_RTL
	letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		letters.add_theme_font_override("font", UITheme.font_arabic)
	letters.add_theme_font_size_override("font_size", 50 if glyphs.size() <= 7 else 34)
	letters.add_theme_color_override("font_color", COL_DARK_GREEN)
	box.add_child(letters)
	return card


func _start_level(stage: int, level: int) -> void:
	ListenManager.stop_jingle()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	GameManager.current_listen_stage = clampi(stage, 1, ListenManager.get_stage_count())
	GameManager.current_listen_level = clampi(level, 1, ListenManager.get_level_count())
	get_tree().paused = false
	SceneManager.change_scene("res://scenes/game.tscn")


## Back to the main menu, which opens the stage map right away.
func _go_to_map() -> void:
	ListenManager.stop_jingle()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	GameManager.open_stage_map_on_menu = true
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")


# =============================================================================
# Helpers
# =============================================================================

func _make_bangla_label(text: String, size: int, color: Color) -> Label:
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


func _make_panel_button(text: String, on_pressed: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(210, 84)
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", 30)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.add_theme_stylebox_override("normal", _make_style(COL_BUTTON, COL_DARK_GREEN, 4, 24))
	button.add_theme_stylebox_override("hover", _make_style(COL_BUTTON_HOVER, COL_DARK_GREEN, 4, 24))
	button.add_theme_stylebox_override("pressed", _make_style(COL_DARK_GREEN, COL_DARK_GREEN, 4, 24))
	button.pressed.connect(func():
		for sibling in button.get_parent().get_children():
			if sibling is Button:
				(sibling as Button).disabled = true
		on_pressed.call()
	)
	return button


func _make_style(bg: Color, border: Color, border_width: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	_set_border(style, border_width)
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style


func _set_border(style: StyleBoxFlat, width: int) -> void:
	style.border_width_left = width
	style.border_width_top = width
	style.border_width_right = width
	style.border_width_bottom = width


func _bn(value: int) -> String:
	var digits := str(value)
	var result := ""
	for ch in digits:
		var idx := "0123456789".find(ch)
		result += BN_DIGITS[idx] if idx >= 0 else ch
	return result
