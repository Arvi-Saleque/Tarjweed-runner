extends "res://scripts/learning/isles/isle_tale.gd"
## IsleFinale - the end of an island: the child turns a handle (or pulls a lever, touch by touch), and what it has mended in four levels begins to go, one thing after the other. The
## level is saved before this begins (MissionScreen.SAVE_FIRST); → skips it, and whoever plays the level again sees it again.
## The tale says what the handle does: "crank": {"line", "turns", "act": [act name, from, to]}: the act is told its share after every quarter turn.

const Crank = preload("res://scripts/learning/isles/crank.gd")
var _handle: Control
var _turned := 0
var _told: Dictionary = {}


func _play() -> void:
	_told = (tales[tale] as Dictionary).get("crank", {})
	for act: Array in (tales[tale] as Dictionary).get("starts", []):
		_act(act)
	if not _told.is_empty():
		_doel.set("show_bird", false)
		_doel.call("set_home", Vector2(800, 330))
		_doel.set("bubble_offset", Vector2(-210, -190))
		_doel.call("set_bubble_width", 460.0)
		_doel.call("say", str(_told["line"]), "", 3.0)
		_handle = Crank.new().setup(240.0)
		_handle.position = Vector2(680, 600)
		_root.add_child(_handle)
		_handle.connect("quarter", _on_quarter)
		_can_touch = true
		while _turned < int(_told["turns"]) and not _over and is_inside_tree():
			await get_tree().process_frame
		_can_touch = false
		if _over or not is_inside_tree():
			return
		await _wait(0.6)
		_handle.queue_free()
		_handle = null
		stage.call("act", place.hero, "Celebrate", 1.8)
	var on := str((tales[tale] as Dictionary).get("then", ""))
	if on.is_empty():
		await super._play()
		return
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	for beat: Dictionary in tales[tale]["beats"]:      # (the first half here, the second in the other place)
		if _over or not is_inside_tree():
			return
		if beat.has("view"):
			_look(stage, _view, beat["view"], float(beat.get("glide", 2.2)))
			_view = beat["view"]
		for act: Array in beat.get("do", []):
			_act(act)
		if beat.has("doel"):
			await _say(beat["doel"], float(beat.get("t", 3.0)))
		else:
			await _wait(float(beat.get("t", 3.0)))
	if _over or not is_inside_tree():
		return
	stage.queue_free()
	_props.clear()
	_riders.clear()
	tale = on
	_build()
	move_child(stage, 0)
	await super._play()


func _on_quarter() -> void:
	if _turned >= int(_told["turns"]):
		return
	_turned += 1
	AudioManager.play_ui_sound(AudioManager.ui_click)
	var act: Array = _told["act"]
	_act([act[0], lerpf(act[1], act[2], float(_turned) / int(_told["turns"])), 0.45])


## (For the bot of the tests.)
func touch_here() -> Vector2:
	return _handle.position + _handle.size * 0.5 if is_instance_valid(_handle) else Vector2(800, 450)


func _try_touch(at: Vector2) -> void:
	if is_instance_valid(_handle):
		_handle.emit_signal("quarter")
	else:
		super._try_touch(at)
