extends Node
## Records the living home screen: car, then boat, then bike (for the PR
## video). Run with --write-movie; quits by itself.

const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")


func _ready() -> void:
	AdventureMode.set_mode(AdventureMode.CAR)
	var home := Control.new()
	home.set_script(load("res://scripts/ui/home_hub.gd"))
	get_tree().root.add_child.call_deferred(home)
	await get_tree().create_timer(4.0).timeout
	home.call("_pick_mode", AdventureMode.BOAT)
	await get_tree().create_timer(4.0).timeout
	home.call("_pick_mode", AdventureMode.BIKE)
	await get_tree().create_timer(3.5).timeout
	AdventureMode.set_mode(AdventureMode.RUNNER)
	get_tree().quit(0)
