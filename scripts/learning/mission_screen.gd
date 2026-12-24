extends Control
## MissionScreen - one mission of a Learning World, step by step, with Doel
## at the child's side the whole way:
##   1 intro     the story, then the new letters, big, heard and named
##   2 practice  a short untimed game with the mission's letters
##   3 run       the adventure in the child's ride (runner, car, bike,
##               boat or plane): the story goal fills with every right letter
##   4 special   a special challenge (some missions)
##   5 check     the learning check: alone, no help, no clock
##               (what was mixed up is then shown once more, side by side)
##   6 celebrate stars, Doel's story ending and the rewards
## Every step starts from a card with one big ▶, so the child is never
## rushed. The run leaves this screen for the 3D game; MissionSession keeps
## the place and the home screen opens the mission again afterwards.

signal closed
signal run_requested(stage: int, level: int)
signal village_requested
signal next_requested
signal home_requested      # ✕ (← and the phone's Back: closed, back to where it was begun)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VillagePieces = preload("res://scripts/story/village_pieces.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const STEP_LINES := {"intro": "tut_step_intro", "practice": "tut_step_practice", "run": "tut_step_run",
	"special": "tut_step_special", "check": "tut_step_check", "celebrate": "tut_step_celebrate"}
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const LearningCheckScript = preload("res://scripts/learning/activities/learning_check.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const LessonPage = preload("res://scripts/learning/premium/lesson_page.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const VillageWorldScript = preload("res://scripts/learning/village/village_world.gd")

const ACTIVITIES := {
	"firefly": "res://scripts/ui/mini_games/firefly_catch.gd",
	"boat_race": "res://scripts/ui/mini_games/boat_race.gd",
	"butterfly": "res://scripts/ui/mini_games/butterfly_catch.gd",
	"trace": "res://scripts/ui/mini_games/letter_trace.gd",
	"dots": "res://scripts/learning/activities/letter_dots.gd",
	"detective": "res://scripts/learning/activities/sound_detective.gd",
	"memory": "res://scripts/learning/activities/memory_match.gd",
	"puzzle": "res://scripts/learning/activities/letter_puzzle.gd",
	"fishing": "res://scripts/learning/activities/fishing.gd",
	"treasure": "res://scripts/learning/activities/treasure_hunt.gd",
	"nest": "res://scripts/learning/activities/doel_nest.gd",
	"train": "res://scripts/learning/activities/alphabet_train.gd",
	"fruit": "res://scripts/learning/activities/fruit_garden.gd",
	"balloon": "res://scripts/learning/activities/balloon_adventure.gd",
	"rainbow": "res://scripts/learning/activities/build_rainbow.gd",
	"hideseek": "res://scripts/learning/activities/hide_seek.gd",
	"cloud": "res://scripts/learning/activities/cloud_adventure.gd",
	"shop": "res://scripts/learning/activities/little_shop.gd",
	"home": "res://scripts/learning/activities/guide_doel_home.gd",
	"teacher": "res://scripts/learning/activities/teacher.gd",
	# World 2 (হরফের বন্ধুত্ব): one workshop with six hands-on games, and
	# the memory and teacher games in their joined-letters versions.
	"join": "res://scripts/learning/activities/join_world.gd",
	"morph": "res://scripts/learning/activities/join_world.gd",
	"jtrain": "res://scripts/learning/activities/join_world.gd",
	"missing": "res://scripts/learning/activities/join_world.gd",
	"separate": "res://scripts/learning/activities/join_world.gd",
	"bridge": "res://scripts/learning/activities/join_world.gd",
	"family": "res://scripts/learning/activities/memory_match.gd",
	"wrongjoin": "res://scripts/learning/activities/teacher.gd",
	# Worlds 3-4 (Qaida lessons 3-4): one workshop, and the teacher game
	# with marks.
	"door": "res://scripts/learning/activities/qaida_world.gd",
	"path": "res://scripts/learning/activities/qaida_world.gd",
	"stars": "res://scripts/learning/activities/qaida_world.gd",
	"mqtrain": "res://scripts/learning/activities/qaida_world.gd",
	"mqseparate": "res://scripts/learning/activities/qaida_world.gd",
	"factory": "res://scripts/learning/activities/qaida_world.gd",
	"compare": "res://scripts/learning/activities/qaida_world.gd",
	"road": "res://scripts/learning/activities/qaida_world.gd",
	"missingh": "res://scripts/learning/activities/qaida_world.gd",
	"selfread": "res://scripts/learning/activities/qaida_world.gd",
	"pair": "res://scripts/learning/activities/qaida_world.gd",
	"wrongmark": "res://scripts/learning/activities/teacher.gd",
}
const ACTIVITY_ICONS := {
	"firefly": "firefly", "boat_race": "boat_race", "butterfly": "butterfly", "trace": "trace",
	"dots": "trace", "detective": "story", "memory": "album", "puzzle": "certificate",
	"fishing": "ghat", "treasure": "treasure", "nest": "nest", "train": "village", "fruit": "flower",
	"balloon": "butterfly", "rainbow": "fair", "hideseek": "village", "cloud": "beach", "shop": "fair",
	"home": "home", "teacher": "certificate",
	"join": "story", "morph": "trace", "jtrain": "village", "missing": "treasure", "separate": "ghat",
	"bridge": "village", "family": "album", "wrongjoin": "certificate",
	"door": "home", "path": "firefly", "stars": "fair", "mqtrain": "village", "mqseparate": "ghat",
	"factory": "trace", "compare": "story", "road": "village", "missingh": "treasure",
	"wrongmark": "certificate", "selfread": "story", "pair": "fair",
}
const STEP_NAMES := {"intro": "পরিচয়", "practice": "খেলা", "run": "অভিযান", "special": "চ্যালেঞ্জ",
	"check": "নিজে নিজে", "celebrate": "উৎসব"}
## Doel's corner (in the maktab her words come from where she sits).
const DOEL_CORNER := Vector2(110, 800)
const RUN_NEEDED := {"4-5": 5, "6-7": 6, "8-10": 7}

var mission: Dictionary = {}
var _root: Control
var _content: Control
var _doel: Control
var _dots: HBoxContainer
var _steps: Array[String] = []
var _activity: Control
var _new_rewards: Array[String] = []
var _stars: int = 0
var _classroom: Control
var _way_in: Control        # takes the tap that skips the way into the maktab
var _lesson: Control        # the letters' page (LessonPage), while it shows
var _goal: Control
var _left: Control          # the buttons of the two edges (see _fit)
var _right: Control


class PieceArt extends Control:
	var reward: String = ""
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var c := size * 0.5
		if Rewards.kind_of(reward) == "village":
			VillagePieces.draw_piece(self, reward, Vector2(c.x, size.y - 12), 0.85, t)
		elif Rewards.kind_of(reward) == "milestone":
			VillagePieces.draw_piece(self, Rewards.look_of(reward), Vector2(c.x, size.y - 12), 0.75, t)
		elif reward == "gold_paint":
			draw_circle(c, size.x * 0.32, Color("E3A41E"))
			draw_circle(c + Vector2(-10, -10), size.x * 0.1, Color(1, 1, 1, 0.6))
		else:
			var letter := ""
			if reward.begins_with(Rewards.STAR_PREFIX):
				letter = str(ListenManager.get_letter(reward.substr(Rewards.STAR_PREFIX.length())).get("letter", ""))
			CollectibleArt.draw(self, Rewards.look_of(reward), c, size.x * 0.36, t, letter)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if mission.is_empty():
		mission = MissionSession.active
	if MissionSession.active.get("id", "") != mission.get("id", "") or not MissionSession.is_active():
		MissionSession.start(mission, Mastery.weak_letters(10, Curriculum.world_of(mission)))
	_steps = ["intro", "practice", "run"]
	if not str(mission.get("special", "")).is_empty():
		_steps.append("special")
	_steps.append_array(["check", "celebrate"])

	_root = KidUI.make_screen(self, Color(0.04, 0.1, 0.05, 0.12))
	_build_frame()
	resized.connect(_fit)
	_fit()
	_show_step(MissionSession.step if not MissionSession.step.is_empty() else "intro")
	KidUI.open_screen(self, _root)


## The board of 1600x900 in the middle; the round buttons go out to the edges.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_left.position = -spare
	_right.position = Vector2(spare.x, -spare.y)
	_root.get_node("Ribbon").position.y = 8.0 - spare.y
	if _classroom and is_instance_valid(_classroom) and MaktabStage.of(_classroom) and _way_in == null:
		MaktabStage.of(_classroom).call("settle")


## A game covers the cards and the maktab behind them: they are not drawn meanwhile.
func _process(_delta: float) -> void:
	if _classroom and is_instance_valid(_classroom):
		_place_doel()
	var covered := _activity != null and is_instance_valid(_activity) and _activity.is_inside_tree()
	_root.visible = not covered
	if _classroom and is_instance_valid(_classroom):
		_classroom.visible = not covered
		_classroom.call("freeze", covered)


## Doel sits on the carpet; her words stand over her, at the free wall.
func _place_doel() -> void:
	var room := MaktabStage.of(_classroom)
	if room == null or _root.scale.x <= 0.0:
		return
	var at: Vector2 = (room.call("doel_spot") - _root.position) / _root.scale.x
	_doel.call("set_home", at)
	_doel.set("bubble_offset", Vector2(22.0 - _root.position.x / _root.scale.x, 222.0) - at)


func _build_frame() -> void:
	_left = Control.new()
	_right = Control.new()
	_root.add_child(GameFrame.ribbon(str(mission.get("title", ""))))
	for edge: Control in [_left, _right]:
		edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_root.add_child(edge)
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(_close)
	_left.add_child(back)
	var close: Button = Kit.RoundButton.new().setup("red", 100.0, "s_cross", 0.72)
	close.name = "Close"
	close.position = Vector2(1478, 18)
	close.pressed.connect(_go_home)
	_right.add_child(close)
	_dots = GameFrame.steps_row()
	_root.add_child(_dots)
	_content = Control.new()
	_content.size = KidUI.BASE_SIZE
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_content)
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("home", Vector2(110, 810))
	_root.add_child(_doel)


