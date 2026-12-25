extends Node
## ExtremeStack - puts the run's own parts into scenes/game.tscn: the
## director, the bending world, the sound, the HUD and the end screen.

const PARTS := {
	"ExtremeDirector": preload("res://scripts/extreme/extreme_director.gd"),
	"ExtremeBend": preload("res://scripts/extreme/extreme_bend.gd"),
	"ExtremeAudio": preload("res://scripts/extreme/extreme_audio.gd"),
	"ExtremeHUD": preload("res://scripts/extreme/extreme_hud.gd"),
	"ExtremeGameOver": preload("res://scripts/extreme/extreme_game_over.gd"),
}


func _ready() -> void:
	for part: String in PARTS:
		var node: Node = (PARTS[part] as GDScript).new()
		node.name = part
		get_parent().add_child.call_deferred(node)
