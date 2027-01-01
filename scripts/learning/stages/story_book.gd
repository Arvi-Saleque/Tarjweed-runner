extends "res://scripts/learning/stages/scene.gd"
## StoryBook - the first true story of the game (stage 1.4): the ant of Surah
## an-Naml, ayah 18. In the maktab the imam opens a great book; grass, a tree, a
## pond and an ants' house rise out of its pages; the eye goes in, and there is the
## valley. The imam's words are the approved text only (VoiceLines story14_*).
##
## Never shown, and not even hinted at with a shadow: the prophet Sulaiman
## (alaihis salam) and his host. The place holds ants, stones and grass.
## Then three questions with pictures: no stars, no marks. After two misses the
## right picture shines.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const Animals = preload("res://scripts/world/animals.gd")
const CARDS_SHEET := "res://assets/premium/ui/play/T_StoryCards.webp"
const BOOK := Vector3(0.15, 0.93, 3.55)
const BOOK_SIZE := 1.62
const NEAR := [Vector3(0.1, 3.35, 10.7), Vector3(0.1, 1.55, 2.4), 44.0]
const OVER := [Vector3(0.15, 2.75, 7.3), Vector3(0.15, 1.22, 3.3), 40.0]
const INTO := [Vector3(0.10, 1.62, 4.75), Vector3(-0.35, 1.18, 3.5), 30.0]
const VALLEY := {"wide": [Vector3(-0.6, 4.6, 10.4), Vector3(0.0, 0.9, -3.0), 42.0], "row": [Vector3(-1.4, 1.6, 6.2), Vector3(-0.2, 0.9, -1.6), 40.0],
	"caller": [Vector3(0.9, 1.35, 3.0), Vector3(2.4, 0.85, -1.9), 38.0], "home": [Vector3(1.0, 2.0, 3.6), Vector3(3.0, 0.75, -3.2), 42.0], "ask": [Vector3(-0.2, 2.7, 6.6), Vector3(1.4, -0.25, -2.6), 44.0]}
## [line, [picture, words, right]...]: pictures by their place on the sheet (tools/godot/story_cards.gd).
## Picture -1: only words (a name that has no picture), and a fourth: the line in which they are said.
const QUESTIONS := [
	["ask14_1", [0, "গাছে", false], [1, "নিজেদের ঘরে", true], [2, "পুকুরে", false]],
	["ask14_2", [3, "নিরাপদ রাখতে", true], [4, "খেলতে", false], [5, "খাবার খুঁজতে", false]],
	["ask14_3", [6, "সাবধানে চলা", true], [7, "কষ্ট দেওয়া", false], [8, "ভয় দেখানো", false]],
]

var questions: Array = QUESTIONS     # (the second part of the story asks its own: StoryTwo)
var sheet: String = CARDS_SHEET
var quiet: bool = false                # a grave story: no chime and no cheering at the answer
var line_no: String = ""             # what a wrong answer is told (else one of "try again")
var _maktab: Control
var _room: Node3D
var _book: Node3D
var _grows: Array[Node3D] = []       # what rises out of the pages, one after the other
var _little: Node3D                  # small ants that walk on the pages
var _valley_stage: Control
var _valley: Node3D
var _folk: Array[Dictionary] = []    # the ants of the valley
var _caller: Dictionary = {}
var _calls: float = 0.0              # the rays over the ant that calls
var _question: int = -1
var _cards: Array[Dictionary] = []   # {button, right}
var _misses: int = 0
var _asking: bool = false
signal _answered


func _build() -> void:
	_valley_stage = _stage()
	_valley = AntWorld.new()
	_valley.kind = "valley"
	_valley_stage.world.add_child(_valley)
	_valley.fill(_valley_stage, 0)
	_people_the_valley()
	_maktab = _stage()
	MaktabStage.build(_maktab, true)
	_maktab.call("join_still")
	_room = MaktabStage.of(_maktab)
	_room.call("settle")
	_room.call("seat_doel")
	_lay_the_book()


