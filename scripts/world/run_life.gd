extends Node3D
## RunLife - who lives beside the road: farmers in the rice, families at the
## fair, boatmen on the canal, deer in the Sundarbans, egrets overhead.
##
## VillageScenery plans a piece of the road; fill() looks at the plan (houses,
## stalls, boats, ponds) and puts people and animals where they belong. They
## are all drawn and moved by one Animals node that slides along with the road,
## and leave with their piece of it.
##
## Letters come first: nobody stands or flies nearer than EDGE to the middle of
## the road below SKY, so nothing can come between the child and a letter card
## (tests/adventure_check measures it), and beside the letter cards themselves
## nobody walks or lands. Low has about half the company.

const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const TownRun = preload("res://scripts/world/town_run.gd")
const ScenePlace = preload("res://scripts/world/scene_place.gd")
const SundarbansZone = preload("res://scripts/world/sundarbans_zone.gd")
const PaddyFieldScript = preload("res://scripts/world/paddy_field.gd")
const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")

const EDGE := 4.3
const SKY := 9.0
## Beside a letter card (metres before and behind it) the verge is calm.
const CALM := 7.0
const VERGE_X := 4.75
const CROP_Y := 0.03
const REACH := {"low": 44.0, "medium": 60.0, "high": 78.0}
## Small ones are drawn larger than life, or nobody would see them go by.
const SIZES := {"duck": 1.35, "duckling": 1.35, "hen": 1.4, "rooster": 1.4, "chick": 1.5, "cat": 1.3, "egret": 1.15, "sparrow": 1.6, "seagull": 1.3, "butterfly": 1.5,
	"crab": 1.7, "fish": 0.85, "monkey": 1.5, "goat": 1.15, "kid": 1.15, "deer": 1.15}
const FLOWER_TINTS := [Color("FF9A1F"), Color("F2609A"), Color("4FB6F2"), Color("FFE03A"), Color("B768D6")]
## Everybody who can turn up at a place: loaded before the run starts.
const FOLK := {
	"village": ["farmer", "mother", "elder", "visitor_man", "visitor_woman", "visitor_child", "student_boy", "student_girl", "boatman", "cow", "calf", "goat", "hen", "chick", "duck", "duckling", "egret", "butterfly", "boat"],
	"ghat": ["boatman", "fisherman", "tea_seller", "fruit_seller", "elder", "mother", "visitor_man", "visitor_woman", "visitor_child", "duck", "duckling", "egret", "hen", "chick", "goat", "fish", "boat", "sail_boat"],
	"tea": ["tea_worker", "visitor_woman", "elder", "goat", "sparrow", "butterfly", "egret"],
	"sundarbans": ["deer", "monkey", "crab", "egret", "fisherman", "boatman", "fish", "boat"],
	"fair": ["shopkeeper", "tea_seller", "fruit_seller", "mother", "visitor_man", "visitor_woman", "visitor_child", "student_boy", "student_girl", "elder", "goat"],
	"beach": ["fisherman", "boatman", "visitor_man", "visitor_woman", "visitor_child", "seagull", "crab", "sail_boat", "sea_boat"],
	"guava": ["fruit_seller", "boatman", "farmer", "mother", "visitor_man", "duck", "duckling", "egret", "fish", "market_boat", "boat"],
	"town": ["shopkeeper", "fruit_seller", "mother", "elder", "visitor_man", "visitor_woman", "visitor_child", "student_boy", "student_girl", "sparrow", "cat"],
	"town_canal": ["shopkeeper", "boatman", "mother", "elder", "visitor_man", "visitor_woman", "visitor_child", "student_boy", "student_girl", "duck", "duckling", "fish"],
	"haor": ["fisherman", "boatman", "mother", "duck", "duckling", "egret", "fish", "boat", "sail_boat"],
}

var animals: Node3D
var _rng := RandomNumberGenerator.new()
var _level: String = "medium"
# While a chunk is being filled:
var _chunk: Node3D
var _plan: Dictionary
var _gates: Array = []
var _length: float = 20.0
var _solid: Array[Vector2] = []


func _ready() -> void:
	# The new-letters card pauses the run: the world goes on living behind it.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_level = GraphicsSettings.get_level()
	animals = Animals.new()
	animals.name = "Animals"
	animals.open = true
	animals.reach = float(REACH.get(_level, 64.0))
	add_child(animals)
	animals.ready_up()


## Loads the models of the place, before the run and not in the middle of it.
func warm() -> void:
	for kind: String in FOLK.get(_place(0), FOLK["village"]):
		for far: bool in [false, true]:
			Animals.model(kind, far)


func forget(chunk: Node3D) -> void:
	animals.forget(chunk)


func clear() -> void:
	animals.forget()


func _process(_delta: float) -> void:
	animals.eye = Vector3(0.0, 0.0, -global_position.z)


func _place(chunk_index: int) -> String:
	if SundarbansZone.is_zone(chunk_index):
		return "sundarbans"
	var place := ScenePlace.current_place()
	return place if FOLK.has(place) else "village"


# =============================================================================
# Putting somebody somewhere
# =============================================================================

func _roll(chance: float) -> bool:
	return _rng.randf() < chance


## How many: [on Low, on Medium, on High].
func _many(low: int, medium: int, high: int) -> int:
	return {"low": low, "medium": medium, "high": high}.get(_level, medium)


func _pick(list: Array) -> Variant:
	return list[_rng.randi() % list.size()]


func _z(margin: float = 2.0) -> float:
	return -_rng.randf_range(margin, _length - margin)


