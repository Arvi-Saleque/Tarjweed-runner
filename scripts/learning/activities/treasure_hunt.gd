extends "res://scripts/learning/activities/stage_activity.gd"
## গুপ্তধন খোঁজা (treasure hunt) - a tea-garden hill at golden hour, in 3D.
## An old treasure map hangs at the top: a dotted path with one X for each
## clue. Each clue is a sound (Doel reads the map: "শোনো, গুপ্তধন কোথায়?").
## Wooden chests wait among the tea bushes, each with a letter bubble. The
## right chest's lid swings open, light pours out and a gem flies to the
## map, where the next X lights up. A wrong chest only rattles and stays
## shut (nothing is lost); the clue plays again.

const MapArt = preload("res://scripts/learning/activities/activity_art.gd")
const GEM_COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50")]
const SPOTS_3: Array = [[-4.2, -0.6], [0.2, 0.8], [4.4, -0.4]]
const SPOTS_4: Array = [[-5.0, -0.2], [-1.7, 1.0], [1.7, -0.8], [5.0, 0.6]]
const SPOTS_5: Array = [[-5.4, 0.2], [-2.8, -1.4], [0.0, 1.0], [2.8, -1.2], [5.4, 0.4]]

var _found: Array[Color] = []
var _map: MapPanel
var _beams: Array[MeshInstance3D] = []


class MapPanel extends Control:
	var owner_game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		if owner_game:
			owner_game.call("_draw_map", self, t)


func _ready() -> void:
	if game_title.is_empty():
		game_title = "গুপ্তধন খোঁজা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	stage.call("look", Vector3(0.0, 6.0, 11.0), Vector3(0.0, 0.8, -1.0), 44.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("6DAA45"))
	# Tea terraces and hills behind, shade trees, a stone path.
	for k in 3:
		stage.call("add_place", "tea_terrace_a" if k % 2 == 0 else "tea_terrace_b", Vector3(-30.0 + 22.0 * float(k), 0, -16.0), 1.0, PI * 0.5)
	stage.call("add_place", "tea_hill", Vector3(-14.0, 0, -36.0), 1.0)
	stage.call("add_place", "tea_hill", Vector3(12.0, 0, -38.0), 1.0, 1.2)
	for p: Array in [[-10.0, -4.0], [9.5, -4.5], [-2.0, -11.0], [5.0, -12.0]]:
		stage.call("add_place", "shade_tree", Vector3(float(p[0]), 0, float(p[1])), 1.0, float(p[0]))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	# Rows of tea bushes in the near field (gaps where the chests stand).
	for row in 4:
		for k in 16:
			var x := -14.0 + 1.9 * float(k) + 0.9 * float(row % 2)
			var z := -3.4 + 1.6 * float(row)
			var near_spot := false
			for spot: Array in SPOTS_5 + SPOTS_4 + SPOTS_3:
				if Vector2(x, z).distance_to(Vector2(float(spot[0]), float(spot[1]))) < 1.3:
					near_spot = true
			if near_spot:
				continue
			stage.call("add_bush", Vector3(x, 0, z), rng.randf_range(0.9, 1.2), Color("2F7D3B").lightened(0.06 * float(row)))
	var path := MeshInstance3D.new()
	var strip := PlaneMesh.new()
	strip.size = Vector2(1.4, 14.0)
	path.mesh = strip
	path.position = Vector3(-0.9, 0.01, 2.0)
	path.rotation.y = 0.12
	path.material_override = stage.call("plain", Color("C9A272"))
	stage.world.add_child(path)
	for k in 18:
		stage.call("add_kit", ["kit_flower_yellow", "kit_flower_red", "kit_grass", "kit_flower_purple"][k % 4],
			Vector3(rng.randf_range(-12.0, 12.0), 0, rng.randf_range(3.0, 6.5)), rng.randf_range(0.35, 0.6), rng.randf() * TAU)
	stage.call("add_clouds", 3, 10.0, -35.0)


func _build_scene() -> void:
	super._build_scene()
	_map = MapPanel.new()
	_map.owner_game = self
	_map.position = Vector2(470, 112)
	_map.size = Vector2(660, 120)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_map)


func _spot(index: int, count: int) -> Vector2:
	var spots: Array = SPOTS_3 if count <= 3 else (SPOTS_4 if count == 4 else SPOTS_5)
	var spot: Array = spots[index % spots.size()]
	return Vector2(float(spot[0]), float(spot[1]))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var spot := _spot(index, count)
	var chest := Props3D.make_chest()
	chest.position = Vector3(spot.x, 0, spot.y)
	chest.rotation.y = randf_range(-0.25, 0.25)
	stage.world.add_child(chest)
	for node: Node in chest.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = Stage3DScript.KitMeshes.plain_material()
	# A bush on each side, so the chest peeks out of the tea.
	for side: float in [-1.0, 1.0]:
		stage.call("add_bush", Vector3(side * 0.95, 0, -0.25), 0.8, Color("2F7D3B"), chest)
	chest.scale = Vector3.ONE * 0.01
	create_tween().tween_property(chest, "scale", Vector3.ONE * 1.25, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * float(index))
	return chest


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 2.0, 0)


