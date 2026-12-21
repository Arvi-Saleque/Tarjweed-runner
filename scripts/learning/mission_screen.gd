extends Control
## MissionScreen - one mission of a Learning World, step by step, with Doel
## at the child's side the whole way:
##   1 intro     the story, then the new letters, big, heard and named
##   2 practice  a short untimed game with the mission's letters
##   3 run       the adventure in the child's ride (runner, car, bike,
##               boat or plane): the story goal fills with every right letter
##   4 special   a special challenge (some missions)
##   5 check     the learning check: alone, no help, no clock
##   6 celebrate stars, Doel's story ending and the rewards
## Every step starts from a card with one big ▶, so the child is never
## rushed. The run leaves this screen for the 3D game; MissionSession keeps
## the place and the home screen opens the mission again afterwards.

signal closed
signal run_requested(stage: int, level: int)
signal village_requested
signal next_requested

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const StoryArt = preload("res://scripts/story/story_art.gd")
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
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const LearningCheckScript = preload("res://scripts/learning/activities/learning_check.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")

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
const SCENES := {"field": "paddy", "bridge": "village_calm", "market": "fair", "river": "ghat",
	"tea": "tea", "hills": "tea", "forest": "forest", "fair": "fair"}
const RUN_NEEDED := {"4-5": 5, "6-7": 6, "8-10": 7}

var mission: Dictionary = {}
var _root: Control
var _content: Control
var _doel: Control
var _dots: HBoxContainer
var _steps: Array[String] = []
var _scene_kind: String = "paddy"
var _activity: Control
var _new_rewards: Array[String] = []
var _stars: int = 0


## The mission's place behind the cards: drawn plainly (no letters, no
## second bird), so nothing in the picture competes with the lesson.
class SceneBack extends Control:
	var kind: String = "paddy"
	var t: float = 0.0
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var w := size.x
		var h := size.y
		var sky_top := StoryArt.SKY_DAY_TOP
		var sky_low := StoryArt.SKY_DAY_LOW
		if kind == "forest":
			sky_top = Color("9ED9C9")
			sky_low = Color("E3F5EA")
		elif kind == "fair":
			sky_top = StoryArt.SKY_EVENING_TOP
			sky_low = StoryArt.SKY_EVENING_LOW
		draw_rect(Rect2(0, 0, w, h * 0.62), sky_top)
		draw_rect(Rect2(0, h * 0.3, w, h * 0.32), sky_low)
		StoryArt.sun(self, Vector2(w * 0.84, h * 0.17), h * 0.08)
		StoryArt.cloud(self, Vector2(w * 0.2 + 20.0 * sin(t * 0.2), h * 0.16), h / 700.0)
		StoryArt.cloud(self, Vector2(w * 0.55, h * 0.1), h / 900.0)
		var ground := Color("8CC063")
		match kind:
			"ghat":
				draw_rect(Rect2(0, h * 0.62, w, h * 0.38), StoryArt.WATER)
				for k in 6:
					var y := h * 0.66 + 26.0 * float(k)
					draw_line(Vector2(0, y + 4.0 * sin(t + k)), Vector2(w, y + 4.0 * sin(t * 1.2 + k)), StoryArt.WATER_LIGHT, 3.0)
				StoryArt.boat(self, Vector2(w * 0.18, h * 0.78 + 4.0 * sin(t)), h / 900.0, true)
			"tea":
				var hill := PackedVector2Array([Vector2(0, h)])
				for k in 25:
					var x := w * float(k) / 24.0
					hill.append(Vector2(x, h * 0.55 + 30.0 * sin(x * 0.006)))
				hill.append(Vector2(w, h))
				draw_colored_polygon(hill, Color("5FA548"))
				for row in 5:
					for k in 12:
						StoryArt.ellipse(self, Vector2(w * float(k) / 11.0 + 30.0 * float(row % 2), h * 0.64 + 44.0 * float(row)), 46, 18, Color("2E8B45"))
			"forest":
				draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("6E9B5A"))
				for k in 9:
					StoryArt.mangrove(self, Vector2(w * (0.04 + 0.12 * float(k)), h * 0.66), h / 700.0)
			_:
				draw_rect(Rect2(0, h * 0.62, w, h * 0.38), ground)
				if kind == "paddy":
					StoryArt.paddy_rows(self, Rect2(0, 0, w, h), 0.7)
				if kind == "fair":
					for k in 7:
						StoryArt.kite(self, Vector2(w * (0.1 + 0.13 * float(k)), h * (0.2 + 0.05 * sin(t + k))), h / 1400.0, ActivityArt.GEM_COLORS[k % 5], t)
		StoryArt.tree(self, Vector2(w * 0.12, h * 0.64), h / 650.0)
		StoryArt.tree(self, Vector2(w * 0.93, h * 0.66), h / 700.0)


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
	_scene_kind = str(SCENES.get(str(mission.get("scene", "field")), "paddy"))

	var back := SceneBack.new()
	back.kind = _scene_kind
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	_root = KidUI.make_screen(self, Color(0.04, 0.1, 0.05, 0.12))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build_frame()
	_show_step(MissionSession.step if not MissionSession.step.is_empty() else "intro")
	KidUI.open_screen(self, _root)


