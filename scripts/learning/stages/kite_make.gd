extends "res://scripts/learning/stages/scene.gd"
## The child makes a kite of its own (level 1.12): two canes crossed, a paper in the colour it likes, the pattern (a fa
## that wants its one dot, on the other side a qaf that wants two: each on its own body), a ribbon for a tail. Whatever
## lies there goes with the finger, or by a touch; nothing can go wrong. What was chosen is kept and flies from now on
## (Kite.mine).

const Preset = preload("res://scripts/learning/activities/preset_stage.gd")
const Kite = preload("res://scripts/learning/stage/kite.gd")
const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const TABLE := [Vector3(0.0, 4.7, 7.0), Vector3(0.0, 0.56, 1.80), 40.0]
const WIDE := [Vector3(1.8, 2.7, 9.8), Vector3(-0.2, 1.3, 0.8), 44.0]
const UP := [Vector3(1.2, 1.5, 8.2), Vector3(0.0, 3.6, -1.0), 48.0]
const TOP := 0.56                          # the table's top
const LAY := Vector3(0.0, TOP + 0.10, 2.15)
const SIZE := 1.4                         # the kite on the table
const MEDAL := 0.72                        # the frame of the pattern

var _field_stage: Control
var _field: Node3D
var _hero: Node3D
var _table: Node3D
var _kite: Node3D                          # what is done so far, lying
var _loose: Array[Node3D] = []             # what the finger may take now
var _goal := Vector3.ZERO
var _held: int = -1
var _brought: int = -1
var _down := Vector2.ZERO
var _from_at := Vector3.ZERO
var _still: float = 0.0
var _paper: int = 0


func _build() -> void:
	_field_stage = _stage()
	Preset.bare = Rect2(-4.6, -0.6, 9.2, 5.6)
	_field = Preset.build(_field_stage, "field")
	Preset.bare = Rect2()
	_hero = _field.call("add_hero", Vector3(-1.55, 0.0, -0.35), 0.35, 1.30)
	_field_stage.call("add_doel", Vector3(1.7, 0.0, -0.3), 1.9, 3.6)
	var table := _field.call("put", "low_table", Vector3(0.0, 0.0, 2.2), 1.0, 0.0, _field) as Node3D
	table.scale = Vector3(3.7, TOP / 0.81, 3.7)
	Preset.tint(table, Color(0.66, 0.90, 0.84))
	_table = table
	_field.call("shade", table, 1.9)
	_kite = Node3D.new()
	_kite.position = LAY
	_kite.rotation.x = -PI * 0.5
	_kite.scale = Vector3.ONE * SIZE
	_field.add_child(_kite)


func _more() -> void:
	_touch.gui_input.connect(_on_finger)


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 420.0)
	_doel.call("set_home", Vector2(1330, 300))
	_doel.set("bubble_offset", Vector2(-190, -190))
	_look(_field_stage, WIDE, WIDE, 0.01)
	_doel.call("say", "mk_stick", "", 5.0)
	await _wait(0.9)
	_look(_field_stage, WIDE, TABLE, 2.0)
	# 1 The canes.
	var canes := [_lay("kite_stick", Vector3(-2.45, TOP + 0.05, 2.2), SIZE), _lay("kite_stick", Vector3(2.45, TOP + 0.05, 2.2), SIZE)]
	await _wait(1.8)
	for k in 2:
		var i := await _bring(canes, LAY)
		if _over:
			return
		var cane: Node3D = canes.pop_at(i)
		_settle(cane, LAY + Vector3(0.0, 0.02 * k, -0.04 * k), SIZE, Vector3(-PI * 0.5, 0.0, 0.0) if k == 0 else Vector3(-PI * 0.5, PI * 0.5, 0.0))
		cane.reparent(_kite)
		await _wait(0.5)
	for cane in _kite.get_children():
		cane.queue_free()
	var frame := _field.call("put", "kite_frame", Vector3.ZERO, 1.0, 0.0, _kite) as Node3D
	_field.call("sparkle", LAY + Vector3(0.0, 0.2, 0.0), 22)
	# 2 The paper.
	_doel.call("say", "mk_paper", "", 3.6)
	var papers: Array = []
	for k in 3:
		papers.append(_lay(["kite_paper_b", "kite_paper_c", "kite_paper_d"][k], [Vector3(-2.45, TOP + 0.06, 1.35), Vector3(-2.45, TOP + 0.06, 3.0), Vector3(2.45, TOP + 0.06, 2.4)][k], 0.95, -PI * 0.5))
	_paper = await _bring(papers, LAY)
	if _over:
		return
	_settle(papers[_paper], LAY + Vector3(0.0, 0.03, 0.0), SIZE, Vector3(-PI * 0.5, 0.0, 0.0))
	for k in 3:
		if k != _paper:
			create_tween().tween_property(papers[k], "scale", Vector3.ONE * 0.01, 0.3)
	await _wait(0.55)
	frame.queue_free()
	(papers[_paper] as Node3D).queue_free()
	_field.call("put", Kite.PAPERS[_paper], Vector3.ZERO, 1.0, 0.0, _kite)
	_field_stage.call("act", _hero, "Clap", 1.0)
	# 3 The pattern: fa on this side, qaf on the other.
	for id: String in ["20_fa", "21_qaf"]:
		await _pattern(id)
		if _over:
			return
	# 4 The tail.
	_doel.call("say", "mk_tail", "", 3.0)
	var ribbons: Array = []
	for k in 3:
		ribbons.append(_lay(Kite.RIBBONS[k], [Vector3(-2.85, TOP + 0.06, 1.2), Vector3(-2.0, TOP + 0.06, 1.2), Vector3(2.4, TOP + 0.06, 1.4)][k], 1.1, -PI * 0.5))
	var chosen := await _bring(ribbons, LAY + Vector3(0.0, 0.0, 1.0))
	if _over:
		return
	_settle(ribbons[chosen], LAY + Vector3(0.0, 0.02, 1.06), 1.0, Vector3(-PI * 0.5, 0.0, 0.0))
	Kite.keep(_paper, chosen)
	await _wait(0.6)
	await _away(ribbons)


