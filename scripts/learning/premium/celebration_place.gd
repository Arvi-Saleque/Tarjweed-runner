extends "res://scripts/learning/activities/place_stage.gd"
## CelebrationPlace - the corner of the child's village where a mission ends: the
## hero and Doel on the grass at the left, and at the right the very thing this
## mission brought to the village, in a place that suits it: the bamboo bridge
## over the canal with people crossing, the boats on the pond, the shop on the lane.
##
## SCENES holds one entry for every step of the village story (VillageStory) and
## every village piece that can be won (Rewards). The things are the models that
## "আমার গ্রাম" itself uses, and the Arabic on boards is the text it has there.
##
##   land    "canal", "pond" or "yard"
##   light   "evening" for what shines (none: a clear day)
##   things  [model, place, size, turn, options]: they grow out of the ground one by one
##   folk    as in StageLife; whoever lives by the new thing comes with it
##   more    a function that builds what a table cannot say
##   close   where the camera stands while it is built: [from, at]

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Journey = preload("res://scripts/learning/journey.gd")

const HERO_AT := Vector3(-1.95, 0.0, 3.3)
const HERO_SIZE := 1.24
const DOEL_AT := Vector3(-3.1, 0.62, 3.6)
const VIEW := [Vector3(0.6, 2.75, 9.8), Vector3(0.6, 1.66, 0.0), 44.0]
const CLOSE := [Vector3(2.9, 2.5, 6.6), Vector3(4.75, 1.05, -1.6)]
## The water of the two wet lands: middle and size.
const CANAL := [Vector3(4.95, 0.03, -6.0), Vector2(4.7, 32.0)]
const POND := [Vector3(5.4, 0.03, 0.9), Vector2(8.4, 6.0)]
const WALK := Vector3(0.0, 0.0, -1.5)     # the line people take over the bridge

const LANTERN := {"glow": [Vector3(0.62, 1.79, 0.0), 0.11, Color("FFE3A0")]}

