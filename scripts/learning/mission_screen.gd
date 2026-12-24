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
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const CoachOverlayScript = preload("res://scripts/ui/coach_overlay.gd")
const STEP_LINES := {"intro": "tut_step_intro", "practice": "tut_step_practice", "run": "tut_step_run",
	"special": "tut_step_special", "check": "tut_step_check", "celebrate": "tut_step_celebrate"}
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const ActivityArt = preload("res://scripts/learning/activities/activity_art.gd")
const LearningCheckScript = preload("res://scripts/learning/activities/learning_check.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const Stage3DScript = preload("res://scripts/learning/stage/stage3d.gd")
const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const SoftUI = preload("res://scripts/ui/premium/soft_ui.gd")
const LetterCardScript = preload("res://scripts/learning/premium/letter_card.gd")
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
const SCENES := {"field": "paddy", "bridge": "village_calm", "market": "fair", "river": "ghat",
	"tea": "tea", "hills": "tea", "forest": "forest", "fair": "fair"}
const STEP_ICONS := {"intro": "story", "practice": "playhouse", "run": "map", "special": "flame", "check": "certificate", "celebrate": "treasure"}
## Where Doel's words come from: her perch in the maktab, else her corner.
const DOEL_SEAT := Vector2(115, 795)
const DOEL_CORNER := Vector2(110, 800)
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
var _classroom: Control
var _way_in: Control        # takes the tap that skips the way into the maktab
var _scene_back: Control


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
	_scene_back = back
	_root = KidUI.make_screen(self, Color(0.04, 0.1, 0.05, 0.12))
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	_build_frame()
	_show_step(MissionSession.step if not MissionSession.step.is_empty() else "intro")
	KidUI.open_screen(self, _root)


## A game covers the lesson's own cards: they are not drawn meanwhile (the
## mission's place stays, still, at the edges of a wide phone).
func _process(_delta: float) -> void:
	var covered := _activity != null and is_instance_valid(_activity) and _activity.is_inside_tree()
	_root.visible = not covered
	_scene_back.set_process(not covered)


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
	_dots.position = Vector2(470, 118)
	_dots.add_theme_constant_override("separation", 14)
	_root.add_child(_dots)
	_content = Control.new()
	_content.size = KidUI.BASE_SIZE
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_content)
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("home", Vector2(110, 810))
	_root.add_child(_doel)


## The mission's steps as a small trail of round pictures (no words):
## done steps are gold, the step now is big and green, later ones pale.
func _update_dots(current: String) -> void:
	for child in _dots.get_children():
		child.queue_free()
	var reached := true
	for i in _steps.size():
		var step := _steps[i]
		var here := step == current
		var dot := StepDot.new()
		dot.kind = str(STEP_ICONS.get(step, "story"))
		dot.state = "here" if here else ("done" if reached else "later")
		dot.custom_minimum_size = Vector2(64, 64) if here else Vector2(46, 46)
		dot.tooltip_text = str(STEP_NAMES.get(step, step))
		_dots.add_child(dot)
		if here:
			reached = false
	_dots.position.x = 800.0 - _dots.get_combined_minimum_size().x * 0.5


class StepDot extends Control:
	const MapIconRef = preload("res://scripts/ui/map_icon.gd")
	const D = preload("res://scripts/ui/premium/soft_draw.gd")
	var kind: String = "story"
	var state: String = "later"
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var icon := Control.new()
		icon.set_script(MapIconRef)
		icon.set("kind", kind)
		icon.set("draw_badge", false)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var s := custom_minimum_size.x
		icon.position = Vector2(s * 0.2, s * 0.18)
		icon.size = Vector2(s * 0.6, s * 0.6)
		icon.modulate = Color(1, 1, 1, 0.55) if state == "later" else Color.WHITE
		add_child(icon)
	func _draw() -> void:
		var c := custom_minimum_size * 0.5
		var r := c.x
		draw_circle(c + Vector2(0, 3), r, Color(0, 0, 0, 0.14), true, -1.0, true)
		draw_circle(c, r, Color.WHITE, true, -1.0, true)
		var color := Color("2FA35A") if state == "here" else (Color("F2B84B") if state == "done" else Color("D9D3C2"))
		D.glossy_disc(self, c, r * 0.86, color)


