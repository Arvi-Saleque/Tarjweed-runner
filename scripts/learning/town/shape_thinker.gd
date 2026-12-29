extends "res://scripts/learning/town/shape_build.gd"
## উত্তর দেওয়ার যন্ত্র (2.22) - today the machine answers and the child is the judge. A letter stands in the right window, in the left one the machine lets a face jump up and
## claims it is that letter's. Green: it is right; red: it is wrong, and then the child gives it the right one. Right and wrong come in no order.

const MACHINE := preload("res://assets/premium/ui/play/T_TownThinker.webp")
const RIGHT_AT := Vector2(1032, 412)
const LEFT_AT := Vector2(628, 412)

var _yes: Button
var _no: Button
var _claims: Array = []                 # for each round the face the machine shows
var _said: Tile
var _fixing := false
var _t := 0.0


func _ready() -> void:
	game_title = "যন্ত্র কি ঠিক বলছে?"
	rounds = 6
	kinds = ["room"]
	answer_size = Vector2(140, 140)
	show_at = Vector2(-900, 0)
	fixed_places = true
	super._ready()
	var wrong := [true, false, true, true, false, false]
	wrong.shuffle()
	for i in rounds:
		var item := str(_plan[i][1])
		var other := brothers(ListenManager.base_id(item)).filter(func(l: String) -> bool: return ListenManager.real_forms(l).has(ListenManager.form_of(item)))
		_claims.append(ListenManager.form_item(other[0], ListenManager.form_of(item)) if wrong[i] and not other.is_empty() else item)


func _build_board() -> void:
	add_picture(MACHINE, Rect2(388, 214, 884, 481))
	_yes = Kit.RoundButton.new().setup("green", 118.0, "s_check", 0.62)
	_no = Kit.RoundButton.new().setup("red", 118.0, "s_cross", 0.62)
	_yes.position = Vector2(975 - 59, 617 - 59)
	_no.position = Vector2(685 - 59, 617 - 59)
	_yes.name = "Yes"
	_no.name = "No"
	_yes.pressed.connect(_judge.bind(true))
	_no.pressed.connect(_judge.bind(false))
	board.add_child(_yes)
	board.add_child(_no)


func _start_round(question: Dictionary) -> void:
	super(question)
	_fixing = false
	var item := str(question["correct"])
	for tile in _answers:                    # (only when the machine was wrong does the child choose)
		tile.visible = false
		tile.carries = false
	if is_instance_valid(_said):
		_said.queue_free()
	if is_instance_valid(_face):
		_face.queue_free()
	_face = new_tile(ListenManager.base_id(item), RIGHT_AT, 178.0)
	_face.still = true
	_face.hop()
	_said = new_tile(_claims[_round - 1], LEFT_AT, 178.0)
	_said.still = true
	_said.scale = Vector2(1.0, 0.05)
	var up := create_tween()
	up.tween_interval(0.5)
	up.tween_property(_said, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_retask("যন্ত্র কি ঠিক বলছে?")


func _ask_again() -> void:
	if _fixing:
		super()
	else:
		ask("sh_think" if _round == 1 and not _round_missed else "sh_think_more", ListenManager.base_id(str(_current["correct"])), 3.4)


func _judge(says: bool) -> void:
	if _busy or _round_locked or _fixing:
		return
	var item := str(_current["correct"])
	var is_so: bool = _claims[_round - 1] == item
	if says != is_so:
		mark(item, false, _claims[_round - 1], "name", Skills.ERROR)
		(_yes if says else _no).pivot_offset = Vector2(59, 59)
		var shake := create_tween()
		for a: float in [0.12, -0.12, 0.0]:
			shake.tween_property(_yes if says else _no, "rotation", a, 0.08)
		name_it(_claims[_round - 1])
		_doel.call("say", dots_line(), "", 2.6)
		return
	if is_so:
		mark(item, true, "", "", Skills.PRACTICE)      # (yes to what is right: half a guess)
		_well(item, LEFT_AT)
		return
	_fixing = true
	AudioManager.play_ui_sound(AudioManager.ui_release)
	_said.shake()
	create_tween().tween_property(_said, "modulate:a", 0.0, 0.5).set_delay(0.4)
	_retask("যন্ত্রকে ঠিকটা দেখাও")
	_doel.call("say", "sh_think_fix", "", 2.4)
	for i in _answers.size():
		_answers[i].put(Vector2(830.0 + 210.0 * (1 - i), 796.0))
		_answers[i].visible = true
		_answers[i].hop()


func _answer_tile(tile: Tile) -> void:
	if _fixing:
		super(tile)


func _grow(_i: int, from: Vector2) -> void:
	hold = true
	var item := str(_current["correct"])
	send(item, from, LEFT_AT, 1.2, func(tile: Tile) -> void:
		create_tween().tween_property(tile, "modulate:a", 0.0, 0.3).set_delay(1.4).finished.connect(tile.queue_free)
		AudioManager.play_impact()
		_after(LEFT_AT))


func _well(item: String, at: Vector2) -> void:
	_round_locked = true
	_built += 1
	_doel.call("hide_help")
	name_it(item)
	_said.hop()
	_after(at)


func _after(at: Vector2) -> void:
	joy(at)
	var last := _round == rounds_total
	if last:
		_doel.call("say_next", "sh_think_done", "", 3.0)
	var on := create_tween()
	on.tween_interval(3.4 if last else 1.7)
	on.tween_callback(_round_done)


func right_move() -> Array:
	if _busy or _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	if _fixing:
		return super()
	var to := _yes if _claims[_round - 1] == str(_current["correct"]) else _no
	return ["tap", to.position + to.size * 0.5, Vector2.ZERO]