func _update_dots(current: String) -> void:
	GameFrame.fill_steps(_dots, _steps, current)
	for i in _steps.size():
		(_dots.get_child(_dots.get_child_count() - _steps.size() + i) as Control).tooltip_text = str(STEP_NAMES.get(_steps[i], _steps[i]))


func _clear() -> void:
	_close_classroom()
	if _goal and is_instance_valid(_goal):
		_goal.queue_free()
	_goal = null
	for child in _content.get_children():
		child.queue_free()
	_doel.call("go_home")
	_doel.call("hide_help")


func _show_step(step: String) -> void:
	if not _steps.has(step):
		step = "intro"
	MissionSession.step = step
	_clear()
	_update_dots(step)
	match step:
		"intro":
			_show_intro()
		"practice", "special":
			_show_activity_card(step)
		"run":
			_show_run_card()
		"check":
			_show_check_card()
		"celebrate":
			_show_celebrate()


func current_step() -> String:
	return MissionSession.step


func _next_step() -> void:
	var i := _steps.find(MissionSession.step)
	_show_step(_steps[mini(i + 1, _steps.size() - 1)])


# =============================================================================
# 1 Intro: the story and the letters
# =============================================================================

func _letters_new() -> Array[String]:
	var out: Array[String] = []
	for id in mission.get("new", []):
		out.append(str(id))
	return out


