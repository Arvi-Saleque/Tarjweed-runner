extends RefCounted
## TownPlan - stage 2, the town of books: its seven quarters and 24 levels (docs/stages/STAGE-02.md).
## Only names, letters and places so far; the games of the levels come later.

## "new" letters are shown on the panel; "page" says which exercise page of the book it is.
const AREAS: Array[Dictionary] = [
	{"id": "port", "name": "নদীবন্দর", "levels": [
		{"title": "রহস্যময় বই", "new": ["02_ba"]},
		{"title": "তিন ভাইয়ের বাক্স", "new": ["02_ba", "03_ta", "04_tha"]},
		{"title": "হারানো পাল", "new": ["05_jim", "06_hha", "07_kha"]}]},
	{"id": "market", "name": "বইয়ের বাজার", "levels": [
		{"title": "কালির রহস্য", "new": ["12_sin", "13_shin"]},
		{"title": "এলোমেলো দোকান", "page": 9},
		{"title": "হারানো বইয়ের মলাট", "page": 9}]},
	{"id": "crafts", "name": "কারিগরপল্লি", "levels": [
		{"title": "কাঠের নকশা", "new": ["14_sad", "15_dad"]},
		{"title": "মাটির কারিগর", "new": ["16_taa", "17_zaa"]},
		{"title": "গোপন সিলমোহর", "new": ["18_ain", "19_ghain"]}]},
	{"id": "garden", "name": "আবিষ্কারের বাগান", "levels": [
		{"title": "পানির চাকা", "new": ["20_fa", "21_qaf"]},
		{"title": "ফোয়ারার রহস্য", "page": 11},
		{"title": "আবিষ্কারকের যন্ত্র", "page": 11}]},
	{"id": "stars", "name": "তারা দেখার মিনার", "levels": [
		{"title": "আকাশের মানচিত্র", "new": ["22_kaf", "23_lam"]},
		{"title": "তারার সংকেত", "new": ["24_mim", "25_nun"]},
		{"title": "চাঁদের রহস্য", "new": ["27_ha", "28_ya"]},
		{"title": "রহস্যময় আকাশ", "new": ["29_hamza"]}]},
	{"id": "library", "name": "বড় পাঠাগার", "levels": [
		{"title": "বন্ধ আলমারি", "page": 13},
		{"title": "গোপন পাঠকক্ষ", "page": 13},
		{"title": "হারানো ছয় বন্ধু", "new": ["01_alif", "08_dal", "10_ra"]},
		{"title": "অসম্পূর্ণ বই", "page": 14}]},
	{"id": "feast", "name": "জ্ঞান উৎসব", "levels": [
		{"title": "হরফের মহাধাঁধা", "page": 14},
		{"title": "ছোট্ট গবেষক", "page": 14},
		{"title": "আজ আমি শিক্ষক", "page": 14},
		{"title": "জ্ঞানের মহোৎসব", "page": 14}]},
]


static func area(id: String) -> Dictionary:
	for one in AREAS:
		if one["id"] == id:
			return one
	return {}


## How many levels come before this quarter (its first one is number first + 1).
static func first(id: String) -> int:
	var before := 0
	for one in AREAS:
		if one["id"] == id:
			break
		before += (one["levels"] as Array).size()
	return before


static func level_id(number: int) -> String:
	return "s2_l%02d" % number


## The quarter of the last level that has stars (the first one, when none has).
static func area_last_played() -> String:
	var number := 0
	var at := str(AREAS[0]["id"])
	for one in AREAS:
		for level in one["levels"]:
			number += 1
			if preload("res://scripts/learning/journey.gd").stars(level_id(number)) > 0:
				at = str(one["id"])
	return at


## The quarter of level `number` (1 to 24).
static func area_of(number: int) -> String:
	for one in AREAS:
		number -= (one["levels"] as Array).size()
		if number <= 0:
			return str(one["id"])
	return str(AREAS[0]["id"])


## The quarter of the level that is played now.
static func area_now() -> String:
	if str(preload("res://scripts/learning/mission_session.gd").active.get("id", "")).begins_with("s3_"):
		var isles := preload("res://scripts/learning/isles/isle_plan.gd")      # (stage 3)
		return isles.area_of(maxi(1, preload("res://scripts/learning/premium/game_frame.gd").level))
	var level: int = preload("res://scripts/learning/premium/game_frame.gd").level
	return area_of(level) if level > 0 else str(AREAS[0]["id"])
