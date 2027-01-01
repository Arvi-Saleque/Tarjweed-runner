extends Node
## Listens as a child would (docs/VOICE-AND-HELP.md): looks in every frame at the REAL players, what is playing and how far, and at the game on the screen. It asks no code of ours whether all is well, so the old
## game and the new one are judged alike. What it notes: rows [time, level, step, round, kind, what]. Kinds that are faults:
##   overlap      two voices at once                                    cut          a line stopped before its end, and no finger asked for it
##   stale        the letter of a question that is answered already, again within 5 s        too_close    two different letters less than 0.25 s apart
##   help_talk    help offered while somebody speaks, or less than 3 s after              help_work    help offered less than 3 s after the child did something
##   shown        the way was shown, and nobody pressed the button       early        an answer counted before the question was heard
## Kinds that are only told: line, letter, answer, miss, round, step, help, asked.

const ListenBus := ["DoelVoice", "LetterVoice"]
const FAULTS := ["overlap", "cut", "stale", "too_close", "help_talk", "help_work", "shown", "early"]
var rows: Array = []
var level := ""
var step := ""
var game: Variant = null
var t := 0.0
var _was: Dictionary = {}               # player name -> {"on", "stream", "at", "len", "from", "id"}
var _over_since := -1.0
var _speech_end := -100.0               # when the last voice ended
var _letter_end := [-100.0, ""]
var _touch_at := -100.0                 # the child did something (told by the test's hand)
var _wish_at := -100.0                  # it wanted silence: replay, help, skip, leaving
var _help_was := false
var _point_was := false
var _round := -1
var _locked := false
var _misses := 0
var _heard_in_round: Dictionary = {}    # letter -> time it began
var _answered := ""                     # the right one of the question that is over
var _answered_at := -100.0
var _hinted_ok := false
var _round_at := -100.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 1000


func note(kind: String, what: String) -> void:
	rows.append([snappedf(t, 0.01), level, step, _round, kind, what])


func touched() -> void:
	_touch_at = t


## The child pressed something that may silence what is said ("help" also allows the way to be shown).
func wished(what: String) -> void:
	_wish_at = t
	_touch_at = t
	_hinted_ok = _hinted_ok or what == "help"
	note("asked", what)


func _players() -> Array:
	var out: Array = []
	var doel := get_tree().root.get_node_or_null("DoelVoice")
	if doel:
		out.append(doel)
	out.append(ListenManager.get_node("LetterVoice"))
	if is_instance_valid(game):
		for one in (game as Node).find_children("*", "AudioStreamPlayer", true, false):
			if (one as AudioStreamPlayer).bus in [AudioManager.BUS_VOICE, AudioManager.BUS_DOEL]:
				out.append(one)
	return out


func _process(delta: float) -> void:
	t += delta
	_look()
	_listen(delta)


func _listen(delta: float) -> void:
	var speaking: Array[String] = []
	for p: AudioStreamPlayer in _players():
		var key := str(p.name)
		var was: Dictionary = _was.get(key, {"on": false})
		var on: bool = p.playing and p.stream != null
		var at := p.get_playback_position() if on else 0.0
		var new_: bool = on and (not was["on"] or was["stream"] != p.stream or at < float(was["at"]) - 0.05)
		if was["on"] and (not on or new_):
			var heard := maxf(float(was["at"]), t - float(was["from"]))      # (the place the player tells lags behind)
			_speech_end = t
			if key == "LetterVoice":
				_letter_end = [t, was["id"]]
			if heard < float(was["len"]) - 0.2 - delta * 1.5 and t - _wish_at > 0.6 and ListenManager.get("speech") != null and float(ListenManager.get("speech").call("since_hushed")) < 0.3 + delta * 1.5 and t - _touch_at < 0.7 + delta * 1.5:
				note("hushed", "%s after %.1f of %.1f s, by a touch" % [was["id"], heard, was["len"]])      # (told by the game: the finger wanted to go on)
			elif heard < float(was["len"]) - 0.2 - delta * 1.5 and t - _wish_at > 0.6:
				note("cut", "%s after %.1f of %.1f s%s" % [was["id"], heard, was["len"], " by " + _id(p.stream) if on else ""])
		if new_:
			var id := _id(p.stream)
			note("letter" if key == "LetterVoice" else "line", id)
			if key == "LetterVoice":
				if _answered == id and _asks_now() != id and t - _answered_at < 5.0 and _heard_in_round.has(id) and t - float(_heard_in_round[id]) < 8.0 and t - _wish_at > 1.0:
					note("stale", "%s again %.1f s after it was found" % [id, t - _answered_at])
				if _letter_end[1] != id and t - float(_letter_end[0]) < 0.25 and not str(_letter_end[1]).is_empty():
					note("too_close", "%s then %s, %.2f s apart" % [_letter_end[1], id, t - float(_letter_end[0])])
				_heard_in_round[id] = t
			_was[key] = {"on": true, "stream": p.stream, "at": at, "len": p.stream.get_length(), "from": t, "id": id}
		elif on:
			was["at"] = at
		else:
			_was[key] = {"on": false}
		if on:
			speaking.append(_id(p.stream))
	if speaking.size() > 1:
		if _over_since < 0.0:
			_over_since = t
		elif _over_since < 1e8 and t - _over_since > 0.12:
			note("overlap", " + ".join(speaking))
			_over_since = 1e9
	else:
		_over_since = -1.0
	if not speaking.is_empty():
		_speech_end = t


