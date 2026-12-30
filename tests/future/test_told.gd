extends Control
## TEST ONLY: a told part of a stage: it says one line and leads on.

signal finished
signal closed
signal home_requested


func _ready() -> void:
	get_tree().create_timer(0.3).timeout.connect(func() -> void:
		if is_inside_tree():
			finished.emit()
			queue_free())
