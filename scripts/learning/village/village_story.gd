extends RefCounted
## VillageStory - the 17 missions of World 1 told as one story of the
## child's village. Each mission the child passes changes the village for
## good: the bridge they built stands over the canal and villagers cross it,
## the shop opens, the station gets its little train, and so on. The village
## (VillageWorld) builds whatever has been earned; the mission's end card
## tells the child what changed and the village lets them play with it.
##
## Each entry: [reward id, missions passed, Bangla name, what happened,
## the 2D picture its card shows]. Reward ids that existed before keep their
## names, so old saves keep everything they had.

const STORY: Array = [
	["m_bridge", 1, "বাঁশের সাঁকো", "খালের ভাঙা সাঁকোটা আবার তৈরি হলো, গ্রামের মানুষ এখন পার হতে পারে", "bamboo_bridge"],
	["m_nest", 2, "দোয়েলের বাসা", "আমগাছে দোয়েলের নতুন বাসা, ছানারা কিচিরমিচির করছে", "bird_house"],
	["m_pond", 3, "পুকুরে মাছ আর হাঁস", "পুকুরে মাছ এল, হাঁসেরা সাঁতার কাটছে", "duck"],
	["m_treasure", 4, "গুপ্তধনের কলস", "হারানো গুপ্তধনের কলস খুঁজে পাওয়া গেছে", "pot"],
	["m_house", 5, "নিজের ছোট বাড়ি", "তোমার নিজের ছোট্ট বাড়ি তৈরি হলো", "village_house"],
	["m_shop", 6, "গ্রামের দোকান", "গ্রামে একটা ছোট দোকান চালু হলো", "hut"],
	["m_ghat", 7, "নদীর ঘাট", "ঘাট তৈরি হলো, নৌকা বাঁধা আছে", "boat"],
	["m_orchard", 8, "ফলের বাগান", "আম আর কাঁঠালের বাগান লাগানো হলো", "mango_tree"],
	["m_station", 9, "গ্রামের রেলস্টেশন", "ছোট রেলস্টেশন চালু হলো, ট্রেন আসা-যাওয়া করে", "story_train"],
	["m_playground", 10, "খেলার মাঠ", "দোলনা আর স্লিপের খেলার মাঠ তৈরি হলো", "swing"],
	["m_repair", 11, "ঝড়ের পর মেরামত", "ঝড়ের পর গ্রাম মেরামত হলো: নতুন বেড়া, শক্ত চাল", "fence"],
	["m_lamps", 12, "আলোকিত পথ", "গ্রামের পথে বাতি জ্বলে, রাতেও পথ দেখা যায়", "lantern_post"],
	["m_island", 13, "ছোট্ট দ্বীপ", "পুকুরের মাঝে একটা ছোট্ট দ্বীপ পাওয়া গেছে", "palm_tree"],
	["m_garden", 14, "ফুলের বাগান", "রঙিন ফুলের বাগান সাজানো হলো, প্রজাপতি উড়ছে", "flower_garden"],
	["m_fair", 15, "মেলার প্রস্তুতি", "মেলার দোকান আর পতাকা সাজানো হচ্ছে", "bunting"],
	["m_lights", 16, "রঙিন আলো", "রঙিন বাতি দিয়ে গ্রাম সাজানো হলো", "firefly_jar"],
	["m_festival", 17, "হরফের রাজ্যে মহাউৎসব", "হরফের রাজ্যে মহাউৎসব! নাগরদোলা ঘুরছে", "nagordola"],
]


## World 2 (হরফের বন্ধুত্ব) goes on with the same village: letters that
## hold hands, so things in the village get joined up too. The steps count
## World 2 missions passed.
const STORY2: Array = [
	["m2_boats", 2, "জোড়া নৌকা", "দুটো নৌকা দড়িতে হাত ধরেছে, একসাথে খালে ভাসে", "boat"],
	["m2_kites", 4, "সুতোয় বাঁধা ঘুড়ি", "মাঠের ওপর একই সুতোয় বাঁধা ঘুড়ির সারি উড়ছে", "bunting"],
	["m2_maktab", 6, "গ্রামের মক্তব", "গ্রামে ছোট্ট মক্তব হলো, বোর্ডে জোড়া হরফ লেখা", "village_house"],
	["m2_lanterns", 9, "আলোর মালা", "ঘর থেকে দোকান পর্যন্ত আলোর মালা ঝুলছে", "lantern_post"],
	["m2_boatrace", 12, "নৌকাবাইচ", "খালে নৌকাবাইচ শুরু হলো, মাঝিরা একসাথে বৈঠা টানে", "boat"],
	["m2_gate", 17, "বন্ধুত্বের তোরণ", "গ্রামের পথে বন্ধুত্বের তোরণ, তাতে জোড়া হরফের সারি", "nagordola"],
]

