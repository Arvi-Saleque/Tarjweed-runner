extends Node3D
## Every animal, or with WHO=people every villager, in the game's own light (not part of the game;
## left out of every export). SHEET=/path/out.png saves one picture of all;
## without it every animal shows its clips, one page each (film it with
## --write-movie), then it quits.
## Run: godot --rendering-method gl_compatibility --path . res://tests/animal_gallery.tscn

const Animals = preload("res://scripts/world/animals.gd")
const NAMES := {"duck": "হাঁস", "duckling": "হাঁসের ছানা", "hen": "মুরগি", "rooster": "মোরগ", "chick": "মুরগির ছানা", "cow": "গরু", "calf": "বাছুর",
	"goat": "ছাগল", "kid": "ছাগলছানা", "cat": "বিড়াল", "egret": "বক", "sparrow": "চড়ুই", "seagull": "গাঙচিল", "deer": "হরিণ", "monkey": "বানর",
	"butterfly": "প্রজাপতি", "fish": "মাছ", "crab": "কাঁকড়া", "ant": "পিঁপড়া"}
const CLIPS := {"idle": "দাঁড়ানো", "walk": "হাঁটা", "eat": "খাওয়া", "flap": "ডানা ঝাপটানো", "fly": "ওড়া", "glide": "ভেসে চলা", "swim": "সাঁতার", "dabble": "ডুব দেওয়া",
	"crow": "ডাক দেওয়া", "look": "তাকানো", "jump": "লাফ", "sit": "বসা", "stretch": "আড়মোড়া", "rest": "ফুলে বসা", "leap": "লাফ", "wave": "হাত নাড়া", "talk": "কথা বলা", "salam": "সালাম", "sit_talk": "বসে কথা",
	"read": "পড়া", "walk_book": "বই হাতে হাঁটা", "hand": "হাত ধরে হাঁটা", "fold": "হাত গুটিয়ে", "carry": "বহন করা", "harvest": "ফসল কাটা", "plant": "বীজ বোনা", "row": "বৈঠা চালানো", "cast": "জাল ফেলা",
	"pluck": "চা-পাতা তোলা", "teach": "পড়ানো", "pour": "চা ঢালা", "give": "জিনিস দেওয়া", "signal": "সংকেত দেওয়া", "old": "লাঠিতে ভর", "old_walk": "লাঠি নিয়ে হাঁটা"}
const PEOPLE := {"farmer": ["কৃষক", ["harvest", "plant", "walk", "look"]], "boatman": ["মাঝি", ["row", "idle", "talk", "look"]], "fisherman": ["জেলে", ["cast", "walk", "sit", "look"]],
	"imam": ["হুজুর", ["teach", "read", "salam", "walk"]], "student_boy": ["মক্তবের ছাত্র", ["walk_book", "read", "wave", "look"]], "student_girl": ["মক্তবের ছাত্রী", ["walk_book", "read", "salam", "talk"]],
	"mother": ["গ্রামীণ মা", ["walk", "talk", "salam", "sit"]], "shopkeeper": ["দোকানদার", ["give", "talk", "fold", "salam"]], "tea_seller": ["চা বিক্রেতা", ["pour", "give", "talk", "walk"]],
	"tea_worker": ["চা-শ্রমিক", ["pluck", "walk", "look", "wave"]], "fruit_seller": ["ফল বিক্রেতা", ["give", "sit_talk", "carry", "wave"]], "elder": ["বৃদ্ধ", ["old_walk", "old", "salam", "sit"]],
	"station_master": ["স্টেশনমাস্টার", ["signal", "look", "walk", "fold"]], "visitor_man": ["মেলার দর্শনার্থী: বাবা", ["hand", "look", "wave", "talk"]], "visitor_woman": ["মেলার দর্শনার্থী: মা", ["hand", "talk", "wave", "look"]],
	"visitor_child": ["মেলার দর্শনার্থী: শিশু", ["hand", "walk", "wave", "look"]]}
const TINTS := [Color("FF9A1F"), Color("F2609A"), Color("4FB6F2")]

var _camera := Camera3D.new()
var _page: Node3D


func _ready() -> void:
	# The light of the Home screen on a clear morning (Stage3D).
	var stage := (load("res://scripts/learning/stage/stage3d.gd") as GDScript).new() as Control
	add_child(stage)
	stage.call("set_mood", "clear")
	var env := WorldEnvironment.new()
	env.environment = (stage.get("env") as Environment).duplicate()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.72, 0.87, 0.95)
	env.environment.fog_enabled = false
	add_child(env)
	var sun := (stage.get("sun") as DirectionalLight3D).duplicate() as DirectionalLight3D
	sun.rotation_degrees = Vector3(-46, -38, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)
	stage.queue_free()
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(200, 200)
	ground.mesh = plane
	var green := StandardMaterial3D.new()
	green.albedo_color = Color(0.55, 0.72, 0.38)
	ground.material_override = green
	add_child(ground)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.far = 200.0
	add_child(_camera)
	var sheet := OS.get_environment("SHEET")
	if OS.get_environment("WHO") == "people":
		await _people(sheet)
		get_tree().quit()
		return
	if not sheet.is_empty():
		_new_page()
		var herd := _herd()
		for i in Animals.KINDS.size():
			var kind: String = Animals.KINDS[i]
			var at := Vector3(float(i % 6) * 2.05, 0.0, float(i / 6) * 4.9)
			_show(herd, kind, {"fish": "swim", "butterfly": "rest"}.get(kind, "idle"), at, 1.25 / _tall(kind))
			_label("%s\n%s" % [NAMES.get(kind, kind), kind], at + Vector3(0, 0.02, 1.25), 0.0030)
		herd.call("ready_up")
		_look(Vector3(5.1, 0.15, 5.1), 7.1, -25.0)
		for i in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(sheet)
		get_tree().quit()
		return
	for kind: String in Animals.KINDS:
		_new_page()
		var herd := _herd()
		var clips: Array = (Animals.model(kind)["clips"] as Dictionary).keys()
		var tall := _tall(kind)
		var wide := tall * 1.75
		var row := mini(clips.size(), 4)
		var rows := ceili(float(clips.size()) / float(row))
		var longest := 0.0
		for i in clips.size():
			var at := Vector3((float(i % row) - 0.5 * float(row - 1)) * wide, 0.0, float(i / row) * tall * 4.6)
			_show(herd, kind, clips[i], at, 1.0)
			_label(str(CLIPS.get(clips[i], clips[i])), at + Vector3(0, 0.01, tall * 0.85), 0.0024 * tall)
			longest = maxf(longest, float(Animals.model(kind)["clips"][clips[i]][1]) / Animals.FPS)
		_label(NAMES.get(kind, kind), Vector3(0, tall * 1.55, -tall), 0.0050 * tall)
		herd.call("ready_up")
		_look(Vector3(0, tall * 0.62, float(rows - 1) * tall * 2.1), maxf(tall * (2.7 + 1.65 * float(rows - 1)), float(row) * wide * 9.0 / 16.0 * 1.02), -20.0)
		await get_tree().create_timer(clampf(longest, 2.8, 4.2)).timeout
	get_tree().quit()


