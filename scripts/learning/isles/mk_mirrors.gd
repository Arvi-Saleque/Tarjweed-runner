extends "res://scripts/learning/isles/mk_check.gd"
## আয়নার রহস্য (3.23), স্ফটিকের সংযোগ (3.24) - every right answer sets a few golden mirrors free. Light goes out from a lantern; the child turns the mirrors until it meets the crystal. The
## light is reckoned as it really goes: it leaves a mirror as steeply as it came, also while the mirror turns. A touch at its right (left) turns it an eighth that way; one can also draw it.

const CrystalIsle = preload("res://scripts/learning/isles/crystal_isle.gd")
const LanternIsle = preload("res://scripts/learning/isles/lantern_isle.gd")
const TURN := PI / 4.0
## Where the mirrors stand: columns -2 .. 2, rows 0 (in front) .. 2. "lamp": its place, then the way of its light; "mirrors": in the order the light meets them: [place, how many eighths it
## is turned away at first]. In the last one of each all but one stand right.
const PUZZLES := {
	"crystal": [
		{"lamp": [Vector2i(-2, 0), Vector2i(1, 0)], "goal": Vector2i(0, 2), "mirrors": [[Vector2i(0, 0), 1]]},
		{"lamp": [Vector2i(2, 2), Vector2i(-1, 0)], "goal": Vector2i(-1, 0), "mirrors": [[Vector2i(-1, 2), -2]]},
		{"lamp": [Vector2i(-2, 0), Vector2i(1, 0)], "goal": Vector2i(2, 2), "mirrors": [[Vector2i(0, 0), 1], [Vector2i(0, 2), -1]]},
		{"lamp": [Vector2i(-2, 2), Vector2i(1, 0)], "goal": Vector2i(2, 2), "mirrors": [[Vector2i(0, 2), 0], [Vector2i(0, 0), 2], [Vector2i(2, 0), 0]]}],
	"lantern": [
		{"lamp": [Vector2i(-2, 0), Vector2i(1, 0)], "goal": Vector2i(0, 2), "mirrors": [[Vector2i(0, 0), -1]]},
		{"lamp": [Vector2i(2, 0), Vector2i(-1, 0)], "goal": Vector2i(0, 2), "mirrors": [[Vector2i(-2, 0), 1], [Vector2i(-2, 2), 1]]},
		{"lamp": [Vector2i(-2, 0), Vector2i(1, 0)], "goal": Vector2i(0, 2), "mirrors": [[Vector2i(2, 0), 0], [Vector2i(2, 2), -2]]}],
}
## Origin of the rows, steps, size of the mirrors, height of the light, how high it meets the crystal, the eye.
const PLACES := {
	"crystal": {"from": Vector3(0.0, -0.42, -0.4), "step": Vector2(2.0, 2.7), "size": 0.92, "beam": 0.73, "goal": 0.60, "eye": [Vector3(0.0, 7.2, 4.4), Vector3(0.0, 0.6, -4.0), 50.0]},
	"lantern": {"from": Vector3(0.0, 0.0, 2.4), "step": Vector2(1.95, 2.2), "size": 1.0, "beam": 1.25, "goal": 1.95, "eye": [Vector3(0.0, 7.4, 8.6), Vector3(0.0, 0.3, -1.6), 46.0]},
}
var line := "mk_mirrors"
var _set: Array[Node3D] = []             # what belongs to the puzzle that is open
var _mirrors: Array = []                 # [node, place on the floor (x, z), its turn, its control]
var _goal := Vector2.ZERO
var _lamp: Array = []                    # [place, way of the light]
var _beam: Array[MeshInstance3D] = []
var _glints: Array[MeshInstance3D] = []
var _solving := false
var _hit := false
var _crystal: Node3D
signal _lit


func _ready() -> void:
	practice = true
	practice_line = "mk_mirrors"
	if game_title.is_empty():
		game_title = "আয়নার রহস্য"
	if at.is_empty():
		at = "crystal"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"points": 0} if at == "crystal" else {"dark": 1}
	super._build_scene()


