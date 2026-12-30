extends "res://scripts/ui/kit/popup.gd"
## GrownUpCorner - "অভিভাবক কর্নার", behind one small sum (ParentGate). A page in the
## maktab: the child with how far it has come, today's practice made of what it finds
## hard, and three ways on: সব পাঠ, ভুল ও পরামর্শ, খেলার হিসাব. The wheel opens the
## settings (ParentTools); wiping progress asks the sum again and then once more.
## Everything shown is read from the child's own answers on this phone.

## Something that changes the home screen (family mode, stages opened).
signal changed
## "অনুশীলন শুরু": a short practice (LearningReport.practice_entry), or the next mission
## when there is nothing to practise yet.
signal practice_requested(entry: Dictionary)

const ParentGateScript = preload("res://scripts/ui/parent_gate.gd")
const ChoicePopup = preload("res://scripts/ui/choice_popup.gd")
const ConfirmPopup = preload("res://scripts/ui/confirm_popup.gd")
const ProgressStore = preload("res://scripts/settings/progress_store.gd")
const SettingsScript = preload("res://scripts/ui/settings.gd")
const FamilyCornerScript = preload("res://scripts/ui/family_corner.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayDifficulty = preload("res://scripts/settings/play_difficulty.gd")
const LearningSettingsScript = preload("res://scripts/learning/learning_settings.gd")
const GameJourneyScript = preload("res://scripts/ui/game_journey_screen.gd")
const Festival = preload("res://scripts/family/festival.gd")
const Page = preload("res://scripts/ui/parents/parent_page.gd")
const Tools = preload("res://scripts/ui/parents/parent_tools.gd")
const AllLessons = preload("res://scripts/ui/parents/all_lessons.gd")
const TroublePage = preload("res://scripts/ui/parents/trouble_page.gd")
const HistoryPage = preload("res://scripts/ui/parents/history_page.gd")
const WipePopup = preload("res://scripts/ui/parents/wipe_popup.gd")
const Report = preload("res://scripts/learning/learning_report.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Facts = preload("res://scripts/learning/parent_facts.gd")
const Daily = preload("res://scripts/learning/daily.gd")
const PathPage = preload("res://scripts/ui/parents/path_page.gd")
const CarePage = preload("res://scripts/ui/parents/care_page.gd")
const TogetherPage = preload("res://scripts/ui/parents/together_page.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const StageBook = preload("res://scripts/learning/stage_book.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const LessonCard = preload("res://scripts/learning/premium/lesson_card.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
const CHILD := Rect2(96, 160, 470, 626)
const TODAY := Rect2(590, 160, 914, 626)
const DIFFICULTY_NOTES := {
	"easy": "ধীরে দৌড়, পথে কোনো বাধা নেই",
	"medium": "একটু জোরে, মাঝে মাঝে লাফ দিতে হয়",
	"hard": "আরো জোরে, অনেক বাধা আর লাফ",
}

## The grown-up has done the sum a moment ago (from the goodbye).
var sum_done: bool = false
var _hall: Control
var _hall_wait: int = 0
var _left: Control
var _right: Control
var _entry: Dictionary = {}


func _init() -> void:
	title = "অভিভাবক কর্নার"


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if sum_done:
		_build()
		return
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.connect("passed", _build)
	gate.connect("cancelled", func() -> void:
		closed.emit()
		queue_free())
	add_child(gate)


# =============================================================================
# The page
# =============================================================================

func _build() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_hall = Stage3D.new()
	_hall.name = "Hall"
	_hall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_hall)
	MaktabStage.build(_hall, true)
	_hall.call("join_still")
	_root = KidUI.make_screen(self, Color(1.0, 0.97, 0.88, 0.16))
	_left = Control.new()
	_right = Control.new()
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var ribbon := Kit.ribbon(title, 760.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(420, 18)
	_root.add_child(ribbon)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Close"
	back.position = Vector2(22, 18)
	back.pressed.connect(close)
	_left.add_child(back)
	var wheel: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_gear", 0.72)
	wheel.name = "ToolsButton"
	wheel.position = Vector2(1478, 18)
	wheel.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_open_tools())
	_right.add_child(wheel)
	_add_child_card()
	_add_today()
	var ways: Array = [["Path", "i_map", "শেখার পথ", _open_path], ["Care", "s_heart", "যত্ন আর পরামর্শ", _open_care], ["History", "i_chart", "এই সপ্তাহ", _open_history]]
	for i in ways.size():
		var way: Button = Kit.PressButton.new()
		way.name = "Way_%s" % ways[i][0]
		way.size = Vector2(440, 86)
		way.position = Vector2(100.0 + 480.0 * float(i), 802)
		var face := way.get("face") as Control
		way.add_child(face)
		face.add_child(Kit.patch("pill_cream", way.size + Vector2(12, 14), Vector2(-6, -4)))
		var sign := Kit.pic(str(ways[i][1]), Vector2(66, 66), Vector2(30, 6))
		if str(ways[i][1]) == "s_heart":
			sign.modulate = Kit.CORAL
		face.add_child(sign)
		var word := Kit.label(str(ways[i][2]), 42)
		word.position = Vector2(96, 0)
		word.size = Vector2(320, 78)
		face.add_child(word)
		way.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_open)
			(ways[i][3] as Callable).call())
		_root.add_child(way)
	resized.connect(_fit)
	_fit()
	KidUI.open_screen(self, _root)


