extends RefCounted
## VoiceLines - Doel's Bangla voice guidance, by line id.
##
## Every line has an id and its Bangla text. When the recording
## res://assets/Audio/voice_bn/<id>.ogg (or .wav / .mp3) is in the game, it
## plays; until then the text shows in Doel's speech bubble and Doel bobs
## (the UI asks has_audio()). The recordings can be a person's voice or made
## on the owner's own PC with tools/generate_voice_lines.ps1 (Cartesia or
## Gemini text-to-speech, Bangla only). Arabic sounds never come from here:
## they stay the 28 approved letter recordings.
## "{name}" becomes the child's hero name (or "বন্ধু"), "{letter}" the
## letter's Bangla name when a line is about one letter.
## docs/voice-lines-bn.md lists every line for recording (tests check it).

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const DIR := "res://assets/Audio/voice_bn/"
const EXTENSIONS: Array[String] = ["ogg", "wav", "mp3"]

## Lines that are the same for every mission. [id, text, when it plays]
const COMMON: Array = [
	["journey_hello", "আসসালামু আলাইকুম, {name}! চলো হরফের রাজ্যে ঘুরে আসি।", "রাজ্যের মানচিত্র খুললে"],
	["journey_next", "পরের অভিযান তৈরি। চলো যাই!", "মানচিত্রে পরের মিশন দেখালে"],
	["journey_revision", "কয়েকটা পুরনো বন্ধু হরফ তোমাকে মনে করছে। একটু দেখা করে আসি?", "রিভিশনের দিন এলে"],
	["intro_new_letters", "আজ নতুন বন্ধু হরফের সাথে পরিচয় হবে। মন দিয়ে শোনো।", "পরিচয়ের শুরুতে"],
	["intro_tap_letter", "হরফটা ছুঁয়ে দাও, আবার শুনবে।", "পরিচয়ে হরফ দেখালে"],
	["intro_review", "আগের বন্ধুদের আবার দেখে নিই।", "রিভিশন মিশনের পরিচয়ে"],
	["practice_start", "এবার একটা ছোট খেলা। কোনো তাড়া নেই।", "অনুশীলন খেলার আগে"],
	["run_start", "এবার অভিযানে চলো! যে হরফটা শুনবে, সেই পথে যাও।", "রানের আগে"],
	["special_start", "এবার একটা বিশেষ চ্যালেঞ্জ!", "বিশেষ খেলার আগে"],
	["check_start", "এবার দেখি তুমি একা পারো কি না। যত সময় লাগে নাও।", "যাচাইয়ের শুরুতে"],
	["check_done", "তুমি নিজে নিজেই পেরেছ!", "যাচাই শেষে"],
	["right_1", "দারুণ!", "ঠিক উত্তরে"],
	["right_2", "ঠিক বলেছ!", "ঠিক উত্তরে"],
	["right_3", "মাশাআল্লাহ, খুব সুন্দর!", "ঠিক উত্তরে"],
	["try_again_1", "আরেকবার শোনো তো।", "ভুল উত্তরে"],
	["try_again_2", "কাছাকাছি! আবার চেষ্টা করো।", "ভুল উত্তরে"],
	["hint_offer", "আমি একটু দেখিয়ে দিই?", "অনেকক্ষণ চুপ থাকলে বা দুবার ভুল হলে"],
	["hint_point", "এই যে, এখানে!", "দোয়েল দেখিয়ে দিলে"],
	["celebrate", "তুমি মিশন শেষ করেছ, {name}!", "উৎসবের পাতায়"],
	["reward_village", "তোমার গ্রামে নতুন কিছু এসেছে!", "গ্রামের পুরস্কার পেলে"],
	["reward_collection", "তোমার সংগ্রহে নতুন জিনিস!", "সংগ্রহের পুরস্কার পেলে"],
	["revision_done", "পুরনো বন্ধুদের সাথে দেখা হলো, খুব ভালো!", "রিভিশন শেষে"],
	["weak_improved", "{letter} এখন তোমার পাকা বন্ধু!", "দুর্বল হরফ ভালো হলে"],
	["chapter_done", "এই এলাকার সব হরফ তুমি চিনে ফেলেছ!", "অধ্যায় শেষে"],
	["world_done", "পুরো হরফের রাজ্য তোমার! তুমি সব ২৮টা হরফ চেনো।", "রাজ্য শেষে"],
	["goodbye", "আজ অনেক শিখলে। আবার দেখা হবে, ইনশাআল্লাহ।", "বিদায়ের সময়"],
	["surprise_rainbow", "দেখো, রংধনু!", "রানে চমক (হরফ বলার সময় নয়)"],
	["surprise_butterflies", "কত প্রজাপতি!", "রানে চমক"],
	["surprise_flowers", "ফুলের বৃষ্টি!", "রানে চমক"],
	["surprise_fireflies", "জোনাকিরা আলো জ্বালাচ্ছে!", "রানে চমক"],
	["surprise_kites", "আকাশে ঘুড়ি উড়ছে!", "রানে চমক"],
	["act_firefly", "যে হরফটা শুনবে, সেই জোনাকিটা ধরো।", "জোনাকি ধরো খেলার শুরু"],
	["act_boat_race", "শুনে ঠিক ঘাটে নৌকা নাও।", "নৌকা বাইচ শুরু"],
	["act_butterfly", "শুনে ঠিক প্রজাপতিটা ধরো।", "প্রজাপতি ধরো শুরু"],
	["act_trace", "আঙুল দিয়ে হরফটা এঁকে ফেলো।", "আঙুলে আঁকো শুরু"],
	["act_dots", "হরফটা শোনো, তারপর ঠিক নুকতাগুলো বসাও।", "নুকতা বসাও শুরু"],
	["act_detective", "গোয়েন্দা {name}, শব্দটা কোন হরফের? খুঁজে বের করো।", "শব্দ গোয়েন্দা শুরু"],
	["act_memory", "কার্ড উল্টে শব্দ আর হরফের জোড়া মেলাও।", "জোড়া মেলাও শুরু"],
	["act_puzzle", "টুকরোগুলো জুড়ে হরফটা বানাও।", "অক্ষর জোড়া শুরু"],
	["act_fishing", "যে হরফটা শুনবে, সেই মাছটা ধরো।", "মাছ ধরা শুরু"],
	["act_treasure", "যে হরফটা শুনবে, সেই বাক্সে গুপ্তধন আছে।", "গুপ্তধন খোঁজা শুরু"],
	["act_nest", "চলো দোয়েলের বাসা বানাই! যে হরফটা শুনবে, সেই খড়কুটো বাসায় নাও।", "দোয়েলের বাসা শুরু"],
	["act_train", "অক্ষরের ট্রেন ছাড়বে! শুনে ঠিক বগিটা ট্রেনে জুড়ে দাও।", "অক্ষরের ট্রেন শুরু"],
	["act_fruit", "গাছে পাকা ফল! যে হরফটা শুনবে, সেই ফলটা পাড়ো।", "ফলের বাগান শুরু"],
	["act_balloon", "বেলুনে চড়ে আকাশে যাই! শুনে ঠিক বেলুনটা ধরো।", "বেলুনের অভিযান শুরু"],
	["act_rainbow", "বৃষ্টি থেমেছে। চলো রংধনু বানাই! শুনে ঠিক মেঘটা ছোঁও।", "রংধনু তৈরি শুরু"],
	["act_hideseek", "বন্ধুরা লুকিয়ে আছে! যে হরফটা শুনবে, সেখানে খুঁজে দেখো।", "লুকোচুরি শুরু"],
	["act_cloud", "মেঘের নিচে কী লুকানো? শুনে ঠিক মেঘটা বিমান দিয়ে সরাও।", "মেঘ সরাও শুরু"],
	["act_shop", "দোকান খুলেছে! ক্রেতা যে হরফটা চাইবে, সেই কার্ডটা দাও।", "ছোট্ট দোকান শুরু"],
	["act_home", "দোয়েল বাড়ি যাবে। শুনে ঠিক পথটা দেখিয়ে দাও।", "দোয়েলের বাড়ি শুরু"],
	["act_teacher", "আজ তুমি শিক্ষক! দোয়েল কার্ড দেখাবে, ঠিক না ভুল বলো।", "আজ তুমি শিক্ষক শুরু"],
	["teacher_right", "ঠিক ধরেছ, শিক্ষক!", "শিক্ষক খেলায় ঠিক বিচারে"],
	["teacher_fix", "ঠিক ধরেছ! এই দেখো ঠিক কার্ডটা।", "দোয়েল ভুল দেখালে, বাচ্চা ধরলে"],
	["teacher_try", "আরেকবার শোনো, তারপর কার্ডটা দেখো।", "শিক্ষক খেলায় ভুল বিচারে"],
	["practice_again", "দারুণ চেষ্টা! চলো এই হরফগুলো আরেকবার খেলি, তুমি পারবে।", "যাচাই কম হলে উৎসবের পাতায়"],
	["village_new_area", "তোমার গ্রামে নতুন জায়গা এসেছে! চলো দেখি।", "গ্রামের নতুন জায়গা খুললে"],
	["run_bridge", "প্রতিটা ঠিক হরফে সাঁকোয় একটা বাঁশ বসবে।", "সাঁকো মিশনের রান"],
	["run_delivery", "প্রতিটা ঠিক হরফে একটা পার্সেল পৌঁছাবে।", "পৌঁছে দেওয়ার রান"],
	["run_treasure", "প্রতিটা ঠিক হরফে একটা রত্ন পাবে।", "গুপ্তধনের রান"],
	["run_fireflies", "প্রতিটা ঠিক হরফে একটা জোনাকি আলো জ্বালাবে।", "জোনাকির রান"],
	["run_plane", "প্রতিটা ঠিক হরফে আকাশে একটা রিং ধরবে।", "বিমানের রান"],
	["run_festival", "উৎসবে সব বন্ধু হরফ এসেছে। চলো খেলি!", "উৎসবের রান"],
	# World 2: হরফের বন্ধুত্ব (letters joined)
	["w2_hello", "এবার হরফেরা বন্ধু হবে! দেখো, পাশাপাশি বসলে ওরা কেমন হাত ধরে।", "হরফের বন্ধুত্বের মানচিত্র খুললে"],
	["intro_forms", "একই হরফ, কিন্তু শব্দের কোথায় বসে, তাই চেহারা একটু বদলায়। দেখো!", "রূপের পরিচয়ের শুরুতে"],
	["form_initial", "শুরুতে বসলে এমন দেখায়।", "শুরুর রূপ দেখালে"],
	["form_medial", "মাঝে বসলে এমন দেখায়।", "মাঝের রূপ দেখালে"],
	["form_final", "শেষে বসলে এমন দেখায়।", "শেষের রূপ দেখালে"],
	["join_done", "হরফ দুটো হাত ধরল!", "দুটো হরফ জুড়ে গেলে"],
	["nojoin", "এই হরফটা পরের হরফের হাত ধরে না। ও একা একাই থাকে।", "না-জোড়া হরফ (ا د ذ ر ز و) দেখালে"],
	["order_rtl", "আরবি পড়ি ডান দিক থেকে। প্রথম হরফটা ডানে বসবে।", "ডান থেকে বামে সাজানোর সময়"],
	["act_join", "দুটো হরফ পাশাপাশি টেনে আনো। দেখো ওরা কেমন হাত ধরে!", "হরফের বন্ধুত্ব শুরু"],
	["act_morph", "হরফটা শব্দের কোথায় বসবে? ঠিক রূপটা খালি ঘরে বসাও।", "রূপ বদল শুরু"],
	["act_jtrain", "ট্রেন ডান দিক থেকে চলে। বোর্ডে যা লেখা, সেই ক্রমে বগি জোড়ো।", "জোড়া হরফের ট্রেন শুরু"],
	["act_missing", "একটা হরফ হারিয়ে গেছে! যেটা শুনবে, সেটা খালি জায়গায় বসাও।", "হারানো হরফ শুরু"],
	["act_separate", "জোড়া হরফগুলো আলাদা করো, তারপর যেটা শুনবে সেটা খুঁজে নাও।", "বিচ্ছিন্ন করো শুরু"],
	["act_bridge", "কোন হরফ পরের হরফের হাত ধরতে পারে? তাকে সেতু পার করাও।", "সঠিক সেতু শুরু"],
	["act_family", "একই হরফের দুই রূপ খুঁজে জোড়া মেলাও।", "হরফের পরিবার শুরু"],
	["act_wrongjoin", "দোয়েল হরফ জুড়েছে। ঠিক জুড়েছে, না ভুল? তুমি শিক্ষক!", "দোয়েলের ভুল ধরো শুরু"],
]

