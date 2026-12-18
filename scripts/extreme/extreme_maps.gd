extends RefCounted
## ExtremeMaps - every Extreme Adventure map in one place (Extreme only: the
## letters game never reads this file), and the theme engine that sets the
## time of day and the weather a run starts in.
##
## A map is a real Bangladeshi place for one ride. Each map has:
##   ride      runner, car, bike, boat or plane
##   scene     the ScenePlace the world is built from (old maps keep the
##             letters game's places; new maps have their own ids, which
##             only Extreme ever builds)
##   name      the full name (shown on the map card and the start sign)
##   short     a short name (chips, records)
##   line      one line under the name on the map card
##   track     how the road runs here: set pieces (tunnel / bridge weights),
##             how often they come, how long they are, how high the hills
##             and how sharp the turns
##   blocks    the obstacles that belong here (ExtremeSpawner picks from
##             them, so every map has its own obstacles, not a recolour)
##   accent    the map card colour
##
## The ids of the maps that came before (village, sundarbans, marine_drive,
## village_road, tea_garden, guava_canal, haor) are kept, so a saved choice
## and saved records still point to the same map. Phase 2 rebuilt the
## runner's village (now the village fair) and Sundarbans and the bike's
## tea garden as Extreme-only places of their own, and the bike's village
## road became the paddy field path (RENAMED keeps a saved choice).
## Phase 3 added four car maps (Bandarban, Dhaka, the Sajek road, Kuakata)
## and three boat maps (Kaptai lake, Jaflong, the firefly river), and
## rebuilt the boat's guava canal as Extreme's own floating guava market
## (same id, so a saved choice still opens it).
## Phase 4 added five plane maps (the Padma and Meghna, over the Sundarbans,
## the Bay of Bengal, the storm sky, Dhaka at night), each with its own sky
## kit (the obstacles the plane rows use there), and six seasonal and
## festival themes (spring, autumn, winter, monsoon, Ramadan, Eid).

const RIDES: Array[String] = ["runner", "car", "bike", "boat", "plane"]

## The plane flies at one of three heights (low, middle, high): the world y
## of each. The lowest is well above the cloud sea, the highest still under
## the camera's view of the next rows.
const PLANE_ALTS: Array[float] = [1.5, 3.9, 6.3]

