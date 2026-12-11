extends RefCounted
## PlayerOutfits - Bangladeshi kid outfits for the runner.
##
## Every outfit is made in code from a model that is already in
## assets/Characters/nature_variants (no new art files):
##   bd_panjabi - Kimono_Male model: white panjabi + pajama, white tupi.
##   bd_lungi   - Kimono_Male model: check lungi, mustard fotua, red gamchha.
##   bd_school  - Cowboy_Male model: white shirt, navy pants, navy tie.
##
## How it works:
##   1. Each surface of the model is found by its material name (Clothes,
##      Band, Pants ...) and gets a new colour.
##   2. Where only part of a surface changes (lungi below the waist, the
##      cowboy hat on the head), the shader needs to know where a pixel sits
##      on the standing body. The mesh is copied once with its standing-pose
##      position stored in UV / UV2, so the pattern moves with the body.
##   3. Small extra pieces (tupi, tie) hang on the Head / Torso bones.
##
## Heights below are in the model's own units (feet at 0, head top at ~3.1).

const DEFAULT_OUTFIT := "bd_panjabi"
const OUTFIT_ORDER: Array[String] = ["bd_panjabi", "bd_lungi", "bd_school"]
const OUTFIT_TITLES_BN: Dictionary = {
	"bd_panjabi": "পাঞ্জাবি",
	"bd_lungi": "লুঙ্গি",
	"bd_school": "স্কুল ড্রেস",
}

const PANJABI_WHITE := Color(0.97, 0.96, 0.91)
const PANJABI_BELT := Color(0.91, 0.90, 0.85)
const TUPI_WHITE := Color(0.99, 0.99, 0.96)
const TUPI_RIM := Color(0.86, 0.82, 0.68)
const FOTUA_MUSTARD := Color(0.93, 0.66, 0.20)
const LUNGI_BLUE := Color(0.13, 0.25, 0.55)
const LUNGI_GREEN := Color(0.12, 0.46, 0.32)
const LUNGI_LINE := Color(0.92, 0.92, 0.86)
const GAMCHHA_RED := Color(0.78, 0.14, 0.12)
const GAMCHHA_DARK := Color(0.52, 0.06, 0.08)
const SHIRT_WHITE := Color(0.96, 0.97, 0.98)
const SHIRT_FRONT := Color(0.93, 0.94, 0.95)
const SCHOOL_NAVY := Color(0.10, 0.15, 0.33)
const SHOE_BLACK := Color(0.07, 0.06, 0.06)

## Per outfit, per material name. Keys a surface can use:
##   color      - main colour (above "split" when a split is set)
##   hide       - true hides the whole surface
##   hide_above - hides the part above this height
##   split      - below this height use "low" (and "plaid" when given)
##   low        - colour below the split
##   plaid      - [wide stripe colour, thin line colour] check pattern
##   check_size - size of one check square
## A material name that is not listed keeps the model's own colour.
const LOOKS: Dictionary = {
	"bd_panjabi": {
		"Clothes": {"color": PANJABI_WHITE},
		# Waist band stays as a white belt; the red head band goes under the tupi.
		"Band": {"color": PANJABI_BELT, "hide_above": 2.5},
	},
	"bd_lungi": {
		"Clothes": {
			"color": FOTUA_MUSTARD,
			"split": 1.15,
			"low": LUNGI_BLUE,
			"plaid": [LUNGI_GREEN, LUNGI_LINE],
			"check_size": 0.17,
		},
		# Waist band + head band become a red check gamchha.
		"Band": {
			"color": GAMCHHA_RED,
			"plaid": [GAMCHHA_DARK, LUNGI_LINE],
			"check_size": 0.09,
		},
	},
	"bd_school": {
		"Jacket": {"color": SHIRT_WHITE},
		"Top": {"color": SHIRT_FRONT},
		"Scarf": {"color": SHIRT_WHITE},
		"Pants": {"color": SCHOOL_NAVY},
		# Brown parts: the hat on the head goes away, the belt turns black.
		"HatBrown": {"color": SHOE_BLACK, "hide_above": 2.6},
		"HatLightBrown": {"hide": true},
		# "Hair" on this model is a moustache: not for a school kid.
		"Hair": {"hide": true},
	},
}

## Extra pieces hung on bones.
const EXTRAS: Dictionary = {
	"bd_panjabi": [{"bone": "Head", "shape": "tupi"}],
	"bd_school": [{"bone": "Torso", "shape": "tie"}],
}

const CLOTH_SHADER_CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 high_color : source_color = vec4(1.0);
uniform vec4 low_color : source_color = vec4(1.0);
uniform vec4 stripe_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 line_color : source_color = vec4(1.0);
uniform float split_y = -100.0;
uniform float hide_above_y = 100.0;
uniform float use_plaid = 0.0;
uniform float check_size = 0.17;
uniform float roughness_value = 0.9;

// Standing-pose position, stored in UV (x, y) and UV2 (z) by player_outfits.gd.
varying vec3 bind_pos;

