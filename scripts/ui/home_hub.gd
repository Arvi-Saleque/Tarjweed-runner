extends Control
## HomeHub - the one home screen of the letter game (the P3 look, see
## docs/visual-overhaul/ui-kit/README.md).
##
## The screen is the child's living village (HomeVillage, 3D) with a few
## big buttons of the UI kit over it:
##   - bottom middle: ▶ খেলি starts the next mission straight away (or Doel's
##     revision when old letters are due), its letters on a pill under it;
##   - three round pictures float over places in the village:
##       মক্তব (book) -> আমার কায়দা, মানচিত্র (map) -> শেখার জগৎ (WorldSelect),
##       খেলাঘর (kite) -> the mini-games. The camera walks to the place
##       before its page opens, and back when the page closes;
##   - bottom left: the chosen ride as a small 3D picture; a tap opens
##     "কীভাবে যাবে?" (RidePopup) with the rides and the garage;
##   - top left: the child's hero (আমার ঝুলি), the hanger (dress the hero)
##     and the stars (আমার পুরস্কার);
##   - top right: help, sound, settings (the parent corner is in there,
##     behind a sum) and the red ✕, which asks before the game closes. The
##     phone's Back asks the same.
## On a phone wider than 16:9 the corner buttons move out to its edges.
## Tapping the hero, Doel or the pond makes them react (a jump, a flight, a
## duck that dives). The first time, the hero maker opens by itself; coming
## back from a level, the map opens by itself.

