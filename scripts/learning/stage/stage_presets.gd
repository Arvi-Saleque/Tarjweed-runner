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
##   cave     a mysterious hill cave with lanterns and glowing crystals
##   valley   a green hill valley after rain, a river in the middle
##   maktab   a bright little maktab classroom (mats, low desks, a board)
##   fair     a colourful village fair (mela) with stalls and a wheel
##   riverbank  two green banks over a slow canal, a bamboo plank bridge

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
		"cave":
			_cave(stage)
		"valley":
			_valley(stage)
		"maktab":
			_maktab(stage)
		"fair":
			_fair(stage)
		"riverbank":
			_riverbank(stage)
		_:
			_yard(stage)
	stage.call("join_still")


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


static func _box(stage: Control, size: Vector3, pos: Vector3, color: Color, emission: float = 0.0, rot_y: float = 0.0) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	node.mesh = box
	node.position = pos
	node.rotation.y = rot_y
	node.material_override = stage.call("plain", color, emission)
	stage.world.add_child(node)
	return node


static func _lamp(stage: Control, pos: Vector3, color: Color = Color("FFB25A"), energy: float = 2.2, reach: float = 7.0) -> void:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	stage.world.add_child(light)


static func _cave(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 5.4, 11.0), Vector3(0.0, 1.0, -1.5), 46.0)
	stage.call("set_mood", "evening")
	stage.call("add_ground", Color("8A6F52"))
	# The cave: a dark back wall, rock walls on both sides and at the back.
	_box(stage, Vector3(40, 16, 1), Vector3(0, 7.0, -10.5), Color("2E2620"))
	var rocks := ["kit_rock_large_a", "kit_rock_large_c", "kit_rock_7", "kit_rock_5"]
	for k in 7:
		for side: float in [-1.0, 1.0]:
			var p := Vector3(side * (9.5 + 0.6 * float(k % 2)), 0, -9.0 + 2.0 * float(k))
			stage.call("add_kit", rocks[k % rocks.size()], p, 1.5 + 0.2 * float(k % 3), float(k) * side)
			stage.call("add_kit", rocks[(k + 2) % rocks.size()], p + Vector3(side * 0.8, 2.4, 0), 1.3, float(k) * 1.3)
	for k in 9:
		stage.call("add_kit", rocks[k % rocks.size()], Vector3(-8.0 + 2.0 * float(k), 0, -8.8 - 0.4 * float(k % 2)), 1.4 + 0.2 * float(k % 2), float(k))
		stage.call("add_kit", rocks[(k + 1) % rocks.size()], Vector3(-7.0 + 2.0 * float(k), 2.6, -9.6), 1.2, float(k) * 2.0)
	# Stalactites hang from the roof.
	for k in 9:
		var cone := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.35
		mesh.bottom_radius = 0.0
		mesh.height = 1.6 + 0.5 * float(k % 3)
		mesh.radial_segments = 6
		cone.mesh = mesh
		cone.position = Vector3(-8.0 + 2.0 * float(k), 7.2 - 0.3 * float(k % 2), -5.6)
		cone.material_override = stage.call("plain", Color("5B4A3C"))
		stage.world.add_child(cone)
	# Glowing crystals and lanterns: warm light, a little blue magic.
	var crystal_colors := [Color("6FD3FF"), Color("B98CFF"), Color("7FFFD4")]
	for k in 8:
		var gem := MeshInstance3D.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(0.5, 1.2 + 0.4 * float(k % 2), 0.5)
		gem.mesh = prism
		var side := -1.0 if k % 2 == 0 else 1.0
		gem.position = Vector3(side * (7.0 + 0.8 * float(k % 3)), 0.6, -4.0 + 1.2 * float(k / 2))
		gem.rotation.z = side * 0.25
		gem.material_override = stage.call("plain", crystal_colors[k % 3], 1.8)
		stage.world.add_child(gem)
	for p: Vector3 in [Vector3(-6.5, 2.6, -3.0), Vector3(6.5, 2.6, -3.0), Vector3(0.0, 4.2, -6.0)]:
		_box(stage, Vector3(0.12, 1.4, 0.12), p - Vector3(0, 1.0, 0), Color("6E4A2A"))
		_box(stage, Vector3(0.36, 0.4, 0.36), p, Color("FFC46B"), 3.0)
		_lamp(stage, p + Vector3(0, 0.3, 0.6), Color("FFB25A"), 2.4, 8.0)
	_lamp(stage, Vector3(0, 3.0, 3.0), Color("FFE3B0"), 1.2, 14.0)
	# Pebbles on the floor, small and to the sides (never in front of the mounds).
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for k in 14:
		var x := rng.randf_range(4.0, 8.0) * (-1.0 if k % 2 == 0 else 1.0)
		stage.call("add_kit", "kit_rock_small", Vector3(x, 0, rng.randf_range(-6.0, 4.0)), rng.randf_range(0.2, 0.35), rng.randf() * TAU)


