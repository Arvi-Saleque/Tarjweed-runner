extends RefCounted
## IslePlan - stage 3, the lost islands: eight islands with four levels each (docs/stages/STAGE-03.md). The same questions as
## TownPlan answers, so the page of the levels serves both. Only the first island is built.

const AREAS: Array[Dictionary] = [
	{"id": "coral", "name": "প্রবাল দ্বীপ", "levels": [
		{"title": "রহস্যময় দ্বীপে প্রথম পদার্পণ", "new": ["mk_15_1_1", "mk_15_1_2", "mk_15_1_6"]},
		{"title": "বৃদ্ধ কারিগর ও নীল বই", "new": ["mk_15_2_1", "mk_15_2_2", "mk_15_2_3"]},
		{"title": "হারানো কাঠের সন্ধানে", "new": ["mk_15_3_1", "mk_15_3_2", "mk_15_3_3"]},
		{"title": "প্রথম সেতু নির্মাণ", "new": ["mk_15_4_1", "mk_15_4_2", "mk_15_4_3"]}]},
	{"id": "bamboo", "name": "ফিসফিসে বাঁশবন", "levels": [
		{"title": "বাঁশবনের গোপন পথ", "new": ["mk_15_5_1", "mk_15_5_2", "mk_15_5_3"]},
		{"title": "গাছের ওপর ছোট্ট গ্রাম", "new": ["mk_15_6_1", "mk_15_6_2", "mk_15_6_3"]},
		{"title": "হারানো দড়ির চাকা", "new": ["mk_15_7_1", "mk_15_8_1"]},
		{"title": "ঝুলন্ত সেতু উদ্ধার", "new": ["mk_15_9_1", "mk_15_10_1"]}]},
	{"id": "falls", "name": "হাজার ঝরনার উপত্যকা", "levels": [
		{"title": "শুকিয়ে যাওয়া বাগান", "new": ["mk_16_1_1", "mk_16_2_1"]},
		{"title": "থেমে যাওয়া পানির চাকা", "new": ["mk_16_3_1", "mk_16_4_1"]},
		{"title": "ঝরনার পেছনে কী আছে?", "new": ["mk_16_5_1", "mk_16_6_1"]},
		{"title": "উপত্যকায় প্রাণের ফিরে আসা", "new": ["mk_16_7_1", "mk_16_8_1"]}]},
	{"id": "gears", "name": "যন্ত্রনগরী", "levels": [
		{"title": "বন্ধ যন্ত্রনগরীর দরজা", "new": ["mk_17_1_3", "mk_17_1_4"]},
		{"title": "আল-জাজারির নকশা", "new": ["mk_17_2_1", "mk_17_2_2"]},
		{"title": "বিশাল গিয়ারের রহস্য", "new": ["mk_17_3_1", "mk_17_3_2"]},
		{"title": "যন্ত্রনগরী আবার সচল", "new": ["mk_17_4_1", "mk_17_4_2"]}]},
	{"id": "sails", "name": "পালের দ্বীপ", "levels": [
		{"title": "বাতাসের সংকেত", "new": ["mk_17_5_1", "mk_17_5_2"]},
		{"title": "পালের কারিগর", "new": ["mk_17_6_1", "mk_17_6_2"]},
		{"title": "দুলতে থাকা সেতু", "new": ["mk_17_7_1", "mk_17_7_3"]},
		{"title": "পাহাড়ের হাওয়াকল", "new": ["mk_17_8_1", "mk_17_8_2"]}]},
	{"id": "glow", "name": "জোনাকির দ্বীপ", "levels": [
		{"title": "জোনাকির রহস্য", "new": ["mk_18_1_1", "mk_18_1_3"]},
		{"title": "শাপলার হ্রদ", "new": ["mk_18_2_1", "mk_18_2_2"]},
		{"title": "স্ফটিকের গুহা", "new": ["mk_18_3_1", "mk_18_3_2"]},
		{"title": "মহালণ্ঠন", "new": ["mk_18_4_1", "mk_18_4_2"]}]},
	{"id": "cloud", "name": "মেঘের দ্বীপ", "levels": [
		{"title": "মেঘে ঢাকা পাহাড়", "new": ["mk_18_5_1", "mk_18_5_4"]},
		{"title": "পাহাড়ি লিফট", "new": ["mk_18_6_1", "mk_18_6_2"]},
		{"title": "মেঘের গাড়ি", "new": ["mk_18_7_2", "mk_18_7_3"]},
		{"title": "দিকনির্দেশক কম্পাস", "new": ["mk_18_8_1", "mk_18_8_2"]}]},
	{"id": "invent", "name": "আবিষ্কারের দ্বীপ", "levels": [
		{"title": "স্মৃতির প্রবেশদ্বার", "new": ["mk_15_2_1", "mk_16_6_5"]},
		{"title": "ছোট্ট আবিষ্কারক", "new": ["mk_17_4_2", "mk_18_1_3"]},
		{"title": "শেষ পাঠাগার", "new": ["mk_18_2_2", "mk_18_6_3"]},
		{"title": "জীবন্ত বইয়ের মহাযন্ত্র", "new": ["mk_15_1_6", "mk_18_8_2"]}]},
]
## All eight, for the blue book: name, colour.
const ISLANDS := [["প্রবাল দ্বীপ", "2FBFB4"], ["ফিসফিসে বাঁশবন", "3FA35A"], ["হাজার ঝরনার উপত্যকা", "3C9FD6"], ["যন্ত্রনগরী", "C98A35"], ["পালের দ্বীপ", "4FA7D8"], ["জোনাকির দ্বীপ", "7A63C8"], ["মেঘের দ্বীপ", "6FB2E6"], ["আবিষ্কারের দ্বীপ", "2C5AA0"]]
const PARTS_KEY := "stage3_parts"


