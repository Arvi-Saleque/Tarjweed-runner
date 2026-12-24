extends "res://scripts/learning/premium/celebration_place.gd"
## VillageSpot - one thing the child has won, where it stands for good in "আমার গ্রাম": the same scene as at
## the mission's end (CelebrationPlace.SCENES), without its land. It sleeps while the child is far away, so only
## the people and animals close by are alive. Touched, it does its thing (poke).

const Map = preload("res://scripts/learning/village/village_map.gd")
const StaticBatch = preload("res://scripts/world/static_batch.gd")
## The middle of every scene of CelebrationPlace, which stands on the map's place.
const MIDDLE := Vector3(5.0, 0.0, -1.0)

var fx: Node3D                   # the village's own drops, stars and puffs
var world_scale: float = 1.0
var awake: bool = true
var _deep: int = 0
var _busy: float = 0.0           # a poke still goes on
var _drums: float = 0.0
var _train: Node3D
var _train_go: Callable
var _races: Array[Dictionary] = []


## id: a step of the story, or "" for a folk of its own.
static func place(into: Control, effects: Node3D, id: String, folk: Array = []) -> Node3D:
	var here := new() as Node3D
	here.name = "Spot_" + (id if id in Map.SPOTS else str(folk[0]))
	here.set("stage", into)
	here.set("what", id)
	here.set("fx", effects)
	here.call("_settle", folk)
	return here


func _settle(folk: Array) -> void:
	_low = GraphicsSettings.get_level() == "low"
	var spot: Array = Map.SPOTS[what] if what in Map.SPOTS else Map.ALWAYS[folk[0]]
	var turn := Basis(Vector3.UP, spot[1])
	var one: Dictionary = SCENES.get(what, {}) if what in Map.SPOTS else {"folk": folk[1]}
	var middle := MIDDLE if what in Map.SPOTS else Vector3.ZERO
	match what:
		"m_bridge":
			middle = Vector3(4.95, 0.0, -1.5)
		"m_pond", "m_island":
			middle = Vector3(5.2, 0.0, 1.0)
		"m_ghat", "m2_boats", "m2_boatrace", "m3_tower":
			middle = Vector3(5.2, 0.0, 0.6)
	if what in Map.SPOTS:
		world_scale = spot[2]
	transform = Transform3D(turn.scaled(Vector3.ONE * world_scale), Vector3.ZERO)
	position = (spot[0] as Vector3) - transform.basis * middle
	stage.world.add_child(self)
	surface = -0.20 if str(one.get("land", "yard")) != "yard" else 0.0
	set_meta("in_village", true)
	if what == "m_lamps":
		transform = Transform3D.IDENTITY
		one = {"things": Map.LAMPS.map(func(where: Vector3) -> Array: return ["lantern_post", where, 1.25, 0.0, LANTERN])}
	life = Animals.new()
	life.name = "Life"
	life.set("painted_shadows", _low)
	add_child(life)
	if surface < 0.0:
		one = one.duplicate(true)
		for row: Array in one.get("things", []):
			row[1] = _wet(row[1])
	_things(one)
	if what.is_empty() and folk[0] == "river":
		StageLife.ducks(life, Vector3(4.6, -0.27, -2.0), 1.7, 1.0, 1 if _low else 3, 1.5)
	elif surface < 0.0:
		for creature: Dictionary in life.list:
			if creature["do"] in ["swim", "leap", "sail"]:
				creature["home"] = _wet(creature["home"])
				creature["pos"] = _wet(creature["pos"])
				for list: String in ["path"]:
					if creature.has(list):
						creature[list] = (creature[list] as Array).map(_wet)
				if creature.has("spots"):
					creature["spots"] = (creature["spots"] as Array).map(func(jump: Array) -> Array: return jump.map(_wet))
	life.call("ready_up")


## The river lies lower than the water of the celebration: what floats goes down with it.
func _wet(where: Vector3) -> Vector3:
	return where - Vector3(0.0, 0.31 / world_scale, 0.0) if where.y > 0.01 and where.y < 0.2 or where.y < 0.0 or what == "m_island" else where


## Everything that stands still is one mesh; the lights of a string are one draw for each colour.
func rest() -> void:
	var moving := _moving()
	StaticBatch.bake(self, [], moving)
	var sizes: Array[Vector3] = []
	var left: Array[Node3D] = []
	for k in fresh.size():
		if moving.has(fresh[k]):
			left.append(fresh[k])
			sizes.append(_sizes[k])
	fresh = left
	_sizes = sizes
	for node in get_children():
		if node.get_class() == "Node3D" and node != life and node != doel:
			StaticBatch.bake(node)
	_same_together(self)
	wake()