const SCENES := {
	# World 1
	"m_bridge": {"land": "canal", "things": [["bridge_bamboo", Vector3(4.95, 0.0, -1.5), 0.86, 0.0]], "folk": "crossing", "close": [Vector3(2.6, 2.3, 5.6), Vector3(4.9, 0.9, -1.6)]},
	"m_nest": {"land": "yard", "things": [["mango", Vector3(6.3, 0.0, -2.9), 0.86, 0.3], ["perch_post", Vector3(4.5, 0.0, -0.5), 1.55, 0.0], ["nest_6", Vector3(4.5, 1.92, -0.5), 1.45, 0.0], ["bench", Vector3(7.1, 0.0, -0.2), 0.9, -0.5]], "more": "_chicks",
		"folk": [["student_girl", Vector3(3.0, 0, 0.1), "stay", {"face": 110, "clips": ["look", "wave", "look"]}, true]]},
	"m_pond": {"land": "pond", "things": [["lily", Vector3(3.4, 0.05, 2.0), 1.5, 0.0, {"nature": 1}], ["lily", Vector3(6.9, 0.05, 0.6), 1.3, 1.0, {"nature": 1}], ["lily_pad", Vector3(4.6, 0.05, 2.9), 1.0, 2.0, {"nature": 1}], ["lily", Vector3(4.2, 0.05, -0.6), 1.2, 2.0, {"nature": 1}]], "more": "_ducks"},
	"m_treasure": {"land": "yard", "things": [["dig_mound", Vector3(4.7, 0.0, -0.9), 1.5, 0.4], ["treasure_pot", Vector3(4.6, 0.16, -0.5), 1.55, 0.2], ["dig_flag", Vector3(6.3, 0.0, -0.9), 1.3, 0.0]],
		"folk": [["farmer", Vector3(6.5, 0, 0.1), "stay", {"face": -60, "clips": ["look", "talk"]}, true], ["student_boy", Vector3(3.2, 0, -1.0), "stay", {"face": 60, "clips": ["wave", "look"]}, false]]},
	"m_house": {"land": "yard", "things": [["house_tin_b", Vector3(5.1, 0.0, -2.6), 1.06, -0.18], ["clay_pots", Vector3(7.6, 0.0, 0.2), 1.0, 0.0], ["bush_hibiscus", Vector3(2.9, 0.0, 0.5), 0.8, 0.0, {"nature": 1}]],
		"folk": [["mother", Vector3(5.6, 0, 1.0), "stay", {"face": -20, "clips": ["wave", "look", "idle"]}, true]]},
	"m_shop": {"land": "yard", "things": [["shop_grocery", Vector3(4.9, 0.0, -1.9), 1.35, -0.06], ["jute_bag", Vector3(7.4, 0.0, -0.3), 1.3, 0.0]],
		"folk": [["shopkeeper", Vector3(6.4, 0, 0.5), "stay", {"face": -20, "clips": ["give", "salam", "talk"]}, true], ["student_girl", Vector3(3.5, 0, 0.7), "stay", {"face": 120, "clips": ["look", "talk"]}, true]]},
	"m_ghat": {"land": "pond", "things": [["ghat", Vector3(4.7, 0.0, -2.9), 0.92, 0.0], ["nouka", Vector3(5.9, 0.10, 1.5), 0.62, 0.25, {"bob": 1}]],
		"folk": [["mother", Vector3(3.9, 0.02, -3.6), "stay", {"face": 10, "clips": ["look", "wave"]}, true]]},
	"m_orchard": {"land": "yard", "things": [["mango", Vector3(3.5, 0.0, -2.4), 0.66, 0.0], ["jackfruit", Vector3(6.0, 0.0, -2.0), 0.66, 1.0], ["mango", Vector3(8.3, 0.0, -3.4), 0.62, 2.0], ["fruit_basket", Vector3(4.8, 0.0, 0.4), 1.5, 0.0]], "more": "_fruits",
		"folk": [["farmer", Vector3(6.6, 0, -0.1), "stay", {"face": 170, "clips": ["pluck", "pluck", "look"]}, true]]},
	"m_station": {"land": "yard", "things": [["station", Vector3(6.1, 0.0, -3.5), 0.66, 0.0]], "more": "_railway", "close": [Vector3(2.6, 2.5, 7.0), Vector3(5.0, 1.2, -1.6)],
		"folk": [["station_master", Vector3(4.3, 0, -1.5), "stay", {"face": 20, "clips": ["signal", "look", "signal"]}, true]]},
	"m_playground": {"land": "yard", "things": [["swing_frame", Vector3(3.7, 0.0, -1.0), 1.1, -0.1, {"seat": 1}], ["slide", Vector3(6.6, 0.0, -1.6), 1.1, 0.25]],
		"folk": [["student_boy", Vector3(5.2, 0, 0.7), "stay", {"face": 10, "clips": ["wave", "look", "wave"]}, true], ["student_girl", Vector3(7.6, 0, 0.3), "stay", {"face": -50, "clips": ["wave", "talk"]}, false]]},
	"m_repair": {"land": "yard", "things": [["house_tin_c", Vector3(5.2, 0.0, -2.8), 0.98, -0.2], ["fence", Vector3(3.4, 0.0, 0.5), 0.9, 0.0], ["fence", Vector3(5.75, 0.0, 0.5), 0.9, 0.0], ["bamboo_tall", Vector3(8.0, 0.0, -0.7), 1.0, 0.0]],
		"folk": [["farmer", Vector3(7.4, 0, 0.7), "stay", {"face": -30, "clips": ["talk", "look"]}, true]]},
	"m_lamps": {"land": "yard", "light": "evening", "things": [["lantern_post", Vector3(2.7, 0.0, 0.3), 1.2, 0.0, LANTERN], ["lantern_post", Vector3(4.7, 0.0, -2.1), 1.2, 0.0, LANTERN], ["lantern_post", Vector3(6.9, 0.0, -4.6), 1.2, 0.0, LANTERN]],
		"folk": [["elder", Vector3(4.9, 0, 0.2), "stay", {"face": 0, "clips": ["old", "old"]}, true], ["student_boy", Vector3(6.0, 0, 0.1), "stay", {"face": -30, "clips": ["look", "wave"]}, false]]},
	"m_island": {"land": "pond", "things": [["islet", Vector3(5.3, 0.02, 0.6), 1.7, 0.0], ["coconut", Vector3(5.35, 0.36, 0.5), 0.52, 0.6, {"nature": 1}], ["bush_pink", Vector3(4.6, 0.34, 0.9), 0.35, 0.0, {"nature": 1}], ["lily", Vector3(3.0, 0.05, 2.2), 1.3, 0.0, {"nature": 1}]], "more": "_ducks"},
	"m_garden": {"land": "yard", "things": [["flower_bed", Vector3(3.5, 0.0, -0.1), 1.15, 0.05], ["flower_bed", Vector3(6.4, 0.0, -0.3), 1.15, -0.05], ["flower_bed", Vector3(4.9, 0.0, -2.3), 1.15, 0.0], ["bush_hibiscus", Vector3(7.9, 0.0, -2.4), 1.0, 0.0, {"nature": 1}]], "more": "_butterflies",
		"folk": [["mother", Vector3(6.9, 0, -2.4), "stay", {"face": -30, "clips": ["look", "fold"]}, true]]},
	"m_fair": {"land": "yard", "things": [["stall", Vector3(3.6, 0.0, -1.7), 0.98, 0.10], ["stall_c", Vector3(7.0, 0.0, -1.9), 0.98, -0.15], ["bunting", Vector3(8.9, 0.0, -3.4), 0.85, PI * 0.5], ["balloon_bunch", Vector3(5.4, 0.0, -0.3), 1.0, 0.0]],
		"folk": [["fruit_seller", Vector3(5.4, 0, 0.4), "stay", {"face": 0, "clips": ["give", "talk"]}, true], ["visitor_child", Vector3(7.5, 0, 0.4), "stay", {"face": -60, "clips": ["wave", "look"]}, true]]},
	"m_lights": {"land": "yard", "light": "evening", "more": "_bulbs", "things": [["bamboo_tall", Vector3(2.5, 0.0, -0.4), 1.15, 0.0], ["bamboo_tall", Vector3(8.0, 0.0, -0.4), 1.15, 0.0]],
		"folk": [["visitor_woman", Vector3(4.8, 0, -1.0), "stay", {"face": 20, "clips": ["look", "talk"]}, true], ["visitor_child", Vector3(5.7, 0, -0.9), "stay", {"face": -20, "clips": ["wave", "look"]}, true]]},
	"m_festival": {"land": "yard", "things": [["ferris_stand", Vector3(6.1, 0.0, -4.4), 0.62, -0.15], ["ferris_wheel", Vector3(6.1, 4.46, -4.4), 0.62, -0.15, {"spin": 0.45}], ["fair_tent", Vector3(3.6, 0.0, -2.4), 0.72, 0.0], ["balloon_bunch", Vector3(5.2, 0.0, -0.2), 1.1, 0.0], ["bunting", Vector3(8.6, 0.0, -1.2), 0.82, PI * 0.5]], "close": [Vector3(2.4, 2.4, 7.4), Vector3(4.9, 2.2, -2.6)],
		"folk": [["visitor_man", Vector3(6.8, 0, 0.1), "stay", {"face": -20, "clips": ["wave", "talk"]}, true], ["visitor_child", Vector3(7.7, 0, 0.3), "stay", {"face": -40, "clips": ["wave", "look"]}, true]]},
	# World 2: things that hold hands
	"m2_boats": {"land": "pond", "things": [["nouka", Vector3(4.2, 0.10, 0.2), 0.66, 0.10, {"bob": 1}], ["nouka", Vector3(5.2, 0.10, 1.9), 0.66, 0.10, {"bob": 1}]], "more": "_rope",
		"folk": [["boatman", Vector3(3.6, 0, -2.9), "stay", {"face": 20, "clips": ["wave", "look"]}, true]]},
	"m2_kites": {"land": "yard", "more": "_kites", "close": [Vector3(2.4, 1.9, 7.4), Vector3(5.0, 2.3, -1.6)],
		"folk": [["student_boy", Vector3(4.4, 0, 0.2), "stay", {"face": 30, "clips": ["look", "wave"]}, true], ["student_girl", Vector3(5.6, 0, 0.4), "stay", {"face": -20, "clips": ["wave", "look"]}, true]]},
	"m2_maktab": {"land": "yard", "things": [["maktab", Vector3(5.5, 0.0, -3.4), 0.84, -0.12], ["board_stand", Vector3(3.6, 0.0, 0.2), 1.0, 0.10, {"text": "maktab"}]],
		"folk": [["student_boy", Vector3(5.6, 0, 0.4), "stay", {"face": -40, "clips": ["read", "look"]}, true], ["student_girl", Vector3(6.6, 0, 0.5), "stay", {"face": -50, "clips": ["read", "wave"]}, true]]},
	"m2_lanterns": {"land": "yard", "light": "evening", "more": "_lanterns", "things": [["shop_grocery", Vector3(6.4, 0.0, -2.6), 1.0, -0.2], ["bamboo_tall", Vector3(2.5, 0.0, -0.2), 1.1, 0.0]],
		"folk": [["shopkeeper", Vector3(5.0, 0, -0.5), "stay", {"face": 0, "clips": ["salam", "look"]}, true]]},
	"m2_boatrace": {"land": "pond", "more": "_race", "things": [["race_flag", Vector3(3.6, 0.0, -2.7), 1.4, 0.0], ["race_flag", Vector3(7.4, 0.0, -2.7), 1.4, 0.0]],
		"folk": [["visitor_man", Vector3(4.8, 0, -3.0), "stay", {"face": 0, "clips": ["wave", "wave", "look"]}, true], ["student_boy", Vector3(5.9, 0, -3.0), "stay", {"face": 0, "clips": ["wave", "look"]}, true]]},
	"m2_gate": {"land": "yard", "things": [["gate", Vector3(5.0, 0.0, -1.5), 0.98, -0.08], ["gate_board", Vector3(5.02, 3.32, -1.32), 1.0, -0.08, {"text": "gate"}]], "folk": "passing"},
	# World 3: the village at night
	"m3_stars": {"land": "yard", "light": "evening", "more": "_star_string", "close": [Vector3(2.4, 1.9, 7.4), Vector3(5.0, 2.3, -1.6)],
		"folk": [["mother", Vector3(4.6, 0, -0.6), "stay", {"face": 0, "clips": ["look", "talk"]}, true], ["visitor_child", Vector3(5.5, 0, -0.5), "stay", {"face": -20, "clips": ["look", "wave"]}, true]]},
	"m3_door": {"land": "yard", "things": [["secret_door", Vector3(5.0, 0.0, -1.0), 1.45, -0.10], ["bush_pink", Vector3(3.2, 0.0, -0.9), 0.9, 0.0, {"nature": 1}], ["bush_hibiscus", Vector3(6.9, 0.0, -1.0), 0.9, 0.0, {"nature": 1}]], "more": "_door"},
	"m3_tower": {"land": "pond", "light": "evening", "things": [["light_tower", Vector3(4.9, 0.0, -2.9), 1.15, 0.0, {"glow": [Vector3(0, 3.08, 0), 0.20, Color("FFE9A8")]}]], "more": "_ducks",
		"folk": [["boatman", Vector3(6.7, 0, -2.9), "stay", {"face": -20, "clips": ["look", "wave"]}, true]]},
	# World 4: things in threes
	"m4_flowers": {"land": "yard", "things": [["tall_flowers", Vector3(3.1, 0.0, 0.5), 1.35, 0.0], ["tall_flowers", Vector3(4.7, 0.0, 0.1), 1.45, 0.4], ["tall_flowers", Vector3(6.3, 0.0, 0.4), 1.35, 0.8], ["tall_flowers", Vector3(3.9, 0.0, -1.5), 1.4, 1.2], ["tall_flowers", Vector3(5.9, 0.0, -1.5), 1.4, 1.6]], "more": "_butterflies"},
	"m4_swings": {"land": "yard", "things": [["swing_triple", Vector3(5.0, 0.0, -1.0), 1.05, -0.06, {"seat": 3}]],
		"folk": [["student_girl", Vector3(3.0, 0, 0.8), "stay", {"face": 60, "clips": ["wave", "look"]}, true], ["student_boy", Vector3(7.2, 0, 0.7), "stay", {"face": -50, "clips": ["wave", "talk"]}, true]]},
	"m4_bells": {"land": "yard", "things": [["bell_frame", Vector3(5.0, 0.0, -0.9), 1.25, -0.06], ["bell_red", Vector3(4.0, 2.90, -0.84), 1.25, 0.0, {"swing": 0.0}], ["bell_blue", Vector3(5.0, 2.90, -0.90), 1.25, 0.0, {"swing": 1.0}], ["bell_green", Vector3(6.0, 2.90, -0.96), 1.25, 0.0, {"swing": 2.0}]],
		"folk": [["student_boy", Vector3(5.0, 0, 0.9), "stay", {"face": 170, "clips": ["look", "wave"]}, true]]},
	"m4_school": {"land": "yard", "things": [["house_tin_d", Vector3(5.8, 0.0, -3.0), 0.98, -0.25], ["board_stand", Vector3(3.6, 0.0, 0.2), 1.0, 0.10, {"text": "school"}]],
		"folk": [["student_girl", Vector3(5.5, 0, 0.5), "stay", {"face": -50, "clips": ["read", "look"]}, true], ["student_boy", Vector3(6.6, 0, 0.6), "stay", {"face": -50, "clips": ["read", "wave"]}, true]]},
	# World 5: things in pairs
	"m5_flags": {"land": "yard", "more": "_pair_flags", "folk": [["student_boy", Vector3(5.0, 0, 0.9), "stay", {"face": 0, "clips": ["wave", "look"]}, true]]},
	"m5_drums": {"land": "yard", "things": [["dhol_red", Vector3(4.0, 0.0, 0.3), 1.7, 0.4], ["dhol_blue", Vector3(6.0, 0.0, 0.3), 1.7, -0.4], ["bunting", Vector3(8.6, 0.0, -2.2), 0.82, PI * 0.5]],
		"folk": [["visitor_man", Vector3(5.0, 0, -1.1), "stay", {"face": 0, "clips": ["wave", "talk"]}, true], ["visitor_child", Vector3(7.4, 0, -0.4), "stay", {"face": -40, "clips": ["wave", "look"]}, true]]},
	"m5_hill": {"land": "yard", "light": "evening", "things": [["little_hill", Vector3(5.1, 0.0, -1.4), 1.65, 0.0]], "more": "_hill_lamps"},
	# World 6: words
	"m6_sign": {"land": "yard", "things": [["word_sign", Vector3(4.9, 0.0, -0.5), 1.45, -0.05, {"text": "sign"}], ["flower_red", Vector3(3.6, 0.0, 0.0), 1.5, 0.0, {"nature": 1}], ["flower_yellow", Vector3(6.3, 0.0, 0.0), 1.5, 0.0, {"nature": 1}]],
		"folk": [["student_girl", Vector3(6.9, 0, -0.1), "stay", {"face": -60, "clips": ["read", "look"]}, true]]},
	"m6_stall": {"land": "yard", "things": [["stall_b", Vector3(5.2, 0.0, -1.9), 1.15, -0.05], ["book_table", Vector3(4.6, 0.0, 0.2), 1.35, 0.05]],
		"folk": [["shopkeeper", Vector3(6.5, 0, -0.1), "stay", {"face": -20, "clips": ["give", "salam", "talk"]}, true], ["student_boy", Vector3(3.0, 0, 0.0), "stay", {"face": 60, "clips": ["read", "look"]}, true]]},
	"m6_field": {"land": "yard", "things": [["haystack", Vector3(3.4, 0.0, -1.4), 0.72, 0.0], ["haystack", Vector3(5.5, 0.0, -2.2), 0.80, 1.0], ["haystack", Vector3(7.6, 0.0, -1.5), 0.72, 2.0]], "more": "_pennants",
		"folk": [["farmer", Vector3(5.0, 0, 0.3), "stay", {"face": 20, "clips": ["harvest", "look"]}, true]]},
	# World 7: tall things
	"m7_poles": {"land": "yard", "more": "_pinwheels", "things": [["bamboo_tall", Vector3(3.6, 0.0, -0.6), 1.15, 0.0], ["bamboo_tall", Vector3(5.0, 0.0, -0.8), 1.15, 0.0], ["bamboo_tall", Vector3(6.4, 0.0, -0.6), 1.15, 0.0]],
		"folk": [["student_boy", Vector3(5.7, 0, 0.7), "stay", {"face": -20, "clips": ["look", "wave"]}, true]]},
	"m7_kite": {"land": "yard", "more": "_long_kite", "close": [Vector3(2.2, 1.7, 7.6), Vector3(5.0, 2.6, -1.6)],
		"folk": [["student_boy", Vector3(4.0, 0, 0.5), "stay", {"face": 40, "clips": ["look", "look", "wave"]}, true]]},
	"m7_minaret": {"land": "yard", "things": [["minaret", Vector3(5.0, 0.0, -2.6), 0.92, 0.0], ["bush_pink", Vector3(6.4, 0.0, -1.7), 0.9, 0.0, {"nature": 1}], ["bush", Vector3(3.6, 0.0, -1.7), 0.8, 0.0, {"nature": 1}]], "close": [Vector3(2.6, 2.4, 7.6), Vector3(4.9, 2.2, -2.2)],
		"folk": [["imam", Vector3(6.0, 0, 0.0), "stay", {"face": -10, "clips": ["salam", "look"]}, true]]},
	# Pieces for the child's own hand
	"flower_garden": {"land": "yard", "things": [["flower_bed", Vector3(4.9, 0.0, -0.4), 1.7, 0.0]], "more": "_butterflies"},
	"jackfruit_tree": {"land": "yard", "things": [["jackfruit", Vector3(5.1, 0.0, -1.9), 0.92, 0.0], ["fruit_basket", Vector3(3.9, 0.0, 0.1), 1.5, 0.0]]},
	"lotus_pond": {"land": "pond", "things": [["lily", Vector3(3.6, 0.05, 1.8), 1.9, 0.0, {"nature": 1}], ["lily", Vector3(5.6, 0.05, 0.6), 2.0, 1.0, {"nature": 1}], ["lily", Vector3(7.2, 0.05, 1.8), 1.7, 2.0, {"nature": 1}], ["lily_pad", Vector3(4.6, 0.05, 2.9), 1.2, 2.0, {"nature": 1}]]},
	"swing": {"land": "yard", "things": [["swing_frame", Vector3(4.9, 0.0, -0.8), 1.3, -0.1, {"seat": 1}]]},
	"palm_tree": {"land": "yard", "things": [["taal", Vector3(5.1, 0.0, -2.4), 0.62, 0.0]], "close": [Vector3(2.4, 2.2, 7.8), Vector3(4.9, 2.3, -2.2)]},
	"bamboo_bridge": {"land": "canal", "things": [["bridge_bamboo", Vector3(4.95, 0.0, -1.5), 0.86, 0.0]], "folk": "crossing"},
	"village_house": {"land": "yard", "things": [["house_tin_b", Vector3(5.1, 0.0, -2.6), 1.06, -0.18]]},
	"bunting": {"land": "yard", "things": [["bunting", Vector3(8.4, 0.0, -0.8), 0.80, PI * 0.5]]},
	"lantern_post": {"land": "yard", "light": "evening", "things": [["lantern_post", Vector3(4.6, 0.0, -0.4), 1.55, 0.0, LANTERN]]},
	"bird_house": {"land": "yard", "things": [["bird_house", Vector3(4.9, 0.0, -0.4), 1.35, -0.1]], "more": "_tenant"},
	"firefly_jar": {"land": "yard", "light": "evening", "things": [["mora", Vector3(4.8, 0.0, 0.0), 1.4, 0.0], ["firefly_jar", Vector3(4.8, 0.62, 0.0), 1.9, 0.0, {"glow": [Vector3(0, 0.28, 0), 0.13, Color("D9FF8A")]}]], "more": "_glowworms"},
	# Nothing has been won yet: the canal where the bridge will stand.
	"": {"land": "canal"},
}