## The letter that is asked now ("" while the last question is still being closed).
func _asks_now() -> String:
	return str((game.get("_current") as Dictionary).get("correct", "")) if is_instance_valid(game) and game.get("_current") is Dictionary and game.get("_round_locked") != true else ""


func _id(stream: AudioStream) -> String:
	return stream.resource_path.get_file().get_basename() if stream else "?"


func _look() -> void:
	if not is_instance_valid(game) or not (game as Node).is_inside_tree() or game.get("_round") == null:
		return
	var doel: Variant = game.get("_doel")
	var round_ := int(game.get("_round"))
	var now: Dictionary = game.get("_current") if game.get("_current") is Dictionary else {}
	if round_ != _round:
		_round = round_
		_heard_in_round = {}
		_locked = false
		_misses = 0
		_hinted_ok = false
		_round_at = t
		note("round", str(now.get("correct", "")))
	var misses := int(game.get("_round_misses"))
	if misses > _misses:
		note("miss", str(misses))
	_misses = misses
	var locked: bool = game.get("_round_locked") == true
	if locked and not _locked and t - _round_at > 0.3:      # (some lock while the things of the round are being laid)
		_answered = str(now.get("correct", ""))
		_answered_at = t
		note("answer", _answered)
		_judge_early(now)
	_locked = locked
	if doel is Node and is_instance_valid(doel):
		var button: Variant = doel.get("_help")
		var help: bool = button is Control and (button as Control).visible and doel.get("help_asks") != false      # (help_asks: the new Doel says when she really asks aloud)
		if help and not _help_was:
			note("help", "%.1f s after the last word, %.1f s after the last touch" % [t - _speech_end, t - _touch_at])
			if t - _speech_end < 3.0:
				note("help_talk", "%.1f s after the last word" % (t - _speech_end))
			elif t - _touch_at < 3.0:
				note("help_work", "%.1f s after the last touch" % (t - _touch_at))
		_help_was = help
		var points: bool = doel.get("_pointing") == true
		if points and not _point_was and not _hinted_ok:
			note("shown", "after %d misses" % misses)
		_point_was = points


## Was what was asked heard at all? (Only where a letter or a line of its own asks.)
func _judge_early(now: Dictionary) -> void:
	if game.get("assessment") == true and game.get_script().resource_path.ends_with("learning_check.gd"):
		return
	var asked := ""
	if game.get("_dot_ask") is Array and not (game.get("_dot_ask") as Array).is_empty():
		asked = str(game.get("_dot_ask")[0])
	elif game.get("asks") is Dictionary and (game.get("asks") as Dictionary).has(now.get("correct", "")):
		asked = str(game.get("asks")[now["correct"]])
	if asked.is_empty() or not preload("res://scripts/learning/voice_lines.gd").has_audio(asked):
		return
	var began := false
	for i in range(rows.size() - 1, -1, -1):
		if rows[i][4] == "round" and rows[i][3] == _round:
			break
		began = began or rows[i][4] == "line" and rows[i][5] == asked
	if not began:
		note("early", "the question %s was not heard" % asked)
