extends RefCounted
## GameFrame - what stands at the top of a lesson and of every learning game, in
## one look: the mission's ribbon, its steps as round pictures, and (in a game)
## a cream pill that says in three words what to do and plays the sound again.

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")

const STEP_ICONS := {"intro": "i_book", "practice": "i_kite", "run": "i_field", "special": "i_flame", "check": "medal", "celebrate": "i_chest",
	"story": "i_book", "signs": "i_map", "trace": "i_pencil", "dot_board": "i_flame", "sand_trace": "i_pencil", "three_fish": "i_waves", "three_ghats": "i_flame", "ant_path": "i_map", "ant_food": "i_garage", "memory": "i_photo", "story_book": "i_book", "ending": "i_chest",
	"story_who": "i_book", "sugar_dots": "i_photo", "dew_dots": "i_flame", "dot_make": "i_flame", "dot_fix": "i_book", "birds_end": "i_chest", "story_birds": "i_book", "bubble_dots": "i_waves", "ant_store": "i_garage", "ant_letters": "i_pencil", "duck_cross": "i_waves", "odd_one": "i_photo", "lantern_find": "i_flame", "missing_one": "i_photo", "page_dots": "i_book", "page_find": "i_flame", "page_fill": "i_photo", "page_read": "i_book", "page_hard": "i_book", "page_tan": "i_waves", "story_hudhud": "i_book", "know_hudhud": "i_photo", "story_news": "i_book", "dot_hunt": "i_flame", "page_six": "i_book",
	"canal_open": "i_map", "water_leaves": "i_waves", "water_trace": "i_pencil", "lost_signs": "i_map", "canal_end": "i_chest",
	"boat_open": "i_map", "boat_ghats": "i_flame", "boat_row": "i_waves", "bamboo_load": "i_garage", "clay_trace": "i_pencil", "boat_end": "i_chest",
	"night_open": "i_map", "glow_find": "i_flame", "garden_walk": "i_map", "light_trace": "i_pencil", "lamps": "i_flame", "night_end": "i_chest",
	"bridge_open": "i_map", "deck_find": "i_photo", "rope_bind": "i_garage", "bridge_build": "i_garage", "wood_trace": "i_pencil", "teacher": "i_book", "bridge_end": "i_chest",
	"story_two": "i_book", "good_deeds": "i_chest", "families": "i_photo", "bridge_cross": "i_map", "fifteen": "i_chest",
	"map_open": "i_map", "map_draw": "i_map", "ink_trace": "i_pencil", "map_end": "i_chest",
	"gate_open": "i_map", "mango_tags": "i_photo", "basket_sort": "i_garage", "leaf_trace": "i_pencil", "kite_found": "i_chest",
	"kite_make": "i_garage", "kite_letters": "i_photo", "kite_fly": "i_flame", "sky_trace": "i_pencil", "cloud": "i_waves", "sky_view": "i_chest",
	"story_sun": "i_book", "story_letter": "i_book", "post_man": "i_garage", "rail_ways": "i_flame", "coach_letters": "i_photo", "train": "i_garage", "window_trace": "i_pencil", "train_end": "i_chest",
	"story_council": "i_book", "sweet_letters": "i_photo", "shop": "i_garage", "sweet_make": "i_photo", "sweet_shop": "i_garage", "sugar_trace": "i_pencil", "sweet_gift": "i_chest",
	"story_gift": "i_book", "flag_letters": "i_photo", "flag_make": "i_garage", "story_throne": "i_book", "story_glass": "i_book", "story_wind": "i_book", "story_works": "i_book", "letter_search": "i_map", "wind_maze": "i_field", "wood_puzzle": "i_garage", "library_make": "i_home", "library_old": "i_chest", "story_aqsa": "i_book", "story_farewell": "i_book", "fair_eve": "i_chest", "invite": "i_chest", "feast_fair": "i_flame", "feast_letters": "i_book", "feast_story": "i_book", "feast_certificate": "medal", "next_land": "i_map", "letter_detective": "i_field", "be_teacher": "i_photo", "ant_ways": "i_map", "light_final": "medal", "look_again": "i_book", "picture_book": "i_chest", "glow_ways": "i_flame", "light_boat": "i_waves", "water_light": "i_chest", "dot_wheel": "i_flame", "dot_works": "i_garage", "cards_blown": "i_chest", "cart_ride": "i_map", "letters29": "i_chest",
	"fair_day": "i_map", "way_choose": "i_map", "cart_cross": "i_garage", "fair_lamps": "i_flame", "fair_lights": "i_chest", "all_letters": "i_chest"}