## What this place shows ("" the empty canal).
var what: String = ""
var hero: Node3D
var fresh: Array[Node3D] = []     # what grows, in its order
var _sizes: Array[Vector3] = []
var _comers: Array[Dictionary] = []   # who comes with it
var _own: Array[Callable] = []    # what moves on every frame
var _evening: bool = false
var _balls: Array = []            # what shines: [node, colour]
var _spin: float = 0.0


## The village step a mission's end shows when nothing new came: its own one, or else
## the last one that was won ("" when there is none yet).
static func last_of(mission: Dictionary) -> String:
	var world := Curriculum.world_of(mission)
	var index := Curriculum.mission_index(str(mission.get("id", "")))
	var found := ""
	for name: String in Curriculum.MISSION_WORLDS:
		for step: Array in VillageStory.story_of(name):
			if name == world and index >= 0 and int(step[1]) > index + 1 and not found.is_empty():
				return found
			if Rewards.has(str(step[0])):
				found = str(step[0])
		if name == world and not found.is_empty():
			return found
	return found


static func build(into: Control, id: String) -> Node3D:
	var here := new() as Node3D
	here.name = "Place"
	here.set("stage", into)
	here.set("what", id if SCENES.has(id) else "")
	into.world.add_child(here)
	here.call("_fill")
	return here