const MAPS := {
	# --- Runner ---------------------------------------------------------------
	"village": {"ride": "runner", "scene": "mela", "name": "গ্রামের মেলা", "short": "গ্রামের মেলা",
		"line": "রঙিন দোকান, বাতির মালা আর নাগরদোলা", "accent": Color("E0574A"),
		"track": {"piece_chance": 0.2, "pieces": {"bridge": 1.0}, "hill": 0.5, "turn": 1.1},
		"blocks": ["fair_stall", "wood_cart", "haystack", "fair_bench", "fence"]},
	"sundarbans": {"ride": "runner", "scene": "sundarbans_trail", "name": "সুন্দরবন অভিযান", "short": "সুন্দরবন",
		"line": "কাদার পথ, শ্বাসমূল আর কাঠের সাঁকো", "accent": Color("2F8A5B"),
		"track": {"piece_chance": 0.4, "pieces": {"bridge": 1.0}, "piece_len": Vector2(60.0, 120.0), "hill": 0.3, "turn": 0.9},
		"blocks": ["mangrove_log", "big_log", "mangrove_log", "hill_rock", "log_stack"]},
	"mustard": {"ride": "runner", "scene": "mustard", "name": "সরিষার রাজ্য", "short": "সরিষার রাজ্য",
		"line": "হলুদ সরিষাক্ষেত, খড়ের গাদা আর কাঠের গাড়ি", "accent": Color("F2C230"),
		"track": {"piece_chance": 0.25, "pieces": {"bridge": 1.0}, "hill": 0.6, "turn": 1.1},
		"blocks": ["haystack", "log_stack", "wood_cart", "rock", "fence"]},
	"mahasthangarh": {"ride": "runner", "scene": "mahasthangarh", "name": "মহাস্থানগড় অভিযান", "short": "মহাস্থানগড়",
		"line": "হাজার বছরের পুরোনো ইটের দুর্গের ধ্বংসাবশেষ", "accent": Color("C46A3A"),
		"track": {"piece_chance": 0.45, "pieces": {"tunnel": 1.0}, "piece_len": Vector2(60.0, 110.0), "hill": 1.3, "turn": 0.95},
		"blocks": ["brick_wall", "brick_pile", "fallen_pillar", "boulder", "ruin_block"]},
	"madhabkunda": {"ride": "runner", "scene": "madhabkunda", "name": "মাধবকুণ্ড ঝরনা", "short": "মাধবকুণ্ড",
		"line": "পাথুরে খাদ, উঁচু ঝরনা আর পাহাড়ি বন", "accent": Color("3FA7C9"),
		"track": {"piece_chance": 0.35, "pieces": {"bridge": 0.7, "tunnel": 0.3}, "piece_len": Vector2(50.0, 100.0), "hill": 1.5, "turn": 0.85},
		"blocks": ["boulder", "hill_rock", "big_log", "landslide", "boulder"]},
	"firefly_village": {"ride": "runner", "scene": "firefly", "name": "জোনাকির গ্রাম", "short": "জোনাকির গ্রাম",
		"line": "রাতের গ্রাম, পুকুর, লণ্ঠন আর জোনাকি", "accent": Color("C6E04A"), "theme": "night",
		"track": {"piece_chance": 0.2, "pieces": {"bridge": 1.0}, "hill": 0.5, "turn": 1.0},
		"blocks": ["haystack", "wood_cart", "log_stack", "fence", "haystack"]},
	# --- Car ------------------------------------------------------------------
	"marine_drive": {"ride": "car", "scene": "beach", "name": "কক্সবাজারের মেরিন ড্রাইভ", "short": "মেরিন ড্রাইভ",
		"line": "এক পাশে সাগর, অন্য পাশে পাহাড়", "accent": Color("2E9BD6"), "old": true},
	"village_road": {"ride": "car", "scene": "village", "name": "গ্রামের মেঠোপথ", "short": "গ্রামের পথ",
		"line": "গ্রামের সরু রাস্তা, রিকশা আর ভ্যান", "accent": Color("8BAA3C"), "old": true},
	"padma_bridge": {"ride": "car", "scene": "padma", "name": "পদ্মা সেতু", "short": "পদ্মা সেতু",
		"line": "নদীর ওপর লম্বা সেতু, বাতাস আর ট্রাক", "accent": Color("3D7BD9"), "paved": true,
		"track": {"piece_chance": 1.0, "pieces": {"bridge": 1.0}, "piece_len": Vector2(380.0, 620.0), "hill": 0.15, "turn": 1.6},
		"blocks": ["truck", "traffic", "barrier_wall", "cones", "truck"]},
	"karnaphuli_tunnel": {"ride": "car", "scene": "karnaphuli", "name": "কর্ণফুলী টানেল", "short": "কর্ণফুলী টানেল",
		"line": "নদীর নিচে লম্বা টানেল, বন্দরের ক্রেন", "accent": Color("E08A2E"), "paved": true,
		"track": {"piece_chance": 1.0, "pieces": {"tunnel": 1.0}, "piece_len": Vector2(320.0, 520.0), "hill": 0.5, "turn": 1.3},
		"blocks": ["truck", "traffic", "barrier_wall", "cones", "traffic"]},
	"bandarban": {"ride": "car", "scene": "bandarban", "name": "বান্দরবানের পাহাড়ি পথ", "short": "বান্দরবান",
		"line": "উঁচু-নিচু আঁকাবাঁকা পথ, নিচে সাঙ্গু নদী", "accent": Color("3E9E5A"), "paved": true,
		"track": {"piece_chance": 0.3, "pieces": {"bridge": 0.6, "tunnel": 0.4}, "piece_len": Vector2(70.0, 130.0), "hill": 2.2, "turn": 0.7},
		"blocks": ["landslide", "hill_rock", "truck", "boulder", "bamboo_clump"]},
	"dhaka_city": {"ride": "car", "scene": "dhaka", "name": "ঢাকার রাজপথ", "short": "ঢাকা শহর",
		"line": "দালানের সারি, ফ্লাইওভার, বাস আর রিকশা", "accent": Color("E5533D"), "paved": true,
		"track": {"piece_chance": 0.45, "pieces": {"bridge": 0.5, "tunnel": 0.5}, "piece_len": Vector2(110.0, 200.0), "hill": 0.3, "turn": 1.4},
		"blocks": ["bus", "rickshaw", "traffic", "cones", "barrier_wall", "bus"]},
	"sajek_road": {"ride": "car", "scene": "sajek_road", "name": "সাজেকের মেঘের পথ", "short": "সাজেক রোড",
		"line": "পাহাড়ের চূড়ায় পথ, দুপাশে মেঘের সাগর", "accent": Color("8FB8E8"), "paved": true,
		"track": {"piece_chance": 0.2, "pieces": {"bridge": 1.0}, "piece_len": Vector2(60.0, 110.0), "hill": 2.0, "turn": 0.75},
		"blocks": ["landslide", "pine_log", "traffic", "cones", "boulder"]},
	"kuakata": {"ride": "car", "scene": "kuakata", "name": "কুয়াকাটার সৈকত পথ", "short": "কুয়াকাটা",
		"line": "সাগরপাড়ের সোজা পথ, ঝাউবন আর সূর্যাস্ত", "accent": Color("F29B38"), "paved": true, "theme": "golden",
		"track": {"piece_chance": 0.1, "pieces": {"bridge": 1.0}, "hill": 0.1, "turn": 1.5},
		"blocks": ["traffic", "palm_fallen", "rickshaw", "barrier_wall", "traffic"]},
	# --- Bike -----------------------------------------------------------------
	"tea_garden": {"ride": "bike", "scene": "tea_estate", "name": "শ্রীমঙ্গলের চা বাগান", "short": "চা বাগান",
		"line": "ঢালু টিলায় চা গাছের সারি আর ছায়াগাছ", "accent": Color("4FA34B"),
		"track": {"piece_chance": 0.15, "pieces": {"bridge": 1.0}, "hill": 1.6, "turn": 0.9},
		"blocks": ["tea_hedge", "rock", "wood_cart", "log_stack", "hill_rock"]},
	"paddy_path": {"ride": "bike", "scene": "paddy", "name": "ধানক্ষেতের আল পথ", "short": "ধানক্ষেতের পথ",
		"line": "সবুজ ধানক্ষেত, খড়ের গাদা আর তালগাছ", "accent": Color("8BAA3C"),
		"track": {"piece_chance": 0.2, "pieces": {"bridge": 1.0}, "hill": 0.4, "turn": 1.2},
		"blocks": ["haystack", "wood_cart", "fence", "log_stack", "haystack"]},
	"bamboo_forest": {"ride": "bike", "scene": "bamboo", "name": "বাঁশবনের পথ", "short": "বাঁশবন",
		"line": "ঘন বাঁশঝাড়, পড়ে থাকা বাঁশ আর ছায়া", "accent": Color("6DBE45"),
		"track": {"piece_chance": 0.25, "pieces": {"tunnel": 0.5, "bridge": 0.5}, "piece_len": Vector2(60.0, 110.0), "hill": 0.9, "turn": 0.8},
		"blocks": ["bamboo_clump", "bamboo_fallen", "big_log", "bamboo_clump", "rock"]},
	"nilgiri": {"ride": "bike", "scene": "nilgiri", "name": "নীলগিরি অফরোড", "short": "নীলগিরি",
		"line": "মেঘের ওপরের পাহাড়ি কাঁচা পথ, পাইন আর খাদ", "accent": Color("5C8FD6"),
		"track": {"piece_chance": 0.3, "pieces": {"bridge": 0.6, "tunnel": 0.4}, "hill": 2.3, "turn": 0.75},
		"blocks": ["landslide", "hill_rock", "pine_log", "boulder", "landslide"]},
	"madhupur": {"ride": "bike", "scene": "madhupur", "name": "মধুপুরের আনারস বাগান", "short": "আনারস বাগান",
		"line": "শাল বন আর আনারসের সারি", "accent": Color("D9A23A"),
		"track": {"piece_chance": 0.2, "pieces": {"bridge": 1.0}, "hill": 0.9, "turn": 1.0},
		"blocks": ["pineapple_pile", "big_log", "rock", "wood_cart", "log_stack"]},
	"kaptai": {"ride": "bike", "scene": "kaptai", "name": "কাপ্তাই লেকের পাহাড়ি পথ", "short": "কাপ্তাই লেক",
		"line": "এক পাশে নীল লেক, অন্য পাশে খাড়া পাহাড়", "accent": Color("2BB0B8"),
		"track": {"piece_chance": 0.4, "pieces": {"bridge": 0.6, "tunnel": 0.4}, "hill": 1.8, "turn": 0.8},
		"blocks": ["hill_rock", "rock", "bamboo_clump", "landslide", "traffic"]},
	# --- Boat -----------------------------------------------------------------
	"guava_canal": {"ride": "boat", "scene": "guava_market", "name": "পেয়ারার ভাসমান বাজার", "short": "ভাসমান বাজার",
		"line": "খালে পেয়ারা বোঝাই নৌকা, ঘাট আর বাগান", "accent": Color("7CB342"), "water": true,
		"track": {"piece_chance": 0.35, "pieces": {"bridge": 1.0}, "piece_len": Vector2(40.0, 80.0), "hill": 0.0, "turn": 0.8},
		"blocks": ["guava_boat", "dinghy", "float_log", "guava_boat", "boat"]},
	"haor": {"ride": "boat", "scene": "haor", "name": "সুনামগঞ্জের টাঙ্গুয়ার হাওর", "short": "টাঙ্গুয়ার হাওর",
		"line": "বিশাল পানি, হিজল গাছ আর নীল পাহাড়", "accent": Color("3E8FC2"), "old": true},
	"sundarbans_canal": {"ride": "boat", "scene": "sundarbans_canal", "name": "সুন্দরবনের খাল", "short": "সুন্দরবনের খাল",
		"line": "ম্যানগ্রোভের শ্বাসমূল, ঘোলা জোয়ারের পানি", "accent": Color("3C7A4E"), "water": true,
		"track": {"piece_chance": 0.15, "pieces": {"bridge": 1.0}, "hill": 0.0, "turn": 0.85},
		"blocks": ["float_tree", "float_log", "float_tree", "boat", "water_rock"]},
	"st_martin": {"ride": "boat", "scene": "st_martin", "name": "সেন্ট মার্টিন", "short": "সেন্ট মার্টিন",
		"line": "নীল সাগর, প্রবাল পাথর আর নারকেল গাছ", "accent": Color("1FC3D6"), "water": true,
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 0.0, "turn": 1.3},
		"blocks": ["coral_rock", "dinghy", "boat", "coral_rock", "water_rock"]},
	"kaptai_lake": {"ride": "boat", "scene": "kaptai_lake", "name": "কাপ্তাই লেক", "short": "কাপ্তাই লেক",
		"line": "নীল লেক, সবুজ দ্বীপ, হাউসবোট আর ঝুলন্ত সেতু", "accent": Color("2BB0B8"), "water": true,
		"track": {"piece_chance": 0.35, "pieces": {"bridge": 1.0}, "piece_len": Vector2(70.0, 110.0), "hill": 0.0, "turn": 1.2},
		"blocks": ["water_rock", "houseboat", "float_tree", "float_log", "dinghy"]},
	"jaflong": {"ride": "boat", "scene": "jaflong", "name": "জাফলংয়ের স্বচ্ছ নদী", "short": "জাফলং",
		"line": "স্বচ্ছ সবুজ পানি, পাথরের চর আর দূরের পাহাড়", "accent": Color("37C2A4"), "water": true,
		"track": {"piece_chance": 0.3, "pieces": {"bridge": 1.0}, "piece_len": Vector2(70.0, 100.0), "hill": 0.0, "turn": 1.0},
		"blocks": ["stone_pile", "stone_boat", "water_rock", "stone_pile", "dinghy"]},
	"firefly_river": {"ride": "boat", "scene": "firefly_river", "name": "জোনাকির নদী", "short": "জোনাকির নদী",
		"line": "রাতের নদী, লণ্ঠনের নৌকা আর জোনাকি", "accent": Color("C6E04A"), "water": true, "theme": "night",
		"track": {"piece_chance": 0.35, "pieces": {"bridge": 1.0}, "piece_len": Vector2(70.0, 110.0), "hill": 0.0, "turn": 1.0},
		"blocks": ["float_log", "lantern_boat", "float_tree", "lantern_boat", "water_rock"]},
	# --- Plane ----------------------------------------------------------------
	"sajek_sky": {"ride": "plane", "scene": "sajek", "name": "সাজেকের আকাশ", "short": "সাজেকের আকাশ",
		"line": "মেঘের ওপর দিয়ে পাহাড়ের চূড়া পেরিয়ে", "accent": Color("7FB8FF"), "sky": true,
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 1.2, "turn": 1.2},
		"blocks": ["balloon", "cloud_wall", "peak", "kite"]},
	"padma_sky": {"ride": "plane", "scene": "sky_padma", "name": "পদ্মা-মেঘনার আকাশ", "short": "পদ্মা-মেঘনা",
		"line": "নদীর ওপর দিয়ে, পালতোলা নৌকা আর চর পেরিয়ে", "accent": Color("4FC3C9"), "sky": true,
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 0.5, "turn": 1.5},
		"sky_kit": {"small": "gull_flock", "top": "kite", "wall": "cloud_wall", "low": "sail_low", "mid": "sail_mid", "tower": "cloud_tower"},
		"blocks": ["gull_flock", "kite", "sail_low", "cloud_wall"]},
	"sundarbans_sky": {"ride": "plane", "scene": "sky_sundarbans", "name": "সুন্দরবনের ওপর দিয়ে", "short": "সুন্দরবন",
		"line": "ম্যানগ্রোভের মাথা ছুঁয়ে, ঈগলের পাশ কাটিয়ে", "accent": Color("4FA36B"), "sky": true,
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 0.4, "turn": 1.2},
		"sky_kit": {"small": "eagle", "top": "eagle", "wall": "mist_wall", "low": "mangrove_low", "mid": "mangrove_mid", "tower": "cloud_tower"},
		"blocks": ["eagle", "mangrove_low", "mist_wall"]},
	"bay_sky": {"ride": "plane", "scene": "sky_bay", "name": "বঙ্গোপসাগরের ওপর", "short": "বঙ্গোপসাগর",
		"line": "নীল সাগর, জাহাজের মাস্তুল আর গাঙচিলের ঝাঁক", "accent": Color("2E9BD6"), "sky": true,
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 0.6, "turn": 1.6},
		"sky_kit": {"small": "gull_flock", "top": "gull_flock", "wall": "cloud_wall", "low": "ship_low", "mid": "ship_mid", "tower": "cloud_tower"},
		"blocks": ["gull_flock", "ship_low", "cloud_wall"]},
	"storm_sky": {"ride": "plane", "scene": "sky_storm", "name": "ঝড়ের আকাশ", "short": "ঝড়ের আকাশ",
		"line": "কালো মেঘ, বিদ্যুৎ আর দমকা হাওয়ার ভেতর দিয়ে", "accent": Color("7A7FC0"), "sky": true, "theme": "monsoon",
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 1.4, "turn": 1.0},
		"sky_kit": {"small": "storm_puff", "top": "storm_puff", "wall": "storm_wall", "low": "storm_peak_low", "mid": "storm_peak_mid", "tower": "cloud_tower"},
		"blocks": ["storm_puff", "storm_wall", "storm_peak_low"]},
	"dhaka_night_sky": {"ride": "plane", "scene": "sky_dhaka", "name": "ঢাকার রাতের আকাশ", "short": "ঢাকার রাত",
		"line": "আলো জ্বলা ছাদের ওপর দিয়ে, ফানুস আর ঘুড়ির ফাঁকে", "accent": Color("FFB547"), "sky": true, "theme": "night",
		"track": {"piece_chance": 0.0, "pieces": {}, "hill": 0.3, "turn": 1.3},
		"sky_kit": {"small": "sky_lantern", "top": "kite", "wall": "cloud_wall", "low": "roof_low", "mid": "roof_mid", "tower": "tower_block"},
		"blocks": ["sky_lantern", "kite", "roof_low", "tower_block"]},
}

