extends Control
## ListenHUD — HUD for the "Listen & Pick" letter stage.
## - Top: speaker button (plays the letter again), short prompt, level progress
## - Bottom: three big letter cards matching the three lanes (tap = go there)
## - After a miss: a big card with the right letter, "এটা ছিল ..." (that was ...)
## - Level-complete panel: big stars, small reward chips (fireflies, new
##   album pictures, the nest), one big "▶ পরের লেভেল" and small "আবার খেলি"
##   and "⌂ বাড়ি"
## - "অক্ষর-জাদু": three right in a row turns the last letter into its
##   album picture for a moment (scripts/ui/letter_magic.gd)
## - The fun on the path: a firefly jar (top left) that counts the bugs
##   caught, "সুপার দৌড়!" / "জোনাকির ঝাঁক!" / "লাফ দাও!" banners
##   (scripts/world/run_juice.gd), a round "লাফ" button on মাঝারি and কঠিন,
##   and the run's weather (scripts/world/weather.gd)
## - Story pages at a stage's start and end, the "সাঁকো বানাও" bridge game
##   after a stage's last level, the calm goodbye after today's play time,
##   and the small roadside surprises (scripts/world/path_surprises.gd)

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_HIGHLIGHT := Color("FFF1BF")
const COL_CORRECT := Color("3CC25B")
const COL_WRONG := Color("E5534B")
const COL_QUIET := Color("B9B2A4")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const LANE_COLORS: Array[Color] = [Color("2F80ED"), Color("F2994A"), Color("9B51E0")]
const CARD_SIZE := Vector2(232, 212)
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const LevelIntroScript = preload("res://scripts/ui/level_intro.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const BridgeFinaleScript = preload("res://scripts/ui/bridge_finale.gd")
const GoodbyeCardScript = preload("res://scripts/ui/goodbye_card.gd")
const PathSurprisesScript = preload("res://scripts/world/path_surprises.gd")
const MissionTrackerScript = preload("res://scripts/learning/mission_tracker.gd")
const MissionSessionScript = preload("res://scripts/learning/mission_session.gd")
const VoiceLinesScript = preload("res://scripts/learning/voice_lines.gd")
const SURPRISE_LINES := {"rainbow": "surprise_rainbow", "butterflies": "surprise_butterflies",
	"flowers": "surprise_flowers", "fireflies": "surprise_fireflies", "kite": "surprise_kites"}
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
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const SunRaysScript = preload("res://scripts/ui/kit/sun_rays.gd")
const FireflyPickups = preload("res://scripts/world/firefly_pickups.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const WeatherChoice = preload("res://scripts/settings/weather_choice.gd")
const WeatherScript = preload("res://scripts/world/weather.gd")
const RunJuiceScript = preload("res://scripts/world/run_juice.gd")
const BugArt = preload("res://scripts/ui/bug_art.gd")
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
var _progress_pips: HBoxContainer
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
var _jar: PanelContainer
var _jar_count: Label
var _jar_icon: Control
var _banner: Label
var _banner_tween: Tween
var _jump_btn: Button
var _juice: Node
## First letter run: a golden arrow shows the right card if the child has
## not moved there after a moment (see ListenManager.is_tutorial()).
const TUTORIAL_HINT_DELAY: float = 1.6
var _tutorial_lane: int = -1
var _tutorial_wait: float = 0.0
var _tutorial_arrow: Label
var _tutorial_tween: Tween


## The little glowing bug drawn on the firefly jar.
class JarIcon extends Control:
	const BugArtScript = preload("res://scripts/ui/bug_art.gd")
	var t: float = 0.0
	var golden: bool = false

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		BugArtScript.firefly(self, size * 0.5, minf(size.x, size.y) * 0.9, t, 0.0, 0.0, golden)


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
	_create_fun_layer()
	_magic = Control.new()
	_magic.set_script(LetterMagicScript)
	add_child(_magic)

	ListenManager.question_changed.connect(_on_question_changed)
	ListenManager.answer_result.connect(_on_answer_result)
	ListenManager.wrong_answer_letter.connect(_on_wrong_answer_letter)
	ListenManager.progress_changed.connect(_on_progress_changed)
	ListenManager.level_completed.connect(_on_level_completed)
	ListenManager.firefly_caught.connect(_on_firefly_caught)
	GameManager.game_paused.connect(func(): _cards_row.visible = false)
	GameManager.game_resumed.connect(func(): _cards_row.visible = true)
	GameManager.game_started.connect(_on_game_started)

	_on_progress_changed(0, ListenManager.get_correct_needed_for(GameManager.current_listen_level))
	_set_cards_visible(false, true)
	_add_path_surprises.call_deferred()
	_add_start_cover()


## A soft cover over the first moments of a level, so the child never sees
## the path, trees and houses popping in while they are first built; it
## fades away once a few frames have drawn.
func _add_start_cover() -> void:
	var cover := ColorRect.new()
	cover.name = "StartCover"
	cover.color = Color("EAF2E4")
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	for i in 6:
		await get_tree().process_frame
	if not is_instance_valid(cover):
		return
	var fade := cover.create_tween()
	fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	fade.tween_interval(0.15)
	fade.tween_property(cover, "modulate:a", 0.0, 0.45)
	fade.tween_callback(cover.queue_free)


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
	if ListenManager.is_mission_run():
		surprises.connect("surprise_started", _on_surprise)
	var weather := Node3D.new()
	weather.name = "Weather"
	weather.set_script(WeatherScript)
	world.add_child(weather)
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
	_update_jar(false)
	_tell_weather_soon()
	# A Learning World mission: its own introduction came before the run,
	# so no stage story or level card here; the mission's goal shows top right.
	if ListenManager.is_mission_run():
		_add_mission_tracker()
		_on_intro_finished()
		return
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
	_update_tutorial_hint(delta, lane)


## Shows (or hides) the golden "this way" arrow over the right card.
func _update_tutorial_hint(delta: float, lane: int) -> void:
	if _tutorial_lane < 0:
		return
	if lane == _tutorial_lane:
		_hide_tutorial_hint()
		_tutorial_lane = -1
		return
	if _tutorial_arrow != null and _tutorial_arrow.visible:
		return
	_tutorial_wait += delta
	if _tutorial_wait < TUTORIAL_HINT_DELAY or _tutorial_lane >= _cards.size():
		return
	if _tutorial_arrow == null:
		_tutorial_arrow = Label.new()
		_tutorial_arrow.text = "▼"
		_tutorial_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_tutorial_arrow.add_theme_font_size_override("font_size", 40)
		_tutorial_arrow.add_theme_color_override("font_color", Color("FFD54A"))
		_tutorial_arrow.add_theme_color_override("font_outline_color", Color("6B3E12"))
		_tutorial_arrow.add_theme_constant_override("outline_size", 12)
		_tutorial_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tutorial_arrow.size = Vector2(200, 110)
		add_child(_tutorial_arrow)
		# A hand (no words to read) points down at the card to go for.
		var hand := DownHand.new()
		hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hand.position = Vector2(100, 40)
		_tutorial_arrow.add_child(hand)
		VoiceLinesScript.play("tut_run_hand")
	var card := _cards[_tutorial_lane]
	var rect := card.get_global_rect()
	var base := Vector2(rect.get_center().x - 100.0, rect.position.y - 132.0) - get_global_rect().position
	_tutorial_arrow.position = base
	_tutorial_arrow.visible = true
	if _tutorial_tween and _tutorial_tween.is_valid():
		_tutorial_tween.kill()
	_tutorial_tween = create_tween().set_loops()
	_tutorial_tween.tween_property(_tutorial_arrow, "position:y", base.y + 12.0, 0.35).set_trans(Tween.TRANS_SINE)
	_tutorial_tween.tween_property(_tutorial_arrow, "position:y", base.y, 0.35).set_trans(Tween.TRANS_SINE)
	_pulse(card)


func _hide_tutorial_hint() -> void:
	if _tutorial_tween and _tutorial_tween.is_valid():
		_tutorial_tween.kill()
	if _tutorial_arrow:
		_tutorial_arrow.visible = false


# =============================================================================
# Building
# =============================================================================

func _create_top_panel() -> void:
	var top := CenterContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_top = 12.0
	top.offset_bottom = 172.0
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)

	# A cream pill with a big round blue "listen again" button on its left.
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620, 128)
	var panel_style := _make_style(Color(1.0, 0.98, 0.91, 0.96), Color("C99A5B"), 5, 64)
	panel_style.border_width_bottom = 10
	panel_style.shadow_color = Color(0, 0, 0, 0.22)
	panel_style.shadow_size = 10
	panel_style.shadow_offset = Vector2(0, 5)
	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 30
	panel.add_theme_stylebox_override("panel", panel_style)
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	top.add_child(panel)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(hbox)

	_speaker_btn = Button.new()
	_speaker_btn.custom_minimum_size = Vector2(108, 108)
	_speaker_btn.focus_mode = Control.FOCUS_NONE
	_speaker_btn.icon = UITheme.icon_audio_on
	_speaker_btn.expand_icon = true
	_speaker_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speaker_btn.add_theme_constant_override("icon_max_width", 58)
	KidUI.apply_candy_style(_speaker_btn, KidUI.COL_SKY, 54)
	_speaker_btn.add_theme_stylebox_override("disabled", KidUI.make_candy_style(Color(0.62, 0.64, 0.66), 54, false))
	KidUI.add_shine(_speaker_btn, 54)
	_speaker_btn.pressed.connect(func():
		ListenManager.replay_current_letter()
		_pulse(_speaker_btn)
	)
	hbox.add_child(_speaker_btn)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	vbox.custom_minimum_size = Vector2(430, 0)
	hbox.add_child(vbox)

	_name_label = _make_bangla_label("", 46, KidUI.COL_INK)
	_name_label.visible = false
	vbox.add_child(_name_label)

	_prompt_label = _make_bangla_label("শোনো, তারপর সেই অক্ষরের পথে যাও", 27, KidUI.COL_INK)
	vbox.add_child(_prompt_label)

	# Progress as a row of little dots that fill green, so a child who
	# can't read numbers yet still sees how far the level has come.
	var progress_row := HBoxContainer.new()
	progress_row.alignment = BoxContainer.ALIGNMENT_CENTER
	progress_row.add_theme_constant_override("separation", 14)
	progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(progress_row)
	_progress_label = _make_bangla_label("", 22, Color("7A6A52"))
	progress_row.add_child(_progress_label)
	_progress_pips = HBoxContainer.new()
	_progress_pips.add_theme_constant_override("separation", 6)
	_progress_pips.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_row.add_child(_progress_pips)


