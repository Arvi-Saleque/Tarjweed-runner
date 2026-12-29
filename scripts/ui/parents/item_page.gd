extends "res://scripts/ui/parents/parent_page.gd"
## One letter, shape or word in full: heard and seen, with help, mixed up with, when it
## comes back. The game never says how a child pronounces: that mark is the
## grown-up's own, made by ear.

var id: String = ""


func setup(item: String) -> Control:
	id = item
	name = "ItemPage"
	box = Vector2(1060, 640)
	title = Report.name_of(item) if not item.begins_with("wd_") else "শব্দ"
	return self


func _fill() -> void:
	var card: Button = ItemCard.new().setup(id, Vector2(330, 330), "ছুঁয়ে শুনুন")
	card.position = Vector2(50, 70)
	panel.add_child(card)
	var state := Report.status(id)
	var sign := mark(state, 40.0)
	sign.position = Vector2(430, 84)
	panel.add_child(sign)
	var word := words(str(Report.STATUS_NAMES[state]), 42, Rect2(484, 72, 530, 64))
	word.name = "Status"
	panel.add_child(word)
	var y := 152.0
	for line in lines():
		panel.add_child(words(line, 32, Rect2(430, y, 590, 48), SOFT))
		y += 52.0
	panel.add_child(words("শিশু মুখে কেমন বলে? কানে শুনে আপনি চিহ্ন দিন:", 32, Rect2(56, 438, 950, 50), BROWN))
	var marks: Control = Kit.Segments.new().setup(950, ["none", "ok", "practice"], Mastery.PRON_NAMES.values(), Mastery.pron(id) if not Mastery.pron(id).is_empty() else "none", 88.0, 36)
	marks.name = "Pron"
	marks.position = Vector2(55, 498)
	marks.connect("picked", func(picked: String) -> void:
		AudioManager.play_ui_sound(AudioManager.ui_switch)
		Mastery.set_pron(id, "" if picked == "none" else picked))
	panel.add_child(marks)


func lines() -> Array[String]:
	var out: Array[String] = []
	if Mastery.attempts(id) == 0:
		out.append("এটা নিয়ে শিশু এখনো খেলেনি।")
		return out
	var rec := Mastery.get_record(id)
	for one: Array in [["শুনে চেনা", "ar", "aw"], ["দেখে চেনা", "vr", "vw"]]:
		var right := int(rec.get(one[1], 0))
		var wrong := int(rec.get(one[2], 0))
		if right + wrong > 0:
			out.append(Lang.f("%s: ঠিক %s, ভুল %s", [one[0], KidUI.bn(right), KidUI.bn(wrong)]))
	var alone := Mastery.alone_and_helped(id)
	if alone.x + alone.y > 0:
		out.append(Lang.f("নিজে নিজে ঠিক %s, সাহায্য নিয়ে %s", [KidUI.bn(alone.x), KidUI.bn(alone.y)]))
	var other := Mastery.top_confusion(id)
	if not other.is_empty():
		out.append(Lang.f("গুলিয়ে ফেলে: %s", Report.name_of(other)))
	if not (rec.get("recent", []) as Array).is_empty():
		var days := int(rec.get("due", 0)) - Mastery.today()
		out.append(Lang.f("আবার ঝালাই: %s", ("আজ" if days <= 0 else Lang.f("%s দিন পরে", KidUI.bn(days)))))
	return out
