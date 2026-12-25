extends Control
## ListenHUD — HUD for the "Listen & Pick" letter stage.
## - Top: a cream pill with the task; tapped, it says the letter again. Beads
##   under it: the right answers so far. Top left (hud.gd): the stars.
## - The three letters hang large over their gates (tap one = go there): far
##   away they float above the bows, near they lie on the gates' medallions
## - After a miss: the right letter, big, "এটা ছিল ..." (that was ...)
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
const CARD_SIZE := Vector2(190, 190)
## The letters are never drawn smaller than this, however far the gates are.
const CARD_FAR := 148.0
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const ListenGate = preload("res://scripts/world/listen_gate.gd")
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

var _name_label: Label
var _speaker_btn: Button
var rounds_total: int = 0          # for the beads under the pill
var _right: int = 0
var _cards_row: Control
var _cards: Array[Button] = []
var _card_labels: Array[Label] = []
var _feedback_label: Label
var _hint_panel: Control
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
var _told: Tween                   # runs while a caught letter is shown
var _jar: Control
var _jar_count: Label
var _jar_icon: Control
var _banner: Label
var _banner_tween: Tween
var _jump_btn: Control
var _juice: Node
## First letter run: a golden arrow shows the right card if the child has
## not moved there after a moment (see ListenManager.is_tutorial()).
const TUTORIAL_HINT_DELAY: float = 1.6
var _tutorial_lane: int = -1
var _tutorial_wait: float = 0.0
var _tutorial_arrow: Control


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
	add_child(preload("res://scripts/learning/play_clock.gd").new())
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
	_place_cards()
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
		_hold_hand()
		return
	_tutorial_wait += delta
	if _tutorial_wait < TUTORIAL_HINT_DELAY or _tutorial_lane >= _cards.size():
		return
	if _tutorial_arrow == null:
		# A hand (no words to read) points up at the letter to go for.
		_tutorial_arrow = Control.new()
		_tutorial_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tutorial_arrow)
		var hand := DownHand.new()
		hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hand.rotation = PI
		_tutorial_arrow.add_child(hand)
		VoiceLinesScript.play("tut_run_hand")
	_tutorial_arrow.visible = true
	_hold_hand()
	_pulse_letter(_tutorial_lane)


## The hand stays under its letter, which moves with the gate.
func _hold_hand() -> void:
	var card := _cards[_tutorial_lane]
	_tutorial_arrow.position = card.position + CARD_SIZE * 0.5 + Vector2(0.0, CARD_SIZE.y * 0.5 * card.scale.y + 66.0 + 10.0 * sin(Time.get_ticks_msec() * 0.009))


func _hide_tutorial_hint() -> void:
	if _tutorial_arrow:
		_tutorial_arrow.visible = false


# =============================================================================
# Building
# =============================================================================

func _create_top_panel() -> void:
	_speaker_btn = GameFrame.TaskPill.new().setup("শুনে পথ বাছো ঠিক করে", self)
	_speaker_btn.call("say", "শুনে পথ বাছো")
	_speaker_btn.name = "Again"
	_speaker_btn.anchor_left = 0.5
	_speaker_btn.anchor_right = 0.5
	_speaker_btn.offset_left = -_speaker_btn.size.x * 0.5
	_speaker_btn.offset_right = _speaker_btn.size.x * 0.5
	_speaker_btn.offset_top = 16.0
	_speaker_btn.offset_bottom = 100.0
	_speaker_btn.pressed.connect(func():
		ListenManager.replay_current_letter()
		_pulse(_speaker_btn)
	)
	add_child(_speaker_btn)

	# The letter's name, when there is no recording or a grown-up says it.
	_name_label = Kit.label("", 46, Kit.INK)
	_name_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_name_label.offset_left = -400.0
	_name_label.offset_right = 400.0
	_name_label.offset_top = 112.0
	_name_label.offset_bottom = 168.0
	_name_label.add_theme_color_override("font_outline_color", Kit.CREAM)
	_name_label.add_theme_constant_override("outline_size", 14)
	_name_label.visible = false
	add_child(_name_label)


## The beads: how many right answers there are.
func rounds_played() -> int:
	return _right


func _prompt(text: String) -> void:
	_speaker_btn.call("say", text)


