extends Node
## ExtremeBend - draws the Extreme world bent along the track: the road ahead
## really sweeps left and right and climbs and drops (ExtremeTrack), while
## the game itself still plays in straight lanes, so every hit, jump and
## near miss is decided exactly as before.
##
## How: every material in the world's chunks is swapped for a copy whose
## vertex shader moves each point sideways and up by how far ahead it is
## (offset = a·u² + b·u³ sideways, c·u² + e·u³ up, u = metres ahead / 100).
## Each frame the four numbers are fitted to the road ahead of the player
## and set as one global shader value, so the whole world bends at once for
## the price of a few multiply-adds per vertex. Near the player the offset
## and its slope are zero, so what is close is exactly where the game says.
##
## StandardMaterial3D has no way to hand out its shader in Godot 4.6, so the
## copies are rebuilt from a template that covers the features the game's
## materials use (colour and textures, vertex colour, normal, roughness and
## AO maps, emission, rim, transparency, unshaded, culling, billboards,
## triplanar). The game's own ShaderMaterials get the bend added at the end
## of their vertex() code, in place, so their parameters keep working.

const ExtremeTrack = preload("res://scripts/extreme/extreme_track.gd")

const GLOBAL_COEF := "xb_coef"
const GLOBAL_ON := "xb_on"
## Metres ahead after which the offset stops growing.
const MAX_AHEAD := 190.0

static var _registered: bool = false
static var _shaders: Dictionary = {}          # feature key -> Shader
static var _bent_code: Dictionary = {}        # shader instance id -> [weakref, Shader]
static var _converted: Dictionary = {}        # material instance id -> [weakref, Material]
static var _sub_meshes: Dictionary = {}       # mesh instance id -> [weakref, Mesh]
## What could not be bent (the check scene prints it).
static var unhandled: Dictionary = {}

var _container: Node3D
var coef: Vector4 = Vector4.ZERO
## Curvature (1/m, + right) at the player, and the sideways offset of the
## road 35 m ahead (the camera looks a little into the turn).
var curvature_here: float = 0.0
var look_offset: float = 0.0
var slope_ahead: float = 0.0


static func register_globals() -> void:
	if _registered:
		return
	_registered = true
	RenderingServer.global_shader_parameter_add(GLOBAL_COEF, RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4.ZERO)
	RenderingServer.global_shader_parameter_add(GLOBAL_ON, RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0)


static func set_bend(value: Vector4, on: bool) -> void:
	register_globals()
	RenderingServer.global_shader_parameter_set(GLOBAL_COEF, value)
	RenderingServer.global_shader_parameter_set(GLOBAL_ON, 1.0 if on else 0.0)


func _ready() -> void:
	add_to_group("extreme_bend")
	register_globals()
	process_priority = -10


func _exit_tree() -> void:
	# The letters game uses some of the same shader materials: leave flat.
	set_bend(Vector4.ZERO, false)


func _process(_delta: float) -> void:
	if _container == null:
		var gen := get_tree().get_first_node_in_group("world_generator")
		if gen:
			_container = gen.get_node_or_null("ChunkContainer") as Node3D
		if _container == null:
			return
	var s: float = _container.position.z
	_fit(ExtremeTrack.bend_samples(s))
	set_bend(coef, ExtremeTrack.enabled)
	curvature_here = ExtremeTrack.curvature(s + 8.0)
	look_offset = offset_at(35.0).x
	slope_ahead = offset_at(40.0).y / 40.0
	# Lights cannot be bent by a shader: move them to where their lamp is drawn.
	for node in get_tree().get_nodes_in_group("xb_lights"):
		var light := node as Node3D
		if light == null or not light.is_inside_tree():
			continue
		var base: Vector3 = light.get_meta("xb_base", light.position)
		var parent := light.get_parent() as Node3D
		var world_base: Vector3 = parent.global_transform * base if parent else base
		var off := offset_at(-world_base.z)
		var local_off: Vector3 = Vector3(off.x, off.y, 0.0)
		if parent:
			local_off = parent.global_transform.basis.inverse() * local_off
		light.position = base + local_off


