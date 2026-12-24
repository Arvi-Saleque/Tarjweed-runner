extends "res://scripts/ui/kit/popup.gd"
## CreditsPopup - "কৃতজ্ঞতা": who made the things this game was built from.
## CC BY 3.0 and MIT ask for these names inside the app; the full list with
## links is in CREDITS.md. A new CC BY asset gets its name here.

const PARTS: Array = [
	["প্রাণী, জিনিস আর বাহনের মডেল (বদলে নেওয়া)", "Duck, Duckling, Hen, Rooster, Baby chick, Goat, Cat, Great egret, Sparrow, Seagull, Flying gull, Mule Deer, Squirrel monkey, Crab, Butterfly, Fish, Basket, Walking stick, Truck, Tire, Steering wheel, Bicycle, Canoe, Paddle, Airplane, Ceiling fan, Goldfish, Piranha, Trout: Poly by Google, poly.pizza, CC BY 3.0 (creativecommons.org/licenses/by/3.0)। Book Stack: Danni Bittman, Lotus: Nadja Haldimann, Jewel: Zsky, poly.pizza, CC BY 3.0।"],
	["আরও মডেল আর ছবি", "Quaternius, Kenney (kenney.nl), CreativeTrio: CC0।"],
	["প্রকৃতির শব্দ", "Yellowstone National Park Sound Library (National Park Service), Kenney: CC0 / public domain।"],
	["হরফের আওয়াজ", "arabic-alphabet-audio, Copyright (c) 2025 razunatmohammed88-cyber, MIT License।"],
	["লেখার হরফ", "Baloo Da 2, Noto Naskh Arabic, Noto Sans Bengali, Fredoka, Atkinson Hyperlegible: SIL Open Font License 1.1।"],
	["গেম ইঞ্জিন", "Godot Engine, Copyright (c) 2014-present Godot Engine contributors, MIT License (godotengine.org/license)।"],
]


func _init() -> void:
	box = Vector2(1180, 720)
	title = "কৃতজ্ঞতা"
	name = "Credits"


func _fill() -> void:
	var thanks := Kit.label("যাঁদের কাজ দিয়ে এই গেম বানানো, সবাইকে ধন্যবাদ!", 38)
	thanks.position = Vector2(50, 60)
	thanks.size = Vector2(box.x - 100, 64)
	panel.add_child(thanks)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(56, 134)
	scroll.size = Vector2(box.x - 112, box.y - 192)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var list := VBoxContainer.new()
	list.custom_minimum_size.x = scroll.size.x - 20.0
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	for part: Array in PARTS:
		for i in 2:
			var line := KidUI.make_label(str(part[i]), 32 if i == 0 else 24, Kit.GREEN if i == 0 else Color("3C5A4E"))
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.custom_minimum_size.x = scroll.size.x - 24.0
			list.add_child(line)