func _spot(cell: Vector2i) -> Vector3:
	var p: Dictionary = PLACES[at]
	return (p["from"] as Vector3) + Vector3(cell.x * (p["step"] as Vector2).x, 0.0, -cell.y * (p["step"] as Vector2).y)


## The turn a mirror needs that takes light from `a` over `m` to `b`.
static func turn_for(a: Vector2, m: Vector2, b: Vector2) -> float:
	var n := (a - m).normalized() + (b - m).normalized()
	return atan2(n.x, n.y)


func _right_one(_tile: Tile) -> void:
	var puzzles: Array = PUZZLES[at]
	if _round > puzzles.size():
		return
	await wait(0.7)
	if not is_inside_tree():
		return
	for one: Control in [_paper] + _show + _tiles:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	_open_puzzle(puzzles[_round - 1])
	var view: Array = PLACES[at]["eye"]
	stage.call("look", view[0], view[1], view[2])
	task("আলোটা স্ফটিকে ফেলো")
	_doel.call("hush")                     # (her question about the letters is over)
	if _round <= 2 and at == "crystal":
		_doel.call("say", "mk_mirror_turn" if _round == 1 else "mk_mirror_again", "", 3.2)
	elif at == "lantern" and _round == 1:
		_doel.call("say", "mk_reflect", "", 3.2)
	if at == "crystal":                    # (nobody stands before a mirror)
		place.hero.visible = false
		place.doel.visible = false
	if at == "lantern":                    # (out of the way of the light)
		place.hero.position = Vector3(-1.9, 0.0, 0.2)
		place.doel.position = Vector3(1.9, 0.0, 0.3)
	_solving = true
	await _lit
	_solving = false
	if not is_inside_tree():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	joy(Vector2(800, 520))
	var end := Vector3(_goal.x, float(PLACES[at]["goal"]), _goal.y)
	var flash := place.add_glow(end + Vector3(0.0, 0.2, 0.4), Vector2(3.6, 3.6), Color("9BE8FF"), false, null, 0.95) as MeshInstance3D
	flash.scale = Vector3.ONE * 0.2
	flash.create_tween().tween_property(flash, "scale", Vector3.ONE * 1.25, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_set.append(flash)
	_set.append(place.add_glow(end + Vector3(0.0, 0.3, 0.6), Vector2(1.5, 1.5), Color.WHITE, false, null, 0.9))
	_set.append(place.add_glow(Vector3(end.x, float((PLACES[at]["from"] as Vector3).y) + 0.06, end.z + 0.9), Vector2(3.6, 3.0), Color("7FD8FF") if at == "crystal" else Color("FFD98A"), true, null, 0.6))      # (on the water, or on the floor)
	place.sparkle(end + Vector3(0.0, 0.5, 0.0), 16)
	for one: Array in _mirrors:
		(one[3] as Control).queue_free()
	await wait(1.3)
	if _round == rounds_total and is_inside_tree():
		await say(line + "_done", 2.8)
	_shut_puzzle()


func _open_puzzle(told: Dictionary) -> void:
	var p: Dictionary = PLACES[at]
	var flat := func(cell: Vector2i) -> Vector2: return Vector2(_spot(cell).x, _spot(cell).z)
	_goal = flat.call(told["goal"])
	var lamp_at: Vector2 = flat.call(told["lamp"][0])
	_lamp = [lamp_at, Vector2((told["lamp"][1] as Vector2i).x, -(told["lamp"][1] as Vector2i).y)]
	var foot := float((p["from"] as Vector3).y)
	var beam: float = p["beam"]
	_set.append(place.put("low_table" if at == "lantern" else "vale_stone", Vector3(lamp_at.x, foot - (0.0 if at == "lantern" else 0.1), lamp_at.y), 0.88 if at == "lantern" else 0.62))
	_set.append(place.put("glow_lantern", Vector3(lamp_at.x, beam - 0.55, lamp_at.y), 0.44))
	_set.append(place.put("glow_glass", Vector3(lamp_at.x, beam - 0.55, lamp_at.y), 0.44))
	_set.append(place.add_glow(Vector3(lamp_at.x, beam, lamp_at.y + 0.4), Vector2(2.4, 2.4), Color("FFD36E"), false, null, 0.9))
	if at == "crystal":
		_set.append(place.put("glow_crystal", Vector3(_goal.x, foot - 0.05, _goal.y), 0.95))
	var before := lamp_at
	var all: Array = told["mirrors"]
	for i in all.size():
		var here: Vector2 = flat.call(all[i][0])
		var next: Vector2 = flat.call(all[i + 1][0]) if i < all.size() - 1 else _goal
		var turn := turn_for(before, here, next) + int(all[i][1]) * TURN
		if at == "crystal":
			_set.append(place.put("vale_stone", Vector3(here.x, foot - 0.12, here.y), 0.55, i))
		var node: Node3D = place.put("glow_mirror", Vector3(here.x, foot, here.y), p["size"], turn)
		_set.append(node)
		var grip := Grip.new()
		var on: Vector2 = _on_screen(Vector3(here.x, beam, here.y))
		grip.size = Vector2(230, 210)
		grip.position = on - Vector2(115, 80)
		board.add_child(grip)
		grip.turned.connect(_turn.bind(i))
		_mirrors.append([node, here, turn, grip])
		before = here
	for k in all.size() + 1:
		var ray := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.13, 0.13, 1.0)
		ray.mesh = box
		var look := StandardMaterial3D.new()
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		look.albedo_color = Color(1.0, 0.90, 0.38, 0.96)
		look.disable_fog = true
		ray.material_override = look
		ray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		place.add_child(ray)
		_beam.append(ray)
		_glints.append(place.add_glow(Vector3.ZERO, Vector2(1.1, 1.1), Color("FFF3B8"), false, null, 0.9))
	_shine_on()


