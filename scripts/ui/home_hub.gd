extends Control
## HomeHub - the one home screen of the letter game (Letters mode).
##
## Kept small on purpose, so a 5-7 year old knows at once what to press:
##   - middle: one giant round green ▶ that plays the next level straight
##     away, with the place and level under it on a small plate;
##   - bottom middle: how to travel (দৌড় / গাড়ি / বাইক / নৌকা), with a
##     gold ring on the chosen one, and "আমার গ্যারেজ" to pick and paint
##     the car, bike or boat (GarageScreen);
##   - bottom left: "পথ" (the storybook map of the six places, WorldMap);
##     bottom right: "খেলাঘর" (the mini-games);
##   - top left: the child's hero in a round frame with name and stars; a
##     tap opens "আমার ঝুলি" (hero, album, garden, nest, my village,
##     stories, certificates); a "নতুন!" tag shows when something is new;
##   - top middle: the ribbon "অক্ষরের গ্রাম" (or the festival greeting);
##   - top right: sound on/off and a small blue lock for grown-ups (behind
##     a sum: settings, report, family, play time, how fast the game runs).
## Green is for playing, orange for fun things, blue for grown-ups, red ✕
## for closing. The first time, the hero maker opens by itself; coming back
## from a level, the map opens by itself.

signal start_requested(stage: int, level: int)

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const ExtremeMode = preload("res://scripts/extreme/extreme_mode.gd")
const ExtremeLaunchScript = preload("res://scripts/extreme/extreme_launch.gd")
const GameFeatures = preload("res://scripts/game_features.gd")
const MapIconScript = preload("res://scripts/ui/map_icon.gd")
const HomeDioramaScript = preload("res://scripts/ui/home_diorama.gd")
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

const PLAY_SIZE := 300.0
const PLAY_CENTER := Vector2(800, 448)
## The small picture on the place plate for each ride place.
const RIDE_ICONS := {
	"marine_drive": "beach",
	"village_road": "village",
	"tea_garden": "tea",
	"guava_canal": "ghat",
	"haor": "boat_race",
}

var _root: Control
var _title_ribbon: Control
var _festival_badge: Control
var _hero_button: Button
var _hero_icon: Control
var _hero_name: Label
var _hero_stars: Label
var _hello: Control
var _sound_button: Button
var _play_holder: Control
var _play: Button
var _place_icon: Control
var _play_sub: Label
var _bag_tag: Control
var _toast: PanelContainer
var _toast_tween: Tween
var _next_stage: int = 1
var _next_level: int = 1
var _mode_chips: Dictionary = {}
var _diorama: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# The living 3D picture: the hero in the chosen car, bike or boat.
	_diorama = Control.new()
	_diorama.name = "HomeDiorama"
	_diorama.set_script(HomeDioramaScript)
	add_child(_diorama)
	_diorama.call("show_mode", AdventureMode.get_mode(), false)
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
	elif GameManager.open_extreme_on_menu:
		# Back from an Extreme run ("অন্য রাইড"): its start screen again.
		GameManager.open_extreme_on_menu = false
		_open_extreme.call_deferred()
	else:
		_maybe_show_festival_story.call_deferred()


# =============================================================================
# Building
# =============================================================================

func _build() -> void:
	_build_top_bar()
	_build_play()
	_build_bottom()
	_build_modes()
	_build_extreme()

	_toast = PanelContainer.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast.add_theme_stylebox_override("panel", KidUI.make_style(Color("FFF6D8"), KidUI.COL_GOLD, 4, 26, 20))
	_toast.add_child(KidUI.make_label("", 30, KidUI.COL_DARK_GREEN))
	_toast.position = Vector2(440, 150)
	_toast.custom_minimum_size = Vector2(720, 0)
	_toast.modulate.a = 0.0
	_root.add_child(_toast)


