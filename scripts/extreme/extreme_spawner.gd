extends RefCounted
## ExtremeSpawner - plans the Extreme path, one row of hazards at a time,
## so that every row can be passed (no "impossible wall").
##
## Rows are planned in track metres (chunk.position.z, which never changes
## for a chunk) and timed with the run's speed curve: the gap between two
## rows is a gap in SECONDS (1.5 s at the start, 0.72 s at full speed, a
## little more in rain, storm, fog or at night), so faster running never
## means less time to react.
##
## Fairness rules, checked for every row:
##   1. At least one lane can be passed with what this ride can do
##      (runner: jump + slide, bike: hop, car: ramps only, boat: steer).
##   2. That lane can be reached from where the player could be after the
##      last row in the time between them (one lane per 0.5 s, two per
##      0.85 s, the lane change itself takes about a quarter of a second).
##   3. After a row that needs a jump or a slide, the next row is at least
##      1.0 s later (a jump is in the air for about 0.8 s).
##   4. A moving hazard (a truck changing lanes, a boat crossing) never
##      starts or ends in the free lane, never crosses it, and is settled in
##      its lane at least 1.2 s before it reaches the player.
##   5. A car only meets a gap right after a ramp in its free lane.
##
## Rows get denser by phase (see ExtremeMode.PHASE_TIMES); every 16-22 s
## there is a short breather with a power-up and coins.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeProps = preload("res://scripts/extreme/extreme_props.gd")
const HazardScript = preload("res://scripts/extreme/extreme_hazard.gd")
const CoinScript = preload("res://scripts/collectibles/coin.gd")
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const ExtremeTrack = preload("res://scripts/extreme/extreme_track.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")

const LANE_X: Array[float] = [-2.0, 0.0, 2.0]
const FIRST_ROW_DISTANCE := 72.0
const MIN_GAP_AFTER_ACTION := 1.0
const GAP_BY_PHASE: Array[float] = [1.5, 1.25, 1.05, 0.9, 0.8]
const BEND_GAP := 0.62
const BEND_GAP_TOP := 0.5
const PICKUPS: Array[String] = ["nitro", "shield", "magnet", "slowmo"]

## Planner state for the run being played (reset when a new run's first
## chunks come in: a new run's chunks start again at the top of the track).
static var _next_z: float = -FIRST_ROW_DISTANCE
static var _last_chunk_z: float = -INF
static var _last_row_time: float = 0.0
static var _min_next_gap: float = 0.0
static var _passable: Array[int] = [0, 1, 2]
static var _next_rest_time: float = 18.0
static var _bend_rows: Array[int] = []
static var _pickup_cycle: Array[String] = []
static var _rng := RandomNumberGenerator.new()
## Rows planned this run (the check scene reads this).
static var rows_planned: int = 0
## 0..1: how far past two minutes the row being planned is (see pressure_for_time).
static var _pressure: float = 0.0
static var log_rows: bool = false
static var planned: Array[Dictionary] = []
## The check scene sets this so each test run plans the same path again.
static var forced_seed: int = -1
## How many planned rows to keep (the check scene keeps a whole run).
static var keep_rows: int = 400
## The run's seed (shared with the events and the track layout).
static var run_seed: int = 0
static var _pickups_since_shield: int = 0
## The plane: the cells (height * 3 + lane) it could be in after the last
## row (it starts in the middle of the middle height).
static var _free_cells: Array[int] = [4]


static func reset(seed_value: int = -1) -> void:
	_next_z = -FIRST_ROW_DISTANCE
	_last_chunk_z = -INF
	_last_row_time = ExtremeMode.time_offset
	_min_next_gap = 0.0
	_passable = [0, 1, 2]
	_free_cells = [4]
	_next_rest_time = ExtremeMode.time_offset + 16.0
	_bend_rows = []
	_pickup_cycle = []
	rows_planned = 0
	planned.clear()
	_pickups_since_shield = 0
	# The level and ride chosen for this run set the speed curve and rules.
	ExtremeMode.configure()
	if seed_value >= 0:
		run_seed = seed_value
	else:
		_rng.randomize()
		run_seed = _rng.randi() % 1000000
	_rng.seed = run_seed
	var rules: Dictionary = ExtremeMode.rules()
	var rest: Vector2 = rules["rest"]
	_next_rest_time = ExtremeMode.time_offset + minf(16.0, rest.x)
	var ride := ExtremeMode.current_ride()
	ExtremeEvents.reset(run_seed, ride, rules["events"], ExtremeMode.time_offset + 24.0)
	ExtremeTrack.reset(run_seed, ride, ExtremeMode.current_difficulty())


static func abilities(ride: String) -> Dictionary:
	match ride:
		"runner":
			return {"jump": true, "slide": true}
		"bike":
			return {"jump": true, "slide": false}
	return {"jump": false, "slide": false}


static func spawn_for_chunk(chunk: Node3D, chunk_length: float, generator: Node3D) -> void:
	var chunk_start: float = chunk.position.z
	# A new run (or the very first one): its chunks start near the top again.
	if chunk_start >= _last_chunk_z - 0.5:
		reset(forced_seed)
	_last_chunk_z = chunk_start
	var chunk_end: float = chunk_start - chunk_length
	var ride := ExtremeMode.get_ride()
	var guard := 0
	while _next_z > chunk_end and guard < 32:
		guard += 1
		if _next_z > chunk_start:
			# Planned before this chunk existed (should not happen): skip on.
			_next_z = chunk_start - 0.5
		if ride == "plane":
			_plan_plane_row(chunk, chunk_start, generator)
		else:
			_plan_row(chunk, chunk_start, ride, generator)


# =============================================================================
# Planning one row
# =============================================================================

