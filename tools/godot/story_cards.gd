extends Control
## Paints the answer pictures of stage 1.4 out of the game's own places and people:
##   godot --rendering-method gl_compatibility --path . --resolution 960x720 res://tools/godot/story_cards.tscn
## -> assets/premium/ui/play/T_StoryCards.webp, 3 x 3 pictures of 480 x 360, in the order of CARDS;
## CARDS=2 paints those of level 1.9 (CARDS_2) into T_StoryCards2.webp, CARDS=3 the birds of 1.10 and 1.13, the things of 1.16.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const Pond = preload("res://scripts/learning/activities/pond_stage.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const CARDS: Array[String] = ["tree", "nest", "pond", "safe", "play", "food", "careful", "hurt", "scare"]
const CARDS_2: Array[String] = ["walk", "call", "safe", "thanks", "forget", "waste", "help", "scare", "leave"]

const CARDS_3: Array[String] = ["hudhud", "duck", "rooster", "doel", "egret", "throne", "roll", "box", "termite", "ant", "butterfly", "mosque"]

var stage: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GraphicsSettings.set_level("high")
	HeroProfile.save_profile("bd_panjabi", 0, "")
	var which := OS.get_environment("CARDS")
	var cards: Array[String] = {"2": CARDS_2, "3": CARDS_3}.get(which, CARDS)
	var sheet := Image.create(1440, 360 * ceili(cards.size() / 3.0), false, Image.FORMAT_RGB8)
	for i in cards.size():
		if stage:
			stage.queue_free()
		stage = Stage3D.new()
		add_child(stage)
		stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		call("_" + cards[i])
		for k in 26:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image := get_viewport().get_texture().get_image()
		image.convert(Image.FORMAT_RGB8)
		image.resize(480, 360, Image.INTERPOLATE_LANCZOS)
		sheet.blit_rect(image, Rect2i(0, 0, 480, 360), Vector2i((i % 3) * 480, (i / 3) * 360))
	sheet.save_webp("res://assets/premium/ui/play/T_StoryCards%s.webp" % (which if which in ["2", "3"] else ""), true, 0.9)
	print("story cards painted")
	get_tree().quit()


func _bird(kind: String) -> void:
	var yard := Yard.build(stage)
	if kind == "hudhud":
		preload("res://scripts/learning/stage/stage3d.gd").play_anim(stage.add_hudhud(Vector3(0.0, 0.0, 3.0), 3.6, -PI * 0.5 + 0.9, yard), ["CrestStay"] as Array[String])
		stage.look(Vector3(0.3, 1.25, 6.6), Vector3(0.0, 0.74, 3.0), 36.0)
		return
	if kind == "doel":
		preload("res://scripts/learning/stage/stage3d.gd").play_anim(stage.add_doel(Vector3(0.0, 0.0, 3.0), 3.6, -PI * 0.5 + 0.9, yard), ["Idle"] as Array[String])
		stage.look(Vector3(0.3, 1.25, 6.6), Vector3(0.0, 0.66, 3.0), 36.0)
		return
	var flock := preload("res://scripts/world/animals.gd").new()
	yard.add_child(flock)
	flock.add(kind, Vector3(0.0, 0.0, 3.0), "stay", {"size": 1.9, "yaw": 0.9, "clips": ["idle"]})
	flock.ready_up()
	stage.look(Vector3(0.3, 1.25, 6.6), Vector3(0.0, 0.62, 3.0), 36.0)


func _hudhud() -> void:
	_bird("hudhud")


func _doel() -> void:
	_bird("doel")


func _egret() -> void:
	_bird("egret")


func _thing(kind: String, size_: float, eye: float) -> void:
	var yard := Yard.build(stage)
	stage.add_village(kind, Vector3(0.0, 0.02, 2.6), size_, 0.35, yard)
	stage.look(Vector3(0.2, eye + 0.55, 6.8), Vector3(0.0, eye, 2.6), 38.0)


func _throne() -> void:
	_thing("throne", 0.52, 0.95)


func _roll() -> void:
	_thing("letter_roll", 2.6, 0.35)


func _termite() -> void:
	_thing("termite", 2.3, 0.4)


func _ant() -> void:
	_small("ant", 1.5, 0.45)


func _butterfly() -> void:
	_small("butterfly", 5.0, 1.0)


