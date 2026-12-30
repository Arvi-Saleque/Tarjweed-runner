extends RefCounted
## Rewards - what learning opens: village pieces for "আমার গ্রাম",
## collectibles for "আমার সংগ্রহ" and a garage paint.
##
##   first mission done        -> ফুলের বাগান (village)
##   every mission done        -> that mission's collectible
##   a chapter's festival done -> a tree or decoration (village)
##   the whole World done      -> বাঁশের সাঁকো and টিনের ঘর (village)
##   a revision mission done   -> a decoration (village, one by one)
##   a weak letter now good    -> that letter's golden star (collection)
##   a chapter's letters known -> সোনালি রং for the car, bike and boat
##   1/3/5/8/10/13/17 missions -> a new area of the 3D village (m_*)
##
## Rewards are only ever added, never taken away (a missed day takes
## nothing). Saved in the setting "learning_rewards": {"got": [ids],
## "new": [ids not seen yet]}.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const KEY := "learning_rewards"

## id -> [kind, Bangla name, why (shown on a locked piece), look (a picture of tools/ui/rewards.py; for a village area a village piece)]
const DEFS := {
	"flower_garden": ["village", "ফুলের বাগান", "প্রথম মিশন শেষে", ""],
	"jackfruit_tree": ["village", "কাঁঠাল গাছ", "ধানক্ষেতের উৎসব শেষে", ""],
	"lotus_pond": ["village", "শাপলা পুকুর", "ঘাটের উৎসব শেষে", ""],
	"swing": ["village", "দোলনা", "চা বাগানের উৎসব শেষে", ""],
	"palm_tree": ["village", "তালগাছ", "সুন্দরবনের উৎসব শেষে", ""],
	"bamboo_bridge": ["village", "বাঁশের সাঁকো", "পুরো হরফের রাজ্য শেষে", ""],
	"village_house": ["village", "টিনের ঘর", "পুরো হরফের রাজ্য শেষে", ""],
	"bunting": ["village", "রঙিন পতাকা", "প্রথম রিভিশন শেষে", ""],
	"lantern_post": ["village", "হারিকেন খুঁটি", "দ্বিতীয় রিভিশন শেষে", ""],
	"bird_house": ["village", "পাখির বাসা", "তৃতীয় রিভিশন শেষে", ""],
	"firefly_jar": ["village", "জোনাকির বয়াম", "চতুর্থ রিভিশন শেষে", ""],
	# The village grows with learning (VillageWorld shows these areas).
	"m_bridge": ["milestone", "বাঁশের সাঁকো", "প্রথম মিশন শেষে", "bamboo_bridge"],
	"m_nest": ["milestone", "দোয়েলের বাসা", "২টা মিশন শেষে", "bird_house"],
	"m_pond": ["milestone", "পুকুরে মাছ আর হাঁস", "৩টা মিশন শেষে", "duck"],
	"m_treasure": ["milestone", "গুপ্তধনের কলস", "৪টা মিশন শেষে", "pot"],
	"m_house": ["milestone", "নিজের ছোট বাড়ি", "৫টা মিশন শেষে", "village_house"],
	"m_shop": ["milestone", "গ্রামের দোকান", "৬টা মিশন শেষে", "hut"],
	"m_ghat": ["milestone", "নদীর ঘাট", "৭টা মিশন শেষে", "boat"],
	"m_orchard": ["milestone", "ফলের বাগান", "৮টা মিশন শেষে", "mango_tree"],
	"m_station": ["milestone", "গ্রামের রেলস্টেশন", "৯টা মিশন শেষে", "story_train"],
	"m_playground": ["milestone", "খেলার মাঠ", "১০টা মিশন শেষে", "swing"],
	"m_repair": ["milestone", "ঝড়ের পর মেরামত", "১১টা মিশন শেষে", "fence"],
	"m_lamps": ["milestone", "আলোকিত পথ", "১২টা মিশন শেষে", "lantern_post"],
	"m_island": ["milestone", "ছোট্ট দ্বীপ", "১৩টা মিশন শেষে", "palm_tree"],
	"m_garden": ["milestone", "ফুলের বাগান", "১৪টা মিশন শেষে", "flower_garden"],
	"m_fair": ["milestone", "মেলার প্রস্তুতি", "১৫টা মিশন শেষে", "bunting"],
	"m_lights": ["milestone", "রঙিন আলো", "১৬টা মিশন শেষে", "firefly_jar"],
	"m_festival": ["milestone", "হরফের রাজ্যে মহাউৎসব", "১৭টা মিশন শেষে", "nagordola"],
	"gold_paint": ["cosmetic", "সোনালি রং", "একটা এলাকার সব হরফ ভালো করে চিনলে", "paint"],
	"c_s3_l01": ["collect", "প্রথম সংযোগ", "", "isle_link"],
	"c_s3_l02": ["collect", "ছোট্ট কারিগর", "", "isle_mallet"],
	"c_s3_l03": ["collect", "কাঠ উদ্ধারকারী", "", "isle_planks"],
	"c_s3_l17": ["collect", "বাতাসের বন্ধু", "", "isle_wind"],
	"c_s3_l18": ["collect", "পালের কারিগর", "", "isle_sail"],
	"c_s3_l19": ["collect", "সেতুর অভিযাত্রী", "", "isle_rope"],
	"c_s3_l20": ["collect", "হাওয়াকলের নায়ক", "", "isle_mill"],
	"c_s3_l29": ["collect", "স্মৃতির রক্ষক", "", "isle_memory"],
	"c_s3_l30": ["collect", "চাবির কারিগর", "", "isle_key"],
	"c_s3_l31": ["collect", "ছোট্ট পাঠক", "", "isle_reader"],
	"c_s3_l32": ["collect", "ছোট্ট আবিষ্কারক", "", "isle_inventor"],
	"c_s3_l25": ["collect", "মেঘের গোয়েন্দা", "", "isle_cloud"],
	"c_s3_l26": ["collect", "পাহাড়ি কারিগর", "", "isle_winch"],
	"c_s3_l27": ["collect", "মেঘের যাত্রী", "", "isle_gondola"],
	"c_s3_l28": ["collect", "পথের দিশারি", "", "isle_compass"],
	"c_s3_l21": ["collect", "জোনাকির বন্ধু", "", "isle_fly"],
	"c_s3_l22": ["collect", "ছোট্ট মাঝি", "", "isle_lily"],
	"c_s3_l23": ["collect", "আলোর গোয়েন্দা", "", "isle_crystal"],
	"c_s3_l24": ["collect", "মহালণ্ঠনের বন্ধু", "", "isle_lantern"],
	"c_s3_l13": ["collect", "নগরীর অতিথি", "", "isle_gate"],
	"c_s3_l14": ["collect", "ঘড়ির কারিগর", "", "isle_clock"],
	"c_s3_l15": ["collect", "গিয়ার বন্ধু", "", "isle_cog"],
	"c_s3_l16": ["collect", "যন্ত্রনগরীর নায়ক", "", "isle_tower"],
	"c_s3_l11": ["collect", "গুহার অভিযাত্রী", "", "isle_cave"],
	"c_s3_l12": ["collect", "উপত্যকার বন্ধু", "", "isle_flower"],
	"c_s3_l09": ["collect", "পানির পথপ্রদর্শক", "", "isle_drop"],
	"c_s3_l10": ["collect", "জলচক্র কারিগর", "", "isle_wheel"],
	"c_s3_l07": ["collect", "রহস্য সন্ধানী", "", "isle_lens"],
	"c_s3_l08": ["collect", "ঝুলন্ত সেতুর বন্ধু", "", "isle_hang"],
	"c_s3_l05": ["collect", "বন গোয়েন্দা", "", "isle_leaf"],
	"c_s3_l06": ["collect", "লিফট কারিগর", "", "isle_lift"],
	"c_s3_l04": ["collect", "ছোট্ট সেতু নির্মাতা", "", "isle_bridge"],
	"c_s2_l01": ["collect", "রহস্যময় বই", "", "town_kitab"],
	"c_s2_l02": ["collect", "সোনালি চাবি", "", "key"],
	"c_s2_l03": ["collect", "পালতোলা নৌকা", "", "town_boat"],
	"c_s2_l04": ["collect", "খাগের কলম", "", "town_qalam"],
	"c_s2_l05": ["collect", "বইয়ের ফিতা", "", "ribbon"],
	"c_s2_l06": ["collect", "নকশা করা বই", "", "letter_book"],
	"c_s2_l07": ["collect", "কাঠের দরজা", "", "town_door"],
	"c_s2_l08": ["collect", "নিজের হাতের পাত্র", "", "pot"],
	"c_s2_l09": ["collect", "নিজের সিলমোহর", "", "town_seal"],
	"c_s2_l10": ["collect", "পানির চাকা", "", "town_wheel"],
	"c_s2_l11": ["collect", "ছোট ফোয়ারা", "", "town_fountain"],
	"c_s2_l12": ["collect", "তারার লণ্ঠন", "", "town_starlamp"],
	"c_s2_l13": ["collect", "আকাশ দেখার নল", "", "town_skytube"],
	"c_s2_l14": ["collect", "নিজের আকাশ", "", "sky_night"],
	"c_s2_l15": ["collect", "চাঁদের গাড়ি", "", "town_rover"],
	"c_s2_l16": ["collect", "আকাশের যন্ত্র", "", "town_orrery"],
	"c_s2_l17": ["collect", "ছোট বইয়ের আলমারি", "", "town_cupboard"],
	"c_s2_l18": ["collect", "নীল লণ্ঠন", "", "town_bluelamp"],
	"c_s2_l19": ["collect", "বইয়ের ট্রেন", "", "train"],
	"c_s2_l20": ["collect", "নিজের বই", "", "bag_book"],
	"c_s2_l21": ["collect", "নগরীর ছয় চাবি", "", "town_keys"],
	"c_s2_l22": ["collect", "ছোট্ট গবেষকের ব্যাজ", "", "town_badge"],
	"c_s2_l23": ["collect", "ছোট্ট শিক্ষকের ব্যাজ", "", "town_teach"],
	"c_s2_l24": ["collect", "জ্ঞান অভিযাত্রী মেডেল", "", "town_medal"],
	"c_s2_end_book": ["collect", "সোনালি বই", "", "bag_book"],
	"c_s2_end_library": ["collect", "ছোট পাঠাগার", "", "town_library"],
	"c_s2_end_boat": ["collect", "উৎসবের নৌকা", "", "town_boat"],
	"c_s2_end_star": ["collect", "মঞ্চের তারা", "", "town_bigstar"],
	"c_w1_m01": ["collect", "সাঁকোর বাঁশ", "", "stick"],
	"c_w1_m02": ["collect", "হাটের চিঠি", "", "letter"],
	"c_w1_m03": ["collect", "সোনালি আতশকাচ", "", "magnifier"],
	"c_w1_m04": ["collect", "ধানের শিষ", "", "grain"],
	"c_w1_m05": ["collect", "ঘাটের টিকিট", "", "ticket"],
	"c_w1_m06": ["collect", "রুপালি মাছ", "", "fish"],
	"c_w1_m07": ["collect", "দড়ির গিঁট", "", "rope"],
	"c_w1_m08": ["collect", "রঙিন ঘুড়ি", "", "kite"],
	"c_w1_m09": ["collect", "মিষ্টির বাক্স", "", "sweets"],
	"c_w1_m10": ["collect", "মেঘের পালক", "", "feather"],
	"c_w1_m11": ["collect", "চায়ের পাতা", "", "leaf"],
	"c_w1_m12": ["collect", "বাগানের ফুল", "", "flower"],
	"c_w1_m13": ["collect", "জোনাকির আলো", "", "firefly"],
	"c_w1_m14": ["collect", "ছোট্ট চারা", "", "sprout"],
	"c_w1_m15": ["collect", "নদীর ঝিনুক", "", "shell"],
	"c_w1_m16": ["collect", "সোনালি হরফের বই", "", "letter_book"],
	"c_w1_m17": ["collect", "আমন্ত্রণপত্র", "", "invite"],
	"c_s1_l18": ["collect", "নুকতার বাক্স", "", "dot_box"],
	"c_s1_l19": ["collect", "জোনাকির লণ্ঠন", "", "glow_lamp"],
	"c_s1_l20": ["collect", "সোনালি কম্পাস", "", "compass"],
	"c_s1_l21": ["collect", "ছোট পাঠাগার", "", "library"],
	"c_s1_l22": ["collect", "হরফের অভিযাত্রী", "", "crown"],
	# World 2: হরফের বন্ধুত্ব
	"m2_boats": ["milestone", "জোড়া নৌকা", "বন্ধুত্বের ২টা মিশন শেষে", "boat"],
	"m2_kites": ["milestone", "সুতোয় বাঁধা ঘুড়ি", "বন্ধুত্বের ৪টা মিশন শেষে", "bunting"],
	"m2_maktab": ["milestone", "গ্রামের মক্তব", "বন্ধুত্বের ৬টা মিশন শেষে", "village_house"],
	"m2_lanterns": ["milestone", "আলোর মালা", "বন্ধুত্বের ৯টা মিশন শেষে", "lantern_post"],
	"m2_boatrace": ["milestone", "নৌকাবাইচ", "বন্ধুত্বের ১২টা মিশন শেষে", "boat"],
	"m2_gate": ["milestone", "বন্ধুত্বের তোরণ", "বন্ধুত্বের ১৭টা মিশন শেষে", "nagordola"],
	"m3_stars": ["milestone", "তারার মালা", "রহস্যের ২টা মিশন শেষে", "firefly_jar"],
	"m3_door": ["milestone", "রহস্যের দরজা", "রহস্যের ৪টা মিশন শেষে", "village_house"],
	"m3_tower": ["milestone", "আলোর মিনার", "রহস্যের ৮টা মিশন শেষে", "lantern_post"],
	"m4_flowers": ["milestone", "যবরের ফুলবাগান", "হরকতের ৪টা মিশন শেষে", "flower_garden"],
	"m4_swings": ["milestone", "তিন দোলনা", "হরকতের ৮টা মিশন শেষে", "swing"],
	"m4_bells": ["milestone", "তিন ঘণ্টা", "হরকতের ১২টা মিশন শেষে", "bunting"],
	"m4_school": ["milestone", "গ্রামের পাঠশালা", "হরকতের ১৮টা মিশন শেষে", "village_house"],
	"c_w2_m01": ["collect", "বন্ধুত্বের সুতো", "", "thread"],
	"c_w2_m02": ["collect", "নীল রত্ন", "", "gem_blue"],
	"c_w2_m03": ["collect", "শুরুর তারা", "", "star"],
	"c_w2_m04": ["collect", "নৌকার বৈঠা", "", "oar"],
	"c_w2_m05": ["collect", "একলা ঝিনুক", "", "shell"],
	"c_w2_m06": ["collect", "শেষের ফুল", "", "flower"],
	"c_w2_m07": ["collect", "মাঝের পালক", "", "feather"],
	"c_w2_m08": ["collect", "ট্রেনের টিকিট", "", "ticket"],
	"c_w2_m09": ["collect", "মাঝের লাল রত্ন", "", "gem_red"],
	"c_w2_m10": ["collect", "ঘাটের পাল", "", "sail"],
	"c_w2_m11": ["collect", "জেলের মাছ", "", "fish"],
	"c_w2_m12": ["collect", "ঘাটের চিঠি", "", "letter"],
	"c_w2_m13": ["collect", "পাহাড়ের পাতা", "", "leaf"],
	"c_w2_m14": ["collect", "বনের জোনাকি", "", "firefly"],
	"c_w2_m15": ["collect", "বন্ধুত্বের মুকুট", "", "crown"],
	"c_w2_m16": ["collect", "লাম-আলিফের ফিতে", "", "ribbon"],
	"c_w2_m17": ["collect", "বইয়ের পাতা", "", "page"],
	"c_w3_m01": ["collect", "রহস্যের চাবি", "", "key"],
	"c_w3_m02": ["collect", "রাতের জোনাকি", "", "firefly"],
	"c_w3_m03": ["collect", "জোড়া তারা", "", "stars2"],
	"c_w3_m04": ["collect", "তিন তারার ট্রেন", "", "train"],
	"c_w3_m05": ["collect", "আকাশের পালক", "", "feather"],
	"c_w3_m06": ["collect", "সাজানো রত্ন", "", "gems3"],
	"c_w3_m07": ["collect", "আলোর পাতা", "", "leaf"],
	"c_w3_m08": ["collect", "রহস্যের মুকুট", "", "crown"],
	"c_w4_m01": ["collect", "যবরের পাপড়ি", "", "flower"],
	"c_w4_m02": ["collect", "যবরের ঝিনুক", "", "shell"],
	"c_w4_m03": ["collect", "যবরের পাতা", "", "leaf"],
	"c_w4_m04": ["collect", "যবরের তারা", "", "star"],
	"c_w4_m05": ["collect", "যেরের ফোঁটা", "", "drop"],
	"c_w4_m06": ["collect", "যেরের পালক", "", "feather"],
	"c_w4_m07": ["collect", "যেরের বৈঠা", "", "oar"],
	"c_w4_m08": ["collect", "যেরের ফুল", "", "flower"],
	"c_w4_m09": ["collect", "পেশের মেঘ", "", "cloud"],
	"c_w4_m10": ["collect", "পেশের পাহাড়ি পাতা", "", "leaf"],
	"c_w4_m11": ["collect", "পেশের আকাশ-রত্ন", "", "gem_blue"],
	"c_w4_m12": ["collect", "পেশের তারা", "", "star"],
	"c_w4_m13": ["collect", "তিন সুরের ঝিনুক", "", "shell"],
	"c_w4_m14": ["collect", "তিন ধ্বনির মাছ", "", "fish"],
	"c_w4_m15": ["collect", "কারখানার চাকা", "", "wheel"],
	"c_w4_m16": ["collect", "দোয়েলের চিঠি", "", "letter"],
	"c_w4_m17": ["collect", "অভিযানের পাল", "", "sail"],
	"c_w4_m18": ["collect", "হরকতের মুকুট", "", "crown"],
	# Worlds 5-7: তানবীনের পাহাড়, শব্দের মাঠ, খাড়া হরকতের মিনার
	"m5_flags": ["milestone", "জোড়া পতাকা", "তানবীনের ৪টা মিশন শেষে", "bunting"],
	"m5_drums": ["milestone", "জোড়া ঢোল", "তানবীনের ৮টা মিশন শেষে", "pot"],
	"m5_hill": ["milestone", "তানবীনের পাহাড়", "তানবীনের ১৬টা মিশন শেষে", "lantern_post"],
	"m6_sign": ["milestone", "শব্দের ফলক", "শব্দের ৩টা মিশন শেষে", "fence"],
	"m6_stall": ["milestone", "বইয়ের দোকান", "শব্দের ৬টা মিশন শেষে", "hut"],
	"m6_field": ["milestone", "শব্দের মাঠ", "শব্দের ১২টা মিশন শেষে", "bunting"],
	"m7_poles": ["milestone", "খাড়া বাঁশ", "খাড়া হরকতের ৪টা মিশন শেষে", "fence"],
	"m7_kite": ["milestone", "লম্বা সুতোর ঘুড়ি", "খাড়া হরকতের ৮টা মিশন শেষে", "bunting"],
	"m7_minaret": ["milestone", "মিনার", "খাড়া হরকতের ১৬টা মিশন শেষে", "lantern_post"],
	"c_w5_m01": ["collect", "দুই যবরের পাপড়ি", "", "flower"],
	"c_w5_m02": ["collect", "দুই যবরের ঝিনুক", "", "shell"],
	"c_w5_m03": ["collect", "দুই যবরের পাতা", "", "leaf"],
	"c_w5_m04": ["collect", "দুই যবরের তারা", "", "star"],
	"c_w5_m05": ["collect", "দুই যেরের ফোঁটা", "", "drop"],
	"c_w5_m06": ["collect", "দুই যেরের পালক", "", "feather"],
	"c_w5_m07": ["collect", "দুই যেরের বৈঠা", "", "oar"],
	"c_w5_m08": ["collect", "দুই যেরের ফুল", "", "flower"],
	"c_w5_m09": ["collect", "দুই পেশের মেঘ", "", "cloud"],
	"c_w5_m10": ["collect", "দুই পেশের পাতা", "", "leaf"],
	"c_w5_m11": ["collect", "দুই পেশের রত্ন", "", "gem_red"],
	"c_w5_m12": ["collect", "দুই পেশের তারা", "", "star"],
	"c_w5_m13": ["collect", "জোড়া সুরের ঝিনুক", "", "shell"],
	"c_w5_m14": ["collect", "তফাতের মাছ", "", "fish"],
	"c_w5_m15": ["collect", "তানবীনের পাল", "", "sail"],
	"c_w5_m16": ["collect", "তানবীনের মুকুট", "", "crown"],
	"c_w6_m01": ["collect", "প্রথম শব্দের পাতা", "", "page"],
	"c_w6_m02": ["collect", "হিজ্জের চিঠি", "", "letter"],
	"c_w6_m03": ["collect", "শব্দের তারা", "", "star"],
	"c_w6_m04": ["collect", "ভাঙা শব্দের রত্ন", "", "gem_red"],
	"c_w6_m05": ["collect", "ঘাটের শব্দ-টিকিট", "", "ticket"],
	"c_w6_m06": ["collect", "আইনের পালক", "", "feather"],
	"c_w6_m07": ["collect", "রাস্তার টিকিট", "", "ticket"],
	"c_w6_m08": ["collect", "কাফের ঝিনুক", "", "shell"],
	"c_w6_m09": ["collect", "পাহাড়ের চারা", "", "sprout"],
	"c_w6_m10": ["collect", "শেষ সারির ফুল", "", "flower"],
	"c_w6_m11": ["collect", "শব্দের পাল", "", "sail"],
	"c_w6_m12": ["collect", "শব্দের মুকুট", "", "crown"],
	"c_w7_m01": ["collect", "খাড়া যবরের বাঁশ", "", "stick"],
	"c_w7_m02": ["collect", "খাড়া যবরের ঝিনুক", "", "shell"],
	"c_w7_m03": ["collect", "খাড়া যবরের পাতা", "", "leaf"],
	"c_w7_m04": ["collect", "খাড়া যবরের তারা", "", "star"],
	"c_w7_m05": ["collect", "খাড়া যেরের ফোঁটা", "", "drop"],
	"c_w7_m06": ["collect", "খাড়া যেরের পালক", "", "feather"],
	"c_w7_m07": ["collect", "খাড়া যেরের বৈঠা", "", "oar"],
	"c_w7_m08": ["collect", "খাড়া যেরের ফুল", "", "flower"],
	"c_w7_m09": ["collect", "উল্টা পেশের মেঘ", "", "cloud"],
	"c_w7_m10": ["collect", "উল্টা পেশের পাতা", "", "leaf"],
	"c_w7_m11": ["collect", "উল্টা পেশের রত্ন", "", "gem_red"],
	"c_w7_m12": ["collect", "উল্টা পেশের তারা", "", "star"],
	"c_w7_m13": ["collect", "লম্বা সুরের ঝিনুক", "", "shell"],
	"c_w7_m14": ["collect", "টানা সুরের মাছ", "", "fish"],
	"c_w7_m15": ["collect", "মিনারের পাল", "", "sail"],
	"c_w7_m16": ["collect", "মিনারের মুকুট", "", "crown"],
}
## The 17 keepsakes of World 1's old missions, for the levels of stage 1: an ear of rice, the feather, the fish ...
const STAGE1_KEEPSAKES: Array[String] = ["04", "10", "06", "11", "15", "01", "13", "07", "12", "02", "14", "08", "05", "09", "16", "03", "17"]


