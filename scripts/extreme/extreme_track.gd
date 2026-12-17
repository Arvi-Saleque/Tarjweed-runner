extends RefCounted
## ExtremeTrack - the shape of an Extreme track: real left and right turns,
## S-bends, hills and dips, and the set pieces along it (tunnels, bridges).
##
## The track is laid out in track metres s (0 at the start; a chunk at track
## z covers s = -z .. -z + 20). Each run draws its own layout from the run's
## seed. The game itself still plays in straight lanes (every hit is checked
## in lane space, so turns never make a hit unfair); the world is drawn bent
## along the track (ExtremeBend), so the road ahead really sweeps left and
## right and climbs and drops, and the camera leans and looks into the turn.
##
## How sharp the turns get and how often they come rises with the level:
## Hard has wide sweeping turns, Nightmare tight S-bends one after another.

## [radius min, radius max] in metres of a turn, per level.
const TURN_RADIUS := {
	"hard": Vector2(260.0, 380.0),
	"extreme": Vector2(190.0, 300.0),
	"nightmare": Vector2(140.0, 230.0),
}
## Straight between turns [min, max] metres, per level.
const STRAIGHT := {
	"hard": Vector2(140.0, 300.0),
	"extreme": Vector2(90.0, 220.0),
	"nightmare": Vector2(50.0, 150.0),
}
const RAMP := 45.0              # metres to ease into and out of a turn
const FIRST_TURN := 260.0       # the first turn after a calm straight start
const HILL_HEIGHT := Vector2(3.0, 7.5)
const HILL_LENGTH := Vector2(160.0, 260.0)
const SAMPLE_STEP := 12.0       # metres between bend samples (16 samples)

## Sections: {kind: "turn", start, end, k} (k = signed curvature, + right),
## {kind: "hill", start, end, h} (h = height, - for a dip),
## {kind: "tunnel"|"bridge", start, end}.
static var turns: Array[Dictionary] = []
static var hills: Array[Dictionary] = []
static var pieces: Array[Dictionary] = []
static var _rng := RandomNumberGenerator.new()
static var _built_to: float = 0.0
static var _diff: String = "extreme"
static var _ride: String = "car"
## Tests can switch the whole shape off (a dead straight flat road).
static var enabled: bool = true
## Where the first turn starts (the pictures move it closer).
static var first_turn: float = FIRST_TURN
## The map's own track rules (ExtremeMaps.track_rules): how often a set
## piece comes, which kinds, how long, how high the hills, how tight the turns.
static var _rules: Dictionary = {}

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")


static func reset(seed_value: int, ride: String, diff: String) -> void:
	turns.clear()
	hills.clear()
	pieces.clear()
	_ride = ride
	_diff = diff
	_rules = ExtremeMaps.track_rules(ExtremeMaps.current())
	if ride == "plane":
		# The sky has no tunnels or bridges, and the plane holds its height.
		_rules["piece_chance"] = 0.0
		_rules["hill"] = 0.0
	if seed_value >= 0:
		_rng.seed = seed_value * 104729 + 3
	else:
		_rng.randomize()
	_built_to = 0.0
	_extend(4000.0)


## Lays the track out at least up to metre s (called as the run goes on).
static func _extend(to_s: float) -> void:
	if to_s <= _built_to:
		return
	var radius: Vector2 = TURN_RADIUS.get(_diff, TURN_RADIUS["extreme"])
	var straight: Vector2 = STRAIGHT.get(_diff, STRAIGHT["extreme"])
	var s := _built_to
	if s <= 0.0:
		s = first_turn
	var last_dir := 0
	while s < to_s + 1500.0:
		# A turn (sometimes an S: two turns the other way back to back).
		var dir := -1 if _rng.randf() < 0.5 else 1
		if dir == last_dir and _rng.randf() < 0.6:
			dir = -dir
		var r := _rng.randf_range(radius.x, radius.y) * float(_rules.get("turn", 1.0))
		var length := _rng.randf_range(90.0, 200.0)
		turns.append({"kind": "turn", "start": s, "end": s + length, "k": float(dir) / r})
		s += length
		last_dir = dir
		if _rng.randf() < (0.25 if _diff == "hard" else 0.45):
			var r2 := _rng.randf_range(radius.x, radius.y) * float(_rules.get("turn", 1.0))
			var l2 := _rng.randf_range(80.0, 160.0)
			turns.append({"kind": "turn", "start": s, "end": s + l2, "k": float(-dir) / r2})
			s += l2
			last_dir = -dir
		# Then a straight, where a tunnel or a bridge can stand.
		var straight_len := _rng.randf_range(straight.x, straight.y)
		var plen_range: Vector2 = _rules.get("piece_len", Vector2(90.0, 160.0))
		var chance: float = float(_rules.get("piece_chance", 0.55))
		var want_len := -1.0
		if chance >= 1.0 and s > first_turn + 1.0:
			want_len = _rng.randf_range(plen_range.x, plen_range.y)
			# A map built round its set piece (the Padma Bridge, the
			# Karnaphuli Tunnel): the straight is made long enough for it.
			straight_len = maxf(straight_len, want_len + 60.0)
		if straight_len > 120.0 and _rng.randf() < chance:
			var kind := _piece_kind()
			if want_len < 0.0:
				want_len = _rng.randf_range(plen_range.x, plen_range.y)
			var plen := minf(straight_len - 40.0, want_len)
			if plen >= 70.0:
				var pstart := s + 20.0
				pieces.append({"kind": kind, "start": pstart, "end": pstart + plen})
		s += straight_len
	# Hills and dips along the whole track, between the set pieces.
	var h := maxf(_built_to, 180.0)
	if not hills.is_empty():
		h = maxf(h, float(hills.back()["end"]) + 60.0)
	while h < to_s + 1500.0:
		var hl := _rng.randf_range(HILL_LENGTH.x, HILL_LENGTH.y)
		var height := _rng.randf_range(HILL_HEIGHT.x, HILL_HEIGHT.y) * float(_rules.get("hill", 1.0))
		if _rng.randf() < 0.4:
			height = -height * 0.7
		if not _overlaps_piece(h, h + hl):
			hills.append({"kind": "hill", "start": h, "end": h + hl, "h": height})
		h += hl + _rng.randf_range(80.0, 260.0)
	_built_to = to_s + 1500.0


