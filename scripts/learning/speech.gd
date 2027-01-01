extends Node
## Speech - one voice at a time (docs/VOICE-AND-HELP.md). Doel, the letters in the teacher's voice, the people of the stories: whoever wants to speak while somebody speaks waits until that one has ended, and then
## a breath. Nothing is cut but by the child's own finger (hear it again, go on, leave).
##
## It is no list that grows: of the letters only the newest waits, a new line of Doel's (say) takes the place of those of hers that wait, say_next stands behind them. When a question is over, what waits for it is
## forgotten (over), and its letter is not said again when it was heard a moment ago (found).
##
## It stands under ListenManager ("Speech"); DoelHelper, ListenManager.play_letter_sound and MiniGame go through it, so the games need not know it. Who plays a voice in a player of its own tells it (also).

signal letter_began(id: String)
signal line_began(id: String)

const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
## Breath after a voice: letter and letter, letter and line, line and letter, line and line.
const BREATH := {"letterletter": 0.32, "letterline": 0.18, "lineletter": 0.2, "lineline": 0.08}
## The letter that was found is not said again when it was heard so short a time ago.
const JUST_HEARD := 8.0

var _waiting: Array[Dictionary] = []      # {"who": "line"|"letter", "id", "owner": WeakRef or null, "play": Callable, "ready": Callable, "paused"}
var _others: Array = []                   # players of their own (Arabic words, the Qaida's rows)
var _clock := 0.0
var _last := ["", -100.0]                 # [who, when it was last heard]
var _heard := {}                          # letter -> when it began
var _found := ["", -100.0]                # the letter that was found last, and when
## When the child's finger last made somebody stop (it wanted to go on, or to hear it again).
var hushed_at := -100.0
var _finger_at := -100.0
## Tests: every request and what became of it, [time, what, who, id].
var book: Array = []
var write := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = -100


func _note(what: String, who: String, id: String) -> void:
	if write:
		book.append([_clock, what, who, id])


func also(player: AudioStreamPlayer) -> void:
	_others.append(weakref(player))


func _letters_player() -> AudioStreamPlayer:
	return get_parent().get("_voice_player")


## Somebody is heard now.
func is_on() -> bool:
	if VoiceLines.is_playing() or _letters_player().playing:
		return true
	for one: WeakRef in _others:
		var p: Variant = one.get_ref()
		if p is AudioStreamPlayer and (p as AudioStreamPlayer).playing:
			return true
	return false


## Somebody is heard, or waits to be.
func is_busy() -> bool:
	return is_on() or not _waiting.is_empty()


func waits(owner_: Object = null) -> bool:
	return _waiting.any(func(one: Dictionary) -> bool: return owner_ == null or _is_of(one, owner_))


func letter_waits() -> bool:
	return _waiting.any(func(one: Dictionary) -> bool: return one["who"] == "letter")


func _is_of(one: Dictionary, owner_: Object) -> bool:
	return one["owner"] is WeakRef and (one["owner"] as WeakRef).get_ref() == owner_


## Seconds until all that is heard and all that waits is over (0: quiet).
func seconds_left() -> float:
	var sum := 0.0
	for p: Variant in [get_tree().root.get_node_or_null("DoelVoice"), _letters_player()] + _others.map(func(one: WeakRef) -> Variant: return one.get_ref()):
		if p is AudioStreamPlayer and (p as AudioStreamPlayer).playing and (p as AudioStreamPlayer).stream != null:
			sum = maxf(sum, (p as AudioStreamPlayer).stream.get_length() - (p as AudioStreamPlayer).get_playback_position())
	sum = maxf(sum, VoiceLines.quiet_left())
	var who := str(_last[0])
	for one in _waiting:
		sum += float(BREATH.get(who + str(one["who"]), 0.1)) + (_letter_length(one["id"]) if one["who"] == "letter" else VoiceLines.length(one["id"]))
		who = one["who"]
	return clampf(sum, 0.0, 20.0)


func _letter_length(id: String) -> float:
	var stream: AudioStream = get_parent().call("letter_stream", id)
	return stream.get_length() if stream else 0.0


# Wishes -------------------------------------------------------------------------------------------------------------------------

