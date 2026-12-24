extends Node3D
## ListenGate - one row of three letter gates (one per lane) of the "Listen &
## Pick" run. The child goes through the gate whose letter was heard.
## A gate is a wooden bow over its lane (thick bamboo standing in the water for
## the boat, a bow carried by two balloons for the plane; tools/blender/village/
## props.py), with the letter on a cream medallion with a golden rim that hangs
## on two ropes and swings a little. All three look the same: nothing tells
## which one is right. The HUD draws the letters of the row that is being asked
## once more, large and sharp, over these medallions (listen_hud.gd).
## A right answer: the medallion shimmers gold, stars burst out and it flies up.
## A wrong one is never broken: that medallion only goes pale and sways "not
## this one", while the right one shines and nods.
## One draw call for the three gates and one for the three medallions.

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")

## The middle of the medallion over the road, and how big it is.
const BOARD_CENTER_Y: float = 2.66
const BADGE_RADIUS: float = 0.585
const FACE_ROOM := Vector2(0.72, 0.68)
const LETTER_PIXEL_SIZE: float = 0.0040
## Vehicles are taller than the runner: their gates stand a little higher.
const VEHICLE_LIFT: float = 0.25
## The plane flies at 3.9 m right behind the camera's line to the letters: its
## gates hang above it, so it passes under them and hides none.
const PLANE_LIFT: float = 2.5
## Metres past the child after which the row shrinks away.
const PASS_FADE_Z: float = 0.35
const SWING_SPEED: float = 1.5
const COLOR_GOLD := Color(1.0, 0.84, 0.32)
const COLOR_LETTER := Color("103D30")
const PALE := Color(0.78, 0.78, 0.80)
const SHINE := Color(1.0, 0.93, 0.62)

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}

var _gates: Array[Node3D] = []       # lane -> its gate (or its bed of flowers)
var _cards: Array[Node3D] = []       # lane -> the medallion with its letter (null: flowers)
var _labels: Array[Label3D] = []
var _tints: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE]
var _bows: MultiMeshInstance3D
var _badges: MultiMeshInstance3D
var _lift: float = 0.0
var _shown_result: bool = false
## Set once the row has gone past the child, so it shrinks away before the
## camera (which rides behind) flies through the gates.
var _passing: bool = false
var _time: float = 0.0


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
		_lift = PLANE_LIFT if AdventureMode.is_plane() else VEHICLE_LIFT
	_time = randf() * 10.0
	_bows = _three("letter_gate_sky" if AdventureMode.is_plane() else ("letter_gate_water" if AdventureMode.is_boat() else "letter_gate"), GraphicsSettings.get_level() == "high")
	_badges = _three("letter_badge", false)
	var letters: Array = question.get("letters", [])
	for lane in GameManager.LANE_COUNT:
		var entry: Dictionary = letters[lane] if lane < letters.size() else {}
		var gate := Node3D.new()
		gate.position = Vector3(GameManager.LANE_POSITIONS[lane], 0.0, 0.0)
		add_child(gate)
		_gates.append(gate)
		if bool(entry.get("flower", false)):
			_plant_flowers(gate, lane)
		else:
			_hang_letter(gate, lane, str(entry.get("letter", "")))
	_draw_all()


## One MultiMesh for the row's three copies of a model.
func _three(kind: String, shadow: bool) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.use_colors = true
	node.multimesh.mesh = PremiumMeshes.get_mesh(kind)
	node.multimesh.instance_count = GameManager.LANE_COUNT
	node.custom_aabb = AABB(Vector3(-4.0, -1.5, -1.5), Vector3(8.0, 11.0, 3.0))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node


## The first levels have two letters: the third lane is a bed of flowers, so
## the child has one choice less to think about.
func _plant_flowers(gate: Node3D, lane: int) -> void:
	gate.name = "Flower%d" % lane
	_cards.append(null)
	_labels.append(null)
	if AdventureMode.is_plane():
		return
	for k in 3:
		var flowers := MeshInstance3D.new()
		flowers.mesh = PremiumMeshes.get_mesh("tall_flowers" if k == 1 else "flower_bed")
		flowers.position = [Vector3(-0.35, 0.0, 0.3), Vector3(0.1, 0.0, -0.1), Vector3(0.4, 0.0, 0.35)][k]
		flowers.rotation.y = float(k) * 1.3
		flowers.scale = Vector3.ONE * (0.8 if k == 1 else 0.5)
		flowers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gate.add_child(flowers)