## Story lines of each World 1 mission: "<mission id>_intro" and "_done".
const MISSION_STORY := {
	"w1_m01": ["ঝড়ে খালের বাঁশের সাঁকোটা ভেঙে গেছে। চলো হরফ চিনে চিনে সাঁকো বানাই!", "সাঁকো তৈরি! গ্রামের সবাই এখন খাল পার হতে পারবে।"],
	"w1_m02": ["হাটে কয়েকটা পার্সেল পৌঁছাতে হবে। বাইকে চড়ে চলো!", "সব পার্সেল ঠিক বাড়িতে পৌঁছেছে। ধন্যবাদ!"],
	"w1_m03": ["ধানক্ষেতের মাঝে কোথাও গুপ্তধন লুকানো আছে। হরফগুলোই পথ দেখাবে।", "গুপ্তধন পেয়ে গেলে! কী সুন্দর ঝকঝকে!"],
	"w1_m04": ["ধানক্ষেতে আজ উৎসব! সাতটা বন্ধু হরফ তোমাকে ডাকছে।", "ধানক্ষেতের সব হরফ তোমার বন্ধু হলো!"],
	"w1_m05": ["নৌকায় করে হাটে মাছ আর সবজি নিয়ে যেতে হবে।", "হাটে সবকিছু পৌঁছে গেছে। মাঝি ভাই খুব খুশি!"],
	"w1_m06": ["জেলে চাচা মাছ ধরতে চান। চলো তাকে সাহায্য করি।", "জাল ভরা মাছ! জেলে চাচা বলছেন, শুকরিয়া!"],
	"w1_m07": ["নদীর ঘাটে একটা নতুন সাঁকো লাগবে। চলো বানাই!", "নতুন সাঁকো তৈরি! এখন সবাই সহজে ঘাটে আসবে।"],
	"w1_m08": ["নদীর ঘাটে নৌকা বাইচের উৎসব! সব হরফ এসেছে।", "ঘাটের সব হরফ তোমার বন্ধু হলো!"],
	"w1_m09": ["চা বাগানের টিলায় গুপ্তধনের মানচিত্র পাওয়া গেছে!", "চা বাগানের গুপ্তধন তোমার!"],
	"w1_m10": ["ছোট বিমানে চড়ে পাহাড়ের ওপর দিয়ে উড়ে যাই। আকাশের রিংগুলো ধরো!", "কী সুন্দর উড়লে! পাহাড়গুলো হাসছে।"],
	"w1_m11": ["বাগানের চায়ের পাতা কারখানায় পৌঁছাতে হবে।", "সব চায়ের পাতা পৌঁছে গেছে!"],
	"w1_m12": ["চা বাগানে উৎসব! সাতটা নতুন বন্ধু অপেক্ষা করছে।", "চা বাগানের সব হরফ তোমার বন্ধু হলো!"],
	"w1_m13": ["সুন্দরবনে সন্ধ্যা নেমেছে। জোনাকি দিয়ে পথ আলো করি।", "পুরো পথ আলো ঝলমল! বাঘের ছানাও খুশি।"],
	"w1_m14": ["বনে নতুন গাছ লাগাতে হবে। প্রতিটা হরফে একটা চারা!", "বন আরও সবুজ হলো!"],
	"w1_m15": ["বিমানে চড়ে সুন্দরবনের নদীর ওপর দিয়ে উড়ি।", "দারুণ উড়াল! নদী আর গাছ সব দেখা হলো।"],
	"w1_m16": ["সুন্দরবনে উৎসব! শেষ সাতটা হরফ এসেছে।", "সুন্দরবনের সব হরফ তোমার বন্ধু হলো!"],
	"w1_m17": ["হরফের রাজ্যে বড় মেলা! আটাশটা হরফই এসেছে।", "তুমি পুরো হরফের রাজ্য জয় করেছ, {name}!"],
	"w2_m01": ["দুই বন্ধু হরফ দেখা করতে এসেছে। পাশাপাশি বসলে ওরা হাত ধরে!", "দুই বন্ধুর হাত ধরা তুমি দেখে ফেলেছ!"],
	"w2_m02": ["সব হরফ কি হাত ধরে? চলো দেখি কে ধরে, কে ধরে না।", "এখন তুমি জানো কোন হরফ হাত ধরে না!"],
	"w2_m03": ["শুরুর রূপের উৎসব! সব হরফ শব্দের শুরুতে দাঁড়িয়েছে।", "শুরুর সব রূপ তোমার চেনা হলো!"],
	"w2_m04": ["নৌকার শেষ মাথায় কোন হরফ বসে? চলো দেখি শেষের রূপ।", "শেষের রূপ চিনে নৌকা ঠিক জায়গায় পৌঁছাল!"],
	"w2_m05": ["কিছু হরফ পরের হরফের হাত ধরে না। ওদের খুঁজে বের করি।", "একা থাকা হরফদেরও তুমি চিনে ফেলেছ!"],
	"w2_m06": ["শেষের রূপের উৎসব! চলো সব শেষের রূপ মিলিয়ে দেখি।", "শেষের সব রূপ তোমার বন্ধু হলো!"],
	"w2_m07": ["এবার মাঝখানের বন্ধু! দুই পাশে হাত ধরলে হরফ কেমন দেখায়?", "মাঝের রূপও তোমার চেনা হলো!"],
	"w2_m08": ["লম্বা হরফের ট্রেন ছাড়বে। ডান দিক থেকে বগি জোড়ো।", "ট্রেন ঠিক ক্রমে সাজানো হলো!"],
	"w2_m09": ["মাঝের রূপের উৎসব! দোয়েল কিছু ভুল করবে, ধরতে পারবে?", "দোয়েলের সব ভুল তুমি ধরে ফেলেছ!"],
	"w2_m10": ["ঘাটে নৌকাগুলো জোড়া লাগাতে হবে। নতুন হরফের রূপ দেখি।", "ঘাটের নৌকা জোড়া লাগল!"],
	"w2_m11": ["জেলের জালে অনেক জোড়া হরফ আটকেছে। আলাদা করে চিনে নাও!", "জাল থেকে সব হরফ চিনে নিলে!"],
	"w2_m12": ["ঘাটের উৎসব! সব নতুন রূপ এসেছে।", "ঘাটের সব রূপ তোমার চেনা!"],
	"w2_m13": ["চা বাগানের পাহাড়ে জোড়া হরফ লুকিয়ে আছে।", "পাহাড়ের সব জোড়া হরফ খুঁজে পেলে!"],
	"w2_m14": ["সুন্দরবনের জোনাকিরা নতুন রূপ নিয়ে এসেছে।", "বনের সব রূপ তোমার বন্ধু হলো!"],
	"w2_m15": ["হরফের বন্ধুত্বের মহামেলা! এবার একা একা দেখাও তুমি কী শিখেছ।", "তুমি হরফের বন্ধুত্ব জয় করেছ, {name}!"],
}

