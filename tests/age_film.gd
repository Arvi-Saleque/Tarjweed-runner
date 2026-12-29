extends Node
## One game of a level, played rightly, under one level of help: to lay two ages side by side. AF_LEVEL=s3_l25 AF_STEP=mk_groups S_AGE=5-6 S_STEP=0 AF_SECONDS=40 AF_SEED=1 AF_SAY=<line at the foot>
## godot --path . res://tests/age_film.tscn -- --stage2 --stage3

const Past = preload("res://tests/learn_past.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const AgePreset = preload("res://scripts/learning/age_preset.gd")
const Mastery = preload("res://scripts/learning/mastery.gd")
const Bot = preload("res://tests/stage1_bot.gd")
var game: Control
var hand: Node
var _t := 0.0
var _wait := 2.5


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	OS.set_environment("S1_SLOW", "1")
	seed(int(OS.get_environment("AF_SEED")) if OS.has_environment("AF_SEED") else 1)
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	AgePreset.set_age(OS.get_environment("S_AGE"))
	var all := {}
	for world in ["letters", "joined", "murakkab"]:
		for kind: String in preload("res://scripts/learning/skills.gd").KINDS:
			all["%s:%s" % [world, kind]] = {"s": int(OS.get_environment("S_STEP")), "r": "", "i": [], "up": -1, "d": Mastery.today()}
	SaveManager.set_setting("learning_support", all)
	hand = Bot.new()
	hand.set("alone", false)
	add_child(hand)
	var entry := Curriculum.mission(OS.get_environment("AF_LEVEL"))
	var step := OS.get_environment("AF_STEP")
	MissionSession.active = entry
	GameFrame.level = Curriculum.mission_index(str(entry["id"])) + 1
	game = Control.new()
	game.set_script(load(MissionScreen.ACTIVITIES[step]))
	var pool: Array[String] = []
	pool.assign(entry["new"] + entry["review"])
	game.set("pool_override", pool)
	game.set("mission_mode", true)
	game.set("known_only", true)
	game.set("activity_id", step)
	game.set("frame_title", str(entry["title"]))
	game.set("frame_steps", Array(entry["steps"], TYPE_STRING, "", null))
	game.set("frame_step", step)
	var told: Dictionary = (entry.get("set", {}) as Dictionary).get(step, {})
	for key: String in told:
		game.set(key, told[key])
	get_tree().root.add_child.call_deferred(game)
	var layer := CanvasLayer.new()
	layer.layer = 130
	add_child(layer)
	var words := Label.new()
	words.add_theme_font_override("font", preload("res://fonts/Baloo_Da_2/BalooDa2-SemiBold.ttf"))
	words.add_theme_font_size_override("font_size", 46)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.05, 0.12, 0.2, 0.86)
	back.set_content_margin_all(5)
	words.add_theme_stylebox_override("normal", back)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.text = OS.get_environment("AF_SAY").replace("_", " ")
	layer.add_child(words)
	words.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE)


func _process(delta: float) -> void:
	_t += delta
	_wait -= delta
	if _t > float(OS.get_environment("AF_SECONDS")):
		print("age_film: 0 failed")
		get_tree().quit()
	if _wait <= 0.0 and is_instance_valid(game) and game.is_inside_tree():
		_wait = 1.6
		hand.call("play", OS.get_environment("AF_STEP"), game)
