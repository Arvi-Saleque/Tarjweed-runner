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
const Journey = preload("res://scripts/learning/journey.gd")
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
var _cards: Array[Control] = []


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
	var ways: Array = [["Lessons", "i_book", "সব পাঠ", _open_lessons], ["Trouble", "i_pencil", "ভুল ও পরামর্শ", _open_trouble], ["History", "i_chart", "খেলার হিসাব", _open_history]]
	for i in ways.size():
		var way: Button = Kit.PressButton.new()
		way.name = "Way_%s" % ways[i][0]
		way.size = Vector2(440, 86)
		way.position = Vector2(100.0 + 480.0 * float(i), 802)
		var face := way.get("face") as Control
		way.add_child(face)
		face.add_child(Kit.patch("pill_cream", way.size + Vector2(12, 14), Vector2(-6, -4)))
		face.add_child(Kit.pic(str(ways[i][1]), Vector2(66, 66), Vector2(30, 6)))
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
	var missions := Page.words("%sটির মধ্যে %sটি মিশন শেষ" % [KidUI.bn(int(now["of"])), KidUI.bn(int(now["done"]))], 32, Rect2(20, 312, 430, 46), Kit.INK, false)
	missions.name = "Missions"
	card.add_child(missions)
	card.add_child(Kit.patch("groove", Vector2(400, 38), Vector2(35, 358)))
	var share := float(int(now["done"])) / maxf(1.0, float(int(now["of"])))
	if share > 0.0:
		card.add_child(Kit.patch("fill", Vector2(maxf(36.0, 388.0 * share), 27), Vector2(41, 364)))
	var facts := [["star", VehicleCatalog.total_stars(), "তারা"], ["i_book", now["letters"], "হরফ শেখা"], ["i_book2", now["words"], "শব্দ শেখা"]]
	for i in facts.size():
		var x := 24.0 + 142.0 * float(i)
		card.add_child(Kit.pic(str(facts[i][0]), Vector2(46, 46), Vector2(x + 14, 404)))
		var value := Page.words(KidUI.bn(int(facts[i][1])), 38, Rect2(x + 64, 398, 74, 56))
		value.name = "Fact_%d" % i
		card.add_child(value)
		card.add_child(Page.words(str(facts[i][2]), 24, Rect2(x, 446, 138, 34), Page.SOFT, false))
	var last := str(now["last"])
	var lines: Array[String] = ["%sসব মিলিয়ে %s / %s মিশন" % ["%s: " % hero_name if not hero_name.is_empty() else "", KidUI.bn(int(now["all_done"])), KidUI.bn(int(now["all_of"]))]]
	if not str(now["mission"]).is_empty():
		lines.append("এখনকার মিশন: %s" % now["mission"])
	if not last.is_empty():
		lines.append("শেষ পাঠ: %s" % last)
	for i in lines.size():
		var line := Page.words(lines[i], 26, Rect2(16, 488.0 + 38.0 * float(i), 438, 40), Page.BROWN, false)
		line.name = "Line_%d" % i
		line.clip_text = true
		card.add_child(line)


func _add_today() -> void:
	var card := _panel(TODAY, "Today")
	card.add_child(Page.words("আজকের অনুশীলন", 54, Rect2(40, 22, TODAY.size.x - 80.0, 76), Kit.INK, false))
	_entry = Report.practice_entry()
	var ready := not _entry.is_empty()
	var why := Page.words(_why() if ready else "", 31, Rect2(40, 92, TODAY.size.x - 80.0, 48), Page.BROWN, false)
	why.name = "Why"
	card.add_child(why)
	if ready:
		var items: Array[String] = []
		items.assign(_entry["review"])
		var shape: float = LessonPage._shape_of(items[0]) * (0.80 if items.size() > 3 else 1.0)
		var table := Rect2(800.0 - (TODAY.size.x - 60.0) * 0.5, 146, TODAY.size.x - 60.0, 320)
		var places := LessonPage.layout(items.size(), shape, table)
		for i in items.size():
			var letter: Button = LessonCard.new().setup(items[i], places[i].size)
			letter.position = places[i].position - Vector2(800.0 - TODAY.size.x * 0.5, 0)
			letter.connect("asked", _hear.bind(letter))
			card.add_child(letter)
			_cards.append(letter)
	else:
		_entry = Journey.recommended()
		var none := Page.words("কয়েকটা হরফ শেখা হলে এখানে শিশুর জন্য রোজ ৩ থেকে ৫ মিনিটের অনুশীলন তৈরি থাকবে।", 40, Rect2(90, 180, TODAY.size.x - 180.0, 230), Page.SOFT, false, true)
		none.name = "Nothing"
		card.add_child(none)
	var go: Button = Kit.PillButton.new().setup("অনুশীলন শুরু" if ready else "চলো শিখি", "green", Vector2(760, 116), 60, "s_arrow", true)
	go.name = "Start"
	go.position = Vector2((TODAY.size.x - 760.0) * 0.5, 484)
	go.pressed.connect(func() -> void:
		if _closing:
			return
		AudioManager.play_ui_sound(AudioManager.ui_click)
		practice_requested.emit(_entry))
	card.add_child(go)


## Why these ones, in a few words.
func _why() -> String:
	var items: Array = _entry["review"]
	for pair in Report.mixed_pairs(20):
		if items.has(pair["a"]) and items.has(pair["b"]):
			return "%s আর %s মাঝে মাঝে গুলিয়ে যায়, তাই আজ পাশাপাশি" % [Report.name_of(pair["a"]), Report.name_of(pair["b"])]
	if items.any(func(id: String) -> bool: return Report.status(id) == Report.PRACTICE):
		return "এগুলো আরেকটু অনুশীলন চায়, ৩ থেকে ৫ মিনিট"
	return "শেখা হরফ ঝালাই, ৩ থেকে ৫ মিনিট"


## One card is heard at a time.
func _hear(card: Button) -> void:
	for other in _cards:
		other.call("calm_down")
	card.call("light_up")
	ListenManager.play_letter_sound(str(card.get("item_id")))
	var rest := card.create_tween()
	rest.tween_interval(1.6)
	rest.tween_callback(card.call.bind("calm_down"))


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
	var of := "%s-এর " % who if not who.is_empty() else ""
	var sure: Control = ConfirmPopup.new("%sশেখার হিসাব মুছবেন?" % of if only_learning else "%sপুরো অভিযান মুছবেন?" % of,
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