static func _valley(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.0, 12.0), Vector3(0.0, 3.4, -4.0), 52.0)
	stage.call("set_mood", "rain")
	stage.call("add_ground", Color("6FB04C"))
	# Rolling green hills on both sides and far away.
	for k in 9:
		var hill := MeshInstance3D.new()
		var dome := SphereMesh.new()
		dome.radius = 6.0 + 2.0 * float(k % 3)
		dome.height = dome.radius * 1.2
		dome.is_hemisphere = true
		hill.mesh = dome
		var side := -1.0 if k % 2 == 0 else 1.0
		hill.position = Vector3(side * (12.0 + 4.0 * float(k / 2)), -0.5, -14.0 - 5.0 * float(k / 2))
		hill.material_override = stage.call("plain", Color("4E9A3A").lightened(0.07 * float(k % 3)))
		stage.world.add_child(hill)
	stage.call("add_water", Vector3(0, 0.02, -12.0), Vector2(5.0, 40.0), false, Color("3C8FC2"), Color("7FC9DD"))
	for k in 12:
		var side := -1.0 if k % 2 == 0 else 1.0
		stage.call("add_kit", ["kit_round_tree_a", "kit_tree_b", "kit_palm_tall", "kit_tree_small"][k % 4],
			Vector3(side * (5.0 + 1.2 * float(k % 3)), 0, -6.0 - 3.0 * float(k / 2)), 1.0, float(k))
	stage.call("add_village", "house_tin", Vector3(-8.0, 0, -9.0), 0.7, 0.4)
	stage.call("add_village", "haystack", Vector3(8.5, 0, -8.0), 0.8)
	_scatter(stage, 14, 34, Rect2(-14, 2, 28, 6), ["kit_grass", "kit_flower_yellow", "kit_flower_purple", "kit_grass", "kit_flower_red"])


static func _maktab(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 4.6, 9.0), Vector3(0.0, 2.2, -3.0), 50.0)
	stage.call("set_mood", "morning")
	# Floor, walls with windows, a green board, mats and low desks (rehal).
	_box(stage, Vector3(24, 0.2, 16), Vector3(0, -0.1, -1.0), Color("C9A574"))
	_box(stage, Vector3(24, 9, 0.4), Vector3(0, 4.5, -7.0), Color("F4E6C8"))
	_box(stage, Vector3(0.4, 9, 16), Vector3(-10.5, 4.5, -1.0), Color("EAD7B0"))
	_box(stage, Vector3(0.4, 9, 16), Vector3(10.5, 4.5, -1.0), Color("EAD7B0"))
	_box(stage, Vector3(24, 0.5, 0.5), Vector3(0, 0.25, -6.75), Color("8A5E36"))
	for x: float in [-7.0, 7.0]:
		_box(stage, Vector3(3.0, 3.0, 0.1), Vector3(x, 4.6, -6.75), Color("BFE6FF"), 0.6)
		_box(stage, Vector3(3.3, 0.2, 0.2), Vector3(x, 3.0, -6.7), Color("8A5E36"))
		_box(stage, Vector3(0.16, 3.0, 0.16), Vector3(x, 4.6, -6.68), Color("8A5E36"))
	_box(stage, Vector3(7.0, 3.4, 0.15), Vector3(0, 4.6, -6.7), Color("2F5D46"))
	_box(stage, Vector3(7.4, 0.25, 0.3), Vector3(0, 2.8, -6.6), Color("8A5E36"))
	var colors := [Color("2F8FD9"), Color("E2373E"), Color("3FB36B")]
	for k in 6:
		var x := -7.5 + 3.0 * float(k)
		_box(stage, Vector3(2.4, 0.04, 1.6), Vector3(x, 0.03, 1.8 + 1.0 * float(k % 2)), colors[k % 3])
		_box(stage, Vector3(1.0, 0.5, 0.6), Vector3(x, 0.3, 1.2 + 1.0 * float(k % 2)), Color("8A5E36"))
	# Bookshelf and a water pot, sunlight from the windows.
	_box(stage, Vector3(2.0, 3.2, 0.8), Vector3(-8.6, 1.6, -5.6), Color("8A5E36"))
	for k in 3:
		_box(stage, Vector3(1.6, 0.5, 0.5), Vector3(-8.6, 0.8 + 1.0 * float(k), -5.3), [Color("C0392B"), Color("2F8FD9"), Color("3FB36B")][k])
	stage.call("add_mesh", Props3D.jar(), Vector3(8.6, 0, -5.0), 1.4)
	_lamp(stage, Vector3(-7.0, 5.0, -4.0), Color("FFF1D0"), 1.6, 12.0)
	_lamp(stage, Vector3(7.0, 5.0, -4.0), Color("FFF1D0"), 1.6, 12.0)


