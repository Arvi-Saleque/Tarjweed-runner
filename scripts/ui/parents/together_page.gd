extends "res://scripts/ui/teacher_mode.gd"
## "সন্তানের সাথে অনুশীলন": three to five minutes, a grown-up and the child before the board of the house. Six things chosen for this child (ParentFacts.together): first what goes well, then what wants care or
## has its day, from every stage it has been in. In turns the child says it, and the child is the teacher and shows the grown-up how it knows. The grown-up says how it went: right, more practice, or later.
##
## That is the grown-up's own observation. It is kept by itself (ParentFacts.family_mark), changes nothing in what the game says the child knows, and brings no stars. At the end one may go on with a small
## game. The minutes count like all play.

signal play_requested

const Facts = preload("res://scripts/learning/parent_facts.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const PlayLog = preload("res://scripts/learning/play_log.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")

## What is looked at (ids).
var things: Array[String] = []
var _marks := {"ok": 0, "more": 0, "later": 0}


func _ready() -> void:
	name = "TogetherPage"
	super()
	var clock := PlayClock.new()
	clock.patience = func() -> float: return 120.0      # (one talks here, and touches little)
	add_child(clock)


func _pick_letters() -> void:
	if things.is_empty():
		things = Facts.together()
	for id in things:
		_letters.append(ListenManager.get_letter(id))


func _build() -> void:
	super()
	((_root.get_node("Ribbon") as Control).get_node("Title") as Label).text = "একসাথে অনুশীলন"
	# Three answers for the grown-up in the place of one.
	_buttons.get_node("Hear").set("position", Vector2(60, 746))
	_right_button.position = Vector2(446, 740)
	_right_button.size = Vector2(340, 118)
	_buttons.remove_child(_right_button)
	_right_button.queue_free()
	(_buttons.get_node("Next") as Node).queue_free()
	_right_button = Kit.PillButton.new().setup("ঠিক", "green", Vector2(300, 118), 50, "s_check")
	_right_button.name = "Right"
	_right_button.position = Vector2(450, 744)
	_right_button.pressed.connect(_mark.bind("ok"))
	_buttons.add_child(_right_button)
	for one: Array in [["More", "আরও অনুশীলন", "more", Vector2(770, 744), Vector2(390, 118), 42], ["Later", "পরে আবার", "later", Vector2(1180, 744), Vector2(330, 118), 42]]:
		var button: Button = Kit.PillButton.new().setup(one[1], "cream", one[4], one[5])
		button.name = one[0]
		button.position = one[3]
		(button.get("word") as Label).add_theme_color_override("font_color", Kit.INK)
		(button.get("word") as Label).add_theme_color_override("font_shadow_color", Color.TRANSPARENT)
		button.pressed.connect(_mark.bind(str(one[2])))
		_buttons.add_child(button)


func _show_letter() -> void:
	super()
	if _finished or _index >= _letters.size():
		return
	var id := str(_letters[_index]["id"])
	var text := str(_letters[_index].get("letter", ""))
	var big := 236
	var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
	while big > 90 and font.get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > BOARD.size.x - 70.0:
		big -= 8
	_letter_label.add_theme_font_size_override("font_size", big)
	var name_ := str(_letters[_index].get("bangla", ""))
	if id.contains("@"):
		name_ = Lang.t(name_) + ", %s" % Lang.t(str(_letters[_index].get("form_bn", "")))
	var says: String = ["শিশুকে বলুন: এর নাম কী?", "এবার শিশুই শিক্ষক: “আমাকে শেখাও, এটা কী করে চিনলে?”"][_index % 2]
	if Murakkab.is_item(id):
		says = ["শিশুকে বলুন: ডান দিক থেকে একটা একটা করে হরফের নাম বলো", "এবার শিশুই শিক্ষক: আঙুল রেখে আপনাকে হরফগুলো দেখাক"][_index % 2]
	_grown_up_label.text = "%s  (%s)" % [Lang.t(says), Lang.t(name_)]
	var small := 30
	while small > 20 and Kit.font().get_string_size(Lang.t(_grown_up_label.text), HORIZONTAL_ALIGNMENT_LEFT, -1, small).x > 930.0:
		small -= 1
	_grown_up_label.add_theme_font_size_override("font_size", small)
	_room.call("play", ["listen", "teach"][_index % 2])


func _mark(how: String) -> void:
	if _index >= _letters.size() or _right_button.disabled:
		return
	_right_button.disabled = true
	Facts.family_mark(str(_letters[_index]["id"]), how)
	_marks[how] += 1
	_taught += int(how == "ok")
	if how == "ok":
		AudioManager.play_coin_sound()
		_room.call("play", "glad")
		_name_label.text = str(HeroProfile.get_praise())
	else:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		ListenManager.play_letter_sound(str(_letters[_index]["id"]))      # (once more, right, in the teacher's own voice)
		_name_label.text = "একসাথে আরেকবার শুনি"
	var now := _index
	var on := create_tween()
	on.tween_interval(1.4 if how == "ok" else 2.4)
	on.tween_callback(func() -> void:
		if _index == now:
			_index += 1
			_show_letter())


func _show_thanks() -> void:
	if _finished:
		return
	_finished = true
	PlayLog.add("family", 1, Mastery.today())
	Certificates.add_teacher_session(_taught)
	_board.visible = false
	_buttons.visible = false
	_room.call("play", "feast")
	_root.add_child(Kit.patch("panel", Vector2(1044, 226), Vector2(278, 500)))
	var label := Kit.label("একসাথে সুন্দর সময় কাটল!", 50)
	label.name = "Thanks"
	label.position = Vector2(330, 512)
	label.size = Vector2(940, 84)
	_root.add_child(label)
	var said: Array[String] = []
	for how: String in ["ok", "more", "later"]:
		if int(_marks[how]) > 0:
			said.append(Lang.f("%s %sটা", [Facts.FAMILY_NAMES[how], KidUI.bn(int(_marks[how]))]))
	var sum := Kit.label(Lang.f("আপনার চোখে: %s", ", ".join(said)), 32, Color("8A5A10"))
	sum.name = "Sum"
	sum.position = Vector2(330, 592)
	sum.size = Vector2(940, 60)
	_root.add_child(sum)
	var note := Kit.label("এটা আলাদা থাকে, গেমের হিসাব বা তারা এতে বদলায় না।", 25, Color("4C6A5E"))
	note.position = Vector2(330, 646)
	note.size = Vector2(940, 44)
	_root.add_child(note)
	var play: Button = Kit.PillButton.new().setup("এবার একটা ছোট খেলা", "green", Vector2(560, 114), 44, "s_arrow", true)
	play.name = "Play"
	play.position = Vector2(700, 758)
	play.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		play_requested.emit())
	_root.add_child(play)
	var ok: Button = Kit.PillButton.new().setup("শেষ", "green", Vector2(300, 114), 48, "s_check")
	ok.name = "Ok"
	ok.position = Vector2(350, 758)
	ok.pressed.connect(_close)
	_root.add_child(ok)
