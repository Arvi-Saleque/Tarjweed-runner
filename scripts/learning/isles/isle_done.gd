extends "res://scripts/learning/stages/scene.gd"
## IsleDone - the last page of stage 3: the round island with its open book in the evening, what the child has really done (all numbers are what is saved, nothing is written in), the badge of the small
## inventor, and the ways on: the adventure once more, the living book, more practice, or on. Then the blue book turns to an empty page.

const TownArea = preload("res://scripts/learning/town/town_area.gd")
const Plan = preload("res://scripts/learning/isles/isle_plan.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Living = preload("res://scripts/learning/isles/isle_living.gd")
const Tale = preload("res://scripts/learning/isles/isle_tale.gd")
const IsleBook = preload("res://scripts/learning/isles/isle_book.gd")
var stage: Control
var place: Node3D
var _page: Control
var _t0 := 0.0
var _over_it: Control                    # the living book, a tale or the blue book over this page
## The level just played is counted with the stars it has been given now (told by MissionSession, for it is saved already).


## [stars, levels, islands, parts, murakkab met]: as saved.
static func progress() -> Array:
	var stars := 0
	var levels := 0
	var islands := 0
	var n := 0
	for one in Plan.AREAS:
		var all := true
		for _level in one["levels"]:
			n += 1
			var id := Plan.level_id(n)
			stars += Journey.stars(id)
			levels += int(Journey.is_passed(id))
			all = all and Journey.is_passed(id)
		islands += int(all)
	return [stars, levels, islands, Plan.parts().size(), Murakkab.all().filter(Murakkab.met).size()]


func _build() -> void:
	stage = _stage()
	TownArea.next_state = {"memories_all": 1, "key": 1, "steps": 1, "alive": 1, "parts": 7, "night": 1}
	place = TownArea.new()
	place.setup(stage, "invent")
	place.hero.position = Vector3(-1.2, 0.0, 6.4)
	place.hero.rotation.y = PI - 0.3
	place.doel.position = Vector3(0.6, 0.0, 6.8)
	place.doel.rotation.y = PI + 0.3
	stage.call("look", Vector3(0.0, 15.4, 33.0), Vector3(0.0, 4.6, -4.0), 48.0)


func _play() -> void:
	_doel.set("show_bird", false)
	await _wait(0.6)
	if _over or not is_inside_tree():
		return
	_show_page()


func _show_page() -> void:
	AudioManager.play_coin_sound()
	KidUI.add_confetti(_root, 36)
	_page = Control.new()
	_page.size = Vector2(1600, 900)
	_page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_page)
	_page.add_child(Kit.patch("pill_cream", Vector2(1000, 150), Vector2(300, 22)))
	for one: Array in [["মাশাআল্লাহ!", 56, 26.0, Color("B7791F")], ["তুমি এখন একজন ছোট্ট আবিষ্কারক!", 44, 92.0, Kit.GREEN]]:
		var line := Kit.label(one[0], one[1], one[3])
		line.position = Vector2(300, one[2])
		line.size = Vector2(1000, 70)
		_page.add_child(line)
	var badge := TextureRect.new()
	badge.texture = load("res://assets/premium/ui/rewards/R_isle_inventor.png")
	badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	badge.size = Vector2(300, 300)
	badge.position = Vector2(650, 178)
	badge.pivot_offset = badge.size * 0.5
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.scale = Vector2.ZERO
	_page.add_child(badge)
	create_tween().tween_property(badge, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var done := progress()
	var levels := Curriculum.STAGE3.size()
	var all := [["star", done[0], levels * 3, "অর্জিত তারা"], ["isle_compass", done[1], levels, "সম্পন্ন লেভেল"], ["isle_rose", done[2], Plan.AREAS.size(), "আবিষ্কৃত দ্বীপ"], ["isle_part1", done[3], 8, "সংগৃহীত যন্ত্রাংশ"], ["isle_book", done[4], Murakkab.all().size(), "পরিচিত মুরাক্কাব"]]
	for i in all.size():
		var card := Panel.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFFDF6"), Color("F2C14E"), 5, 28))
		card.size = Vector2(232, 226)
		card.position = Vector2(178 + 253 * i, 496)
		card.pivot_offset = card.size * 0.5
		var icon := TextureRect.new()
		icon.texture = load("res://assets/premium/ui/rewards/R_%s.png" % all[i][0])
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size = Vector2(92, 92)
		icon.position = Vector2(70, 14)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(icon)
		var number := Kit.label("%s/%s" % [KidUI.bn(int(all[i][1])), KidUI.bn(int(all[i][2]))], 42, Kit.GREEN)
		number.position = Vector2(0, 106)
		number.size = Vector2(232, 60)
		card.add_child(number)
		var words := Kit.label(all[i][3], 25, Color("6B4A1E"))
		words.position = Vector2(0, 168)
		words.size = Vector2(232, 44)
		card.add_child(words)
		card.scale = Vector2.ZERO
		_page.add_child(card)
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.3 + 0.2 * i)
	for one: Array in [["Again", "অভিযান আবার দেখি", "cream", 120.0, 380.0, 33, _again], ["Living", "জীবন্ত বই", "blue", 524.0, 290.0, 38, _living], ["More", "আরও অনুশীলন", "blue", 838.0, 330.0, 36, _more_practice], ["Go", "সামনে চলো", "green", 1192.0, 320.0, 42, _go_on]]:
		var button: Button = Kit.PillButton.new().setup(one[1], one[2], Vector2(one[4], 104), one[5], "", true)
		button.name = one[0]
		button.position = Vector2(one[3], 762)
		if one[2] == "cream":
			button.word.add_theme_color_override("font_color", Kit.GREEN)
			button.word.add_theme_constant_override("outline_size", 0)
		button.pressed.connect(one[6])
		_page.add_child(button)
	await _wait(2.6)
	_can_touch = true


## Something opens over this page; when it ends, the page is there again.
func _open_over(what: Control) -> void:
	if is_instance_valid(_over_it):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_over_it = what
	stage.call("freeze", true)
	_page.visible = false
	var back := func() -> void:
		if is_instance_valid(_over_it):
			_over_it.queue_free()
		_over_it = null
		stage.call("freeze", false)
		_page.visible = true
	for how: String in ["finished", "closed"]:
		if what.has_signal(how):
			what.connect(how, back)
	add_child(what)


func _again() -> void:
	var tale := Tale.new()
	tale.set("tale", "c32_friends")
	_open_over(tale)


func _living() -> void:
	var living := Living.new()
	living.free = true
	_open_over(living)


## The murakkab one has met, leaf by leaf, as they stand in the blue book: a touch says their letters.
func _more_practice() -> void:
	var book := IsleBook.new()
	book.spread = "words"
	_open_over(book)


func _go_on() -> void:
	_can_touch = false
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_end(finished)


## (For the bot of the tests.)
func touch_here() -> Vector2:
	return Vector2(1352, 814)


func _try_touch(_at: Vector2) -> void:
	_go_on()