## True beside a letter card, where nobody should walk or land.
func _is_calm(z: float) -> bool:
	for gate_z: float in _gates:
		if absf(gate_z - z) < CALM:
			return true
	return false


## True when no fence, tree or house stands at that spot.
func _is_clear(x: float, z: float, room: float = 0.8) -> bool:
	for spot in _solid:
		if absf(spot.x - x) < room and absf(spot.y - z) < room:
			return false
	return true


## at and every place in `more` are in the chunk's space.
func _put(kind: String, at: Vector3, life: String, more: Dictionary = {}) -> Dictionary:
	var here := _chunk.position
	for key: String in ["path", "spots", "flowers"]:
		if more.has(key):
			var moved: Array = []
			for spot: Variant in more[key]:
				moved.append((spot as Vector3) + here if spot is Vector3 else [(spot[0] as Vector3) + here, (spot[1] as Vector3) + here])
			more[key] = moved
	more["size"] = float(more.get("size", 1.0)) * float(SIZES.get(kind, 1.0))
	more["chunk"] = _chunk
	if life == "roam":
		at.x = signf(at.x) * maxf(absf(at.x), EDGE + 0.15 + float(more["round"]))
	return animals.add(kind, at + here, life, more)


## Somebody at work or at rest, facing the road (face: degrees off that).
func _stand(kind: String, at: Vector3, clips: Array, face: float = 0.0, more: Dictionary = {}) -> Dictionary:
	more["clips"] = clips
	more["first"] = more.get("first", clips[0])
	more["yaw"] = (-PI * 0.5 if at.x > 0.0 else PI * 0.5) + deg_to_rad(face)
	return _put(kind, at, "stay", more)


## Walks to and fro between two places. beside: who goes along -> how far to the side.
func _stroll(kinds: Array, from: Vector3, to: Vector3, walk: String = "walk", rest: String = "look") -> void:
	var tempo := _rng.randf_range(0.92, 1.06)
	var way := (to - from).normalized()
	var side := Vector3(-way.z, 0.0, way.x)
	# Whoever goes along never walks between the first one and the road's middle.
	if side.x * from.x < 0.0:
		var room := -side * 0.62 * float(kinds.size() - 1)
		from += room
		to += room
	for i in kinds.size():
		var kind: String = kinds[i]
		var off := side * 0.62 * float(i)
		var clip := walk if Animals.model(kind)["clips"].has(walk) else "walk"
		# Side by side: whoever takes shorter steps takes them faster.
		var speed: float = float(Animals.model(kind)["clips"][clip][2]) * float(Animals.PEOPLE.get(kind, 1.0)) * float(SIZES.get(kind, 1.0))
		_put(kind, from + off, "route", {"path": [from + off, to + off], "walk": clip, "back": rest if Animals.model(kind)["clips"].has(rest) else "idle",
			"tempo": tempo * 0.70 / speed, "pause": [3.0, 3.0 + 0.01 * float(i)], "going": true, "index": 1, "first": clip, "yaw": atan2(way.x, way.z)})


## A stroll along the road, if there is a free strip away from the letter cards.
func _along_road(kinds: Array, x: float, walk: String = "walk", rest: String = "look", long: float = 7.0) -> void:
	for attempt in 6:
		var a := _z(0.5)
		var b := a - long
		if b < -_length + 0.5:
			continue
		var free := true
		for step in 8:
			var z := lerpf(a, b, float(step) / 7.0)
			free = free and not (absf(x) < 8.0 and _is_calm(z)) and _is_clear(x, z, 0.75)
		if free:
			# Half of them come towards the runner.
			var flip := _roll(0.6)
			_stroll(kinds, Vector3(x, 0.0, b if flip else a), Vector3(x, 0.0, a if flip else b), walk, rest)
			return


## A closed line round a place on the water, long along `yaw` (a model along +X).
func _round_path(at: Vector3, yaw: float, long: float, wide: float) -> Array:
	var ahead := Basis(Vector3.UP, yaw) * Vector3.RIGHT
	var side := Vector3(-ahead.z, 0.0, ahead.x)
	var path: Array = []
	for i in 8:
		var a := TAU * float(i) / 8.0
		path.append(at + ahead * cos(a) * long + side * sin(a) * wide)
	return path


## A boat with its people: [kind, at (on the model), clips, face]. long 0 = at anchor.
func _boat(kind: String, at: Vector3, yaw: float, long: float, people: Array, more: Dictionary = {}) -> Dictionary:
	more["yaw"] = yaw - float(Animals.BOATS[kind])
	more["wake"] = more.get("wake", 5.2 if long > 0.0 else 4.0)
	if long > 0.0:
		# Where it turns, its whole length stays off the road.
		var turn := Basis(Vector3.UP, yaw) * Vector3(long, 0.0, 0.8)
		at.x = signf(at.x) * maxf(absf(at.x), EDGE + 2.9 + absf(turn.x))
		more["path"] = _round_path(at, yaw, long, more.get("wide", 0.8))
		more["along"] = _rng.randf() * long * 1.6
		more["pace"] = more.get("pace", _rng.randf_range(0.55, 0.85))
	var boat := _put(kind, at, "sail", more)
	for person: Array in people:
		_put(person[0], at, "ride", {"on": boat, "at": person[1], "clips": person[2], "first": person[2][0], "face": person[3], "reach": boat.get("reach", animals.reach)})
	return boat