static func _plan_row(chunk: Node3D, chunk_start: float, ride: String, generator: Node3D) -> void:
	var row_z: float = _next_z
	var t: float = ExtremeMode.time_after_distance(ExtremeMode.time_offset, -row_z)
	var speed: float = ExtremeMode.speed_for_time(t)
	var phase: int = ExtremeMode.phase_for_time(t)
	var dt: float = t - _last_row_time
	var reach: Array[int] = _reachable(_passable, dt)
	var local_z: float = row_z - chunk_start
	var can := abilities(ride)

	_pressure = ExtremeMode.pressure_for_time(t)
	var bend_gap: float = maxf(lerpf(BEND_GAP, BEND_GAP_TOP, _pressure), float(ExtremeMode.rules()["min_gap"]) - 0.02)
	var row := {"z": row_z, "t": t, "phase": phase, "type": "", "passable": [], "action": false}
	var event: String = ExtremeEvents.kind_at(t)
	var piece: Dictionary = ExtremeTrack.piece_at(-row_z)
	row["event"] = event
	row["piece"] = str(piece.get("kind", ""))
	var gap_s: float = _gap_for(phase, t)
	var passable: Array[int] = []
	var action := false

	if not _bend_rows.is_empty():
		# Inside a run of bends: the free lane steps across the road.
		var free_lane: int = _bend_rows.pop_front()
		if not reach.has(free_lane):
			free_lane = _closest(reach, free_lane)
		var next_lane: int = free_lane if _bend_rows.is_empty() else _bend_rows[0]
		var bend_dir: int = signi(next_lane - free_lane)
		for lane in 3:
			if lane != free_lane:
				var h := _block(chunk, local_z, lane, _bend_kind(ride), ride, speed)
				h.bend = bend_dir
		passable = [free_lane]
		row["type"] = "bend"
		gap_s = bend_gap if not _bend_rows.is_empty() else maxf(gap_s, 1.0)
		_coins_line(chunk, local_z, free_lane, generator, 3)
	elif t >= _next_rest_time:
		# A breather: a power-up in a lane you can reach, coins around it.
		var lane: int = reach[_rng.randi() % reach.size()]
		_pickup(chunk, local_z, lane, _next_pickup(ride))
		_coins_line(chunk, local_z + speed * 0.6, lane, generator, 4)
		passable = [0, 1, 2]
		row["type"] = "rest"
		gap_s = maxf(gap_s, 1.8)
		# Power-ups (a Shield is a second chance) come less often near the top.
		var rest: Vector2 = ExtremeMode.rules()["rest"]
		_next_rest_time = t + _rng.randf_range(rest.x, rest.y)
	else:
		var type: String = _event_type(event, str(row["piece"]), ride, phase, can, dt)
		if type.is_empty():
			type = _pick_type(ride, phase, can, dt)
		row["type"] = type
		var safe: int = reach[_rng.randi() % reach.size()]
		match type:
			"rush":
				# Traffic rush: two lanes of traffic (one of them often still
				# changing lane far ahead), the third lane free.
				if safe == 1 or _rng.randf() < 0.4:
					for lane in 3:
						if lane != safe:
							_block(chunk, local_z, lane, _traffic_kind(ride), ride, speed)
					passable = [safe]
				else:
					# The far lane has a vehicle moving over from the middle,
					# and a second one right behind it keeps the middle. Only
					# 3 m apart, so the pair is one row to the eye and eats
					# none of the time to the next row.
					var other: int = 2 if safe == 0 else 0
					_moving(chunk, local_z, 1, other, ride, speed)
					_block(chunk, local_z - 3.0, 1, _traffic_kind(ride), ride, speed)
					passable = [safe]
				_coins_line(chunk, local_z, safe, generator, 4)
			"rockfall":
				# Rocks fall onto the road well ahead, each on a red warning
				# mark that is there from the moment the row comes into view.
				var count: int = 2 if (_rng.randf() < 0.55 + _pressure * 0.3) else 1
				var lanes_hit: Array[int] = []
				for lane in 3:
					if lane != safe:
						lanes_hit.append(lane)
				if count == 1:
					lanes_hit = [lanes_hit[_rng.randi() % 2]]
				for lane in lanes_hit:
					_falling_rock(chunk, local_z, lane, ride, speed)
				for lane in 3:
					if not lanes_hit.has(lane):
						passable.append(lane)
				_coins_line(chunk, local_z, safe, generator, 3)
			"flood":
				# Flood water over the road: deep water slows you in one
				# lane, something stuck in the water blocks another.
				_flood_sheet(chunk, local_z, ride)
				var lanes_left: Array[int] = []
				for lane in 3:
					if lane != safe:
						lanes_left.append(lane)
				var blocked: int = lanes_left[_rng.randi() % 2]
				_block(chunk, local_z, blocked, _block_kind(ride, phase), ride, speed)
				for lane in lanes_left:
					if lane != blocked:
						_slow_patch(chunk, local_z, lane, ride, "flood")
						passable.append(lane)
				passable.append(safe)
				_coins_line(chunk, local_z, safe, generator, 3)
			"giant_wave":
				# A giant wave over two lanes: steer to the gap.
				var wave_lanes: Array[int] = []
				if safe == 2 or (safe == 1 and _rng.randf() < 0.5):
					wave_lanes.assign([0, 1])
				else:
					wave_lanes.assign([1, 2])
				if safe == 1:
					safe = 2 if wave_lanes == [0, 1] else 0
					if not reach.has(safe):
						# Cannot get there in time: a single wave instead.
						wave_lanes.assign([0] if safe == 2 else [2])
						safe = 1
				_giant_wave(chunk, local_z, wave_lanes, ride)
				for lane in 3:
					if not wave_lanes.has(lane):
						passable.append(lane)
				_coins_line(chunk, local_z, safe, generator, 3)
			"rapids":
				# Rapids: a fast current in the free lane, rocks in the rest.
				for lane in 3:
					if lane != safe:
						_block(chunk, local_z, lane, "water_rock" if _rng.randf() < 0.7 else "float_log", ride, speed)
				_boost(chunk, local_z + 3.0, safe, ride)
				passable = [safe]
			"bridge_gap":
				# A broken bridge: holes in two lanes, one lane still whole.
				for lane in 3:
					if lane != safe:
						_lane_gap(chunk, local_z, lane, ride, 3.2)
				passable = [safe]
				_coins_line(chunk, local_z + 3.0, safe, generator, 3)
				gap_s = maxf(gap_s, 0.9)
			"pillars":
				# The boat under a bridge: pillars stand in two lanes.
				for lane in 3:
					if lane != safe:
						var pillar := _block(chunk, local_z, lane, "pillar", ride, speed)
						pillar.set("half_depth", 0.7)
				var deck := ExtremeProps.build("bridge_deck", ride, _rng)
				deck.position = Vector3(0.0, 0.0, local_z)
				chunk.add_child(deck)
				passable = [safe]
				_coins_line(chunk, local_z, safe, generator, 3)
			"single":
				var lane: int = _rng.randi() % 3
				if reach.size() == 1 and lane == reach[0]:
					lane = (lane + 1) % 3
				_block(chunk, local_z, lane, _block_kind(ride, phase), ride, speed)
				for l in 3:
					if l != lane:
						passable.append(l)
				_coins_line(chunk, local_z, safe if safe != lane else (lane + 1) % 3, generator, 4)
			"double":
				for lane in 3:
					if lane != safe:
						_block(chunk, local_z, lane, _block_kind(ride, phase), ride, speed)
				passable = [safe]
				_coins_line(chunk, local_z, safe, generator, 4)
				if phase >= 1 and _rng.randf() < 0.25:
					_slow_patch(chunk, local_z - speed * 0.45, safe, ride)
			"jump_wide":
				_wide(chunk, local_z, "low", ride)
				passable = [0, 1, 2]
				action = true
			"slide_wide":
				_wide(chunk, local_z, "high", ride)
				passable = [0, 1, 2]
				action = true
			"gap_wide":
				_wide(chunk, local_z, "gap", ride)
				passable = [0, 1, 2]
				action = true
			"mixed":
				# Two lanes blocked, the free lane has something to jump or
				# slide under.
				for lane in 3:
					if lane != safe:
						_block(chunk, local_z, lane, _block_kind(ride, phase), ride, speed)
				_action_in_lane(chunk, local_z, safe, ride, can)
				passable = [safe]
				action = true
			"moving":
				# Only when the free lane is at the edge, so the moving thing
				# never crosses it.
				if safe == 1:
					safe = 0 if reach.has(0) else 2
					if not reach.has(safe):
						safe = 1
				if safe == 1:
					for lane in [0, 2]:
						_block(chunk, local_z, lane, _block_kind(ride, phase), ride, speed)
					passable = [1]
				else:
					var from_lane: int = 1
					var to_lane: int = 2 if safe == 0 else 0
					if _rng.randf() < 0.5:
						from_lane = to_lane
						to_lane = 1
					_moving(chunk, local_z, from_lane, to_lane, ride, speed)
					passable = [safe, from_lane]
				_coins_line(chunk, local_z, safe, generator, 4)
			"ramp_gap":
				# Car / bike: a ramp in the free lane, then a gap over the
				# whole road. The gap starts a quarter of a second after the
				# ramp, so the jump clears it at any speed.
				_ramp(chunk, local_z, safe, ride)
				var gap_z: float = local_z - 1.3 - speed * 0.25 - 1.8
				var gap := _wide(chunk, gap_z, "gap", ride)
				gap.set_meta("after_ramp", true)
				passable = [safe]
				gap_s = maxf(gap_s, 1.3) + (1.8 + 3.6) / speed
				_coins_arc(chunk, local_z - 1.3, safe, speed, generator)
			"ramp_bonus":
				_ramp(chunk, local_z, safe, ride)
				passable = [0, 1, 2]
				_coins_arc(chunk, local_z - 1.3, safe, speed, generator)
				gap_s = maxf(gap_s, 1.1)
			"narrow":
				# Bike: a bamboo plank bridge over a gap. Boat: a narrow
				# channel between reed banks.
				for lane in 3:
					if lane != safe:
						if ride == "boat":
							_block(chunk, local_z, lane, "bank", ride, speed)
						else:
							_lane_gap(chunk, local_z, lane, ride, 3.0)
				if ride != "boat":
					var plank := ExtremeProps.build("plank", ride, _rng)
					plank.position = Vector3(LANE_X[safe], 0.0, local_z)
					chunk.add_child(plank)
				passable = [safe]
				_coins_line(chunk, local_z + 3.0, safe, generator, 3)
				gap_s = maxf(gap_s, 1.1)
			"bend":
				_start_bends(chunk, local_z, safe, ride)
				passable = [safe]
				gap_s = bend_gap
			"boost":
				for lane in 3:
					if lane != safe and _rng.randf() < 0.7:
						_block(chunk, local_z, lane, _block_kind(ride, phase), ride, speed)
				_boost(chunk, local_z + 2.0, safe, ride)
				passable = [safe]
				for lane in 3:
					if lane != safe and _lane_is_free(chunk, local_z, lane):
						passable.append(lane)
			_:
				passable = [0, 1, 2]

	# Where the player could be after this row: a lane of the row they
	# could pass AND get to in time.
	var after: Array[int] = []
	for lane in passable:
		if reach.has(lane):
			after.append(lane)
	if after.is_empty():
		after = reach.duplicate()
	_passable = after
	row["passable"] = after
	row["action"] = action
	row["reach"] = reach
	row["dt"] = dt
	planned.append(row)
	if planned.size() > keep_rows:
		planned.pop_front()
	rows_planned += 1
	if log_rows:
		print("ROW t=%.1f phase=%d type=%s passable=%s dt=%.2f" % [t, phase, row["type"], str(after), dt])

	_last_row_time = t
	if action:
		gap_s = maxf(gap_s, MIN_GAP_AFTER_ACTION)
	_next_z = row_z - gap_s * ExtremeMode.speed_for_time(t + gap_s * 0.5)


