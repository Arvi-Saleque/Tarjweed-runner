extends "res://scripts/learning/activities/stage_activity.gd"
## মাছ ধরা (fishing) - a village pond in 3D: lily pads and shapla, trees on
## the bank, and the child's hero in a little boat with a rod. Fish swim slow
## loops near the surface, each with a letter bubble floating above it (the
## letter is never painted on the fish). A letter plays, then:
##   1. Row: the child takes the boat (and the rod with it) over to the fish
##      they think it is, and lets go; the hook drops beside that fish. A tap
##      on a fish or its bubble rows the boat there by itself.
##   2. Bite: the right fish turns, takes the hook and the float bobs under.
##      A wrong fish only sniffs the hook, flicks its tail and dives a
##      little; the line comes back up (a mistake, never a punishment).
##   3. Pull: the child pulls the rod up (or taps it); the fish leaps out of
##      the water in an arc and drops into the basket in the boat.
## Letting the boat go over empty water is a hand slip, not a mistake: the
## hook plops in and comes back. Nothing is lost and nothing is timed.
## The boat leaves a soft wake, and lily pads rock when it passes.

const FISH_MODELS: Array[String] = [
	"res://assets/Kit/fish/fish1.glb",
	"res://assets/Kit/fish/fish2.glb",
	"res://assets/Kit/fish/fish3.glb",
]
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const LANES_X: Array[float] = [-4.6, -1.6, 1.4, 4.4, 0.0]
const LANES_Z: Array[float] = [-1.2, 0.4, -0.9, 0.5, -2.4]
const POND_C := Vector3(0, 0.02, -0.6)
const POND_R := Vector2(7.4, 3.9)
const BOAT_HOME := Vector3(-5.0, 0.0, 2.6)