## A duck and her ducklings going round on the water.
func _ducks(at: Vector3, round: float, wide: float, little: int, yaw: float = PI * 0.5) -> void:
	# The model stands on its feet; swimming, they are under the water.
	var deep: float = SIZES["duck"]
	at.x = signf(at.x) * maxf(absf(at.x), EDGE + 0.4 + (wide if is_equal_approx(yaw, PI * 0.5) else round))
	var path := _round_path(at + Vector3(0, -0.20 * deep, 0), yaw, round, wide)
	var duck := _put("duck", at, "swim", {"path": path, "pace": 0.42, "along": _rng.randf() * round * 3.0, "wake": 1.5})
	# Her way so far, for the little ones behind her.
	var trail: Array = []
	for i in 50:
		trail.append(Animals._on_path(duck["path"], fposmod(float(duck["along"]) - 0.08 * float(50 - i), animals._length(duck)))[0])
	duck["trail"] = trail
	for i in little:
		_put("duckling", at + Vector3(0, -0.08 * deep, 0), "follow", {"who": duck, "gap": 0.7 + 0.42 * float(i), "leads": i == 0, "aside": 0.14 * (1.0 if i % 2 == 0 else -1.0), "wet": true, "first": "swim"})


## Birds high over the land beside the road, some way off.
func _flock(kind: String, side: float, count: int, height: float, x: float) -> void:
	var path := _round_path(Vector3(side * x, height, -_length * 0.5), PI * 0.5 + _rng.randf_range(-0.25, 0.25), 30.0, 8.0)
	var along := _rng.randf() * 80.0
	var pace := _rng.randf_range(3.4, 4.6)
	for i in count:
		# A loose V behind the first one.
		var arm := 1.0 if i % 2 == 0 else -1.0
		var row := float((i + 1) / 2)
		_put(kind, path[0], "soar", {"path": path, "along": along, "pace": pace, "size": 1.25, "reach": animals.reach * 1.5,
			"aside": Vector3(arm * row * 1.5 + _rng.randf_range(-0.3, 0.3), row * 0.12, -row * 1.3 + _rng.randf_range(-0.4, 0.4))})


## The places of a kind in the plan (as they lie: Transform3D).
func _items(kind: String) -> Array:
	var out: Array = []
	for key: String in _plan["items"]:
		if key == kind or key.begins_with(kind + "_"):
			for entry: Array in _plan["items"][key]:
				out.append(entry[0])
	return out


func _take(kind: String) -> Array:
	var out := _items(kind)
	(_plan["items"] as Dictionary).erase(kind)
	return out


# =============================================================================
# A piece of the road
# =============================================================================

const FLAT := ["kit_grass", "kit_flower", "shapla", "hyacinth", "yard", "pond", "kit_lily", "kit_shapla", "shells", "bank_mud", "bulbs", "flags", "fern", "tea_terrace", "guava_bed", "kash", "reeds", "taro", "kit_cloud"]


## Fills a chunk that VillageScenery has planned. Old static egrets, crabs,
## ducks and boats are taken out of the plan: here they live.
func fill(chunk: Node3D, plan: Dictionary, chunk_index: int, chunk_length: float) -> void:
	_chunk = chunk
	_plan = plan
	_length = chunk_length
	_rng.seed = 104729 * (chunk_index + 5)
	_gates.clear()
	for child in chunk.get_children():
		if child is Node3D and child.is_in_group("listen_gate_rows"):
			_gates.append((child as Node3D).position.z)
	_solid.clear()
	for kind: String in plan["items"]:
		if FLAT.any(func(flat: String) -> bool: return kind.begins_with(flat)):
			continue
		for entry: Array in plan["items"][kind]:
			var at: Vector3 = (entry[0] as Transform3D).origin
			_solid.append(Vector2(at.x, at.z))
	var place := _place(chunk_index)
	animals.wake_y = {"ghat": PlaceScenery.RIVER_Y, "beach": PlaceScenery.SEA_Y, "sundarbans": 0.05, "village": 0.11}.get(place, 0.0) + 0.02
	_fill_common(place)
	call("_fill_" + place, chunk_index)
	if place != "fair" and posmod(chunk_index, 2 if AdventureMode.is_plane() else 4) == 1:   # not at night
		var side := 1.0 if posmod(chunk_index, 8) < 4 else -1.0
		if place == "beach":
			side = PlaceScenery.SEA_SIDE
		_flock("seagull" if place == "beach" else "egret", side, _many(3, 5, 7), _rng.randf_range(13.0, 17.0), _rng.randf_range(24.0, 34.0))
	_chunk = null
	_plan = {}


## What the planners left for us: egrets, crabs, ducks, cows, deer, homesteads.
func _fill_common(place: String) -> void:
	var egrets := _take("egret")
	for i in egrets.size():
		var at: Vector3 = (egrets[i] as Transform3D).origin
		# It hunts, stands on one leg, and now and then flies a little further off.
		var away := signf(at.x)
		var spots := [at, at + Vector3(away * 2.2, 0.0, -1.6), at + Vector3(away * 0.8, 0.0, 2.4)]
		if _is_calm(at.z) and absf(at.x) < 7.0:
			_stand("egret", at, ["idle", "idle", "eat"], _rng.randf_range(-90, 90))
		else:
			_put("egret", at, "perch", {"spots": spots, "rest": [7.0, 16.0], "glides": 0.5, "beat": 0.6, "pace": 2.4, "clips": ["idle", "eat", "eat"], "lift": 0.10, "left": _rng.randf_range(4.0, 14.0)})
	for flock: Transform3D in _take("duck_flock"):
		_ducks(flock.origin, 2.2 if place == "guava" else 3.0, 0.45 if place == "guava" else 1.0, _many(1, 2, 4))
	for animal: Array in _plan["animals"]:
		_put(animal[0], animal[1], "roam", {"round": 1.4, "hungry": 0.8, "clips": ["look"], "yaw": animal[2]})
	# Butterflies where flowers stand.
	var flowers: Array = []
	for spot: Transform3D in _items("kit_flower") + _items("kit_shapla"):
		if absf(spot.origin.x) > EDGE + 0.65 and not _is_calm(spot.origin.z):
			flowers.append(spot.origin + Vector3(0, 0.34, 0))
	for i in mini(flowers.size(), _many(1, 1, 2)):
		# It keeps to its own side of the road.
		var mine := flowers.filter(func(spot: Vector3) -> bool: return spot.x * (flowers[i] as Vector3).x > 0.0)
		_put("butterfly", flowers[i], "flit", {"flowers": mine.slice(0, 5), "bend": 0.4, "tint": _pick(FLOWER_TINTS), "reach": 34.0})
	for yard: Transform3D in _items("yard"):
		_homestead(yard.origin)
	for pond: Transform3D in _items("pond"):
		_ducks(pond.origin + Vector3(0, 0.03, 0), 2.0, 1.4, _many(1, 2, 4))
		if _roll(0.6):
			_stand(_pick(["mother", "student_girl", "elder"]), pond.origin + Vector3(-signf(pond.origin.x) * 5.1, 0.0, 1.4), ["idle", "look"], 180.0)