func ground(_x: float, _z: float) -> float:
	return 0.0


# =============================================================================
# Building
# =============================================================================

func _fill() -> void:
	var one: Dictionary = SCENES[what]
	_low = GraphicsSettings.get_level() == "low"
	_evening = str(one.get("light", "")) == "evening"
	view = VIEW
	var close: Array = one.get("close", CLOSE)
	view_in = [close[0], close[1], 42.0]
	_light()
	stage.call("add_ground", Color("6FB347"))
	var land := str(one["land"])
	if land == "canal":
		stage.call("add_water", CANAL[0], CANAL[1], false, Color("12728C"), Color("7CCBB4"))
	elif land == "pond":
		stage.call("add_water", POND[0], POND[1], true, Color("12728C"), Color("7CCBB4"))
	else:
		stage.call("add_patch", Vector3(5.0, 0.0, -0.4), Vector2(9.0, 4.6))
	stage.call("add_patch", Vector3(-4.6, 0.0, -0.6), Vector2(6.0, 3.0))
	surface = 0.05 if land != "yard" else 0.0
	_village(land)
	stage.call("join_still", self)
	add_effects()
	life = Animals.new()
	life.name = "Life"
	add_child(life)
	_neighbours(land)
	_things(one)
	life.call("ready_up")
	hero = stage.call("add_hero", HERO_AT, 0.30, ["Idle"] as Array[String], HERO_SIZE)
	if hero:
		hero.name = "PartyHero"
	doel_home = DOEL_AT
	doel_turn = -0.55
	doel_size = 2.7
	seat_doel(null)
	doel.name = "PartyDoel"


## The new thing itself and who lives by it (also used by "আমার গ্রাম", see VillageSpot).
func _things(one: Dictionary) -> void:
	for thing: Array in one.get("things", []):
		_thing(thing)
	var known: int = life.list.size()
	if one.has("more"):
		call(one["more"])
	if one.get("folk") is String:
		call("_folk_" + str(one["folk"]))
	else:
		for who: Array in one.get("folk", []):
			if not _low or who[4]:
				StageLife.add(life, who)
	for k in range(known, life.list.size()):
		_comers.append(life.list[k])