static func _gap_for(phase: int, t: float) -> float:
	var base: float = GAP_BY_PHASE[clampi(phase, 0, GAP_BY_PHASE.size() - 1)]
	# Past two minutes the rows keep closing in until the top level (5 min).
	var p := ExtremeMode.pressure_for_time(t)
	if p > 0.0:
		base = lerpf(0.8, float(ExtremeMode.rules()["min_gap"]), p)
	return base + ExtremeMode.visibility_slack(t) + _rng.randf_range(0.0, lerpf(0.25, 0.06, p))


static func _reachable(from: Array[int], dt: float) -> Array[int]:
	var steps := 0
	if dt >= 0.85:
		steps = 2
	elif dt >= 0.5:
		steps = 1
	var out: Array[int] = []
	for lane in 3:
		for f in from:
			if absi(lane - f) <= steps:
				out.append(lane)
				break
	if out.is_empty():
		out = from.duplicate()
	return out


static func _closest(lanes: Array[int], target: int) -> int:
	var best: int = lanes[0]
	for lane in lanes:
		if absi(lane - target) < absi(best - target):
			best = lane
	return best


static func _pick_type(ride: String, phase: int, can: Dictionary, dt: float) -> String:
	var options: Dictionary = {}
	options["single"] = [6.0, 3.0, 1.5, 1.0, 0.6][phase]
	options["double"] = [1.5, 4.0, 4.0, 4.0, 4.0][phase] + _pressure * 2.0
	options["single"] = float(options["single"]) * (1.0 - _pressure * 0.6)
	var after_action_ok: bool = dt >= MIN_GAP_AFTER_ACTION - 0.01
	if bool(can["jump"]) and after_action_ok:
		options["jump_wide"] = [1.2, 1.2, 1.0, 1.0, 1.0][phase]
		options["gap_wide"] = [0.0, 0.8, 1.0, 1.0, 1.2][phase]
	if bool(can["slide"]) and after_action_ok:
		options["slide_wide"] = [1.0, 1.0, 1.0, 1.0, 1.0][phase]
	if (bool(can["jump"]) or bool(can["slide"])) and phase >= 2 and after_action_ok:
		options["mixed"] = [0.0, 0.0, 1.5, 2.0, 2.5][phase] + _pressure * 1.0
	if phase >= 2:
		options["moving"] = [0.0, 0.0, 1.5, 2.0, 2.2][phase] + _pressure * 1.5
	if ride == "car" or ride == "bike":
		options["ramp_gap"] = [0.0, 0.6, 0.8, 0.9, 1.0][phase] if ride == "car" else [0.0, 0.3, 0.5, 0.5, 0.5][phase]
		options["ramp_bonus"] = [0.3, 0.5, 0.4, 0.3, 0.3][phase]
	if (ride == "bike" or ride == "boat") and phase >= 2:
		options["narrow"] = [0.0, 0.0, 0.8, 1.0, 1.0][phase]
	if phase >= 3:
		options["bend"] = [0.0, 0.0, 0.0, 0.9, 1.1][phase] + _pressure * 0.9
	if ride == "boat" and phase >= 1:
		options["boost"] = [0.0, 0.7, 0.6, 0.5, 0.5][phase]
	# Harder levels mix more: more two-lane walls, lane-changing traffic and
	# rows that need a jump or a slide in the only free lane.
	var combo: float = float(ExtremeMode.rules()["combo"])
	if combo > 0.0:
		options["double"] = float(options["double"]) + combo * 1.5
		if options.has("mixed"):
			options["mixed"] = float(options["mixed"]) + combo * 1.2
		if options.has("moving"):
			options["moving"] = float(options["moving"]) + combo * 1.2
		if options.has("bend"):
			options["bend"] = float(options["bend"]) + combo * 0.5
	var total := 0.0
	for key: String in options:
		total += float(options[key])
	var roll := _rng.randf() * total
	for key: String in options:
		roll -= float(options[key])
		if roll <= 0.0:
			return key
	return "single"


