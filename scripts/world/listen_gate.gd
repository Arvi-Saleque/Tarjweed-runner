extends Node3D
## ListenGate — one row of three letter gates (one per lane) for the
## "Listen & Pick" mode. The runner passes under the board of the lane it is in.
## Built from simple shared meshes and materials so it stays cheap on phones.
## Each gate is a floating cartoon letter card: a rounded, lane-coloured
## frame with a cream face and the letter on it, a soft glow behind it, a
## shadow on the path under it and a few sparkles drifting round it. The
## card bobs gently in the air; the letter always stays upright and is never
## squashed or stretched (a long form or a letter with harakat only makes
## the font smaller to fit).
## A right answer: flowers open round the card, it rises and shrinks away in
## a puff of golden sparkles. A wrong one is never broken: that card only
## goes quiet and sways "not this one" while the right card glows.

const BOARD_CENTER_Y: float = 2.75
const FRAME_SIZE := Vector3(1.74, 1.34, 0.10)
const FACE_SIZE := Vector3(1.50, 1.10, 0.05)
const LETTER_FONT_SIZE: int = 220
const LETTER_PIXEL_SIZE: float = 0.0040
const LETTER_OUTLINE_SIZE: int = 18
## Vehicles are taller than the runner: their cards float a little higher.
const VEHICLE_LIFT: float = 0.25
## The plane flies at 3.9 m right behind the camera's line to the cards: its
## cards hang above it, so it passes under the letters and hides none.
const PLANE_LIFT: float = 2.5
## Metres past the child after which the row shrinks away.
const PASS_FADE_Z: float = 2.2
const CARD_RADIUS: float = 0.22
const FACE_RADIUS: float = 0.14
## Tile thickness, its bevelled edge, and the coloured border width.
const TILE_DEPTH: float = 0.07
const TILE_BEVEL: float = 0.025
const BORDER: float = 0.085
const FLOAT_HEIGHT: float = 0.07
const FLOAT_SPEED: float = 1.6
const COLOR_GOLD := Color(1.0, 0.84, 0.32)
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const StaticBatch = preload("res://scripts/world/static_batch.gd")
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
var _cards: Array[Node3D] = []
var _shown_result: bool = false
## Set once the row has gone past the child, so it shrinks away before the
## camera (which rides behind, high up in a boat) flies through the cards.
var _passing: bool = false
var _time: float = 0.0
var _board_y: float = BOARD_CENTER_Y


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
	if AdventureMode.is_vehicle():
		_board_y = BOARD_CENTER_Y + (PLANE_LIFT if AdventureMode.is_plane() else VEHICLE_LIFT)
	_time = randf() * 10.0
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
	_cards.append(null)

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
	var long_text: bool = letter_text.length() > 2
	var card_w: float = FRAME_SIZE.x + (0.08 if long_text else 0.0)
	var card_h: float = FRAME_SIZE.y

	# The floating card: everything that bobs hangs under this node.
	var card := Node3D.new()
	card.name = "Card"
	card.position = Vector3(0.0, _board_y, 0.0)
	gate.add_child(card)
	_cards.append(card)

	# A faint halo behind the tile so it reads against busy scenery.
	if GraphicsSettings.get_level() != "low":
		var glow := MeshInstance3D.new()
		glow.mesh = _get_quad_mesh("glow", Vector2(card_w + 0.7, card_h + 0.7))
		glow.material_override = _get_glow_material("glow_%d" % lane, lane_color)
		glow.position = Vector3(0.0, 0.0, -0.08)
		glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		card.add_child(glow)

	# Slim lane-coloured tile with a bevelled edge that catches the light.
	var frame := MeshInstance3D.new()
	frame.mesh = _get_tile_mesh("frame_%d" % int(card_w * 100.0), card_w, card_h, CARD_RADIUS, TILE_DEPTH, TILE_BEVEL)
	frame.material_override = _get_material("lane_%d" % lane, lane_color)
	frame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(frame)
	_frames.append(frame)

	# The cream face with a thin white line round it (one mesh).
	var face := MeshInstance3D.new()
	face.mesh = _get_face_mesh(card_w, card_h)
	face.material_override = _get_face_material()
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(face)

	# Its soft shadow on the path, which shrinks a little as the card rises.
	var shadow := MeshInstance3D.new()
	shadow.name = "CardShadow"
	shadow.mesh = _get_quad_mesh("shadow", Vector2(card_w * 0.85, 0.55))
	shadow.rotation.x = -PI * 0.5
	shadow.material_override = _get_shadow_material()
	shadow.position = Vector3(0.0, 0.05, 0.0)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gate.add_child(shadow)

	# A few sparkles drifting round the card (Medium and High).
	if GraphicsSettings.get_level() != "low":
		card.add_child(_make_sparkles(card_w, card_h, lane_color.lerp(Color.WHITE, 0.6), 6, false))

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
	label.position = Vector3(0.0, 0.03, TILE_DEPTH * 0.5 + 0.03)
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
	card.add_child(label)
	_labels.append(label)