func _build_frame() -> void:
	var title := str(mission.get("title", ""))
	var index := Curriculum.mission_index(str(mission.get("id", "")))
	if index >= 0:
		title = "%s. %s" % [KidUI.bn(index + 1), title]
	var ribbon := KidUI.make_ribbon(title, 760, KidUI.COL_RIBBON, 40)
	ribbon.position = Vector2(420, 14)
	_root.add_child(ribbon)
	var close := KidUI.make_close_button(80.0)
	close.position = Vector2(1490, 24)
	close.pressed.connect(_close)
	_root.add_child(close)
	_dots = HBoxContainer.new()
	_dots.position = Vector2(470, 122)
	_dots.add_theme_constant_override("separation", 8)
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
	for child in _dots.get_children():
		child.queue_free()
	var reached := true
	for step in _steps:
		var chip := PanelContainer.new()
		var here := step == current
		var color := KidUI.COL_GOLD if here else (KidUI.COL_BUTTON if reached else Color(0.6, 0.6, 0.55, 0.7))
		chip.add_theme_stylebox_override("panel", KidUI.make_style(color, color.darkened(0.3), 3, 20, 10))
		chip.add_child(KidUI.make_label(str(STEP_NAMES.get(step, step)), 22, Color.WHITE))
		_dots.add_child(chip)
		if here:
			reached = false
	_dots.position.x = 800.0 - _dots.get_combined_minimum_size().x * 0.5