## One prize: ours, or one a later stage brings along; []: there is none of this name.
static func _def(id: String) -> Array:
	if DEFS.has(id):
		return DEFS[id]
	for one: RefCounted in StageBook.later():
		if one.rewards().has(id):
			return one.rewards()[id]
	return []


static func _or(one: Array, other: Array) -> Array:
	return one if not one.is_empty() else other


static func _later_ids() -> Array:
	var out: Array = []
	for one: RefCounted in StageBook.later():
		out.append_array(one.rewards().keys())
	return out


## What a mission leaves in the child's bag ("" for none).
static func keepsake(mission_id: String) -> String:
	if mission_id.begins_with("s1_l"):
		var n := int(mission_id.right(2))
		return "c_w1_m" + STAGE1_KEEPSAKES[n - 1] if n <= STAGE1_KEEPSAKES.size() else "c_" + mission_id
	return "c_" + mission_id if not _def("c_" + mission_id).is_empty() else ""


## The mission or level that leaves this thing (stage 1 gives World 1's old keepsakes in its own order).
static func mission_of(thing: String) -> String:
	if thing.begins_with("c_s2_end_"):
		return "s2_l24"
	if thing.begins_with("c_w1_m") and Curriculum.stage1_on():
		return "s1_l%02d" % (STAGE1_KEEPSAKES.find(thing.right(2)) + 1)
	return thing.substr(2)


