extends Node3D
## ShowroomWorld - the 3D showroom behind "আমার গ্যারেজ": a soft studio
## cove (sky blue to cream), a round podium with a golden ring, a pool of
## light on the floor, festive paper bunting, warm and cool rim lights and a
## few drifting sparkles. The vehicle sits on `turntable`, which GarageScreen
## turns (by itself, or by the child's finger).

const NatureFX = preload("res://scripts/world/nature_fx.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## Where the podium stands: left of the middle, so the options panel on the
## right never covers the vehicle.
const PODIUM_AT := Vector3(-3.3, 0.0, 0.0)
const BUNTING_COLORS: Array[Color] = [Color("E5533D"), Color("F2B33D"), Color("3FA34D"), Color("2E86AB"), Color("C2459B")]

var turntable: Node3D
## The podium's top (GarageScreen paints it: grass for cars and bikes,
## water for boats).
var stand: MeshInstance3D
var _camera: Camera3D
var _time: float = 0.0
var _ring: MeshInstance3D


func _ready() -> void:
	_build_light()
	_build_room()
	_build_podium()
	_build_bunting()
	if GraphicsSettings.get_level() != "low":
		_build_sparkles()
	_camera = Camera3D.new()
	_camera.fov = 34.0
	add_child(_camera)
	_place_camera()


func _process(delta: float) -> void:
	_time += delta
	_place_camera()
	if _ring:
		var material := _ring.material_override as StandardMaterial3D
		if material:
			material.emission_energy_multiplier = 1.2 + 0.35 * sin(_time * 2.2)


func _place_camera() -> void:
	var sway := Vector3(sin(_time * 0.23) * 0.25, sin(_time * 0.31) * 0.08, 0.0)
	_camera.position = Vector3(0.0, 3.2, 11.6) + sway
	_camera.look_at(Vector3(0.0, 1.05, 0.0))


func _build_light() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("CFE6F2")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.86, 0.88, 0.94)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50.0, -28.0, 0.0)
	key.light_color = Color("FFF4E2")
	key.light_energy = 1.05
	key.shadow_enabled = GraphicsSettings.get_level() != "low"
	key.shadow_blur = 2.0
	key.directional_shadow_max_distance = 20.0
	add_child(key)
	# Warm and cool rim lights behind the podium make the paint shine at
	# its edges, like a toy in a shop window.
	for spec: Array in [[Vector3(-5.6, 2.6, -2.2), Color("FFC98A"), 1.6], [Vector3(1.2, 2.8, -2.4), Color("9CD4FF"), 1.4]]:
		var rim := OmniLight3D.new()
		rim.position = spec[0]
		rim.light_color = spec[1]
		rim.light_energy = spec[2]
		rim.omni_range = 7.0
		add_child(rim)


func _build_room() -> void:
	# A curved studio cove: the back wall bends into the floor, sky blue at
	# the top fading to warm cream.
	var cove := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 16.0
	cylinder.bottom_radius = 16.0
	cylinder.height = 18.0
	cylinder.radial_segments = 48
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	cove.mesh = cylinder
	cove.position = Vector3(0.0, 8.0, 2.0)
	var wall := StandardMaterial3D.new()
	wall.cull_mode = BaseMaterial3D.CULL_FRONT
	wall.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var gradient := Gradient.new()
	gradient.set_color(0, Color("5FA8DC"))
	gradient.set_color(1, Color("FCEBD0"))
	gradient.add_point(0.62, Color("BFE0F0"))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.5, 0.0)
	texture.fill_to = Vector2(0.5, 1.0)
	texture.width = 8
	texture.height = 128
	wall.albedo_texture = texture
	cove.material_override = wall
	cove.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cove)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40.0, 40.0)
	floor_mesh.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color("E9D3AE")
	floor_material.roughness = 0.6
	floor_material.metallic_specular = 0.3
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)
	# A pool of light on the floor round the podium.
	var pool := MeshInstance3D.new()
	var quad := PlaneMesh.new()
	quad.size = Vector2(9.0, 9.0)
	pool.mesh = quad
	pool.position = PODIUM_AT + Vector3(0.0, 0.01, 0.0)
	var pool_material := StandardMaterial3D.new()
	pool_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pool_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pool_material.albedo_color = Color(1.0, 0.92, 0.74, 0.22)
	pool_material.albedo_texture = _radial()
	pool.material_override = pool_material
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pool)
	# A soft dark ring where the podium meets the floor.
	var contact := MeshInstance3D.new()
	var contact_quad := PlaneMesh.new()
	contact_quad.size = Vector2(6.4, 6.4)
	contact.mesh = contact_quad
	contact.position = PODIUM_AT + Vector3(0.0, 0.015, 0.0)
	var contact_material := StandardMaterial3D.new()
	contact_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	contact_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	contact_material.albedo_color = Color(0.25, 0.18, 0.10, 0.45)
	contact_material.albedo_texture = _radial()
	contact.material_override = contact_material
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(contact)