func _clear() -> void:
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
	var story_line := "journey_revision" if bool(mission.get("revision", false)) else "%s_intro" % id
	_doel.call("say", story_line, "", 4.5)
	var shown := _letters_new()
	var is_new := not shown.is_empty()
	if not is_new:
		var review := Curriculum.mission_letters(mission)
		for letter_id in review:
			if shown.size() >= 7:
				break
			shown.append(letter_id)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.94), KidUI.COL_PANEL_LINE, 5, 40, 20))
	panel.position = Vector2(330, 200)
	panel.size = Vector2(940, 470)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var joined := Curriculum.world_of(mission) == Curriculum.WORLD_JOINED
	if joined:
		_show_forms_intro(box, shown, is_new)
		return
	var heads := {"muqattaat": ["নতুন রহস্যের হরফ", "আগের রহস্য"], "harakat": ["নতুন হরকত", "আগের হরকত"],
		"tanween": ["নতুন তানবীন", "আগের তানবীন"], "mashq_harakat": ["নতুন শব্দ", "আগের শব্দ"],
		"khari": ["নতুন খাড়া হরকত", "আগের হরকত"]}
	var head: Array = heads.get(Curriculum.world_of(mission), ["নতুন বন্ধু হরফ", "আগের বন্ধুরা"])
	box.add_child(KidUI.make_label(str(head[0]) if is_new else str(head[1]), 38, KidUI.COL_DARK_GREEN))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 22 if is_new else 12)
	box.add_child(row)
	var tile_size := Vector2(220, 240) if is_new else Vector2(112, 130)
	# Many items (World 4 shows 7 new marked letters) share the panel's width.
	var gap := 22.0 if is_new else 12.0
	var fit_w := (880.0 - gap * float(maxi(0, shown.size() - 1))) / float(maxi(1, shown.size()))
	var base_font := 150 if is_new else 76
	if fit_w < tile_size.x:
		base_font = int(float(base_font) * fit_w / tile_size.x)
		tile_size = Vector2(fit_w, minf(tile_size.y, minf(190.0, fit_w * 1.1 + 30.0)))
	var tiles: Array[Control] = []
	for letter_id in shown:
		var glyphs := str(ListenManager.get_letter(letter_id).get("letter", ""))
		var holder := VBoxContainer.new()
		holder.alignment = BoxContainer.ALIGNMENT_CENTER
		holder.add_theme_constant_override("separation", 14)
		row.add_child(holder)
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.custom_minimum_size = tile_size + Vector2(0, 12)
		button.name = "Letter_%s" % letter_id
		for style_name in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		# A wide opening like كهيعص shrinks itself to fit (make_arabic_label).
		var font := base_font
		var face: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
		var wide := face.get_string_size(glyphs, HORIZONTAL_ALIGNMENT_LEFT, -1, font).x
		if wide > tile_size.x * 0.82:   # e.g. حم عسق, two words
			font = int(float(font) * tile_size.x * 0.82 / wide)
		var tile := KidUI.make_letter_tile(glyphs, tile_size, font)
		if font != base_font:
			# Already fitted to the tile: no second shrink.
			(tile.get_node("Letter") as Label).add_theme_font_size_override("font_size", font)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(tile)
		button.pivot_offset = tile_size * 0.5
		button.pressed.connect(_present_letter.bind(letter_id, button))
		holder.add_child(button)
		var name_label := KidUI.make_label(str(ListenManager.get_letter(letter_id).get("bangla", "")), 30 if is_new and shown.size() <= 3 else 22, KidUI.COL_INK)
		name_label.custom_minimum_size.x = tile_size.x
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		holder.add_child(name_label)
		tiles.append(button)
	var words := Curriculum.world_of(mission) == Curriculum.WORLD_WORDS
	box.add_child(KidUI.make_label("শব্দটা ছুঁয়ে দাও, আবার শুনবে" if words else "হরফটা ছুঁয়ে দাও, আবার শুনবে", 24, KidUI.COL_SOFT))
	# The village story: what this mission will build at home.
	if not bool(mission.get("revision", false)) and not Journey.is_passed(id):
		var world := Curriculum.world_of(mission)
		var step := VillageStory.step_for(int(Journey.done_count(world)) + 1, world)
		if not step.is_empty():
			var story := KidUI.make_label("গ্রামের গল্প: এবার তৈরি হবে %s" % str(step[2]), 28, KidUI.COL_FUN)
			story.name = "StoryGoal"
			box.add_child(story)
	var go := KidUI.make_glossy_button("▶ চলো খেলি", 40, Vector2(340, 100), KidUI.COL_BUTTON)
	go.name = "Go"
	go.position = Vector2(630, 720)
	go.pressed.connect(_next_step)
	_content.add_child(go)
	KidUI.breathe(go, 0.04, 1.8)
	# A tall panel (long names on two lines) pushes the button down.
	panel.resized.connect(func() -> void:
		if is_instance_valid(go):
			go.position.y = clampf(panel.position.y + panel.size.y + 14.0, 720.0, 790.0))
	# New letters introduce themselves one after the other.
	if is_new:
		var delay := 4.8 if not AgePreset.short_intro() else 2.0
		for i in tiles.size():
			get_tree().create_timer(delay + 3.2 * float(i)).timeout.connect(_auto_present.bind(shown[i], weakref(tiles[i])))


## World 2: each new shape grows out of its plain letter (the plain letter
## slides over and turns into its start, middle or end shape), with a
## little bar that shows where in a word it sits. Tap to see it again.
func _show_forms_intro(box: VBoxContainer, shown: Array[String], is_new: bool) -> void:
	_doel.call("say", "intro_forms" if is_new else "intro_review", "", 4.0)
	box.add_child(KidUI.make_label("নতুন রূপ" if is_new else "আগের রূপগুলো", 38, KidUI.COL_DARK_GREEN))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14 if is_new else 8)
	box.add_child(row)
	var count := mini(shown.size(), 8 if is_new else 9)
	var tile_w := clampf(860.0 / float(maxi(1, count)) - 14.0, 92.0, 210.0)
	var tiles: Array[Control] = []
	for i in count:
		var item_id := shown[i]
		var morph := MorphTile.new()
		morph.item_id = item_id
		morph.custom_minimum_size = Vector2(tile_w, tile_w * 1.25)
		morph.name = "Letter_%s" % item_id.replace("@", "_")
		morph.delay = 0.6 + 0.5 * float(i)
		morph.gui_input.connect(func(event: InputEvent) -> void:
			if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
				morph.call("replay")
				_present_letter(item_id, morph))
		row.add_child(morph)
		tiles.append(morph)
	box.add_child(KidUI.make_label("রূপটা ছুঁয়ে দাও, আবার দেখবে আর শুনবে", 24, KidUI.COL_SOFT))
	if not bool(mission.get("revision", false)) and not Journey.is_passed(str(mission.get("id", ""))):
		var step := VillageStory.step_for(int(Journey.done_count(Curriculum.WORLD_JOINED)) + 1, Curriculum.WORLD_JOINED)
		if not step.is_empty():
			var story := KidUI.make_label("গ্রামের গল্প: এবার তৈরি হবে %s" % str(step[2]), 28, KidUI.COL_FUN)
			story.name = "StoryGoal"
			box.add_child(story)
	var go := KidUI.make_glossy_button("▶ চলো খেলি", 40, Vector2(340, 100), KidUI.COL_BUTTON)
	go.name = "Go"
	go.position = Vector2(630, 720)
	go.pressed.connect(_next_step)
	_content.add_child(go)
	KidUI.breathe(go, 0.04, 1.8)
	if is_new:
		var delay := 4.8 if not AgePreset.short_intro() else 2.0
		for i in tiles.size():
			get_tree().create_timer(delay + 3.2 * float(i)).timeout.connect(_auto_present.bind(shown[i], weakref(tiles[i])))