# =============================================================================
# Hazard makers
# =============================================================================

static func _hazard(chunk: Node3D, local_z: float, x: float, kind: String, prop_kind: String, ride: String) -> Node3D:
	var hazard := Node3D.new()
	hazard.set_script(HazardScript)
	hazard.name = "Extreme_%s" % prop_kind
	hazard.set("kind", kind)
	hazard.set("prop_kind", prop_kind)
	hazard.position = Vector3(x, 0.0, local_z)
	if not prop_kind.is_empty():
		hazard.add_child(ExtremeProps.build(prop_kind, ride, _rng))
	chunk.add_child(hazard)
	return hazard


## Half depth (along the path) of a one-lane block by its look.
const BLOCK_DEPTH := {
	"rock": 0.65, "boulder": 0.75, "barrier": 0.3, "cones": 0.55, "traffic": 2.0, "truck": 3.0,
	"rickshaw": 1.2, "cart": 1.9, "boat": 2.0, "float_log": 0.45, "float_tree": 0.9,
	"water_rock": 0.75, "wave": 0.6, "bank": 3.5, "bamboo_wall": 0.4,
	"haystack": 0.9, "log_stack": 0.65, "wood_cart": 1.4, "fence": 0.25,
	"brick_wall": 0.4, "brick_pile": 0.5, "fallen_pillar": 0.45, "ruin_block": 0.45,
	"barrier_wall": 0.35, "pineapple_pile": 0.6, "big_log": 0.45, "hill_rock": 0.75,
	"bamboo_clump": 0.4, "landslide": 0.9, "coral_rock": 0.7, "dinghy": 1.8,
	"balloon": 1.0, "cloud_wall": 0.9, "cloud_tower": 0.8, "peak_low": 0.95, "peak_mid": 0.95,
	"kite": 0.4, "gull_flock": 0.5, "eagle": 0.6, "storm_puff": 0.9, "storm_wall": 0.9,
	"mist_wall": 0.9, "sail_low": 0.8, "sail_mid": 0.8, "ship_low": 1.0, "ship_mid": 1.0,
	"mangrove_low": 0.95, "mangrove_mid": 0.95, "roof_low": 1.0, "roof_mid": 1.0,
	"tower_block": 1.0, "sky_lantern": 0.5, "storm_peak_low": 0.95, "storm_peak_mid": 0.95,
	"fair_stall": 0.55, "fair_bench": 0.3, "mangrove_log": 0.5, "tea_hedge": 0.45,
	"bamboo_fallen": 0.4, "pine_log": 0.45,
	"bus": 2.2, "palm_fallen": 0.45, "guava_boat": 1.6, "houseboat": 1.6, "stone_pile": 0.75,
	"stone_boat": 1.6, "lantern_boat": 1.6,
}