## A family in its yard: mother, children, hens; the cow is there already.
func _homestead(at: Vector3) -> void:
	var road := -signf(at.x)
	_stand("mother", at + Vector3(road * 1.6, 0.0, _rng.randf_range(-1.6, -0.6)), ["talk", "fold", "look", "idle"], 35.0)
	if _roll(0.75) or _level != "low":
		_stand(_pick(["visitor_child", "student_girl", "student_boy"]), at + Vector3(road * 2.5, 0.0, _rng.randf_range(0.0, 0.9)), ["talk", "wave", "look", "idle", "wave"], _rng.randf_range(-30, 50))
	var hen := _put("hen", at + Vector3(road * 2.6, 0.0, 2.6), "roam", {"round": 1.0, "hungry": 0.8, "clips": ["flap", "eat"]})
	for i in _many(1, 2, 3):
		_put("chick", at + Vector3(road * 2.6, 0.0, 2.9), "follow", {"who": hen, "gap": 0.6 + 0.4 * float(i), "aside": 0.3 * (1.0 if i % 2 == 0 else -1.0), "leads": i == 0})
	if _level != "low":
		if _roll(0.6):
			_stand("elder", at + Vector3(road * 0.9, 0.0, 1.5), ["sit_talk", "sit", "sit"], -20.0)
		if _roll(0.5):
			_put("goat", at + Vector3(road * 2.4, 0.0, -3.0), "roam", {"round": 0.9, "hungry": 0.85})


# -----------------------------------------------------------------------------
# Village road: rice fields, cattle, people on their way
# -----------------------------------------------------------------------------

func _fill_village(chunk_index: int) -> void:
	for side: float in [-1.0, 1.0]:
		if PaddyFieldScript.has_field_for(_chunk, side):
			_farmers(side, chunk_index)
	_river_boats()
	# Somebody walks beside the road in most pieces, never the same company twice in a row.
	if _level == "low" and posmod(chunk_index, 2) == 1:
		return
	var side := 1.0 if posmod(chunk_index, 2) == 0 else -1.0
	match posmod(chunk_index, 5):
		0: _along_road(["mother", "visitor_child"], side * VERGE_X, "hand")
		1: _along_road(["farmer"], side * (VERGE_X + 0.1), "carry")
		2: _along_road(["student_girl", "student_boy"], side * VERGE_X, "walk_book")
		3: _drover(side)
		4: _along_road(["elder"], side * VERGE_X, "old_walk")


## Cutting and planting rice, bent over in the field.
func _farmers(side: float, chunk_index: int) -> void:
	var count := 1 if _roll([0.55, 0.8, 0.95][_many(0, 1, 2)]) else 0
	if count == 1 and _roll(0.45) and _level != "low":
		count = 2
	var work: String = "harvest" if posmod(chunk_index / 2, 2) == 0 else "plant"
	var at := Vector3(side * _rng.randf_range(6.3, 8.6), CROP_Y, _z(3.0))
	for i in count:
		_stand("farmer", at + Vector3(side * 1.1 * float(i), 0.0, 1.5 * float(i)), [work, work, work, "look"], _rng.randf_range(-70, 70))


## A farmer brings his cow home along the edge of the road.
func _drover(side: float) -> void:
	var x := side * (VERGE_X + 0.2)
	for attempt in 6:
		var a := _z(1.0)
		if a - 9.0 < -_length or _is_calm(a) or _is_calm(a - 9.0) or _is_calm(a - 4.5) or not _is_clear(x, a - 3.0) or not _is_clear(x, a - 6.0):
			continue
		var from := Vector3(x, 0.0, a - 9.0)
		var to := Vector3(x, 0.0, a - 2.2)
		var pace := 0.74
		_put("cow", from, "route", {"path": [from, to], "back": "eat", "tempo": pace, "pause": [5.0, 5.0], "going": true, "index": 1, "first": "walk", "yaw": 0.0, "size": 0.9})
		var speed: float = float(Animals.model("cow")["clips"]["walk"][2]) * 0.9 * pace
		_put("farmer", from - Vector3(0, 0, 2.2), "route", {"path": [from - Vector3(0, 0, 2.2), to - Vector3(0, 0, 2.2)], "back": "look", "tempo": speed / float(Animals.model("farmer")["clips"]["walk"][2]),
			"pause": [5.0, 5.0], "going": true, "index": 1, "first": "walk", "yaw": 0.0})
		return


