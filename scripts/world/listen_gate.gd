extends Node3D
## ListenGate — one row of three letter gates (one per lane) for the
## "Listen & Pick" mode. The runner passes under the board of the lane it is in.
## Built from simple shared meshes and materials so it stays cheap on phones.
## Each gate is a little village toron: two bamboo poles with a crossbar and a
## marigold (genda) garland, built once in code and shared by every gate.
## A right answer makes flowers open round the board and petals burst out.

const BOARD_CENTER_Y: float = 2.75
const FRAME_SIZE := Vector3(1.74, 1.34, 0.10)
const FACE_SIZE := Vector3(1.50, 1.10, 0.05)
const POST_HALF_SPACING: float = 0.82
const POST_RADIUS: float = 0.07
const LETTER_FONT_SIZE: int = 220
const LETTER_PIXEL_SIZE: float = 0.0040
const LETTER_OUTLINE_SIZE: int = 18
const CROSSBAR_Y: float = BOARD_CENTER_Y + 0.86

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const COLOR_BAMBOO_A := Color(0.56, 0.60, 0.24)
const COLOR_BAMBOO_B := Color(0.48, 0.53, 0.20)
const COLOR_BAMBOO_NODE := Color(0.36, 0.34, 0.14)
const COLOR_MARIGOLD: Array[Color] = [Color(1.0, 0.52, 0.06), Color(1.0, 0.76, 0.12)]
const COLOR_GARLAND_LEAF := Color(0.30, 0.55, 0.22)
const COLOR_BLOOM: Array[Color] = [Color("F28DB2"), Color("FFD166"), Color("FFFFFF"), Color("FF8A3D")]

const LANE_COLORS: Array[Color] = [
	Color("2F80ED"),   # left: blue
	Color("F2994A"),   # middle: orange
	Color("9B51E0"),   # right: purple
]
const COLOR_FACE := Color("FFF8E6")
const COLOR_CORRECT := Color("3CC25B")
const COLOR_WRONG := Color("E5534B")
const COLOR_DIM := Color("9A9A9A")
const COLOR_LETTER := Color("1E3A2A")
const COLOR_BUSH := Color("4E9A3A")
const COLOR_FLOWERS: Array[Color] = [Color("F28DB2"), Color("FFD166")]
const COLOR_FLOWER_CENTRE := Color("F8F3E0")

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

var _gates: Array[Node3D] = []
var _frames: Array[MeshInstance3D] = []
var _strips: Array[MeshInstance3D] = []
var _labels: Array[Label3D] = []
var _shown_result: bool = false


# =============================================================================
# Spawning (called from ObstacleSpawner for each new chunk in listen mode)
# =============================================================================

static func spawn_for_chunk(chunk: Node3D, chunk_length: float) -> void:
	# Track positions use the chunk container's space: chunks are created at
	# z = 20, 0, -20, ... so chunk.position.z is a stable track coordinate.
	var chunk_start: float = chunk.position.z
	var chunk_end: float = chunk_start - chunk_length
	var next_z: float = float(GameManager.get_meta(ListenManager.NEXT_TRACK_Z_KEY, -ListenManager.FIRST_GATE_DISTANCE))
	var gap: float = ListenManager.get_gate_gap()

	while next_z > chunk_end:
		if next_z <= chunk_start:
			_create_row(chunk, next_z - chunk_start)
		next_z -= gap

	GameManager.set_meta(ListenManager.NEXT_TRACK_Z_KEY, next_z)
	# Fireflies, butterflies and soft bumps between the gates.
	preload("res://scripts/world/listen_extras.gd").spawn_for_chunk(chunk, chunk_length, ListenManager.run_weather)


static func _create_row(chunk: Node3D, local_z: float) -> void:
	var row := Node3D.new()
	row.set_script(load("res://scripts/world/listen_gate.gd"))
	row.name = "ListenGateRow"
	row.position = Vector3(0.0, 0.0, local_z)
	var question: Dictionary = ListenManager.create_row_question()
	row.set_meta("listen_question", question)
	row.add_to_group("listen_gate_rows")
	chunk.add_child(row)
	row.call("setup", question)


# =============================================================================
# Visuals
# =============================================================================

func setup(question: Dictionary) -> void:
	var letters: Array = question.get("letters", [])
	for lane in GameManager.LANE_COUNT:
		var letter_text := ""
		var is_flower := false
		if lane < letters.size():
			var entry: Dictionary = letters[lane]
			letter_text = str(entry.get("letter", ""))
			is_flower = bool(entry.get("flower", false))
		if is_flower:
			_build_flower(lane)
		else:
			_build_gate(lane, letter_text)