func _people(sheet: String) -> void:
	var kinds := PEOPLE.keys()
	if not sheet.is_empty():
		_new_page()
		var herd := _herd()
		for i in kinds.size():
			var at := Vector3(float(i % 8) * 1.12, 0.0, float(i / 8) * 6.6)
			_show(herd, kinds[i], PEOPLE[kinds[i]][1][0] if kinds[i] in ["boatman", "imam", "tea_seller", "elder", "student_boy", "student_girl", "station_master"] else "idle", at, 1.0)
			_label(str(PEOPLE[kinds[i]][0]).replace("মেলার দর্শনার্থী: ", "মেলার "), at + Vector3(0, 0.02, 0.75), 0.0024)
		herd.call("ready_up")
		_look(Vector3(3.92, 0.68, 3.3), 5.2, -20.0)
		for i in 20:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(sheet)
		return
	for kind: String in kinds:
		_new_page()
		var herd := _herd()
		var clips: Array = PEOPLE[kind][1]
		for i in clips.size():
			var at := Vector3((float(i) - 1.5) * 1.75, 0.0, 0.0)
			_show(herd, kind, clips[i], at, 1.0)
			_label(CLIPS[clips[i]], at + Vector3(0, 0.02, 0.85), 0.0030)
		_label(PEOPLE[kind][0], Vector3(0, 2.25, 0), 0.0052)
		herd.call("ready_up")
		_look(Vector3(0, 0.95, 0), 3.9, -12.0)
		await get_tree().create_timer(5.0).timeout
	# The family, hand in hand, walking toward us.
	_new_page()
	var family := _herd()
	var way: Array[Vector3] = [Vector3(0, 0, -4.0), Vector3(0, 0, 4.0)]
	for who: Array in [["visitor_man", 0.0], ["visitor_child", -0.62], ["visitor_woman", 0.85]]:
		var line: Array[Vector3] = []
		for p in way:
			line.append(p + Vector3(who[1], 0, 0))
		# Three sizes, one pace.
		var pace := 0.72 / (float(Animals.model(who[0])["clips"]["hand"][2]) * float(Animals.PEOPLE[who[0]]))
		family.call("add", who[0], line[0], "route", {"path": line, "walk": "hand", "tempo": pace, "speed": 1.0})
	_label("মা-বাবার সঙ্গে শিশু", Vector3(0, 2.25, 0), 0.0052)
	family.call("ready_up")
	_look(Vector3(0, 0.95, 0), 3.9, -12.0)
	await get_tree().create_timer(9.0).timeout


func _new_page() -> void:
	if _page:
		_page.queue_free()
	_page = Node3D.new()
	add_child(_page)


func _herd() -> Node3D:
	var herd := Animals.new()
	_page.add_child(herd)
	return herd


func _tall(kind: String) -> float:
	var box: AABB = (Animals.model(kind)["mesh"] as Mesh).get_aabb()
	return maxf(box.size.y, maxf(box.size.z, box.size.x) * 0.62)


func _show(herd: Node3D, kind: String, clip: String, at: Vector3, size: float) -> void:
	var up := 0.45 * _tall(kind) * size if clip in ["fly", "glide", "leap"] or kind in ["fish", "butterfly"] else 0.0
	var one: Dictionary = herd.call("add", kind, at + Vector3(0, up, 0), "stay", {"size": size, "yaw": 0.75, "clips": [clip], "first": clip, "tint": TINTS[int(at.x + 10.0) % 3] if kind == "butterfly" else Color.WHITE})
	one["time"] = 0.0
	if kind == "butterfly":
		one["pitch"] = 0.7


func _label(text: String, at: Vector3, pixel: float) -> void:
	var label := Label3D.new()
	label.text = text
	label.font = UITheme.font_bold if "font_bold" in UITheme else null
	label.font_size = 64
	label.pixel_size = pixel
	label.modulate = Color("1E3A2A")
	label.outline_modulate = Color(1, 1, 1, 0.85)
	label.outline_size = 14
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.position = at
	_page.add_child(label)


func _look(at: Vector3, size: float, tilt: float) -> void:
	_camera.size = size
	_camera.rotation_degrees = Vector3(tilt, 0, 0)
	_camera.position = at + _camera.basis.z * 60.0