func _build_top_bar() -> void:
	# The hero in a round wooden frame; a tap opens "আমার ঝুলি".
	_hero_button = KidUI.make_round_button("hero", 156, KidUI.COL_WOOD, true)
	_hero_button.position = Vector2(30, 18)
	_hero_button.pressed.connect(_open_bag)
	_root.add_child(_hero_button)
	_hero_icon = _hero_button.get_node("Icon")
	var bag := Control.new()
	bag.set_script(MapIconScript)
	bag.set("kind", "bag")
	bag.position = Vector2(104, 104)
	bag.size = Vector2(58, 58)
	_hero_button.add_child(bag)

	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := KidUI.make_style(Color(1.0, 0.98, 0.91, 0.96), KidUI.COL_WOOD, 4, 30, 18)
	plate_style.shadow_color = Color(0, 0, 0, 0.15)
	plate_style.shadow_size = 6
	plate_style.shadow_offset = Vector2(0, 3)
	plate.add_theme_stylebox_override("panel", plate_style)
	plate.position = Vector2(196, 40)
	plate.custom_minimum_size = Vector2(250, 0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", -4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(box)
	_hero_name = KidUI.make_label("", 32, KidUI.COL_DARK_GREEN)
	_hero_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_hero_name.clip_text = true
	_hero_name.custom_minimum_size = Vector2(220, 0)
	box.add_child(_hero_name)
	_hero_stars = KidUI.make_label("", 30, Color("C9861A"))
	_hero_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(_hero_stars)
	_root.add_child(plate)

	# A short hello under the hero; it fades away by itself.
	var bubble := PanelContainer.new()
	bubble.position = Vector2(40, 190)
	bubble.custom_minimum_size = Vector2(300, 0)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_theme_stylebox_override("panel", KidUI.make_style(Color.WHITE, KidUI.COL_PANEL_LINE, 3, 24, 14))
	var call_name := HeroProfile.get_call_name()
	var hello := "আসসালামু আলাইকুম!"
	if not call_name.is_empty():
		hello = "আসসালামু আলাইকুম,\n%s!" % call_name
	bubble.add_child(KidUI.make_label(hello, 24, KidUI.COL_DARK_GREEN))
	_root.add_child(bubble)
	_hello = bubble
	KidUI.pop_in(bubble, false)
	var fade := bubble.create_tween()
	fade.tween_interval(6.0)
	fade.tween_property(bubble, "modulate:a", 0.0, 0.8)
	fade.tween_callback(bubble.hide)

	# Title ribbon, with the festival moons and lanterns on it.
	_title_ribbon = KidUI.make_ribbon("অক্ষরের গ্রাম", 620, KidUI.COL_RIBBON, 44)
	_title_ribbon.position = Vector2(490, 22)
	_root.add_child(_title_ribbon)
	_festival_badge = Control.new()
	_festival_badge.set_script(FestivalBadgeScript)
	_festival_badge.position = Vector2(560, 22)
	_festival_badge.size = Vector2(480, 80)
	_root.add_child(_festival_badge)

	# Sound on/off: one tap, a speaker picture.
	_sound_button = KidUI.make_round_button("sound_on", 100, Color("5E9CC2"))
	_sound_button.position = Vector2(1336, 26)
	_sound_button.pressed.connect(_toggle_sound)
	_root.add_child(_sound_button)

	# Grown-ups: a small blue lock, behind a sum.
	var grown := KidUI.make_round_button("lock", 100, KidUI.COL_GROWN_UP)
	grown.position = Vector2(1460, 26)
	grown.pressed.connect(_open_grown_up_corner)
	_root.add_child(grown)
	var grown_label := KidUI.make_label("বড়দের", 22, Color.WHITE)
	grown_label.add_theme_color_override("font_outline_color", Color(0.05, 0.15, 0.25, 0.9))
	grown_label.add_theme_constant_override("outline_size", 6)
	grown_label.position = Vector2(1440, 130)
	grown_label.size = Vector2(140, 34)
	_root.add_child(grown_label)


## The giant round green play button: the next level, straight away.
func _build_play() -> void:
	# A soft sunny glow behind it, slowly turning rays.
	var glow := Control.new()
	glow.set_script(load("res://scripts/ui/kit/sun_rays.gd"))
	glow.size = Vector2(PLAY_SIZE, PLAY_SIZE) * 1.9
	glow.position = PLAY_CENTER - glow.size * 0.5
	_root.add_child(glow)

	_play_holder = Control.new()
	_play_holder.position = PLAY_CENTER - Vector2(PLAY_SIZE, PLAY_SIZE) * 0.5
	_play_holder.size = Vector2(PLAY_SIZE, PLAY_SIZE)
	_play_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_play_holder)
	_play = KidUI.make_round_button("play", PLAY_SIZE, KidUI.COL_BUTTON)
	for state in ["normal", "hover", "pressed"]:
		var style := _play.get_theme_stylebox(state) as StyleBoxFlat
		style.border_color = Color("FFD54A")
		style.border_width_left = 10
		style.border_width_right = 10
		style.border_width_top = 10
	var glyph := _play.get_node("Icon") as Control
	glyph.position = Vector2(PLAY_SIZE * 0.26, PLAY_SIZE * 0.22)
	glyph.size = Vector2(PLAY_SIZE * 0.5, PLAY_SIZE * 0.5)
	_play.pressed.connect(_on_play_pressed)
	_play_holder.add_child(_play)
	KidUI.breathe(_play_holder, 0.045, 1.8)

	# Under it: where the next level is, as a picture and a short line.
	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := KidUI.make_style(Color(1.0, 0.98, 0.91, 0.96), KidUI.COL_WOOD, 4, 34, 16)
	plate_style.shadow_color = Color(0, 0, 0, 0.18)
	plate_style.shadow_size = 6
	plate_style.shadow_offset = Vector2(0, 3)
	plate.add_theme_stylebox_override("panel", plate_style)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(row)
	_place_icon = Control.new()
	_place_icon.set_script(MapIconScript)
	_place_icon.custom_minimum_size = Vector2(60, 60)
	row.add_child(_place_icon)
	_play_sub = KidUI.make_label("", 30, KidUI.COL_DARK_GREEN)
	row.add_child(_play_sub)
	plate.custom_minimum_size = Vector2(420, 0)
	plate.position = Vector2(PLAY_CENTER.x - 210, PLAY_CENTER.y + PLAY_SIZE * 0.5 + 24)
	_root.add_child(plate)
	plate.resized.connect(func() -> void: plate.position.x = PLAY_CENTER.x - plate.size.x * 0.5)