static func _fair(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 5.0, 12.0), Vector3(0.0, 3.2, -4.0), 52.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("C9A974"))
	for k in 4:
		stage.call("add_place", ["stall", "stall_b", "stall_c", "stall_lights"][k], Vector3(-12.0 + 8.0 * float(k), 0, -9.0 - 1.0 * float(k % 2)), 0.8, 0.0)
	stage.call("add_place", "wheel_stand", Vector3(10.0, 0, -13.0), 0.9)
	var wheel := stage.call("add_place", "wheel", Vector3(10.0, 4.6, -13.0), 0.9) as Node3D
	if wheel:
		stage.call("spin", wheel, Vector3.FORWARD, 0.25)
	for k in 6:
		stage.call("add_place", "flags", Vector3(-12.0 + 5.0 * float(k), 0, -6.0), 0.7)
	for k in 3:
		stage.call("add_place", "balloons", Vector3(-9.0 + 7.0 * float(k), 0, -4.0), 0.8)
	_backdrop_trees(stage, -18.0)
	stage.call("add_clouds", 4, 12.0, -32.0)


static func _riverbank(stage: Control) -> void:
	stage.call("look", Vector3(0.0, 5.2, 13.0), Vector3(0.0, 1.4, -3.0), 46.0)
	stage.call("set_mood", "day")
	stage.call("add_ground", Color("7FBF56"))
	# A slow canal across the middle, two banks, a bamboo plank bridge.
	stage.call("add_water", Vector3(0, 0.03, -2.2), Vector2(70.0, 5.0), false, Color("3C8FC2"), Color("7FC9DD"))
	for k in 9:
		_box(stage, Vector3(0.24, 0.16, 5.6), Vector3(-1.2 + 0.3 * float(k), 0.32, -2.2), Color("C9A26A").darkened(0.06 * float(k % 3)))
	for x: float in [-1.45, 1.45]:
		for z: float in [-4.6, 0.2]:
			_box(stage, Vector3(0.14, 1.4, 0.14), Vector3(x, 0.5, z), Color("8B6A3E"))
		_box(stage, Vector3(0.08, 0.08, 5.2), Vector3(x, 1.1, -2.2), Color("A47C48"))
	stage.call("add_village", "house_mud", Vector3(-9.0, 0, -9.5), 0.9, 0.4)
	stage.call("add_village", "house_tin", Vector3(8.5, 0, -9.0), 0.8, -0.3)
	stage.call("add_village", "banana", Vector3(-12.0, 0, -6.0), 0.9)
	stage.call("add_village", "mango", Vector3(12.0, 0, -6.5), 0.9)
	_backdrop_trees(stage, -16.0)
	_scatter(stage, 21, 30, Rect2(-14, 1.5, 28, 6), ["kit_grass", "kit_flower_yellow", "kit_grass", "kit_flower_purple"])
	stage.call("add_clouds", 4, 12.0, -30.0)
