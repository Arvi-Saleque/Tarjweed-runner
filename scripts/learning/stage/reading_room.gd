extends "res://scripts/learning/activities/place_stage.gd"
## ReadingRoom - the village's own reading room (levels 1.18 and 1.19, and small in "আমার গ্রাম"): an unfinished wooden house
## open to the front, with three empty holes for windows, two empty racks and no roof. What is put in comes piece by
## piece. The carpet, the curtains and the lamp are the child's own choice and are kept ("my_library").

const Letters3D = preload("res://scripts/learning/stages/letters3d.gd")
const HOLES: Array[Vector3] = [Vector3(-3.4, 1.90, -2.60), Vector3(0.0, 1.90, -2.60), Vector3(3.4, 1.90, -2.60)]
const RACKS: Array[Vector3] = [Vector3(-1.7, 0.0, -2.26), Vector3(1.7, 0.0, -2.26)]
## The four wooden letters the child has put together hang here.
const PLATES: Array[Vector3] = [Vector3(4.72, 2.15, -2.45), Vector3(1.7, 2.92, -2.45), Vector3(-1.7, 2.92, -2.45), Vector3(-4.72, 2.15, -2.45)]
const PLATE := 0.72
const SHELVES: Array[float] = [1.60, 0.95, 0.30]
const CARPETS: Array[Color] = [Color(1.0, 1.0, 1.0), Color(0.55, 0.95, 0.80), Color(0.70, 0.78, 1.0)]
const CURTAINS: Array[Color] = [Color("E8574E"), Color("F2B233"), Color("4FA3D9")]
const LAMPS: Array[String] = ["feast_lantern", "lamp_glass", "firefly_jar"]
const LAMP_SIZE: Array[float] = [0.62, 2.2, 0.42]
const COVERS: Array[Color] = [Color("D9473F"), Color("2E8FB8"), Color("3E9B57"), Color("E59A2B"), Color("8659B5"), Color("D3588F")]

var windows: Array = [null, null, null]
var room: Node3D                       # all of the house
var _carpet: Node3D
var _drapes: Array[Node3D] = []
var _hung: Array[Node3D] = []


static func kept() -> Array:
	var made: Variant = SaveManager.get_setting("my_library", [])
	if not made is Array or (made as Array).size() != 3:
		return [0, 0, 0]
	return (made as Array).map(func(k: Variant) -> int: return clampi(int(k), 0, 2))


static func keep(carpet: int, curtain: int, lamp: int) -> void:
	SaveManager.set_setting("my_library", [carpet, curtain, lamp])


## done: the whole room as the child has made it.
static func build(into: Control, done: bool = false) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	into.world.add_child(here)
	here.call("_fill")
	if done:
		here.call("finish")
	return here


## Only the house as the child has made it, to stand somewhere else ("আমার গ্রাম").
static func house(into: Control, parent: Node3D) -> Node3D:
	var here := new() as Node3D
	here.set("stage", into)
	parent.add_child(here)
	here.set_process(false)
	var all := Node3D.new()
	here.set("room", all)
	here.add_child(all)
	here.call("_part", "lib_room", Vector3.ZERO)
	here.call("finish")
	return here


static func is_built() -> bool:
	var made: Variant = SaveManager.get_setting("my_library", [])
	return made is Array and (made as Array).size() == 3


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	surface = -1.0
	stage.call("set_mood", "morning")
	stage.sun.rotation_degrees = Vector3(-46.0, 28.0, 0.0)
	stage.call("add_ground", Color("7FB04A"), Vector2(140, 140), -0.10)
	room = Node3D.new()
	add_child(room)
	_part("lib_room", Vector3.ZERO)
	for one: Array in [["mango", -4.6, -9.0, 1.3], ["coconut", 1.6, -8.0, 1.1], ["krishnachura", 5.4, -10.0, 1.3], ["coconut_b", 9.6, -4.0, 1.2], ["mango", -10.4, -4.4, 1.3], ["bush_hibiscus", -7.0, 0.6, 1.0], ["bush_pink", 7.0, 0.4, 1.0], ["bush", 7.4, 2.8, 0.8], ["bush_hibiscus", -3.0, -4.8, 1.0], ["bush", 3.8, -5.0, 1.0]]:
		stage.call("add_nature", one[0], Vector3(one[1], -0.1, one[2]), one[3], one[1] * 1.7, self)
	for one: Array in [["grass_a", -6.4, 3.4], ["flower_yellow", -6.0, 4.4], ["grass_b", 6.3, 4.0], ["flower_red", 6.8, 4.8], ["flower_pink", -7.4, 2.8]]:
		stage.call("add_nature", one[0], Vector3(one[1], -0.1, one[2]), 1.0, one[1], self)
	stage.call("add_clouds", 4, 11.0, -44.0)
	add_folk([])
	add_effects()