## A clear morning, or the evening when lamps and stars are to be seen. The sun stands in front at the left.
func _light() -> void:
	stage.call("look", VIEW[0], VIEW[1], VIEW[2])
	stage.call("set_mood", "evening" if _evening else "clear")
	if _evening:
		stage.sun.light_color = Color("FFE0B8")
	stage.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	stage.env.fog_density = 0.0012
	stage.sun.rotation_degrees = Vector3(-46.0, -34.0, 0.0)
	stage.sun.light_energy *= 0.90 if _low else 0.74   # (Low has no glow to lift the picture)
	if _low:
		stage.env.ambient_light_energy = 1.0
	stage.env.ambient_light_color = Color(0.72, 0.76, 0.82) if not _evening else Color(0.74, 0.72, 0.80)


## What always stands here: a home and a mango tree at the left, fields, far huts and palms, and the banks.
func _village(land: String) -> void:
	var still := func(set_name: String, kind: String, x: float, z: float, size: float, turn: float) -> void:
		stage.call("add_nature" if set_name == "nature" else "add_village", kind, Vector3(x, 0.0, z), size, turn)
	still.call("village", "house_mud_a", -5.6, -3.4, 0.98, 0.32)
	still.call("nature", "mango", -8.2, -0.6, 1.25, 0.6)
	still.call("village", "clay_pots", -3.7, -0.9, 0.95, 0.4)
	still.call("village", "fish_trap", -7.0, 0.6, 1.1, 0.0)
	for one: Array in [["house_mud_b_low", 2.2, -19.0, 1.0, -0.2], ["house_mud_a_low", 11.5, -17.5, 1.0, -0.4], ["haystack", -1.6, -15.0, 0.8, 0.0], ["haystack", 14.5, -13.5, 0.8, 1.0]]:
		still.call("village", one[0], one[1], one[2], one[3], one[4])
	for one: Array in [["coconut", -3.2, -13.0, 1.15], ["coconut_b", 10.2, -8.6, 1.15], ["coconut", 13.5, -21.0, 1.2], ["taal", 0.4, -22.0, 1.0], ["tree_round", -11.5, -13.0, 1.2], ["krishnachura", 17.0, -17.0, 1.2],
			["bamboo", -13.5, -6.5, 1.2], ["banana", -9.6, -5.2, 1.0], ["coconut", 9.9, 2.4, 1.0], ["tree_tall", -5.5, -21.0, 1.1], ["mango", 21.0, -10.0, 1.3], ["mango", -19.0, -10.0, 1.3]]:
		if land == "yard" and one[1] > 9.0 and one[2] > 0.0:
			continue
		still.call("nature", one[0], one[1], one[2], one[3], one[1] * 1.7)
	for k in (10 if _low else 22):
		var x := -11.0 + 2.5 * float(k % 11)
		if land == "canal" and absf(x - 4.95) < 3.2:
			continue
		still.call("nature", "rice_a" if k % 3 else "rice_b", x, -9.4 - 2.4 * float(k / 11), 1.05, 0.0)
	# In front: flowers and grass at the edges of the picture.
	still.call("nature", "bush_hibiscus", -4.55, 4.9, 0.78, 0.4)
	still.call("nature", "fern", -4.0, 5.7, 0.8, 1.0)
	for one: Array in [["flower_yellow", -1.0, 5.9], ["flower_pink", -3.2, 5.6], ["grass_b", -0.4, 5.6], ["flower_purple", 0.9, 6.0], ["grass_a", 1.4, 5.4], ["flower_red", -5.6, 3.2], ["grass_b", -1.2, 1.2], ["grass_a", -6.4, 2.2], ["flower_yellow", 1.6, 2.6], ["grass_a", 0.4, 3.6]]:
		still.call("nature", one[0], one[1], one[2], 1.15, one[1])
	# The banks: stones, reeds and leaves where the water ends.
	var bank: Array = []
	if land == "canal":
		bank = [["rock_a", 2.3, 2.6, 1.0], ["reed", 2.2, 1.0, 0.8], ["taro", 2.4, 3.8, 1.0], ["rock_b", 2.4, -3.8, 0.9], ["kash", 2.0, -5.4, 0.9], ["reed", 7.6, -4.4, 0.9], ["rock_c", 7.6, 1.2, 1.1], ["fern", 7.9, 0.0, 1.0], ["taro", 7.6, 2.8, 1.1], ["kash", 8.0, -6.6, 1.0], ["grass_b", 2.2, -0.4, 1.3], ["lily", 5.6, 3.3, 1.5], ["lily", 4.3, 1.3, 1.2], ["lily_pad", 6.3, 2.2, 0.9]]
	elif land == "pond":
		bank = [["rock_a", 1.5, 2.2, 0.9], ["reed", 1.6, 0.2, 0.8], ["taro", 2.6, 3.9, 1.0], ["kash", 2.0, -1.6, 0.8], ["rock_b", 8.6, -1.6, 1.0], ["reed", 8.9, -0.4, 1.0], ["fern", 2.7, -2.4, 0.9], ["grass_b", 8.0, -2.4, 1.3], ["rock_c", 1.9, 3.1, 0.9]]
	else:
		bank = [["bush", 9.4, -2.6, 1.2], ["grass_b", 2.0, 1.6, 1.2], ["flower_red", 7.9, 1.6, 1.2], ["grass_a", 6.2, 2.2, 1.2], ["flower_purple", 4.0, 2.3, 1.2]]
	for one: Array in bank:
		var wet: bool = str(one[0]).begins_with("lily")
		stage.call("add_nature", one[0], Vector3(one[1], 0.05 if wet else 0.0, one[2]), one[3], float(one[1]) * 1.9)
	stage.call("add_clouds", 4, 12.0, -46.0)


## Who is always here, whatever was won.
func _neighbours(land: String) -> void:
	StageLife.add(life, ["hen", Vector3(-5.2, 0, 0.9), "roam", {"size": 1.4, "round": 0.8, "clips": ["flap", "eat"]}, true])
	if land == "canal":
		StageLife.ducks(life, Vector3(5.0, 0.05, 1.7), 1.0, 0.9, 1 if _low else 2, 1.35)
	if not _low:
		StageLife.flock(life, Vector3(2.0, 12.0, -36.0), 5)


