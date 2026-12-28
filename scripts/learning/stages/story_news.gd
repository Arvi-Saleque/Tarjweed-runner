extends "res://scripts/learning/stages/story_who.gd"
## StoryNews - the hoopoe comes back with sure news from Saba (level 1.11): Surah an-Naml, ayat 22-23. The bird itself
## is shown, coming over the hills and sitting down on the stone that was empty; no town, no palace, no queen: those
## are only told. That they bowed to the sun is kept for level 1.12.

const NEWS := [["ask111_1", [-1, "সাবা থেকে", true, "name_saba"], [-1, "মেলা থেকে", false, "name_fair"]],
	["ask111_2", [-1, "একজন রানি", true, "name_queen"], [-1, "একজন জেলে", false, "name_fisher"]]]

var _bird: Node3D


func _build() -> void:
	questions = NEWS
	views = LAND.merged({"hills": [Vector3(-2.0, 4.6, 13.0), Vector3(1.5, 5.0, -10.0), 44.0], "stone": [Vector3(1.6, 1.6, 4.6), Vector3(0.0, 0.62, 0.2), 38.0]})
	tale = [["news_1", 4.0], ["news_2", 7.4, "hills", "stone"], ["news_3", 6.4, "stone", "palms"]]
	begins = "news_go"
	super._build()


func _land(stage: Control) -> void:
	super._land(stage)
	stage.call("add_nature", "rock_a", Vector3(0.0, 0.0, 0.2), 0.72, 0.4)
	_bird = stage.call("add_hudhud", Vector3(16.0, 8.0, -26.0), 2.6, PI)


func _told(line: String) -> void:
	if line != "news_2":
		return
	Stage3D.play_anim(_bird, ["Fly"] as Array[String])
	var from := _bird.position
	var to := Vector3(0.0, 0.47, 0.2)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		var next := from.lerp(to, f) + Vector3(-3.0 * sin(PI * f), 1.2 * sin(PI * f), 0.0)
		var way := next - _bird.position
		if way.length() > 0.001:
			_bird.rotation.y = lerp_angle(_bird.rotation.y, atan2(-way.z, way.x), 0.12)
		_bird.position = next, 0.0, 1.0, 4.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fly.tween_callback(func() -> void: Stage3D.play_anim(_bird, ["CrestStay"] as Array[String]))
	fly.tween_property(_bird, "rotation:y", -0.9, 0.5)
