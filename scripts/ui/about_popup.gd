extends "res://scripts/ui/kit/popup.gd"
## AboutPopup - "গেম সম্পর্কে": what this game is, its version, what it does (and does not
## do) with a family's data, and who made the things in it. Everything said here is true of
## the code: nothing is sent, nothing is sold, nothing is recorded.

const CreditsPopup = preload("res://scripts/ui/credits_popup.gd")
## The same as version/name in export_presets.cfg (settings_p3 checks it).
const VERSION := "1.0.0"
const PRIVACY: Array = [
	["i_lock", "নাম, শেখার হিসাব আর তারা শুধু এই ফোনে থাকে। কোথাও পাঠানো হয় না।"],
	["i_family", "কোনো account লাগে না। বিজ্ঞাপন নেই, গেমের ভেতরে কিছু কেনাও নেই।"],
	["i_mic", "শিশুর কথা রেকর্ড করা হয় না। ক্যামেরা বা মাইক ব্যবহার হয় না।"],
	["i_restore", "হিসাব মুছতে চাইলে: অভিভাবক কর্নার, বড়দের সেটিংস। গেম মুছে দিলে সব মুছে যায়।"],
]


func _init() -> void:
	box = Vector2(1180, 740)
	title = "গেম সম্পর্কে"
	name = "About"


func _fill() -> void:
	var head := Kit.label("তাজবীদ রানার", 62)
	head.position = Vector2(50, 58)
	head.size = Vector2(box.x - 100, 84)
	panel.add_child(head)
	var what := Kit.label("নূরানী কায়দা ধরে আরবি হরফ আর পড়া শেখার খেলা", 34, Color("4C6A5E"))
	what.position = Vector2(50, 136)
	what.size = Vector2(box.x - 100, 50)
	panel.add_child(what)
	var version := Kit.label(Lang.f("সংস্করণ %s", "".join(Array(VERSION.split("")).map(func(c: String) -> String: return KidUI.bn(int(c)) if c.is_valid_int() else c))), 28, Color("8A5A10"))
	version.name = "Version"
	version.position = Vector2(50, 184)
	version.size = Vector2(box.x - 100, 42)
	panel.add_child(version)
	for i in PRIVACY.size():
		var at := Vector2(50, 240.0 + 88.0 * float(i))
		panel.add_child(Kit.patch("row", Vector2(box.x - 86.0, 92), at - Vector2(7, 4)))
		panel.add_child(Kit.pic(str(PRIVACY[i][0]), Vector2(58, 58), at + Vector2(20, 11)))
		var line := Kit.label(str(PRIVACY[i][1]), 29)
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		line.position = at + Vector2(96, 0)
		line.size = Vector2(box.x - 210.0, 78)
		panel.add_child(line)
	var thanks: Button = Kit.PillButton.new().setup("কৃতজ্ঞতা", "green", Vector2(380, 98), 44, "s_heart")
	thanks.name = "Thanks"
	thanks.position = Vector2((box.x - 380.0) * 0.5, 604)
	thanks.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		over(CreditsPopup.new()))
	panel.add_child(thanks)
