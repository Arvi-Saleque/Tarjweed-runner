extends "res://scripts/learning/activities/place_activity.gd"
## মাছ ধরা (fishing) - a village pond in 3D (see PondStage): the child's own hero
## sits on a bamboo deck with a rod, Doel beside. Big bright fish swim by, each
## with a letter on a golden medallion on its side. The medallion always faces the
## child and stands upright, whichever way the fish turns, and nothing is ever
## drawn over it; a letter never keeps a colour or a kind of fish. A letter plays:
##   1. Cast: the child touches the fish they think it is (or draws the float over
##      to it); the rod swings that way and the float drops beside its mouth.
##   2. Bite: the right fish nibbles, takes the hook, the float goes under and the
##      rod bends. A wrong fish sniffs, shakes its head and swims off for a while;
##      the line comes back up (a mistake, never a punishment).
##   3. Out: the fish leaps from the water into the child's hands, is held up high
##      with its letter while Doel flies round for joy, and goes into the basket.
## Letting the float go over empty water is a hand slip, not a mistake: it plops in
## and comes back. Nothing is lost and nothing is timed.

const PondStage = preload("res://scripts/learning/activities/pond_stage.gd")
const RiderHold = preload("res://scripts/adventure/rider_hold.gd")
const SOUNDS := "res://assets/Audio/Gameplay/pond/%s.ogg"
const WATER := PondStage.WATER_Y
## Where the fish swim: [x, z] for two, three, four and five of them, and their size.
const LANES := {2: [[0.7, 0.5], [3.9, 0.2]], 3: [[-0.25, 0.8], [2.3, -0.9], [4.25, 0.75]], 4: [[-0.5, 0.7], [1.45, -1.9], [3.0, 0.75], [5.1, -1.5]], 5: [[-0.9, 0.7], [0.7, -2.1], [2.2, 0.8], [3.9, -2.0], [5.4, 0.5]]}
const FISH_SIZE := {2: 1.32, 3: 1.26, 4: 1.02, 5: 0.92}
## Half in the water: the backs shine in the sun.
const FLOAT_UP := 0.12
## The bamboo deck, and the child on it (the seat carries hero, rod and catch).
const DECK := Vector3(-4.55, WATER, 1.45)
const DECK_TOP := 0.60
const SEAT := Vector3(-3.72, WATER + DECK_TOP - 0.02, 1.20)
const SEAT_SIZE := 1.52
const HERO_SIZE := 1.32
const HERO_AT := Vector3(0.0, 0.0, 0.0)
## The hero looks along the rod, a little toward the camera; with a catch, at the camera.
const HERO_TURN := PI * 0.5 - 0.62
const HERO_PROUD := 0.18
const ROD_AT := Vector3(0.14, 0.36, 0.16)
const ROD_LONG := 1.72
const ROD_LEAN := -1.0
## Where a catch is held up (on the seat).
const PRIDE := Vector3(0.10, 1.36, 0.12)

var _caught: int = 0
var _swim: Array[Dictionary] = []
var _pond: Node3D
var _seat: Node3D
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
var _line_mesh: ImmediateMesh
var _float: Node3D
var _float_dip: float = 0.0          # how far the float is pulled under
var _hook: Vector3 = Vector3.ZERO    # where the hook hangs
var _hook_down: float = 0.0          # 0 up at the tip, 1 in the water
var _yaw: float = 0.0                # the rod swings to the fish that was picked
var _yaw_to: float = 0.0
var _reach: float = 0.0              # and leans out for a far one
var _reach_to: float = 0.0
var _float_home: Vector3 = Vector3.ZERO   # where the float hangs in the water while it waits
var _basket_fish: Array[Node3D] = []
var _hooked: Node3D
var _casting: bool = false


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মাছ ধরা"
	if not mission_mode:
		rounds_total = 6
	_held_top = 128.0   # over the child, beside the ribbon
	super._ready()


func _sound(name: String, pitch: float = 0.06) -> void:
	AudioManager.play_sfx(load(SOUNDS % name), pitch)


# =============================================================================
# The place and the deck
# =============================================================================

