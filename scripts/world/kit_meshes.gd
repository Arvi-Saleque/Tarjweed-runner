extends RefCounted
## Models from the art kit (assets/Kit), ready for the scenery MultiMeshes.
##
## The .glb files are made by tools/blender/bake_kit.py from free CC0 packs
## (Kenney Nature Kit, Quaternius nature packs). Each one is a single mesh
## with its colours baked into the vertex colours, so the props share the
## same painted material and wind as the rest of the world. See
## docs/art-direction.md and CREDITS.md.

const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const DIR: String = "res://assets/Kit/"

## kind -> file under assets/Kit.
const KINDS: Dictionary = {
	"kit_log": "nature/k_log.glb",
	"kit_stump": "nature/k_stump_round.glb",
	"kit_rock_flat": "nature/k_rock_smallFlatA.glb",
}

## Tall kinds seen from far away (use the tree view range).
const FAR_KINDS: Array[String] = [
	"kit_tree_a", "kit_tree_b", "kit_tree_c", "kit_round_tree_a", "kit_round_tree_b",
	"kit_krishnachura", "kit_radhachura", "kit_palm_tall", "kit_palm_bend",
	"kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d",
]
const NO_SHADOW_KINDS: Array[String] = [
	"kit_grass", "kit_flower_a", "kit_flower_b", "kit_flower_c", "kit_flower_red",
	"kit_flower_yellow", "kit_flower_purple", "kit_lily_large", "kit_lily_small", "kit_shapla",
	"kit_rock_flat", "kit_rock_small", "kit_log", "kit_bush_leafy", "kit_cloud_a", "kit_cloud_b", "kit_cloud_c", "kit_cloud_d",
]

static var _meshes: Dictionary = {}


static func has_kind(kind: String) -> bool:
	return KINDS.has(kind) or (kind.begins_with("kit_") and NatureMeshes.has_alias(kind))


## The baked mesh, its vertex colours turned back to sRGB like the code-made
## props (Godot imports glTF colours as linear). Null if the file is missing.
static func get_mesh(kind: String) -> ArrayMesh:
	if NatureMeshes.has_alias(kind):
		return NatureMeshes.get_alias(kind)
	if _meshes.has(kind):
		return _meshes[kind]
	var mesh: ArrayMesh = null
	var path: String = DIR + str(KINDS.get(kind, ""))
	if KINDS.has(kind) and ResourceLoader.exists(path):
		var scene := load(path) as PackedScene
		if scene != null:
			var root: Node = scene.instantiate()
			var source: MeshInstance3D = _find_mesh(root)
			if source != null and source.mesh != null:
				mesh = _to_srgb_mesh(source.mesh, source.transform)
			root.free()
	_meshes[kind] = mesh
	return mesh


static func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found: MeshInstance3D = _find_mesh(child)
		if found != null:
			return found
	return null


static func _to_srgb_mesh(source: Mesh, xform: Transform3D) -> ArrayMesh:
	var out := ArrayMesh.new()
	for s in source.get_surface_count():
		var arrays: Array = source.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
		for i in verts.size():
			verts[i] = xform * verts[i]
		if not normals.is_empty():
			for i in normals.size():
				normals[i] = (xform.basis * normals[i]).normalized()
			arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_VERTEX] = verts
		var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR] if arrays[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		if colors.is_empty():
			colors.resize(verts.size())
			colors.fill(Color.WHITE)
		for i in colors.size():
			var c: Color = colors[i].linear_to_srgb()
			c.a = 1.0
			colors[i] = c
		arrays[Mesh.ARRAY_COLOR] = colors
		arrays[Mesh.ARRAY_TANGENT] = null
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		out.surface_set_material(out.get_surface_count() - 1, plain_material())
	return out


## Used when the painted shader is off (Low graphics): vertex colours only.
static func plain_material() -> StandardMaterial3D:
	var key: String = "_plain"
	if _meshes.has(key):
		return _meshes[key]
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.9
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_meshes[key] = material
	return material