func _clear() -> void:
	_close_classroom()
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
	var shown := _letters_new()
	var is_new := not shown.is_empty()
	if not is_new:
		var review := Curriculum.mission_letters(mission)
		for letter_id in review:
			if shown.size() >= 7:
				break
			shown.append(letter_id)
	var joined := Curriculum.world_of(mission) == Curriculum.WORLD_JOINED
	if joined:
		_open_classroom()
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
		_walk_in(func() -> void:
			_doel.call("say", story_line, "", 4.5)
			_show_forms_intro(box, shown, is_new))
		return
	# Premium intro: the maktab in 3D behind, the new letters as thick
	# paper cards in front of its board. Few words: Doel speaks, the cards
	# show and sound the letters, and the round ▶ goes on.
	_open_classroom()
	var count := shown.size()
	var gap := 40.0 if is_new else 18.0
	var card_w := minf(300.0 if is_new else 150.0, (1240.0 - gap * float(maxi(0, count - 1))) / float(maxi(1, count)))
	var card_h := card_w * 1.18
	var total := card_w * float(count) + gap * float(count - 1)
	# Right to left, as the Qaida reads: the first letter stands on the right.
	var x0 := 800.0 + total * 0.5 - card_w
	var top := 250.0 if is_new else 300.0
	var tiles: Array[Control] = []
	var arrive_all: Array[Callable] = []
	var rims: Array[Color] = [Color("2FA35A"), Color("3B8FD9"), Color("E8892B"), Color("B05FC8"), Color("E8506A"), Color("2EAFA0"), Color("D9A21E")]
	for i in count:
		var letter_id := shown[i]
		var glyphs := str(ListenManager.get_letter(letter_id).get("letter", ""))
		var button := Button.new()
		button.flat = true
		button.focus_mode = Control.FOCUS_NONE
		button.name = "Letter_%s" % letter_id
		for style_name in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		button.position = Vector2(x0 - (card_w + gap) * float(i), top)
		button.size = Vector2(card_w, card_h)
		button.pivot_offset = button.size * 0.5
		var card := Control.new()
		card.set_script(LetterCardScript)
		card.name = "Card"
		card.set("glyph", glyphs)
		card.set("rim", rims[i % rims.size()])
		card.set("font_size", int(card_w * (0.6 if glyphs.length() <= 2 else 0.42)))
		card.size = button.size
		button.add_child(card)
		card.call("fit_font")
		button.pressed.connect(_present_letter.bind(letter_id, button))
		_content.add_child(button)
		# The name, small, on a soft pill under the card (for the grown-up
		# reading along; the child hears it from Doel).
		var name_pill := PanelContainer.new()
		name_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pill_style := KidUI.make_style(Color(1, 1, 1, 0.88), Color(0, 0, 0, 0), 0, 22, 6)
		pill_style.content_margin_left = 18
		pill_style.content_margin_right = 18
		name_pill.add_theme_stylebox_override("panel", pill_style)
		name_pill.add_child(KidUI.make_label(str(ListenManager.get_letter(letter_id).get("bangla", "")), 28 if is_new else 20, Color("1E3A2A")))
		_content.add_child(name_pill)
		var under := button.position + Vector2(card_w * 0.5, card_h + 14)
		name_pill.position = under - Vector2(60, 0)
		name_pill.resized.connect(func() -> void: name_pill.position.x = under.x - name_pill.size.x * 0.5)
		# Cards arrive one by one, like they are put on the table.
		button.modulate.a = 0.0
		button.scale = Vector2(0.8, 0.8)
		arrive_all.append(func() -> void:
			var arrive := button.create_tween().set_parallel(true)
			arrive.tween_property(button, "modulate:a", 1.0, 0.3).set_delay(0.25 + 0.18 * float(i))
			arrive.tween_property(button, "scale", Vector2.ONE, 0.45).set_delay(0.25 + 0.18 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
		tiles.append(button)
	# The village story: what this mission will build at home (a picture
	# and a few words, small, at the bottom left).
	if not bool(mission.get("revision", false)) and not Journey.is_passed(id):
		var world := Curriculum.world_of(mission)
		var step := VillageStory.step_for(int(Journey.done_count(world)) + 1, world)
		if not step.is_empty():
			var story := KidUI.make_label("এবার গ্রামে আসবে: %s" % str(step[2]), 24, Color("1E3A2A"))
			story.name = "StoryGoal"
			var story_pill := PanelContainer.new()
			story_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var story_style := KidUI.make_style(Color(1, 0.97, 0.86, 0.92), Color("F2B84B"), 3, 24, 8)
			story_style.content_margin_left = 20
			story_style.content_margin_right = 20
			story_pill.add_theme_stylebox_override("panel", story_style)
			story_pill.add_child(story)
			story_pill.position = Vector2(1080, 820)
			_content.add_child(story_pill)
			story_pill.resized.connect(func() -> void: story_pill.position.x = 1560.0 - story_pill.size.x)
	var go: Button = SoftUI.PlayOrb.new()
	go.name = "Go"
	go.size = Vector2(170, 170)
	go.position = Vector2(715, 712)
	go.pressed.connect(_next_step)
	_content.add_child(go)
	# New letters introduce themselves one after the other (after Doel's
	# tour of a mission's steps, the very first time).
	var begin := func() -> void:
		if not is_inside_tree() or MissionSession.step != "intro":
			return
		_doel.call("say", story_line, "", 4.5)
		if is_new:
			_start_auto_present(shown, tiles)
	_walk_in(func() -> void:
		for arrive: Callable in arrive_all:
			arrive.call()
		if Tutorial.due("mission"):
			_start_mission_tour.call_deferred(tiles, go, begin)
		else:
			begin.call())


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
	StagePresets.build(_classroom, "maktab")
	var room := MaktabStage.of(_classroom)
	room.call("settle")
	if _doel:
		# One Doel on the screen: she sits in the class, on her own perch.
		room.call("seat_doel", _doel)
		_doel.set("show_bird", false)
		_doel.call("set_home", DOEL_SEAT)
	if _scene_back:
		_scene_back.visible = false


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
	if _classroom and is_instance_valid(_classroom):
		_classroom.queue_free()
	_classroom = null
	if _scene_back:
		_scene_back.visible = true


## World 2: each new shape grows out of its plain letter (the plain letter
## slides over and turns into its start, middle or end shape), with a
## little bar that shows where in a word it sits. Tap to see it again.
func _show_forms_intro(box: VBoxContainer, shown: Array[String], is_new: bool) -> void:
	_doel.call("say_next", "intro_forms" if is_new else "intro_review", "", 4.0)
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
		_start_auto_present(shown, tiles)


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


## New letters introduce themselves one after the other, each after
## Doel's last line has ended (recorded lines never cut each other off).
func _start_auto_present(shown: Array[String], tiles: Array[Control]) -> void:
	var world := Curriculum.world_of(mission)
	var first_time := not Journey.is_done(str(mission.get("id", "")))
	if first_time and world == Curriculum.WORLD_MUQ:
		_doel.call("say_next", "intro_mq", "", 4.0)
	elif first_time and world == Curriculum.WORLD_LETTERS:
		_doel.call("say_next", "intro_new_letters", "", 4.0)
	var refs: Array = []
	for tile in tiles:
		refs.append(weakref(tile))
	var delay := 4.8 if not AgePreset.short_intro() else 2.0
	get_tree().create_timer(delay).timeout.connect(_auto_present.bind(shown, refs, 0))


func _auto_present(shown: Array[String], refs: Array, index: int) -> void:
	if index >= refs.size() or index >= shown.size() or not is_inside_tree():
		return
	if MissionSession.step != "intro" or _activity != null:
		return
	# Doel is still speaking (the story line, or the line before): wait.
	if bool(_doel.call("is_busy")):
		get_tree().create_timer(0.3).timeout.connect(_auto_present.bind(shown, refs, index))
		return
	var tile := (refs[index] as WeakRef).get_ref() as Control
	if tile and tile.is_inside_tree():
		_present_letter(shown[index], tile)
	get_tree().create_timer(3.4).timeout.connect(_auto_present.bind(shown, refs, index + 1))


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
	var card := tile.get_node_or_null("Card")
	if card:
		card.call("present")
	else:
		var pulse := create_tween()
		pulse.tween_property(tile, "scale", Vector2(1.12, 1.12), 0.18)
		pulse.tween_property(tile, "scale", Vector2.ONE, 0.25)
	# The Arabic sound comes after Doel's Bangla line (or at once, when the
	# line has no recording yet and only shows as text).
	var wait := 1.2 if VoiceLines.has_audio("letter_%s" % ListenManager.base_id(letter_id)) else 0.25
	if wait > 1.0 and ListenManager.item_kind(letter_id) == "letter":
		wait = 0.7   # "এটা হলো" ... and the letter ends the sentence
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
	var touring := Tutorial.due("run")
	if not touring:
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
	_doel.set("bubble_offset", Vector2(-430, -190))
	_doel.call("go_home")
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
	for reward in _new_rewards:
		if Rewards.kind_of(reward) == "village":
			pieces.append(reward)
		elif Rewards.kind_of(reward) == "milestone":
			pieces.append(Rewards.look_of(reward))
	_open_party(pieces)
	KidUI.add_confetti(_content, 90)
	# Three stars fly in one after the other.
	var stars := StarRow.new()
	stars.name = "Stars"
	stars.earned = _stars
	stars.position = Vector2(500, 176)
	stars.size = Vector2(600, 180)
	_content.add_child(stars)
	# Collectibles: round cards that flip in on the right.
	var shown := 0
	for reward in _new_rewards:
		if Rewards.kind_of(reward) in ["village", "milestone"] or shown >= 3:
			continue
		var card := RewardCard.new()
		card.reward = reward
		card.title = Rewards.name_of(reward)
		card.position = Vector2(1300, 250 + 175.0 * float(shown))
		card.size = Vector2(200, 160)
		card.delay = 1.6 + 0.35 * float(shown)
		_content.add_child(card)
		shown += 1
	# What it did for the village, in a few words, over the new piece.
	for reward in _new_rewards:
		var step := VillageStory.entry(reward)
		if not step.is_empty():
			var line := KidUI.make_label("গ্রামে: %s" % str(step[3]), 26, Color("1E3A2A"))
			line.name = "StoryLine"
			line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			line.custom_minimum_size = Vector2(420, 0)
			var pill := PanelContainer.new()
			pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var pill_style := KidUI.make_style(Color(1, 1, 1, 0.92), Color("F2B84B"), 3, 26, 12)
			pill_style.shadow_color = Color(0, 0, 0, 0.15)
			pill_style.shadow_size = 8
			pill.add_theme_stylebox_override("panel", pill_style)
			pill.add_child(line)
			pill.position = Vector2(590, 372)
			_content.add_child(pill)
			pill.resized.connect(func() -> void: pill.position.x = 800.0 - pill.size.x * 0.5)
			pill.modulate.a = 0.0
			pill.create_tween().tween_property(pill, "modulate:a", 1.0, 0.4).set_delay(2.4)
			break
	var has_village := not pieces.is_empty()
	for reward in _new_rewards:
		if Rewards.kind_of(reward) in ["village", "milestone"]:
			has_village = true
	# The next thing to do: one big round button in the middle; the village
	# and the map as smaller round pictures beside it.
	var next: Button
	if passed:
		next = SoftUI.PlayOrb.new()
		next.size = Vector2(190, 190)
		next.position = Vector2(705, 690)
	else:
		# Not passed yet: the same letters again, never a step back.
		next = SoftUI.OrbButton.new().setup("replay", Color("E8892B"), 170.0)
		next.position = Vector2(715, 705)
	next.name = "Next"
	next.pressed.connect(func() -> void:
		_finish_session()
		next_requested.emit())
	_content.add_child(next)
	if has_village:
		var village: Button = SoftUI.OrbButton.new().setup("my_village", Color("4C9A3F"), 116.0)
		village.name = "Village"
		village.position = Vector2(540, 760)
		village.pressed.connect(func() -> void:
			_finish_session()
			village_requested.emit())
		_content.add_child(village)
	var map: Button = SoftUI.OrbButton.new().setup("map", Color("B9783A"), 116.0)
	map.name = "Map"
	map.position = Vector2(944, 760)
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
	if _scene_back:
		_scene_back.visible = false
	var st := _classroom
	st.call("look", Vector3(0.0, 3.8, 11.0), Vector3(0.8, 2.4, -0.5), 44.0)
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


## Three big stars that fly in one by one (the earned ones gold).
class StarRow extends Control:
	var earned: int = 0
	var t: float = 0.0
	var _rang: int = 0
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _process(delta: float) -> void:
		t += delta
		var arrived := int(clampf((t - 0.3) / 0.45, 0.0, 3.0))
		if arrived > _rang and _rang < earned:
			AudioManager.play_coin_sound()
		_rang = maxi(_rang, arrived)
		queue_redraw()
	func _draw() -> void:
		for i in 3:
			var f := clampf((t - 0.3 - 0.45 * float(i)) / 0.5, 0.0, 1.0)
			if f <= 0.0:
				continue
			var e := 1.0 + 2.70158 * pow(f - 1.0, 3) + 1.70158 * pow(f - 1.0, 2)
			var lift := 26.0 if i == 1 else 0.0
			var c := Vector2(size.x * (0.2 + 0.3 * float(i)), size.y * 0.55 - lift)
			var r := (78.0 if i == 1 else 64.0) * e
			var gold := i < earned
			if gold:
				for k in 3:
					draw_circle(c, r * (1.35 - 0.12 * float(k)), Color(1, 0.9, 0.4, 0.12 * (0.6 + 0.4 * sin(t * 3.0 + float(i)))), true, -1.0, true)
				# A little burst of rays when it lands.
				var burst := clampf((t - 0.3 - 0.45 * float(i) - 0.4) / 0.6, 0.0, 1.0)
				if burst > 0.0 and burst < 1.0:
					for k in 10:
						var a := TAU * float(k) / 10.0
						draw_line(c + Vector2(cos(a), sin(a)) * r * (1.1 + burst * 0.6), c + Vector2(cos(a), sin(a)) * r * (1.3 + burst * 0.9), Color(1, 0.85, 0.3, 1.0 - burst), 5.0, true)
			_star(c + Vector2(0, 6), r, Color(0, 0, 0, 0.18))
			_star(c, r, Color("FFC531") if gold else Color(1, 1, 1, 0.7))
			_star(c + Vector2(-r * 0.06, -r * 0.08), r * 0.62, Color("FFE07A") if gold else Color(1, 1, 1, 0.5))
			if gold:
				draw_circle(c + Vector2(-r * 0.25, -r * 0.3), r * 0.09, Color(1, 1, 1, 0.85), true, -1.0, true)
	func _star(c: Vector2, r: float, color: Color) -> void:
		var pts := PackedVector2Array()
		for k in 10:
			var a := -PI * 0.5 + TAU * float(k) / 10.0
			pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.48))
		draw_colored_polygon(pts, color)


