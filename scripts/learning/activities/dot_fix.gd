extends "res://scripts/learning/activities/dot_board.gd"
## দোয়েলের ভুল ধরো (level 1.2) - Doel has made a letter on the board herself and asks whether it is the one
## that is heard. Twice she has put the wrong dots: the child says so and sets them right.
## A yes or no may be luck, so these answers count as practice only.

var _judging: bool = false
var _shown: String = ""
var _yes: Button
var _no: Button


func _ready() -> void:
	skill = Mastery.SKILL_PRACTICE
	super._ready()
	game_title = "দোয়েলের ভুল ধরো"
	rounds_total = 3 if just.is_empty() else just.size()


func _build_scene() -> void:
	super._build_scene()
	_yes = Kit.PillButton.new().setup("ঠিক", "green", Vector2(300, 122), 56, "s_check")
	_no = Kit.PillButton.new().setup("ভুল", "red", Vector2(300, 122), 56, "s_cross")
	_yes.name = "Yes"
	_no.name = "No"
	_yes.position = Vector2(490, 738)
	_no.position = Vector2(830, 738)
	_yes.pressed.connect(_judge.bind(true))
	_no.pressed.connect(_judge.bind(false))
	_root.add_child(_yes)
	_root.add_child(_no)


var _bag: Array[String] = []


func _pick_correct() -> String:
	if not just.is_empty():
		return super()
	if _bag.is_empty():
		_bag = _pool.duplicate()
		_bag.shuffle()
	return _bag.pop_back()


## The second one is right: else "wrong" would always be the answer.
func _start_round(question: Dictionary) -> void:
	var correct := str(question["correct"])
	_shown = correct
	if _round % 2 == 1:
		var others := _family(correct).filter(func(id: String) -> bool: return id != correct and _pool.has(id))
		_shown = others.pick_random()
	super._start_round(question)
	_lay(_shown)
	_ask_now(true)
	_doel.call("say", "fix_ask", "", 2.6)
	_retask("ঠিক, না ভুল?")


func _ask_now(on: bool) -> void:
	_judging = on
	_yes.visible = on
	_no.visible = on
	_ok.visible = not on
	_tray.visible = not on
	for gem in _gems:   # (nothing may lie over the two buttons)
		(gem["button"] as Button).visible = not on
		(gem["node"] as Node3D).visible = not on or str(gem["zone"]) != ""


func _judge(yes: bool) -> void:
	if not _judging or _round_locked or _too_early():
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var correct := str(_current["correct"])
	var good := _shown == correct
	if yes != good:
		_answer("dots:judge")
		stage.call("act", _doel3d, "Think", 1.2)
		return
	_ask_now(false)
	if good:
		_ok.visible = false
		_answer(correct)
		_complete()
		return
	stage.call("act", _doel3d, "Surprise", 1.4)
	_doel.call("say", "fix_help", "", 4.0)
	_retask("নুকতা ঠিক করে দাও")
	_still = 0.0
	_round_misses = 0
	_say_current.call_deferred()


func _give_hint() -> void:
	if not _judging:
		super._give_hint()
		return
	if _round_locked:
		return
	_round_hinted = true
	_hints_total += 1
	KidUI.breathe(_yes if _shown == str(_current["correct"]) else _no, 0.06, 1.0)


func _on_gem(event: InputEvent, i: int) -> void:
	if not _judging:
		super._on_gem(event, i)


func _draw_hand(ci: Control, t: float) -> void:
	if not _judging:
		super._draw_hand(ci, t)


func _avoid_controls() -> Array[Control]:
	return [_press, _ok, _yes, _no] as Array[Control]
