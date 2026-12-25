extends Node
## PlayClock - counts the time a child really plays (PlayLog) while the screen it is
## a child of is open. A paused game, an app in the background and a child that has
## touched nothing for a while (PlayLog.IDLE_AFTER) do not count.

const PlayLog = preload("res://scripts/learning/play_log.gd")

var _idle: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventKey \
			or (event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask != 0):
		_idle = 0.0


func _process(delta: float) -> void:
	_idle += delta
	if _idle < PlayLog.IDLE_AFTER:
		PlayLog.tick(delta)


func _exit_tree() -> void:
	PlayLog.flush()