func _moving() -> Array:
	var out: Array = []
	for node in fresh:
		if what == "m5_drums" or not (node is MeshInstance3D) or node.get_child_count() > 0 or node.is_in_group("live"):
			out.append(node)
	return out


## Lights of one colour on a string: one draw.
func _same_together(root: Node) -> void:
	for holder: Node in root.find_children("*", "Node3D", true, false):
		if holder.get_script() != null or holder is MeshInstance3D:
			continue
		var alike := {}
		for node in holder.get_children():
			if node is MeshInstance3D and node.get_child_count() == 0 and (node as MeshInstance3D).material_override is StandardMaterial3D and not node.is_in_group("live"):
				var key := "%d|%d" % [(node as MeshInstance3D).mesh.get_instance_id(), (node as MeshInstance3D).material_override.get_instance_id()]
				if not alike.has(key):
					alike[key] = []
				(alike[key] as Array).append(node)
		for key: String in alike:
			var list: Array = alike[key]
			if list.size() < 2:
				continue
			var first := list[0] as MeshInstance3D
			var many := MultiMeshInstance3D.new()
			many.multimesh = MultiMesh.new()
			many.multimesh.transform_format = MultiMesh.TRANSFORM_3D
			many.multimesh.mesh = first.mesh
			many.multimesh.instance_count = list.size()
			many.material_override = first.material_override
			many.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for k in list.size():
				many.multimesh.set_instance_transform(k, (list[k] as Node3D).transform)
			holder.add_child(many)
			for ball: Array in _balls:
				if ball[0] == first:
					_balls.append([many, ball[1]])
					break
			_balls = _balls.filter(func(ball: Array) -> bool: return not list.has(ball[0]))
			for node: Node in list:
				node.queue_free()


## Lamps shine at dusk and at night.
func set_dark(dark: bool) -> void:
	for ball: Array in _balls:
		if is_instance_valid(ball[0]):
			(ball[0] as GeometryInstance3D).material_override = stage.call("plain", ball[1], 2.4 if dark else 0.35)


## 0 awake; 1 it dozes: its things are seen, but nobody moves and nobody is thought about; 2 gone from sight.
func rest_deep(how: int) -> void:
	if how == _deep:
		return
	_deep = how
	awake = how == 0
	visible = how < 2
	life.visible = awake
	process_mode = Node.PROCESS_MODE_INHERIT if awake else Node.PROCESS_MODE_DISABLED


## The middle of it, on the ground of the village.
func centre() -> Vector3:
	return Map.SPOTS[what][0] if what in Map.SPOTS else position


func at(local: Vector3) -> Vector3:
	return transform * local


# =============================================================================
# Water, sparks and puffs are the village's own
# =============================================================================

func ring(where: Vector3, size: float = 1.0, seconds: float = 1.3) -> void:
	fx.call("ring", at(where), size, seconds)


func splash(where: Vector3, s: float = 1.0) -> void:
	fx.set("surface", -0.24)
	fx.call("splash", at(where), s)
	AudioManager.play_sfx(SPLASH, 0.12)


func sparkle(where: Vector3, count: int = 22) -> void:
	fx.call("sparkle", at(where), count)


func _drop(where: Vector3, speed: Vector3, seconds: float, size: float, color: Color, star: bool = false) -> void:
	fx.call("_drop", at(where), transform.basis * speed, seconds, size, color, star)


func puff(where: Vector3, speed: Vector3, size: float = 0.4, seconds: float = 1.2, color: Color = Color(1.0, 1.0, 1.0, 0.8)) -> void:
	fx.call("puff", at(where), transform.basis * speed, size, seconds, color)


const SPLASH := preload("res://assets/Audio/Gameplay/pond/splash_small.ogg")
const PLOP := preload("res://assets/Audio/Gameplay/pond/plop.ogg")
const WHISTLE := preload("res://assets/Audio/Gameplay/train/whistle.ogg")
const CLANK := preload("res://assets/Audio/Gameplay/train/clank.ogg")


# =============================================================================
# Other than at the celebration
# =============================================================================

