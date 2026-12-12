extends Node3D
## ListenGate — one row of three letter gates (one per lane) for the
## "Listen & Pick" mode. The runner passes under the board of the lane it is in.
## Built from simple shared meshes and materials so it stays cheap on phones.

const BOARD_CENTER_Y: float = 2.75
const FRAME_SIZE := Vector3(1.74, 1.34, 0.10)
const FACE_SIZE := Vector3(1.50, 1.10, 0.05)
const POST_HALF_SPACING: float = 0.82
const POST_RADIUS: float = 0.07
const LETTER_FONT_SIZE: int = 200
const LETTER_PIXEL_SIZE: float = 0.0042

const LANE_COLORS: Array[Color] = [
	Color("2F80ED"),   # left: blue
	Color("F2994A"),   # middle: orange
	Color("9B51E0"),   # right: purple
]
const COLOR_FACE := Color("FFF8E6")
const COLOR_POST := Color("8A5A35")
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
	var post_height: float = BOARD_CENTER_Y + FRAME_SIZE.y * 0.5
	for side in [-1.0, 1.0]:
		var post := MeshInstance3D.new()
		post.mesh = _get_post_mesh(post_height)
		post.material_override = _get_material("post", COLOR_POST)
		post.position = Vector3(POST_HALF_SPACING * side, post_height * 0.5, 0.0)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(post)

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
	label.outline_size = 0
	label.modulate = COLOR_LETTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.double_sided = false
	label.position = Vector3(0.0, BOARD_CENTER_Y + 0.05, FRAME_SIZE.z * 0.5 + FACE_SIZE.z * 0.5 + 0.02)
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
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
		elif lane == chosen_lane:
			_frames[lane].material_override = _get_material("wrong", COLOR_WRONG)
			_strips[lane].material_override = _get_material("wrong", COLOR_WRONG)
			tween.tween_property(gate, "scale", Vector3(0.85, 0.85, 0.85), 0.2)
		else:
			_frames[lane].material_override = _get_material("dim", COLOR_DIM)
			_strips[lane].material_override = _get_material("dim", COLOR_DIM)
			_labels[lane].modulate = Color(COLOR_LETTER, 0.35)
			tween.tween_property(gate, "scale", Vector3(0.85, 0.85, 0.85), 0.2)


static func _get_box_mesh(key: String, size: Vector3) -> BoxMesh:
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	return _meshes[key]


static func _get_post_mesh(height: float) -> CylinderMesh:
	var key := "post_%.2f" % height
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = POST_RADIUS
		mesh.bottom_radius = POST_RADIUS
		mesh.height = height
		mesh.radial_segments = 8
		mesh.rings = 1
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