func _hang_letter(gate: Node3D, lane: int, text: String) -> void:
	gate.name = "Gate%d" % lane
	var card := Node3D.new()
	card.name = "Card"
	card.position = Vector3(0.0, BOARD_CENTER_Y + _lift, 0.0)
	gate.add_child(card)
	_cards.append(card)
	var label := Label3D.new()
	label.text = text
	label.modulate = COLOR_LETTER
	label.outline_size = 0
	label.pixel_size = LETTER_PIXEL_SIZE
	label.double_sided = false
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if UITheme.font_arabic:
		# By its ink, as everywhere: whole on the medallion, dots and marks too.
		var ink := LessonCard.ink_of(UITheme.font_arabic, text, 100)
		var big := 100.0 / LETTER_PIXEL_SIZE * minf(FACE_ROOM.x / maxf(1.0, ink.size.x), FACE_ROOM.y / maxf(1.0, ink.size.y))
		big = clampf(floorf(minf(big, 190.0) / 10.0) * 10.0, 60.0, 190.0)
		label.font = UITheme.font_arabic
		label.font_size = int(big)
		label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.offset = Vector2(-ink.get_center().x, ink.get_center().y) * big / 100.0
	label.position.z = 0.055
	card.add_child(label)
	_labels.append(label)


## While the HUD draws this row's letters, its own medallions step back.
func leave_letters_to_hud(yes: bool) -> void:
	if _badges.visible == yes:
		_badges.visible = not yes
		for label in _labels:
			if label:
				label.visible = not yes


## The three copies follow their nodes (which the tweens move).
func _draw_all() -> void:
	for lane in _gates.size():
		var gate := _gates[lane]
		var gone := Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), gate.position)
		var card := _cards[lane]
		# In the sky the whole bow hangs higher; on the ground its posts are a little taller.
		var bow := Transform3D(Basis.IDENTITY, Vector3(0.0, _lift, 0.0)) if AdventureMode.is_plane() else Transform3D(Basis.from_scale(Vector3(1.0, 1.0 + _lift / 3.2, 1.0)), Vector3.ZERO)
		_bows.multimesh.set_instance_transform(lane, gate.transform * bow if card else gone)
		_bows.multimesh.set_instance_color(lane, Color.WHITE)
		_badges.multimesh.set_instance_transform(lane, gate.transform * card.transform if card else gone)
		_badges.multimesh.set_instance_color(lane, _tints[lane])


## The medallions swing on their ropes (each a little out of step) until the answer.
func _process(delta: float) -> void:
	var z := global_position.z if is_inside_tree() else -99.0
	if z < -75.0:
		return
	if not _passing and z > PASS_FADE_Z:
		_passing = true
		var fade := create_tween()
		fade.tween_property(self, "scale", Vector3(0.02, 0.02, 0.02), 0.22).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
		fade.tween_callback(hide)
	if not _shown_result:
		_time += delta
		for lane in _cards.size():
			if _cards[lane]:
				_swing(_cards[lane], sin(_time * SWING_SPEED + float(lane) * 1.9) * 0.035)
	_draw_all()


## It hangs from the bow, 0.95 m above its middle.
func _swing(card: Node3D, angle: float) -> void:
	card.rotation.z = angle
	card.position.x = sin(angle) * 0.95
	card.position.y = BOARD_CENTER_Y + _lift + (1.0 - cos(angle)) * 0.95


## Called by ListenManager when the row reaches the child. After a miss the
## right medallion shines and nods a few times, so the child sees which it was.
func show_result(correct_lane: int, chosen_lane: int) -> void:
	if _shown_result:
		return
	_shown_result = true
	leave_letters_to_hud(false)
	var was_wrong: bool = correct_lane != chosen_lane
	for lane in _gates.size():
		var card := _cards[lane]
		if card == null:
			continue
		var tween: Tween = card.create_tween() if lane in [correct_lane, chosen_lane] else null
		if lane == correct_lane:
			_tints[lane] = SHINE
			_halo(card)
			if was_wrong:
				for i in 3:
					tween.tween_property(card, "scale", Vector3.ONE * 1.22, 0.14).set_ease(Tween.EASE_OUT)
					tween.tween_property(card, "scale", Vector3.ONE, 0.18).set_ease(Tween.EASE_IN)
				continue
			var gold := _make_sparkles(1.2, 1.0, COLOR_GOLD, {"low": 10, "medium": 18}.get(GraphicsSettings.get_level(), 28), true)
			gold.position = card.position
			_gates[lane].add_child(gold)
			# (The HUD takes the letter on from here and shows it once more.)
			tween.tween_property(card, "scale", Vector3.ONE * 0.02, 0.16).set_ease(Tween.EASE_IN)
		else:
			_tints[lane] = PALE
			_labels[lane].modulate = Color(COLOR_LETTER, 0.45)
			if lane == chosen_lane:
				# Gentle: no red, only a small "not this one".
				var from := card.rotation.z
				for angle: float in [0.20, -0.14, 0.07, 0.0]:
					tween.tween_method(func(at: float) -> void: _swing(card, at), from, angle, 0.14).set_trans(Tween.TRANS_SINE)
					from = angle


## A soft golden light behind a medallion.
func _halo(card: Node3D) -> void:
	var glow := MeshInstance3D.new()
	glow.mesh = _get_quad_mesh("halo", Vector2(2.3, 2.3))
	glow.material_override = _get_glow_material("halo", COLOR_GOLD)
	glow.position.z = -0.08
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	card.add_child(glow)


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