## The plane's obstacles by role, for the maps that don't name their own:
## small (one cell), top (the top height), wall (a whole height), low and
## mid (rising from below to the low or the middle height), tower (every
## height of one lane).
const SKY_KIT := {"small": "balloon", "top": "kite", "wall": "cloud_wall", "low": "peak_low", "mid": "peak_mid", "tower": "cloud_tower"}
## The scenes the plane flies over (no road: the ground is far below).
const SKY_SCENES: Array[String] = ["sajek", "sky_padma", "sky_sundarbans", "sky_bay", "sky_storm", "sky_dhaka"]

## The maps of each ride, in the order the map cards show them (the old
## maps first, so a returning player finds their map where it was).
const RIDE_MAPS := {
	"runner": ["village", "sundarbans", "mustard", "mahasthangarh", "madhabkunda", "firefly_village"],
	"car": ["marine_drive", "village_road", "padma_bridge", "karnaphuli_tunnel", "bandarban", "dhaka_city", "sajek_road", "kuakata"],
	"bike": ["tea_garden", "paddy_path", "madhupur", "kaptai", "bamboo_forest", "nilgiri"],
	"boat": ["haor", "guava_canal", "sundarbans_canal", "st_martin", "kaptai_lake", "jaflong", "firefly_river"],
	"plane": ["sajek_sky", "padma_sky", "sundarbans_sky", "bay_sky", "storm_sky", "dhaka_night_sky"],
}