void vertex() {
	bind_pos = vec3(UV.x, UV.y, UV2.x);
}

float band(float c, float width) {
	return step(fract(c), width);
}

void fragment() {
	if (bind_pos.y > hide_above_y) {
		discard;
	}
	vec3 col = high_color.rgb;
	if (bind_pos.y < split_y) {
		col = low_color.rgb;
		if (use_plaid > 0.5) {
			float around = atan(bind_pos.x, bind_pos.z) / 6.2832 * 2.4;
			float u = around / check_size;
			float v = bind_pos.y / check_size;
			col = mix(col, stripe_color.rgb, max(band(u, 0.30), band(v, 0.30)) * 0.85);
			col = mix(col, line_color.rgb, max(band(u + 0.5, 0.07), band(v + 0.5, 0.07)));
		}
	}
	ALBEDO = col;
	ROUGHNESS = roughness_value;
}
"""

static var _cloth_shader: Shader = null
static var _bind_uv_meshes: Dictionary = {}


static func is_outfit(outfit_id: String) -> bool:
	return OUTFIT_ORDER.has(outfit_id)


## Repaints the model under visual_root and adds the outfit's extra pieces.
static func apply(visual_root: Node, outfit_id: String) -> void:
	if not is_outfit(outfit_id):
		outfit_id = DEFAULT_OUTFIT
	var looks: Dictionary = LOOKS.get(outfit_id, {})
	var extras: Array = EXTRAS.get(outfit_id, [])
	var extras_done := false
	for mesh_instance in _find_mesh_instances(visual_root):
		_paint_mesh(mesh_instance, looks)
		if not extras_done and mesh_instance.skin != null:
			_add_extras(mesh_instance, extras)
			extras_done = true


static func _find_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		found.append(node as MeshInstance3D)
	for child in node.get_children():
		found.append_array(_find_mesh_instances(child))
	return found


static func _paint_mesh(mesh_instance: MeshInstance3D, looks: Dictionary) -> void:
	var source := mesh_instance.mesh as ArrayMesh
	if source == null:
		return

	var needs_bind_uv := false
	var matched := 0
	for surface_idx in source.get_surface_count():
		var look := _look_for(looks, _surface_name(source, surface_idx))
		if look.is_empty():
			continue
		matched += 1
		if _look_needs_shader(look):
			needs_bind_uv = true

	if matched == 0:
		if OS.is_debug_build():
			var names: Array[String] = []
			for surface_idx in source.get_surface_count():
				names.append(_surface_name(source, surface_idx))
			print("[PlayerOutfits] no outfit colours matched surfaces: ", names)
		return

	var mesh := _get_bind_uv_mesh(source) if needs_bind_uv else source
	mesh_instance.mesh = mesh
	for surface_idx in mesh.get_surface_count():
		var look := _look_for(looks, _surface_name(source, surface_idx))
		if look.is_empty():
			continue
		mesh_instance.set_surface_override_material(surface_idx, _make_material(look))


static func _surface_name(mesh: ArrayMesh, surface_idx: int) -> String:
	var material := mesh.surface_get_material(surface_idx)
	if material and not material.resource_name.is_empty():
		return material.resource_name
	return mesh.surface_get_name(surface_idx)


static func _look_for(looks: Dictionary, surface_name: String) -> Dictionary:
	if looks.has(surface_name):
		return looks[surface_name]
	# Godot can add a suffix to imported names ("Clothes_001"); match the start.
	for key in looks.keys():
		if surface_name.begins_with(str(key) + "_") or surface_name.begins_with(str(key) + "."):
			return looks[key]
	return {}


static func _look_needs_shader(look: Dictionary) -> bool:
	return look.has("split") or look.has("hide_above") or look.has("plaid")


static func _make_material(look: Dictionary) -> Material:
	if look.get("hide", false):
		var hidden := StandardMaterial3D.new()
		hidden.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		hidden.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		return hidden

	var main_color: Color = look.get("color", Color.WHITE)
	if not _look_needs_shader(look):
		var plain := StandardMaterial3D.new()
		plain.albedo_color = main_color
		plain.roughness = 0.9
		plain.cull_mode = BaseMaterial3D.CULL_DISABLED
		return plain

	var material := ShaderMaterial.new()
	material.shader = _get_cloth_shader()
	material.set_shader_parameter("high_color", main_color)
	material.set_shader_parameter("low_color", look.get("low", main_color))
	material.set_shader_parameter("hide_above_y", float(look.get("hide_above", 100.0)))
	var plaid: Array = look.get("plaid", [])
	if plaid.size() >= 2:
		material.set_shader_parameter("use_plaid", 1.0)
		material.set_shader_parameter("stripe_color", plaid[0])
		material.set_shader_parameter("line_color", plaid[1])
		material.set_shader_parameter("check_size", float(look.get("check_size", 0.17)))
		# Check pattern with no split covers the whole surface.
		material.set_shader_parameter("split_y", float(look.get("split", 100.0)))
	else:
		material.set_shader_parameter("split_y", float(look.get("split", -100.0)))
	return material


static func _get_cloth_shader() -> Shader:
	if _cloth_shader == null:
		_cloth_shader = Shader.new()
		_cloth_shader.code = CLOTH_SHADER_CODE
	return _cloth_shader


## Copy of the mesh with each vertex's standing-pose position in UV / UV2.
## Made once per model and reused for every run.
static func _get_bind_uv_mesh(source: ArrayMesh) -> ArrayMesh:
	if _bind_uv_meshes.has(source):
		return _bind_uv_meshes[source]
	var out := ArrayMesh.new()
	for surface_idx in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface_idx)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		uv.resize(verts.size())
		uv2.resize(verts.size())
		for i in verts.size():
			var p := verts[i]
			uv[i] = Vector2(p.x, p.y)
			uv2[i] = Vector2(p.z, 0.0)
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		var flags := source.surface_get_format(surface_idx) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(source.surface_get_primitive_type(surface_idx), arrays, [], {}, flags)
		out.surface_set_name(surface_idx, source.surface_get_name(surface_idx))
		out.surface_set_material(surface_idx, source.surface_get_material(surface_idx))
	_bind_uv_meshes[source] = out
	return out


static func _add_extras(mesh_instance: MeshInstance3D, extras: Array) -> void:
	if extras.is_empty():
		return
	var skeleton := mesh_instance.get_node_or_null(mesh_instance.skeleton) as Skeleton3D
	if skeleton == null:
		skeleton = mesh_instance.get_parent() as Skeleton3D
	if skeleton == null:
		return
	for extra in extras:
		var bone_name := str(extra.get("bone", ""))
		var bone_idx := skeleton.find_bone(bone_name)
		if bone_idx < 0:
			continue
		var attachment := BoneAttachment3D.new()
		attachment.name = "Outfit_%s" % str(extra.get("shape", "piece"))
		skeleton.add_child(attachment)
		attachment.bone_name = bone_name
		var piece := _build_piece(str(extra.get("shape", "")))
		if piece == null:
			continue
		# Pieces are modelled in the standing-pose space of the mesh; the bind
		# pose moves them into the bone's own space so they follow the bone.
		piece.transform = _bind_pose(mesh_instance, skeleton, bone_idx)
		attachment.add_child(piece)


static func _bind_pose(mesh_instance: MeshInstance3D, skeleton: Skeleton3D, bone_idx: int) -> Transform3D:
	var skin := mesh_instance.skin
	if skin:
		var bone_name := skeleton.get_bone_name(bone_idx)
		for bind_idx in skin.get_bind_count():
			var bind_bone := skin.get_bind_bone(bind_idx)
			if bind_bone == bone_idx or (bind_bone < 0 and str(skin.get_bind_name(bind_idx)) == bone_name):
				return skin.get_bind_pose(bind_idx)
	return skeleton.get_bone_global_rest(bone_idx).affine_inverse()


static func _build_piece(shape: String) -> Node3D:
	match shape:
		"tupi":
			return _build_tupi()
		"tie":
			return _build_tie()
	return null


## Round white cap sitting on top of the head (head top is at ~3.13).
static func _build_tupi() -> Node3D:
	var root := Node3D.new()
	root.name = "Tupi"

	var cap := CylinderMesh.new()
	cap.top_radius = 0.50
	cap.bottom_radius = 0.545
	cap.height = 0.34
	cap.radial_segments = 16
	cap.rings = 1
	cap.material = _plain_material(TUPI_WHITE)
	root.add_child(_mesh_node("Cap", cap, Vector3(0.0, 3.03, 0.0)))

	var rim := CylinderMesh.new()
	rim.top_radius = 0.556
	rim.bottom_radius = 0.556
	rim.height = 0.06
	rim.radial_segments = 16
	rim.rings = 1
	rim.material = _plain_material(TUPI_RIM)
	root.add_child(_mesh_node("Rim", rim, Vector3(0.0, 2.89, 0.0)))
	return root


## Navy school tie on the front of the shirt (chest front is at z ~0.23).
static func _build_tie() -> Node3D:
	var root := Node3D.new()
	root.name = "Tie"
	var tie_material := _plain_material(SCHOOL_NAVY)

	var knot := BoxMesh.new()
	knot.size = Vector3(0.15, 0.09, 0.06)
	knot.material = tie_material
	root.add_child(_mesh_node("Knot", knot, Vector3(0.0, 1.95, 0.225)))

	var blade := BoxMesh.new()
	blade.size = Vector3(0.12, 0.42, 0.03)
	blade.material = tie_material
	root.add_child(_mesh_node("Blade", blade, Vector3(0.0, 1.69, 0.25)))

	var tip := PrismMesh.new()
	tip.size = Vector3(0.12, 0.08, 0.03)
	tip.material = tie_material
	var tip_node := _mesh_node("Tip", tip, Vector3(0.0, 1.44, 0.25))
	tip_node.rotation.z = PI
	root.add_child(tip_node)
	return root


static func _mesh_node(node_name: String, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.position = pos
	return node


static func _plain_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