const CHAPTER_REWARDS := {1: "jackfruit_tree", 2: "lotus_pond", 3: "swing", 4: "palm_tree"}
const REVISION_REWARDS: Array[String] = ["bunting", "lantern_post", "bird_house", "firefly_jar"]
const STAR_PREFIX := "star_"
## Missions done -> the village area that opens (the 17-step village story,
## see VillageStory). Areas a save already has are never taken away.
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
static var MILESTONES: Dictionary = VillageStory.milestones()
static var MILESTONES_W2: Dictionary = VillageStory.milestones("joined")
static var MILESTONES_W3: Dictionary = VillageStory.milestones("muqattaat")
static var MILESTONES_W4: Dictionary = VillageStory.milestones("harakat")
static var MILESTONES_W5: Dictionary = VillageStory.milestones("tanween")
static var MILESTONES_W6: Dictionary = VillageStory.milestones("mashq_harakat")
static var MILESTONES_W7: Dictionary = VillageStory.milestones("khari")


static func _data() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(KEY, {})
	var data: Dictionary = (saved as Dictionary).duplicate(true) if saved is Dictionary else {}
	if not (data.get("got", null) is Array):
		data["got"] = []
	if not (data.get("new", null) is Array):
		data["new"] = []
	return data


static func has(id: String) -> bool:
	return (_data()["got"] as Array).has(id)