## The cards bob gently (each lane a little out of step) until the answer.
func _process(delta: float) -> void:
	if not _passing and is_inside_tree() and global_position.z > PASS_FADE_Z:
		_passing = true
		var fade := create_tween()
		fade.tween_property(self, "scale", Vector3(0.02, 0.02, 0.02), 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		fade.tween_callback(hide)
	if _shown_result:
		return
	_time += delta
	for lane in _cards.size():
		var card := _cards[lane]
		if card == null:
			continue
		var phase: float = _time * FLOAT_SPEED + float(lane) * 1.9
		card.position.y = _board_y + sin(phase) * FLOAT_HEIGHT
		card.rotation.z = sin(phase * 0.7 + 0.5) * 0.025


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
		var card: Node3D = _cards[lane] if lane < _cards.size() else null
		if lane == correct_lane:
			var key := "correct_glow" if was_wrong else "correct"
			_frames[lane].material_override = _get_material(key, COLOR_CORRECT, was_wrong)
			_strips[lane].material_override = _get_material(key, COLOR_CORRECT, was_wrong)
			var pulses: int = 3 if was_wrong else 1
			var target: Node3D = card if card else gate
			for i in pulses:
				tween.tween_property(target, "scale", Vector3(1.22, 1.22, 1.22), 0.12).set_ease(Tween.EASE_OUT)
				tween.tween_property(target, "scale", Vector3.ONE, 0.16).set_ease(Tween.EASE_IN)
			if not was_wrong:
				_bloom(gate)
				if card:
					# The card rises and shrinks away in golden sparkles.
					var gold := _make_sparkles(1.2, 1.0, COLOR_GOLD, 24 if GraphicsSettings.get_level() == "high" else 14, true)
					gold.position = card.position
					gate.add_child(gold)
					tween.tween_property(card, "position:y", card.position.y + 1.3, 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
					tween.parallel().tween_property(card, "scale", Vector3(0.05, 0.05, 0.05), 0.55).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
					var shadow := gate.get_node_or_null("CardShadow") as Node3D
					if shadow:
						tween.parallel().tween_property(shadow, "scale", Vector3(0.1, 0.1, 0.1), 0.45)
		elif lane == chosen_lane:
			# Gentle: no red. The chosen board goes quiet and gives a small
			# "not this one" sway, while the right one glows.
			_frames[lane].material_override = _get_material("dim", COLOR_DIM)
			_strips[lane].material_override = _get_material("dim", COLOR_DIM)
			_labels[lane].modulate = Color(COLOR_LETTER, 0.5)
			var sway: Node3D = card if card else gate
			tween.tween_property(sway, "rotation:z", 0.1, 0.12).set_trans(Tween.TRANS_SINE)
			tween.tween_property(sway, "rotation:z", -0.07, 0.16).set_trans(Tween.TRANS_SINE)
			tween.tween_property(sway, "rotation:z", 0.0, 0.14).set_trans(Tween.TRANS_SINE)
			tween.parallel().tween_property(sway, "scale", Vector3(0.9, 0.9, 0.9), 0.14)
		else:
			_frames[lane].material_override = _get_material("dim", COLOR_DIM)
			_strips[lane].material_override = _get_material("dim", COLOR_DIM)
			_labels[lane].modulate = Color(COLOR_LETTER, 0.35)
			tween.tween_property(gate, "scale", Vector3(0.85, 0.85, 0.85), 0.2)


## Right answer: flowers open all round the board and petals burst out.
func _bloom(gate: Node3D) -> void:
	var ring := MeshInstance3D.new()
	ring.mesh = _get_bloom_mesh()
	ring.position = Vector3(0.0, _board_y, FRAME_SIZE.z * 0.8 + 0.08)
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
	petals.position = Vector3(0.0, _board_y + 0.2, 0.3)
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


## Sparkles round a card: a slow drifting few (burst false), or a golden
## one-shot puff when the card flies away (burst true).
static func _make_sparkles(w: float, h: float, color: Color, amount: int, burst: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Sparkles"
	p.amount = amount
	p.lifetime = 1.0 if burst else 2.4
	p.one_shot = burst
	p.explosiveness = 0.9 if burst else 0.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(w * 0.55, h * 0.55, 0.15)
	p.direction = Vector3(0, 1, 0.2)
	p.spread = 60.0 if burst else 30.0
	p.gravity = Vector3(0, -1.5, 0) if burst else Vector3(0, 0.15, 0)
	p.initial_velocity_min = 1.5 if burst else 0.05
	p.initial_velocity_max = 3.2 if burst else 0.25
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	var ramp := Gradient.new()
	ramp.set_color(0, Color(color, 0.0))
	ramp.add_point(0.2, Color(color, 1.0))
	ramp.set_color(ramp.get_point_count() - 1, Color(color, 0.0))
	p.color_ramp = ramp
	p.mesh = _get_quad_mesh("sparkle", Vector2(0.12, 0.12))
	p.material_override = _get_sparkle_material()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.emitting = true
	return p


static func _get_sparkle_material() -> StandardMaterial3D:
	if not _materials.has("sparkle"):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.vertex_color_use_as_albedo = true
		mat.albedo_texture = _soft_dot()
		_materials["sparkle"] = mat
	return _materials["sparkle"]


static func _get_glow_material(key: String, color: Color) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mat.albedo_color = Color(color.lerp(Color.WHITE, 0.4), 0.22)
		mat.albedo_texture = _soft_dot()
		_materials[key] = mat
	return _materials[key]


static func _get_shadow_material() -> StandardMaterial3D:
	if not _materials.has("card_shadow"):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(0.05, 0.04, 0.02, 0.34)
		mat.albedo_texture = _soft_dot()
		_materials["card_shadow"] = mat
	return _materials["card_shadow"]


## A round soft white dot, clear at the edge (glow, shadow and sparkles).
static func _soft_dot() -> GradientTexture2D:
	if not _meshes.has("soft_dot"):
		var gradient := Gradient.new()
		gradient.set_color(0, Color(1, 1, 1, 1))
		gradient.set_color(1, Color(1, 1, 1, 0))
		gradient.add_point(0.45, Color(1, 1, 1, 0.55))
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 64
		tex.height = 64
		_meshes["soft_dot"] = tex
	return _meshes["soft_dot"]


static func _get_quad_mesh(key: String, size: Vector2) -> QuadMesh:
	if not _meshes.has(key):
		var mesh := QuadMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	return _meshes[key]


## A thin rounded tile: flat back, straight sides and a bevelled front edge,
## so the rim catches a crisp line of light instead of looking puffy.
static func _get_face_mesh(card_w: float, card_h: float) -> ArrayMesh:
	var key := "both_%d" % int(card_w * 100.0)
	if not _meshes.has(key):
		var w := card_w - BORDER * 2.0
		var h := card_h - BORDER * 2.0
		_meshes[key] = StaticBatch.join_parts([
			[_get_tile_mesh("inlay_%d" % int(card_w * 100.0), w + 0.06, h + 0.06, FACE_RADIUS + 0.03, 0.012, 0.006),
				Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, TILE_DEPTH * 0.5 + 0.004)), Color.WHITE],
			[_get_tile_mesh("face_%d" % int(card_w * 100.0), w, h, FACE_RADIUS, 0.012, 0.004),
				Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, TILE_DEPTH * 0.5 + 0.012)), COLOR_FACE],
		])
	return _meshes[key]