func _on_screen(p: Vector3) -> Vector2:
	var view: Array = PLACES[at]["eye"]
	stage.call("look", view[0], view[1], view[2])
	return board.get_transform().affine_inverse() * (stage.camera.unproject_position(p) as Vector2)


func _shut_puzzle() -> void:
	for one in _set + _beam + _glints:
		if is_instance_valid(one):
			(one as Node).queue_free()
	_set.clear()
	_beam.clear()
	_glints.clear()
	_mirrors.clear()
	place.hero.visible = true
	place.doel.visible = true
	place.hero.position = hero_at
	place.doel.position = doel_at
	stage.call("look", eye[0], eye[1], eye[2])


## Mirror i is turned by an eighth.
func _turn(way: int, i: int) -> void:
	if not _solving:
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var one: Array = _mirrors[i]
	one[2] = float(one[2]) + way * TURN
	var node := one[0] as Node3D
	var go := node.create_tween()
	go.tween_method(func(a: float) -> void:
		node.rotation.y = a
		_shine_on(), node.rotation.y, float(one[2]), 0.28).set_trans(Tween.TRANS_SINE)
	go.tween_callback(func() -> void:
		if _hit and _solving:
			_lit.emit())


## The light, from its lamp over every mirror it meets with its glass, to the crystal or into the dark.
func _shine_on() -> void:
	var turns: Array = _mirrors.map(func(one: Array) -> Array: return [one[1], (one[0] as Node3D).rotation.y])
	var way := path_of(_lamp[0], _lamp[1], turns, _goal)
	_hit = way[-1] == _goal
	var beam: float = PLACES[at]["beam"]
	for k in _beam.size():
		_beam[k].visible = k < way.size() - 1
		if k < _glints.size():
			_glints[k].visible = false
		if not _beam[k].visible:
			continue
		var a := Vector3(way[k].x, beam, way[k].y)
		var b := Vector3(way[k + 1].x, float(PLACES[at]["goal"]) if way[k + 1] == _goal else beam, way[k + 1].y)
		if k < _glints.size():                # (a glint on every mirror the light leaves again)
			_glints[k].visible = k > 0
			_glints[k].position = a + Vector3(0.0, 0.0, 0.25)
		_beam[k].position = (a + b) * 0.5
		_beam[k].basis = Basis.looking_at((b - a).normalized()) * Basis.from_scale(Vector3(1.0, 1.0, a.distance_to(b)))


