extends "res://scripts/ui/mini_games/mini_game.gd"
## বাতাসের গোলকধাঁধা (level 1.18) - a little garden of hedges seen from above. The child makes the wind blow (a swipe, or
## one of four arrows) and it carries a letter's card along the way to the next turning. The first card knows one way only,
## the second finds the sign with the same letter, the last two are closed: their name is heard. A wrong way or a wrong
## sign costs nothing but the way back: nothing begins anew.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const CELL := 1.74
const HIGH := 0.95                     # so high the card flies
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## The gardens, seen from above: S begins, A B C are the signs, b is a little bridge.
const GARDENS := [
	["#######", "#######", "S..b..A", "#######", "#######"],
	["#####.A", "#####.#", "S..b..#", "#####.#", "#####.B"],
	["###.b.A", "###.###", "S...#.B", "###.#.#", "###.b.C"],
	["A.b.###", "###.###", "B.#...S", "#.#.###", "C.b.###"],
]
const PAD := Vector2(1390, 670)

var stage: Control
var place: Node3D
var _garden: Node3D
var _rows: Array = []
var _signs: Array[Dictionary] = []     # {id, node, button, cell, wheel}
var _card: Node3D
var _face: Node3D                      # the letter on it (hidden while it is only heard)
var _at := Vector2i.ZERO
var _flying: bool = false
var _ground: Control
var _swipe := Vector2.INF
var _blown: int = 0
var _still: float = 0.0
var _hero: Node3D
var _board: Control
var _flowers: Array[Node3D] = []
var _done_line: bool = false


class Board extends Control:
	var game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		game.call("_draw_board", self, t)


func _ready() -> void:
	game_title = "বাতাসের গোলকধাঁধা"
	rounds_total = GARDENS.size()
	super._ready()


func _build_scene() -> void:
	stage = Stage3D.new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	place = Preset.build(stage, "maze")
	stage.call("look", Vector3(0.8, 12.8, 8.6), Vector3(0.8, 0.0, -1.85), 49.0)
	_hero = place.call("add_hero", Vector3(-4.2, 0.0, 5.0), 0.7, 1.15)
	_doel3d = stage.call("add_doel", Vector3(6.7, 0.0, -1.6), 2.4, PI + 0.5)
	place.call("put", "letter_crate", Vector3(7.9, 0.0, -0.7), 0.95, -0.4, place)
	_scene3d = stage
	_child3d = _hero
	_ground = Control.new()
	_ground.name = "Ground"
	_ground.size = BASE_SIZE
	_ground.gui_input.connect(_on_ground)
	_root.add_child(_ground)
	for dir in DIRS:
		var arrow: Button = Kit.RoundButton.new().setup("green", 118.0, "s_arrow", 0.62)
		arrow.name = "Wind%d%d" % [dir.x, dir.y]
		arrow.pivot_offset = Vector2(59, 59)
		arrow.rotation = Vector2(dir).angle()
		arrow.position = PAD + Vector2(dir) * 112.0 - Vector2(59, 59)
		arrow.pressed.connect(blow.bind(dir))
		_root.add_child(arrow)
	_board = Board.new()
	_board.set("game", self)
	_board.size = BASE_SIZE
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_board)


func _build_header() -> void:
	super._build_header()
	(func() -> void:
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(1640, 420))
		_doel.set("bubble_offset", Vector2(-150, -120))).call_deferred()


# The garden --------------------------------------------------------------------

func _where(cell: Vector2i) -> Vector3:
	return Vector3((cell.x - 3.0) * CELL, 0.0, (cell.y - 2.0) * CELL)


func _is_way(cell: Vector2i) -> bool:
	return cell.y >= 0 and cell.y < _rows.size() and cell.x >= 0 and cell.x < 7 and str(_rows[cell.y])[cell.x] != "#"


## Many of one kind as one thing to draw.
func _many(kind: String, nature: bool, places: Array[Transform3D]) -> void:
	var one := stage.call("add_nature" if nature else "add_village", kind, Vector3.ZERO, 1.0, 0.0, _garden) as MeshInstance3D
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = one.mesh
	many.instance_count = places.size()
	for i in places.size():
		many.set_instance_transform(i, places[i])
	var shown := MultiMeshInstance3D.new()
	shown.multimesh = many
	shown.material_override = one.material_override if one.material_override else one.get_active_material(0)
	shown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_garden.add_child(shown)
	one.queue_free()


func _choice_count() -> int:
	return [1, 2, 3, 3][_round - 1]


