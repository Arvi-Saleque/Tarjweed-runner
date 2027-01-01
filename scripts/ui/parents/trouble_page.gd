extends "res://scripts/ui/parents/parent_page.gd"
## "ভুল ও পরামর্শ": what is missed most, what is taken for what, whether hearing or seeing is
## harder, and what a parent can do about it. Every number is an answer the child gave.

const CARD := Vector2(140, 142)


func _init() -> void:
	box = Vector2(1500, 776)
	title = "ভুল ও পরামর্শ"
	name = "TroublePage"


func _fill() -> void:
	var missed := Report.most_missed(5)
	var a := block(Rect2(40, 62, 770, 244), "যেগুলোয় বেশি ভুল হয়েছে", "i_pencil")
	a.name = "Missed"
	_cards(a, missed.map(func(row: Dictionary) -> Array: return [row["id"], Lang.f("ভুল %s, ঠিক %s", [KidUI.bn(row["wrong"]), KidUI.bn(row["right"])])]), "এখনো কোনো ভুল জমেনি।")
	panel.add_child(a)

	var b := block(Rect2(40, 320, 770, 212), "যেগুলো গুলিয়ে ফেলে", "i_family")
	b.name = "Mixed"
	var pairs := Report.mixed_pairs(3)
	if pairs.is_empty():
		b.add_child(words("কোনো দুটি হরফ বারবার গুলিয়ে ফেলছে না।", 32, Rect2(30, 82, 710, 90), SOFT, true, true))
	for i in pairs.size():
		var pair := pairs[i]
		var left := 18.0 + 250.0 * float(i)
		for k in 2:
			var card: Button = ItemCard.new().setup(str(pair["a"] if k == 0 else pair["b"]), Vector2(100, 96), "", "", false)
			card.position = Vector2(left + 10.0 + 122.0 * float(1 - k), 66)
			card.pressed.connect(func() -> void: ListenManager.play_letter_sound(str(card.get("id")), true))
			b.add_child(card)
		b.add_child(words(Lang.f("%s বার", KidUI.bn(int(pair["times"]))), 24, Rect2(left + 10.0, 172, 222, 34), BROWN, false))
	panel.add_child(b)

	var c := block(Rect2(40, 542, 770, 188), "শুনে আর দেখে", "i_sound")
	c.name = "Senses"
	var both := Report.ear_and_eye()
	_bar(c, 72.0, "শুনে চেনা", both["ear"])
	_bar(c, 124.0, "দেখে চেনা", both["eye"])
	panel.add_child(c)

	var right := 830.0
	var top := 62.0
	var missed_words := Report.most_missed(3, true)
	if not missed_words.is_empty():
		var d := block(Rect2(right, 62, 630, 214), "যেসব শব্দে ভুল হয়েছে", "i_book")
		d.name = "Words"
		for card in line_of_cards(missed_words, Rect2(18, 76, 594, 120), Vector2(190, 122), 12.0, func(row: Dictionary) -> Control:
				return ItemCard.new().setup(str(row["id"]), Vector2(190, 122), Lang.f("ভুল %s, ঠিক %s", [KidUI.bn(row["wrong"]), KidUI.bn(row["right"])]))):
			d.add_child(card)
		panel.add_child(d)
		top = 292.0
	var e := block(Rect2(right, top, 630, 730.0 - top), "আপনি যা করতে পারেন", "s_heart")
	e.name = "Advice"
	e.get_child(1).modulate = Kit.CORAL
	var y := 78.0
	for tip in Report.advice(2 if top > 100.0 else 3):
		e.add_child(Kit.pic(str(tip["icon"]), Vector2(64, 64), Vector2(18, y + 14)))
		var text := str(tip["text"])
		var tall := 46.0 * ceilf(Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 29).x / 480.0) + 14.0
		var line := words(text, 29, Rect2(98, y, 512, tall), Kit.INK, true, true)
		line.name = "Tip"
		e.add_child(line)
		y += tall + 14.0
	panel.add_child(e)


func _cards(into: Control, rows: Array, none: String) -> void:
	if rows.is_empty():
		into.add_child(words(none, 32, Rect2(30, 90, 710, 60), SOFT))
		return
	for card in line_of_cards(rows, Rect2(18, 78, 734, CARD.y), CARD, 8.0, func(row: Array) -> Control:
			return ItemCard.new().setup(str(row[0]), CARD, str(row[1]))):
		into.add_child(card)


func _bar(into: Control, y: float, text: String, n: Vector2i) -> void:
	into.add_child(words(text, 30, Rect2(30, y, 180, 46)))
	var all := n.x + n.y
	if all == 0:
		into.add_child(words("এখনো খেলা হয়নি", 28, Rect2(210, y, 500, 46), SOFT))
		return
	into.add_child(Kit.patch("groove", Vector2(270, 32), Vector2(210, y + 7)))
	var share := float(n.x) / float(all)
	into.add_child(Kit.patch("fill", Vector2(maxf(30.0, 260.0 * share), 22), Vector2(215, y + 12)))
	into.add_child(words(Lang.f("%s বারে %s বার ঠিক", [KidUI.bn(all), KidUI.bn(n.x)]), 25, Rect2(490, y, 272, 46), BROWN))