## The corners of a way of light on the floor (pure reckoning; the tests ask it too): `mirrors` [[place, turn] ..].
static func path_of(from: Vector2, dir: Vector2, mirrors: Array, goal: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = [from]
	var last := -1
	for step in mirrors.size() + 1:
		var best := INF
		var who := -2
		for i in mirrors.size() + 1:
			var there: Vector2 = goal if i == mirrors.size() else mirrors[i][0]
			var to := there - out[-1]
			if i != last and to.dot(dir) > 0.1 and absf(to.cross(dir)) < 0.42 and to.dot(dir) < best:
				best = to.dot(dir)
				who = i
		if who == -2:
			out.append(out[-1] + dir * 6.0)
			return out
		out.append(goal if who == mirrors.size() else mirrors[who][0])
		if who == mirrors.size():
			return out
		var n := Vector2(sin(mirrors[who][1]), cos(mirrors[who][1]))
		if dir.dot(n) > -0.12:               # (on its back or its edge: there it ends)
			return out
		dir = dir - 2.0 * dir.dot(n) * n
		last = who
	out.append(out[-1] + dir * 6.0)
	return out


func _start_round(question: Dictionary) -> void:
	_paper.modulate.a = 1.0
	super._start_round(question)


func right_move() -> Array:
	if not _solving:
		return super.right_move()
	var told: Array = PUZZLES[at][_round - 1]["mirrors"]
	var before: Vector2 = _lamp[0]
	for i in _mirrors.size():
		var here: Vector2 = _mirrors[i][1]
		var next: Vector2 = _mirrors[i + 1][1] if i < told.size() - 1 else _goal
		var off := wrapf(float(_mirrors[i][2]) - turn_for(before, here, next), -PI, PI)
		if absf(off) > 0.1:
			var grip := _mirrors[i][3] as Control
			return ["tap", grip.position + Vector2(grip.size.x * (0.8 if off < 0.0 else 0.2), grip.size.y * 0.8), Vector2.ZERO]
		before = here
	return ["", Vector2.ZERO, Vector2.ZERO]


## What a finger takes hold of over a mirror: two arrows under it; its halves turn it left and right, so does drawing.
class Grip extends Control:
	signal turned(way: int)
	var _from := INF
	var _drawn := false

	func _draw() -> void:
		for s: int in [-1, 1]:
			var c := Vector2(size.x * (0.5 + 0.30 * s), size.y * 0.84)
			draw_circle(c, 40.0, Color(1, 1, 1, 0.92), true, -1.0, true)
			draw_circle(c, 40.0, Color("E8A92B"), false, 6.0, true)
			var pts := PackedVector2Array()
			for k in 15:
				pts.append(c + Vector2.from_angle(-PI * 0.5 + s * (-1.2 + 2.9 * k / 14.0)) * 20.0)
			draw_polyline(pts, Color("1E6E5C"), 8.0, true)
			var tip := pts[-1]
			var along := (pts[-1] - pts[-3]).normalized()
			draw_colored_polygon(PackedVector2Array([tip + along * 17.0, tip + along.orthogonal() * 14.0, tip - along.orthogonal() * 14.0]), Color("1E6E5C"))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			if (event as InputEventMouseButton).pressed:
				_from = (event as InputEventMouseButton).position.x
				_drawn = false
			else:
				if not _drawn and _from != INF:
					turned.emit(1 if _from > size.x * 0.5 else -1)
				_from = INF
		elif event is InputEventMouseMotion and _from != INF:
			var gone := (event as InputEventMouseMotion).position.x - _from
			if absf(gone) > 60.0:
				_drawn = true
				_from += signf(gone) * 60.0
				turned.emit(int(signf(gone)))