func _part(kind: String, at: Vector3, size: float = 1.0, turn: float = 0.0) -> Node3D:
	return put(kind, at, size, turn, room)


func add_window(i: int) -> Node3D:
	windows[i] = _part("lib_window", HOLES[i])
	return windows[i]


func add_racks() -> void:
	for at in RACKS:
		_part("lib_rack", at)


func board_at(rack: int, shelf: int) -> Vector3:
	return RACKS[rack] + Vector3(0.0, SHELVES[shelf], 0.0)


func add_board(rack: int, shelf: int) -> Node3D:
	return _part("lib_board", board_at(rack, shelf))


## A standing book; with a letter on its cover, else one of the many.
func book(color: Color, letter: String = "", parent: Node3D = null) -> Node3D:
	var out := Node3D.new()
	(parent if parent else room).add_child(out)
	tint(put("lib_book", Vector3.ZERO, 1.0, 0.0, out), color)
	if letter != "":
		var face: Node3D = Letters3D.letter(letter, Vector2(0.28, 0.34), Color("FFF6DC"))
		var on := Node3D.new()
		on.position = Vector3(0.0, 0.30, 0.076)
		on.add_child(face)
		out.add_child(on)
	return out


## Nameless books, side by side, their backs to us (one thing to draw).
func fill_shelf(rack: int, shelf: int, from: float = -0.66, to: float = 0.66) -> void:
	var one := _part("lib_book", Vector3.ZERO) as MeshInstance3D
	var many := MultiMesh.new()
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.use_colors = true
	many.mesh = one.mesh
	many.instance_count = floori((to - from) / 0.145) + 1
	var row := MultiMeshInstance3D.new()
	row.multimesh = many
	row.material_override = one.material_override if one.material_override else one.get_active_material(0)
	row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	row.position = board_at(rack, shelf)
	for i in many.instance_count:
		var k := rack * 7 + shelf * 3 + i
		many.set_instance_transform(i, Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * (0.74 + 0.08 * (k % 3))), Vector3(from + 0.145 * i, 0.03, 0.0)))
		many.set_instance_color(i, COVERS[k % COVERS.size()])
	room.add_child(row)
	one.queue_free()


func set_carpet(k: int) -> Node3D:
	if _carpet:
		_carpet.queue_free()
	_carpet = _part("hall_rug", Vector3(0.0, 0.012, 0.35), 0.92)
	tint(_carpet, CARPETS[k])
	return _carpet


func set_curtains(k: int) -> void:
	for old in _drapes:
		old.queue_free()
	_drapes.clear()
	for at in HOLES:
		var one := _part("lib_curtain", at + Vector3(0.0, 0.02, 0.24))
		tint(one, CURTAINS[k])
		_drapes.append(one)


func set_lamps(k: int) -> void:
	for old in _hung:
		old.queue_free()
	_hung.clear()
	for x: float in [-3.1, 3.1]:
		_hung.append(_part(LAMPS[k], Vector3(x, 2.55 if k != 2 else 2.70, 0.4), LAMP_SIZE[k]))


func hang_plates() -> void:
	var made: Variant = SaveManager.get_setting("my_plates", [])
	if not made is Array:
		return
	for i in mini((made as Array).size(), PLATES.size()):
		var letter := str(ListenManager.get_letter(str(made[i])).get("letter", ""))
		if letter.is_empty():
			continue
		var plate: Node3D = Letters3D.sign(stage, letter, PLATE)
		room.add_child(plate)
		plate.position = PLATES[i]


func light_lamps() -> void:
	for one in _hung:
		bright(one, 0.9)
		add_glow(one.position + Vector3(0.0, 0.35, 0.1), Vector2(2.6, 2.6), Color(1.0, 0.80, 0.42, 0.85), false, room)


func finish() -> void:
	var own := kept()
	for i in 3:
		add_window(i)
	add_racks()
	for rack in 2:
		for shelf in 3:
			add_board(rack, shelf)
			fill_shelf(rack, shelf)
	_part("lib_roof", Vector3.ZERO)
	set_carpet(own[0])
	set_curtains(own[1])
	set_lamps(own[2])
	light_lamps()
	hang_plates()