func _show_intro() -> void:
	var id := str(mission.get("id", ""))
	var world := Curriculum.world_of(mission)
	var joined := world == Curriculum.WORLD_JOINED
	var story_line := "journey_revision" if bool(mission.get("revision", false)) else "%s_intro" % id
	var shown := _letters_new()
	var is_new := not shown.is_empty()
	if not is_new:
		for letter_id in Curriculum.mission_letters(mission):
			if shown.size() >= (9 if joined else 7):
				break
			shown.append(letter_id)
	_open_classroom()
	var room := MaktabStage.of(_classroom)
	var page: Control = LessonPage.new().setup(shown, _doel, room)
	page.connect("go", _next_step)
	_content.add_child(page)
	_lesson = page
	_doel.set("avoid_source", func() -> Array[Rect2]:
		var out: Array[Rect2] = [Rect2(400, 740, 800, 140)]
		for card: Control in page.get("cards"):
			out.append(Rect2(card.position, card.size))
		return out)
	_add_story_goal(id, world)
	# New letters introduce themselves one after the other (after Doel's
	# tour of a mission's steps, the very first time).
	var begin := func() -> void:
		if not is_inside_tree() or MissionSession.step != "intro":
			return
		_doel.call("say", story_line, "", 4.5)
		if joined:
			_doel.call("say_next", "intro_forms" if is_new else "intro_review", "", 4.0)
		if not is_new:
			return
		if not Journey.is_done(id):
			if world == Curriculum.WORLD_MUQ:
				_doel.call("say_next", "intro_mq", "", 4.0)
			elif world == Curriculum.WORLD_LETTERS:
				_doel.call("say_next", "intro_new_letters", "", 4.0)
		page.call("introduce")
	var tiles: Array[Control] = page.get("cards")
	_walk_in(func() -> void:
		page.call("arrive")
		if Tutorial.due("mission"):
			_start_mission_tour.call_deferred(tiles, page.get("go_button"), begin)
		else:
			begin.call())


## The village story: what this mission will build at home (small, at the top right).
func _add_story_goal(id: String, world: String) -> void:
	if bool(mission.get("revision", false)) or Journey.is_passed(id):
		return
	var step := VillageStory.step_for(int(Journey.done_count(world)) + 1, world)
	if step.is_empty():
		return
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := KidUI.make_style(Kit.CREAM, Kit.GOLD, 3, 24, 8)
	style.content_margin_left = 20
	style.content_margin_right = 20
	pill.add_theme_stylebox_override("panel", style)
	var story := Kit.label("এবার গ্রামে আসবে:\n%s" % str(step[2]), 24)
	story.name = "StoryGoal"
	story.add_theme_constant_override("line_spacing", -8)
	pill.add_child(story)
	_right.add_child(pill)
	_goal = pill
	pill.reset_size()
	pill.position = Vector2(1578.0 - pill.size.x, 142)


## Doel's first-mission tour: the six steps on the trail at the top, the
## letter cards and the round ▶ (once; then the letters come in).
func _start_mission_tour(tiles: Array[Control], go: Control, then: Callable) -> Control:
	var steps: Array = [{"target": _dots, "line": "tut_mission_steps", "gesture": "look"}]
	var dots := _dots.get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	for i in mini(dots.size(), _steps.size()):
		var line := str(STEP_LINES.get(_steps[i], ""))
		if not line.is_empty():
			steps.append({"target": dots[i], "line": line, "gesture": "look"})
	if not tiles.is_empty():
		steps.append({"target": tiles[0], "line": "tut_card_tap"})
	steps.append({"target": go, "line": "tut_mission_play"})
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "mission"
	tour.host_doel = _doel
	tour.steps = steps
	tour.finished.connect(func(_skipped: bool) -> void: then.call())
	add_child(tour)
	return tour