## Country boats on a river, a creek or the haor: a boatman, sometimes somebody with him.
func _river_boats(long: float = 7.0, guests: Array = ["visitor_woman", "visitor_man", "elder"], fishers: bool = false) -> void:
	for boat: Array in _plan["boats"]:
		var at: Vector3 = boat[0]
		var people: Array = []
		var anchored := fishers and _roll(0.6)
		# A tree in its way: it stays where it is.
		for spot: Vector3 in _round_path(at, float(boat[1]), long, 0.8):
			anchored = anchored or fishers and not _is_clear(spot.x, spot.z, 1.8)
		if anchored:
			people.append(["fisherman", Vector3(1.3, 0.12, 0.0), ["cast", "cast", "look"], _pick([90.0, -90.0])])
			people.append(["boatman", Vector3(-1.75, 0.12, 0.0), ["sit", "look"], 90.0])
		else:
			people.append(["boatman", Vector3(-1.75, 0.12, 0.0), ["row"], 90.0])
			if _roll([0.35, 0.8, 0.9][_many(0, 1, 2)]):
				people.append([_pick(guests), Vector3(0.6, 0.10, 0.0), ["sit", "sit_talk"], -90.0])
		# Across the road (a village river) it keeps to its own side of the bridge.
		var reach := long
		if absf(sin(float(boat[1]))) < 0.5:
			reach = minf(long, absf(at.x) - 7.2)
		_boat("boat", at, float(boat[1]), 0.0 if anchored else maxf(reach, 0.0), people)
	(_plan["boats"] as Array).clear()


# -----------------------------------------------------------------------------
# River ghat
# -----------------------------------------------------------------------------

func _fill_ghat(chunk_index: int) -> void:
	var river := PlaceScenery.RIVER_SIDE
	_river_boats(9.0)
	_sails()
	for steps: Transform3D in _items("ghat_steps"):
		var z := steps.origin.z
		# Waiting for the boat: a family, an old man on the step, a fruit seller.
		_stand("visitor_man", Vector3(river * 7.2, 0.0, z + 3.3), ["look", "talk", "idle"], 150.0)
		_stand("fruit_seller", Vector3(river * 6.6, 0.0, z - 3.6), ["give", "talk", "look"], 10.0)
		if _level != "low":
			_stand("visitor_woman", Vector3(river * 7.9, 0.0, z + 4.1), ["talk", "idle", "look"], -60.0)
			_stand("visitor_child", Vector3(river * 7.0, 0.0, z + 4.3), ["wave", "look", "idle"], 170.0)
			_stand("elder", Vector3(river * 7.3, 0.0, z - 4.7), ["sit", "sit_talk"], 60.0)
		# The ferry comes and goes.
		_boat("boat", Vector3(river * 15.0, PlaceScenery.RIVER_Y - 0.08, z), PI * 0.5, 8.0, [["boatman", Vector3(-1.75, 0.12, 0), ["row"], 90.0], ["visitor_woman", Vector3(0.9, 0.1, 0), ["sit", "sit_talk"], -90.0],
			["visitor_man", Vector3(0.0, 0.1, 0), ["sit_talk", "sit"], 90.0]])
	for jetty: Transform3D in _items("jetty"):
		_stand("boatman", Vector3(river * 7.9, 0.0, jetty.origin.z + 1.7), ["look", "idle", "salam"], 160.0)
		_boat("boat", Vector3(river * 13.4, PlaceScenery.RIVER_Y - 0.08, jetty.origin.z + 1.9), PI * 0.5, 0.0, [])
	for net: Transform3D in _items("lift_net"):
		_stand("fisherman", Vector3(river * 8.4, 0.0, net.origin.z + 2.6), ["cast", "cast", "look"], 180.0)
		_fish(Vector3(river * 13.5, PlaceScenery.RIVER_Y, net.origin.z), 1.6)
	for stall: Transform3D in _items("tea_stall"):
		var z := stall.origin.z
		_stand("tea_seller", Vector3(-river * 6.0, 0.0, z + 2.2), ["pour", "pour", "talk"], 0.0)
		_stand("elder", Vector3(-river * 6.2, 0.0, z - 2.3), ["sit_talk", "sit"], 40.0)
		if _level != "low":
			_stand("visitor_man", Vector3(-river * 5.6, 0.0, z - 3.2), ["sit_talk", "sit", "talk"], 140.0)
	if posmod(chunk_index, 2) == 1:
		_ducks(Vector3(river * 13.0, PlaceScenery.RIVER_Y, _z(5.0)), 2.6, 0.8, _many(1, 2, 4))
	if posmod(chunk_index, 3) == 1:
		_along_road(_pick([["mother", "visitor_child"], ["visitor_man"], ["student_girl"]]), -river * VERGE_X, "hand")
	elif posmod(chunk_index, 3) == 2 and _level != "low":
		_along_road(["farmer"], river * 5.2, "carry")


## The sail boats far out, now under way.
func _sails() -> void:
	for sail: Transform3D in _take("sail_boat"):
		_boat("sail_boat", sail.origin, sail.basis.get_euler().y, 16.0, [["boatman", Vector3(-1.9, 0.12, 0), ["row", "idle"], 90.0]] if absf(sail.origin.x) < 45.0 else [],
			{"size": sail.basis.x.length(), "wide": 3.0, "pace": 0.9, "reach": 130.0})