static func got() -> Array:
	return _data()["got"]


## Adds a reward once; returns true when it is new.
static func grant(id: String) -> bool:
	var data := _data()
	var list: Array = data["got"]
	if list.has(id):
		return false
	list.append(id)
	(data["new"] as Array).append(id)
	SaveManager.set_setting(KEY, data)
	return true


## (Journey.start_anew, for testing: a child never loses anything.)
static func take_back(id: String) -> void:
	var data := _data()
	(data["got"] as Array).erase(id)
	(data["new"] as Array).erase(id)
	SaveManager.set_setting(KEY, data)


## Opens every village area the missions done so far have earned (also for
## saves from before the areas existed). Returns the new ones.
static func grant_milestones() -> Array[String]:
	var journey: Script = load("res://scripts/learning/journey.gd")
	var out: Array[String] = []
	var done := int(journey.call("done_count", "letters"))
	for need in MILESTONES.keys():
		if done >= int(need) and grant(str(MILESTONES[need])):
			out.append(str(MILESTONES[need]))
	for pair in [["joined", MILESTONES_W2], ["muqattaat", MILESTONES_W3], ["harakat", MILESTONES_W4],
			["tanween", MILESTONES_W5], ["mashq_harakat", MILESTONES_W6], ["khari", MILESTONES_W7]]:
		var done_w := int(journey.call("done_count", str(pair[0])))
		var table: Dictionary = pair[1]
		for need in table.keys():
			if done_w >= int(need) and grant(str(table[need])):
				out.append(str(table[need]))
	return out