static func _piece_kind() -> String:
	var own: Dictionary = _rules.get("pieces", {})
	if not own.is_empty():
		var total := 0.0
		for k in own:
			total += float(own[k])
		var pick := _rng.randf() * total
		for k in own:
			pick -= float(own[k])
			if pick <= 0.0:
				return str(k)
		return str(own.keys()[0])
	match _ride:
		"boat":
			return "bridge"   # the boat passes under an old bridge
		"runner":
			return "bridge" if _rng.randf() < 0.6 else "tunnel"
	return "tunnel" if _rng.randf() < 0.5 else "bridge"


static func _overlaps_piece(a: float, b: float) -> bool:
	for p in pieces:
		if b > float(p["start"]) - 30.0 and a < float(p["end"]) + 30.0:
			return true
	return false


## Signed curvature (1/m, + = turning right) at track metre s.
static func curvature(s: float) -> float:
	if not enabled:
		return 0.0
	for t in turns:
		var a: float = t["start"]
		var b: float = t["end"]
		if s < a - RAMP:
			return 0.0
		if s <= b + RAMP:
			var w := 1.0
			if s < a + RAMP:
				w = smoothstep(a - RAMP, a + RAMP, s)
			elif s > b - RAMP:
				w = 1.0 - smoothstep(b - RAMP, b + RAMP, s)
			return float(t["k"]) * w
	return 0.0


## Height of the road (m) at track metre s.
static func elevation(s: float) -> float:
	if not enabled:
		return 0.0
	for hill in hills:
		var a: float = hill["start"]
		var b: float = hill["end"]
		if s < a:
			return 0.0
		if s <= b:
			return float(hill["h"]) * 0.5 * (1.0 - cos(TAU * (s - a) / (b - a)))
	return 0.0


## The set piece at track metre s ({} if none).
static func piece_at(s: float) -> Dictionary:
	_extend(s + 400.0)
	for p in pieces:
		if s < float(p["start"]):
			return {}
		if s < float(p["end"]):
			return p
	return {}


## The turn at track metre s: -1 left, 1 right, 0 straight.
static func turn_dir_at(s: float) -> int:
	var k := curvature(s)
	if absf(k) < 0.0015:
		return 0
	return signi(int(signf(k)))


## The road ahead as seen from track metre s, in the player's own frame:
## 16 samples, SAMPLE_STEP apart (0 .. 180 m), of how far the road sits to
## the side (x) and up (y) from the straight line the player faces now.
static func bend_samples(s: float) -> Array[Vector2]:
	_extend(s + 400.0)
	var out: Array[Vector2] = []
	var theta := 0.0
	var x := 0.0
	var step := 3.0
	var d := 0.0
	var e0 := elevation(s)
	var slope0 := (elevation(s + 1.0) - elevation(s - 1.0)) * 0.5
	out.append(Vector2.ZERO)
	var next := SAMPLE_STEP
	while out.size() < 16:
		var k := curvature(s + d + step * 0.5)
		theta += k * step
		x += sin(theta) * step
		d += step
		if d >= next - 0.01:
			var y := elevation(s + d) - e0 - slope0 * d
			out.append(Vector2(x, y))
			next += SAMPLE_STEP
	return out
