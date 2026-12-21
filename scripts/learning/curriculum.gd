extends RefCounted
## Curriculum - the whole Noorani Qaida journey as data: nine Worlds, each
## with its lessons, and World 1 ("হরফের রাজ্য", the 28 single letters)
## as missions the child can play now.
##
## Only a World whose every item is marked verified AND has its recording
## in the game opens for children (is_world_open). Worlds 2-9 are laid out
## here so new lessons are data, not new code: each item names its Arabic
## text and the audio file it needs. Their items start unverified and
## without audio, so they stay shut ("শীঘ্রই আসছে") until the teacher has
## recorded and checked them. Nothing here invents a pronunciation.
##
## A World 1 mission is one short adventure built around 2-7 letters:
##   new      - letters introduced in this mission (heard, seen, named)
##   review   - letters from before that come back for practice
##   kind     - the adventure's story goal: bridge / delivery / treasure /
##              fireflies / plane / festival (what the run's tracker shows)
##   practice - the activity after the introduction
##   special  - the special challenge after the run (may be "")
##   ride     - the ride Doel suggests (every ride works for every mission)
##   check    - how many untimed, hint-free questions the learning check asks

const WORLD_LETTERS := "letters"
const STATUS_PLAYABLE := "playable"
const STATUS_PLANNED := "planned"

## Lesson types the engine knows. A future World only needs items of one of
## these types; the activities and the run read "text" + "audio".
const LESSON_TYPES: Array[String] = [
	"letter", "joined", "harakat", "tanween", "madd", "leen", "sukoon", "shaddah", "reading",
]

const HARAKAT := {"fatha": "\u064E", "kasra": "\u0650", "damma": "\u064F"}
const TANWEEN := {"fathatan": "\u064B", "kasratan": "\u064D", "dammatan": "\u064C"}
const SUKOON := "\u0652"
const SHADDAH := "\u0651"

const WORLDS: Array[Dictionary] = [
	{"id": "letters", "num": 1, "name": "হরফের রাজ্য", "topic": "২৮টি আরবি হরফ চেনা",
		"type": "letter", "status": STATUS_PLAYABLE, "color": Color("4C9A3F")},
	{"id": "joined", "num": 2, "name": "জোড়া হরফের নদী", "topic": "শব্দের শুরু, মাঝ ও শেষের রূপ",
		"type": "joined", "status": STATUS_PLANNED, "color": Color("2E86AB")},
	{"id": "harakat", "num": 3, "name": "হরকতের বাগান", "topic": "যবর, যের, পেশ",
		"type": "harakat", "status": STATUS_PLANNED, "color": Color("D98E1F")},
	{"id": "tanween", "num": 4, "name": "তানভীনের পাহাড়", "topic": "দুই যবর, দুই যের, দুই পেশ",
		"type": "tanween", "status": STATUS_PLANNED, "color": Color("8E5BB5")},
	{"id": "madd", "num": 5, "name": "মাদ্দের লম্বা নদী", "topic": "টেনে পড়া",
		"type": "madd", "status": STATUS_PLANNED, "color": Color("2F8F83")},
	{"id": "leen", "num": 6, "name": "লীনের নরম বন", "topic": "নরম করে পড়া",
		"type": "leen", "status": STATUS_PLANNED, "color": Color("5E8C31")},
	{"id": "sukoon", "num": 7, "name": "সুকুনের শান্ত গ্রাম", "topic": "জযম দিয়ে থামা",
		"type": "sukoon", "status": STATUS_PLANNED, "color": Color("C2553A")},
	{"id": "shaddah", "num": 8, "name": "তাশদীদের শক্ত সেতু", "topic": "দুইবার পড়া",
		"type": "shaddah", "status": STATUS_PLANNED, "color": Color("B0413E")},
	{"id": "reading", "num": 9, "name": "পড়ার মেলা", "topic": "মিলিয়ে পড়া",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("D9577A")},
]