func _create_cards() -> void:
	var bottom := CenterContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_top = -250.0
	bottom.offset_bottom = -22.0
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bottom)

	_cards_row = HBoxContainer.new()
	_cards_row.add_theme_constant_override("separation", 80)
	_cards_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(_cards_row)

	for lane in GameManager.LANE_COUNT:
		var card := Button.new()
		card.custom_minimum_size = CARD_SIZE
		card.focus_mode = Control.FOCUS_NONE
		var style := _make_style(COL_CREAM, LANE_COLORS[lane], 8, 34)
		style.shadow_color = Color(0, 0, 0, 0.25)
		style.shadow_size = 8
		style.shadow_offset = Vector2(0, 5)
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			card.add_theme_stylebox_override(state, style)
		card.pressed.connect(_on_card_pressed.bind(lane))
		_cards_row.add_child(card)
		_cards.append(card)
		_card_styles.append(style)

		var label := Label.new()
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		label.offset_bottom = -8.0
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			label.add_theme_font_override("font", UITheme.font_arabic)
		label.add_theme_font_size_override("font_size", 116)
		label.add_theme_color_override("font_color", KidUI.COL_INK)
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
		_card_labels[lane].add_theme_font_size_override("font_size", 116 if text.length() <= 1 else 92)
	_refresh_card_styles()
	_set_cards_visible(true)
	_hide_tutorial_hint()
	_tutorial_lane = int(question.get("correct_lane", -1)) if ListenManager.is_tutorial() else -1
	_tutorial_wait = 0.0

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
	_tutorial_lane = -1
	_hide_tutorial_hint()
	_result_lanes.clear()
	_result_lanes[correct_lane] = COL_CORRECT
	if not correct:
		# No red: the chosen card only goes quiet, the right one glows.
		_result_lanes[chosen_lane] = COL_QUIET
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
	_hide_message(_banner, _banner_tween)
	_hide_message(_feedback_label, _feedback_tween)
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
	_progress_label.text = "লেভেল %s  ·  %s %s/%s" % [
		_bn(GameManager.current_listen_level), right_word, _bn(correct_count), _bn(target)
	]
	_progress_label.tooltip_text = "স্টেজ %s" % _bn(GameManager.current_listen_stage)
	if _progress_pips == null:
		return
	while _progress_pips.get_child_count() < target:
		var pip := Panel.new()
		pip.custom_minimum_size = Vector2(22, 22)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_progress_pips.add_child(pip)
	while _progress_pips.get_child_count() > target:
		var extra := _progress_pips.get_child(_progress_pips.get_child_count() - 1)
		_progress_pips.remove_child(extra)
		extra.queue_free()
	for i in _progress_pips.get_child_count():
		var pip := _progress_pips.get_child(i) as Panel
		var done := i < correct_count
		var pip_style := _make_style(COL_CORRECT if done else Color("EADFC8"), COL_CORRECT.darkened(0.3) if done else Color("C9B894"), 3, 11)
		pip.add_theme_stylebox_override("panel", pip_style)
		if done and i == correct_count - 1:
			pip.pivot_offset = Vector2(11, 11)
			pip.scale = Vector2(1.6, 1.6)
			pip.create_tween().tween_property(pip, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_card_pressed(lane: int) -> void:
	ListenManager.request_lane(lane)


## Level end: after a stage's last level comes the bridge game and (once)
## the stage's closing story; then, when today's play time is over, the
## doel's goodbye; otherwise the usual level panel.
func _on_level_completed(level: int, stars: int, is_stage_complete: bool) -> void:
	_set_cards_visible(false, true)
	if _magic:
		_magic.call("stop")
	if ListenManager.is_mission_run():
		_show_mission_run_end(stars)
		return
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
			style.border_width_bottom = 20
		elif lane == _shown_lane:
			style.bg_color = COL_HIGHLIGHT
			style.border_color = LANE_COLORS[lane]
			_set_border(style, 14)
			style.border_width_bottom = 22
		else:
			style.bg_color = COL_CREAM
			style.border_color = LANE_COLORS[lane]
			_set_border(style, 8)
			style.border_width_bottom = 18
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


## Only one message on the screen at a time: a letter message (praise, or
## "এটা ছিল ...") clears any path banner, and a path banner waits until the
## letter message has gone.
func _hide_message(label: Control, tween: Tween) -> void:
	if tween and tween.is_valid():
		tween.kill()
	if label:
		label.modulate.a = 0.0


func _learning_message_showing() -> bool:
	return (_feedback_label != null and _feedback_label.modulate.a > 0.05) \
		or (_hint_panel != null and _hint_panel.modulate.a > 0.05)


func _show_feedback(text: String, color: Color) -> void:
	_hide_message(_banner, _banner_tween)
	_hide_message(_hint_panel, _hint_tween)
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
# Fun on the path: firefly jar, banners, the jump button
# =============================================================================

func _create_fun_layer() -> void:
	# The firefly jar: top left, counts the bugs caught this run.
	_jar = PanelContainer.new()
	_jar.position = Vector2(24, 176)
	_jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jar.add_theme_stylebox_override("panel", _make_style(Color(0.12, 0.2, 0.14, 0.72), Color("E3A41E"), 4, 26))
	add_child(_jar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jar.add_child(row)
	_jar_icon = JarIcon.new()
	_jar_icon.custom_minimum_size = Vector2(64, 64)
	_jar_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_jar_icon)
	_jar_count = _make_bangla_label("০", 40, Color("FFE9A8"))
	_jar_count.custom_minimum_size = Vector2(56, 0)
	row.add_child(_jar_count)

	# Banners ("সুপার দৌড়!", "জোনাকির ঝাঁক!", "লাফ দাও!", the weather).
	_banner = _make_bangla_label("", 58, Color("FFF4C2"))
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.offset_left = -520.0
	_banner.offset_right = 520.0
	_banner.offset_top = 182.0
	_banner.offset_bottom = 262.0
	_banner.add_theme_color_override("font_outline_color", Color("5A3A12"))
	_banner.add_theme_constant_override("outline_size", 14)
	_banner.modulate.a = 0.0
	add_child(_banner)

	# A big round "লাফ" button on মাঝারি / কঠিন, where bumps lie on the path.
	# The boat can't jump: it gets a "বৈঠা" (paddle push) button instead,
	# on every level, just for the fun of paddling harder.
	var in_boat: bool = AdventureMode.is_boat()
	if PlayDifficulty.has_bumps() or in_boat:
		_jump_btn = Button.new()
		_jump_btn.text = "≋\nবৈঠা" if in_boat else "▲\nলাফ"
		_jump_btn.focus_mode = Control.FOCUS_NONE
		_jump_btn.custom_minimum_size = Vector2(170, 170)
		_jump_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_jump_btn.offset_left = -206.0
		_jump_btn.offset_top = -420.0
		_jump_btn.offset_right = -36.0
		_jump_btn.offset_bottom = -250.0
		if UITheme.font_bangla:
			_jump_btn.add_theme_font_override("font", UITheme.font_bangla)
		_jump_btn.add_theme_font_size_override("font_size", 40)
		_jump_btn.add_theme_color_override("font_color", Color.WHITE)
		_jump_btn.add_theme_color_override("font_pressed_color", Color.WHITE)
		_jump_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		var jump_col: Color = Color("2E8FB8") if in_boat else PlayDifficulty.get_color()
		_jump_btn.add_theme_stylebox_override("normal", _make_style(jump_col, Color.WHITE, 6, 85))
		_jump_btn.add_theme_stylebox_override("hover", _make_style(jump_col.lightened(0.12), Color.WHITE, 6, 85))
		_jump_btn.add_theme_stylebox_override("pressed", _make_style(jump_col.darkened(0.2), Color.WHITE, 6, 85))
		# button_down, not pressed: the jump should come the moment a finger lands.
		_jump_btn.button_down.connect(func():
			var player := get_tree().get_first_node_in_group("player")
			if in_boat:
				var rig: Node = player.get("vehicle_rig") if player else null
				if rig and rig.has_method("paddle_boost"):
					rig.call("paddle_boost")
			elif player and player.has_method("listen_jump"):
				player.call("listen_jump")
			_pulse(_jump_btn)
		)
		add_child(_jump_btn)

	_juice = Node.new()
	_juice.name = "RunJuice"
	_juice.set_script(RunJuiceScript)
	add_child(_juice)
	_juice.connect("super_run_started", func(_seconds: float):
		_show_banner("সুপার দৌড়! ✦ জোনাকি নিজে আসছে", Color("FFD54A")))
	_juice.connect("swarm_ahead", func():
		_show_banner("জোনাকির ঝাঁক! সব ধরো!", Color("C8F56A")))
	_juice.connect("bump_cleared", func(_count: int):
		_show_banner("দারুণ লাফ!", Color("FFE27A")))
	_juice.connect("bump_ahead", func():
		if AdventureMode.is_boat():
			_show_banner("সামনে ভাসছে কিছু: পাশ দিয়ে যাও! ◀ ▶", Color("A8E4FF"))
			return
		_show_banner("সামনে বাধা: লাফ দাও! ▲", Color("FFB46A"))
		if _jump_btn:
			_pulse(_jump_btn))


func _on_firefly_caught(_kind: String) -> void:
	_update_jar(true)


func _update_jar(bounce: bool) -> void:
	if _jar_count == null:
		return
	_jar_count.text = _bn(FireflyPickups.caught_this_run)
	if _jar_icon:
		_jar_icon.set("golden", FireflyPickups.golden_this_run > 0)
	if bounce:
		_pulse(_jar)


## Say what the sky is doing, a moment after the run gets going.
func _tell_weather_soon() -> void:
	# This timer stops while the level's intro card holds the game paused.
	get_tree().create_timer(2.2, false).timeout.connect(func():
		match ListenManager.run_weather:
			WeatherChoice.RAIN:
				_show_banner("টাপুর টুপুর বৃষ্টি!", Color("BFE3FF"))
			WeatherChoice.STORM:
				_show_banner("ঝড় উঠেছে! শক্ত করে ধরো!" if AdventureMode.is_vehicle() else "ঝড় উঠেছে! শক্ত করে দৌড়াও!", Color("D9D2FF"))
	)


func _show_banner(text: String, color: Color, tries: int = 0) -> void:
	if _banner == null:
		return
	if _learning_message_showing():
		if tries < 3 and is_inside_tree():
			get_tree().create_timer(0.9).timeout.connect(_show_banner.bind(text, color, tries + 1))
		return
	_banner.text = text
	_banner.add_theme_color_override("font_color", color)
	_banner.pivot_offset = Vector2(520.0, 40.0)
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(0.5, 0.5)
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_interval(1.6)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.4)


