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
## Env EXTREME_RIDES="car" (default car), EXTREME_DIFFS="hard,extreme,nightmare",
## EXTREME_SEEDS=8, EXTREME_SECONDS=420, EXTREME_REACTION=0.25 (bot's reaction),
## EXTREME_LIVE=0 skips the live run, EXTREME_LONG=1200 adds a long run
## (seconds of game time, played 4x fast) that watches nodes and memory.
## The bot is a solvability check: it proves every row can be passed. How
## quick a human has to be is measured apart, by running the same runs with
## slower reactions (EXTREME_REACTION=0.33, 0.4, 0.5) and counting crashes.

const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeSpawner = preload("res://scripts/extreme/extreme_spawner.gd")
const ExtremeAudio = preload("res://scripts/extreme/extreme_audio.gd")
const ExtremeEvents = preload("res://scripts/extreme/extreme_events.gd")
const ExtremeTrack = preload("res://scripts/extreme/extreme_track.gd")
const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const PlaneRig = preload("res://scripts/extreme/plane_rig.gd")
const ExtremeMapDress = preload("res://scripts/extreme/extreme_map_dress.gd")
const ExtremeMapProps = preload("res://scripts/extreme/extreme_map_props.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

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
	var diffs_env := OS.get_environment("EXTREME_DIFFS")
	var diffs: Array[String] = []
	for d in (diffs_env if not diffs_env.is_empty() else "hard,extreme,nightmare").split(","):
		diffs.append(d)
	var keep_diff := ExtremeMode.get_difficulty()
	_check_rules()
	_check_maps()
	if OS.get_environment("EXTREME_PLANE") != "0":
		_check_plane_rows(seeds, seconds)
	for ride in rides:
		for diff in diffs:
			ExtremeMode.set_difficulty(diff)
			_check_fairness(ride, seeds, seconds)
	ExtremeMode.set_difficulty(keep_diff)
	ExtremeSpawner.forced_seed = -1
	ExtremeSpawner.keep_rows = 400
	if OS.get_environment("EXTREME_LIVE") != "0":
		ExtremeMode.set_difficulty("extreme")
		await _check_live_run(rides[0])
		ExtremeMode.set_difficulty(keep_diff)
	var long_s := float(OS.get_environment("EXTREME_LONG")) if not OS.get_environment("EXTREME_LONG").is_empty() else 0.0
	if long_s > 0.0:
		await _check_long_run(rides[0], long_s)
		ExtremeMode.set_difficulty(keep_diff)
	if OS.get_environment("EXTREME_LIVE") != "0" and OS.get_environment("EXTREME_PLANE") != "0":
		await _check_live_plane()
		ExtremeMode.set_difficulty(keep_diff)
	print("extreme_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(0 if _failed == 0 else 1)


# =============================================================================
# 1. Rules
# =============================================================================

func _check_rules() -> void:
	var keep_diff := ExtremeMode.get_difficulty()
	var tops := {}
	for diff in ExtremeMode.DIFFICULTIES:
		ExtremeMode.configure("car", diff)
		var rising := true
		var last := 0.0
		for i in 600:
			var v := ExtremeMode.speed_for_time(float(i))
			if v < last - 0.001:
				rising = false
			last = v
		var top_t := ExtremeMode.top_time()
		tops[diff] = [top_t, ExtremeMode.top_speed()]
		_check("%s: starts at %.0f m/s, only rises" % [diff, ExtremeMode.start_speed()], rising
			and is_equal_approx(ExtremeMode.speed_for_time(0.0), ExtremeMode.start_speed()))
		_check("%s: top speed at %d s, then flat" % [diff, int(top_t)],
			is_equal_approx(ExtremeMode.speed_for_time(top_t), ExtremeMode.top_speed())
			and is_equal_approx(ExtremeMode.speed_for_time(top_t + 600.0), ExtremeMode.top_speed())
			and ExtremeMode.speed_for_time(top_t * 0.5) < ExtremeMode.top_speed() - 4.0,
			"%.0f -> %.0f -> %.0f m/s" % [ExtremeMode.speed_for_time(0.0), ExtremeMode.speed_for_time(top_t * 0.5), ExtremeMode.speed_for_time(top_t)])
		var k := ExtremeMode.curve_t(1.0)
		_check("%s: phases follow the level's curve" % diff, ExtremeMode.phase_for_time(10.0 / k) == 0
			and ExtremeMode.phase_for_time(150.0 / k) == 4)
	_check("levels: Nightmare tops out soonest and fastest", float(tops["nightmare"][0]) < float(tops["extreme"][0])
		and float(tops["extreme"][0]) < float(tops["hard"][0]) and float(tops["nightmare"][1]) > float(tops["extreme"][1])
		and float(tops["extreme"][1]) > float(tops["hard"][1]), str(tops))
	_check("levels: Hard forgives one crash, the others none", int(ExtremeMode.DIFFICULTY_RULES["hard"]["spare"]) == 1
		and int(ExtremeMode.DIFFICULTY_RULES["extreme"]["spare"]) == 0 and int(ExtremeMode.DIFFICULTY_RULES["nightmare"]["spare"]) == 0)
	_check("levels: fewer Shields and more events at harder levels",
		int(ExtremeMode.DIFFICULTY_RULES["hard"]["shield_every"]) < int(ExtremeMode.DIFFICULTY_RULES["nightmare"]["shield_every"])
		and (ExtremeMode.DIFFICULTY_RULES["nightmare"]["events"] as Vector2).y < (ExtremeMode.DIFFICULTY_RULES["hard"]["events"] as Vector2).x)

	# Speedometer units: believable numbers for each ride at its top speed.
	var shown := {}
	for ride in ["runner", "bike", "car", "boat"]:
		ExtremeMode.configure(ride, "nightmare")
		shown[ride] = ExtremeMode.display_speed(ExtremeMode.top_speed(), ride)
	_check("units: runner tops at a sprinter's km/h (<= 45)", int(shown["runner"][0]) <= 45 and str(shown["runner"][1]).contains("কিমি"), str(shown["runner"]))
	_check("units: bike tops at a racing cyclist's km/h (<= 65)", int(shown["bike"][0]) <= 65, str(shown["bike"]))
	_check("units: car shows race-car km/h (>= 150)", int(shown["car"][0]) >= 150, str(shown["car"]))
	_check("units: boat shows knots", str(shown["boat"][1]) == "নট" and int(shown["boat"][0]) <= 50, str(shown["boat"]))

	# Weather and sky (no events planned).
	# Checked on a map with no fixed theme (Kuakata keeps its golden evening
	# and the firefly river its night, whatever map is saved).
	ExtremeMode.configure("car", "extreme")
	ExtremeEvents.reset(1, "car", Vector2(9999.0, 9999.0), 99999.0)
	var keep_weather_map := ExtremeMaps.override_map
	var keep_weather_theme := ExtremeMaps.override_theme
	ExtremeMaps.override_map = "marine_drive"
	ExtremeMaps.override_theme = ExtremeMaps.default_theme("marine_drive")
	var kc := ExtremeMode.curve_t(1.0)
	_check("weather: sun, then rain, then storm", ExtremeMode.weather_for_time(20.0 / kc) == "sun"
		and ExtremeMode.weather_for_time(70.0 / kc) == "rain" and ExtremeMode.weather_for_time(100.0 / kc) == "storm")
	ExtremeMaps.override_map = keep_weather_map
	ExtremeMaps.override_theme = keep_weather_theme
	var smooth := true
	for i in 3000:
		var t := float(i) * 0.1
		if absf(ExtremeMode.daylight_for_time(t + 0.1) - ExtremeMode.daylight_for_time(t)) > 0.03:
			smooth = false
	_check("sky: changes smoothly (no jumps)", smooth)

	# Random events: seeded, spaced, each ride gets its own kinds.
	for ride in ["car", "boat"]:
		ExtremeEvents.reset(77, ride, Vector2(28.0, 38.0), 24.0, 1800.0)
		var kinds := {}
		var spaced := true
		var last_end := -100.0
		for e: Dictionary in ExtremeEvents.schedule:
			kinds[str(e["kind"])] = true
			if float(e["start"]) - last_end < 28.0 - 0.01:
				spaced = false
			last_end = float(e["end"])
		var wrong := false
		for k: String in kinds:
			if not (ExtremeEvents.KINDS[k]["rides"] as Array).has(ride):
				wrong = true
		_check("events %s: %d kinds over 30 min, spaced, only the ride's own" % [ride, kinds.size()], kinds.size() >= 6 and spaced and not wrong, str(kinds.keys()))
	ExtremeEvents.reset(5, "car", Vector2(28.0, 38.0))
	var a: Array = ExtremeEvents.schedule.duplicate(true)
	ExtremeEvents.reset(5, "car", Vector2(28.0, 38.0))
	_check("events: same seed, same events", a == ExtremeEvents.schedule)
	var storm_at := -1.0
	for e: Dictionary in ExtremeEvents.schedule:
		if str(e["kind"]) == "storm":
			storm_at = float(e["start"]) + 1.0
			break
	_check("events: a sudden storm changes the weather", storm_at < 0.0 or ExtremeMode.weather_for_time(storm_at) == "storm")

	# Curved track.
	for diff in ExtremeMode.DIFFICULTIES:
		ExtremeTrack.reset(42, "car", diff)
		var max_k := 0.0
		var turns := 0
		var was_turning := false
		var finite := true
		for i in 600:
			var s := float(i) * 10.0
			var c := absf(ExtremeTrack.curvature(s))
			max_k = maxf(max_k, c)
			if c > 0.0005 and not was_turning:
				turns += 1
			was_turning = c > 0.0005
			for p: Vector2 in ExtremeTrack.bend_samples(s):
				if not (is_finite(p.x) and is_finite(p.y)):
					finite = false
		# A winding hill road (Bandarban, Sajek) tightens the level's turns.
		var turn_scale := float(ExtremeMaps.track_rules(ExtremeMaps.current()).get("turn", 1.0))
		var r_min: float = (ExtremeTrack.TURN_RADIUS[diff] as Vector2).x * turn_scale
		_check("track %s: real turns in 6 km, none tighter than %d m" % [diff, int(r_min)], turns >= 8 and max_k <= 1.0 / r_min + 0.0001 and finite,
			"%d turns, tightest %.0f m" % [turns, 1.0 / maxf(max_k, 0.00001)])
	# A map with both kinds of set piece (Madhabkunda) gets both; the maps
	# built round one (the Padma Bridge, the Karnaphuli Tunnel) always get
	# theirs.
	var keep_override := ExtremeMaps.override_map
	ExtremeMaps.override_map = "madhabkunda"
	ExtremeTrack.reset(42, "runner", "extreme")
	var piece_kinds := {}
	for i in 1000:
		var piece := ExtremeTrack.piece_at(float(i) * 10.0)
		if not piece.is_empty():
			piece_kinds[str(piece["kind"])] = true
	_check("track: bridges and tunnels come up", piece_kinds.has("bridge") and piece_kinds.has("tunnel"), str(piece_kinds.keys()))
	for pair: Array in [["padma_bridge", "bridge"], ["karnaphuli_tunnel", "tunnel"]]:
		ExtremeMaps.override_map = str(pair[0])
		ExtremeTrack.reset(42, "car", "extreme")
		var count := 0
		var other := 0
		var last := ""
		for i in 600:
			var piece := ExtremeTrack.piece_at(float(i) * 10.0)
			if piece.is_empty():
				last = ""
				continue
			var id := "%s@%d" % [piece["kind"], int(piece["start"])]
			if id != last:
				if str(piece["kind"]) == str(pair[1]):
					count += 1
				else:
					other += 1
			last = id
		_check("track: %s gets its %s again and again" % [pair[0], pair[1]], count >= 3 and other == 0, "%d %s, %d other" % [count, pair[1], other])
	ExtremeMaps.override_map = keep_override
	_check("track: calm straight start", absf(ExtremeTrack.curvature(50.0)) < 0.00001)

	_check("sound: limiter ceiling below 0 dB", ExtremeAudio.CEILING_DB < 0.0)
	_check("sound: loudness grows with the run, smoothly", ExtremeMode.intensity_for_time(0.0) < 0.05
		and is_equal_approx(ExtremeMode.intensity_for_time(ExtremeMode.top_time() * 2.0), 1.0))
	_check("sound: music-free style is the default", ExtremeMode.SOUND_CINEMATIC == ExtremeMode.SOUNDS[0])

	# Settings and records (on a copy of the save, put back afterwards).
	var keep_records: Variant = SaveManager.get_setting(ExtremeMode.KEY_RECORDS, {})
	var keep_enabled: Variant = SaveManager.get_setting(ExtremeMode.KEY_ENABLED, true)
	SaveManager.set_setting(ExtremeMode.KEY_RECORDS, {})
	var first := ExtremeMode.submit_run("car", 1200, 800, 61.0, "extreme")
	var lower := ExtremeMode.submit_run("car", 900, 950, 50.0, "extreme")
	var rec := ExtremeMode.get_record("car", "extreme")
	_check("records: first run is a record", bool(first.get("score", false)))
	_check("records: best of each kept on its own", int(rec.get("score", 0)) == 1200 and int(rec.get("distance", 0)) == 950
		and is_equal_approx(float(rec.get("time", 0.0)), 61.0) and int(rec.get("runs", 0)) == 2, str(rec))
	_check("records: a lower score is not a record", not bool(lower.get("score", true)) and bool(lower.get("distance", false)))
	_check("records: per ride (bike untouched)", int(ExtremeMode.get_record("bike", "extreme").get("runs", 0)) == 0)
	ExtremeMode.submit_run("car", 400, 300, 20.0, "nightmare")
	_check("records: per level (Nightmare kept apart)", int(ExtremeMode.get_record("car", "nightmare").get("score", 0)) == 400
		and int(ExtremeMode.get_record("car", "extreme").get("score", 0)) == 1200 and int(ExtremeMode.get_record("car", "hard").get("runs", 0)) == 0)
	var saved: Dictionary = SaveManager.get_setting(ExtremeMode.KEY_RECORDS, {})
	_check("records: written to the save", saved.has("car") and saved.has("car:nightmare"))
	ExtremeMode.set_enabled(false)
	_check("grown-up switch: Extreme can be turned off", not ExtremeMode.is_enabled())
	SaveManager.set_setting(ExtremeMode.KEY_ENABLED, keep_enabled)
	SaveManager.set_setting(ExtremeMode.KEY_RECORDS, keep_records)
	ExtremeMode.set_difficulty(keep_diff)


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
	var lanes: Array = []
	var alts: Array = []

	func x_at(rel_z: float) -> float:
		if not moving:
			return x
		var t := clampf(inverse_lerp(start_z, end_z, rel_z), 0.0, 1.0)
		t = t * t * (3.0 - 2.0 * t)
		return lerpf(from_x, to_x, t)


# =============================================================================
# Phase 2: maps, themes, saves, plane rows
# =============================================================================

func _check_maps() -> void:
	var old_ids := {"runner": ["village", "sundarbans"], "car": ["marine_drive", "village_road"],
		"bike": ["tea_garden"], "boat": ["haor", "guava_canal"]}
	var ok_old := true
	for ride: String in old_ids:
		for id: String in old_ids[ride]:
			if not ExtremeMode.RIDE_PLACES[ride].has(id) or ExtremeMaps.ride_of(id) == "":
				ok_old = false
	_check("maps: every old map id is still there", ok_old)
	var counts := {}
	var ok_new := true
	for ride: String in ExtremeMaps.RIDE_MAPS:
		counts[ride] = (ExtremeMaps.RIDE_MAPS[ride] as Array).size()
		for id: String in ExtremeMaps.RIDE_MAPS[ride]:
			if not ExtremeMaps.exists(id) or ExtremeMaps.name_of(id) == "":
				ok_new = false
	_check("maps: 6 runner, 6 bike and 6 plane maps, 8 car, 7 boat", int(counts["runner"]) == 6 and int(counts["car"]) == 8
		and int(counts["bike"]) == 6 and int(counts["boat"]) == 7 and int(counts["plane"]) == 6 and ok_new, str(counts))
	# Phase 4: every plane map's own obstacles build, and each sky scene
	# has its ground (water, street or cloud sea).
	var base_kinds := ["balloon", "kite", "cloud_wall", "peak_low", "peak_mid", "cloud_tower"]
	var props_ok := true
	var props_detail := ""
	var rng := RandomNumberGenerator.new()
	for id: String in ExtremeMaps.RIDE_MAPS["plane"]:
		for role: String in ["small", "top", "wall", "low", "mid", "tower"]:
			var kind := ExtremeMaps.sky_prop(id, role)
			if base_kinds.has(kind):
				continue
			var holder := Node3D.new()
			rng.seed = 77
			if not ExtremeMapProps.has(kind) or not ExtremeMapProps.build_into(holder, kind, rng) or holder.get_child_count() == 0:
				props_ok = false
				props_detail += "%s/%s=%s " % [id, role, kind]
			holder.free()
	_check("plane maps: every map's own obstacles build", props_ok, props_detail)
	# Phase 2b: the bike's old village road is now the paddy path (the car
	# keeps its own village road); every runner and bike map has its own
	# dressed scene; the firefly village starts at night.
	var keep_bike := ExtremeMode.get_place("bike")
	SaveManager.set_setting(ExtremeMode.KEY_PLACE % "bike", "village_road")
	var moved := ExtremeMode.get_place("bike")
	ExtremeMode.set_place("bike", keep_bike)
	_check("saves: the bike's old village road opens the paddy path", moved == "paddy_path", moved)
	_check("maps: the car keeps its village road", ExtremeMode.RIDE_PLACES["car"].has("village_road") and ExtremeMaps.ride_of("village_road") == "car")
	var dressed := true
	var dress_detail := ""
	for ride: String in ["runner", "bike", "car", "boat"]:
		for id: String in ExtremeMaps.RIDE_MAPS[ride]:
			if ExtremeMaps.info(id).has("old"):
				continue
			if not ExtremeMapDress.handles(ExtremeMaps.scene_of(id)):
				dressed = false
				dress_detail += id + " "
	_check("maps: every new map (runner, bike, car, boat) dresses its own scene", dressed, dress_detail)
	# Phase 3: the boat's guava canal is now Extreme's own floating market;
	# every new boat map is water, every new car map a paved road.
	var water_ok := ExtremeMaps.scene_of("guava_canal") == "guava_market"
	for id: String in ["guava_canal", "kaptai_lake", "jaflong", "firefly_river", "sundarbans_canal", "st_martin"]:
		if not ExtremeMaps.is_water_scene(ExtremeMaps.scene_of(id)):
			water_ok = false
	for id: String in ["bandarban", "dhaka_city", "sajek_road", "kuakata"]:
		if not bool(ExtremeMaps.info(id).get("paved", false)):
			water_ok = false
	_check("maps: new boat maps are water, new car maps paved, guava canal is the floating market", water_ok)
	_check("themes: the firefly river starts at night, Kuakata at golden hour",
		ExtremeMaps.default_theme("firefly_river") == "night" and ExtremeMaps.default_theme("kuakata") == "golden")
	_check("themes: the firefly village starts at night, other maps on auto",
		ExtremeMaps.default_theme("firefly_village") == "night" and ExtremeMaps.default_theme("padma_bridge") == "auto",
		ExtremeMaps.default_theme("firefly_village"))
	var kinds_ok := true
	var kinds_detail := ""
	for kind: String in ["fair_stall", "fair_bench", "mangrove_log", "tea_hedge", "bamboo_fallen", "pine_log",
			"bus", "palm_fallen", "guava_boat", "houseboat", "stone_pile", "stone_boat", "lantern_boat"]:
		var holder := Node3D.new()
		ExtremeMapProps.build_into(holder, kind, RandomNumberGenerator.new())
		if holder.get_child_count() == 0:
			kinds_ok = false
			kinds_detail += kind + " "
		holder.free()
	_check("blocks: the new block kinds all build", kinds_ok, kinds_detail)
	var pics_ok := true
	for ride: String in ExtremeMaps.RIDE_MAPS:
		for id: String in ExtremeMaps.RIDE_MAPS[ride]:
			if not ResourceLoader.exists("res://assets/premium/ui/extreme_maps/%s.jpg" % id):
				pics_ok = false
	_check("maps: every map card has its picture", pics_ok)
	# Saves: a chosen map comes back; a broken saved id falls back safely;
	# an old saved place still works.
	var keep_runner := ExtremeMode.get_place("runner")
	ExtremeMode.set_place("runner", "mahasthangarh")
	var back := ExtremeMode.get_place("runner")
	SaveManager.set_setting(ExtremeMode.KEY_PLACE % "runner", "no_such_map")
	var fallback := ExtremeMode.get_place("runner")
	ExtremeMode.set_place("runner", "village")
	var old_back := ExtremeMode.get_place("runner")
	ExtremeMode.set_place("runner", keep_runner)
	_check("saves: a chosen map is kept", back == "mahasthangarh", back)
	_check("saves: an unknown saved map falls back to a real one", ExtremeMode.RIDE_PLACES["runner"].has(fallback), fallback)
	_check("saves: an old saved map still works", old_back == "village", old_back)
	# Themes: kept per map, and each one's weather and light make sense.
	var keep_theme := ExtremeMaps.get_theme("padma_bridge")
	ExtremeMaps.set_theme("padma_bridge", "night")
	ExtremeMaps.set_theme("kaptai", "fog")
	_check("themes: kept per map", ExtremeMaps.get_theme("padma_bridge") == "night" and ExtremeMaps.get_theme("kaptai") == "fog")
	ExtremeMaps.set_theme("padma_bridge", "no_such_theme")
	_check("themes: an unknown theme is refused", ExtremeMaps.get_theme("padma_bridge") == "night")
	ExtremeMaps.set_theme("padma_bridge", keep_theme)
	ExtremeMaps.set_theme("kaptai", "auto")
	var weathers := ["sun", "rain", "storm", "fog"]
	var ok_weather := true
	var detail := ""
	for theme: String in ExtremeMaps.THEMES:
		if theme == "auto":
			continue   # "auto" keeps the ride's own weather plan
		for ct: float in [0.0, 60.0, 180.0, 400.0]:
			var w := ExtremeMaps.theme_weather(theme, ct)
			if not weathers.has(w):
				ok_weather = false
				detail += "%s@%d=%s " % [theme, int(ct), w]
	_check("themes: every theme gives a real weather all run", ok_weather, detail)
	_check("themes: rain starts wet, morning starts dry, night starts dark",
		ExtremeMaps.theme_weather("rain", 0.0) == "rain" and ExtremeMaps.theme_weather("morning", 0.0) == "sun"
		and ExtremeMaps.theme_daylight("night", 0.0) >= 1.5,
		"%s %s %.1f" % [ExtremeMaps.theme_weather("rain", 0.0), ExtremeMaps.theme_weather("morning", 0.0), ExtremeMaps.theme_daylight("night", 0.0)])
	var smooth := true
	for theme: String in ExtremeMaps.THEMES:
		var last := ExtremeMaps.theme_daylight(theme, 0.0)
		var ct := 0.5
		while ct < 400.0:
			var d := ExtremeMaps.theme_daylight(theme, ct)
			if absf(d - last) > 0.08:
				smooth = false
			last = d
			ct += 0.5
	_check("themes: light changes smoothly", smooth)
	# Phase 4: twelve themes, each with a short chip name and a sky.
	var names_ok := ExtremeMaps.THEMES.size() == 12
	for theme: String in ExtremeMaps.THEMES:
		if not ExtremeMaps.THEME_SHORT.has(theme) or not ExtremeMaps.THEME_NAMES.has(theme) or not ExtremeMaps.THEME_COLORS.has(theme):
			names_ok = false
	_check("themes: twelve, each with a name, chip name and colour", names_ok)
	var season_ok := true
	for theme: String in ["spring", "autumn", "winter", "monsoon", "ramadan", "eid"]:
		var sky := ExtremeMaps.theme_sky(theme, 0.0)
		if sky.size() != 3 or str(sky[0]) == "":
			season_ok = false
	_check("themes: each season and festival has its own sky", season_ok)
	_check("themes: Ramadan and Eid are evening-to-night, winter is foggy",
		ExtremeMaps.theme_daylight("ramadan", 30.0) >= 1.0 and ExtremeMaps.theme_daylight("eid", 30.0) >= 1.0
		and ExtremeMaps.theme_fog("winter", 0.0) >= 0.5,
		"%.1f %.1f %.2f" % [ExtremeMaps.theme_daylight("ramadan", 30.0), ExtremeMaps.theme_daylight("eid", 30.0), ExtremeMaps.theme_fog("winter", 0.0)])
	# The plane's garage.
	var keep_plane := PlaneRig.get_plane()
	var keep_paint := PlaneRig.get_paint()
	PlaneRig.set_plane("commercial")
	PlaneRig.set_paint("forest")
	PlaneRig.set_plane("no_such_plane")
	_check("garage: aircraft and paint are kept, bad ids refused", PlaneRig.get_plane() == "commercial" and PlaneRig.get_paint() == "forest")
	var models_ok := true
	for id: String in PlaneRig.PLANE_ORDER:
		var m := PlaneRig.build_model(id, "sky")
		if m.get_child_count() == 0:
			models_ok = false
		m.free()
	_check("garage: all six aircraft load", models_ok and PlaneRig.PLANE_ORDER.size() == 6, str(PlaneRig.PLANE_ORDER))
	_check("garage: the stunt plane is marked for its roll and smoke", bool(PlaneRig.PLANES["stunt"].get("stunt", false)))
	PlaneRig.set_plane(keep_plane)
	PlaneRig.set_paint(keep_paint)

	# The car, bike and boat garage (Extreme's own, before a run).
	var GarageScript: GDScript = load("res://scripts/extreme/extreme_garage.gd")
	var built_ok := true
	var closed_ok := true
	var built_names: Array[String] = []
	for ride: String in ["car", "bike", "boat"]:
		if not bool(GarageScript.call("has_garage", ride)):
			built_ok = false
		for entry: Dictionary in GarageScript.call("get_rides", ride):
			var id := str(entry["id"])
			for paint: String in GarageScript.PAINT_ORDER:
				var info: Dictionary = entry.duplicate()
				info.merge({"mode": ride, "paint": paint, "extreme_garage": true}, true)
				var m: Node3D = GarageScript.call("build", info)
				if m == null:
					built_ok = false
					built_names.append("%s/%s/%s" % [ride, id, paint])
					continue
				if not bool(m.get_meta("closed", false)):
					closed_ok = false
				m.free()
	_check("garage: every car, bike and boat builds in every paint", built_ok, str(built_names))
	_check("garage: nobody rides on a vehicle (only the runner is a person)", closed_ok)
	_check("garage: six cars, a bike, six boats", (GarageScript.call("get_rides", "car") as Array).size() == 6
		and (GarageScript.call("get_rides", "bike") as Array).size() == 1
		and (GarageScript.call("get_rides", "boat") as Array).size() == 6)
	_check("garage: the runner has no garage", not bool(GarageScript.call("has_garage", "runner")))
	# Kenney's pale watercraft colours wash out white in the sun: every boat
	# surface that the player sees gets a deeper colour.
	var pale: Array[String] = []
	for entry: Dictionary in GarageScript.call("get_rides", "boat"):
		var info: Dictionary = entry.duplicate()
		info.merge({"mode": "boat", "paint": "own", "extreme_garage": true}, true)
		var m: Node3D = GarageScript.call("build", info)
		if m == null:
			continue
		for node: Node in m.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			for i in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(i)
				if mat is BaseMaterial3D and (mat as BaseMaterial3D).albedo_color.v > 0.7:
					pale.append("%s/%s" % [str(entry["id"]), mat.resource_name])
		m.free()
	_check("garage: no boat surface is pale enough to glare white", pale.is_empty(), str(pale))

	# Phase 5: phone speed. Plain-coloured parts of a map model share one
	# surface (one draw call) instead of one per colour.
	var DressScript: GDScript = load("res://scripts/extreme/extreme_map_dress.gd")
	var tower: ArrayMesh = DressScript.call("mesh_for", "night_brick_13")
	var house: ArrayMesh = DressScript.call("mesh_for", "night_house")
	_check("phone speed: a night tower is at most two draw calls (was five)", tower != null and tower.get_surface_count() <= 2,
		str(tower.get_surface_count() if tower != null else -1))
	_check("phone speed: a night house is at most two draw calls (was seven)", house != null and house.get_surface_count() <= 2,
		str(house.get_surface_count() if house != null else -1))
	_check("phone speed: the shared plain material paints with vertex colours",
		tower != null and tower.surface_get_material(0) is StandardMaterial3D
		and (tower.surface_get_material(0) as StandardMaterial3D).vertex_color_use_as_albedo)
	var lit_ok := false
	if tower != null:
		for i in tower.get_surface_count():
			var mat := tower.surface_get_material(i) as StandardMaterial3D
			if mat != null and mat.emission_enabled:
				lit_ok = true
	_check("phone speed: the tower's lit windows still glow", lit_ok)

	# Phase 5: photographed skies (HDRI), Extreme only.
	var SkyScript: GDScript = load("res://scripts/extreme/extreme_sky.gd")
	var noon_pc_high := str(SkyScript.call("file_for", "qwantani_noon_puresky", "high", false))
	var noon_pc_medium := str(SkyScript.call("file_for", "qwantani_noon_puresky", "medium", false))
	var noon_pc_low := str(SkyScript.call("file_for", "qwantani_noon_puresky", "low", false))
	var noon_phone_high := str(SkyScript.call("file_for", "qwantani_noon_puresky", "high", true))
	_check("sky: a PC on Medium uses 2K, on Low 1K", noon_pc_medium.contains("_2k.") and noon_pc_low.contains("_1k."), "%s | %s" % [noon_pc_medium, noon_pc_low])
	_check("sky: a PC on High falls back to 2K when there is no 4K file", noon_pc_high.contains("_2k.") or noon_pc_high.contains("_4k."), noon_pc_high)
	_check("sky: a phone uses 1K even on High", noon_phone_high.contains("_1k."), noon_phone_high)
	_check("sky: the big local sky folder is git-ignored and left out of phone and web builds",
		FileAccess.get_file_as_string("res://.gitignore").contains("assets/premium/sky/hdri_local/*")
		and FileAccess.get_file_as_string("res://export_presets.cfg").count("assets/premium/sky/hdri_local/*") == 2)
	var missing: Array[String] = []
	for slot: String in ["day", "sunset", "dusk", "night", "overcast"]:
		if str(SkyScript.call("path_for", slot)).is_empty():
			missing.append(slot)
	_check("sky: all five skies (day, sunset, dusk, night, overcast) are in the project", missing.is_empty(), str(missing))
	# Plane-storm speed (phones): the 3D picture drops in resolution while a
	# scene stays under 50 FPS, and comes back once it is smooth again.
	var AutoScale: GDScript = load("res://scripts/extreme/extreme_auto_scale.gd")
	var keep_scale := get_viewport().scaling_3d_scale
	get_viewport().scaling_3d_scale = 0.8
	var auto: Node = AutoScale.new()
	auto.set("force", true)
	add_child(auto)
	auto.set("fps_override", 36.0)
	for i in 40:
		auto.call("_process", 0.5)
	var lowest: float = auto.call("current_scale")
	auto.set("fps_override", 60.0)
	for i in 120:
		auto.call("_process", 0.5)
	var restored: float = auto.call("current_scale")
	_check("phone speed: a slow scene lowers the 3D resolution, never under 60%", absf(lowest - 0.6) < 0.01, str(lowest))
	_check("phone speed: a smooth scene brings the resolution back to its level's own", absf(restored - 0.8) < 0.01, str(restored))
	auto.set("fps_override", 54.0)
	auto.call("_process", 10.0)
	_check("phone speed: between 50 and 58 FPS the resolution stays put", absf(float(auto.call("current_scale")) - 0.8) < 0.01)
	remove_child(auto)
	auto.free()
	_check("phone speed: leaving the run restores the level's resolution", absf(get_viewport().scaling_3d_scale - 0.8) < 0.01, str(get_viewport().scaling_3d_scale))
	var pc_auto: Node = AutoScale.new()
	add_child(pc_auto)
	_check("phone speed: a PC keeps its full resolution (the auto scale stays off)", not pc_auto.is_processing())
	remove_child(pc_auto)
	pc_auto.free()
	get_viewport().scaling_3d_scale = keep_scale

	var env := Environment.new()
	env.sky = Sky.new()
	var procedural := ProceduralSkyMaterial.new()
	env.sky.sky_material = procedural
	var day_ok := bool(SkyScript.call("apply", env, "noon", "evening", 0.0, 0.0, 0.0, Vector3(0.3, 0.8, 0.2)))
	_check("sky: a noon run gets the photographed sky", day_ok and env.sky.sky_material is ShaderMaterial)
	SkyScript.set("level_override", "low")
	SkyScript.call("apply", env, "noon", "evening", 0.0, 0.0, 0.0, Vector3(0.3, 0.8, 0.2))
	_check("sky: Low draws a small sky reflection map", env.sky.radiance_size == Sky.RADIANCE_SIZE_32, str(env.sky.radiance_size))
	SkyScript.set("level_override", "")
	for slot: String in ["sunset", "dusk", "night", "overcast"]:
		if str(SkyScript.call("path_for", slot)).is_empty():
			env.sky.sky_material = procedural
			var used := bool(SkyScript.call("apply", env, "evening" if slot != "dusk" else "morning", "night" if slot == "night" else "evening", 1.0 if slot == "night" else 0.0, 0.0, 0.0, Vector3.UP))
			_check("sky: with no %s file the procedural sky stays" % slot, not used and env.sky.sky_material == procedural)
	var keep_boat: String = GarageScript.call("get_selected", "boat")
	var keep_boat_paint: String = GarageScript.call("get_paint", "boat")
	GarageScript.call("select", "boat", "tug")
	GarageScript.call("set_paint", "boat", "black")
	GarageScript.call("select", "boat", "no_such_boat")
	GarageScript.call("set_paint", "boat", "no_such_paint")
	var cur: Dictionary = GarageScript.call("current", "boat")
	_check("garage: the chosen boat and paint are kept, bad ids refused", str(cur.get("id", "")) == "tug"
		and str(cur.get("paint", "")) == "black", str(cur))
	GarageScript.call("select", "boat", keep_boat)
	GarageScript.call("set_paint", "boat", keep_boat_paint)
	var launch_ok := true
	for ride: String in ["car", "bike", "boat", "plane"]:
		var LaunchScript: GDScript = load("res://scripts/extreme/extreme_launch.gd")
		if (LaunchScript.call("garage_rides", ride) as Array).is_empty() or (LaunchScript.call("garage_paints", ride) as Array).size() < 3:
			launch_ok = false
	_check("garage: the launcher offers a garage for car, bike, boat and plane", launch_ok)

	# Sound: each ride and each kind of place sounds different.
	var ride_streams := {}
	for ride: String in ExtremeMaps.RIDES:
		ride_streams[ride] = ExtremeAudio.layer_stream("ride", ride)
	_check("sound: every ride has its own sound", ride_streams["car"] != ride_streams["bike"]
		and ride_streams["plane"] != ride_streams["runner"] and ride_streams["bike"] != ride_streams["runner"]
		and ride_streams["plane"] != ride_streams["car"] and not ride_streams.values().has(null))
	_check("sound: car, bike and runner use the recorded files", ride_streams["car"] is AudioStreamOggVorbis
		and ride_streams["bike"] is AudioStreamOggVorbis and ride_streams["runner"] is AudioStreamOggVorbis)
	_check("sound: boat has water on the hull, others don't", ExtremeAudio.layers_for("boat", "haor", "nature").has("hull")
		and not ExtremeAudio.layers_for("car", "dhaka_city", "nature").has("hull"))
	_check("sound: the sea coast has waves", ExtremeAudio.layers_for("car", "marine_drive", "nature").has("surf")
		and ExtremeAudio.layers_for("boat", "st_martin", "nature").has("surf"))
	_check("sound: rivers and lakes have flowing water", ExtremeAudio.layers_for("boat", "kaptai_lake", "nature").has("water")
		and ExtremeAudio.layers_for("car", "padma_bridge", "nature").has("water"))
	_check("sound: the city has traffic, not birds", ExtremeAudio.layers_for("car", "dhaka_city", "nature").has("city")
		and not ExtremeAudio.layers_for("car", "dhaka_city", "nature").has("birds"))
	_check("sound: land has birds by day and frogs at night", ExtremeAudio.layers_for("bike", "tea_garden", "nature").has("birds")
		and ExtremeAudio.layers_for("runner", "firefly_village", "nature").has("night"))
	_check("sound: the plane hears the wind, and the sea below the Bay", not ExtremeAudio.layers_for("plane", "storm_sky", "nature").has("birds")
		and ExtremeAudio.layers_for("plane", "bay_sky", "nature").has("surf"))
	_check("sound: every map has rain for the weather", ExtremeAudio.layers_for("plane", "sajek_sky", "nature").has("rain")
		and ExtremeAudio.layer_stream("rain", "car") is AudioStreamOggVorbis)
	var places_ok := true
	for map_id: String in ExtremeMaps.MAPS:
		var place := ExtremeAudio.place_of(map_id)
		if ExtremeMaps.ride_of(map_id) == "plane" and place != "sky":
			places_ok = false
		for key: String in ExtremeAudio.layers_for(ExtremeMaps.ride_of(map_id), map_id, "cinematic"):
			if ExtremeAudio.layer_stream(key, ExtremeMaps.ride_of(map_id)) == null:
				places_ok = false
	_check("sound: every map's layers load", places_ok)
	# Learning is not touched by any of this.
	_check("learning: the plane is Extreme only", not AdventureMode.is_plane())
	_check("learning: the new maps are Extreme only", not GameManager.is_extreme_mode())


## Builds plane runs and walks them cell by cell (3 lanes x 3 heights): from
## where the plane can be, which cells it can reach by the next row (with the
## time between rows), and which of those no hazard covers. That set must
## never be empty.
func _check_plane_rows(seeds: int, seconds: float) -> void:
	print("--- plane rows ---")
	var dead := 0
	var rows := 0
	var types := {}
	var first_fail := ""
	var keep_diff := ExtremeMode.get_difficulty()
	var keep_plane_map := ExtremeMode.get_place("plane")
	for diff: String in ["hard", "extreme", "nightmare"]:
		ExtremeMode.set_difficulty(diff)
		for seed_value in seeds:
			# Each seed flies a different plane map, so every map's own
			# obstacles are walked too.
			var plane_maps: Array = ExtremeMaps.RIDE_MAPS["plane"]
			ExtremeMode.set_place("plane", str(plane_maps[seed_value % plane_maps.size()]))
			var metres := 0.0
			var tt := 0.0
			while tt < seconds:
				metres += ExtremeMode.speed_for_time(tt) * 0.5
				tt += 0.5
			var hazards := _build_track("plane", 9100 + seed_value, metres)
			var by_z := {}
			for h: Haz in hazards:
				if h.kind == "pickup" or h.kind == "ring":
					continue
				var key := snappedf(h.track_z, 0.01)
				if not by_z.has(key):
					by_z[key] = []
				for lane in h.lanes:
					for a in (h.alts if not h.alts.is_empty() else [0, 1, 2]):
						(by_z[key] as Array).append(int(a) * 3 + int(lane))
			var can: Array[int] = [4]
			var last_t := 0.0
			for row: Dictionary in ExtremeSpawner.planned:
				rows += 1
				types[str(row.get("type", ""))] = true
				var key := snappedf(float(row["z"]), 0.01)
				var blocked: Array = by_z.get(key, [])
				var dt := float(row["t"]) - last_t
				last_t = float(row["t"])
				var steps := 0 if dt < 0.5 else 1 + int(dt >= 0.85) + int(dt >= 1.2) + int(dt >= 1.55)
				var next: Array[int] = []
				for c in 9:
					if blocked.has(c):
						continue
					for f in can:
						if absf(c % 3 - f % 3) + absf(c / 3 - f / 3) <= steps:
							next.append(c)
							break
				if next.is_empty():
					dead += 1
					if first_fail.is_empty():
						first_fail = "%s seed %d t %.1f type %s blocked %s from %s dt %.2f" % [diff, seed_value, float(row["t"]), str(row.get("type", "")), str(blocked), str(can), dt]
					next = [int(row["safe"])]
				can = next
	ExtremeMode.set_difficulty(keep_diff)
	ExtremeMode.set_place("plane", keep_plane_map)
	_check("plane: every row has a free cell the plane can reach (%d rows, 3 levels)" % rows, dead == 0 and rows > 100, first_fail)
	var want := ["scatter", "cloud_wall", "peaks", "tower", "ring", "kites"]
	var missing := []
	for k in want:
		if not types.has(k):
			missing.append(k)
	_check("plane: all six row kinds come up", missing.is_empty(), "missing %s" % str(missing))


## A real plane run: it flies, climbs and dives by key, and a hazard at its
## own height crashes it while one at another height does not.
func _check_live_plane() -> void:
	print("--- live plane run ---")
	ExtremeMode.set_ride("plane")
	ExtremeMode.set_difficulty("extreme")
	ExtremeMode.time_offset = 0.0
	GameManager.current_mode = ExtremeMode.MODE
	GameManager.current_visual_theme = "nature"
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	for i in 40:
		await _seconds(0.1)
		if GameManager.is_playing() and i > 10:
			break
	var player := get_tree().get_first_node_in_group("player") as Node3D
	var director := get_tree().get_first_node_in_group("extreme_director")
	_check("plane live: run starts with the aircraft", GameManager.is_playing() and player != null and player.get("plane_rig") != null)
	_check("plane live: starts at the middle height", absf(player.global_position.y - ExtremeMaps.PLANE_ALTS[1]) < 0.3, "%.2f" % player.global_position.y)
	_clear_path()
	player.call("extreme_jump")
	await _seconds(0.4)
	var high := player.global_position.y
	player.call("extreme_slide")
	player.call("extreme_slide")
	await _seconds(0.5)
	var low := player.global_position.y
	_check("plane live: up and down keys change height quickly", absf(high - ExtremeMaps.PLANE_ALTS[2]) < 0.3 and absf(low - ExtremeMaps.PLANE_ALTS[0]) < 0.3,
		"high %.2f low %.2f" % [high, low])
	# A block on the top height in the plane's lane: it flies under it.
	_clear_path()
	var above := _fake_block(player)
	above.set("alts", [2] as Array[int])
	await _seconds(0.6)
	_check("plane live: a hazard at another height is passed", GameManager.is_playing(), str(director.get("crash_reason")))
	if is_instance_valid(above):
		above.set("done", true)
		above.queue_free()
	# Obstacles it has flown past are gone before they reach the camera
	# (5.5 m behind), so a cloud tower or a ship's sails in the next lane
	# never fills the side of the screen.
	director.set("god_mode", true)
	var nearest := -100.0
	var seen := 0
	var t0 := 0.0
	while t0 < 3.0 and GameManager.is_playing():
		await get_tree().process_frame
		t0 += get_process_delta_time()
		for n in get_tree().get_nodes_in_group("extreme_hazards"):
			var hz := n as Node3D
			if hz == null or hz.has_meta("knocked") or not hz.is_visible_in_tree():
				continue
			var back: float = hz.global_position.z - float(hz.get("half_depth"))
			if back > 0.0:
				seen += 1
			nearest = maxf(nearest, back)
	director.set("god_mode", false)
	_check("plane live: obstacles it has passed are gone before the camera", seen > 0 and nearest < 4.0,
		"nearest back edge z %.1f, %d looks behind the plane" % [nearest, seen])
	# Now one at its own height (the fake blocks stand still right at the plane).
	_clear_path()
	var hit := _fake_block(player)
	hit.set("alts", [0] as Array[int])
	var t := 0.0
	while GameManager.is_playing() and t < 1.5:
		await get_tree().process_frame
		t += get_process_delta_time()
	_check("plane live: a hazard at its own height crashes it", not GameManager.is_playing(),
		"y %.2f alt %s grace %.2f powers %s done %s z %.1f" % [player.global_position.y, str(player.get("alt_level")),
		float(director.get("_grace")), str(director.get("powers")), str(hit.get("done")) if is_instance_valid(hit) else "freed",
		hit.global_position.z if is_instance_valid(hit) else 0.0])
	await _seconds(1.0)
	GameManager.go_to_menu()
	ExtremeMode.set_ride("car")
	_check("plane live: menu hands back to the letters game", not GameManager.is_extreme_mode() and not AdventureMode.is_plane())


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
			h.lanes = (child.get("lanes") as Array).duplicate()
			h.alts = (child.get("alts") as Array).duplicate()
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
			if h.kind == "gap" and ride == "car" and h.hw > 2.5:
				# A pit across the road: only a ramp lane gets over it.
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
	ExtremeMode.configure(ride, ExtremeMode.get_difficulty())
	var diff := ExtremeMode.current_difficulty()
	var crash_times: Array[float] = []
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
			crash_times.append(float(result.get("t", 0.0)))
			if detail.is_empty():
				detail = "seed %d: %s" % [1000 + s, str(result["why"])]
			var ct := float(result.get("t", 0.0))
			if REACTION > 0.3:
				continue  # a slower reaction is a human test: crashes are expected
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
	var top := _mean_gap(ExtremeMode.top_time() + 10.0, seconds)
	early = _mean_gap(10.0, 40.0)
	var tag := "%s/%s" % [ride, diff]
	if REACTION > 0.3:
		crash_times.sort()
		print("HUMAN %s reaction %.2f s: %d of %d runs crashed, crash times %s" % [tag, REACTION, crashes, seeds,
			str(crash_times.map(func(v: float) -> int: return int(v)))])
		return
	if seconds > ExtremeMode.top_time() + 30.0:
		_check("%s: rows tighter at the top level than at the start" % tag, top < early - 0.1, "%.2f s -> %.2f s between rows" % [early, top])
	_check("%s solvable: bot survives %d runs of %d s (no impossible row)" % [tag, seeds, int(seconds)], crashes == 0,
		"%d crashes, %d rows, %d ms %s" % [crashes, total_rows, ms, detail])
	_check("%s: all five phases reached" % tag, phases_seen.size() == 5, str(phases_seen.keys()))
	var want: Array[String] = ["single", "double", "moving", "bend"]
	if ride == "car":
		want.append("ramp_gap")
	var events_by_ride := {
		"car": ["rush", "rockfall", "flood"], "bike": ["rush", "rockfall", "flood"],
		"runner": ["rush", "rockfall", "flood"], "boat": ["rapids", "giant_wave", "pillars"],
	}
	if seconds >= 200.0:  # events come every 20-50 s, so only a long run sees them all
		# Bridge pillars only come on a map whose track has bridges (St Martin
		# has open sea and no bridges at all).
		var rules := ExtremeMaps.track_rules(ExtremeMaps.current())
		var bridges := float(rules["piece_chance"]) > 0.0 and (rules["pieces"] as Dictionary).has("bridge")
		for k: String in events_by_ride.get(ride, []):
			if k == "pillars" and not bridges:
				continue
			want.append(k)
	var missing: Array[String] = []
	for k in want:
		if not kinds_seen.has(k):
			missing.append(k)
	_check("%s: row kinds used (%s)" % [tag, ", ".join(want)], missing.is_empty(), "missing %s, seen %s" % [str(missing), str(kinds_seen.keys())])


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
		# A new decision when the row, or what the bot can see of it, changes.
		var seen_key := group_z * 10.0 + float(next_group.size()) * 0.01 + float(group.size()) * 0.1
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
	# The plain day-to-night sky, whatever theme the saved map has (Kuakata
	# keeps a golden evening, so its storm comes later than 90 s).
	var keep_theme := ExtremeMaps.override_theme
	ExtremeMaps.override_theme = "auto"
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
	if ride != "runner":
		var rig: Node = player.get("vehicle_rig")
		var hero: Node3D = rig.get("_hero") if rig else null
		_check("live: nobody is seen riding the %s" % ride, hero == null or not hero.is_visible_in_tree())
	_check("live: no letter gates or quiz rows", get_tree().get_nodes_in_group("listen_gate_rows").is_empty()
		and get_tree().get_nodes_in_group("quiz_obstacles").is_empty())
	_check("live: only one life", GameManager.current_lives == 1)
	var hud := scene.get_node_or_null("ExtremeHUD")
	var unit_label: Label = hud.get("_unit") if hud else null
	_check("live: speedometer shows the ride's own unit", unit_label != null
		and unit_label.text == str(ExtremeMode.display_speed(0.0, ride)[1]), unit_label.text if unit_label else "none")
	# Input: frames from a key press to the lane change starting.
	if director:
		director.set("god_mode", true)
	var lane0 := int(player.get("current_lane"))
	var x0 := player.global_position.x
	var action := "move_left" if lane0 > 0 else "move_right"
	Input.action_press(action)
	var frames := 0
	var lane_frames := -1
	while frames < 30:
		await get_tree().process_frame
		frames += 1
		if frames == 2:
			Input.action_release(action)
		if lane_frames < 0 and int(player.get("current_lane")) != lane0:
			lane_frames = frames
		if absf(player.global_position.x - x0) > 0.05:
			break
	_check("live: a swipe/key moves the ride within 3 frames (50 ms)", lane_frames >= 0 and lane_frames <= 3 and frames <= 3,
		"lane in %d, moving in %d frames" % [lane_frames, frames])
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
	# Hard's spare life: the first crash is forgiven, the run goes on.
	_clear_path()
	director.set("spare", 1)
	_fake_block(player)
	await _seconds(0.3)
	_check("live: Hard's spare life takes one crash", GameManager.is_playing() and int(director.get("spares_used")) == 1
		and int(director.get("spare")) == 0)
	director.set("god_mode", true)
	await _seconds(2.0)  # past the safe moment after the spare is used
	_clear_path()
	# A Shield or Nitro picked up on the way would save the ride: end them.
	for key: String in powers:
		if float(powers[key]) > 0.0:
			powers[key] = 0.01
	await _seconds(0.2)
	_clear_path()
	# A ride thrown over a gap in god mode may still be in the air: wait
	# until it is back on the road, or the rock passes under it.
	# Also wait out the spare's safe time (game time, slower than the
	# timer under a loaded test machine).
	for i in 40:
		if player.global_position.y < 0.4 and float(director.get("_grace")) <= 0.0:
			break
		_clear_path()
		await _seconds(0.1)
	director.set("god_mode", false)
	var before_runs := int(ExtremeMode.get_record(ride, "extreme").get("runs", 0))
	rock = _fake_block(player)
	await _seconds(0.3)
	_check("live: a crash ends the run", not GameManager.is_playing() and rock != null)
	await _seconds(1.5)
	var over := scene.get_node_or_null("ExtremeGameOver") as CanvasLayer
	_check("live: end screen shows", over != null and over.visible)
	_check("live: run saved to the ride's records for its level", int(ExtremeMode.get_record(ride, "extreme").get("runs", 0)) == before_runs + 1)
	var saved_res: Dictionary = director.get("result")
	_check("live: result has level, events and top speed", str(saved_res.get("difficulty", "")) == "extreme"
		and saved_res.has("events") and (saved_res.get("top_speed", []) as Array).size() == 2, str(saved_res.get("top_speed", [])))
	var stars_after: Array = []
	for i in ListenManager.get_stage_count():
		stars_after.append(ListenManager.get_stage_stars(i + 1))
	_check("live: learning stars untouched", stars_before == stars_after)
	_check("live: letters high score untouched", GameManager.previous_high_score == 0)
	# Restart from the end screen: a fresh run, score back to zero.
	ExtremeMode.time_offset = 0.0
	over.call("_restart_run")
	for i in 40:
		await _seconds(0.1)
		if GameManager.is_playing() and i > 10:
			break
	var director2 := get_tree().get_first_node_in_group("extreme_director")
	_check("live: Again starts a fresh run", GameManager.is_playing() and director2 != null and director2 != director
		and int(director2.get("score")) < 200 and float(director2.get("run_time")) < 5.0,
		"playing %s score %s" % [GameManager.is_playing(), str(director2.get("score") if director2 else -1)])
	var over2 := get_tree().current_scene.get_node_or_null("ExtremeGameOver") as CanvasLayer
	_check("live: no end screen left over after restart", over2 == null or not over2.visible)
	GameManager.go_to_menu()
	_check("live: menu hands back to the letters game", not GameManager.is_extreme_mode())
	ExtremeMaps.override_theme = keep_theme


## Plays one long run in god mode at 4x speed and watches the node count
## and memory each game minute: both must level off (no leak).
func _check_long_run(ride: String, game_seconds: float) -> void:
	print("--- long %s run, %d s ---" % [ride, int(game_seconds)])
	ExtremeMode.set_ride(ride)
	ExtremeMode.set_difficulty("nightmare")
	ExtremeMode.time_offset = 0.0
	GameManager.current_mode = ExtremeMode.MODE
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	for i in 40:
		await _seconds(0.1)
		if GameManager.is_playing() and i > 10:
			break
	var director := get_tree().get_first_node_in_group("extreme_director")
	director.set("god_mode", true)
	Engine.time_scale = 4.0
	var nodes: Array[int] = []
	var mem: Array[float] = []
	var fps_low := INF
	var start := Time.get_ticks_msec()
	var next_sample := 60.0
	var played := 0.0
	while played < game_seconds and GameManager.is_playing():
		await get_tree().process_frame
		played = float(director.get("run_time"))
		if played >= next_sample:
			next_sample += 60.0
			nodes.append(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
			mem.append(Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0)
			fps_low = minf(fps_low, Performance.get_monitor(Performance.TIME_FPS))
			print("LONG t %d s nodes %d mem %.1f MB fps %.0f" % [int(played), nodes[-1], mem[-1], Performance.get_monitor(Performance.TIME_FPS)])
	Engine.time_scale = 1.0
	var ok := nodes.size() >= 3
	if ok:
		var mid := nodes.size() / 2
		var node_growth := float(nodes[-1]) / float(maxi(nodes[mid], 1))
		var mem_growth := mem[-1] - mem[mid]
		_check("long run: %d min with no leak (nodes and memory level off)" % int(played / 60.0), node_growth < 1.15 and mem_growth < 24.0,
			"nodes %d -> %d, memory %.0f -> %.0f MB, %d s wall" % [nodes[mid], nodes[-1], mem[mid], mem[-1], (Time.get_ticks_msec() - start) / 1000])
	else:
		_check("long run: played", false, "only %d samples" % nodes.size())
	_check("long run: still playing at the end", GameManager.is_playing())
	GameManager.go_to_menu()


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