## The missions of World 1, in order. Chapters follow the letter stages.
const CHAPTERS: Array[Dictionary] = [
	{"num": 1, "name": "ধানক্ষেতের পথ", "stage": 1, "scene": "field"},
	{"num": 2, "name": "নদীর ঘাট", "stage": 2, "scene": "river"},
	{"num": 3, "name": "চা বাগান", "stage": 3, "scene": "tea"},
	{"num": 4, "name": "সুন্দরবন", "stage": 4, "scene": "forest"},
	{"num": 5, "name": "রাজ্যের মেলা", "stage": 5, "scene": "fair"},
]

const MISSIONS: Array[Dictionary] = [
	# --- 1. ধানক্ষেতের পথ: ا ب م ل ت ن ر ---
	{"id": "w1_m01", "chapter": 1, "title": "ভাঙা বাঁশের সাঁকো", "kind": "bridge",
		"new": ["01_alif", "02_ba", "24_mim"], "review": [],
		"practice": "firefly", "special": "nest", "ride": "runner", "check": 4, "scene": "bridge"},
	{"id": "w1_m02", "chapter": 1, "title": "হাটে পার্সেল পৌঁছাও", "kind": "delivery",
		"new": ["23_lam", "03_ta"], "review": ["01_alif", "02_ba", "24_mim"],
		"practice": "shop", "special": "dots", "ride": "bike", "check": 5, "scene": "market"},
	{"id": "w1_m03", "chapter": 1, "title": "ধানক্ষেতের গুপ্তধন", "kind": "treasure",
		"new": ["25_nun", "10_ra"], "review": ["02_ba", "03_ta", "23_lam"],
		"practice": "hideseek", "special": "treasure", "ride": "car", "check": 5, "scene": "field"},
	{"id": "w1_m04", "chapter": 1, "title": "ধানক্ষেতের উৎসব", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "24_mim", "23_lam", "03_ta", "25_nun", "10_ra"],
		"practice": "memory", "special": "train", "ride": "runner", "check": 7, "scene": "fair",
		"chapter_end": true},
	# --- 2. নদীর ঘাট: س د ف ك و ي ج ---
	{"id": "w1_m05", "chapter": 2, "title": "নৌকায় হাটে যাই", "kind": "delivery",
		"new": ["12_sin", "08_dal", "20_fa"], "review": ["10_ra", "25_nun"],
		"practice": "boat_race", "special": "puzzle", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w1_m06", "chapter": 2, "title": "জেলের মাছ ধরা", "kind": "treasure",
		"new": ["22_kaf", "26_waw"], "review": ["12_sin", "08_dal", "20_fa", "23_lam"],
		"practice": "fishing", "special": "detective", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w1_m07", "chapter": 2, "title": "ঘাটের নতুন সাঁকো", "kind": "bridge",
		"new": ["28_ya", "05_jim"], "review": ["22_kaf", "26_waw", "02_ba", "25_nun"],
		"practice": "home", "special": "dots", "ride": "car", "check": 5, "scene": "bridge"},
	{"id": "w1_m08", "chapter": 2, "title": "ঘাটের উৎসব", "kind": "festival",
		"new": [], "review": ["12_sin", "08_dal", "20_fa", "22_kaf", "26_waw", "28_ya", "05_jim"],
		"practice": "butterfly", "special": "rainbow", "ride": "boat", "check": 7, "scene": "fair",
		"chapter_end": true},
	# --- 3. চা বাগান: ث خ ذ ز ش غ ق ---
	{"id": "w1_m09", "chapter": 3, "title": "চা বাগানে গুপ্তধন", "kind": "treasure",
		"new": ["04_tha", "07_kha", "09_dhal"], "review": ["03_ta", "05_jim", "08_dal"],
		"practice": "treasure", "special": "teacher", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w1_m10", "chapter": 3, "title": "পাহাড়ের ওপর বিমান", "kind": "plane",
		"new": ["11_zay", "13_shin"], "review": ["10_ra", "12_sin", "04_tha"],
		"practice": "cloud", "special": "balloon", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w1_m11", "chapter": 3, "title": "বাগানে চায়ের পাতা পৌঁছাও", "kind": "delivery",
		"new": ["19_ghain", "21_qaf"], "review": ["20_fa", "07_kha", "09_dhal"],
		"practice": "trace", "special": "fruit", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w1_m12", "chapter": 3, "title": "চা বাগানের উৎসব", "kind": "festival",
		"new": [], "review": ["04_tha", "07_kha", "09_dhal", "11_zay", "13_shin", "19_ghain", "21_qaf"],
		"practice": "puzzle", "special": "hideseek", "ride": "plane", "check": 7, "scene": "fair",
		"chapter_end": true},
	# --- 4. সুন্দরবন: ه ح ص ض ط ظ ع ---
	{"id": "w1_m13", "chapter": 4, "title": "জোনাকি দিয়ে পথ আলো", "kind": "fireflies",
		"new": ["27_ha", "06_hha", "14_sad"], "review": ["24_mim", "05_jim", "12_sin"],
		"practice": "firefly", "special": "dots", "ride": "boat", "check": 5, "scene": "forest"},
	{"id": "w1_m14", "chapter": 4, "title": "বনে গাছ লাগাই", "kind": "bridge",
		"new": ["15_dad", "16_taa"], "review": ["14_sad", "08_dal", "03_ta"],
		"practice": "nest", "special": "detective", "ride": "runner", "check": 5, "scene": "forest"},
	{"id": "w1_m15", "chapter": 4, "title": "নদীর ওপর উড়াল", "kind": "plane",
		"new": ["17_zaa", "18_ain"], "review": ["16_taa", "19_ghain", "01_alif"],
		"practice": "balloon", "special": "memory", "ride": "plane", "check": 5, "scene": "forest"},
	{"id": "w1_m16", "chapter": 4, "title": "সুন্দরবনের উৎসব", "kind": "festival",
		"new": [], "review": ["27_ha", "06_hha", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain"],
		"practice": "teacher", "special": "treasure", "ride": "boat", "check": 7, "scene": "fair",
		"chapter_end": true},
	# --- 5. রাজ্যের মেলা: all 28 ---
	{"id": "w1_m17", "chapter": 5, "title": "হরফের রাজ্যের মেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "train", "special": "rainbow", "ride": "car", "check": 10, "scene": "fair",
		"chapter_end": true, "world_end": true},
]