func _lay_the_book() -> void:
	_book = Node3D.new()
	_book.position = BOOK
	_book.rotation = Vector3(0.10, 0.0, 0.0)
	_book.scale = Vector3.ONE * BOOK_SIZE
	_room.add_child(_book)
	var stand := _maktab.call("add_village", "book_rest", Vector3(BOOK.x, 0.05, BOOK.z), 1.55, 0.0, _room) as MeshInstance3D
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pages := _maktab.call("add_village", "story_book", Vector3.ZERO, 1.0, 0.0, _book) as MeshInstance3D
	pages.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# [set, model, place on the pages, size, turn]
	for one: Array in [["village", "pop_mound", Vector3(-0.50, 0.10, 0.02), 1.0, 0.25], ["nature", "mango", Vector3(0.30, 0.10, -0.40), 0.155, 0.6], ["village", "pop_pond", Vector3(0.58, 0.105, 0.14), 0.95, 0.2],
			["nature", "bush", Vector3(-0.80, 0.07, -0.42), 0.17, 0.0], ["nature", "bush_pink", Vector3(0.84, 0.05, -0.40), 0.15, 1.0], ["nature", "banana", Vector3(-0.16, 0.10, -0.46), 0.105, 0.4],
			["nature", "grass_a", Vector3(-0.22, 0.12, 0.42), 0.26, 0.0], ["nature", "grass_b", Vector3(0.24, 0.12, 0.46), 0.24, 1.4], ["nature", "flower_yellow", Vector3(-0.74, 0.08, 0.40), 0.26, 0.3], ["nature", "flower_red", Vector3(0.84, 0.06, 0.40), 0.25, 0.9],
			["nature", "rock_a", Vector3(-0.10, 0.12, -0.10), 0.05, 0.2], ["nature", "rock_b", Vector3(0.20, 0.12, 0.10), 0.05, 1.7]]:
		var node := _maktab.call("add_village" if one[0] == "village" else "add_nature", one[1], one[2], one[3], one[4], _book) as MeshInstance3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if one[1] == "pop_pond":
			node.rotation.z = -0.14   # it lies on the falling page
		node.set_meta("full", node.scale)
		node.scale = Vector3.ONE * 0.0001
		_grows.append(node)
	_little = Animals.new()
	_little.set("painted_shadows", true)
	_little.scale = Vector3.ONE * 0.16
	_little.position = Vector3(0.0, 0.135, 0.0)
	_little.visible = false
	_book.add_child(_little)
	var round_: Array[Vector3] = [Vector3(-2.2, 0, 1.6), Vector3(-0.6, 0.05, 1.5), Vector3(0.9, 0.0, 1.9), Vector3(1.6, 0.0, 0.2), Vector3(0.6, 0.05, -0.8), Vector3(-1.0, 0.0, 0.3)]
	for k in 5:
		_little.call("add", "ant", round_[0], "route", {"path": round_, "walk": "walk", "lag": 0.1 + 1.0 * k, "pause": [0.2, 0.2], "size": 1.0, "tempo": 1.5, "far": false})
	_little.call("ready_up")


## Ants all over the valley, busy with their day.
func _people_the_valley() -> void:
	for one: Array in [[-7.6, 0.4, 0], [-6.2, 1.2, 1], [-4.9, -0.2, 0], [-3.6, 1.6, 1], [-2.5, 0.2, 0], [-1.3, 1.9, 0], [-0.2, -0.4, 1], [1.0, 1.3, 0], [-4.2, 2.6, 0], [0.4, 2.6, 0], [5.6, 0.2, 1], [6.8, -0.4, 0]]:
		_folk.append(_valley.add_ant(Vector3(one[0], 0.0, one[1]), 0.95 + 0.10 * (_folk.size() % 3), randf() * TAU, "idle", one[2] == 1))
	_caller = _valley.add_ant(Vector3(2.5, 0.0, -1.5), 1.30, -0.75, "idle")
	_valley.animals.ready_up()


## To and fro, each on its own small round.
func _stroll(ant: Dictionary) -> void:
	if _over or not is_inside_tree() or bool(ant.get("gone", false)):
		return
	var p: Vector3 = ant["pos"]
	var a := randf() * TAU
	var to := Vector2(clampf(p.x + cos(a) * 1.8, -8.0, 7.4), clampf(p.z + sin(a) * 1.1, -1.0, 2.9))
	if to.x > 0.2 and to.x < 4.6:   # nobody stands before the one that will call
		to.x = 0.1 if p.x < 2.4 else 4.7
	_valley.walk(ant, [to], randf_range(0.9, 1.4), func() -> void:
		get_tree().create_timer(randf_range(0.3, 1.6)).timeout.connect(_stroll.bind(ant)))


## Into the nearest house, one behind the other.
func _run_home(ant: Dictionary, wait: float) -> void:
	ant["gone"] = true
	await _wait(wait)
	if _over:
		return
	var p: Vector3 = ant["pos"]
	var home: Vector3 = _valley.doors[0]
	for d: Vector3 in _valley.doors:
		if Vector2(p.x - d.x, p.z - d.z).length() < Vector2(p.x - home.x, p.z - home.z).length():
			home = d
	_valley.walk(ant, [Vector2(home.x - 0.1, home.z + 1.5), Vector2(home.x, home.z + 0.35), Vector2(home.x + 0.1, home.z - 0.7)], 2.7, func() -> void:
		ant["pos"] = Vector3(0.0, -60.0, 0.0)
		ant["live"] = func(_one: Dictionary, _delta: float) -> void: pass)