## The new ScenePlace ids (only Extreme builds these places).
const NEW_SCENES: Array[String] = ["mustard", "mahasthangarh", "padma", "karnaphuli", "madhupur", "kaptai", "sundarbans_canal", "st_martin", "sajek",
	"mela", "sundarbans_trail", "madhabkunda", "firefly", "tea_estate", "paddy", "bamboo", "nilgiri",
	"bandarban", "dhaka", "sajek_road", "kuakata", "guava_market", "kaptai_lake", "jaflong", "firefly_river",
	"sky_padma", "sky_sundarbans", "sky_bay", "sky_storm", "sky_dhaka"]

## Saved map ids that a later phase replaced, per ride (old -> new), so a
## saved choice still opens the map that took its place.
const RENAMED := {"bike": {"village_road": "paddy_path"}}
const WATER_SCENES: Array[String] = ["sundarbans_canal", "st_martin", "guava_market", "kaptai_lake", "jaflong", "firefly_river"]

# =============================================================================
# Themes
# =============================================================================

## auto: the sky changes on its own over the run (noon, sunset, rain, storm,
## fog, night), as before. The other themes set how the run starts and what
## the weather turns into as it gets harder.
## Phase 4's seasons and festivals: spring (red shimul petals, a
## kalboishakhi storm late in the run), autumn (a clear blue sky, white kash
## fluff), winter (a thick morning fog that lifts and comes back), monsoon
## (rain from the start), Ramadan (iftar dusk into night, a crescent moon,
## lanterns) and Eid (a clear night, the moon, fireworks).
const THEMES: Array[String] = ["auto", "morning", "golden", "night", "rain", "fog",
	"spring", "autumn", "winter", "monsoon", "ramadan", "eid"]