## A real line: the train comes from the left, stands at the station, and goes on.
func _railway() -> void:
	_train = Node3D.new()
	_train.scale = Vector3.ONE * 0.86
	add_child(_train)
	var wheels: Array[Node3D] = []
	var roll := func(kind: String, x: float, y: float) -> void: wheels.append(part(kind, plain(), Vector3(x, y, 0.0), _train, "res://assets/premium/train/"))
	part("engine", plain(), Vector3.ZERO, _train, "res://assets/premium/train/")
	for x: float in [-0.051, -0.467, -0.883]:
		roll.call("wheel_big", x, 0.194)
	for x: float in [0.716, 0.294]:
		roll.call("wheel_small", x, 0.134)
	for k in 3:
		var car := -2.16 - 1.57 * float(k)
		stage.call("add_village", ["car_coach_red", "car_coach_blue", "car_mango"][k], Vector3(car, 0, 0), 1.0, 0.0, _train)
		for x: float in [-0.42, 0.42]:
			roll.call("wheel_small", car + x, 0.134)
	for wheel in wheels:
		wheel.add_to_group("live")
	# Its day: [from x, to x, seconds]; then it stands, or waits out of sight.
	var state := {"x": -44.0, "leg": 0, "clock": 6.0, "puff": 0.0}
	_train.position = Vector3(-44.0, 0.13, -0.2)
	# Called: it leaves now; when it is far away it is already on its way, so nobody waits long.
	_train_go = func() -> void:
		state["clock"] = minf(state["clock"], 0.0)
		if int(state["leg"]) == 0 and float(state["x"]) < -29.0:
			state["x"] = -29.0
			AudioManager.play_sfx(WHISTLE, 0.02)
	_own.append(func() -> void:
		var delta := get_process_delta_time()
		var goal := 7.2 if state["leg"] == 0 else 54.0
		var way: float = goal - float(state["x"])
		if absf(way) < 0.03 or float(state["clock"]) > 0.0:
			if absf(way) < 0.03 and float(state["clock"]) <= 0.0:
				state["leg"] = 1 - int(state["leg"])
				state["clock"] = 9.0 if state["leg"] == 1 else 12.0
				if state["leg"] == 0:
					state["x"] = -44.0
			state["clock"] = float(state["clock"]) - delta
			if float(state["clock"]) <= 0.0 and awake:
				AudioManager.play_sfx(WHISTLE, 0.02)
			_train.visible = absf(float(state["x"])) < 40.0
			return
		var speed := minf(5.2, 0.35 + sqrt(absf(way)) * 1.15) * clampf(0.25 + absf(float(state["x"]) - (-44.0 if state["leg"] == 0 else 7.2)) * 0.5, 0.25, 1.0)
		state["x"] = float(state["x"]) + minf(way, speed * delta)
		_train.visible = absf(float(state["x"])) < 40.0
		_train.position.x = state["x"]
		for wheel in wheels:
			wheel.rotation.z = -float(state["x"]) * 4.0
		state["puff"] = float(state["puff"]) - delta
		if float(state["puff"]) <= 0.0 and _train.visible:
			state["puff"] = 0.28
			puff(_train.position + Vector3(0.45, 1.7, 0.0), Vector3(-0.5, 0.9, 0.0), 0.36, 1.5, Color(1, 1, 1, 0.75)))


## Three boats race up and down their piece of the river.
func _race() -> void:
	super._race()
	for one: Dictionary in life.list:
		if one["kind"] == "boat":
			_races.append(one)


# =============================================================================
# Touched
# =============================================================================

## It does its thing. Again and again, and is itself again afterwards.
func poke() -> void:
	if _busy > 0.0:
		return
	_busy = 1.1
	var top := MIDDLE + Vector3(0.0, 1.8, 0.4)
	match what:
		"m_bridge", "m2_gate", "m6_sign", "m6_stall", "m_repair", "m7_minaret", "m2_maktab", "m4_school":
			sparkle((Vector3(4.95, 1.6, -1.5) if what == "m_bridge" else top), 14)
			_greet()
		"m_nest":
			_hop_chicks()
		"m_pond", "m_island", "lotus_pond":
			_ducks_go()
			for one: Dictionary in life.list:
				if one["kind"] == "fish":
					life.call("jump", one)
		"m_treasure":
			sparkle(Vector3(4.6, 1.9, -0.5), 26)
			AudioManager.play_coin_sound()
		"m_house", "m_shop", "m_ghat", "m2_boats":
			_greet()
			if what == "m2_boats" or what == "m_ghat":
				_rock_boats()
		"m_orchard":
			_drop_fruit(Vector3(4.0, 1.7, -0.4))
			_drop_fruit(Vector3(5.6, 1.9, -0.2))
			_greet()
		"m_station":
			if _train_go.is_valid():
				_train_go.call()
			_greet()
		"m_playground", "m4_swings", "swing":
			_push(2.2)
			_greet()
		"m_lights", "m2_lanterns", "m3_stars", "m_lamps", "m5_hill", "m3_tower":
			_twinkle()
		"m_garden", "m4_flowers":
			for k in 10:
				_drop(MIDDLE + Vector3(randf_range(-2.0, 2.0), 0.8, randf_range(-0.6, 1.4)), Vector3(randf_range(-0.6, 0.6), randf_range(1.6, 2.6), randf_range(-0.3, 0.6)), 1.3, 0.10, [Color("FF6FA0"), Color("FFD54A"), Color("C58CFF")][k % 3])
		"m_fair", "m_festival":
			sparkle(top + Vector3(0, 1.0, 0), 22)
			_push(3.0)
			_greet()
		"m2_kites", "m7_kite", "m5_flags", "m6_field", "m7_poles", "m4_bells":
			_push(2.4)
			_greet()
			if what == "m4_bells":
				for k in 3:
					get_tree().create_timer(0.28 * float(k)).timeout.connect(func() -> void: AudioManager.play_sfx_at_pitch(CLANK, 1.1 + 0.25 * float(k)))
		"m2_boatrace":
			for one in _races:
				one["pace"] = 3.4
			get_tree().create_timer(2.6).timeout.connect(func() -> void:
				for one in _races:
					one["pace"] = 1.5)
			_greet()
		"m3_door":
			var shut := create_tween()
			shut.tween_property(self, "_spin", 0.0, 0.5)
			shut.tween_interval(0.35)
			shut.tween_property(self, "_spin", 1.0, 0.7)
			sparkle(top, 12)
		"m5_drums":
			_drums = 1.0
			for k in 4:
				get_tree().create_timer(0.22 * float(k)).timeout.connect(func() -> void: AudioManager.play_impact())