func _start_round(question: Dictionary) -> void:
	for beam in _beams:
		if is_instance_valid(beam):
			beam.queue_free()
	_beams.clear()
	super._start_round(question)


func _on_right(index: int) -> void:
	var chest := _things[index]
	var color: Color = GEM_COLORS[(_round + index) % GEM_COLORS.size()]
	var lid := chest.get_node_or_null("Lid") as Node3D
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	var tween := create_tween()
	if lid:
		tween.tween_property(lid, "rotation:x", -1.95, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_open_light.bind(chest, color))
	tween.tween_interval(1.0)
	tween.tween_callback(_fly_gem.bind(chest, color))
	tween.tween_interval(0.9)
	tween.tween_callback(_round_done)


func _open_light(chest: Node3D, color: Color) -> void:
	if not is_instance_valid(chest):
		return
	var beam := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.9
	cyl.bottom_radius = 0.35
	cyl.height = 2.6
	cyl.radial_segments = 12
	beam.mesh = cyl
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.92, 0.55, 0.35)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = material
	beam.position = chest.position + Vector3(0, 0.75 + 1.3 * chest.scale.y, 0)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(beam)
	_beams.append(beam)
	sparkle(chest.position + Vector3(0, 1.0, 0), Color("FFD54A"), 16)
	var gem := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.5, 0.6, 0.5)
	gem.mesh = prism
	gem.material_override = stage.call("plain", color, 0.8)
	gem.position = chest.position + Vector3(0, 1.0, 0)
	gem.name = "Gem"
	stage.world.add_child(gem)
	chest.set_meta("gem", gem)
	var rise := create_tween()
	rise.tween_property(gem, "position:y", gem.position.y + 1.5, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	stage.call("spin", gem, Vector3.UP, 3.0)
	AudioManager.play_coin_sound()


func _fly_gem(chest: Node3D, color: Color) -> void:
	if not is_instance_valid(chest):
		return
	var gem: Node3D = chest.get_meta("gem", null)
	if gem and is_instance_valid(gem):
		gem.queue_free()
	_found.append(color)


## The treasure map: parchment, a dotted path, an X for each clue; found
## gems sit on their X's.
func _draw_map(ci: Control, t: float) -> void:
	var r := Rect2(Vector2.ZERO, ci.size)
	var paper := Color("F3E2B6")
	ci.draw_rect(r.grow(-6), paper)
	ci.draw_rect(Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, 10)), paper.darkened(0.08))
	for x: float in [0.0, r.size.x - 14.0]:
		ci.draw_rect(Rect2(Vector2(x, 0), Vector2(14, r.size.y)), Color("C9A867"))
		ci.draw_circle(Vector2(x + 7, 4), 9.0, Color("A9844A"))
		ci.draw_circle(Vector2(x + 7, r.size.y - 4), 9.0, Color("A9844A"))
	var count := maxi(1, rounds_total)
	var points: Array[Vector2] = []
	for i in count:
		var fx := 60.0 + (r.size.x - 120.0) * float(i) / float(maxi(1, count - 1))
		points.append(Vector2(fx, r.size.y * 0.55 + 22.0 * sin(float(i) * 1.7)))
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var steps := 9
		for k in steps:
			if k % 2 == 0:
				ci.draw_line(a.lerp(b, float(k) / steps), a.lerp(b, float(k + 1) / steps), Color("8A5E36"), 3.0)
	for i in points.size():
		var c := points[i]
		if i < _found.size():
			ci.draw_circle(c, 22.0, Color(1, 0.95, 0.6, 0.5 + 0.2 * sin(t * 3.0 + float(i))))
			MapArt.gem_shape(ci, c, 17.0, _found[i], t + float(i))
		elif i == _found.size():
			var pulse := 1.0 + 0.15 * sin(t * 4.0)
			ci.draw_line(c + Vector2(-13, -13) * pulse, c + Vector2(13, 13) * pulse, Color("C0392B"), 6.0)
			ci.draw_line(c + Vector2(13, -13) * pulse, c + Vector2(-13, 13) * pulse, Color("C0392B"), 6.0)
		else:
			ci.draw_line(c + Vector2(-9, -9), c + Vector2(9, 9), Color("A9844A"), 4.0)
			ci.draw_line(c + Vector2(9, -9), c + Vector2(-9, 9), Color("A9844A"), 4.0)
	# A little compass.
	var cc := Vector2(r.size.x - 50, 34)
	ci.draw_circle(cc, 18, Color("E8D29A"))
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("C0392B"))
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, 16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("5E3B1A"))


func _restart() -> void:
	_found.clear()
	super._restart()
