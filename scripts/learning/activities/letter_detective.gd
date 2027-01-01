extends "res://scripts/ui/mini_games/mini_game.gd"
## হরফের গোয়েন্দা (level 1.20) - at a table in the child's own reading room small differences are looked for: under a large glass the
## one card among five that is another; the spot where two letters differ; the letter a witness tells of; and cards under
## leaves that are first drawn aside, then asked for by name. What this child mixes up comes first (Mastery). For every
## riddle a golden star is laid on the table.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Room = preload("res://scripts/learning/stage/reading_room.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const LetterDots = preload("res://scripts/learning/activities/letter_dots.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const VIEW := [Vector3(0.0, 3.05, 6.3), Vector3(0.0, 1.55, 0.4), 44.0]
## Two that differ only by dots: [without or fewer, more].
const TWINS := [["12_sin", "13_shin"], ["14_sad", "15_dad"], ["16_taa", "17_zaa"], ["18_ain", "19_ghain"], ["08_dal", "09_dhal"], ["10_ra", "11_zay"], ["06_hha", "07_kha"], ["06_hha", "05_jim"], ["05_jim", "07_kha"], ["03_ta", "04_tha"], ["02_ba", "03_ta"]]
const MARKS := {"02_ba": "1b", "03_ta": "2a", "04_tha": "3a", "05_jim": "1b", "06_hha": "none", "07_kha": "1a", "08_dal": "none", "09_dhal": "1a", "10_ra": "none", "11_zay": "1a", "12_sin": "none", "13_shin": "3a", "14_sad": "none", "15_dad": "1a", "16_taa": "none", "17_zaa": "1a", "18_ain": "none", "19_ghain": "1a", "20_fa": "1a", "21_qaf": "2a", "25_nun": "1a", "28_ya": "2b"}
const KINDS := ["odd", "spot", "spot", "witness", "witness", "hidden"]

var stage: Control
var place: Node3D
var _hero: Node3D
var _cards: Array[Dictionary] = []     # {id, node, button, own, leaf}
var _glass: Node3D
var _glass_at := Vector2(800, 900)     # where the finger holds it
var _looked: bool = false
var _pairs: Array = []
var _told: Array[String] = []          # who the witnesses are
var _spot: Vector3                     # where the two letters differ
var _board: Control
var _busy: bool = false
var _still: float = 0.0
var _held: int = -1
var _grip := Vector2.ZERO


class Board extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_board", self, t)


func _ready() -> void:
	game_title = "হরফের গোয়েন্দা"
	rounds_total = KINDS.size()
	_pairs = TWINS.duplicate(true)
	_pairs.shuffle()
	_pairs.sort_custom(func(a: Array, b: Array) -> bool: return _need(a) > _need(b))
	var some: Array = MARKS.keys()
	some.shuffle()
	some.sort_custom(func(a: String, b: String) -> bool: return Mastery.score(a) < Mastery.score(b))
	for id: String in some:                # (the two witnesses tell of different things)
		if _told.is_empty() or (_told.size() == 1 and MARKS[_told[0]] != MARKS[id]):
			_told.append(id)
	super._ready()


## How much a pair needs to be looked at: mixed up by this child, or little known.
static func _need(pair: Array) -> float:
	var out := 0.0
	for k in 2:
		out += 100.0 - Mastery.score(pair[k])
		var conf: Variant = Mastery.get_record(pair[k]).get("conf", {})
		if conf is Dictionary:
			out += 60.0 * float((conf as Dictionary).get(pair[1 - k], 0))
	return out


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Room.build(stage, true)
	place.get("life").call("ready_up")
	var table: Node3D = place.call("put", "low_table", Vector3(0.0, 0.0, 1.55), 1.0, 0.0, place)
	table.scale = Vector3(3.05, 1.16, 1.75)
	place.call("put", "kid_book", Vector3(2.15, 0.94, 1.25), 1.5, 0.4, place)
	place.call("put", "lamp_glass", Vector3(-2.2, 1.12, 1.15), 1.5, 0.3, place)
	place.call("add_glow", Vector3(-2.2, 1.12, 1.25), Vector2(1.5, 1.5), Color(1.0, 0.80, 0.42, 0.7), false, place)
	_hero = place.call("add_hero", Vector3(-3.3, 0.0, 1.5), 0.7, 1.12)
	_doel3d = stage.call("add_doel", Vector3(2.75, 0.0, 2.7), 1.7, 2.7)
	_glass = place.call("put", "magnifier", Vector3(1.6, 0.96, 2.2), 1.9, 0.0, place)
	_glass.visible = false
	stage.callv("look", VIEW)
	_scene3d = stage
	_child3d = _hero
	_board = Board.new()
	_board.set("game", self)
	_board.size = BASE_SIZE
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_board)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1640, 345))
		_doel.set("bubble_offset", Vector2(-150, -120))).call_deferred()