static func _get_face_material() -> StandardMaterial3D:
	if not _materials.has("painted_face"):
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = 0.42
		mat.metallic_specular = 0.6
		_materials["painted_face"] = mat
	return _materials["painted_face"]


static func _get_tile_mesh(key: String, w: float, h: float, radius: float, depth: float, bevel: float) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var outer: Array[Vector2] = _rounded_outline(w, h, radius)
	var inner: Array[Vector2] = _rounded_outline(w - bevel * 2.0, h - bevel * 2.0, maxf(radius - bevel, 0.01))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zf: float = depth * 0.5
	var zm: float = zf - bevel
	var zb: float = -depth * 0.5
	var n: int = outer.size()
	for i in n:
		var j: int = (i + 1) % n
		var a: Vector2 = outer[i]
		var b: Vector2 = outer[j]
		var ia: Vector2 = inner[i]
		var ib: Vector2 = inner[j]
		# Front face (inner outline).
		st.add_vertex(Vector3(0, 0, zf))
		st.add_vertex(Vector3(ib.x, ib.y, zf))
		st.add_vertex(Vector3(ia.x, ia.y, zf))
		# Back face.
		st.add_vertex(Vector3(0, 0, zb))
		st.add_vertex(Vector3(a.x, a.y, zb))
		st.add_vertex(Vector3(b.x, b.y, zb))
		# Bevel ring.
		st.add_vertex(Vector3(ia.x, ia.y, zf))
		st.add_vertex(Vector3(ib.x, ib.y, zf))
		st.add_vertex(Vector3(b.x, b.y, zm))
		st.add_vertex(Vector3(ia.x, ia.y, zf))
		st.add_vertex(Vector3(b.x, b.y, zm))
		st.add_vertex(Vector3(a.x, a.y, zm))
		# Side.
		st.add_vertex(Vector3(a.x, a.y, zm))
		st.add_vertex(Vector3(b.x, b.y, zm))
		st.add_vertex(Vector3(b.x, b.y, zb))
		st.add_vertex(Vector3(a.x, a.y, zm))
		st.add_vertex(Vector3(b.x, b.y, zb))
		st.add_vertex(Vector3(a.x, a.y, zb))
	st.generate_normals()
	var mesh: ArrayMesh = st.commit()
	_meshes[key] = mesh
	return mesh


static func _rounded_outline(w: float, h: float, radius: float) -> Array[Vector2]:
	var outline: Array[Vector2] = []
	var hx: float = w * 0.5 - radius
	var hy: float = h * 0.5 - radius
	var corners: Array[Vector2] = [Vector2(hx, hy), Vector2(-hx, hy), Vector2(-hx, -hy), Vector2(hx, -hy)]
	var steps: int = 8
	for c in 4:
		for k in steps + 1:
			var a: float = PI * 0.5 * float(c) + PI * 0.5 * float(k) / float(steps)
			outline.append(corners[c] + Vector2(cos(a), sin(a)) * radius)
	return outline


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


static func _get_material(key: String, color: Color, glow: bool = false, see_through: bool = false) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.42
		mat.metallic_specular = 0.6
		if see_through:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if glow:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 1.6
		_materials[key] = mat
	return _materials[key]
