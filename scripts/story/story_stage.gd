extends Control
## StoryStage - the pictures of the stories as living 3D places: the village's own houses, people and
## animals, the child's own hero as it is dressed now, and Doel. One table below says for every kind of
## page (the names StoryData and Festival use) which place it is, its light, who is there and how the
## camera moves. On Low a picture moves for some seconds and then stands still.
##
##   var stage := StoryStage.new(); stage.setup("paddy", 1)   (1: whose seven letters are seen)

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const FairStage = preload("res://scripts/learning/activities/fair_stage.gd")
const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")

## [eye, look, angle] at the start and the end of the camera's slow way.
## things: [set, model, place, size, turn]   folk: [kind, place, turn in degrees, clips, size]
## hero / doel: [place, turn, clip, size]   letters: "home" (in a row on the board), "wind", "rice", "boat", "sand"
const SCENES := {
	"village_calm": {"place": "field", "from": [Vector3(-2.6, 2.6, 8.4), Vector3(0.6, 1.9, -2.0), 44.0], "to": [Vector3(-1.2, 2.4, 6.6), Vector3(1.2, 1.8, -2.0), 42.0],
		"things": [["village", "maktab", Vector3(3.6, 0.0, -5.4), 1.05, -0.25], ["village", "great_bough", Vector3(-4.3, 2.35, 1.6), 0.34, PI], ["village", "letter_easel", Vector3(0.1, 0.0, -0.9), 1.25, 0.12]],
		"folk": [["imam", Vector3(1.75, 0.0, -1.3), -25.0, ["teach", "read"], 1.12], ["student_boy", Vector3(-0.35, 0.0, 0.9), 160.0, ["look", "idle"], 1.1], ["student_girl", Vector3(-1.35, 0.0, 0.5), 140.0, ["look", "walk_book"], 1.1]],
		"doel": [Vector3(-3.45, 2.27, 1.64), 0.9, "HeadTilt", 2.5], "letters": "home"},
	"storm": {"place": "field", "mood": "rain", "from": [Vector3(0.0, 2.2, 8.0), Vector3(0.6, 2.4, -3.0), 46.0], "to": [Vector3(0.6, 2.3, 7.2), Vector3(1.0, 2.6, -3.0), 46.0],
		"things": [["village", "maktab", Vector3(3.2, 0.0, -5.6), 1.05, -0.25], ["village", "letter_easel", Vector3(0.7, 0.0, -1.2), 1.15, 0.2]], "letters": "wind", "rain": true},
	"letters_gone": {"place": "field", "mood": "morning", "from": [Vector3(0.6, 2.1, 8.0), Vector3(0.3, 1.5, -1.0), 42.0], "to": [Vector3(0.3, 2.0, 6.8), Vector3(0.2, 1.5, -1.0), 41.0],
		"things": [["village", "maktab", Vector3(3.9, 0.0, -6.4), 1.05, -0.3], ["village", "letter_easel", Vector3(0.35, 0.0, -0.4), 1.25, 0.05]],
		"hero": [Vector3(-1.25, 0.0, 0.7), 0.75, "Think", 1.15], "doel": [Vector3(1.45, 0.02, 0.9), -0.7, "Think", 2.7]},
	"paddy": {"place": "field", "mood": "morning", "from": [Vector3(0.6, 2.0, 7.0), Vector3(0.0, 1.5, -3.0), 44.0], "to": [Vector3(0.2, 2.1, 5.8), Vector3(0.0, 1.5, -3.0), 44.0],
		"hero": [Vector3(-0.7, 0.0, 1.5), 0.55, "Point", 1.15], "doel": [Vector3(0.75, 1.15, 1.0), -0.5, "Hover", 2.6], "letters": "rice", "rice": true},
	"letters_home": {"place": "field", "from": [Vector3(0.8, 2.0, 7.0), Vector3(0.3, 1.5, -1.0), 42.0], "to": [Vector3(0.4, 1.9, 5.6), Vector3(0.2, 1.45, -1.0), 40.0],
		"things": [["village", "maktab", Vector3(4.0, 0.0, -6.2), 1.05, -0.3], ["village", "letter_easel", Vector3(0.5, 0.0, -0.5), 1.45, 0.05], ["village", "bunting", Vector3(-2.6, 0.0, -4.4), 1.1, 0.3]],
		"folk": [["imam", Vector3(2.35, 0.0, -0.5), -30.0, ["salam", "talk"], 1.12]],
		"hero": [Vector3(-1.15, 0.0, 0.8), 0.55, "Clap", 1.15], "doel": [Vector3(-0.05, 0.02, 1.5), 0.3, "WingCelebrate", 2.6], "letters": "home", "stars": true},
	"ghat": {"place": "riverbank", "from": [Vector3(-3.0, 2.6, 6.6), Vector3(-1.2, 1.3, -2.0), 44.0], "to": [Vector3(-1.4, 2.4, 5.6), Vector3(-0.4, 1.25, -2.0), 42.0],
		"things": [["village", "nouka", Vector3(1.5, 0.10, -1.5), 0.66, 0.10], ["village", "ghat", Vector3(-4.6, 0.0, -0.6), 0.8, PI]],
		"folk": [["boatman", Vector3(1.15, 0.36, -1.5), -20.0, ["salam", "talk", "talk"], 1.15]],
		"hero": [Vector3(-1.45, 0.0, 1.1), 0.65, "Talk", 1.15], "doel": [Vector3(-0.35, 0.02, 1.7), 0.4, "Talk", 2.7], "letters": "boat"},
	"doel_meets_hero": {"place": "yard", "from": [Vector3(0.0, 2.1, 7.2), Vector3(0.0, 1.25, 0.0), 40.0], "to": [Vector3(0.3, 1.9, 6.0), Vector3(0.1, 1.2, 0.0), 40.0],
		"things": [["village", "mora", Vector3(0.95, 0.0, 0.55), 1.5, 0.0], ["nature", "flower_red", Vector3(-2.0, 0.0, 0.2), 1.4, 0.0], ["nature", "flower_yellow", Vector3(2.1, 0.0, 0.0), 1.4, 0.8]],
		"hero": [Vector3(-0.75, 0.0, 0.4), 0.70, "Wave", 1.2], "doel": [Vector3(0.95, 0.66, 0.55), -0.75, "WingCelebrate", 3.0]},
	"tea": {"place": "valley", "mood": "clear", "from": [Vector3(-1.6, 2.5, 6.6), Vector3(0.2, 1.7, -4.0), 46.0], "to": [Vector3(0.0, 2.4, 5.6), Vector3(0.6, 1.7, -4.0), 44.0],
		"things": [["nature", "tea_terrace_a", Vector3(4.4, 0.0, -3.6), 0.9, 0.0], ["nature", "tea_terrace_b", Vector3(-5.4, 0.0, -4.2), 0.9, 0.3], ["village", "tea_row", Vector3(2.4, 0.0, 0.2), 1.0, 0.1], ["village", "tea_row", Vector3(2.8, 0.0, 1.7), 1.0, 0.05], ["village", "tea_row", Vector3(-3.4, 0.0, -0.6), 1.0, -0.1]],
		"folk": [["tea_worker", Vector3(2.0, 0.0, -0.75), -10.0, ["pluck", "pluck", "look"], 1.1]],
		"hero": [Vector3(-0.9, 0.0, 1.3), 0.5, "Think", 1.15], "doel": [Vector3(0.35, 1.05, 1.2), -0.3, "Hover", 2.6], "letters": "rice"},
	"forest": {"place": "riverbank", "from": [Vector3(1.6, 2.2, 6.6), Vector3(0.4, 1.4, -2.0), 44.0], "to": [Vector3(0.6, 2.0, 5.4), Vector3(0.2, 1.3, -2.0), 42.0], "bare": true,
		"things": [["nature", "sundari", Vector3(-4.4, 0.0, -0.4), 1.25, 0.0], ["nature", "keora", Vector3(5.0, 0.0, -0.8), 1.25, 1.0], ["nature", "sundari", Vector3(3.0, 0.0, -7.4), 1.3, 2.0], ["nature", "sundari", Vector3(-1.0, 0.0, -8.2), 1.35, 0.6], ["nature", "keora", Vector3(-6.0, 0.0, -7.6), 1.3, 1.6], ["nature", "garan", Vector3(6.4, 0.0, -7.4), 1.3, 0.6],
			["nature", "golpata", Vector3(-3.0, 0.0, -0.2), 1.1, 0.4], ["nature", "golpata", Vector3(4.0, 0.0, 0.6), 1.0, 1.4], ["nature", "golpata", Vector3(1.0, 0.0, -5.4), 1.1, 2.2], ["nature", "fern", Vector3(-2.2, 0.0, 1.9), 1.1, 0.4], ["village", "tiger_cub", Vector3(1.35, 0.0, 0.9), 1.15, -0.35]],
		"folk": [["deer", Vector3(-2.3, 0.0, -6.2), 40.0, ["idle", "eat"], 1.1], ["monkey", Vector3(3.2, 0.0, 0.2), -40.0, ["idle"], 1.1]],
		"hero": [Vector3(-0.95, 0.0, 1.1), 0.75, "Wave", 1.15], "doel": [Vector3(0.25, 0.02, 1.9), 0.3, "Talk", 2.6]},
	"celebrate": {"place": "yard", "mood": "evening", "from": [Vector3(0.0, 2.2, 7.6), Vector3(0.0, 1.45, 0.0), 43.0], "to": [Vector3(0.0, 2.0, 6.4), Vector3(0.0, 1.4, 0.0), 42.0],
		"things": [["village", "bunting", Vector3(-2.4, 0.0, -2.6), 1.2, 0.1], ["village", "bunting", Vector3(2.6, 0.0, -2.8), 1.2, -0.1]],
		"folk": [["student_boy", Vector3(-2.3, 0.0, -0.4), 25.0, ["wave"], 1.1], ["student_girl", Vector3(2.4, 0.0, -0.5), -25.0, ["wave"], 1.1], ["visitor_child", Vector3(1.7, 0.0, -1.3), -10.0, ["wave", "look"], 1.1]],
		"hero": [Vector3(-0.35, 0.0, 0.6), 0.1, "Celebrate", 1.25], "doel": [Vector3(1.05, 1.2, 0.5), -0.4, "WingCelebrate", 2.7], "confetti": true},
	"fair": {"place": "fair", "from": [Vector3(-2.0, 2.8, 5.0), Vector3(0.0, 2.3, -4.0), 48.0], "to": [Vector3(-0.8, 2.6, 4.2), Vector3(0.6, 2.4, -4.0), 48.0],
		"hero": [Vector3(-0.7, 0.0, 0.2), 0.4, "LookAround", 1.2], "doel": [Vector3(0.75, 0.02, 0.8), -0.3, "Talk", 2.8]},
	"beach": {"place": "beach", "from": [Vector3(-1.8, 2.3, 7.0), Vector3(0.2, 1.1, -3.0), 46.0], "to": [Vector3(-0.4, 2.2, 5.8), Vector3(0.6, 1.0, -3.0), 44.0],
		"things": [["village", "umbrella", Vector3(-4.2, 0.0, -0.9), 1.0, 0.4], ["village", "sail_boat", Vector3(5.6, 0.0, -11.0), 1.0, 0.5], ["village", "moon_boat", Vector3(4.6, 0.02, -1.6), 0.7, -0.4], ["nature", "coconut", Vector3(-6.8, 0.0, -2.0), 1.3, 0.6], ["nature", "jhau", Vector3(-9.0, 0.0, -3.4), 1.3, 0.0], ["nature", "jhau", Vector3(9.4, 0.0, -2.6), 1.3, 1.0]],
		"folk": [["crab", Vector3(3.9, 0.02, 0.0), -30.0, ["idle"], 1.4], ["seagull", Vector3(1.6, 0.02, -0.6), -60.0, ["idle"], 1.4]],
		"hero": [Vector3(-1.2, 0.02, 1.3), 0.7, "Point", 1.15], "doel": [Vector3(-0.75, 0.02, 2.3), 0.6, "HeadTilt", 2.5], "letters": "sand"},
	"night_sleep": {"place": "night", "from": [Vector3(3.4, 2.8, 5.6), Vector3(2.6, 2.5, -5.0), 44.0], "to": [Vector3(3.0, 2.7, 4.8), Vector3(2.4, 2.5, -5.0), 43.0],
		"things": [["village", "great_bough", Vector3(2.6, 1.95, 1.0), 0.55, 0.0], ["village", "great_nest_3", Vector3(2.6, 1.95, 1.0), 0.50, 0.0]], "doel": [Vector3(2.62, 2.14, 1.08), -0.3, "Sleep", 2.1], "moon": true},
	"doel_yawn": {"place": "yard", "mood": "evening", "from": [Vector3(0.0, 2.1, 7.0), Vector3(0.0, 1.25, 0.0), 41.0], "to": [Vector3(0.2, 1.9, 6.0), Vector3(0.1, 1.2, 0.0), 40.0],
		"things": [["village", "mora", Vector3(1.0, 0.0, 0.5), 1.5, 0.0]], "hero": [Vector3(-0.8, 0.0, 0.4), 0.45, "Wave", 1.2], "doel": [Vector3(1.0, 0.66, 0.5), -0.4, "Talk", 2.9]},
	"ramadan_moon": {"place": "night", "from": [Vector3(0.6, 2.4, 7.4), Vector3(0.6, 2.7, -6.0), 46.0], "to": [Vector3(1.2, 2.3, 6.6), Vector3(0.9, 2.75, -6.0), 46.0], "crescent": Vector3(6.6, 7.4, -14.0),
		"things": [["village", "mosque", Vector3(-3.0, 0.0, -9.0), 0.9, 0.35], ["village", "lantern_post", Vector3(3.2, 0.0, 0.4), 1.2, PI], ["village", "lantern_post", Vector3(-2.4, 0.0, 0.6), 1.2, 0.0]],
		"hero": [Vector3(0.45, 0.0, -0.2), 0.35, "Point", 1.15], "doel": [Vector3(1.6, 0.02, 0.4), -0.2, "HeadTilt", 2.7]},
	"iftar": {"place": "yard", "mood": "evening", "from": [Vector3(-1.4, 3.0, 5.8), Vector3(0.0, 0.7, 0.0), 40.0], "to": [Vector3(0.4, 2.7, 5.0), Vector3(0.1, 0.7, 0.0), 40.0],
		"things": [["village", "meal_mat", Vector3(0.0, 0.0, 0.4), 1.15, 0.0], ["village", "lantern_post", Vector3(-3.6, 0.0, -1.4), 1.2, 0.0], ["village", "lantern_post", Vector3(3.6, 0.0, -1.4), 1.2, PI]],
		"folk": [["visitor_man", Vector3(-0.95, 0.0, -1.0), 8.0, ["maktab_listen"], 1.2], ["mother", Vector3(0.35, 0.0, -1.05), -8.0, ["maktab_listen"], 1.2], ["elder", Vector3(1.6, 0.0, -0.95), -28.0, ["maktab_listen"], 1.2]],
		"hero": [Vector3(-2.55, 0.02, 0.3), 1.1, "MaktabListen", 1.6], "doel": [Vector3(2.35, 0.02, 1.1), -0.7, "Talk", 2.6]},
	"eid_morning": {"place": "lane", "mood": "morning", "from": [Vector3(-1.6, 2.4, 7.2), Vector3(0.4, 2.1, -3.0), 46.0], "to": [Vector3(-0.4, 2.2, 6.0), Vector3(0.8, 2.1, -3.0), 45.0], "bare": true,
		"things": [["village", "mosque", Vector3(4.0, 0.0, -9.0), 1.0, -0.35], ["village", "bunting", Vector3(-3.2, 0.0, -2.2), 1.2, 0.2], ["village", "house_tin_a", Vector3(-6.4, 0.0, -7.4), 1.05, 0.4], ["nature", "krishnachura", Vector3(-2.0, 0.0, -12.0), 1.4, 0.0], ["nature", "coconut", Vector3(-9.0, 0.0, -5.0), 1.2, 0.0]],
		"folk": [["visitor_man", Vector3(1.7, 0.0, -1.0), 215.0, ["salam", "talk"], 1.12], ["elder", Vector3(2.6, 0.0, -1.7), -40.0, ["salam", "talk"], 1.12], ["student_boy", Vector3(-1.9, 0.0, -0.5), 30.0, ["wave"], 1.1]],
		"hero": [Vector3(-0.4, 0.0, 1.0), 0.25, "Celebrate", 1.2], "doel": [Vector3(0.6, 0.02, 2.0), 0.3, "WingCelebrate", 2.6]},
	"new_letters": {"place": "field", "from": [Vector3(0.0, 2.3, 8.4), Vector3(0.0, 2.0, -3.0), 46.0], "to": [Vector3(0.0, 2.2, 7.8), Vector3(0.0, 2.0, -3.0), 45.0],
		"things": [["village", "maktab", Vector3(-4.6, 0.0, -5.6), 1.05, 0.35], ["village", "mora", Vector3(-4.1, 0.0, 1.9), 1.7, 0.0], ["village", "rehal_stand", Vector3(4.2, 0.0, 1.9), 1.6, -0.4], ["nature", "flower_red", Vector3(5.6, 0.0, 0.6), 1.4, 0.0], ["nature", "flower_yellow", Vector3(-6.0, 0.0, 0.8), 1.4, 0.0]],
		"doel": [Vector3(-4.1, 0.74, 1.9), 0.55, "Talk", 3.4]},
	"finish": {"place": "lane", "from": [Vector3(-0.6, 2.5, 8.6), Vector3(0.2, 1.9, -2.0), 44.0], "to": [Vector3(0.0, 2.3, 7.4), Vector3(0.2, 1.8, -2.0), 43.0],
		"things": [["village", "finish_arch", Vector3(0.0, 0.0, -1.6), 1.05, 0.0], ["village", "race_flag", Vector3(-4.4, 0.4, -0.8), 1.0, 0.0]],
		"folk": [["student_boy", Vector3(-2.6, 0.0, -1.0), 25.0, ["wave"], 1.1], ["student_girl", Vector3(2.4, 0.0, -1.2), -25.0, ["wave"], 1.1], ["visitor_man", Vector3(3.6, 0.0, -1.8), -30.0, ["wave", "look"], 1.12]],
		"hero": [Vector3(-0.45, 0.0, 0.9), 0.25, "Celebrate", 1.25], "doel": [Vector3(0.95, 0.02, 1.5), -0.25, "WingCelebrate", 2.9]},
	"try_again": {"place": "lane", "from": [Vector3(-0.6, 2.4, 8.2), Vector3(0.2, 1.7, -2.0), 43.0], "to": [Vector3(0.0, 2.2, 7.0), Vector3(0.2, 1.65, -2.0), 42.0],
		"hero": [Vector3(-0.45, 0.0, 0.9), 0.35, "Wave", 1.25], "doel": [Vector3(0.95, 0.02, 1.5), -0.35, "HappyJump", 2.9]},
	"eid_gift_gold": {"gift": 1}, "eid_gift_emerald": {"gift": 2}, "boishakh_gift": {"gift": 3}, "bijoy_gift": {"gift": 0},
	"eid_adha": {"place": "yard", "from": [Vector3(-1.2, 2.4, 6.8), Vector3(0.3, 1.2, 0.0), 42.0], "to": [Vector3(0.2, 2.2, 5.8), Vector3(0.4, 1.15, 0.0), 41.0],
		"things": [["village", "bunting", Vector3(-3.2, 0.0, -2.4), 1.2, 0.2], ["village", "low_table", Vector3(1.0, 0.0, 0.1), 1.0, 0.0], ["village", "fruit_basket", Vector3(0.65, 0.81, 0.05), 0.55, 0.0], ["village", "sweet_plate", Vector3(1.4, 0.81, 0.1), 0.34, 0.0]],
		"folk": [["mother", Vector3(0.75, 0.0, -0.85), 0.0, ["give", "talk"], 1.12], ["visitor_man", Vector3(1.75, 0.0, -0.8), -15.0, ["give", "talk"], 1.12], ["visitor_child", Vector3(2.65, 0.0, 0.5), -75.0, ["look", "wave"], 1.1], ["cow", Vector3(-4.6, 0.0, -2.6), 60.0, ["idle", "eat"], 1.0]],
		"hero": [Vector3(-0.65, 0.0, 0.8), 0.7, "Clap", 1.15], "doel": [Vector3(0.05, 0.02, 1.7), 0.4, "Talk", 2.5]},
	"boishakh_morning": {"place": "yard", "mood": "morning", "from": [Vector3(0.0, 3.4, 6.6), Vector3(0.0, 1.0, 0.0), 42.0], "to": [Vector3(0.0, 2.9, 5.6), Vector3(0.0, 1.0, 0.0), 41.0],
		"things": [["village", "alpona", Vector3(0.0, 0.0, 1.2), 1.05, 0.0], ["village", "bunting", Vector3(-2.5, 0.0, -2.2), 1.2, 0.1], ["village", "bunting", Vector3(2.6, 0.0, -2.4), 1.2, -0.1], ["village", "dhol_red", Vector3(2.5, 0.0, 0.4), 1.1, -0.4]],
		"folk": [["mother", Vector3(-1.9, 0.0, -0.9), 25.0, ["wave", "look"], 1.12], ["visitor_woman", Vector3(1.7, 0.0, -1.0), -20.0, ["wave", "talk"], 1.12]],
		"hero": [Vector3(-0.35, 0.0, 0.4), 0.15, "Celebrate", 1.2], "doel": [Vector3(0.95, 1.2, 0.5), -0.4, "WingCelebrate", 2.6]},
	"boishakh_mela": {"place": "fair", "from": [Vector3(2.4, 2.6, 5.0), Vector3(-0.6, 2.8, -5.0), 50.0], "to": [Vector3(0.8, 2.6, 4.4), Vector3(-0.8, 2.8, -5.0), 50.0],
		"things": [["village", "kite_red", Vector3(2.0, 4.6, -4.0), 1.2, 0.3], ["village", "kite_gold", Vector3(-3.4, 5.0, -5.0), 1.1, -0.3]],
		"hero": [Vector3(-0.5, 0.0, 0.2), 0.3, "Wave", 1.2], "doel": [Vector3(0.6, 1.2, 0.5), -0.4, "Hover", 2.6]},
	"bijoy_sunrise": {"place": "field", "mood": "morning", "from": [Vector3(-0.8, 1.9, 7.8), Vector3(0.3, 2.8, -4.0), 46.0], "to": [Vector3(0.2, 1.9, 7.0), Vector3(0.4, 2.8, -4.0), 46.0], "rice": true,
		"things": [["village", "bd_flag", Vector3(1.1, 0.0, -1.0), 1.0, 0.0]], "hero": [Vector3(-0.6, 0.0, 1.2), 0.5, "LookAround", 1.15], "doel": [Vector3(0.5, 0.02, 1.9), 0.2, "HeadTilt", 2.6]},
	"bijoy_flag": {"place": "field", "from": [Vector3(1.4, 1.9, 8.2), Vector3(0.2, 2.75, -2.0), 45.0], "to": [Vector3(0.4, 1.9, 7.4), Vector3(0.1, 2.75, -2.0), 45.0],
		"things": [["village", "bd_flag", Vector3(0.0, 0.0, -0.9), 1.0, 0.0], ["nature", "flower_red", Vector3(-0.5, 0.0, -0.5), 1.4, 0.0], ["nature", "flower_yellow", Vector3(0.55, 0.0, -0.4), 1.4, 0.0], ["nature", "flower_red", Vector3(0.1, 0.0, -0.1), 1.3, 1.0]],
		"folk": [["elder", Vector3(1.9, 0.0, 0.3), -40.0, ["idle", "look"], 1.12], ["visitor_woman", Vector3(2.8, 0.0, 0.0), -50.0, ["idle"], 1.12], ["student_boy", Vector3(-2.5, 0.0, 0.1), 40.0, ["look"], 1.1]],
		"hero": [Vector3(-1.4, 0.0, 0.8), 0.6, "Idle", 1.15], "doel": [Vector3(-0.5, 0.02, 1.6), 0.3, "Idle", 2.6]},
}
## The four gifts of the festivals share one picture: Doel, the boxes, the hero in the new colour.
const GIFT := {"place": "yard", "from": [Vector3(0.2, 2.2, 7.2), Vector3(0.1, 1.35, 0.0), 42.0], "to": [Vector3(0.1, 2.0, 6.2), Vector3(0.1, 1.35, 0.0), 41.0],
	"things": [["village", "gift_boxes", Vector3(1.0, 0.0, 0.5), 1.0, -0.2], ["village", "bunting", Vector3(-2.5, 0.0, -2.2), 1.2, 0.1], ["village", "bunting", Vector3(2.6, 0.0, -2.4), 1.2, -0.1]],
	"hero": [Vector3(-0.75, 0.0, 0.5), 0.45, "Celebrate", 1.2], "doel": [Vector3(1.0, 1.20, 0.6), -0.6, "WingCelebrate", 2.7], "confetti": true}
