extends Node
## Takes the pictures of the lessons' games for their cards in the maktab (MissionScreen): the place of
## every game with its things, without the frame and without letters.
##   godot --path . --rendering-method gl_compatibility --resolution 1600x900 res://tools/godot/game_cards.tscn
## Run it again when a place changes. Writes T_GameCards.webp, in the order of MissionScreen.ACTIVITIES.

const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
## The part of the 1600x900 board that is shown.
const PART := Rect2(270, 235, 1064, 640)
const PART_MAT := Rect2(480, 285, 960, 576)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	GraphicsSettings.set_level("high")
	HeroProfile.save_profile("bd_salwar", 0, "আয়েশা")
	MaktabStage.ways_in = false
	var found := {}
	for world: String in Curriculum.MISSION_WORLDS:
		for entry: Dictionary in Curriculum.missions_of(world):
			for step in ["practice", "special"]:
				found.get_or_add(str(entry.get(step, "")), entry)
	var one := MissionScreen.GAME_CARD
	var ids: Array = MissionScreen.ACTIVITIES.keys()
	var sheet := Image.create_empty(one.x * MissionScreen.GAME_CARDS_WIDE, one.y * ceili(float(ids.size()) / MissionScreen.GAME_CARDS_WIDE), false, Image.FORMAT_RGB8)
	for i in ids.size():
		var id := str(ids[i])
		Tutorial.mark("game_" + id)
		var game := Control.new()
		game.set_script(load(str(MissionScreen.ACTIVITIES[id])))
		if found.has(id):
			var letters: Array[String] = []
			letters.assign(Curriculum.mission_letters(found[id]))
			game.set("pool_override", letters)
			game.set("word_bank", Curriculum.mission_words(found[id]))
		game.set("mission_mode", true)
		game.set("rounds_total", 5)
		game.set("activity_id", id)
		get_tree().root.add_child(game)
		await get_tree().create_timer(2.4).timeout
		await RenderingServer.frame_post_draw
		for child: Node in game.get("_root").get_children():
			if child.has_method("fill_board"):
				# (The cards of the matching games lie face down on a mat over the place.)
				var over := id in ["memory", "family"]
				var shot: Image = (get_viewport() if over else child.get("viewport")).get_texture().get_image()
				shot.convert(Image.FORMAT_RGB8)
				var k := Vector2(shot.get_size()) / Vector2(1600, 900)
				shot = shot.get_region(Rect2i((PART_MAT if over else PART).position * k, (PART_MAT if over else PART).size * k))
				shot.resize(one.x, one.y, Image.INTERPOLATE_LANCZOS)
				sheet.blit_rect(shot, Rect2i(Vector2i.ZERO, one), Vector2i(i % MissionScreen.GAME_CARDS_WIDE, i / MissionScreen.GAME_CARDS_WIDE) * one)
		game.free()
	sheet.save_webp(MissionScreen.GAME_CARDS, true, 0.86)
	print("game cards: ", ids.size(), " ", sheet.get_size())
	get_tree().quit()