# =============================================================================
# The story
# =============================================================================

func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(300, 560))
	_doel.set("bubble_offset", Vector2(-60, -300))
	_look(_maktab, NEAR, NEAR, 0.01)
	_look(_valley_stage, VALLEY["wide"], VALLEY["wide"], 0.01)
	_look(_maktab, [Vector3(1.8, 2.6, 9.0), Vector3(1.6, 1.5, 2.4), 42.0], NEAR, 3.0)
	await _wait(1.0)
	_room.call("show_card", 0.0)
	await _tell("ইমাম", "story14_1", 6.0)
	_hush_teller()
	_look(_maktab, NEAR, OVER, 1.8)
	await _wait(1.2)
	_room.call("rest_card")
	_doel.call("say", "story14_open", "", 3.4)
	await _wait_for_touch()
	if _over:
		return
	_doel.call("hush")
	await _pop_up()
	if _over:
		return
	await _wait(2.4)
	_look(_maktab, OVER, INTO, 1.7)
	await _wait(1.1)
	await _change(_maktab, _valley_stage, Color("f6ecd0"))
	if _over:
		return
	for ant in _folk:
		_stroll(ant)
	_look(_valley_stage, VALLEY["wide"], VALLEY["row"], 8.0)
	await _tell("ইমাম", "story14_2", 8.5)
	if _over:
		return
	_look(_valley_stage, VALLEY["row"], VALLEY["caller"], 1.6)
	await _wait(1.0)
	_calls = 1.0
	_valley.animals.play(_caller, "cheer")
	for ant in _folk:
		ant["way"] = []
		ant["rest"] = "look"
	await _tell("ইমাম", "story14_3", 5.4)
	if _over:
		return
	_look(_valley_stage, VALLEY["caller"], VALLEY["home"], 1.8)
	for i in _folk.size():
		_run_home(_folk[i], 0.22 * i)
	await _tell("ইমাম", "story14_4", 7.4)
	if _over:
		return
	_calls = 0.0
	_run_home(_caller, 0.0)
	await _wait(1.8)
	_hush_teller()
	_look(_valley_stage, VALLEY["home"], VALLEY["ask"], 1.4)
	await _wait(1.2)
	for i in questions.size():
		if _over:
			return
		await _ask(i)
	await _till_quiet()                      # (the last praise is heard)
	if not _over:
		_end(finished)


## The pages wake up: one thing after the other springs out of them.
func _pop_up() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_room.call("cheer")
	for i in _grows.size():
		var node := _grows[i]
		var full: Vector3 = node.get_meta("full")
		var up := create_tween()
		up.tween_property(node, "scale", Vector3(full.x * 0.7, full.y * 1.25, full.z * 0.7), 0.26).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		up.tween_property(node, "scale", full, 0.40).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i < 3:
			AudioManager.play_coin_sound()
		await _wait(0.34 if i < 3 else 0.14)
		if _over:
			return
	_little.visible = true


func _book_at() -> Vector2:
	return _on_board(_maktab, BOOK + Vector3(0.0, 0.25, 0.1))


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_book_at()) < 330.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if _can_touch:
		_draw_call(ci, _book_at(), t, 60.0)
	if _calls > 0.0 and _valley_stage.visible:
		# Its call: three short rays beside its head, as in a picture book.
		var at := _on_board(_valley_stage, (_caller["pos"] as Vector3) + Vector3(-0.35, 1.05, 0.2))
		for k in 3:
			var way := Vector2.from_angle(-PI * 0.5 - 0.95 + 0.42 * k)
			var beat := 0.5 + 0.5 * sin(t * 7.0 + k)
			ci.draw_line(at + way * 26.0, at + way * (52.0 + 16.0 * beat), Color(1.0, 0.80, 0.22), 9.0, true)


# =============================================================================
# Three questions with pictures
# =============================================================================