## A plain letter turning into one of its shapes, and where it sits.
class MorphTile extends Control:
	const KidUIRef = preload("res://scripts/ui/kid_ui.gd")
	var item_id: String = ""
	var delay: float = 0.6
	var t: float = 0.0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
	func replay() -> void:
		t = 0.0
		delay = 0.2
	func _process(d: float) -> void:
		t += d
		queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var box := StyleBoxFlat.new()
		box.bg_color = Color("FFFDF4")
		box.border_color = KidUIRef.COL_PANEL_LINE
		box.set_border_width_all(4)
		box.border_width_bottom = 8
		box.set_corner_radius_all(int(size.x * 0.18))
		draw_style_box(box, r)
		var entry: Dictionary = ListenManager.get_letter(item_id)
		var plain := str(ListenManager.get_letter(ListenManager.base_id(item_id)).get("letter", ""))
		var shaped := str(entry.get("letter", plain))
		var f := clampf((t - delay) / 0.9, 0.0, 1.0)
		f = f * f * (3.0 - 2.0 * f)
		var font: Font = UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font
		var c := Vector2(size.x * 0.5, size.y * 0.42)
		var big := size.x * 0.52
		# The plain letter fades and shrinks away while the shape grows in.
		if f < 1.0:
			_glyph(font, plain, c, big, Color(0.12, 0.32, 0.16, 1.0 - f))
		if f > 0.0:
			_glyph(font, shaped, c, big, Color(0.12, 0.32, 0.16, f))
		# Where it sits: a word bar read right to left, its place lit.
		var form := ListenManager.form_of(item_id)
		var slot := {"initial": 0, "medial": 1, "final": 2}.get(form, -1) as int
		var bar_y := size.y * 0.80
		for k in 3:
			var x := size.x * (0.78 - 0.28 * float(k))
			var lit := k == slot and f > 0.5
			draw_rect(Rect2(x - size.x * 0.11, bar_y, size.x * 0.22, 10), Color("E3A41E") if lit else Color(0.6, 0.55, 0.45, 0.45))
		var label := "%s · %s" % [str(entry.get("bangla", "")), str(entry.get("form_bn", ""))]
		var bn: Font = UITheme.font_bangla if UITheme.font_bangla else ThemeDB.fallback_font
		var fs := int(clampf(size.x * 0.13, 16.0, 26.0))
		var w := bn.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(bn, Vector2((size.x - w) * 0.5, size.y - 12.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, KidUIRef.COL_INK)
	func _glyph(font: Font, text: String, c: Vector2, s: float, color: Color) -> void:
		var fs := int(s)
		var ts := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		if ts.x > size.x * 0.84:
			fs = int(float(fs) * size.x * 0.84 / ts.x)
			ts = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(font, c + Vector2(-ts.x * 0.5, font.get_ascent(fs) - ts.y * 0.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, color)


func _auto_present(letter_id: String, tile_ref: WeakRef) -> void:
	var tile := tile_ref.get_ref() as Control
	if tile and tile.is_inside_tree() and MissionSession.step == "intro" and _activity == null:
		_present_letter(letter_id, tile)


func _present_letter(letter_id: String, tile: Control) -> void:
	var form := ListenManager.form_of(letter_id)
	match ListenManager.item_kind(letter_id):
		"harakat":
			_doel.call("say", "mark_%s" % ListenManager.mark_of(letter_id), "", 2.4)
		"muqattaat":
			_doel.call("say", "intro_mq_tap", "", 2.4)
		"word":
			_doel.call("say", "intro_word_tap", "", 2.4)
		_:
			_doel.call("say", "letter_%s" % ListenManager.base_id(letter_id) if form == "isolated" else "form_%s" % form, "", 2.4)
	var pulse := create_tween()
	pulse.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.18)
	pulse.tween_property(tile, "scale", Vector2.ONE, 0.25)
	# The Arabic sound comes after Doel's Bangla line (or at once, when the
	# line has no recording yet and only shows as text).
	var wait := 1.2 if VoiceLines.has_audio("letter_%s" % ListenManager.base_id(letter_id)) else 0.25
	get_tree().create_timer(wait).timeout.connect(_play_letter_later.bind(letter_id))


func _play_letter_later(letter_id: String) -> void:
	if is_inside_tree():
		ListenManager.play_letter_sound(letter_id)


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
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.95), KidUI.COL_PANEL_LINE, 5, 40, 24))
	panel.position = Vector2(460, 175)
	panel.custom_minimum_size = Vector2(680, 530)
	_content.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var icon := Control.new()
	icon.set_script(MapIconScript)
	icon.set("kind", icon_kind)
	icon.custom_minimum_size = Vector2(200, 200)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	box.add_child(KidUI.make_label(title, 48, KidUI.COL_DARK_GREEN))
	var line_label := KidUI.make_label(line, 28, KidUI.COL_INK)
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.custom_minimum_size = Vector2(600, 0)
	box.add_child(line_label)
	var go := KidUI.make_glossy_button("▶", 64, Vector2(220, 130), KidUI.COL_BUTTON, 60)
	go.name = "Go"
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(go)
	KidUI.breathe(go, 0.05, 1.6)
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
	_activity = game
	add_child(game)


