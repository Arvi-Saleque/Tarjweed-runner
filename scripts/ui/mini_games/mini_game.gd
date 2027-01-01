extends Control
## MiniGame - shared base of the play-corner games (খেলাঘর): জোনাকি ধরো,
## নৌকা বাইচ and আঙুলে আঁকো.
##
## A game is a few short rounds. Each round a letter's sound plays and the
## child finds it. A miss is never punished and the right answer is never
## coloured in: the letter plays again and the child tries again. After a
## long quiet spell the help button stands there, then Doel asks once; she shows
## the way only when the button is pressed, never by herself (docs/VOICE-AND-HELP.md);
## that round then counts as helped. Nothing is timed.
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
## The red cross in a mission: all the way home.
signal home_requested
signal finished(result: Dictionary)
## Today's time has been over for a while (PlayTime.is_long_over): the game stops between two questions. What was answered is kept.
signal time_over

const Mastery = preload("res://scripts/learning/mastery.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Support = preload("res://scripts/learning/support.gd")
const SkillsScript = preload("res://scripts/learning/skills.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const VoiceLinesScript = preload("res://scripts/learning/voice_lines.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const FirstTime = preload("res://scripts/ui/first_time.gd")
const LessonSound = preload("res://scripts/ui/lesson_sound.gd")

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const BASE_SIZE := Vector2(1600.0, 900.0)
const BN_DIGITS := ["০", "১", "২", "৩", "৪", "৫", "৬", "৭", "৮", "৯"]
const COL_DARK_GREEN := Color("1E5128")
const COL_CREAM := Color("FFFAE8")
const COL_PANEL_LINE := Color("9B7445")
const COL_BUTTON := Color("2D7A3D")
const COL_BUTTON_HOVER := Color("37904A")
const COL_GOLD := Color("E3A41E")
const COL_SOFT := Color("5F604F")

var game_title: String = ""
## The mission this game belongs to: its name, its steps and which one this is.
var frame_title: String = ""
var frame_steps: Array[String] = []
var frame_step: String = ""
## How far the screen reaches beyond the board of 1600x900 on each side (board units).
var spare: Vector2 = Vector2.ZERO
var _edge_left: Control
var _edge_right: Control
var _edge_top: Control
var rounds_total: int = 8
## Mission use: the letters to play (empty = the stages reached).
var pool_override: Array[String] = []
var mission_mode: bool = false
## A learning check: no help from Doel, nothing changes after a miss.
var assessment: bool = false
## In a level of a stage: only its own letters stand on the cards, and what was not asked yet comes first.
var known_only: bool = false
## What is asked is no letter but something Doel says ("two dots above"): question id -> her line.
## Such answers are no proof of any letter: they are not written into Mastery.
var asks: Dictionary = {}
## The last rounds of a game about dots: [Doel's line, the right letter, the others...]. She asks for the
## letter by its dots, never by its name.
var dot_asks: Array = []
var _dot_ask: Array = []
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
var _letter_twice: bool = false          # (the youngest hear it twice; that is begun once in a round)
var _letter_said: bool = false
## What is asked waits until somebody else has ended: "" nothing waits, else the letter or Doel's line that asks. Until it is heard a touch is no answer.
var _due: String = ""
## The question of this round was heard once: said again (after a miss, after help, asked for) it holds nobody up.
var _question_known: bool = false
var _doel: Control
var _round_hinted: bool = false
var _round_misses: int = 0:
	set(value):
		var more := value > _round_misses
		_round_misses = value
		if more:
			_on_miss()
var _round_started: float = 0.0
## Help in three steps (docs/VOICE-AND-HELP.md): 0 none yet, 1 the button stands there and nods, 2 Doel has asked aloud (once).
var _help_offered: bool = false
var _help_asked: bool = false
## Seconds in which the child could do something, nobody spoke, and it did nothing.
var _idle: float = 0.0
var _finger_from := Vector2.INF
## A miss after which the right one was found: the next round is a little easier (two answers), after three misses.
var _easier: bool = false
## Touches of this round that met nothing (they fall through to the game itself).
var _empty_taps: int = 0
var _hints_total: int = 0
## Rounds that were right at the first touch, but only after Doel had shown the way.
var helped_rounds: int = 0
## Something that flies or drives brings the answer, long after the finger (kite, cart): when it comes too early, nobody is made to stop.
var comes_by_itself: bool = false
## How often the child wanted to hear the question again.
var replays: int = 0
var _clock: float = 0.0

var _root: Control
var _pool: Array[String] = []
var _recent: Array[String] = []
var _results: Dictionary = {}   # letter id -> {"right", "wrong"}
var _round: int = 0
## How much help this round gives (Support, 0 much .. 4 little).
var _help: int = 2
## Only two answers lie there, where the game has three: being right is half luck, so it counts as found with help.
var _few: bool = false
## Told by the little adventure of the day (Daily): just these are asked, in this order.
var just: Array = []
var _mistakes: int = 0
## Hand slips (a drag let go in the wrong place): counted apart, never as a
## learning mistake and never in the stars.
var _slips: int = 0
var _round_missed: bool = false
var _round_locked: bool = false:
	set(value):
		if value and not _round_locked and _clock - _round_started > 0.3:
			_round_locked = true
			_on_found()
		_round_locked = value
var _current: Dictionary = {}   # {"correct": id, "choices": [ids]}
var _again: Button
## Text grows on small screens (a 960x540 phone shows the board at 0.6x,
## so a 26 px label would read as 16 px): 1.0 on big screens, up to 1.35.
var text_boost: float = 1.0
var _name_hint: Label
var _end_panel: Control
var _first_hand: Control         # the hand of the first time (FirstTime)
var _sound_pill: Control    # "পাঠের আওয়াজ চালু করি", while the lessons are silent


## Games that are played the same way teach it once, not each time anew.
const SAME_WAY := {
	"firefly": "touch", "firefly_catch": "touch", "butterfly": "touch", "butterfly_catch": "touch", "detective": "touch", "sound_detective": "touch",
	"hideseek": "touch", "hide_seek": "touch", "door": "touch", "path": "touch", "stars": "touch", "compare": "touch", "road": "touch", "pair": "touch", "bridge": "touch",
	"memory": "pairs", "memory_match": "pairs", "family": "pairs", "teacher": "teacher", "wrongjoin": "teacher", "wrongmark": "teacher",
	"train": "train", "jtrain": "train", "mqtrain": "train", "missing": "place", "missingh": "place", "factory": "place", "separate": "part", "mqseparate": "part",
}


func way() -> String:
	return "way_" + str(SAME_WAY.get(activity_id, activity_id))


## The game has a hand of its own (`_hand`) that shows just what is to be done: two hands at once would confuse.
func _teaches_itself() -> bool:
	return get("_hand") is Control


## The first time: a hand shows where to listen, then that a thing is touched or moved. It
## goes to every choice in turn (or shows the move, see GestureLayer), never to the answer.
func _show_first_time() -> void:
	if assessment or _teaches_itself() or Tutorial.seen("game_" + activity_id):
		return
	var parts := [{"at": _listen_place, "seconds": 3.2}, {"at": _first_places, "stroke": _first_stroke, "till_touched": true}]
	_first_hand = FirstTime.offer(_root, way(), parts, Vector2(1372, 134))
	if _first_hand == null:
		return
	_first_time_hand()
	_first_hand.finished.connect(func() -> void: Tutorial.mark("game_" + activity_id))
	_doel.call("say_next", "tut_watch_hand", "", 3.0)


## The speaker at the left end of the pill.
func _listen_place() -> Array[Rect2]:
	var pill := _on_board(_again)
	return [Rect2(pill.position + Vector2(pill.size.y * 0.14, pill.size.y * 0.06), Vector2.ONE * pill.size.y * 0.88)]


## Everything that can be chosen now, on the board. (While a move is to be made with the
## finger the game shows that itself, see GestureLayer.)
func _first_places() -> Array[Rect2]:
	var out: Array[Rect2] = []
	var moving: Variant = get("gesture")
	if moving is Control and bool((moving as Control).get("active")):
		return out
	var things: Array = []
	for list: String in ["_items", "_flies"]:
		if things.is_empty() and get(list) is Array:
			things = get(list)
	for one: Variant in (things if not things.is_empty() else _avoid_controls()):
		if is_instance_valid(one) and one is Control and (one as Control).is_visible_in_tree():
			out.append(_on_board(one))
	return out


## Where nothing is tapped but rubbed or pulled: the way the finger goes, on the board (empty: things are tapped).
func _first_stroke() -> PackedVector2Array:
	return PackedVector2Array()


func _on_board(control: Control) -> Rect2:
	var area := control.get_global_rect()
	var from := _to_board(area.position)
	return Rect2(from, _to_board(area.end) - from)



func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(PlayClock.new())
	var finger := Finger.new()
	finger.game = self
	add_child(finger)
	dot_asks = dot_asks.duplicate()   # (a level's own list is not to be used up)
	_pool = pool_override.duplicate() if not pool_override.is_empty() else ListenManager.get_reached_letter_ids()
	if SkillsScript.breaks(get_script()):
		var StageBook: GDScript = load("res://scripts/learning/stage_book.gd")
		_pool.assign(_pool.filter(func(id: String) -> bool: return not StageBook.is_protected(id)))
	if activity_id.is_empty():
		activity_id = str(get_script().resource_path.get_file().get_basename())

	_root = Control.new()
	_root.size = BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_scene()
	_build_header()
	_doel = Control.new()
	_doel.name = "DoelHelper"
	_doel.set_script(DoelHelperScript)
	_root.add_child(_doel)
	_doel.connect("help_requested", _on_help_pressed)
	_doel.set("avoid_source", _word_rects)
	if not intro_line.is_empty():
		_doel.call("say", intro_line)
	_show_first_time()
	_layout()
	resized.connect(_layout)
	ListenManager.speech.letter_began.connect(_on_heard)
	ListenManager.speech.line_began.connect(_on_heard)
	_next_round.call_deferred()
	_sound_pill = LessonSound.offer(_root, Vector2(800, 262), _say_current)


func _layout() -> void:
	if _root == null:
		return
	var viewport_size := get_viewport_rect().size
	var scale_value := minf(viewport_size.x / BASE_SIZE.x, viewport_size.y / BASE_SIZE.y)
	_root.scale = Vector2(scale_value, scale_value)
	_root.position = (viewport_size - BASE_SIZE * scale_value) * 0.5
	spare = _root.position / maxf(scale_value, 0.01)
	var room: Vector2 = KidUI.room(_root)      # (the boards fill the whole screen, the buttons stay beside a camera hole)
	_edge_left.position = -room
	_edge_right.position = Vector2(room.x, -room.y)
	_edge_top.position.y = -spare.y
	if is_instance_valid(_first_hand):
		_first_hand.skip.position = Vector2(1372.0 + room.x, 134.0 - room.y)
	for child in _root.get_children():
		if child.has_method("fill_board"):
			child.call("fill_board", spare)
	var boost := clampf(0.8 / maxf(scale_value, 0.01), 1.0, 1.35)
	if absf(boost - text_boost) > 0.01:
		text_boost = boost
		_apply_text_boost()


## Small screens: the header, Doel's words and help grow a little.
func _apply_text_boost() -> void:
	if _again:
		_again.scale = Vector2.ONE * _pill_size() * minf(text_boost, 1.1)
	if _doel:
		_doel.call("set_text_boost", text_boost)


# =============================================================================
# For subclasses
# =============================================================================

## Builds the backdrop and the game's pieces inside _root.
## A game with a hands-on move shows it soon the first time (true).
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
	var more := 0 if graded() else Support.step(support_world(), SkillsScript.kind(_skill_asked()))
	count = clampi(count + more, 2, 4)
	if count == 3 and _round > 3 and more >= 0:
		count = 4
	if _easier and not graded():             # (after a round of three misses and more)
		_easier = false
		return 2
	return clampi(count, 2, maxi(2, _pool.size()))


## Is this asked for the stars? Then it is asked alike of all children of one age, whatever they did before (Support.conditions).
func graded() -> bool:
	return assessment or activity_id.begins_with("last_") or activity_id.begins_with("mk_key_") or activity_id.begins_with("mk_exam_")


func support_world() -> String:
	return Mastery.world_of(_pool[0]) if not _pool.is_empty() else "letters"


func _skill_asked() -> String:
	return skill


## 0 much help .. 4 little.
func support_level() -> int:
	return clampi(1 + AgePreset.band_number(), 0, Support.MOST) if graded() else Support.level(support_world(), SkillsScript.kind(_skill_asked()))


## So many misses until Doel shows the way: never by herself, only when the button is pressed (owner, 2027-01-01). Many games ask this after a miss; it stays for them.
func help_after() -> int:
	return 1 << 30


## So many misses until Doel asks aloud whether she may help (the button shines).
func asks_after() -> int:
	return Support.MISSES[_help] + 1


## So long (seconds) the child may do nothing before the button stands there: by its age and by what it finds alone (Support), but never less than this kind of game needs.
func least_quiet() -> float:
	return QUIET_FOR[kind_of_game()]


## The control showing `letter_id` this round, for Doel to point at.
func _choice_control(_letter_id: String) -> Control:
	return null


## The child picked a letter. Returns true when it is the right one. A miss
## plays the letter again; only the first try of a round counts in the stats.
func _answer(letter_id: String) -> bool:
	if _round_locked or _current.is_empty():
		return false
	if is_instance_valid(_first_hand):
		_first_hand.done()
	var correct_id: String = str(_current.get("correct", ""))
	var is_right: bool = letter_id == correct_id
	var quick: bool = not _round_missed and _clock - _sound_at < QUICK_TAP
	if is_right:
		if not _round_missed and asks.is_empty():
			_count(correct_id, true)
		if asks.is_empty():
			Mastery.record(correct_id, skill if not _round_missed else Mastery.SKILL_PRACTICE, true, _round_hinted, "", not _round_missed, activity_id, quick)
		_round_locked = true
		_on_found()
		_doel.call("hide_help")
		_doel.call("set_mood", "cheer", 1.2)
		if (_round_missed or randf() < 0.35) and ListenManager.speech.seconds_left() < 0.8:      # (praise that would come late is none)
			_doel.call("say", VoiceLinesScript.pick_right(), "", 1.6)
		AudioManager.play_coin_sound()
	else:
		if asks.is_empty():
			Mastery.record(correct_id, skill if not _round_missed else Mastery.SKILL_PRACTICE, false, _round_hinted, letter_id, not _round_missed, activity_id, quick)
		if not _round_missed:
			_round_missed = true
			_mistakes += 1
			if asks.is_empty():
				_count(correct_id, false)
		_round_misses += 1
		_doel.call("set_mood", "think", 1.4)
		if _child3d and _scene3d:
			_scene3d.call("act", _child3d, "Think", 1.6)
		# Slow down: a short word, then the right sound again.
		_doel.call("say", _miss_line(), "", 1.8)
		get_tree().create_timer(0.7).timeout.connect(_say_again_after_miss.bind(_round))
	return is_right


## What Doel says after a miss.
func _miss_line() -> String:
	return VoiceLinesScript.after_miss(kind_of_game())


## What the child does here: "ear" (hears and picks), "eye" (looks and picks), "odd", "dots", "drag", "trace", "pairs", "puzzle", "murakkab". Doel's word after a miss follows it, and how long a quiet child is left alone.
const GAME_KINDS := {"letter_trace": "trace", "shape_ink": "trace", "shape_carve": "trace", "memory_match": "pairs", "shape_pairs": "pairs", "odd_one": "odd", "shape_odd": "odd",
	"dot_board": "dots", "dot_make": "dots", "letter_dots": "dots", "dew_dots": "dots", "sugar_dots": "dots", "dot_wheel": "dots", "shape_dots": "dots", "dot_works": "dots", "dot_fix": "dots",
	"place_activity": "drag", "bamboo_load": "drag", "ant_store": "drag", "shape_rooms": "drag", "shape_boxes": "drag", "rope_bind": "drag", "bridge_build": "drag",
	"wood_puzzle": "puzzle", "letter_puzzle": "puzzle", "wind_maze": "puzzle", "guide_doel_home": "puzzle", "shape_maze": "puzzle", "mk_maze": "puzzle", "ant_ways": "puzzle"}
## So long at least nothing may happen before the help button comes (seconds; the child's age and what it finds alone may make it longer, Support). To be settled with children.
const QUIET_FOR := {"ear": 6.0, "eye": 6.0, "odd": 6.0, "dots": 8.0, "drag": 8.0, "trace": 10.0, "murakkab": 8.0, "pairs": 11.0, "puzzle": 13.0}


func kind_of_game() -> String:
	if not _dot_ask.is_empty():
		return "eye"
	var script: Script = get_script()
	while script != null:
		var name_ := script.resource_path.get_file().get_basename()
		if GAME_KINDS.has(name_):
			return GAME_KINDS[name_]
		script = script.get_base_script()
	return "ear" if asks.is_empty() and skill == Mastery.SKILL_AUDIO else "eye"


## True while the round's letter waits for Doel's line to end (a praise line
## can be 3 s long): the child has not heard the letter yet.
func _waiting_for_sound() -> bool:
	if not _due.is_empty() and not ListenManager.speech.is_busy():      # (nothing waits any more: it was left out, or there is no recording)
		_due = ""
	return not _due.is_empty() or _clock < _open_at


## Somebody begins to speak: is it what was waited for? From now on (a little later) a touch is an answer.
func _on_heard(id: String) -> void:
	if _due.is_empty() or id != _due:
		return
	_due = ""
	_question_known = true
	_sound_at = _clock
	_open_at = _clock + (QUICK_TAP if VoiceLinesScript.text(id).is_empty() else VoiceLinesScript.length(id) * 0.6)      # (a letter is known at once; a question wants to be heard)
	if VoiceLinesScript.text(id).is_empty() and AgePreset.say_twice() and not _letter_twice:
		_letter_twice = true
		get_tree().create_timer(1.7).timeout.connect(_say_twice.bind(str(_current.get("correct", ""))))


## Every pick asks this first. A pick before the letter was heard is not an
## answer (no "try again", no mistake, nothing recorded): Doel stops at once
## and the letter plays, so the tap never feels dead.
func _too_early() -> bool:
	if not _waiting_for_sound():
		return false
	if not _due.is_empty() and not comes_by_itself:
		ListenManager.speech.hush()
		_doel.call("hush")                 # (the finger wants to go on: what asks is said now)
		_say_current()
	return true


## A hand slip: the thing glides back and the child simply tries again. It
## is not a wrong answer (no letter is recorded, no "try again" line).
func note_slip(_kind: String = "") -> void:
	_slips += 1
	_at_work()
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
	# (The ribbon, the steps and the pill are always kept clear.)
	var out: Array[Rect2] = [Rect2(420, 0, 760, _again.position.y + _again.size.y + 8.0 if _again else 120.0)]
	for control in _avoid_controls():
		if control != null and is_instance_valid(control) and control.visible:
			var gr := control.get_global_rect()
			var a := _to_board(gr.position)
			out.append(Rect2(a, _to_board(gr.end) - a))
	return out


## The same for Doel's words, which may have more to keep off than her perch.
func _word_rects() -> Array[Rect2]:
	var out := _avoid_rects()
	if is_instance_valid(_first_hand):   # (nor under "এড়িয়ে যাই")
		out.append(_on_board(_first_hand.skip))
	return out


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for list: String in ["_boards", "_pieces", "_cards"]:
		if get(list) is Array:
			for one: Variant in get(list):
				if is_instance_valid(one) and one is Control:
					out.append(one)
	for one: String in ["_frame", "_canvas"]:
		if get(one) is Control:
			out.append(get(one))
	return out


func _to_board(global_pos: Vector2) -> Vector2:
	return _root.get_global_transform().affine_inverse() * global_pos


func _say_again_after_miss(round_at_miss: int) -> void:
	if is_inside_tree() and not _round_locked and _round == round_at_miss:
		_say_current()


func _say_twice(correct_id: String) -> void:
	if is_inside_tree() and str(_current.get("correct", "")) == correct_id and not _round_locked and _finger_from == Vector2.INF:
		ListenManager.play_letter_sound(correct_id)


## Doel points at the right answer (asked for).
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
	elif has_method("right_move"):         # (no card to choose: she points at what is to be done next)
		var move: Array = call("right_move")
		if not move.is_empty() and str(move[0]) != "":
			var on: Transform2D = (get("board") as Control).get_global_transform()
			_doel.call("perch_at", hint_perch(on * Rect2((move[1] as Vector2) - Vector2.ONE * 60.0, Vector2.ONE * 120.0)), _to_board(on * (move[1] as Vector2)))
	_say_current()                         # (nothing to point at: what is asked is said once more)


func _process(delta: float) -> void:
	_clock += delta
	if _doel3d and _doel:
		# One Doel: she sits in the place until she flies out to point at an answer.
		var out: bool = bool(_doel.get("_pointing"))
		_doel3d.visible = not out
		_doel.set("show_bird", out)
		_doel3d.call("set_talking", VoiceLinesScript.is_playing())
	if not _along.is_empty():
		_tick_along()
	_watch_quiet(delta)


# Help: in three steps, and shown only when it is asked for ----------------------------------------------------------------

## Time runs only while the child could do something: nobody speaks, the question was heard, nothing is being shuffled, no finger is at work.
func _watch_quiet(delta: float) -> void:
	if assessment or _round_locked or _help_asked or _current.is_empty() or _end_panel != null or _round_hinted:
		return
	if ListenManager.speech.is_busy() or _waiting_for_sound() or _finger_from != Vector2.INF or _busy_now():
		return
	_idle += delta
	var long_ := maxf(Support.HINTS[_help], least_quiet())
	if (_round_misses >= asks_after() or _help_offered) and ListenManager.speech.since_finger() < 3.0:
		return                                # (it still tries, even where nothing is: nobody talks into that)
	if _round_misses >= asks_after():        # (it has tried often: Doel does not wait so long with her question)
		if _idle > 3.2:
			_ask_help()
	elif not _help_offered and _idle > long_:
		_offer_help()
	elif _help_offered and _idle > long_ + 5.0:
		_ask_help()


## Something of the game moves by itself (cards turn, answers change places): that is no waiting.
func _busy_now() -> bool:
	var busy: Variant = get("_busy")
	return busy is bool and busy


## The child does something that belongs to the game: it needs no help just now.
func _at_work() -> void:
	_idle = 0.0


## First step: the button stands there and nods, nobody says a word.
func _offer_help() -> void:
	_help_offered = true
	_doel.call("nudge_help")


## Second step: Doel asks, once in a round.
func _ask_help() -> void:
	_help_offered = true
	_help_asked = true
	_doel.call("offer_help")


## Third step: the button was pressed.
func _on_help_pressed() -> void:
	_at_work()
	_help_offered = true
	_help_asked = true
	ListenManager.speech.hush()
	_give_hint()


## The right one was found (or the round ends in another way): what waits for this question is not said any more.
func _on_found() -> void:
	_due = ""
	_idle = 0.0
	if _doel and is_inside_tree():
		_doel.call("hide_help")
		if VoiceLinesScript.is_playing() and ListenManager.speech.since_finger() < 1.0:
			_doel.call("hush")             # (her question is answered: it ends with the touch, not in the middle of the next one)
		ListenManager.speech.over(_doel, str(_current.get("correct", "")))


func _on_miss() -> void:
	_at_work()
	if assessment or not is_inside_tree():
		return
	if _round_misses >= 3:
		_easier = true
	_mix_after_miss()


# After a miss the answers change places (owner, 2027-01-01): whoever only taps one after the other gets nowhere --------------------

const MIX_TIME := 0.32
var _mixing: bool = false
## Tests: how often the answers were mixed here, and how many there were.
var mix_book: Array[int] = []


## May the answers of this game change places after a miss? Not where the place itself means something (rooms in their order, a maze, cards that are remembered, writing), not in what is asked for the stars, and not in
## the first two levels of all, where a child meets this kind of play for the first time.
func mixes() -> bool:
	return not graded() and not kind_of_game() in ["trace", "pairs"] and not str(MissionSession.active.get("id", "")) in ["s1_l01", "s1_l02"]


## The answers change places now, softly (MIX_TIME): so many did (0: this game has nothing to mix, or does not know how). Each family of games says how: _mix_controls (flat things), _mix_things (things of the scene with
## a button over them), Medals (the letters change their frames).
func _mix_answers() -> int:
	return 0


## Things of the scene, each {"node", "button", ...}: they change places with their button and with what else tells their place (`keys`).
func _mix_things(those: Array, keys: Array = []) -> int:
	those = those.filter(func(one: Dictionary) -> bool: return is_instance_valid(one.get("node")) and is_instance_valid(one.get("button")) and (one["button"] as Control).visible)
	if those.size() < 2:
		return 0
	var places: Array = those.map(func(one: Dictionary) -> Dictionary:
		var here := {"at": (one["node"] as Node3D).position, "turn": (one["node"] as Node3D).rotation, "middle": (one["button"] as Control).position + (one["button"] as Control).size * 0.5}
		for key: String in keys:
			here[key] = one[key]
		return here)
	var new_ := mix_order(those.size())
	for i in those.size():
		var to: Dictionary = places[new_[i]]
		var node: Node3D = those[i]["node"]
		for key: String in keys:
			those[i][key] = to[key]
		var go := create_tween().set_parallel()
		go.tween_property(node, "position", to["at"], MIX_TIME).set_trans(Tween.TRANS_SINE)
		go.tween_property(node, "rotation", to["turn"], MIX_TIME)
		(those[i]["button"] as Control).position = (to["middle"] as Vector2) - (those[i]["button"] as Control).size * 0.5
	return those.size()


## These change places among themselves. What knows its home ("home") gets a new one.
func _mix_controls(those: Array[Control]) -> int:
	if those.size() < 2:
		return 0
	var middles: Array = those.map(func(one: Control) -> Vector2: return (one.get("home") if one.get("home") is Vector2 else one.position) + one.size * 0.5)
	var new_ := mix_order(those.size())
	for i in those.size():
		var to: Vector2 = middles[new_[i]] - those[i].size * 0.5
		if those[i].get("home") is Vector2:
			those[i].set("home", to)
		create_tween().tween_property(those[i], "position", to, MIX_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	return those.size()


## A new order of n places by chance alone: the right one may stay where it is, so that "it is always another" tells nothing. Only that all stay is not wanted.
static func mix_order(n: int) -> Array:
	var out := range(n)
	for _try in 6:
		out.shuffle()
		if out != range(n):
			break
	return out


func _mix_after_miss() -> void:
	if _mixing or not mixes():
		return
	_mixing = true
	var round_ := _round
	await get_tree().create_timer(0.5).timeout       # (first the thing shakes its head and goes home)
	var tries := 0
	while is_inside_tree() and _busy_now() and tries < 60:
		tries += 1
		await get_tree().process_frame
	if not is_inside_tree() or is_queued_for_deletion():
		return
	if _round != round_ or _round_locked or _finger_from != Vector2.INF or _round_hinted:
		_mixing = false
		return
	var many := _mix_answers()
	if many > 1:
		mix_book.append(many)
		var still := Control.new()                     # (no finger while they move)
		still.name = "Mixing"
		still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		still.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(still)
		await get_tree().create_timer(MIX_TIME + 0.04).timeout
		if is_instance_valid(still):
			still.queue_free()
	_mixing = false


## Every finger: a stroke is work. A tap is work too, unless it met nothing (_gui_input tells). (A node of its own: many games have an _input that would hide this one.)
class Finger extends Node:
	var game: Object
	func _input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if (event as InputEventMouseButton).pressed:
				game.set("_finger_from", (event as InputEventMouseButton).position)
				game.call_deferred("_tap_tells", int(game.get("_empty_taps")))
			else:
				game.set("_finger_from", Vector2.INF)
		elif event is InputEventMouseMotion and game.get("_finger_from") != Vector2.INF and (event as InputEventMouseMotion).position.distance_to(game.get("_finger_from")) > 14.0:
			game.call("_at_work")


func _tap_tells(empty_before: int) -> void:
	if _empty_taps == empty_before:
		_at_work()


## A child who taps where nothing is does not know what to do: after some of that Doel offers help without waiting longer. (Rubbing and pulling fall through too: those are no empty touches.)
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or not (event as InputEventMouseButton).pressed or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	_empty_taps += 1
	if assessment or _round_locked or _help_offered or _current.is_empty() or _end_panel != null or not _first_stroke().is_empty():
		return
	if _empty_taps >= 4 and not ListenManager.speech.is_busy():
		_offer_help()


## The beads on the pill that are gold already.
func rounds_played() -> int:
	return _round - 1


## The round's animation is over: next round, or the end card.
func _round_done() -> void:
	_next_round()


# =============================================================================
# Rounds
# =============================================================================

func _next_round() -> void:
	if not is_inside_tree():
		return
	if mission_mode and _round > 0 and _round < rounds_total and PlayTime.is_long_over() and not time_over.get_connections().is_empty():
		ListenManager.record_letter_results(_results)
		_results = {}
		SaveManager.save_now()
		time_over.emit()
		queue_free()
		return
	helped_rounds += int(_round > 0 and _round_hinted and not _round_missed)
	if _round >= rounds_total:
		_finish()
		return
	_round += 1
	_round_missed = false
	_round_locked = false
	_round_hinted = false
	_round_misses = 0
	_help_offered = false
	_help_asked = false
	_idle = 0.0
	_empty_taps = 0
	_letter_said = false
	_letter_twice = false
	_due = ""
	_question_known = false
	_open_at = _clock
	_round_started = _clock
	ListenManager.speech.next_question()
	if _doel:
		_doel.call("go_home")
		_doel.call("hide_help")
	_few = false
	_help = support_level()
	_current = _make_question(_choice_count())
	if mission_mode and asks.is_empty():
		MissionSession.asked.append(str(_current.get("correct", "")))
	_start_round(_current)
	# Doel stays on top of the round's things (so it can point at them).
	if _doel:
		_root.move_child(_doel, _root.get_child_count() - 1)
	_say_current()


func _say_current() -> void:
	var correct_id: String = str(_current.get("correct", ""))
	if not asks.is_empty():
		_name_hint.visible = false
		if asks.has(correct_id):
			_ask_by_line(str(asks[correct_id]), 2.6)
		return
	if not _dot_ask.is_empty():   # (the letter's name would be the answer)
		_name_hint.visible = false
		_ask_by_line(str(_dot_ask[0]), 3.0)
		return
	# The letter waits until whoever speaks has ended; taps before it sounds are not counted.
	var has_audio: bool = ListenManager.has_letter_audio(correct_id)
	if has_audio:
		_due = ListenManager.sound_id(correct_id) if not _question_known else ""
		ListenManager.play_letter_sound(correct_id)      # (when it is quiet it begins at once: _on_heard)
	_letter_said = true
	# No recording: show the letter's Bangla name instead.
	_name_hint.text = "" if has_audio else str(ListenManager.get_letter(correct_id).get("bangla", ""))
	_name_hint.visible = not has_audio


## A question that is a line of Doel's: a touch before it was heard is no answer.
func _ask_by_line(line: String, seconds: float) -> void:
	if VoiceLinesScript.length(line) > 0.0 and not _letter_said:
		_due = line if not _question_known else ""
	_letter_said = true
	_doel.call("say_next", line, "", seconds)


## The next question about dots, when only those are left ({}: not yet).
func _next_dot_ask() -> Dictionary:
	_dot_ask = []
	if dot_asks.is_empty() or rounds_total - _round >= dot_asks.size():
		return {}
	_dot_ask = dot_asks.pop_front()
	var those: Array[String] = []
	those.assign(_dot_ask.slice(1))
	those.shuffle()
	return {"correct": str(_dot_ask[1]), "choices": those}


func _make_question(count: int) -> Dictionary:
	var correct_id: String = _pick_correct()
	var choices: Array[String] = [correct_id]
	if count > 1 and randf() < Support.ALIKE[_help]:   # (where there is room for one letter only, it is the right one)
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
	if not just.is_empty():
		return str(just[(_round - 1) % just.size()])
	if _pool.size() == 2:      # (of two never strictly in turn: "now the other one" would always be right. Three times running the same one never comes)
		var same: bool = _recent.size() == 2 and _recent[0] == _recent[1]
		var one: String = _pool[1 - _pool.find(_recent[0])] if same else str(_pool.pick_random())
		_recent.append(one)
		if _recent.size() > 2:
			_recent.pop_front()
		return one
	var picked: String = Mastery.pick(_pool if not known_only else MissionSession.fresh(_pool), _recent)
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
		_current = {}
		await ListenManager.speech.quiet(7.0)      # (the last word is heard to its end before the next part comes)
		if not is_inside_tree() or is_queued_for_deletion():
			return
		finished.emit({"stars": stars, "mistakes": _mistakes, "hints": _hints_total, "rounds": _round, "slips": _slips, "helped": helped_rounds, "replays": replays})
		queue_free()
		return
	_show_end_panel(stars)


# =============================================================================
# Header and end card
# =============================================================================

func _build_header() -> void:
	_edge_top = _edge("Top")
	_edge_left = _edge("Left")
	_edge_right = _edge("Right")
	_edge_top.add_child(GameFrame.ribbon(frame_title if not frame_title.is_empty() else game_title, GameFrame.level if not frame_steps.is_empty() else 0))
	if not frame_steps.is_empty():
		var steps := GameFrame.steps_row()
		_edge_top.add_child(steps)
		GameFrame.fill_steps(steps, frame_steps, frame_step)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_close)
	_edge_left.add_child(back)
	var home: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	home.name = "Close"
	home.position = Vector2(1478, 18)
	home.pressed.connect(_go_home)
	_edge_right.add_child(home)

	# What to do, and hear it again.
	_again = GameFrame.TaskPill.new().setup(str(GameFrame.TASKS.get(activity_id, game_title)), self)
	_again.name = "Again"
	_again.position = _pill_place(_again.size)
	_again.pressed.connect(func() -> void:
		replays += 1
		ListenManager.speech.hush()
		_doel.call("hush")
		_at_work()
		if is_instance_valid(_first_hand) and _first_hand.part() == 0:
			_first_hand.go_on()
		_say_current())
	_again.scale = Vector2.ONE * _pill_size()
	(_root if _pill_hangs() else _edge_top).add_child(_again)

	_name_hint = make_bangla_label("", 40, COL_DARK_GREEN)
	_name_hint.position = Vector2(600, 306)
	_name_hint.size = Vector2(400, 60)
	_name_hint.add_theme_stylebox_override("normal", make_style(Color(1, 0.98, 0.9, 0.9), Color(0, 0, 0, 0), 0, 20))
	_name_hint.visible = false
	_root.add_child(_name_hint)


## Other words on the pill (a game with two kinds of questions).
func _retask(text: String) -> void:
	if _again:
		_again.call("say", text)


## One side of the screen: what stands there goes out with it on wide and tall screens.
func _edge(edge_name: String) -> Control:
	var edge := Control.new()
	edge.name = edge_name
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(edge)
	return edge


func _pill_size() -> float:
	return 1.0


## The pill hangs on something of the game (a sign) and does not go up with the ribbon.
func _pill_hangs() -> bool:
	return false


## Under the steps, in the middle; without steps it moves up.
func _pill_place(box: Vector2) -> Vector2:
	return Vector2(800.0 - box.x * 0.5, 208.0 if not frame_steps.is_empty() else 134.0)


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
	_leave(closed)


## Home from a mission; where nobody listens to that, simply back.
func _go_home() -> void:
	_leave(home_requested if not home_requested.get_connections().is_empty() else closed)


func _leave(where: Signal) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	ListenManager.speech.hush()
	# Counts from an unfinished game still help the garden and the report.
	ListenManager.record_letter_results(_results)
	_results = {}
	where.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


# =============================================================================
# Helpers (also used by the games)
# =============================================================================

## The game's place in 3D behind everything (see StagePresets): [stage, place].
func _place_stage(kind: String) -> Array:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	_scene3d = stage
	return [stage, load("res://scripts/learning/stage/stage_presets.gd").build(stage, kind)]


## Doel in the place, at the lower left, instead of the drawn one.
func _seat_doel(stage: Control, at: Vector2 = Vector2(120, 720), size: float = 3.4) -> Node3D:
	_doel3d = stage.call("add_doel", stage.call("ground_point", at, 0.05), size, -0.7)
	_doel.call("set_home", at + Vector2(0, 40))
	return _doel3d


## A wooden board of the village kit that stands so that its writing side fills
## just this part of the board: "letter_board" (cream) or "board_stand" (green).
func _stand_board(stage: Control, kind: String, side: Rect2, metres: float = 5.0) -> Node3D:
	var model: Array = {"letter_board": [Vector2(0.98, 0.76), Vector3(0.0, 1.10, 0.06)], "board_stand": [Vector2(1.88, 0.95), Vector3(0.0, 1.22, 0.05)]}[kind]
	var k := float(stage.call("metres_of", 1.0, metres))
	var scale := Vector3(side.size.x * k / (model[0] as Vector2).x, side.size.y * k / (model[0] as Vector2).y, 1.0)
	scale.z = minf(scale.x, scale.y)
	var node := stage.call("add_village", kind, Vector3.ZERO, 1.0, 0.0) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var turn := Basis(stage.camera.global_basis.x, stage.camera.global_basis.y, stage.camera.global_basis.z) * Basis.from_scale(scale)
	node.transform = Transform3D(turn, (stage.call("before", side.get_center(), metres) as Vector3) - turn * (model[1] as Vector3))
	node.set_meta("moves", true)
	return node


var _doel3d: Node3D
var _child3d: Node3D       # the hero looking on, where a game has no part for it


## The child's own hero stands at the right and shares the game.
func _stand_child(here: Array, at: Vector2 = Vector2(1478, 822), size: float = 1.25) -> void:
	_child3d = (here[1] as Node3D).call("add_hero", (here[0] as Control).call("ground_point", at), -0.55, size)


## Joy over a right answer: small golden stars from there, the hero claps, Doel beats her wings.
func _joy_at(at: Vector2) -> void:
	for k in 12:
		var star := Kit.pic("star", Vector2(38, 38), at - Vector2(19, 19))
		star.pivot_offset = Vector2(19, 19)
		star.scale = Vector2.ONE * 0.3
		_root.add_child(star)
		var a := TAU * (float(k) + randf() * 0.6) / 12.0
		var way := Vector2(cos(a), sin(a) * 0.8 - 0.35) * randf_range(130.0, 230.0)
		var fly := star.create_tween().set_parallel(true)
		fly.tween_property(star, "position", star.position + way, 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		fly.tween_property(star, "scale", Vector2.ONE * randf_range(0.7, 1.15), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		fly.tween_property(star, "rotation", randf_range(-2.4, 2.4), 0.95)
		fly.tween_property(star, "modulate:a", 0.0, 0.35).set_delay(0.62)
		fly.chain().tween_callback(star.queue_free)
	if _child3d and _scene3d:
		_scene3d.call("act", _child3d, "Celebrate", 1.5)
	if _doel3d and _scene3d:
		_scene3d.call("act", _doel3d, "WingCelebrate", 1.0)


var _along: Array = []   # [button, model, metres before the camera, size, where on the button, turn]


## A 3D model that goes wherever a button goes (a firefly with its letter), as large
## as `wide` of its own metres are `px` on the board; it is gone with the button.
func _bring_along(button: Control, model: Node3D, metres: float, px: float, at: Vector2, turn: Basis = Basis.IDENTITY) -> void:
	_along.append([button, model, metres, px, at, turn])
	_tick_along()


func _tick_along() -> void:
	for i in range(_along.size() - 1, -1, -1):
		var one: Array = _along[i]
		if not is_instance_valid(one[0]) or (one[0] as Node).is_queued_for_deletion():
			if is_instance_valid(one[1]):
				(one[1] as Node).queue_free()
			_along.remove_at(i)
			continue
		var button := one[0] as Control
		var model := one[1] as Node3D
		var at := button.position + button.pivot_offset + ((one[4] as Vector2) - button.pivot_offset).rotated(button.rotation) * button.scale
		model.visible = button.visible and button.modulate.a > 0.12
		model.transform = Transform3D(_scene3d.camera.global_basis * Basis(Vector3.BACK, -button.rotation) * (one[5] as Basis) * Basis.from_scale(Vector3.ONE * maxf(0.001, float(_scene3d.call("metres_of", float(one[3]), float(one[2]))) * button.scale.x)), _scene3d.call("before", at, one[2]))


## The whole picture lies so many pixels lower: room for what stands at the top.
static func lowered(view: Array, px: float) -> Array:
	var from: Vector3 = view[0]
	var way := (view[1] as Vector3) - from
	return [from, from + way.rotated(way.cross(Vector3.UP).normalized(), atan(px * tan(deg_to_rad(float(view[2])) * 0.5) / 450.0)), view[2]]


var _scene3d: Control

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


const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")


## A letter as large as its room allows, measured by its ink with all its marks,
## and with the ink in the middle of `spot` (a font's line is much taller).
func make_letter(text: String, spot: Vector2, room: Vector2, color: Color = Kit.INK) -> Label:
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var ink := LessonCard.ink_of(font, text, 100)
	# (Alif beside kaf keeps its measure. Steps of six: a font keeps a picture of every size.)
	var big := clampf(100.0 * minf(room.x / maxf(1.0, ink.size.x), room.y / maxf(1.0, ink.size.y)), 24.0, room.y * 1.12)
	big = maxf(24.0, floorf(big / 6.0) * 6.0)
	var label := Label.new()
	label.name = "Letter"
	label.text = text
	label.text_direction = Control.TEXT_DIRECTION_RTL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", int(big))
	label.add_theme_color_override("font_color", color)
	label.position = spot - ink.get_center() * big / 100.0
	label.set_meta("ink", Rect2(spot - ink.size * big / 200.0, ink.size * big / 100.0))
	return label


## A joined shape (بـ ـبـ) is wider than a lone letter: it is drawn a
## little smaller, the same in both directions, so it stays inside its
## bubble or card and is never squeezed.
static func fit_arabic_size(text: String, size: int, max_width_ratio: float = 1.25) -> int:
	if text.length() <= 1 or text.contains(" "):
		return size
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	var width := font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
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
	return Lang.fit(label)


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
	return Lang.num(value)
