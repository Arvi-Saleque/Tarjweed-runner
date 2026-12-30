extends RefCounted
## Curriculum - the whole Noorani Qaida journey as data: one World per lesson
## of the family's Qaida book (17, see QaidaBook), each with its missions.
## Worlds 1-7 are built: the 28 letters, joined letters, the muqatta'at,
## যবর/যের/পেশ, tanween, the first words, and the standing marks.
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
const StageBook = preload("res://scripts/learning/stage_book.gd")      # (stages after the third)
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
## in the book's order but for the muqatta'at (lesson 3): their long madd is
## not needed to read, so they stand last of the built Worlds and stay shut
## (owner, 2026-12-26). A World's "num" is what the child sees; mission ids
## keep the lesson's number (w4_ = harakat), so saves stay right.
const WORLDS: Array[Dictionary] = [
	{"id": "letters", "num": 1, "name": "হরফের রাজ্য", "topic": "২৮টি আরবি হরফ চেনা",
		"type": "letter", "status": STATUS_PLAYABLE, "color": Color("4C9A3F")},
	{"id": "joined", "num": 2, "name": "হরফের বন্ধুত্ব", "topic": "হরফ জোড়া: শুরু, মাঝ ও শেষের রূপ",
		"type": "joined", "status": STATUS_PLAYABLE, "color": Color("2E86AB")},
	{"id": "harakat", "num": 3, "name": "হরকতের জাদু", "topic": "যবর, যের, পেশ",
		"type": "harakat", "status": STATUS_PLAYABLE, "color": Color("D98E1F")},
	{"id": "tanween", "num": 4, "name": "তানবীনের পাহাড়", "topic": "দুই যবর, দুই যের, দুই পেশ",
		"type": "tanween", "status": STATUS_PLAYABLE, "color": Color("8E5BB5")},
	{"id": "mashq_harakat", "num": 5, "name": "শব্দের মাঠ", "topic": "হারাকাত আর তানবীনের শব্দ",
		"type": "reading", "status": STATUS_PLAYABLE, "color": Color("3E7CB1")},
	{"id": "khari", "num": 6, "name": "খাড়া হরকতের মিনার", "topic": "খাড়া যবর, খাড়া যের, উল্টা পেশ",
		"type": "madd", "status": STATUS_PLAYABLE, "color": Color("C9772B")},
	{"id": "muqattaat", "num": 7, "name": "হরফের রহস্য", "topic": "হুরূফে মুকাত্তাআত",
		"type": "muqattaat", "status": STATUS_PLAYABLE, "color": Color("6A4C9C")},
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

## Stage 1 of the rebuilt game, ছোট্ট পায়ের পথ (docs/stages/STAGE-01.md). A level says its own steps:
## scenes ("opening", "story_book", "ending"), games (MissionScreen.ACTIVITIES), "run", "check" and
## "celebrate". set: what a step is told besides the letters. They take the place of World 1's missions
## when stage1_on() (a preview until all 17 are made); the ids are new, so nothing saved is touched.
const STAGE1: Array[Dictionary] = [
	{"id": "s1_l01", "chapter": 1, "title": "রহস্যময় চিনির দানা", "kind": "treasure",
		"new": ["01_alif", "02_ba"], "review": [], "steps": ["opening", "story_who", "sugar_dots", "signs", "sand_trace", "run", "check", "celebrate"],
		"ride": "runner", "check": 6, "scene": "field", "set": {"signs": {"feather": true},
			"check": {"dot_asks": [["check_dots", "02_ba", "01_alif"], ["check_bare", "01_alif", "02_ba"]]}}},
	{"id": "s1_l02", "chapter": 1, "title": "নুকতার রহস্য", "kind": "delivery",
		"new": ["03_ta", "04_tha"], "review": ["02_ba"], "steps": ["signs", "dew_dots", "dot_make", "dot_fix", "sand_trace", "run", "check", "birds_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "field", "set": {"signs": {"only": ["03_ta", "04_tha"]}, "dot_fix": {"finale": true}, "sand_trace": {"only": ["03_ta", "04_tha"]},
			"check": {"dot_asks": [["check_1b", "02_ba", "03_ta", "04_tha"], ["check_3a", "04_tha", "02_ba", "03_ta"]]}}},
	{"id": "s1_l03", "chapter": 1, "title": "পুকুরের তিন মাছ", "kind": "treasure",
		"new": ["05_jim", "06_hha", "07_kha"], "review": [], "steps": ["story_birds", "three_fish", "bubble_dots", "sand_trace", "three_ghats", "check", "celebrate"],
		"ride": "boat", "check": 7, "scene": "river", "set": {"three_fish": {"dot_asks": [["check_1a", "07_kha", "05_jim", "06_hha"], ["check_1b", "05_jim", "06_hha", "07_kha"]]},
			"check": {"dot_asks": [["check_bare", "06_hha", "05_jim", "07_kha"], ["check_1a", "07_kha", "05_jim", "06_hha"]]}}},
	{"id": "s1_l04", "chapter": 1, "gift": "jackfruit_tree", "title": "পিঁপড়ার সতর্কবার্তা", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha"],
		"steps": ["story_book", "ant_path", "ant_food", "ant_store", "ant_letters", "check", "ending", "celebrate"],
		"ride": "runner", "check": 8, "scene": "field", "set": {"ant_letters": {"only": ["02_ba", "04_tha", "05_jim"]},
			"check": {"dot_asks": [["check_2a", "03_ta", "04_tha", "02_ba"], ["check_bare", "01_alif", "05_jim", "07_kha"]]}}},
	{"id": "s1_l05", "chapter": 1, "title": "খালের ধারে নতুন পথ", "kind": "bridge",
		"new": ["08_dal", "09_dhal"], "review": ["05_jim", "07_kha"],
		"steps": ["canal_open", "water_leaves", "dot_make", "duck_cross", "water_trace", "lost_signs", "check", "canal_end", "celebrate"],
		"ride": "boat", "check": 7, "scene": "river", "set": {"water_leaves": {"only": ["08_dal", "09_dhal"]},
			"dot_make": {"where": "canal", "only": ["08_dal", "09_dhal"], "line_done": "make_pair"}, "duck_cross": {"only": ["08_dal", "09_dhal"], "extra": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha"]},
			"check": {"dot_asks": [["check_bare", "08_dal", "09_dhal", "05_jim"], ["check_1a", "09_dhal", "08_dal", "05_jim"]]}, "water_trace": {"only": ["08_dal", "09_dhal"]},
			"lost_signs": {"only": ["08_dal", "09_dhal"], "extra": ["05_jim", "07_kha"]}}},
	{"id": "s1_l06", "chapter": 1, "title": "নৌকায় বাঁশ আনতে যাই", "kind": "delivery",
		"new": ["10_ra", "11_zay"], "review": ["08_dal", "09_dhal"],
		"steps": ["boat_open", "water_leaves", "boat_ghats", "boat_row", "bamboo_load", "odd_one", "clay_trace", "check", "boat_end", "celebrate"],
		"ride": "boat", "check": 7, "scene": "river", "set": {"water_leaves": {"only": ["10_ra", "11_zay"], "meet_only": true, "dusk": 0.15},
			"boat_ghats": {"only": ["10_ra", "11_zay"]}, "boat_row": {"only": ["10_ra", "11_zay"]}, "bamboo_load": {"only": ["08_dal", "09_dhal", "10_ra", "11_zay"]},
			"odd_one": {"pairs": [["10_ra", "08_dal"], ["11_zay", "09_dhal"]], "dusk": 0.45}, "check": {"dot_asks": [["check_1a", "11_zay", "10_ra", "08_dal"]]}, "clay_trace": {"only": ["10_ra", "11_zay"], "dusk": 0.65}}},
	{"id": "s1_l07", "chapter": 1, "title": "জোনাকির আলোর অভিযান", "kind": "festival",
		"new": ["12_sin", "13_shin"], "review": ["08_dal", "09_dhal", "10_ra", "11_zay"],
		"steps": ["night_open", "glow_find", "odd_one", "lantern_find", "light_trace", "lamps", "check", "night_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "river", "set": {"glow_find": {"only": ["12_sin", "13_shin"]}, "odd_one": {"pairs": [["13_shin", "04_tha"], ["12_sin", "13_shin"]], "night": 1.0},
			"check": {"dot_asks": [["check_bare", "12_sin", "13_shin", "11_zay"], ["check_3a", "13_shin", "12_sin", "09_dhal"]]}, "light_trace": {"only": ["12_sin", "13_shin"]}, "lamps": {"fresh": ["12_sin", "13_shin"]}}},
	{"id": "s1_l08", "chapter": 1, "title": "স্বপ্নের বাঁশের সাঁকো", "kind": "bridge",
		"new": ["14_sad", "15_dad"], "review": ["12_sin", "13_shin", "10_ra", "11_zay"],
		"steps": ["bridge_open", "deck_find", "odd_one", "rope_bind", "bridge_build", "wood_trace", "missing_one", "check", "bridge_end", "celebrate"],
		"ride": "car", "check": 7, "scene": "river", "set": {"deck_find": {"only": ["14_sad", "15_dad"]}, "odd_one": {"pairs": [["14_sad", "12_sin"], ["15_dad", "13_shin"]]},
			"check": {"dot_asks": [["check_1a", "15_dad", "14_sad", "13_shin"]]},
			"wood_trace": {"only": ["14_sad", "15_dad"]}}},
	{"id": "s1_l09", "chapter": 1, "gift": "lotus_pond", "title": "ছোট্ট পিঁপড়ার বড় শিক্ষা", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad"],
		"steps": ["story_two", "good_deeds", "families", "garden_walk", "check", "bridge_cross", "fifteen", "celebrate"],
		"ride": "runner", "check": 10, "scene": "field", "set": {"garden_walk": {"line": "walk_garden"}}},
	{"id": "s1_l10", "chapter": 1, "title": "মেলার রহস্যময় নকশা", "kind": "treasure",
		"new": ["16_taa", "17_zaa"], "review": ["14_sad", "15_dad"],
		"steps": ["map_open", "story_hudhud", "know_hudhud", "map_draw", "dot_make", "ink_trace", "check", "map_end", "celebrate"],
		"ride": "bike", "check": 7, "scene": "field", "set": {"map_draw": {"only": ["16_taa", "17_zaa"]}, "dot_make": {"where": "garden", "only": ["16_taa", "17_zaa"], "line_done": "make_pair"},
			"check": {"dot_asks": [["check_1a", "17_zaa", "16_taa", "14_sad"]]},
			"ink_trace": {"only": ["16_taa", "17_zaa"]}}},
	{"id": "s1_l11", "chapter": 1, "title": "আমবাগানের দরজা", "kind": "delivery",
		"new": ["18_ain", "19_ghain"], "review": ["16_taa", "17_zaa", "05_jim", "07_kha"],
		"steps": ["gate_open", "story_news", "mango_tags", "dot_hunt", "run", "basket_sort", "leaf_trace", "check", "kite_found", "celebrate"],
		"ride": "bike", "check": 7, "scene": "field", "set": {"mango_tags": {"only": ["18_ain", "19_ghain"]}, "run": {"bird": true},
			"check": {"dot_asks": [["check_1a", "19_ghain", "18_ain", "05_jim"]]},
			"leaf_trace": {"only": ["18_ain", "19_ghain"]}}},
	{"id": "s1_l12", "chapter": 1, "gift": "swing", "title": "আকাশে রঙিন ঘুড়ি", "kind": "festival",
		"new": ["20_fa", "21_qaf"], "review": ["18_ain", "19_ghain", "16_taa", "17_zaa"],
		"steps": ["story_sun", "kite_letters", "kite_make", "kite_fly", "sky_trace", "check", "sky_view", "celebrate"],
		"ride": "plane", "check": 7, "scene": "field", "set": {"kite_letters": {"only": ["20_fa", "21_qaf"], "meet_only": true}, "kite_fly": {"only": ["20_fa", "21_qaf"], "beside": ["19_ghain"], "dots_last": true},
			"check": {"dot_asks": [["check_2a", "21_qaf", "20_fa", "19_ghain"], ["check_1a", "20_fa", "21_qaf", "18_ain"]]},
			"sky_trace": {"only": ["20_fa", "21_qaf"]}}},
	{"id": "s1_l13", "chapter": 1, "title": "মেলার রেলগাড়ি", "kind": "delivery",
		"new": ["22_kaf", "23_lam"], "review": ["20_fa", "21_qaf", "01_alif", "18_ain"],
		"steps": ["story_letter", "coach_letters", "post_man", "rail_ways", "window_trace", "check", "train_end", "celebrate"],
		"ride": "car", "check": 7, "scene": "field", "set": {"coach_letters": {"only": ["22_kaf", "23_lam"], "meet_only": true}, "post_man": {"only": ["22_kaf", "23_lam"], "beside": ["21_qaf"]},
			"rail_ways": {"only": ["22_kaf", "23_lam"], "beside": ["21_qaf"], "hard": ["18_ain", "19_ghain", "16_taa", "17_zaa", "05_jim", "06_hha", "07_kha", "20_fa"]},
			"check": {"dot_asks": [["check_bare", "22_kaf", "20_fa", "21_qaf"]]}, "window_trace": {"only": ["22_kaf", "23_lam"]}}},
	{"id": "s1_l14", "chapter": 1, "title": "মেলার মিষ্টির দোকান", "kind": "delivery",
		"new": ["24_mim", "25_nun", "26_waw"], "review": ["22_kaf", "23_lam", "20_fa", "21_qaf", "02_ba"],
		"steps": ["story_council", "sweet_letters", "sweet_make", "sweet_shop", "sugar_trace", "check", "sweet_gift", "celebrate"],
		"ride": "runner", "check": 7, "scene": "fair", "set": {"sweet_letters": {"only": ["24_mim", "25_nun", "26_waw"], "meet_only": true}, "sweet_make": {"only": ["24_mim", "25_nun", "26_waw"]},
			"sweet_shop": {"turns": [["visitor_child", ["24_mim"], ["24_mim", "25_nun", "26_waw"], "see"], ["farmer", ["25_nun", "26_waw"], ["24_mim", "25_nun", "26_waw"], "hear"],
				["student_girl", ["25_nun"], ["25_nun", "02_ba", "26_waw"], "see"], ["elder", ["26_waw", "21_qaf"], ["24_mim", "26_waw", "21_qaf"], "hear"]]},
			"check": {"dot_asks": [["check_1a", "25_nun", "24_mim", "26_waw"]]}, "sugar_trace": {"only": ["24_mim", "25_nun", "26_waw"]}}},
	{"id": "s1_l15", "chapter": 1, "gift": "palm_tree", "title": "তিন পথের নিশান", "kind": "festival",
		"new": ["27_ha", "29_hamza", "28_ya"], "review": ["24_mim", "25_nun", "26_waw", "22_kaf", "01_alif", "02_ba"],
		"steps": ["story_gift", "flag_letters", "flag_make", "wood_trace", "cart_ride", "check", "letters29", "celebrate"],
		"ride": "runner", "check": 7, "scene": "field", "set": {"flag_letters": {"only": ["27_ha", "29_hamza", "28_ya"], "meet_only": true}, "flag_make": {"only": ["27_ha", "29_hamza", "28_ya"]},
			"wood_trace": {"only": ["27_ha", "29_hamza", "28_ya"], "line": "flag_paint"},
			"cart_ride": {"turns": [[["27_ha", "29_hamza"], ["27_ha", "29_hamza"]], [["29_hamza", "01_alif"], ["29_hamza", "01_alif", "28_ya"]], [["28_ya"], ["28_ya", "02_ba", "25_nun"]], []],
				"hard": ["05_jim", "06_hha", "07_kha", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf"]},
			"check": {"dot_asks": [["check_2b", "28_ya", "27_ha", "25_nun"], ["check_bare", "29_hamza", "28_ya", "25_nun"]]}}},
	# Four levels by the Qaida's own pages 5, 3 and 6, 7, 7 (docs/stages/STAGE-01-PLUS.md); their ids are later ones, so
	# that what is saved of the two fair levels stays theirs.
	{"id": "s1_l19", "chapter": 1, "gift": "firefly_jar", "title": "হরফের নামের টান", "kind": "treasure",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_throne", "page_tan", "glow_ways", "light_boat", "check", "water_light", "celebrate"],
		"ride": "boat", "check": 6, "scene": "field", "set": {
			"check": {"dot_asks": [["check_tan_none", "29_hamza", "02_ba", "05_jim"], ["check_tan_long", "13_shin", "04_tha", "01_alif"], ["check_tan_little", "20_fa", "21_qaf", "29_hamza"],
				["check_tan_long", "24_mim", "10_ra", "01_alif"], ["check_tan_little", "16_taa", "14_sad", "01_alif"], ["check_tan_none", "01_alif", "28_ya", "23_lam"]]}}},
	{"id": "s1_l18", "chapter": 1, "gift": "bunting", "title": "নুকতার মহা অভিযান", "kind": "treasure",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_glass", "page_dots", "dot_wheel", "page_six", "dot_works", "check", "cards_blown", "celebrate"],
		"ride": "car", "check": 6, "scene": "field", "set": {
			"check": {"dot_asks": [["check_1a", "25_nun", "02_ba", "21_qaf"], ["check_2b", "28_ya", "03_ta", "02_ba"], ["check_3a", "13_shin", "21_qaf", "12_sin"], ["check_1b", "05_jim", "07_kha", "28_ya"], ["check_bare", "22_kaf", "20_fa", "28_ya"]]}}},
	{"id": "s1_l20", "chapter": 1, "gift": "bird_house", "title": "এলোমেলো হরফ", "kind": "treasure",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_wind", "letter_search", "page_find", "wind_maze", "page_read", "check", "library_old", "celebrate"],
		"ride": "plane", "check": 6, "scene": "field", "set": {"page_find": {"which": 0, "many": 6}, "page_read": {"which": 0}}},
	{"id": "s1_l21", "chapter": 1, "gift": "lantern_post", "title": "নিজে পড়ি পুরো পাতা", "kind": "delivery",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_works", "wood_puzzle", "page_fill", "page_read", "library_make", "check", "picture_book", "celebrate"],
		"ride": "bike", "check": 6, "scene": "field", "set": {"page_fill": {"which": 1, "many": 6}, "page_read": {"which": 1}}},
	{"id": "s1_l16", "chapter": 1, "title": "মেলার আগের দিন", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_aqsa", "letter_detective", "page_hard", "be_teacher", "check", "fair_eve", "celebrate"],
		"ride": "runner", "check": 6, "scene": "fair", "set": {"page_hard": {"many": 6},
			"check": {"dot_asks": [["check_2a", "21_qaf", "20_fa", "09_dhal"], ["check_tan_none", "29_hamza", "05_jim", "02_ba"]]}}},
	{"id": "s1_l17", "chapter": 1, "gift": "bamboo_bridge", "title": "ছোট্ট পায়ের পথ", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["story_farewell", "ant_ways", "way_choose", "cart_cross", "light_final", "look_again", "invite", "celebrate"],
		"ride": "runner", "check": 8, "scene": "fair", "set": {"way_choose": {"part": "choose"}, "cart_cross": {"part": "cross"}}},
	# The feast at the end of the stage: nothing new and nothing asked ("feast": three stars for being there; the certificate
	# counts only the stars of the levels before it).
	{"id": "s1_l22", "chapter": 1, "world_end": true, "feast": true, "title": "হরফের মহোৎসব", "kind": "festival",
		"new": [], "review": ["01_alif", "02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "08_dal", "09_dhal", "10_ra", "11_zay", "12_sin", "13_shin", "14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf", "22_kaf", "23_lam", "24_mim", "25_nun", "26_waw", "27_ha", "29_hamza", "28_ya"],
		"steps": ["feast_fair", "feast_letters", "feast_story", "feast_certificate", "next_land", "celebrate"],
		"ride": "runner", "check": 0, "scene": "fair", "set": {}},
]
## Stages 2 and 3 are made (2026-12-30): a child goes from stage 1 to 2 to 3 by itself, each opens when the one before it is done (Journey.world_unlocked). "-- --stage2" and "-- --stage3" are for tests and
## for looking: with them the stage is open without the one before; "--open" opens every level of it.
const STAGE2_READY := true
const STAGE3_READY := true
## Stage 2, the town of books (docs/stages/STAGE-02.md), as far as it is built. A level says its own steps like the ones of
## STAGE1; its items are shapes ("02_ba@initial"), and next to them a few letters one knows.
const STAGE2: Array[Dictionary] = [
	{"id": "s2_l01", "world": "joined", "chapter": 6, "title": "রহস্যময় বই", "kind": "treasure",
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final"], "review": ["02_ba", "05_jim", "08_dal", "12_sin", "24_mim", "23_lam"],
		"steps": ["town_arrival", "book_gift", "shape_hands", "shape_rooms", "shape_leaves", "shape_fix", "shape_pairs", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"cargo": "town_box", "ride": "boat", "check": 6, "scene": "river", "set": {"shape_fix": {"with_alone": true}, "tale_end": {"tale": "l01_end"}, "book_page": {"letters": ["02_ba"]}, "shape_ink": {"only": ["02_ba@initial", "02_ba@medial", "02_ba@final"]}, "shape_check": {"rounds_total": 6}}},
	{"id": "s2_l02", "world": "joined", "chapter": 6, "title": "তিন ভাইয়ের বাক্স", "kind": "treasure",
		"new": ["03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final"], "review": ["02_ba@initial", "02_ba@medial", "02_ba@final"],
		"steps": ["town_quiz", "box_open", "shape_rooms", "shape_count", "shape_boxes", "shape_locks", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "river", "set": {"shape_boxes": {"real": true}, "shape_locks": {"only": ["03_ta", "04_tha"]}, "tale_end": {"tale": "l02_end"}, "box_open": {"letters": ["02_ba", "03_ta", "04_tha"]}, "shape_rooms": {"only": ["03_ta", "04_tha"]},
			"shape_ink": {"only": ["03_ta@initial", "04_tha@medial", "03_ta@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["03_ta", "04_tha"]}}},
	{"id": "s2_l03", "world": "joined", "chapter": 6, "title": "হারানো পাল", "kind": "delivery",
		"new": ["05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final"], "review": ["02_ba", "03_ta", "04_tha"],
		"steps": ["tale_open", "shape_rooms", "shape_sails", "shape_sew", "sage_story", "shape_count", "shape_fish", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"cargo": "town_book_pile", "ride": "boat", "check": 7, "scene": "river", "set": {"tale_open": {"tale": "l03_open"}, "tale_end": {"tale": "l03_end"}, "shape_rooms": {"meet_only": true}, "sage_story": {"part": "who"}, "shape_ink": {"only": ["05_jim@initial", "06_hha@medial", "07_kha@final"]},
			"shape_check": {"rounds_total": 7}, "book_page": {"letters": ["05_jim", "06_hha", "07_kha"]}}},
	# The book market: Qaida page 8 to its end, and both tables of page 9.
	{"id": "s2_l04", "world": "joined", "chapter": 7, "title": "কালির রহস্য", "kind": "treasure",
		"new": ["12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final"], "review": ["05_jim@initial", "05_jim@medial", "05_jim@final", "02_ba@initial", "02_ba@medial", "02_ba@final"],
		"steps": ["tale_open", "shape_rooms", "shape_blot", "shape_count", "six_meet", "shape_slip", "shape_gap", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "market", "set": {"tale_open": {"tale": "l04_open"}, "tale_end": {"tale": "l04_end"}, "shape_count": {"only": ["12_sin", "13_shin"]}, "shape_slip": {"scribe": true, "only": ["12_sin", "03_ta", "13_shin", "05_jim", "07_kha"]}, "shape_blot": {"only": ["12_sin", "13_shin", "05_jim", "02_ba"]}, "shape_rooms": {"only": ["12_sin", "13_shin"]}, "shape_dots": {"only": ["12_sin", "13_shin"]},
			"shape_ink": {"only": ["12_sin@initial", "13_shin@medial", "12_sin@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["12_sin", "13_shin"]}}},
	{"id": "s2_l05", "world": "joined", "chapter": 7, "title": "এলোমেলো দোকান", "kind": "delivery",
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final"], "review": [],
		"steps": ["tale_open", "shape_table", "shape_shelve", "sage_story", "shape_trolley", "shape_buyers", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"cargo": "town_book_pile", "ride": "car", "check": 8, "scene": "market", "set": {"tale_open": {"tale": "l05_open"}, "tale_end": {"tale": "l05_end"}, "sage_story": {"part": "baghdad"}, "shape_table": {"table": "9.1"},
			"shape_check": {"rounds_total": 8}, "book_page": {"letters": ["02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin"]}}},
	{"id": "s2_l06", "world": "joined", "chapter": 7, "title": "হারানো বইয়ের মলাট", "kind": "treasure", "chapter_end": true,
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final"], "review": [],
		"steps": ["tale_open", "shape_covers", "shape_table", "word_meet", "shape_press", "shape_mosaic", "run", "shape_check", "tale_end", "celebrate"],
		"cargo": "town_bluebook", "ride": "bike", "check": 9, "scene": "market", "set": {"shape_covers": {"area": "bindery"}, "shape_press": {"area": "bindery"}, "shape_mosaic": {"area": "bindery"}, "tale_open": {"tale": "l06_open"}, "tale_end": {"tale": "l06_end"}, "word_meet": {"words": ["kitab", "qalam"]}, "shape_table": {"table": "9.2"},
			"shape_check": {"rounds_total": 9}}},
	# The street of the makers: Qaida page 10.
	{"id": "s2_l07", "world": "joined", "chapter": 8, "title": "কাঠের নকশা", "kind": "bridge",
		"new": ["14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final"], "review": ["12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final"],
		"steps": ["tale_open", "shape_rooms", "shape_carve", "shape_maze", "sage_story", "shape_odd", "shape_find", "shape_door", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "tea", "set": {"tale_open": {"tale": "l07_open"}, "tale_end": {"tale": "l07_end"}, "sage_story": {"part": "count"}, "shape_rooms": {"only": ["14_sad", "15_dad"], "meet_only": true}, "shape_odd": {"only": ["14_sad", "15_dad"]}, "shape_find": {"only": ["14_sad", "12_sin", "13_shin"]}, "shape_door": {"only": ["14_sad", "15_dad"]},
			"shape_carve": {"only": ["14_sad@initial", "15_dad@medial", "14_sad@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["14_sad", "15_dad"]}}},
	{"id": "s2_l08", "world": "joined", "chapter": 8, "title": "মাটির কারিগর", "kind": "delivery",
		"new": ["16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final"], "review": ["14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final"],
		"steps": ["tale_open", "shape_rooms", "shape_mend", "shape_count", "word_meet", "shape_potter", "shape_paint", "shape_gap", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"cargo": "my_pot", "ride": "bike", "check": 7, "scene": "tea", "set": {"tale_open": {"tale": "l08_open"}, "tale_end": {"tale": "l08_end"}, "word_meet": {"words": ["daftar", "kitab"], "questions": ["letter", "gift"]}, "shape_rooms": {"only": ["16_taa", "17_zaa"], "meet_only": true}, "shape_mend": {"area": "pottery", "only": ["16_taa", "17_zaa"]}, "shape_potter": {"area": "pottery", "only": ["16_taa"]}, "shape_paint": {"area": "pottery", "only": ["16_taa", "17_zaa"]}, "shape_count": {"only": ["16_taa", "17_zaa"]},
			"shape_ink": {"only": ["16_taa@initial", "17_zaa@medial", "16_taa@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["16_taa", "17_zaa"]}}},
	{"id": "s2_l09", "world": "joined", "chapter": 8, "title": "গোপন সিলমোহর", "kind": "treasure", "chapter_end": true,
		"new": ["18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final"], "review": ["05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final"],
		"steps": ["tale_open", "shape_rooms", "shape_lens", "shape_seal", "sage_story", "shape_stamp", "shape_count", "shape_letter", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "tea", "set": {"tale_open": {"tale": "l09_open"}, "tale_end": {"tale": "l09_end"}, "sage_story": {"part": "jabr"}, "shape_rooms": {"only": ["18_ain", "19_ghain"], "meet_only": true}, "shape_lens": {"area": "sealery", "only": ["18_ain", "19_ghain"]}, "shape_seal": {"area": "sealery", "only": ["18_ain", "19_ghain"]}, "shape_stamp": {"only": ["18_ain", "19_ghain"]}, "shape_count": {"only": ["07_kha", "15_dad", "18_ain", "17_zaa", "19_ghain", "06_hha"]}, "shape_letter": {"area": "sealery", "only": ["18_ain", "19_ghain"]},
			"shape_ink": {"only": ["18_ain@initial", "19_ghain@medial", "18_ain@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["18_ain", "19_ghain"]}}},
	# The garden of machines: the end of Qaida page 10, and both tables of page 11.
	{"id": "s2_l10", "world": "joined", "chapter": 9, "title": "পানির চাকা", "kind": "bridge",
		"new": ["20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final"], "review": ["18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final"],
		"steps": ["tale_open", "shape_rooms", "shape_canal", "shape_count", "shape_paddles", "word_meet", "shape_gates", "shape_gap", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"cargo": "town_pot", "ride": "boat", "check": 8, "scene": "river", "set": {"tale_open": {"tale": "l10_open"}, "tale_end": {"tale": "l10_end"}, "word_meet": {"words": ["haqiba", "kitab"], "questions": ["ant", "letter"]}, "shape_rooms": {"only": ["20_fa", "21_qaf"], "meet_only": true}, "shape_canal": {"only": ["20_fa", "21_qaf"]}, "shape_paddles": {"only": ["20_fa", "21_qaf"]}, "shape_gates": {"only": ["20_fa", "21_qaf"]}, "shape_count": {"only": ["20_fa", "21_qaf"]},
			"shape_ink": {"only": ["20_fa@initial", "21_qaf@medial", "20_fa@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["20_fa", "21_qaf"]}}},
	{"id": "s2_l11", "world": "joined", "chapter": 9, "title": "ফোয়ারার রহস্য", "kind": "treasure",
		"new": ["14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final"], "review": [],
		"steps": ["tale_open", "shape_table", "shape_deep", "sage_story", "shape_bubbles", "shape_fountain", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "car", "check": 8, "scene": "river", "set": {"tale_open": {"tale": "l11_open"}, "tale_end": {"tale": "l11_end"}, "sage_story": {"part": "land"}, "shape_table": {"table": "11.1"},
			"shape_check": {"rounds_total": 8}, "book_page": {"letters": ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf"]}}},
	{"id": "s2_l12", "world": "joined", "chapter": 9, "title": "আবিষ্কারকের যন্ত্র", "kind": "delivery", "chapter_end": true,
		"new": ["14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final"], "review": [],
		"steps": ["tale_open", "shape_table", "shape_gears", "word_meet", "shape_tubes", "shape_lamp", "shape_tinker", "run", "shape_check", "book_page", "tale_end", "town_half", "celebrate"],
		"ride": "runner", "check": 8, "scene": "river", "set": {"tale_open": {"tale": "l12_open"}, "tale_end": {"tale": "l12_end"}, "word_meet": {"words": ["kursi", "kitab"], "questions": ["hudhud", "gift"]}, "shape_table": {"area": "workshop", "table": "11.2"}, "shape_gears": {"area": "workshop"}, "shape_tubes": {"area": "workshop"}, "shape_lamp": {"area": "workshop"}, "shape_tinker": {"area": "workshop"},
			"shape_check": {"rounds_total": 8, "by_pair": true}, "book_page": {"letters": ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf"]}}},
	# The tower of the stars: Qaida page 12.
	{"id": "s2_l13", "world": "joined", "chapter": 10, "title": "আকাশের মানচিত্র", "kind": "plane",
		"new": ["22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final"], "review": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final"],
		"steps": ["tale_open", "shape_rooms", "shape_scope", "sage_story", "shape_stars", "shape_skymap", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "field", "set": {"tale_open": {"tale": "l13_open"}, "tale_end": {"tale": "l13_end"}, "sage_story": {"part": "sky"}, "shape_rooms": {"only": ["22_kaf", "23_lam"], "meet_only": true}, "shape_scope": {"only": ["22_kaf", "23_lam"]}, "shape_stars": {"only": ["22_kaf", "23_lam"], "ask_room": true}, "shape_skymap": {"only": ["22_kaf", "23_lam"], "beside": {"22_kaf": ["21_qaf"], "23_lam": ["01_alif"]}}, "shape_ink": {"only": ["22_kaf@initial", "23_lam@medial", "23_lam@final"]},
			"shape_check": {"rounds_total": 7}, "book_page": {"letters": ["22_kaf", "23_lam"]}}},
	{"id": "s2_l14", "world": "joined", "chapter": 10, "title": "তারার সংকেত", "kind": "fireflies",
		"new": ["24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final"], "review": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final"],
		"steps": ["tale_open", "shape_rooms", "shape_orbs", "shape_count", "word_meet", "shape_glide", "shape_sky", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "bike", "check": 7, "scene": "field", "set": {"tale_open": {"tale": "l14_open"}, "tale_end": {"tale": "l14_end"}, "word_meet": {"words": ["tawila", "kitab"], "questions": ["ant", "gift"]}, "shape_rooms": {"only": ["24_mim", "25_nun"], "meet_only": true}, "shape_orbs": {"only": ["24_mim", "25_nun"]}, "shape_glide": {"only": ["24_mim", "25_nun"]}, "shape_sky": {"only": ["24_mim", "25_nun"]}, "shape_count": {"only": ["25_nun", "02_ba", "03_ta", "04_tha"]},
			"shape_ink": {"only": ["24_mim@initial", "25_nun@medial", "25_nun@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["24_mim", "25_nun"]}}},
	{"id": "s2_l15", "world": "joined", "chapter": 10, "title": "চাঁদের রহস্য", "kind": "treasure",
		"new": ["27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final"], "review": ["25_nun@initial", "25_nun@medial", "25_nun@final", "03_ta@initial", "03_ta@medial", "03_ta@final"],
		"steps": ["tale_open", "shape_rooms", "shape_rover", "face_meet", "shape_dust", "sage_story", "shape_beam", "shape_ink", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "field", "set": {"tale_open": {"tale": "l15_open"}, "tale_end": {"tale": "l15_end"}, "sage_story": {"part": "map"}, "face_meet": {"what": "ya"}, "shape_rooms": {"only": ["27_ha", "28_ya"], "meet_only": true}, "shape_rover": {"only": ["27_ha", "28_ya"]}, "shape_dust": {"only": ["27_ha", "28_ya"]}, "shape_beam": {"only": ["27_ha", "28_ya"]},
			"shape_ink": {"only": ["27_ha@initial", "28_ya@medial", "28_ya@final"]}, "shape_check": {"rounds_total": 7}, "book_page": {"letters": ["27_ha", "28_ya"]}}},
	{"id": "s2_l16", "world": "joined", "chapter": 10, "title": "রহস্যময় আকাশ", "kind": "festival", "chapter_end": true,
		"new": ["29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": ["28_ya@initial", "28_ya@medial", "28_ya@final", "27_ha@initial", "27_ha@medial", "27_ha@final"],
		"steps": ["tale_open", "face_meet", "shape_rooms", "shape_seat", "shape_rings", "shape_dome", "run", "shape_check", "book_page", "tale_mid", "tale_end", "celebrate"],
		"ride": "car", "check": 8, "scene": "field", "set": {"tale_open": {"tale": "l16_open"}, "tale_mid": {"tale": "l16_mid"}, "tale_end": {"tale": "l16_end"}, "face_meet": {"what": "hamza", "area": "dome"}, "shape_rooms": {"only": ["29_hamza"], "area": "dome"}, "shape_seat": {"only": ["29_hamza"], "area": "dome"}, "shape_rings": {"only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"], "area": "dome"}, "shape_dome": {"only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"], "area": "dome"},
			"shape_check": {"rounds_total": 8, "only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"]}, "book_page": {"letters": ["29_hamza"]}}},
	# The great library: both tables of Qaida page 13, the six friends, and the first five rows of page 14.
	{"id": "s2_l17", "world": "joined", "chapter": 11, "title": "বন্ধ আলমারি", "kind": "treasure",
		"new": ["22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_table", "shape_keys", "sage_story", "shape_lift", "shape_dials", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "forest", "set": {"tale_open": {"tale": "l17_open"}, "tale_end": {"tale": "l17_end"}, "sage_story": {"part": "place"}, "shape_table": {"table": "13.1"}, "shape_keys": {"only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}, "shape_lift": {"only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}, "shape_dials": {"only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]},
			"shape_check": {"rounds_total": 8}, "book_page": {"letters": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya", "29_hamza"]}}},
	{"id": "s2_l18", "world": "joined", "chapter": 11, "title": "গোপন পাঠকক্ষ", "kind": "delivery",
		"new": ["22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_search", "shape_table", "word_meet", "shape_pull", "shape_blue", "run", "shape_check", "tale_end", "celebrate"],
		"ride": "bike", "check": 8, "scene": "forest", "set": {"tale_open": {"tale": "l18_open"}, "tale_end": {"tale": "l18_end"}, "word_meet": {"words": ["bab", "kitab"], "questions": ["ant", "letter"]}, "shape_table": {"area": "hidden", "table": "13.2"}, "shape_search": {"area": "hidden", "only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}, "shape_pull": {"area": "hidden", "only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}, "shape_blue": {"area": "hidden", "only": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}, "shape_check": {"rounds_total": 8}}},
	{"id": "s2_l19", "world": "joined", "chapter": 11, "title": "হারানো ছয় বন্ধু", "kind": "festival",
		"new": ["01_alif@final", "08_dal@final", "09_dhal@final", "10_ra@final", "11_zay@final", "26_waw@final"], "review": ["02_ba", "24_mim", "23_lam"],
		"steps": ["tale_open", "six_meet", "shape_hide", "shape_dots", "sage_story", "shape_shake", "shape_train", "run", "shape_check", "book_page", "tale_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "forest", "set": {"tale_open": {"tale": "l19_open"}, "tale_end": {"tale": "l19_end"}, "sage_story": {"part": "name"}, "shape_hide": {"beside": {"01_alif": ["23_lam", "02_ba"], "08_dal": ["09_dhal", "05_jim"], "09_dhal": ["08_dal", "03_ta"], "10_ra": ["11_zay", "24_mim"], "11_zay": ["10_ra", "12_sin"], "26_waw": ["10_ra", "24_mim"]}}, "shape_dots": {"only": ["08_dal", "09_dhal", "10_ra", "11_zay"]}, "shape_train": {"beside": {"01_alif": ["23_lam", "02_ba"], "08_dal": ["09_dhal", "05_jim"], "09_dhal": ["08_dal", "03_ta"], "10_ra": ["11_zay", "24_mim"], "11_zay": ["10_ra", "12_sin"], "26_waw": ["10_ra", "24_mim"]}},
			"shape_check": {"rounds_total": 8}, "book_page": {"letters": ["01_alif", "08_dal", "09_dhal", "10_ra", "11_zay", "26_waw"]}}},
	{"id": "s2_l20", "world": "joined", "chapter": 11, "title": "অসম্পূর্ণ বই", "kind": "treasure", "chapter_end": true,
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final", "14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final", "22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_table", "shape_clock", "shape_table_2", "shape_span", "shape_table_3", "shape_slip", "shape_mybook", "run", "shape_check", "tale_end", "celebrate"],
		"ride": "car", "check": 10, "scene": "forest", "set": {"tale_open": {"tale": "l20_open"}, "tale_end": {"tale": "l20_end"}, "shape_table": {"table": "14", "from_row": 0, "many_rows": 2}, "shape_table_2": {"table": "14", "from_row": 2, "many_rows": 2}, "shape_table_3": {"table": "14", "from_row": 4, "many_rows": 1}, "shape_slip": {"scribe": true, "only": ["18_ain", "27_ha", "05_jim", "20_fa"]}, "shape_check": {"rounds_total": 10}}},
	# The feast of knowledge: the other five rows of page 14, and all shapes once more.
	{"id": "s2_l21", "world": "joined", "chapter": 12, "title": "হরফের মহাধাঁধা", "kind": "festival",
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final", "14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final", "22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_table", "town_keys", "shape_table_2", "shape_chest", "shape_table_3", "run", "shape_check", "tale_end", "celebrate"],
		"ride": "boat", "check": 10, "scene": "fair", "set": {"tale_open": {"tale": "l21_open"}, "tale_end": {"tale": "l21_end"}, "shape_table": {"table": "14", "from_row": 5, "many_rows": 2}, "shape_table_2": {"table": "14", "from_row": 7, "many_rows": 2}, "shape_table_3": {"table": "14", "from_row": 9, "many_rows": 1}, "shape_check": {"rounds_total": 10}}},
	{"id": "s2_l22", "world": "joined", "chapter": 12, "title": "ছোট্ট গবেষক", "kind": "treasure",
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final", "14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final", "22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_slip", "shape_sum", "shape_family", "sage_story", "shape_thinker", "shape_gap", "shape_secret", "run", "shape_check", "tale_end", "celebrate"],
		"ride": "runner", "check": 10, "scene": "fair", "set": {"tale_open": {"tale": "l22_open"}, "tale_end": {"tale": "l22_end"}, "sage_story": {"part": "use"}, "shape_slip": {"scribe": true, "only": ["27_ha", "22_kaf", "19_ghain", "02_ba"]}, "shape_sum": {"only": ["18_ain", "27_ha", "05_jim"]}, "shape_gap": {"only": ["24_mim", "21_qaf", "15_dad"]}, "shape_check": {"rounds_total": 10}}},
	{"id": "s2_l23", "world": "joined", "chapter": 12, "title": "আজ আমি শিক্ষক", "kind": "delivery",
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final", "14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final", "22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "shape_class", "shape_judge", "shape_desks", "word_meet", "shape_asker", "shape_together", "run", "shape_check", "tale_end", "celebrate"],
		"ride": "bike", "check": 10, "scene": "fair", "set": {"tale_open": {"tale": "l23_open"}, "tale_end": {"tale": "l23_end"}, "word_meet": {"words": ["kitab", "qalam", "daftar", "haqiba", "kursi", "tawila", "bab", "sabbura"]}, "shape_boxes": {"only": ["02_ba", "03_ta", "25_nun", "28_ya"]}, "shape_find": {"only": ["27_ha", "18_ain", "22_kaf"]},
			"shape_stars": {"only": ["18_ain", "24_mim"]}, "shape_check": {"rounds_total": 10}}},
	{"id": "s2_l24", "world": "joined", "chapter": 12, "title": "জ্ঞানের মহোৎসব", "kind": "festival", "chapter_end": true, "world_end": true,
		"new": ["02_ba@initial", "02_ba@medial", "02_ba@final", "03_ta@initial", "03_ta@medial", "03_ta@final", "04_tha@initial", "04_tha@medial", "04_tha@final", "05_jim@initial", "05_jim@medial", "05_jim@final", "06_hha@initial", "06_hha@medial", "06_hha@final", "07_kha@initial", "07_kha@medial", "07_kha@final", "12_sin@initial", "12_sin@medial", "12_sin@final", "13_shin@initial", "13_shin@medial", "13_shin@final", "14_sad@initial", "14_sad@medial", "14_sad@final", "15_dad@initial", "15_dad@medial", "15_dad@final", "16_taa@initial", "16_taa@medial", "16_taa@final", "17_zaa@initial", "17_zaa@medial", "17_zaa@final", "18_ain@initial", "18_ain@medial", "18_ain@final", "19_ghain@initial", "19_ghain@medial", "19_ghain@final", "20_fa@initial", "20_fa@medial", "20_fa@final", "21_qaf@initial", "21_qaf@medial", "21_qaf@final", "22_kaf@initial", "22_kaf@medial", "22_kaf@final", "23_lam@initial", "23_lam@medial", "23_lam@final", "24_mim@initial", "24_mim@medial", "24_mim@final", "25_nun@initial", "25_nun@medial", "25_nun@final", "27_ha@initial", "27_ha@medial", "27_ha@final", "28_ya@initial", "28_ya@medial", "28_ya@final", "29_hamza@initial", "29_hamza@medial", "29_hamza@final"], "review": [],
		"steps": ["tale_open", "last_river", "last_wheel", "last_six", "last_door", "town_end", "town_album", "town_certificate", "shape_prize", "town_farewell", "celebrate"],
		"ride": "car", "check": 20, "scene": "fair", "set": {"tale_open": {"tale": "l24_open"}}},
]
## Stage 3, the lost islands (docs/stages/STAGE-03.md), as far as it is built. Its items are joined letters (Murakkab, "mk_15_1_1"); seen only with "-- --stage3".
const WORLD_MURAKKAB := "murakkab"
const MURAKKAB_INFO := {"id": "murakkab", "num": 3, "name": "হারানো দ্বীপপুঞ্জ", "topic": "মুরাক্কাব: যুক্ত হরফ", "type": "murakkab", "status": STATUS_PLAYABLE, "color": Color("2FBFB4")}
const MURAKKAB_CHAPTERS: Array[Dictionary] = [{"num": 40, "name": "প্রবাল দ্বীপ", "stage": 2, "scene": "river"}, {"num": 41, "name": "ফিসফিসে বাঁশবন", "stage": 4, "scene": "forest"}, {"num": 42, "name": "হাজার ঝরনার উপত্যকা", "stage": 4, "scene": "forest"}, {"num": 43, "name": "যন্ত্রনগরী", "stage": 5, "scene": "market"}, {"num": 44, "name": "পালের দ্বীপ", "stage": 2, "scene": "river"}, {"num": 45, "name": "জোনাকির দ্বীপ", "stage": 2, "scene": "river"}, {"num": 46, "name": "মেঘের দ্বীপ", "stage": 4, "scene": "forest"}, {"num": 47, "name": "আবিষ্কারের দ্বীপ", "stage": 5, "scene": "market"}]
## All 162 murakkab of the pages 15 to 18: the last island asks from all of them.
const ALL_MURAKKAB := ["mk_15_1_1", "mk_15_1_2", "mk_15_1_3", "mk_15_1_4", "mk_15_1_5", "mk_15_1_6", "mk_15_2_1", "mk_15_2_2", "mk_15_2_3", "mk_15_2_4", "mk_15_2_5", "mk_15_2_6", "mk_15_3_1", "mk_15_3_2", "mk_15_3_3", "mk_15_3_4", "mk_15_3_5", "mk_15_3_6", "mk_15_4_1", "mk_15_4_2", "mk_15_4_3", "mk_15_4_4", "mk_15_4_5", "mk_15_4_6", "mk_15_5_1", "mk_15_5_2", "mk_15_5_3", "mk_15_5_4", "mk_15_5_5", "mk_15_5_6", "mk_15_6_1", "mk_15_6_2", "mk_15_6_3", "mk_15_6_4", "mk_15_6_5", "mk_15_6_6", "mk_15_7_1", "mk_15_7_2", "mk_15_7_3", "mk_15_7_4", "mk_15_7_5", "mk_15_7_6", "mk_15_8_1", "mk_15_8_2", "mk_15_8_3", "mk_15_8_4", "mk_15_8_5", "mk_15_8_6", "mk_15_9_1", "mk_15_9_2", "mk_15_9_3", "mk_15_9_4", "mk_15_9_5", "mk_15_9_6", "mk_15_10_1", "mk_15_10_2", "mk_15_10_3", "mk_15_10_4", "mk_15_10_5", "mk_15_10_6", "mk_16_1_1", "mk_16_1_2", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_2_1", "mk_16_2_2", "mk_16_2_3", "mk_16_2_4", "mk_16_2_5", "mk_16_3_1", "mk_16_3_2", "mk_16_3_3", "mk_16_3_4", "mk_16_3_5", "mk_16_4_1", "mk_16_4_2", "mk_16_4_3", "mk_16_4_4", "mk_16_4_5", "mk_16_5_1", "mk_16_5_2", "mk_16_5_3", "mk_16_5_4", "mk_16_5_5", "mk_16_6_1", "mk_16_6_2", "mk_16_6_3", "mk_16_6_4", "mk_16_6_5", "mk_16_7_1", "mk_16_7_2", "mk_16_7_3", "mk_16_7_4", "mk_16_7_5", "mk_16_8_1", "mk_16_8_2", "mk_16_8_3", "mk_16_8_4", "mk_16_8_5", "mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_1_4", "mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4", "mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4", "mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4", "mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4", "mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4", "mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4", "mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4", "mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4", "mk_18_5_1", "mk_18_5_2", "mk_18_5_3", "mk_18_5_4", "mk_18_6_1", "mk_18_6_2", "mk_18_6_3", "mk_18_6_4", "mk_18_7_1", "mk_18_7_2", "mk_18_7_3", "mk_18_7_4", "mk_18_8_1", "mk_18_8_2"]
const STAGE3: Array[Dictionary] = [
	{"id": "s3_l01", "world": "murakkab", "chapter": 40, "title": "রহস্যময় দ্বীপে প্রথম পদার্পণ", "kind": "delivery",
		"new": ["mk_15_1_1", "mk_15_1_2", "mk_15_1_3", "mk_15_1_4", "mk_15_1_5", "mk_15_1_6"], "review": ["02_ba@initial", "05_jim@initial", "12_sin@initial", "01_alif@final"],
		"steps": ["isle_arrival", "run", "isle_open", "mk_meet", "mk_make", "mk_planks", "mk_check", "isle_end", "celebrate"],
		"ride": "boat", "check": 5, "scene": "river", "set": {"run": {"focus": ["02_ba@initial", "05_jim@initial", "12_sin@initial"], "needed": 3}, "isle_open": {"tale": "c01_jetty"},
			"mk_meet": {"items": ["mk_15_1_1"], "line": "mk_two_ba"}, "mk_make": {"items": ["mk_15_1_2", "mk_15_1_3", "mk_15_1_4", "mk_15_1_5", "mk_15_1_6"]},
			"mk_check": {"kinds": ["whole", "parts", "first", "parts", "missing"], "sure": ["mk_15_1_6"]}, "isle_end": {"tale": "c01_end"}}},
	{"id": "s3_l02", "world": "murakkab", "chapter": 40, "title": "বৃদ্ধ কারিগর ও নীল বই", "kind": "treasure",
		"new": ["mk_15_2_1", "mk_15_2_2", "mk_15_2_3", "mk_15_2_4", "mk_15_2_5", "mk_15_2_6"], "review": ["mk_15_1_1", "mk_15_1_2", "mk_15_1_3", "mk_15_1_4", "mk_15_1_5", "mk_15_1_6"],
		"steps": ["isle_open", "run", "shed_play", "isle_mid", "mk_meet", "mk_open", "mk_lens", "mk_gears", "isle_blueprint", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c02_walk"}, "run": {"focus": ["mk_15_1_1", "mk_15_1_3", "mk_15_1_6"], "needed": 3}, "isle_mid": {"tale": "c02_jazari"},
			"mk_meet": {"items": ["mk_15_2_1"], "line": "mk_two_lam_ba", "after": "mk_ba_last", "count": true}, "mk_open": {"items": ["mk_15_2_2", "mk_15_2_3", "mk_15_2_4", "mk_15_2_5", "mk_15_2_6"], "side": "turn"},
			"mk_check": {"at": "shed", "kinds": ["whole", "first", "missing", "parts", "whole", "order"]}, "isle_end": {"tale": "c02_end"}}},
	{"id": "s3_l03", "world": "murakkab", "chapter": 40, "title": "হারানো কাঠের সন্ধানে", "kind": "treasure",
		"new": ["mk_15_3_1", "mk_15_3_2", "mk_15_3_3", "mk_15_3_4", "mk_15_3_5", "mk_15_3_6"], "review": ["mk_15_1_1", "mk_15_1_2", "mk_15_1_4", "mk_15_1_6", "mk_15_2_1", "mk_15_2_2", "mk_15_2_3", "mk_15_2_4", "mk_15_2_5", "mk_15_2_6"],
		"steps": ["isle_open", "run", "mk_meet", "mk_deep", "mk_open", "mk_crane", "mk_store", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c03_open"}, "run": {"focus": ["mk_15_1_2", "mk_15_2_1", "mk_15_2_4"], "needed": 3},
			"mk_meet": {"items": ["mk_15_3_1"], "at": "cove", "after": "mk_jim_last"}, "mk_deep": {"items": ["mk_15_3_1", "mk_15_3_2", "mk_15_3_3"]}, "mk_open": {"items": ["mk_15_3_4", "mk_15_3_5", "mk_15_3_6"], "side": "turn", "at": "cove"},
			"mk_crane": {"items": ["mk_15_3_4", "mk_15_3_5", "mk_15_3_6"]}, "mk_store": {"kinds": ["parts", "whole", "last", "order", "first"]},
			"mk_check": {"kinds": ["whole", "first", "parts", "missing", "last", "whole"], "at": "cove"}, "isle_end": {"tale": "c03_end"}}},
	{"id": "s3_l04", "world": "murakkab", "chapter": 40, "title": "প্রথম সেতু নির্মাণ", "kind": "bridge", "chapter_end": true,
		"new": ["mk_15_4_1", "mk_15_4_2", "mk_15_4_3", "mk_15_4_4", "mk_15_4_5", "mk_15_4_6"], "review": ["mk_15_1_3", "mk_15_1_5", "mk_15_1_6", "mk_15_2_1", "mk_15_2_2", "mk_15_2_5", "mk_15_2_6", "mk_15_3_1", "mk_15_3_2", "mk_15_3_3", "mk_15_3_4", "mk_15_3_5", "mk_15_3_6"],
		"steps": ["run", "isle_open", "mk_meet", "mk_open", "mk_bridge", "mk_check", "isle_mid", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "river", "set": {"run": {"focus": ["mk_15_1_5", "mk_15_2_5", "mk_15_3_3"], "needed": 3}, "isle_open": {"tale": "c04_plan"},
			"mk_meet": {"items": ["mk_15_4_1"], "at": "bridge", "after": "mk_dal_last"}, "mk_open": {"items": ["mk_15_4_2", "mk_15_4_3", "mk_15_4_4", "mk_15_4_5", "mk_15_4_6"], "at": "bridge", "side": "turn"},
			"mk_check": {"kinds": ["whole", "missing", "read", "parts", "order", "first", "whole", "read"], "sure": ["mk_15_4_6"], "at": "bridge"}, "isle_mid": {"tale": "c04_cross"}, "isle_part": {"island": 1}, "isle_end": {"tale": "c04_bamboo"}}},
	{"id": "s3_l05", "world": "murakkab", "chapter": 41, "title": "বাঁশবনের গোপন পথ", "kind": "treasure",
		"new": ["mk_15_5_1", "mk_15_5_2", "mk_15_5_3", "mk_15_5_4", "mk_15_5_5", "mk_15_5_6"], "review": ["mk_15_1_6", "mk_15_2_2", "mk_15_2_4", "mk_15_3_1", "mk_15_3_3", "mk_15_3_6", "mk_15_4_1", "mk_15_4_2", "mk_15_4_3", "mk_15_4_4", "mk_15_4_5", "mk_15_4_6"],
		"steps": ["isle_open", "run", "mk_meet", "mk_leaves", "mk_open", "mk_discs", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c05_enter"}, "run": {"focus": ["mk_15_4_1", "mk_15_3_1", "mk_15_4_5"], "needed": 3},
			"mk_meet": {"items": ["mk_15_5_1"], "after": "mk_ra_last"}, "mk_leaves": {"items": ["mk_15_5_1", "mk_15_5_2", "mk_15_5_3"]}, "mk_open": {"items": ["mk_15_5_4", "mk_15_5_5", "mk_15_5_6"], "side": "turn"},
			"mk_discs": {"items": ["mk_15_5_4", "mk_15_5_5", "mk_15_5_6"]}, "mk_check": {"kinds": ["whole", "parts", "first", "missing", "last", "whole"]}, "isle_end": {"tale": "c05_found"}}},
	{"id": "s3_l06", "world": "murakkab", "chapter": 41, "title": "গাছের ওপর ছোট্ট গ্রাম", "kind": "delivery",
		"new": ["mk_15_6_1", "mk_15_6_2", "mk_15_6_3", "mk_15_6_4", "mk_15_6_5", "mk_15_6_6"], "review": ["mk_15_1_3", "mk_15_2_3", "mk_15_3_2", "mk_15_4_3", "mk_15_4_6", "mk_15_5_1", "mk_15_5_2", "mk_15_5_3", "mk_15_5_4", "mk_15_5_5", "mk_15_5_6"],
		"steps": ["mk_climb", "isle_open", "mk_meet", "mk_baskets", "mk_open", "mk_lift", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"mk_climb": {"items": ["mk_15_5_1", "mk_15_5_4", "mk_15_5_6"]}, "isle_open": {"tale": "c06_meet"},
			"mk_meet": {"items": ["mk_15_6_1"], "at": "deck", "after": "mk_sin_last"}, "mk_baskets": {"items": ["mk_15_6_1", "mk_15_6_2", "mk_15_6_3"]}, "mk_open": {"items": ["mk_15_6_4", "mk_15_6_5", "mk_15_6_6"], "at": "deck", "side": "turn"},
			"mk_lift": {"items": ["mk_15_6_4", "mk_15_6_5", "mk_15_6_6"]}, "mk_check": {"kinds": ["first", "parts", "whole", "last", "missing", "whole", "read"], "at": "deck"}, "isle_end": {"tale": "c06_view"}}},
	{"id": "s3_l07", "world": "murakkab", "chapter": 41, "title": "হারানো দড়ির চাকা", "kind": "treasure",
		"new": ["mk_15_7_1", "mk_15_7_2", "mk_15_7_3", "mk_15_7_4", "mk_15_7_5", "mk_15_7_6", "mk_15_8_1", "mk_15_8_2", "mk_15_8_3", "mk_15_8_4", "mk_15_8_5", "mk_15_8_6"], "review": ["mk_15_1_3", "mk_15_1_4", "mk_15_2_2", "mk_15_2_5", "mk_15_3_2", "mk_15_4_1", "mk_15_4_6", "mk_15_5_1", "mk_15_5_2", "mk_15_5_3", "mk_15_5_4", "mk_15_5_5", "mk_15_5_6", "mk_15_6_1", "mk_15_6_2", "mk_15_6_3", "mk_15_6_4", "mk_15_6_5", "mk_15_6_6"],
		"steps": ["isle_open", "mk_lens", "mk_open", "mk_rafts", "isle_mid", "mk_open_b", "mk_cable", "mk_ride", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c07_station"}, "mk_lens": {"items": ["mk_15_7_1", "mk_15_7_2", "mk_15_7_3"], "at": "stream"}, "mk_open": {"items": ["mk_15_7_4", "mk_15_7_5", "mk_15_7_6"], "at": "stream", "side": "turn"},
			"mk_rafts": {"items": ["mk_15_7_4", "mk_15_7_1", "mk_15_7_5", "mk_15_7_6"]}, "isle_mid": {"tale": "c07_found"}, "mk_open_b": {"items": ["mk_15_8_1", "mk_15_8_2", "mk_15_8_3"], "at": "station", "side": "turn"}, "mk_cable": {"items": ["mk_15_8_4", "mk_15_8_5", "mk_15_8_6"]},
			"mk_ride": {"items": ["mk_15_8_1", "mk_15_7_2", "mk_15_8_5", "mk_15_7_6"]}, "mk_check": {"kinds": ["whole", "parts", "last", "missing", "whole", "read"], "at": "cliff"}, "isle_end": {"tale": "c07_far"}}},
	{"id": "s3_l08", "world": "murakkab", "chapter": 41, "title": "ঝুলন্ত সেতু উদ্ধার", "kind": "bridge",
		"new": ["mk_15_9_1", "mk_15_9_2", "mk_15_9_3", "mk_15_9_4", "mk_15_9_5", "mk_15_9_6", "mk_15_10_1", "mk_15_10_2", "mk_15_10_3", "mk_15_10_4", "mk_15_10_5", "mk_15_10_6"], "review": ["mk_15_1_6", "mk_15_2_3", "mk_15_2_5", "mk_15_3_3", "mk_15_3_4", "mk_15_4_2", "mk_15_4_4", "mk_15_5_1", "mk_15_5_3", "mk_15_5_5", "mk_15_6_1", "mk_15_6_2", "mk_15_6_6", "mk_15_7_1", "mk_15_7_2", "mk_15_7_3", "mk_15_7_4", "mk_15_7_5", "mk_15_7_6", "mk_15_8_1", "mk_15_8_2", "mk_15_8_3", "mk_15_8_4", "mk_15_8_5", "mk_15_8_6"],
		"steps": ["isle_open", "mk_open", "mk_ropes", "mk_plan", "mk_open_b", "mk_winch", "mk_check", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "forest", "set": {"isle_open": {"tale": "c08_low"}, "mk_open": {"items": ["mk_15_9_1", "mk_15_9_2", "mk_15_9_3"], "at": "cliff", "side": "turn"}, "mk_ropes": {"items": ["mk_15_9_4", "mk_15_9_5", "mk_15_9_6", "mk_15_9_1", "mk_15_9_2"]},
			"mk_plan": {"kinds": ["missing", "last", "parts", "first", "whole"], "sure": ["mk_15_9_3", "mk_15_9_4", "mk_15_9_5", "mk_15_9_6", "mk_15_9_2"], "at": "cliff"}, "mk_open_b": {"items": ["mk_15_10_1", "mk_15_10_2", "mk_15_10_3"], "at": "cliff", "side": "turn"},
			"mk_winch": {"items": ["mk_15_10_4", "mk_15_10_5", "mk_15_10_6", "mk_15_10_3"]}, "mk_check": {"kinds": ["whole", "parts", "first", "missing", "last", "whole", "read"], "at": "cliff"}, "isle_part": {"island": 2}, "isle_end": {"tale": "c08_falls"}}},
	{"id": "s3_l09", "world": "murakkab", "chapter": 42, "title": "শুকিয়ে যাওয়া বাগান", "kind": "treasure",
		"new": ["mk_16_1_1", "mk_16_1_2", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_2_1", "mk_16_2_2", "mk_16_2_3", "mk_16_2_4", "mk_16_2_5"], "review": ["mk_15_5_1", "mk_15_5_3", "mk_15_5_6", "mk_15_6_1", "mk_15_6_4", "mk_15_7_1", "mk_15_7_3", "mk_15_8_2", "mk_15_8_4", "mk_15_9_1", "mk_15_9_2", "mk_15_9_3", "mk_15_10_1", "mk_15_10_2", "mk_15_10_3", "mk_15_10_4", "mk_15_10_5", "mk_15_10_6"],
		"steps": ["isle_open", "run", "mk_meet", "mk_hands", "mk_open", "mk_canal", "mk_open_b", "mk_wagons", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c09_dry"}, "run": {"focus": ["mk_15_9_1", "mk_15_9_2", "mk_15_10_2"], "needed": 3}, "mk_meet": {"items": ["mk_16_1_1"], "line": "mk_three"}, "mk_hands": {"items": ["mk_16_1_2"]},
			"mk_open": {"items": ["mk_16_1_3", "mk_16_1_4", "mk_16_1_5"], "side": "turn"}, "mk_canal": {"items": ["mk_16_1_1", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_1_2"]}, "mk_open_b": {"items": ["mk_16_2_1", "mk_16_2_2", "mk_16_2_3"], "side": "turn"}, "mk_wagons": {"items": ["mk_16_2_1", "mk_16_1_2", "mk_16_2_4", "mk_16_2_5"]},
			"mk_check": {"kinds": ["whole", "parts", "gap", "middle", "missing", "last"]}, "isle_end": {"tale": "c09_wheel"}}},
	{"id": "s3_l10", "world": "murakkab", "chapter": 42, "title": "থেমে যাওয়া পানির চাকা", "kind": "delivery",
		"new": ["mk_16_3_1", "mk_16_3_2", "mk_16_3_3", "mk_16_3_4", "mk_16_3_5", "mk_16_4_1", "mk_16_4_2", "mk_16_4_3", "mk_16_4_4", "mk_16_4_5"], "review": ["mk_15_10_1", "mk_15_10_4", "mk_15_10_5", "mk_15_10_6", "mk_15_9_3", "mk_15_9_5", "mk_16_1_1", "mk_16_1_2", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_2_1", "mk_16_2_2", "mk_16_2_3", "mk_16_2_4", "mk_16_2_5"],
		"steps": ["isle_open", "isle_lifter", "mk_open", "mk_scoops", "mk_open_b", "mk_whirl", "mk_make", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "forest", "set": {"isle_open": {"tale": "c10_mill"}, "mk_open": {"items": ["mk_16_3_1", "mk_16_3_2", "mk_16_3_3"], "side": "turn", "at": "mill"}, "mk_scoops": {"items": ["mk_16_3_4", "mk_16_3_5", "mk_16_3_1", "mk_16_3_3", "mk_16_3_2"]}, "mk_open_b": {"items": ["mk_16_4_1", "mk_16_4_2", "mk_16_4_3"], "side": "turn", "at": "mill"},
			"mk_whirl": {"items": ["mk_16_4_4", "mk_16_4_5", "mk_16_4_1", "mk_16_4_3", "mk_16_3_5"]}, "mk_make": {"items": ["mk_16_4_2", "mk_16_4_4", "mk_16_4_5"], "at": "mill"}, "mk_check": {"kinds": ["whole", "order", "middle", "missing", "gap", "parts", "read"], "at": "mill"}, "isle_end": {"tale": "c10_cave"}}},
	{"id": "s3_l11", "world": "murakkab", "chapter": 42, "title": "ঝরনার পেছনে কী আছে?", "kind": "treasure",
		"new": ["mk_16_5_1", "mk_16_5_2", "mk_16_5_3", "mk_16_5_4", "mk_16_5_5", "mk_16_6_1", "mk_16_6_2", "mk_16_6_3", "mk_16_6_4", "mk_16_6_5"], "review": ["mk_15_9_4", "mk_15_9_5", "mk_15_9_6", "mk_15_5_2", "mk_16_1_1", "mk_16_1_2", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_2_1", "mk_16_2_3", "mk_16_2_5", "mk_16_3_1", "mk_16_3_2", "mk_16_3_3", "mk_16_3_4", "mk_16_3_5", "mk_16_4_1", "mk_16_4_2", "mk_16_4_3", "mk_16_4_4", "mk_16_4_5"],
		"steps": ["isle_open", "mk_open", "mk_stones", "isle_mid", "mk_tunnel", "mk_open_b", "mk_echo", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c11_secret"}, "mk_open": {"items": ["mk_16_5_1", "mk_16_5_2", "mk_16_5_3"], "side": "turn", "at": "pool"}, "mk_stones": {"items": ["mk_16_5_2", "mk_16_5_4", "mk_16_5_5", "mk_16_5_1", "mk_16_5_3"]}, "isle_mid": {"tale": "c11_boat"},
			"mk_tunnel": {"items": ["mk_16_5_4", "mk_16_6_1", "mk_16_4_2"]}, "mk_open_b": {"items": ["mk_16_6_1", "mk_16_6_2", "mk_16_6_5"], "side": "turn", "at": "cave_water"}, "mk_echo": {"kinds": ["order", "middle", "whole", "last", "first"], "sure": ["mk_16_6_2", "mk_16_6_3", "mk_16_6_4", "mk_16_6_5", "mk_16_6_1"]},
			"mk_check": {"kinds": ["whole", "gap", "missing", "parts", "middle", "read"], "at": "cave_water"}, "isle_end": {"tale": "c11_wheel"}}},
	{"id": "s3_l12", "world": "murakkab", "chapter": 42, "title": "উপত্যকায় প্রাণের ফিরে আসা", "kind": "bridge",
		"new": ["mk_16_7_1", "mk_16_7_2", "mk_16_7_3", "mk_16_7_4", "mk_16_7_5", "mk_16_8_1", "mk_16_8_2", "mk_16_8_3", "mk_16_8_4", "mk_16_8_5"], "review": ["mk_15_8_1", "mk_15_8_5", "mk_16_1_2", "mk_16_1_3", "mk_16_2_4", "mk_16_3_2", "mk_16_3_4", "mk_16_4_1", "mk_16_4_3", "mk_16_5_1", "mk_16_5_2", "mk_16_5_3", "mk_16_5_4", "mk_16_5_5", "mk_16_6_1", "mk_16_6_2", "mk_16_6_3", "mk_16_6_4", "mk_16_6_5"],
		"steps": ["isle_open", "mk_open", "mk_spokes", "mk_maze", "mk_open_b", "mk_gate", "mk_check", "isle_finale", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 7, "scene": "forest", "set": {"isle_open": {"tale": "c12_look"}, "mk_open": {"items": ["mk_16_7_1", "mk_16_7_2", "mk_16_7_3"], "side": "turn", "at": "cave_land"}, "mk_spokes": {"kinds": ["parts", "missing", "order", "middle", "whole"], "sure": ["mk_16_7_1", "mk_16_7_2", "mk_16_7_3", "mk_16_7_4", "mk_16_7_5"]},
			"mk_maze": {"items": ["mk_16_7_4", "mk_16_7_5", "mk_16_7_1", "mk_16_7_3"]}, "mk_open_b": {"items": ["mk_16_8_1", "mk_16_8_2", "mk_16_8_4"], "side": "turn", "at": "gate"}, "mk_gate": {"items": ["mk_16_8_3", "mk_16_8_4", "mk_16_8_5"]},
			"mk_check": {"kinds": ["whole", "parts", "gap", "middle", "order", "missing", "read"], "at": "gate"}, "isle_finale": {"tale": "c12_water"}, "isle_part": {"island": 3}, "isle_end": {"tale": "c12_clock"}}},
	{"id": "s3_l13", "world": "murakkab", "chapter": 43, "title": "বন্ধ যন্ত্রনগরীর দরজা", "kind": "treasure",
		"new": ["mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_1_4"], "review": ["mk_16_1_1", "mk_16_1_2", "mk_16_1_3", "mk_16_1_4", "mk_16_1_5", "mk_16_5_1", "mk_16_5_2", "mk_16_5_4", "mk_16_6_1", "mk_16_6_2", "mk_16_6_3", "mk_16_6_4", "mk_16_6_5", "mk_16_7_1", "mk_16_7_4", "mk_16_7_5", "mk_16_8_1", "mk_16_8_2", "mk_16_8_3", "mk_16_8_4", "mk_16_8_5"],
		"steps": ["isle_open_c", "run", "isle_open", "mk_open", "mk_lamps", "mk_lock", "mk_quiz", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "market", "set": {"isle_open_c": {"tale": "c13_far"}, "run": {"focus": ["mk_16_6_2", "mk_16_6_5", "mk_16_8_4"], "needed": 3}, "isle_open": {"tale": "c13_gate"}, "mk_open": {"items": ["mk_17_1_4", "mk_17_1_3"], "side": "turn", "at": "town_gate"},
			"mk_lamps": {"items": ["mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_1_4"], "at": "town_gate"}, "mk_lock": {"items": ["mk_17_1_4", "mk_17_1_3", "mk_17_1_2"]},
			"mk_quiz": {"practice": true, "practice_line": "mk_where_is", "game_title": "কোন হরফ কোথায়?", "kinds": ["first", "gap", "middle", "last"], "sure": ["mk_17_1_3"]},
			"mk_check": {"kinds": ["whole", "first", "middle", "whole", "last", "read"]}, "isle_end": {"tale": "c13_inside"}}},
	{"id": "s3_l14", "world": "murakkab", "chapter": 43, "title": "আল-জাজারির নকশা", "kind": "delivery",
		"new": ["mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4"], "review": ["mk_16_3_1", "mk_16_3_2", "mk_16_3_3", "mk_16_3_4", "mk_16_3_5", "mk_16_4_1", "mk_16_4_3", "mk_16_8_1", "mk_16_8_2", "mk_16_8_3", "mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_1_4"],
		"steps": ["isle_open", "mk_open", "mk_plan", "mk_clock", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "market", "set": {"isle_open": {"tale": "c14_book"}, "mk_open": {"items": ["mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4"], "side": "turn", "at": "shop"},
			"mk_plan": {"plan": "clock", "game_title": "নকশার হারানো অংশ", "kinds": ["first", "middle", "last", "whole", "middle"], "sure": ["mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4"], "at": "shop"}, "mk_clock": {"items": ["mk_17_2_2", "mk_17_2_4", "mk_17_2_1", "mk_17_2_3"]},
			"mk_check": {"kinds": ["whole", "first", "last", "middle", "whole", "read"], "at": "shop"}, "isle_end": {"tale": "c14_wheel"}}},
	{"id": "s3_l15", "world": "murakkab", "chapter": 43, "title": "বিশাল গিয়ারের রহস্য", "kind": "delivery",
		"new": ["mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4"], "review": ["mk_16_2_1", "mk_16_2_2", "mk_16_2_3", "mk_16_2_4", "mk_16_2_5", "mk_16_6_1", "mk_16_6_3", "mk_16_6_4", "mk_16_8_2", "mk_16_8_4", "mk_16_8_5", "mk_17_1_3", "mk_17_1_4", "mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_fit", "mk_tram", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "market", "set": {"isle_open": {"tale": "c15_tram"}, "mk_open": {"items": ["mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4"], "side": "turn", "at": "giant"},
			"mk_lamps": {"items": ["mk_17_3_2", "mk_17_3_4"], "at": "giant", "lights": "box", "line": "mk_tools", "game_title": "হারানো চাকা"}, "mk_fit": {"items": ["mk_17_3_1", "mk_17_3_3", "mk_17_3_4"]},
			"mk_tram": {"items": ["mk_17_3_2", "mk_17_3_4", "mk_17_1_4", "mk_17_3_1"]}, "mk_check": {"kinds": ["whole", "parts", "missing", "middle", "gap", "read"], "at": "giant"}, "isle_end": {"tale": "c15_tower"}}},
	{"id": "s3_l16", "world": "murakkab", "chapter": 43, "title": "যন্ত্রনগরী আবার সচল", "kind": "bridge",
		"new": ["mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4"], "review": ["mk_16_5_2", "mk_16_5_3", "mk_16_7_1", "mk_16_7_4", "mk_17_1_1", "mk_17_1_2", "mk_17_1_3", "mk_17_1_4", "mk_17_2_1", "mk_17_2_2", "mk_17_2_3", "mk_17_2_4", "mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4"],
		"steps": ["isle_open", "mk_open", "mk_rings", "mk_fault", "mk_check", "isle_finale", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "market", "set": {"isle_open": {"tale": "c16_hall"}, "mk_open": {"items": ["mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4"], "side": "turn", "at": "clock_desk"}, "mk_rings": {"items": ["mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4"]},
			"mk_fault": {"items": ["mk_17_4_1", "mk_17_4_2", "mk_17_3_1", "mk_17_3_4"], "at": "clock_desk"}, "mk_check": {"game_title": "ঘড়ির শেষ পরীক্ষা", "kinds": ["whole", "parts", "missing", "order", "middle", "last", "gap", "read"], "span": [[17, 1], [17, 2], [17, 3], [17, 4]], "at": "clock_desk"},
			"isle_finale": {"tale": "c16_goes"}, "isle_part": {"island": 4}, "isle_end": {"tale": "c16_sea"}}},
	{"id": "s3_l17", "world": "murakkab", "chapter": 44, "title": "বাতাসের সংকেত", "kind": "treasure",
		"new": ["mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4"], "review": ["mk_16_6_1", "mk_16_6_5", "mk_16_7_4", "mk_16_7_5", "mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4", "mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4", "mk_16_8_1", "mk_16_8_3"],
		"steps": ["isle_open", "run", "mk_meet", "mk_open", "mk_lamps", "mk_ribbon", "mk_wind", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c17_sea"}, "run": {"focus": ["mk_17_4_4", "mk_17_3_1", "mk_17_4_3"], "needed": 3}, "mk_meet": {"items": ["mk_17_5_1"], "line": "mk_four", "after": "mk_round_ta"},
			"mk_open": {"items": ["mk_17_5_2", "mk_17_5_3", "mk_17_5_4"], "side": "turn", "at": "dock"}, "mk_lamps": {"items": ["mk_17_5_1", "mk_17_5_3"], "at": "dock", "lights": "ribbon", "line": "mk_breeze", "game_title": "বাতাসে হরফ"},
			"mk_ribbon": {"items": ["mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4"]}, "mk_wind": {"items": ["mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_4_2"]}, "mk_check": {"kinds": ["whole", "last", "gap", "missing", "parts", "read"], "at": "dock"}, "isle_end": {"tale": "c17_shop"}}},
	{"id": "s3_l18", "world": "murakkab", "chapter": 44, "title": "পালের কারিগর", "kind": "delivery",
		"new": ["mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4"], "review": ["mk_16_5_1", "mk_16_5_3", "mk_17_1_4", "mk_17_3_1", "mk_17_3_2", "mk_17_3_3", "mk_17_3_4", "mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_sew", "mk_hoist", "mk_sailing", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c18_toy"}, "mk_open": {"items": ["mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4"], "side": "turn", "at": "bench"},
			"mk_lamps": {"items": ["mk_17_6_2", "mk_17_6_1"], "at": "bench", "lights": "cloth", "line": "mk_cloth", "game_title": "কাপড় খুঁজি"}, "mk_sew": {"kinds": ["missing", "middle", "last"], "sure": ["mk_17_6_2", "mk_17_6_3", "mk_17_6_4"], "at": "bench"},
			"mk_hoist": {"items": ["mk_17_6_3", "mk_17_6_2", "mk_17_6_4"]}, "mk_sailing": {"items": ["mk_17_6_1", "mk_17_6_4", "mk_17_6_2", "mk_17_5_3"]}, "mk_check": {"kinds": ["whole", "gap", "missing", "parts", "middle", "read"], "at": "bench"}, "isle_end": {"tale": "c18_bridge"}}},
	{"id": "s3_l19", "world": "murakkab", "chapter": 44, "title": "দুলতে থাকা সেতু", "kind": "bridge",
		"new": ["mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4"], "review": ["mk_16_6_1", "mk_16_6_2", "mk_17_1_3", "mk_17_1_4", "mk_17_3_1", "mk_17_3_2", "mk_17_4_3", "mk_17_4_4", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_tight", "mk_cross", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c19_boat"}, "mk_open": {"items": ["mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4"], "side": "turn", "at": "bridge_foot"},
			"mk_lamps": {"items": ["mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4"], "at": "bridge_foot", "lights": "lantern", "line": "mk_lanterns", "game_title": "চারটি লণ্ঠন"}, "mk_tight": {"items": ["mk_17_7_1", "mk_17_7_3", "mk_17_7_4"]}, "mk_cross": {"items": ["mk_17_7_4", "mk_17_7_2", "mk_17_7_1", "mk_17_7_3"]},
			"mk_check": {"kinds": ["whole", "gap", "parts", "missing", "middle", "read"], "at": "bridge_foot"}, "isle_end": {"tale": "c19_mill"}}},
	{"id": "s3_l20", "world": "murakkab", "chapter": 44, "title": "পাহাড়ের হাওয়াকল", "kind": "bridge",
		"new": ["mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4"], "review": ["mk_16_6_5", "mk_17_4_1", "mk_17_4_2", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4"],
		"steps": ["isle_open", "mk_meet", "mk_open", "mk_pull", "mk_fault", "mk_check", "isle_finale", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "river", "set": {"isle_open": {"tale": "c20_inside"}, "mk_meet": {"items": ["mk_17_8_3"], "line": "mk_four", "after": "mk_ya_bare", "at": "mill_panel"}, "mk_open": {"items": ["mk_17_8_1", "mk_17_8_2", "mk_17_8_4"], "side": "turn", "at": "mill_panel"}, "mk_pull": {"items": ["mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4"]},
			"mk_fault": {"items": ["mk_17_8_4", "mk_17_8_2", "mk_17_6_1", "mk_17_7_3"], "at": "mill_panel", "line": "mk_fault", "game_title": "কোন হরফটি আলাদা?"}, "mk_check": {"game_title": "পালের দ্বীপের মহাপরীক্ষা", "kinds": ["whole", "order", "missing", "parts", "gap", "last", "middle", "read"], "span": [[17, 5], [17, 6], [17, 7], [17, 8]], "at": "mill_panel"},
			"isle_finale": {"tale": "c20_turns"}, "isle_part": {"island": 5}, "isle_end": {"tale": "c20_sea"}}},
	{"id": "s3_l21", "world": "murakkab", "chapter": 45, "title": "জোনাকির রহস্য", "kind": "treasure",
		"new": ["mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4"], "review": ["mk_16_7_5", "mk_17_4_1", "mk_17_4_2", "mk_17_4_3", "mk_17_4_4", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4", "mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4"],
		"steps": ["isle_open", "run", "mk_meet", "mk_open", "mk_lamps", "mk_hide", "mk_path", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c21_come"}, "run": {"focus": ["mk_17_8_1", "mk_17_6_1", "mk_17_8_4"], "needed": 3}, "mk_meet": {"items": ["mk_18_1_1"], "line": "mk_five", "after": "mk_five_easy", "shows": 99}, "mk_open": {"items": ["mk_18_1_2", "mk_18_1_3", "mk_18_1_4"], "side": "turn"}, "mk_lamps": {"items": ["mk_18_1_1", "mk_18_1_3"], "lights": "flies", "line": "mk_flies", "game_title": "পাঁচ জোনাকির আলো"}, "mk_hide": {"items": ["mk_18_1_2", "mk_18_1_4", "mk_18_1_3"]}, "mk_path": {"kinds": ["first", "missing", "parts", "whole"], "sure": ["mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4"]}, "mk_check": {"kinds": ["whole", "last", "missing", "parts", "middle", "read"], "at": "glow_house"}, "isle_end": {"tale": "c21_boat"}}},
	{"id": "s3_l22", "world": "murakkab", "chapter": 45, "title": "শাপলার হ্রদ", "kind": "delivery",
		"new": ["mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4"], "review": ["mk_16_7_5", "mk_17_5_1", "mk_17_5_2", "mk_17_5_3", "mk_17_5_4", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4", "mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4", "mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4"],
		"steps": ["isle_open", "mk_meet", "mk_open", "mk_lamps", "mk_petals", "mk_lake", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c22_lily"}, "mk_meet": {"items": ["mk_18_2_2"], "line": "mk_five", "after": "mk_hamza_alone", "at": "lake"}, "mk_open": {"items": ["mk_18_2_1", "mk_18_2_3", "mk_18_2_4"], "side": "turn", "at": "lake"}, "mk_lamps": {"items": ["mk_18_2_2", "mk_18_2_4"], "at": "lake", "lights": "lily", "line": "mk_bloom", "game_title": "শাপলা ফোটাও"}, "mk_petals": {"items": ["mk_18_2_1", "mk_18_2_3", "mk_18_2_2"]}, "mk_lake": {"items": ["mk_18_2_4", "mk_18_2_1", "mk_18_2_3"]}, "mk_check": {"game_title": "হ্রদের হারানো আলো", "kinds": ["whole", "missing", "parts", "gap", "last", "read"], "span": [[18, 1], [18, 2]], "at": "shore"}, "isle_end": {"tale": "c22_cave"}}},
	{"id": "s3_l23", "world": "murakkab", "chapter": 45, "title": "স্ফটিকের গুহা", "kind": "treasure",
		"new": ["mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4"], "review": ["mk_16_7_5", "mk_17_6_1", "mk_17_6_2", "mk_17_6_3", "mk_17_6_4", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4", "mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4", "mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4", "mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4"],
		"steps": ["isle_open", "mk_meet", "mk_open", "mk_mirrors", "mk_crystals", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "river", "set": {"isle_open": {"tale": "c23_mirror"}, "mk_meet": {"items": ["mk_18_3_1"], "line": "mk_five", "after": "mk_hamza_seat", "shows": 1, "at": "shore"}, "mk_open": {"items": ["mk_18_3_2", "mk_18_3_3", "mk_18_3_4"], "side": "turn", "at": "shore"}, "mk_mirrors": {"kinds": ["middle", "missing", "whole", "last"], "sure": ["mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4"]}, "mk_crystals": {"items": ["mk_18_3_4", "mk_18_3_2", "mk_18_3_1", "mk_18_3_3"]}, "mk_check": {"kinds": ["whole", "missing", "last", "parts", "middle", "read"], "at": "crystal"}, "isle_end": {"tale": "c23_tree"}}},
	{"id": "s3_l24", "world": "murakkab", "chapter": 45, "title": "মহালণ্ঠন", "kind": "bridge",
		"new": ["mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4"], "review": ["mk_16_7_5", "mk_17_7_1", "mk_17_7_2", "mk_17_7_3", "mk_17_7_4", "mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4", "mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4", "mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4", "mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_mirrors", "mk_check", "isle_finale", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "river", "set": {"isle_open": {"tale": "c24_climb"}, "mk_open": {"items": ["mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4"], "side": "turn", "at": "lantern"}, "mk_lamps": {"items": ["mk_18_4_1", "mk_18_4_4"], "at": "lantern", "lights": "keys", "line": "mk_keys", "game_title": "পাঁচটি আলোর চাবি"}, "mk_mirrors": {"at": "lantern", "line": "mk_reflect", "game_title": "স্ফটিকের সংযোগ", "kinds": ["missing", "middle", "whole"], "sure": ["mk_18_4_2", "mk_18_4_3", "mk_18_4_4"]}, "mk_check": {"game_title": "জোনাকির দ্বীপের মহাপরীক্ষা", "kinds": ["whole", "order", "missing", "parts", "gap", "middle", "last", "read"], "span": [[18, 1], [18, 2], [18, 3], [18, 4]], "at": "lantern"}, "isle_finale": {"tale": "c24_light"}, "isle_part": {"island": 6}, "isle_end": {"tale": "c24_far"}}},
	{"id": "s3_l25", "world": "murakkab", "chapter": 46, "title": "মেঘে ঢাকা পাহাড়", "kind": "treasure",
		"new": ["mk_18_5_1", "mk_18_5_2", "mk_18_5_3", "mk_18_5_4"], "review": ["mk_17_8_1", "mk_17_8_2", "mk_17_8_3", "mk_17_8_4", "mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4", "mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4", "mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4", "mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4"],
		"steps": ["isle_open", "run", "mk_groups", "mk_open", "mk_mist", "mk_way", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c25_come"}, "run": {"focus": ["mk_18_4_1", "mk_18_4_3", "mk_18_1_2"], "needed": 3}, "mk_groups": {"items": ["mk_18_5_1", "mk_18_5_2"], "at": "cloud_dock"}, "mk_open": {"items": ["mk_18_5_3", "mk_18_5_4"], "side": "turn", "at": "cloud_dock"}, "mk_mist": {"items": ["mk_18_5_1", "mk_18_5_4", "mk_18_5_3"]}, "mk_way": {"items": ["mk_18_5_2", "mk_18_5_4", "mk_18_5_1"]}, "mk_check": {"kinds": ["whole", "missing", "last", "parts", "middle", "read"], "at": "cloud_dock"}, "isle_end": {"tale": "c25_wheel"}}},
	{"id": "s3_l26", "world": "murakkab", "chapter": 46, "title": "পাহাড়ি লিফট", "kind": "bridge",
		"new": ["mk_18_6_1", "mk_18_6_2", "mk_18_6_3", "mk_18_6_4"], "review": ["mk_18_1_1", "mk_18_1_2", "mk_18_1_3", "mk_18_1_4", "mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4", "mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4", "mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4", "mk_18_5_1", "mk_18_5_2", "mk_18_5_3", "mk_18_5_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_crate", "mk_differ", "mk_ascend", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c26_lift"}, "mk_open": {"items": ["mk_18_6_1", "mk_18_6_2", "mk_18_6_3", "mk_18_6_4"], "side": "turn", "at": "cloud_yard"}, "mk_lamps": {"items": ["mk_18_6_1", "mk_18_6_4"], "at": "cloud_yard", "lights": "water", "line": "mk_rill", "game_title": "পানির পথ খুলি"}, "mk_crate": {"items": ["mk_18_6_2", "mk_18_6_3", "mk_18_6_1"]}, "mk_differ": {"at": "cloud_yard", "pairs": [["mk_18_6_2", "mk_18_6_3"], ["mk_18_6_1", "mk_18_6_2"], ["mk_18_6_4", "mk_18_6_3"], ["mk_18_6_3", "mk_18_6_2"]]}, "mk_ascend": {"items": ["mk_18_6_4", "mk_18_6_2", "mk_18_6_3"]}, "mk_check": {"kinds": ["whole", "missing", "chunk", "last", "middle", "read"], "at": "cloud_station"}, "isle_end": {"tale": "c26_car"}}},
	{"id": "s3_l27", "world": "murakkab", "chapter": 46, "title": "মেঘের গাড়ি", "kind": "delivery",
		"new": ["mk_18_7_1", "mk_18_7_2", "mk_18_7_3", "mk_18_7_4"], "review": ["mk_18_2_1", "mk_18_2_2", "mk_18_2_3", "mk_18_2_4", "mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4", "mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4", "mk_18_5_1", "mk_18_5_2", "mk_18_5_3", "mk_18_5_4", "mk_18_6_1", "mk_18_6_2", "mk_18_6_3", "mk_18_6_4"],
		"steps": ["isle_open", "mk_open", "mk_lamps", "mk_quiz", "mk_sky", "mk_check", "isle_end", "celebrate"],
		"ride": "runner", "check": 6, "scene": "forest", "set": {"isle_open": {"tale": "c27_station"}, "mk_open": {"items": ["mk_18_7_1", "mk_18_7_2", "mk_18_7_3", "mk_18_7_4"], "side": "turn", "at": "cloud_station"}, "mk_lamps": {"items": ["mk_18_7_2", "mk_18_7_3"], "at": "cloud_station", "lights": "star", "line": "mk_star", "game_title": "অসম্পূর্ণ নকশা"}, "mk_quiz": {"practice": true, "practice_line": "mk_signals", "game_title": "কেবল কারের সংকেত", "kinds": ["missing", "twice", "parts", "gap", "whole"], "sure": ["mk_18_7_2", "mk_18_7_3", "mk_18_7_4", "mk_18_7_4", "mk_18_7_3"], "at": "cloud_station"}, "mk_sky": {"items": ["mk_18_7_4", "mk_18_7_2", "mk_18_7_3"]}, "mk_check": {"kinds": ["whole", "missing", "twice", "last", "chunk", "read"], "at": "cloud_top"}, "isle_end": {"tale": "c27_top"}}},
	{"id": "s3_l28", "world": "murakkab", "chapter": 46, "title": "দিকনির্দেশক কম্পাস", "kind": "treasure",
		"new": ["mk_18_8_1", "mk_18_8_2"], "review": ["mk_18_3_1", "mk_18_3_2", "mk_18_3_3", "mk_18_3_4", "mk_18_4_1", "mk_18_4_2", "mk_18_4_3", "mk_18_4_4", "mk_18_5_1", "mk_18_5_2", "mk_18_5_3", "mk_18_5_4", "mk_18_6_1", "mk_18_6_2", "mk_18_6_3", "mk_18_6_4", "mk_18_7_1", "mk_18_7_2", "mk_18_7_3", "mk_18_7_4"],
		"steps": ["isle_open", "mk_groups", "mk_dial", "mk_check", "isle_finale", "isle_part", "isle_reveal", "isle_end", "celebrate"],
		"ride": "runner", "check": 8, "scene": "forest", "set": {"isle_open": {"tale": "c28_book"}, "mk_groups": {"items": ["mk_18_8_1", "mk_18_8_2"], "at": "cloud_top", "line": "mk_long", "game_title": "বড় মুরাক্কাবের রহস্য"}, "mk_dial": {"kinds": ["missing", "last", "whole"], "sure": ["mk_18_8_1", "mk_18_8_2", "mk_18_7_3"]}, "mk_check": {"game_title": "মেঘের দ্বীপের মহাপরীক্ষা", "kinds": ["whole", "missing", "twice", "chunk", "middle", "order", "last", "read"], "span": [[18, 5], [18, 6], [18, 7], [18, 8]], "at": "cloud_top"}, "isle_finale": {"tale": "c28_wakes"}, "isle_part": {"island": 7}, "isle_end": {"tale": "c28_eighth"}}},
	{"id": "s3_l29", "world": "murakkab", "chapter": 47, "title": "স্মৃতির প্রবেশদ্বার", "kind": "treasure",
		"new": [], "review": ALL_MURAKKAB,
		"steps": ["isle_open", "run", "mk_memories", "isle_end", "celebrate"],
		"ride": "runner", "check": 14, "scene": "market", "set": {"isle_open": {"tale": "c29_come"}, "run": {"focus": ["mk_18_7_3", "mk_17_5_2", "mk_16_2_3"], "needed": 3}, "isle_end": {"tale": "c29_door"}}},
	{"id": "s3_l30", "world": "murakkab", "chapter": 47, "title": "ছোট্ট আবিষ্কারক", "kind": "bridge",
		"new": [], "review": ALL_MURAKKAB,
		"steps": ["isle_open", "mk_key_plan", "mk_key_frame", "mk_key_gems", "mk_key_shaft", "isle_part", "isle_end", "celebrate"],
		"ride": "runner", "check": 14, "scene": "market", "set": {"isle_open": {"tale": "c30_shop"}, "mk_key_plan": {"part": "plan", "kinds": ["whole", "first", "whole"], "personal": ["key", 14, 0]}, "mk_key_frame": {"part": "frame", "kinds": ["missing", "parts", "missing"], "personal": ["key", 14, 3]}, "mk_key_gems": {"part": "gems", "kinds": ["whole", "middle", "missing", "parts"], "personal": ["key", 14, 6]}, "mk_key_shaft": {"part": "shaft", "kinds": ["whole", "wrong", "parts", "wrong"], "personal": ["key", 14, 10]}, "isle_part": {"island": 8}, "isle_end": {"tale": "c30_light"}}},
	{"id": "s3_l31", "world": "murakkab", "chapter": 47, "title": "শেষ পাঠাগার", "kind": "delivery",
		"new": [], "review": ALL_MURAKKAB,
		"steps": ["isle_open", "mk_exam_1", "mk_exam_2", "mk_exam_3", "mk_exam_4", "mk_exam_5", "isle_end", "celebrate"],
		"ride": "runner", "check": 20, "scene": "market", "set": {"isle_open": {"tale": "c31_library"}, "mk_exam_1": {"game_title": "হরফ চিনি", "kinds": ["first", "middle", "last", "parts"], "personal": ["exam", 20, 0], "at": "reading"}, "mk_exam_2": {"game_title": "শুনে চিনি", "kinds": ["whole", "whole", "whole", "whole"], "personal": ["exam", 20, 4], "at": "reading"}, "mk_exam_3": {"game_title": "ভুল খুঁজে বের করি", "kinds": ["missing", "wrong", "missing", "wrong"], "personal": ["exam", 20, 8], "at": "reading"}, "mk_exam_4": {"game_title": "নিজে তৈরি করি", "personal": ["exam", 20, 12], "at": "reading", "show_model": 0, "first_line": "mk_exam_make"}, "mk_exam_5": {"personal": ["exam", 20, 16], "at": "reading"}, "isle_end": {"tale": "c31_steps"}}},
	{"id": "s3_l32", "feast": true, "world": "murakkab", "chapter": 47, "title": "জীবন্ত বইয়ের মহাযন্ত্র", "kind": "bridge",
		"new": [], "review": ALL_MURAKKAB,
		"steps": ["isle_open", "mk_install", "isle_open_b", "isle_living", "isle_open_c", "mk_teach", "isle_open_d", "celebrate", "isle_done", "isle_end"],
		"ride": "runner", "check": 3, "scene": "market", "set": {"isle_open": {"tale": "c32_all"}, "isle_open_b": {"tale": "c32_key"}, "isle_open_c": {"tale": "c32_jazari"}, "mk_teach": {"items": ["mk_15_2_1"]}, "isle_open_d": {"tale": "c32_friends"}, "isle_end": {"tale": "c32_next"}}},
]
static var _stage1 := -1
static var _stage3 := -1
static var _stage2 := -1
static var _open_worlds := {}


## Every level of stage 2 is open, to look at any of them ("-- --stage2 --open").
static func stage2_open() -> bool:
	return stage2_on() and OS.get_cmdline_user_args().has("--open")


## Asked for by whoever starts the game (tests, looking at it): open without the stage before.
static func stage2_asked() -> bool:
	return OS.get_cmdline_user_args().has("--stage2") or OS.has_environment("STAGE2")


static func stage3_asked() -> bool:
	return OS.get_cmdline_user_args().has("--stage3") or OS.has_environment("STAGE3")


## Stage 2 is in the game (not with "--old-world1": the tests of the older pages know the Worlds as they were).
static func stage2_on() -> bool:
	if _stage2 < 0:
		_stage2 = int(stage2_asked() or STAGE2_READY and stage1_on())
	return _stage2 == 1


static func stage3_on() -> bool:
	if _stage3 < 0:
		_stage3 = int(stage3_asked() or STAGE3_READY and stage1_on())
	return _stage3 == 1


## Is this World one of the three stages, with levels of its own and the little adventure for revision?
static func is_stage(world_id: String) -> bool:
	return world_id == WORLD_LETTERS and stage1_on() or world_id == WORLD_JOINED and stage2_on() or world_id == WORLD_MURAKKAB and stage3_on() or StageBook.has(world_id)


static func stage3_open() -> bool:
	return stage3_on() and OS.get_cmdline_user_args().has("--open")


## Stage 1 stands in the place of World 1's old missions. The old ones stay in the code for the saves that
## know them (Journey) and for the tests of the older pages ("-- --old-world1" brings them back).
static func stage1_on() -> bool:
	if _stage1 < 0:
		_stage1 = int(not OS.get_cmdline_user_args().has("--old-world1"))
	return _stage1 == 1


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

# =============================================================================
# World 5: তানবীনের পাহাড় (Qaida lesson 5, pages 8-9: দুই যবর, দুই যের, দুই পেশ)
# =============================================================================
# Items "02_ba^fathatan" (QaidaBook), in lesson 5's own letter order (the
# reverse of lesson 4's). Each needs its own teacher recording; the book's
# ghunnah is the teacher's to give, the game teaches no rule of its own.
# Two zabars on four groups of seven letters, then two zers, then two
# peshes; then "যবর না দুই যবর?" (the lesson 4 sound next to its tanween);
# then mixed games and reading alone.

const WORLD_TANWEEN := "tanween"
const W5_CHAPTERS: Array[Dictionary] = [
	{"num": 20, "name": "দুই যবর", "stage": 1, "scene": "field"},
	{"num": 21, "name": "দুই যের", "stage": 2, "scene": "river"},
	{"num": 22, "name": "দুই পেশ", "stage": 3, "scene": "hills"},
	{"num": 23, "name": "যবর না দুই যবর?", "stage": 4, "scene": "forest"},
	{"num": 24, "name": "তানবীনের মেলা", "stage": 5, "scene": "fair"},
]

const W5_MISSIONS: Array[Dictionary] = [
	# --- 20. দুই যবর ---
	{"id": "w5_m01", "world": "tanween", "chapter": 20, "title": "দুই যবরের প্রথম ঢেউ", "kind": "bridge",
		"new": ["24_mim^fathatan", "02_ba^fathatan", "26_waw^fathatan", "20_fa^fathatan", "04_tha^fathatan", "09_dhal^fathatan", "17_zaa^fathatan"], "review": [],
		"practice": "factory", "special": "fishing", "ride": "runner", "check": 5, "scene": "field"},
	{"id": "w5_m02", "world": "tanween", "chapter": 20, "title": "দুই যবরের হাট", "kind": "delivery",
		"new": ["11_zay^fathatan", "12_sin^fathatan", "14_sad^fathatan", "03_ta^fathatan", "08_dal^fathatan", "16_taa^fathatan", "10_ra^fathatan"], "review": ["24_mim^fathatan", "02_ba^fathatan"],
		"practice": "path", "special": "pair", "ride": "car", "check": 5, "scene": "market"},
	{"id": "w5_m03", "world": "tanween", "chapter": 20, "title": "দুই যবরের বাগান", "kind": "treasure",
		"new": ["25_nun^fathatan", "23_lam^fathatan", "15_dad^fathatan", "28_ya^fathatan", "13_shin^fathatan", "05_jim^fathatan", "22_kaf^fathatan"], "review": ["11_zay^fathatan", "12_sin^fathatan"],
		"practice": "balloon", "special": "missingh", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w5_m04", "world": "tanween", "chapter": 20, "title": "দুই যবরের উৎসব", "kind": "festival",
		"new": ["21_qaf^fathatan", "07_kha^fathatan", "19_ghain^fathatan", "06_hha^fathatan", "18_ain^fathatan", "27_ha^fathatan", "01_alif^fathatan"], "review": ["25_nun^fathatan", "23_lam^fathatan"],
		"practice": "treasure", "special": "wrongmark", "ride": "boat", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 21. দুই যের ---
	{"id": "w5_m05", "world": "tanween", "chapter": 21, "title": "দুই যেরের ঝরনা", "kind": "bridge",
		"new": ["24_mim^kasratan", "02_ba^kasratan", "26_waw^kasratan", "20_fa^kasratan", "04_tha^kasratan", "09_dhal^kasratan", "17_zaa^kasratan"], "review": ["24_mim^fathatan", "02_ba^fathatan", "26_waw^fathatan"],
		"practice": "factory", "special": "compare", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w5_m06", "world": "tanween", "chapter": 21, "title": "দুই যেরের নৌকা", "kind": "delivery",
		"new": ["11_zay^kasratan", "12_sin^kasratan", "14_sad^kasratan", "03_ta^kasratan", "08_dal^kasratan", "16_taa^kasratan", "10_ra^kasratan"], "review": ["11_zay^fathatan", "12_sin^fathatan", "14_sad^fathatan", "24_mim^kasratan", "02_ba^kasratan"],
		"practice": "compare", "special": "path", "ride": "car", "check": 5, "scene": "river"},
	{"id": "w5_m07", "world": "tanween", "chapter": 21, "title": "দুই যেরের পাহাড়", "kind": "treasure",
		"new": ["25_nun^kasratan", "23_lam^kasratan", "15_dad^kasratan", "28_ya^kasratan", "13_shin^kasratan", "05_jim^kasratan", "22_kaf^kasratan"], "review": ["25_nun^fathatan", "23_lam^fathatan", "15_dad^fathatan", "11_zay^kasratan", "12_sin^kasratan"],
		"practice": "road", "special": "missingh", "ride": "bike", "check": 5, "scene": "hills"},
	{"id": "w5_m08", "world": "tanween", "chapter": 21, "title": "দুই যেরের উৎসব", "kind": "festival",
		"new": ["21_qaf^kasratan", "07_kha^kasratan", "19_ghain^kasratan", "06_hha^kasratan", "18_ain^kasratan", "27_ha^kasratan", "01_alif^kasratan"], "review": ["21_qaf^fathatan", "07_kha^fathatan", "19_ghain^fathatan", "25_nun^kasratan", "23_lam^kasratan"],
		"practice": "wrongmark", "special": "factory", "ride": "plane", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 22. দুই পেশ ---
	{"id": "w5_m09", "world": "tanween", "chapter": 22, "title": "মাথায় দুই পেশ", "kind": "bridge",
		"new": ["24_mim^dammatan", "02_ba^dammatan", "26_waw^dammatan", "20_fa^dammatan", "04_tha^dammatan", "09_dhal^dammatan", "17_zaa^dammatan"], "review": ["24_mim^kasratan", "02_ba^kasratan", "26_waw^kasratan"],
		"practice": "factory", "special": "compare", "ride": "runner", "check": 5, "scene": "hills"},
	{"id": "w5_m10", "world": "tanween", "chapter": 22, "title": "দুই পেশের আকাশ", "kind": "delivery",
		"new": ["11_zay^dammatan", "12_sin^dammatan", "14_sad^dammatan", "03_ta^dammatan", "08_dal^dammatan", "16_taa^dammatan", "10_ra^dammatan"], "review": ["11_zay^kasratan", "12_sin^kasratan", "14_sad^kasratan", "24_mim^dammatan", "02_ba^dammatan"],
		"practice": "compare", "special": "road", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w5_m11", "world": "tanween", "chapter": 22, "title": "দুই পেশের বন", "kind": "treasure",
		"new": ["25_nun^dammatan", "23_lam^dammatan", "15_dad^dammatan", "28_ya^dammatan", "13_shin^dammatan", "05_jim^dammatan", "22_kaf^dammatan"], "review": ["25_nun^kasratan", "23_lam^kasratan", "15_dad^kasratan", "11_zay^dammatan", "12_sin^dammatan"],
		"practice": "missingh", "special": "balloon", "ride": "boat", "check": 5, "scene": "forest"},
	{"id": "w5_m12", "world": "tanween", "chapter": 22, "title": "দুই পেশের উৎসব", "kind": "festival",
		"new": ["21_qaf^dammatan", "07_kha^dammatan", "19_ghain^dammatan", "06_hha^dammatan", "18_ain^dammatan", "27_ha^dammatan", "01_alif^dammatan"], "review": ["21_qaf^kasratan", "07_kha^kasratan", "19_ghain^kasratan", "25_nun^dammatan", "23_lam^dammatan"],
		"practice": "wrongmark", "special": "compare", "ride": "car", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 23. যবর না দুই যবর? ---
	{"id": "w5_m13", "world": "tanween", "chapter": 23, "title": "যবর না দুই যবর?", "kind": "bridge",
		"new": [], "review": ["24_mim^fatha", "24_mim^fathatan", "02_ba^fatha", "02_ba^fathatan", "26_waw^fatha", "26_waw^fathatan", "20_fa^fatha", "20_fa^fathatan", "04_tha^fatha", "04_tha^fathatan", "09_dhal^fatha", "09_dhal^fathatan", "17_zaa^fatha", "17_zaa^fathatan", "11_zay^fatha", "11_zay^fathatan", "12_sin^fatha", "12_sin^fathatan", "14_sad^fatha", "14_sad^fathatan", "03_ta^fatha", "03_ta^fathatan", "08_dal^fatha", "08_dal^fathatan", "16_taa^fatha", "16_taa^fathatan", "10_ra^fatha", "10_ra^fathatan"],
		"practice": "pair", "special": "compare", "ride": "runner", "check": 6, "scene": "forest"},
	{"id": "w5_m14", "world": "tanween", "chapter": 23, "title": "যের না দুই যের, পেশ না দুই পেশ?", "kind": "delivery",
		"new": [], "review": ["25_nun^kasra", "25_nun^kasratan", "23_lam^kasra", "23_lam^kasratan", "15_dad^kasra", "15_dad^kasratan", "28_ya^kasra", "28_ya^kasratan", "13_shin^kasra", "13_shin^kasratan", "05_jim^kasra", "05_jim^kasratan", "22_kaf^kasra", "22_kaf^kasratan", "21_qaf^damma", "21_qaf^dammatan", "07_kha^damma", "07_kha^dammatan", "19_ghain^damma", "19_ghain^dammatan", "06_hha^damma", "06_hha^dammatan", "18_ain^damma", "18_ain^dammatan", "27_ha^damma", "27_ha^dammatan", "01_alif^damma", "01_alif^dammatan"],
		"practice": "pair", "special": "road", "ride": "boat", "check": 6, "scene": "river", "chapter_end": true},
	# --- 24. তানবীনের মেলা ---
	{"id": "w5_m15", "world": "tanween", "chapter": 24, "title": "তানবীনের মিশ্র অভিযান", "kind": "plane",
		"new": [], "review": ["*"],
		"practice": "road", "special": "balloon", "ride": "plane", "check": 8, "scene": "hills"},
	{"id": "w5_m16", "world": "tanween", "chapter": 24, "title": "নিজে পড়ার তানবীন-মেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "selfread", "special": "compare", "ride": "car", "check": 12, "scene": "fair", "chapter_end": true, "world_end": true},
]

# =============================================================================
# World 6: শব্দের মাঠ (Qaida lesson 6, pages 10-11: words with harakat and
# tanween)
# =============================================================================
# Items "wd_01".."wd_54" (QaidaBook.WORDS), one printed row (five words) a
# mission. The book asks the child to spell each word (হিজ্জে) and read it:
# the spelling games build a word from its marked letters (lessons 4-5),
# the listening games find the whole word, and "নিজে পড়ো" reads it alone.
# Each word needs the teacher's recording of the whole word.

const WORLD_WORDS := "mashq_harakat"
const W6_CHAPTERS: Array[Dictionary] = [
	{"num": 25, "name": "শব্দের প্রথম মাঠ", "stage": 1, "scene": "field"},
	{"num": 26, "name": "শব্দের নদী", "stage": 2, "scene": "river"},
	{"num": 27, "name": "শব্দের মেলা", "stage": 5, "scene": "fair"},
]

const W6_MISSIONS: Array[Dictionary] = [
	# --- 25. শব্দের প্রথম মাঠ ---
	{"id": "w6_m01", "world": "mashq_harakat", "chapter": 25, "title": "শব্দের প্রথম সারি", "kind": "treasure",
		"new": ["wd_01", "wd_02", "wd_03", "wd_04", "wd_05"], "review": [],
		"practice": "mqtrain", "special": "door", "ride": "runner", "check": 4, "scene": "field"},
	{"id": "w6_m02", "world": "mashq_harakat", "chapter": 25, "title": "হিজ্জে করে পড়ি", "kind": "delivery",
		"new": ["wd_06", "wd_07", "wd_08", "wd_09", "wd_10"], "review": ["wd_01", "wd_02"],
		"practice": "path", "special": "mqtrain", "ride": "car", "check": 4, "scene": "market"},
	{"id": "w6_m03", "world": "mashq_harakat", "chapter": 25, "title": "বানানের তারা", "kind": "fireflies",
		"new": ["wd_11", "wd_12", "wd_13", "wd_14", "wd_15"], "review": ["wd_06", "wd_07"],
		"practice": "stars", "special": "road", "ride": "bike", "check": 4, "scene": "tea"},
	{"id": "w6_m04", "world": "mashq_harakat", "chapter": 25, "title": "শব্দ ভেঙে দেখি", "kind": "festival",
		"new": ["wd_16", "wd_17", "wd_18", "wd_19", "wd_20"], "review": ["wd_11", "wd_12"],
		"practice": "mqseparate", "special": "door", "ride": "boat", "check": 5, "scene": "fair", "chapter_end": true},
	# --- 26. শব্দের নদী ---
	{"id": "w6_m05", "world": "mashq_harakat", "chapter": 26, "title": "নদীর ঘাটের শব্দ", "kind": "bridge",
		"new": ["wd_21", "wd_22", "wd_23", "wd_24", "wd_25"], "review": ["wd_16", "wd_17"],
		"practice": "mqtrain", "special": "path", "ride": "boat", "check": 4, "scene": "river"},
	{"id": "w6_m06", "world": "mashq_harakat", "chapter": 26, "title": "আইনের শব্দ", "kind": "treasure",
		"new": ["wd_26", "wd_27", "wd_28", "wd_29", "wd_30"], "review": ["wd_21", "wd_22"],
		"practice": "door", "special": "stars", "ride": "car", "check": 4, "scene": "river"},
	{"id": "w6_m07", "world": "mashq_harakat", "chapter": 26, "title": "শব্দের রাস্তা", "kind": "delivery",
		"new": ["wd_31", "wd_32", "wd_33", "wd_34", "wd_35"], "review": ["wd_26", "wd_27"],
		"practice": "road", "special": "mqtrain", "ride": "bike", "check": 4, "scene": "hills"},
	{"id": "w6_m08", "world": "mashq_harakat", "chapter": 26, "title": "কাফের শব্দ", "kind": "festival",
		"new": ["wd_36", "wd_37", "wd_38", "wd_39", "wd_40"], "review": ["wd_31", "wd_32"],
		"practice": "stars", "special": "selfread", "ride": "plane", "check": 5, "scene": "fair", "chapter_end": true},
	# --- 27. শব্দের মেলা ---
	{"id": "w6_m09", "world": "mashq_harakat", "chapter": 27, "title": "পাহাড়ের শব্দ", "kind": "bridge",
		"new": ["wd_41", "wd_42", "wd_43", "wd_44", "wd_45"], "review": ["wd_36", "wd_37"],
		"practice": "mqtrain", "special": "door", "ride": "runner", "check": 4, "scene": "hills"},
	{"id": "w6_m10", "world": "mashq_harakat", "chapter": 27, "title": "শেষ দুই সারির শব্দ", "kind": "treasure",
		"new": ["wd_46", "wd_47", "wd_48", "wd_49", "wd_50", "wd_51", "wd_52", "wd_53", "wd_54"], "review": ["wd_41", "wd_42"],
		"practice": "path", "special": "mqseparate", "ride": "car", "check": 5, "scene": "forest"},
	{"id": "w6_m11", "world": "mashq_harakat", "chapter": 27, "title": "শব্দের মিশ্র অভিযান", "kind": "plane",
		"new": [], "review": ["*"],
		"practice": "road", "special": "balloon", "ride": "plane", "check": 8, "scene": "hills"},
	{"id": "w6_m12", "world": "mashq_harakat", "chapter": 27, "title": "নিজে পড়ার শব্দ-মেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "selfread", "special": "door", "ride": "car", "check": 12, "scene": "fair", "chapter_end": true, "world_end": true},
]

# =============================================================================
# World 7: খাড়া হরকতের মিনার (Qaida lesson 7, pages 11-12: খাড়া যবর,
# খাড়া যের, উল্টা পেশ)
# =============================================================================
# Items "02_ba^khari_fatha" (QaidaBook), in lesson 7's letter order. The
# book: drawn out one alif long, and told apart from lesson 4's marks: the
# chapter "ছোট না টেনে?" puts the two side by side, as the book asks.

const WORLD_KHARI := "khari"
const W7_CHAPTERS: Array[Dictionary] = [
	{"num": 28, "name": "খাড়া যবর", "stage": 1, "scene": "field"},
	{"num": 29, "name": "খাড়া যের", "stage": 2, "scene": "river"},
	{"num": 30, "name": "উল্টা পেশ", "stage": 3, "scene": "hills"},
	{"num": 31, "name": "ছোট না টেনে?", "stage": 4, "scene": "forest"},
	{"num": 32, "name": "মিনারের মেলা", "stage": 5, "scene": "fair"},
]

const W7_MISSIONS: Array[Dictionary] = [
	# --- 28. খাড়া যবর ---
	{"id": "w7_m01", "world": "khari", "chapter": 28, "title": "দাঁড়ানো যবর", "kind": "bridge",
		"new": ["02_ba^khari_fatha", "28_ya^khari_fatha", "10_ra^khari_fatha", "24_mim^khari_fatha", "23_lam^khari_fatha", "26_waw^khari_fatha", "25_nun^khari_fatha"], "review": [],
		"practice": "factory", "special": "fishing", "ride": "runner", "check": 5, "scene": "field"},
	{"id": "w7_m02", "world": "khari", "chapter": 28, "title": "খাড়া যবরের হাট", "kind": "delivery",
		"new": ["27_ha^khari_fatha", "18_ain^khari_fatha", "19_ghain^khari_fatha", "06_hha^khari_fatha", "07_kha^khari_fatha", "03_ta^khari_fatha", "04_tha^khari_fatha"], "review": ["02_ba^khari_fatha", "28_ya^khari_fatha"],
		"practice": "path", "special": "pair", "ride": "car", "check": 5, "scene": "market"},
	{"id": "w7_m03", "world": "khari", "chapter": 28, "title": "খাড়া যবরের বাগান", "kind": "treasure",
		"new": ["05_jim^khari_fatha", "08_dal^khari_fatha", "09_dhal^khari_fatha", "11_zay^khari_fatha", "12_sin^khari_fatha", "13_shin^khari_fatha", "14_sad^khari_fatha"], "review": ["27_ha^khari_fatha", "18_ain^khari_fatha"],
		"practice": "balloon", "special": "missingh", "ride": "bike", "check": 5, "scene": "tea"},
	{"id": "w7_m04", "world": "khari", "chapter": 28, "title": "খাড়া যবরের উৎসব", "kind": "festival",
		"new": ["15_dad^khari_fatha", "16_taa^khari_fatha", "17_zaa^khari_fatha", "20_fa^khari_fatha", "21_qaf^khari_fatha", "22_kaf^khari_fatha", "01_alif^khari_fatha"], "review": ["05_jim^khari_fatha", "08_dal^khari_fatha"],
		"practice": "treasure", "special": "wrongmark", "ride": "boat", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 29. খাড়া যের ---
	{"id": "w7_m05", "world": "khari", "chapter": 29, "title": "নিচে দাঁড়ানো যের", "kind": "bridge",
		"new": ["02_ba^khari_kasra", "28_ya^khari_kasra", "10_ra^khari_kasra", "24_mim^khari_kasra", "23_lam^khari_kasra", "26_waw^khari_kasra", "25_nun^khari_kasra"], "review": ["02_ba^khari_fatha", "28_ya^khari_fatha", "10_ra^khari_fatha"],
		"practice": "factory", "special": "compare", "ride": "boat", "check": 5, "scene": "river"},
	{"id": "w7_m06", "world": "khari", "chapter": 29, "title": "খাড়া যেরের ঝরনা", "kind": "delivery",
		"new": ["27_ha^khari_kasra", "18_ain^khari_kasra", "19_ghain^khari_kasra", "06_hha^khari_kasra", "07_kha^khari_kasra", "03_ta^khari_kasra", "04_tha^khari_kasra"], "review": ["27_ha^khari_fatha", "18_ain^khari_fatha", "19_ghain^khari_fatha", "02_ba^khari_kasra", "28_ya^khari_kasra"],
		"practice": "compare", "special": "path", "ride": "car", "check": 5, "scene": "river"},
	{"id": "w7_m07", "world": "khari", "chapter": 29, "title": "খাড়া যেরের নৌকা", "kind": "treasure",
		"new": ["05_jim^khari_kasra", "08_dal^khari_kasra", "09_dhal^khari_kasra", "11_zay^khari_kasra", "12_sin^khari_kasra", "13_shin^khari_kasra", "14_sad^khari_kasra"], "review": ["05_jim^khari_fatha", "08_dal^khari_fatha", "09_dhal^khari_fatha", "27_ha^khari_kasra", "18_ain^khari_kasra"],
		"practice": "road", "special": "missingh", "ride": "bike", "check": 5, "scene": "hills"},
	{"id": "w7_m08", "world": "khari", "chapter": 29, "title": "খাড়া যেরের উৎসব", "kind": "festival",
		"new": ["15_dad^khari_kasra", "16_taa^khari_kasra", "17_zaa^khari_kasra", "20_fa^khari_kasra", "21_qaf^khari_kasra", "22_kaf^khari_kasra", "01_alif^khari_kasra"], "review": ["15_dad^khari_fatha", "16_taa^khari_fatha", "17_zaa^khari_fatha", "05_jim^khari_kasra", "08_dal^khari_kasra"],
		"practice": "wrongmark", "special": "factory", "ride": "plane", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 30. উল্টা পেশ ---
	{"id": "w7_m09", "world": "khari", "chapter": 30, "title": "মাথায় উল্টা পেশ", "kind": "bridge",
		"new": ["02_ba^ulta_pesh", "28_ya^ulta_pesh", "10_ra^ulta_pesh", "24_mim^ulta_pesh", "23_lam^ulta_pesh", "26_waw^ulta_pesh", "25_nun^ulta_pesh"], "review": ["02_ba^khari_kasra", "28_ya^khari_kasra", "10_ra^khari_kasra"],
		"practice": "factory", "special": "compare", "ride": "runner", "check": 5, "scene": "hills"},
	{"id": "w7_m10", "world": "khari", "chapter": 30, "title": "উল্টা পেশের পাহাড়", "kind": "delivery",
		"new": ["27_ha^ulta_pesh", "18_ain^ulta_pesh", "19_ghain^ulta_pesh", "06_hha^ulta_pesh", "07_kha^ulta_pesh", "03_ta^ulta_pesh", "04_tha^ulta_pesh"], "review": ["27_ha^khari_kasra", "18_ain^khari_kasra", "19_ghain^khari_kasra", "02_ba^ulta_pesh", "28_ya^ulta_pesh"],
		"practice": "compare", "special": "road", "ride": "plane", "check": 5, "scene": "hills"},
	{"id": "w7_m11", "world": "khari", "chapter": 30, "title": "উল্টা পেশের আকাশ", "kind": "treasure",
		"new": ["05_jim^ulta_pesh", "08_dal^ulta_pesh", "09_dhal^ulta_pesh", "11_zay^ulta_pesh", "12_sin^ulta_pesh", "13_shin^ulta_pesh", "14_sad^ulta_pesh"], "review": ["05_jim^khari_kasra", "08_dal^khari_kasra", "09_dhal^khari_kasra", "27_ha^ulta_pesh", "18_ain^ulta_pesh"],
		"practice": "missingh", "special": "balloon", "ride": "boat", "check": 5, "scene": "forest"},
	{"id": "w7_m12", "world": "khari", "chapter": 30, "title": "উল্টা পেশের উৎসব", "kind": "festival",
		"new": ["15_dad^ulta_pesh", "16_taa^ulta_pesh", "17_zaa^ulta_pesh", "20_fa^ulta_pesh", "21_qaf^ulta_pesh", "22_kaf^ulta_pesh", "01_alif^ulta_pesh"], "review": ["15_dad^khari_kasra", "16_taa^khari_kasra", "17_zaa^khari_kasra", "05_jim^ulta_pesh", "08_dal^ulta_pesh"],
		"practice": "wrongmark", "special": "compare", "ride": "car", "check": 6, "scene": "fair", "chapter_end": true},
	# --- 31. ছোট না টেনে? ---
	{"id": "w7_m13", "world": "khari", "chapter": 31, "title": "যবর না খাড়া যবর?", "kind": "bridge",
		"new": [], "review": ["02_ba^fatha", "02_ba^khari_fatha", "28_ya^fatha", "28_ya^khari_fatha", "10_ra^fatha", "10_ra^khari_fatha", "24_mim^fatha", "24_mim^khari_fatha", "23_lam^fatha", "23_lam^khari_fatha", "26_waw^fatha", "26_waw^khari_fatha", "25_nun^fatha", "25_nun^khari_fatha", "27_ha^fatha", "27_ha^khari_fatha", "18_ain^fatha", "18_ain^khari_fatha", "19_ghain^fatha", "19_ghain^khari_fatha", "06_hha^fatha", "06_hha^khari_fatha", "07_kha^fatha", "07_kha^khari_fatha", "03_ta^fatha", "03_ta^khari_fatha", "04_tha^fatha", "04_tha^khari_fatha"],
		"practice": "pair", "special": "compare", "ride": "runner", "check": 6, "scene": "forest"},
	{"id": "w7_m14", "world": "khari", "chapter": 31, "title": "যের না খাড়া যের, পেশ না উল্টা পেশ?", "kind": "delivery",
		"new": [], "review": ["05_jim^kasra", "05_jim^khari_kasra", "08_dal^kasra", "08_dal^khari_kasra", "09_dhal^kasra", "09_dhal^khari_kasra", "11_zay^kasra", "11_zay^khari_kasra", "12_sin^kasra", "12_sin^khari_kasra", "13_shin^kasra", "13_shin^khari_kasra", "14_sad^kasra", "14_sad^khari_kasra", "15_dad^damma", "15_dad^ulta_pesh", "16_taa^damma", "16_taa^ulta_pesh", "17_zaa^damma", "17_zaa^ulta_pesh", "20_fa^damma", "20_fa^ulta_pesh", "21_qaf^damma", "21_qaf^ulta_pesh", "22_kaf^damma", "22_kaf^ulta_pesh", "01_alif^damma", "01_alif^ulta_pesh"],
		"practice": "pair", "special": "road", "ride": "boat", "check": 6, "scene": "river", "chapter_end": true},
	# --- 32. মিনারের মেলা ---
	{"id": "w7_m15", "world": "khari", "chapter": 32, "title": "খাড়া হরকতের মিশ্র অভিযান", "kind": "plane",
		"new": [], "review": ["*"],
		"practice": "road", "special": "balloon", "ride": "plane", "check": 8, "scene": "hills"},
	{"id": "w7_m16", "world": "khari", "chapter": 32, "title": "নিজে পড়ার মিনার-মেলা", "kind": "festival",
		"new": [], "review": ["*"],
		"practice": "selfread", "special": "compare", "ride": "car", "check": 12, "scene": "fair", "chapter_end": true, "world_end": true},
]

const W5_REVISION_TEMPLATE := {
	"id": "revision_w5", "world": "tanween", "chapter": 0, "title": "দোয়েলের তানবীন-রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "compare", "special": "", "ride": "",
	"check": 5, "scene": "hills", "revision": true,
}
const W5_REVISION_ACTIVITIES: Array[String] = ["compare", "pair", "factory", "road", "missingh", "fishing", "balloon", "treasure"]
const W6_REVISION_TEMPLATE := {
	"id": "revision_w6", "world": "mashq_harakat", "chapter": 0, "title": "দোয়েলের শব্দ-রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "door", "special": "", "ride": "",
	"check": 4, "scene": "field", "revision": true,
}
const W6_REVISION_ACTIVITIES: Array[String] = ["door", "path", "road", "mqtrain", "stars", "fishing", "balloon"]
const W7_REVISION_TEMPLATE := {
	"id": "revision_w7", "world": "khari", "chapter": 0, "title": "দোয়েলের মিনার-রিভিশন", "kind": "fireflies",
	"new": [], "review": [], "practice": "compare", "special": "", "ride": "",
	"check": 5, "scene": "forest", "revision": true,
}
const W7_REVISION_ACTIVITIES: Array[String] = ["compare", "pair", "factory", "road", "missingh", "fishing", "balloon", "treasure"]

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
	if StageBook.has(world_id):
		return StageBook.of(world_id).levels()
	match world_id:
		WORLD_JOINED:
			return STAGE2 if stage2_on() else W2_MISSIONS
		WORLD_MURAKKAB:
			return STAGE3
		WORLD_MUQ:
			return W3_MISSIONS
		WORLD_HARAKAT:
			return W4_MISSIONS
		WORLD_TANWEEN:
			return W5_MISSIONS
		WORLD_WORDS:
			return W6_MISSIONS
		WORLD_KHARI:
			return W7_MISSIONS
	return STAGE1 if stage1_on() else MISSIONS


static func chapters_of(world_id: String) -> Array[Dictionary]:
	if StageBook.has(world_id):
		return StageBook.of(world_id).chapters()
	match world_id:
		WORLD_JOINED:
			return W2_CHAPTERS
		WORLD_MURAKKAB:
			return MURAKKAB_CHAPTERS
		WORLD_MUQ:
			return W3_CHAPTERS
		WORLD_HARAKAT:
			return W4_CHAPTERS
		WORLD_TANWEEN:
			return W5_CHAPTERS
		WORLD_WORDS:
			return W6_CHAPTERS
		WORLD_KHARI:
			return W7_CHAPTERS
	return CHAPTERS


## The Worlds that have missions, in order.
const MISSION_WORLDS: Array[String] = ["letters", "joined", "harakat", "tanween", "mashq_harakat", "khari", "muqattaat"]


## Every World's missions, World 1 first.
static func all_mission_lists() -> Array:
	return [STAGE1 if stage1_on() else MISSIONS, STAGE2 if stage2_on() else W2_MISSIONS, W4_MISSIONS, W5_MISSIONS, W6_MISSIONS, W7_MISSIONS, W3_MISSIONS] + ([STAGE3] if stage3_on() else []) + StageBook.later().map(func(one: RefCounted) -> Array: return one.levels())


static func revision_template(world_id: String) -> Dictionary:
	match world_id:
		WORLD_JOINED:
			return W2_REVISION_TEMPLATE
		WORLD_MUQ:
			return W3_REVISION_TEMPLATE
		WORLD_HARAKAT:
			return W4_REVISION_TEMPLATE
		WORLD_TANWEEN:
			return W5_REVISION_TEMPLATE
		WORLD_WORDS:
			return W6_REVISION_TEMPLATE
		WORLD_KHARI:
			return W7_REVISION_TEMPLATE
	return REVISION_TEMPLATE


static func revision_activities(world_id: String) -> Array[String]:
	match world_id:
		WORLD_JOINED:
			return W2_REVISION_ACTIVITIES
		WORLD_MUQ:
			return W3_REVISION_ACTIVITIES
		WORLD_HARAKAT:
			return W4_REVISION_ACTIVITIES
		WORLD_TANWEEN:
			return W5_REVISION_ACTIVITIES
		WORLD_WORDS:
			return W6_REVISION_ACTIVITIES
		WORLD_KHARI:
			return W7_REVISION_ACTIVITIES
	return REVISION_ACTIVITIES


## The World of a mission id ("w2_m03" -> "joined").
static func world_of_id(id: String) -> String:
	var own := StageBook.of_level(id)
	if own:
		return own.world()
	if id.begins_with("w2_") or id.begins_with("s2_") or id == "revision_w2":
		return WORLD_JOINED
	if id.begins_with("s3_"):
		return WORLD_MURAKKAB
	if id.begins_with("w3_") or id == "revision_w3":
		return WORLD_MUQ
	if id.begins_with("w4_") or id == "revision_w4":
		return WORLD_HARAKAT
	if id.begins_with("w5_") or id == "revision_w5":
		return WORLD_TANWEEN
	if id.begins_with("w6_") or id == "revision_w6":
		return WORLD_WORDS
	if id.begins_with("w7_") or id == "revision_w7":
		return WORLD_KHARI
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
	"pair": "দুই ধ্বনির তফাত",
	"signs": "পথের ফলক", "dot_board": "নুকতা বসাও", "sand_trace": "বালিতে লিখি", "three_fish": "পুকুরের তিন মাছ", "three_ghats": "তিন ঘাট",
	"ant_path": "পাথরের পথ", "ant_food": "খাবার পৌঁছে দাও",
	"glow_find": "জোনাকির হরফ", "garden_walk": "বাগানের পথ", "light_trace": "আলো দিয়ে লিখি", "lamps": "আলো জ্বালাও",
	"deck_find": "বাঁশের দুই বন্ধু", "rope_bind": "দড়ি দিয়ে বাঁধি", "bridge_build": "সাঁকো বানাই", "wood_trace": "কাঠে রং করি",
	"families": "হরফের পরিবার", "bridge_cross": "নিজের সাঁকো পার",
	"map_draw": "নকশার পথ আঁকি", "ink_trace": "তুলির টানে হরফ",
	"mango_tags": "আমের ডালে হরফ", "basket_sort": "আমের ঝুড়ি", "leaf_trace": "পাতায় লিখি",
	"kite_letters": "আকাশের দুই হরফ", "kite_fly": "ঘুড়ি ওড়াই", "sky_trace": "আকাশে লিখি",
	"coach_letters": "ট্রেনের বগিতে হরফ", "post_man": "ছোট্ট ডাকপিয়ন", "rail_ways": "রেললাইনের তিন পথ", "window_trace": "কুয়াশার জানালায় লিখি",
	"sweet_letters": "মিষ্টির বয়ামে হরফ", "sweet_make": "মিষ্টির কারিগর", "sweet_shop": "নিজের দোকান", "sugar_trace": "চিনিতে লিখি",
	"flag_letters": "শেষ তিন নিশান", "flag_make": "কাঠের নিশান", "glow_ways": "জোনাকির আলোর পথ", "light_boat": "আলোর নৌকা", "dot_wheel": "নুকতার নাগরদোলা", "dot_works": "নুকতার কারখানা", "cart_ride": "গরুর গাড়ির অভিযান", "fair_lamps": "মেলার বাতি জ্বালাই",
	"boat_ghats": "সঠিক ঘাট", "boat_row": "নিজে নৌকা চালাই", "bamboo_load": "বাঁশ তুলি নৌকায়", "clay_trace": "কাদামাটিতে লিখি",
	"water_leaves": "ভাসমান হরফ", "water_trace": "পানিতে লিখি", "lost_signs": "হারানো ফলক",
}
## Activities a revision can use (a letter comes back in a game where it
## was not found before: recall across activities).
const REVISION_ACTIVITIES: Array[String] = ["detective", "fishing", "treasure", "fruit", "balloon", "hideseek",
	"shop", "train", "nest", "cloud", "rainbow", "home"]
const KIND_NAMES := {
	"bridge": "সাঁকো বানাও", "delivery": "পৌঁছে দাও", "treasure": "গুপ্তধন খোঁজো",
	"fireflies": "জোনাকি জ্বালাও", "plane": "আকাশে ওড়ো", "festival": "উৎসব",
}


## The first two as the stages call them.
const STAGE_INFO := {
	"letters": {"id": "letters", "num": 1, "name": "হরফের রাজ্য", "topic": "২৯টি আরবি হরফ চেনা", "type": "letter", "status": STATUS_PLAYABLE, "color": Color("4C9A3F")},
	"joined": {"id": "joined", "num": 2, "name": "জ্ঞানের নগরী", "topic": "হরফের শুরু, মাঝ ও শেষের রূপ", "type": "joined", "status": STATUS_PLAYABLE, "color": Color("2E86AB")},
}


static func world(id: String) -> Dictionary:
	if StageBook.has(id):
		return StageBook.of(id).info()
	if STAGE_INFO.has(id) and is_stage(id):
		return STAGE_INFO[id]
	for entry in WORLDS:
		if str(entry["id"]) == id:
			return entry
	return MURAKKAB_INFO if id == WORLD_MURAKKAB else {}


static func mission(id: String) -> Dictionary:
	for list: Array in all_mission_lists():
		for entry: Dictionary in list:
			if str(entry["id"]) == id:
				return entry
	for entry in STAGE1 + MISSIONS + STAGE2 + W2_MISSIONS + STAGE3:   # (whichever of the two is not shown now)
		if str(entry["id"]) == id:
			return entry
	return {}


## The mission's place within its own World (0-based), -1 when unknown.
static func mission_index(id: String) -> int:
	for list: Array in all_mission_lists():
		for i in list.size():
			if str(list[i]["id"]) == id:
				return i
	return -1


static func chapter(num: int) -> Dictionary:
	for entry in CHAPTERS + W2_CHAPTERS + W3_CHAPTERS + W4_CHAPTERS + W5_CHAPTERS + W6_CHAPTERS + W7_CHAPTERS + MURAKKAB_CHAPTERS:
		if int(entry["num"]) == num:
			return entry
	for one: RefCounted in StageBook.later():
		for entry: Dictionary in one.chapters():
			if int(entry["num"]) == num:
				return entry
	return {}


static func missions_of_chapter(num: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for list: Array in all_mission_lists():
		for entry: Dictionary in list:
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
	if StageBook.has(id):
		for item_id: String in StageBook.of(id).items():
			var heard: bool = ListenManager.has_letter_audio(item_id)
			out.append({"id": item_id, "type": id, "text": str(ListenManager.get_letter(item_id).get("letter", "")), "audio": "", "verified": true, "has_audio": heard})
		return out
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
		WORLD_TANWEEN:
			for item_id in QaidaBook.tanween_items():
				out.append(_qaida_item(id, item_id))
		WORLD_WORDS:
			for item_id in QaidaBook.word_items():
				out.append(_qaida_item(id, item_id))
		WORLD_KHARI:
			for item_id in QaidaBook.khari_items():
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
	if StageBook.has(id):
		return true
	if not _open_worlds.has(id):      # (files of the game: the same as long as it runs)
		_open_worlds[id] = _look_if_open(id)
	return _open_worlds[id]


static func _look_if_open(id: String) -> bool:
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
	if id == WORLD_MURAKKAB:
		return stage3_on()
	if StageBook.has(id):
		return true
	if is_world_open(id):
		return true
	var info := world(id)
	return QaidaBook.preview_enabled() and str(info.get("status", "")) == STATUS_PLAYABLE \
		and MISSION_WORLDS.has(id)


## A World in preview: playable here, but not for children yet.
static func is_world_preview(id: String) -> bool:
	return is_world_available(id) and not is_world_open(id)