## The steps of stage 2 have the picture of a thing (assets/premium/ui/rewards), so each game is known by it.
const STEP_THINGS := {"town_arrival": "sail", "book_gift": "town_kitab", "shape_hands": "rope", "shape_rooms": "hut", "shape_sails": "sail", "shape_sew": "thread", "shape_fish": "fish", "shape_count": "dot_box", "shape_locks": "key", "shape_leaves": "page", "shape_find": "stars2", "shape_pairs": "letter_book", "shape_fix": "magnifier", "shape_ink": "town_qalam", "shape_slip": "bag_certificate", "book_page": "bag_book",
	"town_quiz": "camera", "box_open": "gems3", "shape_dots": "dot_box", "shape_dots_2": "dot_box", "shape_boxes": "sweets", "shape_boats": "boat", "shape_shelf": "library", "shape_table": "bag_album", "shape_shelve": "library", "shape_deep": "fish", "shape_bubbles": "gem_blue", "shape_fountain": "town_fountain", "shape_gears": "wheel", "shape_tubes": "drop", "shape_lamp": "town_starlamp", "shape_tinker": "gems3", "town_half": "bag_album", "shape_scope": "town_skytube", "shape_skymap": "compass", "shape_orbs": "glow_lamp", "shape_glide": "feather", "shape_sky": "stars2", "shape_rover": "town_rover", "shape_dust": "paw", "shape_beam": "glow_lamp", "shape_seat": "magnifier", "shape_rings": "compass", "shape_dome": "stars2", "shape_keys": "key", "shape_lift": "library", "shape_dials": "wheel", "shape_search": "town_bluelamp", "shape_pull": "town_kitab", "shape_blue": "page", "shape_hide": "camera", "shape_shake": "rope", "shape_train": "train", "shape_clock": "compass", "shape_span": "star", "shape_mybook": "bag_book", "shape_table_2": "bag_album", "shape_table_3": "bag_album", "shape_chest": "town_bigstar", "town_keys": "town_keys", "shape_family": "basket", "shape_thinker": "wheel", "shape_secret": "gems3", "shape_class": "town_teach", "shape_desks": "ribbon", "shape_asker": "letter", "shape_together": "flower", "last_river": "boat", "last_wheel": "wheel", "last_six": "ribbon", "last_door": "town_door", "town_album": "bag_album", "shape_prize": "town_medal", "shape_canal": "drop", "shape_paddles": "wheel", "shape_gates": "flower", "shape_lens": "magnifier", "shape_seal": "town_seal", "shape_letter": "letter", "shape_mend": "sprout", "shape_potter": "pot", "shape_paint": "paint", "shape_carve": "stick", "shape_maze": "gems3", "shape_door": "village_house", "shape_covers": "camera", "shape_press": "bag_book", "shape_mosaic": "gems3", "shape_trolley": "train", "shape_buyers": "basket", "shape_gap": "gem_green", "shape_blot": "drop", "shape_odd": "gem_red", "shape_pot": "pot",
	"shape_wheel": "wheel", "shape_stamp": "camera", "shape_sum": "thread", "shape_stars": "star", "shape_moon": "sky_night", "shape_judge": "crown", "sage_story": "compass", "word_meet": "ticket", "six_meet": "ribbon", "face_meet": "shell", "tale_open": "lantern_post", "tale_mid": "lantern_post", "tale_end": "lantern_post",
	"town_end": "bunting", "town_certificate": "bag_certificate", "town_farewell": "town_medal",
	# stage 3
	"isle_arrival": "town_boat", "isle_open": "lantern_post", "isle_open_b": "isle_key", "isle_open_c": "isle_book", "isle_open_d": "town_teach", "isle_mid": "lantern_post", "isle_end": "isle_book", "isle_blueprint": "isle_book", "isle_lifter": "isle_book", "isle_finale": "wheel", "isle_part": "isle_part1", "isle_reveal": "compass", "isle_living": "isle_book", "isle_done": "isle_inventor", "shed_play": "isle_mallet", "mk_meet": "isle_link", "mk_make": "isle_planks", "mk_open": "letter_book", "mk_open_b": "letter_book", "mk_planks": "isle_planks", "mk_lens": "magnifier", "mk_gears": "isle_cog", "mk_check": "star", "mk_quiz": "camera", "mk_deep": "fish", "mk_crane": "isle_winch", "mk_store": "library", "mk_bridge": "isle_bridge", "mk_rafts": "stick", "mk_cable": "rope", "mk_ride": "isle_lift", "mk_ropes": "rope", "mk_plan": "page", "mk_winch": "isle_winch", "mk_hands": "town_teach", "mk_canal": "drop", "mk_wagons": "train", "mk_scoops": "isle_wheel", "mk_whirl": "isle_wheel", "mk_stones": "paw", "mk_tunnel": "isle_cave", "mk_echo": "shell", "mk_spokes": "wheel", "mk_maze": "isle_drop", "mk_gate": "key", "mk_lamps": "glow_lamp", "mk_lock": "key", "mk_clock": "isle_clock", "mk_fit": "isle_cog", "mk_tram": "train", "mk_rings": "isle_cog", "mk_fault": "magnifier", "mk_ribbon": "ribbon", "mk_wind": "isle_wind", "mk_sew": "thread", "mk_hoist": "isle_sail", "mk_sailing": "boat", "mk_tight": "isle_rope", "mk_cross": "isle_hang", "mk_pull": "isle_mill", "mk_leaves": "leaf", "mk_discs": "dot_box", "mk_climb": "isle_lift", "mk_baskets": "basket", "mk_lift": "isle_lift", "mk_hide": "firefly", "mk_path": "isle_lantern", "mk_petals": "isle_lily", "mk_lake": "boat", "mk_crystals": "isle_crystal", "mk_mirrors": "isle_crystal", "mk_groups": "letter_book", "mk_mist": "cloud", "mk_way": "compass", "mk_crate": "isle_winch", "mk_differ": "magnifier", "mk_ascend": "isle_lift", "mk_sky": "isle_gondola", "mk_dial": "isle_compass", "mk_memories": "isle_memory", "mk_key_plan": "page", "mk_key_frame": "isle_mallet", "mk_key_gems": "gems3", "mk_key_shaft": "key", "mk_exam_1": "letter_book", "mk_exam_2": "shell", "mk_exam_3": "magnifier", "mk_exam_4": "isle_planks", "mk_exam_5": "isle_reader", "mk_install": "isle_cog", "mk_teach": "town_teach"}