## One thing of the table. It is kept apart from the still picture, because it grows.
func _thing(row: Array) -> Node3D:
	var more: Dictionary = row[4] if row.size() > 4 else {}
	var node := stage.call("add_nature" if more.has("nature") else "add_village", row[0], row[1], row[2], row[3], self) as Node3D
	fresh.append(node)
	_sizes.append(node.scale)
	for key in ["spin", "bob", "swing", "seat", "glow", "text"]:
		if more.has(key):
			node.add_to_group("live")   # (never joined with what stands still)
	if (row[1] as Vector3).y < 0.02 and surface == 0.0 and _low and hero == null and not more.has("nature") and not has_meta("in_village"):
		shade(node, 2.6)
	if more.has("spin"):
		stage.call("spin", node, Vector3(0, 0, 1), more["spin"])
	if more.has("bob"):
		stage.call("bob", node, 0.04, 1.3, float(row[1].x))
	if more.has("glow"):
		var glow: Array = more["glow"]
		_ball(glow[0], glow[1], glow[2], 1.2 if _evening else 0.4, node)
	if more.has("swing"):
		var phase := float(more["swing"])
		_own.append(func() -> void: node.rotation.z = 0.20 * sin(_t * 2.6 + phase) * _spin)
	if more.has("seat"):
		for k in int(more["seat"]):
			var seat := Node3D.new()
			seat.position = Vector3(0.0 if int(more["seat"]) == 1 else -1.68 + 1.68 * float(k), 2.36, 0.0)
			node.add_child(seat)
			stage.call("add_village", "swing_seat", Vector3.ZERO, 1.0, 0.0, seat)
			_own.append(func() -> void: seat.rotation.x = 0.42 * sin(_t * 1.9 + float(k) * 0.8) * _spin)
	if more.has("text"):
		_board(more["text"], node)
	return node


## The same words as on this board in "আমার গ্রাম".
func _board(which: String, on: Node3D) -> void:
	var row: Array = {
		"maktab": [ListenManager.joined_text(["02_ba", "03_ta"]) + "  " + ListenManager.joined_text(["24_mim", "23_lam"]), Vector3(0, 1.22, 0.06), 0.005, Color.WHITE],
		"school": ["بَ بِ بُ", Vector3(0, 1.20, 0.07), 0.005, Color.WHITE],
		"gate": [ListenManager.joined_text(["02_ba", "25_nun", "03_ta"]), Vector3(0, 0, 0.15), 0.006, Color("1E5128")],
		"sign": ["اَحَدٌ", Vector3(0, 1.36, 0.05), 0.004, Color("3A2614")],
	}[which]
	var label := Label3D.new()
	if UITheme.font_arabic:
		label.font = UITheme.font_arabic
	label.text = row[0]
	label.font_size = 150
	label.pixel_size = row[2]
	label.outline_size = 0
	label.modulate = row[3]
	label.position = row[1]
	on.add_child(label)


## A round light, one mesh for all of them.
static func _round_mesh() -> SphereMesh:
	if not _cache.has("round"):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 12
		mesh.rings = 6
		mesh.radius = 1.0
		mesh.height = 2.0
		_cache["round"] = mesh
	return _cache["round"]


func _ball(at: Vector3, radius: float, color: Color, shine: float, parent: Node3D = self) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = _round_mesh()
	node.material_override = stage.call("plain", color, shine)
	node.position = at
	node.scale = Vector3.ONE * radius
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	_balls.append([node, color])
	return node


## A thin string between two places.
func _string(a: Vector3, b: Vector3, thick: float, color: Color, parent: Node3D) -> void:
	var node := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(thick, thick, a.distance_to(b))
	node.mesh = box
	node.material_override = stage.call("plain", color)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	node.look_at_from_position((a + b) * 0.5, b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)


## A holder that grows like the things of the table.
func _group(at: Vector3 = Vector3.ZERO) -> Node3D:
	var node := Node3D.new()
	node.position = at
	add_child(node)
	fresh.append(node)
	_sizes.append(Vector3.ONE)
	return node


# =============================================================================
# What a table cannot say
# =============================================================================

## Over the bamboo bridge and back: a mother with a child by the hand, a farmer with his load.
func _folk_crossing() -> void:
	var way := func(z: float) -> Array:
		var out := []
		for one: Array in [[-6.6, 0.0], [-3.1, 0.02], [-2.2, 0.48], [-1.2, 0.86], [0.0, 0.98], [1.2, 0.86], [2.2, 0.48], [3.1, 0.02], [6.4, 0.0]]:
			out.append(Vector3(4.95 + one[0], one[1], z))
		return out
	StageLife.add(life, ["farmer", Vector3(3.6, 0.8, -1.25), "route", {"path": way.call(-1.25), "walk": "carry", "back": "look", "pause": [1.0, 2.0], "tempo": 0.85}, true])
	StageLife.add(life, ["mother", Vector3(8.6, 0.0, -1.75), "route", {"path": (way.call(-1.75) as Array).duplicate(), "walk": "hand", "back": "talk", "pause": [1.0, 2.0], "tempo": 0.82}, true])
	# They are on their way already when the bridge stands.
	life.list[-2].merge({"going": true, "index": 2, "pos": Vector3(1.9, 0.02, -1.25)}, true)
	(life.list[-1]["path"] as Array).reverse()
	life.list[-1].merge({"going": true, "index": 1, "pos": Vector3(9.6, 0.0, -1.75)}, true)
	for one: Dictionary in life.list.slice(-2):
		life.call("play", one, one["walk"])


## Through the friendship gate.
func _folk_passing() -> void:
	StageLife.add(life, ["mother", Vector3(5.0, 0, -4.2), "route", {"path": [Vector3(5.0, 0, -4.2), Vector3(5.0, 0, 0.6)], "walk": "hand", "back": "talk", "pause": [2.0, 4.0], "tempo": 0.82}, true])
	StageLife.add(life, ["student_girl", Vector3(5.62, 0, -4.2), "route", {"path": [Vector3(5.62, 0, -4.2), Vector3(5.62, 0, 0.6)], "walk": "hand", "back": "wave", "pause": [2.0, 4.0], "tempo": 1.29}, true])


func _ducks() -> void:
	StageLife.ducks(life, Vector3(4.6, 0.05, 1.9), 1.9, 0.7, 2 if _low else 3, 1.55)
	life.call("add", "fish", POND[0], "leap", {"size": 1.5, "high": 1.0, "every": [3.0, 6.0], "wait": 2.0, "splash": func(at: Vector3) -> void: splash(at, 0.6),
		"spots": [[Vector3(6.0, 0.03, 0.2), Vector3(7.2, 0.03, 0.8)], [Vector3(3.4, 0.03, 0.4), Vector3(4.6, 0.03, 0.0)]]})


func _chicks() -> void:
	for k in 2:
		var chick := stage.call("add_doel", Vector3(4.28 + 0.44 * float(k), 2.10, -0.40), 1.9, -1.1 - 0.5 * float(k), self) as Node3D
		fresh.append(chick)
		_sizes.append(chick.scale)
		_own.append(func() -> void: chick.position.y = 2.10 + 0.10 * absf(sin(_t * 3.4 + float(k) * 1.3)) * _spin)