const THEME_NAMES := {
	"auto": "দিন থেকে রাত", "morning": "সকাল", "golden": "সোনালি বিকেল",
	"night": "রাত", "rain": "বৃষ্টি", "fog": "কুয়াশা",
	"spring": "বসন্ত", "autumn": "শরৎ", "winter": "শীত", "monsoon": "বর্ষা",
	"ramadan": "রমজান", "eid": "ঈদ",
}
## Short names for the small theme chips.
const THEME_SHORT := {
	"auto": "দিন-রাত", "morning": "সকাল", "golden": "বিকেল", "night": "রাত", "rain": "বৃষ্টি", "fog": "কুয়াশা",
	"spring": "বসন্ত", "autumn": "শরৎ", "winter": "শীত", "monsoon": "বর্ষা", "ramadan": "রমজান", "eid": "ঈদ",
}
const THEME_COLORS := {
	"auto": Color("FF8A3D"), "morning": Color("FFD27A"), "golden": Color("FFB03A"),
	"night": Color("6E7BFF"), "rain": Color("5FA8E8"), "fog": Color("B9C3CC"),
	"spring": Color("FF6F7D"), "autumn": Color("8FD3FF"), "winter": Color("D4E4F0"),
	"monsoon": Color("3F86C8"), "ramadan": Color("A08CFF"), "eid": Color("FFD24A"),
}
const KEY_THEME := "extreme_theme_%s"