func _start_round(question: Dictionary) -> void:
	var closed := _round > 2
	skill = Mastery.SKILL_AUDIO if closed else (Mastery.SKILL_VISUAL if _round == 2 else Mastery.SKILL_PRACTICE)      # (the first card knows one way only)
	_retask("একই হরফের ঘরে নাও" if not closed else "নাম শুনে ঠিক ঘরে নাও")
	if _round == 2:
		_doel.call("say", "wm_same", "", 3.4)
	elif _round == 3:
		_doel.call("say", "wm_hear", "", 2.8)
	for one in _signs:
		(one["button"] as Button).queue_free()
	_signs.clear()
	_flowers.clear()
	if _garden:
		_garden.queue_free()
	_garden = Node3D.new()
	place.add_child(_garden)
	_rows = GARDENS[_round - 1]
	var tiles: Array[Transform3D] = []
	var hedges: Array[Transform3D] = []
	var order: Array = (question["choices"] as Array).duplicate()
	order.shuffle()
	for y in 5:
		for x in 7:
			var cell := Vector2i(x, y)
			if not _is_way(cell):
				if (x * 5 + y * 3) % 3 == 0:
					_flowers.append(stage.call("add_nature", ["flower_red", "flower_yellow", "flower_pink", "flower_purple"][(x + y) % 4], _where(cell), 0.01, x * 1.3, _garden))
				continue
			tiles.append(Transform3D(Basis(Vector3.UP, PI * 0.5 * float((x * 3 + y) % 4)), _where(cell) + Vector3(0.0, 0.01, 0.0)))
			for dir in DIRS:
				if not _is_way(cell + dir):
					hedges.append(Transform3D(Basis(Vector3.UP, PI * 0.5 if dir.x != 0 else 0.0).scaled_local(Vector3(0.78, 0.72, 0.72)), _where(cell) + Vector3(dir.x, 0.0, dir.y) * CELL * 0.5))
			match str(_rows[y])[x]:
				"S":
					_at = cell
				"b":
					place.call("put", "bridge_wood", _where(cell) + Vector3(0.0, -0.22, 0.0), 0.46, 0.0, _garden)
				"A", "B", "C":
					_put_sign(cell, order.pop_front())
	_many("path_tile", false, tiles)
	_many("hedge", true, hedges)
	_card = Letters3D.sign(stage, letter_text(str(question["correct"])), 0.92)
	_garden.add_child(_card)
	_face = _card.find_child("Letter", true, false)
	if closed and _face:
		_face.visible = false
	_card.position = _where(_at) + Vector3(0.0, HIGH, 0.0)
	_card.rotation.x = -0.95
	_flying = false
	_still = 0.0


## A sign at the end of a way, beside it a bamboo wheel that turns when the card is home.
func _put_sign(cell: Vector2i, id: String) -> void:
	var at := _where(cell)
	var node := Letters3D.sign(stage, letter_text(id), 1.16)
	_garden.add_child(node)
	node.position = at + Vector3(0.0, 0.92, -0.42)
	node.rotation.x = -0.62
	place.call("put", "sign_pole", at + Vector3(0.0, 0.0, -0.62), 0.62, 0.0, _garden)
	var out := 1.0 if cell.x > 3 else -1.0
	place.call("put", "sign_pole", at + Vector3(out * 1.35, 0.0, -0.1), 0.62, 0.0, _garden)
	var wheel: Node3D = place.call("put", "pinwheel", at + Vector3(out * 1.35, 1.25, 0.1), 1.0, 0.0, _garden)
	wheel.rotation.x = -0.6
	var button := Button.new()   # (only that the hint and Doel know where it is: the wind brings the card, no touch)
	button.flat = true
	button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.focus_mode = Control.FOCUS_NONE
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	button.size = Vector2(190, 190)
	button.position = (stage.call("project", node.position) as Vector2) - Vector2(95, 95)
	_root.add_child(button)
	_signs.append({"id": id, "node": node, "button": button, "cell": cell, "wheel": wheel, "turns": 0.0})


# The wind ----------------------------------------------------------------------

func _on_ground(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var button := event as InputEventMouseButton
		if button.pressed:
			_swipe = button.position
		elif _swipe != Vector2.INF:
			var way := button.position - _swipe
			_swipe = Vector2.INF
			if way.length() > 50.0:
				blow(Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) else Vector2i(0, int(signf(way.y))))


## How far the wind carries from here: to the next turning, crossing or sign.
func _carry(from: Vector2i, dir: Vector2i) -> Vector2i:
	var at := from
	while _is_way(at + dir):
		at += dir
		if _sign_at(at) >= 0 or _is_way(at + Vector2i(dir.y, dir.x)) or _is_way(at - Vector2i(dir.y, dir.x)):
			break
	return at


func _sign_at(cell: Vector2i) -> int:
	for i in _signs.size():
		if _signs[i]["cell"] == cell:
			return i
	return -1


