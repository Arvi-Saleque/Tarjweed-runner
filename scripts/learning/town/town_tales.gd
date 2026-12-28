extends RefCounted
## TownTales - the tales of stage 2, beat by beat (played by town_tale.gd). A tale:
##   area, view [eye, at, fov], hero, hero_turn, doel, doel_turn, hide [models], props {name: [model, place, size, turn, ("hidden"|"bob")]},
##   beats [{doel: line | who + says: line, t: seconds, view: [...], glide, do: [acts, see town_tale.gd], touch: place}]

const TALES := {
	# 2.1, end: a boat brings three boxes; what is in them is 2.2.
	"l01_end": {"area": "port", "hide": ["town_box"], "hero": Vector3(-1.6, 0.0, 2.6), "hero_turn": 1.0, "doel": Vector3(-0.2, 0.0, 3.2), "doel_turn": 0.0,
		"view": [Vector3(-0.6, 4.0, 13.0), Vector3(0.6, 1.6, 0.0), 38.0],
		"props": {"boat": ["town_boat", Vector3(17.0, -0.50, 5.0), 1.1, 0.0], "a": ["town_box", Vector3(16.2, 0.35, 5.0), 0.9, 0.0], "b": ["town_box", Vector3(17.2, 0.35, 5.0), 0.9, 0.1], "c": ["town_box", Vector3(18.2, 0.35, 5.0), 0.9, -0.1]},
		"beats": [
			{"t": 0.6, "do": [["hero", "Celebrate", 1.4]]},
			{"doel": "t01_boat", "t": 3.4, "view": [Vector3(1.6, 3.8, 14.6), Vector3(2.6, 1.3, 0.0), 40.0], "do": [["fly", Vector3(3.0, 1.6, 2.6), 1.4], ["move", "boat", Vector3(6.9, -0.50, 5.0), 3.0], ["move", "a", Vector3(6.1, 0.35, 5.0), 3.0], ["move", "b", Vector3(7.0, 0.35, 5.0), 3.0], ["move", "c", Vector3(7.9, 0.35, 5.0), 3.0]]},
			{"t": 1.0, "do": [["move", "a", Vector3(0.6, 0.0, 1.4), 0.9, 2.0], ["sound", "open"]]},
			{"t": 0.5, "do": [["sound", "impact"], ["move", "b", Vector3(2.2, 0.0, 1.0), 0.9, 2.0]]},
			{"t": 0.9, "do": [["sound", "impact"], ["move", "c", Vector3(3.8, 0.0, 1.4), 0.9, 2.0]]},
			{"doel": "t01_box", "t": 3.6, "view": [Vector3(1.6, 3.0, 9.8), Vector3(2.0, 1.1, 0.6), 38.0], "do": [["sound", "impact"], ["fly", Vector3(2.2, 0.92, 1.0), 1.0], ["hero", "Think", 2.4]]},
			{"who": "বই চাচা", "says": "t01_come", "t": 3.8, "glide": 1.6, "view": [Vector3(-1.4, 3.2, 12.6), Vector3(-1.9, 1.0, 0.0), 40.0], "do": [["person", "book_elder", "wave"], ["hero", "Celebrate", 1.6]]},
		]},
	# 2.2, end: the boatman calls from the river, his boat has no sails (2.3).
	"l02_end": {"area": "port", "hero": Vector3(-0.8, 0.0, 2.6), "hero_turn": 0.6, "doel": Vector3(0.6, 0.0, 3.2), "doel_turn": 0.0,
		"view": [Vector3(-0.6, 4.0, 13.0), Vector3(-0.4, 1.6, 0.0), 38.0],
		"props": {"boat": ["town_rowboat", Vector3(6.4, -0.42, 5.6), 1.15, -0.35, "bob"]},
		"folk": [["boatman", Vector3(6.4, 0.10, 5.6), "stay", {"face": -50, "size": 1.45, "clips": ["look", "wave", "talk"]}, true]],
		"beats": [
			{"t": 0.8, "do": [["hero", "Celebrate", 1.4]]},
			{"who": "মাঝি চাচা", "says": "t02_call", "t": 3.2},
			{"doel": "t02_who", "t": 3.4, "do": [["hero", "Think", 2.0]]},
			{"doel": "t02_boat", "t": 4.0, "view": [Vector3(3.2, 3.2, 14.4), Vector3(4.4, 1.0, 3.0), 38.0], "do": [["walk", Vector3(2.4, 0.0, 3.6), 1.8], ["fly", Vector3(3.8, 0.0, 4.4), 1.4], ["person", "boatman", "wave"]]},
			{"t": 0.8, "do": [["person", "boatman", "talk"]]},
		]},
	# 2.3, start: the storm has taken the boatman's sails; the golden key opens the little boat.
	"l03_open": {"area": "port", "hero": Vector3(-0.4, 0.0, 3.2), "hero_turn": 0.9, "doel": Vector3(1.0, 0.0, 3.9), "doel_turn": 0.0,
		"view": [Vector3(3.2, 3.2, 14.4), Vector3(4.4, 1.0, 3.0), 38.0],
		"props": {"boat": ["town_rowboat", Vector3(6.4, -0.42, 5.6), 1.15, -0.35, "bob"], "small": ["town_rowboat", Vector3(1.9, -0.44, 8.0), 0.72, 0.12, "bob"],
			"key": ["res://assets/premium/treasure/key.glb", Vector3(-0.2, 2.6, 3.8), 0.9, 0.0, "hidden"]},
		"folk": [["boatman", Vector3(6.4, 0.10, 5.6), "stay", {"face": -50, "size": 1.45, "clips": ["look", "talk"]}, true]],
		"beats": [
			{"who": "মাঝি চাচা", "says": "t03_lost", "t": 5.4, "do": [["person", "boatman", "talk"], ["hero", "Think", 2.6]]},
			{"doel": "t03_help", "t": 3.0, "do": [["hero", "Celebrate", 1.4], ["person", "boatman", "wave"]]},
			{"doel": "t03_key", "t": 3.6, "glide": 1.6, "view": [Vector3(1.4, 4.4, 15.6), Vector3(1.6, 0.6, 4.6), 36.0], "touch": Vector3(1.9, 0.1, 8.0)},
			{"t": 1.2, "do": [["show", "key"], ["sound", "open"], ["turn", "key", 6.0, 1.1], ["move", "key", Vector3(1.9, 0.5, 8.0), 1.1, 0.8]]},
			{"doel": "t03_open", "t": 4.6, "do": [["hide", "key"], ["sound", "coin"], ["spark", Vector3(1.9, 0.6, 8.0)], ["hero", "Celebrate", 1.6]]},
		]},
	# 2.3, end: three sails stand again, and all go to the market together (2.4).
	"l03_end": {"area": "port", "hero": Vector3(2.4, 0.0, 3.4), "hero_turn": 1.0, "doel": Vector3(3.6, 0.0, 4.2), "doel_turn": 0.0,
		"view": [Vector3(2.4, 3.8, 15.6), Vector3(4.2, 1.9, 2.6), 40.0],
		"props": {"boat": ["town_boat", Vector3(6.4, -0.46, 5.6), 1.15, 0.0, "bob"], "books": ["town_book_pile", Vector3(4.7, 0.10, 5.6), 0.62, 0.0]},
		"folk": [["boatman", Vector3(7.7, 0.16, 6.25), "stay", {"face": -30, "size": 1.35, "clips": ["look", "wave", "talk"]}, true]],
		"beats": [
			{"who": "মাঝি চাচা", "says": "t03_thanks", "t": 4.8, "do": [["person", "boatman", "wave"], ["hero", "Celebrate", 2.0], ["sound", "coin"]]},
			{"t": 1.6, "do": [["walk", Vector3(5.7, 0.14, 6.25), 1.5], ["fly", Vector3(4.6, 1.15, 6.1), 1.3]]},
			{"doel": "t03_go", "t": 4.2, "do": [["board", "boat", ["hero", "bird", "boatman"]], ["move", "boat", Vector3(17.0, -0.46, 5.0), 4.6], ["move", "books", Vector3(15.3, 0.10, 5.0), 4.6], ["hero", "Celebrate", 2.0], ["sound", "open"]]},
		]},
	# 2.4, start: ink has run over the scribe's sheet.
	"l04_open": {"area": "market", "hero": Vector3(-3.0, 0.0, 2.6), "hero_turn": -0.9, "doel": Vector3(-1.8, 0.0, 3.3), "doel_turn": PI,
		"view": [Vector3(-0.6, 4.2, 14.0), Vector3(-1.6, 1.8, 0.0), 38.0],
		"beats": [
			{"t": 1.6, "do": [["walk", Vector3(-4.1, 0.0, 2.2), 1.4]]},
			{"who": "লেখক চাচা", "says": "t04_blot", "t": 6.0, "view": [Vector3(-3.4, 3.0, 9.4), Vector3(-5.6, 1.6, 0.0), 36.0], "do": [["person", "scribe", "talk"], ["hero", "Think", 2.8]]},
			{"doel": "t04_help", "t": 3.6, "do": [["hero", "Celebrate", 1.6]]},
		]},
	# 2.4, end: a reed pen for the child; then books fall next door (2.5).
	"l04_end": {"area": "market", "hero": Vector3(-4.1, 0.0, 2.2), "hero_turn": -0.7, "doel": Vector3(-2.9, 0.0, 3.0), "doel_turn": PI,
		"view": [Vector3(-3.4, 3.0, 9.4), Vector3(-5.4, 1.6, 0.0), 36.0],
		"props": {"pen": ["word_qalam", Vector3(-5.5, 1.3, 1.0), 0.8, 0.0], "a": ["town_book_pile", Vector3(-0.6, 5.2, -1.2), 0.9, 0.4, "hidden"], "b": ["town_book_pile", Vector3(0.6, 6.4, -0.6), 0.8, 1.4, "hidden"], "c": ["town_book_pile", Vector3(-1.5, 7.6, -0.4), 0.7, 2.4, "hidden"]},
		"beats": [
			{"who": "লেখক চাচা", "says": "t04_pen", "t": 4.6, "do": [["person", "scribe", "talk"], ["move", "pen", Vector3(-3.2, 0.55, 3.2), 1.6, 1.0], ["hero", "Celebrate", 2.4], ["sound", "coin"]]},
			{"t": 0.7, "view": [Vector3(-0.4, 3.6, 11.6), Vector3(-1.2, 1.7, -0.6), 38.0], "glide": 0.9, "do": [["show", "a"], ["move", "a", Vector3(-0.6, 0.0, 0.2), 0.6]]},
			{"t": 0.5, "do": [["sound", "impact"], ["show", "b"], ["move", "b", Vector3(0.9, 0.0, 0.8), 0.6]]},
			{"t": 0.7, "do": [["sound", "impact"], ["show", "c"], ["move", "c", Vector3(-1.9, 0.0, 1.0), 0.6]]},
			{"doel": "t04_fall", "t": 4.0, "do": [["sound", "impact"], ["fly", Vector3(-0.9, 1.9, 1.8), 1.2], ["hero", "Think", 2.6]]},
		]},
	# 2.5, start: the bookseller's books lie all over the place.
	"l05_open": {"area": "market", "hero": Vector3(-3.6, 0.0, 3.4), "hero_turn": 0.9, "doel": Vector3(-2.4, 0.0, 3.9), "doel_turn": 0.0,
		"view": [Vector3(-0.4, 3.8, 12.4), Vector3(-1.0, 1.7, -0.6), 38.0],
		"props": {"a": ["town_book_pile", Vector3(-0.8, 0.0, 0.6), 0.9, 0.4], "b": ["town_book_pile", Vector3(1.0, 0.0, 0.2), 0.8, 1.4], "c": ["town_book_pile", Vector3(-2.2, 4.4, -0.6), 0.8, 2.4], "d": ["town_book_pile", Vector3(2.2, 5.0, 0.8), 0.7, 0.9]},
		"beats": [
			{"t": 0.6, "do": [["move", "c", Vector3(-2.2, 0.0, 0.2), 0.6]]},
			{"t": 0.6, "do": [["sound", "impact"], ["move", "d", Vector3(2.2, 0.0, 0.8), 0.6], ["hero", "Think", 1.6]]},
			{"who": "বই চাচা", "says": "t05_fall", "t": 5.0, "view": [Vector3(-0.8, 3.0, 8.8), Vector3(-1.6, 1.6, -1.4), 38.0], "do": [["sound", "impact"], ["person", "book_elder", "talk"]]},
			{"doel": "t05_help", "t": 3.2, "do": [["hero", "Celebrate", 1.6], ["fly", Vector3(-1.6, 1.4, 2.2), 1.0]]},
			{"doel": "t05_shelf", "t": 4.4, "do": [["walk", Vector3(-1.4, 0.0, 2.0), 1.6]]},
		]},
	# 2.5, end: a ribbon for the child's book; and an old book without its cover (2.6).
	"l05_end": {"area": "market", "hero": Vector3(-3.0, 0.0, 1.8), "hero_turn": 0.7, "doel": Vector3(-1.6, 0.0, 2.6), "doel_turn": 0.0,
		"view": [Vector3(-1.0, 3.0, 9.4), Vector3(-1.8, 1.6, -1.4), 38.0],
		"props": {"old": ["town_book_pile", Vector3(0.7, 0.0, 0.8), 0.62, 0.5]},
		"beats": [
			{"who": "বই চাচা", "says": "t05_mark", "t": 5.4, "do": [["person", "book_elder", "wave"], ["hero", "Celebrate", 2.2], ["sound", "coin"]]},
			{"doel": "t05_book", "t": 4.0, "view": [Vector3(0.4, 2.4, 7.6), Vector3(0.0, 0.9, 0.4), 36.0], "do": [["fly", Vector3(0.7, 0.75, 0.8), 1.2], ["walk", Vector3(-0.8, 0.0, 1.6), 1.4], ["spark", Vector3(0.7, 0.8, 0.8)]]},
		]},
	# 2.6, start: the old book has no cover; the binder's shop is next door.
	"l06_open": {"area": "market", "hero": Vector3(-0.6, 0.0, 2.2), "hero_turn": -0.4, "doel": Vector3(0.9, 0.0, 2.8), "doel_turn": PI,
		"view": [Vector3(-0.4, 3.0, 9.4), Vector3(-1.4, 1.6, -1.4), 38.0],
		"props": {"old": ["word_kitab", Vector3(0.5, 0.0, 1.2), 1.1, 0.3]},
		"beats": [
			{"who": "বই চাচা", "says": "t06_old", "t": 4.4, "do": [["person", "book_elder", "talk"], ["hero", "Think", 2.4]]},
			{"doel": "t06_go", "t": 4.2, "view": [Vector3(3.0, 3.2, 10.4), Vector3(4.8, 1.6, -0.4), 38.0], "do": [["walk", Vector3(3.6, 0.0, 2.2), 2.0], ["fly", Vector3(4.8, 1.9, 1.6), 1.5]]},
		]},
	# 2.6, end: a carved piece of wood falls out of the book: somebody in the street of the makers has cut it (2.7).
	"l06_end": {"area": "market", "hero": Vector3(2.6, 0.0, 2.4), "hero_turn": 0.6, "doel": Vector3(4.0, 0.0, 3.0), "doel_turn": 0.0,
		"view": [Vector3(3.0, 3.0, 9.6), Vector3(4.2, 1.4, -0.2), 38.0],
		"props": {"book": ["word_kitab", Vector3(3.6, 0.0, 1.6), 1.2, -0.2], "wood": ["town_seal_wood", Vector3(3.6, 1.2, 1.7), 0.9, 0.0, "hidden"]},
		"beats": [
			{"t": 0.7, "do": [["hero", "Celebrate", 1.4]]},
			{"doel": "t06_wood", "t": 3.8, "do": [["show", "wood"], ["sound", "open"], ["move", "wood", Vector3(4.6, 0.0, 2.6), 0.9, 1.0], ["hero", "Think", 2.4]]},
			{"who": "বই চাচা", "says": "t06_who", "t": 4.4, "do": [["spark", Vector3(4.6, 0.5, 2.6)]]},
			{"doel": "t06_next", "t": 3.2, "do": [["hero", "Celebrate", 1.8], ["fly", Vector3(3.4, 2.2, 2.6), 1.2]]},
		]},
	# 2.7, start: the carver knows his own work.
	"l07_open": {"area": "crafts", "hero": Vector3(-2.2, 0.0, 3.0), "hero_turn": -0.8, "doel": Vector3(-0.9, 0.0, 3.5), "doel_turn": PI,
		"view": [Vector3(-0.6, 4.2, 14.0), Vector3(-1.6, 1.8, 0.0), 38.0],
		"props": {"wood": ["town_seal_wood", Vector3(-1.4, 0.0, 3.4), 0.8, 0.2]},
		"beats": [
			{"t": 1.7, "do": [["walk", Vector3(-4.0, 0.0, 2.4), 1.5], ["move", "wood", Vector3(-5.0, 0.0, 2.2), 1.5]]},
			{"who": "কাঠমিস্ত্রি চাচা", "says": "t07_know", "t": 5.6, "view": [Vector3(-3.4, 3.0, 9.4), Vector3(-5.6, 1.6, 0.0), 36.0], "do": [["person", "scribe", "talk"], ["spark", Vector3(-5.0, 0.6, 2.2)]]},
			{"doel": "t07_can", "t": 2.8, "do": [["hero", "Think", 1.8]]},
			{"who": "কাঠমিস্ত্রি চাচা", "says": "t07_yes", "t": 4.6, "do": [["person", "scribe", "talk"], ["hero", "Celebrate", 1.8]]},
		]},
	# 2.7, end: thanks; and then pots break next door (2.8).
	"l07_end": {"area": "crafts", "hide": ["town_vases"], "hero": Vector3(-4.0, 0.0, 2.4), "hero_turn": -0.6, "doel": Vector3(-2.8, 0.0, 3.0), "doel_turn": PI,
		"view": [Vector3(-3.4, 3.0, 9.4), Vector3(-5.4, 1.6, 0.0), 36.0],
		"props": {"a": ["town_vases", Vector3(1.6, 1.6, -0.6), 0.9, 0.2], "cat": ["town_box", Vector3(0, -30, 0), 1.0, 0.0]},
		"folk": [["cat", Vector3(3.3, 0.0, 1.6), "stay", {"face": -40, "size": 2.2, "clips": ["sit", "stretch"]}, true]],
		"beats": [
			{"who": "কাঠমিস্ত্রি চাচা", "says": "t07_thanks", "t": 5.0, "do": [["person", "scribe", "talk"], ["hero", "Celebrate", 2.4], ["sound", "coin"]]},
			{"t": 0.7, "view": [Vector3(0.8, 3.0, 9.4), Vector3(0.6, 1.0, -0.4), 38.0], "glide": 0.8, "do": [["move", "a", Vector3(1.6, 0.0, 0.2), 0.45]]},
			{"doel": "t07_crash", "t": 4.0, "do": [["sound", "impact"], ["fly", Vector3(-0.2, 0.0, 1.6), 1.2], ["hero", "Think", 2.4]]},
		]},
	# 2.8, start: the cat has run through the pots.
	"l08_open": {"area": "crafts", "hide": ["town_vases"], "hero": Vector3(0.6, 0.0, 2.6), "hero_turn": -0.5, "doel": Vector3(2.0, 0.0, 3.2), "doel_turn": PI,
		"view": [Vector3(0.6, 3.6, 12.0), Vector3(-0.4, 1.6, -0.6), 38.0],
		"props": {"a": ["town_vases", Vector3(-3.4, 0.0, 0.6), 0.9, 1.2]},
		"folk": [["cat", Vector3(2.6, 0.0, 1.0), "stay", {"face": 220, "size": 2.0, "clips": ["sit", "sit", "stretch"]}, true]],
		"beats": [
			{"who": "কুমোর চাচা", "says": "t08_oh", "t": 5.8, "view": [Vector3(-0.4, 3.0, 9.0), Vector3(-1.2, 1.5, -1.4), 38.0], "do": [["person", "craftsman", "look"], ["hero", "Think", 2.8]]},
			{"doel": "t08_help", "t": 4.0, "do": [["hero", "Celebrate", 1.8], ["fly", Vector3(-0.4, 1.4, 1.4), 1.0]]},
		]},
	# 2.8, end: water for the cat (no letter on its bowl, no question asked), and a golden seal in an old pot (2.9).
	"l08_end": {"area": "crafts", "hide": ["town_vases"], "hero": Vector3(-1.6, 0.0, 3.2), "hero_turn": 0.9, "doel": Vector3(-0.4, 0.0, 3.9), "doel_turn": 0.0,
		"view": [Vector3(0.6, 2.8, 9.4), Vector3(0.4, 1.0, 1.0), 36.0],
		"props": {"bowl": ["res://assets/premium/village/pot_clay.glb", Vector3(1.0, 0.0, 3.4), 0.62, 0.0], "drop": ["water_drop", Vector3(1.0, 1.6, 3.4), 1.6, 0.0, "hidden"], "seal": ["town_seal", Vector3(-1.2, 1.7, 0.4), 1.5, 0.2, "hidden"]},
		"folk": [["cat", Vector3(2.5, 0.0, 3.0), "stay", {"face": -80, "size": 2.2, "clips": ["sit", "stretch", "sit"]}, true]],
		"beats": [
			{"who": "কুমোর চাচা", "says": "t08_cat", "t": 4.4, "do": [["person", "craftsman", "talk"]]},
			{"doel": "t08_bowl", "t": 2.6, "touch": Vector3(1.0, 0.4, 3.4)},
			{"t": 0.9, "do": [["show", "drop"], ["move", "drop", Vector3(1.0, 0.25, 3.4), 0.7]]},
			{"doel": "t08_kind", "t": 3.6, "do": [["hide", "drop"], ["spark", Vector3(1.0, 0.4, 3.4)], ["sound", "sparkle"], ["hero", "Celebrate", 2.0]]},
			{"who": "কুমোর চাচা", "says": "t08_seal", "t": 4.8, "view": [Vector3(-0.6, 3.0, 9.0), Vector3(-1.2, 1.5, -0.4), 36.0], "do": [["show", "seal"], ["move", "seal", Vector3(-0.2, 1.1, 2.2), 1.2, 0.8], ["sound", "coin"], ["spark", Vector3(-0.2, 1.3, 2.2)], ["hero", "Think", 2.4]]},
		]},
	# 2.9, start: the seal maker has looked for this seal a long time.
	"l09_open": {"area": "crafts", "hero": Vector3(2.0, 0.0, 3.0), "hero_turn": 0.8, "doel": Vector3(3.2, 0.0, 3.6), "doel_turn": 0.0,
		"view": [Vector3(0.6, 4.2, 14.0), Vector3(1.6, 1.8, 0.0), 38.0],
		"props": {"seal": ["town_seal", Vector3(2.8, 0.9, 3.0), 1.3, 0.2]},
		"beats": [
			{"t": 1.6, "do": [["walk", Vector3(4.0, 0.0, 2.4), 1.5], ["move", "seal", Vector3(5.0, 1.0, 2.2), 1.5]]},
			{"who": "সিলমোহর চাচা", "says": "t09_know", "t": 5.0, "view": [Vector3(3.4, 3.0, 9.4), Vector3(5.6, 1.6, 0.0), 36.0], "do": [["person", "book_elder", "talk"], ["spark", Vector3(5.0, 1.2, 2.2)]]},
			{"doel": "t09_how", "t": 2.4, "do": [["hero", "Think", 1.8]]},
			{"who": "সিলমোহর চাচা", "says": "t09_first", "t": 5.4, "do": [["person", "book_elder", "talk"], ["hero", "Celebrate", 1.8]]},
		]},
	# 2.9, end: down the lane stands the gate of the garden (2.10).
	"l09_end": {"area": "crafts", "hero": Vector3(3.6, 0.0, 2.6), "hero_turn": 0.6, "doel": Vector3(2.4, 0.0, 3.2), "doel_turn": 0.0,
		"view": [Vector3(3.4, 3.0, 9.4), Vector3(5.4, 1.6, 0.0), 36.0],
		"beats": [
			{"who": "সিলমোহর চাচা", "says": "t09_gate", "t": 5.4, "do": [["person", "book_elder", "wave"], ["hero", "Celebrate", 2.0]]},
			{"doel": "t09_go", "t": 4.4, "view": [Vector3(1.6, 3.6, 10.4), Vector3(1.8, 1.8, -8.0), 40.0], "glide": 2.0, "do": [["fly", Vector3(1.9, 1.6, -2.0), 1.6], ["walk", Vector3(1.6, 0.0, -2.6), 3.4], ["sound", "open"]]},
		]},
	# 2.10, start: the garden is dry, the wheel stands still.
	"l10_open": {"area": "garden", "garden": 0, "hero": Vector3(0.4, 0.0, 6.4), "hero_turn": PI, "doel": Vector3(1.8, 0.0, 6.0), "doel_turn": PI,
		"view": [Vector3(0.4, 4.6, 16.0), Vector3(0.0, 1.8, 0.0), 40.0],
		"beats": [
			{"doel": "t10_dry", "t": 5.2, "do": [["walk", Vector3(2.8, 0.0, 2.6), 3.2], ["fly", Vector3(1.4, 0.0, 2.8), 1.8]]},
			{"who": "আবিষ্কারক চাচা", "says": "t10_why", "t": 5.6, "view": [Vector3(4.6, 3.2, 9.6), Vector3(6.4, 1.6, -2.0), 38.0], "do": [["person", "scribe", "talk"], ["hero", "Think", 2.8]]},
			{"doel": "t10_can", "t": 4.0, "do": [["hero", "Celebrate", 1.8]]},
		]},
	# 2.10, end: green again; only the fountain is still (2.11).
	"l10_end": {"area": "garden", "garden": 1, "hero": Vector3(2.8, 0.0, 2.6), "hero_turn": -0.4, "doel": Vector3(1.4, 0.0, 3.0), "doel_turn": PI,
		"view": [Vector3(-1.0, 4.4, 15.0), Vector3(-2.0, 1.8, 0.0), 40.0],
		"beats": [
			{"who": "আবিষ্কারক চাচা", "says": "t10_thanks", "t": 5.0, "do": [["person", "scribe", "wave"], ["hero", "Celebrate", 2.6], ["sound", "coin"]]},
			{"doel": "t10_fountain", "t": 5.4, "view": [Vector3(0.6, 3.6, 8.6), Vector3(0.0, 1.0, -3.6), 38.0], "do": [["fly", Vector3(0.6, 1.0, -0.6), 1.6], ["walk", Vector3(1.8, 0.0, 1.0), 1.6], ["spark", Vector3(0.0, 0.9, -2.4)]]},
			{"t": 0.6, "do": [["spark", Vector3(-0.8, 0.9, -2.8)]]},
		]},
	"l11_open": {"area": "garden", "garden": 1, "hero": Vector3(2.8, 0.0, 2.6), "hero_turn": -0.4, "doel": Vector3(1.4, 0.0, 3.0), "doel_turn": PI,
		"view": [Vector3(-1.0, 4.4, 15.0), Vector3(-1.0, 1.8, 0.0), 40.0],
		"beats": [
			{"doel": "t11_deep", "t": 4.6, "view": [Vector3(0.6, 3.8, 8.8), Vector3(0.0, 0.9, -3.6), 38.0], "do": [["fly", Vector3(1.6, 1.0, -0.4), 1.6], ["walk", Vector3(2.6, 0.0, 0.6), 1.8], ["spark", Vector3(0.0, 0.9, -2.4)]]},
			{"who": "আবিষ্কারক চাচা", "says": "t11_storm", "t": 5.0, "do": [["spark", Vector3(-1.4, 0.9, -2.6)], ["person", "scribe", "talk"], ["hero", "Think", 2.4]]},
			{"doel": "t11_boat", "t": 4.0, "do": [["hero", "Celebrate", 1.8], ["spark", Vector3(1.0, 0.9, -2.4)]]},
		]},
	"l11_end": {"area": "garden", "garden": 2, "hero": Vector3(3.1, 0.0, 1.4), "hero_turn": -0.5, "doel": Vector3(-3.2, 0.0, 1.4), "doel_turn": 0.0,
		"view": [Vector3(0.4, 4.4, 14.4), Vector3(0.0, 1.8, 0.0), 40.0],
		"props": {"box": ["town_box", Vector3(0.0, 0.1, -1.7), 0.9, 0.0, "hidden"], "open": ["town_box_open", Vector3(0.0, 0.0, 1.6), 0.9, 0.0, "hidden"], "gear_a": ["town_gear", Vector3(-0.4, 0.7, 1.6), 0.42, 0.0, "hidden"], "gear_b": ["town_gear", Vector3(0.4, 0.7, 1.7), 0.34, 0.0, "hidden"]},
		"beats": [
			{"who": "আবিষ্কারক চাচা", "says": "t11_thanks", "t": 5.0, "do": [["person", "scribe", "wave"], ["hero", "Celebrate", 2.6], ["sound", "coin"]]},
			{"t": 1.9, "view": [Vector3(0.4, 3.4, 9.0), Vector3(0.0, 1.0, 0.0), 38.0], "do": [["show", "box"], ["spark", Vector3(0.0, 1.0, -1.7)], ["move", "box", Vector3(0.0, 0.0, 1.6), 1.6, 1.6], ["hero", "Think", 1.6]]},
			{"doel": "t11_box", "t": 4.4, "do": [["hide", "box"], ["show", "open"], ["show", "gear_a"], ["show", "gear_b"], ["move", "gear_a", Vector3(-0.6, 1.5, 1.8), 1.0], ["move", "gear_b", Vector3(0.6, 1.75, 1.8), 1.2], ["fly", Vector3(-1.9, 0.0, 2.6), 1.2], ["sound", "open"], ["spark", Vector3(0.0, 1.2, 1.7)]]},
			{"who": "আবিষ্কারক চাচা", "says": "t11_gears", "t": 5.4, "do": [["person", "scribe", "talk"], ["hero", "Celebrate", 2.2], ["turn", "gear_a", 3.0, 3.0], ["turn", "gear_b", -3.0, 3.0]]},
		]},
	"l12_open": {"area": "workshop", "garden": 2, "hero": Vector3(-7.4, 0.0, 0.0), "hero_turn": 1.2, "doel": Vector3(-6.4, 0.0, 2.4), "doel_turn": 0.0,
		"view": [Vector3(-0.6, 4.0, 13.4), Vector3(-0.8, 2.9, 0.0), 40.0],
		"props": {"lamp": ["town_starlamp", Vector3(0.2, 0.0, -1.2), 1.0, 0.0]},
		"beats": [
			{"who": "আবিষ্কারক চাচা", "says": "t12_room", "t": 5.0, "do": [["walk", Vector3(-4.7, 0.0, 1.5), 2.4], ["fly", Vector3(-1.6, 0.0, 2.4), 2.0], ["person", "scribe", "wave"]]},
			{"who": "আবিষ্কারক চাচা", "says": "t12_machine", "t": 6.4, "view": [Vector3(1.4, 3.2, 8.2), Vector3(1.6, 1.8, -2.4), 38.0], "do": [["person", "scribe", "talk"], ["spark", Vector3(0.2, 1.4, -1.2)]]},
			{"doel": "t12_we", "t": 4.2, "view": [Vector3(-1.0, 3.6, 11.4), Vector3(-1.2, 2.2, 0.0), 38.0], "do": [["hero", "Celebrate", 2.0], ["bird", "WingCelebrate", 1.4]]},
		]},
	"l12_end": {"area": "workshop", "garden": 3, "hero": Vector3(-0.9, 0.0, 1.6), "hero_turn": 0.3, "doel": Vector3(-2.6, 0.0, 2.4), "doel_turn": 0.0,
		"view": [Vector3(0.0, 3.8, 12.4), Vector3(0.0, 2.4, 0.0), 40.0],
		"props": {"lamp": ["town_starlamp", Vector3(1.0, 0.0, 0.4), 1.0, 0.0]},
		"beats": [
			{"who": "আবিষ্কারক চাচা", "says": "t12_thanks", "t": 5.2, "do": [["person", "scribe", "wave"], ["hero", "Celebrate", 2.6], ["sound", "coin"], ["spark", Vector3(3.0, 2.6, -2.6)]]},
			{"doel": "t12_gift", "t": 4.2, "view": [Vector3(0.2, 2.8, 7.8), Vector3(0.0, 1.3, 0.6), 38.0], "do": [["move", "lamp", Vector3(0.6, 0.0, 1.9), 1.2, 0.5], ["bird", "WingCelebrate", 1.4], ["spark", Vector3(0.6, 1.6, 1.9)], ["sound", "sparkle"]]},
		]},
	"l13_open": {"area": "stars", "hero": Vector3(-5.3, -5.8, 8.3), "hero_turn": 0.4, "doel": Vector3(-4.5, -5.8, 8.6), "doel_turn": 0.0,
		"view": [Vector3(-4.2, 1.0, 18.0), Vector3(-4.6, -1.8, 7.0), 40.0],
		"props": {"lift": ["town_lift", Vector3(-5.0, -6.0, 8.3), 1.0, 0.0]},
		"beats": [
			{"doel": "t13_up", "t": 5.4, "view": [Vector3(-3.4, 4.4, 16.6), Vector3(-3.6, 1.6, 2.0), 40.0], "glide": 4.6, "do": [["board", "lift", ["hero", "bird"]], ["move", "lift", Vector3(-5.0, -0.2, 8.3), 4.6], ["sound", "open"]]},
			{"who": "তারা চাচা", "says": "t13_wind", "t": 5.4, "view": [Vector3(-1.4, 3.6, 9.2), Vector3(-5.0, 1.7, -1.0), 42.0], "do": [["person", "scribe", "look"], ["walk", Vector3(1.6, 0.2, -7.0), 2.4], ["fly", Vector3(3.2, 0.2, -5.6), 2.0], ["spark", Vector3(-6.4, 1.8, -0.6)], ["spark", Vector3(-4.6, 3.4, -0.6)]]},
			{"who": "তারা চাচা", "says": "t13_tube", "t": 5.0, "do": [["person", "scribe", "talk"], ["hero", "Celebrate", 2.2]]},
		]},
	"l13_end": {"area": "stars", "hero": Vector3(-1.2, 0.0, 3.0), "hero_turn": 0.2, "doel": Vector3(0.6, 0.0, 3.8), "doel_turn": PI,
		"view": [Vector3(-1.6, 4.0, 13.4), Vector3(-2.4, 2.0, 0.0), 40.0],
		"props": {"tube": ["town_skytube", Vector3(-3.4, 0.0, 2.6), 1.15, 0.4]},
		"beats": [
			{"who": "তারা চাচা", "says": "t13_thanks", "t": 5.2, "do": [["person", "scribe", "wave"], ["hero", "Celebrate", 2.6], ["sound", "coin"], ["spark", Vector3(-3.4, 1.8, 2.8)]]},
			{"doel": "t13_blink", "t": 5.0, "view": [Vector3(0.0, 3.0, 13.0), Vector3(1.0, 7.4, -10.0), 44.0], "do": [["hero", "Think", 2.6], ["spark", Vector3(-1.6, 7.6, -3.0)], ["spark", Vector3(2.4, 8.4, -3.0)], ["sound", "sparkle"]]},
		]},
	"l14_open": {"area": "stars", "hero": Vector3(-4.6, 0.0, 2.6), "hero_turn": 0.6, "doel": Vector3(-3.2, 0.0, 3.2), "doel_turn": 0.0,
		"view": [Vector3(-3.4, 3.8, 12.4), Vector3(-4.4, 1.9, 0.0), 40.0],
		"beats": [
			{"who": "তারা চাচা", "says": "t14_model", "t": 5.2, "do": [["person", "scribe", "talk"], ["spark", Vector3(-2.55, 2.4, -0.8)], ["spark", Vector3(-6.4, 1.8, -0.4)], ["sound", "sparkle"], ["hero", "Think", 2.6]]},
			{"who": "তারা চাচা", "says": "t14_two", "t": 4.8, "view": [Vector3(-2.4, 3.2, 8.6), Vector3(-3.4, 1.8, -1.6), 38.0], "do": [["spark", Vector3(-2.2, 1.6, -0.8)], ["spark", Vector3(-3.0, 2.2, -0.8)]]},
			{"doel": "t14_go", "t": 3.0, "do": [["hero", "Celebrate", 2.0], ["bird", "WingCelebrate", 1.4]]},
		]},
	"l14_end": {"area": "stars", "hero": Vector3(-3.6, 0.0, 3.0), "hero_turn": 2.7, "doel": Vector3(-2.2, 0.0, 3.6), "doel_turn": 0.0,
		"view": [Vector3(-4.0, 3.8, 13.0), Vector3(-2.6, 2.2, 0.0), 40.0],
		"beats": [
			{"doel": "t14_clear", "t": 4.8, "view": [Vector3(-6.0, 3.0, 12.4), Vector3(13.0, 6.4, -36.0), 32.0], "do": [["fly", Vector3(-1.2, 1.6, 1.6), 1.6], ["hero", "Celebrate", 2.2], ["sound", "sparkle"]]},
			{"who": "তারা চাচা", "says": "t14_moon", "t": 5.6, "view": [Vector3(-6.0, 3.4, 10.0), Vector3(16.4, 8.0, -36.0), 17.0]},
		]},
	"l15_open": {"area": "stars", "hero": Vector3(-1.4, 0.0, 3.4), "hero_turn": 0.4, "doel": Vector3(0.2, 0.0, 4.0), "doel_turn": 0.0,
		"view": [Vector3(-1.0, 3.8, 13.0), Vector3(-0.6, 2.0, 0.0), 40.0],
		"props": {"moon": ["town_moonball", Vector3(1.9, 0.0, 1.2), 1.7, -0.2], "car": ["town_rover", Vector3(-3.6, 0.0, 2.8), 0.9, 0.6]},
		"beats": [
			{"doel": "t15_why", "t": 4.4, "view": [Vector3(0.0, 3.2, 9.6), Vector3(0.6, 1.8, 0.0), 38.0], "do": [["fly", Vector3(0.7, 0.6, 2.6), 1.4], ["hero", "Think", 2.4], ["spark", Vector3(1.9, 2.6, 2.6)]]},
			{"who": "তারা চাচা", "says": "t15_model", "t": 6.2, "view": [Vector3(-3.4, 3.2, 10.0), Vector3(-3.4, 1.4, 0.0), 38.0], "do": [["person", "scribe", "talk"], ["move", "car", Vector3(-2.7, 0.0, 4.2), 1.8]]},
			{"doel": "t15_drive", "t": 4.2, "do": [["fly", Vector3(-2.7, 0.9, 4.2), 1.3], ["hero", "Celebrate", 2.0]]},
		]},
	"l15_end": {"area": "stars", "hero": Vector3(-1.6, 0.0, 3.2), "hero_turn": 0.5, "doel": Vector3(-3.0, 0.0, 3.8), "doel_turn": 0.0,
		"view": [Vector3(-0.6, 3.8, 13.0), Vector3(-0.6, 2.0, 0.0), 40.0],
		"props": {"moon": ["town_moonball", Vector3(1.6, 0.0, 1.4), 1.7, -0.2, "bright"], "car": ["town_rover", Vector3(-3.7, 0.0, 2.6), 0.9, 0.6]},
		"beats": [
			{"who": "তারা চাচা", "says": "t15_thanks", "t": 5.2, "do": [["person", "scribe", "wave"], ["hero", "Celebrate", 2.6], ["sound", "coin"], ["spark", Vector3(1.6, 2.4, 2.8)]]},
			{"doel": "t15_sign", "t": 5.6, "view": [Vector3(0.4, 3.2, 9.4), Vector3(1.0, 2.0, 0.0), 38.0], "do": [["fly", Vector3(0.2, 0.6, 3.4), 1.4], ["hero", "Think", 2.6], ["glyph", "ء", Vector2(610, 350), 120.0], ["sound", "sparkle"]]},
		]},
}
