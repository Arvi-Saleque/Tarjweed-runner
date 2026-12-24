extends "res://scripts/learning/activities/stage_activity.gd"
## মাছ ধরা (fishing) - a village pond in 3D (see PondStage): the child's own
## hero sits in a little dingi with a bamboo rod. Fish of the village (rui,
## katla, koi, tilapia, shing) swim slow loops under the clear water, each with
## a letter bubble floating above it (the letter is never painted on the fish,
## and a letter never keeps a kind of fish). A letter plays, then:
##   1. Row: the child takes the boat (and the rod with it) over to the fish
##      they think it is, and lets go; the float drops beside that fish. A tap
##      on a fish or its bubble rows the boat there by itself.
##   2. Bite: the right fish nibbles, takes the hook, the float goes under and
##      the rod bends. A wrong fish sniffs, shakes its head and swims off for
##      a while; the line comes back up (a mistake, never a punishment).
##   3. Pull: the child pulls the rod up (or taps it); the fish leaps out of
##      the water into the child's hands, is held up high with its letter
##      while Doel flies round for joy, and goes into the basket.
## Letting the boat go over empty water is a hand slip, not a mistake: the
## float plops in and comes back. Nothing is lost and nothing is timed.

const PondStage = preload("res://scripts/learning/activities/pond_stage.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const VehicleModel = preload("res://scripts/adventure/vehicle_model.gd")
const RiderHold = preload("res://scripts/adventure/rider_hold.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const SOUNDS := "res://assets/Audio/Gameplay/pond/%s.ogg"
const LANES_X: Array[float] = [-4.4, -1.6, 1.4, 4.4, 0.0]
const LANES_Z: Array[float] = [-1.2, 0.4, -0.9, 0.5, -2.4]
const POND_C := Vector3(0, 0.02, -0.6)
const POND_R := Vector2(7.4, 3.9)
const BOAT_HOME := Vector3(-4.9, 0.0, 2.0)
const WATER := PondStage.WATER_Y
## How deep the backs of the fish are.
const DEEP := WATER - 0.36
const BOAT_SIZE := 0.82
const HERO_SIZE := 1.32
const HERO_AT := Vector3(-0.30, 0.20, 0.0)
## The hero looks along the rod, a little toward the camera; with a catch, at the camera.
const HERO_TURN := PI * 0.5 - 0.55
const HERO_PROUD := 0.18
const ROD_AT := Vector3(-0.16, 0.56, 0.16)
const ROD_LONG := 2.55
const ROD_LEAN := -0.98
## Where a catch is held up (boat space).
const PRIDE := Vector3(-0.22, 1.45, 0.10)

var _caught: int = 0
var _swim: Array[Dictionary] = []
var _pond: Node3D
var _boat: Node3D
var _hero: Node3D
var _hold: SkeletonModifier3D
var _hands: Array[Node3D] = []       # they follow _grips
var _grips: Array[Node3D] = []       # on the rod
var _palms: Array[Node3D] = []       # under a held fish
var _proud: float = 0.0              # 0 hands on the rod, 1 a catch held high
var _rod: Node3D
var _rod_look: ShaderMaterial
var _rod_tip: Node3D
var _bend: float = 0.05
var _bend_to: float = 0.05
var _basket: Node3D
var _boat_shade: MeshInstance3D
var _line_mesh: ImmediateMesh
var _float: Node3D
var _float_dip: float = 0.0          # how far the float is pulled under
var _hook: Vector3 = Vector3.ZERO    # where the hook hangs
var _hook_down: float = 0.0          # 0 up at the tip, 1 in the water
var _boat_target: Vector3 = BOAT_HOME
var _wake_wait: float = 0.0
var _basket_fish: Array[Node3D] = []
var _hooked: Node3D
var _held_letter: int = -1           # the bubble that is shown beside the held fish
var _rowing: bool = false
var _shown: float = 1.0              # the bubbles during the way in
var _way_in: Control


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মাছ ধরা"
	if not mission_mode:
		rounds_total = 6
	super._ready()
	_pond.call("seat_doel", _doel)
	if MaktabStage.ways_in:
		_come_in()


static var _been_here: bool = false


## The camera rises from the water to the whole pond while Doel says what to
## do; a tap skips it. Nothing waits for it: the letter plays when Doel is done.
func _come_in() -> void:
	_shown = 0.0
	gesture.visible = false
	_way_in = Control.new()
	_way_in.name = "WayIn"
	_way_in.position = Vector2(0.0, 130.0)   # the round buttons stay in reach
	_way_in.size = BASE_SIZE - _way_in.position
	_root.add_child(_way_in)
	_way_in.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			_pond.call("skip_enter"))
	_pond.call("enter", 1.2 if _been_here else 2.6, func() -> void:
		_way_in.queue_free()
		_way_in = null
		gesture.visible = true
		create_tween().tween_property(self, "_shown", 1.0, 0.25))
	_been_here = true


func _sound(name: String, pitch: float = 0.06) -> void:
	AudioManager.play_sfx(load(SOUNDS % name), pitch)


# =============================================================================
# The place and the boat
# =============================================================================

func _setup_stage() -> void:
	_pond = PondStage.build(stage)
	var life: Node3D = _pond.get("life")
	life.call("add", "fish", Vector3(-0.8, 0.0, -4.4), "leap", {"size": 1.0, "high": 0.8, "every": [9.0, 17.0], "wait": 6.0,
		"spots": [[Vector3(-1.2, WATER, -4.6), Vector3(0.2, WATER, -4.4)], [Vector3(4.8, WATER, -4.3), Vector3(5.8, WATER, -3.7)]]})
	for one: Dictionary in life.get("list"):
		if one["kind"] == "fish":
			one["splash"] = func(at: Vector3) -> void: _pond.call("splash", at, 0.45)
	# The boat: one node that carries the hero, the rod and the basket, so
	# the child really moves the rod by moving the boat.
	_boat = Node3D.new()
	_boat.name = "Boat"
	_boat.position = BOAT_HOME
	stage.world.add_child(_boat)
	var hull := VehicleModel.build(Node3D.new(), "dingi", Color("F4B63C"), Color("D9442F"))
	hull.rotation.y = -PI * 0.5
	hull.scale = Vector3.ONE * BOAT_SIZE
	hull.position.y = WATER + 0.10
	_boat.add_child(hull)
	for found: Node in hull.find_children("*", "GeometryInstance3D", true, false):
		(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_boat_shade = MeshInstance3D.new()
	_boat_shade.mesh = NatureMeshes.shadow_mesh()
	_boat_shade.scale = Vector3(3.5, 1.0, 1.6)
	stage.world.add_child(_boat_shade)
	_basket = stage.call("add_village", "fish_basket", Vector3(-1.02, WATER + 0.22, 0.02), 0.62, 0.4, _boat) as Node3D
	(_basket as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_make_rod()
	_seat_hero()


func _make_rod() -> void:
	_rod = Node3D.new()
	_rod.position = ROD_AT
	_rod.rotation.z = ROD_LEAN
	_boat.add_child(_rod)
	var cane := MeshInstance3D.new()
	cane.mesh = PondStage.mesh("rod")
	cane.scale = Vector3.ONE * ROD_LONG
	cane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# It bends like a bow, most at its tip (the same curve as _tick_rod's).
	_rod_look = PondStage._made("""
shader_type spatial;
uniform float bend = 0.0;
void vertex() {
	float t = clamp(VERTEX.y, 0.0, 1.0);
	VERTEX.x += bend * t * t;
	VERTEX.y -= 0.45 * bend * bend * t * t * t;
}
void fragment() {
	ALBEDO = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 0.45;
}
""")
	cane.material_override = _rod_look
	cane.extra_cull_margin = 2.0
	_rod.add_child(cane)
	_rod_tip = Node3D.new()
	_rod.add_child(_rod_tip)
	for along: float in [0.44, 0.14]:   # the left hand in front
		var grip := Node3D.new()
		grip.position = Vector3(0.0, along, 0.0)
		_rod.add_child(grip)
		_grips.append(grip)
	_line_mesh = ImmediateMesh.new()
	var line := MeshInstance3D.new()
	line.mesh = _line_mesh
	var line_material := StandardMaterial3D.new()
	line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	line_material.albedo_color = Color(0.98, 1.0, 1.0)
	line.material_override = line_material
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(line)
	_float = MeshInstance3D.new()
	(_float as MeshInstance3D).mesh = PondStage.mesh("bobber")
	(_float as MeshInstance3D).material_override = PondStage._plain()
	(_float as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(_float)


func _seat_hero() -> void:
	_hero = MaktabStage.make_hero("MaktabListen")
	if _hero == null:
		return
	_hero.position = HERO_AT
	_hero.rotation.y = HERO_TURN
	_hero.scale = Vector3.ONE * HERO_SIZE
	_boat.add_child(_hero)
	for x: float in [1.0, -1.0]:
		var palm := Node3D.new()
		palm.position = PRIDE + Vector3(0.25 * x, -0.13, 0.13)
		_boat.add_child(palm)
		_palms.append(palm)
		var hand := Node3D.new()
		_boat.add_child(hand)
		_hands.append(hand)
	for found: Node in _hero.find_children("*", "Skeleton3D", true, false):
		_hold = RiderHold.new()
		_hold.set("hands", _hands)
		found.add_child(_hold)
		break


## A small copy of a fish for the basket, or the big one in the water.
func _fish_model(pick: int, parent: Node3D, s: float) -> Node3D:
	var kinds: Array[String] = PondStage.FISH
	return _pond.call("add_fish", kinds[posmod(pick, kinds.size())], parent, s)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var lane := _lane_for(index, count)
	var holder := Node3D.new()
	stage.world.add_child(holder)
	# Which fish carries which letter changes every round.
	var pick := index + _round * 2 + _shift
	holder.set_meta("pick", pick)
	holder.set_meta("body", _fish_model(pick, holder, 1.0))
	_swim.append({"x": lane.x, "z": lane.y, "rx": 0.8 + 0.2 * float(index % 2), "rz": 0.34,
		"speed": 0.40 + 0.06 * float(index), "phase": randf() * TAU, "caught": false, "dip": 0.0, "hold": false,
		"beat": randf() * TAU, "sway": 1.0, "away": 0.0, "away_to": 0.0, "ring": randf_range(1.0, 4.0)})
	holder.position = Vector3(lane.x, DEEP - 0.5, lane.y)
	holder.scale = Vector3.ONE * 0.2
	create_tween().tween_property(holder, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	splash(Vector3(lane.x, WATER, lane.y), 0.5)
	return holder


var _shift: int = randi() % 5


func _lane_for(index: int, count: int) -> Vector2:
	if count <= 3:
		var xs := [-2.6, 1.4, 5.0]
		return Vector2(xs[index], [-1.2, 0.2, -1.6][index])
	return Vector2(LANES_X[index % LANES_X.size()] + 0.6, LANES_Z[index % LANES_Z.size()])


# =============================================================================
# The letter bubbles
# =============================================================================

func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.65, 0)


func _item_size() -> Vector2:
	return Vector2(166, 166)


func _letter_spot() -> Vector2:
	return Vector2(83, 80)


func _letter_size() -> int:
	return 78


## Little bubbles rise from the fish to its letter: it stays clear whose letter it is.
func _draw_item(ci: Control, index: int, letter_id: String, open: float, t: float) -> void:
	if index < _things.size() and is_instance_valid(_things[index]) and index < _bubble_free.size() and not _bubble_free[index]:
		var fish: Vector2 = screen_at(_things[index].position + Vector3(0.0, 0.25, 0.0)) - _items[index].position
		var c := ci.size * 0.5
		var way := fish - c
		var far := way.length()
		if far > 92.0:
			var color: Color = _bubble_colors[index]
			for k in 3:
				var p := c + way.normalized() * lerpf(84.0, far, (float(k) + 0.6 + 0.12 * sin(t * 2.0 + float(k))) / 3.4)
				var r := 11.0 - 2.6 * float(k)
				ci.draw_circle(p, r, color)
				ci.draw_circle(p, r * 0.68, Color("FFFDF4"))
	super._draw_item(ci, index, letter_id, open, t)


func _start_round(question: Dictionary) -> void:
	_swim.clear()
	_hooked = null
	_hook_down = 0.0
	_float_dip = 0.0
	_bend_to = 0.05
	_held_letter = -1
	# Back to its place, so that no letter hangs over the child.
	_boat_target = BOAT_HOME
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
		# Empty water: the float plops in and comes back. A hand slip.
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
	# Row over beside the fish (it waits), drop the float, then the fish decides.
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
		_drop_hook(fish.position + Vector3(0, 0, 0.42))
		get_tree().create_timer(0.45).timeout.connect(func() -> void:
			_rowing = false
			_on_item_pressed(index)))


func _rod_offset() -> Vector3:
	return Vector3(2.15, 0, -0.1)


func _drop_hook(at: Vector3) -> void:
	_hook = Vector3(at.x, WATER, at.z)
	_bend = -0.10   # a flick of the rod
	var drop := create_tween()
	drop.tween_property(self, "_hook_down", 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	drop.tween_callback(func() -> void:
		splash(_hook, 0.4)
		_sound("plop"))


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
	# The others make room for the catch.
	for k in _items.size():
		if k != index:
			_bubble_free[k] = true
			_swim[k]["away_to"] = 1.0
			create_tween().tween_property(_items[k], "modulate:a", 0.0, 0.4)
	# It turns to the hook, nibbles twice, then the float goes under.
	_hooked = fish
	_swim[index]["sway"] = 1.5
	var to_hook := _hook - fish.position
	create_tween().tween_property(fish, "rotation:y", fish.rotation.y + angle_difference(fish.rotation.y, atan2(to_hook.x, to_hook.z)), 0.2)
	var mouth := Vector3(_hook.x, DEEP + 0.05, _hook.z) - Vector3(to_hook.x, 0.0, to_hook.z).normalized() * 0.72
	var bite := create_tween()
	bite.tween_property(fish, "position", mouth, 0.32).set_trans(Tween.TRANS_SINE)
	for k in 2:
		bite.tween_callback(func() -> void:
			splash(_hook, 0.22)
			_sound("nibble"))
		bite.tween_property(self, "_float_dip", 0.10, 0.08)
		bite.tween_property(self, "_float_dip", 0.0, 0.10)
	bite.tween_callback(func() -> void:
		splash(_hook, 0.85)
		_sound("splash_small")
		AudioManager.play_coin_sound()
		_bend_to = 0.30
		_face("surprised", 1.0))
	bite.tween_property(self, "_float_dip", 0.42, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	bite.tween_callback(_arm_pull.bind(fish))


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	_face("think", 1.6)
	if index < _swim.size():
		var one := _swim[index]
		var fish := _things[index]
		if is_instance_valid(fish):
			# It sniffs, shakes its head and is off for a while.
			var turn := fish.rotation.y
			var no := create_tween()
			for side: float in [0.30, -0.30, 0.22, 0.0]:
				no.tween_property(fish, "rotation:y", turn + side, 0.10).set_trans(Tween.TRANS_SINE)
			no.tween_callback(func() -> void:
				if is_instance_valid(fish):
					splash(fish.position, 0.5)
					_sound("splash_small")
				one["hold"] = false
				one["dip"] = 0.35
				one["away_to"] = 1.0)
			get_tree().create_timer(2.6).timeout.connect(func() -> void: one["away_to"] = 0.0 if not one["caught"] and not _round_locked else one["away_to"])
	# The line comes back up; row again when ready.
	var up := create_tween()
	up.tween_interval(0.5)
	up.tween_property(self, "_hook_down", 0.0, 0.35)
	up.tween_callback(_arm_row)


func _face(face: String, seconds: float) -> void:
	if _hero == null or not _hero.has_method("set_face"):
		return
	_hero.call("set_face", face)
	get_tree().create_timer(seconds).timeout.connect(func() -> void:
		if is_instance_valid(_hero) and _hero.get("_forced_face") == face:
			_hero.call("set_face", ""))


# =============================================================================
# 3 Pull the rod up: the fish leaps into the child's hands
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
	# The rod bends more as the finger pulls; the fish struggles.
	var f := clampf((screen_at(_rod_tip.global_position).y - pos.y) / 200.0, 0.0, 1.0)
	_rod.rotation.z = lerpf(ROD_LEAN, ROD_LEAN + 0.35, f)
	_bend_to = lerpf(0.30, 0.48, f)
	if is_instance_valid(fish):
		fish.rotation.z = 0.3 * sin(_clock * 20.0)


func _pulled(fish: Node3D) -> void:
	_bend_to = 0.05
	_bend = -0.22   # it springs back
	_float_dip = 0.0
	create_tween().tween_property(_rod, "rotation:z", ROD_LEAN, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if not is_instance_valid(fish):
		_round_done()
		return
	_face("happy", 4.0)
	splash(fish.position, 1.5)
	_sound("splash")
	var start := fish.position
	var index := _things.find(fish)
	if index >= 0:
		_swim[index]["sway"] = 2.4
	var leap := create_tween()
	leap.tween_method(_leap_step.bind(fish, start), 0.0, 1.0, 0.95)
	leap.tween_callback(_in_the_hands.bind(fish, index))
	leap.tween_callback(func() -> void:
		_hooked = null
		_hook_down = 0.0)
	leap.tween_interval(1.30)
	leap.tween_method(_to_basket.bind(fish), 0.0, 1.0, 0.42)
	leap.tween_callback(_land_in_basket.bind(fish))
	leap.tween_interval(0.35)
	leap.tween_callback(_round_done)


func _pride() -> Vector3:
	return _boat.global_transform * (PRIDE + Vector3(0.0, 0.07 * absf(sin(_clock * 7.0)), 0.0))


func _leap_step(f: float, fish: Node3D, start: Vector3) -> void:
	if not is_instance_valid(fish):
		return
	# Up out of the water, a turn in the air, and down into two small hands.
	var to := _pride()
	var p := start.lerp(to, f * f * (3.0 - 2.0 * f))
	p.y = lerpf(start.y, to.y, f) + sin(f * PI) * 2.3
	fish.position = p
	fish.rotation.x = -TAU * smoothstep(0.05, 0.95, f)
	fish.rotation.z = 0.0
	fish.rotation.y = lerp_angle(fish.rotation.y, PI * 0.5, 0.12)
	fish.scale = Vector3.ONE * lerpf(1.0, 0.72, smoothstep(0.5, 1.0, f))
	_proud = smoothstep(0.35, 0.95, f)
	if f < 0.4:
		_hook = Vector3(p.x, p.y, p.z)
		_hook_down = 1.0
	else:
		_hook_down = maxf(0.0, _hook_down - 0.08)
	if randf() < 0.75:
		_pond.call("_drop", p + Vector3(randf_range(-0.4, 0.4), -0.1, 0.0), Vector3(randf_range(-0.5, 0.5), 0.2, 0.2), 1.0, randf_range(0.04, 0.075), Color(0.90, 0.98, 1.0))


## Caught! Held up high with its letter; Doel flies round, the boat rocks.
func _in_the_hands(fish: Node3D, index: int) -> void:
	_caught += 1
	AudioManager.play_coin_sound()
	if is_instance_valid(fish):
		fish.rotation = Vector3(0.0, PI * 0.5, 0.0)
	_held_letter = index
	if index >= 0 and index < _items.size():
		_arts[index].open = 0.0
		_items[index].scale = Vector2(0.5, 0.5)
		create_tween().tween_property(_items[index], "scale", Vector2(1.12, 1.12), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pond.call("sparkle", _pride() + Vector3(0.0, 0.3, 0.0), 26)
	_pond.call("ring", _boat.position, 2.4, 1.6)
	_pond.call("rejoice", _boat.position)
	var dip := create_tween()
	dip.tween_property(_boat, "position:y", -0.09, 0.12)
	dip.tween_property(_boat, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	# The camera leans in to look, and back.
	var at := _boat.position
	var lean := create_tween()
	lean.tween_method(func(k: float) -> void: _pond.call("lean_in", k, at), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	lean.tween_interval(0.80)
	lean.tween_method(func(k: float) -> void: _pond.call("lean_in", k, at), 1.0, 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _to_basket(f: float, fish: Node3D) -> void:
	if not is_instance_valid(fish):
		return
	_proud = 1.0 - smoothstep(0.2, 1.0, f)
	if _held_letter >= 0 and _held_letter < _items.size():
		_items[_held_letter].modulate.a = 1.0 - f
	var from := _pride()
	var to := _basket.global_position + Vector3(0.0, 0.35, 0.0)
	fish.position = from.lerp(to, f) + Vector3(0.0, 0.55 * sin(PI * f), 0.0)
	fish.rotation.x = 1.3 * f
	fish.scale = Vector3.ONE * lerpf(0.72, 0.30, f)


func _land_in_basket(fish: Node3D) -> void:
	_held_letter = -1
	_proud = 0.0
	_pond.call("sparkle", _basket.global_position + Vector3(0, 0.5, 0), 8)
	_sound("plop")
	if not is_instance_valid(fish):
		return
	fish.visible = false
	var keep := Node3D.new()
	_boat.add_child(keep)
	_fish_model(int(fish.get_meta("pick", 0)), keep, 0.26)
	var n := _basket_fish.size()
	keep.position = _basket.position + Vector3(0.09 * cos(float(n) * 2.4), 0.30 + 0.02 * float(n % 3), 0.09 * sin(float(n) * 2.4))
	keep.rotation = Vector3(-PI * 0.5 + 0.35 * sin(float(n) * 1.7), float(n) * 1.3, 0.0)
	_basket_fish.append(keep)


# =============================================================================
# Every frame: fish swim, the boat glides with a wake, the line hangs
# =============================================================================

func _process(delta: float) -> void:
	_swim_fish(delta)
	_move_boat(delta)
	_tick_rod(delta)
	super._process(delta)
	for i in _items.size():
		if _shown < 1.0 and is_instance_valid(_items[i]):
			_items[i].modulate.a = _shown
	if _held_letter >= 0 and _held_letter < _items.size() and is_instance_valid(_items[_held_letter]):
		var item := _items[_held_letter]
		var at := screen_at(_pride() + Vector3(0.0, 0.62, 0.0)) - Vector2(83, 150)
		item.position = Vector2(clampf(at.x, 20.0, BASE_SIZE.x - 190.0), clampf(at.y, 126.0, BASE_SIZE.y - 190.0))
		if _proud > 0.99:
			item.modulate.a = 1.0
	_draw_line()


func _move_boat(delta: float) -> void:
	if _boat == null:
		return
	var before := _boat.position
	_boat.position = _boat.position.lerp(Vector3(_boat_target.x, _boat.position.y, _boat_target.z), minf(1.0, delta * (4.0 if _rowing else 6.0)))
	var moved := Vector2(_boat.position.x - before.x, _boat.position.z - before.z)
	var speed := moved.length() / maxf(delta, 0.001)
	_boat.rotation.z = 0.035 * sin(_clock * 1.6) + 0.05 * _proud * sin(_clock * 7.0)
	_boat.rotation.x = 0.03 * sin(_clock * 1.15 + 0.6)
	if speed > 0.4:
		_boat.rotation.y = lerp_angle(_boat.rotation.y, atan2(-moved.y, moved.x) * 0.25, delta * 3.0)
		_wake_wait -= delta
		if _wake_wait <= 0.0:
			_wake_wait = 0.16
			_pond.call("ring", Vector3(before.x - moved.normalized().x * 1.1, 0.0, before.z - moved.normalized().y * 1.1), 0.75, 1.1)
	_boat_shade.position = Vector3(_boat.position.x + 0.1, WATER + 0.006, _boat.position.z - 0.12)
	_boat_shade.rotation.y = _boat.rotation.y
	# Lily pads rock when the boat comes close.
	for pad: Node3D in _pond.get("lilies"):
		var home: Vector3 = pad.get_meta("home")
		var near := clampf(1.0 - Vector2(home.x - _boat.position.x, home.z - _boat.position.z).length() / 2.8, 0.0, 1.0)
		pad.position.y = home.y + near * 0.05 * sin(_clock * 6.0) + 0.008 * sin(_clock * 1.3 + home.x)
		pad.rotation.z = near * 0.12 * sin(_clock * 5.0)


func _swim_fish(delta: float) -> void:
	for i in _things.size():
		if i >= _swim.size() or not is_instance_valid(_things[i]):
			continue
		var entry: Dictionary = _swim[i]
		var thing := _things[i]
		var look: ShaderMaterial = (thing.get_meta("body") as Node3D).get_meta("look")
		var turning := 0.0
		if not bool(entry["caught"]) and not bool(entry["hold"]):
			entry["away"] = move_toward(float(entry["away"]), float(entry["away_to"]), delta * (1.6 if float(entry["away_to"]) > 0.5 else 0.7))
			var gone := smoothstep(0.0, 1.0, float(entry["away"]))
			var phase: float = _clock * float(entry["speed"]) + float(entry["phase"])
			var side := signf(float(entry["x"]) - _boat.position.x + 0.01)
			var pos := Vector3(float(entry["x"]) + cos(phase) * float(entry["rx"]) + gone * side * 0.9, DEEP + 0.04 * sin(phase * 2.3), float(entry["z"]) + sin(phase) * float(entry["rz"]) - gone * 0.9)
			entry["dip"] = move_toward(float(entry["dip"]), 0.30 * gone, delta * 0.5)
			pos.y -= float(entry["dip"])
			var way := pos - thing.position
			thing.position = thing.position.lerp(pos, minf(1.0, delta * 6.0))
			var ahead := Vector2(-sin(phase) * float(entry["rx"]), cos(phase) * float(entry["rz"]))
			if Vector2(way.x, way.z).length() > 0.25:
				ahead = Vector2(way.x, way.z)
			var before := thing.rotation.y
			thing.rotation.y = lerp_angle(before, atan2(ahead.x, ahead.y), minf(1.0, delta * 4.0))
			turning = angle_difference(before, thing.rotation.y) / maxf(delta, 0.001)
			# Now and then a back stirs the surface.
			entry["ring"] = float(entry["ring"]) - delta
			if float(entry["ring"]) <= 0.0:
				entry["ring"] = randf_range(2.6, 6.0)
				_pond.call("ring", thing.position, 0.55, 1.6)
		entry["beat"] = float(entry["beat"]) + delta * (5.5 + 5.0 * float(entry["sway"]) * float(entry["sway"]) + 6.0 * absf(float(entry["away_to"]) - float(entry["away"])))
		look.set_shader_parameter("beat", entry["beat"])
		look.set_shader_parameter("sway", entry["sway"])
		look.set_shader_parameter("bend", clampf(-turning * 0.22, -0.55, 0.55))


## The rod springs to its bend; hands go from the rod to the catch and back.
func _tick_rod(delta: float) -> void:
	var pull := _bend_to + (0.05 * sin(_clock * 17.0) if _bend_to > 0.2 else 0.0)
	_bend = lerpf(_bend, pull, 1.0 - exp(-9.0 * delta))
	_rod_look.set_shader_parameter("bend", _bend)
	_rod_tip.position = Vector3(_bend, 1.0 - 0.45 * _bend * _bend, 0.0) * ROD_LONG
	if _bend_to > 0.2 and randf() < delta * 5.0:
		_pond.call("ring", _hook, 0.6, 0.9)
	if _hero:
		_hero.rotation.y = lerp_angle(HERO_TURN, HERO_PROUD, _proud)
		_hero.position.y = HERO_AT.y + 0.05 * _proud * absf(sin(_clock * 7.0))
		for i in _hands.size():
			_hands[i].global_position = _grips[i].global_position.lerp(_palms[i].global_position + Vector3(0.0, 0.07 * absf(sin(_clock * 7.0)), 0.0), _proud)
		if _hold:
			_hold.set("lean", lerpf(0.10 - 0.55 * clampf(_bend - 0.10, 0.0, 0.5), -0.04, _proud))
	if _proud > 0.98 and _held_letter >= 0 and _held_letter < _things.size() and is_instance_valid(_things[_held_letter]):
		_things[_held_letter].position = _pride()
		_things[_held_letter].rotation.z = 0.10 * sin(_clock * 9.0)


## The line runs from the rod's tip to the float, which rides on the water (or
## swings under the tip), and from there down to the hook.
func _draw_line() -> void:
	_line_mesh.clear_surfaces()
	if _rod_tip == null or not is_instance_valid(_rod_tip) or not _rod_tip.is_inside_tree():
		return
	var tip := _rod_tip.global_position
	var rest := tip + Vector3(0.05 * sin(_clock * 1.7), -0.85, 0.04 * sin(_clock * 1.3))
	var down := clampf(_hook_down, 0.0, 1.0)
	var on_water := Vector3(_hook.x, maxf(_hook.y, WATER + 0.02 * sin(_clock * 2.4)) - _float_dip, _hook.z)
	var end := rest.lerp(on_water, down)
	_float.position = end
	_float.rotation.z = 0.12 * sin(_clock * 2.1) * down
	_line_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var eye: Vector3 = stage.camera.position
	var slack := 0.22 * (1.0 - down * 0.4) * (1.0 - clampf((_bend - 0.10) * 5.0, 0.0, 1.0))
	var top := end + Vector3(0.0, 0.22, 0.0)
	for k in 15:
		var f := float(k) / 13.0
		var p := tip.lerp(top, minf(f, 1.0)) - Vector3(0.0, sin(minf(f, 1.0) * PI) * slack, 0.0)
		if k == 14:
			p = end + Vector3(0.0, -0.40, 0.0)
		var side := (top - tip).cross(eye - p).normalized() * 0.0085
		_line_mesh.surface_add_vertex(p + side)
		_line_mesh.surface_add_vertex(p - side)
	_line_mesh.surface_end()


## The pond draws all splashes at once (see PondStage).
func splash(at: Vector3, s: float = 1.0) -> void:
	_pond.call("splash", at, s)


func _restart() -> void:
	_caught = 0
	for fish in _basket_fish:
		if is_instance_valid(fish):
			fish.queue_free()
	_basket_fish.clear()
	_boat_target = BOAT_HOME
	super._restart()
