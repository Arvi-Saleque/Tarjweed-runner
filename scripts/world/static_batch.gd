extends RefCounted
## StaticBatch - joins the still things of a 3D place into a few big meshes.
##
## A village drawn thing by thing costs one draw call each, and again for its
## shadow. Everything here that never moves and shares the same simple look
## (vertex colours, a plain colour, the painted village models, or trees
## swaying in the wind) becomes one
## mesh per look, so the phone gets a handful of draw calls instead of a
## hundred. The picture stays the same.
##
## Only plain MeshInstance3D nodes without children or a script are joined.
## Whoever builds the place names the nodes it still moves (`keep`).

const KitMeshes = preload("res://scripts/world/kit_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")

const SWAY_SHADER := """
shader_type spatial;
render_mode cull_disabled;
// UV2.x: how far the wind bends this thing (sway / its own height).
void vertex() {
	float y = max(VERTEX.y, 0.0);
	float w = sin(TIME * 1.3 + VERTEX.x * 0.35 + VERTEX.z * 0.2) + 0.4 * sin(TIME * 2.9 + VERTEX.x);
	float bend = w * UV2.x * y * y;
	VERTEX.x += bend;
	VERTEX.z += bend * 0.5;
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
"""

## One joined mesh while it grows.
class Group:
	var material: Material
	var cast: GeometryInstance3D.ShadowCastingSetting
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var bends := PackedVector2Array()
	var uvs := PackedVector2Array()
	var index := PackedInt32Array()


static var _sway_material: ShaderMaterial
static var _flat_material: StandardMaterial3D