## Revision missions are built on the fly from due and weak letters (see
## Mastery.due_letters); this is their template.
const REVISION_TEMPLATE := {
	"id": "revision", "chapter": 0, "title": "দোয়েলের রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "detective", "special": "", "ride": "",
	"check": 5, "scene": "field", "revision": true,
}

## Activity ids -> Bangla names (mission cards, parent report).
const ACTIVITY_NAMES := {
	"firefly": "জোনাকি ধরো", "boat_race": "নৌকা বাইচ", "butterfly": "প্রজাপতি ধরো",
	"trace": "আঙুলে আঁকো", "dots": "নুকতা বসাও", "detective": "শব্দ গোয়েন্দা",
	"memory": "জোড়া মেলাও", "puzzle": "অক্ষর জোড়া", "fishing": "মাছ ধরা",
	"treasure": "গুপ্তধন খোঁজা", "nest": "দোয়েলের বাসা", "train": "অক্ষরের ট্রেন",
	"fruit": "ফলের বাগান", "balloon": "বেলুনের অভিযান", "rainbow": "রংধনু তৈরি",
	"hideseek": "লুকোচুরি", "cloud": "মেঘ সরাও", "shop": "ছোট্ট দোকান",
	"home": "দোয়েলের বাড়ি", "teacher": "আজ তুমি শিক্ষক",
}
## Activities a revision can use (a letter comes back in a game where it
## was not found before: recall across activities).
const REVISION_ACTIVITIES: Array[String] = ["detective", "fishing", "treasure", "fruit", "balloon", "hideseek",
	"shop", "train", "nest", "cloud", "rainbow", "home"]
const KIND_NAMES := {
	"bridge": "সাঁকো বানাও", "delivery": "পৌঁছে দাও", "treasure": "গুপ্তধন খোঁজো",
	"fireflies": "জোনাকি জ্বালাও", "plane": "আকাশে ওড়ো", "festival": "উৎসব",
}


static func world(id: String) -> Dictionary:
	for entry in WORLDS:
		if str(entry["id"]) == id:
			return entry
	return {}


static func mission(id: String) -> Dictionary:
	for entry in MISSIONS:
		if str(entry["id"]) == id:
			return entry
	return {}


