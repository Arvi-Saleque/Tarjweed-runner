extends Node
## Script check for CI (not part of the game; left out of every export).
##
## 1) Loads every .gd under res://scripts and fails if one does not compile.
## 2) Opens the new kid screens one after another for a few frames (hero
##    maker, picture album, every story picture, bridge game, goodbye card,
##    home screen and its cards, grown-ups' report, doel's nest, my village, letter magic,
##    the play-corner games) so their _ready/_draw code runs once.
## 3) Builds the run's new 3D pieces off screen once: fireflies, butterflies,
##    soft bumps, rain and storm, the run juice, and the planner that puts
##    them between the letter gates.
## Run: godot --headless --path . res://tests/script_check.tscn
## CI also fails when the output has "SCRIPT ERROR".

const STORY_KINDS := [
	"village_calm", "storm", "letters_gone", "doel_meets_hero", "paddy",
	"ghat", "tea", "forest", "fair", "beach", "letters_home", "night_sleep",
	"doel_yawn", "celebrate", "ramadan_moon", "iftar", "eid_morning",
	"eid_gift_gold", "eid_gift_emerald", "eid_adha", "boishakh_morning",
	"boishakh_mela", "boishakh_gift", "bijoy_sunrise", "bijoy_flag",
	"bijoy_gift", "teacher",
]
## Gregorian date -> festival expected from the tabular Hijri calendar with
## Bangladesh's one-day lag (scripts/family/festival.gd).
const FESTIVAL_DATES := [
	[{"year": 2027, "month": 2, "day": 20}, "ramadan"],
	[{"year": 2027, "month": 3, "day": 11}, "eid_fitr"],
	[{"year": 2027, "month": 5, "day": 18}, "eid_adha"],
	[{"year": 2026, "month": 12, "day": 13}, ""],
	[{"year": 2026, "month": 12, "day": 16}, "bijoy"],
	[{"year": 2026, "month": 12, "day": 17}, ""],
	[{"year": 2027, "month": 4, "day": 14}, "boishakh"],
	[{"year": 2024, "month": 4, "day": 14}, "boishakh"],   # Shawwal 4, after Eid
	[{"year": 2023, "month": 4, "day": 14}, "ramadan"],    # Ramadan comes first
	[{"year": 2031, "month": 12, "day": 16}, "bijoy"],     # Bijoy before Ramadan
]
const OUTFITS := ["bd_panjabi", "bd_lungi", "bd_school", "bd_salwar", "bd_frock", "bd_school_girl"]

