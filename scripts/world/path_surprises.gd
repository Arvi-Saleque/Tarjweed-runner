extends Node3D
## PathSurprises - "পথে ছোট চমক": small things to look at between letter
## waves. Nothing to catch, nothing to win, no score.
##
##   rickshaw - a rickshaw rolls past on the roadside, bell "টুংটাং"
##   kite     - a ঘুড়ি drifts across the sky
##   rainbow  - a রংধনু fades in far ahead, then fades out
##   cow      - a cow stands by the road and nods
## In a Learning World mission the path is a little livelier (and gentle):
##   butterflies - a few butterflies flutter across the path
##   flowers     - petals float down for a moment
##   fireflies   - soft lights drift around the path
## and surprise_started(kind) lets the HUD say "দেখো, রংধনু!".
##
## A surprise only starts right after a gate row is answered, so it never
## comes while a letter is being called; at most one every MIN_GAP seconds,
## and only every few rows. Built from simple shapes; added by ListenHUD.

const MIN_GAP_SECONDS := 22.0
const ROWS_BETWEEN := 3
const SIDE_X := 5.6
const START_Z := -42.0
const END_Z := 14.0
const KINDS: Array[String] = ["rickshaw", "kite", "cow", "rainbow"]
const MISSION_KINDS: Array[String] = ["rainbow", "butterflies", "flowers", "kite", "fireflies"]
const MISSION_GAP_SECONDS := 14.0
const MISSION_ROWS_BETWEEN := 2

signal surprise_started(kind: String)

var _rows_since: int = 0
var _last_ms: int = -100000
var _next_kind: int = 0
var _active: Array[Dictionary] = []   # {"node", "kind", "age", "side"}
var _bell_player: AudioStreamPlayer
var _bell_stream: AudioStreamWAV


func _ready() -> void:
	_next_kind = randi() % KINDS.size()
	_bell_player = AudioStreamPlayer.new()
	if AudioServer.get_bus_index(&"SFX") >= 0:
		_bell_player.bus = &"SFX"
	_bell_player.volume_db = -8.0
	add_child(_bell_player)
	ListenManager.answer_result.connect(_on_answer_result)


func _exit_tree() -> void:
	if ListenManager.answer_result.is_connected(_on_answer_result):
		ListenManager.answer_result.disconnect(_on_answer_result)


func _on_answer_result(_correct: bool, _chosen_lane: int, _correct_lane: int) -> void:
	_rows_since += 1
	var mission: bool = ListenManager.is_mission_run()
	if _rows_since < (MISSION_ROWS_BETWEEN if mission else ROWS_BETWEEN) or not _active.is_empty():
		return
	if Time.get_ticks_msec() - _last_ms < int((MISSION_GAP_SECONDS if mission else MIN_GAP_SECONDS) * 1000.0):
		return
	_rows_since = 0
	_last_ms = Time.get_ticks_msec()
	var kinds: Array[String] = MISSION_KINDS if mission else KINDS
	var kind := kinds[_next_kind % kinds.size()]
	_spawn(kind)
	_next_kind += 1
	surprise_started.emit(kind)