func _away(ribbons: Array) -> void:
	_doel.call("say", "mk_ready", "", 3.4)
	var kite := Kite.mine(_field, 1.15)
	kite.position = LAY + Vector3(0.0, 0.1, 0.0)
	kite.rotation.x = -1.4
	kite.visible = false
	var line := Kite.string(_field)
	await _wait(0.9)
	if _over:
		return
	_kite.visible = false
	create_tween().tween_property(_table, "scale", Vector3.ONE * 0.02, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	for one: Node3D in ribbons:
		one.visible = false
	kite.visible = true
	_field.call("sparkle", LAY + Vector3(0.0, 0.3, 0.0), 26)
	_hero.rotation.y = 0.2
	_look(_field_stage, TABLE, UP, 2.4)
	create_tween().tween_method(func(f: float) -> void:
		kite.position = LAY.lerp(Vector3(0.9, 5.4, -2.4), f) + Vector3(0.6 * sin(f * 7.0) * (1.0 - f), 0.0, 0.0)
		kite.rotation = Vector3(lerpf(-1.4, -0.25, minf(1.0, f * 2.0)), 0.0, 0.25 * sin(f * 8.0))
		Kite.draw_string(line, _hero.position + Vector3(0.25, 0.95, 0.3), kite.position, _field_stage.camera.position), 0.0, 1.0, 3.2).set_trans(Tween.TRANS_SINE)
	await _wait(1.6)
	_field_stage.call("act", _hero, "Celebrate", 1.8)
	await _wait(1.8)
	if not _over:
		_end(finished)


## A frame on the kite with the letter's bare body; its dots lie beside it. Whole again, it is heard; then the kite is
## turned over.
func _pattern(id: String) -> void:
	var face := Node3D.new()
	face.rotation.x = PI * 0.5
	face.position.z = 0.06
	_kite.add_child(face)
	_field.call("put", "leaf_medal", Vector3.ZERO, MEDAL, 0.0, face)
	var text := str(ListenManager.get_letter(id)["letter"])
	var parts := Letters3D.parts(text)
	var full := Letters3D.letter(text, Vector2(0.80, 0.74) * MEDAL)
	var lay := Node3D.new()
	lay.rotation.x = -PI * 0.5
	lay.position.y = 0.095 * MEDAL
	face.add_child(lay)
	lay.add_child(full)
	var body := MeshInstance3D.new()
	body.mesh = parts["body"]
	body.material_override = Letters3D.look()
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.transform = full.transform
	lay.add_child(body)
	full.visible = false
	face.scale = Vector3.ONE * 0.1
	create_tween().tween_property(face, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var spots: Array = parts["dots"]
	_doel.call("say", "mk_fa" if id == "20_fa" else "mk_qaf", "", 3.6)
	var gems: Array = []
	for k in spots.size():
		gems.append(_lay("dot_gem", Vector3(2.0 + 0.8 * k, TOP + 0.14, 2.6), 1.9, -PI * 0.5))
	await _wait(0.4)
	for k in spots.size():
		var over: Vector3 = lay.global_transform * (full.transform * (spots[k][0] as Vector3))
		var i := await _bring(gems, over)
		if _over:
			return
		_settle(gems.pop_at(i), over + Vector3(0.0, 0.05, 0.0), 0.66, Vector3(-PI * 0.5, 0.0, 0.0))
		await _wait(0.4)
	full.visible = true
	body.visible = false
	for one in _dots_on:
		one.queue_free()
	_dots_on.clear()
	_field.call("sparkle", LAY + Vector3(0.0, 0.3, 0.0), 26)
	_field_stage.call("act", _hero, "Clap", 1.0)
	while not _over and is_inside_tree() and VoiceLines.is_playing():
		await get_tree().process_frame
	ListenManager.play_letter_sound(id)
	var beat := create_tween()
	beat.tween_property(face, "scale", Vector3.ONE * 1.14, 0.18)
	beat.tween_property(face, "scale", Vector3.ONE, 0.25)
	await _wait(1.6)
	if _over:
		return
	var turn := create_tween()   # over it goes
	turn.tween_property(_kite, "scale:x", 0.02, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	turn.tween_callback(face.queue_free)
	if id == "21_qaf":           # (in the sky the golden star is its sign: a letter there would answer for the child)
		turn.tween_callback(func() -> void: _field.call("put", "gold_star", Vector3(0.0, 0.0, 0.05), 1.0, 0.0, _kite))
	turn.tween_property(_kite, "scale:x", SIZE, 0.28).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await _wait(0.65)


var _dots_on: Array[Node3D] = []


## One thing on the table.
func _lay(kind: String, at: Vector3, size: float, tilt: float = -PI * 0.5) -> Node3D:
	var node := Node3D.new()
	node.position = at
	node.rotation.x = tilt
	node.scale = Vector3.ONE * size
	_field.add_child(node)
	_field.call("put", kind, Vector3.ZERO, 1.0, 0.0, node)
	return node


func _settle(thing: Node3D, to: Vector3, size: float, turn: Vector3) -> void:
	var snap := create_tween().set_parallel()
	snap.tween_property(thing, "position", to, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	snap.tween_property(thing, "scale", Vector3.ONE * size, 0.28)
	snap.tween_property(thing, "rotation", turn, 0.28)
	AudioManager.play_coin_sound()
	if size < 0.7:
		_dots_on.append(thing)


## Any of `things` is brought to `goal` by the finger; which one it was.
func _bring(things: Array, goal: Vector3) -> int:
	_loose.assign(things)
	_goal = goal
	_held = -1
	_brought = -1
	_still = 0.0
	_can_touch = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	while _brought < 0 and not _over and is_inside_tree():
		await get_tree().process_frame
	_can_touch = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return maxi(0, _brought)


func _try_touch(_at: Vector2) -> void:
	pass


func _on_finger(event: InputEvent) -> void:
	if not _can_touch or _brought >= 0:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_down = (event as InputEventMouseButton).position
		var best := 190.0
		for i in _loose.size():
			var far := _down.distance_to(_on_board(_field_stage, _loose[i].position))
			if far < best:
				best = far
				_held = i
		if _held >= 0:
			_from_at = _loose[_held].position
			_still = 0.0
	elif event is InputEventMouseMotion and _held >= 0:
		var spot: Vector3 = _field_stage.call("ground_point", (event as InputEventMouseMotion).position * _root.scale.x + _root.position, TOP + 0.35)
		_loose[_held].position = Vector3(clampf(spot.x, -3.4, 3.4), TOP + 0.35, clampf(spot.z, 0.2, 4.4))
		_still = 0.0
	elif event is InputEventMouseButton and _held >= 0:
		var at := (event as InputEventMouseButton).position
		if at.distance_to(_down) < 24.0 or at.distance_to(_on_board(_field_stage, _goal)) < 250.0:   # (a touch is enough)
			_brought = _held
		else:
			create_tween().tween_property(_loose[_held], "position", _from_at, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_held = -1


func _fly_at() -> Vector2:      # (for the bot: where a finger is wanted)
	return _on_board(_field_stage, _loose[0].position)


func _process(delta: float) -> void:
	super._process(delta)
	_still += delta


## Rings on what may be taken; after a while the hand shows the way.
func _draw_touch(ci: Control, t: float) -> void:
	if not _can_touch or _held >= 0:
		return
	var to := _on_board(_field_stage, _goal)
	for one in _loose:
		var f := fmod(t * 0.7, 1.0)
		ci.draw_arc(_on_board(_field_stage, one.position), 50.0 + 34.0 * f, 0.0, TAU, 40, Color(1.0, 0.86, 0.32, 0.9 * (1.0 - f)), 7.0, true)
	if _still > 2.4 and not _loose.is_empty():
		var g := smoothstep(0.0, 0.8, fmod(t * 0.5, 1.0))
		HandArt.draw(ci, _on_board(_field_stage, _loose[0].position).lerp(to, g) + Vector2(8, 20), 1.0, 1.0, 0.0)
