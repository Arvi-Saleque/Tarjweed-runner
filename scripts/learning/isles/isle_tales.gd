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
}