var _caught: int = 0
var _swim: Array[Dictionary] = []
var _boat: Node3D
var _hero: Node3D
var _rod_tip: Node3D
var _basket: Node3D
var _line_mesh: ImmediateMesh
var _hook: Vector3 = Vector3.ZERO      # where the hook hangs
var _hook_down: float = 0.0            # 0 up at the tip, 1 in the water
var _boat_target: Vector3 = BOAT_HOME
var _wake_wait: float = 0.0
var _lilies: Array[Node3D] = []
var _basket_fish: Array[Node3D] = []
var _hooked: Node3D
var _rowing: bool = false


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মাছ ধরা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	stage.call("look", Vector3(0.0, 7.0, 12.6), Vector3(0.0, 0.4, -1.2), 45.0)
	stage.call("set_mood", "morning")
	stage.call("add_ground", Color("74B552"))
	stage.call("add_water", POND_C, Vector2(16.0, 8.6), true)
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
	stage.call("add_village", "coconut", Vector3(10.5, 0, 4.5), 0.9)
	stage.call("add_village", "banana", Vector3(-10.8, 0, 4.0), 0.9)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for k in 30:
		var x := rng.randf_range(-12.0, 12.0)
		var z := rng.randf_range(4.6, 7.0)
		stage.call("add_kit", ["kit_grass", "kit_grass", "kit_flower_yellow", "kit_flower_red", "kit_flower_purple"][k % 5], Vector3(x, 0, z), rng.randf_range(0.35, 0.6), rng.randf() * TAU)
	for k in 12:
		var side := -1.0 if k % 2 == 0 else 1.0
		var p := Vector3(side * (9.2 + 0.6 * float(k % 3)), 0, -6.0 + 0.8 * float(k))
		if k % 4 < 2:
			stage.call("add_bush", p, 1.0 + 0.2 * float(k % 2))
		else:
			stage.call("add_kit", ["kit_grass", "kit_flower_red", "kit_flower_yellow"][k % 3], p, 0.6, float(k))
	# Lily pads and shapla on the water (they rock when the boat passes).
	var lilies := [[-6.2, -2.4], [-5.8, 1.0], [6.3, -2.2], [5.6, 2.0], [-2.6, -3.8], [3.2, -4.0], [6.9, 0.0], [-0.4, 2.6]]
	for i in lilies.size():
		var pad := stage.call("add_kit", "kit_lily_large" if i % 2 == 0 else "kit_lily_small", Vector3(float(lilies[i][0]), 0.04, float(lilies[i][1])), 1.0, float(i)) as Node3D
		if pad:
			pad.set_meta("home", pad.position)
			_lilies.append(pad)
		if i % 3 == 0:
			stage.call("add_kit", "kit_shapla", Vector3(float(lilies[i][0]) + 0.3, 0.05, float(lilies[i][1]) + 0.2), 0.3)
	stage.call("add_clouds", 4, 12.0, -30.0)
	stage.call("join_still", self)
	var life: Node3D = StageLife.build(stage, "pond")
	for one: Dictionary in life.get("list"):
		if one["kind"] == "fish":
			one["splash"] = func(at: Vector3) -> void: splash(Vector3(at.x, 0.06, at.z), 0.5)
	# The boat: one node that carries the hero, the rod and the basket, so
	# the child really moves the rod by moving the boat.
	_boat = Node3D.new()
	_boat.name = "Boat"
	_boat.position = BOAT_HOME
	stage.world.add_child(_boat)
	stage.call("add_village", "boat", Vector3.ZERO, 0.75, 0.0, _boat)
	_hero = stage.call("add_hero", Vector3(-0.35, 0.28, 0.0), PI * 0.5, ["Fishing", "Idle"] as Array[String], 0.9) as Node3D
	if _hero:
		_hero.reparent(_boat, false)
	var rod := stage.call("add_mesh", _rod_mesh(), Vector3(0.1, 0.9, 0.0), 1.0, 0.0, _boat) as Node3D
	rod.rotation = Vector3(0.0, 0.0, -0.62)
	_rod_tip = Node3D.new()
	_rod_tip.position = Vector3(0.0, 2.2, 0.0)
	rod.add_child(_rod_tip)
	_basket = stage.call("add_mesh", Props3D.basket(), Vector3(-1.2, 0.25, 0.0), 0.5, 0.0, _boat) as Node3D
	_line_mesh = ImmediateMesh.new()
	var line := MeshInstance3D.new()
	line.mesh = _line_mesh
	var line_material := StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.albedo_color = Color(1, 1, 1, 0.95)
	line.material_override = line_material
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(line)


func _rod_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	Props3D.VM._stick(st, Vector3.ZERO, Vector3(0, 2.2, 0), 0.035, Color("8A5E36"))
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
	_swim.append({"x": lane.x, "z": lane.y, "rx": 0.8 + 0.2 * float(index % 2), "rz": 0.3,
		"speed": 0.40 + 0.06 * float(index), "phase": randf() * TAU, "caught": false, "dip": 0.0, "hold": false})
	holder.position = Vector3(lane.x, 0.06, lane.y)
	holder.scale = Vector3.ONE * 0.2
	create_tween().tween_property(holder, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	splash(Vector3(lane.x, 0.06, lane.y), 0.7)
	return holder


func _lane_for(index: int, count: int) -> Vector2:
	if count <= 3:
		var xs := [-2.6, 1.4, 5.0]
		return Vector2(xs[index], [-1.2, 0.2, -1.6][index])
	return Vector2(LANES_X[index % LANES_X.size()] + 0.6, LANES_Z[index % LANES_Z.size()])


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.55, 0)


func _start_round(question: Dictionary) -> void:
	_swim.clear()
	_hooked = null
	_hook_down = 0.0
	super._start_round(question)
	_arm_row.call_deferred()


# =============================================================================
# 1 Row the boat to a fish
# =============================================================================

func _arm_row() -> void:
	if _round_locked or not is_inside_tree() or gesture == null:
		return
	_hook_down = 0.0
	gesture.call("start_aim", _boat_screen, _fish_goals, _on_row_release, _on_row_move, "grab", Color("FFC94A"))