## The maktab classroom in 3D behind the intro (only while it shows).
func _open_classroom() -> void:
	if _classroom and is_instance_valid(_classroom):
		return
	_classroom = Stage3DScript.new()
	_classroom.name = "Classroom"
	_classroom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_classroom)
	move_child(_classroom, 1)
	MaktabStage.build(_classroom, true)
	_classroom.call("join_still")
	var room := MaktabStage.of(_classroom)
	room.call("settle")
	if _doel:
		# One Doel on the screen: she sits in the class, on her own perch.
		room.call("seat_doel", _doel)
		_doel.set("show_bird", false)
		_doel.call("set_bubble_width", 270.0)
		_place_doel()


## The camera comes from the hero's open book back to the whole class while the
## cards wait; a tap skips it. then: the lesson begins.
func _walk_in(then: Callable) -> void:
	if not MaktabStage.ways_in:
		then.call()
		return
	_content.modulate.a = 0.0
	_way_in = Control.new()
	_way_in.name = "WayIn"
	_way_in.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_way_in.offset_top = 130.0   # the close button stays in reach
	_root.add_child(_way_in)
	var room := MaktabStage.of(_classroom)
	_way_in.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			room.call("skip_enter"))
	_root.move_child(_way_in, _content.get_index() + 1)
	room.call("enter", func() -> void:
		_way_in.queue_free()
		_way_in = null
		create_tween().tween_property(_content, "modulate:a", 1.0, 0.25)
		then.call())


func _close_classroom() -> void:
	if _way_in:
		_way_in.queue_free()
		_way_in = null
		_content.modulate.a = 1.0
	if _doel and _classroom and is_instance_valid(_classroom) and MaktabStage.of(_classroom):
		_doel.set("show_bird", true)
		_doel.call("set_home", DOEL_CORNER)
		_doel.set("bubble_offset", Vector2(64, -64))
		_doel.call("set_bubble_width", 380.0)
		_doel.set("avoid_source", Callable())
		_lesson = null
	if _classroom and is_instance_valid(_classroom):
		_classroom.queue_free()
	_classroom = null


# =============================================================================
# 2 / 4 Practice and the special challenge
# =============================================================================

func _show_activity_card(step: String) -> void:
	var activity := str(mission.get(step, "firefly"))
	_doel.call("say", "practice_start" if step == "practice" else "special_start")
	var card := _make_step_card(str(ACTIVITY_ICONS.get(activity, "firefly")),
		str(Curriculum.ACTIVITY_NAMES.get(activity, "")), VoiceLines.text(_act_line(activity)))
	var go := card.find_child("Go", true, false) as Button
	go.pressed.connect(_launch_activity.bind(step, activity))