## The board in the middle; the two round buttons go out to the edges. The hall is
## drawn a few times and then stands still, for nothing.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_hall.call("freeze", false)
	MaktabStage.of(_hall).call("settle")
	_hall_wait = 12


func _process(_delta: float) -> void:
	if _hall_wait > 0:
		_hall_wait -= 1
		if _hall_wait == 0:
			_hall.call("freeze", true)


func _panel(area: Rect2, panel_name: String) -> Control:
	var node := Control.new()
	node.name = panel_name
	node.position = area.position
	node.size = area.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_child(Kit.patch("panel", area.size + Vector2(44, 44), Vector2(-22, -14)))
	_root.add_child(node)
	return node


func _add_child_card() -> void:
	var card := _panel(CHILD, "Child")
	var now := Report.overview()
	# The child's own hero on the carpet with Doel, drawn once.
	var view: Control = Kit.Portrait.new().setup(Vector2(438, 232), false)
	view.name = "Portrait"
	view.position = Vector2(16, 14)
	card.add_child(view)
	var stage := view.get("stage") as Control
	var hero := MaktabStage.make_hero("MaktabListen")
	if hero:
		stage.world.add_child(hero)
		hero.rotation.y = 0.18
	else:
		view.call("hero", ["Idle"] as Array[String])
	stage.call("add_doel", Vector3(0.50, 0.0, 0.12), 1.0, -0.6)
	stage.call("look", Vector3(0.16, 0.60, 3.1), Vector3(0.16, 0.39, 0.0), 14.2)
	card.add_child(Kit.patch("pill_cream", Vector2(410, 82), Vector2(30, 240)))
	var hero_name := HeroProfile.get_hero_name()
	var world := Page.words(str(now["world_name"]), 42, Rect2(40, 239, 390, 70), Kit.INK, false)
	world.name = "World"
	card.add_child(world)
	var stage_ := Facts.today()
	var missions := Page.words(Lang.f("স্টেজ %s: %sটা লেভেলের %sটা শেষ", [KidUI.bn(int(stage_["stage"])), KidUI.bn(int(now["of"])), KidUI.bn(int(now["done"]))]), 32, Rect2(20, 312, 430, 46), Kit.INK, false)
	missions.name = "Missions"
	card.add_child(missions)
	card.add_child(Kit.patch("groove", Vector2(400, 38), Vector2(35, 358)))
	var share := float(int(now["done"])) / maxf(1.0, float(int(now["of"])))
	if share > 0.0:
		card.add_child(Kit.patch("fill", Vector2(maxf(36.0, 388.0 * share), 27), Vector2(41, 364)))
	var knows := func(world_: String) -> int: return Report.items_of(world_).filter(func(id: String) -> bool: return Mastery.standing(id) in ["steady", "recognised"]).size()
	var those := StageBook.ids()                # (three find room: with more stages the one the child is in and its neighbours)
	var from := clampi(those.find(Journey.current_world()) - 1, 0, maxi(0, those.size() - 3))
	var facts := those.slice(from, from + 3).map(func(id: String) -> Array: return [StageBook.of(id).picture(), knows.call(id), StageBook.of(id).known_words()])      # (known alone, not only played)
	for i in facts.size():
		var x := 24.0 + 142.0 * float(i)
		card.add_child(Kit.pic(str(facts[i][0]), Vector2(46, 46), Vector2(x + 14, 404)))
		var value := Page.words(KidUI.bn(int(facts[i][1])), 38, Rect2(x + 64, 398, 74, 56))
		value.name = "Fact_%d" % i
		card.add_child(value)
		card.add_child(Page.words(str(facts[i][2]), 24, Rect2(x, 446, 138, 34), Page.SOFT, false))
	var lines: Array[String] = [Lang.f("%sখেলায় পাওয়া তারা %s", ["%s: " % hero_name if not hero_name.is_empty() else "", KidUI.bn(VehicleCatalog.total_stars())])]
	if not str(now["mission"]).is_empty():
		lines.append(Lang.f("এখনকার লেভেল %s: %s", [KidUI.bn(int(stage_["level"])), now["mission"]]))
	if not str(now["last"]).is_empty():
		lines.append(Lang.f("শেষ খেলা লেভেল: %s", now["last"]))
	for i in lines.size():
		var line := Page.words(lines[i], 24, Rect2(16, 488.0 + 38.0 * float(i), 438, 40), Page.BROWN, false)
		line.name = "Line_%d" % i
		var big := 24
		while big > 17 and Kit.font().get_string_size(Lang.t(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > 436.0:      # (a long name of a level)
			big -= 1
		line.add_theme_font_size_override("font_size", big)
		line.clip_text = true
		card.add_child(line)


## Today at a glance: the time (what was played, what is left), six small numbers, the one thing that matters most, and the way to look at something together.
func _add_today() -> void:
	var card := _panel(TODAY, "Today")
	var now := Facts.today()
	var wide := TODAY.size.x
	card.add_child(Page.words("আজ", 50, Rect2(34, 8, 112, 70)))
	var limit := int(now["limit_min"])
	var played := float(now["played_sec"])
	var time := Page.words(Lang.f("খেলেছে %s", Facts.minutes(played)), 38, Rect2(150, 16, 500, 58), Kit.GREEN)
	time.name = "Played"
	card.add_child(time)
	card.add_child(Page.words(Lang.f("এর মধ্যে শেখায় %s", Facts.minutes(float(now["learned_sec"]))), 25, Rect2(36, 74, 420, 40), Page.SOFT))
	card.add_child(Kit.patch("groove", Vector2(470, 40), Vector2(418, 74)))
	var share := clampf(played / maxf(1.0, float(limit) * 60.0), 0.0, 1.0) if limit > 0 else 0.0
	if share > 0.0:
		card.add_child(Kit.patch("fill", Vector2(maxf(34.0, 458.0 * share), 28), Vector2(424, 80)))
	var left := Page.words(Lang.f("দিনে %s, বাকি %s", [PlayTime.get_option_label(limit), Facts.minutes(float(now["left_sec"]))]) if limit > 0 else "সময়ের সীমা দেওয়া নেই", 27, Rect2(418, 28, 470, 44), Page.BROWN)
	left.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	left.name = "Left"
	card.add_child(left)
	if bool(now["played"]):
		var facts := [["নতুন দেখেছে", now["new"], "i_book"], ["নিজে পেরেছে", now["alone"], "star"], ["সাহায্যে পেরেছে", now["helped"], "i_family"], ["প্রথমবারে ভুল", now["missed"], "i_pencil"], ["ভুল শুধরে নিয়েছে", now["mended"], "i_restore"], ["ঝালাই হয়েছে", now["revised"], "i_book2"]]
		for i in facts.size():
			var at := Vector2(28.0 + 290.0 * (i % 3), 128.0 + 98.0 * (i / 3))
			card.add_child(Kit.patch("row", Vector2(288, 98), at - Vector2(4, 3)))
			card.add_child(Kit.pic(str(facts[i][2]), Vector2(50, 50), at + Vector2(14, 20)))
			var value := Page.words(KidUI.bn(int(facts[i][1])), 40, Rect2(at + Vector2(74, 2), Vector2(200, 54)))
			value.name = "Now_%d" % i
			card.add_child(value)
			card.add_child(Page.words(str(facts[i][0]), 23, Rect2(at + Vector2(74, 52), Vector2(206, 36)), Page.SOFT))
	else:
		var none := Page.words("আজ এখনো খেলা হয়নি। খেললে এখানে আজকের হিসাব আসবে।", 31, Rect2(40, 176, wide - 80.0, 60), Page.SOFT, false)
		none.name = "Nothing"
		card.add_child(none)
	var care := Facts.attention(1)
	card.add_child(Kit.patch("row", Vector2(wide - 44.0, 144), Vector2(24, 330)))
	var heart := Kit.pic("s_heart", Vector2(54, 54), Vector2(42, 368))
	heart.modulate = Kit.CORAL
	card.add_child(heart)
	var first: String = str(care[0]["text"]) if not care.is_empty() else (Lang.f("%sটা জিনিস আবার দেখার দিন এসেছে।", KidUI.bn(int(now["waiting"]))) if int(now["waiting"]) > 0 else "এখন আলাদা করে যত্ন লাগছে, এমন কিছু দেখা যাচ্ছে না।")
	var then: String = str(care[0]["help"]) if not care.is_empty() else ("“আজকের ছোট্ট অভিযান” খেললেই অল্প অল্প করে ঝালাই হয়ে যায়।" if int(now["waiting"]) > 0 else "যেমন চলছে, রোজ অল্প করে চলুক।")
	var tip := Page.words(first, 31, Rect2(112, 338, wide - 160.0, 50))
	tip.name = "Tip"
	card.add_child(tip)
	var help := Page.words(then, 25, Rect2(112, 384, wide - 150.0, 74), Page.BROWN, true, true)
	help.name = "TipHelp"
	card.add_child(help)
	var those := Facts.together()
	_entry = Report.practice_entry()
	if _entry.is_empty():
		_entry = Journey.recommended()
	var go: Button = Kit.PillButton.new().setup("সন্তানের সাথে অনুশীলন করি" if those.size() >= 3 else "চলো শিখি", "green", Vector2(800, 112), 52, "s_arrow", true)
	go.name = "Start"
	go.position = Vector2((wide - 800.0) * 0.5, 492)
	go.pressed.connect(func() -> void:
		if _closing:
			return
		AudioManager.play_ui_sound(AudioManager.ui_click)
		if those.size() < 3:
			practice_requested.emit(_entry)
			return
		var together := TogetherPage.new()
		together.things = those
		together.connect("play_requested", func() -> void:
			var entry := Daily.open()
			practice_requested.emit(entry if not entry.is_empty() else _entry))
		over(together))
	card.add_child(go)


func _open_path() -> void:
	over(PathPage.new())


func _open_care() -> void:
	over(CarePage.new())


func _open_lessons() -> void:
	over(AllLessons.new())


func _open_trouble() -> void:
	over(TroublePage.new())


func _open_history() -> void:
	over(HistoryPage.new())


func _open_tools() -> void:
	over(Tools.new(self))


func _refresh() -> void:
	var tools := get_node_or_null("Tools")
	if tools:
		tools.call("refresh")


func _next_festival() -> void:
	Festival.cycle_override()
	_refresh()
	changed.emit()


## (A tap beside the panels does not close this page.)
func _gui_input(_event: InputEvent) -> void:
	pass


func _exit_tree() -> void:
	ListenManager.hush_letter()


# =============================================================================
# What the settings ask for
# =============================================================================


## A page whose answers count at once; the cards show them when it closes.
func _choose(page_title: String, groups: Array, intro: String = "") -> void:
	var page: Control = ChoicePopup.new(page_title, groups, intro)
	page.name = "Choice"
	page.connect("closed", func() -> void:
		_refresh()
		changed.emit())
	over(page)


func _open_time() -> void:
	var names: Array = []
	for minutes in PlayTime.OPTIONS:
		names.append(PlayTime.get_option_label(minutes))
	_choose("খেলার সময়", [{"title": "দিনে কতক্ষণ খেলবে?", "ids": PlayTime.OPTIONS.map(func(m: int) -> String: return str(m)), "names": names,
		"chosen": str(PlayTime.get_limit_minutes()), "set": func(id: String) -> void: PlayTime.set_limit_minutes(int(id))}], "গল্প, খেলা, দৌড়, গ্রাম: সব মিলিয়ে হিসাব। বড়দের পাতা ধরা হয় না।")


func _open_speed() -> void:
	_choose("খেলার গতি", [{"title": "দৌড় কত জোরে হবে?", "ids": PlayDifficulty.IDS, "names": PlayDifficulty.IDS.map(func(id: String) -> String: return PlayDifficulty.get_label(id)),
		"notes": DIFFICULTY_NOTES, "chosen": PlayDifficulty.get_id(), "set": PlayDifficulty.set_id}])


func _open_settings() -> void:
	over(SettingsScript.new())


## Learning help (age, Arabic level), apart from the ride's speed.
func _open_learning_settings() -> void:
	over(LearningSettingsScript.new())


func _open_family() -> void:
	var corner := Control.new()
	corner.set_script(FamilyCornerScript)
	corner.connect("mode_changed", func() -> void: changed.emit())
	over(corner)


## "গেমের যাত্রা": the whole game at a glance for a parent.
func _open_game_journey() -> void:
	var screen := Control.new()
	screen.name = "GameJourney"
	screen.set_script(GameJourneyScript)
	over(screen)


func _toggle_all_stages() -> void:
	ListenManager.set_all_unlocked(not ListenManager.is_all_unlocked())
	_refresh()
	changed.emit()


func _ask_wipe() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var gate := Control.new()
	gate.name = "Gate"
	gate.set_script(ParentGateScript)
	gate.set("subtitle", "অগ্রগতি মোছার আগে")
	gate.connect("passed", func() -> void:
		var what: Control = WipePopup.new()
		what.connect("chosen", _ask_sure)
		over(what))
	over(gate)


## Once more, with the name of the child: nobody wipes by a slip of the finger.
func _ask_sure(only_learning: bool) -> void:
	var who := HeroProfile.get_hero_name()
	var of := Lang.f("%s-এর ", who) if not who.is_empty() else ""
	var sure: Control = ConfirmPopup.new(Lang.f("%sশেখার হিসাব মুছবেন?", of) if only_learning else Lang.f("%sপুরো অভিযান মুছবেন?", of),
		"লেভেল আর তারা থাকবে, শুধু শেখার হিসাব নতুন করে শুরু হবে।" if only_learning else "সব লেভেল, তারা, পুরস্কার আর সনদ মুছে গিয়ে একদম প্রথম থেকে শুরু হবে।", "মুছুন")
	sure.connect("agreed", func() -> void: _start_again(ProgressStore.wipe_learning() if only_learning else ProgressStore.wipe()))
	over(sure)


func _ask_restore() -> void:
	var sure: Control = ConfirmPopup.new("আগের অগ্রগতি ফেরাবেন?",
		"মোছার আগে যা ছিল সব ফিরে আসবে। এখনকার অগ্রগতি তার জায়গায় রাখা থাকবে।", "ফেরান")
	sure.connect("agreed", _restore)
	over(sure)


func _restore() -> void:
	_start_again(ProgressStore.restore())


## The home screen opens anew with the progress there is now.
func _start_again(done: bool) -> void:
	if not done:
		over(ConfirmPopup.new("হলো না", "ফোনে কপি রাখা যায়নি, তাই কিছু বদলানো হয়নি। একটু জায়গা খালি করে আবার চেষ্টা করুন।", "আচ্ছা"))
		return
	changed.emit()
	if get_tree().current_scene and get_tree().current_scene.scene_file_path == "res://scenes/main_menu.tscn":
		SceneManager.change_scene("res://scenes/main_menu.tscn")
	else:
		_refresh()
