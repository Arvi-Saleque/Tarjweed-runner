extends "res://scripts/ui/kit/popup.gd"
## WipePopup - "কী মুছবেন?" (behind the sum, before the last question): only what was learned, or the whole adventure. What stays is said beside what goes.

signal chosen(only_learning: bool)

const CHOICES := [
	["Learning", "i_book2", "শুধু শেখার হিসাব", "যাবে: কোন হরফ কতটা পাকা, রিভিশনের দিন, খেলার হিসাব।\nথাকবে: লেভেল, তারা, গ্রাম, সনদ, নিজের বানানো সব।"],
	["Everything", "i_map", "পুরো অভিযান, শুরু থেকে", "যাবে: লেভেল, তারা, পুরস্কার, সনদ, নিজের বই, পাল, চাবি, শেখার হিসাবও।\nথাকবে: নাম, হিরো আর সব সেটিংস।"],
]


func _init() -> void:
	box = Vector2(1240, 560)
	title = "কী মুছবেন?"
	name = "WipePopup"


func _fill() -> void:
	for i in CHOICES.size():
		var info: Array = CHOICES[i]
		var card: Button = Kit.PressButton.new()
		card.name = info[0]
		card.size = Vector2(570, 330)
		card.position = Vector2(40.0 + 590.0 * i, 70)
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("row", card.size + Vector2(14, 12), Vector2(-7, -4)))
		face.add_child(Kit.pic(info[1], Vector2(84, 84), Vector2(26, 24)))
		var head := Kit.label(info[2], 40)
		head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		head.position = Vector2(126, 30)
		head.size = Vector2(430, 70)
		face.add_child(head)
		var text := Kit.label(info[3], 28, Color("4C6A5E"))
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.add_theme_constant_override("line_spacing", -10)
		text.position = Vector2(30, 118)
		text.custom_minimum_size = Vector2(510, 200)
		text.set_deferred("size", Vector2(510, 200))
		face.add_child(text)
		card.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			chosen.emit(i == 0)
			close())
		panel.add_child(card)
	var note := Kit.label("মোছার আগে সব এই ফোনে রাখা হয়। ভুল হলে “অগ্রগতি ফেরান” দিয়ে ফেরানো যায়।", 28, Color("8A5A10"))
	note.position = Vector2(40, 428)
	note.size = Vector2(box.x - 80.0, 60)
	panel.add_child(note)
