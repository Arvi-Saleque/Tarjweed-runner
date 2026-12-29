extends Control
## Pictures of single questions of stage 3, as they are now or as they were before Batch 01 (the same murakkab, the same kind).
## godot --path . res://tests/question_shots.tscn -- --stage3      QS_LEVEL=s3_l26 QS_ASK="parts:mk_18_6_2,missing:mk_18_6_1:3" (the last number: which letter, from 0) QS_OUT=<folder> QS_OLD=1 QS_SEED=3
## What is offered is written beside the picture (<name>.txt), the right answer first in the line.

const Curriculum = preload("res://scripts/learning/curriculum.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const GameFrame = preload("res://scripts/learning/premium/game_frame.gd")
const Murakkab = preload("res://scripts/learning/isles/murakkab.gd")

var game: Control
var _asks: Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preload("res://scripts/settings/graphics_settings.gd").set_level("high")
	preload("res://scripts/story/hero_profile.gd").save_profile("bd_salwar", 0, "")
	seed(int(OS.get_environment("QS_SEED")) if OS.has_environment("QS_SEED") else 3)
	var level: Dictionary = Curriculum.mission(OS.get_environment("QS_LEVEL")).duplicate(true)
	GameFrame.level = Curriculum.mission_index(str(level["id"])) + 1
	MissionSession.start(level, [] as Array[String])
	for one in OS.get_environment("QS_ASK").split(","):
		_asks.append(Array(one.split(":")))
	game = (load("res://tests/question_bots_before.gd" if OS.has_environment("QS_OLD") else "res://scripts/learning/isles/mk_check.gd") as GDScript).new()
	game.set("pool_override", Curriculum.mission_letters(level))
	game.set("mission_mode", true)
	game.set("activity_id", "mk_check")
	game.set("frame_title", str(level["title"]))
	var steps: Array[String] = []
	steps.assign(level["steps"])
	game.set("frame_steps", steps)
	game.set("frame_step", "mk_check" if steps.has("mk_check") else "mk_exam_3")
	var told: Dictionary = (level.get("set", {}) as Dictionary).get("mk_check", {"at": "reading"})
	for key: String in ["at", "game_title"]:
		if told.has(key):
			game.set(key, told[key])
	add_child(game)
	game.set("_asked", _asks.map(func(one: Array) -> Array: return [one[0], one[1], int(one[2]) if one.size() > 2 else int(game.call("_spot_for", one[0], one[1]))]))
	game.set("rounds_total", _asks.size())
	_go.call_deferred()


func _go() -> void:
	for i in _asks.size():
		while int(game.get("_round")) < i + 1 or bool(game.get("_round_locked")):
			await get_tree().process_frame
		await get_tree().create_timer(1.6).timeout
		var name_ := "%s_%s_%s_%s" % [OS.get_environment("QS_LEVEL"), _asks[i][0], "-".join(_asks[i].slice(1)), "1_age" if OS.has_environment("QS_OLD") else "2_ekhon"]
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg(OS.get_environment("QS_OUT").path_join(name_ + ".jpg"), 0.86)
		var line: Array[String] = []
		for tile: Control in game.get("_tiles"):
			line.append(str(tile.get_meta("answer")))
		var f := FileAccess.open(OS.get_environment("QS_OUT").path_join(name_ + ".txt"), FileAccess.WRITE)
		f.store_string("right: %s | offered: %s" % [game.call("_answer_now"), " / ".join(line)])
		f.close()
		var right: Control = game.call("_choice_control", "")
		if right:
			right.emit_signal("pressed")
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
