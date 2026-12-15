extends Node
## Extreme Adventure check (not part of the game; left out of every export).
##
## 1. Rules: the speed curve, phases, the weather and sky over a run, the
##    sound levels, settings and per-ride records (saved and read back).
## 2. Fairness: builds the Extreme path for a whole long run (past 4 min)
##    many times with different seeds, and drives it with a bot that plays
##    like a quick human: it only sees what is about 1.5 s ahead, starts to
##    react 0.25 s later, steers with the game's own lane easing, and jumps
##    or slides with the game's own physics. Every crash is a FAIL: an
##    impossible row, a moving truck that cuts in too late, a gap with no
##    ramp, a jump right after a jump.
## 3. The real game: an Extreme car run starts with no letters, no lesson
##    screens and no learning progress touched; the director, HUD and sound
##    are there; speed and the weather move on with time; Shield, Nitro,
##    Magnet and Slow Motion work; a hit with a Shield is survived; a hit
##    without one ends the run, saves the record and shows the end screen.
##
## Prints "CHECK PASS/FAIL name" lines and "extreme_check: N passed, M failed".
## Run: godot --headless --rendering-method gl_compatibility --path . res://tests/extreme_check.tscn
## Env EXTREME_RIDES="car" (default car), EXTREME_SEEDS=8, EXTREME_SECONDS=260.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeSpawner = preload("res://scripts/extreme/extreme_spawner.gd")
const ExtremeAudio = preload("res://scripts/extreme/extreme_audio.gd")

const LANES: Array[float] = [-2.0, 0.0, 2.0]
const JUMP_FORCE := 12.2
const GRAVITY_UP := 30.0
const GRAVITY_DOWN := 46.0
const APEX_SPEED := 1.8
const APEX_SCALE := 0.55
const LANE_SHARPNESS := 15.0
const SEE_AHEAD := 1.5
var REACTION: float = float(OS.get_environment("EXTREME_REACTION")) if not OS.get_environment("EXTREME_REACTION").is_empty() else 0.25

var _passed: int = 0
var _failed: int = 0


func _ready() -> void:
	_move_to_root.call_deferred()


func _move_to_root() -> void:
	var root := get_tree().root
	get_parent().remove_child(self)
	root.add_child(self)
	var stand_in := Node.new()
	root.add_child(stand_in)
	get_tree().current_scene = stand_in
	_run.call_deferred()


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
	print("CHECK %s %s %s" % ["PASS" if ok else "FAIL", name, detail])


func _seconds(t: float) -> void:
	await get_tree().create_timer(t, true, false, true).timeout


