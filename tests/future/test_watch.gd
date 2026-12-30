extends Control
## TEST ONLY: something to look at. It asks nothing, so it says so, and nothing about it is written down as learned.

signal finished(result: Dictionary)
signal closed
signal home_requested
const TEACHES := "none"
const BREAKS := false


func _ready() -> void:
	get_tree().create_timer(0.3).timeout.connect(func() -> void:
		if is_inside_tree():
			finished.emit({"stars": 0, "mistakes": 0, "rounds": 0})
			queue_free())
