extends RefCounted
## StagePresets - ready-made little places for Stage3D, shared by the
## learning activities so each new game starts from a finished world:
##   yard     a village courtyard: hut, mango tree, haystack, flowers
##   night    the same field at night under the stars (fireflies)
##   lane     a village lane (the camera looks along a row of huts)
##   sky      high in the sky over green hills and a river
##   orchard  a fruit garden with a wooden fence
##   station  a little railway halt in the fields
##   market   a village market with stalls and bunting
##   maze     a hedge garden seen from above (Doel's way home)

const Props3D = preload("res://scripts/learning/stage/props3d.gd")


static func build(stage: Control, kind: String) -> void:
	match kind:
		"yard":
			_yard(stage)
		"night":
			_night(stage)
		"lane":
			_lane(stage)
		"sky":
			_sky(stage)
		"orchard":
			_orchard(stage)
		"station":
			_station(stage)
		"market":
			_market(stage)
		"maze":
			_maze(stage)
		_:
			_yard(stage)


static func _scatter(stage: Control, seed_value: int, count: int, area: Rect2, kinds: Array, scale_range: Vector2 = Vector2(0.4, 0.7)) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for k in count:
		var p := Vector3(rng.randf_range(area.position.x, area.end.x), 0, rng.randf_range(area.position.y, area.end.y))
		stage.call("add_kit", str(kinds[k % kinds.size()]), p, rng.randf_range(scale_range.x, scale_range.y), rng.randf() * TAU)


static func _backdrop_trees(stage: Control, z: float = -14.0) -> void:
	var trees := ["kit_round_tree_a", "kit_tree_b", "kit_tree_small", "kit_round_tree_b", "kit_tree_c", "kit_palm_bend"]
	for k in 9:
		stage.call("add_kit", trees[k % trees.size()], Vector3(-20.0 + 5.0 * float(k), 0, z - 2.0 * float(k % 2)), 1.0 + 0.15 * float(k % 3), float(k))


static func _yard(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 6.0, 15.0), Vector3(0.0, 1.6, -3.0), 44.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("86C35C"))
	var yard := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 0.5
	disc.bottom_radius = 0.5
	disc.height = 0.02
	disc.radial_segments = 28
	yard.mesh = disc
	yard.scale = Vector3(16.0, 1.0, 8.0)
	yard.position = Vector3(0, 0.005, 0.5)
	yard.material_override = stage.call("plain", Color("DCC492"))
	stage.world.add_child(yard)
	stage.call("add_village", "house_mud", Vector3(-10.0, 0, -9.0), 1.0, 0.5)
	stage.call("add_village", "mango", Vector3(10.5, 0, -8.0), 1.0)
	stage.call("add_village", "haystack", Vector3(-13.0, 0, -3.0), 1.0)
	stage.call("add_village", "banana", Vector3(13.5, 0, -1.5), 0.9)
	_backdrop_trees(stage, -18.0)
	for k in 6:
		stage.call("add_bush", Vector3(-12.0 + 4.8 * float(k), 0, -11.5), 1.1)
	_scatter(stage, 3, 30, Rect2(-14, 4, 28, 4), ["kit_grass", "kit_flower_yellow", "kit_grass", "kit_flower_red"])
	stage.call("add_clouds", 4, 12.0, -30.0)


static func _night(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.0, 11.0), Vector3(0.0, 1.6, -3.0), 48.0)
	stage.call("set_mood", "night")
	stage.call("add_ground", Color("2F5A3A"))
	stage.call("add_water", Vector3(6.0, 0.02, -3.0), Vector2(8.0, 3.2), true, Color("1A3350"), Color("2C4E70"))
	stage.call("add_village", "house_mud", Vector3(-7.5, 0, -7.0), 1.0, 0.6)
	var window := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.6, 0.45)
	window.mesh = quad
	window.position = Vector3(-7.1, 1.2, -5.5)
	window.rotation.y = 0.6
	window.material_override = stage.call("plain", Color("FFD27A"), 3.0)
	stage.world.add_child(window)
	_backdrop_trees(stage, -13.0)
	for k in 7:
		stage.call("add_bush", Vector3(-13.0 + 4.4 * float(k), 0, -8.0), 1.2, Color("24502E"))
	_scatter(stage, 8, 26, Rect2(-14, 2, 28, 6), ["kit_grass", "kit_grass", "kit_flower_purple"])
	# The moon and a sprinkle of stars.
	var moon := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.4
	sphere.height = 2.8
	moon.mesh = sphere
	moon.position = Vector3(12.0, 13.0, -30.0)
	moon.material_override = stage.call("plain", Color("FFF4C8"), 2.0)
	stage.world.add_child(moon)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for k in 40:
		var star := MeshInstance3D.new()
		var dot := SphereMesh.new()
		dot.radius = 0.08
		dot.height = 0.16
		dot.radial_segments = 4
		dot.rings = 2
		star.mesh = dot
		star.position = Vector3(rng.randf_range(-40, 40), rng.randf_range(10, 24), -40.0)
		star.material_override = stage.call("plain", Color(1, 1, 0.9), 2.0)
		stage.world.add_child(star)