static func _block_kind(ride: String, phase: int) -> String:
	var pool: Array[String] = []
	# A Phase 2 map has its own obstacles (ExtremeMaps); the older maps keep
	# the ride's pool below.
	var own: Array = ExtremeMaps.blocks(ExtremeMaps.current())
	if not own.is_empty() and ride != "plane":
		return str(own[_rng.randi() % own.size()])
	match ride:
		"runner":
			pool = ["rock", "rock", "boulder", "cart"]
			if phase >= 1:
				pool.append("rickshaw")
		"car":
			pool = ["traffic", "traffic", "barrier", "cones"]
			if phase >= 1:
				pool.append("truck")
		"bike":
			pool = ["rock", "boulder", "traffic", "cart"]
		"boat":
			pool = ["water_rock", "float_log", "float_tree", "boat"]
			if phase >= 2:
				pool.append("wave")
		_:
			pool = ["rock"]
	return pool[_rng.randi() % pool.size()]


static func _bend_kind(ride: String) -> String:
	match ride:
		"car":
			return "barrier" if _rng.randf() < 0.6 else "cones"
		"boat":
			# River bends are marked by rocks and floating logs: a long reed
			# bank here would leave too little water to steer between bends.
			return "water_rock" if _rng.randf() < 0.6 else "float_log"
		"bike":
			return "rock"
	return "boulder"


static func _block(chunk: Node3D, local_z: float, lane: int, prop_kind: String, ride: String, _speed: float) -> Node3D:
	var h := _hazard(chunk, local_z, LANE_X[lane], "block", prop_kind, ride)
	h.set("half_depth", float(BLOCK_DEPTH.get(prop_kind, 0.6)))
	h.set("lanes", [lane] as Array[int])
	return h


static func _wide(chunk: Node3D, local_z: float, need: String, ride: String) -> Node3D:
	var prop := ""
	var h: Node3D
	match need:
		"low":
			prop = "log_wide"
			h = _hazard(chunk, local_z, 0.0, "low", prop, ride)
			h.set("height", 0.85)
			h.set("half_depth", 0.38)
		"high":
			prop = "bamboo_low_wide"
			h = _hazard(chunk, local_z, 0.0, "high", prop, ride)
			h.set("height", 1.0)
			h.set("half_depth", 0.28)
		_:
			prop = "broken_bridge" if (ride == "runner" and _rng.randf() < 0.5) else "pit_wide"
			h = _hazard(chunk, local_z, 0.0, "gap", prop, ride)
			h.set("half_depth", 1.8)
	h.set("half_width", 3.2)
	h.set("lanes", [0, 1, 2] as Array[int])
	return h


static func _action_in_lane(chunk: Node3D, local_z: float, lane: int, ride: String, can: Dictionary) -> void:
	var h: Node3D
	if bool(can["slide"]) and _rng.randf() < 0.45:
		h = _hazard(chunk, local_z, LANE_X[lane], "high", "bamboo_low", ride)
		h.set("height", 1.0)
		h.set("half_depth", 0.28)
	elif _rng.randf() < 0.35:
		_lane_gap(chunk, local_z, lane, ride, 3.2)
		return
	else:
		var prop := "log" if _rng.randf() < 0.6 else "stump"
		h = _hazard(chunk, local_z, LANE_X[lane], "low", prop, ride)
		h.set("height", 0.85 if prop == "log" else 0.72)
		h.set("half_depth", 0.38 if prop == "log" else 0.45)
	h.set("lanes", [lane] as Array[int])


static func _lane_gap(chunk: Node3D, local_z: float, lane: int, ride: String, depth: float) -> Node3D:
	var h := _hazard(chunk, local_z, LANE_X[lane], "gap", "pit", ride)
	h.set("half_depth", depth * 0.5)
	h.set("lanes", [lane] as Array[int])
	return h


static func _moving(chunk: Node3D, local_z: float, from_lane: int, to_lane: int, ride: String, speed: float) -> void:
	var prop := "truck"
	match ride:
		"runner":
			prop = "rickshaw"
		"car":
			prop = "truck" if _rng.randf() < 0.6 else "traffic"
		"bike":
			prop = "traffic"
		"boat":
			prop = "boat" if _rng.randf() < 0.6 else "wave"
	var h := _block(chunk, local_z, to_lane, prop, ride, speed)
	h.set("moving", true)
	h.set("move_from_x", LANE_X[from_lane])
	h.set("x_target", LANE_X[to_lane])
	var settle: float = -maxf(26.0, speed * 1.25)
	h.set("move_end_z", settle)
	h.set("move_start_z", settle - maxf(30.0, speed * 1.3))


static func _ramp(chunk: Node3D, local_z: float, lane: int, ride: String) -> void:
	var h := _hazard(chunk, local_z, LANE_X[lane], "ramp", "ramp", ride)
	h.set("half_depth", 1.3)
	h.set("lanes", [lane] as Array[int])


static func _slow_patch(chunk: Node3D, local_z: float, lane: int, ride: String, force_prop: String = "") -> void:
	var prop := "mud"
	match ride:
		"car":
			prop = "oil"
		"boat":
			prop = "hyacinth"
	if not force_prop.is_empty():
		prop = force_prop
	var h := _hazard(chunk, local_z, LANE_X[lane], "slow", prop, ride)
	h.set("half_depth", 1.2)
	h.set("lanes", [lane] as Array[int])


