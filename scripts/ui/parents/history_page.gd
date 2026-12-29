extends "res://scripts/ui/parents/parent_page.gd"
## "এই সপ্তাহ": minutes of real play on the last seven days (learning in front of all play), beside the seven before where there is a book of them, how much was right alone, what was looked at again, what goes
## better now and what wants more care. What is not known yet is said to be not known; from few answers nothing is concluded.

const Facts = preload("res://scripts/learning/parent_facts.gd")
const DAY_NAMES := ["বৃহঃ", "শুক্র", "শনি", "রবি", "সোম", "মঙ্গল", "বুধ"]   # day 0 (1 January 1970) was a Thursday


func _init() -> void:
	box = Vector2(1360, 770)
	title = "এই সপ্তাহ"
	name = "HistoryPage"


static func minutes(seconds: int) -> String:
	if seconds > 0 and seconds < 60:
		return "১ মিনিটের কম"
	return Lang.f("%s মিনিট", KidUI.bn(int(roundf(float(seconds) / 60.0))))


static func trend_text(today: int) -> String:
	match PlayLog.trend(today):
		"better":
			return "আগের ৭ দিনের চেয়ে এই ৭ দিনে বেশি উত্তর ঠিক হয়েছে।"
		"same":
			return "আগের ৭ দিনের মতোই ভালো চলছে।"
		"harder":
			return "এই ৭ দিনে একটু বেশি ভুল হয়েছে। নতুন কঠিন পাঠে এমন হয়, ঝালাই করালে ঠিক হয়ে যাবে।"
	return "আগের চেয়ে ভালো হচ্ছে কি না, আরও কয়েক দিন খেললে বলা যাবে।"


