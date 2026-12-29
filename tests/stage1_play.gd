extends Node
## The levels of stage 1 as the child has them, inside the whole game:
##   godot --path . res://tests/stage1_play.tscn -- --stage1
## S1_BOT=1: a bot plays them all (S1_FROM=s1_l02 begins there, S1_ONLY=1 stops after that one), without the runs
## (S1_HOME=1: from the home screen, with the real runs and "চলো" between the levels), and prints what was won.
## S1_OPEN=1 (without the bot): every level is open from the start.
## S1_OUT=<folder>: a picture every S1_EVERY seconds.

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const Tutorial = preload("res://scripts/learning/tutorial.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const MissionSession = preload("res://scripts/learning/mission_session.gd")
const MissionScreen = preload("res://scripts/learning/mission_screen.gd")
const Bot = preload("res://tests/stage1_bot.gd")


func _ready() -> void:
	preload("res://scripts/story/play_time.gd").set_limit_minutes(0)      # (the clock of a test runs fast: no goodbye in the middle)
	if not HeroProfile.is_created():
		HeroProfile.save_profile("bd_salwar", 0, "")
	if not OS.has_environment("S1_BOT"):
		if OS.has_environment("S1_OPEN") and not Journey.is_unlocked("s1_l17"):
			for level: Dictionary in Curriculum.STAGE1.slice(0, -1):
				Journey.complete(Curriculum.mission(str(level["id"])), 3)
		get_tree().change_scene_to_file.call_deferred(ProjectSettings.get_setting("application/run/main_scene"))
		return
	Tutorial.mark("home")
	for tour in ["mission", "run", "map"]:
		Tutorial.mark(tour)
	var bot := Bot.new()
	bot.name = "Stage1Bot"
	get_tree().root.add_child.call_deferred(bot)