func _boat_screen() -> Vector2:
	if _boat == null or not is_instance_valid(_boat):
		return Vector2(330, 600)
	# Where the boat is heading (it glides there), so the grab point is
	# steady under the finger.
	return screen_at(_boat_target + Vector3(0, 0.5, 0))


## Each fish can be chosen at its body or at its bubble.
func _fish_goals() -> Array[Rect2]:
	var bubbles := bubble_rects()
	var out: Array[Rect2] = []
	for i in bubbles.size():
		if i >= _things.size() or not is_instance_valid(_things[i]) or bubbles[i].position.x < -9000.0:
			out.append(Rect2(-9999, -9999, 1, 1))
			continue
		out.append(bubbles[i].merge(rect_at(_things[i].position + Vector3(0, 0.3, 0), 170.0)))
	return out


func _on_row_move(pos: Vector2) -> void:
	var p: Vector3 = stage.call("ground_point", pos, 0.0)
	_boat_target = _clamp_to_pond(p)


func _clamp_to_pond(p: Vector3) -> Vector3:
	var d := Vector2((p.x - POND_C.x) / POND_R.x, (p.z - POND_C.z) / POND_R.y)
	if d.length() > 0.86:
		d = d.normalized() * 0.86
	return Vector3(POND_C.x + d.x * POND_R.x, 0.0, POND_C.z + d.y * POND_R.y)


func _on_row_release(index: int) -> void:
	if _rowing:
		return
	if index < 0:
		# Empty water: the hook plops in and comes back. A hand slip.
		# (The rowing task stays on, so the child can simply row again.)
		_drop_hook(_boat_target + _rod_offset())
		var back := create_tween()
		back.tween_interval(0.9)
		back.tween_property(self, "_hook_down", 0.0, 0.3)
		return
	if index >= _things.size() or not is_instance_valid(_things[index]):
		_arm_row()
		return
	if _too_early():
		return  # before the trip: the child can simply row again
	# Row over beside the fish (it waits), drop the hook, then the fish decides.
	gesture.call("stop")
	_swim[index]["hold"] = true
	var fish := _things[index]
	var stand := _clamp_to_pond(fish.position - _rod_offset())
	_boat_target = stand
	_rowing = true
	var wait := clampf(_boat.position.distance_to(stand) / 6.0, 0.25, 0.8)
	get_tree().create_timer(wait).timeout.connect(func() -> void:
		if not is_instance_valid(fish):
			_rowing = false
			return
		_drop_hook(fish.position + Vector3(0, 0.05, 0.25))
		get_tree().create_timer(0.45).timeout.connect(func() -> void:
			_rowing = false
			_on_item_pressed(index)))


func _rod_offset() -> Vector3:
	return Vector3(2.1, 0, -0.1)