func _kind() -> String:
	return KINDS[(_round - 1) % KINDS.size()]


# The riddles -------------------------------------------------------------------

func _make_question(count: int) -> Dictionary:
	match _kind():
		"odd":
			var pair: Array = _pairs[0]
			var other := randi() % 2
			return {"correct": pair[other], "choices": [pair[other], pair[1 - other]]}
		"spot":
			var pair: Array = _pairs[_round - 1]
			return {"correct": pair[1], "choices": pair}
		"witness":
			var who: String = _told[_round - 4]
			var out: Array[String] = [who]
			var others: Array = MARKS.keys()
			others.shuffle()
			# Look-alikes first, but nobody who could say the same of himself.
			others.sort_custom(func(a: String, b: String) -> bool: return int(LetterDots.SHAPES.get(a, [a])[0] == LetterDots.SHAPES.get(who, [who])[0]) > int(LetterDots.SHAPES.get(b, [b])[0] == LetterDots.SHAPES.get(who, [who])[0]))
			for id: String in others:
				if out.size() < 4 and MARKS[id] != MARKS[who] and _fits_choice(id, out):
					out.append(id)
			out.shuffle()
			return {"correct": who, "choices": out}
	return super._make_question(4)


func _start_round(question: Dictionary) -> void:
	_clear()
	_busy = false
	_looked = false
	_still = 0.0
	var kind := _kind()
	asks = {} if kind == "hidden" else {"seen": ""}
	_glass.visible = kind == "odd"
	_glass_at = Vector2(1330, 700)
	var ids: Array = question["choices"]
	match kind:
		"odd":
			_retask("আলাদা কার্ডটা খোঁজো")
			_doel.call("say_next" if _round == 1 else "say", "ld_odd", "", 2.8)
			var where := randi() % 5
			for i in 5:
				_card(str(ids[0] if i == where else ids[1]), Vector3(1.02 * (i - 2), 1.42, 1.75), 0.86, i)
		"spot":
			_retask("পার্থক্যের জায়গায় ছোঁও")
			if _round == 2:
				_doel.call("say", "ld_spot", "", 3.0)
			var first := randi() % 2
			for i in 2:
				var one := _card(str(ids[first if i == 0 else 1 - first]), Vector3(1.35 * (2 * i - 1), 1.86, 1.55), 1.95, i)
				(one["button"] as Button).mouse_filter = Control.MOUSE_FILTER_IGNORE
				if MARKS[one["id"]] != "none":   # (where both have dots, either place is right)
					_mark_spot(one)
		"witness":
			_retask("কথা শুনে হরফ খোঁজো")
			_doel.call("say", "ld_" + str(MARKS[question["correct"]]), "", 3.2)
			for i in ids.size():
				_card(str(ids[i]), Vector3(1.22 * (i - (ids.size() - 1) * 0.5), 1.46, 1.75), 1.02, i)
		"hidden":
			_retask("পাতা সরাও, তারপর নাও")
			_doel.call("say", "ld_hidden", "", 4.4)
			for i in ids.size():
				var one := _card(str(ids[i]), Vector3(1.22 * (i - (ids.size() - 1) * 0.5), 1.46, 1.75), 1.02, i)
				var leaf: Node3D = place.call("put", "leaf_green", (one["own"] as Vector3) + Vector3(-0.60, -0.62, 0.16), 1.0, 0.0, place)
				leaf.scale = Vector3(1.22, 0.72, 1.0)
				one["leaf"] = leaf