## A fish that leaps out of the water now and then.
func _fish(at: Vector3, far: float = 1.8) -> void:
	var a := _rng.randf() * TAU
	var way := Vector3(cos(a), 0, sin(a)) * far
	_put("fish", at, "leap", {"spots": [[at, at + way], [at + way * 0.4, at - way * 0.6]], "high": 1.0, "every": [3.0, 8.0], "wait": _rng.randf_range(0.5, 5.0), "reach": 40.0})


# -----------------------------------------------------------------------------
# Tea garden
# -----------------------------------------------------------------------------

func _fill_tea(chunk_index: int) -> void:
	for side: float in [-1.0, 1.0]:
		var count := _many(1, 2, 3) + int(posmod(chunk_index + int(side), 3) == 0)
		var z := _z(4.0)
		for i in count:
			# Behind the hedge of a step, picking over it towards the road.
			var row := i % 3
			var x := PlaceScenery.TERRACE_X + float(row) * PlaceMeshes.TERRACE_STEP_X
			_stand("tea_worker", Vector3(side * (x + 2.05), float(row) * PlaceMeshes.TERRACE_STEP_Y, clampf(z + 2.3 * float(i) - 2.0, -_length + 0.5, -0.5)), ["pluck", "pluck", "pluck", "look"], _rng.randf_range(-35, 35))
	# A worker brings her full basket down; a visitor strolls by.
	match posmod(chunk_index, 4):
		0: _along_road(["tea_worker"], VERGE_X - 0.1, "walk")
		2: _along_road(["visitor_woman"], -VERGE_X + 0.1, "walk")
	if _level != "low" and posmod(chunk_index, 3) == 0:
		var x := PlaceScenery.TERRACE_X + 0.3
		for i in 2:
			var side := 1.0 if i == 0 else -1.0
			var spots := [Vector3(side * x, 0.0, _z()), Vector3(side * (x + 4.6), 1.0, _z())]
			_put("sparrow", spots[0], "perch", {"spots": spots, "bend": 0.0, "rest": [5.0, 11.0], "beat": 1.7, "pace": 4.0, "clips": ["idle", "eat"], "left": 5.0 + 4.0 * float(i)})


# -----------------------------------------------------------------------------
# Sundarbans
# -----------------------------------------------------------------------------

func _fill_sundarbans(chunk_index: int) -> void:
	_river_boats(8.0, ["fisherman", "elder"], true)
	for side: float in [-1.0, 1.0]:
		var turn := posmod(chunk_index * 2 + int(side > 0.0), 5)
		# On the near bank, between the breathing roots.
		if turn == 0 or turn == 3:
			_herd_of("deer", Vector3(side * 8.2, 0.0, _z(4.0)), _many(1, 2, 3), 1.3)
		elif turn == 1 or turn == 4:
			_herd_of("monkey", Vector3(side * 6.6, 0.0, _z(4.0)), _many(1, 2, 3), 0.9, ["sit", "sit", "jump"])
		for i in _many(1, 2, 3):
			_put("crab", Vector3(side * _rng.randf_range(5.0, 9.6), 0.0, _z()), "roam", {"round": 0.8, "hungry": 0.0, "clips": ["wave", "wave"]})
		# Behind the creek the deer come down to drink.
		if _roll([0.35, 0.6, 0.8][_many(0, 1, 2)]):
			_herd_of("deer", Vector3(side * 21.2, 0.0, _z(4.0)), _many(1, 2, 3), 1.4)
	if posmod(chunk_index, 2) == 0:
		_fish(Vector3((1.0 if posmod(chunk_index, 4) == 0 else -1.0) * 14.0, 0.05, _z(4.0)))


func _herd_of(kind: String, at: Vector3, count: int, round: float, clips: Array = ["idle", "jump"]) -> void:
	for i in count:
		var spot := at + Vector3(_rng.randf_range(-0.8, 0.8), 0.0, 2.0 * float(i) - float(count) + 1.0)
		if _is_clear(spot.x, spot.z, 0.7):
			_put(kind, spot, "roam", {"round": round, "hungry": 0.8, "clips": clips, "size": 1.0 if i < 2 else 0.8})


# -----------------------------------------------------------------------------
# The beach and Marine Drive
# -----------------------------------------------------------------------------