func _fruits() -> void:
	for one: Array in [[Vector3(3.5, 0, -2.4), "fruit_mango", 1.30], [Vector3(6.0, 0, -2.0), "fruit_jackfruit", 1.30]]:
		var hang := _group(one[0])
		for f in 5:
			var a := PI * 0.05 + PI * 0.9 * float(f) / 4.0
			stage.call("add_village", one[1], Vector3(cos(a) * one[2], 1.75 + 0.30 * float(f % 2), sin(a) * one[2]), 1.6, a, hang)


## The little train comes in, stands, and goes on.
func _railway() -> void:
	var rails := _group()
	for k in 9:
		(stage.call("add_village", "track", Vector3(0.4 + 1.8 * float(k), 0.0, -0.2), 1.0, 0.0, rails) as Node3D).scale = Vector3(0.9, 0.55, 0.55)
	var train := Node3D.new()
	train.position = Vector3(16.0, 0.13, -0.2)
	train.scale = Vector3.ONE * 0.86
	train.rotation.y = PI
	add_child(train)
	var wheels: Array[Node3D] = []
	var roll := func(kind: String, x: float, y: float) -> void: wheels.append(part(kind, plain(), Vector3(x, y, 0.0), train, "res://assets/premium/train/"))
	part("engine", plain(), Vector3.ZERO, train, "res://assets/premium/train/")
	for x: float in [-0.051, -0.467, -0.883]:
		roll.call("wheel_big", x, 0.194)
	for x: float in [0.716, 0.294]:
		roll.call("wheel_small", x, 0.134)
	for k in 2:
		var car := -2.16 - 1.57 * float(k)
		stage.call("add_village", ["car_coach_red", "car_mango"][k], Vector3(car, 0, 0), 1.0, 0.0, train)
		for x: float in [-0.42, 0.42]:
			roll.call("wheel_small", car + x, 0.134)
	var began := [-1.0, 0.0]
	_own.append(func() -> void:
		if _spin <= 0.0:
			return
		if began[0] < 0.0:
			began[0] = _t
		var s: float = _t - float(began[0])
		var x := lerpf(15.0, 3.9, 1.0 - pow(1.0 - clampf(s / 3.4, 0.0, 1.0), 2.0)) + 0.0
		for wheel in wheels:
			wheel.rotation.z = x * 4.0
		train.position.x = x
		if s - float(began[1]) > (0.25 if s < 3.4 else 0.9):
			began[1] = s
			puff(train.position + Vector3(-0.45, 1.7, 0.0), Vector3(0.3, 0.8, 0.0), 0.34, 1.3, Color(1, 1, 1, 0.75)))


func _butterflies() -> void:
	var flowers: Array = []
	for k in 16:
		flowers.append(Vector3(2.9 + 0.62 * float(k % 8), 0.95, -1.2 + 1.2 * float(k / 8)))
	for k in (2 if _low else 4):
		life.call("add", "butterfly", flowers[k * 4], "flit", {"size": 2.0, "flowers": flowers, "tint": [Color("FF9A1F"), Color("F2609A"), Color("4FB6F2"), Color("FFE03A")][k]})


## Lights that hang in a bow between two places.
func _garland(from: Vector3, to: Vector3, count: int, dip: float, make: Callable) -> void:
	if _low:
		count = count * 2 / 3   # (every light is a draw call)
	var line := _group()
	var last := from
	for k in count:
		var f := (float(k) + 0.5) / float(count)
		var at := from.lerp(to, f) - Vector3(0, dip * sin(f * PI), 0)
		_string(last, at, 0.018, Color("5B4A36"), line)
		make.call(line, at - Vector3(0, 0.12, 0), k)
		last = at
	_string(last, to, 0.018, Color("5B4A36"), line)


func _bulbs() -> void:
	var colors := [Color("FF5C5C"), Color("FFD54A"), Color("5CC8FF"), Color("8DE07A"), Color("E07AE0")]
	var bulb := func(line: Node3D, at: Vector3, k: int) -> void: _ball(at, 0.12, colors[k % 5], 0.45, line)
	_garland(Vector3(2.5, 3.3, -0.4), Vector3(8.0, 3.3, -0.4), 13, 0.7, bulb)
	_garland(Vector3(2.5, 3.0, -0.4), Vector3(6.6, 3.4, -4.4), 9, 0.5, bulb)


func _lanterns() -> void:
	_garland(Vector3(2.5, 3.1, -0.2), Vector3(7.4, 3.0, -1.2), 8, 0.55, func(line: Node3D, at: Vector3, k: int) -> void:
		var lantern := _ball(at - Vector3(0, 0.10, 0), 0.20, [Color("FF8A3D"), Color("FFC24A"), Color("E2373E")][k % 3], 0.45, line)
		lantern.scale.y *= 1.25)


func _star_string() -> void:
	_garland(Vector3(2.0, 3.6, -1.0), Vector3(8.4, 3.7, -1.4), 7, 0.6, func(line: Node3D, at: Vector3, k: int) -> void:
		var star := part("star", stage.call("plain", Color("FFE27A"), 0.45), at - Vector3(0, 0.15, 0), line, "res://assets/premium/places/")
		star.scale = Vector3.ONE * 1.5
		star.add_to_group("live")
		_own.append(func() -> void: star.rotation.y = 0.5 * sin(_t * 1.4 + float(k))))


func _kites() -> void:
	var line := _group()
	var from := Vector3(4.7, 1.25, 0.35)
	for k in 4:
		var at := Vector3(3.0 + 1.55 * float(k), 3.5 + 0.35 * sin(float(k) * 1.9), -1.3)
		var kite := stage.call("add_village", ["kite_red", "kite_gold", "kite_blue", "kite_green"][k], at, 1.5, 0.0, line) as Node3D
		kite.add_to_group("live")
		_string(from if k == 0 else Vector3(3.0 + 1.55 * float(k - 1), 3.5 + 0.35 * sin(float(k - 1) * 1.9), -1.3), at, 0.014, Color("FFF6E0"), line)
		_own.append(func() -> void:
			kite.rotation = Vector3(0.0, 0.3 * sin(_t * 1.1 + float(k)), 0.12 * sin(_t * 1.7 + float(k))))


func _long_kite() -> void:
	var line := _group()
	var hand := Vector3(4.35, 1.15, 0.75)
	var at := Vector3(6.2, 4.3, -2.0)
	var kite := stage.call("add_village", "kite_gold", at, 2.1, -0.1, line) as Node3D
	kite.add_to_group("live")
	_string(hand, at, 0.016, Color("FFF6E0"), line)
	_own.append(func() -> void: kite.rotation.z = 0.14 * sin(_t * 1.5))


## The two boats lie side by side with one rope between them.
func _rope() -> void:
	var rope := _group()
	_string(Vector3(4.6, 0.52, 0.5), Vector3(4.85, 0.52, 1.6), 0.05, Color("C9A26A"), rope)