func _build_bottom() -> void:
	# পথ (the map, wood like the map's board) and খেলাঘর (orange, fun).
	var map_tile := KidUI.make_picture_button("map", "পথ", Vector2(280, 250), Color("B9783A"), 36)
	KidUI.add_shine(map_tile, 22)
	map_tile.position = Vector2(60, 616)
	map_tile.pressed.connect(_open_map.bind(true))
	_root.add_child(map_tile)

	var corner := KidUI.make_picture_button("playhouse", "খেলাঘর", Vector2(280, 250), KidUI.COL_FUN, 36)
	KidUI.add_shine(corner, 22)
	corner.position = Vector2(1260, 616)
	corner.pressed.connect(_open_play_corner)
	_root.add_child(corner)


## The travel chips: one tap picks how the child goes through the next
## level. Every mode teaches the same letters; only the ride changes.
func _build_modes() -> void:
	var chip_size := Vector2(150, 150)
	var gap := 14.0
	var keys: Array[String] = AdventureMode.MODES.duplicate()
	keys.append("garage")
	var width := chip_size.x * keys.size() + gap * (keys.size() - 1)
	var x0 := PLAY_CENTER.x - width * 0.5
	for i in keys.size():
		var key := keys[i]
		var color: Color = AdventureMode.MODE_COLORS.get(key, Color("7E57C2"))
		var chip := KidUI.make_button("", 26, chip_size, color)
		KidUI.add_shine(chip, 22)
		chip.position = Vector2(x0 + (chip_size.x + gap) * i, 726)
		chip.pivot_offset = chip_size * 0.5
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", key)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(25, 8)
		icon.size = Vector2(100, 92)
		chip.add_child(icon)
		var title := "গ্যারেজ" if key == "garage" else AdventureMode.get_mode_name(key)
		var label := KidUI.make_label(title, 30, Color.WHITE)
		label.add_theme_color_override("font_outline_color", color.darkened(0.45))
		label.add_theme_constant_override("outline_size", 6)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.position = Vector2(0, 98)
		label.size = Vector2(chip_size.x, 44)
		chip.add_child(label)
		if key == "garage":
			chip.pressed.connect(_open_garage)
		else:
			chip.pressed.connect(_pick_mode.bind(key))
			var ring := Panel.new()
			ring.name = "Ring"
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.position = Vector2(-9, -9)
			ring.size = chip_size + Vector2(18, 18)
			var ring_style := KidUI.make_style(Color(0, 0, 0, 0), Color("FFD54A"), 8, 30, 0)
			ring_style.draw_center = false
			ring.add_theme_stylebox_override("panel", ring_style)
			chip.add_child(ring)
			_mode_chips[key] = chip
		_root.add_child(chip)


## Extreme Adventure: a dark flame button of its own, away from the
## children's play button and ride chips, for teenagers and grown-ups.
## Hidden when a grown-up turns Extreme off.
func _build_extreme() -> void:
	if not ExtremeMode.is_enabled() or not GameFeatures.is_mode_enabled(ExtremeMode.MODE):
		return
	var button := KidUI.make_button("", 26, Vector2(270, 196), Color("2A1418"))
	KidUI.apply_candy_style(button, Color("2A1418"), 30)
	KidUI.add_shine(button, 30)
	button.name = "ExtremeButton"
	button.position = Vector2(1300, 200)
	button.pivot_offset = button.size * 0.5
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.position = Vector2(-5, -5)
	ring.size = button.size + Vector2(10, 10)
	var ring_style := KidUI.make_style(Color(0, 0, 0, 0), Color("FF7A1A"), 5, 34, 0)
	ring_style.draw_center = false
	ring.add_theme_stylebox_override("panel", ring_style)
	button.add_child(ring)
	var flame := Control.new()
	flame.set_script(load("res://scripts/ui/map_icon.gd"))
	flame.set("kind", "flame")
	flame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flame.position = Vector2(95, 8)
	flame.size = Vector2(80, 80)
	button.add_child(flame)
	var title := KidUI.make_label("এক্সট্রিম", 40, Color("FFF3E6"))
	title.add_theme_constant_override("outline_size", 6)
	title.add_theme_color_override("font_outline_color", Color("5A1A08"))
	title.position = Vector2(0, 86)
	title.size = Vector2(270, 54)
	button.add_child(title)
	var sub := KidUI.make_label("বড়দের রোমাঞ্চ", 22, Color("FFB070"))
	sub.position = Vector2(0, 138)
	sub.size = Vector2(270, 36)
	button.add_child(sub)
	button.pressed.connect(_open_extreme)
	_root.add_child(button)
	KidUI.breathe(button, 0.02, 2.2)


