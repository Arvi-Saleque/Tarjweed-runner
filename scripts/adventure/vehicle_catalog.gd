extends RefCounted
## VehicleCatalog - the vehicles of "আমার গ্যারেজ", per adventure mode.
##
## Every vehicle drives exactly the same way (same speed, same lanes, same
## help with the letters): a new vehicle is a new look, never an easier
## level. A vehicle opens with stars earned by learning letters (the stars
## of the letter map), never with money or coins, and never with a timer.
## Each one can take a colour, a trim (wheels, or a sail pattern) and a
## sticker; the choice is saved per mode.
##
## Vehicles are built in code (VehicleBuilder). If the Kenney Car Kit or
## Watercraft Kit (CC0) is copied into the repo, the "kenney" model named
## here is used instead (see docs/adventure-modes.md for the exact files).

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const JourneyScript = preload("res://scripts/learning/journey.gd")
const RewardsScript = preload("res://scripts/learning/rewards.gd")

const SAVE_KEY := "garage_%s"

const COLORS: Array[Color] = [
	Color("D94B3D"),  # red
	Color("2E86AB"),  # blue
	Color("F2B632"),  # yellow
	Color("4C9A3F"),  # green
	Color("8E5BB5"),  # purple
	Color("F2F0E6"),  # white
	Color("E3A41E"),  # gold: opened by learning (Rewards "gold_paint")
]
const COLOR_NAMES: Array[String] = ["লাল", "নীল", "হলুদ", "সবুজ", "বেগুনি", "সাদা", "সোনালি"]
const GOLD_INDEX: int = 6

## Stickers painted on the side (or the sail).
const STICKERS: Array[String] = ["none", "star", "moon", "flower", "alif"]
const STICKER_NAMES := {"none": "কিছু না", "star": "তারা", "moon": "চাঁদ", "flower": "ফুল", "alif": "আলিফ"}

## kind: the builder's shape. stars: stars of the letter map needed.
## trims: names of the trim choices (wheels for cars and bikes, sail or
## canopy patterns for boats). kenney: model file in the Kenney kit.
## car_kit: the Kenney Car Kit model used in Extreme Adventure (closed
## cars with the driver inside; the Letters game keeps the open toy cars).
const VEHICLES := {
	AdventureMode.CAR: [
		{"id": "jeep", "name": "জিপ", "kind": "jeep", "stars": 0, "color": 3, "kenney": "suv", "car_kit": "suv"},
		{"id": "mini", "name": "ছোট্ট গাড়ি", "kind": "mini", "stars": 0, "color": 2, "kenney": "speedster", "car_kit": "hatchback-sports"},
		{"id": "cng", "name": "সিএনজি", "kind": "cng", "stars": 4, "color": 3, "kenney": ""},
		{"id": "pickup", "name": "পিকআপ", "kind": "pickup", "stars": 10, "color": 0, "kenney": "", "car_kit": "truck"},
		{"id": "sports", "name": "স্পোর্টস কার", "kind": "sports", "stars": 18, "color": 0, "kenney": "racer", "car_kit": "sedan-sports"},
	],
	AdventureMode.BIKE: [
		{"id": "bicycle", "name": "সাইকেল", "kind": "bicycle", "stars": 0, "color": 1, "kenney": ""},
		{"id": "scooter", "name": "স্কুটার", "kind": "scooter", "stars": 0, "color": 0, "kenney": ""},
		{"id": "rickshaw", "name": "রিকশা", "kind": "rickshaw", "stars": 4, "color": 2, "kenney": ""},
		{"id": "motorbike", "name": "মোটরবাইক", "kind": "motorbike", "stars": 10, "color": 4, "kenney": ""},
	],
	AdventureMode.BOAT: [
		{"id": "dingi", "name": "ডিঙি নৌকা", "kind": "dingi", "stars": 0, "color": 0, "kenney": "boat-row-small"},
		{"id": "painted", "name": "রঙিন নৌকা", "kind": "painted", "stars": 0, "color": 2, "kenney": ""},
		{"id": "sail", "name": "পালতোলা নৌকা", "kind": "sail", "stars": 4, "color": 0, "kenney": "boat-sail-a"},
		{"id": "fishing", "name": "মাছ ধরার নৌকা", "kind": "fishing", "stars": 10, "color": 1, "kenney": "boat-fishing-small"},
	],
}