static func _boost(chunk: Node3D, local_z: float, lane: int, ride: String) -> void:
	var h := _hazard(chunk, local_z, LANE_X[lane], "boost", "current", ride)
	h.set("half_depth", 2.0)
	h.set("lanes", [lane] as Array[int])


static func _pickup(chunk: Node3D, local_z: float, lane: int, pickup_kind: String) -> void:
	var h := Node3D.new()
	h.set_script(HazardScript)
	h.name = "Extreme_pickup_%s" % pickup_kind
	h.set("kind", "pickup")
	h.set("pickup_kind", pickup_kind)
	h.set("half_depth", 0.8)
	h.set("half_width", 0.9)
	h.set("lanes", [lane] as Array[int])
	h.position = Vector3(LANE_X[lane], 0.0, local_z)
	h.add_child(ExtremeProps.pickup(pickup_kind))
	chunk.add_child(h)


static func _next_pickup(ride: String) -> String:
	# A Shield (a second chance) every `shield_every` power-ups: every other
	# one on Hard, every third on Extreme, every fifth on Nightmare.
	_pickups_since_shield += 1
	if _pickups_since_shield >= int(ExtremeMode.rules()["shield_every"]):
		_pickups_since_shield = 0
		return "shield"
	if _pickup_cycle.is_empty():
		_pickup_cycle = ["nitro", "magnet", "slowmo"]
		# Shuffle with our own generator (repeatable in the check scene).
		for i in range(_pickup_cycle.size() - 1, 0, -1):
			var j := _rng.randi() % (i + 1)
			var tmp: String = _pickup_cycle[i]
			_pickup_cycle[i] = _pickup_cycle[j]
			_pickup_cycle[j] = tmp
	var kind: String = _pickup_cycle.pop_front()
	if ride == "runner" and kind == "nitro" and _rng.randf() < 0.3:
		kind = "magnet"
	return kind


static func _start_bends(chunk: Node3D, local_z: float, safe: int, ride: String) -> void:
	# A run of 4-5 rows where the free lane steps 0-1-2-1 (or the other way):
	# the road swings left and right, with warning boards at the side.
	var lanes: Array[int] = [safe]
	var dir: int = 1 if safe == 0 else (-1 if safe == 2 else (1 if _rng.randf() < 0.5 else -1))
	var lane: int = safe
	var count: int = _rng.randi_range(4, 5)
	for i in count:
		var next: int = lane + dir
		if next < 0 or next > 2:
			dir = -dir
			next = lane + dir
		lanes.append(next)
		lane = next
	# This row is the first of them.
	var first_dir: int = signi(lanes[1] - lanes[0])
	for l in 3:
		if l != safe:
			var h := _block(chunk, local_z, l, _bend_kind(ride), ride, 0.0)
			h.set("bend", first_dir)
	for side in [-1, 1]:
		var sign_node := ExtremeProps.bend_sign(first_dir)
		sign_node.position = Vector3(4.3 * float(side), 0.0, local_z + 18.0)
		chunk.add_child(sign_node)
	lanes.pop_front()
	_bend_rows = lanes


static func _lane_is_free(chunk: Node3D, local_z: float, lane: int) -> bool:
	for child in chunk.get_children():
		if child.is_in_group("extreme_hazards") or child.get_script() == HazardScript:
			if absf(child.position.z - local_z) < 0.1 and absf(child.position.x - LANE_X[lane]) < 0.5 and str(child.get("kind")) == "block":
				return false
	return true


## The row type an event or a set piece of the track asks for ("" = the
## usual mix). Events take about two rows in three; the rest stay normal so
## an event never turns into one repeated pattern.
static func _event_type(event: String, piece: String, ride: String, phase: int, can: Dictionary, dt: float) -> String:
	if piece == "bridge" and _rng.randf() < 0.55:
		return "pillars" if ride == "boat" else "bridge_gap"
	if piece == "tunnel" and _rng.randf() < 0.5:
		return "rush" if (ride == "car" or ride == "bike") else "double"
	match event:
		"rush":
			if _rng.randf() < 0.75:
				return "rush"
		"rockfall":
			if _rng.randf() < 0.7:
				return "rockfall"
		"flood":
			if _rng.randf() < 0.65:
				return "flood"
		"giant_wave":
			if _rng.randf() < 0.7:
				return "giant_wave"
		"rapids":
			if _rng.randf() < 0.7:
				return "rapids"
	return ""


static func _traffic_kind(ride: String) -> String:
	match ride:
		"runner":
			return "rickshaw" if _rng.randf() < 0.6 else "cart"
		"bike":
			return "traffic" if _rng.randf() < 0.7 else "truck"
		"boat":
			return "boat"
	return "truck" if _rng.randf() < 0.45 else "traffic"


static func _falling_rock(chunk: Node3D, local_z: float, lane: int, ride: String, _speed: float) -> void:
	var h := _block(chunk, local_z, lane, "boulder", ride, 0.0)
	h.set("drop_height", 14.0)
	var ring := ExtremeProps.build("warn_ring", ride, _rng)
	h.add_child(ring)


static func _flood_sheet(chunk: Node3D, local_z: float, ride: String) -> void:
	var sheet := ExtremeProps.build("flood_sheet", ride, _rng)
	sheet.position = Vector3(0.0, 0.0, local_z)
	chunk.add_child(sheet)


static func _giant_wave(chunk: Node3D, local_z: float, wave_lanes: Array[int], ride: String) -> void:
	var x := 0.0
	for lane in wave_lanes:
		x += LANE_X[lane]
	x /= float(wave_lanes.size())
	var h := _hazard(chunk, local_z, x, "block", "giant_wave" if wave_lanes.size() > 1 else "wave", ride)
	h.set("half_width", 0.8 + absf(LANE_X[wave_lanes[0]] - x))
	h.set("half_depth", 0.9)
	h.set("lanes", wave_lanes)
	h.set("rise", true)


