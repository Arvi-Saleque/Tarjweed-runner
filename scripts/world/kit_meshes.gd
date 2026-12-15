extends RefCounted
## Models from the art kit (assets/Kit), ready for the scenery MultiMeshes.
##
## The .glb files are made by tools/blender/bake_kit.py from free CC0 packs
## (Kenney Nature Kit, Quaternius nature packs). Each one is a single mesh
## with its colours baked into the vertex colours, so the props share the
## same painted material and wind as the rest of the world. See
## docs/art-direction.md and CREDITS.md.

const DIR: String = "res://assets/Kit/"

## kind -> file under assets/Kit.
const KINDS: Dictionary = {
	"kit_tree_a": "nature/puffy_tree_a.glb",
	"kit_tree_b": "nature/puffy_tree_b.glb",
	"kit_tree_c": "nature/puffy_tree_c.glb",
	"kit_tree_small": "nature/puffy_tree_small.glb",
	"kit_round_tree_a": "nature/round_tree_a.glb",
	"kit_round_tree_b": "nature/round_tree_b.glb",
	"kit_krishnachura": "nature/krishnachura.glb",
	"kit_radhachura": "nature/radhachura.glb",
	"kit_bush_a": "nature/puffy_bush_a.glb",
	"kit_bush_b": "nature/puffy_bush_b.glb",
	"kit_bush_c": "nature/puffy_bush_c.glb",
	"kit_bush_leafy": "nature/k_plant_bushDetailed.glb",
	"kit_flower_a": "nature/flower_a.glb",
	"kit_flower_b": "nature/flower_b.glb",
	"kit_flower_c": "nature/flower_c.glb",
	"kit_shapla": "nature/flower_c.glb",
	"kit_flower_red": "nature/k_flower_redA.glb",
	"kit_flower_yellow": "nature/k_flower_yellowA.glb",
	"kit_flower_purple": "nature/k_flower_purpleA.glb",
	"kit_grass": "nature/k_grass_large.glb",
	"kit_palm_tall": "nature/k_tree_palmDetailedTall.glb",
	"kit_palm_bend": "nature/k_tree_palmBend.glb",
	"kit_palm_short": "nature/k_tree_palmDetailedShort.glb",
	"kit_lily_large": "nature/k_lily_large.glb",
	"kit_lily_small": "nature/k_lily_small.glb",
	"kit_bamboo": "nature/k_crops_bambooStageB.glb",
	"kit_log": "nature/k_log.glb",
	"kit_stump": "nature/k_stump_round.glb",
	"kit_rock_large_a": "nature/k_rock_largeA.glb",
	"kit_rock_large_c": "nature/k_rock_largeC.glb",
	"kit_rock_small": "nature/k_rock_smallB.glb",
	"kit_rock_flat": "nature/k_rock_smallFlatA.glb",
	"kit_rock_1": "nature/rock_1.glb",
	"kit_rock_3": "nature/rock_3.glb",
	"kit_rock_5": "nature/rock_5.glb",
	"kit_rock_7": "nature/rock_7.glb",
	"kit_cloud_a": "sky/cloud.glb",
	"kit_cloud_b": "sky/cloud2.glb",
	"kit_cloud_c": "sky/cloud5.glb",
	"kit_cloud_d": "sky/cloud9.glb",
}

## Kinds that sway in the wind: [sway_scale, sway_max, flutter, flutter_height].
const WIND: Dictionary = {
	"kit_tree_a": [0.0030, 0.22, 0.035, 3.5],
	"kit_tree_b": [0.0030, 0.22, 0.035, 4.0],
	"kit_tree_c": [0.0035, 0.22, 0.035, 3.0],
	"kit_tree_small": [0.0070, 0.20, 0.04, 1.8],
	"kit_round_tree_a": [0.0030, 0.22, 0.035, 3.2],
	"kit_round_tree_b": [0.0030, 0.22, 0.035, 3.5],
	"kit_krishnachura": [0.0030, 0.22, 0.04, 3.5],
	"kit_radhachura": [0.0035, 0.22, 0.04, 3.0],
	"kit_palm_tall": [0.0045, 0.40, 0.05, 4.5],
	"kit_palm_bend": [0.0045, 0.40, 0.05, 3.5],
	"kit_palm_short": [0.0060, 0.35, 0.05, 2.5],
	"kit_bamboo": [0.0080, 0.50, 0.05, 2.0],
	"kit_grass": [0.12, 0.10, 0.02, 0.3],
	"kit_flower_a": [0.20, 0.08, 0.02, 0.4],
	"kit_flower_b": [0.20, 0.08, 0.02, 0.4],
	"kit_flower_c": [0.20, 0.08, 0.02, 0.4],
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
	return KINDS.has(kind)


## The baked mesh, its vertex colours turned back to sRGB like the code-made
## props (Godot imports glTF colours as linear). Null if the file is missing.
static func get_mesh(kind: String) -> ArrayMesh:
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
