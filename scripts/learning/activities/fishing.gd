extends "res://scripts/learning/activities/stage_activity.gd"
## মাছ ধরা (fishing) - a village pond in 3D: lily pads and shapla, trees on
## the bank, the child's hero in a little boat with a rod. Fish swim slow
## loops at the surface, each with a letter bubble floating above it (the
## letter is never painted on the fish). A letter plays; the child pulls the
## red-and-white float from the rod and lets it go over the right fish (the
## cast), or just taps that fish's bubble. The hooked fish jumps out on the
## line; the child carries it over to the basket (drag, or tap the basket).
## A wrong fish only flicks its tail, splashes and dives a little; a cast
## that lands on empty water is a hand slip, not a mistake: the line simply
## comes back. Nothing is lost and the fish never swim away (no hurry).

const FISH_MODELS: Array[String] = [
	"res://assets/Kit/fish/fish1.glb",
	"res://assets/Kit/fish/fish2.glb",
	"res://assets/Kit/fish/fish3.glb",
]
const LANES_X: Array[float] = [-4.6, -1.6, 1.4, 4.4, 0.0]
const LANES_Z: Array[float] = [-1.2, 0.4, -0.9, 0.5, -2.4]
const BASKET_AT := Vector3(-4.3, 0.7, 2.7)

var _caught: int = 0
var _swim: Array[Dictionary] = []
var _hero: Node3D
var _rod_tip: Node3D
var _line_mesh: ImmediateMesh
var _line_target: Vector3 = Vector3.ZERO
var _line_amount: float = 0.0
var _basket_fish: Array[Node3D] = []
var _boat: Node3D
var _hooked: Node3D
var _hook_rest: Vector3 = Vector3.ZERO


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মাছ ধরা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	stage.call("look", Vector3(0.0, 6.6, 12.8), Vector3(0.0, 0.6, -1.6), 44.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("74B552"))
	stage.call("add_water", Vector3(0, 0.02, -0.6), Vector2(16.0, 8.6))
	# Banks: trees, bamboo, bushes, the far hut.
	var far := [["kit_round_tree_a", -9.0, -11.5, 1.0], ["kit_tree_b", -4.0, -13.0, 0.9], ["kit_tree_small", 1.5, -12.5, 1.1],
		["kit_round_tree_b", 7.0, -11.8, 1.0], ["kit_palm_bend", 11.0, -7.5, 0.9], ["kit_bamboo", -11.5, -7.0, 0.8],
		["kit_bamboo", -12.5, -5.0, 0.7], ["kit_tree_small", 11.6, -2.0, 1.0], ["kit_tree_c", -14.0, -9.0, 1.0],
		["kit_palm_tall", 13.5, -11.0, 0.9], ["kit_round_tree_a", 16.0, -4.0, 1.0], ["kit_tree_a", -17.5, -4.0, 0.9]]
	for entry in far:
		stage.call("add_kit", str(entry[0]), Vector3(float(entry[1]), 0, float(entry[2])), float(entry[3]), randf() * TAU)
	stage.call("add_village", "house_mud", Vector3(-6.5, 0, -12.0), 0.8, 0.3)
	stage.call("add_village", "haystack", Vector3(4.2, 0, -12.5), 0.9)
	stage.call("add_village", "mango", Vector3(-2.0, 0, -10.0), 0.9)
	# Near bank: grass, flowers and bushes so the field never looks empty.
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in 34:
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(4.4, 7.0)
		if absf(x) < 3.0 and z < 6.0:
			continue
		stage.call("add_kit", ["kit_grass", "kit_grass", "kit_flower_yellow", "kit_flower_red", "kit_flower_purple"][k % 5], Vector3(x, 0, z), rng.randf_range(0.35, 0.6), rng.randf() * TAU)
	for k in 14:
		var side := -1.0 if k % 2 == 0 else 1.0
		var p := Vector3(side * (9.2 + 0.6 * float(k % 3)), 0, -6.0 + 0.7 * float(k))
		if k % 5 < 2:
			stage.call("add_bush", p, 1.0 + 0.2 * float(k % 2))
		else:
			stage.call("add_kit", ["kit_grass", "kit_flower_red", "kit_flower_yellow"][k % 3], p, 0.6, float(k))
	for k in 9:
		stage.call("add_kit", "kit_grass", Vector3(-8.0 + 2.0 * float(k), 0, -5.4 - 0.4 * float(k % 2)), 0.8)
	# Lily pads and shapla on the water.
	var lilies := [[-6.2, -2.4], [-5.8, 1.4], [6.3, -2.2], [5.6, 2.0], [-2.6, -3.8], [3.2, -4.0], [6.9, 0.0]]
	for i in lilies.size():
		stage.call("add_kit", "kit_lily_large" if i % 2 == 0 else "kit_lily_small", Vector3(float(lilies[i][0]), 0.04, float(lilies[i][1])), 1.0, float(i))
		if i % 3 == 0:
			stage.call("add_kit", "kit_shapla", Vector3(float(lilies[i][0]) + 0.3, 0.05, float(lilies[i][1]) + 0.2), 0.3)
	stage.call("add_clouds", 4, 12.0, -30.0)
	# The boat by the near bank with the hero, a rod and a basket.
	_boat = stage.call("add_village", "boat", Vector3(-5.2, 0.0, 2.9), 0.75, 0.6)
	stage.call("bob", _boat, 0.04, 1.4)
	_hero = stage.call("add_hero", Vector3(-5.4, 0.28, 3.0), 0.9, ["Idle"] as Array[String], 1.0)
	var rod := stage.call("add_mesh", _rod_mesh(), Vector3(-4.9, 0.9, 2.9), 1.0, 0.0) as Node3D
	rod.rotation = Vector3(0.0, 0.0, -0.55)
	_rod_tip = Node3D.new()
	_rod_tip.position = Vector3(0.0, 2.2, 0.0)
	rod.add_child(_rod_tip)
	stage.call("add_mesh", Props3D.basket(), BASKET_AT - Vector3(0, 0.45, 0), 0.75)
	_line_mesh = ImmediateMesh.new()
	var line := MeshInstance3D.new()
	line.mesh = _line_mesh
	var line_material := StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.albedo_color = Color(1, 1, 1, 0.9)
	line.material_override = line_material
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(line)