func blow(dir: Vector2i) -> void:
	if _flying or _round_locked or _card == null or _too_early():
		return
	_still = 0.0
	_blown += 1
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/wind_puff.ogg"), 0.2)
	var wind := Vector3(dir.x, 0.0, dir.y)
	var side := Vector3(-wind.z, 0.0, wind.x)
	for k in 9:
		place.call("puff", _card.position - wind * (1.2 + 0.2 * (k % 3)) + side * (0.22 * (k - 4)), wind * 5.0, 0.30, 0.9, Color(1.0, 1.0, 1.0, 0.62))
	var from := _at
	var to := _carry(from, dir)
	_flying = true
	if to == from:   # a hedge: it nods and comes back
		var nod := create_tween()
		var own := _card.position
		nod.tween_property(_card, "position", own + wind * 0.32, 0.14)
		nod.tween_property(_card, "position", own, 0.2)
		nod.tween_callback(func() -> void: _flying = false)
		if not VoiceLinesScript.is_playing():
			_doel.call("say", "wm_turn", "", 2.8)
		return
	_at = to
	var fly := create_tween()
	fly.tween_property(_card, "position", _where(to) + Vector3(0.0, HIGH, 0.0), 0.26 * maxf(1.6, Vector2(to - from).length())).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		_flying = false
		var i := _sign_at(to)
		if i >= 0:
			_come_to(i, from))


func _come_to(i: int, from: Vector2i) -> void:
	var one := _signs[i]
	if not _answer(str(one["id"])):
		_flying = true
		_at = from
		var node: Node3D = one["node"]
		var no := create_tween()
		for a: float in [0.2, -0.16, 0.08, 0.0]:
			no.tween_property(node, "rotation:z", a, 0.1)
		no.tween_property(_card, "position", _where(from) + Vector3(0.0, HIGH, 0.0), 0.6).set_trans(Tween.TRANS_SINE)
		no.tween_callback(func() -> void: _flying = false)
		return
	if _face:
		_face.visible = true
	ListenManager.play_letter_sound(str(one["id"]))
	place.call("sparkle", (one["node"] as Node3D).position + Vector3(0.0, 0.4, 0.3), 26)
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.2)
	for wheel in _signs:
		create_tween().tween_property(wheel["wheel"], "rotation:z", TAU * 3.0, 2.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	for k in _flowers.size():
		create_tween().tween_property(_flowers[k], "scale", Vector3.ONE * 2.6, 0.5).set_delay(0.06 * k).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _round >= rounds_total:
		_doel.call("say_next", "wm_done", "", 2.8)
	var home := create_tween()
	home.tween_interval(1.1)
	home.tween_method(func(f: float) -> void:
		if is_instance_valid(_card):
			_card.position = (_where(one["cell"]) + Vector3(0.0, HIGH, 0.0)).lerp(Vector3(7.9, 0.5, -0.7), f) + Vector3(0.0, 2.2 * sin(PI * f), 0.0)
			_card.scale = Vector3.ONE * lerpf(1.0, 0.3, f), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_SINE)
	home.tween_interval(0.5 if _round < rounds_total else 2.4)
	home.tween_callback(_round_done)


## Which way the wind must blow now for the card to come to this letter (for the hand, the hint and the tests).
func next_dir(id: String) -> Vector2i:
	var goal := Vector2i(-1, -1)
	for one in _signs:
		if one["id"] == id:
			goal = one["cell"]
	var open: Array = [[_at, Vector2i.ZERO]]
	var seen := {_at: true}
	while not open.is_empty():
		var here: Array = open.pop_front()
		if here[0] == goal:
			return here[1]
		if here[0] != _at and _sign_at(here[0]) >= 0:
			continue
		for dir in DIRS:
			var to := _carry(here[0], dir)
			if not seen.has(to):
				seen[to] = true
				open.append([to, dir if here[1] == Vector2i.ZERO else here[1]])
	return Vector2i.ZERO


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta
	if _card and is_instance_valid(_card) and not _round_locked:
		_card.rotation.z = 0.07 * sin(_clock * 2.2)


## The hand shows the first stroke of the wind; after two misses also which way it goes on.
func _draw_board(ci: Control, t: float) -> void:
	if _flying or _round_locked or _card == null or not is_instance_valid(_card) or _still < 2.2 or not (_blown == 0 or _round_hinted):
		return
	var dir := Vector2(next_dir(str(_current.get("correct", ""))))
	var from: Vector2 = stage.call("project", _card.position)
	var f := fmod(t * 0.6, 1.0)
	var at := from + dir * 230.0 * smoothstep(0.1, 0.8, f)
	ci.draw_line(from, at, Color(1.0, 1.0, 1.0, 0.75 * (1.0 - f)), 16.0, true)
	HandArt.draw(ci, at + Vector2(8, 20), 1.0, 1.0 - smoothstep(0.85, 1.0, f), 0.0)


func _choice_control(letter_id: String) -> Control:
	for one in _signs:
		if str(one["id"]) == letter_id:
			return one["button"]
	return null


func _avoid_controls() -> Array[Control]:
	var out: Array[Control] = []
	for one in _signs:
		out.append(one["button"])
	return out


func _teaches_itself() -> bool:
	return true   # (its own hand blows the wind)