func _fill_beach(chunk_index: int) -> void:
	var sea := PlaceScenery.SEA_SIDE
	_plan["boats"].clear()
	_sails()
	var crabs := _take("crab")
	for i in mini(crabs.size(), _many(1, 3, 4)):
		_put("crab", (crabs[i] as Transform3D).origin, "roam", {"round": 1.2, "hungry": 0.0, "clips": ["wave", "wave"]})
	# Fishermen at the water's edge, their boat going out.
	if posmod(chunk_index, 3) != 0 or _level == "high":
		_stand("fisherman", Vector3(sea * _rng.randf_range(18.6, 20.4), 0.0, _z(4.0)), ["cast", "cast", "look"], 180.0 + _rng.randf_range(-40, 40))
	if posmod(chunk_index, 2) == 0:
		_boat("sea_boat", Vector3(sea * _rng.randf_range(29.0, 38.0), PlaceScenery.SEA_Y - 0.35, _z(6.0)), PI * 0.5, 14.0, [["boatman", Vector3(-1.9, 0.75, 0), ["row"], 90.0], ["fisherman", Vector3(1.2, 0.62, 0), ["look", "cast"], 0.0]],
			{"wide": 3.0, "pace": 1.1, "wake": 7.0, "reach": 90.0})
	for boat: Transform3D in _items("sea_boat"):
		_stand("fisherman", boat.origin + Vector3(-sea * 1.9, 0.0, 1.2), ["sit", "sit_talk", "sit"], 20.0)
	if _level != "low":
		# A fish leaps in the surf; two children wait for the next wave.
		if posmod(chunk_index, 2) == 1:
			_fish(Vector3(sea * 24.5, PlaceScenery.SEA_Y, _z(4.0)), 1.6)
		if posmod(chunk_index, 4) == 2:
			var z := _z(5.0)
			_stand("visitor_child", Vector3(sea * 19.4, 0.0, z), ["wave", "look", "wave", "idle"], 170.0)
			_stand("student_boy", Vector3(sea * 19.0, 0.0, z + 0.9), ["look", "wave", "talk"], -150.0)
	# Gulls on the wet sand and over the surf.
	var spots: Array = []
	for i in 4:
		spots.append(Vector3(sea * _rng.randf_range(16.5, 20.0), 0.0, _z()))
	for i in _many(1, 3, 4):
		_put("seagull", spots[i], "perch", {"spots": spots, "rest": [4.0, 10.0], "glides": 0.6, "beat": 0.8, "pace": 3.4, "lift": 0.35, "clips": ["idle", "eat", "idle"], "left": _rng.randf_range(1.0, 9.0)})
	# A day by the sea: a family by its umbrella, children running to the water.
	var umbrellas := _items("umbrella")
	for i in mini(umbrellas.size(), _many(1, 1, 2)):
		var at: Vector3 = (umbrellas[i] as Transform3D).origin
		var road := -signf(at.x)
		_stand("visitor_woman", at + Vector3(road * 0.5, 0.0, 0.5), ["sit", "sit_talk", "sit"], _rng.randf_range(100, 200) if at.x > 0.0 else 20.0)
		if _level != "low":
			_stand("visitor_child", at + Vector3(road * 0.4, 0.0, -1.2), ["sit", "wave", "look"], 60.0)
	if posmod(chunk_index, 2) == 1:
		var z := _z(5.0)
		_stroll(["visitor_man", "visitor_child"], Vector3(sea * 15.0, 0.0, z - 3.0), Vector3(sea * 16.0, 0.0, z + 4.0), "walk", "look")
	elif _level != "low":
		var z := _z(5.0)
		_stroll(["student_boy"], Vector3(sea * 10.5, 0.0, z), Vector3(sea * 17.0, 0.0, z + 1.5), "walk", "wave")


# -----------------------------------------------------------------------------
# The fair
# -----------------------------------------------------------------------------

func _fill_fair(chunk_index: int) -> void:
	var stalls: Array = []
	for key: String in ["stall", "stall_b", "stall_c"]:
		for entry: Array in _plan["items"].get(key, []):
			stalls.append((entry[0] as Transform3D).origin)
	for i in stalls.size():
		var at: Vector3 = stalls[i]
		var road := -signf(at.x)
		if _level == "low" and (i + chunk_index) % 2 == 1:
			continue
		# The keeper stands at the corner of the stall and calls; a customer now and then.
		_stand(["shopkeeper", "fruit_seller", "shopkeeper", "tea_seller"][posmod(i + chunk_index, 4)], at + Vector3(road * 1.05, 0.0, 1.25), ["give", "talk", "look", "salam"], -25.0)
		if _roll([0.0, 0.45, 0.65][_many(0, 1, 2)]):
			_stand(_pick(["visitor_woman", "visitor_man", "student_girl", "mother"]), at + Vector3(road * 2.0, 0.0, 0.3), ["look", "talk", "idle"], 160.0)
	# The balloon seller and the children round him.
	for bunch: Transform3D in _items("balloons"):
		var at := bunch.origin
		var out := signf(at.x)
		_stand("visitor_man", at + Vector3(out * 0.35, 0.0, 0.1), ["give", "talk", "look", "wave"], 20.0)
		_stand("visitor_child", at + Vector3(out * 0.2, 0.0, 1.2), ["wave", "look", "wave"], -80.0)
		if _level != "low":
			_stand("student_girl", at + Vector3(out * 0.9, 0.0, 1.4), ["look", "talk"], -120.0)
	if _level != "low" and posmod(chunk_index, 3) == 1:
		# Two friends hurry to the wheel, an old man rests by the fence.
		_stroll(["student_boy"], Vector3((1.0 if posmod(chunk_index, 2) == 0 else -1.0) * 12.4, 0.0, -2.0), Vector3((1.0 if posmod(chunk_index, 2) == 0 else -1.0) * 12.8, 0.0, -13.0), "walk", "wave")
		_stand("elder", Vector3((1.0 if posmod(chunk_index, 2) == 0 else -1.0) * 7.6, 0.0, -10.0), ["sit_talk", "sit"], 0.0)
	# Families out for a walk.
	var company: Array = [["mother", "visitor_child"], ["visitor_man", "visitor_child"], ["student_boy", "student_girl"], ["visitor_woman", "visitor_child"]]
	var side := 1.0 if posmod(chunk_index, 2) == 0 else -1.0
	_along_road(company[posmod(chunk_index, 4)], side * (VERGE_X + 0.15), "hand", "look", 6.0)
	if _level != "low":
		_along_road(company[posmod(chunk_index + 1, 4)], -side * (VERGE_X + 0.15), "hand", "talk", 6.0)


# -----------------------------------------------------------------------------
# Barishal: the floating market
# -----------------------------------------------------------------------------