func _card(id: String, at: Vector3, size: float, i: int) -> Dictionary:
	var node: Node3D = Letters3D.sign(stage, letter_text(id), size)
	place.add_child(node)
	node.position = at
	node.rotation.x = -0.14
	node.set_meta("full", node.scale)
	node.scale = node.scale * 0.01
	create_tween().tween_property(node, "scale", node.get_meta("full"), 0.4).set_delay(0.07 * i).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	var middle: Vector2 = stage.call("project", at)
	var metre: float = (stage.call("project", at + Vector3.RIGHT) as Vector2).x - middle.x
	button.size = Vector2(1.10, 1.06) * size * metre
	button.position = middle - button.size * 0.5
	_root.add_child(button)
	_root.move_child(button, _board.get_index())
	var one := {"id": id, "node": node, "button": button, "own": at, "leaf": null}
	button.gui_input.connect(func(event: InputEvent) -> void: _on_card(_cards.find(one), event))
	_cards.append(one)
	return one


## Where the letter with more dots has what the other has not.
func _mark_spot(one: Dictionary) -> void:
	var glyph: Node3D = (one["node"] as Node3D).find_child("Letter", true, false)
	var middle := Vector3.ZERO
	var dots: Array = Letters3D.parts(letter_text(one["id"]))["dots"]
	for dot: Array in dots:
		middle += dot[0]
	_spot = glyph.position + middle / maxf(1.0, dots.size()) * glyph.scale   # (in the plate's own measure)
	var button := Button.new()
	button.name = "Spot"
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.size = Vector2(190, 170)
	button.position = (stage.call("project", (one["own"] as Vector3) + Basis(Vector3.RIGHT, -0.14) * _spot * 1.95) as Vector2) - button.size * 0.5
	button.pressed.connect(func() -> void: _choose_spot(true))
	_root.add_child(button)
	_root.move_child(button, _board.get_index())
	one["spot"] = button


func _clear() -> void:
	for one in _cards:
		(one["button"] as Button).queue_free()
		if one.has("spot"):
			(one["spot"] as Button).queue_free()
		(one["node"] as Node3D).queue_free()
		if one["leaf"]:
			(one["leaf"] as Node3D).queue_free()
	_cards.clear()
	_held = -1


# The finger --------------------------------------------------------------------

func _on_card(i: int, event: InputEvent) -> void:
	if i < 0 or _busy:
		return
	var one := _cards[i]
	var button: Button = one["button"]
	if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		var at := button.position + (event as InputEventMouseMotion).position
		if _kind() == "odd":               # the glass goes with the finger
			_glass_at = at
			_looked = true
			_still = 0.0
		elif _held == i and one["leaf"] and (event as InputEventMouseMotion).position.distance_to(_grip) > 60.0:
			_lift(one)
		return
	if not event is InputEventMouseButton or (event as InputEventMouseButton).button_index != MOUSE_BUTTON_LEFT:
		return
	if (event as InputEventMouseButton).pressed:
		_held = i
		_grip = (event as InputEventMouseButton).position
		return
	var moved := (event as InputEventMouseButton).position.distance_to(_grip)
	var was := _held
	_held = -1
	if was != i or moved > 60.0:
		return
	if _kind() == "odd" and _glass_at.distance_to(button.position + button.size * 0.5) > button.size.x * 0.6:
		_glass_at = button.position + button.size * 0.5   # the first touch brings the glass, the next one chooses
		_looked = true
		_still = 0.0
		return
	if one["leaf"]:
		_lift(one)
		return
	if _kind() == "hidden" and _cards.any(func(other: Dictionary) -> bool: return other["leaf"] != null):
		return                             # (nobody answers before every card has been seen)
	_choose(i)


