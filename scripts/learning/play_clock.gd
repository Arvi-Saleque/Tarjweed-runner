extends Node
## PlayClock - counts the time a child really plays (PlayLog, and through it PlayTime) while the screen it is a child of is open. Not counted: a paused game, an app in the background, a sleeping phone, the
## pages of the grown-ups, loading (PlayLog takes a quarter of a second from one frame at most) and a child that has touched nothing for a while. Whoever listens is not idle: while a voice speaks the
## waiting time stands still, and a story may be watched longer without a touch.

const PlayLog = preload("res://scripts/learning/play_log.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const PlayTime = preload("res://scripts/story/play_time.gd")

## Learning (levels, games, the little adventure), or play all the same (runs outside a level, maps, the village).
var learning: bool = true
## Told by the screen: does it count now? (Home does not while a grown-up's page lies over it.)
var counts: Callable
## Told by the screen: seconds without a touch until nobody seems to be there.
var patience: Callable
var _idle: float = 0.0
var _away: bool = false
var _look: float = 0.0


func _init(is_learning: bool = true) -> void:
	learning = is_learning


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_away = true
			PlayLog.flush()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_away = false


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventScreenDrag or event is InputEventKey \
			or (event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask != 0):
		_idle = 0.0


func _process(delta: float) -> void:
	if _away or counts.is_valid() and not counts.call():
		return
	GraphicsSettings.watch(delta)
	if not (ListenManager.doel_voice_left() > 0.0 or ListenManager.is_letter_playing()):
		_idle += delta
	if _idle < (float(patience.call()) if patience.is_valid() else PlayLog.IDLE_AFTER):
		PlayLog.tick(delta, learning)
	_look -= delta
	if _look <= 0.0:
		_look = 1.0
		if PlayTime.wants_word() and ListenManager.doel_voice_left() <= 0.0 and not ListenManager.is_letter_playing():
			PlayTime.word_was_said()
			var note: CanvasLayer = load("res://scripts/ui/time_note.gd").new()
			get_tree().root.add_child(note)


func _exit_tree() -> void:
	PlayLog.flush()
