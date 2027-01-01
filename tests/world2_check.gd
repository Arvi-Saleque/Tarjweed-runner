extends Node
## World 2 (হরফের বন্ধুত্ব) checks.
##   godot --headless --rendering-method gl_compatibility --path . res://tests/world2_check.tscn
## With a window (xvfb-run on Linux) and W2_SHOTS=<folder> it also saves a
## picture of every World 2 game, the forms intro and the village.
##
##   rendering   the Arabic font really shapes every letter: start, middle
##               and end glyphs differ from the plain one for joining
##               letters; ا د ذ ر ز و have no start/middle shape and the
##               letter after them starts again; ZWNJ keeps letters apart;
##               no missing glyph anywhere.
##   curriculum  17 missions, every item a real shape, all 28 letters, only
##               end shapes for the six non-joining letters, every activity
##               known, the final check is the World's last mission.
##   journey     World 2 opens after World 1; its missions, revision, village
##               story and mastery are kept apart from World 1.
##   activities  the eight World 2 games and three World 1 games with shapes,
##               played by a bot (wrong answers, hints, the tap alternative).

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const VillageStory = preload("res://scripts/learning/village/village_story.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")

var _passed := 0
var _failed := 0
var _shots := ""
var _shot_n := 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	_shots = OS.get_environment("W2_SHOTS")
	if not _shots.is_empty():
		DirAccess.make_dir_recursive_absolute(_shots)
	await get_tree().process_frame
	var saved_journey: Variant = SaveManager.get_setting(Journey.KEY, {})
	var saved_rewards: Variant = SaveManager.get_setting(Rewards.KEY, {})
	var saved_mastery: Variant = SaveManager.get_setting(Mastery.KEY, {})
	var parts := OS.get_environment("W2_PARTS")
	if parts.is_empty():
		parts = "rendering,curriculum,journey,activities"
	if "rendering" in parts:
		_check_rendering()
	if "curriculum" in parts:
		_check_curriculum()
	if "journey" in parts:
		_check_journey()
	if "activities" in parts:
		await _check_activities()
	if "screens" in parts:
		await _check_screens()
	SaveManager.set_setting(Journey.KEY, saved_journey)
	SaveManager.set_setting(Rewards.KEY, saved_rewards)
	SaveManager.set_setting(Mastery.KEY, saved_mastery)
	Mastery.forget()
	print("world2_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(1 if _failed > 0 else 0)


func _check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		_passed += 1
		print("CHECK PASS %s %s" % [name, detail])
	else:
		_failed += 1
		print("CHECK FAIL %s %s" % [name, detail])


func _seconds(t: float) -> void:
	# W2_DEMO=1: slower, for a gameplay video.
	await get_tree().create_timer(t * (2.0 if OS.get_environment("W2_DEMO") == "1" else 1.0)).timeout


func shot(name: String) -> void:
	if _shots.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	_shot_n += 1
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%02d_%s.png" % [_shots, _shot_n, name])


# =============================================================================
# Arabic shaping
# =============================================================================

## The glyphs the font shapes for `text`: [[glyph index, first char], ...].
func _glyphs(text: String) -> Array:
	var ts := TextServerManager.get_primary_interface()
	var font: Font = UITheme.font_arabic
	var rid := ts.create_shaped_text(TextServer.DIRECTION_RTL)
	ts.shaped_text_add_string(rid, text, font.get_rids(), 64)
	ts.shaped_text_shape(rid)
	var out: Array = []
	for g: Dictionary in ts.shaped_text_get_glyphs(rid):
		out.append([int(g.get("index", 0)), int(g.get("start", 0))])
	ts.free_rid(rid)
	return out


## The glyphs that show the character at `char_index` of `text` (a body
## and its dots can be separate glyphs), as one key.
func _glyph_of(text: String, char_index: int) -> String:
	var parts: PackedStringArray = []
	for g: Array in _glyphs(text):
		if int(g[1]) == char_index:
			if int(g[0]) <= 0:
				return ""
			parts.append(str(g[0]))
	return ",".join(parts)


func _check_rendering() -> void:
	_check("rendering: the Arabic font is loaded", UITheme.font_arabic != null)
	if UITheme.font_arabic == null:
		return
	var missing: Array[String] = []
	var same_shape: Array[String] = []
	var wrong_loner: Array[String] = []
	for letter: Dictionary in ListenManager.get_all_letters():
		var id := str(letter["id"])
		var plain := str(letter["letter"])
		var iso := _glyph_of(plain, 0)
		if iso.is_empty():
			missing.append(id)
		var forms := ListenManager.get_letter_forms(id)
		var shown := {
			"initial": _glyph_of(str(forms["initial"]), 0),
			"medial": _glyph_of(str(forms["medial"]), 1),
			"final": _glyph_of(str(forms["final"]), 1),
		}
		for f: String in shown.keys():
			if str(shown[f]).is_empty():
				missing.append("%s@%s" % [id, f])
		if ListenManager.is_connector(id):
			# A joining letter changes its shape at the start, middle and end.
			if str(shown["initial"]) == iso or str(shown["medial"]) == iso or str(shown["final"]) == iso:
				same_shape.append(id)
		else:
			# ا د ذ ر ز و: no start shape; the next letter starts again.
			var after := _glyph_of(plain + "\u0628", 1)
			var ba_alone := _glyph_of("\u0628", 0)
			if str(forms["initial"]) != plain or after != ba_alone:
				wrong_loner.append(id)
		if ListenManager.get_letter(id + "@initial").is_empty() == ListenManager.is_connector(id):
			wrong_loner.append(id + " item")
	_check("rendering: no missing glyph in any shape", missing.is_empty(), str(missing))
	_check("rendering: 22 joining letters change shape (start, middle, end)", same_shape.is_empty(), str(same_shape))
	_check("rendering: ا د ذ ر ز و never join the next letter", wrong_loner.is_empty(), str(wrong_loner))
	# Joined groups: ب then ت (start + end), and ZWNJ keeps them apart.
	var bt := ListenManager.joined_text(["02_ba", "03_ta"])
	var b_start := _glyph_of(str(ListenManager.get_letter("02_ba@initial")["letter"]), 0)
	var t_end := _glyph_of(str(ListenManager.get_letter("03_ta@final")["letter"]), 1)
	_check("rendering: ب+ت joins as start + end shapes", _glyph_of(bt, 0) == b_start and _glyph_of(bt, 1) == t_end)
	var apart := "\u0628" + ListenManager.ZWNJ + "\u062A"
	_check("rendering: ZWNJ keeps the letters apart (Doel's wrong joining)", _glyph_of(apart, 0) == _glyph_of("\u0628", 0) and _glyph_of(apart, 2) == _glyph_of("\u062A", 0))
	_check("rendering: forms in a group are worked out right to left", ListenManager.forms_in_word(["02_ba", "01_alif", "02_ba", "03_ta"]) == ["initial", "final", "initial", "final"],
		str(ListenManager.forms_in_word(["02_ba", "01_alif", "02_ba", "03_ta"])))
	_check("rendering: a three-letter group is start, middle, end", ListenManager.forms_in_word(["02_ba", "03_ta", "25_nun"]) == ["initial", "medial", "final"])
	_check("rendering: lam + alif shapes as the font's lam-alif", _glyphs("\u0644\u0627").size() >= 1 and _glyphs("\u0644\u0627").size() <= 2)
	_check("rendering: shape items keep the plain letter's sound", ListenManager.has_letter_audio("02_ba@final") == ListenManager.has_letter_audio("02_ba"))


# =============================================================================
# Curriculum and journey
# =============================================================================

func _check_curriculum() -> void:
	var missions := Curriculum.W2_MISSIONS
	_check("curriculum: World 2 has 17 missions (15 + lam-alif and the book's words)", missions.size() == 17)
	_check("curriculum: World 2 is open for children", Curriculum.is_world_open("joined"))
	var bad: Array[String] = []
	var letters := {}
	var activities_ok := true
	for m in missions:
		for id in m.get("new", []) + m.get("review", []):
			if str(id) == "*" or str(id) == "book":   # "book": the book's own joined words
				continue
			if ListenManager.get_letter(str(id)).is_empty() or not str(id).contains("@"):
				bad.append(str(id))
			letters[ListenManager.base_id(str(id))] = true
		for step in ["practice", "special"]:
			var act := str(m.get(step, ""))
			if not act.is_empty() and not MissionScreen.ACTIVITIES.has(act):
				activities_ok = false
	_check("curriculum: every World 2 item is a real shape", bad.is_empty(), str(bad))
	_check("curriculum: all 28 letters appear in World 2", letters.size() == 28, "letters=%d" % letters.size())
	_check("curriculum: every mission's games exist", activities_ok)
	_check("curriculum: the last mission is the World's final check", bool(missions[-1].get("world_end", false)) and int(missions[-1].get("check", 0)) >= 10)
	var taught := {}
	for m in missions:
		for id in m.get("new", []):
			taught[str(id)] = true
	_check("curriculum: the final check covers every taught shape", Curriculum.mission_letters(missions[-1]).size() == taught.size() and taught.size() >= 40, "items=%d taught=%d" % [Curriculum.mission_letters(missions[-1]).size(), taught.size()])
	_check("curriculum: World 2 items = every real shape (72)", Curriculum.joined_items().size() == 72, "n=%d" % Curriculum.joined_items().size())
	var w1: bool = Curriculum.MISSIONS.size() == 17 and Curriculum.mission("w1_m01").get("world", "letters") == "letters"
	_check("curriculum: World 1 untouched (17 missions)", w1)
	_check("curriculum: no harakat in World 2 text", not _has_harakat())


func _has_harakat() -> bool:
	for id in Curriculum.joined_items():
		var text := str(ListenManager.get_letter(id).get("letter", ""))
		for ch in text:
			if ch.unicode_at(0) >= 0x064B and ch.unicode_at(0) <= 0x0652:
				return true
	return false


func _check_journey() -> void:
	SaveManager.set_setting(Journey.KEY, {})
	SaveManager.set_setting(Rewards.KEY, {})
	SaveManager.set_setting(Mastery.KEY, {"letters": {}, "version": 1})
	Mastery.forget()
	var unlock_all := ListenManager.is_all_unlocked()
	_check("journey: World 2 waits until World 1 is done", unlock_all or not Journey.is_unlocked("w2_m01"))
	var data := {"missions": {}}
	for m in Curriculum.MISSIONS:
		data["missions"][str(m["id"])] = {"best": 3, "stars": 3, "plays": 1, "day": Mastery.today(), "v": 2}
	SaveManager.set_setting(Journey.KEY, data)
	_check("journey: World 2 opens after World 1", Journey.is_unlocked("w2_m01") and not Journey.is_unlocked("w2_m02"))
	_check("journey: the child is now in World 2", Journey.current_world() == "joined" and Journey.next_mission_id("joined") == "w2_m01")
	_check("journey: World 1 still counts 17", Journey.done_count("letters") == 17 and Journey.done_count("joined") == 0)
	# Passing World 2 missions opens World 2's village story, not World 1's.
	Rewards.grant_milestones()
	var before := Rewards.got().size()
	Journey.complete(Curriculum.mission("w2_m01"), 3)
	Journey.complete(Curriculum.mission("w2_m02"), 3)
	_check("journey: two World 2 missions -> the tied boats", Rewards.has("m2_boats") and Rewards.has("c_w2_m02"))
	_check("journey: World 2 adds no World 1 area", Rewards.got().size() == before + 3, "got=%d before=%d" % [Rewards.got().size(), before])
	_check("journey: next World 2 story step named", VillageStory.step_for(4, "joined").size() > 0 and str(VillageStory.step_for(4, "joined")[0]) == "m2_kites")
	# Mastery: shapes are tracked apart and revise in their own World.
	Mastery.record("02_ba@final", Mastery.SKILL_AUDIO, false, false, "03_ta@final", true, "join")
	Mastery.record("02_ba@final", Mastery.SKILL_AUDIO, false, false, "02_ba@initial", true, "join")
	Mastery.record("03_ta@initial", Mastery.SKILL_AUDIO, true, false, "", true, "join")
	Mastery.record("25_nun@final", Mastery.SKILL_AUDIO, false, false, "", true, "join")
	_check("mastery: a shape has its own record", not Mastery.get_record("02_ba@final").is_empty() and Mastery.get_record("02_ba").is_empty())
	_check("mastery: World 1 revision ignores shapes", not Mastery.due_letters().has("02_ba@final"))
	_check("mastery: World 2 revision finds the shapes", Mastery.due_letters(-999999, "joined").has("02_ba@final"))
	var conf := Mastery.confusable("02_ba@final")
	_check("mastery: a shape's partners are look-alike shapes and its own other shapes", conf.has("03_ta@final") and conf.has("02_ba@initial") and not conf.has("02_ba@final"), str(conf))
	var rev := Journey.build_revision("joined")
	_check("journey: World 2 revision uses World 2 games and shapes", Curriculum.W2_REVISION_ACTIVITIES.has(str(rev.get("practice", ""))) and str((rev.get("review", []) as Array)[0]).contains("@"), str(rev))


# =============================================================================
# Games
# =============================================================================

const GAMES := ["join", "morph", "jtrain", "missing", "separate", "bridge", "family", "wrongjoin", "fishing", "balloon", "treasure"]
const POOLS := {
	"default": ["02_ba@initial", "03_ta@initial", "25_nun@initial", "24_mim@final", "01_alif@final"],
	"jtrain": ["02_ba@medial", "25_nun@medial", "24_mim@final", "03_ta@initial"],
	"morph": ["02_ba@medial", "24_mim@final", "10_ra@final", "23_lam@initial"],
}


func _games() -> Array:
	return GAMES


func _pool_for(id: String) -> Array:
	return POOLS.get(id, POOLS["default"])


func _check_activities() -> void:
	var only := OS.get_environment("W2_ONLY")
	for id in _games():
		if not only.is_empty() and not (id in only.split(",")):
			continue
		await _play_game(id)


func _play_game(id: String) -> void:
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(holder)
	var game := Control.new()
	game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
	var pool: Array[String] = []
	pool.assign(_pool_for(id))
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("rounds_total", 3)
	game.set("intro_line", "act_%s" % id)
	game.set("activity_id", id)
	var result := {}
	game.connect("finished", func(r: Dictionary) -> void: result.merge(r))
	holder.add_child(game)
	await _seconds(1.2)
	var errors_before := _passed
	var guard := 0
	var shot_taken := false
	var bad_texts: Array[String] = []
	var tested_miss := false
	while is_instance_valid(game) and result.is_empty() and guard < 300:
		guard += 1
		await _seconds(0.3)
		if not is_instance_valid(game):
			break
		if id == "family":
			await _bot_family(game)
			continue
		if game.has_method("task_pending") and bool(game.call("task_pending")):
			if not shot_taken:
				shot_taken = true
				await shot("%s_task" % id)
			game.call("task_tap")
			continue
		var current: Dictionary = game.get("_current")
		if current.is_empty() or bool(game.get("_round_locked")):
			continue
		if bool(game.call("_waiting_for_sound")):
			continue  # Doel still talks: the letter has not sounded yet
		var correct := str(current.get("correct", ""))
		if id == "wrongjoin" or id == "wrongmark":
			if bool(game.get("_fixing")):
				var ids_t: Array = game.get("_card_ids")
				game.call("_place_card", ids_t.find(correct))
			else:
				await shot("%s_board" % id)
				game.call("_judge", str(game.get("_shown_id")) == correct)
			continue
		var ids: Array = game.get("_item_ids")
		var items: Array = game.get("_items")
		if ids.is_empty() or not (items[0] as Control).visible:
			continue
		# Every answer shows a real letter shape, and no two look alike.
		var seen := {}
		for k in ids.size():
			var text := str(game.call("letter_text", str(ids[k])))
			if text.is_empty() or seen.has(text):
				bad_texts.append("%s:%s" % [id, str(ids[k])])
			seen[text] = true
		var right := ids.find(correct)
		if right < 0:
			bad_texts.append("%s: no right answer" % id)
			break
		if not tested_miss and ids.size() >= 2:
			tested_miss = true
			await _seconds(0.5)
			await shot("%s_choose" % id)
			var wrong := (right + 1) % ids.size()
			game.call("_on_item_pressed", wrong)
			await _seconds(0.7)
			game.call("_on_item_pressed", wrong)
			await _seconds(0.8)
			var unasked: bool = bool(game.get("_round_hinted"))      # (help is shown only when it is asked for: docs/VOICE-AND-HELP.md)
			game.call("_on_help_pressed")
			await _seconds(0.3)
			_check("%s: two misses show nothing, the help button does" % id, not unasked and bool(game.get("_round_hinted")))
			var doel: Node = game.get("_doel")
			if doel != null and bool(doel.get("_pointing")):
				var body: Rect2 = game.call("bird_rect", doel.get("_target"))
				var under: Array[String] = []
				for r: Rect2 in game.call("_avoid_rects"):
					if body.intersects(r.grow(-6.0)):
						under.append(str(r))
				_check("%s: Doel perches off the board" % id, under.is_empty(), str(under))
			await shot("%s_hint" % id)
		await _seconds(0.45)
		if is_instance_valid(game) and not bool(game.get("_round_locked")):
			game.call("_on_item_pressed", right)
			await _seconds(0.2)
			if not shot_taken or guard % 7 == 0:
				await shot("%s_right" % id)
	_check("%s: plays to the end" % id, not result.is_empty() and int(result.get("rounds", 0)) >= (1 if id == "family" else 2), str(result))
	_check("%s: every answer is a distinct real shape" % id, bad_texts.is_empty(), str(bad_texts))
	var _unused := errors_before
	holder.queue_free()
	await _seconds(0.3)


func _bot_family(game: Node) -> void:
	await _seconds(0.5)
	await shot("family_cards")
	var guard := 0
	while is_instance_valid(game) and int(game.get("_pairs_left")) > 0 and guard < 20:
		guard += 1
		var ids: Array = game.get("_card_ids")
		var arts: Array = game.get("_arts")
		var a := -1
		var b := -1
		for i in ids.size():
			if bool(arts[i].get("matched")):
				continue
			for j in ids.size():
				if j != i and ids[j] == ids[i] and not bool(arts[j].get("matched")) and bool(arts[i].get("is_sound")) != bool(arts[j].get("is_sound")):
					a = i
					b = j
					break
			if a >= 0:
				break
		if a < 0:
			break
		_check("family: a plain card and a shape card", bool(arts[a].get("plain_card")) or bool(arts[b].get("plain_card")))
		game.call("_on_card", a)
		await _seconds(0.3)
		game.call("_on_card", b)
		await _seconds(0.6)
		if guard == 1:
			await shot("family_pair")


# =============================================================================
# Screens: the World 2 map, a mission intro, the village
# =============================================================================

func _check_screens() -> void:
	var data := {"missions": {}}
	for m in Curriculum.MISSIONS:
		data["missions"][str(m["id"])] = {"best": 3, "stars": 3, "plays": 1, "day": Mastery.today(), "v": 2}
	for k in 6:
		data["missions"]["w2_m%02d" % (k + 1)] = {"best": 3, "stars": 3, "plays": 1, "day": Mastery.today(), "v": 2}
	SaveManager.set_setting(Journey.KEY, data)
	Rewards.grant_milestones()
	var map := Control.new()
	map.set_script(load("res://scripts/learning/journey_map.gd"))
	add_child(map)
	await _seconds(1.4)
	_check("screens: the map opens on World 2", str(map.get("world_id")) == "joined" and map.find_child("Mission_w2_m07", true, false) != null)
	await shot("map_world2")
	map.queue_free()
	await _seconds(0.2)
	map = Control.new()
	map.set_script(load("res://scripts/learning/journey_map.gd"))
	map.set("world_id", "letters")
	add_child(map)
	await _seconds(0.6)
	_check("screens: World 1's map can be opened again", map.find_child("Mission_w1_m17", true, false) != null)
	map.queue_free()
	await _seconds(0.3)
	var screen := Control.new()
	screen.set_script(load("res://scripts/learning/mission_screen.gd"))
	screen.set("mission", Curriculum.mission("w2_m07"))
	add_child(screen)
	await _seconds(2.6)
	_check("screens: the intro shows each new shape", screen.find_child("Letter_02_ba_medial", true, false) != null)
	await shot("intro_forms")
	screen.queue_free()
	await _seconds(0.3)
	var village := Control.new()
	village.set_anchors_preset(Control.PRESET_FULL_RECT)
	village.set_script(load("res://scripts/ui/my_village.gd"))
	add_child(village)
	await _seconds(2.0)
	var view: Node = village.find_child("VillageView", true, false)
	var world: Node = view.get("world")
	var ids: Array[String] = []
	for id: String in world.get("spots"):
		ids.append(id)
	_check("screens: the village shows World 2's story", ids.has("m2_boats") and ids.has("m2_kites") and ids.has("m2_maktab"), str(ids))
	for id in ["m2_boats", "m2_kites", "m2_maktab"]:
		world.call("poke", id)
	await _seconds(0.6)
	await shot("village_world2")
	village.queue_free()