static var _player: AudioStreamPlayer = null


static func all_lines() -> Array:
	var out: Array = []
	for row in COMMON:
		out.append(row)
	for mission_id in MISSION_STORY.keys():
		var pair: Array = MISSION_STORY[mission_id]
		var title := str(Curriculum.mission(str(mission_id)).get("title", ""))
		out.append(["%s_intro" % mission_id, pair[0], "মিশন শুরু: %s" % title])
		out.append(["%s_done" % mission_id, pair[1], "মিশন শেষ: %s" % title])
	for letter: Dictionary in ListenManager.get_all_letters():
		out.append(["letter_%s" % letter["id"], "এটা হলো %s।" % letter["bangla"],
			"পরিচয়ে %s দেখালে (হরফের আরবি উচ্চারণের আগে)" % letter["letter"]])
	return out


static func text(id: String, letter_id: String = "") -> String:
	for row in all_lines():
		if str(row[0]) == id:
			var line := HeroProfile.fill_name(str(row[1]))
			if not letter_id.is_empty():
				line = line.replace("{letter}", str(ListenManager.get_letter(letter_id).get("bangla", "")))
			return line
	return ""


static func _path(id: String) -> String:
	for ext in EXTENSIONS:
		var path := "%s%s.%s" % [DIR, id, ext]
		if ResourceLoader.exists(path):
			return path
	return ""