func _race() -> void:
	for k in 3:
		var path: Array = []
		for i in 12:
			var a := -TAU * float(i) / 12.0 + float(k) * 0.55
			path.append(Vector3(5.2 + cos(a) * (2.9 - 0.10 * float(k)), 0.12, 1.0 + sin(a) * (1.75 - 0.42 * float(k))))
		var boat: Dictionary = life.call("add", "boat", path[0], "sail", {"size": 0.44, "path": path, "pace": 1.5 + 0.12 * float(k), "along": 1.3 * float(k), "wake": 1.0})
		life.call("add", "boatman", path[0], "ride", {"on": boat, "at": Vector3(-1.5, 0.45, 0.0), "face": 90.0, "size": 0.62, "clips": ["row"], "first": "row"})


## Behind the door it is bright: its leaf opens when it stands.
func _door() -> void:
	var leaf := stage.call("add_village", "secret_leaf", Vector3(-0.47, 0.06, 0.12), 1.0, 0.0, fresh[0]) as Node3D
	var light := MeshInstance3D.new()
	light.mesh = QuadMesh.new()
	(light.mesh as QuadMesh).size = Vector2(1.0, 2.1)
	light.position = Vector3(0.0, 1.05, -0.12)
	light.material_override = made("""
shader_type spatial;
render_mode unshaded, shadows_disabled;
void fragment() {
	float glow = smoothstep(0.75, 0.0, length((UV - vec2(0.5, 0.62)) * vec2(1.0, 0.8)));
	ALBEDO = mix(vec3(0.98, 0.72, 0.30), vec3(1.0, 0.97, 0.78), glow + 0.06 * sin(TIME * 2.0));
}
""")
	fresh[0].add_child(light)
	_own.append(func() -> void: leaf.rotation.y = -1.75 * smoothstep(0.0, 1.0, _spin))


func _pair_flags() -> void:
	for k in 3:
		var pole := _thing(["flag_pole", Vector3(3.2 + 1.8 * float(k), 0.0, -0.8 - 0.3 * float(k % 2)), 1.35, 0.0])
		for j in 2:
			var flag := stage.call("add_village", ["flag_violet", "flag_gold"][j], Vector3(0.03, 1.88 - 0.44 * float(j), 0), 1.0, 0.0, pole) as Node3D
			_own.append(func() -> void: flag.rotation.y = 0.25 * sin(_t * 2.2 + float(k) + 0.4 * float(j)))


func _hill_lamps() -> void:
	for k in 2:
		_ball(Vector3(-0.34 + 0.68 * float(k), 1.54, -0.12), 0.12, Color("FFE9A8"), 1.2, fresh[0])


func _pennants() -> void:
	for k in 3:
		var stack := fresh[k]
		var pole := stage.call("add_village", "flag_pole", Vector3(0.0, 2.9, 0.0), 0.8, 0.0, stack) as Node3D
		stage.call("add_village", "flag_gold" if k % 2 else "flag_violet", Vector3(0.03, 1.86, 0), 1.0, 0.0, pole)


func _pinwheels() -> void:
	for k in 3:
		var top := stage.call("add_village", ["pole_top_red", "pole_top_blue", "pole_top_green"][k], Vector3(0.02, 2.88, 0.10), 1.25, 0.0, fresh[k]) as Node3D
		_own.append(func() -> void: top.rotation.z = _t * (1.6 + 0.3 * float(k)))


func _tenant() -> void:
	var bird := stage.call("add_doel", Vector3(4.92, 2.56, 0.20), 1.7, -1.2, self) as Node3D
	fresh.append(bird)
	_sizes.append(bird.scale)


func _glowworms() -> void:
	for k in (6 if _low else 12):
		var fly := _ball(Vector3.ZERO, 0.05, Color(0.85, 1.0, 0.45), 3.0)
		var s := float(k) * 1.37
		_own.append(func() -> void:
			fly.visible = _spin > 0.0
			fly.position = Vector3(4.8 + 2.1 * sin(_t * 0.4 + s), 1.5 + 0.9 * sin(_t * 0.7 + s * 2.0), 0.2 + 1.2 * cos(_t * 0.35 + s)))


# =============================================================================
# The celebration
# =============================================================================

## Before it is there: nothing of the new thing, nobody who comes with it.
func hide_new() -> void:
	for node in fresh:
		node.visible = false
	for one in _comers:
		one["grown"] = 0.001


## It grows out of the ground, thing by thing, with dust and golden stars; then its people come.
## Gives back the tween (to be hurried on by a tap).
func grow() -> Tween:
	var up := create_tween()
	for k in fresh.size():
		var node := fresh[k]
		var full := _sizes[k]
		up.tween_callback(func() -> void:
			node.visible = true
			node.scale = full * Vector3(0.4, 0.06, 0.4)
			var at := node.position if node.position.length() > 0.1 else Vector3(5.0, 0.6, -0.8)
			for i in 4:
				puff(at + Vector3(-0.9 + 0.6 * float(i), 0.15, 0.5), Vector3(-0.4 + 0.27 * float(i), 0.6, 0.3), 0.45, 1.0, Color(1.0, 0.97, 0.88, 0.6)))
		up.tween_property(node, "scale", full * Vector3(0.94, 1.08, 0.94), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(node, "scale", full, 0.20 if fresh.size() > 3 else 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	up.tween_callback(wake)
	return up


## It stands: everything in it moves, and its people are there.
func wake() -> void:
	for k in fresh.size():
		fresh[k].visible = true
		fresh[k].scale = _sizes[k]
	var on := create_tween().set_parallel()
	on.tween_property(self, "_spin", 1.0, 0.8)
	for one in _comers:
		on.tween_method(func(f: float) -> void: one["grown"] = f, 0.001, 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## The hero and Doel show how it went. "retry": a friendly clap, no fuss.
func cheer(state: String, stars: int) -> void:
	_glad = state != "retry"
	_mood = ["Clap", "Wave"] if not _glad else (["Celebrate", "Dance", "Victory", "Clap"] if stars >= 3 else ["Celebrate", "Clap", "Victory"])
	_mood_at = 0
	_mood_wait = 0.0
	if _glad:
		rejoice(HERO_AT)
		sparkle(HERO_AT + Vector3(0.0, 2.6, 0.2), 20)


var _glad: bool = true
var _mood: Array = []
var _mood_at: int = 0
var _mood_wait: float = 0.0


func _hero_lives(delta: float) -> void:
	_mood_wait -= delta
	if _mood_wait > 0.0 or hero == null:
		return
	stage.call("play_anim", hero, [_mood[_mood_at % _mood.size()], "Victory"] as Array[String])
	_mood_at += 1
	_mood_wait = 3.0
	if _glad and _mood_at % 3 == 0 and not _low:
		rejoice(HERO_AT)


## Where golden stars fly up over the new thing.
func middle() -> Vector3:
	return Vector3(4.9, 1.7, -0.6)


func _process(delta: float) -> void:
	super._process(delta)
	if not _mood.is_empty():
		_hero_lives(delta)
	for move in _own:
		move.call()