# =============================================================================
# Learning World mission run
# =============================================================================

func _add_mission_tracker() -> void:
	if has_node("MissionTracker"):
		return
	var tracker := Control.new()
	tracker.name = "MissionTracker"
	tracker.set_script(MissionTrackerScript)
	tracker.set("kind", str(ListenManager.mission_run.get("kind", "bridge")))
	tracker.set("target", ListenManager.get_correct_needed())
	add_child(tracker)
	# Pinned to the top right corner, under the score.
	tracker.anchor_left = 1.0
	tracker.anchor_right = 1.0
	tracker.offset_left = -350.0
	tracker.offset_right = -20.0
	tracker.offset_top = 92.0
	tracker.offset_bottom = 242.0


func _on_surprise(kind: String) -> void:
	var line := str(SURPRISE_LINES.get(kind, ""))
	if line.is_empty():
		return
	_show_banner(VoiceLinesScript.text(line), Color("FFF3C4"))
	VoiceLinesScript.play(line)


## The mission's run is done: a short happy card, then back to the mission.
func _show_mission_run_end(stars: int) -> void:
	var panel := PanelContainer.new()
	panel.name = "MissionRunEnd"
	panel.add_theme_stylebox_override("panel", _make_style(Color(1.0, 0.98, 0.91, 0.97), Color("2D7A3D"), 8, 40))
	panel.custom_minimum_size = Vector2(620, 380)
	add_child(panel)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -310.0
	panel.offset_right = 310.0
	panel.offset_top = -190.0
	panel.offset_bottom = 190.0
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	var kind := str(ListenManager.mission_run.get("kind", "bridge"))
	var done_text := {"bridge": "সাঁকো তৈরি!", "delivery": "সব পৌঁছে গেছে!", "treasure": "গুপ্তধন পেয়েছ!",
		"fireflies": "পথ আলো হলো!", "plane": "দারুণ উড়াল!", "festival": "উৎসব জমে গেছে!"}
	box.add_child(_make_bangla_label(str(done_text.get(kind, "দারুণ!")), 56, KidUI.COL_DARK_GREEN))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	box.add_child(row)
	for i in 3:
		row.add_child(KidUI.make_star(70, i < stars))
	var go := _make_panel_button("▶ চলো এগোই", _back_to_mission)
	go.name = "MissionContinue"
	box.add_child(go)
	KidUI.pop_in(panel)