## The picture of a step; a later stage tells its own (StageDef.pictures).
static func thing_of(step: String) -> String:
	return str(STEP_THINGS[step]) if STEP_THINGS.has(step) else preload("res://scripts/learning/stage_book.gd").picture_of(step)


## What the child does in each game, for the pill (Doel says the long line).
const TASKS := {
	"firefly": "শুনে জোনাকি ধরো", "boat_race": "শুনে ঘাটে নৌকা নাও", "butterfly": "শুনে প্রজাপতি ধরো", "trace": "শুনে হরফটা আঁকো",
	"shape_hands": "পাশের বন্ধুকে ছোঁও", "last_river": "ঠিক তোরণ দিয়ে নৌকা নাও", "last_wheel": "চাকা ঘুরিয়ে উত্তর দাও", "last_six": "ডাকা বন্ধুকে ছোঁও", "last_door": "উত্তর দিয়ে দরজা খোলো", "shape_prize": "সিন্দুকটা খোলো", "shape_class": "বোর্ডে ঠিক ফলকটা দাও", "shape_desks": "চার বন্ধুকে সাহায্য করো", "shape_asker": "নিজে একটা প্রশ্ন বানাও", "shape_together": "ফলক ঠিক ঘরে বসাও", "shape_family": "একই হরফ এক থালায়", "shape_thinker": "যন্ত্র ঠিক, না ভুল?", "shape_secret": "বাক্সের ধাঁধার উত্তর দাও", "shape_chest": "ছয় চাবিতে ছয় তালা খোলো", "shape_clock": "কাঁটা ঠিক ফলকে নাও", "shape_span": "ঠিক ফলক ছুঁয়ে সেতু গড়ো", "shape_mybook": "নিজের বই বানাও", "shape_table_2": "বইয়ের টেবিল", "shape_table_3": "বইয়ের টেবিল", "shape_hide": "লুকানো বন্ধুকে খোঁজো", "shape_shake": "দুই পাশের বন্ধুকে ছোঁও", "shape_train": "বন্ধুকে ট্রেনে তোলো", "shape_search": "আলো নিয়ে ফলক খোঁজো", "shape_pull": "ঠিক বইটা টানো", "shape_blue": "নীল আলোয় হরফ খোঁজো", "shape_keys": "ঠিক চাবি দিয়ে খোলো", "shape_lift": "বইটা কোন তলায় যাবে?", "shape_dials": "চাকতি ঘুরিয়ে মেলাও", "shape_seat": "হামযা খুঁজে বের করো", "shape_rings": "বলয় ঘুরিয়ে মেলাও", "shape_dome": "উত্তর দিয়ে গম্বুজ জ্বালাও", "shape_rover": "ঠিক ফলকের কাছে গাড়ি নাও", "shape_dust": "ধুলা সরিয়ে দেখো", "shape_beam": "ঠিক আয়নাটা ছোঁও", "shape_orbs": "দেখে মনে রাখো", "shape_glide": "ঠিক রিংয়ের ভেতর দিয়ে ওড়ো", "shape_sky": "উত্তর দিয়ে আকাশ সাজাও", "shape_scope": "নল ঘুরিয়ে ফলক খোঁজো", "shape_skymap": "মানচিত্রের টুকরা বসাও", "shape_gears": "ঠিক গিয়ারটা বসাও", "shape_tubes": "ঠিক নলের চাকা ঘোরাও", "shape_lamp": "ফলক দিয়ে তারা জ্বালাও", "shape_tinker": "যা খুশি চালিয়ে দেখো", "shape_deep": "ঠিক ফলকটা তুলে আনো", "shape_bubbles": "ঠিক বুদবুদটা ফাটাও", "shape_fountain": "ফলক বসিয়ে ফোয়ারা চালাও", "shape_leaves": "ঠিক পাতাটা ছোঁও", "shape_count": "গুনে নুকতা বসাও", "shape_locks": "ঠিক চেহারা দিয়ে তালা খোলো", "shape_sails": "ঠিক পালটা তোলো", "shape_sew": "ঠিক টুকরা দিয়ে পাল সেলাই করো", "shape_fish": "ঠিক মাছটা ছোঁও", "shape_rooms": "হরফটা ঘরে নাও", "shape_find": "একই হরফের সব চেহারা ছোঁও", "shape_pairs": "একই চেহারার দুই পাতা খোঁজো", "shape_fix": "কোন ঘরে ভুল হরফ বসেছে?", "shape_ink": "কলম দিয়ে লেখো", "shape_slip": "কোন ফলকটা ভুল?", "shape_check": "নিজে নিজে করো", "shape_dots": "নাম শুনে নুকতা দাও", "shape_boxes": "যার বাক্স তার কাছে দাও", "shape_boats": "ঠিক নৌকাটা ছোঁও", "shape_shelf": "যার ঘর তার কাছে দাও", "shape_table": "বইয়ের টেবিল", "shape_shelve": "যার তাক, সেখানে রাখো", "shape_canal": "পানির পথ বানাও", "shape_paddles": "চাকায় পাখা বসাও", "shape_gates": "ঠিক গেটটা খোলো", "shape_lens": "কাচ দিয়ে খোঁজো", "shape_seal": "নিজের সিল বানাও", "shape_letter": "মোমের তালা খোলো", "shape_mend": "পাত্রটা জোড়া দাও", "shape_potter": "নিজের পাত্র গড়ো", "shape_paint": "পাত্রে রং দাও", "shape_carve": "কাঠে হরফ কাটো", "shape_maze": "ঠিক দরজাটা ছোঁও", "shape_door": "দরজার টুকরা বসাও", "shape_covers": "মলাটটা খোঁজো", "shape_press": "বই বাঁধাই করি", "shape_mosaic": "নকশাটা পূর্ণ করো", "shape_trolley": "ট্রলি কোন ঘরে যাবে?", "shape_buyers": "যেটা চায়, সেই বইটা দাও", "shape_gap": "খালি ঘরে কে বসবে?", "shape_blot": "আঙুল ঘষে কালি মোছো", "shape_odd": "কে সবার থেকে আলাদা?", "shape_pot": "ঠিক চেহারাটা ছোঁও", "shape_wheel": "ঠিক চেহারাটা ছোঁও", "shape_stamp": "সিলের ছাপটা মনে রাখো", "shape_sum": "দুটো মিলে কোনটা হবে?", "shape_stars": "ডান থেকে তারা জুড়ে দাও", "shape_moon": "ঠিক চেহারাটা ছোঁও", "shape_judge": "দোয়েল ঠিক বসিয়েছে, না ভুল?", "shape_dots_2": "নাম শুনে নুকতা দাও",
	"dots": "শুনে নুকতা বসাও", "detective": "শুনে দরজা খোলো", "memory": "জোড়া মেলাও", "puzzle": "শুনে হরফ জোড়া দাও",
	"fishing": "শুনে মাছ ধরো", "treasure": "শুনে গুপ্তধন খোঁজো", "nest": "শুনে খড়কুটো আনো", "train": "শুনে বগি জোড়ো",
	"fruit": "শুনে ফল পাড়ো", "balloon": "শুনে বেলুন ধরো", "rainbow": "শুনে মেঘ ছোঁও", "hideseek": "শুনে বন্ধু খোঁজো",
	"cloud": "শুনে মেঘ সরাও", "shop": "শুনে কার্ড দাও", "home": "শুনে পথ দেখাও", "teacher": "ঠিক, না ভুল?",
	"join": "দুই হরফ জোড়ো", "morph": "ঠিক রূপটা বসাও", "jtrain": "ডান থেকে বগি জোড়ো", "missing": "শুনে হরফ বসাও",
	"separate": "আলাদা করে খোঁজো", "bridge": "কে হাত ধরতে পারে?", "family": "দুই রূপ মেলাও", "wrongjoin": "ঠিক, না ভুল?",
	"door": "শুনে দরজা খোলো", "path": "শুনে পাথরে পা দাও", "stars": "ডান থেকে তারা জোড়ো", "mqtrain": "ডান থেকে বগি জোড়ো",
	"mqseparate": "আলাদা করে খোঁজো", "factory": "শুনে হরকত বসাও", "compare": "শুনে ঠিকটা ছোঁও", "road": "শুনে রাস্তা বাছো",
	"missingh": "শুনে হরকত বসাও", "selfread": "নিজে পড়ো, তারপর শোনো", "pair": "শুনে ঠিকটা ছোঁও", "wrongmark": "ঠিক, না ভুল?",
	"learning_check": "শুনে বা দেখে বলো", "signs": "ফলক ছুঁয়ে শোনো", "sugar_dots": "শুনে পাতাটা ছোঁও", "dew_dots": "শুনে ফোঁটা বসাও", "dot_make": "নুকতা বসিয়ে দেখো", "dot_fix": "ঠিক, না ভুল?", "bubble_dots": "বুদবুদ বসিয়ে দেখো", "ant_store": "নুকতা আছে, না নেই?", "ant_letters": "আঙুলে হরফ আঁকো", "duck_cross": "শুনে পাতা ছোঁও", "odd_one": "কোনটা আলাদা?", "lantern_find": "আলো নিয়ে হরফ খোঁজো", "missing_one": "কোনটা হারিয়ে গেছে?", "dot_board": "শুনে নুকতা বসাও", "sand_trace": "বালিতে হরফ লেখো", "three_fish": "শুনে মাছ ধরো", "three_ghats": "শুনে ঘাটে নৌকা নাও", "ant_path": "শুনে পাথর বাছো", "ant_food": "খাবার বাড়ি নিয়ে যাই",
	"glow_find": "শুনে জোনাকি ছোঁও", "garden_walk": "শুনে পথ বাছো", "light_trace": "আলো দিয়ে হরফ লেখো", "lamps": "শুনে বাতি জ্বালাও",
	"deck_find": "শুনে টুকরো ছোঁও", "rope_bind": "আঙুল দিয়ে দড়ি টানো", "bridge_build": "শুনে সাঁকো বানাও", "wood_trace": "রং দিয়ে হরফ লেখো",
	"families": "হরফটা কোন পরিবারের?", "bridge_cross": "সাঁকোয় হেঁটে চলো",
	"map_draw": "শুনে পথ আঁকো", "ink_trace": "তুলি দিয়ে হরফ লেখো",
	"mango_tags": "শুনে আম পাড়ো", "basket_sort": "শুনে ঠিক ঝুড়িতে দাও", "leaf_trace": "পাতায় হরফ লেখো",
	"kite_letters": "শুনে ঘুড়ি ছোঁও", "kite_fly": "শুনে ঠিক চাকতিতে ওড়াও", "sky_trace": "আকাশে হরফ লেখো",
	"coach_letters": "শুনে বগি ছোঁও", "post_man": "শুনে সিল বসাও", "rail_ways": "শুনে পথ জোড়া দাও", "window_trace": "জানালায় হরফ লেখো",
	"sweet_letters": "শুনে বয়াম ছোঁও", "sweet_make": "শুনে ছাঁচ বসাও", "sweet_shop": "শুনে বয়াম ছোঁও", "sugar_trace": "চিনিতে হরফ লেখো",
	"flag_letters": "শুনে নিশান ছোঁও", "flag_make": "শুনে হরফ বসাও", "glow_ways": "শুনে আলোর পথ বাছো", "light_boat": "বৈঠা টেনে এগোও", "dot_wheel": "যেমন শোনো, তেমন বসাও", "dot_works": "নুকতা বদলে বানাও", "letter_detective": "আলাদা কার্ডটা খোঁজো", "be_teacher": "ঠিক, নাকি আবার দেখবে?", "ant_ways": "নাম শুনে পাথর বসাও", "light_final": "শুনে হরফ ছোঁও", "look_again": "ছুঁয়ে নাম শোনো", "letter_search": "নাম শুনে কার্ডটা খুঁজে আনো", "wind_maze": "একই হরফের ঘরে নাও", "wood_puzzle": "টুকরাগুলো জোড়া দাও", "library_make": "শুনে জানালা বসাও", "cart_ride": "শুনে পথ বাছো", "fair_lamps": "শুনে বাতি জ্বালাও",
	"boat_ghats": "শুনে ঘাটে নৌকা নাও", "boat_row": "বৈঠা টেনে এগোও", "bamboo_load": "শুনে বাঁশ তোলো", "clay_trace": "মাটিতে হরফ লেখো",
	"water_leaves": "শুনে পাতা ছোঁও", "water_trace": "পানিতে হরফ লেখো", "lost_signs": "শুনে খুঁটিতে বসাও",
}


