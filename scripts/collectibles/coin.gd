extends Area3D
## Coin — Collectible coin with spin/bob animation and pickup effect.
## Uses real GLB coin models (gold/silver/bronze).

const SPIN_SPEED: float = 3.0       # Radians per second
const BOB_SPEED: float = 2.5        # Bob frequency
const BOB_HEIGHT: float = 0.15      # Bob amplitude
const MAGNET_RANGE: float = 2.0     # Auto-collect distance
const MAGNET_SPEED: float = 12.0    # Pull speed when magnetized
const MAGNET_TARGET := Vector3(0.0, 2.15, 0.0)  # Above the hero's head
const CoinVFXScript = preload("res://scripts/vfx/coin_vfx.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

# One shared material per coin type instead of a new material for every coin.
static var _coin_materials: Dictionary = {}

var coin_type: String = "gold"
var _model: Node3D = null
## The shared list of coins (CoinBatch) and this coin's place in it.
var _batch: MultiMeshInstance3D = null
var _slot: int = -1
var _spin: float = 0.0
var _base_y: float = 0.0
var _time: float = 0.0
var _collected: bool = false
var _magnetized: bool = false
var _player_ref: Node3D = null
## A little four-point star that flashes on the coin now and then
## (Medium / High only).
var _glint: Sprite3D = null
static var _glint_texture: Texture2D = null


func setup(model_scene: PackedScene, type: String = "gold", batch: MultiMeshInstance3D = null) -> void:
	coin_type = type
	collision_layer = 8  # Collectibles layer (layer 4)
	collision_mask = 0
	add_to_group("coins")
	set_meta("coin_type", coin_type)

	# Instance the GLB model
	if batch:
		_batch = batch
		_slot = int(batch.call("take"))
	elif model_scene:
		_model = model_scene.instantiate()
		add_child(_model)
		_apply_coin_material(_model, coin_type)
	else:
		_create_placeholder()

	# Collision shape
	var col := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.5
	col.shape = sphere
	add_child(col)

	_base_y = position.y
	_time = randf() * TAU  # Random phase offset
	if GraphicsSettings.get_level() != "low":
		_glint = Sprite3D.new()
		_glint.texture = _get_glint_texture()
		_glint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_glint.shaded = false
		_glint.pixel_size = 0.0075
		_glint.position = Vector3(0.14, 0.16, 0.0)
		_glint.modulate = Color(1.0, 0.97, 0.8, 0.0)
		_glint.visible = false
		_glint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(_glint)
	_show_in_batch()


func _create_placeholder() -> void:
	_model = Node3D.new()
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.25
	cyl.bottom_radius = 0.25
	cyl.height = 0.08
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.1, 1.0)
	mat.metallic = 0.8
	mat.roughness = 0.3
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.1, 1.0)
	mat.emission_energy_multiplier = 0.3
	cyl.material = mat
	mesh_inst.mesh = cyl
	mesh_inst.rotation.x = deg_to_rad(90)
	_model.add_child(mesh_inst)
	add_child(_model)


func _exit_tree() -> void:
	if _slot >= 0 and is_instance_valid(_batch):
		_batch.call("give_back", _slot)
	_slot = -1


func _show_in_batch() -> void:
	if _slot >= 0 and is_instance_valid(_batch):
		var place := (get_parent() as Node3D).transform * transform
		# (Gone before it would swing past right in front of the camera.)
		var small := clampf((2.6 - global_position.z) / 1.4, 0.001, 1.0) if is_inside_tree() else 1.0
		_batch.call("show_at", _slot, place.rotated_local(Vector3.UP, _spin).scaled_local(Vector3.ONE * small))