func _back_to_mission() -> void:
	ListenManager.stop_jingle()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if PlayTime.is_time_up():
		# Today's play time is over: the doel's calm goodbye; the mission
		# waits on the map for next time.
		MissionSessionScript.auto_open = false
		var card := Control.new()
		card.set_script(GoodbyeCardScript)
		card.connect("closed", func(more_time: bool):
			MissionSessionScript.auto_open = more_time
			if more_time:
				_go_mission_home()
			else:
				_go_to_menu_for_today())
		add_child(card)
		return
	_go_mission_home()


func _go_mission_home() -> void:
	GameManager.open_stage_map_on_menu = false
	GameManager.go_to_menu()
	SceneManager.change_scene("res://scenes/main_menu.tscn")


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
	dim.color = Color(0.05, 0.12, 0.06, 0.62)
	_overlay.add_child(dim)

	# Warm rays turning slowly behind the board.
	var rays := Control.new()
	rays.set_script(SunRaysScript)
	rays.set("color", Color(1.0, 0.86, 0.45, 0.42))
	rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rays.set_anchors_preset(Control.PRESET_CENTER)
	rays.offset_left = -620.0
	rays.offset_right = 620.0
	rays.offset_top = -720.0
	rays.offset_bottom = 520.0
	_overlay.add_child(rays)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 40.0
	_overlay.add_child(center)

	# A storybook board: a wooden frame around a parchment page.
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(840, 440)
	var panel_style := _make_style(KidUI.COL_PARCHMENT, KidUI.COL_WOOD, 18, 46)
	panel_style.border_width_bottom = 26
	panel_style.shadow_color = Color(0, 0, 0, 0.4)
	panel_style.shadow_size = 18
	panel_style.shadow_offset = Vector2(0, 10)
	panel_style.content_margin_top = 64
	panel_style.content_margin_bottom = 30
	panel_style.content_margin_left = 34
	panel_style.content_margin_right = 34
	panel.add_theme_stylebox_override("panel", panel_style)
	center.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var stage: int = GameManager.current_listen_stage
	var is_last_stage: bool = stage >= ListenManager.get_stage_count()
	var title_text := "লেভেল %s শেষ!" % _bn(level)
	if is_stage_complete:
		title_text = "অভিনন্দন! সব স্টেজ শেষ!" if is_last_stage else "অভিনন্দন! স্টেজ %s শেষ!" % _bn(stage)
	# The title rides on a green ribbon across the top of the frame.
	var ribbon_holder := Control.new()
	ribbon_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(ribbon_holder)
	var ribbon := KidUI.make_ribbon(title_text, 680.0 if is_stage_complete else 560.0, KidUI.COL_RIBBON, 44)
	ribbon.set_anchors_preset(Control.PRESET_CENTER_TOP)
	ribbon.offset_left = -ribbon.size.x * 0.5
	ribbon.offset_right = ribbon.size.x * 0.5
	ribbon.offset_top = -166.0
	ribbon.offset_bottom = -166.0 + ribbon.size.y
	ribbon_holder.add_child(ribbon)

	# Three big glossy stars; the earned ones spin in one after another,
	# the middle one a little bigger and higher.
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 18)
	stars_row.custom_minimum_size = Vector2(0, 150)
	vbox.add_child(stars_row)
	for i in 3:
		var big := i == 1
		var star := KidUI.make_star(150.0 if big else 118.0, i < stars)
		star.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if big else Control.SIZE_SHRINK_END
		stars_row.add_child(star)
		if i < stars:
			var delay := 0.3 + 0.28 * float(i)
			star.call_deferred("pop", delay)
			var ding := create_tween()
			ding.tween_interval(delay + 0.2)
			ding.tween_callback(func(): AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	if stars > 0:
		KidUI.add_confetti(_overlay, 70 + 30 * stars)

	# What this level brought, as small chips in one row.
	var chips := HFlowContainer.new()
	chips.alignment = FlowContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("h_separation", 12)
	chips.add_theme_constant_override("v_separation", 10)
	chips.custom_minimum_size = Vector2(740, 0)
	vbox.add_child(chips)
	var caught: int = FireflyPickups.caught_this_run
	if caught > 0:
		var butterflies: int = FireflyPickups.butterflies_this_run
		var firefly_text := "জোনাকি ধরেছ: %s" % _bn(caught - butterflies)
		if FireflyPickups.golden_this_run > 0:
			firefly_text += " · সোনালি %s" % _bn(FireflyPickups.golden_this_run)
		if butterflies > 0:
			firefly_text += " · প্রজাপতি %s" % _bn(butterflies)
		chips.add_child(_make_reward_chip(firefly_text, Color("E3A41E")))
	var new_pictures := LetterPictures.get_new_unlocked()
	if not new_pictures.is_empty():
		var glyphs: PackedStringArray = []
		for letter_id in new_pictures:
			glyphs.append(str(ListenManager.get_letter(letter_id).get("letter", "")))
		var album_chip := _make_reward_chip("নতুন ছবি:", Color("2F5D8A"))
		var album_letters := Label.new()
		album_letters.text = " ".join(glyphs)
		album_letters.text_direction = Control.TEXT_DIRECTION_RTL
		album_letters.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			album_letters.add_theme_font_override("font", UITheme.font_arabic)
		album_letters.add_theme_font_size_override("font_size", 34)
		album_letters.add_theme_color_override("font_color", Color("2F5D8A"))
		album_chip.get_child(0).add_child(album_letters)
		chips.add_child(album_chip)
	# A first-time finished level brings something for the doel's nest.
	if DoelNest.get_pending_count() > 0:
		chips.add_child(_make_reward_chip("বাসার জন্য %s! ঝুলিতে আছে" % DoelNest.item_name(DoelNest.get_next_kind()), Color("8A5A2B")))

	if is_stage_complete:
		# A natural place to stop for today; no pressure to keep going.
		vbox.add_child(_make_bangla_label("আজকের মতো দারুণ খেলেছ!", 30, Color("5F604F")))
		vbox.add_child(_make_copybook_card(stage))
	elif level == 3:
		# A small thing to find at home ("ঘরে খুঁজে দেখো").
		var hunt := HomeHunt.pick()
		var hunt_label := _make_bangla_label("ঘরে খুঁজে দেখো: %s" % str(hunt.get("text", "")), 24, Color("2F5D8A"))
		hunt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hunt_label.custom_minimum_size = Vector2(700, 0)
		vbox.add_child(hunt_label)

	# One big green "next" button; "again" and "home" small beside it.
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 18)
	vbox.add_child(buttons)
	buttons.add_theme_constant_override("separation", 26)
	# Round "again" and "home" buttons sit either side of the big ▶.
	buttons.add_child(_make_round_panel_button("replay", Color("E8892B"), "আবার", func(): _start_level(stage, level)))
	var main_button: Button
	if not is_stage_complete:
		main_button = _make_panel_button("▶  পরের লেভেল", func(): _start_level(stage, level + 1), true)
	elif not is_last_stage:
		main_button = _make_panel_button("▶  পরের জায়গা", func(): _start_level(stage + 1, 1), true)
	else:
		main_button = _make_panel_button("⌂  বাড়ি", _go_to_map, true)
	var main_holder := Control.new()
	main_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_holder.custom_minimum_size = main_button.custom_minimum_size
	main_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	main_holder.add_child(main_button)
	buttons.add_child(main_holder)
	if main_button.text.find("বাড়ি") < 0:
		buttons.add_child(_make_round_panel_button("home", KidUI.COL_WOOD, "বাড়ি", _go_to_map))
	main_holder.size = main_holder.custom_minimum_size
	KidUI.breathe(main_holder, 0.05, 1.6)

	panel.pivot_offset = panel.custom_minimum_size * 0.5
	panel.scale = Vector2(0.7, 0.7)
	panel.modulate.a = 0.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(panel, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, 0.2)


