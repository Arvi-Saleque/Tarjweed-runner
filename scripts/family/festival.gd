extends RefCounted
## Festival - "উৎসবের দিন": Ramadan, the two Eids, Pohela Boishakh and
## Bijoy Dibosh, from the phone's own date (no internet).
##
## The Islamic date comes from the tabular (arithmetic) Hijri calendar with
## a one-day lag for Bangladesh, which usually starts a month a day after
## Saudi Arabia. Real dates follow the moon sighting, so this can be a day
## off; nothing depends on the exact day.
##
##   ramadan   - Ramadan days 1-30: crescent moon and lanterns in the run,
##               "রমজান মোবারক" on the map, a lantern kept on the map after
##   eid_fitr  - Shawwal 1-3: bunting and lanterns, "ঈদ মোবারক", the hero's
##               Eid gift: the golden outfit colour (kept for good)
##   eid_adha  - Dhul Hijjah 10-13: the same, gift: the emerald colour
##   boishakh  - 14 April (Bangla new year): a village fair, paper flags and
##               kites, "শুভ নববর্ষ", gift: the Boishakh red colour
##   bijoy     - 16 December (Victory Day): red-and-green flags along the
##               road, "শুভ বিজয় দিবস", gift: a small flag kept on the map
##
## When two fall on one day, the Eids come first, then Bijoy Dibosh, then
## Ramadan, then Pohela Boishakh (no fair story while people are fasting).
##
## Missing a festival loses nothing; what was given stays. Grown-ups can
## turn festivals off, or show one now to try it, on the "বড়দের জন্য" page
## (setting "festival_override").

const OVERRIDE_KEY := "festival_override"
const SEEN_KEY := "festival_seen"     # {"ramadan_1448": true, ...}
const GIFTS_KEY := "festival_gifts"   # ["ramadan_lantern", "eid_gold", ...]
const BD_DAY_LAG := 1

const RAMADAN := "ramadan"
const EID_FITR := "eid_fitr"
const EID_ADHA := "eid_adha"
const BOISHAKH := "boishakh"
const BIJOY := "bijoy"
## Festivals that follow the Gregorian calendar (seen once per Gregorian year).
const SOLAR_FESTIVALS: Array[String] = [BOISHAKH, BIJOY]
## Override values in the order the grown-ups' button cycles them.
const OVERRIDES: Array[String] = ["auto", RAMADAN, EID_FITR, EID_ADHA, BOISHAKH, BIJOY, "off"]

## Outfit colour index of each colour gift (see PlayerOutfits.FESTIVE_COLORS).
const GIFT_COLOR_INDEX: Dictionary = {"eid_gold": 4, "eid_emerald": 5, "boishakh_red": 6}
const GIFT_OF: Dictionary = {
	RAMADAN: "ramadan_lantern", EID_FITR: "eid_gold", EID_ADHA: "eid_emerald",
	BOISHAKH: "boishakh_red", BIJOY: "bijoy_flag",
}

