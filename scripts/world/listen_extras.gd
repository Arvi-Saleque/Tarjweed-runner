extends RefCounted
## ListenExtras - plans what lies in each gap between two letter gates:
## a short trail of fireflies (now and then butterflies or a golden one),
## on মাঝারি / কঠিন a soft bump in the middle of the gap (sometimes in two
## lanes, never in all three), with a few fireflies floating high over a
## bump to jump for, and once per level a big firefly swarm in all lanes.
##
## The plan is made gap by gap along the track and handed out chunk by chunk
## (an item that falls past the chunk being built waits for the next one),
## so nothing hangs outside the chunk that carries it.

const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const FireflyScript = preload("res://scripts/world/firefly_pickups.gd")
const BumpScript = preload("res://scripts/world/path_bump.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

const NEXT_GAP_KEY := "_listen_extras_next_gate_z"
const PENDING_KEY := "_listen_extras_pending"
const GAP_INDEX_KEY := "_listen_extras_gap_index"
const SWARM_GAP := 5
const TRAIL_STEP: float = 3.2
## A gap is planned this far before its gate is reached by the chunks, so
## the welcome trail before the first gate is planned in time too.
const PLAN_AHEAD: float = 40.0
## Fair bumps: a bump sits soon after a gate (BUMP_AFTER_GATE of the gap,
## at least BUMP_MIN_AFTER metres and at most BUMP_MAX_AFTER), so jumping
## happens before the next letter is called and never while the child is
## listening. The firefly trail then comes after the bump.
const BUMP_AFTER_GATE: float = 0.24
const BUMP_MIN_AFTER: float = 11.0
const BUMP_MAX_AFTER: float = 15.0
## Track lane centres (same as the gates).
const LANES: Array[float] = [-2.0, 0.0, 2.0]


static func reset() -> void:
	for key in [NEXT_GAP_KEY, PENDING_KEY, GAP_INDEX_KEY]:
		if GameManager.has_meta(key):
			GameManager.remove_meta(key)
	FireflyScript.reset_run()


## Called after the gates of a new chunk are made (ListenGate.spawn_for_chunk).
static func spawn_for_chunk(chunk: Node3D, chunk_length: float, weather: String) -> void:
	var chunk_start: float = chunk.position.z
	var chunk_end: float = chunk_start - chunk_length
	var gap: float = ListenManager.get_gate_gap()
	var gate_z: float = float(GameManager.get_meta(NEXT_GAP_KEY, -ListenManager.FIRST_GATE_DISTANCE))
	var pending: Array = GameManager.get_meta(PENDING_KEY, [])
	var gap_index: int = int(GameManager.get_meta(GAP_INDEX_KEY, 0))

	# Plan every gap that starts before this chunk ends.
	while gate_z + PLAN_AHEAD > chunk_end:
		pending.append_array(_plan_gap(gate_z, gap, gap_index, weather))
		gate_z -= gap
		gap_index += 1

	var keep: Array = []
	for item in pending:
		var z: float = float(item["z"])
		if z > chunk_start:
			continue   # already behind this chunk (should not happen)
		if z <= chunk_end:
			keep.append(item)
			continue
		_spawn(chunk, item, z - chunk_start)

	GameManager.set_meta(NEXT_GAP_KEY, gate_z)
	GameManager.set_meta(PENDING_KEY, keep)
	GameManager.set_meta(GAP_INDEX_KEY, gap_index)


## What goes in the gap that starts at the gate at gate_z.
static func _plan_gap(gate_z: float, gap: float, index: int, weather: String) -> Array:
	var items: Array = []
	if index == 0:
		# A welcome trail on the way to the first gate, in the middle lane.
		for j in 5:
			items.append({"type": "bug", "kind": FireflyScript.FIREFLY, "lane": 1,
					"z": gate_z + 34.0 - TRAIL_STEP * float(j)})
	if index == SWARM_GAP:
		# The swarm: fireflies in every lane, a golden one in the middle.
		for lane in 3:
			for j in 5:
				items.append({"type": "bug", "kind": FireflyScript.FIREFLY, "lane": lane,
						"z": gate_z - gap * 0.22 - TRAIL_STEP * float(j), "swarm": true})
		items.append({"type": "bug", "kind": FireflyScript.GOLDEN, "lane": 1,
				"z": gate_z - gap * 0.22 - TRAIL_STEP * 5.5, "swarm": true})
		return items

	var has_bump: bool = index >= 1 and randf() < PlayDifficulty.bump_chance() and not AdventureMode.is_plane()
	var bump_after: float = clampf(gap * BUMP_AFTER_GATE, BUMP_MIN_AFTER, BUMP_MAX_AFTER)

	# A short trail of fireflies (or butterflies) in one lane; after the bump
	# when there is one. Sunny days bring more butterflies.
	var trail_start: float = (bump_after + 5.0) if has_bump else gap * 0.2
	var trail_lane := randi() % 3
	var roll := randf()
	var butterfly_chance: float = 0.3 if weather == "sun" else 0.1
	var bug_kind: String = FireflyScript.BUTTERFLY if roll < butterfly_chance else FireflyScript.FIREFLY
	var count := 2 if bug_kind == FireflyScript.BUTTERFLY else 4
	var color := randi()
	for j in count:
		items.append({"type": "bug", "kind": bug_kind, "lane": trail_lane,
				"z": gate_z - trail_start - TRAIL_STEP * float(j), "color": color})
	if roll > 0.88:
		items.append({"type": "bug", "kind": FireflyScript.GOLDEN, "lane": trail_lane,
				"z": gate_z - trail_start - TRAIL_STEP * float(count)})

	# A soft bump soon after the gate (see BUMP_AFTER_GATE).
	if has_bump:
		var bump_kind: String = _pick_bump_kind(weather)
		var lanes: Array[int] = [0, 1, 2]
		lanes.shuffle()
		var bump_count := 2 if randf() < PlayDifficulty.double_bump_chance() else 1
		var bump_z := gate_z - bump_after
		for b in bump_count:
			items.append({"type": "bump", "kind": bump_kind, "lane": lanes[b], "z": bump_z})
		# Fireflies floating high over the bump: jump for them (not from a
		# boat, which can't jump).
		if AdventureMode.can_jump() and randf() < PlayDifficulty.high_pickup_chance():
			for j in 3:
				items.append({"type": "bug", "kind": FireflyScript.FIREFLY, "lane": lanes[0],
						"z": bump_z + 1.6 - 1.6 * float(j), "high": true})
	return items


## Which bump fits the weather (all low enough to jump, see path_bump.gd).
static func _pick_bump_kind(weather: String) -> String:
	var roll := randf()
	if AdventureMode.is_boat():
		return BumpScript.LOG if roll < 0.6 else BumpScript.FLOAT_BASKET
	match weather:
		"rain":
			return BumpScript.PUDDLE if roll < 0.7 else BumpScript.BASKET
		"storm":
			return BumpScript.BRANCH if roll < 0.6 else BumpScript.PUDDLE
	if roll < 0.45:
		return BumpScript.HAY
	return BumpScript.POTS if roll < 0.75 else BumpScript.BASKET


static func _spawn(chunk: Node3D, item: Dictionary, local_z: float) -> void:
	var node := Node3D.new()
	var lane: int = int(item.get("lane", 1))
	if str(item["type"]) == "bump":
		node.set_script(BumpScript)
		node.set("kind", str(item.get("kind", "hay")))
		node.position = Vector3(LANES[lane], 0.0, local_z)
		node.rotation.y = randf_range(-0.15, 0.15)
	else:
		node.set_script(FireflyScript)
		node.set("kind", str(item.get("kind", "firefly")))
		node.set("high", bool(item.get("high", false)))
		node.set("swarm", bool(item.get("swarm", false)))
		node.set("color_index", int(item.get("color", 0)))
		node.position = Vector3(LANES[lane], 0.0, local_z)
	chunk.add_child(node)