## A test can pin a map for one run without saving it.
static var override_map: String = ""


static func info(map_id: String) -> Dictionary:
	return MAPS.get(map_id, {})


static func exists(map_id: String) -> bool:
	return MAPS.has(map_id)


static func maps_for(ride: String) -> Array:
	return RIDE_MAPS.get(ride, [])


static func ride_of(map_id: String) -> String:
	return str(info(map_id).get("ride", ""))


static func scene_of(map_id: String) -> String:
	return str(info(map_id).get("scene", ""))


static func name_of(map_id: String, short: bool = false) -> String:
	return str(info(map_id).get("short" if short else "name", ""))


static func is_new_scene(scene: String) -> bool:
	return NEW_SCENES.has(scene)


static func is_water_scene(scene: String) -> bool:
	return WATER_SCENES.has(scene)


## The water (Padma, Sundarbans, the Bay) and the street (Dhaka) under
## the Phase 4 sky maps, from the plane's ground (y = 0).
const SKY_WATER_Y := -1.2
const SKY_STREET_Y := -7.0


static func is_sky_scene(scene: String) -> bool:
	return SKY_SCENES.has(scene)


## The plane obstacle a map uses for a role (small, top, wall, low, mid,
## tower); the Sajek kit where the map names none.
static func sky_prop(map_id: String, role: String) -> String:
	var own: Dictionary = info(map_id).get("sky_kit", {})
	return str(own.get(role, SKY_KIT.get(role, "balloon")))


