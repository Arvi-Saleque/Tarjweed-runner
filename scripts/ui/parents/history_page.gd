extends "res://scripts/ui/parents/parent_page.gd"
## "খেলার হিসাব": minutes of real play today and on the last seven days, and whether more goes
## right than the week before. What is not known yet is said to be not known.

const Certificates = preload("res://scripts/family/certificates.gd")
const HomeHunt = preload("res://scripts/family/home_hunt.gd")
const DAY_NAMES := ["বৃহঃ", "শুক্র", "শনি", "রবি", "সোম", "মঙ্গল", "বুধ"]   # day 0 (1 January 1970) was a Thursday


func _init() -> void:
	box = Vector2(1360, 756)
	title = "খেলার হিসাব"
	name = "HistoryPage"


static func minutes(seconds: int) -> String:
	if seconds > 0 and seconds < 60:
		return "১ মিনিটের কম"
	return "%s মিনিট" % KidUI.bn(int(roundf(float(seconds) / 60.0)))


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
	PlayLog.flush()
	var today := Mastery.today()
	var week := PlayLog.days(7, today)
	var sum := 0
	for row in week:
		sum += int(row["sec"])
	var facts := [["i_clock", "আজ খেলেছে", minutes(int(week[6]["sec"]))], ["i_chart", "গত ৭ দিনে", minutes(sum)],
		["star", "কত দিন খেলেছে", "৭ দিনের %s দিন" % KidUI.bn(PlayLog.days_played(week))]]
	for i in facts.size():
		var at := Vector2(40.0 + 432.0 * float(i), 62)
		panel.add_child(Kit.patch("row", Vector2(430, 142), at - Vector2(7, 4)))
		panel.add_child(Kit.pic(str(facts[i][0]), Vector2(92, 92), at + Vector2(18, 18)))
		panel.add_child(words(str(facts[i][1]), 28, Rect2(at + Vector2(122, 14), Vector2(290, 42)), SOFT))
		var value := words(str(facts[i][2]), 38, Rect2(at + Vector2(122, 54), Vector2(290, 60)))
		value.name = "Fact_%d" % i
		panel.add_child(value)
	var most := 600
	for row in week:
		most = maxi(most, int(row["sec"]))
	var chart := Control.new()
	chart.name = "Chart"
	chart.position = Vector2(60, 226)
	chart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(chart)
	const HIGH := 210.0
	for i in 7:
		var x := 30.0 + 174.0 * float(i)
		var sec := int(week[i]["sec"])
		var tall := HIGH * float(sec) / float(most)
		var on := i == 6
		if sec > 0:
			var bar := Panel.new()
			var paint := StyleBoxFlat.new()
			paint.bg_color = Kit.GREEN if on else Color("8CC9A6")
			paint.corner_radius_top_left = 12
			paint.corner_radius_top_right = 12
			bar.add_theme_stylebox_override("panel", paint)
			bar.position = Vector2(x + 26.0, 40.0 + HIGH - maxf(tall, 6.0))
			bar.size = Vector2(92, maxf(tall, 6.0))
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			chart.add_child(bar)
			chart.add_child(words(KidUI.bn(maxi(1, int(roundf(float(sec) / 60.0)))), 28, Rect2(x, 40.0 + HIGH - maxf(tall, 6.0) - 42.0, 144, 40), Kit.INK, false))
		var known := int(week[i]["day"]) >= PlayLog.since()
		chart.add_child(words("আজ" if on else DAY_NAMES[posmod(int(week[i]["day"]), 7)], 28, Rect2(x, 46.0 + HIGH, 144, 42), (Kit.INK if on else SOFT) if known else Color("B9B3A3"), false))
	var ground := ColorRect.new()
	ground.color = Color("C9B98F")
	ground.position = Vector2(20, 40.0 + HIGH)
	ground.size = Vector2(1200, 3)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chart.add_child(ground)
	var trend := words(trend_text(today), 34, Rect2(60, 530, box.x - 120.0, 60), Kit.INK, false)
	trend.name = "Trend"
	panel.add_child(trend)
	var teacher := Certificates.get_teacher_stats()
	var family := "পরিবারের সাথে: শিক্ষক হয়ে %s বার, ঘরে হরফ খুঁজে পেয়েছে %sটা" % [KidUI.bn(int(teacher["sessions"])), KidUI.bn(HomeHunt.get_found_count())]
	panel.add_child(words(family, 28, Rect2(60, 588, box.x - 120.0, 46), SOFT, false))
	var from := Time.get_date_dict_from_unix_time(PlayLog.since() * 86400)
	const MONTHS := ["জানুয়ারি", "ফেব্রুয়ারি", "মার্চ", "এপ্রিল", "মে", "জুন", "জুলাই", "আগস্ট", "সেপ্টেম্বর", "অক্টোবর", "নভেম্বর", "ডিসেম্বর"]
	var note := words("হিসাব মিনিটে, শুরু %s %s থেকে; তার আগের সময় জানা নেই।\nখেলা থামানো থাকলে বা কেউ না ছুঁলে সেই সময় ধরা হয় না।" % [KidUI.bn(int(from["day"])), MONTHS[int(from["month"]) - 1]], 25, Rect2(60, 640, box.x - 120.0, 70), BROWN, false, true)
	note.name = "Since"
	panel.add_child(note)