signal start_requested(stage: int, level: int)

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const HomeVillageScript = preload("res://scripts/ui/premium/home_village.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const ExitPopupScript := "res://scripts/ui/exit_popup.gd"
const WorldMapScript := "res://scripts/ui/world_map.gd"
const MyBagScript := "res://scripts/ui/my_bag.gd"
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const LanguagePopup := "res://scripts/ui/language_popup.gd"
const SettingsPopup := "res://scripts/ui/settings_popup.gd"
const HelpPopup := "res://scripts/ui/help_popup.gd"
const RewardsPopup := "res://scripts/ui/rewards_popup.gd"
const RidePopup := "res://scripts/ui/ride_popup.gd"
const PlayCornerScript := "res://scripts/ui/mini_games/play_corner.gd"
const HeroCreatorScript := "res://scripts/ui/hero_creator.gd"
const StorySceneScript := "res://scripts/ui/story_scene.gd"
const FestivalBadgeScript = preload("res://scripts/ui/festival_badge.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Festival = preload("res://scripts/family/festival.gd")
const GarageScreenScript := "res://scripts/ui/garage_screen.gd"
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const WorldSelectScript := "res://scripts/ui/world_select.gd"
const JourneyMapScript = preload("res://scripts/learning/journey_map.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")
const PlayClock = preload("res://scripts/learning/play_clock.gd")
const GoodbyeCard = preload("res://scripts/ui/goodbye_card.gd")
const GrownUpCorner := "res://scripts/ui/grown_up_corner.gd"
const Daily = preload("res://scripts/learning/daily.gd")
const DailyButton = preload("res://scripts/learning/premium/daily_button.gd")
const TownHomeScript := "res://scripts/learning/town/town_home.gd"
const IsleHomeScript := "res://scripts/learning/isles/isle_home.gd"
const MissionScreenScript := "res://scripts/learning/mission_screen.gd"
const CollectionScreenScript := "res://scripts/learning/collection_screen.gd"
const MyVillageScript := "res://scripts/ui/my_village.gd"
const Journey = preload("res://scripts/learning/journey.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript := "res://scripts/ui/coach_overlay.gd"
## The pages above that are only paths are not needed to show Home (they took two thirds of the time till it stood there): they are fetched behind it, one after the other, and are there when a finger comes.
const SOON: Array[String] = [MissionScreenScript, TownHomeScript, IsleHomeScript, WorldMapScript, MyBagScript, SettingsPopup, MyVillageScript, GarageScreenScript, CollectionScreenScript, PlayCornerScript, WorldSelectScript, HeroCreatorScript, StorySceneScript, RewardsPopup, HelpPopup]

const PLAY_CENTER := Vector2(752, 736)
## The places in the village the child can open: [place, colour, picture, name].
const PLACES := [["maktab", "purple", "i_book", "মক্তব"], ["road", "blue", "i_map", "মানচিত্র"], ["field", "coral", "i_kite", "খেলাঘর"]]
## The small picture on the place plate for each ride place.
const RIDE_ICONS := {
	"marine_drive": "beach",
	"village_road": "village",
	"tea_garden": "tea",
	"guava_canal": "ghat",
	"haor": "boat_race",
}

var _root: Control
var _festival_badge: Control
var _hero_button: Button
var _hero_name: Label
var _hero_stars: Label
var _hello: Control
var _sound_button: Button
var _star_plate: Control
var _help_button: Button
var _play: Button
var _play_letters: Label
var _letters_pill: Control
var _left: Control    # the buttons of the four edges (see _fit)
var _right: Control
var _low_left: Control
var _daily_edge: Control      # (bottom right)
var _said_goodbye: bool = false
var _look_at_clock: float = 1.0
var _low: Control
var _shield: Control  # takes every tap while the camera walks
var _going: bool = false
var _away: bool = false
var _portraits: Dictionary = {}   # button -> what its 3D picture shows
var _bag_tag: Control
var _toast: PanelContainer
var _toast_tween: Tween
var _next_stage: int = 1
var _next_level: int = 1
var _stage: Control
var _village: Node
var _badges: Dictionary = {}   # place -> PlaceBadge
var _ride_button: Button


## Pages that hide the whole home, and pages that hide its buttons (the
## village stays, still, at the edges of a wide phone).
const PAGES_OVER_ALL: Array[String] = ["Mission", "HeroCreator", "LanguagePopup", "Worlds", "SettingsPopup", "MyBag", "Collection", "MyQaida", "PlayCorner"]
const PAGES_OVER_BUTTONS: Array[String] = ["Mission", "HeroCreator", "LanguagePopup", "Worlds", "SettingsPopup", "MyBag", "JourneyMap", "MyVillage", "MyQaida", "Collection", "PlayCorner"]


## What lies under a page is not drawn again and again: before this the
## village, the buttons and the map all kept drawing behind a lesson (a
## 3D game cost 1,180 draw calls instead of 130).
func _update_cover() -> void:
	var all := false
	var buttons := false
	var any := false
	var pages := 0
	for i in range(_root.get_index() + 1, get_child_count()):
		var page := get_child(i) as Control
		if page == null or not page.visible or page.is_queued_for_deletion() or page.name == &"CoachOverlay":
			continue
		pages += 1
		# Not while a page fades in or out: the home shows through it then.
		if page.modulate.a < 0.999:
			continue
		any = true
		all = all or PAGES_OVER_ALL.has(str(page.name))
		buttons = buttons or PAGES_OVER_BUTTONS.has(str(page.name))
	_root.visible = not buttons
	var map := get_node_or_null("JourneyMap") as Control
	# (The map is a full 3D page too: the home gives its pictures' memory back.)
	_stage.call("put_away", all or (map != null and map.visible and map.modulate.a >= 0.999))
	_stage.call("freeze", any)
	_village.process_mode = Node.PROCESS_MODE_DISABLED if any else Node.PROCESS_MODE_INHERIT
	if map:
		map.visible = not all
	if _away and not _going and pages == 0:
		_come_home()


func _has_page() -> bool:
	for i in range(_root.get_index() + 1, get_child_count()):
		var page := get_child(i) as Control
		if page and page.visible and not page.is_queued_for_deletion():
			return true
	return false


static var _fetched := false


## (A page that is wanted before its turn is simply loaded: load() waits for what is under way.)
func _fetch_pages() -> void:
	if _fetched or OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return
	_fetched = true
	for path in SOON:
		await get_tree().create_timer(0.35).timeout
		if ResourceLoader.has_cached(path) or ResourceLoader.load_threaded_request(path) != OK:
			continue
		while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			await get_tree().process_frame
		_kept.append(ResourceLoader.load_threaded_get(path))


static var _kept: Array = []               # (a script nobody holds is let go again)


func _ready() -> void:
	_fetch_pages.call_deferred()
	GraphicsSettings.settle()
	UITheme.forget_letters()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The living village (3D), filling the screen behind everything.
	_stage = Stage3DScript.new()
	_stage.name = "HomeVillage3D"
	_stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_stage)
	_village = HomeVillageScript.new()
	_village.name = "HomeVillage"
	add_child(_village)
	_village.call("setup", _stage)
	_root = KidUI.make_screen(self, Color(0.05, 0.10, 0.03, 0.0))
	var clock := PlayClock.new(false)        # (the village, the maps, the garage: play, but no learning)
	clock.counts = func() -> bool: return not _with_grown_ups()
	add_child(clock)
	resized.connect(_fit)
	_build()
	_fit()
	_refresh()
	if not HeroProfile.is_created():
		_first_start.call_deferred()
	elif MissionSession.awaiting_run:
		# Back from a mission's run: the mission goes on where it was (or,
		# after the play-time goodbye, waits on the map for next time).
		if MissionSession.auto_open:
			_resume_mission.call_deferred()
		else:
			MissionSession.clear()
	elif not GameManager.open_journey_map_on_menu.is_empty():
		# "মানচিত্র" of the pause menu.
		_open_map.call_deferred(false, GameManager.open_journey_map_on_menu)
		GameManager.open_journey_map_on_menu = ""
	elif Curriculum.stage3_asked() and not load(IsleHomeScript).get("shown"):   # (the preview of stage 3 begins on its islands)
		_open_map.call_deferred(false, Curriculum.WORLD_MURAKKAB)
	elif Curriculum.stage2_asked() and not load(TownHomeScript).get("shown"):   # (the preview of stage 2 begins in its town)
		_open_map.call_deferred(false, Curriculum.WORLD_JOINED)
	elif GameManager.open_stage_map_on_menu:
		# Back from a level: show where the child is on the map.
		_open_stage_map.call_deferred(false)
	elif Tutorial.due("home") and Journey.done_count() == 0:
		# A child who has not played yet: Doel shows the village first.
		start_home_tour.call_deferred(true)
	else:
		_maybe_show_festival_story.call_deferred()


# =============================================================================
# Doel's home tour
# =============================================================================

## One thing at a time, with a light and a hand; the child ends it with
## their own tap on Play (which starts the first mission).
func start_home_tour(first: bool = false) -> Control:
	if has_node("CoachOverlay"):
		return get_node("CoachOverlay")
	var tour: Variant = load(CoachOverlayScript).new()
	tour.name = "CoachOverlay"
	tour.tour_id = "home"
	# The first time only a welcome and where to press: the rest is learnt on the way. The
	# whole round is there for whoever asks ("কীভাবে খেলব").
	tour.steps = [
		{"line": "journey_hello", "gesture": "look"},
		{"target": _star_plate, "line": "tut_home_stars", "gesture": "look"},
		{"target": _play, "line": "tut_home_go", "go": true, "action": _on_play_pressed},
	] if first else [
		{"line": "tut_home_hello", "gesture": "look"},
		{"target": _play, "line": "tut_home_play"},
		{"target": _badges.get("road"), "line": "tut_home_map"},
		{"target": _badges.get("maktab"), "line": "tut_home_qaida"},
		{"target": _badges.get("field"), "line": "tut_home_field"},
		{"target": _star_plate, "line": "tut_home_stars", "gesture": "look"},
		{"target": _sound_button, "line": "tut_home_sound"},
		{"target": _help_button, "line": "tut_home_help"},
		{"target": _play, "line": "tut_home_go", "go": true, "action": _on_play_pressed},
	]
	add_child(tour)
	return tour


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	_build_taps()
	_build_places()
	_left = _edge("Left")
	_right = _edge("Right")
	_low = _edge("Low")
	_low_left = _edge("LowLeft")
	_daily_edge = _edge("LowRight")
	_build_top_bar()
	_build_play()
	_build_modes()

	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", KidUI.make_style(Kit.CREAM, Kit.GOLD, 5, 30, 20))
	_toast.add_child(Kit.label("", 34))
	_toast.modulate.a = 0.0
	_root.add_child(_toast)

	_shield = Control.new()
	_shield.name = "Shield"
	_shield.position = Vector2(-1000, -500)
	_shield.size = Vector2(3600, 1900)
	_shield.visible = false
	_root.add_child(_shield)


func _edge(edge_name: String) -> Control:
	var node := Control.new()
	node.name = edge_name
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(node)
	return node


## The board is 16:9; a longer phone has room beside it, a tablet above and
## below. The buttons go out to the screen's edges, but not under the camera
## hole.
func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _left == null or _root.scale.x <= 0.0:
		return
	var inset := Vector2.ZERO
	if OS.has_feature("mobile"):
		var window := Vector2(DisplayServer.window_get_size())
		var safe := Rect2(DisplayServer.get_display_safe_area())
		if window.x > 0.0 and safe.size.x > 0.0:
			inset = Vector2(maxf(0.0, safe.position.x), maxf(0.0, window.x - safe.end.x)) * get_viewport_rect().size.x / window.x
	_left.position.x = minf(0.0, (inset.x - _root.position.x) / _root.scale.x)
	_right.position.x = maxf(0.0, (_root.position.x - inset.y) / _root.scale.x)
	var spare := _root.position.y / _root.scale.y
	_left.position.y = -spare
	_right.position.y = -spare
	_low.position.y = spare
	_low_left.position = Vector2(_left.position.x, spare)
	_daily_edge.position = Vector2(_right.position.x, spare)


func _build_top_bar() -> void:
	# The hero in a gold ring; a tap opens "আমার ঝুলি".
	_hero_button = Kit.RoundButton.new().setup("ring", 136.0)
	_hero_button.name = "Hero"
	_hero_button.position = Vector2(26, 18)
	_hero_button.pressed.connect(_open_bag)
	_left.add_child(_hero_button)
	# The hanger: another dress for the hero.
	var hanger: Button = Kit.RoundButton.new().setup("cream", 68.0, "s_hanger", 0.80)
	hanger.name = "Dress"
	hanger.position = Vector2(116, 102)
	hanger.pressed.connect(_open_hero_creator)
	_left.add_child(hanger)
	# Stars: a gold star and a number; a tap opens what they brought.
	var plate: Button = Kit.PressButton.new()
	plate.name = "Stars"
	plate.position = Vector2(176, 38)
	plate.size = Vector2(150, 80)
	plate.add_child(plate.face)
	plate.pressed.connect(_open_rewards)
	var pill := Kit.patch("pill_cream", plate.size + Vector2(12, 16), Vector2(-6, -4))
	pill.name = "Pill"
	plate.face.add_child(pill)
	plate.face.add_child(Kit.pic("star", Vector2(76, 76), Vector2(8, 0)))
	_hero_stars = Kit.label("", 48)
	_hero_stars.position = Vector2(80, -4)
	_hero_stars.size = Vector2(58, 72)
	plate.face.add_child(_hero_stars)
	_left.add_child(plate)
	_star_plate = plate
	# The hero's name is kept for the grown-ups' screens; hidden here.
	_hero_name = KidUI.make_label("", 2, KidUI.COL_DARK_GREEN)
	_hero_name.visible = false
	_root.add_child(_hero_name)

	# A short hello by the hero; it fades away by itself.
	var bubble := PanelContainer.new()
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bubble_style := KidUI.make_style(Kit.CREAM, Kit.GOLD, 4, 30, 20)
	bubble_style.shadow_color = Color(0, 0, 0, 0.18)
	bubble_style.shadow_size = 10
	bubble_style.shadow_offset = Vector2(0, 4)
	bubble.add_theme_stylebox_override("panel", bubble_style)
	var call_name := HeroProfile.get_call_name()
	var hello := "আসসালামু আলাইকুম!"
	if not call_name.is_empty():
		hello = Lang.f("আসসালামু আলাইকুম, %s!", call_name)
	bubble.add_child(Kit.label(hello, 32))
	_root.add_child(bubble)
	_hello = bubble
	var at: Vector2 = _village.call("hero_screen")
	bubble.position = Vector2(minf(at.x + 40.0, KidUI.BASE_SIZE.x - 24.0 - bubble.get_combined_minimum_size().x), at.y - 292.0)
	KidUI.pop_in(bubble, false)
	var fade := bubble.create_tween()
	fade.tween_interval(4.5)
	fade.tween_property(bubble, "modulate:a", 0.0, 0.8)
	fade.tween_callback(bubble.hide)

	# Kept for the festivals (moons and lanterns at the top).
	_festival_badge = Control.new()
	_festival_badge.set_script(FestivalBadgeScript)
	_festival_badge.position = Vector2(560, 10)
	_festival_badge.size = Vector2(480, 80)
	_root.add_child(_festival_badge)

	# How do I play? (Doel's tour of the village is on its last page.)
	_help_button = _corner("Help", "s_help", _open_help)
	_sound_button = _corner("Sound", "s_sound_on", _toggle_sound)
	_corner("Settings", "s_gear", _open_settings)
	# A page in the browser is closed by the browser.
	if not OS.has_feature("web"):
		_corner("Exit", "s_cross", _ask_exit, "red")
	var row := _right.get_children()
	for i in row.size():
		(row[i] as Control).position = Vector2(1572.0 - 112.0 * float(row.size() - i) + 12.0, 14)


func _corner(button_name: String, sign_name: String, action: Callable, color: String = "cream") -> Button:
	var button: Button = Kit.RoundButton.new().setup(color, 100.0, sign_name, 0.72)
	button.name = button_name
	button.pressed.connect(func() -> void:
		if action != _toggle_sound:
			AudioManager.play_ui_sound(AudioManager.ui_click)
		action.call())
	_right.add_child(button)
	return button


## "খেলা থেকে বের হবে?": the ✕ and the phone's Back.
func _ask_exit() -> void:
	if not has_node("ExitPopup"):
		add_child(load(ExitPopupScript).new())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _going and not _has_page() and not OS.has_feature("web"):
			_ask_exit()


## Taps on the village itself: the hero jumps, Doel flies, a duck dives,
## and the maktab, field and gate open like their pictures.
func _build_taps() -> void:
	var taps := Control.new()
	taps.name = "VillageTaps"
	taps.size = KidUI.BASE_SIZE
	taps.mouse_filter = Control.MOUSE_FILTER_STOP
	taps.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_on_village_tap((event as InputEventMouseButton).position))
	_root.add_child(taps)


func _on_village_tap(p: Vector2) -> void:
	var near := func(q: Vector2, r: float) -> bool: return p.distance_to(q) < r
	if near.call(_village.call("hero_screen"), 110.0):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_village.call("react", "hero")
	elif near.call(_village.call("doel_screen"), 90.0):
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_village.call("react", "doel")
	elif near.call(_village.call("pond_screen"), 170.0):
		AudioManager.play_coin_sound()
		_village.call("react", "pond")
	else:
		for info in PLACES:
			var place := str(info[0])
			if near.call(_village.call("anchor_screen", place) + Vector2(0, 110), 140.0):
				_open_place(place)
				return


## The three round pictures over the maktab, the cave and the fair.
func _build_places() -> void:
	for i in PLACES.size():
		var info: Array = PLACES[i]
		var badge: Button = Kit.PlaceBadge.new().setup(str(info[1]), str(info[2]), str(info[3]))
		badge.name = "Place_%s" % info[0]
		badge.set("phase", float(i) * 1.7)
		badge.pressed.connect(_open_place.bind(str(info[0])))
		_root.add_child(badge)
		_badges[str(info[0])] = badge
	_place_badges()


func _process(delta: float) -> void:
	_update_cover()
	_look_at_clock -= delta
	if _look_at_clock <= 0.0:
		_look_at_clock = 1.0
		_watch_time()
	if _root.visible:
		_place_badges()


func _place_badges() -> void:
	if _village == null:
		return
	for place: String in _badges:
		var badge := _badges[place] as Button
		if is_instance_valid(badge):
			badge.call("point_at", _village.call("anchor_screen", place))


## The camera walks up to the place, then its page opens.
func _open_place(place: String) -> void:
	if _going:
		return
	_going = true
	_away = true
	_shield.visible = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_village.call("react", place)
	_fade_buttons(0.0, 0.22)
	await (_village.call("visit", place) as Tween).finished
	_going = false
	match place:
		"maktab":
			_open_qaida()
		"field":
			_open_play_corner()
		"road":
			_open_worlds()


## The page is closed: back to where the camera always stands.
func _come_home() -> void:
	_away = false
	_shield.visible = false
	_village.process_mode = Node.PROCESS_MODE_INHERIT
	_village.call("come_home")
	_fade_buttons(1.0, 0.35)


func _fade_buttons(to: float, time: float) -> void:
	create_tween().tween_property(_root, "modulate:a", to, time)


## আমার কায়দা straight from the maktab.
func _open_qaida() -> void:
	if has_node("MyQaida"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var screen := Control.new()
	screen.name = "MyQaida"
	screen.set_script(load("res://scripts/learning/my_qaida.gd"))
	add_child(screen)


## The one big ▶ খেলি: the next mission, straight away.
func _build_play() -> void:
	var glow := Kit.pic("glow", Vector2(720, 420), PLAY_CENTER - Vector2(360, 210))
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.modulate = Color(1.0, 0.94, 0.62, 0.55)
	_low.add_child(glow)
	var shine := glow.create_tween().set_loops()
	shine.tween_property(glow, "modulate:a", 0.9, 1.1).set_trans(Tween.TRANS_SINE)
	shine.tween_property(glow, "modulate:a", 0.55, 1.1).set_trans(Tween.TRANS_SINE)
	_play = Kit.PlayButton.new().setup("খেলি")
	_play.name = "Play"
	_play.position = PLAY_CENTER - _play.size * 0.5
	_play.pressed.connect(_on_play_pressed)
	_low.add_child(_play)
	KidUI.breathe(_play, 0.03, 2.2)
	# On its lower edge: the next mission's letters, as a hint (no words).
	_letters_pill = Control.new()
	_letters_pill.name = "Letters"
	_letters_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_letters_pill.position = Vector2(PLAY_CENTER.x, PLAY_CENTER.y + 66)
	_low.add_child(_letters_pill)
	_play_letters = KidUI.make_arabic_label("", 46, Kit.INK)
	_play_letters.name = "PlayLetters"
	_letters_pill.add_child(_play_letters)


## The ride: one round picture (bottom left).
func _build_modes() -> void:
	_ride_button = Kit.RoundButton.new().setup("green", 146.0)
	_ride_button.name = "Ride"
	_ride_button.position = Vector2(34, 728)
	_ride_button.pressed.connect(_toggle_rides)
	_low_left.add_child(_ride_button)


## "কীভাবে যাবে?": the rides and the garage.
func _toggle_rides() -> void:
	if has_node("RidePopup"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var rides: Variant = load(RidePopup).new()
	rides.picked.connect(_pick_mode)
	rides.garage_wanted.connect(_open_garage)
	add_child(rides)


# =============================================================================
# State
# =============================================================================

func _refresh() -> void:
	var total_stars := VehicleCatalog.total_stars()

	# Hero.
	var hero_name := HeroProfile.get_hero_name()
	_hero_name.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	_hero_stars.text = KidUI.bn(total_stars)
	_star_plate.size.x = 96.0 + 28.0 * float(_hero_stars.text.length())
	_hero_stars.size.x = _star_plate.size.x - 92.0
	(_star_plate.get_node("Face/Pill") as Control).size.x = (_star_plate.size.x + 12.0) * Kit.R.SCALE
	var look := "%s %d" % [HeroProfile.get_outfit(), HeroProfile.get_color_index()]
	if _portraits.get(_hero_button, look) != look:
		_village.call("dress_hero")
	_picture(_hero_button, look)

	# The next level to play (playing together keeps the stage levels).
	_next_stage = clampi(ListenManager.get_reached_stage(), 1, ListenManager.get_stage_count())
	if not ListenManager.is_stage_unlocked(_next_stage):
		_next_stage = ListenManager.get_unlocked_stage()
	_next_level = ListenManager.default_level_for(_next_stage)
	var mode := AdventureMode.get_mode()
	# The next mission's letters under the ▶ (or nothing for a revision).
	var next: Dictionary = Journey.recommended()
	var hint: Array[String] = []
	var source: Array = next.get("new", []) if not (next.get("new", []) as Array).is_empty() else next.get("review", [])
	for id in source:
		if hint.size() >= (2 if str(id).begins_with("mk_") else 4) or str(id) == "*":      # (a whole murakkab is long)
			continue
		hint.append(str(ListenManager.get_letter(str(id)).get("letter", "")))
	_play_letters.text = "  ".join(hint) if not FamilyPlay.is_together() else ""
	_letters_pill.visible = not hint.is_empty() and not _play_letters.text.is_empty()
	_fit_letters(hint.size())
	# The ride picture shows the chosen ride; the chosen one glows in the row.
	_picture(_ride_button, "%s %s %s" % [mode, VehicleCatalog.current(), HeroProfile.get_outfit() if mode == AdventureMode.RUNNER else ""], mode)

	# The little adventure of the day, at the right.
	var was := _daily_edge.get_node_or_null("Daily")
	if was:
		_daily_edge.remove_child(was)
		was.queue_free()
	var daily := DailyButton.make("", 122.0)
	if daily:
		daily.position = Vector2(1430, 716)
		daily.pressed.connect(func() -> void:
			var entry := Daily.open()
			if not entry.is_empty():
				AudioManager.play_ui_sound(AudioManager.ui_open)
				_open_mission(entry))
		_daily_edge.add_child(daily)

	# Sound picture.
	var sound_on := AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled()
	_sound_button.call("show_sign", "s_sound_on" if sound_on else "s_sound_off")

	# Something new waits in the bag?
	var has_new := not LetterPictures.get_new_unlocked().is_empty() or DoelNest.get_pending_count() > 0
	if has_new and (_bag_tag == null or not is_instance_valid(_bag_tag)):
		_bag_tag = KidUI.add_new_tag(_hero_button, Vector2(80, -16))
	elif not has_new and _bag_tag and is_instance_valid(_bag_tag):
		_bag_tag.queue_free()
		_bag_tag = null

	var festival := Festival.get_today()
	_festival_badge.set("kind", festival)
	_festival_badge.set("lanterns", Festival.has_gift("ramadan_lantern"))
	_festival_badge.set("flags", Festival.has_gift("bijoy_flag"))
	_festival_badge.call("refresh")


## The pill is as wide as its letters.
func _fit_letters(count: int) -> void:
	var old := _letters_pill.get_node_or_null("Pill")
	if old:
		old.free()
	var wide := 84.0 + 52.0 * float(count)
	var pill := Kit.patch("pill_cream", Vector2(wide, 92), Vector2(-wide * 0.5, 0))
	pill.name = "Pill"
	_letters_pill.add_child(pill)
	_letters_pill.move_child(pill, 0)
	_play_letters.position = Vector2(-wide * 0.5, 0)
	_play_letters.size = Vector2(wide, 74)


## The small 3D picture in a round button; made again only when what it
## shows (`what`) has changed.
func _picture(button: Button, what: String, mode: String = "") -> void:
	if _portraits.get(button, "") == what:
		return
	_portraits[button] = what
	var face := button.get("face") as Control
	var old := face.get_node_or_null("Portrait")
	if old:
		old.free()
	var wide := button.size.x * (0.90 if mode.is_empty() else 0.84)
	var view: Control = Kit.Portrait.new().setup(Vector2(wide, wide), mode.is_empty())
	view.name = "Portrait"
	view.position = (button.size - view.size) * 0.5
	face.add_child(view)
	if mode.is_empty():
		view.call("hero", ["Wave", "Idle"] as Array[String], 0.1)
		var stage := view.get("stage") as Control
		stage.call("add_ground", Color("7CC24F"))
		stage.call("look", Vector3(0.0, 1.42, 4.0), Vector3(0.0, 1.34, 0.0), 14.0)
		face.move_child(view, 0)
	else:
		view.call("ride", mode)


func _show_toast(text: String) -> void:
	(_toast.get_child(0) as Label).text = text
	_toast.size = _toast.get_combined_minimum_size()
	_toast.position = Vector2((KidUI.BASE_SIZE.x - _toast.size.x) * 0.5, 262)
	if _toast_tween and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.2)
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.4)


# =============================================================================
# Input
# =============================================================================

## The big ▶: the next Learning World mission (or Doel's revision when old
## letters are due). Playing together (পরিবার) keeps the stage levels.
func _on_play_pressed() -> void:
	if FamilyPlay.is_together():
		if not ListenManager.is_level_unlocked(_next_stage, _next_level) or _time_is_over():
			return
		AudioManager.play_ui_sound(AudioManager.ui_click)
		start_requested.emit(_next_stage, _next_level)
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_village.call("react", "play")
	JourneyMapScript.return_to = ""   # from Home, and back to Home
	var next := Journey.recommended()
	# The very first level begins at once; from then on the child goes by the map, sees what it has
	# done and what is still locked, and walks on (owner, 2026-12-27).
	if bool(next.get("revision", false)) or Journey.done_count(Curriculum.world_of(next)) == 0:
		_open_mission(next)
	else:
		_open_map(false, Curriculum.world_of(next))


## Is today's time over? Then the goodbye comes before anything new to play (the pages for looking and for grown-ups stay open). true: it stands there now.
func _time_is_over() -> bool:
	if not PlayTime.is_time_up():
		return false
	if has_node("Goodbye"):
		return true
	var card := Control.new()
	card.set_script(GoodbyeCard)
	card.name = "Goodbye"
	card.connect("corner_requested", func() -> void: _open_corner())
	card.connect("closed", func(_more: bool) -> void: _refresh())
	add_child(card)
	return true


## On Home and the maps, while no level is open: when the time runs out there, the goodbye comes by itself, once.
func _watch_time() -> void:
	if _said_goodbye != PlayTime.is_time_up() and not has_node("Mission") and not _with_grown_ups():
		_said_goodbye = PlayTime.is_time_up()
		if _said_goodbye:
			_time_is_over()


## A page of the grown-ups lies over Home: that is no play.
func _with_grown_ups() -> bool:
	return has_node("GrownUpCorner") or has_node("SettingsPopup") or has_node("Goodbye") or has_node("HelpPopup")


## The corner for grown-ups straight from the goodbye (the sum has been done there).
func _open_corner() -> void:
	if has_node("GrownUpCorner"):
		return
	var corner: Control = load(GrownUpCorner).new()
	corner.name = "GrownUpCorner"
	corner.set("sum_done", true)
	corner.connect("changed", _refresh)
	corner.connect("closed", _refresh)
	corner.connect("practice_requested", func(entry: Dictionary) -> void:
		corner.queue_free()
		JourneyMapScript.return_to = ""
		_open_mission.call_deferred(entry))
	add_child(corner)


## "পথ": the map of the Learning World (হরফের রাজ্য).
## শেখার জগৎ: the seven Worlds as islands; the chosen one opens its map.
func _open_worlds(world: String = "") -> void:
	if has_node("Worlds"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var page: Variant = load(WorldSelectScript).new()
	page.name = "Worlds"
	page.first_world = world
	page.closed.connect(_refresh)
	page.world_requested.connect(func(world: String) -> void: _open_map(true, world))
	add_child(page)


## The mission map of one World ("" = the one the child is in).
func _open_map(with_sound: bool = true, world: String = "") -> void:
	if has_node("JourneyMap"):
		return
	if with_sound:
		AudioManager.play_ui_sound(AudioManager.ui_open)
	var map := Control.new()
	map.name = "JourneyMap"
	map.set_script(load(IsleHomeScript) if world == Curriculum.WORLD_MURAKKAB else (JourneyMapScript if not (world == Curriculum.WORLD_JOINED and Curriculum.stage2_on()) else load(TownHomeScript)))
	map.set("world_id", world)
	map.connect("closed", _refresh)
	map.connect("back_requested", _open_worlds)
	map.connect("mission_requested", _open_mission)
	map.connect("stage_map_requested", _open_stage_map.bind(true))
	map.connect("village_requested", _open_village)
	map.connect("collection_requested", _open_collection)
	add_child(map)


## A mission of the Learning World, on top of everything.
func _open_mission(entry: Dictionary) -> Control:
	if _time_is_over():
		return null
	JourneyMapScript.left_for(entry)
	var old := get_node_or_null("Mission")
	if old:
		old.free()
	var screen := Control.new()
	screen.name = "Mission"
	screen.set_script(load(MissionScreenScript))
	screen.set("mission", entry)
	screen.set("show_level", true)
	screen.connect("closed", _on_mission_closed)
	# ✕: home, whichever way the child came.
	screen.connect("home_requested", func() -> void:
		JourneyMapScript.return_to = ""
		var map := get_node_or_null("JourneyMap")
		if map:
			remove_child(map)
			map.queue_free())
	screen.connect("run_requested", func(stage: int, level: int) -> void: start_requested.emit(stage, level))
	screen.connect("village_requested", func() -> void:
		screen.queue_free()
		_on_mission_closed()
		_open_village.call_deferred())
	screen.connect("next_requested", func() -> void:
		screen.queue_free()
		_go_on.call_deferred(entry))
	add_child(screen)
	return screen


## A level is done: to the map, where its stars land, the next lock opens and the hero walks on. Not
## passed yet: the same once more. The whole World is done: to the islands.
func _go_on(entry: Dictionary) -> void:
	if bool(entry.get("daily", false)):      # (from the little adventure on in the story: the map where it goes on)
		var open_map := get_node_or_null("JourneyMap")
		if open_map:
			remove_child(open_map)
			open_map.queue_free()
		JourneyMapScript.return_to = Journey.current_world()
		_open_map(false, JourneyMapScript.return_to)
		return
	var world := Curriculum.world_of(entry)
	var next := Journey.recommended()
	if bool(entry.get("revision", false)) or not Journey.is_passed(str(entry.get("id", ""))):
		_open_mission(next if world != Curriculum.WORLD_MURAKKAB else entry)
		return
	var map := get_node_or_null("JourneyMap")
	if map:
		remove_child(map)
		map.queue_free()
	if str(entry.get("id", "")) == str(Curriculum.STAGE2[-1]["id"]) and Curriculum.stage3_on() and Journey.done_count(Curriculum.WORLD_MURAKKAB) == 0:
		JourneyMapScript.return_to = ""          # (the boat of the farewell sails on: straight to the first of the lost islands)
		_open_map(false, Curriculum.WORLD_MURAKKAB)
		return
	if Journey.world_done(world) and world != Curriculum.WORLD_MURAKKAB and not (world == Curriculum.WORLD_JOINED and Curriculum.stage2_on()):
		JourneyMapScript.return_to = ""
		_open_worlds(Journey.current_world())
		return
	JourneyMapScript.return_to = world
	_open_map(false, world)


func _resume_mission() -> void:
	var screen := _open_mission(MissionSession.active)
	if screen == null:                       # (today's time is over: the level waits on the map)
		MissionSession.clear()
		return
	screen.call("on_run_returned")


func _on_mission_closed() -> void:
	var map := get_node_or_null("JourneyMap")
	if map:
		remove_child(map)
		map.queue_free()
	# Back on the map the mission was started from (after a run Home is new).
	if not JourneyMapScript.return_to.is_empty():
		_open_map.call_deferred(false, JourneyMapScript.return_to)
	elif map:
		_open_map.call_deferred(false)
	_refresh()


func _open_village() -> void:
	if _time_is_over():
		return
	var village := Control.new()
	village.name = "MyVillage"
	village.set_script(load(MyVillageScript))
	village.connect("closed", _refresh)
	village.connect("map_requested", func() -> void: _open_map.call_deferred())
	add_child(village)
	Rewards.mark_seen("village")


func _open_collection() -> void:
	var screen := Control.new()
	screen.name = "Collection"
	screen.set_script(load(CollectionScreenScript))
	screen.connect("closed", _refresh)
	add_child(screen)


## "দৌড়ের মাঠ": the storybook map of the six stage places. With
## `with_sound` false it opens quietly (coming back from a level).
func _open_stage_map(with_sound: bool = true) -> void:
	if has_node("WorldMap"):
		return
	if with_sound:
		AudioManager.play_ui_sound(AudioManager.ui_open)
	var map := Control.new()
	map.name = "WorldMap"
	map.set_script(load(WorldMapScript))
	map.connect("closed", _refresh)
	map.connect("start_requested", func(s: int, l: int) -> void:
		if not _time_is_over():
			start_requested.emit(s, l))
	add_child(map)


func _toggle_sound() -> void:
	var turn_on := not (AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled())
	AudioManager.set_music_enabled(turn_on)
	AudioManager.set_sfx_enabled(turn_on)
	SaveManager.save_now()
	if turn_on:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		AudioManager.start_menu_music(0.8)
		_show_toast("শব্দ চালু")
	else:
		_show_toast("শব্দ বন্ধ")
	_refresh()


## A new player: the language first (once), then the hero.
func _first_start() -> void:
	if Lang.is_chosen():
		_open_hero_creator()
		return
	var page: Variant = load(LanguagePopup).new()
	page.closed.connect(func() -> void:
		if not Lang.is_chosen():               # (closed without a choice: the game goes on in Bangla)
			Lang.choose("bn")
		_open_hero_creator())
	add_child(page)


## "তোমার হিরো বানাও": boy or girl, outfit, colour and name.
func _open_hero_creator() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if has_node("HeroCreator"):
		return
	var creator := Control.new()
	creator.name = "HeroCreator"
	creator.set_script(load(HeroCreatorScript))
	creator.connect("done", func() -> void:
		_refresh()
		if Tutorial.due("home"):
			start_home_tour.call_deferred()
		else:
			_maybe_show_festival_story.call_deferred())
	add_child(creator)


func _open_bag() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var bag := Control.new()
	bag.name = "MyBag"
	bag.set_script(load(MyBagScript))
	bag.connect("closed", _refresh)
	add_child(bag)


func _pick_mode(mode: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AdventureMode.set_mode(mode)
	SaveManager.save_now()
	_refresh()
	if mode == AdventureMode.PLANE:
		_show_toast("ছোট বিমানে গ্রামের আকাশে উড়ি!")
	elif mode != AdventureMode.RUNNER:
		_show_toast("%s · %s" % [AdventureMode.get_mode_name(mode), AdventureMode.get_place_name(AdventureMode.get_place(mode))])
	else:
		_show_toast("দৌড়ে চলো অক্ষরের গ্রামে!")


func _open_garage() -> void:
	if has_node("Garage") or _time_is_over():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var garage := Control.new()
	garage.name = "Garage"
	garage.set_script(load(GarageScreenScript))
	var mode := AdventureMode.get_mode()
	garage.set("start_mode", mode if mode != AdventureMode.RUNNER and mode != AdventureMode.PLANE else AdventureMode.CAR)
	garage.connect("closed", _refresh)
	garage.connect("play_requested", _on_play_pressed)
	add_child(garage)


func _open_play_corner() -> void:
	if _time_is_over():
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var corner := Control.new()
	corner.name = "PlayCorner"
	corner.set_script(load(PlayCornerScript))
	corner.connect("closed", _refresh)
	add_child(corner)


func _open_settings() -> void:
	var page: Variant = load(SettingsPopup).new()
	page.name = "SettingsPopup"
	page.closed.connect(_refresh)
	page.changed.connect(_refresh)
	page.help_wanted.connect(func() -> void:
		page.close()
		_open_help())
	# (A grown-up handed the phone back: no page stays open over the practice.)
	page.practice_requested.connect(func(entry: Dictionary) -> void:
		page.queue_free()
		JourneyMapScript.return_to = ""
		_refresh()
		_open_mission.call_deferred(entry))
	add_child(page)


func _open_help() -> void:
	if has_node("HelpPopup"):
		return
	var page: Variant = load(HelpPopup).new()
	page.tour_wanted.connect(start_home_tour)
	add_child(page)


func _open_rewards() -> void:
	if has_node("RewardsPopup"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var page: Variant = load(RewardsPopup).new()
	page.all_wanted.connect(_open_collection)
	add_child(page)


## Once per festival per year: a short story from the doel and a gift
## (lanterns for Ramadan, a new outfit colour for each Eid and Pohela
## Boishakh, a small flag on the map for Bijoy Dibosh).
func _maybe_show_festival_story() -> void:
	var kind := Festival.get_today()
	if not Festival.should_show_story(kind) or has_node("FestivalStory"):
		return
	var story := Control.new()
	story.name = "FestivalStory"
	story.set_script(load(StorySceneScript))
	story.set("pages", Festival.get_pages(kind))
	story.set("last_button_text", "ঠিক আছে")
	story.connect("finished", func() -> void:
		Festival.mark_story_seen(kind)
		_refresh())
	add_child(story)