static func has_audio(id: String) -> bool:
	return not _path(id).is_empty()


## Plays the line's recording when it exists. Returns true when it played.
static func play(id: String) -> bool:
	var path := _path(id)
	if path.is_empty():
		return false
	var stream := load(path) as AudioStream
	if stream == null:
		return false
	play_stream(stream)
	return true


## Plays a stream on Doel's voice player (also used by the tests).
static func play_stream(stream: AudioStream) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = AudioStreamPlayer.new()
		_player.name = "DoelVoice"
		_player.process_mode = Node.PROCESS_MODE_ALWAYS
		if AudioServer.get_bus_index(&"SFX") >= 0:
			_player.bus = &"SFX"
		(Engine.get_main_loop() as SceneTree).root.add_child(_player)
	_player.stream = stream
	_player.play()


static func stop() -> void:
	if _player != null and is_instance_valid(_player):
		_player.stop()


static func pick_right() -> String:
	return "right_%d" % (randi() % 3 + 1)


static func pick_try_again() -> String:
	return "try_again_%d" % (randi() % 2 + 1)


## The recording list as Markdown (docs/voice-lines-bn.md).
## The text a voice should speak for a line: {name} -> "বন্ধু", {letter}
## -> "এই হরফটা" (one file serves every child and every letter).
static func spoken_text(id: String) -> String:
	for row in all_lines():
		if str(row[0]) == id:
			return str(row[1]).replace("{name}", "বন্ধু").replace("{letter}", "এই হরফটা")
	return ""