var _failed: Array[String] = []


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var paths: Array[String] = []
	_collect("res://scripts", paths)
	for path in paths:
		var script := load(path) as Script
		if script == null or not script.can_instantiate():
			_failed.append(path)
	print("script_check: %d scripts loaded, %d failed" % [paths.size(), _failed.size()])

	var Festival: Script = load("res://scripts/family/festival.gd")
	for item in FESTIVAL_DATES:
		var got := str(Festival.call("festival_for_date", item[0]))
		print("script_check: festival %s -> '%s'" % [item[0], got])
		if got != str(item[1]):
			_failed.append("festival date %s gave '%s', expected '%s'" % [item[0], got, item[1]])
	Festival.call("give_gift", "eid_gold")
	Festival.call("give_gift", "eid_emerald")
	Festival.call("give_gift", "ramadan_lantern")
	Festival.call("give_gift", "boishakh_red")
	Festival.call("give_gift", "bijoy_flag")

	var HeroProfile: Script = load("res://scripts/story/hero_profile.gd")
	for outfit in OUTFITS:
		HeroProfile.call("save_profile", outfit, 2, "আয়েশা")
		await _show("res://scripts/ui/hero_creator.gd", {}, 6)
	for kind in STORY_KINDS:
		await _show("res://scripts/ui/story_scene.gd", {"pages": [[kind, "পরীক্ষা"]]}, 3)
	for album_page in [1, 2, 3, 4]:
		await _show("res://scripts/ui/letter_album.gd", {"page": album_page}, 3)
	for stage in [1, 2]:
		await _show("res://scripts/ui/bridge_finale.gd", {"stage": stage}, 10)
	await _show("res://scripts/ui/goodbye_card.gd", {}, 6)
	await _show("res://scripts/ui/home_hub.gd", {}, 8)
	for mode in ["car", "bike", "boat"]:
		await _show("res://scripts/ui/garage_screen.gd", {"start_mode": mode}, 6)

	# Home flow: the stop card, my bag, the grown-ups' corner and its gate.
	for stage in [1, 6]:
		await _show("res://scripts/ui/stage_sheet.gd", {"stage": stage, "level": 1}, 4)
	# The village path map, and a stop's card opened from it.
	var map := Control.new()
	map.set_script(load("res://scripts/ui/world_map.gd"))
	get_tree().root.add_child(map)
	await _frames(4)
	map.call("open_stage", 1)
	await _frames(4)
	map.queue_free()
	await _frames(1)
	await _show("res://scripts/ui/mini_games/play_corner.gd", {}, 4)
	await _show("res://scripts/ui/my_bag.gd", {}, 4)
	await _show("res://scripts/ui/parent_gate.gd", {}, 3)
	for page in ["ride_popup", "settings_popup", "credits_popup", "help_popup", "rewards_popup", "exit_popup", "choice_popup", "confirm_popup"]:
		await _show("res://scripts/ui/%s.gd" % page, {}, 6)
	await _show("res://scripts/ui/settings_popup.gd", {"in_run": true}, 3)
	await _show("res://scripts/learning/learning_settings.gd", {}, 3)
	await _show("res://scripts/ui/grown_up_corner.gd", {}, 3)
	var corner := Control.new()
	corner.set_script(load("res://scripts/ui/grown_up_corner.gd"))
	add_child(corner)
	await _frames(2)
	if corner.has_method("_build"):
		corner.call("_build")
	await _frames(3)
	corner.queue_free()
	await _show("res://scripts/ui/parent_report.gd", {"skip_gate": true}, 4)
	var PlayDifficulty: Script = load("res://scripts/settings/play_difficulty.gd")
	for id in ["medium", "hard", "easy"]:
		PlayDifficulty.call("set_id", id)
		await _show("res://scripts/ui/home_hub.gd", {}, 4)

	# Batch 5: family corner screens, festival map and road decor.
	await _show("res://scripts/ui/family_corner.gd", {}, 4)
	await _show("res://scripts/ui/teacher_mode.gd", {}, 4)
	await _show("res://scripts/ui/home_hunt_card.gd", {}, 4)
	for stage in [1, 5, 6]:
		await _show("res://scripts/ui/certificate_card.gd", {"stage": stage}, 4)
	var FamilyPlay: Script = load("res://scripts/family/family_play.gd")
	for override in ["ramadan", "eid_fitr", "eid_adha", "boishakh", "bijoy", "off", "auto"]:
		SaveManager.set_setting("festival_override", override)
		FamilyPlay.call("set_mode", "turns" if override == "eid_fitr" else "grownup_says", "আব্বু")
		await _show("res://scripts/ui/home_hub.gd", {}, 6)
		if override != "off" and override != "auto":
			var decor := Node3D.new()
			decor.set_script(load("res://scripts/world/festival_decor.gd"))
			decor.set("kind", override)
			get_tree().root.add_child(decor)
			await _frames(4)
			decor.queue_free()
	FamilyPlay.call("set_mode", "solo")

	# Batch 6: the doel's nest, "আমার গ্রাম" and the letter magic.
	ListenManager.set_all_unlocked(true)
	var DoelNest: Script = load("res://scripts/story/doel_nest.gd")
	await _show("res://scripts/ui/doel_nest_screen.gd", {}, 4)
	var nest_items: Array = []
	for kind in ["straw", "feather", "kash", "leaf", "cotton", "twig", "joba", "bokul"]:
		nest_items.append([kind, -150.0 + 40.0 * float(nest_items.size()), -20.0, 0.3])
	SaveManager.set_setting("doel_nest", {"placed": nest_items})
	print("script_check: nest earned %s, placed %s" % [DoelNest.call("get_earned_count"), DoelNest.call("get_placed").size()])
	await _show("res://scripts/ui/doel_nest_screen.gd", {}, 6)
	var all_pieces: Array = []
	var VillagePieces: Script = load("res://scripts/story/village_pieces.gd")
	for id in VillagePieces.get_script_constant_map()["ORDER"]:
		all_pieces.append([id, 200.0 + 70.0 * float(all_pieces.size()), 300.0 + 12.0 * float(all_pieces.size())])
	for letter_id in ["02_ba", "18_ain", "28_ya"]:
		all_pieces.append(["letter:" + letter_id, 400.0, 500.0])
	SaveManager.set_setting("my_village", {"pieces": all_pieces})
	await _show("res://scripts/ui/my_village.gd", {}, 6)
	SaveManager.set_setting("my_village", null)
	await _show("res://scripts/ui/my_village.gd", {}, 4)
	var magic := Control.new()
	magic.set_script(load("res://scripts/ui/letter_magic.gd"))
	get_tree().root.add_child(magic)
	await _frames(2)
	for letter_id in ["02_ba", "24_mim", "27_ha"]:
		magic.call("play", letter_id)
		await _frames(6)
	magic.queue_free()
	await _show("res://scripts/ui/home_hub.gd", {}, 6)
	ListenManager.set_all_unlocked(false)
	await _show("res://scripts/ui/parent_report.gd", {}, 4)
	var report: Script = load("res://scripts/ui/parent_report.gd")
	var page := Control.new()
	page.set_script(report)
	add_child(page)
	await _frames(2)
	if page.has_method("_build_report"):
		page.call("_build_report")
	await _frames(4)
	page.queue_free()

	# Fun on the path and in the play corner.
	await _show("res://scripts/ui/mini_games/play_corner.gd", {}, 4)
	for game in ["firefly_catch", "butterfly_catch"]:
		await _show("res://scripts/ui/mini_games/%s.gd" % game, {}, 40)
	await _check_run_pieces()
	_check_village_models()
	_check_animals()
	await _check_run_life()
	await _check_riders()
	await _check_maktab()

	# Polish batch: Bangla settings (every tab), the living village behind
	# the menu, and the star burst after a right answer.
	var settings := Control.new()
	settings.set_script(load("res://scripts/ui/settings.gd"))
	add_child(settings)
	await _frames(3)
	for tab in [1, 2, 0]:
		settings.call("_show_tab", tab)
		await _frames(2)
	settings.call("_on_close_pressed")
	await _frames(20)
	await _show("res://scripts/ui/village_backdrop.gd", {}, 6)
	var burst := Control.new()
	burst.set_script(load("res://scripts/ui/star_burst.gd"))
	add_child(burst)
	burst.call("burst", Vector2(400, 300))
	await _frames(6)
	await _show("res://scripts/ui/main_menu_screen.gd", {}, 6)

	for path in _failed:
		printerr("script_check: FAILED ", path)
	get_tree().quit(1 if not _failed.is_empty() else 0)