const MOVE := 9.0
const LETTER_SHADES: Array[Color] = [Color("FFD24A"), Color("FF8A5C"), Color("6FE08A"), Color("7CC8FF"), Color("FF9AC4"), Color("C9A2FF"), Color("FFF1C0")]

var stage: Control
var kind: String = ""
## How much of the picture's lower edge is covered (0: nothing).
var low_part: float = 0.10
## How far the picture is moved to the left, for a page on its right side (a part of its width).
var aside: float = 0.0
## The letters that belong to the story (a page with its own letters leaves them out).
var with_letters: bool = true
## For a card that covers the right side: the eye rests, the hero and Doel stand large at the left.
var together: bool = false
var _one: Dictionary = {}
var _letters: Array[String] = []
var _flying: Array = []          # [Label3D, start, speed, turn]
var _hero: Node3D
var _doel: Node3D
var _t: float = 0.0
var _low: bool = false
var _rain: Control


func setup(which: String, number: int = 1) -> Control:
	name = "StoryStage"
	kind = which if SCENES.has(which) else "village_calm"
	_one = SCENES[kind]
	if _one.has("gift"):
		var gift: int = _one["gift"]
		_one = GIFT.duplicate(true)
		_one["dye"] = gift
		if kind == "bijoy_gift":
			_one["things"].append(["village", "bd_flag", Vector3(1.75, 0.0, -0.7), 0.62, 0.0])
			_one["things"].pop_front()
	for letter in ListenManager.get_stage_info(number).get("letters", []):
		_letters.append(str(ListenManager.get_letter(str(letter)).get("letter", "")))
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low = GraphicsSettings.get_level() == "low"
	stage = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	_build_place()
	for one: Array in _one.get("things", []):
		(stage.call("add_" + str(one[0]), one[1], one[2], one[3], one[4]) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _one.has("folk"):
		var life: Node3D = Animals.new()
		life.set("painted_shadows", true)
		stage.world.add_child(life)
		for one: Array in _one["folk"]:
			life.call("add", one[0], one[1], "stay", {"yaw": deg_to_rad(float(one[2])), "clips": one[3], "first": one[3][0], "size": float(one[4]) * (1.35 if Animals.CHILDREN.has(one[0]) else (1.55 if Animals.PEOPLE.has(one[0]) else 1.0))})
		life.call("ready_up")
	if _one.has("hero"):
		var hero: Array = _one["hero"]
		if together:
			hero = [hero[0], 0.3, "Wave" if hero[2] == "LookAround" else hero[2], hero[3]]
		var dye := int(_one.get("dye", 0))
		var wear := ""
		var colour := 0
		if dye > 0:   # (the gift's colour, as the hero will wear it)
			wear = preload("res://scripts/story/hero_profile.gd").get_outfit()
			colour = int(preload("res://scripts/family/festival.gd").GIFT_COLOR_INDEX[["", "eid_gold", "eid_emerald", "boishakh_red"][dye]])
		if str(hero[2]).begins_with("Maktab"):   # (sitting on the floor)
			_hero = MaktabStage.make_hero(hero[2])
			if _hero:
				stage.world.add_child(_hero)
				_hero.position = hero[0]
				_hero.rotation.y = hero[1]
				_hero.scale = Vector3.ONE * float(hero[3])
		else:
			_hero = stage.call("add_hero", hero[0], hero[1], [hero[2], "Idle"] as Array[String], hero[3], wear, colour)
	if _one.has("doel"):
		var doel: Array = _one["doel"]
		if together:
			doel = [doel[0], 0.6, "Idle" if doel[2] == "Hover" else doel[2], doel[3]]
		_doel = stage.call("add_doel", doel[0], doel[3], doel[1])
		stage.call("play_anim", _doel, [doel[2], "Idle"] as Array[String])
		if doel[2] == "Hover":
			stage.call("bob", _doel, 0.10, 1.6)
	if with_letters and _one.has("letters"):
		_scatter(str(_one["letters"]))
	if _one.has("rain"):
		_rain = Rain.new()
		_rain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_rain)
	if _one.has("confetti"):
		KidUI.add_confetti(self, 70)
	_aim(0.0)
	resized.connect(func() -> void:
		stage.call("freeze", false)
		_aim(clampf(_t / MOVE, 0.0, 1.0)))


