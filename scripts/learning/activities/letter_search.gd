extends "res://scripts/ui/mini_games/mini_game.gd"
## হারানো হরফের সন্ধানে (level 1.18) - the child leads its own hero through three small pieces of the village and looks for
## the letters the wind has carried away: by the mango tree, at the water, on the field of the fair. One walks by
## touching the ground, a card, or with the little wheel at the lower left. In each place three cards hang or lie, and two are
## asked for by their names; the right one flies into the crate. The hero never goes into the water. Another
## selection every time, the weakest letters first.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const SPEED := 3.3
## Each place: Doel's line, where the hero begins, where one can walk, what stands in the way [x, z, half width], where the
## cards are [place, turn, where the hero stands to take it, how the card is held].
const PLACES := {
	"mango": {"line": "ls_mango", "from": Vector3(-0.6, 0.0, 6.6), "walk": Rect2(-7.4, -4.6, 14.8, 13.4), "solid": [[2.0, 0.6, 0.9], [-5.6, -2.6, 0.9]],
		"cards": [[Vector3(0.7, 2.05, 3.8), 0.12, Vector3(0.4, 0.0, 5.0)], [Vector3(5.7, 0.62, 1.2), -0.35, Vector3(4.7, 0.0, 2.4)], [Vector3(-3.6, 1.30, -1.5), 0.3, Vector3(-3.0, 0.0, -0.3)]]},
	"pond": {"line": "ls_pond", "from": Vector3(-2.2, 0.0, 8.0), "walk": Rect2(-7.4, 4.3, 14.0, 4.6), "solid": [],
		"cards": [[Vector3(-1.2, 0.62, 1.4), 0.1, Vector3(-1.2, 0.0, 4.4)], [Vector3(2.9, 1.25, 4.1), -0.2, Vector3(2.1, 0.0, 5.3)], [Vector3(-5.6, 0.72, 1.7), 0.35, Vector3(-5.0, 0.0, 4.4)]]},
	"fair": {"line": "ls_fair", "from": Vector3(0.4, 0.0, 8.4), "walk": Rect2(-7.0, -1.4, 14.0, 10.6), "solid": [],
		"cards": [[Vector3(-4.3, 2.35, 2.0), 0.25, Vector3(-4.0, 0.0, 2.8)], [Vector3(4.9, 1.75, -0.6), -0.25, Vector3(4.2, 0.0, 0.8)], [Vector3(0.5, 0.75, -1.2), 0.0, Vector3(0.5, 0.0, 0.2)]]},
}
const SIGHT := Rect2(90, 230, 1420, 560)
const WHEEL := Vector2(190, 700)       # the little wheel, for the thumb

var stage: Control
var place: Node3D
var _kind: String = ""
var _here: Array[Dictionary] = []      # {id, node, button, stand}
var _hero: Node3D
var _bird: Node3D
var _goal := Vector3.INF
var _fetch: int = -1                   # the card it goes for
var _stick := Vector2.ZERO
var _holds: bool = false
var _clip: String = ""
var _face: float = PI
var _step: float = 0.0
var _eye := Vector3.ZERO
var _still: float = 0.0
var _walked: float = 0.0
var _ground: Control
var _crate: Control
var _veil: ColorRect
var _moving_on: bool = false


## Wheel, crate and the hand that shows how.
class Board extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_board", self, t)


func _ready() -> void:
	game_title = "হারানো হরফের সন্ধানে"
	rounds_total = PLACES.size() * 2
	super._ready()


func _build_scene() -> void:
	_ground = Control.new()
	_ground.name = "Ground"
	_ground.size = BASE_SIZE
	_ground.gui_input.connect(_on_ground)
	_root.add_child(_ground)
	_crate = Board.new()
	_crate.set("game", self)
	_crate.size = BASE_SIZE
	_crate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_crate)
	_veil = ColorRect.new()
	_veil.color = Color(0.92, 0.97, 1.0, 0.0)
	_veil.size = BASE_SIZE * 1.8
	_veil.position = -BASE_SIZE * 0.4
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_veil)
	_go_in(PLACES.keys()[0])


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1330, 420))
		_doel.set("bubble_offset", Vector2(-120, -120))).call_deferred()


# The three places --------------------------------------------------------------

