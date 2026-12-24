extends Control
## HomeHub - the one home screen of the letter game (premium prototype).
##
## The screen is the child's living village (HomeVillage, 3D): the hero on
## the sandy road, Doel flying about, ducks on the pond, butterflies, swaying
## trees. Almost no words, so a 4 year old who cannot read knows what to do:
##   - bottom middle: one big round ▶ (PlayOrb) that starts the next mission
##     straight away (or Doel's revision when old letters are due), with the
##     mission's letters under it as a small hint;
##   - three round pictures float over places in the village:
##       the maktab (book) -> আমার কায়দা,
##       the field (playhouse) -> খেলাঘর (the mini-games),
##       the road's gate (map) -> the adventure map (হরফের রাজ্য);
##   - bottom left: the ride (দৌড় / গাড়ি / বাইক / নৌকা / বিমান) as one round
##     picture; a tap opens the rides and the garage as pictures;
##   - top left: the child's hero in a round frame (আমার ঝুলি) and the stars;
##   - top right: sound on/off and a small blue lock for grown-ups.
## Tapping the hero, Doel or the pond makes them react (a jump, a flight, a
## duck that dives). The first time, the hero maker opens by itself; coming
## back from a level, the map opens by itself.

signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const GameFeatures = preload("res://scripts/game_features.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const HomeVillageScript = preload("res://scripts/ui/premium/home_village.gd")
const SoftUI = preload("res://scripts/ui/premium/soft_ui.gd")
const WorldMapScript = preload("res://scripts/ui/world_map.gd")
const MyBagScript = preload("res://scripts/ui/my_bag.gd")
const GrownUpCornerScript = preload("res://scripts/ui/grown_up_corner.gd")
const PlayCornerScript = preload("res://scripts/ui/mini_games/play_corner.gd")
const HeroCreatorScript = preload("res://scripts/ui/hero_creator.gd")
const StorySceneScript = preload("res://scripts/ui/story_scene.gd")
const FestivalBadgeScript = preload("res://scripts/ui/festival_badge.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const LetterPictures = preload("res://scripts/story/letter_pictures.gd")
const DoelNest = preload("res://scripts/story/doel_nest.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const Festival = preload("res://scripts/family/festival.gd")
const ModeIconScript = preload("res://scripts/ui/mode_icon.gd")
const GarageScreenScript = preload("res://scripts/ui/garage_screen.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const JourneyMapScript = preload("res://scripts/learning/journey_map.gd")
const MissionScreenScript = preload("res://scripts/learning/mission_screen.gd")
const CollectionScreenScript = preload("res://scripts/learning/collection_screen.gd")
const MyVillageScript = preload("res://scripts/ui/my_village.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")

const PLAY_SIZE := 250.0
const PLAY_CENTER := Vector2(800, 742)
## The places in the village the child can open: [place, picture, colour].
const PLACES := [["maktab", "story", Color("6A4C9C")], ["field", "playhouse", Color("E8892B")], ["road", "map", Color("2E86C1")]]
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
var _hero_icon: Control
var _hero_name: Label
var _hero_stars: Label
var _hello: Control
var _sound_button: Button
var _star_plate: Control
var _help_button: Button
var _play: Button
var _play_letters: Label
var _bag_tag: Control
var _toast: PanelContainer
var _toast_tween: Tween
var _next_stage: int = 1
var _next_level: int = 1
var _mode_chips: Dictionary = {}
var _stage: Control
var _village: Node
var _badges: Dictionary = {}   # place -> PlaceBadge
var _ride_button: Button
var _ride_tray: Control


## Pages that hide the whole home, and pages that hide its buttons (the
## village stays, still, at the edges of a wide phone).
const PAGES_OVER_ALL: Array[String] = ["Mission"]
const PAGES_OVER_BUTTONS: Array[String] = ["Mission", "JourneyMap", "MyVillage", "MyQaida", "Collection"]


## What lies under a page is not drawn again and again: before this the
## village, the buttons and the map all kept drawing behind a lesson (a
## 3D game cost 1,180 draw calls instead of 130).
func _update_cover() -> void:
	var all := false
	var buttons := false
	var any := false
	for i in range(_root.get_index() + 1, get_child_count()):
		var page := get_child(i) as Control
		# Not while a page fades in or out: the home shows through it then.
		if page == null or not page.visible or page.is_queued_for_deletion() or page.name == &"CoachOverlay" or page.modulate.a < 0.999:
			continue
		any = true
		all = all or PAGES_OVER_ALL.has(str(page.name))
		buttons = buttons or PAGES_OVER_BUTTONS.has(str(page.name))
	_root.visible = not buttons
	_stage.call("put_away", all)
	_stage.call("freeze", any)
	_village.process_mode = Node.PROCESS_MODE_DISABLED if any else Node.PROCESS_MODE_INHERIT
	var map := get_node_or_null("JourneyMap") as Control
	if map:
		map.visible = not all


func _ready() -> void:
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
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build()
	_refresh()
	if not HeroProfile.is_created():
		_open_hero_creator.call_deferred()
	elif MissionSession.awaiting_run:
		# Back from a mission's run: the mission goes on where it was (or,
		# after the play-time goodbye, waits on the map for next time).
		if MissionSession.auto_open:
			_resume_mission.call_deferred()
		else:
			MissionSession.clear()
	elif GameManager.open_stage_map_on_menu:
		# Back from a level: show where the child is on the map.
		_open_stage_map.call_deferred(false)
	elif Tutorial.due("home") and Journey.done_count() == 0:
		# A child who has not played yet: Doel shows the village first.
		start_home_tour.call_deferred()
	else:
		_maybe_show_festival_story.call_deferred()


# =============================================================================
# Doel's home tour
# =============================================================================

## One thing at a time, with a light and a hand; the child ends it with
## their own tap on Play (which starts the first mission).
func start_home_tour() -> Control:
	if has_node("CoachOverlay"):
		return get_node("CoachOverlay")
	var tour := CoachOverlayScript.new()
	tour.name = "CoachOverlay"
	tour.tour_id = "home"
	tour.steps = [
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
	_build_top_bar()
	_build_play()
	_build_modes()

	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFF6D8"), KidUI.COL_GOLD, 4, 26, 20))
	_toast.add_child(KidUI.make_label("", 30, KidUI.COL_DARK_GREEN))
	_toast.position = Vector2(440, 150)
	_toast.custom_minimum_size = Vector2(720, 0)
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _build_top_bar() -> void:
	# The hero in a round frame; a tap opens "আমার ঝুলি".
	_hero_button = KidUI.make_round_button("hero", 132, Color("F2B84B"), true)
	_hero_button.position = Vector2(28, 20)
	_hero_button.pressed.connect(_open_bag)
	_root.add_child(_hero_button)
	_hero_icon = _hero_button.get_node("Icon")
	var bag := Control.new()
	bag.set_script(MapIconScript)
	bag.set("kind", "bag")
	bag.position = Vector2(88, 88)
	bag.size = Vector2(52, 52)
	_hero_button.add_child(bag)
	# Stars: a small gold pill (a number and a star, no words).
	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := KidUI.make_style(Color(1.0, 1.0, 1.0, 0.92), Color("F2B84B"), 4, 30, 14)
	plate_style.shadow_color = Color(0, 0, 0, 0.15)
	plate_style.shadow_size = 8
	plate_style.shadow_offset = Vector2(0, 4)
	plate.add_theme_stylebox_override("panel", plate_style)
	plate.position = Vector2(170, 48)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(box)
	box.add_child(KidUI.make_star(40, true))
	_hero_stars = KidUI.make_label("", 34, Color("B8740F"))
	box.add_child(_hero_stars)
	_root.add_child(plate)
	_star_plate = plate
	# The hero's name is kept for the grown-ups' screens; hidden here.
	_hero_name = KidUI.make_label("", 2, KidUI.COL_DARK_GREEN)
	_hero_name.visible = false
	_root.add_child(_hero_name)

	# A short hello by the hero; it fades away by itself.
	var bubble := PanelContainer.new()
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bubble_style := KidUI.make_style(Color.WHITE, Color.WHITE, 0, 28, 14)
	bubble_style.shadow_color = Color(0, 0, 0, 0.18)
	bubble_style.shadow_size = 10
	bubble_style.shadow_offset = Vector2(0, 4)
	bubble.add_theme_stylebox_override("panel", bubble_style)
	var call_name := HeroProfile.get_call_name()
	var hello := "আসসালামু আলাইকুম!"
	if not call_name.is_empty():
		hello = "আসসালামু আলাইকুম, %s!" % call_name
	bubble.add_child(KidUI.make_label(hello, 26, SoftUI.INK))
	_root.add_child(bubble)
	_hello = bubble
	var at: Vector2 = _village.call("hero_screen")
	bubble.position = Vector2(minf(at.x + 40.0, KidUI.BASE_SIZE.x - 420.0), at.y - 275.0)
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

	# Doel's ?: plays the home tour again ("how do I play?").
	_help_button = KidUI.make_round_button("help", 92, Color("E8892B"))
	_help_button.name = "Help"
	_help_button.position = Vector2(1238, 26)
	_help_button.pressed.connect(func() -> void:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		start_home_tour())
	_root.add_child(_help_button)

	# Sound on/off: one tap, a speaker picture.
	_sound_button = KidUI.make_round_button("sound_on", 92, Color("5E9CC2"))
	_sound_button.position = Vector2(1356, 26)
	_sound_button.pressed.connect(_toggle_sound)
	_root.add_child(_sound_button)

	# Grown-ups: a small blue lock, behind a sum.
	var grown := KidUI.make_round_button("lock", 92, KidUI.COL_GROWN_UP)
	grown.name = "GrownUps"
	grown.position = Vector2(1474, 26)
	grown.pressed.connect(_open_grown_up_corner)
	_root.add_child(grown)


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


## The three round pictures over the maktab, the field and the gate.
func _build_places() -> void:
	for i in PLACES.size():
		var info: Array = PLACES[i]
		var badge: Button = SoftUI.PlaceBadge.new().setup(str(info[1]), info[2], 118.0)
		badge.name = "Place_%s" % info[0]
		badge.set("phase", float(i) * 1.7)
		badge.pressed.connect(_open_place.bind(str(info[0])))
		_root.add_child(badge)
		_badges[str(info[0])] = badge
	_place_badges()


func _process(_delta: float) -> void:
	_update_cover()
	if _root.visible:
		_place_badges()


func _place_badges() -> void:
	if _village == null:
		return
	for place: String in _badges:
		var badge := _badges[place] as Button
		if is_instance_valid(badge):
			badge.call("point_at", _village.call("anchor_screen", place))


func _open_place(place: String) -> void:
	_village.call("react", place)
	match place:
		"maktab":
			_open_qaida()
		"field":
			_open_play_corner()
		"road":
			_open_map(true)


## আমার কায়দা straight from the maktab.
func _open_qaida() -> void:
	if has_node("MyQaida"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var screen := Control.new()
	screen.name = "MyQaida"
	screen.set_script(load("res://scripts/learning/my_qaida.gd"))
	add_child(screen)


## The one big round ▶: the next mission, straight away.
func _build_play() -> void:
	var glow: Control = SoftUI.Glow.new()
	glow.size = Vector2(PLAY_SIZE, PLAY_SIZE) * 2.0
	glow.position = PLAY_CENTER - glow.size * 0.5
	_root.add_child(glow)
	_play = SoftUI.PlayOrb.new()
	_play.name = "Play"
	_play.size = Vector2(PLAY_SIZE, PLAY_SIZE)
	_play.position = PLAY_CENTER - _play.size * 0.5 - Vector2(0, 26)
	_play.pressed.connect(_on_play_pressed)
	_root.add_child(_play)
	# Under it: the next mission's letters, as a hint (no words).
	var pill := PanelContainer.new()
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pill_style := KidUI.make_style(Color(1, 1, 1, 0.94), SoftUI.GOLD, 4, 26, 10)
	pill_style.content_margin_left = 22
	pill_style.content_margin_right = 22
	pill_style.content_margin_top = 0
	pill_style.content_margin_bottom = 4
	pill_style.shadow_color = Color(0, 0, 0, 0.18)
	pill_style.shadow_size = 8
	pill_style.shadow_offset = Vector2(0, 4)
	pill.add_theme_stylebox_override("panel", pill_style)
	_play_letters = KidUI.make_arabic_label("", 40, SoftUI.INK)
	_play_letters.name = "PlayLetters"
	pill.add_child(_play_letters)
	pill.position = Vector2(PLAY_CENTER.x - 90, PLAY_CENTER.y + PLAY_SIZE * 0.5 - 50)
	_root.add_child(pill)
	pill.resized.connect(func() -> void: pill.position.x = PLAY_CENTER.x - pill.size.x * 0.5)


## The ride: one round picture (bottom left). A tap opens the rides and
## the garage as a row of pictures; a tap on one picks it.
func _build_modes() -> void:
	_ride_button = SoftUI.OrbButton.new().setup(AdventureMode.get_mode(), AdventureMode.MODE_COLORS.get(AdventureMode.get_mode(), Color("4C9A3F")), 132.0, true)
	_ride_button.name = "Ride"
	_ride_button.position = Vector2(54, 730)
	_ride_button.pressed.connect(_toggle_rides)
	_root.add_child(_ride_button)
	_ride_tray = Control.new()
	_ride_tray.name = "RideTray"
	_ride_tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ride_tray.visible = false
	_root.add_child(_ride_tray)
	var keys: Array[String] = AdventureMode.MODES.duplicate()
	keys.append("garage")
	for i in keys.size():
		var key := keys[i]
		var color: Color = AdventureMode.MODE_COLORS.get(key, Color("7E57C2"))
		var chip: Button = SoftUI.OrbButton.new().setup(key, color, 112.0, true)
		chip.name = "Mode_%s" % key
		chip.position = Vector2(54 + 8, 600 - 124.0 * float(i))
		if key == "garage":
			chip.pressed.connect(_open_garage)
		else:
			chip.pressed.connect(_pick_mode.bind(key))
			_mode_chips[key] = chip
		_ride_tray.add_child(chip)


func _toggle_rides() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_ride_tray.visible = not _ride_tray.visible
	if _ride_tray.visible:
		var i := 0
		for chip: Control in _ride_tray.get_children():
			chip.scale = Vector2(0.2, 0.2)
			chip.modulate.a = 0.0
			var tween := chip.create_tween().set_parallel(true)
			tween.tween_property(chip, "scale", Vector2.ONE, 0.25).set_delay(0.04 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(chip, "modulate:a", 1.0, 0.15).set_delay(0.04 * float(i))
			i += 1


# =============================================================================
# State
# =============================================================================

func _refresh() -> void:
	var total_stars := VehicleCatalog.total_stars()

	# Hero.
	var hero_name := HeroProfile.get_hero_name()
	_hero_name.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	_hero_stars.text = KidUI.bn(total_stars)
	_hero_icon.queue_redraw()

	# The next level to play (playing together keeps the stage levels).
	_next_stage = clampi(ListenManager.get_reached_stage(), 1, ListenManager.get_stage_count())
	if not ListenManager.is_stage_unlocked(_next_stage):
		_next_stage = ListenManager.get_unlocked_stage()
	_next_level = WorldMapScript.default_level_for(_next_stage)
	var mode := AdventureMode.get_mode()
	# The next mission's letters under the ▶ (or nothing for a revision).
	var next: Dictionary = Journey.recommended()
	var hint: Array[String] = []
	var source: Array = next.get("new", []) if not (next.get("new", []) as Array).is_empty() else next.get("review", [])
	for id in source:
		if hint.size() >= 4 or str(id) == "*":
			continue
		hint.append(str(ListenManager.get_letter(str(id)).get("letter", "")))
	_play_letters.text = "  ".join(hint) if not FamilyPlay.is_together() else ""
	_play_letters.get_parent().visible = not _play_letters.text.strip_edges().is_empty()
	# The ride picture shows the chosen ride; the chosen one glows in the row.
	if _ride_button:
		_ride_button.set("base_color", AdventureMode.MODE_COLORS.get(mode, Color("4C9A3F")))
		var icon := _ride_button.get("icon_node") as Control
		icon.set("kind", mode)
		icon.queue_redraw()
	for key: String in _mode_chips:
		var chip := _mode_chips[key] as Control
		chip.set("ring", key == mode)

	# Sound picture.
	var sound_on := AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled()
	var sound_icon := _sound_button.get_node("Icon") as Control
	sound_icon.set("kind", "sound_on" if sound_on else "sound_off")
	sound_icon.queue_redraw()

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


func _show_toast(text: String) -> void:
	(_toast.get_child(0) as Label).text = text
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
		if not ListenManager.is_level_unlocked(_next_stage, _next_level):
			return
		AudioManager.play_ui_sound(AudioManager.ui_click)
		start_requested.emit(_next_stage, _next_level)
		return
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_village.call("react", "play")
	_open_mission(Journey.recommended())


## "পথ": the map of the Learning World (হরফের রাজ্য).
func _open_map(with_sound: bool = true) -> void:
	if has_node("JourneyMap"):
		return
	if with_sound:
		AudioManager.play_ui_sound(AudioManager.ui_open)
	var map := Control.new()
	map.name = "JourneyMap"
	map.set_script(JourneyMapScript)
	map.connect("closed", _refresh)
	map.connect("mission_requested", _open_mission)
	map.connect("stage_map_requested", _open_stage_map.bind(true))
	map.connect("village_requested", _open_village)
	map.connect("collection_requested", _open_collection)
	add_child(map)


## A mission of the Learning World, on top of everything.
func _open_mission(entry: Dictionary) -> Control:
	var old := get_node_or_null("Mission")
	if old:
		old.free()
	var screen := Control.new()
	screen.name = "Mission"
	screen.set_script(MissionScreenScript)
	screen.set("mission", entry)
	screen.connect("closed", _on_mission_closed)
	screen.connect("run_requested", func(stage: int, level: int) -> void: start_requested.emit(stage, level))
	screen.connect("village_requested", func() -> void:
		screen.queue_free()
		_on_mission_closed()
		_open_village())
	screen.connect("next_requested", func() -> void:
		screen.queue_free()
		_open_mission.call_deferred(Journey.recommended()))
	add_child(screen)
	return screen


func _resume_mission() -> void:
	var screen := _open_mission(MissionSession.active)
	screen.call("on_run_returned")


func _on_mission_closed() -> void:
	var map := get_node_or_null("JourneyMap")
	if map:
		map.queue_free()
		_open_map.call_deferred(false)
	_refresh()


func _open_village() -> void:
	var village := Control.new()
	village.name = "MyVillage"
	village.set_script(MyVillageScript)
	village.connect("closed", _refresh)
	add_child(village)
	Rewards.mark_seen("village")


func _open_collection() -> void:
	var screen := Control.new()
	screen.name = "Collection"
	screen.set_script(CollectionScreenScript)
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
	map.set_script(WorldMapScript)
	map.connect("closed", _refresh)
	map.connect("start_requested", func(s: int, l: int) -> void: start_requested.emit(s, l))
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


## "তোমার হিরো বানাও": boy or girl, outfit, colour and name.
func _open_hero_creator() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if has_node("HeroCreator"):
		return
	var creator := Control.new()
	creator.name = "HeroCreator"
	creator.set_script(HeroCreatorScript)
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
	bag.set_script(MyBagScript)
	bag.connect("closed", _refresh)
	add_child(bag)


func _pick_mode(mode: String) -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	AdventureMode.set_mode(mode)
	_ride_tray.visible = false
	_refresh()
	if mode == AdventureMode.PLANE:
		_show_toast("ছোট বিমানে গ্রামের আকাশে উড়ি!")
	elif mode != AdventureMode.RUNNER:
		_show_toast("%s · %s" % [AdventureMode.get_mode_name(mode), AdventureMode.get_place_name(AdventureMode.get_place(mode))])
	else:
		_show_toast("দৌড়ে চলো অক্ষরের গ্রামে!")


func _open_garage() -> void:
	if has_node("Garage"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var garage := Control.new()
	garage.name = "Garage"
	garage.set_script(GarageScreenScript)
	var mode := AdventureMode.get_mode()
	garage.set("start_mode", mode if mode != AdventureMode.RUNNER and mode != AdventureMode.PLANE else AdventureMode.CAR)
	garage.connect("closed", _refresh)
	_ride_tray.visible = false
	garage.connect("play_requested", _on_play_pressed)
	add_child(garage)


func _open_play_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var corner := Control.new()
	corner.set_script(PlayCornerScript)
	corner.connect("closed", _refresh)
	add_child(corner)


func _open_grown_up_corner() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var corner := Control.new()
	corner.set_script(GrownUpCornerScript)
	corner.connect("closed", _refresh)
	corner.connect("changed", _refresh)
	add_child(corner)


## Once per festival per year: a short story from the doel and a gift
## (lanterns for Ramadan, a new outfit colour for each Eid and Pohela
## Boishakh, a small flag on the map for Bijoy Dibosh).
func _maybe_show_festival_story() -> void:
	var kind := Festival.get_today()
	if not Festival.should_show_story(kind) or has_node("FestivalStory"):
		return
	var story := Control.new()
	story.name = "FestivalStory"
	story.set_script(StorySceneScript)
	story.set("pages", Festival.get_pages(kind))
	story.set("last_button_text", "ঠিক আছে")
	story.connect("finished", func() -> void:
		Festival.mark_story_seen(kind)
		_refresh())
	add_child(story)