func _process(delta: float) -> void:
	if _active.is_empty():
		return
	var speed := GameManager.current_speed if GameManager.is_playing() else 0.0
	for i in range(_active.size() - 1, -1, -1):
		var entry: Dictionary = _active[i]
		var node := entry["node"] as Node3D
		if node == null or not is_instance_valid(node):
			_active.remove_at(i)
			continue
		var age := float(entry["age"]) + delta
		entry["age"] = age
		var gone := false
		match str(entry["kind"]):
			"rickshaw":
				node.position.z += (speed + 3.0) * delta
				var wheels: Array = entry.get("wheels", [])
				for wheel in wheels:
					(wheel as Node3D).rotation.x -= delta * 8.0
				gone = node.position.z > END_Z
			"cow":
				node.position.z += speed * delta
				var head := entry.get("head") as Node3D
				if head:
					head.rotation.x = 0.25 * sin(age * 2.0)
				gone = node.position.z > END_Z
			"kite":
				node.position.x += float(entry["side"]) * -2.2 * delta
				node.position.y = 10.0 + 0.8 * sin(age * 1.3)
				node.rotation.z = 0.25 * sin(age * 2.1)
				gone = age > 9.0
			"butterflies", "fireflies":
				var flutter: Array = entry.get("bugs", [])
				for j in flutter.size():
					var bug := flutter[j] as Node3D
					var base: Vector3 = bug.get_meta("base")
					bug.position = base + Vector3(sin(age * 0.9 + j) * 1.6 - float(entry["side"]) * age * 0.9,
						0.5 * sin(age * 2.3 + j * 1.3), 0.0)
					if kind_is(entry, "butterflies"):
						for wing in bug.get_children():
							(wing as Node3D).rotation.y = (0.9 + 0.6 * sin(age * 14.0 + j)) * signf((wing as Node3D).position.x)
				node.position.z += speed * delta * 0.85
				gone = age > 8.0
			"flowers":
				for petal in entry.get("bugs", []):
					var p := petal as Node3D
					p.position.y -= delta * float(p.get_meta("fall"))
					p.position.x += sin(age * 2.0 + float(p.get_meta("phase"))) * delta * 0.8
					p.rotation.z += delta * 2.0
					if p.position.y < 0.0:
						p.position.y += 7.0
				gone = age > 7.0
			"rainbow":
				var fade := clampf(minf(age / 1.5, (8.0 - age) / 2.0), 0.0, 1.0)
				for material in entry.get("materials", []):
					var m := material as StandardMaterial3D
					m.albedo_color.a = 0.45 * fade
				gone = age > 8.0
		if gone:
			node.queue_free()
			_active.remove_at(i)


func _spawn(kind: String) -> void:
	var side := -1.0 if randf() < 0.5 else 1.0
	var entry := {"kind": kind, "age": 0.0, "side": side}
	var node: Node3D
	match kind:
		"rickshaw":
			node = _build_rickshaw(entry)
			node.position = Vector3(SIDE_X * side, 0.0, START_Z)
			_play_bell()
		"cow":
			node = _build_cow(entry)
			node.position = Vector3((SIDE_X + 0.6) * side, 0.0, START_Z)
			node.rotation.y = PI * 0.5 * side
		"kite":
			node = _build_kite()
			node.position = Vector3(9.0 * side, 10.0, -26.0)
		"rainbow":
			node = _build_rainbow(entry)
			node.position = Vector3(6.0 * side, -2.0, -110.0)
		"butterflies", "fireflies", "flowers":
			node = _build_flock(kind, entry)
			node.position = Vector3(0.0, 0.0, -18.0 if kind != "flowers" else -9.0)
	if node == null:
		return
	add_child(node)
	entry["node"] = node
	_active.append(entry)


# =============================================================================
# Shapes
# =============================================================================

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material


func _part(mesh: Mesh, color: Color, pos: Vector3, parent: Node3D) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material(color)
	node.position = pos
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


func _box(size: Vector3) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = size
	return mesh


