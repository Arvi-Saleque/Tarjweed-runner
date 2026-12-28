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
}
