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
	["m2_gate", 15, "বন্ধুত্বের তোরণ", "গ্রামের পথে বন্ধুত্বের তোরণ, তাতে জোড়া হরফের সারি", "nagordola"],
]


static func entry(id: String) -> Array:
	for e: Array in STORY + STORY2:
		if str(e[0]) == id:
			return e
	return []


## The story step a number of passed missions opens ([] for none).
static func step_for(done: int, world: String = "letters") -> Array:
	for e: Array in (STORY2 if world == "joined" else STORY):
		if int(e[1]) == done:
			return e
	return []


## Missions passed -> reward id (for Rewards).
static func milestones(world: String = "letters") -> Dictionary:
	var out := {}
	for e: Array in (STORY2 if world == "joined" else STORY):
		out[int(e[1])] = str(e[0])
	return out