func _create_cards() -> void:
	_cards_row = Control.new()
	_cards_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cards_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cards_row)
	for lane in GameManager.LANE_COUNT:
		var card := Button.new()
		card.name = "Letter%d" % lane
		card.flat = true
		card.custom_minimum_size = CARD_SIZE
		card.size = CARD_SIZE
		card.pivot_offset = CARD_SIZE * 0.5
		card.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "disabled", "focus"]:
			card.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		card.pressed.connect(_on_card_pressed.bind(lane))
		var medal := GameFrame.Medal.new()
		medal.name = "Medal"
		medal.size = CARD_SIZE
		medal.radius = CARD_SIZE.x * 0.47
		card.add_child(medal)
		_cards_row.add_child(card)
		_cards.append(card)
		var label := Label.new()
		label.text_direction = Control.TEXT_DIRECTION_RTL
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if UITheme.font_arabic:
			label.add_theme_font_override("font", UITheme.font_arabic)
		label.add_theme_color_override("font_color", Kit.INK)
		card.add_child(label)
		_card_labels.append(label)


## A letter by its ink: whole inside its room, dots and marks too.
static func _write_letter(label: Label, text: String, spot: Vector2, room: Vector2) -> void:
	var ink := LessonCard.ink_of(UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font, text, 100)
	var big := clampf(floorf(100.0 * minf(room.x / maxf(1.0, ink.size.x), room.y / maxf(1.0, ink.size.y)) / 6.0) * 6.0, 24.0, room.y * 1.12)
	label.text = text
	label.add_theme_font_size_override("font_size", int(big))
	label.reset_size()
	label.position = spot - ink.get_center() * floorf(big) / 100.0


## Every frame: the letters over the gates of the row that is asked. Far away they
## stand in a line above the bows, all three equally large; as the gates come
## near they settle on the medallions and grow with them.
func _place_cards() -> void:
	var row: Node3D = ListenManager.get("_current_row") if is_instance_valid(ListenManager.get("_current_row")) else null
	var camera := get_viewport().get_camera_3d()
	if row == null or camera == null or not row.is_inside_tree() or _cards_row.modulate.a <= 0.0:
		return
	var to_here := get_global_transform_with_canvas().affine_inverse()
	var high := float(row.get("_lift"))
	var middle := row.to_global(Vector3(0.0, ListenGate.BOARD_CENTER_Y + high, 0.0))
	if camera.is_position_behind(middle):
		return
	var at := to_here * camera.unproject_position(middle)
	var edge := to_here * camera.unproject_position(middle + camera.global_basis.x * ListenGate.BADGE_RADIUS)
	var bow := to_here * camera.unproject_position(row.to_global(Vector3(0.0, 3.75 + high, 0.0)))
	row.call("leave_letters_to_hud", true)
	var wide := absf(edge.x - at.x) * 2.0 / 0.94
	var beside := (to_here * camera.unproject_position(row.to_global(Vector3(GameManager.LANE_POSITIONS[2], ListenGate.BOARD_CENTER_Y + high, 0.0)))).x - at.x
	# As soon as there is room for a readable letter in each gate, they hang there.
	var near := smoothstep(72.0, 118.0, beside)
	var hung_size := maxf(wide, minf(CARD_FAR, beside * 0.95))
	var top := 184.0 + CARD_FAR * 0.5   # under the words that can stand below the pill
	for lane in _cards.size():
		var hung: Node3D = (row.get("_cards") as Array)[lane]
		var spot := to_here * camera.unproject_position(hung.global_position if hung else row.to_global(Vector3(GameManager.LANE_POSITIONS[lane], ListenGate.BOARD_CENTER_Y + high, 0.0)))
		var far := Vector2(at.x + (float(lane) - 1.0) * CARD_FAR * 1.14, maxf(top, bow.y - CARD_FAR * 0.5 - 6.0))
		var here := far.lerp(spot, near)
		var card := _cards[lane]
		card.position = here - CARD_SIZE * 0.5
		card.scale = Vector2.ONE * lerpf(CARD_FAR, hung_size, near) / CARD_SIZE.x * float(card.get_meta("swell", 1.0))


