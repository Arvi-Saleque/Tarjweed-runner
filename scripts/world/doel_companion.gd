extends Node3D
## DoelCompanion - a little doel (oriental magpie-robin, Bangladesh's national
## bird) that flies beside the runner in Letters mode.
##
## It bobs at the runner's shoulder and flaps its wings, hops when a new
## letter is called, sings a short chirp on a right answer, and on a miss
## flies over to the right gate for a moment so the child sees which one it
## was, then comes back. The bird is the premium Doel model (it flaps by
## itself while it moves); the code-built bird below is the fallback. The
## chirp is synthesised once into an AudioStreamWAV and played on the SFX bus.

const VM = preload("res://scripts/world/village_meshes.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

## At the child's left, low enough to leave the letters and the road free.
const REST_OFFSET := Vector3(-1.15, 1.15, -0.35)
const RIDE_OFFSET := Vector3(-1.75, 1.75, -0.35)
const FOLLOW_SPEED: float = 7.0
const BIRD_SCALE: float = 1.6
const DOEL_SCENE := "res://assets/premium/characters/doel.tscn"
## The model at this scale is as big as the code-built bird.
const DOEL_MODEL_SCALE: float = 0.72
const GATE_HOVER_Y: float = 4.05
const COLOR_BLACK := Color(0.10, 0.11, 0.14)
const COLOR_BLACK_SHINE := Color(0.16, 0.18, 0.26)
const COLOR_WHITE := Color(0.95, 0.95, 0.92)
const COLOR_BEAK := Color(0.08, 0.08, 0.08)
const COLOR_EYE := Color(0.02, 0.02, 0.02)

static var _body_mesh: ArrayMesh = null
static var _wing_mesh: ArrayMesh = null
static var _chirp: AudioStreamWAV = null

var _player: Node3D = null
var _body: Node3D
var _wings: Array[MeshInstance3D] = []
var _audio: AudioStreamPlayer
var _time: float = 0.0
var _hop: float = 0.0
var _spin: float = 0.0
var _visit_target: Vector3 = Vector3.ZERO
var _visit_left: float = 0.0
var _flap_fast: float = 0.0


func _ready() -> void:
	top_level = true
	_body = Node3D.new()
	_body.name = "Body"
	_body.scale = Vector3.ONE * BIRD_SCALE
	add_child(_body)

	var packed := load(DOEL_SCENE) as PackedScene if ResourceLoader.exists(DOEL_SCENE) else null
	if packed != null:
		var doel := packed.instantiate() as Node3D
		doel.rotation.y = PI * 0.5  # the model faces +X, the run goes to -Z
		doel.scale = Vector3.ONE * DOEL_MODEL_SCALE
		# Always on the wing here (the road slides, so she never seems to move).
		doel.set("autoplay", "Fly")
		doel.set("auto_fly", false)
		_body.add_child(doel)
		for found in doel.find_children("*", "MeshInstance3D", true, false):
			(found as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		_build_code_bird()

	_audio = AudioStreamPlayer.new()
	_audio.bus = AudioManager.BUS_SFX
	_audio.stream = _get_chirp()
	_audio.volume_db = -6.0
	add_child(_audio)

	ListenManager.question_changed.connect(_on_question_changed)
	ListenManager.answer_result.connect(_on_answer_result)
	_find_player()
	if _player:
		global_position = _player.global_position + (RIDE_OFFSET if AdventureMode.is_vehicle() else REST_OFFSET)


## The old bird made in code (used when the model is missing).
func _build_code_bird() -> void:
	var body := MeshInstance3D.new()
	body.mesh = _get_body_mesh()
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(body)
	for side: float in [-1.0, 1.0]:
		var wing := MeshInstance3D.new()
		wing.mesh = _get_wing_mesh()
		wing.position = Vector3(0.055 * side, 0.03, 0.0)
		wing.scale = Vector3(side, 1.0, 1.0)
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_body.add_child(wing)
		_wings.append(wing)


func _find_player() -> void:
	_player = get_tree().get_first_node_in_group("player") as Node3D


func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_find_player()
		if _player == null:
			return
	_time += delta

	var target: Vector3 = _player.global_position + (RIDE_OFFSET if AdventureMode.is_vehicle() else REST_OFFSET)
	var speed: float = FOLLOW_SPEED
	if _visit_left > 0.0:
		_visit_left -= delta
		target = Vector3(_visit_target.x, GATE_HOVER_Y, _player.global_position.z + _visit_target.z)
		speed = 9.0
	if _spin > 0.0:
		# Joy: once round the child, wings beating, and back to her place.
		var way := (1.0 - _spin) * TAU + PI
		target = _player.global_position + Vector3(cos(way) * 1.35, target.y - _player.global_position.y + 0.55 * sin(PI * (1.0 - _spin)), sin(way) * 0.9)
		speed = 12.0
	global_position = global_position.lerp(target, clampf(delta * speed, 0.0, 1.0))

	# Gentle bob, a hop on a new letter, and a happy spin on a right answer.
	_hop = maxf(_hop - delta * 3.0, 0.0)
	var hop_y: float = sin((1.0 - _hop) * PI) * 0.25 if _hop > 0.0 else 0.0
	_body.position.y = sin(_time * 3.2) * 0.06 + hop_y
	if _spin > 0.0:
		_spin = maxf(_spin - delta * 0.95, 0.0)
	_body.rotation.y = -(1.0 - _spin) * TAU if _spin > 0.0 else 0.0
	_body.scale = Vector3.ONE * BIRD_SCALE
	_body.rotation.x = -0.15 if _visit_left > 0.0 else 0.0

	_flap_fast = maxf(_flap_fast - delta, 0.0)
	var flap_rate: float = 26.0 if (_flap_fast > 0.0 or _visit_left > 0.0) else 11.0
	var flap: float = sin(_time * flap_rate) * (0.9 if flap_rate > 20.0 else 0.55)
	for i in _wings.size():
		var side: float = -1.0 if i == 0 else 1.0
		_wings[i].rotation.z = flap * side


func _on_question_changed(question: Dictionary) -> void:
	if question.is_empty():
		return
	_hop = 1.0


func _on_answer_result(correct: bool, _chosen_lane: int, correct_lane: int) -> void:
	if correct:
		_spin = 1.0
		_flap_fast = 0.6
		_sing(1.0)
		return
	# Fly over the right gate for a moment, then come back.
	_visit_target = Vector3(GameManager.LANE_POSITIONS[correct_lane], 0.0, -1.2)
	_visit_left = 1.4
	_sing(0.82)


func _sing(pitch: float) -> void:
	# ListenManager is an autoload: its signal can still reach this bird in
	# the frame its scene is being swapped out, when it can't play sound.
	if not is_inside_tree() or not AudioManager.is_sfx_enabled():
		return
	_audio.pitch_scale = pitch
	_audio.play()


# =============================================================================
# Built-in-code meshes and sound
# =============================================================================

## Body about 0.3 m long, facing -Z (the way the runner runs): glossy black
## head, back and tail, white belly and a white bar on the tail edges.
static func _get_body_mesh() -> ArrayMesh:
	if _body_mesh != null:
		return _body_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	VM._blob(st, Vector3(0.0, 0.0, 0.0), Vector3(0.07, 0.065, 0.11), COLOR_BLACK_SHINE)
	VM._blob(st, Vector3(0.0, -0.03, -0.01), Vector3(0.06, 0.045, 0.085), COLOR_WHITE)
	VM._blob(st, Vector3(0.0, 0.06, -0.09), Vector3(0.055, 0.055, 0.055), COLOR_BLACK)
	# Beak and eyes.
	VM._tri(st, Vector3(-0.015, 0.06, -0.14), Vector3(0.015, 0.06, -0.14), Vector3(0.0, 0.055, -0.19), COLOR_BEAK)
	VM._tri(st, Vector3(0.015, 0.06, -0.14), Vector3(-0.015, 0.06, -0.14), Vector3(0.0, 0.075, -0.15), COLOR_BEAK)
	for side: float in [-1.0, 1.0]:
		VM._blob(st, Vector3(0.045 * side, 0.08, -0.115), Vector3(0.012, 0.012, 0.012), COLOR_EYE)
	# Cocked tail: black centre feathers with white outer edges.
	var root := Vector3(0.0, 0.02, 0.09)
	VM._tri(st, root + Vector3(-0.03, 0.0, 0.0), root + Vector3(0.03, 0.0, 0.0), root + Vector3(0.0, 0.13, 0.12), COLOR_BLACK)
	VM._tri(st, root + Vector3(-0.03, 0.0, 0.0), root + Vector3(0.0, 0.13, 0.12), root + Vector3(-0.05, 0.11, 0.10), COLOR_WHITE)
	VM._tri(st, root + Vector3(0.03, 0.0, 0.0), root + Vector3(0.05, 0.11, 0.10), root + Vector3(0.0, 0.13, 0.12), COLOR_WHITE)
	st.generate_normals()
	_body_mesh = st.commit()
	_body_mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	return _body_mesh


## One wing (the left one is mirrored): black with the doel's white stripe.
## Hinged at the body, so rotating it on Z flaps it.
static func _get_wing_mesh() -> ArrayMesh:
	if _wing_mesh != null:
		return _wing_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var a := Vector3(0.0, 0.0, -0.06)
	var b := Vector3(0.0, 0.0, 0.07)
	var c := Vector3(0.17, 0.01, 0.06)
	var d := Vector3(0.14, 0.01, -0.03)
	VM._tri(st, a, b, d, COLOR_BLACK)
	VM._tri(st, d, b, c, COLOR_BLACK_SHINE)
	VM._tri(st, Vector3(0.03, 0.005, -0.035), Vector3(0.03, 0.005, 0.0), Vector3(0.12, 0.012, -0.02), COLOR_WHITE)
	st.generate_normals()
	_wing_mesh = st.commit()
	_wing_mesh.surface_set_material(0, PaddyFieldScript._get_rice_material())
	return _wing_mesh


## A short two-note whistle, like a doel's song phrase, synthesised once.
static func _get_chirp() -> AudioStreamWAV:
	if _chirp != null:
		return _chirp
	var rate: int = 22050
	var notes: Array = [
		[0.00, 0.11, 2300.0, 3100.0],
		[0.15, 0.30, 3300.0, 2500.0],
		[0.34, 0.42, 2700.0, 3600.0],
	]
	var length: float = 0.46
	var count: int = int(length * float(rate))
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i in count:
		var t: float = float(i) / float(rate)
		var sample: float = 0.0
		for n: Array in notes:
			var t0: float = n[0]
			var t1: float = n[1]
			if t >= t0 and t < t1:
				var u: float = (t - t0) / (t1 - t0)
				var freq: float = lerpf(n[2], n[3], u) + sin(t * 180.0) * 60.0
				phase += TAU * freq / float(rate)
				var env: float = sin(u * PI)
				sample = sin(phase) * env * env * 0.5
		var v: int = clampi(int(sample * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, v)
	_chirp = AudioStreamWAV.new()
	_chirp.format = AudioStreamWAV.FORMAT_16_BITS
	_chirp.mix_rate = rate
	_chirp.stereo = false
	_chirp.data = data
	return _chirp
