extends RefCounted
## Curriculum - the whole Noorani Qaida journey as data: one World per lesson
## of the family's Qaida book (17, see QaidaBook), each with its missions.
## Worlds 1-4 are built: the 28 letters, joined letters, the muqatta'at, and
## যবর/যের/পেশ.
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

const QaidaBook = preload("res://scripts/learning/qaida_book.gd")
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

const WORLD_MUQ := "muqattaat"
const WORLD_HARAKAT := "harakat"
## One World per lesson of the family's Noorani Qaida (QaidaBook.LESSONS),
## in the book's order. 1-4 are built; 5-17 are laid out for later.
const WORLDS: Array[Dictionary] = [
	{"id": "letters", "num": 1, "name": "হরফের রাজ্য", "topic": "২৮টি আরবি হরফ চেনা",
		"type": "letter", "status": STATUS_PLAYABLE, "color": Color("4C9A3F")},
	{"id": "joined", "num": 2, "name": "হরফের বন্ধুত্ব", "topic": "হরফ জোড়া: শুরু, মাঝ ও শেষের রূপ",
		"type": "joined", "status": STATUS_PLAYABLE, "color": Color("2E86AB")},
	{"id": "muqattaat", "num": 3, "name": "হরফের রহস্য", "topic": "হুরূফে মুকাত্তাআত",
		"type": "muqattaat", "status": STATUS_PLAYABLE, "color": Color("6A4C9C")},
	{"id": "harakat", "num": 4, "name": "হরকতের জাদু", "topic": "যবর, যের, পেশ",
		"type": "harakat", "status": STATUS_PLAYABLE, "color": Color("D98E1F")},
	{"id": "tanween", "num": 5, "name": "তানবীনের পাহাড়", "topic": "দুই যবর, দুই যের, দুই পেশ",
		"type": "tanween", "status": STATUS_PLANNED, "color": Color("8E5BB5")},
	{"id": "mashq_harakat", "num": 6, "name": "শব্দের মাঠ", "topic": "হারাকাত আর তানবীনের শব্দ",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("3E7CB1")},
	{"id": "khari", "num": 7, "name": "খাড়া হরকতের মিনার", "topic": "খাড়া যবর, খাড়া যের, উল্টা পেশ",
		"type": "madd", "status": STATUS_PLANNED, "color": Color("C9772B")},
	{"id": "madd_leen", "num": 8, "name": "মাদ্দের লম্বা নদী", "topic": "মাদ্দ আর লীন",
		"type": "madd", "status": STATUS_PLANNED, "color": Color("2F8F83")},
	{"id": "mashq_madd", "num": 9, "name": "টেনে পড়ার মেলা", "topic": "খাড়া হরকত, মাদ্দ, লীনের শব্দ",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("5E8C31")},
	{"id": "sukoon", "num": 10, "name": "সুকুনের শান্ত গ্রাম", "topic": "জযম দিয়ে থামা",
		"type": "sukoon", "status": STATUS_PLANNED, "color": Color("C2553A")},
	{"id": "mashq_sukoon", "num": 11, "name": "সুকুনের শব্দ", "topic": "সুকুনের শব্দ পড়া",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("A24936")},
	{"id": "shaddah", "num": 12, "name": "তাশদীদের শক্ত সেতু", "topic": "দুইবার পড়া",
		"type": "shaddah", "status": STATUS_PLANNED, "color": Color("B0413E")},
	{"id": "mashq_shaddah", "num": 13, "name": "তাশদীদের শব্দ", "topic": "তাশদীদের শব্দ পড়া",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("8E3B46")},
	{"id": "shaddah_sukoon", "num": 14, "name": "তাশদীদ আর সুকূন", "topic": "দুটো একসাথে",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("7A5C3E")},
	{"id": "shaddah_double", "num": 15, "name": "জোড়া তাশদীদ", "topic": "পরপর দুই তাশদীদ",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("5C6B8A")},
	{"id": "shaddah_madd", "num": 16, "name": "মাদ্দের পরে তাশদীদ", "topic": "মাদ্দের হরফের পরে তাশদীদ",
		"type": "reading", "status": STATUS_PLANNED, "color": Color("4F7A5A")},
	{"id": "final", "num": 17, "name": "পড়ার মেলা", "topic": "নিয়ম মিলিয়ে পড়া",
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

# =============================================================================
# World 2: হরফের বন্ধুত্ব (letters joined: start, middle and end shapes)
# =============================================================================
# Items are a letter in one shape: "02_ba@initial" (ListenManager form
# items). The shapes come from the font's standard Arabic joining (Unicode
# letters plus kashida), never drawn by hand; a letter's sound is its own
# approved recording. ا د ذ ر ز و never join the next letter, so they only
# have an end shape. No harakat and no word reading here: that is later.
# Missions go start shapes -> end shapes -> middle shapes -> the other
# letters' shapes -> one final check with no help.

const WORLD_JOINED := "joined"
const W2_CHAPTERS: Array[Dictionary] = [
	{"num": 6, "name": "শুরুর রূপ", "stage": 1, "scene": "field"},
	{"num": 7, "name": "শেষের রূপ", "stage": 2, "scene": "river"},
	{"num": 8, "name": "মাঝের রূপ", "stage": 3, "scene": "tea"},
	{"num": 9, "name": "ঘাটের হরফ", "stage": 2, "scene": "river"},
	{"num": 10, "name": "পাহাড় আর বন", "stage": 4, "scene": "forest"},
	{"num": 12, "name": "বইয়ের জোড়া", "stage": 3, "scene": "tea"},
	{"num": 11, "name": "বন্ধুত্বের মেলা", "stage": 5, "scene": "fair"},
]

const W2_MISSIONS: Array[Dictionary] = [
	# --- 6. শুরুর রূপ: ب ت ن م ل at the start of a joined group ---
	{"id": "w2_m01", "world": "joined", "chapter": 6, "title": "দুই বন্ধুর দেখা", "kind": "bridge",
		"new": ["02_ba@initial", "03_ta@initial", "25_nun@initial"], "review": [],
		"practice": "join", "special": "morph", "ride": "runner", "check": 4, "scene": "field"},
	{"id": "w2_m02", "world": "joined", "chapter": 6, "title": "কে হাত ধরে না?", "kind": "delivery",
		"new": ["24_mim@initial", "23_lam@initial"], "review": ["02_ba@initial", "03_ta@initial"],
		"practice": "bridge", "special": "fishing", "ride": "bike", "check": 5, "scene": "market"},
	{"id": "w2_m03", "world": "joined", "chapter": 6, "title": "শুরুর রূপের উৎসব", "kind": "festival",
		"new": [], "review": ["02_ba@initial", "03_ta@initial", "25_nun@initial", "24_mim@initial", "23_lam@initial"],
		"practice": "family", "special": "jtrain", "ride": "car", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 7. শেষের রূপ ---
	{"id": "w2_m04", "world": "joined", "chapter": 7, "title": "নৌকার শেষ মাথা", "kind": "delivery",
		"new": ["02_ba@final", "03_ta@final", "25_nun@final"], "review": ["02_ba@initial", "25_nun@initial"],
		"practice": "morph", "special": "join", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w2_m05", "world": "joined", "chapter": 7, "title": "যারা একা একা থাকে", "kind": "treasure",
		"new": ["24_mim@final", "23_lam@final", "01_alif@final", "10_ra@final"], "review": ["02_ba@final", "03_ta@final"],
		"practice": "bridge", "special": "treasure", "ride": "car", "check": 5, "scene": "river"},
	{"id": "w2_m06", "world": "joined", "chapter": 7, "title": "শেষের রূপের উৎসব", "kind": "festival",
		"new": [], "review": ["02_ba@final", "03_ta@final", "25_nun@final", "24_mim@final", "23_lam@final", "01_alif@final", "10_ra@final"],
		"practice": "separate", "special": "family", "ride": "boat", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 8. মাঝের রূপ ---
	{"id": "w2_m07", "world": "joined", "chapter": 8, "title": "মাঝখানের বন্ধু", "kind": "bridge",
		"new": ["02_ba@medial", "03_ta@medial", "25_nun@medial"], "review": ["02_ba@initial", "03_ta@final"],
		"practice": "morph", "special": "missing", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w2_m08", "world": "joined", "chapter": 8, "title": "লম্বা হরফের ট্রেন", "kind": "plane",
		"new": ["24_mim@medial", "23_lam@medial"], "review": ["02_ba@medial", "25_nun@medial", "03_ta@final"],
		"practice": "jtrain", "special": "separate", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w2_m09", "world": "joined", "chapter": 8, "title": "মাঝের রূপের উৎসব", "kind": "festival",
		"new": [], "review": ["02_ba@medial", "03_ta@medial", "25_nun@medial", "24_mim@medial", "23_lam@medial", "24_mim@initial", "23_lam@final"],
		"practice": "wrongjoin", "special": "missing", "ride": "runner", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 9. ঘাটের হরফ: س د ف ك و ي ج ---
	{"id": "w2_m10", "world": "joined", "chapter": 9, "title": "ঘাটে নৌকা জোড়া", "kind": "delivery",
		"new": ["12_sin@initial", "12_sin@medial", "12_sin@final", "20_fa@initial", "20_fa@final", "08_dal@final"],
		"review": ["02_ba@medial", "24_mim@final"],
		"practice": "join", "special": "balloon", "ride": "boat", "check": 6, "scene": "river"},
	{"id": "w2_m11", "world": "joined", "chapter": 9, "title": "জেলের জাল", "kind": "treasure",
		"new": ["22_kaf@initial", "22_kaf@final", "28_ya@initial", "28_ya@final", "05_jim@initial", "05_jim@medial", "26_waw@final"],
		"review": ["12_sin@final", "20_fa@initial"],
		"practice": "separate", "special": "bridge", "ride": "boat", "check": 6, "scene": "river"},
	{"id": "w2_m12", "world": "joined", "chapter": 9, "title": "ঘাটের উৎসব", "kind": "festival",
		"new": [], "review": ["12_sin@initial", "20_fa@final", "22_kaf@initial", "28_ya@final", "05_jim@initial", "08_dal@final", "26_waw@final"],
		"practice": "family", "special": "wrongjoin", "ride": "car", "check": 7, "scene": "fair", "chapter_end": true},
	# --- 10. পাহাড় আর বন: the other letters ---
	{"id": "w2_m13", "world": "joined", "chapter": 10, "title": "চা বাগানের জোড়া হরফ", "kind": "plane",
		"new": ["04_tha@initial", "07_kha@initial", "13_shin@medial", "19_ghain@initial", "21_qaf@final", "09_dhal@final", "11_zay@final"],
		"review": ["03_ta@initial", "05_jim@medial"],
		"practice": "missing", "special": "jtrain", "ride": "plane", "check": 6, "scene": "tea"},
	{"id": "w2_m14", "world": "joined", "chapter": 10, "title": "সুন্দরবনের জোড়া হরফ", "kind": "fireflies",
		"new": ["27_ha@initial", "06_hha@initial", "14_sad@medial", "15_dad@final", "16_taa@initial", "17_zaa@medial", "18_ain@initial", "18_ain@final"],
		"review": ["07_kha@initial", "19_ghain@initial"],
		"practice": "morph", "special": "separate", "ride": "boat", "check": 6, "scene": "forest"},
	# --- 12. বইয়ের জোড়া (Qaida lesson 2, pages 3-5): لا and the book's own
	# joined words. Same letter recordings; the words are the book's. ---
	{"id": "w2_m16", "world": "joined", "chapter": 12, "title": "লাম আর আলিফের হাত ধরা", "kind": "bridge",
		"new": ["23_lam@initial", "01_alif@final"], "review": ["02_ba@initial", "22_kaf@initial"],
		"practice": "join", "special": "separate", "ride": "bike", "check": 4, "scene": "tea", "words": "lamalif"},
	{"id": "w2_m17", "world": "joined", "chapter": 12, "title": "বইয়ের জোড়া শব্দ", "kind": "delivery",
		"new": [], "review": ["book"],
		"practice": "jtrain", "special": "separate", "ride": "car", "check": 6, "scene": "tea",
		"words": "book", "chapter_end": true},
	# --- 11. বন্ধুত্বের মেলা: everything, then the check alone ---
	{"id": "w2_m15", "world": "joined", "chapter": 11, "title": "হরফের বন্ধুত্বের মহামেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "jtrain", "special": "missing", "ride": "car", "check": 12, "scene": "fair",
		"chapter_end": true, "world_end": true},
]

# =============================================================================
# World 3: হরফের রহস্য (Qaida lesson 3, page 6: the 14 muqatta'at)
# =============================================================================
# Items "mq_01".."mq_14" (QaidaBook.MUQATTAAT), shown as printed. Each is
# recited with its own madd, so each needs a teacher's recording: until it
# is signed off the World is a development preview only. The letters inside
# an opening are the 28 letters, with their approved recordings.

const W3_CHAPTERS: Array[Dictionary] = [
	{"num": 13, "name": "রহস্যের হরফ", "stage": 4, "scene": "forest"},
	{"num": 14, "name": "তারার মেলা", "stage": 5, "scene": "fair"},
]

const W3_MISSIONS: Array[Dictionary] = [
	{"id": "w3_m01", "world": "muqattaat", "chapter": 13, "title": "রহস্যের হরফের সাথে দেখা", "kind": "treasure",
		"new": ["mq_10", "mq_13", "mq_14"], "review": [],
		"practice": "door", "special": "", "ride": "runner", "check": 3, "scene": "forest"},
	{"id": "w3_m02", "world": "muqattaat", "chapter": 13, "title": "শুনে চেনো একা হরফ", "kind": "fireflies",
		"new": [], "review": ["mq_10", "mq_13", "mq_14"],
		"practice": "path", "special": "fishing", "ride": "boat", "check": 3, "scene": "forest"},
	{"id": "w3_m03", "world": "muqattaat", "chapter": 13, "title": "দুই হরফের রহস্য", "kind": "bridge",
		"new": ["mq_06", "mq_08", "mq_09", "mq_11"], "review": ["mq_10", "mq_14"],
		"practice": "stars", "special": "door", "ride": "car", "check": 5, "scene": "field"},
	{"id": "w3_m04", "world": "muqattaat", "chapter": 13, "title": "তিন হরফের রহস্য", "kind": "delivery",
		"new": ["mq_01", "mq_03", "mq_07"], "review": ["mq_06", "mq_09"],
		"practice": "mqtrain", "special": "mqseparate", "ride": "bike", "check": 5, "scene": "market", "chapter_end": true},
	{"id": "w3_m05", "world": "muqattaat", "chapter": 14, "title": "চার আর পাঁচ হরফ", "kind": "plane",
		"new": ["mq_02", "mq_04", "mq_05", "mq_12"], "review": ["mq_01", "mq_07"],
		"practice": "stars", "special": "mqtrain", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w3_m06", "world": "muqattaat", "chapter": 14, "title": "শুনে সাজাও", "kind": "bridge",
		"new": [], "review": ["mq_01", "mq_02", "mq_05", "mq_07", "mq_12", "mq_04"],
		"practice": "mqtrain", "special": "stars", "ride": "runner", "check": 5, "scene": "field"},
	{"id": "w3_m07", "world": "muqattaat", "chapter": 14, "title": "রহস্যের মিশ্র অভিযান", "kind": "fireflies",
		"new": [], "review": ["*"],
		"practice": "path", "special": "balloon", "ride": "boat", "check": 6, "scene": "river"},
	{"id": "w3_m08", "world": "muqattaat", "chapter": 14, "title": "রহস্যের মহামেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "door", "special": "mqseparate", "ride": "car", "check": 10, "scene": "fair",
		"chapter_end": true, "world_end": true},
]

# =============================================================================
# World 4: হরকতের জাদু (Qaida lesson 4, pages 6-8: যবর, যের, পেশ)
# =============================================================================
# Items "02_ba^fatha" (QaidaBook), in the book's letter order (by where the
# sound comes from). A marked letter is a new sound: each needs a teacher's
# recording (never the letter's name); a development preview until signed.
# যবর on four groups of seven letters, then যের, then পেশ; then the three
# sounds of one letter side by side; then mixed games and reading alone.

const W4_CHAPTERS: Array[Dictionary] = [
	{"num": 15, "name": "যবর", "stage": 1, "scene": "field"},
	{"num": 16, "name": "যের", "stage": 2, "scene": "river"},
	{"num": 17, "name": "পেশ", "stage": 3, "scene": "hills"},
	{"num": 18, "name": "একই হরফ, তিন ধ্বনি", "stage": 4, "scene": "forest"},
	{"num": 19, "name": "হরকতের মেলা", "stage": 5, "scene": "fair"},
]

const W4_MISSIONS: Array[Dictionary] = [
	# --- 15. যবর ---
	{"id": "w4_m01", "world": "harakat", "chapter": 15, "title": "যবরের প্রথম ঢেউ", "kind": "bridge",
		"new": ["01_alif^fatha", "27_ha^fatha", "18_ain^fatha", "06_hha^fatha", "19_ghain^fatha", "07_kha^fatha", "21_qaf^fatha"], "review": [],
		"practice": "factory", "special": "fishing", "ride": "runner", "check": 5, "scene": "field"},
	{"id": "w4_m02", "world": "harakat", "chapter": 15, "title": "গলা থেকে মুখে যবর", "kind": "delivery",
		"new": ["22_kaf^fatha", "05_jim^fatha", "13_shin^fatha", "28_ya^fatha", "15_dad^fatha", "23_lam^fatha", "25_nun^fatha"], "review": ["01_alif^fatha", "27_ha^fatha"],
		"practice": "path", "special": "factory", "ride": "car", "check": 5, "scene": "market"},
	{"id": "w4_m03", "world": "harakat", "chapter": 15, "title": "বাগানের যবর", "kind": "treasure",
		"new": ["10_ra^fatha", "16_taa^fatha", "08_dal^fatha", "03_ta^fatha", "14_sad^fatha", "12_sin^fatha", "11_zay^fatha"], "review": ["22_kaf^fatha", "05_jim^fatha"],
		"practice": "balloon", "special": "missingh", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w4_m04", "world": "harakat", "chapter": 15, "title": "যবরের উৎসব", "kind": "festival",
		"new": ["17_zaa^fatha", "09_dhal^fatha", "04_tha^fatha", "20_fa^fatha", "26_waw^fatha", "02_ba^fatha", "24_mim^fatha"], "review": ["10_ra^fatha", "16_taa^fatha"],
		"practice": "treasure", "special": "wrongmark", "ride": "boat", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 16. যের ---
	{"id": "w4_m05", "world": "harakat", "chapter": 16, "title": "নিচে বসে যের", "kind": "bridge",
		"new": ["01_alif^kasra", "27_ha^kasra", "18_ain^kasra", "06_hha^kasra", "19_ghain^kasra", "07_kha^kasra", "21_qaf^kasra"], "review": ["01_alif^fatha", "27_ha^fatha", "18_ain^fatha"],
		"practice": "factory", "special": "compare", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w4_m06", "world": "harakat", "chapter": 16, "title": "যেরের ঝরনা", "kind": "delivery",
		"new": ["22_kaf^kasra", "05_jim^kasra", "13_shin^kasra", "28_ya^kasra", "15_dad^kasra", "23_lam^kasra", "25_nun^kasra"], "review": ["22_kaf^fatha", "05_jim^fatha", "13_shin^fatha", "01_alif^kasra", "27_ha^kasra"],
		"practice": "compare", "special": "path", "ride": "car", "check": 5, "scene": "river"},
	{"id": "w4_m07", "world": "harakat", "chapter": 16, "title": "যেরের নৌকা", "kind": "treasure",
		"new": ["10_ra^kasra", "16_taa^kasra", "08_dal^kasra", "03_ta^kasra", "14_sad^kasra", "12_sin^kasra", "11_zay^kasra"], "review": ["10_ra^fatha", "16_taa^fatha", "08_dal^fatha", "22_kaf^kasra", "05_jim^kasra"],
		"practice": "road", "special": "missingh", "ride": "bike", "check": 5, "scene": "hills"},
	{"id": "w4_m08", "world": "harakat", "chapter": 16, "title": "যেরের উৎসব", "kind": "festival",
		"new": ["17_zaa^kasra", "09_dhal^kasra", "04_tha^kasra", "20_fa^kasra", "26_waw^kasra", "02_ba^kasra", "24_mim^kasra"], "review": ["17_zaa^fatha", "09_dhal^fatha", "04_tha^fatha", "10_ra^kasra", "16_taa^kasra"],
		"practice": "wrongmark", "special": "factory", "ride": "plane", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 17. পেশ ---
	{"id": "w4_m09", "world": "harakat", "chapter": 17, "title": "মাথায় পেশ", "kind": "bridge",
		"new": ["01_alif^damma", "27_ha^damma", "18_ain^damma", "06_hha^damma", "19_ghain^damma", "07_kha^damma", "21_qaf^damma"], "review": ["01_alif^kasra", "27_ha^kasra", "18_ain^kasra"],
		"practice": "factory", "special": "compare", "ride": "runner", "check": 5, "scene": "hills"},
	{"id": "w4_m10", "world": "harakat", "chapter": 17, "title": "পেশের পাহাড়", "kind": "delivery",
		"new": ["22_kaf^damma", "05_jim^damma", "13_shin^damma", "28_ya^damma", "15_dad^damma", "23_lam^damma", "25_nun^damma"], "review": ["22_kaf^kasra", "05_jim^kasra", "13_shin^kasra", "01_alif^damma", "27_ha^damma"],
		"practice": "compare", "special": "road", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w4_m11", "world": "harakat", "chapter": 17, "title": "পেশের আকাশ", "kind": "treasure",
		"new": ["10_ra^damma", "16_taa^damma", "08_dal^damma", "03_ta^damma", "14_sad^damma", "12_sin^damma", "11_zay^damma"], "review": ["10_ra^kasra", "16_taa^kasra", "08_dal^kasra", "22_kaf^damma", "05_jim^damma"],
		"practice": "missingh", "special": "balloon", "ride": "boat", "check": 5, "scene": "forest"},
	{"id": "w4_m12", "world": "harakat", "chapter": 17, "title": "পেশের উৎসব", "kind": "festival",
		"new": ["17_zaa^damma", "09_dhal^damma", "04_tha^damma", "20_fa^damma", "26_waw^damma", "02_ba^damma", "24_mim^damma"], "review": ["17_zaa^kasra", "09_dhal^kasra", "04_tha^kasra", "10_ra^damma", "16_taa^damma"],
		"practice": "wrongmark", "special": "compare", "ride": "car", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 18. একই হরফ, তিন ধ্বনি ---
	{"id": "w4_m13", "world": "harakat", "chapter": 18, "title": "একই হরফের তিন গান", "kind": "bridge",
		"new": [], "review": ["01_alif^fatha", "01_alif^kasra", "01_alif^damma", "27_ha^fatha", "27_ha^kasra", "27_ha^damma", "18_ain^fatha", "18_ain^kasra", "18_ain^damma", "06_hha^fatha", "06_hha^kasra", "06_hha^damma", "22_kaf^fatha", "22_kaf^kasra", "22_kaf^damma", "05_jim^fatha", "05_jim^kasra", "05_jim^damma", "13_shin^fatha", "13_shin^kasra", "13_shin^damma"],
		"practice": "compare", "special": "factory", "ride": "runner", "check": 6, "scene": "field"},
	{"id": "w4_m14", "world": "harakat", "chapter": 18, "title": "তিন ধ্বনির নদী", "kind": "delivery",
		"new": [], "review": ["10_ra^fatha", "10_ra^kasra", "10_ra^damma", "16_taa^fatha", "16_taa^kasra", "16_taa^damma", "08_dal^fatha", "08_dal^kasra", "08_dal^damma", "03_ta^fatha", "03_ta^kasra", "03_ta^damma", "17_zaa^fatha", "17_zaa^kasra", "17_zaa^damma", "09_dhal^fatha", "09_dhal^kasra", "09_dhal^damma", "04_tha^fatha", "04_tha^kasra", "04_tha^damma"],
		"practice": "compare", "special": "road", "ride": "boat", "check": 6, "scene": "river"},
	# --- 19. হরকতের মেলা ---
	{"id": "w4_m15", "world": "harakat", "chapter": 19, "title": "শুনে হরকত বসাও", "kind": "treasure",
		"new": [], "review": ["28_ya^fatha", "28_ya^kasra", "28_ya^damma", "15_dad^fatha", "15_dad^kasra", "15_dad^damma", "23_lam^fatha", "23_lam^kasra", "23_lam^damma", "25_nun^fatha", "25_nun^kasra", "25_nun^damma", "10_ra^fatha", "10_ra^kasra", "10_ra^damma", "16_taa^fatha", "16_taa^kasra", "16_taa^damma", "20_fa^fatha", "20_fa^kasra", "20_fa^damma", "26_waw^fatha", "26_waw^kasra", "26_waw^damma"],
		"practice": "factory", "special": "missingh", "ride": "bike", "check": 6, "scene": "tea"},
	{"id": "w4_m16", "world": "harakat", "chapter": 19, "title": "দোয়েলের ভুল হরকত", "kind": "fireflies",
		"new": [], "review": ["19_ghain^fatha", "19_ghain^kasra", "19_ghain^damma", "07_kha^fatha", "07_kha^kasra", "07_kha^damma", "21_qaf^fatha", "21_qaf^kasra", "21_qaf^damma", "02_ba^fatha", "02_ba^kasra", "02_ba^damma", "24_mim^fatha", "24_mim^kasra", "24_mim^damma"],
		"practice": "wrongmark", "special": "compare", "ride": "car", "check": 6, "scene": "forest"},
	{"id": "w4_m17", "world": "harakat", "chapter": 19, "title": "হরকতের মিশ্র অভিযান", "kind": "plane",
		"new": [], "review": ["*"],
		"practice": "road", "special": "balloon", "ride": "plane", "check": 8, "scene": "hills"},
	{"id": "w4_m18", "world": "harakat", "chapter": 19, "title": "নিজে পড়ার মহামেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "selfread", "special": "compare", "ride": "car", "check": 12, "scene": "fair", "chapter_end": true, "world_end": true},
]

const W3_REVISION_TEMPLATE := {
	"id": "revision_w3", "world": "muqattaat", "chapter": 0, "title": "দোয়েলের রহস্য-রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "door", "special": "", "ride": "",
	"check": 4, "scene": "forest", "revision": true,
}
const W3_REVISION_ACTIVITIES: Array[String] = ["door", "path", "stars", "mqtrain", "fishing", "balloon"]
const W4_REVISION_TEMPLATE := {
	"id": "revision_w4", "world": "harakat", "chapter": 0, "title": "দোয়েলের হরকত-রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "compare", "special": "", "ride": "",
	"check": 5, "scene": "field", "revision": true,
}
const W4_REVISION_ACTIVITIES: Array[String] = ["compare", "factory", "road", "missingh", "fishing", "balloon", "treasure"]

const W2_REVISION_TEMPLATE := {
	"id": "revision_w2", "world": "joined", "chapter": 0, "title": "দোয়েলের রূপের রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "morph", "special": "", "ride": "",
	"check": 5, "scene": "river", "revision": true,
}
## World 2 activities a revision can use.
const W2_REVISION_ACTIVITIES: Array[String] = ["morph", "join", "missing", "separate", "jtrain", "fishing", "balloon", "treasure"]


static func world_of(entry: Dictionary) -> String:
	return str(entry.get("world", WORLD_LETTERS))


## A World's missions in order.
static func missions_of(world_id: String) -> Array[Dictionary]:
	match world_id:
		WORLD_JOINED:
			return W2_MISSIONS
		WORLD_MUQ:
			return W3_MISSIONS
		WORLD_HARAKAT:
			return W4_MISSIONS
	return MISSIONS


static func chapters_of(world_id: String) -> Array[Dictionary]:
	match world_id:
		WORLD_JOINED:
			return W2_CHAPTERS
		WORLD_MUQ:
			return W3_CHAPTERS
		WORLD_HARAKAT:
			return W4_CHAPTERS
	return CHAPTERS


## The Worlds that have missions, in order.
const MISSION_WORLDS: Array[String] = ["letters", "joined", "muqattaat", "harakat"]


static func revision_template(world_id: String) -> Dictionary:
	match world_id:
		WORLD_JOINED:
			return W2_REVISION_TEMPLATE
		WORLD_MUQ:
			return W3_REVISION_TEMPLATE
		WORLD_HARAKAT:
			return W4_REVISION_TEMPLATE
	return REVISION_TEMPLATE


static func revision_activities(world_id: String) -> Array[String]:
	match world_id:
		WORLD_JOINED:
			return W2_REVISION_ACTIVITIES
		WORLD_MUQ:
			return W3_REVISION_ACTIVITIES
		WORLD_HARAKAT:
			return W4_REVISION_ACTIVITIES
	return REVISION_ACTIVITIES


## The World of a mission id ("w2_m03" -> "joined").
static func world_of_id(id: String) -> String:
	if id.begins_with("w2_") or id == "revision_w2":
		return WORLD_JOINED
	if id.begins_with("w3_") or id == "revision_w3":
		return WORLD_MUQ
	if id.begins_with("w4_") or id == "revision_w4":
		return WORLD_HARAKAT
	return WORLD_LETTERS


## The book's words a mission practises joining with (letter ids in
## reading order): "lamalif" (لا and the page 3 pairs), "book" (lesson 2's
## words); [] for none.
static func mission_words(entry: Dictionary) -> Array:
	var out: Array = []
	match str(entry.get("words", "")):
		"lamalif":
			for text in ["لا", "با", "كا", "لح", "بلب"]:
				out.append(QaidaBook.letters_of(text))
		"book":
			for text in QaidaBook.BOOK_WORDS:
				out.append(QaidaBook.letters_of(text))
	return out


## Every World 2 item (a letter in each shape it really has).
static func joined_items() -> Array[String]:
	var out: Array[String] = []
	for letter: Dictionary in ListenManager.get_all_letters():
		for form in ListenManager.real_forms(str(letter["id"])):
			out.append(ListenManager.form_item(str(letter["id"]), form))
	return out


## Activity ids -> Bangla names (mission cards, parent report).
const ACTIVITY_NAMES := {
	"firefly": "জোনাকি ধরো", "boat_race": "নৌকা বাইচ", "butterfly": "প্রজাপতি ধরো",
	"trace": "আঙুলে আঁকো", "dots": "নুকতা বসাও", "detective": "শব্দ গোয়েন্দা",
	"memory": "জোড়া মেলাও", "puzzle": "অক্ষর জোড়া", "fishing": "মাছ ধরা",
	"treasure": "গুপ্তধন খোঁজা", "nest": "দোয়েলের বাসা", "train": "অক্ষরের ট্রেন",
	"fruit": "ফলের বাগান", "balloon": "বেলুনের অভিযান", "rainbow": "রংধনু তৈরি",
	"hideseek": "লুকোচুরি", "cloud": "মেঘ সরাও", "shop": "ছোট্ট দোকান",
	"home": "দোয়েলের বাড়ি", "teacher": "আজ তুমি শিক্ষক",
	"join": "হরফের বন্ধুত্ব", "morph": "রূপ বদল", "jtrain": "জোড়া হরফের ট্রেন", "missing": "হারানো হরফ",
	"separate": "বিচ্ছিন্ন করো", "bridge": "সঠিক সেতু", "family": "হরফের পরিবার", "wrongjoin": "দোয়েলের ভুল ধরো",
	"door": "রহস্যের দরজা", "stars": "আকাশের তারা", "mqtrain": "হরফের ট্রেন", "path": "আলোর পথ",
	"mqseparate": "হরফ আলাদা করো", "factory": "হরকতের কারখানা", "compare": "একই হরফ, তিন ধ্বনি",
	"road": "ধ্বনির রাস্তা", "missingh": "হারানো হরকত", "wrongmark": "দোয়েলের ভুল হরকত", "selfread": "নিজে পড়ো",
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
	for list in [MISSIONS, W2_MISSIONS, W3_MISSIONS, W4_MISSIONS]:
		for entry: Dictionary in list:
			if str(entry["id"]) == id:
				return entry
	return {}


## The mission's place within its own World (0-based), -1 when unknown.
static func mission_index(id: String) -> int:
	for list in [MISSIONS, W2_MISSIONS, W3_MISSIONS, W4_MISSIONS]:
		for i in (list as Array).size():
			if str(list[i]["id"]) == id:
				return i
	return -1


static func chapter(num: int) -> Dictionary:
	for entry in CHAPTERS + W2_CHAPTERS + W3_CHAPTERS + W4_CHAPTERS:
		if int(entry["num"]) == num:
			return entry
	return {}


static func missions_of_chapter(num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry in MISSIONS + W2_MISSIONS + W3_MISSIONS + W4_MISSIONS:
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
		if str(id) == "book":
			# Every shape inside the book's lesson 2 words.
			for word: Array in mission_words({"words": "book"}):
				var forms := ListenManager.forms_in_word(word)
				for i in word.size():
					var shape := ListenManager.form_item(str(word[i]), forms[i])
					if not out.has(shape) and not ListenManager.get_letter(shape).is_empty():
						out.append(shape)
		elif str(id) == "*":
			if world_of(entry) != WORLD_LETTERS:
				# The whole World: every item taught in its missions.
				for m in missions_of(world_of(entry)):
					for item in m.get("new", []):
						if not out.has(str(item)):
							out.append(str(item))
			else:
				for letter: Dictionary in ListenManager.get_all_letters():
					if not out.has(str(letter["id"])):
						out.append(str(letter["id"]))
		elif not out.has(str(id)):
			out.append(str(id))
	return out


## Letters (or shapes) the child has met by the end of a mission.
static func letters_met_through(index: int, world_id: String = WORLD_LETTERS) -> Array[String]:
	var list := missions_of(world_id)
	var out: Array[String] = []
	for i in range(0, mini(index + 1, list.size())):
		for id in mission_letters(list[i]):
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
		WORLD_MUQ:
			for entry in QaidaBook.MUQATTAAT:
				out.append(_qaida_item(id, str(entry["id"])))
		WORLD_HARAKAT:
			for item_id in QaidaBook.harakat_items():
				out.append(_qaida_item(id, item_id))
		WORLD_JOINED:
			# Shapes from the standard Unicode joining of the 28 letters (the
			# font shapes them), each sounding as its own approved letter
			# recording: nothing here is new teaching content to verify.
			for item_id in joined_items():
				var base := ListenManager.base_id(item_id)
				out.append({"id": item_id, "type": "joined", "text": str(ListenManager.get_letter(item_id).get("letter", "")),
					"audio": "res://assets/Audio/letters/%s" % base, "verified": true,
					"has_audio": ListenManager.has_letter_audio(base)})
		"reading":
			pass   # words come from the teacher's own list later
	return out


## A Qaida item: verified once the teacher has signed off its recording.
static func _qaida_item(world_id: String, item_id: String) -> Dictionary:
	var key := QaidaBook.audio_key(item_id)
	return {"id": item_id, "type": world_id, "text": str(ListenManager.get_letter(item_id).get("letter", "")),
		"audio": QaidaBook.AUDIO_DIR + key, "verified": QaidaBook.is_ready(key),
		"has_audio": not QaidaBook.audio_path(key).is_empty()}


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


## Open for children, or (debug builds) shown as a development preview: a
## World whose games are built but whose recordings wait for the teacher.
static func is_world_available(id: String) -> bool:
	if is_world_open(id):
		return true
	var info := world(id)
	return QaidaBook.preview_enabled() and str(info.get("status", "")) == STATUS_PLAYABLE \
		and MISSION_WORLDS.has(id)


## A World in preview: playable here, but not for children yet.
static func is_world_preview(id: String) -> bool:
	return is_world_available(id) and not is_world_open(id)