## Joins the children of `world` that are in `nodes` (all when empty) and not
## in `keep`. Returns how many nodes it took away.
static func bake(world: Node3D, nodes: Array = [], keep: Array = []) -> int:
	var kept := {}
	for node in keep:
		if node is Object and is_instance_valid(node):
			kept[node] = true
	var groups := {}
	var taken: Array[MeshInstance3D] = []
	var read := {}   # mesh -> its arrays (reading them back from the GPU is slow)
	for child in (nodes if not nodes.is_empty() else world.get_children()):
		if not is_instance_valid(child) or kept.has(child) or not (child is MeshInstance3D):
			continue
		var node := child as MeshInstance3D
		if node.get_parent() != world or node.get_child_count() > 0 or node.get_script() != null or not node.visible \
				or node.mesh == null or node.mesh.get_surface_count() != 1 or node.is_in_group("live"):
			continue
		var look := _look_of(node)
		if look.is_empty():
			continue
		var key := "%s|%d" % [look["key"], node.cast_shadow]
		if not groups.has(key):
			var fresh := Group.new()
			fresh.material = look["material"]
			fresh.cast = node.cast_shadow
			groups[key] = fresh
		if not read.has(node.mesh):
			read[node.mesh] = _arrays_of(node.mesh)
		_append(groups[key], node, look, read[node.mesh])
		taken.append(node)
	for key: String in groups:
		var g: Group = groups[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = g.verts
		arrays[Mesh.ARRAY_NORMAL] = g.normals
		arrays[Mesh.ARRAY_COLOR] = g.colors
		if not g.bends.is_empty():
			arrays[Mesh.ARRAY_TEX_UV2] = g.bends
		if not g.uvs.is_empty():
			arrays[Mesh.ARRAY_TEX_UV] = g.uvs
		arrays[Mesh.ARRAY_INDEX] = g.index
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var joined := MeshInstance3D.new()
		joined.name = "Joined"
		joined.mesh = mesh
		joined.material_override = g.material
		joined.cast_shadow = g.cast
		world.add_child(joined, true)
	for node in taken:
		node.queue_free()
		node.hide()
	return taken.size()


## One mesh from a few coloured shapes: `parts` = [[mesh, place, colour], ...].
## The colours sit in the vertices (use a vertex-colour material).
static func join_parts(parts: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for part: Array in parts:
		var source := _arrays_of(part[0])
		var colors: PackedColorArray = source[Mesh.ARRAY_COLOR]
		colors.fill(part[2])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = source[Mesh.ARRAY_VERTEX]
		arrays[Mesh.ARRAY_NORMAL] = source[Mesh.ARRAY_NORMAL]
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_INDEX] = source[Mesh.ARRAY_INDEX]
		var piece := ArrayMesh.new()
		piece.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		st.append_from(piece, 0, part[1])
	return st.commit()


## Which joined look a node fits, {} when it has to stay on its own.
static func _look_of(node: MeshInstance3D) -> Dictionary:
	var material := node.material_override
	if material == KitMeshes.plain_material():
		return {"key": "plain", "material": material}
	if material == PremiumMeshes.get_material():
		return {"key": "village", "material": material, "uv": true}
	if material == NatureMeshes.plant_material():
		return {"key": "nature", "material": material, "uv": true}
	if material is ShaderMaterial and (material as ShaderMaterial).get_shader_parameter("sway") != null:
		# The wind bends from the ground up: only things standing on it.
		if absf(node.position.y) > 0.3 or absf(node.rotation.x) + absf(node.rotation.z) > 0.001:
			return {}
		var bend := float((material as ShaderMaterial).get_shader_parameter("sway")) / float((material as ShaderMaterial).get_shader_parameter("height"))
		return {"key": "sway", "material": _get_sway_material(), "bend": bend / maxf(0.01, node.scale.y)}
	if material is StandardMaterial3D:
		var flat := material as StandardMaterial3D
		if flat.has_meta("stage_plain") and not flat.emission_enabled and flat.albedo_color.a >= 1.0 and flat.cull_mode == BaseMaterial3D.CULL_BACK:
			return {"key": "flat", "material": _get_flat_material(), "color": flat.albedo_color}
	return {}


static func _append(g: Group, node: MeshInstance3D, look: Dictionary, source: Array) -> void:
	var verts: PackedVector3Array = source[Mesh.ARRAY_VERTEX]
	var base := g.verts.size()
	g.verts.append_array(node.transform * verts)
	# Normals follow the inverse-transpose (their length does not matter: the
	# mesh stores directions only).
	var turn := Transform3D(node.transform.basis.inverse().transposed(), Vector3.ZERO)
	g.normals.append_array(turn * (source[Mesh.ARRAY_NORMAL] as PackedVector3Array))
	var colors: PackedColorArray = source[Mesh.ARRAY_COLOR]
	if look.has("color"):
		colors = colors.duplicate()
		colors.fill(look["color"])
	g.colors.append_array(colors)
	if look.has("uv"):
		g.uvs.append_array(source[Mesh.ARRAY_TEX_UV])
	if look.has("bend"):
		var bends := PackedVector2Array()
		bends.resize(verts.size())
		bends.fill(Vector2(float(look["bend"]), 0.0))
		g.bends.append_array(bends)
	if source[Mesh.ARRAY_INDEX] == null:
		g.index.append_array(PackedInt32Array(range(base, base + verts.size())))
	else:
		var index: PackedInt32Array = (source[Mesh.ARRAY_INDEX] as PackedInt32Array).duplicate()
		for i in index.size():
			index[i] += base
		g.index.append_array(index)


static func _arrays_of(mesh: Mesh) -> Array:
	var arrays := mesh.surface_get_arrays(0)
	if arrays[Mesh.ARRAY_COLOR] == null or (arrays[Mesh.ARRAY_COLOR] as PackedColorArray).is_empty():
		var white := PackedColorArray()
		white.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
		white.fill(Color.WHITE)
		arrays[Mesh.ARRAY_COLOR] = white
	return arrays


static func _get_sway_material() -> ShaderMaterial:
	if _sway_material == null:
		var shader := Shader.new()
		shader.code = SWAY_SHADER
		_sway_material = ShaderMaterial.new()
		_sway_material.shader = shader
	return _sway_material


## The same look as Stage3D.plain(), its colour in the vertices.
static func _get_flat_material() -> StandardMaterial3D:
	if _flat_material == null:
		_flat_material = StandardMaterial3D.new()
		_flat_material.vertex_color_use_as_albedo = true
		_flat_material.vertex_color_is_srgb = true
		_flat_material.roughness = 0.9
		_flat_material.metallic_specular = 0.15
	return _flat_material


## Every node a script holds on to (its variables, also inside arrays and
## dictionaries): the ones it may still move.
static func held_by(owner: Object) -> Array:
	var out: Array = []
	for property in owner.get_property_list():
		if int(property["usage"]) & PROPERTY_USAGE_SCRIPT_VARIABLE:
			_collect(owner.get(property["name"]), out, 0)
	return out


static func _collect(value: Variant, out: Array, depth: int) -> void:
	if value is Node:
		out.append(value)
	elif value is Array and depth < 4:
		for item in value:
			_collect(item, out, depth + 1)
	elif value is Dictionary and depth < 4:
		for key in value:
			_collect(value[key], out, depth + 1)
