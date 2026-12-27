extends "res://scripts/learning/activities/dot_make.gd"
## বুদবুদের নুকতা (level 1.3) - under the water a golden sign with one bare body, and one bubble. Put below it
## is ج, above خ, and taken away again ح: the child finds all three (DotMake), and hears each.

const DeepStage = preload("res://scripts/learning/activities/deep_stage.gd")


func _ready() -> void:
	where = "deep"
	line_more = "bubble_more"
	line_done = "bubble_done"
	super._ready()
	game_title = "বুদবুদের নুকতা"


func _stand(at: Vector3) -> void:
	_board.position = at + Vector3(0.15, 1.86, 0.0)
	var plate := place.call("put", "sign_plate", Vector3(0.0, 0.0, -0.09), 2.35, 0.0, _board) as Node3D
	plate.scale.z = 1.0
	_tray = place.call("put", "step_stone", at + Vector3(0.15, -0.14, 2.1), 1.0, 0.4, place)


## A bubble; the nukta it will be waits inside it.
func _gem() -> Node3D:
	var node := Node3D.new()
	place.add_child(node)
	var dot := place.call("put", "dot_gem", Vector3.ZERO, 0.62, 0.0, node) as Node3D
	dot.name = "Dot"
	var ball := SphereMesh.new()
	ball.radius = 0.26
	ball.height = 0.52
	ball.radial_segments = 24
	ball.rings = 12
	var skin := MeshInstance3D.new()
	skin.mesh = ball
	skin.material_override = place.call("made", DeepStage.BUBBLE)
	skin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(skin)
	return node


func _process(delta: float) -> void:
	super._process(delta)
	if _board:   # everything down here floats a little
		_board.rotation.z = 0.018 * sin(_clock * 0.9)


func _teaches_itself() -> bool:
	return true