## The 3D pieces of a letter run, built once in a small test world.
func _check_run_pieces() -> void:
	var world := Node3D.new()
	world.name = "TestWorld"
	get_tree().root.add_child(world)
	var bug_script: Script = load("res://scripts/world/firefly_pickups.gd")
	for kind in ["firefly", "golden", "butterfly"]:
		for high in [false, true]:
			var bug := Node3D.new()
			bug.set_script(bug_script)
			bug.set("kind", kind)
			bug.set("high", high)
			world.add_child(bug)
	var bump_script: Script = load("res://scripts/world/path_bump.gd")
	for kind in ["hay", "puddle", "branch"]:
		var bump := Node3D.new()
		bump.set_script(bump_script)
		bump.set("kind", kind)
		world.add_child(bump)
	var weather := Node3D.new()
	weather.set_script(load("res://scripts/world/weather.gd"))
	world.add_child(weather)
	await _frames(2)
	for sky in ["rain", "storm", "sun"]:
		weather.call("_apply", sky)
		await _frames(4)
	weather.call("_lightning")
	var extras: Script = load("res://scripts/world/listen_extras.gd")
	var PlayDifficulty: Script = load("res://scripts/settings/play_difficulty.gd")
	for id in ["easy", "medium", "hard"]:
		PlayDifficulty.call("set_id", id)
		extras.call("reset")
		for i in 12:
			var chunk := Node3D.new()
			chunk.position = Vector3(0.0, 0.0, 20.0 - 20.0 * float(i))
			world.add_child(chunk)
			extras.call("spawn_for_chunk", chunk, 20.0, ["sun", "rain", "storm"][i % 3])
		await _frames(2)
	var juice := Node.new()
	juice.set_script(load("res://scripts/world/run_juice.gd"))
	world.add_child(juice)
	await _frames(1)
	juice.call("_dash")
	juice.call("_super_run")
	await _frames(4)
	print("script_check: run pieces built (%d nodes)" % world.get_child_count())
	world.queue_free()
	PlayDifficulty.call("set_id", "easy")
	await _frames(2)