func _setup_stage() -> void:
	_pond = PondStage.build(stage)
	place = _pond
	var life: Node3D = _pond.get("life")
	life.call("add", "fish", Vector3(-0.8, 0.0, -4.4), "leap", {"size": 1.0, "high": 0.8, "every": [9.0, 17.0], "wait": 6.0,
		"spots": [[Vector3(-1.2, WATER, -4.6), Vector3(0.2, WATER, -4.4)], [Vector3(4.8, WATER, -4.3), Vector3(5.8, WATER, -3.7)]]})
	for one: Dictionary in life.get("list"):
		if one["kind"] == "fish":
			one["splash"] = func(at: Vector3) -> void: _pond.call("splash", at, 0.45)
	_pond.call("put", "bamboo_deck", DECK, 1.0, 0.10)
	_seat = Node3D.new()
	_seat.name = "Seat"
	_seat.position = SEAT
	_seat.scale = Vector3.ONE * SEAT_SIZE
	stage.world.add_child(_seat)
	_basket = _pond.call("put", "fish_basket", Vector3(-5.35, WATER + DECK_TOP, 0.75), 0.95, 0.4) as Node3D
	_make_rod()
	_seat_hero()
	_float_home = Vector3(-1.75, WATER, 0.75)


func _make_rod() -> void:
	_rod = Node3D.new()
	_rod.position = ROD_AT
	_rod.rotation.z = ROD_LEAN
	_seat.add_child(_rod)
	var cane := MeshInstance3D.new()
	cane.mesh = PondStage.model("rod", PondStage.DIR)
	cane.scale = Vector3.ONE * ROD_LONG
	cane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# It bends like a bow, most at its tip (the same curve as _tick_rod's).
	_rod_look = PondStage.made("""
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
	(_float as MeshInstance3D).mesh = PondStage.model("bobber", PondStage.DIR)
	(_float as MeshInstance3D).material_override = PondStage.plain()
	(_float as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(_float)


func _seat_hero() -> void:
	_hero = MaktabStage.make_hero("MaktabListen")
	if _hero == null:
		return
	_hero.position = HERO_AT
	_hero.rotation.y = HERO_TURN
	_hero.scale = Vector3.ONE * HERO_SIZE
	_seat.add_child(_hero)
	for x: float in [1.0, -1.0]:
		var palm := Node3D.new()
		palm.position = PRIDE + Vector3(0.25 * x, -0.13, 0.13)
		_seat.add_child(palm)
		_palms.append(palm)
		var hand := Node3D.new()
		_seat.add_child(hand)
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
	var lanes: Array = LANES[clampi(count, 2, 5)]
	var lane := Vector2(lanes[index % lanes.size()][0], lanes[index % lanes.size()][1])
	var big: float = FISH_SIZE[clampi(count, 2, 5)]
	var holder := Node3D.new()
	stage.world.add_child(holder)
	# Which fish carries which letter changes every round.
	var pick := index + _round * 2 + _shift
	holder.set_meta("pick", pick)
	holder.set_meta("body", _fish_model(pick, holder, big))
	holder.set_meta("long", big * float(PondStage.LONG))
	_swim.append({"x": lane.x, "z": lane.y, "rx": 0.34, "rz": 0.12,
		"speed": 0.46 + 0.07 * float(index), "phase": randf() * TAU, "caught": false, "dip": 0.0, "hold": false,
		"beat": randf() * TAU, "sway": 1.0, "away": 0.0, "away_to": 0.0, "ring": randf_range(0.6, 2.0), "way": 1.0 if randf() < 0.5 else -1.0})
	holder.position = Vector3(lane.x, WATER - 0.8, lane.y)
	holder.rotation.y = PI * 0.5 * float(_swim[-1]["way"])
	holder.scale = Vector3.ONE * 0.2
	create_tween().tween_property(holder, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	splash(Vector3(lane.x, WATER, lane.y), 0.5)
	return holder


var _shift: int = randi() % 5


# =============================================================================
# The letters: medallions on the fish
# =============================================================================

func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0.0, 0.04, 0.0)


## A little smaller than elsewhere, so that the fish itself is seen (its whole body can be tapped).
func _item_size() -> Vector2:
	return Vector2(160, 160)


func _letter_spot() -> Vector2:
	return Vector2(80, 79)


## (It lies on the fish: no little bubbles lead to it.)
func _bubble_root(index: int) -> Vector3:
	return _bubble_lift(index)


func _start_round(question: Dictionary) -> void:
	_swim.clear()
	_hooked = null
	_casting = false
	_hook = _float_home
	_hook_down = 0.0
	_float_dip = 0.0
	_bend_to = 0.05
	_yaw_to = 0.0
	_reach_to = 0.0
	super._start_round(question)
	_arm_cast.call_deferred()


# =============================================================================
# 1 Cast to a fish
# =============================================================================

func _arm_cast() -> void:
	if _round_locked or not is_inside_tree() or gesture == null:
		return
	_yaw_to = 0.0
	_reach_to = 0.0
	_hook = _float_home
	create_tween().tween_property(self, "_hook_down", 1.0, 0.35)
	gesture.call("start_aim", _float_screen, _fish_goals, _on_row_release, _on_row_move, "grab", Color("FFC94A"))


func _float_screen() -> Vector2:
	return screen_at(_float_home + Vector3(0.0, 0.1, 0.0))


## Each fish can be chosen at its body or at its letter.
func _fish_goals() -> Array[Rect2]:
	var bubbles := bubble_rects()
	var out: Array[Rect2] = []
	for i in bubbles.size():
		if i >= _things.size() or not is_instance_valid(_things[i]) or bubbles[i].position.x < -9000.0:
			out.append(Rect2(-9999, -9999, 1, 1))
			continue
		out.append(bubbles[i].merge(rect_at(_things[i].position, 200.0)))
	return out


func _on_row_move(pos: Vector2) -> void:
	_hook = _on_the_water(stage.call("ground_point", pos, WATER))
	_turn_to(_hook)


func _on_the_water(p: Vector3) -> Vector3:
	return Vector3(clampf(p.x, -2.1, 6.4), WATER, clampf(p.z, -3.6, 2.2))


## The rod (and the child with it) turns to a place on the water.
func _turn_to(at: Vector3) -> void:
	var way := at - _seat.position
	_yaw_to = clampf(atan2(-way.z, way.x), -0.6, 0.8)
	_reach_to = clampf((Vector2(way.x, way.z).length() - 3.0) / 6.0, 0.0, 1.0)


## The float was let go: over a fish (index), or over empty water (-1).
func _on_row_release(index: int) -> void:
	if _casting:
		return
	if index < 0:
		# Empty water: the float plops in and comes back. A hand slip.
		# (The task stays on, so the child can simply try again.)
		splash(_hook, 0.4)
		_sound("plop")
		var back := create_tween()
		back.tween_interval(0.7)
		back.tween_callback(func() -> void:
			if not _casting and not _round_locked:
				_yaw_to = 0.0
				_reach_to = 0.0)
		back.tween_method(func(f: float) -> void:
			if not _casting and not _round_locked:
				_hook = _hook.lerp(_float_home, f), 0.0, 1.0, 0.4)
		return
	if index >= _things.size() or not is_instance_valid(_things[index]):
		_arm_cast()
		return
	if _too_early():
		return  # before the letter was heard: the child can simply touch it again
	# The fish waits, the rod swings over, the float flies out; then the fish decides.
	gesture.call("stop")
	_casting = true
	_swim[index]["hold"] = true
	var fish := _things[index]
	var at := _mouth(index) + Vector3(0.30 * float(_swim[index]["way"]), 0.0, 0.10)
	at.y = WATER
	_turn_to(at)
	_bend_to = -0.16   # the rod goes back ...
	var from := _hook
	var cast := create_tween()
	cast.tween_property(self, "_hook_down", 0.0, 0.16)
	cast.tween_callback(func() -> void:
		_bend = 0.18       # ... and forward
		_bend_to = 0.05
		_sound("nibble"))
	cast.tween_method(_fly_out.bind(from, at), 0.0, 1.0, 0.42)
	cast.tween_callback(func() -> void:
		_hook = at
		splash(at, 0.4)
		_sound("plop"))
	cast.tween_interval(0.22)
	cast.tween_callback(func() -> void:
		_casting = false
		if is_instance_valid(fish):
			_on_item_pressed(index)
		else:
			_arm_cast())


## The float on its way: a bow through the air from the rod's tip.
func _fly_out(f: float, _from: Vector3, to: Vector3) -> void:
	_hook = _rod_tip.global_position.lerp(to, f) + Vector3(0.0, 1.1 * sin(PI * f), 0.0)
	_hook_down = 1.0


## Where a fish's mouth is, at the surface.
func _mouth(index: int) -> Vector3:
	var fish := _things[index]
	return fish.position + Vector3(float(_swim[index]["way"]) * float(fish.get_meta("long")) * 0.5, 0.0, 0.0)


# =============================================================================
# 2 Bite (right) or sniff (wrong)
# =============================================================================

func _on_right(index: int) -> void:
	_swim[index]["caught"] = true
	var fish := _things[index]
	create_tween().tween_property(_arts[index], "open", 0.5, 0.25)
	# The others make room for the catch.
	_clear_others(index)
	for k in _swim.size():
		if k != index:
			_swim[k]["away_to"] = 1.0
	# It nibbles twice, then the float goes under.
	_hooked = fish
	_swim[index]["sway"] = 1.5
	var way := float(_swim[index]["way"])
	var near := Vector3(_hook.x - way * float(fish.get_meta("long")) * 0.52, fish.position.y, _hook.z - 0.06)
	var bite := create_tween()
	bite.tween_property(fish, "position", near, 0.25).set_trans(Tween.TRANS_SINE)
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
		_bend_to = 0.34
		_face("surprised", 1.0))
	bite.tween_property(self, "_float_dip", 0.42, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# It pulls, the rod bends, the child leans back ...
	bite.tween_method(func(f: float) -> void:
		_reach_to = -0.55 * f
		_bend_to = 0.34 + 0.14 * f
		if is_instance_valid(fish):
			fish.rotation.z = 0.16 * sin(_clock * 22.0) * f, 0.0, 1.0, 0.5)
	bite.tween_callback(_pulled.bind(fish))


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
					splash(Vector3(fish.position.x, WATER, fish.position.z), 0.5)
					_sound("splash_small")
				one["hold"] = false
				one["dip"] = 0.35
				one["away_to"] = 1.0)
			get_tree().create_timer(2.6).timeout.connect(func() -> void: one["away_to"] = 0.0 if not one["caught"] and not _round_locked else one["away_to"])
	# The line comes back up; row again when ready.
	var up := create_tween()
	up.tween_interval(0.5)
	up.tween_property(self, "_hook_down", 0.0, 0.35)
	up.tween_callback(_arm_cast)


func _face(face: String, seconds: float) -> void:
	if _hero == null or not _hero.has_method("set_face"):
		return
	_hero.call("set_face", face)
	get_tree().create_timer(seconds).timeout.connect(func() -> void:
		if is_instance_valid(_hero) and _hero.get("_forced_face") == face:
			_hero.call("set_face", ""))


# =============================================================================
# 3 Out: the fish leaps into the child's hands
# =============================================================================

func _pulled(fish: Node3D) -> void:
	_bend_to = 0.05
	_bend = -0.22   # it springs back
	_float_dip = 0.0
	_reach_to = 0.0
	_yaw_to = 0.0
	if not is_instance_valid(fish):
		_round_done()
		return
	_face("happy", 4.0)
	splash(Vector3(fish.position.x, WATER, fish.position.z), 1.7)
	sparkle(fish.position + Vector3(0.0, 0.5, 0.3), Color.WHITE, 14)
	_sound("splash")
	var start := fish.position
	var index := _things.find(fish)
	if index >= 0:
		_swim[index]["sway"] = 2.4
		_bubble_free[index] = true
		create_tween().tween_property(_items[index], "modulate:a", 0.0, 0.16)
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
	return _seat.global_transform * (PRIDE + Vector3(0.0, 0.07 * absf(sin(_clock * 7.0)), 0.0))


func _leap_step(f: float, fish: Node3D, start: Vector3) -> void:
	if not is_instance_valid(fish):
		return
	# Up out of the water, a turn in the air, and down into two small hands.
	var to := _pride()
	var p := start.lerp(to, f * f * (3.0 - 2.0 * f))
	p.y = lerpf(start.y, to.y, f) + sin(f * PI) * 1.5
	fish.position = p
	fish.rotation.x = -TAU * smoothstep(0.05, 0.95, f)
	fish.rotation.z = 0.0
	fish.rotation.y = lerp_angle(fish.rotation.y, PI * 0.5, 0.12)
	fish.scale = Vector3.ONE * lerpf(1.0, 0.62, smoothstep(0.4, 1.0, f))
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
	_show_letter(index, func() -> Vector3: return _pride() + Vector3(0.0, 1.15, 0.0))
	_pond.call("sparkle", _pride() + Vector3(0.0, 0.3, 0.0), 26)
	_pond.call("rejoice", _seat.position + Vector3(0.4, 0.4, 0.2))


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
	fish.scale = Vector3.ONE * lerpf(0.62, 0.20, f)


func _land_in_basket(fish: Node3D) -> void:
	_held_letter = -1
	_proud = 0.0
	_pond.call("sparkle", _basket.global_position + Vector3(0, 0.5, 0), 8)
	_sound("plop")
	if not is_instance_valid(fish):
		return
	fish.visible = false
	var keep := Node3D.new()
	stage.world.add_child(keep)
	_fish_model(int(fish.get_meta("pick", 0)), keep, 0.24)
	var n := _basket_fish.size()
	keep.position = _basket.position + Vector3(0.13 * cos(float(n) * 2.4), 0.42 + 0.03 * float(n % 3), 0.13 * sin(float(n) * 2.4))
	keep.rotation = Vector3(-PI * 0.5 + 0.35 * sin(float(n) * 1.7), float(n) * 1.3, 0.0)
	_basket_fish.append(keep)


# =============================================================================
# Every frame: fish swim, the rod turns, the line hangs
# =============================================================================

func _process(delta: float) -> void:
	_swim_fish(delta)
	_tick_rod(delta)
	super._process(delta)
	_draw_line()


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
			var pos := Vector3(float(entry["x"]) + cos(phase) * float(entry["rx"]) + gone * 0.7 * signf(float(entry["x"]) - 1.5), WATER + FLOAT_UP + 0.045 * sin(_clock * 1.7 + float(entry["phase"])), float(entry["z"]) + sin(phase * 2.0) * float(entry["rz"]) - gone * 0.7)
			entry["dip"] = move_toward(float(entry["dip"]), 0.34 * gone, delta * 0.5)
			pos.y -= float(entry["dip"])
			thing.position = thing.position.lerp(pos, minf(1.0, delta * 5.0))
			# To and fro, its side to the child; it turns round quickly at the ends.
			entry["way"] = -signf(sin(phase) + 0.0001)
			var before := thing.rotation.y
			thing.rotation.y = lerp_angle(before, PI * 0.5 * float(entry["way"]) - 0.20 * cos(phase * 2.0) * float(entry["way"]), minf(1.0, delta * 5.0))
			thing.rotation.z = 0.05 * sin(_clock * 1.3 + float(entry["phase"]))
			turning = angle_difference(before, thing.rotation.y) / maxf(delta, 0.001)
			# A soft ring where it parts the water.
			entry["ring"] = float(entry["ring"]) - delta
			if float(entry["ring"]) <= 0.0:
				entry["ring"] = randf_range(1.1, 2.0)
				_pond.call("ring", Vector3(thing.position.x, WATER, thing.position.z), 1.25, 1.8)
		entry["beat"] = float(entry["beat"]) + delta * (5.5 + 5.0 * float(entry["sway"]) * float(entry["sway"]) + 6.0 * absf(float(entry["away_to"]) - float(entry["away"])))
		look.set_shader_parameter("beat", entry["beat"])
		look.set_shader_parameter("sway", entry["sway"])
		look.set_shader_parameter("bend", clampf(-turning * 0.22, -0.55, 0.55))


## The rod springs to its bend; hands go from the rod to the catch and back.
func _tick_rod(delta: float) -> void:
	_yaw = lerp_angle(_yaw, _yaw_to, 1.0 - exp(-7.0 * delta))
	_reach = lerpf(_reach, _reach_to, 1.0 - exp(-6.0 * delta))
	_rod.rotation = Vector3(0.0, _yaw, ROD_LEAN - 0.20 * _reach)
	var pull := _bend_to + (0.05 * sin(_clock * 17.0) if _bend_to > 0.2 else 0.0)
	_bend = lerpf(_bend, pull, 1.0 - exp(-9.0 * delta))
	_rod_look.set_shader_parameter("bend", _bend)
	_rod_tip.position = Vector3(_bend, 1.0 - 0.45 * _bend * _bend, 0.0) * ROD_LONG
	if _bend_to > 0.2 and randf() < delta * 5.0:
		_pond.call("ring", _hook, 0.6, 0.9)
	if _hero:
		_hero.rotation.y = lerp_angle(HERO_TURN + 0.35 * _yaw, HERO_PROUD, _proud)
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
	var rest := tip + Vector3(0.05 * sin(_clock * 1.7), -0.95, 0.04 * sin(_clock * 1.3))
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
		var side := (top - tip).cross(eye - p).normalized() * 0.0105
		_line_mesh.surface_add_vertex(p + side)
		_line_mesh.surface_add_vertex(p - side)
	_line_mesh.surface_end()


func _restart() -> void:
	_caught = 0
	for fish in _basket_fish:
		if is_instance_valid(fish):
			fish.queue_free()
	_basket_fish.clear()
	super._restart()