# =============================================================================
# 3 The run
# =============================================================================

func _show_run_card() -> void:
	var kind := str(mission.get("kind", "bridge"))
	_doel.call("say", "run_%s" % kind, "", 4.0)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.95), KidUI.COL_PANEL_LINE, 5, 40, 22))
	panel.position = Vector2(250, 170)
	panel.custom_minimum_size = Vector2(1100, 540)
	_content.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	box.add_child(KidUI.make_label("অভিযান: %s" % str(Curriculum.KIND_NAMES.get(kind, "")), 46, KidUI.COL_DARK_GREEN))
	box.add_child(KidUI.make_label("কীসে চড়ে যাবে?", 30, KidUI.COL_SOFT))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 18)
	box.add_child(row)
	if MissionSession.ride.is_empty():
		var suggested := str(mission.get("ride", ""))
		MissionSession.ride = suggested if AdventureMode.MODES.has(suggested) else AdventureMode.get_mode()
	for ride in AdventureMode.MODES:
		var color: Color = AdventureMode.MODE_COLORS.get(ride, KidUI.COL_BUTTON)
		var chip := KidUI.make_button("", 24, Vector2(160, 170), color)
		chip.name = "Ride_%s" % ride
		KidUI.add_shine(chip, 22)
		var icon := Control.new()
		icon.set_script(ModeIconScript)
		icon.set("kind", ride)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.position = Vector2(30, 10)
		icon.size = Vector2(100, 96)
		chip.add_child(icon)
		var label := KidUI.make_label(AdventureMode.get_mode_name(ride), 28, Color.WHITE)
		label.add_theme_color_override("font_outline_color", color.darkened(0.45))
		label.add_theme_constant_override("outline_size", 6)
		label.position = Vector2(0, 112)
		label.size = Vector2(160, 44)
		chip.add_child(label)
		if ride == str(mission.get("ride", "")):
			KidUI.add_new_tag(chip, Vector2(70, -18), "দোয়েল বলে")
		if ride == MissionSession.ride:
			var ring := Panel.new()
			ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ring.position = Vector2(-8, -8)
			ring.size = Vector2(176, 186)
			var style := KidUI.make_style(Color(0, 0, 0, 0), Color("FFD54A"), 8, 28, 0)
			style.draw_center = false
			ring.add_theme_stylebox_override("panel", style)
			chip.add_child(ring)
		chip.pressed.connect(func() -> void:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			MissionSession.ride = ride
			_show_step("run"))
		row.add_child(chip)
	var go := KidUI.make_glossy_button("▶ চলো যাই", 44, Vector2(340, 110), KidUI.COL_BUTTON)
	go.name = "Go"
	go.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	go.pressed.connect(_launch_run)
	box.add_child(go)
	KidUI.breathe(go, 0.04, 1.8)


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
		MissionSession.results["check"] = result
		_activity = null
		_next_step())
	check.connect("closed", func() -> void:
		_activity = null
		_show_step("check"))
	_activity = check
	add_child(check)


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