func _process(delta: float) -> void:
	_show_in_batch()
	if _collected:
		return

	_time += delta

	# Spin
	_spin += SPIN_SPEED * delta
	if _model:
		_model.rotation.y = _spin

	# Bob
	position.y = _base_y + sin(_time * BOB_SPEED) * BOB_HEIGHT
	if _glint:
		# A quick flash every ~2.5 s, each coin at its own moment.
		var flash := maxf(0.0, sin(_time * 2.5) - 0.86) / 0.14
		_glint.visible = flash > 0.0
		_glint.modulate.a = flash
		_glint.rotation.z = _time * 1.5

	# Magnet pull toward player
	# The coin flies to a point just above the hero's head (not into the
	# body, where it would cross the hero on screen) and is taken a little
	# before it gets there.
	if _magnetized and _player_ref and is_instance_valid(_player_ref):
		var target: Vector3 = _player_ref.global_position + MAGNET_TARGET
		var dir: Vector3 = (target - global_position).normalized()
		global_position += dir * MAGNET_SPEED * delta
		if global_position.distance_to(target) < 0.75 or global_position.z > _player_ref.global_position.z + 0.2:
			collect()
		return

	# Check distance to player for magnet
	if not _player_ref:
		var players := get_tree().get_nodes_in_group("player") if is_inside_tree() else []
		if players.size() > 0:
			_player_ref = players[0]

	if _player_ref and is_instance_valid(_player_ref):
		var dist: float = global_position.distance_to(_player_ref.global_position + Vector3(0, 0.8, 0))
		if dist < MAGNET_RANGE:
			_magnetized = true


func collect() -> void:
	if _collected:
		return
	_collected = true

	GameManager.collect_coin(coin_type)
	AudioManager.play_coin_chain()

	# Spawn particle burst VFX
	if CoinVFXScript:
		var vfx := Node3D.new()
		vfx.set_script(CoinVFXScript)
		get_parent().add_child(vfx)
		vfx.global_position = global_position
		vfx._emit()

	# Pickup: a quick pop bigger, then up and away while it shrinks.
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector3(1.45, 1.45, 1.45), 0.07).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector3(0.01, 0.01, 0.01), 0.2).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "position:y", position.y + 1.3, 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_callback(queue_free)


## A soft four-point star, drawn once into a small picture.
static func _get_glint_texture() -> Texture2D:
	if _glint_texture:
		return _glint_texture
	var size := 48
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := (size - 1) * 0.5
	for y in size:
		for x in size:
			var dx := absf(x - c) / c
			var dy := absf(y - c) / c
			var star := maxf(1.0 - dx * 9.0 * dy - dx, 0.0) + maxf(1.0 - dy * 9.0 * dx - dy, 0.0)
			var core := maxf(1.0 - sqrt(dx * dx + dy * dy) * 2.6, 0.0)
			var a := clampf(star * 0.8 + core, 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, a))
	_glint_texture = ImageTexture.create_from_image(image)
	return _glint_texture


func _apply_coin_material(node: Node, type: String) -> void:
	## Override coin mesh materials to look like real shiny metal coins.
	_override_coin_meshes(node, coin_material(type))


static func coin_material(type: String) -> StandardMaterial3D:
	if _coin_materials.has(type):
		return _coin_materials[type]
	var mat := StandardMaterial3D.new()
	match type:
		"gold":
			mat.albedo_color = Color(1.0, 0.84, 0.0)  # Real gold color
			mat.metallic = 1.0
			mat.roughness = 0.15
			mat.emission_enabled = true
			mat.emission = Color(1.0, 0.78, 0.0)
			mat.emission_energy_multiplier = 0.6
			mat.rim_enabled = true
			mat.rim = 0.6
			mat.rim_tint = 0.2
		"silver":
			mat.albedo_color = Color(0.85, 0.85, 0.88)
			mat.metallic = 1.0
			mat.roughness = 0.2
			mat.emission_enabled = true
			mat.emission = Color(0.8, 0.82, 0.85)
			mat.emission_energy_multiplier = 0.3
		"bronze":
			mat.albedo_color = Color(0.8, 0.5, 0.2)
			mat.metallic = 0.9
			mat.roughness = 0.3
			mat.emission_enabled = true
			mat.emission = Color(0.7, 0.45, 0.15)
			mat.emission_energy_multiplier = 0.2
	_coin_materials[type] = mat
	return mat


func _override_coin_meshes(node: Node, mat: StandardMaterial3D) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_override_coin_meshes(child, mat)