## Least-squares fit of x = a·u² + b·u³ (and the same for y) to the samples.
func _fit(samples: Array[Vector2]) -> void:
	var s4 := 0.0
	var s5 := 0.0
	var s6 := 0.0
	var bx2 := 0.0
	var bx3 := 0.0
	var by2 := 0.0
	var by3 := 0.0
	for i in range(1, samples.size()):
		var u := float(i) * ExtremeTrack.SAMPLE_STEP / 100.0
		var u2 := u * u
		var u3 := u2 * u
		# Nearer samples count more: that is where the player is looking.
		var w := 1.6 if i <= 8 else 1.0
		s4 += w * u2 * u2
		s5 += w * u2 * u3
		s6 += w * u3 * u3
		bx2 += w * samples[i].x * u2
		bx3 += w * samples[i].x * u3
		by2 += w * samples[i].y * u2
		by3 += w * samples[i].y * u3
	var det := s4 * s6 - s5 * s5
	if absf(det) < 1e-9:
		coef = Vector4.ZERO
		return
	var a := (bx2 * s6 - bx3 * s5) / det
	var b := (s4 * bx3 - s5 * bx2) / det
	var c := (by2 * s6 - by3 * s5) / det
	var e := (s4 * by3 - s5 * by2) / det
	coef = Vector4(a, b, c, e)


## The bend offset (sideways, up) at `ahead` metres in front of the player.
func offset_at(ahead: float) -> Vector2:
	var u := clampf(ahead, 0.0, MAX_AHEAD) / 100.0
	return Vector2(coef.x * u * u + coef.y * u * u * u, coef.z * u * u + coef.w * u * u * u)


# =============================================================================
# Converting a chunk
# =============================================================================

## Bends everything drawn under `root` (a new chunk, just set up).
static func convert_tree(root: Node) -> void:
	register_globals()
	_convert_node(root)
	if _converted.size() > 6000:
		_converted.clear()
	if _sub_meshes.size() > 3000:
		_sub_meshes.clear()


static func _convert_node(node: Node) -> void:
	if node is MeshInstance3D:
		_convert_mesh_instance(node as MeshInstance3D)
	elif node is MultiMeshInstance3D:
		_convert_multimesh(node as MultiMeshInstance3D)
	elif node is Label3D:
		# Text cannot be bent with its font: hidden in Extreme.
		(node as Label3D).visible = false
	elif node is SpriteBase3D and (node as GeometryInstance3D).material_override == null:
		_convert_sprite(node as SpriteBase3D)
	elif node is GeometryInstance3D:
		var gi := node as GeometryInstance3D
		if gi.material_override:
			gi.material_override = bent_material(gi.material_override)
		else:
			unhandled[gi.get_class()] = int(unhandled.get(gi.get_class(), 0)) + 1
	elif node is Light3D:
		node.add_to_group("xb_lights")
		node.set_meta("xb_base", (node as Node3D).position)
	for child in node.get_children():
		_convert_node(child)


static var _sprite_mats: Dictionary = {}


## A sprite draws with a material made for it: rebuild that as a standard
## material with the sprite's texture and settings, then bend it.
static func _convert_sprite(spr: SpriteBase3D) -> void:
	var tex: Texture2D = spr.get("texture") as Texture2D
	if tex == null:
		spr.visible = false
		return
	var key := "%d|%d|%d|%d|%d|%d|%s" % [tex.get_instance_id(), spr.alpha_cut, int(spr.shaded), int(spr.double_sided),
		spr.billboard, spr.texture_filter, str(spr.modulate)]
	var mat: Material = _sprite_mats.get(key)
	if mat == null:
		var m := StandardMaterial3D.new()
		m.albedo_texture = tex
		m.albedo_color = spr.modulate
		m.vertex_color_use_as_albedo = true
		match spr.alpha_cut:
			SpriteBase3D.ALPHA_CUT_DISCARD:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m.alpha_scissor_threshold = spr.alpha_scissor_threshold
			SpriteBase3D.ALPHA_CUT_OPAQUE_PREPASS:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
			SpriteBase3D.ALPHA_CUT_HASH:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_HASH
			_:
				m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL if spr.shaded else BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED if spr.double_sided else BaseMaterial3D.CULL_BACK
		m.billboard_mode = int(spr.billboard) as BaseMaterial3D.BillboardMode
		m.texture_filter = int(spr.texture_filter) as BaseMaterial3D.TextureFilter
		m.no_depth_test = spr.no_depth_test
		mat = bent_material(m)
		_sprite_mats[key] = mat
	spr.material_override = mat