func _show_celebrate() -> void:
	_stars = stars_for(MissionSession.results)
	_new_rewards = Journey.complete(mission, _stars, MissionSession.weak_before)
	var id := str(mission.get("id", ""))
	var revision := bool(mission.get("revision", false))
	# Doel moves to the right corner, out of the way of the buttons.
	_doel.set("home", Vector2(1490, 815))
	_doel.set("bubble_offset", Vector2(-470, -64))
	_doel.call("go_home")
	var passed := revision or Journey.is_passed(id)
	_doel.call("say", ("revision_done" if revision else "%s_done" % id) if passed else "practice_again", "", 5.0)
	KidUI.add_confetti(_content, 120)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", KidUI.make_style(Color(1, 0.98, 0.91, 0.96), KidUI.COL_GOLD, 7, 44, 22))
	panel.position = Vector2(300, 160)
	panel.custom_minimum_size = Vector2(1000, 560)
	_content.add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	box.add_child(KidUI.make_label(VoiceLines.text("celebrate"), 46, KidUI.COL_DARK_GREEN))
	var stars_row := HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 20)
	box.add_child(stars_row)
	for i in 3:
		stars_row.add_child(KidUI.make_star(84, i < _stars))
	if not _new_rewards.is_empty():
		box.add_child(KidUI.make_label("নতুন পুরস্কার!", 32, KidUI.COL_FUN))
		var rewards_row := HBoxContainer.new()
		rewards_row.alignment = BoxContainer.ALIGNMENT_CENTER
		rewards_row.add_theme_constant_override("separation", 18)
		box.add_child(rewards_row)
		for reward in _new_rewards:
			var tile := VBoxContainer.new()
			tile.alignment = BoxContainer.ALIGNMENT_CENTER
			var art := PieceArt.new()
			art.reward = reward
			art.custom_minimum_size = Vector2(130, 130)
			tile.add_child(art)
			tile.add_child(KidUI.make_label(Rewards.name_of(reward), 22, KidUI.COL_INK))
			rewards_row.add_child(tile)
		for reward in _new_rewards:
			var step := VillageStory.entry(reward)
			if not step.is_empty():
				var line := KidUI.make_label("গ্রামে: %s" % str(step[3]), 26, KidUI.COL_DARK_GREEN)
				line.name = "StoryLine"
				line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				line.custom_minimum_size = Vector2(900, 0)
				box.add_child(line)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	box.add_child(buttons)
	var has_village := false
	for reward in _new_rewards:
		if Rewards.kind_of(reward) in ["village", "milestone"]:
			has_village = true
	if has_village:
		var village := KidUI.make_glossy_button("আমার গ্রামে দেখি", 30, Vector2(300, 90), KidUI.COL_FUN)
		village.name = "Village"
		village.pressed.connect(func() -> void:
			_finish_session()
			village_requested.emit())
		buttons.add_child(village)
	# Not passed yet: the same letters again (Journey recommends this
	# mission again), never a step back.
	var next := KidUI.make_glossy_button("▶ পরের অভিযান" if passed else "↻ আবার খেলি", 34, Vector2(330, 96), KidUI.COL_BUTTON)
	next.name = "Next"
	next.pressed.connect(func() -> void:
		_finish_session()
		next_requested.emit())
	buttons.add_child(next)
	KidUI.breathe(next, 0.04, 1.8)
	var map := KidUI.make_glossy_button("মানচিত্র", 30, Vector2(220, 90), KidUI.COL_WOOD)
	map.name = "Map"
	map.pressed.connect(_close)
	buttons.add_child(map)
	if not _new_rewards.is_empty():
		get_tree().create_timer(5.4).timeout.connect(_say_reward_line.bind("reward_village" if has_village else "reward_collection"))
	AudioManager.play_coin_sound()


func _say_reward_line(line: String) -> void:
	if is_inside_tree() and MissionSession.step == "celebrate":
		_doel.call("say", line, "", 3.0)


func get_new_rewards() -> Array[String]:
	return _new_rewards


func get_stars() -> int:
	return _stars


func _finish_session() -> void:
	MissionSession.clear()


func _close() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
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