## Cycle rickshaw: seat box with a folded hood, painted back board, three
## wheels and a rider in a white shirt. Faces the player (towards +z).
func _build_rickshaw(entry: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "SurpriseRickshaw"
	var wheels: Array = []
	var ring := TorusMesh.new()
	ring.inner_radius = 0.30
	ring.outer_radius = 0.36
	ring.rings = 14
	ring.ring_segments = 5
	for pos in [Vector3(-0.55, 0.36, -0.4), Vector3(0.55, 0.36, -0.4), Vector3(0.0, 0.36, 1.1)]:
		var wheel := _part(ring, Color("2B2B2B"), pos, root)
		wheel.rotation.z = PI * 0.5
		wheels.append(wheel)
	entry["wheels"] = wheels
	_part(_box(Vector3(1.2, 0.12, 0.8)), Color("7A4A22"), Vector3(0, 0.72, -0.4), root)
	_part(_box(Vector3(1.2, 0.5, 0.12)), Color("D93A3A"), Vector3(0, 1.02, -0.78), root)
	_part(_box(Vector3(1.1, 0.42, 0.06)), Color("F2C94C"), Vector3(0, 0.98, -0.86), root)
	var hood := CylinderMesh.new()
	hood.top_radius = 0.62
	hood.bottom_radius = 0.62
	hood.height = 1.25
	hood.radial_segments = 10
	var hood_node := _part(hood, Color("2F80ED"), Vector3(0, 1.45, -0.55), root)
	hood_node.rotation.z = PI * 0.5
	hood_node.scale = Vector3(1.0, 1.0, 0.55)
	_part(_box(Vector3(0.08, 0.08, 1.5)), Color("555555"), Vector3(0, 0.6, 0.35), root)
	# Rider
	_part(_box(Vector3(0.42, 0.55, 0.3)), Color("F4F1E6"), Vector3(0, 1.35, 0.85), root)
	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.34
	_part(head, Color("8D5A3B"), Vector3(0, 1.78, 0.85), root)
	_part(_box(Vector3(0.36, 0.1, 0.36)), Color("F4F1E6"), Vector3(0, 1.93, 0.85), root)
	root.scale = Vector3.ONE * 0.95
	return root


## A white-and-brown cow on the roadside; its head nods.
func _build_cow(entry: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "SurpriseCow"
	_part(_box(Vector3(0.75, 0.7, 1.5)), Color("F2EEE6"), Vector3(0, 1.05, 0), root)
	_part(_box(Vector3(0.77, 0.42, 0.5)), Color("8A5A2B"), Vector3(0, 1.15, -0.25), root)
	for x in [-0.25, 0.25]:
		for z in [-0.55, 0.55]:
			_part(_box(Vector3(0.16, 0.72, 0.16)), Color("E8E2D6"), Vector3(x, 0.36, z), root)
	var head_pivot := Node3D.new()
	head_pivot.position = Vector3(0, 1.3, 0.75)
	root.add_child(head_pivot)
	_part(_box(Vector3(0.45, 0.45, 0.55)), Color("F2EEE6"), Vector3(0, 0.0, 0.3), head_pivot)
	_part(_box(Vector3(0.36, 0.22, 0.12)), Color("E8B4A0"), Vector3(0, -0.12, 0.6), head_pivot)
	for x in [-0.22, 0.22]:
		var horn := _part(_box(Vector3(0.06, 0.22, 0.06)), Color("D9C9A3"), Vector3(x, 0.3, 0.2), head_pivot)
		horn.rotation.z = -0.4 * signf(x)
	_part(_box(Vector3(0.06, 0.6, 0.06)), Color("8A5A2B"), Vector3(0, 0.9, -0.8), root)
	entry["head"] = head_pivot
	return root


## A diamond ঘুড়ি with a little tail.
func _build_kite() -> Node3D:
	var root := Node3D.new()
	root.name = "SurpriseKite"
	var colors := [Color("E5534B"), Color("F2C94C"), Color("2F80ED"), Color("27AE60")]
	var color: Color = colors[randi() % colors.size()]
	var sail := _part(_box(Vector3(1.4, 1.4, 0.04)), color, Vector3.ZERO, root)
	sail.rotation.z = PI * 0.25
	var stripe := _part(_box(Vector3(0.12, 1.9, 0.05)), Color.WHITE, Vector3(0, 0, 0.01), root)
	stripe.rotation.z = 0.0
	for i in 4:
		var bow := _part(_box(Vector3(0.22, 0.12, 0.03)), Color("F2994A"), Vector3(0.05 * float(i % 2), -1.2 - 0.35 * float(i), 0), root)
		bow.rotation.z = 0.5 * (1.0 if i % 2 == 0 else -1.0)
	return root


static func kind_is(entry: Dictionary, kind: String) -> bool:
	return str(entry.get("kind", "")) == kind


## A small flock: butterflies (two flapping wings), fireflies (soft
## glowing dots) or flower petals falling around the path.
func _build_flock(kind: String, entry: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "Surprise_%s" % kind
	var bugs: Array = []
	var colors := [Color("F28DB2"), Color("FFB347"), Color("9B6BD6"), Color("F2C94C"), Color("7FD1F2")]
	var count := 7 if kind == "butterflies" else (12 if kind == "fireflies" else 26)
	for i in count:
		var bug := Node3D.new()
		var base := Vector3(randf_range(-4.5, 4.5) + float(entry["side"]) * 2.0, randf_range(1.2, 3.6), randf_range(-6.0, 6.0))
		match kind:
			"butterflies":
				var color: Color = colors[i % colors.size()]
				for side in [-1.0, 1.0]:
					var wing := _part(_box(Vector3(0.28, 0.02, 0.22)), color, Vector3(0.15 * side, 0, 0), bug)
					wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"fireflies":
				var dot := MeshInstance3D.new()
				var sphere := SphereMesh.new()
				sphere.radius = 0.09
				sphere.height = 0.18
				dot.mesh = sphere
				var glow := StandardMaterial3D.new()
				glow.albedo_color = Color(1.0, 0.95, 0.45)
				glow.emission_enabled = true
				glow.emission = Color(1.0, 0.9, 0.35)
				glow.emission_energy_multiplier = 2.5
				glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				dot.material_override = glow
				dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				bug.add_child(dot)
			_:
				base = Vector3(randf_range(-5.0, 5.0), randf_range(1.0, 7.0), randf_range(-4.0, 4.0))
				var petal := _part(_box(Vector3(0.16, 0.02, 0.1)), colors[i % 3], Vector3.ZERO, bug)
				petal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				bug.set_meta("fall", randf_range(1.0, 1.8))
				bug.set_meta("phase", randf() * TAU)
		bug.position = base
		bug.set_meta("base", base)
		root.add_child(bug)
		bugs.append(bug)
	entry["bugs"] = bugs
	return root


## Seven faint rings standing far ahead; the ground hides their lower half.
func _build_rainbow(entry: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.name = "SurpriseRainbow"
	var colors := [
		Color("E53935"), Color("FB8C00"), Color("FDD835"), Color("43A047"),
		Color("1E88E5"), Color("3949AB"), Color("8E24AA"),
	]
	var materials: Array = []
	for i in colors.size():
		var ring := TorusMesh.new()
		ring.outer_radius = 30.0 - 0.9 * float(i)
		ring.inner_radius = ring.outer_radius - 0.9
		ring.rings = 48
		ring.ring_segments = 4
		var node := MeshInstance3D.new()
		node.mesh = ring
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(colors[i].r, colors[i].g, colors[i].b, 0.0)
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.rotation.x = PI * 0.5
		root.add_child(node)
		materials.append(material)
	entry["materials"] = materials
	return root


# =============================================================================
# Bell sound (made in code): two quick "ting"s
# =============================================================================

func _play_bell() -> void:
	if _bell_stream == null:
		_bell_stream = _make_bell()
	_bell_player.stream = _bell_stream
	_bell_player.play()


func _make_bell() -> AudioStreamWAV:
	var rate := 22050
	var length := int(rate * 0.75)
	var data := PackedByteArray()
	data.resize(length * 2)
	for i in length:
		var t := float(i) / float(rate)
		var sample := 0.0
		for start in [0.0, 0.28]:
			var local: float = t - float(start)
			if local >= 0.0:
				var env := exp(-local * 9.0)
				sample += env * (0.6 * sin(TAU * 2350.0 * local) + 0.3 * sin(TAU * 3520.0 * local))
		var value := clampi(int(sample * 0.45 * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, value)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = data
	return wav