static func mission_index(id: String) -> int:
	for i in MISSIONS.size():
		if str(MISSIONS[i]["id"]) == id:
			return i
	return -1


static func chapter(num: int) -> Dictionary:
	for entry in CHAPTERS:
		if int(entry["num"]) == num:
			return entry
	return {}


static func missions_of_chapter(num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in MISSIONS:
		if int(entry["chapter"]) == num:
			out.append(entry)
	return out


## Every letter the mission brings up: new ones first, then the review.
static func mission_letters(entry: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for id in entry.get("new", []):
		if not out.has(str(id)):
			out.append(str(id))
	for id in entry.get("review", []):
		if str(id) == "*":
			for letter: Dictionary in ListenManager.get_all_letters():
				if not out.has(str(letter["id"])):
					out.append(str(letter["id"]))
		elif not out.has(str(id)):
			out.append(str(id))
	return out


## Letters the child has met by the end of a mission (for choices and pools).
static func letters_met_through(index: int) -> Array[String]:
	var out: Array[String] = []
	for i in range(0, mini(index + 1, MISSIONS.size())):
		for id in mission_letters(MISSIONS[i]):
			if not out.has(id):
				out.append(id)
	return out


# =============================================================================
# Future Worlds: items as data
# =============================================================================

## The items a World teaches. World 1: the 28 letters with the game's
## recordings. Later Worlds are generated as a plan (text + the audio path
## a recording must use) and stay unverified until the teacher records them.
static func world_items(id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var letters: Array[Dictionary] = ListenManager.get_all_letters()
	match id:
		WORLD_LETTERS:
			for letter in letters:
				var letter_id := str(letter["id"])
				out.append({"id": letter_id, "type": "letter", "text": str(letter["letter"]),
					"audio": "res://assets/Audio/letters/%s" % letter_id,
					"verified": true, "has_audio": ListenManager.has_letter_audio(letter_id)})
		"harakat", "tanween":
			var marks: Dictionary = HARAKAT if id == "harakat" else TANWEEN
			for letter in letters:
				for mark_name in marks.keys():
					out.append(_planned(id, "%s_%s" % [letter["id"], mark_name], str(letter["letter"]) + str(marks[mark_name])))
		"sukoon":
			for letter in letters:
				out.append(_planned(id, "%s_sukoon" % letter["id"], "\u0627\u064E" + str(letter["letter"]) + SUKOON))
		"shaddah":
			for letter in letters:
				out.append(_planned(id, "%s_shaddah" % letter["id"], str(letter["letter"]) + SHADDAH + HARAKAT["fatha"]))
		"madd":
			for letter in letters:
				out.append(_planned(id, "%s_madd_alif" % letter["id"], str(letter["letter"]) + HARAKAT["fatha"] + "\u0627"))
		"leen":
			for letter in letters:
				out.append(_planned(id, "%s_leen_ya" % letter["id"], str(letter["letter"]) + HARAKAT["fatha"] + "\u064A" + SUKOON))
		"joined":
			for letter in letters:
				var letter_id := str(letter["id"])
				for form in ["initial", "medial", "final"]:
					out.append(_planned(id, "%s_%s" % [letter_id, form], str(ListenManager.get_letter_in_form(letter_id, form).get("letter", ""))))
		"reading":
			pass   # words come from the teacher's own list later
	return out


static func _planned(world_id: String, item_id: String, text: String) -> Dictionary:
	var path := "res://assets/Audio/%s/%s" % [world_id, item_id]
	return {"id": item_id, "type": world_id, "text": text, "audio": path,
		"verified": false, "has_audio": _audio_exists(path)}


static func _audio_exists(base: String) -> bool:
	for ext in ["ogg", "wav", "mp3"]:
		if ResourceLoader.exists("%s.%s" % [base, ext]):
			return true
	return false


## A World opens for children only when it is marked playable and every one
## of its items is verified with a recording in the game.
static func is_world_open(id: String) -> bool:
	var info := world(id)
	if info.is_empty() or str(info.get("status", "")) != STATUS_PLAYABLE:
		return false
	var items := world_items(id)
	if items.is_empty():
		return false
	for item in items:
		if not bool(item.get("verified", false)) or not bool(item.get("has_audio", false)):
			return false
	return true