## A small rounded chip for one thing the level brought.
func _make_reward_chip(text: String, color: Color) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := _make_style(Color.WHITE, color, 3, 22)
	style.content_margin_left = 16
	style.content_margin_right = 16
	chip.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	chip.add_child(row)
	row.add_child(_make_bangla_label(text, 24, color.darkened(0.15)))
	return chip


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


## Back home (the main menu shows the village path).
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


## big: the one main green button; otherwise a smaller tan one.
func _make_panel_button(text: String, on_pressed: Callable, big: bool = true) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(380, 150) if big else Vector2(230, 70)
	if UITheme.font_bangla:
		button.add_theme_font_override("font", UITheme.font_bangla)
	button.add_theme_font_size_override("font_size", 46 if big else 28)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	var bg := COL_BUTTON if big else Color("B9783A")
	KidUI.apply_candy_style(button, bg, 36 if big else 24)
	if big:
		button.custom_minimum_size = Vector2(420, 140)
		button.size = button.custom_minimum_size
		button.add_theme_color_override("font_outline_color", bg.darkened(0.5))
		button.add_theme_constant_override("outline_size", 8)
		KidUI.add_shine(button, 36)
	button.pressed.connect(func():
		var holder: Node = _overlay if _overlay and is_instance_valid(_overlay) else button.get_parent()
		for other in holder.find_children("*", "Button", true, false):
			(other as Button).disabled = true
		on_pressed.call()
	)
	return button


## A round picture button (again / home) with a one-word label under it.
## Like the big button, a press locks every button on the panel.
func _make_round_panel_button(kind: String, color: Color, caption: String, on_pressed: Callable) -> Control:
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 2)
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var button := KidUI.make_round_button(kind, 112.0, color)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func():
		var holder: Node = _overlay if _overlay and is_instance_valid(_overlay) else box
		for other in holder.find_children("*", "Button", true, false):
			(other as Button).disabled = true
		on_pressed.call()
	)
	box.add_child(button)
	box.add_child(_make_bangla_label(caption, 26, color.darkened(0.35)))
	return box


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


## The tour's hand, turned to point down (its fingertip at this control's
## origin).
class DownHand extends Control:
	const HandArtRef = preload("res://scripts/ui/hand_art.gd")
	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, PI, Vector2.ONE)
		HandArtRef.draw(self, Vector2.ZERO, 0.62, 1.0, 0.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