## The "that was ..." card shown after a miss: the right letter big, its name under it.
func _create_hint_panel() -> void:
	_hint_panel = Control.new()
	# At the left, beside the road: the next letters may already hang over it.
	_hint_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_hint_panel.offset_left = 44.0
	_hint_panel.offset_right = 424.0
	_hint_panel.offset_top = 196.0
	_hint_panel.offset_bottom = 516.0
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_panel.modulate.a = 0.0
	add_child(_hint_panel)
	_hint_panel.add_child(Kit.patch("panel", Vector2(410, 350), Vector2(-15, -12)))
	var medal := GameFrame.Medal.new()
	medal.position = Vector2(90, 20)
	medal.size = Vector2(200, 200)
	medal.radius = 94.0
	medal.glow = Color(1.0, 0.86, 0.32, 0.30)
	_hint_panel.add_child(medal)
	_hint_letter = Label.new()
	_hint_letter.text_direction = Control.TEXT_DIRECTION_RTL
	_hint_letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if UITheme.font_arabic:
		_hint_letter.add_theme_font_override("font", UITheme.font_arabic)
	_hint_letter.add_theme_color_override("font_color", Kit.INK)
	_hint_panel.add_child(_hint_letter)
	_hint_name = Kit.label("", 42, Kit.INK)
	_hint_name.position = Vector2(16, 214)
	_hint_name.size = Vector2(348, 60)
	_hint_panel.add_child(_hint_name)


func _create_feedback_label() -> void:
	_feedback_label = Kit.label("", 58, Kit.GREEN)
	_feedback_label.set_anchors_preset(Control.PRESET_CENTER)
	_feedback_label.offset_left = -500.0
	_feedback_label.offset_right = 500.0
	_feedback_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_feedback_label.offset_left = -500.0
	_feedback_label.offset_right = 500.0
	_feedback_label.offset_top = 108.0
	_feedback_label.offset_bottom = 184.0
	_feedback_label.add_theme_color_override("font_outline_color", Kit.CREAM)
	_feedback_label.add_theme_constant_override("outline_size", 18)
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
		_cards[lane].modulate = Color.WHITE
		_cards[lane].rotation = 0.0
		_write_letter(_card_labels[lane], text, CARD_SIZE * 0.5 - Vector2(0, 2), CARD_SIZE * Vector2(0.62, 0.58))
	_refresh_card_styles()
	# (The letter just caught is shown first; the new ones come when it has gone.)
	_set_cards_visible(true, false, 0.9 - _told.get_total_elapsed_time() if _told and _told.is_valid() and _told.is_running() else 0.0)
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
		_prompt("বড়রা নাম বলবে, তুমি সেই পথে যাও")
		_pulse(_name_label)
		return
	var task := "শুনে পথ বাছো"
	_name_label.visible = not has_audio
	if has_audio:
		if not form_bn.is_empty():
			task = "শব্দের %s কেমন দেখায়?" % form_bn
	else:
		# No recording yet for this letter: show its Bangla name instead.
		_name_label.text = str(correct_entry.get("bangla", ""))
		task = "এই অক্ষরের পথে যাও"
	if FamilyPlay.mode == FamilyPlay.TURNS:
		# Only the child's own turns go into the learning report.
		ListenManager.record_letter_stats = not FamilyPlay.partner_turn
		task = "এবার পালা: %s" % FamilyPlay.get_turn_name(HeroProfile.get_call_name())
	_prompt(task)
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
	_set_cards_visible(false, true)