func _run() -> void:
	var rides_env := OS.get_environment("EXTREME_RIDES")
	var rides: Array[String] = []
	for r in (rides_env if not rides_env.is_empty() else "car").split(","):
		rides.append(r)
	var seeds := int(OS.get_environment("EXTREME_SEEDS")) if not OS.get_environment("EXTREME_SEEDS").is_empty() else 8
	var seconds := float(OS.get_environment("EXTREME_SECONDS")) if not OS.get_environment("EXTREME_SECONDS").is_empty() else 420.0
	_check_rules()
	for ride in rides:
		_check_fairness(ride, seeds, seconds)
	ExtremeSpawner.forced_seed = -1
	ExtremeSpawner.keep_rows = 400
	await _check_live_run(rides[0])
	print("extreme_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


# =============================================================================
# 1. Rules
# =============================================================================

func _check_rules() -> void:
	var rising := true
	var last := 0.0
	for i in 300:
		var v := ExtremeMode.speed_for_time(float(i))
		if v < last - 0.001:
			rising = false
		last = v
	_check("speed: starts at %d m/s" % int(ExtremeMode.START_SPEED), is_equal_approx(ExtremeMode.speed_for_time(0.0), 14.0))
	_check("speed: only ever rises", rising)
	_check("speed: faster at each phase (30/60/90/120 s)",
		ExtremeMode.speed_for_time(30.0) > ExtremeMode.speed_for_time(0.0)
		and ExtremeMode.speed_for_time(60.0) > ExtremeMode.speed_for_time(30.0)
		and ExtremeMode.speed_for_time(90.0) > ExtremeMode.speed_for_time(60.0)
		and ExtremeMode.speed_for_time(120.0) > ExtremeMode.speed_for_time(90.0),
		"%.0f %.0f %.0f %.0f %.0f" % [ExtremeMode.speed_for_time(0.0), ExtremeMode.speed_for_time(30.0), ExtremeMode.speed_for_time(60.0), ExtremeMode.speed_for_time(90.0), ExtremeMode.speed_for_time(120.0)])
	_check("speed: keeps climbing after 2 min, to the top level at 5 min",
		ExtremeMode.speed_for_time(180.0) > ExtremeMode.speed_for_time(120.0) + 3.0
		and ExtremeMode.speed_for_time(270.0) > ExtremeMode.speed_for_time(180.0) + 3.0
		and is_equal_approx(ExtremeMode.speed_for_time(ExtremeMode.TOP_TIME), ExtremeMode.TOP_SPEED),
		"%.0f %.0f %.0f %.0f m/s" % [ExtremeMode.speed_for_time(120.0), ExtremeMode.speed_for_time(180.0), ExtremeMode.speed_for_time(270.0), ExtremeMode.speed_for_time(300.0)])
	_check("speed: stays at the top level after 5 min", is_equal_approx(ExtremeMode.speed_for_time(480.0), ExtremeMode.TOP_SPEED)
		and is_equal_approx(ExtremeMode.speed_for_time(1000.0), ExtremeMode.TOP_SPEED))
	_check("phases: 0-30-60-90-120 s", ExtremeMode.phase_for_time(10.0) == 0 and ExtremeMode.phase_for_time(45.0) == 1
		and ExtremeMode.phase_for_time(75.0) == 2 and ExtremeMode.phase_for_time(100.0) == 3 and ExtremeMode.phase_for_time(150.0) == 4)
	_check("weather: sun, then rain, then storm", ExtremeMode.weather_for_time(20.0) == "sun"
		and ExtremeMode.weather_for_time(70.0) == "rain" and ExtremeMode.weather_for_time(100.0) == "storm")
	_check("weather: fog rolls in after 2 minutes", ExtremeMode.fog_for_time(100.0) == 0.0 and ExtremeMode.fog_for_time(135.0) > 0.9)
	_check("sky: noon, sunset, night", ExtremeMode.daylight_for_time(10.0) == 0.0
		and is_equal_approx(ExtremeMode.daylight_for_time(80.0), 1.0) and is_equal_approx(ExtremeMode.daylight_for_time(160.0), 2.0))
	var smooth := true
	for i in 3000:
		var t := float(i) * 0.1
		if absf(ExtremeMode.daylight_for_time(t + 0.1) - ExtremeMode.daylight_for_time(t)) > 0.02:
			smooth = false
	_check("sky: changes smoothly (no jumps)", smooth)
	_check("sound: four loudness steps 25/45/70/100%", ExtremeAudio.LEVELS.slice(0, 4) == [0.25, 0.45, 0.7, 1.0])
	_check("sound: limiter ceiling below 0 dB", ExtremeAudio.CEILING_DB < 0.0)
	_check("sound: music-free style is the default", ExtremeMode.SOUND_CINEMATIC == ExtremeMode.SOUNDS[0])

	# Settings and records (on a copy of the save, put back afterwards).
	var keep_records: Variant = SaveManager.get_setting(ExtremeMode.KEY_RECORDS, {})
	var keep_enabled: Variant = SaveManager.get_setting(ExtremeMode.KEY_ENABLED, true)
	SaveManager.set_setting(ExtremeMode.KEY_RECORDS, {})
	var first := ExtremeMode.submit_run("car", 1200, 800, 61.0)
	var lower := ExtremeMode.submit_run("car", 900, 950, 50.0)
	var rec := ExtremeMode.get_record("car")
	_check("records: first run is a record", bool(first.get("score", false)))
	_check("records: best of each kept on its own", int(rec.get("score", 0)) == 1200 and int(rec.get("distance", 0)) == 950
		and is_equal_approx(float(rec.get("time", 0.0)), 61.0) and int(rec.get("runs", 0)) == 2, str(rec))
	_check("records: a lower score is not a record", not bool(lower.get("score", true)) and bool(lower.get("distance", false)))
	_check("records: per ride (bike untouched)", int(ExtremeMode.get_record("bike").get("runs", 0)) == 0)
	var saved: Dictionary = SaveManager.get_setting(ExtremeMode.KEY_RECORDS, {})
	_check("records: written to the save", saved.has("car"))
	ExtremeMode.set_enabled(false)
	_check("grown-up switch: Extreme can be turned off", not ExtremeMode.is_enabled())
	SaveManager.set_setting(ExtremeMode.KEY_ENABLED, keep_enabled)
	SaveManager.set_setting(ExtremeMode.KEY_RECORDS, keep_records)


# =============================================================================
# 2. Fairness (a bot drives whole planned runs)
# =============================================================================

class Haz:
	var kind: String
	var prop: String
	var track_z: float
	var x: float
	var hw: float
	var hd: float
	var height: float
	var moving: bool
	var from_x: float
	var to_x: float
	var start_z: float
	var end_z: float
	var done: bool = false

	func x_at(rel_z: float) -> float:
		if not moving:
			return x
		var t := clampf(inverse_lerp(start_z, end_z, rel_z), 0.0, 1.0)
		t = t * t * (3.0 - 2.0 * t)
		return lerpf(from_x, to_x, t)


func _build_track(ride: String, seed_value: int, metres: float) -> Array:
	ExtremeMode.time_offset = 0.0
	ExtremeMode.set_ride(ride)
	ExtremeSpawner.forced_seed = seed_value
	ExtremeSpawner.keep_rows = 100000
	ExtremeSpawner.reset(seed_value)
	var holder := Node3D.new()
	var list: Array = []
	var z := 20.0
	while z > -metres:
		var chunk := Node3D.new()
		chunk.position = Vector3(0, 0, z)
		holder.add_child(chunk)
		ExtremeSpawner.spawn_for_chunk(chunk, 20.0, null)
		for child in chunk.get_children():
			if child.get_script() != preload("res://scripts/extreme/extreme_hazard.gd"):
				continue
			var h := Haz.new()
			h.kind = str(child.get("kind"))
			h.prop = str(child.get("prop_kind"))
			h.track_z = z + child.position.z
			h.x = child.position.x
			h.hw = float(child.get("half_width"))
			h.hd = float(child.get("half_depth"))
			h.height = float(child.get("height"))
			h.moving = bool(child.get("moving"))
			h.from_x = float(child.get("move_from_x"))
			h.to_x = float(child.get("x_target"))
			h.start_z = float(child.get("move_start_z"))
			h.end_z = float(child.get("move_end_z"))
			list.append(h)
		z -= 20.0
	holder.free()
	list.sort_custom(func(a: Haz, b: Haz) -> bool: return a.track_z > b.track_z)
	return list


func _blocks(h: Haz, ride: String) -> bool:
	match h.kind:
		"block":
			return true
		"low":
			return not (ride == "runner" or ride == "bike")
		"high":
			return ride != "runner"
		"gap":
			return not (ride == "runner" or ride == "bike")
	return false


## Which lanes are safe for a group of hazards at about the same place.
func _safe_lanes(group: Array, ride: String, rel_of: Callable, ramp_lanes: Array) -> Array[int]:
	var out: Array[int] = []
	for lane in 3:
		var ok := true
		for h: Haz in group:
			if h.kind == "gap" and ride == "car":
				if not ramp_lanes.has(lane):
					ok = false
				continue
			if not _blocks(h, ride):
				continue
			var hx: float = h.x_at(h.end_z)
			if absf(LANES[lane] - hx) <= h.hw + 0.3:
				ok = false
		if ok:
			out.append(lane)
	return out


func _check_fairness(ride: String, seeds: int, seconds: float) -> void:
	var crashes := 0
	var total_rows := 0
	var detail := ""
	var phases_seen := {}
	var kinds_seen := {}
	var start_ms := Time.get_ticks_msec()
	for s in seeds:
		var metres := 0.0
		for i in int(seconds * 10.0):
			metres += ExtremeMode.speed_for_time(float(i) * 0.1) * 0.1
		var track := _build_track(ride, 1000 + s, metres + 200.0)
		total_rows += ExtremeSpawner.rows_planned
		for row: Dictionary in ExtremeSpawner.planned:
			phases_seen[int(row["phase"])] = true
			kinds_seen[str(row["type"])] = true
		var result := _drive(track, ride, seconds)
		if not bool(result["ok"]):
			crashes += 1
			if detail.is_empty():
				detail = "seed %d: %s" % [1000 + s, str(result["why"])]
			var ct := float(result.get("t", 0.0))
			for row: Dictionary in ExtremeSpawner.planned:
				if absf(float(row["t"]) - ct) < 3.0:
					print("  ROW t %.2f z %.1f %s passable %s" % [float(row["t"]), float(row["z"]), str(row["type"]), str(row["passable"])])
			for h: Haz in track:
				var ht := ExtremeMode.time_after_distance(0.0, -h.track_z)
				if absf(ht - ct) < 2.0:
					print("  HAZ t %.2f z %.1f x %.1f %s/%s hw %.1f hd %.1f" % [ht, h.track_z, h.x, h.kind, h.prop, h.hw, h.hd])
	var ms := Time.get_ticks_msec() - start_ms
	# Rows get closer together after 2 min, then stay tight past 5 min.
	var early := _mean_gap(100.0, 120.0)
	var top := _mean_gap(ExtremeMode.TOP_TIME + 10.0, seconds)
	if seconds > ExtremeMode.TOP_TIME + 30.0:
		_check("%s: rows tighter at the top level than at 2 min" % ride, top < early - 0.1, "%.2f s -> %.2f s between rows" % [early, top])
	_check("%s fairness: bot survives %d runs of %d s (no impossible row)" % [ride, seeds, int(seconds)], crashes == 0,
		"%d crashes, %d rows, %d ms %s" % [crashes, total_rows, ms, detail])
	_check("%s: all five phases reached" % ride, phases_seen.size() == 5, str(phases_seen.keys()))
	var want: Array[String] = ["single", "double", "moving", "bend"]
	if ride == "car":
		want.append("ramp_gap")
	var missing: Array[String] = []
	for k in want:
		if not kinds_seen.has(k):
			missing.append(k)
	_check("%s: row kinds used (%s)" % [ride, ", ".join(want)], missing.is_empty(), "missing %s, seen %s" % [str(missing), str(kinds_seen.keys())])


## Mean seconds between planned rows in a time window (last seed's run).
func _mean_gap(from_t: float, to_t: float) -> float:
	var last := -1.0
	var sum := 0.0
	var n := 0
	for row: Dictionary in ExtremeSpawner.planned:
		var t := float(row["t"])
		if t < from_t or t > to_t:
			continue
		if last >= 0.0:
			sum += t - last
			n += 1
		last = t
	return sum / float(maxi(n, 1))


## Drives one run. Returns {ok, why}.
func _drive(track: Array, ride: String, seconds: float) -> Dictionary:
	var dt := 1.0 / 60.0
	var t := 0.0
	var d := 0.0
	var x := 0.0
	var lane := 1
	var y := 0.0
	var vy := 0.0
	var grounded := true
	var slide_left := 0.0
	var boost := 0.0
	var target_lane := 1
	var decided_for := -INF
	var queue: Array[Vector2] = []  # (time it acts, lane): the bot's reaction delay
	var last_wanted := 1
	var first := 0
	while t < seconds:
		while first < track.size() and (track[first] as Haz).track_z + d - (track[first] as Haz).hd > 2.0:
			first += 1
		var v: float = ExtremeMode.speed_for_time(t) + boost
		boost = move_toward(boost, 0.0, 9.0 * dt)
		var see := v * SEE_AHEAD
		# The next group of hazards still ahead (within sight).
		var group: Array = []
		var group_z := INF
		var next_group: Array = []
		for i in range(first, track.size()):
			var h: Haz = track[i]
			var rel := h.track_z + d
			if rel - h.hd > 0.6:
				continue
			if rel < -see:
				break
			if h.kind == "slow" or h.kind == "pickup" or h.kind == "boost":
				continue  # nothing to dodge (oil only slows you down)
			if group.is_empty():
				group_z = h.track_z
			if absf(h.track_z - group_z) <= 4.0:
				group.append(h)
			elif absf(h.track_z - group_z) <= v * 1.1 + 12.0:
				next_group.append(h)
		# React a moment after a row (or what lies right behind it) comes into sight.
		var seen_key := group_z * 10.0 + float(next_group.size())
		if not group.is_empty() and seen_key != decided_for:
			decided_for = seen_key
			var ramps: Array = []
			for h: Haz in group:
				if h.kind == "ramp":
					ramps.append(int(round((h.x + 2.0) / 2.0)))
			var safe := _safe_lanes(group, ride, Callable(), ramps)
			# A ramp row followed by a gap: the ramp lane is the way.
			if ride == "car" and not ramps.is_empty():
				for h: Haz in next_group:
					if h.kind == "gap":
						safe = []
						for r in ramps:
							safe.append(int(r))
						break
			var best := lane
			if not safe.has(lane) and not safe.is_empty():
				best = safe[0]
				for s in safe:
					if absi(s - lane) < absi(best - lane):
						best = s
			if best != last_wanted:
				last_wanted = best
				queue.append(Vector2(t + REACTION, best))
		while not queue.is_empty() and queue[0].x <= t:
			target_lane = int(queue.pop_front().y)
		if target_lane != lane:
			lane += signi(target_lane - lane)
		x = lerpf(x, LANES[lane], 1.0 - exp(-LANE_SHARPNESS * dt))
		# Jump / slide when the thing in this lane is just ahead.
		for h: Haz in group:
			var rel := h.track_z + d
			var to_front := (-(rel) - h.hd - 0.45) / v
			if absf(x - h.x_at(rel)) > h.hw + 0.3:
				continue
			if (h.kind == "low" or (h.kind == "gap" and ride != "car")) and grounded and to_front <= (0.1 if h.kind == "low" else 0.04) and to_front > -0.2:
				vy = JUMP_FORCE
				grounded = false
			elif h.kind == "high" and ride == "runner" and slide_left <= 0.0 and to_front <= 0.2 and grounded:
				slide_left = 0.8
		# Physics.
		if not grounded:
			var g := GRAVITY_UP if vy > 0.0 else GRAVITY_DOWN
			if absf(vy) < APEX_SPEED:
				g *= APEX_SCALE
			vy -= g * dt
			y += vy * dt
			if y <= 0.0:
				y = 0.0
				vy = 0.0
				grounded = true
		slide_left = maxf(slide_left - dt, 0.0)
		d += v * dt
		t += dt
		# Collisions, as the director does them.
		for i in range(first, track.size()):
			var h: Haz = track[i]
			if h.done:
				continue
			var rel := h.track_z + d
			if rel < -40.0:
				break
			if rel - h.hd > 0.6:
				h.done = true
				continue
			var mz := 0.1 if h.kind == "gap" else 0.45
			if absf(rel) > h.hd + mz:
				continue
			var mx := -0.2 if h.kind == "gap" else 0.3
			if absf(x - h.x_at(rel)) > h.hw + mx:
				continue
			match h.kind:
				"ramp":
					if y < 0.6:
						h.done = true
						vy = 13.4
						grounded = false
				"boost":
					h.done = true
					boost += 4.0
				"low":
					if y < h.height - 0.15:
						return {"ok": false, "t": t, "why": "hit low %s at %.1fs lane %d y %.2f" % [h.prop, t, lane, y]}
				"high":
					if slide_left <= 0.0:
						return {"ok": false, "t": t, "why": "hit high %s at %.1fs" % [h.prop, t]}
				"gap":
					if y < 0.25:
						return {"ok": false, "t": t, "why": "fell in %s at %.1fs lane %d y %.2f" % [h.prop, t, lane, y]}
				"block":
					return {"ok": false, "t": t, "why": "hit %s at %.1fs lane %d x %.2f hx %.2f" % [h.prop, t, lane, x, h.x_at(rel)]}
	return {"ok": true, "why": ""}


# =============================================================================
# 3. The real game
# =============================================================================

func _check_live_run(ride: String) -> void:
	print("--- live %s run ---" % ride)
	var stars_before: Array = []
	for i in ListenManager.get_stage_count():
		stars_before.append(ListenManager.get_stage_stars(i + 1))
	ExtremeMode.set_ride(ride)
	ExtremeMode.time_offset = 0.0
	GameManager.current_mode = ExtremeMode.MODE
	GameManager.current_visual_theme = "nature"
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	# Loading the scene is one long frame: wait in small steps after it.
	for i in 40:
		await _seconds(0.1)
		if GameManager.is_playing() and i > 10:
			break
	var scene := get_tree().current_scene
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var director := get_tree().get_first_node_in_group("extreme_director")
	_check("live: run starts", GameManager.is_playing() and player != null)
	_check("live: director, HUD and sound are there", director != null and scene.get_node_or_null("ExtremeHUD") != null
		and get_tree().get_first_node_in_group("extreme_audio") != null)
	_check("live: the letters HUD and normal end screen are gone", scene.get_node_or_null("HUD") == null and scene.get_node_or_null("GameOver") == null)
	_check("live: %s ride is built" % ride, ride == "runner" or player.get("vehicle_rig") != null)
	_check("live: no letter gates or quiz rows", get_tree().get_nodes_in_group("listen_gate_rows").is_empty()
		and get_tree().get_nodes_in_group("quiz_obstacles").is_empty())
	_check("live: only one life", GameManager.current_lives == 1)
	if director:
		director.set("god_mode", true)  # the checks below drive no steering
	await _seconds(4.0)
	_check("live: hazards ahead on the path", get_tree().get_nodes_in_group("extreme_hazards").size() > 2,
		str(get_tree().get_nodes_in_group("extreme_hazards").size()))
	var v0 := GameManager.current_speed
	if director:
		director.set("god_mode", true)
	ExtremeMode.time_offset = 100.0
	await _seconds(2.5)
	_check("live: speed climbs with time", GameManager.current_speed > v0 + 5.0, "%.1f -> %.1f" % [v0, GameManager.current_speed])
	var weather := get_tree().get_root().find_child("ExtremeWeather", true, false)
	_check("live: storm after 90 s", weather != null and str(weather.call("get_weather")) == "storm"
		and ListenManager.run_weather == "storm")
	var audio := get_tree().get_first_node_in_group("extreme_audio")
	_check("live: sound grows louder with the phase", audio != null and float(audio.call("current_level")) > 0.5,
		"level %.2f" % (float(audio.call("current_level")) if audio else -1.0))
	# Power-ups.
	director.call("_activate", "nitro")
	await _seconds(0.1)
	_check("live: Nitro speeds up", is_equal_approx(GameManager.extreme_speed_scale, 1.4))
	director.call("_activate", "slowmo")
	await _seconds(0.1)
	_check("live: Slow Motion slows (with Nitro: 1.4 x 0.65)", is_equal_approx(GameManager.extreme_speed_scale, 1.4 * 0.65))
	var powers: Dictionary = director.get("powers")
	# Let both run out (the director turns them off as their time ends).
	powers["nitro"] = 0.01
	powers["slowmo"] = 0.01
	await _seconds(0.2)
	_check("live: speed back to normal after power-ups", is_equal_approx(GameManager.extreme_speed_scale, 1.0))
	director.call("_activate", "magnet")
	_check("live: Magnet on", float(director.get("powers")["magnet"]) > 0.0)
	# A Shield takes one hit. Clear the real path first so only our test rock
	# can touch the car (god mode stays on until the very moment).
	_clear_path()
	await _seconds(0.3)
	_clear_path()
	director.set("god_mode", false)
	director.call("_activate", "shield")
	var rock := _fake_block(player)
	await _seconds(0.3)
	_check("live: Shield takes the hit, run goes on", GameManager.is_playing() and float(director.get("powers")["shield"]) == 0.0,
		"playing %s shield %.2f" % [GameManager.is_playing(), float(director.get("powers")["shield"])])
	director.set("god_mode", true)
	await _seconds(1.3)  # past the short safe moment after a shield hit
	_clear_path()
	for key: String in powers:
		if float(powers[key]) > 0.0:
			powers[key] = 0.01
	await _seconds(0.2)
	_clear_path()
	director.set("god_mode", false)
	# Jump and slide over real moving hazards (runner and bike only).
	if ride == "runner" or ride == "bike":
		var ok_jump: bool = await _dodge(player, "low", "log", "extreme_jump")
		_check("live: %s jumps a log" % ride, ok_jump and GameManager.is_playing())
	if ride == "runner":
		var ok_slide: bool = await _dodge(player, "high", "bamboo_low", "extreme_slide")
		_check("live: runner slides under low bamboo", ok_slide and GameManager.is_playing())
	_clear_path()
	var before_runs := int(ExtremeMode.get_record(ride).get("runs", 0))
	rock = _fake_block(player)
	await _seconds(0.3)
	_check("live: a crash ends the run", not GameManager.is_playing() and rock != null)
	await _seconds(1.5)
	var over := scene.get_node_or_null("ExtremeGameOver") as CanvasLayer
	_check("live: end screen shows", over != null and over.visible)
	_check("live: run saved to the ride's records", int(ExtremeMode.get_record(ride).get("runs", 0)) == before_runs + 1)
	var stars_after: Array = []
	for i in ListenManager.get_stage_count():
		stars_after.append(ListenManager.get_stage_stars(i + 1))
	_check("live: learning stars untouched", stars_before == stars_after)
	_check("live: letters high score untouched", GameManager.previous_high_score == 0)
	ExtremeMode.time_offset = 0.0
	GameManager.go_to_menu()
	_check("live: menu hands back to the letters game", not GameManager.is_extreme_mode())


## Puts a hazard ahead on the moving path and presses jump/slide just in
## time, like a player would. True when the hazard went past with no crash.
func _dodge(player: Node3D, kind: String, prop: String, action: String) -> bool:
	_clear_path()
	var gen := get_tree().get_root().find_child("ChunkContainer", true, false) as Node3D
	var chunk: Node3D = null
	for c in gen.get_children():
		var n := c as Node3D
		if n and n.global_position.z < -20.0 and n.global_position.z > -100.0:
			chunk = n
			break
	if chunk == null:
		print("DODGE no chunk; chunks at %s" % str(gen.get_children().map(func(c: Node) -> float: return (c as Node3D).global_position.z if c is Node3D else 0.0)))
		return false
	var h := Node3D.new()
	h.set_script(preload("res://scripts/extreme/extreme_hazard.gd"))
	h.set("kind", kind)
	h.set("prop_kind", prop)
	h.set("half_depth", 0.45)
	h.set("height", 0.9)
	chunk.add_child(h)
	h.global_position = Vector3(player.global_position.x, 0.0, -35.0)
	var lead := 0.1 if kind == "low" else 0.2
	var pressed := false
	var waited := 0.0
	while is_instance_valid(h) and waited < 5.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
		if not GameManager.is_playing():
			return false
		var z := h.global_position.z
		if not pressed and z > -0.9 - GameManager.current_speed * lead:
			player.call(action)
			pressed = true
		if z > 3.0:
			break
	await _seconds(0.6)
	print("DODGE %s pressed %s playing %s reason %s" % [prop, pressed, GameManager.is_playing(), str(get_tree().get_first_node_in_group("extreme_director").get("crash_reason"))])
	return pressed and GameManager.is_playing()


func _clear_path() -> void:
	for h in get_tree().get_nodes_in_group("extreme_hazards"):
		h.set("done", true)


func _fake_block(player: Node3D) -> Node3D:
	var chunk := get_tree().get_root().find_child("WorldGenerator", true, false) as Node3D
	var h := Node3D.new()
	h.set_script(preload("res://scripts/extreme/extreme_hazard.gd"))
	h.set("kind", "block")
	h.set("prop_kind", "rock")
	h.set("half_depth", 0.6)
	chunk.add_child(h)
	h.global_position = Vector3(player.global_position.x, 0.0, -0.2)
	return h
