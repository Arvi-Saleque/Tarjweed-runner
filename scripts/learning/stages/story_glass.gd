extends "res://scripts/learning/stages/story_who.gd"
## StoryGlass - the floor of glass (level 1.17): Surah an-Naml, ayah 44, where the story of the queen of Saba ends. It begins
## at the little fountain of the fair. Then a hall whose floor looks like water: the child is asked what it thinks,
## water or glass. Both are welcome, nothing is counted; then the eye goes to the side and sees the glass over the water.
## Nobody is in the hall.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Hall = preload("res://scripts/learning/stage/quiet_hall.gd")
const FOUNT := Vector3(1.0, 0.0, -2.2)
const FAR := [Vector3(-1.4, 3.0, 7.4), Vector3(0.8, 1.6, -6.0), 46.0]
const NEAR_FOUNT := [Vector3(0.6, 2.7, 2.2), Vector3(0.9, 0.35, -2.3), 42.0]
const FRONT := [Vector3(0.0, 2.7, 9.6), Vector3(0.0, 1.0, -0.6), 44.0]
const LOW := [Vector3(-0.8, 1.15, 7.4), Vector3(0.0, 0.75, -0.4), 44.0]
const SIDE := [Vector3(5.6, 1.15, 8.0), Vector3(1.6, -0.10, 3.4), 40.0]

var _fair_stage: Control
var _fair: Node3D
var _hero: Node3D
var _guess: int = -1
signal _guessed


func _build() -> void:
	questions = []
	views = {"far": FRONT, "side": SIDE, "hall": [Vector3(1.6, 2.5, 9.2), Vector3(0.0, 1.5, -1.0), 46.0], "sky": [Vector3(0.0, 3.0, 9.8), Vector3(0.0, 1.9, -1.4), 46.0], "water": [Vector3(0.0, 3.0, 9.8), Vector3(0.0, 1.9, -1.4), 46.0]}
	tale = [[], ["glass_1", 7.0, "side", "hall"], ["glass_2", 8.0, "hall", "sky"], ["glass_learn", 3.4, "sky", "water", "দোয়েল"]]
	super._build()


func _land(stage: Control) -> void:
	Hall.build(stage, "glass")


func _first_place() -> void:
	_fair_stage = _stage()
	Fair.bare = Rect2(-3.0, -4.6, 8.0, 7.0)
	_fair = Fair.build(_fair_stage)
	Fair.bare = Rect2()
	_fair.call("put", "fountain", FOUNT, 1.0, 0.0, _fair)
	_fair.call("shade", _fair.get_child(_fair.get_child_count() - 1), 3.0)
	_fair_stage.call("add_water", FOUNT + Vector3(0.0, 0.44, 0.0), Vector2(2.2, 2.2), true, Color("2C93A8"), Color("A6E2DE"), false)
	_hero = _fair.call("add_hero", Vector3(-1.0, 0.0, -1.7), 1.0, 1.15)
	_fair_stage.call("add_doel", FOUNT + Vector3(1.25, 0.60, 0.35), 1.6, 2.9)


func _lead_in() -> void:
	_valley_stage.visible = false
	_valley_stage.call("freeze", true)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1120, 420))
	_look(_fair_stage, FAR, NEAR_FOUNT, 4.0)
	await _wait(1.0)
	await _say("s117_open", 5.6)
	if _over:
		return
	await _change(_fair_stage, _valley_stage, Color("EAF7FA"))
	_look(_valley_stage, FRONT, LOW, 5.0)
	await _wait(1.6)
	await _ask_guess()
	if _over:
		return
	_look(_valley_stage, LOW, SIDE, 2.6)
	await _wait(1.0)
	await _say("glass_see", 4.6)


## Water or glass? Whatever is touched, it is found out together.
func _ask_guess() -> void:
	_doel.call("set_home", Vector2(1180, 300))
	_doel.call("say", "glass_ask", "", 3.4)
	var row: Array[Button] = []
	for k in 2:
		var pill: Button = Kit.PillButton.new().setup(["পানি", "কাচ"][k], "green", Vector2(330, 124), 60)
		pill.name = ["Water", "Glass"][k]
		pill.position = Vector2(430.0 + 410.0 * k, 738)
		pill.pressed.connect(func() -> void:
			_guess = k
			_guessed.emit())
		_root.add_child(pill)
		KidUI.pop_in(pill)
		row.append(pill)
	_asking = true
	_cards.clear()
	for k in 2:   # (for the bot, as the cards of a question)
		_cards.append({"button": row[k], "right": true, "say": ["name_water", "name_glass"][k]})
	_read_out(0)
	await _guessed
	_asking = false
	_reads = -1
	AudioManager.play_coin_sound()
	for pill in row:
		if row[_guess] != pill:
			create_tween().tween_property(pill, "modulate:a", 0.0, 0.3)
	await _wait(0.7)
	_cards.clear()
	for pill in row:
		pill.queue_free()


func _end(what: Signal) -> void:
	if not _over and _asking:
		_guess = 0
		_guessed.emit.call_deferred()
	super._end(what)
