extends RefCounted
## IsleTales - the tales of the coral island, beat by beat (as TownTales). The island, its people and Hakim Chacha are made up; al-Jazari was a real
## engineer: he is only told about, never shown (docs/stages/STAGE-03.md).

const DECK := 0.33
const HAKIM := "হাকিম চাচা"
const TALES := {
	# 3.1: the boat has come to the outer end of the jetty; the storm has taken its middle.
	"c01_jetty": {"area": "coral", "pieces": 0, "hero": Vector3(-7.9, DECK, 13.0), "hero_turn": PI - 0.35, "doel": Vector3(-6.7, DECK, 13.3), "doel_turn": PI,
		"view": [Vector3(-3.2, 4.4, 21.6), Vector3(-6.4, 1.0, 7.0), 40.0],
		"props": {"boat": ["town_rowboat", Vector3(-4.7, -0.52, 12.9), 0.9, 0.06, "bob"], "book": ["town_bluebook", Vector3(-7.0, DECK + 0.75, 12.4), 0.8, PI, "hidden"], "open": ["town_open_book", Vector3(-7.1, DECK, 12.0), 0.55, PI, "hidden"]},
		"folk": [["student_boy", Vector3(-7.95, DECK, 5.7), "stay", {"face": 5, "size": 1.42, "clips": ["wave", "look", "talk"]}, true], ["student_girl", Vector3(-6.85, DECK, 5.5), "stay", {"face": -5, "size": 1.42, "clips": ["wave", "look", "idle"]}, true]],
		"beats": [
			{"t": 1.0, "do": [["person", "student_boy", "wave"], ["person", "student_girl", "wave"]]},
			{"who": "ছোট বন্ধু", "says": "c1_broken", "t": 3.6, "glide": 2.6, "view": [Vector3(-3.6, 3.4, 14.6), Vector3(-7.2, 1.0, 6.4), 38.0], "do": [["person", "student_boy", "talk"]]},
			{"who": "ছোট বন্ধু", "says": "c1_help", "t": 3.8, "do": [["person", "student_girl", "talk"]]},
			{"doel": "c1_yes", "t": 3.4, "glide": 2.0, "view": [Vector3(-12.2, 3.3, 7.2), Vector3(-7.0, 1.25, 12.8), 38.0], "do": [["hero", "Celebrate", 1.6]]},
			{"doel": "c1_book", "t": 3.8, "do": [["show", "book"], ["glow", Vector3(-7.1, DECK + 1.0, 12.2), 3.4, "8FD8FF"], ["spark", Vector3(-7.0, DECK + 1.0, 12.4)], ["sound", "sparkle"]], "touch": Vector3(-7.0, DECK + 0.9, 12.4)},
			{"t": 1.6, "do": [["hide", "book"], ["grow", "open", 0.7], ["sound", "open"], ["spark", Vector3(-7.2, DECK + 1.2, 12.0)], ["hero", "LookAround", 1.4]]},
		]},
	# 3.1, end: over the new jetty to the friends; an old man comes along the beach.
	"c01_end": {"area": "coral", "pieces": 6, "hide": [], "hero": Vector3(-7.4, DECK, 10.4), "hero_turn": PI, "doel": Vector3(-6.4, DECK, 10.9), "doel_turn": PI,
		"view": [Vector3(-2.6, 3.6, 15.6), Vector3(-6.8, 1.0, 6.4), 40.0],
		"props": {"boat": ["town_rowboat", Vector3(-4.7, -0.52, 12.9), 0.9, 0.06, "bob"], "book": ["town_bluebook", Vector3(-5.15, 0.62, 5.0), 0.52, 0.2, "hidden"]},
		"folk": [["student_boy", Vector3(-8.0, DECK, 5.3), "stay", {"face": 15, "size": 1.42, "clips": ["wave", "look"]}, true], ["student_girl", Vector3(-6.6, 0.0, 3.6), "stay", {"face": 0, "size": 1.42, "clips": ["wave", "look"]}, true]],
		"beats": [
			{"t": 2.4, "do": [["walk", Vector3(-7.2, DECK, 6.4), 2.4], ["fly", Vector3(-6.3, DECK, 6.9), 2.0], ["person", "student_boy", "wave"], ["person", "student_girl", "wave"]]},
			{"who": "ছোট বন্ধু", "says": "c1_thanks", "t": 3.2, "do": [["hero", "Celebrate", 1.8], ["sound", "coin"], ["spark", Vector3(-7.4, 1.0, 8.6)]]},
			{"t": 2.2, "glide": 2.2, "view": [Vector3(-3.0, 2.7, 10.6), Vector3(-5.4, 1.1, 3.8), 38.0], "do": [["dash", "hakim", Vector3(-3.8, 0.0, 4.4), 2.1, -1.15], ["walk", Vector3(-5.7, 0.0, 4.7), 1.8]]},
			{"who": HAKIM, "says": "c1_hakim", "t": 6.0, "do": [["face", 1.2, 0.4], ["person", "hakim", "talk"], ["show", "book"], ["glow", Vector3(-5.1, 0.9, 5.0), 1.6, "8FD8FF"]]},
			{"t": 1.0, "do": [["person", "hakim", "wave"], ["hero", "Wave", 1.6]]},
		]},
	# 3.2, start: along the beach to the shed one has seen from the boat.
	"c02_walk": {"area": "coral", "hero": Vector3(-5.6, 0.0, 4.6), "hero_turn": 1.2, "doel": Vector3(-6.6, 0.0, 5.0), "doel_turn": 0.0,
		"view": [Vector3(-3.0, 2.7, 10.6), Vector3(-5.0, 1.1, 3.8), 38.0],
		"beats": [
			{"t": 1.0, "do": [["dash", "hakim", Vector3(-3.8, 0.0, 4.4), 0.9, -1.15]]},
			{"who": HAKIM, "says": "c2_come", "t": 4.6, "do": [["person", "hakim", "talk"], ["hero", "Celebrate", 1.6]]},
			{"t": 2.6, "glide": 2.6, "view": [Vector3(1.4, 3.4, 13.4), Vector3(-2.0, 1.4, 0.8), 40.0], "do": [["dash", "hakim", Vector3(-1.4, 0.0, 2.2), 2.5, 3.6], ["walk", Vector3(-3.0, 0.0, 3.3), 2.6], ["fly", Vector3(-3.9, 0.0, 4.0), 2.2]]},
		]},
	# 3.2, in the shed: the blue book on the bench; out of it comes a water wheel.
	"c02_jazari": {"area": "coral", "indoors": true, "hero": Vector3(-3.5, 0.1, -2.5), "hero_turn": 1.2, "doel": Vector3(-5.35, 1.12, -2.3), "doel_turn": 0.0,
		"view": [Vector3(-0.5, 2.7, -6.6), Vector3(-2.5, 1.35, -1.4), 50.0],
		"props": {"bench": ["low_table", Vector3(-1.9, 0.1, -2.5), 1.7, 0.0], "book": ["town_open_book", Vector3(-1.9, 0.98, -2.5), 0.50, PI], "wheel": ["town_wheel", Vector3(-1.9, 1.68, -2.5), 0.17, 0.0, "hidden"], "stand": ["town_pier", Vector3(-1.9, 1.16, -2.5), 0.17, 0.0, "hidden"]},
		"beats": [
			{"t": 0.8, "do": [["dash", "hakim", Vector3(-0.35, 0.1, -3.1), 0.7, -1.75]]},
			{"who": HAKIM, "says": "c2_book", "t": 3.8, "do": [["person", "hakim", "talk"], ["hero", "LookAround", 2.0]], "touch": Vector3(-1.9, 1.2, -2.5)},
			{"t": 1.8, "glide": 1.6, "view": [Vector3(-0.8, 2.6, -6.3), Vector3(-2.3, 1.4, -1.8), 45.0], "do": [["glow", Vector3(-1.9, 1.6, -2.4), 3.0, "8FD8FF"], ["sound", "sparkle"], ["spark", Vector3(-1.9, 1.5, -2.5)], ["grow", "stand", 0.7], ["grow", "wheel", 0.9], ["spin", "wheel", Vector3.BACK, 1.1]]},
			{"who": HAKIM, "says": "c2_jazari_1", "t": 5.6, "do": [["person", "hakim", "talk"]]},
			{"who": HAKIM, "says": "c2_jazari_2", "t": 5.4, "do": [["person", "hakim", "talk"]]},
			{"doel": "c2_can_we", "t": 3.4, "do": [["hero", "Think", 2.4]]},
			{"who": HAKIM, "says": "c2_know", "t": 4.6, "do": [["person", "hakim", "talk"], ["hero", "Celebrate", 1.6]]},
		]},
	# 3.2, end: a toolbox of one's own; out on the cove lie boards beside an old boat (3.3).
	"c02_end": {"area": "coral", "hero": Vector3(-3.2, 0.0, 1.6), "hero_turn": 0.7, "doel": Vector3(-4.3, 0.0, 2.2), "doel_turn": 0.0,
		"view": [Vector3(-0.6, 3.2, 9.6), Vector3(-2.0, 0.7, 0.4), 40.0],
		"props": {"box": ["isle_toolbox", Vector3(-1.2, 0.72, 1.4), 0.8, 0.2]},
		"beats": [
			{"t": 0.8, "do": [["dash", "hakim", Vector3(-0.6, 0.0, 0.9), 0.7, -0.7]]},
			{"who": HAKIM, "says": "c2_tools", "t": 4.4, "do": [["person", "hakim", "give"], ["move", "box", Vector3(-2.6, 0.0, 2.3), 1.4, 0.5], ["hero", "Celebrate", 2.4], ["sound", "coin"]]},
			{"doel": "c2_look", "t": 4.4, "glide": 2.8, "view": [Vector3(5.0, 3.0, 9.6), Vector3(8.2, 0.8, 1.2), 40.0], "do": [["fly", Vector3(6.4, 0.9, 3.0), 2.0]]},
			{"t": 1.2},
		]},
	# 3.3: out of the shed, along the beach to the cove; boards lie on the sand and swim in the water.
	"c03_open": {"area": "coral", "timber": 0, "decks": 0, "hero": Vector3(-2.6, 0.0, 1.9), "hero_turn": 1.1, "doel": Vector3(-3.6, 0.0, 2.6), "doel_turn": 0.0,
		"view": [Vector3(-1.4, 3.0, 9.6), Vector3(-1.2, 1.0, 0.8), 40.0],
		"props": {"box": ["isle_toolbox", Vector3(-1.9, 0.0, 2.4), 0.62, 0.2]},
		"beats": [
			{"t": 1.0, "do": [["dash", "hakim", Vector3(-0.9, 0.0, 1.5), 0.9, 0.9]]},
			{"who": HAKIM, "says": "c3_storm", "t": 4.4, "glide": 3.0, "view": [Vector3(1.6, 3.8, 12.6), Vector3(5.6, 0.7, 3.2), 42.0], "do": [["person", "hakim", "talk"]]},
			{"doel": "c3_find", "t": 3.4, "do": [["hero", "Celebrate", 1.6], ["fly", Vector3(3.4, 0.9, 4.0), 2.0]]},
			{"t": 2.2, "do": [["walk", Vector3(1.8, 0.0, 3.0), 2.2], ["dash", "hakim", Vector3(3.0, 0.0, 2.0), 2.2, 0.3]]},
		]},
	# 3.3, end: six boards in the cart; the broken bridge waits.
	"c03_end": {"area": "coral", "timber": 1, "decks": 0, "hero": Vector3(10.4, 0.0, -0.4), "hero_turn": 0.6, "doel": Vector3(9.4, 0.0, 0.4), "doel_turn": 0.0,
		"view": [Vector3(15.4, 3.6, 5.6), Vector3(11.7, 0.9, -1.2), 40.0],
		"beats": [
			{"t": 0.9, "do": [["dash", "hakim", Vector3(13.4, 0.0, -0.4), 0.8, -0.8], ["hero", "Celebrate", 1.6]]},
			{"who": HAKIM, "says": "c3_all", "t": 3.4, "do": [["person", "hakim", "talk"], ["sound", "coin"], ["spark", Vector3(12.0, 1.3, -1.0)]]},
			{"doel": "c3_bridge", "t": 4.0, "glide": 2.8, "view": [Vector3(11.2, 4.0, 6.4), Vector3(18.8, 1.2, -5.0), 42.0], "do": [["fly", Vector3(14.0, 1.2, -3.0), 2.2]]},
			{"t": 1.2},
		]},
	# 3.4: the cart has come to the bridge; the plan stands in the blue book.
	"c04_plan": {"area": "coral", "timber": 1, "decks": 0, "hero": Vector3(11.0, 0.0, 0.2), "hero_turn": 0.9, "doel": Vector3(10.0, 0.0, 0.8), "doel_turn": 0.0,
		"view": [Vector3(15.8, 3.7, 6.2), Vector3(12.3, 0.9, -0.6), 40.0],
		"props": {"book": ["town_open_book", Vector3(12.9, 0.0, 0.5), 0.62, -0.5, "hidden"]},
		"beats": [
			{"t": 1.0, "do": [["dash", "hakim", Vector3(14.0, 0.0, 0.1), 0.9, -0.9]]},
			{"who": HAKIM, "says": "c4_plan", "t": 4.6, "do": [["person", "hakim", "talk"], ["grow", "book", 0.7], ["glow", Vector3(12.9, 0.9, 0.2), 2.2, "8FD8FF"], ["sound", "open"]]},
			{"doel": "c4_look", "t": 3.6, "glide": 2.4, "view": [Vector3(13.6, 5.2, 6.8), Vector3(19.8, 0.8, -5.4), 42.0], "do": [["fly", Vector3(16.6, 1.6, -4.4), 2.0], ["hero", "Think", 2.0]]},
		]},
	# 3.4: the bridge is whole; the two friends run across.
	"c04_cross": {"area": "coral", "timber": 1, "decks": 6, "hero": Vector3(13.4, 0.0, -2.0), "hero_turn": 1.5, "doel": Vector3(12.4, 0.0, -1.2), "doel_turn": 0.0,
		"view": [Vector3(13.6, 4.4, 5.6), Vector3(18.6, 1.0, -5.2), 42.0],
		"folk": [["student_boy", Vector3(12.6, 0.0, -4.0), "stay", {"face": 80, "size": 1.42, "clips": ["look", "wave"]}, true], ["student_girl", Vector3(11.8, 0.0, -4.8), "stay", {"face": 80, "size": 1.42, "clips": ["wave", "look"]}, true]],
		"beats": [
			{"t": 0.9, "do": [["dash", "hakim", Vector3(14.4, 0.0, -2.0), 0.8, 1.6], ["spark", Vector3(20.4, 1.6, -5.8)], ["sound", "sparkle"]]},
			{"who": HAKIM, "says": "c4_done", "t": 4.4, "do": [["person", "hakim", "wave"], ["hero", "Celebrate", 2.2]]},
			{"who": "ছোট বন্ধুরা", "says": "c4_cross", "t": 4.4, "glide": 2.6, "view": [Vector3(14.4, 3.7, 3.6), Vector3(18.0, 1.6, -5.6), 46.0], "do": [["dash", "student_boy", Vector3(20.0, 1.05, -5.75), 4.0, 0.0], ["dash", "student_girl", Vector3(18.8, 1.05, -5.55), 4.2, 0.0]]},
			{"t": 1.0, "do": [["person", "student_boy", "wave"], ["person", "student_girl", "wave"]]},
		]},
	# 3.4, end: along the bridge; the mist goes, and there is the island of the bamboo.
	"c04_bamboo": {"area": "coral", "timber": 1, "decks": 6, "mist": true, "hero": Vector3(17.6, 1.05, -5.3), "hero_turn": 1.72, "doel": Vector3(18.8, 1.6, -5.0), "doel_turn": 0.0,
		"view": [Vector3(12.8, 3.4, -3.0), Vector3(20.0, 1.5, -5.8), 42.0],
		"folk": [["butterfly", Vector3(27.6, 1.6, -5.6), "flit", {"size": 1.8, "flowers": [Vector3(27.6, 1.6, -5.6), Vector3(29.4, 1.8, -4.6), Vector3(28.4, 1.4, -8.2)]}, true]],
		"beats": [
			{"t": 2.8, "glide": 3.4, "view": [Vector3(17.6, 4.1, -3.6), Vector3(30.0, 1.9, -7.8), 46.0], "do": [["walk", Vector3(24.4, 0.98, -6.42), 4.0], ["fly", Vector3(24.8, 1.9, -5.9), 3.0], ["clear", 3.4]]},
			{"doel": "c4_bamboo", "t": 3.8, "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c4_go", "t": 3.6, "do": [["hero", "Celebrate", 1.8]]},
			{"t": 0.8},
		]},
	# 3.5: over the bridge of 3.4 into the wood; from somewhere comes a knocking.
	"c05_enter": {"area": "bamboo", "lift": 0, "hero": Vector3(-18.6, 1.02, 9.1), "hero_turn": 1.93, "doel": Vector3(-17.0, 1.55, 8.9), "doel_turn": 0.0,
		"view": [Vector3(-24.4, 4.3, 12.6), Vector3(-13.0, 1.7, 6.0), 44.0],
		"folk": [["butterfly", Vector3(-14.0, 1.7, 7.0), "flit", {"size": 1.8, "flowers": [Vector3(-14.0, 1.6, 7.0), Vector3(-11.4, 1.5, 4.6), Vector3(-10.8, 1.3, 3.4)]}, true]],
		"beats": [
			{"t": 2.0, "do": [["walk", Vector3(-15.0, 0.62, 7.75), 2.0], ["fly", Vector3(-13.4, 0.3, 6.6), 2.0]]},
			{"t": 2.2, "glide": 2.6, "view": [Vector3(-20.6, 3.4, 13.0), Vector3(-10.0, 1.8, 3.4), 44.0], "do": [["walk", Vector3(-11.2, 0.0, 5.9), 2.2], ["fly", Vector3(-10.0, 0.0, 5.8), 2.0]]},
			{"doel": "c5_sound", "t": 3.6, "glide": 3.0, "view": [Vector3(-14.4, 3.0, 11.4), Vector3(-7.4, 2.6, 0.4), 44.0], "do": [["sound", "impact"], ["hero", "LookAround", 2.2]]},
			{"t": 0.7, "do": [["sound", "impact"]]},
			{"doel": "c5_find", "t": 2.8, "do": [["sound", "impact"], ["hero", "Celebrate", 1.4]]},
		]},
	# 3.5, end: the knocking is a basket that swings against a great tree, and in the tree there is a village.
	"c05_found": {"area": "bamboo", "lift": 0, "hero": Vector3(-1.4, 0.0, 3.6), "hero_turn": PI - 0.3, "doel": Vector3(-0.2, 0.0, 4.0), "doel_turn": PI,
		"view": [Vector3(1.4, 2.3, 10.4), Vector3(-2.2, 1.7, -1.0), 46.0],
		"folk": [["rayhan", Vector3(-3.6, 4.72, -1.62), "stay", {"face": 10, "size": 1.42, "clips": ["wave", "look", "wave"]}, true]],
		"beats": [
			{"t": 1.0, "do": [["sound", "impact"]]},
			{"t": 2.8, "glide": 3.0, "view": [Vector3(1.0, 3.4, 9.6), Vector3(-3.2, 5.4, -3.6), 50.0], "do": [["sound", "impact"], ["hero", "LookAround", 2.4], ["fly", Vector3(-1.2, 4.2, 1.4), 2.4]]},
			{"doel": "c5_basket", "t": 4.2, "do": [["sound", "impact"], ["hero", "Celebrate", 1.6]]},
			{"who": "রায়হান", "says": "c5_help", "t": 4.0, "glide": 1.8, "view": [Vector3(-1.0, 5.6, 6.4), Vector3(-3.4, 5.3, -2.4), 40.0], "do": [["person", "rayhan", "wave"]]},
			{"t": 0.8, "do": [["person", "rayhan", "wave"]]},
		]},
	# 3.6: up on the balcony; the rope of the lift has slipped off.
	"c06_meet": {"area": "bamboo", "lift": 0, "hero": Vector3(-4.9, 4.72, -1.75), "hero_turn": 1.35, "doel": Vector3(-5.9, 5.58, -1.5), "doel_turn": 0.0,
		"view": [Vector3(-1.2, 6.9, 4.8), Vector3(-3.4, 5.5, -2.6), 42.0],
		"folk": [["rayhan", Vector3(-3.1, 4.72, -1.95), "stay", {"face": -60, "size": 1.42, "clips": ["look", "talk", "wave"]}, true]],
		"props": {"box": ["isle_toolbox", Vector3(-4.3, 4.72, -1.35), 0.5, 0.2, "hidden"]},
		"beats": [
			{"who": "রায়হান", "says": "c6_name", "t": 3.6, "do": [["person", "rayhan", "wave"], ["hero", "Wave", 1.8]]},
			{"who": "রায়হান", "says": "c6_rope", "t": 3.4, "glide": 1.8, "view": [Vector3(3.6, 6.6, 3.4), Vector3(-1.4, 4.8, -2.8), 44.0], "do": [["person", "rayhan", "talk"]]},
			{"who": "রায়হান", "says": "c6_fruit", "t": 3.6, "do": [["person", "rayhan", "talk"]]},
			{"doel": "c6_box", "t": 4.0, "glide": 1.6, "view": [Vector3(-1.2, 6.9, 4.8), Vector3(-3.8, 5.4, -2.2), 42.0], "do": [["show", "box"], ["spark", Vector3(-4.3, 5.1, -1.35)], ["sound", "open"], ["hero", "Celebrate", 1.6]]},
		]},
	# 3.6, end: the fruit is up; from the balcony one sees the station of the cable way (3.7).
	"c06_view": {"area": "bamboo", "lift": 1, "hero": Vector3(-2.7, 4.72, -2.2), "hero_turn": 1.2, "doel": Vector3(-1.9, 5.58, -1.9), "doel_turn": 0.0,
		"view": [Vector3(2.4, 7.0, 4.4), Vector3(-2.2, 5.0, -2.8), 44.0],
		"folk": [["rayhan", Vector3(-3.9, 4.72, -1.62), "stay", {"face": 60, "size": 1.42, "clips": ["look", "wave", "talk"]}, true], ["student_girl", Vector3(-4.9, 4.72, -1.62), "stay", {"face": 60, "size": 1.36, "clips": ["wave", "look"]}, true]],
		"props": {"fruit": ["wood_fruit", Vector3(-2.2, 4.80, -1.7), 1.1, 0.0]},
		"beats": [
			{"who": "রায়হান", "says": "c6_thanks", "t": 4.4, "do": [["person", "rayhan", "wave"], ["person", "student_girl", "wave"], ["hero", "Celebrate", 2.0], ["sound", "coin"]]},
			{"who": "রায়হান", "says": "c6_cable", "t": 4.6, "glide": 3.0, "view": [Vector3(-0.8, 7.3, -0.6), Vector3(9.4, 1.6, -0.4), 48.0], "do": [["face", 1.75, 0.5], ["person", "rayhan", "talk"]]},
			{"who": "রায়হান", "says": "c6_wheel", "t": 3.6, "do": [["person", "rayhan", "talk"]]},
			{"doel": "c6_go", "t": 3.6, "do": [["fly", Vector3(3.6, 5.2, -1.2), 2.2]]},
		]},
	# 3.7: down from the tree with Rayhan to the station with the red roof; its axle is empty.
	"c07_station": {"area": "bamboo", "lift": 1, "state": {"cable": 0, "bridge": 0}, "hero": Vector3(5.9, 0.0, 3.6), "hero_turn": 1.6, "doel": Vector3(5.0, 0.0, 4.6), "doel_turn": 0.0,
		"view": [Vector3(6.6, 3.6, 12.6), Vector3(8.4, 1.5, 0.8), 42.0],
		"folk": [["rayhan", Vector3(7.4, 0.0, 3.3), "stay", {"face": 60, "size": 1.42, "clips": ["look", "talk", "wave"]}, true]],
		"props": {"squirrel": ["wood_squirrel", Vector3(11.6, 0.0, 3.4), 1.5, 0.4]},
		"beats": [
			{"who": "রায়হান", "says": "c7_here", "t": 3.4, "glide": 2.0, "view": [Vector3(8.2, 2.9, 7.6), Vector3(9.6, 1.6, 0.4), 42.0], "do": [["person", "rayhan", "talk"]]},
			{"doel": "c7_look", "t": 3.2, "glide": 1.6, "view": [Vector3(6.6, 3.6, 12.6), Vector3(8.4, 1.3, 0.8), 42.0], "do": [["hero", "LookAround", 2.2]]},
			{"doel": "c7_tail", "t": 3.6, "do": [["turn", "squirrel", -1.6, 0.3], ["move", "squirrel", Vector3(5.4, 0.0, 5.8), 2.6, 0.5], ["fly", Vector3(5.2, 0.4, 6.4), 2.2]]},
		]},
	# 3.7, between its two halves: across the rafts, between the stones, there it lies.
	"c07_found": {"area": "bamboo", "lift": 1, "state": {"cable": 0, "bridge": 0}, "hero": Vector3(-0.5, 0.0, 4.6), "hero_turn": 1.3, "doel": Vector3(3.2, 0.0, 5.6), "doel_turn": -2.0,
		"view": [Vector3(4.6, 2.6, 10.8), Vector3(1.6, 0.9, 3.8), 42.0],
		"folk": [["rayhan", Vector3(2.7, 0.0, 3.6), "stay", {"face": -60, "size": 1.42, "clips": ["look", "wave", "talk"]}, true]],
		"props": {"wheel": ["wood_wheel", Vector3(0.7, 0.36, 3.7), 1.0, 0.5], "leaf": ["fern", Vector3(0.5, 0.0, 4.2), 1.0, 0.0], "squirrel": ["wood_squirrel", Vector3(1.2, 0.0, 2.6), 1.5, 0.6]},
		"beats": [
			{"t": 1.4, "do": [["hero", "LookAround", 1.4]]},
			{"doel": "c7_found", "t": 3.6, "do": [["spark", Vector3(0.7, 0.9, 3.9)], ["sound", "sparkle"], ["move", "wheel", Vector3(1.3, 0.62, 4.5), 0.9, 0.5], ["hero", "Celebrate", 1.8]]},
			{"who": "রায়হান", "says": "c7_back", "t": 3.2, "do": [["person", "rayhan", "wave"]]},
		]},
	# 3.7, end: on the cliff on the other side; Rayhan comes by the cable too, and there hangs the broken bridge.
	"c07_far": {"area": "bamboo", "lift": 1, "state": {"cable": 1, "bridge": 0}, "hero": Vector3(12.9, 2.5, -4.6), "hero_turn": 1.9, "doel": Vector3(13.9, 2.5, -3.9), "doel_turn": 0.6,
		"view": [Vector3(10.6, 6.4, 3.4), Vector3(12.6, 3.6, -5.0), 46.0],
		"folk": [["rayhan", Vector3(11.7, 2.5, -4.0), "stay", {"face": 90, "size": 1.42, "clips": ["look", "wave", "talk"]}, true]],
		"beats": [
			{"t": 1.2, "do": [["person", "rayhan", "wave"], ["hero", "Wave", 1.4]]},
			{"who": "রায়হান", "says": "c7_far", "t": 4.0, "glide": 2.6, "view": [Vector3(14.6, 6.6, 3.0), Vector3(17.6, 2.4, -7.2), 48.0], "do": [["person", "rayhan", "talk"]]},
			{"doel": "c7_two", "t": 3.8, "glide": 1.8, "view": [Vector3(11.6, 5.4, 2.6), Vector3(13.8, 4.4, -5.0), 48.0], "do": [["hero", "Celebrate", 1.6], ["person", "rayhan", "wave"]]},
		]},
	# 3.8: what one sees from the cliff: the middle of the bridge lies in the gorge.
	"c08_low": {"area": "bamboo", "lift": 1, "state": {"cable": 1, "bridge": 0}, "hero": Vector3(13.0, 2.5, -4.5), "hero_turn": 2.0, "doel": Vector3(14.0, 2.5, -3.8), "doel_turn": 0.8,
		"view": [Vector3(12.0, 5.6, 2.6), Vector3(14.8, 4.5, -5.6), 48.0],
		"folk": [["rayhan", Vector3(11.8, 2.5, -4.0), "stay", {"face": 80, "size": 1.42, "clips": ["talk", "look", "wave"]}, true]],
		"beats": [
			{"who": "রায়হান", "says": "c8_low", "t": 4.0, "glide": 2.4, "view": [Vector3(16.4, 6.2, 1.8), Vector3(18.0, 1.2, -7.4), 46.0], "do": [["person", "rayhan", "talk"]]},
			{"doel": "c8_ropes", "t": 3.6, "glide": 1.6, "view": [Vector3(12.0, 5.6, 2.6), Vector3(14.8, 4.5, -5.6), 48.0], "do": [["hero", "Celebrate", 1.4]]},
		]},
	# 3.8, end: the first people go over; the mist goes away, and there are falls, a rainbow and a great wheel that stands still.
	"c08_falls": {"area": "bamboo", "lift": 1, "state": {"cable": 1, "bridge": 1, "far": 1}, "hero": Vector3(13.4, 2.5, -4.2), "hero_turn": 1.9, "doel": Vector3(14.3, 2.5, -3.5), "doel_turn": 0.9,
		"view": [Vector3(14.4, 6.2, 2.6), Vector3(18.2, 2.6, -7.2), 48.0],
		"folk": [["rayhan", Vector3(12.4, 2.5, -3.6), "stay", {"face": 90, "size": 1.42, "clips": ["wave", "look", "wave"]}, true], ["mother", Vector3(14.2, 2.35, -6.75), "stay", {"face": 95, "size": 1.42, "clips": ["look"]}, true], ["student_boy", Vector3(13.4, 2.45, -6.6), "stay", {"face": 95, "size": 1.36, "clips": ["wave"]}, true]],
		"beats": [
			{"t": 3.4, "do": [["dash", "mother", Vector3(20.6, 1.85, -7.5), 6.0], ["dash", "student_boy", Vector3(18.4, 1.68, -7.2), 5.0], ["hero", "Wave", 1.6], ["person", "rayhan", "wave"], ["sound", "coin"]]},
			{"t": 4.2, "glide": 3.4, "view": [Vector3(15.6, 6.8, 1.0), Vector3(40.0, 3.6, -19.0), 46.0], "do": [["clear", 2.6], ["sound", "sparkle"], ["face", 2.2, 0.6]]},
			{"doel": "c8_dry", "t": 4.4, "glide": 2.8, "view": [Vector3(24.0, 8.0, -4.8), Vector3(44.6, 1.8, -20.8), 40.0]},
			{"doel": "c8_near", "t": 2.6, "do": [["hero", "Celebrate", 1.8], ["fly", Vector3(21.6, 5.6, -8.4), 2.0]]},
		]},
	# 3.9: over the hanging bridge into the valley: water everywhere, and one garden that withers.
	"c09_dry": {"area": "falls", "state": {"bed": 0, "wheel": 0, "water": 0}, "hero": Vector3(-14.2, 0.5, 9.0), "hero_turn": 1.7, "doel": Vector3(-12.8, 0.1, 8.8), "doel_turn": 0.0,
		"view": [Vector3(-20.0, 4.6, 16.4), Vector3(-7.0, 2.4, 1.0), 48.0],
		"beats": [
			{"doel": "c9_water", "t": 3.6, "glide": 3.4, "view": [Vector3(-15.6, 4.2, 15.0), Vector3(-4.0, 2.2, 0.0), 48.0], "do": [["walk", Vector3(-9.6, 0.0, 7.4), 3.4], ["fly", Vector3(-8.0, 0.4, 7.4), 2.8]]},
			{"doel": "c9_why", "t": 4.2, "glide": 2.2, "view": [Vector3(-4.4, 4.6, 14.0), Vector3(-1.8, 0.5, 5.2), 42.0], "do": [["walk", Vector3(-7.2, 0.0, 6.6), 1.2], ["hero", "LookAround", 2.4]]},
		]},
	# 3.9, end: the way is right, but nothing comes; one follows it up, and there stands the great wheel.
	"c09_wheel": {"area": "falls", "state": {"bed": 1, "wheel": 0, "water": 0}, "hero": Vector3(-6.4, 0.0, 7.0), "hero_turn": 1.2, "doel": Vector3(-6.6, 0.0, 8.2), "doel_turn": 0.6,
		"view": [Vector3(-3.6, 4.8, 13.8), Vector3(-2.0, 0.5, 4.8), 42.0],
		"beats": [
			{"doel": "c9_where", "t": 4.0, "do": [["hero", "LookAround", 2.4]]},
			{"t": 3.6, "glide": 3.4, "view": [Vector3(-1.0, 4.2, 9.4), Vector3(-7.4, 2.8, -2.4), 48.0], "do": [["walk", Vector3(-3.0, 0.0, 1.4), 2.8], ["fly", Vector3(-2.0, 1.0, 2.4), 2.6]]},
			{"doel": "c9_wheel", "t": 3.6, "do": [["face", -2.3, 0.4], ["hero", "Celebrate", 1.6]]},
		]},
	# 3.10: at the great wheel. Half of its vessels are gone.
	"c10_mill": {"area": "falls", "state": {"bed": 1, "wheel": 0, "water": 0}, "hero": Vector3(-3.0, 0.0, 1.4), "hero_turn": -2.0, "doel": Vector3(-4.3, 0.0, 0.9), "doel_turn": -2.2,
		"view": [Vector3(-1.0, 4.0, 9.2), Vector3(-6.8, 2.5, -1.8), 46.0],
		"beats": [
			{"doel": "c10_stands", "t": 3.6, "do": [["hero", "LookAround", 2.2]]},
			{"doel": "c10_missing", "t": 3.6, "glide": 2.0, "view": [Vector3(-5.0, 3.3, 4.6), Vector3(-7.8, 2.4, -1.8), 46.0], "do": [["fly", Vector3(-5.0, 1.5, 1.5), 1.6]]},
		]},
	# 3.10, end: turned by hand it goes, and stops again: there is no water. Doel looks for where it should come from.
	"c10_cave": {"area": "falls", "state": {"bed": 1, "wheel": 1, "water": 0}, "hero": Vector3(-3.0, 0.0, 1.2), "hero_turn": -2.0, "doel": Vector3(-2.0, 0.0, 2.4), "doel_turn": -2.2,
		"view": [Vector3(-1.0, 4.0, 9.2), Vector3(-6.8, 2.5, -1.8), 46.0],
		"beats": [
			{"t": 3.4, "do": [["hub", 1.4, 3.2], ["hero", "Celebrate", 1.4], ["sound", "open"]]},
			{"doel": "c10_stops", "t": 3.8},
			{"t": 3.6, "glide": 3.6, "view": [Vector3(2.4, 4.6, 12.2), Vector3(8.6, 1.9, -1.6), 46.0], "do": [["fly", Vector3(6.6, 1.6, 3.2), 3.2]]},
			{"doel": "c10_way", "t": 4.0, "glide": 2.0, "view": [Vector3(5.6, 3.2, 7.6), Vector3(9.4, 1.9, -1.6), 42.0], "do": [["spark", Vector3(9.6, 2.2, 0.0)], ["sound", "sparkle"]]},
		]},
	# 3.11: before the fall. Behind the water there is a way.
	"c11_secret": {"area": "falls", "state": {"bed": 1, "wheel": 1, "water": 0, "stones": 0}, "hero": Vector3(1.0, 0.0, 1.6), "hero_turn": 1.6, "doel": Vector3(0.2, 0.0, 2.6), "doel_turn": 1.4,
		"view": [Vector3(1.0, 4.6, 12.6), Vector3(7.4, 1.6, -1.0), 47.0],
		"beats": [
			{"doel": "c11_secret", "t": 4.0, "glide": 3.0, "view": [Vector3(3.6, 3.8, 9.8), Vector3(8.4, 1.6, -1.6), 45.0], "do": [["walk", Vector3(3.2, 0.0, 2.8), 1.8], ["fly", Vector3(4.6, 1.2, 3.6), 2.0]]},
			{"doel": "c11_stones", "t": 3.6, "do": [["hero", "LookAround", 2.0]]},
		]},
	# 3.11: inside: still water, lanterns, a small boat with a vest in it.
	"c11_boat": {"area": "cave", "hero": Vector3(-4.6, 0.05, 2.4), "hero_turn": 1.2, "doel": Vector3(-3.6, 0.05, 3.2), "doel_turn": 0.8,
		"view": [Vector3(-1.4, 3.2, 8.2), Vector3(-1.6, 1.4, -2.0), 50.0],
		"props": {"boat": ["town_rowboat", Vector3(-1.4, -0.46, 1.6), 0.95, 1.45, "bob"], "vest": ["life_vest", Vector3(-3.4, 0.12, 1.4), 1.0, 0.3]},
		"beats": [
			{"doel": "c11_inside", "t": 3.8, "do": [["hero", "LookAround", 2.4]]},
			{"doel": "c11_vest", "t": 3.8, "do": [["spark", Vector3(-3.4, 0.6, 1.4)], ["hero", "Celebrate", 1.6]]},
		]},
	# 3.11, end: the landing; a wheel of brass without spokes, and steps up to the light.
	"c11_wheel": {"area": "cave", "state": {"spoke": 0}, "hero": Vector3(37.2, 0.05, -1.4), "hero_turn": 2.4, "doel": Vector3(38.7, 0.05, -3.4), "doel_turn": 2.2,
		"view": [Vector3(38.0, 3.6, 6.0), Vector3(40.4, 1.8, -4.4), 48.0],
		"beats": [
			{"doel": "c11_wheel", "t": 3.8, "glide": 2.4, "view": [Vector3(38.2, 2.8, 2.6), Vector3(39.8, 1.6, -4.6), 46.0], "do": [["walk", Vector3(37.3, 0.05, -3.0), 1.4], ["spark", Vector3(39.4, 1.7, -4.2)]]},
			{"doel": "c11_broken", "t": 4.0, "do": [["fly", Vector3(40.8, 1.4, -3.6), 1.4], ["hero", "LookAround", 2.0]]},
		]},
	# 3.12: at the wheel under the earth.
	"c12_look": {"area": "cave", "state": {"spoke": 0}, "hero": Vector3(37.2, 0.05, -2.8), "hero_turn": 2.0, "doel": Vector3(41.0, 0.05, -2.6), "doel_turn": -2.4,
		"view": [Vector3(38.4, 3.4, 5.0), Vector3(40.4, 1.8, -4.6), 48.0],
		"beats": [
			{"doel": "c12_three", "t": 4.0, "glide": 2.0, "view": [Vector3(38.6, 2.6, 1.6), Vector3(39.6, 1.6, -4.6), 46.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c12_up", "t": 4.0, "glide": 1.8, "view": [Vector3(38.4, 3.4, 4.4), Vector3(41.8, 2.6, -5.6), 48.0]},
		]},
	# 3.12, the end of the valley's trouble: the child turns the wheel, and the water goes from the gate over the wheel of 3.10 into the channel of 3.9.
	"c12_water": {"area": "falls", "state": {"bed": 1, "wheel": 1, "spokes": 1, "water": 0}, "hero": Vector3(5.0, 5.0, -6.6), "hero_turn": 2.7, "doel": Vector3(6.3, 5.0, -6.0), "doel_turn": 2.9,
		"view": [Vector3(4.4, 8.4, -0.8), Vector3(7.0, 6.2, -8.8), 48.0],
		"crank": {"line": "c12_turn", "turns": 8, "act": ["water", 0.0, 0.55]},
		"beats": [
			{"t": 3.0, "glide": 2.6, "view": [Vector3(0.8, 8.8, 5.6), Vector3(2.4, 4.6, -6.0), 48.0], "do": [["water", 1.0, 2.2], ["sound", "open"]]},
			{"t": 3.4, "glide": 2.4, "view": [Vector3(-1.4, 4.8, 9.0), Vector3(-6.6, 2.7, -1.8), 47.0], "do": [["water", 2.05, 0.8], ["sound", "sparkle"]]},
			{"doel": "c12_first", "t": 4.6, "glide": 2.2, "view": [Vector3(-2.4, 5.6, 14.4), Vector3(-1.8, 0.7, 4.2), 43.0], "do": [["water", 3.0, 2.6]]},
			{"doel": "c12_bloom", "t": 5.0, "do": [["water", 4.0, 2.8], ["sound", "coin"], ["folk", ["butterfly", Vector3(-3.0, 1.2, 5.0), "flit", {"size": 1.9, "flowers": [Vector3(-4.4, 1.0, 4.4), Vector3(-2.2, 1.0, 6.4), Vector3(0.6, 1.0, 4.8)]}, true]], ["folk", ["butterfly", Vector3(0.0, 1.4, 6.0), "flit", {"size": 1.7, "flowers": [Vector3(1.4, 1.0, 6.0), Vector3(-0.4, 1.0, 4.2), Vector3(-3.4, 1.0, 6.0)]}, true]]]},
			{"t": 3.8, "glide": 3.4, "view": [Vector3(-0.6, 13.0, 23.0), Vector3(-0.8, 1.6, -2.4), 44.0], "do": [["water", 5.0, 0.6], ["sound", "sparkle"]]},
		]},
	# 3.12, the last look: beyond the hills there is a town with a great clock.
	"c12_clock": {"area": "falls", "hide": ["tree_round", "wood_falls"], "state": {"bed": 1, "wheel": 1, "spokes": 1, "water": 1, "clock": 1}, "hero": Vector3(12.0, 5.0, -8.0), "hero_turn": 2.4, "doel": Vector3(11.2, 5.0, -7.0), "doel_turn": 2.4,
		"view": [Vector3(7.6, 8.6, -0.8), Vector3(14.6, 6.4, -12.0), 48.0],
		"beats": [
			{"doel": "c12_clock", "t": 4.4, "glide": 3.0, "view": [Vector3(11.0, 11.0, -3.0), Vector3(34.0, 11.4, -44.0), 40.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c12_town", "t": 3.6, "do": [["hero", "Celebrate", 1.6], ["fly", Vector3(13.6, 6.8, -10.0), 2.0]]},
		]},
	# 3.13, before the run: on the hill over the valley; there lies the town, and one sets out for it.
	"c13_far": {"area": "falls", "hide": ["tree_round", "wood_falls", "bush_pink"], "state": {"bed": 1, "wheel": 1, "spokes": 1, "water": 1, "clock": 1}, "hero": Vector3(11.6, 5.0, -6.4), "hero_turn": 2.5, "doel": Vector3(13.4, 5.6, -7.4), "doel_turn": 0.6,
		"view": [Vector3(11.6, 7.8, -0.8), Vector3(26.0, 8.0, -40.0), 46.0],
		"beats": [
			{"doel": "c13_there", "t": 3.4, "glide": 3.2, "view": [Vector3(12.6, 7.7, -2.2), Vector3(28.0, 8.8, -42.0), 44.0], "do": [["walk", Vector3(12.5, 5.0, -8.2), 1.8], ["fly", Vector3(14.9, 6.4, -9.4), 1.8]]},
			{"doel": "c13_quiet", "t": 3.8, "do": [["hero", "Think", 2.0]]},
		]},
	# 3.13: over the bridge from the valley to a town whose great gate is shut.
	"c13_gate": {"area": "gears", "state": {"gate": 0, "giant": 0, "tower": 0}, "hero": Vector3(-13.6, 0.0, 8.6), "hero_turn": 2.7, "doel": Vector3(-12.2, 0.0, 8.8), "doel_turn": 2.9,
		"view": [Vector3(-9.0, 5.2, 16.4), Vector3(-6.0, 3.6, -2.0), 48.0],
		"beats": [
			{"doel": "c13_shut", "t": 3.8, "glide": 3.0, "view": [Vector3(-10.4, 3.4, 13.0), Vector3(-11.4, 2.9, 2.6), 46.0], "do": [["walk", Vector3(-12.6, 0.0, 6.4), 2.0], ["fly", Vector3(-10.6, 0.8, 6.2), 2.0]]},
			{"doel": "c13_lights", "t": 3.6, "glide": 1.8, "view": [Vector3(-11.0, 3.4, 9.6), Vector3(-11.6, 3.7, 2.6), 44.0], "do": [["spark", Vector3(-11.6, 4.1, 3.8)]]},
		]},
	# 3.13, end: open. Behind it a workshop; the clock on the tower still stands.
	"c13_inside": {"area": "gears", "state": {"gate": 1, "giant": 0, "tower": 0}, "hero": Vector3(-11.6, 0.0, 5.4), "hero_turn": PI, "doel": Vector3(-10.4, 0.0, 5.6), "doel_turn": PI,
		"view": [Vector3(-11.4, 3.4, 11.8), Vector3(-11.0, 2.2, 1.0), 46.0],
		"beats": [
			{"doel": "c13_open", "t": 3.6, "do": [["hero", "Celebrate", 1.6]]},
			{"t": 2.4, "glide": 2.6, "view": [Vector3(-13.6, 2.7, 8.4), Vector3(-6.0, 2.3, -6.0), 38.0], "do": [["walk", Vector3(-10.8, 0.0, 0.8), 2.4], ["fly", Vector3(-9.2, 1.0, 0.2), 2.2]]},
			{"doel": "c13_shop", "t": 3.8, "do": [["face", 2.4, 0.5], ["hero", "LookAround", 1.8]]},
		]},
	# 3.14: in the workshop the blue book opens at a leaf one has not seen yet: a clock that goes with water.
	"c14_book": {"area": "gears", "state": {"gate": 1, "giant": 0, "tower": 0}, "hero": Vector3(-5.2, 0.0, -2.9), "hero_turn": 1.3, "doel": Vector3(-1.45, 0.0, -2.9), "doel_turn": -1.0,
		"view": [Vector3(-3.0, 3.2, 3.6), Vector3(-3.4, 1.7, -3.4), 46.0],
		"props": {"table": ["low_table", Vector3(-3.3, 0.0, -2.3), 1.75], "book": ["town_open_book", Vector3(-3.3, 0.98, -2.4), 0.9, 0.0]},
		"beats": [
			{"doel": "c14_plan", "t": 3.6, "glide": 2.0, "view": [Vector3(-3.0, 2.8, 2.4), Vector3(-3.5, 2.0, -2.6), 46.0], "do": [["spark", Vector3(-3.3, 1.7, -2.2)], ["sound", "sparkle"]]},
			{"doel": "c14_who", "t": 4.4, "do": [["hero", "LookAround", 1.8]]},
			{"doel": "c14_water", "t": 4.4, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.14, end: over the canal something huge stands still, a wheel, an empty axle, a small red tram.
	"c14_wheel": {"area": "gears", "state": {"gate": 1, "shop": 1, "giant": 0, "tower": 0}, "hero": Vector3(-1.5, 0.0, -1.5), "hero_turn": -1.1, "doel": Vector3(-0.5, 0.0, -0.9), "doel_turn": PI,
		"view": [Vector3(-2.0, 2.9, 3.2), Vector3(-2.6, 1.7, -2.4), 46.0],
		"props": {"table": ["low_table", Vector3(-3.6, 0.0, -2.3), 1.75], "stand": ["gear_stand", Vector3(-3.6, 0.98, -2.3), 1.15], "top": ["gear_bowl", Vector3(-3.6, 2.61, -2.3), 1.15], "low": ["gear_bowl", Vector3(-3.6, 1.69, -2.3), 1.15], "water": ["gear_water", Vector3(-3.6, 1.60, -2.3), 1.05], "float": ["gear_float", Vector3(-3.6, 1.66, -2.3), 1.15, 0.0, "bob"], "hand": ["gear_hand_h", Vector3(-2.47, 2.13, -2.15), 0.48]},
		"beats": [
			{"doel": "c14_works", "t": 3.0, "do": [["spin", "hand", Vector3.FORWARD, 0.9], ["hero", "Clap", 1.8]]},
			{"doel": "c14_still", "t": 4.4, "glide": 3.0, "view": [Vector3(0.4, 4.4, 6.6), Vector3(12.0, 2.3, -3.0), 50.0], "do": [["face", 1.5, 0.6], ["fly", Vector3(3.6, 3.4, 0.4), 2.6]]},
			{"doel": "c14_go", "t": 3.4, "do": [["hero", "Celebrate", 1.4]]},
		]},
	# 3.15: by the tram. One wheel is missing.
	"c15_tram": {"area": "gears", "state": {"gate": 1, "giant": 0, "tower": 0}, "hero": Vector3(8.6, 0.0, 3.4), "hero_turn": 1.9, "doel": Vector3(9.6, 0.0, 4.4), "doel_turn": 1.8,
		"view": [Vector3(6.6, 5.0, 12.6), Vector3(12.8, 1.6, -0.6), 48.0],
		"beats": [
			{"doel": "c15_why", "t": 3.6, "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c15_gone", "t": 3.8, "glide": 2.2, "view": [Vector3(12.6, 3.9, 5.0), Vector3(15.6, 3.0, -4.2), 44.0], "do": [["fly", Vector3(15.6, 3.4, -1.8), 1.8]]},
		]},
	# 3.15, end: before the clock tower. Its hands do not move.
	"c15_tower": {"area": "gears", "state": {"gate": 1, "giant": 1, "tower": 0}, "hero": Vector3(8.6, 0.0, -3.6), "hero_turn": 2.8, "doel": Vector3(7.5, 0.0, -3.9), "doel_turn": 2.2,
		"view": [Vector3(5.4, 3.2, 3.4), Vector3(10.0, 3.2, -9.0), 48.0],
		"beats": [
			{"doel": "c15_there", "t": 3.0, "do": [["hero", "Celebrate", 1.6]]},
			{"doel": "c15_still", "t": 4.0, "glide": 2.4, "view": [Vector3(7.0, 5.0, 0.6), Vector3(11.4, 8.6, -10.4), 46.0], "do": [["fly", Vector3(10.6, 5.6, -6.0), 2.2]]},
		]},
	# 3.16: inside the tower.
	"c16_hall": {"area": "clock", "state": {"still": 1}, "hero": Vector3(-2.7, 0.0, 1.9), "hero_turn": 2.4, "doel": Vector3(-1.6, 0.0, 2.3), "doel_turn": 2.6,
		"view": [Vector3(-1.0, 3.6, 9.6), Vector3(0.0, 3.6, -2.0), 50.0],
		"beats": [
			{"doel": "c16_big", "t": 3.4, "glide": 2.8, "view": [Vector3(0.4, 3.4, 8.2), Vector3(0.2, 4.2, -3.0), 50.0], "do": [["hero", "LookAround", 2.4]]},
			{"doel": "c16_how", "t": 3.6, "glide": 1.8, "view": [Vector3(-0.6, 3.4, 7.0), Vector3(0.0, 1.9, 0.0), 46.0], "do": [["fly", Vector3(0.0, 2.6, 1.6), 1.6]]},
		]},
	# 3.16: the lever, and the whole town goes again.
	"c16_goes": {"area": "clock", "state": {"still": 1}, "hero": Vector3(3.0, 0.0, 2.6), "hero_turn": 3.6, "doel": Vector3(-3.0, 0.0, 2.6), "doel_turn": 2.6,
		"view": [Vector3(0.0, 3.6, 8.6), Vector3(0.2, 3.5, -2.4), 50.0], "then": "c16_town",
		"crank": {"line": "c16_lever", "turns": 6, "act": ["works", 0.0, 0.5]},
		"beats": [
			{"t": 3.4, "glide": 2.4, "view": [Vector3(-1.4, 4.2, 6.4), Vector3(0.0, 4.6, -4.0), 48.0], "do": [["works", 1.0, 2.0], ["sound", "impact"], ["hero", "Celebrate", 1.8]]},
		]},
	"c16_town": {"area": "gears", "state": {"gate": 1, "giant": 1, "tower": 0, "dusk": 1}, "hero": Vector3(9.4, 1.2, -8.2), "hero_turn": 0.2, "doel": Vector3(10.8, 1.2, -7.8), "doel_turn": 0.2,
		"view": [Vector3(9.0, 6.4, -1.0), Vector3(11.4, 8.8, -10.2), 46.0],
		"beats": [
			{"doel": "c16_runs", "t": 3.8, "glide": 3.2, "view": [Vector3(8.4, 7.4, 1.4), Vector3(11.4, 8.4, -10.2), 48.0], "do": [["town", 1.4, 1.6], ["sound", "sparkle"]]},
			{"t": 3.4, "glide": 2.4, "view": [Vector3(5.4, 3.4, 8.6), Vector3(8.6, 1.4, -1.0), 46.0], "do": [["town", 3.0, 1.6], ["sound", "open"]]},
			{"t": 3.2, "glide": 2.4, "view": [Vector3(8.0, 6.8, 13.4), Vector3(12.4, 1.8, -2.0), 46.0], "do": [["town", 4.0, 0.8]]},
			{"doel": "c16_all", "t": 5.0, "glide": 4.0, "view": [Vector3(0.6, 14.4, 25.6), Vector3(0.8, 3.0, -2.6), 46.0], "do": [["town", 5.0, 1.0], ["sound", "coin"]]},
		]},
	# 3.16, the last look: over the evening sea there lies another island.
	"c16_sea": {"area": "clock", "state": {"dusk": 1}, "hero": Vector3(39.6, 0.0, 0.0), "hero_turn": PI, "doel": Vector3(38.4, 0.0, 0.4), "doel_turn": PI,
		"view": [Vector3(39.6, 2.9, 5.4), Vector3(38.6, 1.4, -4.0), 46.0],
		"beats": [
			{"t": 2.4, "glide": 3.0, "view": [Vector3(39.2, 3.0, 3.6), Vector3(26.0, -2.0, -60.0), 42.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c16_next", "t": 4.0},
		]},
	# 3.17: over the sea in the old rowing boat; behind lies the town of machines, ahead everything flies in the wind.
	"c17_sea": {"area": "sails", "state": {"dial": 0, "toy": 0, "tight": 0, "mill": 0, "arrive": 1}, "hero": Vector3(-25.2, -0.24, 19.6), "hero_turn": 2.0, "doel": Vector3(-23.6, 0.30, 18.8), "doel_turn": 2.0,
		"view": [Vector3(-24.0, 3.4, 27.6), Vector3(-19.0, 1.6, 8.0), 46.0],
		"props": {"boat": ["town_rowboat", Vector3(-25.0, -0.42, 19.4), 1.0, 0.52]},
		"beats": [
			{"t": 0.3, "do": [["board", "boat", ["hero", "bird"]]]},
			{"doel": "c17_wind", "t": 4.4, "glide": 4.4, "view": [Vector3(-10.4, 3.8, 19.4), Vector3(-10.4, 1.8, 5.0), 48.0], "do": [["breeze", Vector3(-9.0, 3.6, 6.0), 0.5], ["move", "boat", Vector3(-9.9, -0.42, 11.6), 5.0]]},
			{"doel": "c17_fly", "t": 3.8, "glide": 2.0, "view": [Vector3(-11.4, 3.2, 14.6), Vector3(-9.6, 2.4, 4.8), 46.0], "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.17, end: the ribbons lead to a house full of cloth.
	"c17_shop": {"area": "sails", "state": {"dial": 1, "toy": 0, "tight": 0, "mill": 0}, "hero": Vector3(-10.6, 0.0, 6.4), "hero_turn": 1.7, "doel": Vector3(-9.4, 0.0, 7.0), "doel_turn": 1.6,
		"view": [Vector3(-9.6, 3.4, 13.0), Vector3(-8.4, 1.6, 4.4), 46.0],
		"beats": [
			{"doel": "c17_cloth", "t": 3.6, "glide": 2.8, "view": [Vector3(-5.4, 3.4, 9.6), Vector3(-4.8, 1.8, -0.6), 46.0], "do": [["walk", Vector3(-7.2, 0.0, 4.6), 2.6], ["fly", Vector3(-5.8, 1.2, 4.4), 2.4]]},
			{"doel": "c17_see", "t": 3.4, "do": [["face", 2.6, 0.4], ["hero", "Celebrate", 1.4]]},
		]},
	# 3.18: on the bench there is a small boat with a mast and no sail.
	"c18_toy": {"area": "sails", "state": {"dial": 1, "toy": 0, "tight": 0, "mill": 0}, "hero": Vector3(-6.1, 0.25, -0.3), "hero_turn": 2.0, "doel": Vector3(-3.0, 0.25, -0.5), "doel_turn": -2.4,
		"view": [Vector3(-4.2, 3.2, 6.8), Vector3(-4.6, 1.7, -1.4), 46.0],
		"beats": [
			{"doel": "c18_none", "t": 3.6, "glide": 2.2, "view": [Vector3(-4.0, 2.8, 4.6), Vector3(-4.5, 1.85, -1.4), 44.0], "do": [["spark", Vector3(-4.7, 2.0, -1.0)], ["hero", "LookAround", 1.8]]},
			{"doel": "c18_make", "t": 3.4, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.18, end: the boat lies at the foot of the bridge, and that swings in the wind.
	"c18_bridge": {"area": "sails", "state": {"dial": 1, "toy": 1, "tight": 0, "mill": 0}, "hero": Vector3(1.0, 0.0, 3.4), "hero_turn": 2.6, "doel": Vector3(0.0, 0.0, 4.2), "doel_turn": 2.6,
		"view": [Vector3(3.4, 3.0, 10.4), Vector3(3.6, 1.4, -2.0), 46.0],
		"beats": [
			{"doel": "c18_look", "t": 3.6, "glide": 2.8, "view": [Vector3(5.2, 2.6, 4.4), Vector3(4.4, 2.0, -7.0), 48.0], "do": [["fly", Vector3(3.6, 1.6, -2.6), 2.6]]},
			{"doel": "c18_swing", "t": 3.6, "do": [["hero", "LookAround", 1.8]]},
		]},
	# 3.19: one's own boat again, and the slack bridge.
	"c19_boat": {"area": "sails", "state": {"dial": 1, "toy": 1, "tight": 0, "mill": 0}, "hero": Vector3(-3.0, 3.42, -8.2), "hero_turn": 1.5, "doel": Vector3(-0.5, 3.42, -4.9), "doel_turn": 1.4,
		"view": [Vector3(5.8, 2.2, 1.6), Vector3(3.9, 0.3, -4.6), 44.0],
		"beats": [
			{"doel": "c19_ours", "t": 3.6, "do": [["spark", Vector3(3.9, 0.8, -4.2)]]},
			{"doel": "c19_swings", "t": 4.0, "glide": 3.0, "view": [Vector3(-6.4, 6.6, -3.9), Vector3(2.0, 5.5, -8.8), 50.0], "do": [["hero", "LookAround", 2.0]]},
		]},
	# 3.19, end: at the mill; so much wind, and its arms are rolled up.
	"c19_mill": {"area": "sails", "state": {"dial": 1, "toy": 1, "tight": 1, "mill": 0}, "hero": Vector3(12.0, 3.42, -6.8), "hero_turn": 2.4, "doel": Vector3(13.2, 3.42, -6.2), "doel_turn": 2.8,
		"view": [Vector3(9.4, 5.6, 0.6), Vector3(14.0, 6.0, -9.0), 48.0],
		"beats": [
			{"doel": "c19_still", "t": 4.0, "glide": 2.4, "view": [Vector3(11.0, 6.0, 0.4), Vector3(14.8, 8.4, -9.4), 48.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c19_in", "t": 3.2, "glide": 1.8, "view": [Vector3(12.0, 5.4, -1.4), Vector3(14.8, 5.0, -9.4), 46.0], "do": [["walk", Vector3(14.6, 3.42, -6.8), 2.0]]},
		]},
	# 3.20: inside the mill; the small boat on the bench gives the idea.
	"c20_inside": {"area": "mill", "state": {"still": 1}, "hero": Vector3(1.4, 0.0, -0.9), "hero_turn": 1.8, "doel": Vector3(4.4, 0.0, -0.4), "doel_turn": -2.0,
		"view": [Vector3(-0.6, 3.2, 7.8), Vector3(0.6, 2.1, -1.6), 48.0],
		"beats": [
			{"doel": "c20_boat", "t": 3.6, "glide": 2.2, "view": [Vector3(1.6, 2.8, 5.2), Vector3(2.0, 1.75, -1.4), 44.0], "do": [["hero", "LookAround", 1.8]]},
			{"doel": "c20_went", "t": 3.6, "do": [["spark", Vector3(3.3, 1.7, -1.2)]]},
			{"doel": "c20_try", "t": 3.6, "glide": 1.8, "view": [Vector3(-0.6, 3.0, 6.8), Vector3(0.0, 2.0, -1.4), 46.0], "do": [["hero", "Celebrate", 1.4]]},
		]},
	"c20_turns": {"area": "mill", "state": {"still": 1}, "hero": Vector3(-2.4, 0.0, 1.8), "hero_turn": 2.6, "doel": Vector3(2.6, 0.0, 2.0), "doel_turn": -2.6,
		"view": [Vector3(0.0, 3.2, 7.6), Vector3(0.0, 2.5, -1.4), 48.0], "then": "c20_out",
		"crank": {"line": "c20_lever", "turns": 6, "act": ["pace", 0.0, 0.5]},
		"beats": [
			{"t": 3.0, "glide": 2.2, "view": [Vector3(-0.8, 3.2, 5.0), Vector3(-1.4, 3.6, -2.0), 48.0], "do": [["pace", 1.0, 2.0], ["sound", "impact"], ["hero", "Celebrate", 1.8]]},
		]},
	"c20_out": {"area": "sails", "state": {"dial": 1, "toy": 1, "tight": 1, "mill": 0, "arms": 4}, "hero": Vector3(12.6, 3.42, -5.8), "hero_turn": 2.6, "doel": Vector3(13.8, 3.42, -5.4), "doel_turn": 2.8,
		"view": [Vector3(14.2, 9.4, 1.2), Vector3(15.2, 10.6, -7.7), 46.0],
		"beats": [
			{"t": 2.4, "do": [["breeze", Vector3(14.6, 9.8, -5.6), 0.65], ["blow", 0.35, 1.6], ["sound", "impact"], ["spark", Vector3(15.2, 10.7, -7.0)]]},
			{"doel": "c20_design", "t": 4.2, "do": [["blow", 1.0, 2.6], ["sound", "open"], ["glow", Vector3(15.2, 10.7, -8.4), 9.0, "FFE9A0"]]},
			{"doel": "c20_goes", "t": 4.4, "glide": 3.0, "view": [Vector3(10.6, 6.0, 3.6), Vector3(14.8, 8.2, -8.6), 52.0], "do": [["blow", 2.4, 2.4], ["hero", "Celebrate", 2.0], ["bird", "HappyJump", 1.8], ["sound", "coin"], ["spark", Vector3(12.8, 9.4, -7.0)], ["spark", Vector3(17.6, 9.4, -7.0)], ["spark", Vector3(15.2, 13.2, -7.0)]]},
			{"t": 4.0, "glide": 4.0, "view": [Vector3(1.4, 15.0, 26.0), Vector3(1.8, 3.2, -3.0), 46.0], "do": [["breeze", Vector3(4.0, 8.0, 2.0), 0.6], ["sound", "sparkle"]]},
		]},
	# 3.20, the last look: evening over the sea, and somewhere a soft light.
	"c20_sea": {"area": "sails", "state": {"dial": 1, "toy": 1, "tight": 1, "mill": 1}, "mood": "evening", "hero": Vector3(18.6, 3.42, -6.0), "hero_turn": 1.9, "doel": Vector3(19.4, 3.42, -5.0), "doel_turn": 1.9,
		"props": {"isle": ["isle_misty", Vector3(78.0, -1.0, -44.0), 1.5, -0.8]},
		"view": [Vector3(14.4, 5.8, -0.6), Vector3(20.0, 4.4, -7.6), 46.0],
		"beats": [
			{"doel": "c20_far", "t": 4.4, "glide": 3.4, "view": [Vector3(15.4, 5.9, -1.6), Vector3(40.0, 3.6, -20.0), 42.0], "do": [["hero", "LookAround", 2.0], ["glow", Vector3(76.0, 7.0, -42.0), 9.0, "FFE9A0"]]},
			{"doel": "c20_next", "t": 3.2, "do": [["hero", "Celebrate", 1.4]]},
		]},
	# 3.21: at sunset over the lagoon; small lights come round the boat, and the great lantern in the tree is dark.
	"c21_come": {"area": "glow", "state": {"walk": 0, "lake": 0, "crystals": 0, "lantern": 0, "arrive": 1}, "hero": Vector3(-24.2, -0.24, 19.6), "hero_turn": 2.0, "doel": Vector3(-22.6, 0.30, 18.8), "doel_turn": 2.0,
		"view": [Vector3(-23.0, 3.4, 27.0), Vector3(-17.0, 1.8, 8.0), 46.0],
		"props": {"boat": ["town_rowboat", Vector3(-24.0, -0.42, 19.4), 1.0, 0.52]},
		"beats": [
			{"t": 0.3, "do": [["board", "boat", ["hero", "bird"]]]},
			{"doel": "c21_wow", "t": 4.4, "glide": 4.4, "view": [Vector3(-9.6, 3.8, 19.8), Vector3(-9.0, 1.9, 5.0), 48.0], "do": [["move", "boat", Vector3(-10.4, -0.42, 11.4), 5.0], ["pulse", [Vector3(-13.0, 1.4, 11.6), Vector3(-9.6, 2.0, 11.0), Vector3(-7.2, 1.2, 10.4), Vector3(-11.4, 2.4, 10.0)], 1.4, "FFE27A", 0.4], ["sound", "sparkle"]]},
			{"doel": "c21_dark", "t": 4.2, "glide": 2.8, "view": [Vector3(4.8, 6.6, 6.0), Vector3(10.0, 7.6, -8.4), 48.0]},
			{"doel": "c21_after", "t": 3.4, "glide": 2.4, "view": [Vector3(-10.4, 3.4, 16.4), Vector3(-9.0, 1.8, 5.0), 46.0], "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.21, end: the whole walk is alight; by the pavilion lies a small boat with flowers.
	"c21_boat": {"area": "glow", "state": {"walk": 1, "lake": 0, "crystals": 0, "lantern": 0}, "hero": Vector3(4.6, 0.43, 4.4), "hero_turn": 1.6, "doel": Vector3(3.6, 0.43, 5.4), "doel_turn": 1.6,
		"view": [Vector3(1.6, 4.4, 14.4), Vector3(2.4, 1.6, 3.4), 48.0],
		"beats": [
			{"doel": "c21_showed", "t": 4.0, "glide": 3.0, "view": [Vector3(3.6, 3.6, 12.4), Vector3(6.6, 1.8, 3.6), 46.0], "do": [["walk", Vector3(6.4, 0.43, 3.4), 2.2], ["fly", Vector3(7.4, 1.4, 4.6), 2.2]]},
			{"doel": "c21_row", "t": 4.0, "glide": 2.4, "view": [Vector3(2.2, 3.0, 5.2), Vector3(7.6, 0.4, 0.4), 46.0], "do": [["face", 3.0, 0.4], ["spark", Vector3(7.4, 0.5, 0.8)]]},
		]},
	# 3.22: into the boat; everywhere water lilies.
	"c22_lily": {"area": "glow", "state": {"walk": 1, "lake": 0, "crystals": 0, "lantern": 0}, "hero": Vector3(4.4, 0.43, 4.0), "hero_turn": 3.5, "doel": Vector3(3.0, 0.43, 4.2), "doel_turn": 3.2,
		"view": [Vector3(-1.4, 3.0, 7.4), Vector3(4.2, 1.2, 2.0), 48.0],
		"beats": [
			{"doel": "c22_pretty", "t": 3.6, "glide": 3.0, "view": [Vector3(0.4, 3.6, 9.8), Vector3(2.4, 1.3, 0.0), 48.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c22_go", "t": 3.4, "do": [["hero", "Celebrate", 1.4], ["sound", "sparkle"]]},
		]},
	# 3.22, end: at the landing of the cave; the mirror throws a little light.
	"c22_cave": {"area": "glow", "state": {"walk": 1, "lake": 1, "crystals": 0, "lantern": 0, "hour": 0.6}, "hero": Vector3(-6.6, 0.30, -2.4), "hero_turn": 2.8, "doel": Vector3(-5.2, 0.30, -2.0), "doel_turn": 3.0,
		"view": [Vector3(-3.4, 3.6, 5.4), Vector3(-5.6, 1.8, -4.6), 48.0],
		"beats": [
			{"doel": "c22_blue", "t": 3.6, "glide": 2.6, "view": [Vector3(-4.6, 2.9, 2.8), Vector3(-5.6, 1.9, -6.0), 48.0], "do": [["glow", Vector3(-5.5, 1.3, -6.4), 5.0, "58C8FF"], ["hero", "LookAround", 1.8]]},
			{"doel": "c22_mirror", "t": 3.6, "glide": 2.0, "view": [Vector3(-4.0, 2.3, 1.4), Vector3(-3.2, 1.4, -3.4), 44.0], "do": [["walk", Vector3(-4.2, 0.30, -2.6), 1.6], ["glow", Vector3(-2.6, 1.4, -2.9), 1.8, "FFF1B0"], ["spark", Vector3(-2.7, 1.6, -2.9)]]},
			{"doel": "c22_inside", "t": 3.4, "glide": 1.8, "view": [Vector3(-4.8, 2.8, 3.0), Vector3(-5.5, 1.9, -6.0), 46.0], "do": [["face", 3.4, 0.4]]},
		]},
	# 3.23: the mirror before the cave: turn it, and the light goes elsewhere.
	"c23_mirror": {"area": "glow", "state": {"walk": 1, "lake": 1, "crystals": 0, "lantern": 0}, "hero": Vector3(-4.4, 0.30, -2.7), "hero_turn": 1.7, "doel": Vector3(-5.6, 0.30, -2.0), "doel_turn": 1.6,
		"view": [Vector3(-3.8, 2.7, 3.6), Vector3(-3.6, 2.0, -3.6), 48.0],
		"beats": [
			{"doel": "c23_turn", "t": 3.6, "do": [["hero", "LookAround", 1.8], ["glow", Vector3(-2.6, 1.4, -2.9), 1.8, "FFF1B0"]], "touch": Vector3(-2.7, 1.4, -3.2)},
			{"doel": "c23_went", "t": 3.8, "glide": 1.8, "view": [Vector3(-3.6, 2.9, 3.4), Vector3(-5.2, 1.8, -5.6), 48.0], "do": [["glow", Vector3(-5.7, 1.2, -7.6), 3.4, "9BE8FF"], ["spark", Vector3(-5.7, 1.6, -7.0)], ["sound", "sparkle"], ["face", 2.7, 0.5]]},
		]},
	# 3.23, end: out between the roots, and before one stands the giant tree with its stair.
	"c23_tree": {"area": "glow", "state": {"walk": 1, "lake": 1, "crystals": 1, "lantern": 0}, "hero": Vector3(3.4, 0.10, -4.8), "hero_turn": 1.6, "doel": Vector3(2.4, 0.10, -4.0), "doel_turn": 1.6,
		"view": [Vector3(1.6, 2.6, 2.2), Vector3(6.4, 2.8, -7.4), 48.0],
		"beats": [
			{"doel": "c23_big", "t": 4.0, "glide": 3.4, "view": [Vector3(2.4, 4.4, 3.6), Vector3(9.4, 7.4, -9.0), 52.0], "do": [["walk", Vector3(6.4, 0.25, -5.0), 2.6]]},
			{"doel": "c23_up", "t": 3.4, "do": [["pulse", [Vector3(8.2, 3.6, -6.4), Vector3(6.8, 5.0, -9.4), Vector3(9.4, 6.4, -12.4), Vector3(12.8, 7.2, -8.6)], 1.4, "FFC65A", 0.35]]},
		]},
	# 3.24: up the stair round the giant tree; below lie the lagoon, the lit walk, the pavilion, the cave.
	"c24_climb": {"area": "glow", "state": {"walk": 1, "lake": 1, "crystals": 1, "lantern": 0}, "hero": Vector3(6.75, 5.2, -9.9), "hero_turn": 0.4, "doel": Vector3(6.2, 7.0, -7.6), "doel_turn": 0.6, "then": "c24_room",
		"props": {"ship": ["glow_boat", Vector3(-40.0, -0.62, 27.0), 1.0, 0.42]},
		"folk": [["visitor_man", Vector3(-41.0, -0.10, 27.4), "stay", {"face": 30, "size": 1.42, "clips": ["look", "look", "idle"]}, true]],
		"view": [Vector3(1.2, 6.4, 0.6), Vector3(8.6, 6.4, -9.0), 48.0],
		"beats": [
			{"t": 2.6, "do": [["board", "ship", ["visitor_man"]], ["walk", Vector3(7.6, 7.1, -7.2), 2.5], ["fly", Vector3(8.6, 9.0, -5.6), 2.4]]},
			{"doel": "c24_down", "t": 4.6, "glide": 3.2, "view": [Vector3(11.6, 12.6, -8.6), Vector3(-1.0, 0.0, 3.0), 50.0], "do": [["sound", "sparkle"]]},
			{"doel": "c24_who", "t": 3.6, "glide": 2.2, "view": [Vector3(-33.6, 2.7, 32.0), Vector3(-40.0, 1.5, 27.0), 42.0], "do": [["person", "visitor_man", "look"], ["turn", "ship", 0.05, 3.0]]},
			{"who": "যাত্রী", "says": "c24_lost", "t": 3.8, "do": [["turn", "ship", 0.70, 3.4], ["person", "visitor_man", "look"]]},
		]},
	# 3.24: up in the round room stands the great lantern.
	"c24_room": {"area": "lantern", "state": {"dark": 1}, "hero": Vector3(-2.8, 0.0, 2.4), "hero_turn": 2.5, "doel": Vector3(-1.4, 0.0, 3.0), "doel_turn": 2.8,
		"view": [Vector3(0.0, 3.6, 8.8), Vector3(0.0, 2.4, -2.0), 50.0],
		"beats": [
			{"doel": "c24_this", "t": 3.6, "glide": 2.6, "view": [Vector3(0.6, 2.9, 4.8), Vector3(0.0, 2.1, -2.0), 46.0], "do": [["walk", Vector3(-1.6, 0.0, 0.2), 2.0]]},
			{"doel": "c24_again", "t": 3.4, "do": [["hero", "Celebrate", 1.5]]},
		]},
	# 3.24: the last golden handle; the crystal, the lantern, the whole lagoon, and a boat that finds its way.
	"c24_light": {"area": "lantern", "state": {"dark": 1}, "hero": Vector3(-2.6, 0.0, 0.6), "hero_turn": 2.6, "doel": Vector3(2.6, 0.0, 0.9), "doel_turn": -2.6,
		"view": [Vector3(0.0, 3.1, 6.4), Vector3(0.0, 2.6, -2.0), 48.0], "then": "c24_lagoon",
		"crank": {"line": "c24_lever", "turns": 6, "act": ["shine", 0.0, 0.5]},
		"beats": [
			{"t": 3.0, "glide": 2.2, "view": [Vector3(0.0, 2.8, 4.6), Vector3(0.0, 2.4, -2.0), 46.0], "do": [["shine", 1.0, 1.8], ["sound", "open"], ["spark", Vector3(0.0, 3.0, -1.6)], ["hero", "Celebrate", 1.8]]},
		]},
	"c24_lagoon": {"area": "glow", "state": {"walk": 0, "lake": 1, "crystals": 1, "lantern": 0, "hour": 1.0}, "hero": Vector3(8.4, 7.84, -6.4), "hero_turn": 0.2, "doel": Vector3(11.8, 7.84, -6.2), "doel_turn": -0.2,
		"props": {"ship": ["glow_boat", Vector3(-46.0, -0.62, 30.0), 1.0, 0.42]},
		"folk": [["visitor_man", Vector3(-47.0, -0.10, 30.4), "stay", {"face": 30, "size": 1.42, "clips": ["wave", "idle"]}, true]],
		"view": [Vector3(9.6, 9.6, 1.4), Vector3(10.0, 8.6, -9.0), 46.0],
		"beats": [
			{"t": 0.3, "do": [["board", "ship", ["visitor_man"]]]},
			{"doel": "c24_lit", "t": 4.2, "do": [["great", 1.0, 2.4], ["sound", "sparkle"], ["hero", "Celebrate", 1.8]]},
			{"t": 4.6, "glide": 4.2, "view": [Vector3(0.6, 14.4, 25.0), Vector3(1.2, 3.4, -3.0), 48.0], "do": [["lamps", 0.4], ["sound", "open"], ["move", "ship", Vector3(-30.0, -0.62, 21.0), 4.4]]},
			{"t": 4.4, "glide": 3.2, "view": [Vector3(-7.6, 3.6, 18.6), Vector3(-19.0, 1.6, 13.0), 48.0], "do": [["move", "ship", Vector3(-17.4, -0.62, 12.4), 4.4]]},
			{"who": "যাত্রী", "says": "c24_found", "t": 4.4, "glide": 1.6, "view": [Vector3(-11.4, 2.9, 17.0), Vector3(-17.4, 1.5, 12.2), 44.0], "do": [["person", "visitor_man", "wave"]]},
			{"doel": "c24_yours", "t": 4.8, "glide": 3.8, "view": [Vector3(0.0, 13.4, 26.0), Vector3(-0.4, 3.0, -2.0), 48.0], "do": [["sound", "coin"]]},
			{"t": 2.4},
		]},
	# 3.24, the last look: another shape over the sea, high up in the clouds.
	"c24_far": {"area": "glow", "state": {"walk": 1, "lake": 1, "crystals": 1, "lantern": 1}, "hero": Vector3(13.1, 7.84, -7.6), "hero_turn": 1.9, "doel": Vector3(13.4, 7.84, -8.8), "doel_turn": 1.9,
		"props": {"isle": ["isle_misty", Vector3(92.0, 4.0, -40.0), 1.7, -0.8]},
		"view": [Vector3(8.6, 10.4, -0.6), Vector3(12.6, 8.6, -8.0), 46.0],
		"beats": [
			{"doel": "c24_there", "t": 4.4, "glide": 3.2, "view": [Vector3(10.6, 9.9, -3.4), Vector3(40.0, 8.0, -19.0), 44.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c24_high", "t": 3.4, "do": [["hero", "Celebrate", 1.4]]},
		]},
	# 3.25: at sunrise under the mountain; in the blue book there is a compass, and the way up lies in the mist.
	"c25_come": {"area": "cloud", "state": {"path": 0, "lift": 0, "car": 0, "compass": 0, "arrive": 1}, "hero": Vector3(-25.2, -0.24, 20.6), "hero_turn": 2.0, "doel": Vector3(-23.6, 0.30, 19.8), "doel_turn": 2.0,
		"view": [Vector3(-25.0, 3.6, 29.0), Vector3(-15.0, 5.0, 4.0), 48.0],
		"props": {"boat": ["town_rowboat", Vector3(-25.0, -0.42, 20.4), 1.0, 0.52], "open": ["town_open_book", Vector3(-12.6, 0.33, 9.2), 0.62, 0.3, "hidden"]},
		"beats": [
			{"t": 0.3, "do": [["board", "boat", ["hero", "bird"]]]},
			{"t": 4.6, "glide": 4.4, "view": [Vector3(-9.6, 4.6, 19.4), Vector3(-6.0, 4.6, 0.0), 50.0], "do": [["move", "boat", Vector3(-10.2, -0.42, 11.4), 4.8]]},
			{"doel": "c25_compass", "t": 3.8, "glide": 2.0, "view": [Vector3(-10.0, 3.2, 14.8), Vector3(-11.6, 1.0, 9.0), 42.0], "do": [["grow", "open", 0.7], ["glow", Vector3(-12.6, 1.2, 9.4), 3.0, "8FD8FF"], ["sound", "open"], ["picture", "isle_rose", Vector2(1130, 420), 300, 3.0]]},
			{"doel": "c25_up", "t": 3.8, "glide": 3.0, "view": [Vector3(4.0, 6.0, 12.0), Vector3(13.6, 14.6, -12.0), 48.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c25_hidden", "t": 3.8, "glide": 2.6, "view": [Vector3(-9.6, 3.8, 15.2), Vector3(-2.0, 2.6, 1.0), 48.0]},
		]},
	# 3.25, end: the last mist goes: a water wheel, a crane, a lift.
	"c25_wheel": {"area": "cloud", "state": {"path": 0, "lift": 0, "car": 0, "compass": 0}, "hero": Vector3(0.4, 0.0, 3.6), "hero_turn": 1.8, "doel": Vector3(1.8, 0.0, 4.2), "doel_turn": 1.8,
		"view": [Vector3(1.0, 3.6, 13.4), Vector3(4.0, 2.8, 0.0), 48.0],
		"beats": [
			{"t": 2.6, "do": [["mist", 0.0, 2.6], ["sound", "sparkle"]]},
			{"doel": "c25_look", "t": 3.6, "glide": 2.6, "view": [Vector3(4.4, 3.8, 12.0), Vector3(6.0, 3.2, -1.0), 48.0], "do": [["walk", Vector3(2.4, 0.0, 3.2), 2.0]]},
			{"doel": "c25_before", "t": 3.8, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.26: the lift, the wheel, and no water.
	"c26_lift": {"area": "cloud", "state": {"path": 1, "lift": 0, "car": 0, "compass": 0}, "hero": Vector3(1.4, 0.0, 3.4), "hero_turn": 2.8, "doel": Vector3(3.0, 0.0, 3.8), "doel_turn": 2.8,
		"view": [Vector3(3.0, 3.4, 11.6), Vector3(2.2, 4.4, -1.6), 50.0],
		"beats": [
			{"doel": "c26_up", "t": 3.6, "glide": 2.6, "view": [Vector3(3.4, 4.0, 11.4), Vector3(1.4, 6.4, -1.8), 50.0], "do": [["hero", "LookAround", 2.0]]},
			{"doel": "c26_still", "t": 3.8, "glide": 2.2, "view": [Vector3(5.0, 3.8, 11.4), Vector3(7.6, 3.0, -0.8), 46.0], "do": [["face", 2.0, 0.4]]},
		]},
	# 3.26, end: at the station over the clouds hangs a red car.
	"c26_car": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 0, "compass": 0, "hour": 0.7}, "hero": Vector3(0.8, 8.0, -3.0), "hero_turn": -1.7, "doel": Vector3(-0.4, 8.0, -2.8), "doel_turn": -1.6,
		"view": [Vector3(-4.6, 11.0, 5.0), Vector3(-1.0, 9.9, -5.4), 50.0],
		"beats": [
			{"doel": "c26_hangs", "t": 4.0, "glide": 2.8, "view": [Vector3(-4.8, 10.8, 2.8), Vector3(-0.8, 10.0, -7.0), 50.0], "do": [["walk", Vector3(-1.8, 8.0, -3.4), 2.0]]},
			{"doel": "c26_over", "t": 3.8, "glide": 2.6, "view": [Vector3(-6.6, 11.6, 1.6), Vector3(4.2, 12.2, -9.6), 50.0], "do": [["face", 2.0, 0.5]]},
		]},
	# 3.27: the car waits; its star is in pieces.
	"c27_station": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 0, "compass": 0, "hour": 0.7}, "hero": Vector3(-1.6, 8.0, -2.8), "hero_turn": 2.8, "doel": Vector3(-4.4, 8.0, -2.6), "doel_turn": 2.8,
		"view": [Vector3(-1.4, 11.0, 3.4), Vector3(-0.6, 10.2, -6.4), 50.0],
		"beats": [
			{"doel": "c27_takes", "t": 3.6, "do": [["hero", "Celebrate", 1.6]]},
			{"doel": "c27_first", "t": 3.6, "glide": 2.2, "view": [Vector3(-3.4, 10.6, 2.6), Vector3(-3.2, 9.5, -3.6), 46.0], "do": [["walk", Vector3(-2.4, 8.0, -2.7), 1.2], ["spark", Vector3(-3.2, 9.4, -3.0)]]},
		]},
	# 3.27, end: on the summit.
	"c27_top": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 0, "compass": 0, "hour": 1.0, "ride": 0.55}, "hero": Vector3(11.6, 12.6, -9.6), "hero_turn": 1.9, "doel": Vector3(12.6, 12.7, -8.6), "doel_turn": 2.2,
		"view": [Vector3(4.6, 16.0, 1.0), Vector3(11.4, 14.8, -11.0), 50.0],
		"beats": [
			{"t": 3.2, "do": [["ride", 1.0, 3.0]]},
			{"doel": "c27_there", "t": 3.6, "glide": 2.4, "view": [Vector3(11.6, 15.8, -3.4), Vector3(14.6, 15.2, -13.6), 50.0], "do": [["walk", Vector3(14.0, 13.0, -9.2), 2.2], ["fly", Vector3(15.6, 13.3, -9.0), 2.0], ["sound", "coin"]]},
			{"doel": "c27_near", "t": 3.2, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.28: the page of the blue book and the great compass are the same.
	"c28_book": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 1, "compass": 0, "hour": 1.0}, "hero": Vector3(14.0, 13.3, -9.9), "hero_turn": 3.83, "doel": Vector3(15.3, 13.3, -10.2), "doel_turn": 3.6,
		"view": [Vector3(14.4, 16.0, -5.6), Vector3(14.2, 15.2, -13.6), 48.0],
		"props": {"open": ["town_open_book", Vector3(12.6, 14.36, -11.6), 0.40, 0.5]},
		"beats": [
			{"doel": "c28_same", "t": 3.8, "glide": 2.2, "view": [Vector3(15.7, 16.1, -4.4), Vector3(14.0, 15.1, -12.0), 44.0], "do": [["spark", Vector3(12.6, 14.8, -11.4)], ["sound", "sparkle"], ["picture", "isle_rose", Vector2(330, 330), 260, 3.0]]},
			{"doel": "c28_shows", "t": 4.0, "glide": 2.2, "view": [Vector3(16.0, 16.1, -4.9), Vector3(14.8, 15.6, -14.2), 46.0], "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.28: the compass awakes; the needle comes to rest, the mark for the eighth island lights up.
	"c28_wakes": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 1, "compass": 0, "hour": 1.0, "rings": 1}, "hero": Vector3(13.3, 13.3, -12.7), "hero_turn": 2.3, "doel": Vector3(17.2, 13.3, -13.6), "doel_turn": -2.4,
		"view": [Vector3(15.0, 15.8, -9.7), Vector3(15.0, 15.3, -14.2), 60.0],
		"crank": {"line": "c28_lever", "turns": 6, "act": ["wake", 0.0, 0.6]},
		"beats": [
			{"t": 3.4, "glide": 2.2, "view": [Vector3(14.8, 15.9, -9.7), Vector3(14.8, 15.4, -14.2), 60.0], "do": [["wake", 1.0, 2.6], ["sound", "sparkle"]]},
			{"doel": "c28_mark", "t": 4.2, "do": [["mark"], ["sound", "impact"], ["spark", Vector3(16.6, 16.4, -13.6)], ["hero", "Celebrate", 1.8]]},
		]},
	# 3.28, the last look: the clouds part, and there it lies.
	"c28_eighth": {"area": "cloud", "state": {"path": 1, "lift": 1, "car": 1, "compass": 1, "hour": 0.35}, "hero": Vector3(18.4, 13.3, -11.0), "hero_turn": 1.7, "doel": Vector3(18.9, 13.3, -9.8), "doel_turn": 1.7,
		"props": {"isle": ["isle_farshore", Vector3(104.0, -1.0, -34.0), 1.6, -1.2], "open": ["town_open_book", Vector3(17.6, 13.3, -9.8), 0.5, 1.4], "one": ["cloud_spire", Vector3(98.0, -2.0, -44.0), 1.4, 0.4], "two": ["cloud_spire", Vector3(112.0, -2.0, -24.0), 1.1, 2.0]},
		"view": [Vector3(14.6, 16.0, -6.0), Vector3(18.6, 14.6, -11.0), 48.0],
		"beats": [
			{"doel": "c28_far", "t": 4.0, "do": [["hero", "LookAround", 1.8]]},
			{"doel": "c28_last", "t": 4.4, "glide": 3.4, "view": [Vector3(14.4, 15.9, -8.4), Vector3(40.0, 13.2, -14.0), 44.0], "do": [["glow", Vector3(100.0, 8.0, -34.0), 22.0, "FFE9A0"], ["sound", "sparkle"]]},
			{"doel": "c28_there", "t": 4.0, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.29: over the evening sea to the last island; in its middle lies a book as large as a house.
	"c29_come": {"area": "invent", "hide": ["town_rowboat"], "state": {"memories": [], "memories_all": 0, "key": 0, "steps": 0, "alive": 0}, "hero": Vector3(-8.2, -0.24, 34.6), "hero_turn": 2.6, "doel": Vector3(-6.6, 0.30, 33.8), "doel_turn": 2.6,
		"view": [Vector3(-9.6, 4.6, 43.0), Vector3(-1.0, 3.0, 10.0), 48.0],
		"props": {"boat": ["town_rowboat", Vector3(-8.0, -0.55, 34.4), 1.0, -0.3]},
		"beats": [
			{"t": 0.3, "do": [["board", "boat", ["hero", "bird"]]]},
			{"t": 4.8, "glide": 4.6, "view": [Vector3(-1.6, 5.4, 28.4), Vector3(0.0, 2.6, 0.0), 48.0], "do": [["move", "boat", Vector3(-1.6, -0.55, 19.0), 5.0]]},
			{"t": 1.7, "glide": 1.7, "view": [Vector3(-0.4, 12.0, 18.6), Vector3(0.0, 2.2, -2.0), 48.0]},      # (over the gate and its flowers, not through them)
			{"doel": "c29_big", "t": 3.6, "glide": 1.7, "view": [Vector3(0.0, 8.8, 9.4), Vector3(0.0, 1.8, -4.0), 48.0]},
			{"t": 1.7, "glide": 1.7, "view": [Vector3(-2.4, 12.4, 17.6), Vector3(-5.4, 2.4, 6.0), 48.0]},
			{"doel": "c29_know", "t": 3.8, "glide": 1.9, "view": [Vector3(-4.8, 3.4, 21.4), Vector3(-7.6, 2.5, 11.4), 44.0], "do": [["spark", Vector3(-7.8, 3.0, 12.0)], ["sound", "sparkle"]]},
			{"doel": "c29_where", "t": 3.8, "do": [["hero", "Think", 2.4]]},
		]},
	# 3.29, end: all seven shine, and the workshop opens.
	"c29_door": {"area": "invent", "state": {"memories": [1, 2, 3, 4, 5, 6, 7], "memories_all": 0, "key": 0, "steps": 0, "alive": 0}, "hero": Vector3(-1.4, 0.0, 12.4), "hero_turn": 3.6, "doel": Vector3(0.4, 0.0, 12.8), "doel_turn": 3.4,
		"view": [Vector3(-3.4, 3.8, 20.8), Vector3(-5.6, 2.4, 11.0), 46.0],
		"beats": [
			{"doel": "c29_all", "t": 3.8, "do": [["hero", "Celebrate", 1.8], ["sound", "coin"]]},
			{"t": 1.7, "glide": 1.7, "view": [Vector3(-6.8, 12.8, 12.6), Vector3(-9.0, 2.2, 0.0), 48.0]},
			{"doel": "c29_open", "t": 4.4, "glide": 1.9, "view": [Vector3(-5.4, 4.0, 8.6), Vector3(-10.2, 2.4, -1.0), 48.0], "do": [["glow", Vector3(-10.3, 3.4, 0.0), 4.4, "FFC65A"], ["glow", Vector3(-11.2, 2.8, 1.6), 3.0, "FFC65A"], ["sound", "open"]]},
		]},
	# 3.30: in the workshop: seven parts, one empty place, and a drawing of a key.
	"c30_shop": {"area": "invent", "state": {"memories_all": 1, "key": 0, "steps": 0, "alive": 0}, "hero": Vector3(-11.8, 0.0, 1.5), "hero_turn": 2.7, "doel": Vector3(-8.3, 0.0, 0.3), "doel_turn": 3.8,
		"view": [Vector3(-6.0, 3.2, 7.4), Vector3(-10.0, 2.0, -1.0), 46.0],
		"props": {"box": ["isle_toolbox", Vector3(-10.9, 1.05, -0.9), 0.62, 0.55], "open": ["town_open_book", Vector3(-10.0, 1.05, -1.4), 0.36, 0.55]},
		"beats": [
			{"t": 3.4, "do": [["parts", 3.4], ["sound", "open"]]},
			{"doel": "c30_seven", "t": 3.8, "glide": 2.4, "view": [Vector3(-7.4, 3.0, 5.8), Vector3(-10.2, 1.7, -1.0), 44.0], "do": [["spark", Vector3(-10.9, 1.8, -0.7)], ["hero", "LookAround", 1.8]]},
			{"doel": "c30_self", "t": 4.2, "do": [["picture", "isle_key", Vector2(1180, 430), 320, 3.2], ["glow", Vector3(-10.0, 1.8, -1.1), 2.2, "8FD8FF"], ["sound", "sparkle"], ["hero", "Celebrate", 1.8]]},
		]},
	# 3.30, end: the key throws its light on the shut book; over there a library is lit.
	"c30_light": {"area": "invent", "state": {"memories_all": 1, "key": 0, "steps": 0, "alive": 0}, "hero": Vector3(-5.6, 0.0, 5.2), "hero_turn": 2.2, "doel": Vector3(-6.8, 0.0, 6.0), "doel_turn": 2.2,
		"view": [Vector3(-9.6, 3.4, 8.2), Vector3(-1.6, 1.8, 0.4), 48.0],
		"beats": [
			{"doel": "c30_done", "t": 4.0, "glide": 2.4, "view": [Vector3(-9.0, 3.8, 7.4), Vector3(0.0, 1.9, -2.0), 48.0], "do": [["key", Vector3(-4.7, 2.7, 4.6), 0.5], ["glow", Vector3(-4.7, 2.7, 4.7), 2.0, "FFF1B0"], ["glow", Vector3(0.0, 2.6, -1.6), 4.6, "FFE9A0"], ["sound", "sparkle"], ["hero", "Celebrate", 1.8]]},
			{"t": 1.4, "glide": 1.4, "view": [Vector3(-5.0, 6.6, 8.8), Vector3(4.6, 1.9, -2.0), 46.0]},
			{"doel": "c30_there", "t": 4.4, "glide": 1.8, "view": [Vector3(-0.6, 3.9, 6.2), Vector3(10.2, 2.4, -1.0), 42.0], "do": [["glow", Vector3(10.3, 3.4, 0.0), 4.4, "FFC65A"], ["glow", Vector3(9.0, 2.8, 1.4), 3.0, "FFC65A"], ["sound", "open"]]},
		]},
	# 3.31: into the last library.
	"c31_library": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 0, "alive": 0}, "hero": Vector3(4.6, 0.0, 4.8), "hero_turn": 2.0, "doel": Vector3(3.4, 0.0, 5.6), "doel_turn": 2.0,
		"view": [Vector3(1.6, 3.6, 7.4), Vector3(9.4, 2.0, -0.4), 48.0],
		"beats": [
			{"t": 2.6, "do": [["walk", Vector3(7.4, 0.0, 2.6), 2.4], ["fly", Vector3(9.0, 0.0, 3.2), 2.2]]},
			{"doel": "c31_alone", "t": 4.0, "glide": 2.0, "view": [Vector3(6.4, 3.2, 7.4), Vector3(9.8, 2.1, -0.8), 46.0], "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 3.31, end: the steps to the great book light up.
	"c31_steps": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 0, "alive": 0}, "hero": Vector3(5.4, 0.0, 5.0), "hero_turn": 4.0, "doel": Vector3(4.0, 0.0, 4.3), "doel_turn": 4.0,
		"view": [Vector3(9.4, 3.2, 8.2), Vector3(4.4, 1.8, 2.4), 46.0],
		"beats": [
			{"doel": "c31_once", "t": 4.2, "do": [["pulse", [Vector3(-7.4, 4.0, 11.8), Vector3(-8.4, 4.0, 11.6), Vector3(-6.9, 3.0, 12.0), Vector3(-7.9, 3.0, 11.8), Vector3(-9.0, 3.0, 11.5), Vector3(-7.4, 2.0, 11.8), Vector3(-8.4, 2.0, 11.6)], 1.2, "FFC65A", 0.2]]},
			{"t": 1.4, "glide": 1.4, "view": [Vector3(6.2, 6.4, 9.8), Vector3(1.8, 1.8, -0.6), 48.0]},
			{"doel": "c31_now", "t": 4.4, "glide": 1.8, "view": [Vector3(2.4, 4.0, 8.0), Vector3(0.0, 1.9, -2.4), 50.0], "do": [["steps"], ["sound", "open"], ["hero", "Celebrate", 1.8]]},
		]},
	# 3.32: before the great book, with everything that was won.
	"c32_all": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 1, "alive": 0, "parts": 0}, "hero": Vector3(-1.2, 0.0, 5.4), "hero_turn": 3.3, "doel": Vector3(0.6, 0.0, 5.8), "doel_turn": 3.2,
		"view": [Vector3(1.6, 3.7, 9.0), Vector3(-0.4, 1.9, 0.0), 54.0],
		"props": {"box": ["isle_toolbox", Vector3(-2.7, 0.0, 5.2), 0.9, 0.4]},
		"beats": [
			{"doel": "c32_have", "t": 4.0, "do": [["spark", Vector3(-2.7, 1.2, 5.2)], ["sound", "sparkle"], ["hero", "LookAround", 1.8]]},
			{"doel": "c32_finish", "t": 3.6, "glide": 2.6, "view": [Vector3(0.6, 4.6, 8.4), Vector3(0.0, 1.8, -3.0), 52.0], "do": [["walk", Vector3(-1.8, 1.21, 1.7), 2.4], ["fly", Vector3(1.8, 1.21, 1.6), 2.2]]},
		]},
	# 3.32: the parts begin to go, a golden light runs into the lock; the child turns the key it made, and the book opens.
	"c32_key": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 1, "alive": 0, "parts": 7}, "hero": Vector3(-2.9, 1.21, -0.5), "hero_turn": 2.3, "doel": Vector3(2.5, 1.21, 0.2), "doel_turn": -2.6,
		"view": [Vector3(0.0, 6.4, 9.6), Vector3(0.0, 1.8, -2.6), 50.0], "then": "",
		"first": [
			{"t": 3.4, "glide": 3.4, "view": [Vector3(0.0, 4.4, 6.0), Vector3(0.0, 1.9, -2.4), 50.0], "do": [["machine", 1.1, 2.0], ["chain", 3.0], ["hero", "LookAround", 2.0]]},
			{"doel": "c32_made_key", "t": 3.6, "glide": 2.0, "view": [Vector3(0.0, 3.3, 4.6), Vector3(0.0, 2.2, -2.0), 48.0], "do": [["key", Vector3(0.0, 3.1, 0.6), 0.62], ["spark", Vector3(0.0, 3.2, 0.8)], ["sound", "sparkle"]]},
			{"doel": "c32_opens_all", "t": 3.4, "do": [["keyto", Vector3(0.0, 1.95, -1.2), 1.5]]},
		],
		"crank": {"line": "c32_turn", "on": Vector3(0.0, 1.95, -1.2), "turns": 4, "act": ["turnkey", 0.0, 4.0], "each": [["sound", "clank"], ["spark", Vector3(0.0, 2.0, -1.0)]]},
		"beats": [
			{"t": 1.7, "do": [["glow", Vector3(0.0, 1.95, -1.3), 4.0, "FFE9A0"], ["sound", "impact"], ["machine", 4.0, 1.2], ["chain", 1.4]]},
			{"t": 1.0},
			{"doel": "c32_opens", "t": 5.0, "glide": 4.4, "view": [Vector3(0.0, 7.0, 7.4), Vector3(0.0, 2.0, -4.4), 48.0], "do": [["nokey"], ["machine", 0.6, 3.0], ["book", 1.0, 4.6], ["noise", "Gameplay/rpg_audio/cloth1", false], ["glow", Vector3(0.0, 2.2, -4.4), 9.0, "FFE2A0"], ["hero", "Celebrate", 2.0]]},
		]},
	# 3.32: back in the workshop: the engineer whose drawings one has learned from (he is only told about), and what the child has made itself.
	"c32_jazari": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 1, "alive": 1, "parts": 7}, "hero": Vector3(-11.6, 0.0, 0.5), "hero_turn": 2.2, "doel": Vector3(-8.2, 0.0, -0.5), "doel_turn": 3.8,
		"view": [Vector3(-8.5, 2.6, 3.0), Vector3(-10.0, 1.75, -1.2), 46.0],
		"props": {"open": ["town_open_book", Vector3(-10.25, 1.05, -1.25), 0.40, 0.55], "wheel": ["town_wheel", Vector3(-11.25, 1.72, -0.75), 0.17, 0.55, "hidden"], "clock": ["gear_tower", Vector3(-9.45, 1.05, -1.75), 0.11, 0.55, "hidden"], "cog": ["gear_big", Vector3(-8.72, 1.50, -2.05), 0.22, 0.55, "hidden"]},
		"beats": [
			{"doel": "c32_remember", "t": 3.2, "do": [["glow", Vector3(-10.1, 1.7, -0.9), 2.6, "8FD8FF"], ["hero", "LookAround", 1.6]]},
			{"doel": "c32_helped", "t": 4.4, "do": [["grow", "wheel", 0.8], ["spin", "wheel", Vector3.BACK, 1.1], ["grow", "clock", 0.9], ["grow", "cog", 1.0], ["spin", "cog", Vector3.BACK, -0.8], ["sound", "sparkle"]]},
			{"doel": "c32_you_too", "t": 4.4, "glide": 2.8, "view": [Vector3(-9.6, 4.2, 6.4), Vector3(-1.2, 2.0, -3.2), 48.0], "do": [["walk", Vector3(-6.6, 0.0, 2.8), 2.2], ["fly", Vector3(-7.6, 0.0, 1.4), 1.8]]},
			{"t": 1.2, "do": [["face", 2.2, 0.5], ["hero", "Celebrate", 1.8]]},
			{"t": 1.3, "glide": 1.3, "view": [Vector3(-4.8, 11.5, 13.0), Vector3(-0.4, 1.6, 6.4), 48.0]},      # (over the gate and its flowers, not through them)
			{"t": 2.4, "glide": 1.7, "view": [Vector3(-1.4, 2.9, 15.4), Vector3(0.2, 1.7, 7.4), 46.0], "do": [["folk", ["student_girl", Vector3(-0.8, 0.0, 12.0), "stay", {"face": 170, "size": 1.3, "clips": ["look", "wave"]}, true]], ["folk", ["student_boy", Vector3(0.8, 0.0, 12.6), "stay", {"face": 180, "size": 1.35, "clips": ["look", "wave"]}, true]], ["dash", "student_girl", Vector3(-0.6, 0.0, 7.6), 2.4, 3.0], ["dash", "student_boy", Vector3(1.4, 0.0, 7.8), 2.4, 3.2]]},
			{"who": "ছোট বন্ধু", "says": "c32_teach_too", "t": 3.6, "do": [["person", "student_girl", "talk"]]},
		]},
	# 3.32: what Book Uncle said on the quay at night (stage 2); then it grows dark, and the eight islands light up one after the other, with everybody looking on.
	"c32_friends": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 1, "alive": 1, "parts": 7}, "hero": Vector3(-1.7, 0.0, 5.2), "hero_turn": 1.2, "doel": Vector3(-3.0, 0.0, 5.8), "doel_turn": 1.0,
		"folk": [["student_girl", Vector3(0.3, 0.0, 5.2), "stay", {"face": -60, "size": 1.3, "clips": ["wave", "look"]}, true], ["student_boy", Vector3(1.8, 0.0, 4.9), "stay", {"face": -40, "size": 1.45, "clips": ["look", "wave"]}, true]],
		"view": [Vector3(0.6, 3.0, 9.1), Vector3(-0.5, 1.5, 3.0), 54.0],
		"beats": [
			{"doel": "c32_uncle", "t": 3.0, "do": [["hero", "Think", 2.4]]},
			{"t": 2.2, "do": [["noise", "ambience/night_water", true], ["memory", "res://assets/premium/ui/play/T_Memory_quay.webp", 3.2]]},
			{"who": "বই চাচা", "says": "fw_teach", "t": 4.2, "do": [["memory", "res://assets/premium/ui/play/T_Memory_uncle.webp", 7.4, "letter"]]},
			{"t": 2.6, "do": [["hush"]]},      # (his words stay in the air: only the water is heard)
			{"doel": "c32_kept", "t": 3.8, "do": [["hero", "Celebrate", 1.8], ["person", "student_girl", "wave"], ["person", "student_boy", "wave"]]},
			{"t": 1.8, "do": [["hush"]]},
			{"t": 4.2, "glide": 4.0, "view": [Vector3(0.0, 4.9, 7.6), Vector3(0.0, 2.0, -4.0), 50.0], "do": [["night", 5.0], ["walk", Vector3(-1.6, 1.21, 1.5), 2.6], ["fly", Vector3(-3.0, 1.21, 0.9), 2.6], ["dash", "student_girl", Vector3(1.0, 1.21, 1.6), 2.6, 3.2], ["dash", "student_boy", Vector3(2.4, 1.21, 1.2), 2.8, 3.3]]},
			{"t": 5.6, "do": [["face", 3.0, 0.5], ["alight", 0, 6, 0.6]]},
			{"doel": "c32_came", "t": 3.6},
			{"t": 1.8, "glide": 1.9, "view": [Vector3(0.0, 13.0, 13.5), Vector3(0.0, 2.6, -4.0), 48.0], "do": [["hush"], ["alight", 7, 7, 0.1]]},      # (up over the gate, then away from it)
			{"t": 4.4, "glide": 6.4, "view": [Vector3(0.0, 15.4, 33.0), Vector3(0.0, 4.6, -4.0), 48.0]},      # (all eight shine: nobody speaks)
			{"doel": "c32_learned_all", "t": 4.4},
			{"doel": "c32_inventor", "t": 4.6, "do": [["picture", "isle_inventor", Vector2(800, 520), 360, 3.4], ["sound", "coin"]]},
		]},
	# 3.32, the last of all: night in the library; a breeze turns a leaf of the blue book, and on the new page something shines that nobody knows yet.
	"c32_next": {"area": "invent", "state": {"memories_all": 1, "key": 1, "steps": 1, "alive": 1, "parts": 7, "night": 1}, "hero": Vector3(7.3, 0.0, 2.0), "hero_turn": 2.4, "doel": Vector3(12.3, 0.0, 1.9), "doel_turn": -2.4,
		"view": [Vector3(10.0, 3.1, 5.4), Vector3(10.0, 1.6, -1.0), 48.0],
		"beats": [
			{"t": 2.6, "do": [["noise", "ambience/night_water", true], ["walk", Vector3(8.7, 0.0, -0.2), 2.3], ["fly", Vector3(11.8, 1.0, -0.88), 2.2], ["leaf", 0.0, 0.16, 1.2]]},
			{"t": 1.4, "glide": 2.2, "view": [Vector3(10.3, 2.6, 0.55), Vector3(10.87, 1.74, -1.15), 44.0], "do": [["face", 2.3, 0.4], ["leaf", 0.16, 0.05, 0.9], ["noise", "Gameplay/rpg_audio/cloth3", false]]},
			{"t": 2.6, "do": [["leaf", 0.05, 1.0, 2.4], ["noise", "Gameplay/rpg_audio/cloth1", false]]},
			{"t": 2.6, "do": [["glow", Vector3(10.98, 1.62, -0.98), 1.1, "FFD75E"], ["signs", 5.6], ["sound", "sparkle"]]},
			{"doel": "c32_new_page", "t": 3.4, "glide": 0.01, "view": [Vector3(11.9, 2.35, -2.1), Vector3(9.35, 2.0, 0.4), 54.0], "do": [["hero", "LookAround", 1.8]]},
			{"doel": "c32_waits", "t": 3.6, "glide": 0.01, "view": [Vector3(10.3, 2.6, 0.55), Vector3(10.87, 1.74, -1.15), 44.0], "do": [["signs", 4.4]]},
			{"t": 1.8, "glide": 1.9, "view": [Vector3(10.62, 2.25, -0.10), Vector3(10.98, 1.62, -1.1), 36.0], "do": [["fade", "0B1230", 1.5]]},
		]},
}
