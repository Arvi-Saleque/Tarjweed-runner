extends Node3D
## A fish (Quaternius Fish Pack, CC0) that leaps out of the haor now and
## then, with a small splash ring where it goes in and comes out.

const FISH: Array[String] = [
	"res://assets/Kit/fish/fish1.glb",
	"res://assets/Kit/fish/fish2.glb",
	"res://assets/Kit/fish/fish3.glb",
]
const SIZES: Array[float] = [0.20, 0.30, 0.36]
const JUMP_TIME: float = 0.95
const JUMP_LENGTH: float = 2.4
const JUMP_HEIGHT: float = 1.1

static var _splash_mesh: TorusMesh = null
static var _splash_material: StandardMaterial3D = null

var _fish: Node3D = null
var _wait: float = 0.0
var _t: float = -1.0
var _splashes: Array[MeshInstance3D] = []


func _ready() -> void:
	var pick: int = randi() % FISH.size()
	var scene := load(FISH[pick]) as PackedScene
	if scene == null:
		return
	_fish = scene.instantiate() as Node3D
	_fish.scale = Vector3.ONE * SIZES[pick]
	_fish.visible = false
	add_child(_fish)
	for node: Node in _fish.find_children("*", "AnimationPlayer", true, false):
		var player := node as AnimationPlayer
		if player.has_animation("Swim"):
			player.get_animation("Swim").loop_mode = Animation.LOOP_LINEAR
			player.play("Swim", -1.0, 1.6)
	for node: Node in _fish.find_children("*", "GeometryInstance3D", true, false):
		(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 2:
		var ring := MeshInstance3D.new()
		ring.mesh = _ring_mesh()
		ring.material_override = _ring_material()
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ring.visible = false
		add_child(ring)
		_splashes.append(ring)
	_wait = randf_range(0.4, 3.0)


func _process(delta: float) -> void:
	if _fish == null:
		return
	for ring in _splashes:
		if ring.visible:
			var k: float = ring.get_meta("age", 0.0) + delta
			ring.set_meta("age", k)
			ring.scale = Vector3.ONE * (0.4 + k * 2.2)
			ring.transparency = clampf(k / 0.7, 0.0, 1.0)
			if k > 0.7:
				ring.visible = false
	if _t < 0.0:
		_wait -= delta
		if _wait <= 0.0:
			_t = 0.0
			_fish.visible = true
			_splash(Vector3.ZERO)
		return
	_t += delta / JUMP_TIME
	var t: float = minf(_t, 1.0)
	var z: float = -JUMP_LENGTH * t + JUMP_LENGTH * 0.5
	var y: float = JUMP_HEIGHT * sin(PI * t) - 0.15
	_fish.position = Vector3(0.0, y, z)
	# Nose up on the way out, nose down on the way in.
	_fish.rotation.x = atan2(JUMP_HEIGHT * PI * cos(PI * t), JUMP_LENGTH) * 0.9
	if _t >= 1.0:
		_splash(Vector3(0.0, 0.0, -JUMP_LENGTH * 0.5))
		_fish.visible = false
		_t = -1.0
		_wait = randf_range(2.0, 5.0)


func _splash(at: Vector3) -> void:
	for ring in _splashes:
		if not ring.visible:
			ring.position = at + Vector3(0.0, 0.02, 0.0)
			ring.set_meta("age", 0.0)
			ring.visible = true
			return


static func _ring_mesh() -> TorusMesh:
	if _splash_mesh == null:
		_splash_mesh = TorusMesh.new()
		_splash_mesh.inner_radius = 0.32
		_splash_mesh.outer_radius = 0.40
		_splash_mesh.rings = 24
		_splash_mesh.ring_segments = 4
	return _splash_mesh


static func _ring_material() -> StandardMaterial3D:
	if _splash_material == null:
		_splash_material = StandardMaterial3D.new()
		_splash_material.albedo_color = Color(0.95, 0.98, 1.0, 0.85)
		_splash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_splash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return _splash_material
