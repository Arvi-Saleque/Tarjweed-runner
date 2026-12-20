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


static func entry(id: String) -> Array:
	for e: Array in STORY:
		if str(e[0]) == id:
			return e
	return []


## The story step a number of passed missions opens ([] for none).
static func step_for(done: int) -> Array:
	for e: Array in STORY:
		if int(e[1]) == done:
			return e
	return []


## Missions passed -> reward id (for Rewards).
static func milestones() -> Dictionary:
	var out := {}
	for e: Array in STORY:
		out[int(e[1])] = str(e[0])
	return out