# =============================================================================
# Coins
# =============================================================================

static func _coins_line(chunk: Node3D, row_local_z: float, lane: int, generator: Node3D, count: int) -> void:
	if _rng.randf() > 0.65:
		return
	var y: float = 1.0
	# Coins sit in front of the row (closer to the player), clear of it.
	for i in count:
		var z: float = row_local_z + 5.0 + float(i) * 3.2
		_coin(chunk, Vector3(LANE_X[lane], y, z), generator)


static func _coins_arc(chunk: Node3D, ramp_top_local_z: float, lane: int, speed: float, generator: Node3D) -> void:
	# Coins along the jump off a ramp: launch 13.4 m/s up, ~30 m/s^2 down.
	for i in 5:
		var tt: float = 0.12 + float(i) * 0.15
		var y: float = 0.9 + 13.4 * tt - 0.5 * 34.0 * tt * tt
		_coin(chunk, Vector3(LANE_X[lane], maxf(y, 1.0), ramp_top_local_z - speed * tt), generator)


static func _coin(chunk: Node3D, pos: Vector3, generator: Node3D) -> void:
	var coin := Area3D.new()
	coin.set_script(CoinScript)
	coin.position = pos
	coin.name = "Coin"
	chunk.add_child(coin)
	var model_scene: PackedScene = null
	if generator and generator.has_method("get_coin_scene"):
		model_scene = generator.get_coin_scene("gold")
	coin.call("setup", model_scene, "gold")


# =============================================================================
# The plane: three lanes at three heights (nine cells)
# =============================================================================

## A cell is alt * 3 + lane. Moving one lane or one height is one step.
static func _cell_dist(a: int, b: int) -> int:
	return absi(a % 3 - b % 3) + absi(a / 3 - b / 3)


static func _plane_reach(from: Array[int], dt: float) -> Array[int]:
	var steps := 0
	if dt >= 1.55:
		steps = 4
	elif dt >= 1.2:
		steps = 3
	elif dt >= 0.85:
		steps = 2
	elif dt >= 0.5:
		steps = 1
	var out: Array[int] = []
	for c in 9:
		for f in from:
			if _cell_dist(c, f) <= steps:
				out.append(c)
				break
	if out.is_empty():
		out = from.duplicate()
	return out


static func _sky(chunk: Node3D, local_z: float, lane_list: Array, alt_list: Array, prop_kind: String, x: float, y: float, kind: String = "block") -> Node3D:
	var h := _hazard(chunk, local_z, x, kind, prop_kind, "plane")
	h.position.y = y
	h.set("half_depth", float(BLOCK_DEPTH.get(prop_kind, 0.6)))
	var ls: Array[int] = []
	ls.assign(lane_list)
	var al: Array[int] = []
	al.assign(alt_list)
	h.set("lanes", ls)
	h.set("alts", al)
	h.set("half_width", 0.8 if ls.size() == 1 else 3.2)
	return h


static func _sky_block(chunk: Node3D, local_z: float, cell: int, prop_kind: String) -> void:
	var lane := cell % 3
	var alt := cell / 3
	_sky(chunk, local_z, [lane], [alt], prop_kind, LANE_X[lane], ExtremeMaps.PLANE_ALTS[alt])


static func _sky_coins(chunk: Node3D, row_local_z: float, cell: int, generator: Node3D, count: int) -> void:
	if _rng.randf() > 0.7:
		return
	var y: float = ExtremeMaps.PLANE_ALTS[cell / 3] - 0.2
	for i in count:
		_coin(chunk, Vector3(LANE_X[cell % 3], y, row_local_z + 5.0 + float(i) * 3.2), generator)


static func _pick_plane_type(event: String, phase: int) -> String:
	var options := {
		"scatter": 4.0,
		"cloud_wall": [0.6, 1.4, 1.8, 2.0, 2.2][phase],
		"peaks": [1.2, 1.4, 1.4, 1.4, 1.4][phase],
		"tower": [0.0, 0.6, 1.2, 1.6, 1.8][phase] + _pressure * 1.2,
		"ring": [1.6, 1.2, 1.0, 0.9, 0.8][phase],
		"kites": [0.4, 0.6, 0.8, 0.8, 0.8][phase],
	}
	options["tower"] = float(options["tower"]) + float(ExtremeMode.rules()["combo"]) * 1.0
	match event:
		"turbulence":
			options["cloud_wall"] = float(options["cloud_wall"]) + 3.0
			options["tower"] = float(options["tower"]) + 2.0
		"kites":
			options["kites"] = float(options["kites"]) + 4.0
			options["peaks"] = float(options["peaks"]) + 2.0
	var total := 0.0
	for key: String in options:
		total += float(options[key])
	var roll := _rng.randf() * total
	for key: String in options:
		roll -= float(options[key])
		if roll <= 0.0:
			return key
	return "scatter"