## After a miss: show the right letter big with "এটা ছিল <name>" (that was ...).
## No red, no shaking; the letter also plays again (ListenManager).
func _on_wrong_answer_letter(letter: Dictionary) -> void:
	if letter.is_empty() or _hint_panel == null:
		return
	_hide_message(_banner, _banner_tween)
	_hide_message(_feedback_label, _feedback_tween)
	_write_letter(_hint_letter, str(letter.get("letter", "")), Vector2(190, 118), Vector2(124, 116))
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
	rounds_total = target
	_right = correct_count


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
		var card := _cards[lane]
		var medal := card.get_node("Medal")
		card.visible = not _flower_lanes.has(lane)
		var here := lane == _shown_lane and _result_lanes.is_empty()
		# A soft light round the letter whose lane the child is in (whichever it is).
		medal.set("glow", Color(1.0, 0.97, 0.80, 0.34) if here else Color.TRANSPARENT)
		card.set_meta("swell", 1.07 if here else 1.0)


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
		_cards_row.modulate.a = 0.0 if should_show else 1.0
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
	var from := _cards[lane].position + CARD_SIZE * 0.5
	var hud := get_tree().get_first_node_in_group("run_hud")
	var goal: Vector2 = get_global_transform_with_canvas().affine_inverse() * (hud.call("star_spot") as Vector2) if hud else Vector2(60, 60)
	# The letter itself, golden, for a moment: this was it.
	var told := Control.new()
	told.position = from
	told.mouse_filter = Control.MOUSE_FILTER_IGNORE
	told.z_index = 1   # the stars come out from behind it
	var medal := GameFrame.Medal.new()
	medal.size = CARD_SIZE
	medal.position = -CARD_SIZE * 0.5
	medal.radius = CARD_SIZE.x * 0.47
	medal.glow = Color(1.0, 0.84, 0.26, 0.55)
	told.add_child(medal)
	var letter := _card_labels[lane].duplicate() as Label
	letter.position -= CARD_SIZE * 0.5
	told.add_child(letter)
	add_child(told)
	var show := told.create_tween()
	_told = show
	show.tween_property(told, "scale", Vector2.ONE * 1.12, 0.16).from(_cards[lane].scale).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show.parallel().tween_property(told, "position", Vector2(size.x * 0.5, 316.0), 0.30).set_trans(Tween.TRANS_SINE)
	show.tween_interval(0.35)
	show.tween_property(told, "modulate:a", 0.0, 0.25)
	show.parallel().tween_property(told, "scale", Vector2.ONE * 0.7, 0.25)
	show.tween_callback(told.queue_free)
	# One big star flies to the counter, a few small ones after it.
	for k in 5:
		var big := 92.0 if k == 0 else 40.0
		var star := Kit.pic("star", Vector2(big, big), from - Vector2(big, big) * 0.5)
		star.pivot_offset = Vector2(big, big) * 0.5
		star.scale = Vector2.ONE * 0.2
		add_child(star)
		var bend := from.lerp(goal, 0.45) + Vector2(randf_range(-60.0, 120.0), -60.0 - 26.0 * float(k))
		var way := func(f: float) -> void: star.position = from.lerp(bend, f).lerp(bend.lerp(goal, f), f) - star.pivot_offset
		var fly := star.create_tween()
		fly.tween_property(star, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		fly.tween_interval(0.05 * float(k))
		fly.tween_method(way, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		fly.parallel().tween_property(star, "rotation", TAU, 0.55)
		if k == 0 and hud:
			fly.tween_callback(hud.call.bind("count_star"))
		fly.tween_property(star, "scale", Vector2.ZERO, 0.10)
		fly.tween_callback(star.queue_free)
	get_tree().create_timer(0.12).timeout.connect(func():
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	)


func _pulse_letter(lane: int) -> void:
	var card := _cards[lane]
	var tween := card.create_tween()
	tween.tween_method(func(k: float) -> void: card.set_meta("swell", k), 1.0, 1.16, 0.14)
	tween.tween_method(func(k: float) -> void: card.set_meta("swell", k), 1.16, 1.0, 0.18)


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
	# The fireflies caught this run: a small pill under the stars.
	_jar = Control.new()
	_jar.position = Vector2(22, 110)
	_jar.size = Vector2(122, 52)
	_jar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_jar)
	_jar.add_child(Kit.patch("pill_cream", _jar.size + Vector2(14, 14), Vector2(-7, -5)))
	_jar_icon = JarIcon.new()
	_jar_icon.position = Vector2(8, -2)
	_jar_icon.size = Vector2(50, 50)
	_jar_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_jar.add_child(_jar_icon)
	_jar_count = Kit.label("০", 32, Kit.INK)
	_jar_count.position = Vector2(56, -2)
	_jar_count.size = Vector2(54, 48)
	_jar.add_child(_jar_count)

	# Banners ("সুপার দৌড়!", "জোনাকির ঝাঁক!", "লাফ দাও!", the weather).
	_banner = Kit.label("", 48, Color("FFF4C2"))
	_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner.offset_left = -520.0
	_banner.offset_right = 520.0
	_banner.offset_top = 110.0
	_banner.offset_bottom = 180.0
	_banner.add_theme_color_override("font_outline_color", Color("5A3A12"))
	_banner.add_theme_constant_override("outline_size", 14)
	_banner.modulate.a = 0.0
	add_child(_banner)

	# A round "লাফ" button on মাঝারি / কঠিন, where bumps lie on the path.
	# The boat can't jump: it gets a "বৈঠা" (paddle push) button instead,
	# on every level, just for the fun of paddling harder.
	var in_boat: bool = AdventureMode.is_boat()
	if (PlayDifficulty.has_bumps() and AdventureMode.can_jump()) or in_boat:
		var push := Kit.RoundButton.new().setup("blue" if in_boat else "green", 148.0, "i_waves" if in_boat else "s_arrow", 0.62)
		push.name = "Jump"
		if not in_boat:
			push.mark.pivot_offset = push.mark.size * 0.5
			push.mark.rotation = -PI * 0.5
		push.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		push.offset_left = -188.0
		push.offset_top = -224.0
		push.offset_right = -40.0
		push.offset_bottom = -76.0
		var word := Kit.label("বৈঠা" if in_boat else "লাফ", 40, Color.WHITE, Color(0, 0, 0, 0.55))
		word.position = Vector2(0, 138)
		word.size = Vector2(148, 48)
		push.add_child(word)
		_jump_btn = push
		# button_down, not pressed: the jump should come the moment a finger lands.
		push.button_down.connect(func():
			var player := get_tree().get_first_node_in_group("player")
			if in_boat:
				var rig: Node = player.get("vehicle_rig") if player else null
				if rig and rig.has_method("paddle_boost"):
					rig.call("paddle_boost")
			elif player and player.has_method("listen_jump"):
				player.call("listen_jump")
			_pulse(_jump_btn)
		)
		add_child(push)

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
	tracker.offset_top = 122.0
	tracker.offset_bottom = 272.0
	tracker.pivot_offset = Vector2(330.0, 0.0)
	tracker.scale = Vector2.ONE * 0.74


func _on_surprise(kind: String) -> void:
	var line := str(SURPRISE_LINES.get(kind, ""))
	if line.is_empty():
		return
	_show_banner(VoiceLinesScript.text(line), Color("FFF3C4"))
	VoiceLinesScript.play(line)


## The mission's run is done: a short happy card, then back to the mission.
func _show_mission_run_end(stars: int) -> void:
	var panel := Control.new()
	panel.name = "MissionRunEnd"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -330.0
	panel.offset_right = 330.0
	panel.offset_top = -210.0
	panel.offset_bottom = 210.0
	panel.pivot_offset = Vector2(330, 210)
	add_child(panel)
	panel.add_child(Kit.patch("panel", Vector2(690, 450), Vector2(-15, -12)))
	var kind := str(ListenManager.mission_run.get("kind", "bridge"))
	var done_text := {"bridge": "সাঁকো তৈরি!", "delivery": "সব পৌঁছে গেছে!", "treasure": "গুপ্তধন পেয়েছ!",
		"fireflies": "পথ আলো হলো!", "plane": "দারুণ উড়াল!", "festival": "উৎসব জমে গেছে!"}
	var ribbon := GameFrame.ribbon(str(done_text.get(kind, "দারুণ!")))
	ribbon.scale = Vector2.ONE * 0.86
	ribbon.position = Vector2(330.0 - ribbon.size.x * 0.43, -44.0)
	panel.add_child(ribbon)
	for i in 3:
		var big := 150.0 if i == 1 else 122.0
		var star := Kit.pic("star", Vector2(big, big), Vector2(330.0 + (float(i) - 1.0) * 150.0 - big * 0.5, (150.0 if i == 1 else 166.0) - big * 0.5 + 6.0))
		star.pivot_offset = Vector2(big, big) * 0.5
		if i >= stars:
			star.modulate = Color(0.55, 0.52, 0.46, 0.35)
		else:
			star.scale = Vector2.ZERO
			var pop := star.create_tween()
			pop.tween_interval(0.35 + 0.22 * float(i))
			pop.tween_property(star, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		panel.add_child(star)
	var go := Kit.PillButton.new().setup("চলো এগোই", "green", Vector2(390, 104), 50, "s_play")
	go.name = "MissionContinue"
	go.position = Vector2(135, 276)
	go.pressed.connect(_back_to_mission)
	panel.add_child(go)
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
