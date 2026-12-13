extends RefCounted
## StoryData - "দোয়েলের হারানো অক্ষর" (the doel's lost letters).
##
## A storm blew the village maktab's letters away. The doel and the child's
## hero bring them back, seven per stage. Each stage has a few picture
## pages at its start and at its end. "{name}" becomes the hero's name
## (or "বন্ধু"). Pictures are drawn by scripts/story/story_art.gd.
##
## Seen pages are kept in the setting "story_seen" ("s1_start", "s1_end" ...)
## so each story opens by itself only once; the map can replay them.

const SEEN_KEY := "story_seen"

## stage -> {"start": [[scene, text], ...], "end": [[scene, text], ...]}
const STORIES: Dictionary = {
	1: {
		"start": [
			["village_calm", "আমাদের গ্রামের মক্তবে একটা দোয়েল পাখি রোজ অক্ষর শুনত। আলিফ, বা, তা... সব অক্ষর থাকত স্লেটে।"],
			["storm", "এক রাতে এল বিরাট ঝড়! বাতাসে মক্তবের সব অক্ষর উড়ে গেল দূরে দূরে।"],
			["letters_gone", "সকালে দোয়েল দেখল, স্লেট খালি। সে বলল, \"{name}, তুমি কি আমার সাথে অক্ষর খুঁজবে?\""],
			["paddy", "চলো! ধানক্ষেতের পথে সাতটা অক্ষর লুকিয়ে আছে। শুনে শুনে ঠিক পথে দৌড়াও!"],
		],
		"end": [
			["letters_home", "সাবাশ, {name}! ধানক্ষেতের সাতটা অক্ষর মক্তবে ফিরে এল।"],
			["ghat", "দোয়েল বলল, \"আরও অক্ষর নদীর ঘাটের দিকে উড়ে গেছে। এরপর ওখানে যাব!\""],
		],
	},
	2: {
		"start": [
			["ghat", "নদীর ঘাটে মাঝি চাচা বললেন, \"ঝড়ের রাতে কয়েকটা অক্ষর আমার নৌকায় এসে পড়েছিল!\""],
			["doel_meets_hero", "দোয়েল খুশিতে ডানা নাড়ল। \"{name}, চলো ঘাটের সাতটা অক্ষর খুঁজে আনি!\""],
		],
		"end": [
			["letters_home", "আরও সাতটা অক্ষর বাড়ি ফিরল! মক্তবের স্লেট ভরে উঠছে।"],
			["tea", "দোয়েল বলল, \"চা বাগানের পাহাড়ে আরও কিছু অক্ষর আটকে আছে।\""],
		],
	},
	3: {
		"start": [
			["tea", "চা বাগানে সবুজ পাতার সারি। পাতার ফাঁকে ফাঁকে অক্ষর লুকিয়ে আছে।"],
			["doel_meets_hero", "দোয়েল বলল, \"{name}, কান খাড়া রাখো! এখানকার অক্ষরগুলো একটু কঠিন।\""],
		],
		"end": [
			["letters_home", "চা বাগানের অক্ষরগুলোও ফিরে এল। তুমি দারুণ খুঁজতে পারো, {name}!"],
			["forest", "শেষ সাতটা অক্ষর উড়ে গেছে সুন্দরবনে।"],
		],
	},
	4: {
		"start": [
			["forest", "সুন্দরবনে একটা বাঘের ছানা বসে ছিল। সে বলল, \"আমিও অক্ষর খুঁজতে চাই!\""],
			["doel_meets_hero", "তিন বন্ধু মিলে চলো শেষ সাতটা অক্ষর খুঁজি!"],
		],
		"end": [
			["letters_home", "সব আটাশটা অক্ষর মক্তবে ফিরে এসেছে! দোয়েল আনন্দে গান গাইল।"],
			["celebrate", "ধন্যবাদ, {name}! তুমি না থাকলে অক্ষরগুলো বাড়ি ফিরত না।"],
		],
	},
	5: {
		"start": [
			["fair", "গ্রামে অক্ষর মেলা বসেছে! এখানে যমজ অক্ষরেরা আছে, দেখতে বা শুনতে প্রায় এক রকম।"],
			["doel_meets_hero", "দোয়েল বলল, \"ভালো করে শুনে আসলটা ধরো, {name}!\""],
		],
		"end": [
			["celebrate", "মেলায় তুমি যমজ অক্ষরগুলো চিনে ফেলেছ!"],
			["beach", "এবার চলো সমুদ্র সৈকতে। ওখানে অক্ষরেরা নতুন রূপ ধরে।"],
		],
	},
	6: {
		"start": [
			["beach", "সৈকতের বালিতে অক্ষরেরা খেলছে। শব্দের শুরুতে, মাঝে আর শেষে তারা একটু বদলে যায়।"],
			["doel_meets_hero", "দোয়েল বলল, \"রূপ বদলালেও অক্ষর একই থাকে। চলো চিনি, {name}!\""],
		],
		"end": [
			["celebrate", "{name}, তুমি অক্ষরের সব রূপ চিনে ফেলেছ!"],
			["letters_home", "তুমি এখন অক্ষরের সত্যিকারের বন্ধু। খাতায় লিখে বড়দের দেখাও!"],
		],
	},
}


static func get_pages(stage: int, part: String) -> Array:
	var story: Dictionary = STORIES.get(stage, {})
	return story.get(part, [])


static func has_seen(stage: int, part: String) -> bool:
	var seen = SaveManager.get_setting(SEEN_KEY, [])
	return seen is Array and (seen as Array).has("s%d_%s" % [stage, part])


static func mark_seen(stage: int, part: String) -> void:
	var raw = SaveManager.get_setting(SEEN_KEY, [])
	var seen: Array = (raw as Array).duplicate() if raw is Array else []
	var key := "s%d_%s" % [stage, part]
	if not seen.has(key):
		seen.append(key)
		SaveManager.set_setting(SEEN_KEY, seen)
		SaveManager.save_now()


## True when this part should open by itself (not seen yet and has pages).
static func should_show(stage: int, part: String) -> bool:
	return not get_pages(stage, part).is_empty() and not has_seen(stage, part)