func _fill() -> void:
	var now := Facts.week()
	var week: Array = now["rows"]
	var before := Lang.f("আগের ৭ দিনে %s", minutes(int(now["before_sec"]))) if int(now["known"]) >= 14 else "আগের সপ্তাহের হিসাব নেই"
	var share := Lang.f("%s বারে %s বার", [KidUI.bn(int(now["all"])), KidUI.bn(int(now["right"]))]) if int(now["all"]) > 0 else "এখনো উত্তর নেই"
	var facts := [["i_clock", "আজ খেলেছে", minutes(int(week[6]["all"])), Lang.f("শেখায় %s", minutes(int(week[6]["sec"])))], ["i_chart", "গত ৭ দিনে", minutes(int(now["sec"])), before],
		["star", "খেলেছে কত দিন", Lang.f("৭ দিনের %s দিন", KidUI.bn(int(now["days"]))), "রোজ অল্প করে খেলাই ভালো"], ["i_pencil", "নিজে নিজে ঠিক", share, "প্রথম ছোঁয়ায়, সাহায্য ছাড়া"]]
	for i in facts.size():
		var at := Vector2(34.0 + 325.0 * float(i), 58)
		panel.add_child(Kit.patch("row", Vector2(326, 150), at - Vector2(5, 4)))
		panel.add_child(Kit.pic(str(facts[i][0]), Vector2(58, 58), at + Vector2(12, 12)))
		panel.add_child(words(str(facts[i][1]), 26, Rect2(at + Vector2(78, 10), Vector2(236, 40)), SOFT))
		var value := words(str(facts[i][2]), 34, Rect2(at + Vector2(14, 54), Vector2(300, 52)), Kit.INK, false)
		value.name = "Fact_%d" % i
		panel.add_child(value)
		panel.add_child(words(str(facts[i][3]), 21, Rect2(at + Vector2(10, 104), Vector2(304, 34)), BROWN, false))
	var most := 600
	for row: Dictionary in week:
		most = maxi(most, int(row["all"]))
	var chart := Control.new()
	chart.name = "Chart"
	chart.position = Vector2(40, 222)
	chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(chart)
	const HIGH := 150.0
	for i in 7:
		var x := 6.0 + 116.0 * float(i)
		var sec := int(week[i]["all"])
		var on := i == 6
		var top := 40.0 + HIGH - maxf(HIGH * float(sec) / float(most), 6.0)
		if sec > 0:
			for part: Array in [[sec, Color("BFE0CD")], [int(week[i]["sec"]), Kit.GREEN if on else Color("6DB58E")]]:      # (all play, and in front of it the learning)
				if int(part[0]) <= 0:
					continue
				var tall := maxf(HIGH * float(part[0]) / float(most), 6.0)
				var bar := Panel.new()
				var paint := StyleBoxFlat.new()
				paint.bg_color = part[1]
				paint.corner_radius_top_left = 10
				paint.corner_radius_top_right = 10
				bar.add_theme_stylebox_override("panel", paint)
				bar.position = Vector2(x + 18.0, 40.0 + HIGH - tall)
				bar.size = Vector2(74, tall)
				bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
				chart.add_child(bar)
			chart.add_child(words(KidUI.bn(maxi(1, int(roundf(float(sec) / 60.0)))), 26, Rect2(x, top - 40.0, 110, 38), Kit.INK, false))
		var known := int(week[i]["day"]) >= PlayLog.since()
		chart.add_child(words("আজ" if on else DAY_NAMES[posmod(int(week[i]["day"]), 7)], 25, Rect2(x, 42.0 + HIGH, 110, 40), (Kit.INK if on else SOFT) if known else Color("B9B3A3"), false))
	var ground := ColorRect.new()
	ground.color = Color("C9B98F")
	ground.position = Vector2(4, 40.0 + HIGH)
	ground.size = Vector2(812, 3)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chart.add_child(ground)
	panel.add_child(words("মিনিট। গাঢ় অংশ শেখা, হালকা অংশ অন্য খেলা (দৌড়, গ্রাম, মানচিত্র)।", 22, Rect2(44, 452, 820, 36), SOFT, false))
	var b := block(Rect2(884, 226, 442, 262), "এ সপ্তাহে ঝালাই", "i_book2")
	b.name = "Revision"
	for i in 3:
		var row: Array = [["দিন হলে আবার নিজে পেরেছে", now["revised"]], ["ছোট্ট অভিযান শেষ", now["daily"]], ["বড়দের সাথে অনুশীলন", now["family"]]][i]
		var number := words(KidUI.bn(int(row[1])), 36, Rect2(22, 78.0 + 56.0 * i, 70, 50), Kit.INK, false)
		number.name = "Revised_%d" % i
		b.add_child(number)
		b.add_child(words(str(row[0]), 26, Rect2(98, 82.0 + 56.0 * i, 334, 44), SOFT))
	panel.add_child(b)
	var better := Facts.better(3)
	var worse: Array = []
	for world: String in ["letters", "joined", "murakkab"]:
		worse.append_array(Mastery.weak_letters(2, world))
	for side: Array in [["ভালো হচ্ছে", better, 34.0, "আগে ভুল হতো, এখন পরপর তিনবার নিজে পারলে এখানে আসে।"], ["আরও যত্ন", worse.slice(0, 3), 688.0, "এখন আলাদা কিছু নেই।"]]:
		var part := block(Rect2(side[2], 502, 640, 152), str(side[0]), "star" if side[2] < 100.0 else "s_heart")
		part.name = "Better" if side[2] < 100.0 else "Worse"
		(part.get_node("Heading") as Label).size.x = 250
		if side[2] > 100.0:
			(part.get_child(1) as CanvasItem).modulate = Kit.CORAL
		var x := 636.0
		for id: String in side[1]:
			var card: Button = ItemCard.new().setup(id, Vector2(100, 100), "", "", false)
			x -= 106.0
			card.position = Vector2(x, 26)
			card.pressed.connect(func() -> void: ListenManager.play_letter_sound(id))
			part.add_child(card)
		if (side[1] as Array).is_empty():
			part.add_child(words(str(side[3]), 24, Rect2(24, 82, 600, 44), SOFT))
		panel.add_child(part)
	var trend := words(trend_text(Mastery.today()), 28, Rect2(40, 664, box.x - 80.0, 44), Kit.INK, false)
	trend.name = "Trend"
	panel.add_child(trend)
	var from := Time.get_date_dict_from_unix_time(PlayLog.since() * 86400)
	const MONTHS := ["জানুয়ারি", "ফেব্রুয়ারি", "মার্চ", "এপ্রিল", "মে", "জুন", "জুলাই", "আগস্ট", "সেপ্টেম্বর", "অক্টোবর", "নভেম্বর", "ডিসেম্বর"]
	var note := words(Lang.f("হিসাব শুরু %s %s থেকে; তার আগের সময় জানা নেই। খেলা থামানো থাকলে বা কেউ না ছুঁলে ধরা হয় না।", [KidUI.bn(int(from["day"])), MONTHS[int(from["month"]) - 1]]), 22, Rect2(40, 706, box.x - 80.0, 38), SOFT, false)
	note.name = "Since"
	panel.add_child(note)