static func _lane(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 3.2, 9.5), Vector3(0.0, 1.6, -2.0), 46.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("86C35C"))
	var lane := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(40, 4.0)
	lane.mesh = plane
	lane.position = Vector3(0, 0.01, 1.6)
	lane.material_override = stage.call("plain", Color("D2B886"))
	stage.world.add_child(lane)
	_backdrop_trees(stage, -22.0)
	for k in 8:
		stage.call("add_bush", Vector3(-16.0 + 4.6 * float(k), 0, -4.6), 1.0)
	_scatter(stage, 4, 24, Rect2(-14, 4, 28, 3), ["kit_grass", "kit_flower_yellow", "kit_flower_red"])
	stage.call("add_clouds", 3, 11.0, -30.0)


static func _sky(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 9.0, 12.0), Vector3(0.0, 7.0, -4.0), 52.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("7DBE55"), Vector2(260, 260), -6.0)
	stage.call("add_water", Vector3(0, -5.95, -30.0), Vector2(120, 10), false, Color("3C8FC2"), Color("6CBFD0"))
	for k in 10:
		stage.call("add_kit", ["kit_round_tree_a", "kit_tree_b", "kit_palm_tall"][k % 3], Vector3(-45.0 + 10.0 * float(k), -6.0, -42.0 + 6.0 * float(k % 2)), 2.0)
	for k in 6:
		var puff := stage.call("add_mesh", Props3D.puff(), Vector3(-24.0 + 9.0 * float(k), 3.0 + 2.0 * float(k % 3), -22.0 - 4.0 * float(k % 2)), 2.0 + 0.6 * float(k % 2)) as Node3D
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _orchard(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.6, 11.5), Vector3(0.0, 2.2, -2.0), 46.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("7DBE55"))
	for k in 5:
		stage.call("add_village", "mango" if k % 2 == 0 else "jackfruit", Vector3(-14.0 + 7.0 * float(k), 0, -14.0 - 1.5 * float(k % 2)), 1.0, float(k))
	var fence := Node3D.new()
	stage.world.add_child(fence)
	for k in 30:
		stage.call("add_model", "res://assets/premium/environment/kenney_maps/k_fence_simple.glb", Vector3(-15.0 + 1.0 * float(k), 0, -12.5), 1.0, 0.0, fence)
	_backdrop_trees(stage, -16.0)
	_scatter(stage, 6, 30, Rect2(-14, 3, 28, 5), ["kit_grass", "kit_flower_yellow", "kit_flower_red", "kit_flower_purple"])


static func _station(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.2, 11.0), Vector3(0.0, 1.2, -1.0), 46.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("86C35C"))
	var bed := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(60, 2.2)
	bed.mesh = plane
	bed.position = Vector3(0, 0.01, 0.0)
	bed.material_override = stage.call("plain", Color("8E8378"))
	stage.world.add_child(bed)
	for z: float in [-0.55, 0.55]:
		var rail := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(60, 0.08, 0.08)
		rail.mesh = box
		rail.position = Vector3(0, 0.08, z)
		rail.material_override = stage.call("plain", Color("6E6E78"))
		stage.world.add_child(rail)
	for k in 40:
		var sleeper := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.22, 0.05, 1.6)
		sleeper.mesh = box
		sleeper.position = Vector3(-30.0 + 1.5 * float(k), 0.03, 0)
		sleeper.material_override = stage.call("plain", Color("6E4A2A"))
		stage.world.add_child(sleeper)
	# The platform and a little station hut.
	var platform := MeshInstance3D.new()
	var slab := BoxMesh.new()
	slab.size = Vector3(16, 0.4, 2.4)
	platform.mesh = slab
	platform.position = Vector3(0, 0.2, -2.4)
	platform.material_override = stage.call("plain", Color("C9B79A"))
	stage.world.add_child(platform)
	stage.call("add_village", "house_tin", Vector3(-4.0, 0.4, -4.6), 0.8, 0.0)
	stage.call("add_village", "krishnachura", Vector3(5.0, 0, -5.5), 1.0)
	_backdrop_trees(stage, -14.0)
	_scatter(stage, 5, 26, Rect2(-14, 2.5, 28, 5), ["kit_grass", "kit_flower_yellow", "kit_grass"])
	stage.call("add_clouds", 4, 12.0, -32.0)


static func _market(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.4, 10.5), Vector3(0.0, 1.6, -2.0), 46.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("C9A974"))
	for k in 3:
		stage.call("add_place", ["stall", "stall_b", "stall_c"][k], Vector3(-9.0 + 9.0 * float(k), 0, -8.0), 0.8, 0.0)
	for k in 5:
		stage.call("add_place", "flags", Vector3(-10.0 + 5.0 * float(k), 0, -5.5), 0.7)
	_backdrop_trees(stage, -15.0)
	stage.call("add_clouds", 3, 12.0, -32.0)


static func _maze(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 15.0, 7.0), Vector3(0.0, 0.0, -1.0), 50.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("86C35C"))
	_backdrop_trees(stage, -12.0)