## A small creature of the game, large, from the side.
func _small(kind: String, size: float, high: float) -> void:
	var yard := Yard.build(stage)
	var flock := preload("res://scripts/world/animals.gd").new()
	yard.add_child(flock)
	if kind == "butterfly":
		var here: Array[Vector3] = [Vector3(0.0, high, 3.0), Vector3(0.02, high, 3.0)]
		flock.add(kind, here[0], "flit", {"size": size, "tint": Color("FFD25A"), "flowers": here})
	else:
		flock.add(kind, Vector3(0.0, 0.0, 3.0), "stay", {"size": size, "yaw": 0.9, "clips": ["idle"]})
	flock.ready_up()
	if kind == "butterfly":                # (from above: there its wings are seen)
		stage.look(Vector3(0.6, 4.3, 5.0), Vector3(0.0, high + 0.55, 3.0), 36.0)
		return
	stage.look(Vector3(0.3, 1.25, 6.6), Vector3(0.0, high + 0.2, 3.0), 36.0)


## A quiet evening before the village's mosque (level 1.22: whom we worship).
func _mosque() -> void:
	Yard.build(stage)
	stage.call("set_mood", "evening")
	stage.add_village("mosque", Vector3(0.0, 0.0, -1.0), 0.80, 0.0)
	stage.add_village("crescent", Vector3(2.9, 4.5, -2.0), 0.8, 0.0)
	stage.look(Vector3(0.3, 2.4, 12.0), Vector3(0.0, 2.3, 0.0), 38.0)


func _box() -> void:
	_thing("gift_chest", 1.7, 0.6)


func _duck() -> void:
	_bird("duck")


func _rooster() -> void:
	_bird("rooster")


func _tree() -> void:
	var yard := Yard.build(stage)
	stage.add_nature("mango", Vector3(0.0, 0.0, 3.0), 1.15, 0.4, yard).set_meta("moves", true)
	stage.look(Vector3(0.0, 2.2, 11.6), Vector3(0.0, 2.35, 0.0), 40.0)


func _pond() -> void:
	Pond.build(stage)
	stage.look(Vector3(3.6, 6.2, 9.4), Vector3(1.6, 0.0, -1.6), 40.0)


func _ants(count: int) -> Node3D:
	var ants := AntWorld.new()
	ants.kind = "valley"
	stage.world.add_child(ants)
	ants.fill(stage, count)
	return ants


func _nest() -> void:
	var ants := _ants(0)
	var d: Vector3 = ants.door
	stage.look(d + Vector3(-0.4, 1.1, 5.0), d + Vector3(0.55, 0.42, 0.0), 40.0)


func _safe() -> void:
	var ants := _ants(0)
	var d: Vector3 = ants.door
	for one: Array in [[-0.2, 1.1, PI - 0.1], [-1.4, 2.0, PI * 0.80], [0.6, 2.4, PI * 1.08], [-0.6, 3.1, PI * 0.92]]:
		ants.add_ant(d + Vector3(one[0], 0.0, one[1]), 1.0, one[2], "look")
	stage.look(d + Vector3(-1.7, 1.9, 5.6), d + Vector3(-0.1, 0.35, 0.6), 40.0)


func _play() -> void:
	var ants := _ants(0)
	var c := Vector3(1.5, 0.0, 0.9)
	for k in 5:
		var a := TAU * k / 5.0 + 0.5
		ants.add_ant(c + Vector3(cos(a) * 1.35, 0.0, sin(a) * 1.0), 1.05, atan2(-cos(a), -sin(a)), "cheer")
	var ball := MeshInstance3D.new()
	var round_ := SphereMesh.new()
	round_.radius = 0.42
	round_.height = 0.84
	ball.mesh = round_
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("F2553D")
	red.roughness = 0.5
	ball.material_override = red
	ball.position = ants.on_ground(c.x, c.z) + Vector3(0.0, 0.42, 0.0)
	ants.add_child(ball)
	stage.look(c + Vector3(0.2, 2.6, 5.0), c + Vector3(0.0, 0.45, 0.0), 40.0)


func _food() -> void:
	var ants := _ants(0)
	var c := Vector3(1.5, 0.0, 0.7)
	for one: Array in [[0.0, 0.3, 1.25], [-1.4, -0.7, 1.35], [1.5, -0.9, 1.2]]:
		ants.add_ant(c + Vector3(one[0], 0.0, one[1]), 1.15, one[2], "hold", true)
	stage.look(c + Vector3(0.3, 1.5, 4.8), c + Vector3(0.1, 0.55, 0.0), 40.0)