func _drop_hook(at: Vector3) -> void:
	_hook = at
	var drop := create_tween()
	drop.tween_property(self, "_hook_down", 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_callback(func() -> void: splash(Vector3(_hook.x, 0.06, _hook.z), 0.45))


# =============================================================================
# 2 Bite (right) or sniff (wrong)
# =============================================================================

func _on_right(index: int) -> void:
	_swim[index]["caught"] = true
	var fish := _things[index]
	var item := _items[index]
	_bubble_free[index] = true
	var bubble := create_tween()
	bubble.tween_property(item, "position:y", item.position.y - 90.0, 0.35).set_ease(Tween.EASE_OUT)
	bubble.tween_property(_arts[index], "open", 1.0, 0.25)
	bubble.parallel().tween_property(item, "modulate:a", 0.0, 0.3)
	# The fish turns to the hook and bites: the float bobs under.
	_hooked = fish
	var to_hook := _hook - fish.position
	fish.rotation.y = atan2(to_hook.x, to_hook.z)
	var bite := create_tween()
	bite.tween_property(fish, "position", Vector3(_hook.x, -0.05, _hook.z), 0.35).set_trans(Tween.TRANS_SINE)
	bite.tween_callback(func() -> void:
		splash(Vector3(_hook.x, 0.06, _hook.z), 0.8)
		AudioManager.play_coin_sound())
	bite.tween_property(self, "_hook_down", 1.25, 0.12)
	bite.tween_property(self, "_hook_down", 1.0, 0.18)
	bite.tween_callback(_arm_pull.bind(fish))


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	if index < _swim.size():
		_swim[index]["dip"] = 0.35
		_swim[index]["hold"] = false
		if is_instance_valid(_things[index]):
			splash(_things[index].position, 0.8)
	# The line comes back up; row again when ready.
	var up := create_tween()
	up.tween_interval(0.5)
	up.tween_property(self, "_hook_down", 0.0, 0.35)
	up.tween_callback(_arm_row)


# =============================================================================
# 3 Pull the rod up: the fish leaps into the basket
# =============================================================================

func _arm_pull(fish: Node3D) -> void:
	if not is_instance_valid(fish):
		_round_done()
		return
	var tip := func() -> Vector2: return screen_at(_rod_tip.global_position)
	var goal := func() -> Rect2:
		var c: Vector2 = screen_at(_rod_tip.global_position) + Vector2(-40, -210)
		return Rect2(c - Vector2(90, 70), Vector2(180, 140))
	gesture.call("start_drag", tip, goal, _pulled.bind(fish), _pulling.bind(fish), "grab", Color("FFC94A"))


func _pulling(pos: Vector2, fish: Node3D) -> void:
	# The rod bends a little as the finger pulls.
	var rod := _rod_tip.get_parent() as Node3D
	var f := clampf((screen_at(_rod_tip.global_position).y - pos.y) / 200.0, 0.0, 1.0)
	rod.rotation.z = lerpf(-0.62, -0.25, f)
	if is_instance_valid(fish):
		fish.rotation.z = 0.3 * sin(_clock * 20.0)


func _pulled(fish: Node3D) -> void:
	var rod := _rod_tip.get_parent() as Node3D
	create_tween().tween_property(rod, "rotation:z", -0.62, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if not is_instance_valid(fish):
		_round_done()
		return
	if _hero:
		stage.call("play_anim", _hero, ["Victory", "Jump"] as Array[String], 1.3)
	splash(fish.position, 1.3)
	var start := fish.position
	var leap := create_tween()
	leap.tween_method(_leap_step.bind(fish, start), 0.0, 1.0, 0.8)
	leap.tween_callback(_land_in_basket.bind(fish))
	leap.tween_callback(func() -> void:
		_hooked = null
		_hook_down = 0.0)
	leap.tween_interval(0.7)
	leap.tween_callback(func() -> void:
		if _hero:
			stage.call("play_anim", _hero, ["Fishing", "Idle"] as Array[String]))
	leap.tween_callback(_round_done)


func _leap_step(f: float, fish: Node3D, start: Vector3) -> void:
	if not is_instance_valid(fish):
		return
	var to := _basket.global_position + Vector3(0, 0.3, 0)
	var p := start.lerp(to, f)
	p.y += sin(f * PI) * 3.6
	fish.position = p
	fish.rotation.x = -TAU * f
	fish.rotation.y = atan2(to.x - start.x, to.z - start.z)
	if f < 0.5:
		_hook = p
		_hook_down = 1.0


func _land_in_basket(fish: Node3D) -> void:
	_caught += 1
	sparkle(_basket.global_position + Vector3(0, 0.6, 0))
	AudioManager.play_coin_sound()
	if not is_instance_valid(fish):
		return
	fish.visible = false
	var keep := Node3D.new()
	_boat.add_child(keep)
	_fish_model(int(fish.get_meta("pick", 0)), keep, 0.4)
	keep.position = _basket.position + Vector3(randf_range(-0.2, 0.2), 0.15 + 0.04 * float(_basket_fish.size() % 4), randf_range(-0.15, 0.15))
	keep.rotation = Vector3(0, randf() * TAU, PI * 0.45)
	_basket_fish.append(keep)
	# The boat dips with the catch.
	var dip := create_tween()
	dip.tween_property(_boat, "position:y", -0.08, 0.12)
	dip.tween_property(_boat, "position:y", 0.0, 0.4).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


# =============================================================================
# Every frame: fish swim, the boat glides with a wake, the line hangs
# =============================================================================

func _process(delta: float) -> void:
	_swim_fish(delta)
	_move_boat(delta)
	super._process(delta)
	_draw_line()


func _move_boat(delta: float) -> void:
	if _boat == null:
		return
	var before := _boat.position
	_boat.position = _boat.position.lerp(Vector3(_boat_target.x, _boat.position.y, _boat_target.z), minf(1.0, delta * (4.0 if _rowing else 6.0)))
	var moved := Vector2(_boat.position.x - before.x, _boat.position.z - before.z)
	var speed := moved.length() / maxf(delta, 0.001)
	_boat.rotation.z = 0.05 * sin(_clock * 1.6)
	if speed > 0.4:
		_boat.rotation.y = lerp_angle(_boat.rotation.y, atan2(-moved.y, moved.x) * 0.25, delta * 3.0)
		_wake_wait -= delta
		if _wake_wait <= 0.0:
			_wake_wait = 0.16
			splash(Vector3(before.x - moved.normalized().x * 1.2, 0.05, before.z - moved.normalized().y * 1.2), 0.35)
	# Lily pads rock when the boat comes close.
	for pad in _lilies:
		var home: Vector3 = pad.get_meta("home")
		var near := clampf(1.0 - Vector2(home.x - _boat.position.x, home.z - _boat.position.z).length() / 2.6, 0.0, 1.0)
		pad.position.y = home.y + near * 0.05 * sin(_clock * 6.0)
		pad.rotation.z = near * 0.15 * sin(_clock * 5.0)


func _swim_fish(delta: float) -> void:
	for i in _things.size():
		if i >= _swim.size() or not is_instance_valid(_things[i]):
			continue
		var entry: Dictionary = _swim[i]
		if bool(entry["caught"]) or bool(entry["hold"]):
			continue
		var phase: float = _clock * float(entry["speed"]) + float(entry["phase"])
		var pos := Vector3(float(entry["x"]) + cos(phase) * float(entry["rx"]), 0.0, float(entry["z"]) + sin(phase) * float(entry["rz"]))
		entry["dip"] = move_toward(float(entry["dip"]), 0.0, delta * 0.9)
		pos.y -= float(entry["dip"])
		var thing := _things[i]
		thing.position = pos
		var vel := Vector3(-sin(phase) * float(entry["rx"]), 0, cos(phase) * float(entry["rz"]))
		thing.rotation.y = atan2(vel.x, vel.z)


## The line hangs from the rod tip: slack near the tip, straight down to the
## hook when it is in the water.
func _draw_line() -> void:
	_line_mesh.clear_surfaces()
	if _rod_tip == null or not is_instance_valid(_rod_tip) or not _rod_tip.is_inside_tree():
		return
	var tip := _rod_tip.global_position
	var rest := tip + Vector3(0.0, -1.1, 0.0)
	var down := clampf(_hook_down, 0.0, 1.3)
	var end := rest.lerp(Vector3(_hook.x, 0.05 - (down - 1.0) * 0.4, _hook.z), clampf(down, 0.0, 1.0)) if down > 0.0 else rest
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for k in 13:
		var f := float(k) / 12.0
		var p := tip.lerp(end, f)
		p.y -= sin(f * PI) * 0.25 * (1.0 - minf(down, 1.0) * 0.6)
		_line_mesh.surface_add_vertex(p)
	_line_mesh.surface_end()


func _restart() -> void:
	_caught = 0
	for fish in _basket_fish:
		if is_instance_valid(fish):
			fish.queue_free()
	_basket_fish.clear()
	_boat_target = BOAT_HOME
	super._restart()
