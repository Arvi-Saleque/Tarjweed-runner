extends RefCounted
## Letters3D - Arabic letters as real, thick things: the game's own Arabic font,
## shaped by the engine and pushed out a little. Nothing is drawn by hand: a
## letter keeps exactly the look it has on the lesson cards.

const GREEN := Color("0B6B43")
const FACE := 0.034          # the cream face of a sign lies so far before its middle

static var _cache: Dictionary = {}


static func font() -> Font:
	return UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font


static func look(color: Color = GREEN) -> StandardMaterial3D:
	var key := "look" + color.to_html()
	if not _cache.has(key):
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 0.8
		material.metallic_specular = 0.0   # (a gleam made one letter paler than its twin)
		_cache[key] = material
	return _cache[key]


## The letter as a mesh, and its box (metres, at pixel size 0.01).
static func mesh(text: String) -> TextMesh:
	if not _cache.has(text):
		var made := TextMesh.new()
		made.font = font()
		made.font_size = 100
		made.pixel_size = 0.01
		made.depth = 0.10
		made.curve_step = 1.0
		made.text = text
		_cache[text] = made
	return _cache[text]


## The letter, its middle at the origin, as large as `room` allows (metres).
static func letter(text: String, room: Vector2, color: Color = GREEN) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = "Letter"
	node.mesh = mesh(text)
	node.material_override = look(color)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var box := node.mesh.get_aabb()
	var size := minf(room.x / maxf(box.size.x, 0.01), room.y / maxf(box.size.y, 0.01))
	size = minf(size, room.y / 0.62)
	node.scale = Vector3(size, size, 0.45)
	node.position = -box.get_center() * node.scale
	return node


## A golden sign with its letter, the middle at the origin, looking to +z.
static func sign(stage: Control, text: String, size: float = 1.0) -> Node3D:
	var out := Node3D.new()
	var plate := stage.call("add_village", "sign_plate", Vector3.ZERO, 1.0, 0.0, out) as MeshInstance3D
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glyph := letter(text, Vector2(0.66, 0.62))
	glyph.position.z += FACE + 0.022
	out.add_child(glyph)
	out.scale = Vector3.ONE * size
	return out


## A letter taken apart as it is written: {"body": mesh, "dots": [[middle, size], ...], "box": AABB}, all
## in the letter's own metres. The parts are found in the font's own shape, so a dot that is put
## back stands exactly where the font has it.
static func parts(text: String) -> Dictionary:
	var key := "parts" + text
	if _cache.has(key):
		return _cache[key]
	var arrays := mesh(text).get_mesh_arrays()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(points.size()))
	# Corners at the same place belong together; triangles tie them into pieces.
	var place := {}
	var up: Array[int] = []
	var own := PackedInt32Array()
	own.resize(points.size())
	for i in points.size():
		var at := Vector2i(roundi(points[i].x * 2000.0), roundi(points[i].y * 2000.0))
		if not place.has(at):
			place[at] = up.size()
			up.append(up.size())
		own[i] = place[at]
	var top := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for t in range(0, index.size(), 3):
		var a: int = top.call(own[index[t]])
		for k in [1, 2]:
			up[top.call(own[index[t + k]])] = a
			a = top.call(a)
	var boxes := {}
	for i in points.size():
		var piece: int = top.call(own[i])
		boxes[piece] = (boxes[piece] as AABB).expand(points[i]) if boxes.has(piece) else AABB(points[i], Vector3.ZERO)
	var body := -1
	for piece: int in boxes:
		if body < 0 or (boxes[piece] as AABB).size.length() > (boxes[body] as AABB).size.length():
			body = piece
	# A joined shape: the arm (kashida) lies beside the body as a piece of its own. It is no dot; it belongs to the body.
	if text.contains("\u0640"):
		var more := true
		while more:
			more = false
			for piece: int in boxes.keys():
				var arm: AABB = boxes[piece]
				var whole: AABB = boxes[body]
				var middle := arm.get_center()
				if piece != body and (middle.x < whole.position.x or middle.x > whole.end.x) and middle.y > whole.position.y and middle.y < whole.end.y and arm.size.x > arm.size.y:
					boxes[body] = whole.merge(arm)
					boxes.erase(piece)
					up[piece] = body
					more = true
					break
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t in range(0, index.size(), 3):
		if top.call(own[index[t]]) == top.call(body):
			for k in 3:
				tool.set_normal(normals[index[t + k]])
				tool.add_vertex(points[index[t + k]])
	var dots: Array = []
	for piece: int in boxes:
		if piece != body:
			dots.append([(boxes[piece] as AABB).get_center(), (boxes[piece] as AABB).size.x])
	dots.sort_custom(func(a: Array, b: Array) -> bool: return (a[0] as Vector3).x > (b[0] as Vector3).x)
	_cache[key] = {"body": tool.commit(), "dots": dots, "box": boxes[body]}
	return _cache[key]