## Intro levels use only two letter lanes; the third lane gets a flower bush
## instead of a gate, so the child has one choice less to think about.
func _build_flower(lane: int) -> void:
	var gate := Node3D.new()
	gate.name = "Flower%d" % lane
	gate.position = Vector3(GameManager.LANE_POSITIONS[lane], 0.0, 0.0)
	add_child(gate)
	_gates.append(gate)
	_frames.append(null)
	_strips.append(null)
	_labels.append(null)

	var bush := MeshInstance3D.new()
	bush.mesh = _get_sphere_mesh("bush", 0.55)
	bush.material_override = _get_material("bush", COLOR_BUSH)
	bush.position = Vector3(0.0, 0.42, 0.0)
	bush.scale = Vector3(1.25, 0.8, 1.0)
	bush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(bush)

	var petal_spots: Array[Vector3] = [
		Vector3(-0.32, 0.78, 0.22), Vector3(0.05, 0.92, 0.30), Vector3(0.36, 0.74, 0.18),
		Vector3(-0.12, 0.70, 0.46), Vector3(0.24, 0.62, 0.44),
	]
	for i in petal_spots.size():
		var flower := MeshInstance3D.new()
		flower.mesh = _get_sphere_mesh("flower", 0.15)
		flower.material_override = _get_material("flower_%d" % (i % 2), COLOR_FLOWERS[i % 2])
		flower.position = petal_spots[i]
		flower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(flower)
		var centre := MeshInstance3D.new()
		centre.mesh = _get_sphere_mesh("flower_centre", 0.06)
		centre.material_override = _get_material("flower_centre", COLOR_FLOWER_CENTRE)
		centre.position = petal_spots[i] + Vector3(0.0, 0.0, 0.12)
		centre.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(centre)


func _build_gate(lane: int, letter_text: String) -> void:
	var gate := Node3D.new()
	gate.name = "Gate%d" % lane
	gate.position = Vector3(GameManager.LANE_POSITIONS[lane], 0.0, 0.0)
	add_child(gate)
	_gates.append(gate)

	var lane_color: Color = LANE_COLORS[lane % LANE_COLORS.size()]
	# Bamboo poles, crossbar and marigold garland: one shared mesh.
	var toron := MeshInstance3D.new()
	toron.mesh = _get_toron_mesh()
	toron.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(toron)

	var frame := MeshInstance3D.new()
	frame.mesh = _get_box_mesh("frame", FRAME_SIZE)
	frame.material_override = _get_material("lane_%d" % lane, lane_color)
	frame.position = Vector3(0.0, BOARD_CENTER_Y, 0.0)
	gate.add_child(frame)
	_frames.append(frame)

	var face := MeshInstance3D.new()
	face.mesh = _get_box_mesh("face", FACE_SIZE)
	face.material_override = _get_material("face", COLOR_FACE)
	face.position = Vector3(0.0, BOARD_CENTER_Y, FRAME_SIZE.z * 0.5)
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(face)

	# Coloured strip on the road so small kids can see which lane is which.
	var strip := MeshInstance3D.new()
	strip.mesh = _get_box_mesh("strip", Vector3(1.55, 0.03, 1.2))
	strip.material_override = _get_material("lane_%d" % lane, lane_color)
	strip.position = Vector3(0.0, 0.03, 0.0)
	strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(strip)
	_strips.append(strip)

	var label := Label3D.new()
	label.text = letter_text
	label.font_size = LETTER_FONT_SIZE
	label.pixel_size = LETTER_PIXEL_SIZE
	label.outline_size = LETTER_OUTLINE_SIZE
	label.outline_modulate = Color.WHITE
	label.modulate = COLOR_LETTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.double_sided = false
	label.position = Vector3(0.0, BOARD_CENTER_Y + 0.05, FRAME_SIZE.z * 0.5 + FACE_SIZE.z * 0.5 + 0.02)
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
		# Letter shapes with joining strokes (forms stage) can be wider than
		# the board: shrink them to fit.
		if letter_text.length() > 1:
			var width: float = UITheme.font_arabic.get_string_size(letter_text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTER_FONT_SIZE).x * LETTER_PIXEL_SIZE
			var room: float = FACE_SIZE.x * 0.92
			if width > room:
				label.font_size = maxi(110, int(float(LETTER_FONT_SIZE) * room / width))
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(label)
	_labels.append(label)