## Story pages shown once per festival per year (kind, text).
const PAGES: Dictionary = {
	RAMADAN: [
		["ramadan_moon", "আকাশে রোজার চাঁদ উঠেছে! রমজান মোবারক, {name}!"],
		["iftar", "সন্ধ্যায় সবাই একসাথে ইফতার করে। দোয়েলও খেজুরের একটা টুকরো পেল।"],
		["ramadan_moon", "রমজানে পথের ধারে লণ্ঠন জ্বলবে। চলো, আলোর পথে অক্ষর খুঁজি!"],
	],
	EID_FITR: [
		["eid_morning", "ঈদ মোবারক, {name}! আজ ঈদুল ফিতর, খুশির দিন।"],
		["eid_gift_gold", "দোয়েল তোমার জন্য উপহার এনেছে: ঈদের সোনালি জামা! আমার হিরো থেকে পরে দেখো।"],
	],
	EID_ADHA: [
		["eid_adha", "ঈদ মোবারক, {name}! আজ ঈদুল আযহা। সবাই মিলে ভাগ করে খাওয়ার দিন।"],
		["eid_gift_emerald", "দোয়েল তোমার জন্য উপহার এনেছে: ঈদের পান্না-সবুজ জামা! আমার হিরো থেকে পরে দেখো।"],
	],
	BOISHAKH: [
		["boishakh_morning", "শুভ নববর্ষ, {name}! আজ পহেলা বৈশাখ, বাংলা বছরের প্রথম দিন।"],
		["boishakh_mela", "গ্রামে বৈশাখী মেলা বসেছে: নাগরদোলা, রঙিন ঘুড়ি আর মুড়ি-মুড়কি। দোয়েলও খুশিতে গান গাইছে!"],
		["boishakh_gift", "দোয়েল তোমার জন্য উপহার এনেছে: বৈশাখের লাল জামা! আমার হিরো থেকে পরে দেখো।"],
	],
	BIJOY: [
		["bijoy_sunrise", "আজ ১৬ ডিসেম্বর, বিজয় দিবস! ১৯৭১ সালের এই দিনে আমাদের দেশ বাংলাদেশ বিজয় পেয়েছিল।"],
		["bijoy_flag", "সবুজ মাঠে লাল সূর্য, এই আমাদের পতাকা। যাঁরা দেশের জন্য লড়েছেন, চলো তাঁদের জন্য দোয়া করি।"],
		["bijoy_gift", "দোয়েল তোমার জন্য একটা ছোট্ট পতাকা এনেছে! এখন থেকে তোমার গ্রামে সবসময় উড়বে।"],
	],
}


## The festival today, or "" (after the grown-ups' setting).
static func get_today() -> String:
	var override := get_override()
	if override == "off":
		return ""
	if override != "auto":
		return override
	return festival_for_date(Time.get_date_dict_from_system())


## Festival for a calendar date {"year", "month", "day"} (Gregorian).
static func festival_for_date(date: Dictionary) -> String:
	var hijri := hijri_for_date(date)
	var month := hijri.y
	var day := hijri.z
	if month == 10 and day <= 3:
		return EID_FITR
	if month == 12 and day >= 10 and day <= 13:
		return EID_ADHA
	var g_month := int(date.get("month", 1))
	var g_day := int(date.get("day", 1))
	if g_month == 12 and g_day == 16:
		return BIJOY
	if month == 9:
		return RAMADAN
	if g_month == 4 and g_day == 14:
		return BOISHAKH
	return ""


## True for Ramadan and the Eids (moon and lanterns belong to these).
static func is_islamic(kind: String) -> bool:
	return kind == RAMADAN or kind == EID_FITR or kind == EID_ADHA


## Islamic (Hijri) date as Vector3i(year, month, day) for a Gregorian date,
## with the Bangladesh lag. Tabular calendar, so it can be a day off.
static func hijri_for_date(date: Dictionary) -> Vector3i:
	var jd := _julian_day(int(date.get("year", 2026)), int(date.get("month", 1)), int(date.get("day", 1))) - BD_DAY_LAG
	var l := jd - 1948440 + 10632
	var n := (l - 1) / 10631
	l = l - 10631 * n + 354
	var j := ((10985 - l) / 5316) * ((50 * l) / 17719) + (l / 5670) * ((43 * l) / 15238)
	l = l - ((30 - j) / 15) * ((17719 * j) / 50) - (j / 16) * ((15238 * j) / 43) + 29
	var month := (24 * l) / 709
	var day := l - (709 * month) / 24
	var year := 30 * n + j - 30
	return Vector3i(year, month, day)


static func _julian_day(year: int, month: int, day: int) -> int:
	var a := (14 - month) / 12
	var y := year + 4800 - a
	var m := month + 12 * a - 3
	return day + (153 * m + 2) / 5 + 365 * y + y / 4 - y / 100 + y / 400 - 32045


static func get_override() -> String:
	var value := str(SaveManager.get_setting(OVERRIDE_KEY, "auto"))
	return value if OVERRIDES.has(value) else "auto"