## The map an Extreme run plays now (the chosen ride's chosen map).
static func current() -> String:
	if exists(override_map):
		return override_map
	var em: GDScript = load("res://scripts/extreme/extreme_mode.gd")
	return str(em.call("get_place", str(em.call("current_ride"))))


static func current_info() -> Dictionary:
	return info(current())


## Track rules of a map: {piece_chance, pieces {kind: weight}, piece_len,
## hill (scale of the hill heights), turn (scale of the turn radius)}.
static func track_rules(map_id: String) -> Dictionary:
	var rules: Dictionary = {"piece_chance": 0.55, "pieces": {}, "piece_len": Vector2(90.0, 160.0), "hill": 1.0, "turn": 1.0}
	var own: Dictionary = info(map_id).get("track", {})
	rules.merge(own, true)
	return rules


static func blocks(map_id: String) -> Array:
	return info(map_id).get("blocks", [])


## A map's own starting theme (the firefly village starts at night).
static func default_theme(map_id: String) -> String:
	var own := str(info(map_id).get("theme", "auto"))
	return own if THEMES.has(own) else "auto"


static func get_theme(map_id: String) -> String:
	var fallback := default_theme(map_id)
	var theme := str(SaveManager.get_setting(KEY_THEME % map_id, fallback))
	return theme if THEMES.has(theme) else fallback


static func set_theme(map_id: String, theme: String) -> void:
	if THEMES.has(theme) and exists(map_id):
		SaveManager.set_setting(KEY_THEME % map_id, theme)


## A test can pin a theme for one run.
static var override_theme: String = ""


static func current_theme() -> String:
	if THEMES.has(override_theme):
		return override_theme
	return get_theme(current())


# =============================================================================
# Theme engine: curve time ct -> weather, fog, daylight
# =============================================================================
# daylight: -1 morning, 0 noon, 1 sunset (golden), 2 night.
# Every theme still gets harder to see as the run goes on (that is part of
# the difficulty), but each in its own way: a morning turns into a shower,
# a golden afternoon into a storm at dusk, a night into a stormy night, rain
# into a storm, fog into thick fog with rain.

static func theme_weather(theme: String, ct: float) -> String:
	match theme:
		"morning":
			if ct < 110.0:
				return "sun"
			return "rain" if fmod(ct - 110.0, 90.0) < 45.0 else "sun"
		"golden":
			if ct < 95.0:
				return "sun"
			if ct < 150.0:
				return "rain"
			return "storm" if fmod(ct - 150.0, 70.0) < 40.0 else "rain"
		"night":
			if ct < 90.0:
				return "sun"
			return "storm" if fmod(ct - 90.0, 80.0) < 45.0 else "rain"
		"rain":
			if ct < 80.0:
				return "rain"
			return "storm" if fmod(ct - 80.0, 70.0) < 40.0 else "rain"
		"fog":
			if ct < 100.0:
				return "sun"
			return "rain" if fmod(ct - 100.0, 70.0) < 40.0 else "sun"
		"spring":
			# A clear spring day, then the kalboishakhi: a sudden storm.
			if ct < 130.0:
				return "sun"
			return "storm" if fmod(ct - 130.0, 80.0) < 45.0 else "rain"
		"autumn":
			if ct < 150.0:
				return "sun"
			return "rain" if fmod(ct - 150.0, 90.0) < 35.0 else "sun"
		"winter":
			# Dry: the fog is winter's danger.
			return "sun"
		"monsoon":
			if ct < 50.0:
				return "rain"
			return "storm" if fmod(ct - 50.0, 60.0) < 35.0 else "rain"
		"ramadan":
			if ct < 160.0:
				return "sun"
			return "rain" if fmod(ct - 160.0, 80.0) < 40.0 else "sun"
		"eid":
			if ct < 170.0:
				return "sun"
			return "rain" if fmod(ct - 170.0, 90.0) < 35.0 else "sun"
	return ""


