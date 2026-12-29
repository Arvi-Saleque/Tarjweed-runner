extends Control
## Stage 2, the town of books, checked by itself (not part of the game):
##   book    the tables are those of the Qaida (every shape once on pages 9, 11, 13; 70 boxes on page 14), all 24 levels are there, every
##           shape of the book is taught, written and asked somewhere
##   words   every line that a level can say has words, and no two lines share a name
##   order   a new child goes from level to level: each one opens when the one before it is passed, and not sooner
##   play    every game of every level, played by a clumsy child: about every second touch is a wrong one, now and then two at once.
##           It must come to its end, count its mistakes, and never stand still
## S2_DAYS=3: no check, but a count: a child that plays three levels a day and is wrong now and then (S2_WRONG=0.12) goes through the whole
## stage once; how many of the shapes does it know well then?
## godot --headless --path . res://tests/stage2_check.tscn -- --stage2      S2_PART=0/4 plays a quarter of the games

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const Tables = preload("res://scripts/learning/town/qaida_tables.gd")
const ShapeTable = preload("res://scripts/learning/town/shape_table.gd")
const Ways = preload("res://scripts/learning/town/shape_ways.gd")
const Plan = preload("res://scripts/learning/town/town_plan.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const ShapeGame = preload("res://scripts/learning/town/shape_game.gd")
const PAGES := {"9": ["02_ba", "03_ta", "04_tha", "05_jim", "06_hha", "07_kha", "12_sin", "13_shin"], "11": ["14_sad", "15_dad", "16_taa", "17_zaa", "18_ain", "19_ghain", "20_fa", "21_qaf"],
	"13": ["22_kaf", "23_lam", "24_mim", "25_nun", "27_ha", "28_ya"]}

const Journey = preload("res://scripts/learning/journey.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
var _clumsiness := 0.45
var _passed := 0
var _failed := 0


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("low")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	_book()
	_words()
	_in_order()
	Engine.time_scale = 8.0
	if OS.has_environment("S2_DAYS"):
		await _count_known(int(OS.get_environment("S2_DAYS")))
		get_tree().quit()
		return
	await _play_all()
	print("the clumsy child made %d mistakes in %d games" % [_wrong, _games])
	check(_wrong > _games / 2 or OS.has_environment("S2_LEVEL"), "the clumsy child really makes mistakes")
	print("stage2_check: %d passed, %d failed" % [_passed, _failed])
	get_tree().quit(mini(_failed, 1))


func check(ok: bool, what: String) -> void:
	_passed += int(ok)
	_failed += int(not ok)
	if not ok:
		print("FAIL ", what)


func _book() -> void:
	for page: String in PAGES:
		var want: Array = []
		for letter: String in PAGES[page]:
			for form in ["initial", "medial", "final"]:
				want.append("%s@%s" % [letter, form])
		if page == "13":
			want.append_array(["29_hamza@initial", "29_hamza@medial", "29_hamza@final", "29_hamza@initial_alif", "29_hamza@final_alif", "29_hamza@final_waw"])
		for t in ["1", "2"]:
			var got: Array = []
			for row: Array in Tables.TABLES["%s.%s" % [page, t]]:
				got.append_array(row)
			got.sort()
			want.sort()
			check(got == want, "page %s table %s has every shape once" % [page, t])
	for page in ["9", "11", "13"]:         # (the book asks for the name and the place: each shape both ways in its two tables)
		var ways := {}
		for t: String in [page + ".1", page + ".2"]:
			for r in (Tables.TABLES[t] as Array).size():
				for c in (Tables.TABLES[t][r] as Array).size():
					var item: String = Tables.TABLES[t][r][c]
					ways[item] = (ways.get(item, []) as Array) + [ShapeTable.place_asked(t, r, c)]
		for item: String in ways:
			check(ways[item].size() == 2 and ways[item][0] != ways[item][1], "page %s: %s is asked by name and by place" % [page, item])
	var boxes := 0
	for row: Array in Tables.TABLES["14"]:
		check(row.size() == 7, "page 14: seven boxes in a row")
		boxes += row.size()
		for item: String in row:
			check(not str(ListenManager.get_letter(item).get("letter", "")).is_empty(), "page 14: %s has a face" % item)
	check(boxes == 70, "page 14 has 70 boxes")
	check(Curriculum.STAGE2.size() == 24, "24 levels")
	var number := 0
	var taught := {}
	var asked := {}
	for area in Plan.AREAS:
		for level: Dictionary in area["levels"]:
			var entry: Dictionary = Curriculum.STAGE2[number] if number < Curriculum.STAGE2.size() else {}
			number += 1
			check(str(entry.get("id", "")) == Plan.level_id(number) and entry.get("title", "") == level["title"], "level %d is %s on the map too" % [number, level["title"]])
	for entry in Curriculum.STAGE2:
		for step: String in entry["steps"]:
			check(MissionScreen.ACTIVITIES.has(step) or MissionScreen.SCENES.has(step) or step in ["run", "celebrate"], "%s: the step %s is known" % [entry["id"], step])
			var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
			if step == "shape_rooms":
				for letter: String in told.get("only", entry["new"].map(func(i: String) -> String: return ListenManager.base_id(i))):
					taught[letter] = true
			if step.begins_with("shape_table"):
				for row: Array in (Tables.TABLES[told["table"]] as Array).slice(int(told.get("from_row", 0)), int(told.get("from_row", 0)) + int(told.get("many_rows", 4))):
					for item: String in row:
						asked["%s %s" % [told["table"], item]] = true
			if step in ["shape_ink", "shape_carve"]:
				for item: String in told["only"]:
					check(not Ways.of(item).is_empty(), "%s: the pen knows its way over %s" % [entry["id"], item])
		check((entry["steps"] as Array)[-1] == "celebrate" and ((entry["steps"] as Array).has("shape_check") or (entry["steps"] as Array).has("last_door")), "%s is checked and ends in joy" % entry["id"])
	for page: String in PAGES:
		for letter: String in PAGES[page]:
			check(taught.has(letter), "%s is taught in its four rooms" % letter)
			for form in ["initial", "medial", "final"]:
				check(not Ways.of("%s@%s" % [letter, form]).is_empty(), "a way of the pen for %s@%s" % [letter, form])
	check(taught.has("29_hamza"), "hamza is taught")
	for table: String in Tables.TABLES:
		for row: Array in Tables.TABLES[table]:
			for item: String in row:
				check(asked.has("%s %s" % [table, item]), "the box %s of %s is played" % [item, table])


func _words() -> void:
	var seen := {}
	for row: Array in VoiceLines.all_lines():
		check(not seen.has(row[0]), "the line %s is there once" % row[0])
		seen[row[0]] = true
	var code := RegEx.create_from_string("\"((?:sh|town|box|quiz|sage|word|face|six|end)_[a-z0-9_]+)\"")
	for file in DirAccess.get_files_at("res://scripts/learning/town"):
		if not file.ends_with(".gd"):
			continue
		for hit in code.search_all(FileAccess.get_file_as_string("res://scripts/learning/town/" + file)):
			var id := hit.get_string(1)
			if id.begins_with("town_") and preload("res://scripts/world/premium_meshes.gd").has_kind(id) or id.ends_with("_") or ResourceLoader.exists("res://assets/premium/ui/rewards/R_%s.png" % id):
				continue
			if id in ["word_kitab", "word_bab", "word_qalam", "word_tawila", "town_page", "town_area", "town_map", "town_plan", "town_requested", "town_certificate"]:
				continue
			check(seen.has(id), "%s says %s, and it has words" % [file, id])
	for entry in Curriculum.STAGE2:
		check(seen.has("%s_intro" % entry["id"]) and seen.has("%s_done" % entry["id"]), "%s has a hello and a goodbye" % entry["id"])


func _in_order() -> void:
	var ids: Array = Curriculum.STAGE2.map(func(entry: Dictionary) -> String: return str(entry["id"]))
	check(Curriculum.missions_of("joined").size() == ids.size(), "the levels stand in World 2's place")
	var kept: Variant = SaveManager.get_setting(Journey.KEY, {})   # (run outside a test folder, the real save stays as it was)
	SaveManager.set_setting(Journey.KEY, {})
	for i in ids.size():
		check(Journey.is_unlocked(ids[i]), "%s is open when the one before it is passed" % ids[i])
		check(i + 1 == ids.size() or not Journey.is_unlocked(ids[i + 1]), "%s is still shut before %s is passed" % [ids[mini(i + 1, ids.size() - 1)], ids[i]])
		check(Journey.next_mission_id("joined") == ids[i], "%s is the next one" % ids[i])
		Journey.complete(Curriculum.STAGE2[i], 3)
	check(Journey.world_done("joined"), "the stage is done after its last level")
	SaveManager.set_setting(Journey.KEY, {})
	Journey.complete(Curriculum.W2_MISSIONS[-1], 3)
	check(Journey.world_done("joined"), "a child from before that had finished World 2 keeps what it opened")
	SaveManager.set_setting(Journey.KEY, kept)


func _play_all() -> void:
	# Every step has a script that can be made (writing and carving are not played here, so nobody else would see them broken).
	for entry in Curriculum.STAGE2:
		for step: String in entry["steps"]:
			var path := str(MissionScreen.ACTIVITIES.get(step, MissionScreen.SCENES.get(step, "")))
			if not path.is_empty():
				var script := load(path) as GDScript
				check(script != null and script.can_instantiate(), "%s: %s can be made" % [entry["id"], step])
	var just := OS.get_environment("S2_LEVEL")      # (S2_LEVEL=s2_l07: the games of that level only)
	var part := OS.get_environment("S2_PART").split("/") if OS.has_environment("S2_PART") else PackedStringArray(["0", "1"])
	var k := 0
	for entry in Curriculum.STAGE2:
		if not just.is_empty() and entry["id"] != just:
			continue
		for step: String in entry["steps"]:
			if not (MissionScreen.ACTIVITIES.has(step) and not step in ["shape_ink", "shape_carve"]):
				continue
			k += 1
			if k % int(part[1]) == int(part[0]):
				await _clumsy(entry, step)


func _count_known(a_day: int) -> void:
	_clumsiness = float(OS.get_environment("S2_WRONG")) if OS.has_environment("S2_WRONG") else 0.12
	for i in Curriculum.STAGE2.size():
		Mastery.day_offset = i / a_day
		for step: String in Curriculum.STAGE2[i]["steps"]:
			if MissionScreen.ACTIVITIES.has(step) and not step in ["shape_ink", "shape_carve"]:
				await _clumsy(Curriculum.STAGE2[i], step)
	var states := {}
	var asked := {}
	var shapes := {}
	for level: Dictionary in Curriculum.STAGE2:
		for item: String in level["new"]:
			shapes[item] = true
	for item: String in shapes:
		var state := Mastery.state(item)
		states[state] = int(states.get(state, 0)) + 1
		var n := (Mastery.get_record(item).get("recent", []) as Array).size()
		asked[n] = int(asked.get(n, 0)) + 1
	print("KNOWN %d levels a day, clumsy %.2f: %s of %d shapes; answers kept per shape: %s; mistakes %d" % [a_day, _clumsiness, states, shapes.size(), asked, _wrong])


var _result: Variant
var _wrong := 0
var _games := 0
## How often a game is touched before it counts as one that never ends.
var _patience := 900

## S_AGE=5-6 S_STEP=-1: all games with most help; S_AGE=9-10 S_STEP=1: with least (Support). Fixed anew for every game, so that the clumsy child does not change it itself.
func _pin() -> void:
	if not OS.has_environment("S_AGE"):
		return
	preload("res://scripts/learning/age_preset.gd").set_age(OS.get_environment("S_AGE"))
	var all := {}
	for world in ["letters", "joined", "murakkab"]:
		for kind: String in preload("res://scripts/learning/skills.gd").KINDS:
			all["%s:%s" % [world, kind]] = {"s": int(OS.get_environment("S_STEP")), "r": "", "i": [], "up": -1, "d": Mastery.today()}
	SaveManager.set_setting("learning_support", all)


func _clumsy(entry: Dictionary, step: String) -> void:
	_pin()
	GameFrame.level = int(str(entry["id"]).get_slice("_l", 1))
	_result = null
	var game := Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[step]))
	var pool: Array[String] = []
	pool.assign(entry["new"] + entry["review"])
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("known_only", true)
	game.set("activity_id", step)
	var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
	for key: String in told:
		game.set(key, told[key])
	game.connect("finished", func(result: Dictionary) -> void: _result = result)
	add_child(game)
	var what := "%s %s" % [entry["id"], step]
	var turns := 0
	while _result == null and turns < _patience:
		turns += 1
		await get_tree().create_timer(0.35).timeout
		if _result != null or not is_instance_valid(game):
			break
		if randf() < _clumsiness:
			_poke(game)
			if randf() < 0.3:
				_poke(game)
			continue
		var move: Array = game.call("right_move")
		if move[0] != "":
			_before_answer(game, what)
			_act(game, move)
	_games += 1
	_wrong += int((_result as Dictionary).get("mistakes", 0)) if _result != null else 0
	if _result == null and is_instance_valid(game):
		print("it waits for %s: round %s, solving %s, locked %s" % [game.call("right_move"), game.get("_round"), game.get("_solving"), game.get("_round_locked")])
		if is_instance_valid(game.get("_game")):
			var inner: Control = game.get("_game")
			print("  in it %s: round %s of %s, locked %s, busy %s, kept %s" % [inner.get_script().resource_path.get_file(), inner.get("_round"), inner.get("rounds_total"), inner.get("_round_locked"), inner.get("_busy"), game.call("kept")])
		elif game.has_method("kept"):
			print("  at the wall: busy %s, kept %s" % [game.get("_busy"), game.call("kept")])
	check(_result != null, "%s comes to its end under clumsy hands (%d turns)" % [what, turns])
	if is_instance_valid(game) and not game.is_queued_for_deletion():
		game.queue_free()
	await get_tree().process_frame