## The yard with a row of ants on the ground (much larger than true, so that they are seen).
func _with_child(clip: String, at: Vector3, turn: float, run_away: bool) -> void:
	var yard := Yard.build(stage)
	stage.add_hero(at, turn, [clip] as Array[String], 1.35)
	for k in 5:
		var x := -0.7 + 0.62 * k
		var ant: Dictionary = yard.life.call("add", "ant", Vector3(x, 0.0, 6.0 + (0.16 * (k % 2) if not run_away else 0.30 * sin(k * 2.0))), "stay", {"size": 0.62, "yaw": (PI * 0.5 if not run_away else PI * 0.5 + 0.8 * sin(k * 1.7)), "clips": ["walk"], "first": "walk", "far": false})
		ant["wait"] = 60.0
	if clip == "Squat":
		stage.look(Vector3(0.0, 1.9, 10.2), Vector3(-0.2, 0.75, 4.6), 36.0)
	else:
		stage.look(Vector3(0.3, 2.4, 11.4), Vector3(0.2, 1.12, 4.6), 38.0)


func _careful() -> void:
	_with_child("Squat", Vector3(-1.6, 0.0, 5.1), 0.9, false)


func _hurt() -> void:
	_with_child("Jump_Idle", Vector3(0.45, 0.62, 5.8), 0.3, true)


func _scare() -> void:
	_with_child("Celebrate", Vector3(-1.35, 0.0, 5.7), 1.1, true)


func _walk() -> void:
	var ants := _ants(0)
	for k in 6:
		ants.add_ant(Vector3(-2.4 + 1.05 * k, 0.0, 1.0 + 0.25 * sin(k * 1.9)), 1.0, PI * 0.5, "walk", k % 2 == 1)
	stage.look(Vector3(0.0, 2.2, 6.6), Vector3(0.0, 0.5, 0.4), 40.0)


func _call() -> void:
	var ants := _ants(0)
	var c := Vector3(2.4, 0.0, -1.2)
	ants.add_ant(c, 1.35, -0.7, "cheer")
	for one: Array in [[-1.5, 1.4], [-0.3, 2.0], [1.2, 1.7]]:
		ants.add_ant(c + Vector3(one[0], 0.0, one[1]), 0.95, atan2(-one[0], -one[1]), "look")
	stage.look(c + Vector3(-0.5, 1.8, 4.9), c + Vector3(-0.1, 0.6, 0.0), 40.0)


func _child(clip: String, at: Vector3, turn: float) -> Node3D:
	var yard := Yard.build(stage)
	stage.add_hero(at, turn, [clip] as Array[String], 1.35)
	stage.look(Vector3(0.3, 2.3, 11.2), Vector3(0.2, 1.10, 4.6), 38.0)
	return yard


func _thanks() -> void:
	_child("Celebrate", Vector3(-0.8, 0.0, 5.4), 0.4)
	_basket()


func _forget() -> void:
	_child("Walk", Vector3(-1.2, 0.0, 4.2), -2.2)
	_basket()


func _waste() -> void:
	_child("Jump_Idle", Vector3(-0.9, 0.35, 5.0), 0.4)
	for k in 9:
		stage.add_village("fruit_mango", Vector3(-0.2 + 1.9 * sin(k * 2.4) * 0.6, 0.02, 6.2 + 0.7 * cos(k * 1.7)), 1.5, k * 1.3).rotation.z = 0.7 * sin(k * 3.0)


func _help() -> void:
	var yard := _child("SquatPoint", Vector3(-1.5, 0.0, 5.2), 1.0)
	stage.add_village("big_leaf", Vector3(0.7, 0.02, 5.4), 0.62, 0.3)
	for k in 3:
		var ant: Dictionary = yard.life.call("add", "ant", Vector3(0.0 + 0.62 * k, 0.0, 6.3), "stay", {"size": 0.62, "yaw": PI * 0.5, "clips": ["walk"], "first": "walk", "far": false})
		ant["wait"] = 60.0
	stage.look(Vector3(0.0, 1.9, 10.2), Vector3(-0.2, 0.75, 4.6), 36.0)


func _leave() -> void:
	var yard := _child("Walk", Vector3(-1.5, 0.0, 4.2), -2.3)
	stage.add_village("big_leaf", Vector3(0.9, 0.02, 5.6), 0.62, 0.3)
	for k in 3:
		var ant: Dictionary = yard.life.call("add", "ant", Vector3(0.2 + 0.62 * k, 0.0, 6.4), "stay", {"size": 0.62, "yaw": PI + 0.3 * k, "clips": ["look"], "first": "look", "far": false})
		ant["wait"] = 60.0


func _basket() -> void:
	stage.add_village("fruit_basket", Vector3(1.0, 0.0, 6.0), 1.5)
	for k in 9:
		stage.add_village("fruit_mango", Vector3(1.0 + 0.62 * sin(k * 2.4), 0.98 + 0.10 * (k % 3), 6.0 + 0.5 * cos(k * 1.9)), 1.5, k * 1.3)