static func area(id: String) -> Dictionary:
	for one in AREAS:
		if one["id"] == id:
			return one
	return {}


static func first(id: String) -> int:
	var before := 0
	for one in AREAS:
		if one["id"] == id:
			break
		before += (one["levels"] as Array).size()
	return before


static func level_id(number: int) -> String:
	return "s3_l%02d" % number


static func area_of(number: int) -> String:
	for one in AREAS:
		number -= (one["levels"] as Array).size()
		if number <= 0:
			return str(one["id"])
	return str(AREAS[-1]["id"])


## A level of stage 3 is played now (what it shares with the older stages stays there as it was).
static func polished() -> bool:
	var now: Dictionary = preload("res://scripts/learning/mission_session.gd").active
	return str(now.get("id", "")).begins_with("s3_l") or bool(now.get("daily", false))


## Island -> the level that ends with its part.
const PART_LEVELS := {1: 4, 2: 8, 3: 12, 4: 16, 5: 20, 6: 24, 7: 28, 8: 30}


static func _kept_parts() -> Array:
	var kept: Variant = SaveManager.get_setting(PARTS_KEY, [])
	return (kept as Array).map(func(n: Variant) -> int: return int(n)) if kept is Array else []


## (Journey.start_anew, for testing: the part this level gave.)
static func lose_part_of(id: String) -> void:
	SaveManager.set_setting(PARTS_KEY, _kept_parts().filter(func(n: int) -> bool: return not PART_LEVELS.has(n) or level_id(PART_LEVELS[n]) != id))


## The parts of the great machine one has: [1, 3 ...] (the number of the island each came from). A level that is passed has given its part, also when an older save has lost it
## (until 2026-12-29 whoever went on with → before the part had come out went without it); not while that level is being played: there it is won before one's eyes.
static func parts() -> Array:
	var out := _kept_parts()
	var now := str(preload("res://scripts/learning/mission_session.gd").active.get("id", ""))
	for island: int in PART_LEVELS:
		var id := level_id(PART_LEVELS[island])
		if not out.has(island) and id != now and preload("res://scripts/learning/journey.gd").is_passed(id):
			out.append(island)
	out.sort()
	return out


## The part of an island is won once, however often one plays. true: it is new.
static func win_part(island: int) -> bool:
	var had := _kept_parts()
	if had.has(island):
		return false
	had.append(island)
	SaveManager.set_setting(PARTS_KEY, had)
	SaveManager.save_now()
	return true