## A question stands there and waits (a test of a later stage may look at it).
func _before_answer(_game: Control, _what: String) -> void:
	pass


## Any leaf, room or chip on the board, wherever it is.
func _poke(game: Control) -> void:
	var board: Control = game.get("board")
	var tiles: Array = board.get_children().filter(func(one: Node) -> bool: return one is ShapeGame.Tile and (one as Control).visible and not one.is_queued_for_deletion())
	if tiles.is_empty():
		return
	var one: Control = tiles.pick_random()
	if randf() < 0.75:
		_act(game, ["tap", one.position + one.size * 0.5, Vector2.ZERO])
	else:
		_act(game, ["drag", one.position + one.size * 0.5, Vector2(randf_range(250, 1400), randf_range(250, 860))])


func _act(game: Control, move: Array) -> void:
	var on: Transform2D = (game.get("board") as Control).get_global_transform()
	var from: Vector2 = on * (move[1] as Vector2)
	var to: Vector2 = on * (move[2] as Vector2) if move[0] == "drag" else from
	_press(from, true)
	if move[0] == "drag":
		for i in 4:
			var motion := InputEventMouseMotion.new()
			motion.position = from.lerp(to, (i + 1) / 4.0)
			motion.global_position = motion.position
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			get_viewport().push_input(motion, true)
	_press(to, false)


func _press(at: Vector2, down: bool) -> void:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = down
	click.position = at
	click.global_position = at
	click.button_mask = MOUSE_BUTTON_MASK_LEFT if down else 0
	get_viewport().push_input(click, true)