## World 3 (হরফের রহস্য): the village at night, lights and a secret door.
const STORY3: Array = [
	["m3_stars", 2, "তারার মালা", "গ্রামের আকাশে তারার মালা ঝুলল, তারাগুলো একে অন্যকে ছুঁয়ে আছে", "firefly_jar"],
	["m3_door", 4, "রহস্যের দরজা", "বাগানের কোণে রঙিন রহস্যের দরজা খুলে গেল", "village_house"],
	["m3_tower", 8, "আলোর মিনার", "পুকুরপাড়ে আলোর মিনার জ্বলে, রাতেও পথ দেখায়", "lantern_post"],
]

## World 4 (হরকতের জাদু): things in threes, like যবর, যের, পেশ.
const STORY4: Array = [
	["m4_flowers", 4, "যবরের ফুলবাগান", "গ্রামে নতুন ফুলবাগান, ফুলগুলো যবরের মতো মাথা তুলে আছে", "flower_garden"],
	["m4_swings", 8, "তিন দোলনা", "খেলার মাঠে পাশাপাশি তিনটা দোলনা", "swing"],
	["m4_bells", 12, "তিন ঘণ্টা", "গাছে তিনটা ঘণ্টা ঝুলছে, প্রত্যেকটার আলাদা সুর", "bunting"],
	["m4_school", 18, "গ্রামের পাঠশালা", "গ্রামে পাঠশালা হলো, বোর্ডে হরকতসহ হরফ লেখা", "village_house"],
]


## World 5 (তানবীনের পাহাড়): things in pairs, like two zabars.
const STORY5: Array = [
	["m5_flags", 4, "জোড়া পতাকা", "পাহাড়ের পথে খুঁটিতে খুঁটিতে জোড়া পতাকা উড়ছে", "bunting"],
	["m5_drums", 8, "জোড়া ঢোল", "মেলার মাঠে পাশাপাশি দুইটা ঢোল, একসাথে বাজে", "pot"],
	["m5_hill", 16, "তানবীনের পাহাড়", "গ্রামের পাশে ছোট্ট সবুজ পাহাড়, চূড়ায় জোড়া বাতি", "lantern_post"],
]

## World 6 (শব্দের মাঠ): words in the village.
const STORY6: Array = [
	["m6_sign", 3, "শব্দের ফলক", "পথের ধারে কাঠের ফলকে একটা আরবি শব্দ লেখা", "fence"],
	["m6_stall", 6, "বইয়ের দোকান", "গ্রামে ছোট্ট বইয়ের দোকান, তাকে রঙিন বই সাজানো", "hut"],
	["m6_field", 12, "শব্দের মাঠ", "মাঠে খড়ের গাদা, তার ওপর শব্দের পতাকা", "bunting"],
]

## World 7 (খাড়া হরকতের মিনার): tall, standing, long things.
const STORY7: Array = [
	["m7_poles", 4, "খাড়া বাঁশ", "পুকুরপাড়ে তিনটা লম্বা বাঁশ সোজা দাঁড়িয়ে", "fence"],
	["m7_kite", 8, "লম্বা সুতোর ঘুড়ি", "অনেক লম্বা সুতোয় একটা ঘুড়ি আকাশের অনেক উঁচুতে", "bunting"],
	["m7_minaret", 16, "মিনার", "গ্রামে উঁচু মিনার হলো, রাতে চূড়ায় আলো জ্বলে", "lantern_post"],
]


## Stage 1 tells another story, so the same 17 things come in its order: the nest after Doel's feather, the
## quay by the canal, the bridge when it is built, the station when the train comes.
const STAGE1_ORDER: Array[String] = ["m_treasure", "m_nest", "m_pond", "m_garden", "m_ghat", "m_repair", "m_lamps", "m_bridge", "m_house",
	"m_island", "m_orchard", "m_playground", "m_station", "m_shop", "m_fair", "", "", "", "", "m_lights", "", "m_festival"]   # ("": the four levels of practice and the bridge's own bring a gift of their own)


static func story_of(world: String) -> Array:
	match world:
		"joined":
			return STORY2
		"muqattaat":
			return STORY3
		"harakat":
			return STORY4
		"tanween":
			return STORY5
		"mashq_harakat":
			return STORY6
		"khari":
			return STORY7
	if load("res://scripts/learning/curriculum.gd").stage1_on():
		return STAGE1_ORDER.filter(func(id: String) -> bool: return not id.is_empty()).map(func(id: String) -> Array:
			var step: Array = entry(id).duplicate()
			step[1] = STAGE1_ORDER.find(id) + 1
			return step)
	return STORY


static func entry(id: String) -> Array:
	for e: Array in STORY + STORY2 + STORY3 + STORY4 + STORY5 + STORY6 + STORY7:
		if str(e[0]) == id:
			return e
	return []


## The story step a number of passed missions opens ([] for none).
static func step_for(done: int, world: String = "letters") -> Array:
	for e: Array in story_of(world):
		if int(e[1]) == done:
			return e
	return []


## Missions passed -> reward id (for Rewards).
static func milestones(world: String = "letters") -> Dictionary:
	var out := {}
	for e: Array in story_of(world):
		out[int(e[1])] = str(e[0])
	return out