func _make_step_card(icon_kind: String, title: String, line: String) -> Control:
	_open_classroom()
	var panel := _make_panel(Rect2(480, 214, 640, 646))
	var disc := Kit.pic("disc_cream", Vector2(238, 238), Vector2(201, 26))
	panel.add_child(disc)
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", icon_kind)
	icon.size = Vector2(150, 150)
	icon.position = Vector2(245, 66)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(icon)
	var name_label := Kit.label(title, 56)
	name_label.position = Vector2(20, 262)
	name_label.size = Vector2(600, 74)
	panel.add_child(name_label)
	var line_label := Kit.label(line, 34, Color("4A5B4E"))
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.add_theme_constant_override("line_spacing", -14)
	line_label.position = Vector2(52, 340)
	line_label.custom_minimum_size = Vector2(536, 150)
	line_label.set_deferred("size", Vector2(536, 150))
	panel.add_child(line_label)
	var go: Button = Kit.PillButton.new().setup("চলো", "green", Vector2(320, 116), 60, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(160, 500)
	panel.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
	return panel


## A cream panel with a golden rim between the imam and the child.
func _make_panel(box: Rect2) -> Control:
	var panel := Control.new()
	panel.position = box.position
	panel.size = box.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(Kit.patch("panel", box.size + Vector2(30, 34), Vector2(-15, -12)))
	_content.add_child(panel)
	_doel.set("avoid_source", func() -> Array[Rect2]: return [box] as Array[Rect2])
	return panel


## Doel's line for a game: a World may have its own (World 6 spells words
## where World 3 joined letters).
func _act_line(activity: String) -> String:
	var own := "act_%s_%s" % [activity, Curriculum.world_of(mission)]
	return own if not VoiceLines.text(own).is_empty() else "act_%s" % activity


func _mission_letters() -> Array[String]:
	return Curriculum.mission_letters(mission)


func _launch_activity(step: String, activity: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var path := str(ACTIVITIES.get(activity, ACTIVITIES["firefly"]))
	var game := Control.new()
	game.set_script(load(path))
	game.set("pool_override", _mission_letters())
	game.set("mission_mode", true)
	game.set("rounds_total", AgePreset.rounds())
	game.set("intro_line", _act_line(activity))
	game.set("activity_id", activity)
	game.set("word_bank", Curriculum.mission_words(mission))
	game.connect("finished", func(result: Dictionary) -> void:
		MissionSession.results[step] = result
		_activity = null
		_next_step())
	game.connect("closed", func() -> void:
		_activity = null
		_show_step(step))
	_frame_game(game, step)


# =============================================================================
# 3 The run
# =============================================================================

func _show_run_card() -> void:
	var kind := str(mission.get("kind", "bridge"))
	var touring := Tutorial.due("run")
	if not touring:
		_doel.call("say", "run_%s" % kind, "", 4.0)
	_open_classroom()
	var panel := _make_panel(Rect2(330, 214, 940, 646))
	var title := Kit.label("অভিযান: %s" % str(Curriculum.KIND_NAMES.get(kind, "")), 54)
	title.position = Vector2(20, 26)
	title.size = Vector2(900, 72)
	panel.add_child(title)
	var ask := Kit.label("কীসে চড়ে যাবে?", 36, Color("4A5B4E"))
	ask.position = Vector2(20, 104)
	ask.size = Vector2(900, 50)
	panel.add_child(ask)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	row.position = Vector2(20, 214)
	row.size = Vector2(900, 220)
	panel.add_child(row)
	if MissionSession.ride.is_empty():
		var suggested := str(mission.get("ride", ""))
		MissionSession.ride = suggested if AdventureMode.MODES.has(suggested) else AdventureMode.get_mode()
	for ride in AdventureMode.MODES:
		var chosen: bool = ride == MissionSession.ride
		var chip: Button = Kit.CardButton.new().setup(Vector2(156, 212), chosen)
		chip.name = "Ride_%s" % ride
		var art := chip.get("face") as Control
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", ride)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(20, 26)
		icon.size = Vector2(116, 110)
		art.add_child(icon)
		var label := Kit.label(AdventureMode.get_mode_name(ride), 32)
		label.position = Vector2(0, 146)
		label.size = Vector2(156, 48)
		art.add_child(label)
		if ride == str(mission.get("ride", "")):
			KidUI.add_new_tag(chip, Vector2(-14, -22), "দোয়েল বলে")
		chip.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			MissionSession.ride = ride
			_show_step("run"))
		row.add_child(chip)
	var go: Button = Kit.PillButton.new().setup("চলো যাই", "green", Vector2(400, 116), 56, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(270, 500)
	go.pressed.connect(_launch_run)
	panel.add_child(go)
	KidUI.breathe(go, 0.03, 1.8)
	if touring:
		# The first run: Doel shows how to steer (swipe, or tap a card).
		var tour := CoachOverlayScript.new()
		tour.name = "CoachOverlay"
		tour.tour_id = "run"
		tour.host_doel = _doel
		tour.steps = [
			{"target": panel, "line": "run_%s" % kind, "gesture": "look"},
			{"picture": "lanes", "line": "tut_run_how", "gesture": "swipe"},
			{"target": go, "line": "tut_home_go", "go": true, "action": _launch_run},
		]
		add_child.call_deferred(tour)


## Sets up the mission's run and asks the home screen to start it.
func _launch_run() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var focus := _letters_new()
	var earlier: Array[String] = []
	for id in Curriculum.mission_letters(mission):
		if not focus.has(id):
			earlier.append(id)
	if focus.is_empty():
		focus = earlier
		earlier = []
	var festival := str(mission.get("kind", "")) == "festival"
	var needed := int(RUN_NEEDED.get(AgePreset.get_age(), 6)) + (1 if festival else 0)
	ListenManager.mission_run = {
		"id": str(mission.get("id", "")), "title": str(mission.get("title", "")),
		"kind": str(mission.get("kind", "bridge")), "focus": focus, "earlier": earlier,
		"config": {"lanes": AgePreset.run_lanes(), "correct_needed": needed, "speed": 8.5,
			"gate_gap": 60.0, "similar_chance": 0.55 if festival else 0.3,
			"review_earlier": not earlier.is_empty(), "with_earlier": not earlier.is_empty()},
	}
	ListenManager.mission_result = {}
	AdventureMode.set_mode(MissionSession.ride if AdventureMode.MODES.has(MissionSession.ride) else AdventureMode.RUNNER)
	MissionSession.awaiting_run = true
	MissionSession.auto_open = true
	var chapter := Curriculum.chapter(int(mission.get("chapter", 1)))
	var stage: int = clampi(int(chapter.get("stage", 1)), 1, 5)
	run_requested.emit(stage, 1)


## Back from the run (called by the home screen).
func on_run_returned() -> void:
	MissionSession.awaiting_run = false
	var result: Dictionary = ListenManager.mission_result.duplicate(true)
	ListenManager.mission_run = {}
	ListenManager.mission_result = {}
	if result.is_empty():
		_show_step("run")
		return
	MissionSession.results["run"] = result
	var i := _steps.find("run")
	_show_step(_steps[i + 1])


# =============================================================================
# 5 The learning check
# =============================================================================

func _show_check_card() -> void:
	_doel.call("say", "check_start", "", 4.0)
	var card := _make_step_card("report", "নিজে নিজে", "এবার দোয়েল চুপ করে দেখবে। যত সময় লাগে নাও।")
	(card.find_child("Go", true, false) as Button).pressed.connect(_launch_check)


func _launch_check() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var check := Control.new()
	check.set_script(LearningCheckScript)
	check.set("pool_override", _mission_letters())
	check.set("mission_mode", true)
	check.set("rounds_total", AgePreset.check_questions(int(mission.get("check", 5))))
	check.connect("finished", func(result: Dictionary) -> void:
		result["mixed"] = check.get("mixed")
		MissionSession.results["check"] = result
		_activity = null
		_next_step())
	check.connect("closed", func() -> void:
		_activity = null
		_show_step("check"))
	_frame_game(check, "check")


## A game stands in the same frame as the lesson: the mission's name and steps on
## top, back to this step's card, and home.
func _frame_game(game: Control, step: String) -> void:
	game.set("frame_title", str(mission.get("title", "")))
	game.set("frame_steps", _steps)
	game.set("frame_step", step)
	game.connect("home_requested", func() -> void:
		_activity = null
		_go_home())
	_activity = game
	add_child(game)


# =============================================================================
# 6 Celebrate
# =============================================================================

## Stars come from the check (what the child knows alone); a missing check
## falls back to the run.
static func stars_for(results: Dictionary) -> int:
	var check: Dictionary = results.get("check", {})
	if not check.is_empty():
		var rounds := maxi(1, int(check.get("rounds", 1)))
		var acc := float(rounds - int(check.get("mistakes", 0))) / float(rounds)
		if acc >= 0.85:
			return 3
		return 2 if acc >= 0.6 else 1
	return clampi(int((results.get("run", {}) as Dictionary).get("stars", 1)), 1, 3)


## The mission is saved first: whoever leaves from the look back loses nothing.
func _show_celebrate() -> void:
	_stars = stars_for(MissionSession.results)
	_new_rewards = Journey.complete(mission, _stars, MissionSession.weak_before)
	var mixed: Array = (MissionSession.results.get("check", {}) as Dictionary).get("mixed", [])
	if mixed.is_empty():
		_show_party()
	else:
		_show_review(mixed.slice(0, 3))


## What was mixed up in the check, one pair after the other, side by side and to
## hear: no question, nothing is counted. "চলো" leads on, at last to the celebration.
func _show_review(pairs: Array) -> void:
	_update_dots("check")
	_open_classroom()
	var page: Control = LessonPage.new().setup_pair(pairs[0], _doel, MaktabStage.of(_classroom))
	page.name = "Review"
	page.connect("go", func() -> void:
		if pairs.size() > 1:
			page.queue_free()   # (the maktab stays)
			_show_review(pairs.slice(1))
			return
		_clear()
		_update_dots("celebrate")
		_show_party())
	_content.add_child(page)
	_lesson = page
	_doel.set("avoid_source", func() -> Array[Rect2]:
		var out: Array[Rect2] = [Rect2(400, 740, 800, 140), Rect2(500, 192, 600, 80)]
		for card: Control in page.get("cards"):
			out.append(Rect2(card.position, card.size))
		return out)
	_doel.call("say", "try_again_1", "", 2.0)
	page.call("arrive")
	page.call("introduce", 1.2)


func _show_party() -> void:
	var id := str(mission.get("id", ""))
	var revision := bool(mission.get("revision", false))
	# Doel stands at the left; her words are over her, away from the new piece and the buttons.
	_doel.call("set_home", Vector2(180, 760))
	_doel.set("bubble_offset", Vector2(-156, -270))
	_doel.call("set_bubble_width", 340.0)
	var passed := revision or Journey.is_passed(id)
	var done_line := ("revision_done" if revision else "%s_done" % id) if passed else "practice_again"
	if passed and not revision and MissionSession.results.has("check"):
		_doel.call("say", "check_done", "", 2.0)
		_doel.call("say_next", done_line, "", 5.0)
	else:
		_doel.call("say", done_line, "", 5.0)
	_queue_milestone_lines()
	# The child's village in 3D: the hero cheers, Doel hops, and what this
	# mission built pops up on its own glowing spot.
	var pieces: Array[String] = []
	var story := ""
	for reward in _new_rewards:
		if Rewards.kind_of(reward) == "village":
			pieces.append(reward)
		elif Rewards.kind_of(reward) == "milestone":
			pieces.append(Rewards.look_of(reward))
		if story.is_empty() and not VillageStory.entry(reward).is_empty():
			story = "গ্রামে: %s" % str(VillageStory.entry(reward)[3])
	_open_party(pieces)
	KidUI.add_confetti(_content, 90)
	_content.add_child(_make_star_panel(story if not story.is_empty() else ("দারুণ হয়েছে!" if passed else "দারুণ চেষ্টা!")))
	# Collectibles: cards that turn round on the right.
	var shown := 0
	for reward in _new_rewards:
		if Rewards.kind_of(reward) in ["village", "milestone"] or shown >= 3:
			continue
		_content.add_child(_make_reward_card(reward, shown))
		shown += 1
	var has_village := not pieces.is_empty()
	# The next thing to do: one big button in the middle; the village and the
	# map as round pictures beside it. Not passed yet: the same letters again,
	# never a step back.
	var next: Button = Kit.PillButton.new().setup("চলো" if passed else "আবার খেলি", "green", Vector2(380, 124), 64 if passed else 54, "s_arrow" if passed else "s_play", true)
	next.name = "Next"
	next.position = Vector2(610, 742)
	next.pressed.connect(func() -> void:
		_finish_session()
		next_requested.emit())
	_content.add_child(next)
	KidUI.breathe(next, 0.03, 1.6)
	if has_village:
		var village: Button = Kit.RoundButton.new().setup("cream", 124.0, "i_home", 0.70)
		village.name = "Village"
		village.position = Vector2(446, 742)
		village.pressed.connect(func() -> void:
			_finish_session()
			village_requested.emit())
		_content.add_child(village)
	var map: Button = Kit.RoundButton.new().setup("cream", 124.0, "i_map", 0.70)
	map.name = "Map"
	map.position = Vector2(1030, 742)
	map.pressed.connect(_close)
	_content.add_child(map)
	if not _new_rewards.is_empty():
		var new_area := false
		for reward in _new_rewards:
			if Rewards.kind_of(reward) == "milestone":
				new_area = true
		var reward_line := "village_new_area" if new_area else ("reward_village" if has_village else "reward_collection")
		get_tree().create_timer(2.0).timeout.connect(_say_reward_line.bind(reward_line))
	AudioManager.play_coin_sound()


## Three stars that spring in one after the other on a cream panel, and one line under them.
func _make_star_panel(text: String) -> Control:
	var box := Vector2(660, 310)
	var panel := Control.new()
	panel.name = "Stars"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.position = Vector2(800.0 - box.x * 0.5, 204)
	panel.size = box
	panel.add_child(Kit.patch("panel", box + Vector2(30, 34), Vector2(-15, -12)))
	for i in 3:
		var wide := 168.0 if i == 1 else 140.0
		var at := Vector2(box.x * (0.5 + 0.27 * float(i - 1)), 100.0 if i == 1 else 112.0)
		var socket := KidUI.make_star(wide, false)
		var star := KidUI.make_star(wide, true)
		for one: Control in [socket, star]:
			one.position = at - Vector2(wide, wide) * 0.5
			one.size = Vector2(wide, wide)
			panel.add_child(one)
		star.visible = i < _stars
		if star.visible:
			star.call("pop", 0.3 + 0.45 * float(i))
			get_tree().create_timer(0.45 + 0.45 * float(i)).timeout.connect(AudioManager.play_coin_sound)
	var line := Kit.label(text, 34)
	line.name = "StoryLine"
	line.position = Vector2(30, 177)
	line.custom_minimum_size = Vector2(box.x - 60.0, 96)
	line.set_deferred("size", line.custom_minimum_size)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_constant_override("line_spacing", -24)
	panel.add_child(line)
	return panel


## A collectible on a card that turns round to the child.
func _make_reward_card(reward: String, index: int) -> Control:
	var box := Vector2(196, 184)
	var card := Control.new()
	card.name = "Reward%d" % index
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = Vector2(1316, 152.0 + 200.0 * float(index))
	card.size = box
	card.pivot_offset = box * 0.5
	card.add_child(Kit.patch("card", box + Vector2(24, 24), Vector2(-12, -8)))
	var art := PieceArt.new()
	art.reward = reward
	art.position = Vector2(box.x * 0.5 - 72.0, -4)
	art.size = Vector2(144, 144)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(art)
	var label := Kit.label(Rewards.name_of(reward), 26)
	var wide := Kit.font().get_string_size(label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	if wide > box.x - 24.0:
		label.add_theme_font_size_override("font_size", maxi(17, int(26.0 * (box.x - 24.0) / wide)))
	label.position = Vector2(8, 130)
	label.size = Vector2(box.x - 16.0, 42)
	card.add_child(label)
	card.scale = Vector2(0.0, 1.0)
	card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.45).set_delay(1.6 + 0.35 * float(index)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return card


## The little village party behind the celebration (only while it shows).
## The party hero claps once (a method, not a lambda: the connection goes
## away by itself if the screen closes first).
func _party_clap(hero) -> void:
	if is_instance_valid(hero):
		Stage3DScript.act(hero, "Clap", 2.2)


func _open_party(pieces: Array[String]) -> void:
	_close_classroom()
	_classroom = Stage3DScript.new()
	_classroom.name = "Party"
	_classroom.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_classroom)
	move_child(_classroom, 1)
	var st := _classroom
	# (A squarer screen sees as much from side to side, or Doel would be cut off.)
	var tall := maxf(1.0, 16.0 / 9.0 * size.y / maxf(1.0, size.x))
	st.call("look", Vector3(0.0, 3.8, 11.0), Vector3(0.8, 2.4, -0.5), rad_to_deg(2.0 * atan(tan(deg_to_rad(22.0)) * tall)))
	st.call("set_mood", "morning")
	st.call("add_ground", Color("7CBF50"))
	st.call("add_patch", Vector3(0.5, 0, 0.6), Vector2(13.0, 6.0))
	st.call("add_village", "house_tin", Vector3(-6.5, 0, -6.0), 0.95, 0.4)
	st.call("add_village", "house_mud", Vector3(6.8, 0, -7.0), 0.9, -0.3)
	st.call("add_village", "mango", Vector3(-10.0, 0, -2.5), 1.0)
	st.call("add_village", "coconut", Vector3(10.5, 0, -2.0), 1.0)
	st.call("add_village", "banana", Vector3(-8.5, 0, 2.5), 0.8)
	for k in 5:
		st.call("add_place", "flags", Vector3(-8.0 + 4.0 * float(k), 0, -4.5), 0.6)
	st.call("add_place", "balloons", Vector3(-4.6, 0, -1.0), 0.6)
	st.call("add_place", "balloons", Vector3(6.2, 0, -0.5), 0.6)
	for k in 14:
		st.call("add_kit", ["kit_grass", "kit_flower_red", "kit_flower_yellow", "kit_flower_purple"][k % 4], Vector3(-9.0 + 1.4 * float(k), 0, 4.6 + 0.4 * float(k % 3)), 0.6, float(k))
	st.call("add_clouds", 4, 12.0, -30.0)
	var hero := st.call("add_hero", Vector3(-2.2, 0.0, 1.4), 0.35, ["Victory", "Jump"] as Array[String], 1.25) as Node3D
	if hero:
		hero.name = "PartyHero"
		# cheers, then claps (premium kids), then cheers again
		get_tree().create_timer(2.6).timeout.connect(_party_clap.bind(hero))
	var doel := st.call("add_doel", Vector3(-4.0, 0.0, 2.6), 2.1, 0.6) as Node3D
	if doel:
		doel.name = "PartyDoel"
		Stage3DScript.play_anim(doel, ["WingCelebrate"] as Array[String])
		_doel.set("show_bird", false)  # one Doel on screen: the one at the party
		var hop := doel.create_tween().set_loops()
		hop.tween_property(doel, "position:y", 0.55, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		hop.tween_property(doel, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		hop.tween_property(doel, "rotation:y", 0.6, 0.15)
		hop.tween_interval(0.5)
		hop.tween_property(doel, "rotation:y", -0.4, 0.15)
		hop.tween_interval(0.4)
	# The new piece rises on a glowing ring (the village grows).
	if pieces.is_empty():
		return
	var builder := VillageWorldScript.new()
	builder.process_mode = Node.PROCESS_MODE_DISABLED
	builder.name = "PieceBuilder"
	builder.set("stage", st)
	_classroom.add_child(builder)
	for i in mini(pieces.size(), 2):
		var at := Vector3(3.6 + 2.8 * float(i), 0.0, 0.6 - 0.9 * float(i))
		var ring := MeshInstance3D.new()
		var torus := TorusMesh.new()
		torus.inner_radius = 1.0
		torus.outer_radius = 1.25
		ring.mesh = torus
		ring.scale = Vector3(1.0, 0.2, 1.0)
		ring.position = at + Vector3(0, 0.03, 0)
		ring.material_override = st.call("plain", Color("FFD54A"), 1.2)
		st.world.add_child(ring)
		st.call("spin", ring, Vector3.UP, 1.2)
		var piece := builder.call("build_piece", pieces[i]) as Node3D
		if piece == null:
			continue
		piece.position = at
		piece.scale = Vector3.ONE * 0.75
		st.world.add_child(piece)
		var target := piece.scale
		piece.scale = target * 0.01
		var pop := piece.create_tween()
		pop.tween_interval(1.9 + 0.5 * float(i))
		pop.tween_callback(func() -> void: AudioManager.play_coin_sound())
		pop.tween_property(piece, "scale", target * 1.15, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pop.tween_property(piece, "scale", target, 0.2)


func _say_reward_line(line: String) -> void:
	if is_inside_tree() and MissionSession.step == "celebrate":
		_doel.call("say_next", line, "", 3.0)


## After the mission's own line: a weak letter that is strong now, a
## finished part of the letter kingdom, or the whole kingdom.
func _queue_milestone_lines() -> void:
	for reward in _new_rewards:
		if reward.begins_with(Rewards.STAR_PREFIX):
			_doel.call("say_next", "weak_improved", reward.substr(Rewards.STAR_PREFIX.length()), 3.0)
			break
	if Curriculum.world_of(mission) != Curriculum.WORLD_LETTERS:
		return
	if _new_rewards.has("bamboo_bridge"):
		_doel.call("say_next", "world_done", "", 4.0)
	elif bool(mission.get("chapter_end", false)):
		for reward in _new_rewards:
			if Rewards.CHAPTER_REWARDS.values().has(reward):
				_doel.call("say_next", "chapter_done", "", 3.5)
				break


func get_new_rewards() -> Array[String]:
	return _new_rewards


func get_stars() -> int:
	return _stars


func _finish_session() -> void:
	MissionSession.clear()


func _go_home() -> void:
	home_requested.emit()
	_close()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
	ListenManager.hush_letter()
	if MissionSession.step == "celebrate":
		_finish_session()
	else:
		# Leaving half-way: the letters learned stay (Mastery); the mission
		# starts again from its beginning next time.
		MissionSession.clear()
	closed.emit()
	KidUI.close_screen(self, queue_free)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _activity == null:
		get_viewport().set_input_as_handled()
		_close()