## Called by ListenManager when the row reaches the runner. After a miss the
## right gate glows and pulses a few times, so the child sees which one it was.
func show_result(correct_lane: int, chosen_lane: int) -> void:
	if _shown_result:
		return
	_shown_result = true
	var was_wrong: bool = correct_lane != chosen_lane
	for lane in _gates.size():
		var gate := _gates[lane]
		var tween := gate.create_tween()
		if _frames[lane] == null:
			# Flower lane: nothing to colour, just shrink it away a little.
			tween.tween_property(gate, "scale", Vector3(0.85, 0.85, 0.85), 0.2)
			continue
		if lane == correct_lane:
			var key := "correct_glow" if was_wrong else "correct"
			_frames[lane].material_override = _get_material(key, COLOR_CORRECT, was_wrong)
			_strips[lane].material_override = _get_material(key, COLOR_CORRECT, was_wrong)
			var pulses: int = 3 if was_wrong else 1
			for i in pulses:
				tween.tween_property(gate, "scale", Vector3(1.25, 1.25, 1.25), 0.12).set_ease(Tween.EASE_OUT)
				tween.tween_property(gate, "scale", Vector3.ONE, 0.16).set_ease(Tween.EASE_IN)
			if not was_wrong:
				_bloom(gate)
		elif lane == chosen_lane:
			# Gentle: no red. The chosen board goes quiet and gives a small
			# "not this one" sway, while the right one glows.
			_frames[lane].material_override = _get_material("dim", COLOR_DIM)
			_strips[lane].material_override = _get_material("dim", COLOR_DIM)
			_labels[lane].modulate = Color(COLOR_LETTER, 0.5)
			tween.tween_property(gate, "rotation:z", 0.08, 0.12).set_trans(Tween.TRANS_SINE)
			tween.tween_property(gate, "rotation:z", -0.06, 0.16).set_trans(Tween.TRANS_SINE)
			tween.tween_property(gate, "rotation:z", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
			tween.parallel().tween_property(gate, "scale", Vector3(0.9, 0.9, 0.9), 0.14)
		else:
			_frames[lane].material_override = _get_material("dim", COLOR_DIM)
			_strips[lane].material_override = _get_material("dim", COLOR_DIM)
			_labels[lane].modulate = Color(COLOR_LETTER, 0.35)
			tween.tween_property(gate, "scale", Vector3(0.85, 0.85, 0.85), 0.2)


## Right answer: flowers open all round the board and petals burst out.
func _bloom(gate: Node3D) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = _get_bloom_mesh()
	ring.position = Vector3(0.0, BOARD_CENTER_Y, FRAME_SIZE.z * 0.5 + 0.04)
	ring.scale = Vector3(0.01, 0.01, 0.01)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(ring)
	var tween := ring.create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var amount: int = _petal_amount()
	if amount <= 0:
		return
	var petals := CPUParticles3D.new()
	petals.name = "Petals"
	petals.position = Vector3(0.0, BOARD_CENTER_Y + 0.2, 0.3)
	petals.one_shot = true
	petals.explosiveness = 0.95
	petals.amount = amount
	petals.lifetime = 1.1
	petals.mesh = _get_petal_mesh()
	petals.material_override = _get_petal_material()
	petals.direction = Vector3(0.0, 1.0, 0.4)
	petals.spread = 75.0
	petals.initial_velocity_min = 2.6
	petals.initial_velocity_max = 4.6
	petals.gravity = Vector3(0.0, -6.5, 0.0)
	petals.angular_velocity_min = -360.0
	petals.angular_velocity_max = 360.0
	petals.scale_amount_min = 0.7
	petals.scale_amount_max = 1.3
	petals.particle_flag_align_y = false
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.33, 0.66, 1.0])
	ramp.colors = PackedColorArray(COLOR_BLOOM)
	petals.color_initial_ramp = ramp
	petals.emitting = true
	gate.add_child(petals)


static func _petal_amount() -> int:
	match GraphicsSettings.get_level():
		"low":
			return 0
		"medium":
			return 14
	return 26


static func _get_petal_mesh() -> QuadMesh:
	if not _meshes.has("petal"):
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.12, 0.09)
		_meshes["petal"] = mesh
	return _meshes["petal"]


static func _get_petal_material() -> StandardMaterial3D:
	if not _materials.has("petal"):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials["petal"] = mat
	return _materials["petal"]