## The town of books: a keeper by each shop, readers with a teacher, families
## and children on their way along the houses.
func _fill_town(chunk_index: int, out: float = 0.0) -> void:
	var i := chunk_index
	for key: String in TownRun.KEEPERS:
		for entry: Array in _plan["items"].get(key, []):
			var at: Vector3 = (entry[0] as Transform3D).origin
			var road := -signf(at.x)
			i += 1
			if _level == "low" and i % 2 == 1:
				continue
			_stand(TownRun.KEEPERS[key], at + Vector3(road * 1.0, 0.0, 2.7), ["give", "talk", "look", "salam"], -25.0)
			if _roll([0.0, 0.4, 0.6][_many(0, 1, 2)]):
				_stand(_pick(["visitor_woman", "student_girl", "student_boy", "mother"]), at + Vector3(road * 2.0, 0.0, 0.4), ["look", "talk", "idle"], 160.0)
	var side := 1.0 if posmod(chunk_index, 2) == 0 else -1.0
	var company: Array = [["mother", "visitor_child"], ["student_boy", "student_girl"], ["visitor_man", "visitor_child"], ["visitor_woman", "student_girl"]]
	_along_road(company[posmod(chunk_index, 4)], side * (VERGE_X + 0.4 + out), "hand", "look", 6.0)
	if _level != "low" and posmod(chunk_index, 3) == 1:
		_stand("elder", Vector3(-side * (6.4 + out), 0.0, -8.0), ["talk", "look"], 20.0)
		_stand("student_boy", Vector3(-side * (6.2 + out), 0.0, -6.9), ["look", "talk"], 170.0)


func _fill_town_canal(chunk_index: int) -> void:
	if TownRun.on_coast():
		return   # (the open sea of stage 3: nobody walks there)
	_fill_town(chunk_index, 2.7)
	if posmod(chunk_index, 3) == 0:
		_ducks(Vector3((1.0 if posmod(chunk_index, 6) == 0 else -1.0) * 5.3, 0.0, _z(5.0)), 2.0, 0.4, _many(1, 2, 3))


func _fill_guava(chunk_index: int) -> void:
	var boats := _take("market_boat")
	for i in boats.size():
		var at: Vector3 = (boats[i] as Transform3D).origin
		at.x = signf(at.x) * maxf(absf(at.x), 5.2)
		var crowd: Array = []
		if _level != "low" or i % 2 == 0:
			crowd.append(["fruit_seller", Vector3(0.0, 0.28, -1.55), ["give", "talk", "look", "salam"], 0.0 if i % 2 == 0 else 180.0])
		if _level != "low" and i % 2 == 0:
			crowd.append(["boatman", Vector3(0.0, 0.30, 1.9), ["row", "idle"], 180.0])
		elif _level != "low" and boats.size() > 2:
			# A buyer has come over to the middle boat of the market.
			crowd.append(["visitor_man", Vector3(0.0, 0.30, 1.9), ["talk", "look", "talk"], 180.0])
		# Alone it goes down the canal; two and more lie side by side and trade.
		if boats.size() > 2:
			_boat("market_boat", at, 0.0, 0.0, crowd)
		else:
			_canal_boat(at, crowd)
	for side: float in [-1.0, 1.0]:
		# Picking guavas between the ditches.
		if _roll([0.4, 0.7, 0.9][_many(0, 1, 2)]):
			_stand(_pick(["farmer", "farmer", "visitor_man"]), Vector3(side * 9.9, 0.33, _z(3.0)), ["pluck", "pluck", "look"], _rng.randf_range(80, 200))
	if posmod(chunk_index, 3) == 0:
		_fish(Vector3((1.0 if posmod(chunk_index, 6) == 0 else -1.0) * 5.4, 0.0, _z(6.0)), 0.7)


func _canal_boat(at: Vector3, crowd: Array) -> void:
	# The model lies along Z: its path too.
	var path := _round_path(Vector3(signf(at.x) * 5.35, at.y, at.z), PI * 0.5, 7.0, 0.15)
	var boat := _put("market_boat", at, "sail", {"path": path, "steady": true, "along": _rng.randf() * 10.0, "pace": 0.6, "wake": 4.6, "yaw": 0.0})
	for person: Array in crowd:
		_put(person[0], at, "ride", {"on": boat, "at": person[1], "clips": person[2], "first": person[2][0], "face": person[3]})


# -----------------------------------------------------------------------------
# Tanguar Haor
# -----------------------------------------------------------------------------

func _fill_haor(chunk_index: int) -> void:
	# A fishing boat not far from the way, every second piece.
	if posmod(chunk_index, 2) == 0 or _level == "high":
		var side := 1.0 if posmod(chunk_index, 4) < 2 else -1.0
		for attempt in 5:
			var at := Vector3(side * _rng.randf_range(8.0, 11.5), -0.05, _z(3.0))
			if _is_clear(at.x, at.z, 2.6):
				_plan["boats"].append([at, _pick([1.25, 1.5, 1.9])])
				break
	_river_boats(9.0, ["visitor_man", "elder"], true)
	_sails()
	for i in _many(1, 2, 2):
		_fish(Vector3((1.0 if (i + chunk_index) % 2 == 0 else -1.0) * _rng.randf_range(6.0, 9.5), 0.0, _z(3.0)))
	# Birds between the hijol trees.
	for side: float in [-1.0, 1.0]:
		if posmod(chunk_index + int(side), 3) == 0:
			_ducks(Vector3(side * _rng.randf_range(7.0, 11.0), 0.0, _z(4.0)), 2.4, 1.2, _many(1, 2, 3))
	for house: Transform3D in _items("kanda"):
		var at := house.origin
		_stand("mother", at + Vector3(-signf(at.x) * 2.2, 0.78, 1.2), ["look", "talk", "fold"], 0.0)
		if _level != "low":
			_stand("visitor_child", at + Vector3(-signf(at.x) * 2.6, 0.78, 0.2), ["wave", "wave", "look"], 0.0)