func _lift(one: Dictionary) -> void:
	var leaf: Node3D = one["leaf"]
	one["leaf"] = null
	_still = 0.0
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/wind_puff.ogg"), 0.3)
	var away := create_tween().set_parallel()
	away.tween_property(leaf, "position", leaf.position + Vector3(0.4, -0.7, 1.2), 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	away.tween_property(leaf, "rotation", Vector3(-1.2, 0.4, -0.9), 0.5)
	away.chain().tween_callback(leaf.queue_free)
	if not _cards.any(func(other: Dictionary) -> bool: return other["leaf"] != null):
		get_tree().create_timer(0.5).timeout.connect(_say_current)   # now its name


func _say_current() -> void:
	if _kind() == "hidden" and _cards.any(func(one: Dictionary) -> bool: return one["leaf"] != null):
		_name_hint.visible = false
		return
	if _kind() == "witness" and _round_misses > 0:
		_doel.call("say_next", "ld_" + str(MARKS[_current["correct"]]), "", 3.0)
		return
	super._say_current()


func _choose(i: int) -> void:
	if _round_locked or _too_early() or _kind() == "spot":
		return
	var one := _cards[i]
	if not _answer(str(one["id"])):
		_shake(one["node"])
		return
	_solved(one["node"])


func _choose_spot(right: bool) -> void:
	if _round_locked or _busy or not right:
		return
	if _answer(str(_current["correct"])):
		for one in _cards:
			if one["id"] == _current["correct"]:
				_solved(one["node"])


func _shake(node: Node3D) -> void:
	var no := create_tween()
	for a: float in [0.16, -0.13, 0.07, 0.0]:
		no.tween_property(node, "rotation:z", a, 0.1)


## A golden star for the table.
func _solved(node: Node3D) -> void:
	_busy = true
	ListenManager.play_letter_sound(str(_current["correct"]))
	stage.call("act", _hero, "Celebrate", 1.4)
	place.call("sparkle", node.position + Vector3(0.0, 0.2, 0.3), 24)
	create_tween().tween_property(node, "scale", (node.get_meta("full") as Vector3) * 1.14, 0.3).set_trans(Tween.TRANS_BACK)
	var star: Node3D = place.call("put", "gold_star", node.position + Vector3(0.0, 0.3, 0.4), 0.9, 0.0, place)
	var from := star.position
	var to := Vector3(-1.25 + 0.5 * (_round - 1), 1.02, 2.30)
	var lay := create_tween()
	lay.tween_interval(0.5)
	lay.tween_method(func(f: float) -> void:
		star.position = from.lerp(to, f) + Vector3(0.0, 0.5 * sin(PI * f), 0.0)
		star.scale = Vector3.ONE * lerpf(0.9, 0.56, f)
		star.rotation = Vector3(-0.9 * f, TAU * f, 0.0), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
	if _round >= rounds_total:
		lay.tween_callback(func() -> void: _doel.call("say", "ld_done", "", 3.2))
		lay.tween_interval(3.0)
	else:
		lay.tween_interval(0.5)
	lay.tween_callback(_round_done)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	if _glass == null or not _glass.visible or _busy:
		return
	var at: Vector3 = stage.call("before", _glass_at + Vector2(0, 60), 3.9)
	_glass.position = _glass.position.lerp(at, minf(1.0, delta * 12.0))
	_glass.rotation.x = -0.35
	for one in _cards:                     # what lies under the glass grows
		var button: Button = one["button"]
		var near := clampf(1.0 - _glass_at.distance_to(button.position + button.size * 0.5) / (button.size.x * 0.75), 0.0, 1.0) if _looked else 0.0
		var node: Node3D = one["node"]
		if node.scale.x > (node.get_meta("full") as Vector3).x * 0.95:
			node.scale = node.scale.lerp((node.get_meta("full") as Vector3) * (1.0 + 0.42 * near), minf(1.0, delta * 10.0))
		node.position = (one["own"] as Vector3) + Vector3(0.0, 0.10 * near, 0.35 * near)


func _draw_board(ci: Control, t: float) -> void:
	if _busy or _round_locked or _still < 2.6:
		return
	if _kind() == "odd" and not _looked:
		var f := 0.5 + 0.5 * sin(t * 1.4)
		HandArt.draw(ci, Vector2(lerpf(480.0, 1120.0, f), 640.0), 1.0, 1.0, 0.0)
	elif _kind() == "hidden":
		for one in _cards:
			if one["leaf"]:
				var button: Button = one["button"]
				var f := fmod(t * 0.7, 1.0)
				HandArt.draw(ci, button.position + button.size * 0.5 + Vector2(150.0 * f - 40.0, 20.0), 1.0, 1.0 - smoothstep(0.8, 1.0, f), 0.0)
				return


func _choice_control(letter_id: String) -> Control:
	for one in _cards:
		if str(one["id"]) == letter_id:
			return one.get("spot", one["button"])
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _cards:
		out.append(one["button"])
	return out


func _teaches_itself() -> bool:
	return true   # (its own hand moves the lens)


func _mix_answers() -> int:
	return _mix_things(_cards.filter(func(one: Dictionary) -> bool: return one["leaf"] == null), ["own"]) if _cards.all(func(one: Dictionary) -> bool: return one["leaf"] == null) else 0