## People near it wave or greet.
func _greet() -> void:
	for one: Dictionary in life.list:
		greet(one)


## One of them looks at the child and greets; an animal does what it does best.
func greet(one: Dictionary) -> void:
	for clip: String in ["salam", "wave", "crow", "flap", "jump", "stretch", "dabble", "look"]:
		if life.call("has_clip", one, clip) and one["do"] in ["stay", "roam", "perch"]:
			if one["clip"] != clip:
				life.call("play", one, clip)
				one["wait"] = life.call("clip_length", one)
			return


func _push(much: float) -> void:
	var swing := create_tween()
	swing.tween_property(self, "_spin", much, 0.3)
	swing.tween_interval(1.6)
	swing.tween_property(self, "_spin", 1.0, 1.6)
	for spinner: Array in stage.get("_spinners"):
		if is_instance_valid(spinner[0]) and is_ancestor_of(spinner[0]):
			var fast := create_tween()
			var own := 0.45
			fast.tween_method(func(f: float) -> void: spinner[2] = own * f, 1.0, 5.0, 0.8)
			fast.tween_interval(1.2)
			fast.tween_method(func(f: float) -> void: spinner[2] = own * f, 5.0, 1.0, 1.8)


func _twinkle() -> void:
	for ball: Array in _balls:
		if is_instance_valid(ball[0]):
			sparkle((ball[0] as Node3D).position if (ball[0] as Node).get_parent() == self else MIDDLE + Vector3(0, 3.0, 0.6), 3)
	sparkle(MIDDLE + Vector3(0, 3.0, 0.6), 14)


func _hop_chicks() -> void:
	_push(3.4)
	sparkle(Vector3(4.5, 2.6, -0.4), 8)


func _ducks_go() -> void:
	AudioManager.play_sfx(PLOP, 0.1)
	for one: Dictionary in life.list:
		if one["do"] == "swim":
			one["pace"] = 1.7
			splash(one["pos"], 0.4)
			get_tree().create_timer(2.4).timeout.connect(func() -> void: one["pace"] = 0.42)


func _rock_boats() -> void:
	for entry: Array in stage.get("_bobbers"):
		if is_instance_valid(entry[0]) and is_ancestor_of(entry[0]):
			splash((entry[0] as Node3D).position, 0.5)
			var boat := entry[0] as Node3D
			if not boat.has_meta("rest"):
				boat.set_meta("rest", boat.position.x)
			var rest_at: float = boat.get_meta("rest")
			var rock := create_tween()
			rock.tween_property(boat, "position:x", rest_at - 0.7, 0.9).set_trans(Tween.TRANS_SINE)
			rock.tween_property(boat, "position:x", rest_at, 1.1).set_trans(Tween.TRANS_SINE)


func _drop_fruit(from: Vector3) -> void:
	var fruit := stage.call("add_village", "fruit_mango", from, 1.5, 0.0, self) as Node3D
	var fall := fruit.create_tween()
	fall.tween_property(fruit, "position:y", 0.10, 0.55).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	fall.tween_interval(3.0)
	fall.tween_property(fruit, "scale", Vector3.ONE * 0.01, 0.3)
	fall.tween_callback(fruit.queue_free)


func _process(delta: float) -> void:
	super._process(delta)
	_busy = maxf(0.0, _busy - delta)
	if _drums > 0.0:
		_drums = maxf(0.0, _drums - delta)
		for node in fresh:
			if node:
				node.rotation.z = 0.06 * sin(_drums * 40.0) * _drums