func _rod_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	Props3D.VM._stick(st, Vector3.ZERO, Vector3(0, 2.2, 0), 0.03, Color("8A5E36"))
	st.generate_normals()
	return st.commit()


func _fish_model(pick: int, parent: Node3D, s: float) -> Node3D:
	var model := stage.call("add_model", FISH_MODELS[pick % FISH_MODELS.size()], Vector3.ZERO, s, 0.0, parent) as Node3D
	if model:
		stage.call("play_anim", model, ["Swim"] as Array[String], 1.2)
		for node: Node in model.find_children("*", "GeometryInstance3D", true, false):
			(node as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return model


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var lane := _lane_for(index, count)
	var holder := Node3D.new()
	stage.world.add_child(holder)
	var pick := index + _round
	_fish_model(pick, holder, 1.45)
	holder.set_meta("pick", pick)
	_swim.append({"x": lane.x, "z": lane.y, "rx": 0.9 + 0.2 * float(index % 2), "rz": 0.3,
		"speed": 0.40 + 0.06 * float(index), "phase": randf() * TAU, "caught": false, "dip": 0.0})
	holder.position = Vector3(lane.x, 0.06, lane.y)
	holder.scale = Vector3.ONE * 0.2
	create_tween().tween_property(holder, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	splash(Vector3(lane.x, 0.06, lane.y), 0.7)
	return holder


func _lane_for(index: int, count: int) -> Vector2:
	if count <= 3:
		var xs := [-3.6, 0.6, 4.6]
		return Vector2(xs[index], [-0.8, 0.6, -1.2][index])
	return Vector2(LANES_X[index % LANES_X.size()], LANES_Z[index % LANES_Z.size()])


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.55, 0)


func _start_round(question: Dictionary) -> void:
	_swim.clear()
	_hooked = null
	super._start_round(question)
	_arm_cast.call_deferred()


## The cast: pull the float from the rod and let it go over a fish.
func _arm_cast() -> void:
	if _round_locked or not is_inside_tree() or gesture == null:
		return
	gesture.call("start_aim", _float_screen, bubble_rects, _on_cast_release, _on_cast_move, "bobber")


func _float_screen() -> Vector2:
	if _rod_tip == null or not is_instance_valid(_rod_tip) or not _rod_tip.is_inside_tree():
		return Vector2(330, 560)
	return screen_at(_rod_tip.global_position + Vector3(0.25, -1.2, -0.4))


func _on_cast_move(pos: Vector2) -> void:
	_line_target = stage.call("ground_point", pos, 0.06)
	_line_amount = 1.0


func _on_cast_release(index: int) -> void:
	if index < 0:
		# Empty water: a plop, the line comes back, try again.
		splash(_line_target, 0.6)
		get_tree().create_timer(0.6).timeout.connect(_arm_cast)
		return
	_line_target = _things[index].global_position + Vector3(0, 0.2, 0) if index < _things.size() and is_instance_valid(_things[index]) else _line_target
	_line_amount = 1.0
	_on_item_pressed(index)


func _process(delta: float) -> void:
	_swim_fish(delta)
	super._process(delta)
	if _hooked and is_instance_valid(_hooked):
		_line_target = _hooked.global_position + Vector3(0, 0.25, 0)
		_line_amount = 1.0
	elif not (gesture and bool(gesture.get("_holding"))):
		_line_amount = move_toward(_line_amount, 0.0, delta * 0.6)
	_draw_line()


func _swim_fish(delta: float) -> void:
	for i in _things.size():
		if i >= _swim.size() or not is_instance_valid(_things[i]):
			continue
		var entry: Dictionary = _swim[i]
		if bool(entry["caught"]):
			continue
		var phase: float = _clock * float(entry["speed"]) + float(entry["phase"])
		var pos := Vector3(float(entry["x"]) + cos(phase) * float(entry["rx"]), 0.0, float(entry["z"]) + sin(phase) * float(entry["rz"]))
		entry["dip"] = move_toward(float(entry["dip"]), 0.0, delta * 0.9)
		pos.y -= float(entry["dip"])
		var thing := _things[i]
		thing.position = pos
		var vel := Vector3(-sin(phase) * float(entry["rx"]), 0, cos(phase) * float(entry["rz"]))
		thing.rotation.y = atan2(vel.x, vel.z)


func _draw_line() -> void:
	_line_mesh.clear_surfaces()
	if _rod_tip == null or not is_instance_valid(_rod_tip) or not _rod_tip.is_inside_tree():
		return
	var tip := _rod_tip.global_position
	var rest := tip + Vector3(0.25, -1.2, -0.4)
	var end := rest.lerp(_line_target, clampf(_line_amount * 1.6, 0.0, 1.0)) if _line_amount > 0.0 else rest
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for k in 13:
		var f := float(k) / 12.0
		var p := tip.lerp(end, f)
		p.y -= sin(f * PI) * 0.35
		_line_mesh.surface_add_vertex(p)
	_line_mesh.surface_end()


func _on_right(index: int) -> void:
	_swim[index]["caught"] = true
	var fish := _things[index]
	_line_target = fish.global_position + Vector3(0, 0.2, 0)
	_line_amount = 1.0
	# The bubble rises and pops into sparkles.
	var item := _items[index]
	_bubble_free[index] = true
	var bubble := create_tween()
	bubble.tween_property(item, "position:y", item.position.y - 90.0, 0.35).set_ease(Tween.EASE_OUT)
	bubble.tween_property(_arts[index], "open", 1.0, 0.25)
	bubble.parallel().tween_property(item, "modulate:a", 0.0, 0.3)
	# Hooked: the fish jumps out and hangs on the line, wriggling.
	_hooked = fish
	_hook_rest = fish.position + Vector3(0, 1.5, 0.6)
	splash(fish.position, 1.2)
	var jump := create_tween()
	jump.tween_property(fish, "position", _hook_rest, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	jump.parallel().tween_property(fish, "rotation:x", -1.2, 0.35)
	jump.tween_callback(_arm_reel.bind(fish))


## Carry the fish on the line over to the basket (or tap the basket).
func _arm_reel(fish: Node3D) -> void:
	if not is_instance_valid(fish):
		return
	gesture.call("start_drag", func() -> Vector2: return screen_at(fish.global_position),
		rect_at(BASKET_AT + Vector3(0, 0.4, 0), 200.0), _reeled.bind(fish), _carry.bind(fish), "dot", Color(1, 1, 1, 0.0))


func _carry(pos: Vector2, fish: Node3D) -> void:
	if not is_instance_valid(fish):
		return
	var p: Vector3 = stage.call("ground_point", pos, 1.0)
	fish.position = fish.position.lerp(p, 0.6)
	fish.rotation.z = 0.25 * sin(_clock * 18.0)


func _reeled(fish: Node3D) -> void:
	if not is_instance_valid(fish):
		_round_done()
		return
	var start := fish.position
	var leap := create_tween()
	leap.tween_method(_leap_step.bind(fish, start), 0.0, 1.0, 0.45)
	leap.tween_callback(_land_in_basket.bind(fish))
	leap.tween_callback(func() -> void: _hooked = null)
	leap.tween_interval(0.6)
	leap.tween_callback(_round_done)


func _leap_step(f: float, fish: Node3D, start: Vector3) -> void:
	if not is_instance_valid(fish):
		return
	var to := BASKET_AT + Vector3(0, 0.1, 0)
	var p := start.lerp(to, f)
	p.y += sin(f * PI) * (3.2 if start.y < 0.5 else 1.0)
	fish.position = p
	fish.rotation.x = -PI * 2.0 * f
	fish.rotation.y = atan2(to.x - start.x, to.z - start.z)


func _land_in_basket(fish: Node3D) -> void:
	_caught += 1
	sparkle(BASKET_AT + Vector3(0, 0.5, 0))
	AudioManager.play_coin_sound()
	if not is_instance_valid(fish):
		return
	fish.visible = false
	# A small resting copy stays in the basket.
	var keep := Node3D.new()
	stage.world.add_child(keep)
	_fish_model(int(fish.get_meta("pick", 0)), keep, 0.5)
	keep.position = BASKET_AT + Vector3(randf_range(-0.25, 0.25), -0.05 + 0.05 * float(_basket_fish.size() % 4), randf_range(-0.2, 0.2))
	keep.rotation = Vector3(0, randf() * TAU, PI * 0.45)
	_basket_fish.append(keep)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	if index < _swim.size():
		_swim[index]["dip"] = 0.35
		splash(_things[index].position, 0.8)
	# The fish shakes the hook off; cast again when ready.
	get_tree().create_timer(0.8).timeout.connect(_arm_cast)


func _restart() -> void:
	_caught = 0
	for fish in _basket_fish:
		if is_instance_valid(fish):
			fish.queue_free()
	_basket_fish.clear()
	super._restart()