func _open_extreme() -> void:
	if has_node("ExtremeLaunch"):
		return
	AudioManager.play_ui_sound(AudioManager.ui_open)
	var launch := Control.new()
	launch.name = "ExtremeLaunch"
	launch.set_script(ExtremeLaunchScript)
	launch.connect("closed", _refresh)
	add_child(launch)


# =============================================================================
# State
# =============================================================================

func _refresh() -> void:
	# Extreme on/off (a grown-up can switch it in their corner).
	var extreme_button := _root.get_node_or_null("ExtremeButton")
	if ExtremeMode.is_enabled() and extreme_button == null:
		_build_extreme()
	elif extreme_button != null:
		extreme_button.visible = ExtremeMode.is_enabled()
	var total_stars := VehicleCatalog.total_stars()

	# Hero.
	var hero_name := HeroProfile.get_hero_name()
	_hero_name.text = hero_name if not hero_name.is_empty() else "আমার হিরো"
	_hero_stars.text = "★ %s" % KidUI.bn(total_stars)
	_hero_icon.queue_redraw()

	# The next level to play.
	_next_stage = clampi(ListenManager.get_reached_stage(), 1, ListenManager.get_stage_count())
	if not ListenManager.is_stage_unlocked(_next_stage):
		_next_stage = ListenManager.get_unlocked_stage()
	_next_level = WorldMapScript.default_level_for(_next_stage)
	var place := str(ListenManager.get_stage_info(_next_stage).get("place", ""))
	_place_icon.set("kind", WorldMapScript.STOP_ICONS[(_next_stage - 1) % WorldMapScript.STOP_ICONS.size()])
	_place_icon.queue_redraw()
	var mode := AdventureMode.get_mode()
	if mode != AdventureMode.RUNNER:
		var ride := AdventureMode.get_place(mode)
		place = "%s · %s" % [AdventureMode.get_mode_name(mode), AdventureMode.get_place_name(ride, true)]
		_place_icon.set("kind", str(RIDE_ICONS.get(ride, "village")))
	if FamilyPlay.is_together():
		_play_sub.text = "%s · লেভেল %s · %s" % [place, KidUI.bn(_next_level), FamilyPlay.get_mode_label()]
	else:
		# The next mission of the Learning World (or Doel's revision).
		var next: Dictionary = Journey.recommended()
		var index := Curriculum.mission_index(str(next.get("id", "")))
		if index >= 0:
			_play_sub.text = "মিশন %s · %s" % [KidUI.bn(index + 1), str(next.get("title", ""))]
		else:
			_play_sub.text = str(next.get("title", ""))
	for key: String in _mode_chips:
		var chip := _mode_chips[key] as Control
		var chosen := key == mode
		chip.get_node("Ring").visible = chosen
		chip.scale = Vector2(1.08, 1.08) if chosen else Vector2.ONE
		chip.modulate = Color.WHITE if chosen else Color(1, 1, 1, 0.82)

	# Sound picture.
	var sound_on := AudioManager.is_music_enabled() or AudioManager.is_sfx_enabled()
	var sound_icon := _sound_button.get_node("Icon") as Control
	sound_icon.set("kind", "sound_on" if sound_on else "sound_off")
	sound_icon.queue_redraw()

	# Something new waits in the bag?
	var has_new := not LetterPictures.get_new_unlocked().is_empty() or DoelNest.get_pending_count() > 0
	if has_new and (_bag_tag == null or not is_instance_valid(_bag_tag)):
		_bag_tag = KidUI.add_new_tag(_hero_button, Vector2(96, -16))
	elif not has_new and _bag_tag and is_instance_valid(_bag_tag):
		_bag_tag.queue_free()
		_bag_tag = null

	var festival := Festival.get_today()
	_title_ribbon.set("text", Festival.get_greeting(festival) if not festival.is_empty() else "অক্ষরের গ্রাম")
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
	_diorama.call("show_mode", mode)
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
	garage.connect("closed", func() -> void: _diorama.call("rebuild", AdventureMode.get_mode()))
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