func _build_place() -> void:
	match str(_one["place"]):
		"fair":
			FairStage.build(stage)
		"beach":
			stage.call("set_mood", "clear")
			stage.env.fog_enabled = false
			stage.call("add_ground", Color("EBCB8E"), Vector2(120, 120), 0.0)
			stage.call("add_water", Vector3(0.0, 0.03, -26.0), Vector2(140.0, 46.0), false, Color("1F7FA6"), Color("8FD8D2"))
			stage.call("add_clouds", 6, 11.0, -46.0)
		_:
			PresetStage.build(stage, _one["place"], _one.has("bare"))
	if _one.has("mood"):
		stage.call("set_mood", _one["mood"])
		if _one["mood"] == "evening":   # (golden, not red)
			stage.env.ambient_light_color = Color(0.80, 0.76, 0.76)
			stage.sun.light_color = Color("FFE0B8")
	stage.env.fog_enabled = false
	if _one.has("rice"):
		for k in 14:
			var side := -1.0 if k % 2 == 0 else 1.0
			(stage.call("add_nature", "rice_b" if k % 3 == 0 else "rice_a", Vector3(side * (2.5 + 2.2 * float(k / 2 % 2)), 0.0, 3.0 - 1.2 * float(k / 4)), 1.15, PI * float(k % 2)) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _one.has("crescent") or _one.has("moon"):
		var place := stage.world.get_node("Place") as Node3D
		for node: Node in place.get_children():
			if node is MeshInstance3D and (node as MeshInstance3D).mesh is QuadMesh and (node as Node3D).position.y > 6.0:
				(node as Node3D).visible = _one.has("moon")
				(node as Node3D).position = Vector3(18.5, 12.4, -40.0)
	if _one.has("crescent"):
		var moon := stage.call("add_village", "crescent", _one["crescent"], 0.62, 0.0) as MeshInstance3D
		var shine := StandardMaterial3D.new()
		shine.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shine.albedo_color = Color("FFF3C4")
		shine.disable_fog = true
		moon.material_override = shine
		moon.rotation.z = -0.35


# =============================================================================
# The letters of the story
# =============================================================================

func _letter(text: String, at: Vector3, tall: float, color: Color) -> Label3D:
	var node := Label3D.new()
	node.text = text
	node.font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	node.font_size = 160
	node.pixel_size = tall / 160.0
	node.outline_size = 26
	node.outline_modulate = Color("5A3414")
	node.modulate = color
	node.shaded = false
	node.double_sided = true
	node.position = at
	stage.world.add_child(node)
	return node


func _scatter(how: String) -> void:
	match how:
		"home":   # written on the slate, from the right: four and three
			var easel: Array = (_one["things"] as Array).filter(func(one: Array) -> bool: return one[1] == "letter_easel")[0]
			var size_now := float(easel[3])
			var turned := Basis(Vector3.UP, float(easel[4]))
			for i in _letters.size():
				var row := 0 if i < 4 else 1
				var col := float(i % 4) + (0.5 if row == 1 else 0.0)
				var node := _letter(_letters[i], (easel[2] as Vector3) + turned * (Vector3(0.345 - 0.23 * col, 1.20 - 0.34 * float(row), 0.045) * size_now), 0.20 * size_now, Color.WHITE)
				node.outline_size = 0
				node.rotation.y = float(easel[4])
		"wind":
			for i in _letters.size():
				_flying.append([_letter(_letters[i], Vector3.ZERO, 0.85, LETTER_SHADES[i % LETTER_SHADES.size()]), Vector3(-1.4 + 0.5 * float(i % 3), 1.5 + 0.42 * float(i), -0.6 + 0.35 * float(i % 4)), 0.8 + 0.12 * float(i), 0.5 * float(i)])
		"rice":
			for i in mini(5, _letters.size()):
				var at := Vector3([-2.6, 2.1, -3.0, 3.6, -5.4][i], 1.05 + 0.1 * float(i % 2), [0.8, 0.4, -2.2, -0.8, -1.4][i])
				stage.call("bob", _letter(_letters[i], at, 0.70, LETTER_SHADES[i]), 0.08, 1.3, float(i))
		"boat":
			for i in 3:
				stage.call("bob", _letter(_letters[i], Vector3(2.2 + 0.55 * float(i), 1.0 + 0.12 * float(i % 2), -1.3), 0.60, LETTER_SHADES[i]), 0.05, 1.3, float(i))
		"sand":   # the three shapes of one letter, as the story shows them
			for i in 3:
				var node := _letter(["بـ", "ـبـ", "ـب"][i], Vector3(2.9 - 1.15 * float(i), 0.52, 1.5), 1.15, Color("8A5A2C"))
				node.outline_size = 0
				node.rotation = Vector3(-PI * 0.5 + 0.75, 0.0, 0.0)


# =============================================================================
# Moving
# =============================================================================

func _aim(f: float) -> void:
	var a: Array = _one["from"]
	var b: Array = _one["to"]
	var k := 1.0 if together else smoothstep(0.0, 1.0, f)
	# On a squarer screen the eye opens wider.
	var wide := maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)) if size.x > 1.0 else 1.0
	stage.call("look", (a[0] as Vector3).lerp(b[0], k), (a[1] as Vector3).lerp(b[1], k), rad_to_deg(2.0 * atan(tan(deg_to_rad(lerpf(a[2], b[2], k) * 0.5)) * wide)))
	# (The words lie over the lowest part of the picture: what matters stands above them.)
	(stage.get("camera") as Camera3D).rotate_object_local(Vector3.RIGHT, -deg_to_rad(lerpf(a[2], b[2], k)) * low_part)
	if aside != 0.0:
		(stage.get("camera") as Camera3D).rotate_y(-deg_to_rad(lerpf(a[2], b[2], k)) * 1.7 * aside)
	if together and _hero and _doel:
		var part := minf(size.x / 1600.0, size.y / 900.0)   # (the card's own scale, in the middle of the screen)
		var place := func(node: Node3D, x: float, y: float, big: float) -> void:
			node.position = stage.call("ground_point", size * 0.5 + Vector2(x - 800.0, y - 450.0) * part)
			node.scale = Vector3.ONE * big * (stage.get("camera") as Camera3D).position.distance_to(node.position) / 6.0 * part * 900.0 / size.y * wide
		place.call(_hero, 385.0, 770.0, 0.74)
		place.call(_doel, 165.0, 830.0, 2.15)