## The level that is played now (its number on the map); 0: none (a revision, a game of the play corner).
static var level: int = 0
## The little adventure of the day (Daily): the games know how far the child is (level), but no number stands on the ribbon.
static var daily: bool = false


## The green ribbon with a name that always fits; with a number, a golden disc hangs at its left.
static func ribbon(text: String, number: int = 0) -> Control:
	number = 0 if daily else number
	var made := Kit.ribbon(text, 760, 54)
	if number > 0:
		var disc := Kit.pic("disc_gold", Vector2(112, 112), Vector2(4, 2))
		disc.name = "Level"
		var digit := Kit.label(KidUI.bn(number), 54, Color("6B3F0A"), Color(1, 0.95, 0.7, 0.7))
		digit.position = Vector2(0, 6)
		digit.size = Vector2(112, 86)
		disc.add_child(digit)
		made.add_child(disc)
	made.name = "Ribbon"
	var title := made.get_node("Title") as Label
	title.position.y = 1.0
	if number > 0:
		title.position.x += 26.0   # (clear of the disc)
	var big := 54
	while big > 28 and Kit.font().get_string_size(Lang.t(title.text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > (570.0 if number <= 0 else 520.0):
		big -= 2
	title.add_theme_font_size_override("font_size", big)
	made.position = Vector2(420, 8)
	return made


## The mission's steps as a small trail of round pictures (no words): done steps
## are gold, the step now is big and green, later ones pale.
## Stage 2's levels are long: there the row shows the step before, this one large, the two that come, and how far
## one is ("৫/১৪"); a tap on that number shows the whole way.
static func fill_steps(row: HBoxContainer, steps: Array, current: String, whole: bool = false) -> void:
	for child in row.get_children():
		child.hide()   # (gone from the row's width at once)
		child.queue_free()
	var reached := true
	var long := steps.size() > 8 and steps.any(func(step: String) -> bool: return not thing_of(step).is_empty())
	var at := maxi(0, steps.find(current))
	if long:
		var count := Button.new()
		count.name = "Count"
		count.text = "%s/%s" % [KidUI.bn(at + 1), KidUI.bn(steps.size())]
		count.focus_mode = Control.FOCUS_NONE
		count.custom_minimum_size = Vector2(104, 64)
		count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		count.add_theme_font_override("font", Kit.font())
		count.add_theme_font_size_override("font_size", 34)
		for look: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			count.add_theme_color_override(look, Kit.GREEN)
		for look: String in ["normal", "hover", "pressed"]:
			count.add_theme_stylebox_override(look, KidUI.make_style(Color("FFFDF3"), Color("D9A441"), 4, 30, 6))
		count.pressed.connect(func() -> void: fill_steps(row, steps, current, not whole))
		row.add_child(count)
	for i in steps.size():
		var step: String = steps[i]
		var here := step == current
		if long and not whole and (i < at - 1 or i > at + 2):
			continue
		var dot := StepDot.new()
		dot.kind = str(STEP_ICONS.get(step, "i_book"))
		dot.thing = thing_of(step)
		dot.state = "here" if here else ("done" if reached else "later")
		dot.custom_minimum_size = (Vector2(90, 90) if long and not whole else Vector2(76, 76)) if here else (Vector2(58, 58) if not long or whole else Vector2(54, 54))
		dot.set_meta("step", step)
		row.add_child(dot)
		if here:
			reached = false
	row.position.x = 800.0 - Lang.room_of(row).x * 0.5


static func steps_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Steps"
	row.position = Vector2(470, 122)
	row.add_theme_constant_override("separation", 14)
	return row


class StepDot extends Control:
	const KitRef = preload("res://scripts/ui/kit/kit.gd")
	var kind: String = "i_book"
	var state: String = "later"
	var thing: String = ""
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var box := custom_minimum_size
		var art := box * 176.0 / 148.0
		add_child(KitRef.pic({"here": "disc_green", "done": "disc_gold"}.get(state, "disc_cream"), art, (box - art) * 0.5))
		var icon := KitRef.pic(kind, box * 0.66, box * 0.17)
		if not thing.is_empty():
			icon.texture = preload("res://scripts/learning/collectible_art.gd").picture(thing)
		icon.name = "Icon"
		add_child(icon)
		if state == "later":
			modulate = Color(1, 1, 1, 0.86)


## A letter's medallion: cream with a golden rim, the same for every letter (so
## that nothing but the letter tells them apart). open: 0 .. 1 shines and grows.
static func medallion(ci: CanvasItem, c: Vector2, r: float, t: float = 0.0, open: float = 0.0) -> void:
	var rr := r * (1.0 + 0.02 * sin(t * 2.6)) * (1.0 + 0.25 * open)
	var art := Vector2.ONE * rr * 2.0 * 176.0 / 148.0
	ci.draw_texture_rect(Kit.piece("disc_cream"), Rect2(c - art * 0.5, art), false)
	if open > 0.01:
		for k in 8:
			var a := TAU * float(k) / 8.0 + t
			ci.draw_circle(c + Vector2(cos(a), sin(a)) * rr * (1.1 + 0.4 * open), rr * 0.07 * (1.0 - open * 0.5), Color(1, 0.92, 0.45, 1.0 - open * 0.6))


## The medallion as a node, for games that keep their own buttons.
class Medal extends Control:
	const FrameRef = preload("res://scripts/learning/premium/game_frame.gd")
	var radius: float = 86.0
	var glow: Color = Color.TRANSPARENT
	var t: float = randf() * 9.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		if glow.a > 0.0:
			for k in 4:
				SmallShapes.circle(self, size * 0.5, radius * (1.12 + 0.16 * float(k) + 0.03 * sin(t * 3.0)), Color(glow, glow.a / float(k + 1.5)))
		FrameRef.medallion(self, size * 0.5, radius, t)


## "শুনে মাছ ধরো": touched, the sound plays again. The rounds are beads on its lower edge.
class TaskPill extends Kit.PressButton:
	const KitRef = preload("res://scripts/ui/kit/kit.gd")
	const TALL := 84.0
	var beads: Control
	var _word: Label
	var _paper: Control
	var _sound: Array[Control] = []

	## A question for the eyes: there is nothing to hear again, so no speaker either.
	func mute(on: bool) -> void:
		for part in _sound:
			part.visible = not on
		_word.position.x = 64.0 if on else 98.0

	## Other words in the same room.
	func say(text: String) -> void:
		var big := 40
		var need: float = KitRef.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x + 150.0
		if need > size.x and _paper:         # (wide enough for the words, up to a little more than the ribbon)
			_widen(minf(780.0, need))
		while big > 22 and KitRef.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > size.x - 128.0:
			big -= 1
		_word.text = text
		_word.add_theme_font_size_override("font_size", big)

	func _widen(wide: float) -> void:
		position.x -= (wide - size.x) * 0.5 * scale.x
		size.x = wide
		custom_minimum_size.x = wide
		pivot_offset = size * 0.5
		var art := _paper.get_parent()
		_paper.queue_free()
		_paper = KitRef.patch("pill_cream", Vector2(wide + 20.0, TALL + 20.0), Vector2(-10, -7))
		art.add_child(_paper)
		art.move_child(_paper, 0)
		_word.size.x = wide - 128.0
		beads.size.x = wide
		beads.queue_redraw()

	func setup(text: String, game: Object) -> Button:
		var wide := maxf(300.0, KitRef.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x + 176.0)
		size = Vector2(wide, TALL)
		custom_minimum_size = size
		pivot_offset = size * 0.5
		var art := get("face") as Control
		add_child(art)
		_paper = KitRef.patch("pill_cream", size + Vector2(20, 20), Vector2(-10, -7))
		art.add_child(_paper)
		_sound = [KitRef.pic("disc_blue", Vector2(80, 80), Vector2(9, 0)), KitRef.pic("s_sound_white", Vector2(48, 48), Vector2(25, 15))]
		for part in _sound:
			art.add_child(part)
		var word := KitRef.label(text, 40)
		word.name = "Task"
		word.position = Vector2(98, -3)
		word.size = Vector2(wide - 128.0, TALL - 8.0)
		art.add_child(word)
		_word = word
		beads = Beads.new()
		beads.game = game
		beads.position = Vector2(0, TALL - 8.0)
		beads.size = Vector2(wide, 20)
		art.add_child(beads)
		return self


## The rounds: gold ones are played, the green one is now.
class Beads extends Control:
	var game: Object
	var _seen: Vector2i = Vector2i(-1, -1)

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		var now := Vector2i(int(game.get("rounds_total")), int(game.call("rounds_played")))
		if now != _seen:
			_seen = now
			queue_redraw()

	func _draw() -> void:
		var total := maxi(1, _seen.x)
		var gap := minf(30.0, (size.x - 80.0) / float(total))
		for i in total:
			var at := Vector2(size.x * 0.5 + gap * (float(i) - float(total - 1) * 0.5), size.y * 0.5)
			SmallShapes.circle(self, at, 11.0, Color("B9780A"))
			SmallShapes.circle(self, at, 8.5, Color("FFC533") if i < _seen.y else (Color("0E9A60") if i == _seen.y else Color("FFF8E4")))