func _go_in(kind: String) -> void:
	var old := stage
	_kind = kind
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var one: Dictionary = PLACES[kind]
	match kind:
		"mango":
			place = Preset.build(stage, "orchard")
			stage.call("add_nature", "mango", Vector3(2.0, 0.0, 0.6), 1.15, 0.6, place)
			place.call("shade", place.get_child(place.get_child_count() - 1), 5.0)
			place.call("put", "fruit_basket", Vector3(6.6, 0.0, 0.5), 1.3, 0.3, place)
			place.call("put", "fence", Vector3(-3.6, 0.0, -1.7), 1.0, 0.3, place)
			stage.call("add_nature", "guava_tree", Vector3(-5.6, 0.0, -2.6), 1.1, 1.0, place)
		"pond":
			place = Canal.build(stage)
			for at: Vector3 in [Vector3(-1.2, 0.0, 1.3), Vector3(-5.6, 0.0, 1.6)]:
				place.call("put", "lotus_leaf", at + Vector3(0.0, Canal.WATER_Y + 0.03, 0.0), 0.85, at.x, place)
		_:
			Fair.bare = Rect2(-7.4, -2.2, 14.8, 12.0)
			place = Fair.build(stage)
			Fair.bare = Rect2()
			place.call("put", "balloon_bunch", Vector3(-4.9, 0.0, 0.6), 1.0, 0.0, place)
			place.call("put", "stall", Vector3(5.4, 0.0, -1.9), 0.9, -0.3, place)
	_hero = place.call("add_hero", _on_land(one["from"]), PI, 1.15)
	_clip = "Idle"
	_face = PI
	_bird = stage.call("add_doel", (one["from"] as Vector3) + Vector3(1.0, 1.1, 0.4), 1.7, 1.8)
	Stage3D.play_anim(_bird, ["Fly"] as Array[String])
	_goal = Vector3.INF
	_fetch = -1
	_eye = _hero.position
	_scene3d = stage
	_child3d = _hero
	_doel3d = _bird
	_aim(1.0)
	stage.call("fill_board", spare)        # (wide and tall screens: the whole of it)
	if old:
		old.queue_free()


func _on_land(at: Vector3) -> Vector3:
	return Vector3(at.x, float(place.call("ground", at.x, at.z)), at.z)


func _next_round() -> void:
	if _round > 0 and _round < rounds_total and _round % 2 == 0:
		_moving_on = true
		var close := create_tween()
		close.tween_property(_veil, "color:a", 1.0, 0.35)
		await close.finished
		if not is_inside_tree():
			return
		_clear_cards()
		_go_in(PLACES.keys()[_round / 2])
		create_tween().tween_property(_veil, "color:a", 0.0, 0.5)
		_moving_on = false
	if _round < rounds_total and _round % 2 == 0:
		_doel.call("say", str(PLACES[_kind]["line"]), "", 3.6)
	elif _round >= rounds_total and not _moving_on:
		_moving_on = true
		_doel.call("say", "ls_done", "", 3.4)
		stage.call("act", _hero, "Celebrate", 2.0)
		await get_tree().create_timer(3.2).timeout
		if not is_inside_tree():
			return
	super._next_round()


# The cards ---------------------------------------------------------------------

func _choice_count() -> int:
	return 3


## The second time in a place the two that are left hang there still, and a new one comes.
func _make_question(count: int) -> Dictionary:
	if _here.is_empty():
		return super._make_question(count)
	var left: Array[String] = []
	for one in _here:
		left.append(str(one["id"]))
	var correct := left[0] if Mastery.score(left[0]) <= Mastery.score(left[1]) else left[1]
	for other in _pool_shuffled():
		if left.size() < count and not _recent.has(other) and _fits_choice(other, left):
			left.append(other)
	_recent.append(correct)
	return {"correct": correct, "choices": left}


func _pool_shuffled() -> Array[String]:
	var out: Array[String] = _pool.duplicate()
	out.shuffle()
	return out