## id<TAB>spoken text, one line each: the input of
## tools/generate_voice_lines.ps1 (docs/voice-lines-bn.tsv).
static func as_tsv() -> String:
	var lines: PackedStringArray = []
	for row in all_lines():
		lines.append("%s\t%s" % [row[0], spoken_text(str(row[0]))])
	return "\n".join(lines) + "\n"


static func as_markdown() -> String:
	var lines: PackedStringArray = []
	lines.append("# দোয়েলের বাংলা কথা: রেকর্ডিংয়ের তালিকা")
	lines.append("")
	lines.append("প্রতিটা লাইন একটা আলাদা ফাইলে রেকর্ড করুন। ফাইলের নাম হবে লাইনের id, যেমন `journey_hello.ogg`.")
	lines.append("ফাইলগুলো রাখুন `assets/Audio/voice_bn/` ফোল্ডারে (ogg, wav বা mp3)। ফাইল থাকলে গেম নিজেই বাজাবে, না থাকলে লেখাটা দোয়েলের বাবলে দেখাবে।")
	lines.append("`{name}` লেখা লাইনে নামের জায়গায় \"বন্ধু\" বলে রেকর্ড করুন (সব বাচ্চার জন্য এক ফাইল)। `{letter}` লেখা লাইনে \"এই হরফটা\" বলুন।")
	lines.append("আরবি উচ্চারণ এখানে নেই: হরফের ২৮টা আরবি উচ্চারণ আলাদা (assets/Audio/letters)।")
	lines.append("নিজের PC-তে Cartesia বা Gemini দিয়ে বানাতে: `tools/generate_voice_lines.ps1` (ধাপগুলো docs/voice-generation.md-এ)। সেটা `docs/voice-lines-bn.tsv` পড়ে।")
	lines.append("")
	lines.append("| # | id | বাংলা লেখা | কখন বাজে |")
	lines.append("|---|---|---|---|")
	var n := 0
	for row in all_lines():
		n += 1
		lines.append("| %d | `%s` | %s | %s |" % [n, row[0], row[1], row[2]])
	lines.append("")
	lines.append("মোট %d টা লাইন।" % n)
	return "\n".join(lines) + "\n"
