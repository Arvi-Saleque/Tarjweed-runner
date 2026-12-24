extends CPUParticles3D
## DustVFX — Running dust particles at the player's feet.
## Attach as child of Player. Emits while grounded & running.
## CPUParticles3D: 8 particles cost nothing on the CPU, and there is no GPU
## particle shader to compile or transform-feedback pass on the phone.

const DUST_COLOR := Color(0.65, 0.55, 0.4, 0.4)

var _is_active: bool = false


func _ready() -> void:
	_setup_particles()
	emitting = false

	GameManager.game_started.connect(func(): _is_active = true)
	GameManager.game_over_triggered.connect(func(): _is_active = false; emitting = false)


func _process(_delta: float) -> void:
	if not _is_active:
		return

	var player := get_parent() as CharacterBody3D
	if not player:
		return

	# Emit only while grounded and running
	var controller: Node = player
	var is_grounded: bool = player.is_on_floor()
	var is_running: bool = controller.get("current_state") == 0  # PlayerState.RUNNING
	var is_playing: bool = GameManager.is_playing()

	var should_emit: bool = is_grounded and is_running and is_playing
	if should_emit != emitting:
		emitting = should_emit

	# Scale emission speed with game speed
	if emitting:
		var ratio: float = GameManager.get_speed_ratio()
		speed_scale = lerpf(0.7, 1.5, ratio)


func _setup_particles() -> void:
	amount = 8
	lifetime = 0.8
	one_shot = false
	explosiveness = 0.0
	randomness = 0.3
	fixed_fps = 30

	# Position at feet level
	position = Vector3(0.0, 0.05, 0.3)  # Slightly behind player

	direction = Vector3(0, 0.5, 1)  # Kick backward (world moves forward)
	spread = 35.0
	initial_velocity_min = 0.5
	initial_velocity_max = 1.5
	gravity = Vector3(0, 0.3, 0)  # Slight upward drift
	damping_min = 3.0
	damping_max = 5.0

	# Scale over time — grow then fade
	scale_amount_min = 0.6
	scale_amount_max = 1.2

	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.3))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1.0, 0.2))
	scale_amount_curve = curve

	# Color — brown dust, fades out
	color = DUST_COLOR
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0.6))
	gradient.add_point(0.5, Color(1, 1, 1, 0.4))
	gradient.set_color(gradient.get_point_count() - 1, Color(1, 1, 1, 0))
	color_ramp = gradient

	# Draw pass: a soft white puff, tinted by the ramp (the old specks of dirt were dark)
	var quad := QuadMesh.new()
	quad.size = Vector2(0.34, 0.34)
	var draw_mat := StandardMaterial3D.new()
	draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_mat.vertex_color_use_as_albedo = true
	draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	draw_mat.no_depth_test = false

	var tex: Texture2D = null
	if ResourceLoader.exists("res://assets/vfx/kenney_particle_pack/smoke_01.png"):
		tex = load("res://assets/vfx/kenney_particle_pack/smoke_01.png")
	if tex:
		draw_mat.albedo_texture = tex
	else:
		draw_mat.albedo_color = DUST_COLOR

	quad.material = draw_mat
	mesh = quad
