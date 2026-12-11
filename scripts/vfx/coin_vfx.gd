extends Node3D
## CoinVFX — Spawns a particle burst at collect location, then self-destructs.
## Usage: create Node3D, set_script(coin_vfx.gd), add to tree, call _emit().
##
## Uses CPUParticles3D (no GPU particle shader to compile on the first coin)
## and shares the mesh, material, gradient and curve between every burst, so a
## coin pickup no longer builds new GPU resources mid-run.

const LIFETIME: float = 0.6
const PARTICLE_COUNT: int = 12
const STAR_TEXTURE_PATH: String = "res://assets/vfx/kenney_particle_pack/star_04.png"
const SPARK_TEXTURE_PATH: String = "res://assets/vfx/kenney_particle_pack/spark_01.png"

static var _star_mesh: QuadMesh = null
static var _spark_mesh: QuadMesh = null
static var _fade_gradient: Gradient = null
static var _scale_curve: Curve = null


func _emit() -> void:
	_ensure_shared_resources()

	# Star burst particles
	if _star_mesh:
		var stars := _create_particles(_star_mesh, 8, 0.5, Color(1.0, 0.85, 0.1, 1.0))
		add_child(stars)
		stars.emitting = true

	# Spark particles (smaller, faster)
	if _spark_mesh:
		var sparks := _create_particles(_spark_mesh, 6, 0.4, Color(1.0, 0.95, 0.5, 1.0))
		add_child(sparks)
		sparks.emitting = true

	# Self-destruct after particles finish
	await get_tree().create_timer(LIFETIME + 0.2).timeout
	queue_free()


static func _ensure_shared_resources() -> void:
	if _fade_gradient == null:
		# Fade out over lifetime
		_fade_gradient = Gradient.new()
		_fade_gradient.set_color(0, Color(1, 1, 1, 1))
		_fade_gradient.add_point(0.6, Color(1, 1, 1, 0.8))
		_fade_gradient.set_color(_fade_gradient.get_point_count() - 1, Color(1, 1, 1, 0))

	if _scale_curve == null:
		# Scale curve — grow slightly then shrink
		_scale_curve = Curve.new()
		_scale_curve.add_point(Vector2(0.0, 0.5))
		_scale_curve.add_point(Vector2(0.2, 1.0))
		_scale_curve.add_point(Vector2(1.0, 0.0))

	if _star_mesh == null:
		_star_mesh = _make_quad(_try_load_tex(STAR_TEXTURE_PATH), 0.15)
	if _spark_mesh == null:
		_spark_mesh = _make_quad(_try_load_tex(SPARK_TEXTURE_PATH), 0.08)


func _create_particles(mesh: Mesh, count: int, lifetime: float, color: Color) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = count
	particles.lifetime = lifetime
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.fixed_fps = 60
	particles.mesh = mesh

	particles.direction = Vector3(0, 1, 0)
	particles.spread = 180.0
	particles.initial_velocity_min = 2.0
	particles.initial_velocity_max = 4.5
	particles.gravity = Vector3(0, -5.0, 0)
	particles.damping_min = 2.0
	particles.damping_max = 4.0
	particles.scale_amount_min = 0.8
	particles.scale_amount_max = 1.4
	particles.scale_amount_curve = _scale_curve
	particles.color = color
	particles.color_ramp = _fade_gradient

	return particles


static func _make_quad(texture: Texture2D, size: float) -> QuadMesh:
	if texture == null:
		return null
	# Draw pass — billboard quad with texture
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	var draw_mat := StandardMaterial3D.new()
	draw_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw_mat.vertex_color_use_as_albedo = true
	draw_mat.albedo_texture = texture
	draw_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	draw_mat.no_depth_test = true
	quad.material = draw_mat
	return quad


static func _try_load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null