static func _plan_plane_row(chunk: Node3D, chunk_start: float, generator: Node3D) -> void:
	var row_z: float = _next_z
	var t: float = ExtremeMode.time_after_distance(ExtremeMode.time_offset, -row_z)
	var speed: float = ExtremeMode.speed_for_time(t)
	var phase: int = ExtremeMode.phase_for_time(t)
	var dt: float = t - _last_row_time
	var reach: Array[int] = _plane_reach(_free_cells, dt)
	var local_z: float = row_z - chunk_start
	_pressure = ExtremeMode.pressure_for_time(t)
	var event: String = ExtremeEvents.kind_at(t)
	var row := {"z": row_z, "t": t, "phase": phase, "type": "", "event": event, "piece": "", "action": false}
	var gap_s: float = _gap_for(phase, t)
	var blocked: Array[int] = []
	var safe: int = reach[_rng.randi() % reach.size()]
	var alts := ExtremeMaps.PLANE_ALTS
	var map_id: String = ExtremeMaps.current()
	var k_small: String = ExtremeMaps.sky_prop(map_id, "small")
	var k_top: String = ExtremeMaps.sky_prop(map_id, "top")
	var k_wall: String = ExtremeMaps.sky_prop(map_id, "wall")
	var k_low: String = ExtremeMaps.sky_prop(map_id, "low")
	var k_mid: String = ExtremeMaps.sky_prop(map_id, "mid")
	var k_tower: String = ExtremeMaps.sky_prop(map_id, "tower")

	if t >= _next_rest_time:
		var kind := _next_pickup("plane")
		var h := Node3D.new()
		h.set_script(HazardScript)
		h.name = "Extreme_pickup_%s" % kind
		h.set("kind", "pickup")
		h.set("pickup_kind", kind)
		h.set("half_depth", 0.8)
		h.set("half_width", 0.9)
		h.set("lanes", [safe % 3] as Array[int])
		h.set("alts", [safe / 3] as Array[int])
		h.position = Vector3(LANE_X[safe % 3], alts[safe / 3] - 1.15, local_z)
		h.add_child(ExtremeProps.pickup(kind))
		chunk.add_child(h)
		_sky_coins(chunk, local_z + speed * 0.6, safe, generator, 4)
		row["type"] = "rest"
		gap_s = maxf(gap_s, 1.8)
		var rest: Vector2 = ExtremeMode.rules()["rest"]
		_next_rest_time = t + _rng.randf_range(rest.x, rest.y)
	else:
		var type := _pick_plane_type(event, phase)
		row["type"] = type
		match type:
			"scatter":
				# Balloons over the cells, more of them the longer you fly.
				var count: int = clampi(3 + phase + int(_pressure * 2.0) + _rng.randi() % 2, 3, 7)
				var cells: Array[int] = []
				for c in 9:
					if c != safe:
						cells.append(c)
				_shuffle(cells)
				for i in count:
					blocked.append(cells[i])
					_sky_block(chunk, local_z, cells[i], k_top if (cells[i] / 3 == 2 and _rng.randf() < 0.3) else k_small)
				_sky_coins(chunk, local_z, safe, generator, 4)
			"cloud_wall":
				# A cloud bank over one whole height: climb or dive past it.
				var lvl: int = _rng.randi() % 3
				if lvl == safe / 3:
					lvl = (lvl + 1 + _rng.randi() % 2) % 3
				_sky(chunk, local_z, [0, 1, 2], [lvl], k_wall, 0.0, alts[lvl])
				for lane in 3:
					blocked.append(lvl * 3 + lane)
				# And a balloon or two on the other heights.
				var extra: int = 1 if phase < 2 else 2
				for i in extra:
					var c: int = _rng.randi() % 9
					if c != safe and not blocked.has(c):
						blocked.append(c)
						_sky_block(chunk, local_z, c, k_small)
				_sky_coins(chunk, local_z, safe, generator, 3)
			"peaks":
				# Rock peaks out of the cloud sea: stay above them.
				for lane in 3:
					var top: int = 1 if _rng.randf() < 0.45 + _pressure * 0.3 else 0
					if lane == safe % 3:
						top = mini(top, safe / 3 - 1)
					if top < 0:
						continue
					var al: Array = [0] if top == 0 else [0, 1]
					_sky(chunk, local_z, [lane], al, k_low if top == 0 else k_mid, LANE_X[lane], 0.0)
					for a in al:
						blocked.append(int(a) * 3 + lane)
				_sky_coins(chunk, local_z, safe, generator, 3)
			"tower":
				# Storm cloud columns over every height of a lane.
				var lanes_hit: Array[int] = []
				for lane in 3:
					if lane != safe % 3:
						lanes_hit.append(lane)
				if _rng.randf() > 0.4 + _pressure * 0.4:
					lanes_hit = [lanes_hit[_rng.randi() % 2]]
				for lane in lanes_hit:
					_sky(chunk, local_z, [lane], [0, 1, 2], k_tower, LANE_X[lane], 0.0)
					for a in 3:
						blocked.append(a * 3 + lane)
				_sky_coins(chunk, local_z, safe, generator, 3)
			"ring":
				# A turbo ring in the free cell, balloons around it.
				var ring := _sky(chunk, local_z, [safe % 3], [safe / 3], "ring", LANE_X[safe % 3], alts[safe / 3] - 1.15, "ring")
				ring.set("half_width", 0.85)
				var count: int = clampi(2 + phase, 2, 5)
				var cells: Array[int] = []
				for c in 9:
					if c != safe:
						cells.append(c)
				_shuffle(cells)
				for i in count:
					blocked.append(cells[i])
					_sky_block(chunk, local_z, cells[i], k_small)
			"kites":
				# Kites at the top, peaks below: the middle is the way.
				for lane in 3:
					var c: int = 6 + lane
					if c != safe and _rng.randf() < 0.85:
						blocked.append(c)
						_sky_block(chunk, local_z, c, k_top)
					if safe / 3 > 0 or lane != safe % 3:
						if _rng.randf() < 0.6:
							_sky(chunk, local_z, [lane], [0], k_low, LANE_X[lane], 0.0)
							blocked.append(lane)
				_sky_coins(chunk, local_z, safe, generator, 3)

	var free: Array[int] = []
	for c in reach:
		if not blocked.has(c):
			free.append(c)
	if free.is_empty():
		free = [safe]
	_free_cells = free
	row["safe"] = safe
	row["blocked"] = blocked
	row["free"] = free
	row["reach"] = reach
	row["passable"] = free
	row["dt"] = dt
	planned.append(row)
	if planned.size() > keep_rows:
		planned.pop_front()
	rows_planned += 1
	if log_rows:
		print("PLANE ROW t=%.1f type=%s safe=%d free=%s dt=%.2f" % [t, row["type"], safe, str(free), dt])
	_last_row_time = t
	_next_z = row_z - gap_s * ExtremeMode.speed_for_time(t + gap_s * 0.5)


static func _shuffle(arr: Array[int]) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j := _rng.randi() % (i + 1)
		var tmp: int = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
