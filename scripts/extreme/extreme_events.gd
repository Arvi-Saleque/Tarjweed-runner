extends RefCounted
## ExtremeEvents - the random events of an Extreme run: a sudden storm, a
## traffic rush, rockfall, a flooded road, river rapids, giant waves, a stretch
## of night, a golden rush and the perfect-run challenge.
##
## The whole run's events are drawn up front from the run's seed (reset), so
## the row planner (which plans a few seconds ahead) and the director (which
## shows the banner when an event starts) always agree on what happens when.
## Times are run seconds. Each ride has its own events (no rockfall on the
## river, no giant waves on the road).

const KINDS := {
	"storm": {"name": "হঠাৎ ঝড়!", "line": "বাধাগুলো জ্বলজ্বলে, চোখ খোলা রাখো", "time": Vector2(16.0, 22.0),
		"color": Color("8FB8FF"), "rides": ["runner", "car", "bike", "boat", "plane"]},
	"rush": {"name": "ট্রাফিক রাশ!", "line": "পরপর গাড়ি আসছে", "time": Vector2(12.0, 16.0),
		"color": Color("FF7A2E"), "rides": ["runner", "car", "bike", "boat"]},
	"rockfall": {"name": "পাথর পড়ছে!", "line": "লাল দাগ দেখলেই লেন বদলাও", "time": Vector2(12.0, 16.0),
		"color": Color("E0623A"), "rides": ["runner", "car", "bike"]},
	"flood": {"name": "রাস্তায় পানি!", "line": "পানিতে গতি কমে", "time": Vector2(10.0, 14.0),
		"color": Color("4FC3F7"), "rides": ["runner", "car", "bike"]},
	"rapids": {"name": "তীব্র স্রোত!", "line": "নৌকা ছুটছে, পাথর সামলাও", "time": Vector2(12.0, 16.0),
		"color": Color("3DE0D0"), "rides": ["boat"]},
	"giant_wave": {"name": "বিশাল ঢেউ!", "line": "ঢেউয়ের ফাঁক খোঁজো", "time": Vector2(10.0, 14.0),
		"color": Color("2E9BFF"), "rides": ["boat"]},
	"turbulence": {"name": "ঝড়ো বাতাস!", "line": "বিমান কাঁপছে, মেঘের দেয়াল আসছে", "time": Vector2(12.0, 16.0),
		"color": Color("9FD3FF"), "rides": ["plane"]},
	"kites": {"name": "ঘুড়ির মেলা!", "line": "ওপরে ঘুড়ি, নিচে চূড়া", "time": Vector2(12.0, 16.0),
		"color": Color("FF8FC8"), "rides": ["plane"]},
	"night": {"name": "রাতের লড়াই!", "line": "হেডলাইটের আলোয় চলো", "time": Vector2(20.0, 26.0),
		"color": Color("A58BFF"), "rides": ["runner", "car", "bike", "boat", "plane"]},
	"golden": {"name": "সোনালি রাশ!", "line": "কয়েন তিন গুণ", "time": Vector2(9.0, 11.0),
		"color": Color("FFD54A"), "rides": ["runner", "car", "bike", "boat", "plane"]},
	"perfect": {"name": "নিখুঁত দৌড়!", "line": "২৫ সেকেন্ড কোনো ভুল নয় = বড় বোনাস", "time": Vector2(25.0, 25.0),
		"color": Color("7CFF8A"), "rides": ["runner", "car", "bike", "boat", "plane"]},
}
## How often each kind is picked (per ride, where it may come).
const WEIGHTS := {
	"storm": 1.0, "rush": 1.3, "rockfall": 1.2, "flood": 1.0, "rapids": 1.3,
	"giant_wave": 1.3, "turbulence": 1.3, "kites": 1.2, "night": 0.8, "golden": 0.9, "perfect": 0.9,
}
## Seconds of warning before an event starts (the banner shows then, and the
## planner already lays the event's rows from its start).
const WARNING := 2.5

## [{kind, start, end}] for the run being played.
static var schedule: Array[Dictionary] = []
static var _rng := RandomNumberGenerator.new()
static var _ride: String = ""


## Draws the run's events (first one about 25 s in, then every
## rules.events seconds; never the same kind twice in a row).
static func reset(seed_value: int, ride: String, gap: Vector2, first_at: float = 24.0, until: float = 3600.0) -> void:
	schedule.clear()
	_ride = ride
	if seed_value >= 0:
		_rng.seed = seed_value * 7919 + 17
	else:
		_rng.randomize()
	var kinds: Array[String] = []
	for kind: String in KINDS:
		if (KINDS[kind]["rides"] as Array).has(ride):
			kinds.append(kind)
	var t := first_at + _rng.randf_range(0.0, 6.0)
	var last := ""
	while t < until:
		var kind := _pick(kinds, last)
		var span: Vector2 = KINDS[kind]["time"]
		var length := _rng.randf_range(span.x, span.y)
		schedule.append({"kind": kind, "start": t, "end": t + length})
		last = kind
		t += length + _rng.randf_range(gap.x, gap.y)


static func _pick(kinds: Array[String], last: String) -> String:
	var total := 0.0
	for k in kinds:
		if k != last:
			total += float(WEIGHTS[k])
	var roll := _rng.randf() * total
	for k in kinds:
		if k == last:
			continue
		roll -= float(WEIGHTS[k])
		if roll <= 0.0:
			return k
	return kinds[0]


## The event running at run time t ({} if none).
static func at(t: float) -> Dictionary:
	for e in schedule:
		if t < float(e["start"]):
			return {}
		if t < float(e["end"]):
			return e
	return {}


static func kind_at(t: float) -> String:
	return str(at(t).get("kind", ""))


static func is_active(t: float, kind: String) -> bool:
	return kind_at(t) == kind


## The next event that starts after t ({} if none).
static func next_after(t: float) -> Dictionary:
	for e in schedule:
		if float(e["start"]) > t:
			return e
	return {}


## Weather an event forces ("" = the run's own weather).
static func weather_override(t: float) -> String:
	match kind_at(t):
		"storm":
			return "storm"
		"flood":
			return "rain"
		"rapids":
			return "rain"
		"turbulence":
			return "rain"
	return ""


static func title(kind: String) -> String:
	return str(KINDS.get(kind, {}).get("name", ""))


static func line(kind: String) -> String:
	return str(KINDS.get(kind, {}).get("line", ""))


static func color(kind: String) -> Color:
	return KINDS.get(kind, {}).get("color", Color.WHITE)