## Two bamboo poles with node rings, a crossbar on top, and a marigold garland
## that sags across the front with two short strands hanging at the poles.
static func _get_toron_mesh() -> ArrayMesh:
	if _meshes.has("toron"):
		return _meshes["toron"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var pole_top: float = CROSSBAR_Y + 0.12
	for side: float in [-1.0, 1.0]:
		var x: float = POST_HALF_SPACING * side
		var segments: int = 5
		for k in segments:
			var y0: float = pole_top * float(k) / float(segments)
			var y1: float = pole_top * float(k + 1) / float(segments)
			VM._stick(st, Vector3(x, y0, 0.0), Vector3(x, y1, 0.0), POST_RADIUS, COLOR_BAMBOO_A if k % 2 == 0 else COLOR_BAMBOO_B)
			VM._stick(st, Vector3(x, y1 - 0.03, 0.0), Vector3(x, y1 + 0.03, 0.0), POST_RADIUS * 1.35, COLOR_BAMBOO_NODE)
	# Crossbar, a little wider than the poles, tied with a node at each end.
	var bar_half: float = POST_HALF_SPACING + 0.12
	VM._stick(st, Vector3(-bar_half, CROSSBAR_Y, 0.0), Vector3(bar_half, CROSSBAR_Y, 0.0), POST_RADIUS * 0.9, COLOR_BAMBOO_A)
	for side: float in [-1.0, 1.0]:
		var x: float = POST_HALF_SPACING * side
		VM._stick(st, Vector3(x - 0.05, CROSSBAR_Y, 0.0), Vector3(x + 0.05, CROSSBAR_Y, 0.0), POST_RADIUS * 1.3, COLOR_BAMBOO_NODE)
	# Garland: marigold heads along a sagging curve in front of the frame top.
	var z: float = FRAME_SIZE.z * 0.5 + 0.08
	var heads: int = 13
	var sag: float = 0.30
	for i in heads:
		var t: float = float(i) / float(heads - 1)
		var x: float = lerpf(-POST_HALF_SPACING, POST_HALF_SPACING, t)
		var y: float = CROSSBAR_Y - 0.06 - sag * (1.0 - pow(2.0 * t - 1.0, 2.0))
		VM._blob(st, Vector3(x, y, z), Vector3(0.095, 0.095, 0.07), COLOR_MARIGOLD[i % 2])
		if i % 3 == 1:
			VM._blob(st, Vector3(x, y + 0.07, z - 0.03), Vector3(0.06, 0.025, 0.04), COLOR_GARLAND_LEAF)
	for side: float in [-1.0, 1.0]:
		var x: float = POST_HALF_SPACING * side + 0.02 * side
		for k in 4:
			var y: float = CROSSBAR_Y - 0.14 - 0.16 * float(k)
			VM._blob(st, Vector3(x, y, z), Vector3(0.085, 0.085, 0.065), COLOR_MARIGOLD[(k + 1) % 2])
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	_meshes["toron"] = mesh
	return mesh


## A ring of little flowers round the board, opened (scaled up) on a right answer.
static func _get_bloom_mesh() -> ArrayMesh:
	if _meshes.has("bloom"):
		return _meshes["bloom"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var hx: float = FRAME_SIZE.x * 0.5 + 0.02
	var hy: float = FRAME_SIZE.y * 0.5 + 0.02
	var spots: Array[Vector2] = []
	for i in 5:
		var t: float = lerpf(-1.0, 1.0, float(i) / 4.0)
		spots.append(Vector2(t * hx, -hy))
	for i in 3:
		var t: float = lerpf(-0.6, 0.6, float(i) / 2.0)
		spots.append(Vector2(-hx, t * hy))
		spots.append(Vector2(hx, t * hy))
	for i in spots.size():
		var c := Vector3(spots[i].x, spots[i].y, 0.0)
		var color: Color = COLOR_BLOOM[i % COLOR_BLOOM.size()]
		var petals: int = 6
		for k in petals:
			var a: float = TAU * float(k) / float(petals)
			var tip := c + Vector3(cos(a) * 0.17, sin(a) * 0.17, 0.02)
			var l := c + Vector3(cos(a - 0.4) * 0.06, sin(a - 0.4) * 0.06, 0.02)
			var r := c + Vector3(cos(a + 0.4) * 0.06, sin(a + 0.4) * 0.06, 0.02)
			VM._tri(st, l, tip, r, color if k % 2 == 0 else color.darkened(0.08))
		VM._blob(st, c + Vector3(0.0, 0.0, 0.03), Vector3(0.045, 0.045, 0.03), Color(1.0, 0.85, 0.2))
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	_meshes["bloom"] = mesh
	return mesh


static func _get_box_mesh(key: String, size: Vector3) -> BoxMesh:
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	return _meshes[key]


static func _get_sphere_mesh(key: String, radius: float) -> SphereMesh:
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 10
		mesh.rings = 6
		_meshes[key] = mesh
	return _meshes[key]


static func _get_material(key: String, color: Color, glow: bool = false) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.8
		if glow:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 1.6
		_materials[key] = mat
	return _materials[key]