## A letter. `now`: the child touched it to hear it (an album, a page): what is said then gives way.
func letter(id: String, now: bool = false) -> void:
	_note("asked", "letter", id)
	if not now and _found[0] == id and _clock - float(_found[1]) < JUST_HEARD and _clock - float(_heard.get(id, -100.0)) < JUST_HEARD:
		_note("left out", "letter", id)           # (it was heard, it was found: the next one comes)
		return
	_forget(func(one: Dictionary) -> bool: return one["who"] == "letter")
	if now:
		if VoiceLines.is_playing():
			VoiceLines.stop()
		_begin_letter(id)
		return
	_want({"who": "letter", "id": id, "owner": null, "play": _begin_letter.bind(id), "ready": Callable(), "paused": get_tree().paused})


## A line. `play` begins it. `behind`: after the lines of this owner that wait already, else in their place. `ready`: more that has to be so before it begins.
func line(owner_: Object, id: String, play: Callable, behind: bool = false, ready: Callable = Callable()) -> void:
	_note("asked", "line", id)
	if not behind and owner_:
		_forget(func(one: Dictionary) -> bool: return _is_of(one, owner_))
	_want({"who": "line", "id": id, "owner": weakref(owner_) if owner_ else null, "play": _begin_line.bind(id, play), "ready": ready, "paused": get_tree().paused})


func _want(one: Dictionary) -> void:
	_waiting.append(one)
	if _waiting.size() == 1:
		_go_on()


## The child's finger wants to go on: whoever speaks stops, what waits is forgotten.
func hush() -> void:
	hushed_at = _clock
	clear()
	VoiceLines.stop()
	get_parent().call("_stop_voice")


## So long ago (seconds) a finger touched the screen or left it: what ends then ends because the child wants it.
func since_finger() -> float:
	return _clock - _finger_at


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT or event is InputEventKey and (event as InputEventKey).pressed:
		_finger_at = _clock


func now() -> float:
	return _clock


## So long ago (seconds) a finger made somebody stop.
func since_hushed() -> float:
	return _clock - hushed_at


## This owner has nothing more to say (it is gone, or something else is on now).
func drop(owner_: Object) -> void:
	_forget(func(one: Dictionary) -> bool: return _is_of(one, owner_))


## A question is over: what waits for it is not said any more. `letter_id`: the letter that was found.
func over(owner_: Object, letter_id: String = "") -> void:
	_forget(func(one: Dictionary) -> bool: return one["who"] == "letter" or _is_of(one, owner_))
	_found = [str(get_parent().call("sound_id", letter_id)), _clock]      # (one face of a letter was found: its name is the letter's)


## The next question stands there.
func next_question() -> void:
	_found = ["", -100.0]


## All that waits is forgotten (leaving, or a finger that wants to hear something else).
func clear() -> void:
	_forget(func(_one: Dictionary) -> bool: return true)


func drop_letters() -> void:
	_forget(func(one: Dictionary) -> bool: return one["who"] == "letter")


func _forget(which: Callable) -> void:
	for one in _waiting:
		if which.call(one):
			_note("forgotten", one["who"], one["id"])
	_waiting = _waiting.filter(func(one: Dictionary) -> bool: return not which.call(one))


# One after the other ------------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_clock += delta
	if _letters_player().playing:
		_last = ["letter", _clock]
	elif is_on():
		_last = ["line", _clock]
	_go_on()


func _go_on() -> void:
	while not _waiting.is_empty():
		var one: Dictionary = _waiting[0]
		if one["owner"] is WeakRef:
			var owner_: Variant = (one["owner"] as WeakRef).get_ref()
			if owner_ == null or owner_ is Node and ((owner_ as Node).is_queued_for_deletion() or not (owner_ as Node).is_inside_tree()):
				_note("forgotten", one["who"], one["id"])
				_waiting.pop_front()
				continue
		if is_on() or _clock - float(_last[1]) < float(BREATH.get(str(_last[0]) + str(one["who"]), 0.0)) or get_tree().paused and not one["paused"]:
			return
		if (one["ready"] as Callable).is_valid() and not (one["ready"] as Callable).call():
			return
		_waiting.pop_front()
		(one["play"] as Callable).call()
		if is_on():
			_last = [one["who"], _clock]


func _begin_letter(id: String) -> void:
	_note("began", "letter", id)
	_heard[id] = _clock
	get_parent().call("_play_letter", id)
	letter_began.emit(id)


func _begin_line(id: String, play: Callable) -> void:
	_note("began", "line", id)
	play.call()
	line_began.emit(id)


## Goes on when all is said (at most `most` seconds).
func quiet(most: float = 8.0) -> void:
	var until := _clock + most
	while is_inside_tree() and is_busy() and _clock < until:
		await get_tree().process_frame