static func _convert_mesh_instance(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	mi.mesh = _subdivided(mi.mesh)
	if mi.material_overlay:
		mi.material_overlay = bent_material(mi.material_overlay)
	if mi.material_override:
		mi.material_override = bent_material(mi.material_override)
		return
	for i in mi.mesh.get_surface_count():
		var mat: Material = mi.get_surface_override_material(i)
		if mat == null:
			mat = mi.mesh.surface_get_material(i)
		if mat == null:
			mat = _default_material()
		mi.set_surface_override_material(i, bent_material(mat))


static func _convert_multimesh(mmi: MultiMeshInstance3D) -> void:
	if mmi.material_override:
		mmi.material_override = bent_material(mmi.material_override)
		return
	var mm := mmi.multimesh
	if mm == null or mm.mesh == null:
		return
	var mesh := mm.mesh
	if mesh.get_surface_count() == 1:
		var mat: Material = mesh.surface_get_material(0)
		mmi.material_override = bent_material(mat if mat else _default_material())
		return
	# Several surfaces: one bent copy of the mesh (kept for every chunk that
	# uses the same mesh), set on this chunk's own multimesh.
	var key := mesh.get_instance_id()
	var hit: Array = _sub_meshes.get(key, [])
	var copy: Mesh = null
	if hit.size() == 2 and (hit[0] as WeakRef).get_ref() == mesh:
		copy = hit[1]
	else:
		copy = mesh.duplicate()
		for i in copy.get_surface_count():
			var m: Material = copy.surface_get_material(i)
			copy.surface_set_material(i, bent_material(m if m else _default_material()))
		_sub_meshes[key] = [weakref(mesh), copy]
	mm.mesh = copy


## Long flat boxes and planes (road, verges, ground) get extra rows of
## vertices along the track, so they bend smoothly instead of in 20 m steps.
static func _subdivided(mesh: Mesh) -> Mesh:
	var depth := 0.0
	if mesh is BoxMesh:
		depth = (mesh as BoxMesh).size.z
		if (mesh as BoxMesh).subdivide_depth > 0:
			return mesh
	elif mesh is PlaneMesh:
		depth = (mesh as PlaneMesh).size.y
		if (mesh as PlaneMesh).subdivide_depth > 0:
			return mesh
	else:
		return mesh
	if depth < 6.0:
		return mesh
	var key := mesh.get_instance_id()
	var hit: Array = _sub_meshes.get(key, [])
	if hit.size() == 2 and (hit[0] as WeakRef).get_ref() == mesh:
		return hit[1]
	var copy: PrimitiveMesh = mesh.duplicate()
	var steps := clampi(int(ceil(depth / 4.0)) - 1, 1, 24)
	if copy is BoxMesh:
		(copy as BoxMesh).subdivide_depth = steps
	else:
		(copy as PlaneMesh).subdivide_depth = steps
	_sub_meshes[key] = [weakref(mesh), copy]
	return copy


static var _default: StandardMaterial3D


static func _default_material() -> StandardMaterial3D:
	if _default == null:
		_default = StandardMaterial3D.new()
	return _default


## The bent copy of a material (made once, then shared).
static func bent_material(mat: Material) -> Material:
	if mat == null:
		return null
	if mat.has_meta("xb_bent"):
		return mat
	var key := mat.get_instance_id()
	var hit: Array = _converted.get(key, [])
	if hit.size() == 2 and (hit[0] as WeakRef).get_ref() == mat:
		return hit[1]
	var out: Material = mat
	if mat is ShaderMaterial:
		_bend_shader_material(mat as ShaderMaterial)
		out = mat
	elif mat is StandardMaterial3D or mat is ORMMaterial3D:
		out = _from_base(mat as BaseMaterial3D)
	else:
		unhandled[mat.get_class()] = int(unhandled.get(mat.get_class(), 0)) + 1
		return mat
	if mat.next_pass and out != mat:
		out.next_pass = bent_material(mat.next_pass)
	elif mat.next_pass:
		mat.next_pass = bent_material(mat.next_pass)
	out.set_meta("xb_bent", true)
	_converted[key] = [weakref(mat), out]
	return out


# =============================================================================
# The game's own shaders: add the bend at the end of vertex()
# =============================================================================

const BEND_FUNC := """
global uniform vec4 xb_coef;
global uniform float xb_on;
vec3 _xb_offset(vec3 wp) {
	float u = clamp(-wp.z, 0.0, %.1f) * 0.01;
	float u2 = u * u;
	return vec3(xb_coef.x * u2 + xb_coef.y * u2 * u, xb_coef.z * u2 + xb_coef.w * u2 * u, 0.0) * xb_on;
}
""" % MAX_AHEAD


static func _bend_shader_material(sm: ShaderMaterial) -> void:
	var shader := sm.shader
	if shader == null or shader.has_meta("xb_bent"):
		return
	var key := shader.get_instance_id()
	var hit: Array = _bent_code.get(key, [])
	if hit.size() == 2 and (hit[0] as WeakRef).get_ref() == shader:
		sm.shader = hit[1]
		return
	var code: String = shader.code
	if not code.contains("shader_type spatial"):
		_bent_code[key] = [weakref(shader), shader]
		return
	var bent := Shader.new()
	bent.code = _inject(code)
	bent.set_meta("xb_bent", true)
	_bent_code[key] = [weakref(shader), bent]
	sm.shader = bent


static func _inject(code: String) -> String:
	var world := code.contains("world_vertex_coords")
	var line := "\tVERTEX += _xb_offset(VERTEX);\n" if world else \
		"\tVERTEX += inverse(mat3(MODEL_MATRIX)) * _xb_offset((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz);\n"
	# The bend function goes right after the render_mode line (or the
	# shader_type line), before any function that could use it.
	var insert_at := code.find("\n", code.find("shader_type"))
	var rm := code.find("render_mode")
	if rm >= 0:
		insert_at = code.find(";", rm) + 1
	var out := code.substr(0, insert_at) + "\n" + BEND_FUNC + code.substr(insert_at)
	var vpos := _find_function(out, "vertex")
	if vpos < 0:
		return out + "\nvoid vertex() {\n" + line + "}\n"
	# Find the closing brace of vertex() and add the line before it. A
	# `return` inside vertex() would skip it: such shaders are rare and still
	# draw (unbent) rather than break.
	var open := out.find("{", vpos)
	var depth := 0
	var i := open
	while i < out.length():
		var ch := out[i]
		if ch == "{":
			depth += 1
		elif ch == "}":
			depth -= 1
			if depth == 0:
				return out.substr(0, i) + line + out.substr(i)
		i += 1
	return out


static func _find_function(code: String, name: String) -> int:
	var rx := RegEx.new()
	rx.compile("void\\s+" + name + "\\s*\\(\\s*\\)")
	var m := rx.search(code)
	return m.get_start() if m else -1


# =============================================================================
# StandardMaterial3D -> a bent ShaderMaterial
# =============================================================================

const FILTERS := ["filter_nearest", "filter_linear", "filter_nearest_mipmap", "filter_linear_mipmap",
	"filter_nearest_mipmap_anisotropic", "filter_linear_mipmap_anisotropic"]


static func _from_base(m: BaseMaterial3D) -> ShaderMaterial:
	var f := {
		"tex": m.albedo_texture != null,
		"vcol": m.vertex_color_use_as_albedo,
		"vsrgb": m.vertex_color_is_srgb,
		"normal": m.normal_enabled and m.normal_texture != null,
		"rough_tex": m.roughness_texture != null,
		"metal_tex": m.metallic_texture != null,
		"ao": m.ao_enabled and m.ao_texture != null,
		"emit": m.emission_enabled,
		"emit_tex": m.emission_enabled and m.emission_texture != null,
		"rim": m.rim_enabled,
		"transp": int(m.transparency),
		"blend": int(m.blend_mode),
		"shade": int(m.shading_mode),
		"cull": int(m.cull_mode),
		"depth": int(m.depth_draw_mode),
		"nodepth": m.no_depth_test,
		"filter": int(m.texture_filter),
		"repeat": m.texture_repeat,
		"bill": int(m.billboard_mode),
		"tri": m.uv1_triplanar,
		"tri_world": m.uv1_world_triplanar,
		"nofog": m.disable_fog,
		"noshadow": m.disable_receive_shadows,
		"diffuse": int(m.diffuse_mode),
		"spec": int(m.specular_mode),
		"amb": m.disable_ambient_light,
	}
	var key := str(f)
	var shader: Shader = _shaders.get(key)
	if shader == null:
		shader = Shader.new()
		shader.code = _build_code(f)
		_shaders[key] = shader
	var sm := ShaderMaterial.new()
	sm.shader = shader
	sm.render_priority = m.render_priority
	sm.set_shader_parameter("albedo", m.albedo_color)
	sm.set_shader_parameter("roughness", m.roughness)
	sm.set_shader_parameter("metallic", m.metallic)
	sm.set_shader_parameter("specular", m.metallic_specular)
	sm.set_shader_parameter("uv1_scale", m.uv1_scale)
	sm.set_shader_parameter("uv1_offset", m.uv1_offset)
	sm.set_shader_parameter("uv1_blend_sharpness", m.uv1_triplanar_sharpness)
	sm.set_shader_parameter("alpha_scissor_threshold", m.alpha_scissor_threshold)
	if f["tex"]:
		sm.set_shader_parameter("texture_albedo", m.albedo_texture)
	if f["normal"]:
		sm.set_shader_parameter("texture_normal", m.normal_texture)
		sm.set_shader_parameter("normal_scale", m.normal_scale)
	if f["rough_tex"]:
		sm.set_shader_parameter("texture_roughness", m.roughness_texture)
		sm.set_shader_parameter("roughness_channel", _channel(m.roughness_texture_channel))
	if f["metal_tex"]:
		sm.set_shader_parameter("texture_metallic", m.metallic_texture)
		sm.set_shader_parameter("metallic_channel", _channel(m.metallic_texture_channel))
	if f["ao"]:
		sm.set_shader_parameter("texture_ao", m.ao_texture)
		sm.set_shader_parameter("ao_channel", _channel(m.ao_texture_channel))
		sm.set_shader_parameter("ao_light_affect", m.ao_light_affect)
	if f["emit"]:
		sm.set_shader_parameter("emission", m.emission)
		sm.set_shader_parameter("emission_energy", m.emission_energy_multiplier)
		if f["emit_tex"]:
			sm.set_shader_parameter("texture_emission", m.emission_texture)
	if f["rim"]:
		sm.set_shader_parameter("rim", m.rim)
		sm.set_shader_parameter("rim_tint", m.rim_tint)
	return sm


static func _channel(c: int) -> Vector4:
	match c:
		1:
			return Vector4(0, 1, 0, 0)
		2:
			return Vector4(0, 0, 1, 0)
		3:
			return Vector4(0, 0, 0, 1)
		4:
			return Vector4(0.333333, 0.333333, 0.333333, 0)
	return Vector4(1, 0, 0, 0)


static func _build_code(f: Dictionary) -> String:
	var modes: Array[String] = []
	modes.append(["blend_mix", "blend_add", "blend_sub", "blend_mul", "blend_premul_alpha"][clampi(int(f["blend"]), 0, 4)])
	var depth: int = f["depth"]
	modes.append(["depth_draw_opaque", "depth_draw_always", "depth_draw_never"][clampi(depth, 0, 2)])
	if int(f["transp"]) == 4:
		modes.append("depth_prepass_alpha")
	if bool(f["nodepth"]):
		modes.append("depth_test_disabled")
	modes.append(["cull_back", "cull_front", "cull_disabled"][clampi(int(f["cull"]), 0, 2)])
	modes.append(["diffuse_burley", "diffuse_lambert", "diffuse_lambert_wrap", "diffuse_toon"][clampi(int(f["diffuse"]), 0, 3)])
	modes.append(["specular_schlick_ggx", "specular_toon", "specular_disabled"][clampi(int(f["spec"]), 0, 2)])
	var shade: int = f["shade"]
	if shade == 0:
		modes.append("unshaded")
	elif shade == 2:
		modes.append("vertex_lighting")
	if bool(f["nofog"]):
		modes.append("fog_disabled")
	if bool(f["noshadow"]):
		modes.append("shadows_disabled")
	if bool(f["amb"]):
		modes.append("ambient_light_disabled")
	var bill: int = f["bill"]
	var tri: bool = f["tri"]
	if bill == 0:
		modes.append("world_vertex_coords")
	var sampler_hint := ", %s, %s" % [FILTERS[clampi(int(f["filter"]), 0, 5)], "repeat_enable" if bool(f["repeat"]) else "repeat_disable"]

	var c := "shader_type spatial;\nrender_mode %s;\n" % ", ".join(modes)
	c += BEND_FUNC
	c += "uniform vec4 albedo : source_color;\n"
	c += "uniform float roughness : hint_range(0.0, 1.0);\nuniform float metallic : hint_range(0.0, 1.0);\nuniform float specular : hint_range(0.0, 1.0);\n"
	c += "uniform vec3 uv1_scale;\nuniform vec3 uv1_offset;\nuniform float uv1_blend_sharpness;\nuniform float alpha_scissor_threshold;\n"
	if f["tex"]:
		c += "uniform sampler2D texture_albedo : source_color%s;\n" % sampler_hint
	if f["normal"]:
		c += "uniform sampler2D texture_normal : hint_roughness_normal%s;\nuniform float normal_scale;\n" % sampler_hint
	if f["rough_tex"]:
		c += "uniform sampler2D texture_roughness : hint_roughness_r%s;\nuniform vec4 roughness_channel;\n" % sampler_hint
	if f["metal_tex"]:
		c += "uniform sampler2D texture_metallic : hint_default_white%s;\nuniform vec4 metallic_channel;\n" % sampler_hint
	if f["ao"]:
		c += "uniform sampler2D texture_ao : hint_default_white%s;\nuniform vec4 ao_channel;\nuniform float ao_light_affect;\n" % sampler_hint
	if f["emit"]:
		c += "uniform vec4 emission : source_color;\nuniform float emission_energy;\n"
		if f["emit_tex"]:
			c += "uniform sampler2D texture_emission : source_color, hint_default_black%s;\n" % sampler_hint
	if f["rim"]:
		c += "uniform float rim : hint_range(0.0, 1.0);\nuniform float rim_tint : hint_range(0.0, 1.0);\n"
	if tri:
		c += "varying vec3 uv1_triplanar_pos;\nvarying vec3 uv1_power_normal;\n"
		c += """vec4 triplanar_texture(sampler2D p_sampler, vec3 p_weights, vec3 p_triplanar_pos) {
	vec4 samp = vec4(0.0);
	samp += texture(p_sampler, p_triplanar_pos.xy) * p_weights.z;
	samp += texture(p_sampler, p_triplanar_pos.xz) * p_weights.y;
	samp += texture(p_sampler, p_triplanar_pos.zy * vec2(-1.0, 1.0)) * p_weights.x;
	return samp;
}
"""

	# vertex()
	c += "void vertex() {\n"
	if bill == 0:
		if tri:
			if bool(f["tri_world"]):
				c += "\tvec3 tp = VERTEX;\n\tvec3 tn = NORMAL;\n"
			else:
				c += "\tmat4 inv_m = inverse(MODEL_MATRIX);\n\tvec3 tp = (inv_m * vec4(VERTEX, 1.0)).xyz;\n\tvec3 tn = normalize((inv_m * vec4(NORMAL, 0.0)).xyz);\n"
			c += "\tuv1_power_normal = pow(abs(tn), vec3(uv1_blend_sharpness));\n\tuv1_power_normal /= dot(uv1_power_normal, vec3(1.0));\n"
			c += "\tuv1_triplanar_pos = tp * uv1_scale + uv1_offset;\n\tuv1_triplanar_pos *= vec3(1.0, -1.0, 1.0);\n"
		else:
			c += "\tUV = UV * uv1_scale.xy + uv1_offset.xy;\n"
		c += "\tVERTEX += _xb_offset(VERTEX);\n"
	else:
		c += "\tUV = UV * uv1_scale.xy + uv1_offset.xy;\n"
		c += "\tvec4 origin = MODEL_MATRIX[3] + vec4(_xb_offset(MODEL_MATRIX[3].xyz), 0.0);\n"
		if bill == 2:
			c += "\tMODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0), origin);\n"
		else:
			c += "\tMODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], origin);\n"
		c += "\tMODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n"
		c += "\tMODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);\n"
	c += "}\n"

	# fragment()
	c += "void fragment() {\n"
	var sample := "texture(%s, UV)"
	if tri:
		sample = "triplanar_texture(%s, uv1_power_normal, uv1_triplanar_pos)"
	if f["tex"]:
		c += "\tvec4 albedo_tex = %s;\n" % (sample % "texture_albedo")
	else:
		c += "\tvec4 albedo_tex = vec4(1.0);\n"
	if f["vcol"]:
		if f["vsrgb"]:
			c += "\tvec3 vc = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));\n"
			c += "\talbedo_tex *= vec4(vc, COLOR.a);\n"
		else:
			c += "\talbedo_tex *= COLOR;\n"
	c += "\tALBEDO = albedo.rgb * albedo_tex.rgb;\n"
	c += "\tMETALLIC = metallic;\n\tSPECULAR = specular;\n"
	if f["metal_tex"]:
		c += "\tMETALLIC = dot(%s, metallic_channel) * metallic;\n" % (sample % "texture_metallic")
	if f["rough_tex"]:
		c += "\tROUGHNESS = dot(%s, roughness_channel) * roughness;\n" % (sample % "texture_roughness")
	else:
		c += "\tROUGHNESS = roughness;\n"
	if f["normal"]:
		c += "\tNORMAL_MAP = %s.rgb;\n\tNORMAL_MAP_DEPTH = normal_scale;\n" % (sample % "texture_normal")
	if f["ao"]:
		c += "\tAO = dot(%s, ao_channel);\n\tAO_LIGHT_AFFECT = ao_light_affect;\n" % (sample % "texture_ao")
	if f["emit"]:
		if f["emit_tex"]:
			c += "\tEMISSION = (emission.rgb + %s.rgb) * emission_energy;\n" % (sample % "texture_emission")
		else:
			c += "\tEMISSION = emission.rgb * emission_energy;\n"
	if f["rim"]:
		c += "\tRIM = rim;\n\tRIM_TINT = rim_tint;\n"
	var transp: int = f["transp"]
	if transp == 1 or transp == 4:
		c += "\tALPHA *= albedo.a * albedo_tex.a;\n"
	elif transp == 2:
		c += "\tALPHA *= albedo.a * albedo_tex.a;\n\tALPHA_SCISSOR_THRESHOLD = alpha_scissor_threshold;\n"
	elif transp == 3:
		c += "\tALPHA *= albedo.a * albedo_tex.a;\n\tALPHA_HASH_SCALE = 1.0;\n"
	c += "}\n"
	return c