const TRIMS := {
	AdventureMode.CAR: ["সাধারণ চাকা", "তারা চাকা", "ফুল চাকা"],
	AdventureMode.BIKE: ["সাধারণ চাকা", "তারা চাকা", "ফুল চাকা"],
	AdventureMode.BOAT: ["সাদা পাল", "ডোরা কাটা পাল", "নকশি পাল"],
}


## A test or a screenshot can show one vehicle without saving it.
static var override_vehicle: String = ""


static func get_vehicles(mode: String) -> Array:
	return VEHICLES.get(mode, [])


static func get_info(mode: String, id: String) -> Dictionary:
	for info: Dictionary in get_vehicles(mode):
		if str(info["id"]) == id:
			return info
	var all: Array = get_vehicles(mode)
	return all[0] if not all.is_empty() else {}


## Stars earned only by learning: the letter map's and the missions'.
static func total_stars() -> int:
	var total := 0
	for i in ListenManager.get_stage_count():
		total += ListenManager.get_stage_stars(i + 1)
	return total + JourneyScript.total_stars()


## The golden paint opens when a whole area's letters are known well.
static func is_color_open(index: int) -> bool:
	return index != GOLD_INDEX or RewardsScript.has("gold_paint")


static func is_unlocked(mode: String, id: String) -> bool:
	return total_stars() >= int(get_info(mode, id).get("stars", 0))


static func stars_needed(mode: String, id: String) -> int:
	return maxi(0, int(get_info(mode, id).get("stars", 0)) - total_stars())


static func _load(mode: String) -> Dictionary:
	var data: Variant = SaveManager.get_setting(SAVE_KEY % mode, {})
	return (data as Dictionary).duplicate(true) if data is Dictionary else {}


static func _save(mode: String, data: Dictionary) -> void:
	SaveManager.set_setting(SAVE_KEY % mode, data)


static func get_selected(mode: String) -> String:
	var all: Array = get_vehicles(mode)
	if all.is_empty():
		return ""
	if not override_vehicle.is_empty():
		for info: Dictionary in all:
			if str(info["id"]) == override_vehicle:
				return override_vehicle
	var id := str(_load(mode).get("vehicle", all[0]["id"]))
	if not is_unlocked(mode, id):
		id = str(all[0]["id"])
	return str(get_info(mode, id)["id"])


static func select(mode: String, id: String) -> void:
	if not is_unlocked(mode, id):
		return
	var data := _load(mode)
	data["vehicle"] = id
	_save(mode, data)


## The look of a vehicle: {"color": Color, "color_index", "trim", "sticker"}.
static func get_look(mode: String, id: String) -> Dictionary:
	var info := get_info(mode, id)
	var looks: Dictionary = _load(mode).get("looks", {})
	var look: Dictionary = looks.get(id, {})
	var color_index := clampi(int(look.get("color", info.get("color", 0))), 0, COLORS.size() - 1)
	var trims: Array = TRIMS.get(mode, ["-"])
	return {
		"color_index": color_index,
		"color": COLORS[color_index],
		"trim": clampi(int(look.get("trim", 0)), 0, trims.size() - 1),
		"sticker": str(look.get("sticker", "none")) if STICKERS.has(str(look.get("sticker", "none"))) else "none",
	}


static func set_look(mode: String, id: String, field: String, value: Variant) -> void:
	var data := _load(mode)
	var looks: Dictionary = data.get("looks", {})
	var look: Dictionary = looks.get(id, {})
	look[field] = value
	looks[id] = look
	data["looks"] = looks
	_save(mode, data)


## The vehicle of the run being played now ({} for the runner).
static func current() -> Dictionary:
	if not AdventureMode.is_vehicle():
		return {}
	var mode := AdventureMode.get_mode()
	var id := get_selected(mode)
	var info := get_info(mode, id).duplicate()
	info.merge(get_look(mode, id), true)
	info["mode"] = mode
	return info