static func theme_fog(theme: String, ct: float) -> float:
	match theme:
		"morning":
			# A thin morning mist that lifts, then comes back with the shower.
			if ct < 30.0:
				return 0.35 * (1.0 - ct / 30.0)
			return 0.0 if ct < 110.0 else 0.3
		"golden":
			return 0.0 if ct < 150.0 else 0.4
		"night":
			return 0.0 if ct < 120.0 else 0.35
		"rain":
			return clampf((ct - 40.0) / 40.0, 0.0, 1.0) * 0.5
		"fog":
			return clampf(0.55 + ct / 200.0, 0.0, 1.0)
		"spring":
			return 0.0 if ct < 130.0 else 0.25
		"autumn":
			return 0.0 if ct < 150.0 else 0.2
		"winter":
			# Thick at dawn, lifting by the first minute, thickening again.
			if ct < 60.0:
				return lerpf(0.75, 0.3, ct / 60.0)
			return clampf(0.3 + (ct - 60.0) / 220.0, 0.0, 0.75)
		"monsoon":
			return clampf(0.3 + ct / 300.0, 0.0, 0.6)
		"ramadan":
			return 0.0 if ct < 160.0 else 0.25
		"eid":
			return 0.0 if ct < 170.0 else 0.2
	return -1.0


static func theme_daylight(theme: String, ct: float) -> float:
	match theme:
		"morning":
			# Morning light warms into noon over the first two minutes.
			return lerpf(-1.0, -0.2, clampf(ct / 120.0, 0.0, 1.0))
		"golden":
			return lerpf(0.75, 1.15, clampf(ct / 180.0, 0.0, 1.0))
		"night":
			return 2.0
		"rain":
			return lerpf(0.3, 1.2, clampf(ct / 200.0, 0.0, 1.0))
		"fog":
			return lerpf(-0.6, 0.4, clampf(ct / 160.0, 0.0, 1.0))
		"spring":
			return lerpf(-0.3, 0.7, clampf(ct / 200.0, 0.0, 1.0))
		"autumn":
			return lerpf(-0.2, 0.6, clampf(ct / 200.0, 0.0, 1.0))
		"winter":
			return lerpf(-1.0, -0.3, clampf(ct / 160.0, 0.0, 1.0))
		"monsoon":
			return lerpf(0.2, 0.9, clampf(ct / 200.0, 0.0, 1.0))
		"ramadan":
			# Iftar: the sun just down, the sky deepening into night.
			return lerpf(1.0, 2.0, clampf(ct / 100.0, 0.0, 1.0))
		"eid":
			return 2.0
	return -9.0


## The sky presets a seasonal or festival theme is drawn with, for daylight
## d: [from, to, mix] for EnvironmentEffects.apply_time_mix, or [] where the
## theme uses the plain morning / noon / evening / night presets.
static func theme_sky(theme: String, d: float) -> Array:
	match theme:
		"spring":
			return ["spring_day", "evening", clampf(d - 0.2, 0.0, 1.0)]
		"autumn":
			return ["autumn_day", "evening", clampf(d - 0.3, 0.0, 1.0)]
		"winter":
			return ["winter_dawn", "winter_day", clampf(d + 1.0, 0.0, 1.0)]
		"monsoon":
			return ["monsoon_day", "evening", clampf(d - 0.4, 0.0, 1.0) * 0.6]
		"ramadan":
			return ["iftar", "night", clampf(d - 1.0, 0.0, 1.0)]
		"eid":
			return ["eid_night", "eid_night", 1.0]
	return []