func _start_round(question: Dictionary) -> void:
	_retask("নাম শুনে কার্ডটা খুঁজে আনো")
	var spots: Array = PLACES[_kind]["cards"]
	var free: Array = range(spots.size()).filter(func(k: int) -> bool: return not _here.any(func(one: Dictionary) -> bool: return int(one["spot"]) == k))
	free.shuffle()
	for id: String in question["choices"]:
		if _here.any(func(one: Dictionary) -> bool: return one["id"] == id) or free.is_empty():
			continue
		var k: int = free.pop_back()
		var spot: Array = spots[k]
		var card: Node3D = Letters3D.sign(stage, letter_text(id), 0.82)
		place.add_child(card)
		card.position = spot[0]
		card.rotation = Vector3(-0.10, spot[1], 0.05)
		card.scale = Vector3.ONE * 0.01
		create_tween().tween_property(card, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		_root.add_child(button)
		_root.move_child(button, _crate.get_index())
		var one := {"id": id, "node": card, "button": button, "spot": k, "stand": spot[2], "own": spot[0]}
		button.pressed.connect(func() -> void: _send_for(_here.find(one)))
		_here.append(one)
	_place_buttons()


func _clear_cards() -> void:
	for one in _here:
		(one["button"] as Button).queue_free()
	_here.clear()


## The hero goes there and takes the card, if it is the one.
func _send_for(i: int) -> void:
	if i < 0 or _round_locked or _moving_on or _too_early():
		return
	_fetch = i
	_goal = _here[i]["stand"]
	_still = 0.0


func _take(i: int) -> void:
	var one := _here[i]
	var card: Node3D = one["node"]
	_face = atan2(card.position.x - _hero.position.x, card.position.z - _hero.position.z)
	if not _answer(str(one["id"])):
		var no := create_tween()
		for a: float in [0.22, -0.18, 0.10, 0.05]:
			no.tween_property(card, "rotation:z", a, 0.12)
		return
	ListenManager.play_letter_sound(str(one["id"]))
	_here.remove_at(i)
	(one["button"] as Button).queue_free()
	place.call("sparkle", card.position, 24)
	stage.call("act", _hero, "Celebrate", 1.4)
	var from := card.global_position
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:   # to the crate at the upper left, before the eye
		card.global_position = from.lerp(stage.call("before", Vector2(150, 290), 5.0), f) + Vector3(0.0, 0.9 * sin(PI * f), 0.0)
		card.scale = Vector3.ONE * lerpf(1.0, 0.25, f)
		card.rotation.y += 0.12, 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_delay(0.5)
	fly.tween_callback(func() -> void:
		card.queue_free()
		AudioManager.play_coin_sound()
		_round_done())


# Walking -----------------------------------------------------------------------

func _on_ground(event: InputEvent) -> void:
	if _moving_on:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		_holds = button.pressed and button.position.distance_to(WHEEL) < 170.0
		_stick = (button.position - WHEEL).limit_length(90.0) / 90.0 if _holds else Vector2.ZERO
		if button.pressed and not _holds:
			_fetch = -1
			_goal = stage.call("ground_point", button.position, 0.0)
	elif event is InputEventMouseMotion and _holds:
		_stick = ((event as InputEventMouseMotion).position - WHEEL).limit_length(90.0) / 90.0


## Inside the place, and round what stands in it.
func _free(at: Vector3) -> Vector3:
	var room: Rect2 = PLACES[_kind]["walk"]
	at.x = clampf(at.x, room.position.x, room.end.x)
	at.z = clampf(at.z, room.position.y, room.end.y)
	for one: Array in PLACES[_kind]["solid"]:
		var off := Vector2(at.x - float(one[0]), at.z - float(one[1]))
		if off.length() < float(one[2]):
			off = off.normalized() * float(one[2]) if off.length() > 0.01 else Vector2(0.0, float(one[2]))
			at.x = float(one[0]) + off.x
			at.z = float(one[1]) + off.y
	return at


func _walk(delta: float) -> void:
	var way := Vector3.ZERO
	if _stick.length() > 0.18:
		_goal = Vector3.INF
		_fetch = -1
		way = Vector3(_stick.x, 0.0, _stick.y)
	elif _goal != Vector3.INF:
		_goal = _free(_goal)
		way = Vector3(_goal.x - _hero.position.x, 0.0, _goal.z - _hero.position.z)
		if way.length() < 0.14:
			_goal = Vector3.INF
			way = Vector3.ZERO
			if _fetch >= 0 and _fetch < _here.size():
				var i := _fetch
				_fetch = -1
				_take(i)
		else:
			way = way.normalized()
	if _round_locked or _moving_on:
		way = Vector3.ZERO
	if way != Vector3.ZERO:
		var before := _hero.position
		var far := SPEED * delta
		if _goal != Vector3.INF:                 # (never past it: on a slow phone one step was longer than what was left, and the hero went to and fro for ever)
			far = minf(far, Vector2(_goal.x - before.x, _goal.z - before.z).length())
		_hero.position = _on_land(_free(before + way * far))
		var gone := before.distance_to(_hero.position)
		_walked += gone
		if gone < far * 0.15 and _goal != Vector3.INF:   # it cannot go on: that is as near as one gets
			_goal = _hero.position
		_face = atan2(way.x, way.z)
		_still = 0.0
		_step -= gone
		if _step <= 0.0:
			_step = 1.0
			AudioManager.play_footstep()
	var clip := "Walk" if way != Vector3.ZERO else "Idle"
	if clip != _clip and not (_round_locked and clip == "Idle"):
		_clip = clip
		Stage3D.play_anim(_hero, [clip, "Idle"] as Array[String])
	_hero.rotation.y = lerp_angle(_hero.rotation.y, _face, minf(1.0, delta * 9.0))


func _aim(k: float) -> void:
	var room: Rect2 = PLACES[_kind]["walk"]   # (half with the hero, half with the place: every card stays in sight)
	_eye = _eye.lerp(Vector3(lerpf(room.get_center().x, _hero.position.x, 0.45), 0.0, lerpf(room.end.y - 2.4, _hero.position.z, 0.6)), k)
	stage.call("look", _eye + Vector3(0.0, 3.9, 6.4), _eye + Vector3(0.0, 2.35, -2.2), 52.0)


func _process(delta: float) -> void:
	super._process(delta)
	if _hero == null or not is_instance_valid(_hero):
		return
	_still += delta
	_walk(delta)
	_aim(minf(1.0, delta * 3.2))
	var side := _hero.position + Vector3(1.0, 1.35 + 0.12 * sin(_clock * 2.4), 0.5)
	_bird.position = _bird.position.lerp(side, minf(1.0, delta * 2.6))
	_bird.rotation.y = lerp_angle(_bird.rotation.y, _face - PI * 0.5, minf(1.0, delta * 4.0))
	for one in _here:   # a breath of wind in every card; the one close by grows a little
		var card: Node3D = one["node"]
		var near := clampf(1.0 - (Vector2(card.position.x - _hero.position.x, card.position.z - _hero.position.z).length() - 1.4) / 3.0, 0.0, 1.0)
		card.position.y = (one["own"] as Vector3).y + 0.05 * sin(_clock * 1.8 + float(one["spot"]) * 2.0)
		if card.scale.x > 0.95:
			card.scale = Vector3.ONE * lerpf(card.scale.x, 1.0 + 0.16 * near, minf(1.0, delta * 4.0))
	_place_buttons()


func _place_buttons() -> void:
	for one in _here:
		var c: Vector2 = stage.call("project", (one["node"] as Node3D).global_position)
		var button: Button = one["button"]
		button.size = Vector2(220, 230)
		if stage.call("is_behind", (one["node"] as Node3D).global_position):
			c = Vector2(800, 2000)
		one["at"] = c.clamp(SIGHT.position, SIGHT.end)   # (out of sight: an arrow at the edge, and it can still be touched)
		one["out"] = not SIGHT.grow(40.0).has_point(c)
		button.position = (one["at"] as Vector2) - button.size * 0.5


func _draw_board(ci: Control, t: float) -> void:
	SmallShapes.circle(ci, WHEEL, 104.0, Color(1.0, 1.0, 1.0, 0.24))
	ci.draw_arc(WHEEL, 104.0, 0.0, TAU, 48, Color(1.0, 1.0, 1.0, 0.65), 5.0, true)
	SmallShapes.circle(ci, WHEEL + _stick * 66.0, 46.0, Color(1.0, 0.98, 0.90, 0.88))
	for one in _here:
		if one.get("out", false) and not _round_locked:
			var at: Vector2 = one["at"]
			var way := (at - Vector2(800, 480)).normalized()
			var side := way.orthogonal()
			at += way * 8.0 * sin(t * 5.0)
			SmallShapes.circle(ci, at, 52.0, Color(1.0, 0.98, 0.90, 0.92))
			ci.draw_colored_polygon(PackedVector2Array([at + way * 34.0, at - way * 18.0 + side * 27.0, at - way * 18.0 - side * 27.0]), Color("E8A21C"))
	if _walked < 0.8 and _still > 2.0 and not _round_locked and not _moving_on:   # how one walks
		var at: Vector2 = stage.call("project", _hero.position + Vector3(1.6, 0.0, -1.6))
		HandArt.draw_ripple(ci, at, fmod(t * 0.9, 1.0), 1.5)
		HandArt.draw(ci, at + Vector2(6, 16.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)


func _choice_control(letter_id: String) -> Control:
	for one in _here:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _here:
		out.append(one["button"])
	return out


func _teaches_itself() -> bool:
	return true   # (its own hand walks)


func _mix_answers() -> int:
	if _fetch >= 0:
		return 0
	return _mix_things(_here, ["spot", "stand", "own"])