func _build_podium() -> void:
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 2.25
	base_mesh.bottom_radius = 2.4
	base_mesh.height = 0.32
	base_mesh.radial_segments = 64
	base.mesh = base_mesh
	base.position = PODIUM_AT + Vector3(0.0, 0.16, 0.0)
	var base_material := StandardMaterial3D.new()
	base_material.albedo_color = Color("2D4C6E")
	base_material.roughness = 0.35
	base_material.metallic_specular = 0.7
	base.material_override = base_material
	add_child(base)

	_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 2.17
	torus.outer_radius = 2.29
	torus.rings = 64
	torus.ring_segments = 8
	_ring.mesh = torus
	_ring.position = PODIUM_AT + Vector3(0.0, 0.32, 0.0)
	var ring_material := StandardMaterial3D.new()
	ring_material.albedo_color = Color("FFD25A")
	ring_material.emission_enabled = true
	ring_material.emission = Color("FFC94A")
	ring_material.emission_energy_multiplier = 1.2
	ring_material.metallic = 0.6
	ring_material.roughness = 0.25
	_ring.material_override = ring_material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)

	turntable = Node3D.new()
	turntable.name = "Turntable"
	turntable.position = PODIUM_AT + Vector3(0.0, 0.32, 0.0)
	add_child(turntable)
	stand = MeshInstance3D.new()
	var top := CylinderMesh.new()
	top.top_radius = 2.12
	top.bottom_radius = 2.12
	top.height = 0.06
	top.radial_segments = 64
	stand.mesh = top
	stand.position.y = 0.0
	turntable.add_child(stand)


## A string of little paper flags across the back, like a village fair.
func _build_bunting() -> void:
	var flag_mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.22, 0.0, 0.0), Vector3(0.22, 0.0, 0.0), Vector3(0.0, -0.42, 0.0)])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK])
	flag_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var materials: Array[StandardMaterial3D] = []
	for color in BUNTING_COLORS:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.roughness = 0.8
		materials.append(material)
	for row in 1:
		var y0 := 5.4 - float(row) * 0.9
		var z := -7.0 - float(row) * 1.5
		var count := 26
		for i in count:
			var t := float(i) / float(count - 1)
			var x := lerpf(-10.0, 10.0, t)
			var sag := 0.9 * (1.0 - pow(2.0 * t - 1.0, 2.0))
			var flag := MeshInstance3D.new()
			flag.mesh = flag_mesh
			flag.material_override = materials[(i + row) % materials.size()]
			flag.position = Vector3(x, y0 - sag, z)
			flag.rotation.z = (t - 0.5) * 0.25
			flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(flag)


func _build_sparkles() -> void:
	var sparkles := CPUParticles3D.new()
	sparkles.amount = 18
	sparkles.lifetime = 3.0
	sparkles.position = PODIUM_AT + Vector3(0.0, 0.6, 0.0)
	sparkles.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	sparkles.emission_ring_axis = Vector3.UP
	sparkles.emission_ring_radius = 2.3
	sparkles.emission_ring_inner_radius = 1.8
	sparkles.emission_ring_height = 0.1
	sparkles.direction = Vector3.UP
	sparkles.spread = 10.0
	sparkles.gravity = Vector3.ZERO
	sparkles.initial_velocity_min = 0.25
	sparkles.initial_velocity_max = 0.5
	var quad := QuadMesh.new()
	quad.size = Vector2(0.12, 0.12)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_color = Color(1.0, 0.9, 0.55, 0.9)
	material.albedo_texture = _radial()
	material.vertex_color_use_as_albedo = true
	quad.material = material
	sparkles.mesh = quad
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.3, Color(1, 1, 1, 1))
	sparkles.color_ramp = fade
	add_child(sparkles)


func _radial() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 64
	texture.height = 64
	return texture


## Grass for cars and bikes, haor water for the boat.
func paint_stand(boat: bool) -> void:
	if boat:
		var water: Material = NatureFX.get_water_material("haor")
		if water != null:
			stand.material_override = water
			return
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("2F8FB3") if boat else Color("4E9A3A")
	material.roughness = 0.75
	stand.material_override = material