static func is_new(id: String) -> bool:
	return (_data()["new"] as Array).has(id)


static func has_new(kind: String = "") -> bool:
	for id in _data()["new"]:
		if kind.is_empty() or kind_of(str(id)) == kind:
			return true
	return false


## The ids of a kind that came since the child looked last.
static func fresh(kind: String) -> Array:
	return (_data()["new"] as Array).filter(func(id: Variant) -> bool: return kind_of(str(id)) == kind)


static func mark_seen(kind: String = "") -> void:
	var data := _data()
	var keep: Array = []
	for id in data["new"]:
		if not kind.is_empty() and kind_of(str(id)) != kind:
			keep.append(id)
	data["new"] = keep
	SaveManager.set_setting(KEY, data)


static func kind_of(id: String) -> String:
	if id.begins_with(STAR_PREFIX):
		return "collect"
	return str((_or(_def(id), ["", "", "", ""]) as Array)[0])


static func name_of(id: String) -> String:
	if id.begins_with(STAR_PREFIX):
		var letter: Dictionary = ListenManager.get_letter(id.substr(STAR_PREFIX.length()))
		return Lang.f("%s-এর সোনালি তারা", str(letter.get("bangla", "")))
	return str((_or(_def(id), ["", id, "", ""]) as Array)[1])