func _process(delta: float) -> void:
	_t += delta
	if _low and _t > MOVE:
		stage.call("freeze", true)
		set_process(false)
		return
	if _t < MOVE + 0.1:
		_aim(clampf(_t / MOVE, 0.0, 1.0))
	for one: Array in _flying:
		var f := fposmod(_t * 0.15 + float(one[3]) * 0.286, 1.0)
		var node := one[0] as Label3D
		node.position = (one[1] as Vector3) + Vector3(5.4 * f, 1.6 * f + 0.35 * sin(_t * 2.0 + float(one[3]) * 4.0), -3.0 * f)
		node.rotation = Vector3(0.0, 0.0, 0.7 * sin(_t * 1.7 + float(one[3]) * 3.0))
		node.modulate.a = clampf(minf(f * 8.0, (1.0 - f) * 4.0), 0.0, 1.0)
		node.outline_modulate.a = node.modulate.a


## Thin slanting rain over the picture.
class Rain extends Control:
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		for i in 90:
			var x := fposmod(float(i) * 197.3 + t * 420.0, size.x + 200.0) - 100.0
			var y := fposmod(float(i) * 331.7 + t * 1500.0, size.y + 160.0) - 80.0
			draw_line(Vector2(x, y), Vector2(x + 13.0, y + 46.0), Color(0.86, 0.92, 1.0, 0.34), 2.0)


## Doel is glad for a moment.
func cheer() -> void:
	if _doel == null:
		return
	if _low:
		stage.call("freeze", false)
		_t = minf(_t, MOVE - 1.2)
		set_process(true)
	stage.call("play_anim", _doel, ["HappyJump", "Idle"] as Array[String])
	get_tree().create_timer(0.9).timeout.connect(func() -> void:
		if is_instance_valid(_doel):
			stage.call("play_anim", _doel, ["Talk", "Idle"] as Array[String]))