func _ask(number: int) -> void:
	_question = number
	_misses = 0
	var page := Control.new()
	page.size = KidUI.BASE_SIZE
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(page)
	_root.move_child(page, _doel.get_index())
	var line := str(questions[number][0])
	var bar := Kit.patch("panel", Vector2(1080, 134), Vector2(260, 142))
	page.add_child(bar)
	var words := Kit.label(VoiceLines.text(line), 46 if VoiceLines.text(line).length() < 42 else 40)
	words.position = Vector2(290, 176)
	words.size = Vector2(1020, 90)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if Kit.font().get_string_size(Lang.t(words.text), HORIZONTAL_ALIGNMENT_LEFT, -1, words.get_theme_font_size("font_size")).x > words.size.x:
		words.add_theme_font_size_override("font_size", 36)      # (a long question stands in two lines, inside its board)
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_theme_constant_override("line_spacing", -16)
		words.position = Vector2(310, 172)
		words.custom_minimum_size = Vector2(980, 120)
		words.size = Vector2(980, 120)
	words.name = "Question"
	page.add_child(words)
	await _till_quiet()
	if _over or not is_inside_tree():
		return
	VoiceLines.play(line)
	var many: int = (questions[number] as Array).size() - 1
	var order := range(1, many + 1)
	order.shuffle()
	_cards.clear()
	for i in many:
		var one: Array = questions[number][order[i]]
		var card: Button = Kit.CardButton.new().setup(Vector2(440, 440), false)
		card.position = Vector2(580.0 + 470.0 * (i - 0.5 * (many - 1)), 352)
		var face := card.get("face") as Control
		if int(one[0]) < 0:
			card.position.x += 70.0   # (clear of what Doel says at the left)
			face.add_child(Kit.pic("s_sound_on", Vector2(120, 120), Vector2(160, 56)))
			var long := str(one[1]).length() > 14   # (a longer answer in two lines)
			var words_ := Kit.label(str(one[1]), 46 if long else 58)
			words_.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long else TextServer.AUTOWRAP_OFF
			words_.position = Vector2(30, 190)
			words_.custom_minimum_size = Vector2(380, 150)
			words_.size = Vector2(380, 150)
			words_.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			face.add_child(words_)
			_show_card(page, card, i, one)
			continue
		var part := AtlasTexture.new()
		part.atlas = load(sheet)
		part.region = Rect2((int(one[0]) % 3) * 480, (int(one[0]) / 3) * 360, 480, 360)
		var picture := TextureRect.new()
		picture.texture = part
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.position = Vector2(24, 24)
		picture.size = Vector2(392, 294)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		face.add_child(picture)
		face.add_child(Kit.rim(Rect2(picture.position, picture.size), 22.0, Color("E0A62B"), 4.0))
		var name_ := Kit.label(str(one[1]), 42)
		name_.position = Vector2(10, 330)
		name_.size = Vector2(420, 80)
		face.add_child(name_)
		_show_card(page, card, i, one)
	_asking = true
	await _answered
	await _till_quiet()                          # (the praise is heard to its end; then the next question)
	_cards.clear()
	page.queue_free()


func _show_card(page: Control, card: Button, i: int, one: Array) -> void:
	card.pressed.connect(_choose.bind(i))
	page.add_child(card)
	card.pivot_offset = Vector2(220, 220)
	card.scale = Vector2(0.4, 0.4)
	create_tween().tween_property(card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.12 * i)
	_cards.append({"button": card, "right": bool(one[2]), "say": str(one[3]) if one.size() > 3 else ""})


func _choose(i: int) -> void:
	if not _asking:
		return
	var card: Button = _cards[i]["button"]
	if bool(_cards[i]["right"]):
		_asking = false
		if not quiet:
			AudioManager.play_coin_sound()
			_doel.call("say", VoiceLines.pick_right(), "", 1.6)
		for k in _cards.size():
			if k != i:
				create_tween().tween_property(_cards[k]["button"], "modulate:a", 0.25, 0.3)
		var joy := create_tween()
		joy.tween_property(card, "scale", Vector2.ONE * 1.10, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		joy.tween_property(card, "scale", Vector2.ONE * 1.04, 0.2)
		joy.tween_interval(1.4)
		joy.tween_callback(func() -> void: _answered.emit())
		return
	_misses += 1
	_doel.call("say", line_no if not line_no.is_empty() else VoiceLines.pick_try_again(), "", 1.8)
	var no := create_tween()
	for a: float in [0.05, -0.05, 0.03, 0.0]:
		no.tween_property(card, "rotation", a, 0.08)
	_mix()
	VoiceLines.play_next(str(questions[_question][0]))      # (the question once more; the answer is never shown unasked)


## After a miss the cards change their places: whoever only tries one after the other gets nowhere.
func _mix() -> void:
	if _cards.size() < 2:
		return
	_asking = false
	var places: Array = _cards.map(func(one: Dictionary) -> Vector2: return (one["button"] as Button).position)
	places.shuffle()
	await _wait(0.45)
	for k in _cards.size():
		if is_instance_valid(_cards[k]["button"]):
			create_tween().tween_property(_cards[k]["button"], "position", places[k], 0.32).set_trans(Tween.TRANS_SINE)
	await _wait(0.36)
	_asking = not _over and not _cards.is_empty()
