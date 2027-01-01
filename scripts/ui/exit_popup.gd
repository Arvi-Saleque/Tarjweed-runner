extends "res://scripts/ui/kit/popup.gd"
## ExitPopup - "খেলা থেকে বের হবে?": so that no child leaves by mistake. The
## child's own hero waves, Doel sits on the frame. Staying is the easy way:
## green, the ✕, a tap outside and the phone's Back all go back to the game.

const HERO_BOX := Vector2(900, 700)


func _init() -> void:
	box = Vector2(960, 560)
	name = "ExitPopup"


func _fill() -> void:
	# One small 3D picture for both: the hero in the panel, Doel on its edge.
	var view: Control = Kit.Portrait.new().setup(HERO_BOX, false, true)
	view.position = Vector2(20, box.y - 19 - HERO_BOX.y)
	panel.add_child(view)
	var stage: Control = view.get("stage")
	var cam: Camera3D = stage.get("camera")
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.0
	cam.position = Vector3(0, 0, 6)
	cam.rotation = Vector3.ZERO
	_stand(view, stage)

	var ask := Kit.label("খেলা থেকে\nবের হবে?", 86)
	ask.add_theme_constant_override("line_spacing", -62)
	ask.position = Vector2(404, 62)
	ask.size = Vector2(500, 250)
	panel.add_child(ask)
	var stay: Button = Kit.PillButton.new().setup("খেলতে থাকি", "green", Vector2(276, 116), 38, "s_play")
	stay.name = "Stay"
	stay.position = Vector2(388, 368)
	stay.pressed.connect(close)
	panel.add_child(stay)
	KidUI.breathe(stay, 0.03, 1.8)
	var leave: Button = Kit.PillButton.new().setup("বের হই", "red", Vector2(218, 116), 38, "s_leave")
	leave.name = "Leave"
	leave.position = Vector2(688, 368)
	leave.pressed.connect(_leave)
	panel.add_child(leave)


## Where a point of the panel is in the 3D picture (2 units tall).
func _spot(view: Control, at: Vector2) -> Vector3:
	var p := at - view.position
	var unit := 2.0 / HERO_BOX.y
	return Vector3((p.x - HERO_BOX.x * 0.5) * unit, (HERO_BOX.y * 0.5 - p.y) * unit, 0.0)


func _stand(view: Control, stage: Control) -> void:
	var hero: Node3D = stage.call("add_hero", Vector3.ZERO, 0.12, ["Wave", "Idle"] as Array[String], 1.12)
	if hero:
		hero.position = _spot(view, Vector2(228, 800))
	var doel: Node3D = stage.call("add_doel", _spot(view, Vector2(500, 5)), 0.95, -0.9)
	if doel:
		stage.call("play_anim", doel, ["Talk", "Idle"] as Array[String])


func _leave() -> void:
	if _closing:
		return
	_closing = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	SaveManager.save_now()
	# The click is heard, then all is silent before the end: a sound that still plays is not let go by the engine.
	await get_tree().create_timer(0.12).timeout
	for player: Node in get_tree().root.find_children("*", "AudioStreamPlayer", true, false):
		(player as AudioStreamPlayer).stop()
	await get_tree().create_timer(0.08).timeout
	get_tree().quit()
