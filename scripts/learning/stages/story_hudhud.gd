extends "res://scripts/learning/stages/story_who.gd"
## StoryHudhud - the birds are looked over and one is missing (level 1.10): Surah an-Naml, ayah 20. The same
## quiet land in the morning: birds sit on the stones by the water, and one stone is empty. The words are those of
## the paper for the alim (art_source/alem/sulaiman_notun_kahini.pdf); nobody is in the land, and nothing hints at him.

const MISSING := [["ask110_1", [0, "হুদহুদ", true, "name_hudhud"], [1, "হাঁস", false, "name_duck"], [2, "মোরগ", false, "name_rooster"]]]
const STONES := [Vector3(-3.6, 0.0, -0.7), Vector3(-2.0, 0.0, 0.1), Vector3(-0.35, 0.0, 0.35), Vector3(1.3, 0.0, 0.1), Vector3(2.9, 0.0, -0.6)]


func _build() -> void:
	questions = MISSING
	sheet = "res://assets/premium/ui/play/T_StoryCards3.webp"
	views = LAND.merged({"birds": [Vector3(-3.4, 2.3, 7.4), Vector3(-1.6, 1.2, 0.0), 40.0], "stone": [Vector3(-0.35, 1.55, 4.6), Vector3(-0.35, 0.75, 0.3), 38.0]})
	tale = [["hud_1", 5.0], ["hud_1b", 5.0, "far", "birds", "দোয়েল"], ["hud_2", 4.6, "birds", "stone"]]
	begins = "hud_go"
	super._build()


func _land(stage: Control) -> void:
	super._land(stage)
	var flock := Animals.new()
	stage.world.add_child(flock)
	for i in STONES.size():
		var at: Vector3 = STONES[i]
		stage.call("add_nature", "rock_a", at, 0.62, 1.3 * i)
		if i != 2:   # (the one in the middle has nobody on it)
			var small := i % 2 == 0
			flock.call("add", "sparrow" if small else "egret", at + Vector3(0.0, 0.40, 0.0), "stay", {"size": 2.6 if small else 1.25, "yaw": 0.3 - 0.35 * i, "clips": ["idle", "look", "idle"], "near": 0.0})
	for one: Array in [[-5.4, 0.9, 2.3], [-1.2, 1.5, 2.2], [0.8, 1.7, 2.3], [4.6, 1.0, 2.2], [2.2, 1.6, 2.1]]:
		flock.call("add", "sparrow", Vector3(one[0], 0.0, one[1]), "roam", {"size": one[2]})
	flock.call("ready_up")