## Next override (auto -> ramadan -> eid_fitr -> eid_adha -> boishakh ->
## bijoy -> off -> auto).
static func cycle_override() -> String:
	var index := OVERRIDES.find(get_override())
	var next_value: String = OVERRIDES[(index + 1) % OVERRIDES.size()]
	SaveManager.set_setting(OVERRIDE_KEY, next_value)
	SaveManager.save_now()
	return next_value


static func get_override_label(value: String) -> String:
	match value:
		RAMADAN:
			return "রমজান (দেখার জন্য)"
		EID_FITR:
			return "ঈদুল ফিতর (দেখার জন্য)"
		EID_ADHA:
			return "ঈদুল আযহা (দেখার জন্য)"
		BOISHAKH:
			return "পহেলা বৈশাখ (দেখার জন্য)"
		BIJOY:
			return "বিজয় দিবস (দেখার জন্য)"
		"off":
			return "বন্ধ"
	return "তারিখ দেখে"


## Big greeting for the map and the start of a run.
static func get_greeting(kind: String) -> String:
	match kind:
		RAMADAN:
			return "রমজান মোবারক"
		EID_FITR, EID_ADHA:
			return "ঈদ মোবারক"
		BOISHAKH:
			return "শুভ নববর্ষ"
		BIJOY:
			return "শুভ বিজয় দিবস"
	return ""


static func get_name_bn(kind: String) -> String:
	match kind:
		RAMADAN:
			return "রমজান"
		EID_FITR:
			return "ঈদুল ফিতর"
		EID_ADHA:
			return "ঈদুল আযহা"
		BOISHAKH:
			return "পহেলা বৈশাখ"
		BIJOY:
			return "বিজয় দিবস"
	return ""


# =============================================================================
# Story pages and gifts (once per festival per year: Hijri year for Ramadan
# and the Eids, Gregorian year for Pohela Boishakh and Bijoy Dibosh)
# =============================================================================

static func _seen_key(kind: String) -> String:
	var today := Time.get_date_dict_from_system()
	var year := int(today.get("year", 2026)) if SOLAR_FESTIVALS.has(kind) else hijri_for_date(today).x
	if get_override() != "auto":
		year = 0   # a grown-up's "show me" try counts as its own year
	return "%s_%d" % [kind, year]


static func should_show_story(kind: String) -> bool:
	if kind.is_empty() or not PAGES.has(kind):
		return false
	var seen = SaveManager.get_setting(SEEN_KEY, {})
	return not (seen is Dictionary and bool((seen as Dictionary).get(_seen_key(kind), false)))


## Marks this year's story seen and gives the festival's gift (kept for good).
static func mark_story_seen(kind: String) -> void:
	var raw = SaveManager.get_setting(SEEN_KEY, {})
	var seen: Dictionary = (raw as Dictionary).duplicate() if raw is Dictionary else {}
	seen[_seen_key(kind)] = true
	SaveManager.set_setting(SEEN_KEY, seen)
	if GIFT_OF.has(kind):
		give_gift(str(GIFT_OF[kind]))
	SaveManager.save_now()


static func get_pages(kind: String) -> Array:
	return PAGES.get(kind, [])


static func get_gifts() -> Array[String]:
	var out: Array[String] = []
	var raw = SaveManager.get_setting(GIFTS_KEY, [])
	if raw is Array:
		for item in raw:
			out.append(str(item))
	return out


static func has_gift(gift_id: String) -> bool:
	return get_gifts().has(gift_id)


static func give_gift(gift_id: String) -> void:
	var gifts := get_gifts()
	if gifts.has(gift_id):
		return
	gifts.append(gift_id)
	SaveManager.set_setting(GIFTS_KEY, gifts)


## Outfit colour indexes the hero may wear: the four usual ones and any
## festival colours already given.
static func get_open_color_indexes() -> Array[int]:
	var out: Array[int] = [0, 1, 2, 3]
	for gift_id in GIFT_COLOR_INDEX.keys():
		if has_gift(str(gift_id)):
			out.append(int(GIFT_COLOR_INDEX[gift_id]))
	return out