## Every animal has its models, its clips and paint, and lives two minutes of
## every way of life without leaving its place or its picture rows.
func _check_animals() -> void:
	var Animals: Script = load("res://scripts/world/animals.gd")
	var herd := Animals.new() as Node3D
	add_child(herd)
	var way: Array[Vector3] = [Vector3(-2, 0, -2), Vector3(2, 0, -2), Vector3(2, 0, 2), Vector3(-2, 0, 2)]
	for kind: String in Animals.get("KINDS"):
		var low := load("res://assets/premium/animals/%s_low.glb" % kind)
		var model: Dictionary = Animals.call("model", kind)
		var arrays := (model["mesh"] as ArrayMesh).surface_get_arrays(0)
		if low == null or (model["clips"] as Dictionary).is_empty() or arrays[Mesh.ARRAY_TEX_UV2] == null or (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 > 2000:
			_failed.append("animal " + kind)
	for kind: String in Animals.get("PEOPLE"):
		var light: ArrayMesh = Animals.call("model", kind, true)["mesh"]
		var model: Dictionary = Animals.call("model", kind)
		if (model["clips"] as Dictionary).size() < 10 or light.get_faces().size() / 3 > 2400 or (model["mesh"] as ArrayMesh).get_faces().size() / 3 > 5200:
			_failed.append("person " + kind)
	var boat := Node3D.new()
	add_child(boat)
	herd.call("add", "boatman", Vector3.ZERO, "ride", {"on": boat, "at": Vector3(1, 0, 0), "clips": ["row"]})
	herd.call("add", "student_girl", way[0], "route", {"path": way, "walk": "walk_book", "pause": [1.0, 2.0], "far": true})
	herd.call("add", "farmer", way[3], "stay", {"clips": ["harvest", "idle"]})
	var duck: Dictionary = herd.call("add", "duck", way[0], "swim", {"path": way})
	herd.call("add", "duckling", way[1], "follow", {"who": duck, "gap": 0.8, "wet": true, "first": "swim", "leads": true})
	var hen: Dictionary = herd.call("add", "hen", Vector3.ZERO, "roam", {"round": 1.5, "clips": ["flap"]})
	herd.call("add", "chick", way[2], "follow", {"who": hen, "gap": 0.6, "leads": true})
	herd.call("add", "cat", way[2], "stay", {"clips": ["sit", "stretch"]})
	herd.call("add", "egret", way[0], "perch", {"spots": way, "glides": 0.7, "rest": [1.0, 2.0]})
	herd.call("add", "butterfly", way[3], "flit", {"flowers": way})
	herd.call("add", "fish", way[1], "leap", {"spots": [[way[0], way[1]]], "every": [1.0, 2.0]})
	herd.call("ready_up")
	for i in 1200:
		herd.call("_step", 0.1)
		for one: Dictionary in herd.get("list"):
			if one["do"] == "route" and not one["going"]:
				continue   # out of sight between two walks
			var clip: Array = Animals.call("model", one["kind"])["clips"][one["clip"]]
			var row: int = herd.call("_row", one)
			var pos: Vector3 = one["pos"]
			if not pos.is_finite() or pos.length() > 9.0 or row < int(clip[0]) or row >= int(clip[0]) + int(clip[1]):
				_failed.append("animal life %s at %s" % [one["kind"], pos])
				herd.queue_free()
				return
	herd.queue_free()
	boat.queue_free()
	print("script_check: %d animals and %d people checked" % [(Animals.get("KINDS") as Array).size(), (Animals.get("PEOPLE") as Dictionary).size()])


## The maktab: everybody has a seat, the hero sits there in all six outfits, and the
## camera's way in ends in the lesson's view, whether it is watched or skipped, once.
func _check_maktab() -> void:
	var Maktab: Script = load("res://scripts/learning/stage/maktab_stage.gd")
	var Profile: Script = load("res://scripts/story/hero_profile.gd")
	var keep := [Profile.call("get_outfit"), Profile.call("get_color_index"), Profile.call("get_hero_name")]
	for outfit in OUTFITS:
		Profile.call("save_profile", outfit, 1, "আয়েশা")
		var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
		add_child(stage)
		load("res://scripts/learning/stage/stage_presets.gd").call("build", stage, "maktab")
		await _frames(2)
		var room: Node3D = Maktab.call("of", stage)
		var hero: Node3D = room.get("hero")
		var player: AnimationPlayer = room.get("_player")
		if hero == null or player == null or player.current_animation != "MaktabRead" or not player.has_animation("MaktabSay") or not player.has_animation("MaktabListen"):
			_failed.append("maktab: %s does not sit and read" % outfit)
		if (room.get("life").get("list") as Array).size() != 5:
			_failed.append("maktab: the class is not complete")
		if outfit == OUTFITS[0]:
			var ends := [0]
			room.call("enter", func() -> void: ends[0] += 1)
			await _frames(2)
			room.call("skip_enter")
			room.call("skip_enter")
			await _frames(3)
			if ends[0] != 1 or stage.get("camera").position.distance_to(Maktab.get("VIEW")[0]) > 0.01:
				_failed.append("maktab: the way in does not end well (%d)" % ends[0])
			room.call("seat_doel")
			room.call("_fly_to", 1)
			await _frames(2)
		stage.queue_free()
		await _frames(1)
	Profile.call("save_profile", keep[0], keep[1], keep[2])
	print("script_check: the maktab stands, six outfits read in it")


## All six outfits in every premium vehicle: the hands reach the wheel, the
## bars, both ends of the paddle's stroke, the feet every turn of the pedals.
func _check_riders() -> void:
	var VehicleRig: Script = load("res://scripts/adventure/vehicle_rig.gd")
	var PlaneRig: Script = load("res://scripts/adventure/plane_rig.gd")
	var Themes: Script = load("res://scripts/theme/theme_registry.gd")
	var worst := 0.0
	for outfit in OUTFITS:
		var rides := [["car", "jeep"], ["bike", "bicycle"], ["boat", "dingi"], ["plane", "small"]]
		if outfit in ["bd_salwar", "bd_panjabi"]:   # (the other ten with one girl's and one boy's dress)
			rides.append_array([["car", "mini"], ["car", "cng"], ["car", "pickup"], ["car", "sports"], ["bike", "scooter"], ["bike", "rickshaw"], ["bike", "motorbike"], ["boat", "painted"], ["boat", "sail"], ["boat", "fishing"]])
		for ride: Array in rides:
			var profile: Dictionary = Themes.get("NATURE_PLAYER_VARIANTS")[outfit]
			var holder := Node3D.new()
			add_child(holder)
			var hero := (load(str(profile["base_scene_path"])) as PackedScene).instantiate() as Node3D
			hero.name = "VisualRig"
			hero.scale = Vector3.ONE * float(Themes.call("get_profile")["player"].get("visual_scale", 0.58))
			hero.rotation.y = PI
			holder.add_child(hero)
			var rig: Node3D = PlaneRig.new() if ride[0] == "plane" else VehicleRig.new()
			if ride[0] == "plane":
				rig.call("setup", null, holder, ride[1], "sky")
			else:
				rig.call("setup", null, holder, {"mode": ride[0], "id": ride[1], "kind": ride[1], "color": Color.RED})
			rig.set_process(false)
			var player := hero.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			player.play({"pedal": "Cycling", "row": "Rowing"}.get(str((rig.get("vehicle") as Node).get_meta("pose")), "RideDrive"))
			var hold: SkeletonModifier3D = rig.get("_hold")
			if hold == null:
				_failed.append("rider: %s has no hold on the %s" % [outfit, ride[1]])
				continue
			for step in 24:
				rig.call("_process", 0.11)
				await _frames(1)
				worst = maxf(worst, float(hold.get("short")) * hero.scale.x * 3.0)
				if float(hold.get("short")) * hero.scale.x * 3.0 > 0.05:
					_failed.append("rider: a hand or foot of %s stays %.2f m short on the %s" % [outfit, float(hold.get("short")) * hero.scale.x * 3.0, ride[1]])
					break
			holder.queue_free()
			await _frames(1)
	print("script_check: the children hold on in all fourteen rides, at most %.3f m short" % worst)


## Every place has its company beside the road, and nobody ever comes between
## the child and a letter card: the lanes and the cards lie within 3 m of the
## middle, so whoever stays beyond 4.3 m (or flies above 9 m) hides nothing.
func _check_run_life() -> void:
	var AdventureMode: Script = load("res://scripts/adventure/adventure_mode.gd")
	var keep: Variant = SaveManager.get_setting("scene_place", "stage")
	var mode: String = GameManager.current_mode
	GameManager.current_mode = "listen"
	var total := 0
	for place in ["village", "ghat", "tea", "sundarbans", "fair", "beach", "guava", "haor"]:
		AdventureMode.set("override_mode", "boat" if place in ["guava", "haor"] else "runner")
		AdventureMode.set("override_place", {"guava": "guava_canal", "haor": "haor"}.get(place, ""))
		SaveManager.set_setting("scene_place", place if not place in ["guava", "haor"] else "stage")
		GameManager.set_meta(ListenManager.NEXT_TRACK_Z_KEY, -40.0)
		var road := Node3D.new()
		road.set_script(load("res://scripts/world/world_generator.gd"))
		add_child(road)
		road.call("_on_game_started")
		road.set_process(false)
		var life: Node3D = (road.get("life") as Node3D).get("animals")
		var folk: Array = life.get("list")
		var people: Dictionary = life.get("PEOPLE")
		var alive := 0
		for one: Dictionary in folk:
			alive += 1 if people.has(one["kind"]) else 0
		# The Sundarbans is a forest: people pass there only by chance, the animals are its company.
		if folk.size() < 12 or (alive < 3 and place != "sundarbans"):
			_failed.append("run life: only %d living things (%d people) in %s" % [folk.size(), alive, place])
		total += folk.size()
		for step in 500:
			life.set("eye", Vector3(0.0, 0.0, -0.25 * float(step)))
			life.call("_step", 0.05)
			for one: Dictionary in folk:
				var at: Vector3 = one["pos"]
				if absf(at.x) < 4.3 and at.y < 9.0 and at.y > -2.0:
					_failed.append("run life: %s in %s comes onto the road, x %.2f y %.2f" % [one["kind"], place, at.x, at.y])
					one["pos"] = Vector3(99, 0, 0)
		life.call("forget")
		if not (life.get("list") as Array).is_empty():
			_failed.append("run life: somebody stays when the road is gone (%s)" % place)
		road.queue_free()
		await _frames(1)
	AdventureMode.set("override_mode", "")
	AdventureMode.set("override_place", "")
	SaveManager.set_setting("scene_place", keep)
	GameManager.current_mode = mode
	print("script_check: %d living things beside eight roads, none of them on it" % total)


## Every village model is there, light enough, and ready to be joined with the
## others: one surface, with UVs and vertex colours.
func _check_village_models() -> void:
	var Premium: Script = load("res://scripts/world/premium_meshes.gd")
	var kinds: Array = (Premium.get("KINDS") as Dictionary).keys() + (Premium.get("MODELS") as Array)
	for list: Array in (Premium.get("VARIANTS") as Dictionary).values():
		kinds.append_array(list)
	var Nature: Script = load("res://scripts/world/nature_meshes.gd")
	var village := kinds.size()
	kinds.append_array(Nature.get("KINDS"))
	for i in kinds.size():
		var kind: String = kinds[i]
		var mesh := (Premium if i < village else Nature).call("get_mesh", kind) as ArrayMesh
		var ok := mesh != null and mesh.get_surface_count() == 1
		if ok:
			var arrays := mesh.surface_get_arrays(0)
			ok = arrays[Mesh.ARRAY_TEX_UV] != null and arrays[Mesh.ARRAY_COLOR] != null and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 <= 10000
		if not ok:
			_failed.append("model " + kind)
	print("script_check: %d village and nature models checked" % kinds.size())


func _show(path: String, values: Dictionary, frames: int) -> void:
	var script := load(path) as Script
	if script == null:
		_failed.append(path)
		return
	var node := Control.new()
	node.set_script(script)
	for key in values.keys():
		node.set(key, values[key])
	get_tree().root.add_child(node)
	await _frames(frames)
	if is_instance_valid(node):
		node.queue_free()
	await _frames(1)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _collect(dir_path: String, out: Array[String]) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for file in dir.get_files():
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	for sub in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