## A reward (a collectible) as a round card that flips in.
class RewardCard extends Control:
	const D = preload("res://scripts/ui/premium/soft_draw.gd")
	var reward: String = ""
	var title: String = ""
	var delay: float = 1.5
	var t: float = 0.0
	var _art: Control
	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_art = PieceArt.new()
		_art.set("reward", reward)
		_art.position = Vector2(size.x * 0.5 - 55, 6)
		_art.size = Vector2(110, 110)
		_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_art)
		var label := KidUI.make_label(title, 20, Color("1E3A2A"))
		label.position = Vector2(0, 118)
		label.size = Vector2(size.x, 36)
		add_child(label)
		pivot_offset = Vector2(size.x * 0.5, 60)
		scale = Vector2(0.0, 1.0)
	func _process(delta: float) -> void:
		t += delta
		var f := clampf((t - delay) / 0.45, 0.0, 1.0)
		scale = Vector2(sin(f * PI * 0.5), 1.0) if f < 1.0 else Vector2.ONE
		queue_redraw()
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, 61)
		D.soft_shadow(self, c + Vector2(0, 58), 50.0, 0.3)
		draw_circle(c, 64.0, Color.WHITE, true, -1.0, true)
		draw_circle(c, 58.0, Color("FFF4D6"), true, -1.0, true)
		draw_arc(c, 61.0, 0.0, TAU, 40, Color("F2B84B"), 4.0, true)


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

