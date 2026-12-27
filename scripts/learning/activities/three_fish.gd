extends "res://scripts/learning/activities/fishing.gd"
## পুকুরের তিন মাছ (stage 1.3) - the fishing game with a beginning and a kind end.
## First the fish show their letters: touched, one leaps up close, its letter
## grows and is heard, and it dives again. Then six rounds, each letter twice;
## colour, place and letter change every time. What is caught is let go again.

var _meeting: bool = true
var _met: Array[bool] = []
var _order: Array[String] = []
var _busy: int = -1


func _ready() -> void:
	super._ready()
	game_title = "পুকুরের তিন মাছ"
	rounds_total = AgePreset.rounds_for(_pool.size())
	if _basket:
		_basket.visible = false


func _next_round() -> void:
	if not _meeting:
		super._next_round()
		return
	_met.resize(_pool.size())
	_met.fill(false)
	_doel.call("say", "fish_meet", "", 4.6)
	_retask("মাছ ছুঁয়ে শোনো")
	_round_locked = true   # (no line is cast yet)
	_start_round({"correct": "", "choices": _pool.duplicate()})
	_root.move_child(_doel, _root.get_child_count() - 1)


## Each letter twice, never the same one twice running.
func _pick_correct() -> String:
	if _order.is_empty():
		for tries in 20:
			_order.assign(_pool + _pool)
			_order.shuffle()
			var twins := false
			for i in _order.size() - 1:
				twins = twins or _order[i] == _order[i + 1]
			if not twins:
				break
	return _order.pop_front()


func _choice_count() -> int:
	return _pool.size()


## The last ones by their dots, not by their names.
func _make_question(count: int) -> Dictionary:
	var first := _dot_ask.is_empty()
	var out := _next_dot_ask()
	if out.is_empty():
		return super._make_question(count)
	skill = Mastery.SKILL_VISUAL
	if first:
		_doel.call("say", "fish_dots", "", 3.4)
		_retask("নুকতা দেখে মাছ ধরো")
	return out


func _on_item_pressed(index: int) -> void:
	if _meeting:
		_show(index)
	else:
		super._on_item_pressed(index)


## Up out of the water, close to the child: the letter is large and is heard.
func _show(index: int) -> void:
	if _busy >= 0 or index < 0 or index >= _things.size():
		return
	_busy = index
	_doel.call("hush")
	var fish := _things[index]
	var id := _item_ids[index]
	var from := fish.position
	var near := Vector3(1.1, 1.75, 3.1)
	_swim[index]["hold"] = true
	_swim[index]["sway"] = 1.8
	splash(Vector3(from.x, WATER, from.z), 1.1)
	_sound("splash_small")
	_root.move_child(_items[index], _root.get_child_count() - 1)
	var up := create_tween()
	up.tween_method(func(f: float) -> void:
		fish.position = from.lerp(near, f) + Vector3(0.0, 0.8 * sin(PI * f), 0.0)
		fish.rotation.z = 0.5 * sin(PI * f), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	up.parallel().tween_property(_items[index], "scale", Vector2.ONE * 1.75, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_callback(func() -> void:
		ListenManager.play_letter_sound(id)
		sparkle(near + Vector3(0.0, 0.3, 0.3)))
	up.tween_interval(1.9)
	up.tween_method(func(f: float) -> void:
		fish.position = near.lerp(from, f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0)
		fish.rotation.z = -0.5 * sin(PI * f), 0.0, 1.0, 0.55).set_trans(Tween.TRANS_SINE)
	up.parallel().tween_property(_items[index], "scale", Vector2.ONE, 0.5)
	up.tween_callback(func() -> void:
		splash(Vector3(from.x, WATER, from.z), 0.9)
		_sound("plop")
		_swim[index]["hold"] = false
		_swim[index]["sway"] = 1.0
		_met[index] = true
		_busy = -1
		if not _met.has(false):
			_begin_catch())


func _begin_catch() -> void:
	_meeting = false
	_doel.call("say", "fish_catch", "", 3.0)
	_retask("শুনে মাছ ধরো")
	super._next_round()


var _told: bool = false


func _finish() -> void:
	if not _told:
		_told = true
		await tell_words(["samak", "ma"])
	if is_inside_tree():
		super._finish()


## Not into a basket: a friendly throw, and it swims away.
func _to_basket(f: float, fish: Node3D) -> void:
	if not is_instance_valid(fish):
		return
	_proud = 1.0 - smoothstep(0.2, 1.0, f)
	if _held_letter >= 0 and _held_letter < _items.size():
		_items[_held_letter].modulate.a = 1.0 - f
	var to := Vector3(0.6, WATER - 0.3, 0.6)
	fish.position = _pride().lerp(to, f) + Vector3(0.0, 1.3 * sin(PI * f), 0.0)
	fish.rotation.x = -0.9 + 2.3 * f
	fish.scale = Vector3.ONE * lerpf(0.62, 0.9, f)


func _land_in_basket(fish: Node3D) -> void:
	_held_letter = -1
	_proud = 0.0
	splash(Vector3(0.6, WATER, 0.6), 1.2)
	_sound("splash")
	if is_instance_valid(fish):
		fish.visible = false


## A hand on the first fish, until one has been touched.
func _process(delta: float) -> void:
	super._process(delta)
	if _meeting and _doel and not _items.is_empty():
		if _met.count(true) == 0 and _busy < 0 and _clock > 4.0:
			if _hand == null:
				_hand = Control.new()
				_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_hand.draw.connect(func() -> void:
					preload("res://scripts/ui/hand_art.gd").draw_ripple(_hand, Vector2.ZERO, fmod(_clock * 0.9, 1.0), 1.5)
					preload("res://scripts/ui/hand_art.gd").draw(_hand, Vector2(6, 16.0 * absf(sin(_clock * 3.0))), 1.0, 1.0, 0.0))
				_root.add_child(_hand)
			_hand.position = _items[0].position + _items[0].size * 0.5
			_hand.queue_redraw()
		elif _hand:
			_hand.visible = false


var _hand: Control


func _teaches_itself() -> bool:
	return true   # (its own hand is on the first fish)
