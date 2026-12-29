extends "res://scripts/learning/town/shape_check.gd"
## আরেকবার চেষ্টা - after a check of stage 2 the shapes that were mixed up have been looked at side by side; now one question about each pair, not the one from before: which of the two it is, or the
## other way round (the room of a face, the face of a room). One touch each; then the right one is seen and heard. It counts as found with help: it was shown a moment ago.

## Told by the screen: [{kind, item, taken}, ...]
var errors: Array = []
var right_now := 0


func _ready() -> void:
	super._ready()
	game_title = "আরেকবার চেষ্টা"
	_asked.clear()
	for one: Dictionary in errors:
		_asked.append(another(one))
	_asked.reverse()                       # (what was looked at last is not asked first)
	rounds_total = _asked.size()


static func another(error: Dictionary) -> Array:
	var item: String = error["item"]
	var taken: String = error["taken"]
	var same := ListenManager.base_id(item) == ListenManager.base_id(taken)
	if same and ListenManager.is_connector(item):      # (one letter, another room)
		return ["where" if error["kind"] != "where" else "room", taken if randf() < 0.5 and ListenManager.form_of(taken) != "isolated" else item]
	return ["who", item]


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_round_hinted = true
	if _round == 1:
		_doel.call("say", "mend_try", "", 2.2)


## Beside the right one always the one it was taken for.
func _beside(item: String) -> String:
	for one: Dictionary in errors:
		if one["item"] == item:
			return one["taken"]
		if one["taken"] == item:
			return one["item"]
	return ""


func _on_pick(taken: String, tile: Tile) -> void:
	if _busy or _round_locked:
		return
	_round_locked = true
	var item: String = _asked[_round - 1][1]
	var good := taken == item
	mark(item, good, "" if good else taken, {"where": "place", "who": "name"}.get(_asked[_round - 1][0], ""))
	if good:
		right_now += 1
		AudioManager.play_coin_sound()
		_joy_at(tile.middle())
		stage.call("act", _child3d, "Celebrate", 1.2)
		_doel.call("say", "mend_right", "", 1.8)
	else:
		tile.shake()
		tile.modulate = Color(1, 1, 1, 0.55)
		_doel.call("say", "mend_wrong", "", 2.4)
		for one in _tiles:
			if one.item == item or one.item.is_empty() and str(one.get_meta("form", "")) == ListenManager.form_of(item):
				one.glow = 1.0
				one.queue_redraw()
				one.hop()
	name_it(item)
	var on := create_tween()
	on.tween_interval(2.0 if good else 2.8)
	on.tween_callback(_round_done)


func _finish() -> void:
	SaveManager.save_now()
	finished.emit({"stars": 3, "mistakes": _mistakes, "hints": 0, "rounds": errors.size(), "right": right_now})
	queue_free()