static func why_of(id: String) -> String:
	if id.begins_with(STAR_PREFIX):
		return "দুর্বল হরফ পাকা হলে"
	return str((_or(_def(id), ["", "", "", ""]) as Array)[2])


static func look_of(id: String) -> String:
	if id.begins_with(STAR_PREFIX):
		return "star"
	return str((_or(_def(id), ["", "", "", ""]) as Array)[3])


## Collection order: every mission item (got or not), then letter stars.
static func collection_ids() -> Array[String]:
	var out: Array[String] = []
	for id in DEFS.keys() + _later_ids():
		if str(id).begins_with("c_") and (Curriculum.stage1_on() or not str(id).begins_with("c_s1_")) and (Curriculum.stage2_on() or has(str(id)) or not str(id).begins_with("c_s2_")) and (Curriculum.stage3_on() or has(str(id)) or not str(id).begins_with("c_s3_")):
			if has(str(id)) or not Curriculum.stage2_on() or Curriculum.is_stage(Curriculum.world_of_id(mission_of(str(id)))) and Curriculum.mission_index(mission_of(str(id))) >= 0:      # (keepsakes of the older Worlds: only who has won one sees it)
				out.append(str(id))
	out.sort()
	if Curriculum.stage1_on():   # (its levels stand first, in their order)
		for i in range(Curriculum.STAGE1.size() - 1, -1, -1):
			var id := keepsake(str(Curriculum.STAGE1[i]["id"]))
			out.erase(id)
			out.push_front(id)
	for id in got():
		if str(id).begins_with(STAR_PREFIX):
			out.append(str(id))
	return out


static func count_got(kind: String) -> int:
	var n := 0
	for id in got():
		if kind_of(str(id)) == kind:
			n += 1
	return n
