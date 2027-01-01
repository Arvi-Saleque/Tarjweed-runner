extends "res://scripts/ui/parents/parent_page.gd"
## "যত্ন আর পরামর্শ": at most four things that want a little care, each with its real letters to touch and hear, from what one knows it, and what a parent can do about it today. Nothing is said from one mistake
## (ParentFacts.attention). Below: what is taken for what and every number, for whoever wants to see more (TroublePage).

const Facts = preload("res://scripts/learning/parent_facts.gd")
const TroublePage = preload("res://scripts/ui/parents/trouble_page.gd")


func _init() -> void:
	box = Vector2(1500, 776)
	title = "যত্ন আর পরামর্শ"
	name = "CarePage"


func _fill() -> void:
	var those := Facts.attention(4)
	if those.is_empty():
		var big_heart := Kit.pic("s_heart", Vector2(130, 130), Vector2(box.x * 0.5 - 65.0, 150))
		big_heart.modulate = Kit.CORAL
		panel.add_child(big_heart)
		var fine := words("এখন আলাদা করে যত্ন লাগছে, এমন কিছু দেখা যাচ্ছে না।", 42, Rect2(60, 300, box.x - 120.0, 70), Kit.INK, false)
		fine.name = "Nothing"
		panel.add_child(fine)
		panel.add_child(words("কিছু বলার মতো যথেষ্ট উত্তর জমলে এখানে আসবে। একটা-দুটো ভুল থেকে কিছু বলা হয় না।", 30, Rect2(60, 374, box.x - 120.0, 56), SOFT, false))
	var tall := 148.0
	for i in those.size():
		var one := those[i]
		var row := Control.new()
		row.name = "Care_%d" % i
		row.position = Vector2(40, 54.0 + (tall + 8.0) * i)
		row.size = Vector2(box.x - 80.0, tall)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(Kit.patch("row", row.size + Vector2(14, 12), Vector2(-7, -4)))
		var items: Array = one["items"]
		var x := 22.0
		if items.is_empty():
			row.add_child(Kit.pic(str(one["icon"]), Vector2(100, 100), Vector2(142, 24)))
		for k in mini(3, items.size()):
			var id: String = items[k]
			var note := Lang.f("%s নম্বর", KidUI.bn(int(one["spots"][k]) + 1)) if one.has("spots") else ""
			var card: Button = ItemCard.new().setup(id, Vector2(118, 126), note, "", false)
			card.position = Vector2(x + 126.0 * (mini(3, items.size()) - 1 - k), 11)      # (the first at the right)
			card.pressed.connect(func() -> void: ListenManager.play_letter_sound(id, true))
			row.add_child(card)
		var text := words(str(one["text"]), 34, Rect2(424, 6, 980, 54))
		text.name = "Text"
		row.add_child(text)
		var why := words(str(one["why"]), 25, Rect2(424, 54, 980, 40), BROWN)
		why.name = "WhyText"
		row.add_child(why)
		var heart := Kit.pic("s_heart", Vector2(36, 36), Vector2(424, 98))
		heart.modulate = Kit.CORAL
		row.add_child(heart)
		var help := words(str(one["help"]), 27, Rect2(470, 92, 940, 48), Kit.GREEN)
		help.name = "Help"
		row.add_child(help)
		panel.add_child(row)
	var more: Button = Kit.PressButton.new()
	more.name = "More"
	more.size = Vector2(560, 62)
	more.position = Vector2((box.x - 560.0) * 0.5, 688)
	var face := more.get("face") as Control
	more.add_child(face)
	face.add_child(Kit.patch("pill_cream", more.size + Vector2(12, 12), Vector2(-6, -4)))
	var word := Kit.label("কোথায় কতবার ভুল, সব সংখ্যা দেখুন", 28)
	word.size = more.size - Vector2(0, 6)
	face.add_child(word)
	more.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_open)
		over(TroublePage.new()))
	panel.add_child(more)
