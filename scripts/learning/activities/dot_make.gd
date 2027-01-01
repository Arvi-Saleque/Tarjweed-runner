extends "res://scripts/learning/activities/dot_board.gd"
## এক শরীর, তিন হরফ (level 1.2) - one bare body on the golden board and three dots. Whatever the child puts
## there is looked at at once: is it a letter, the body becomes that letter and is heard, and its golden
## sign lights up at the board's foot. Nothing is wrong here; the child finds all three by trying.

var line_more: String = "make_more"
var line_done: String = "make_done"
var _found: Array[String] = []
var _signs: Dictionary = {}            # letter -> its sign
var _look_at: float = -1.0             # when what lies on the board is looked at


func _ready() -> void:
	skill = Mastery.SKILL_PRACTICE
	super._ready()
	game_title = "এক শরীর, তিন হরফ"
	rounds_total = pool_override.size()


func _build_scene() -> void:
	super._build_scene()
	_ok.visible = false
	var all: Array[String] = _pool.duplicate()
	all.sort()
	if _hero:
		_hero.position.x -= 0.95
		var eye: Array = place.get("view")   # (a little further off: the signs stand beside the board)
		place.set("view", [(eye[0] as Vector3) + Vector3(-0.35, 0.10, 1.2), (eye[1] as Vector3) + Vector3(-0.35, 0.17, 0.0), eye[2]])
		stage.callv("look", place.get("view"))
	for i in all.size():   # (beside the board, from the top, as the book has them)
		var sign_ := Letters3D.sign(stage, _text(all[i]), 0.74)
		place.add_child(sign_)
		sign_.position = Vector3(_board.position.x - 2.32, (_board.position.y + 0.61 if _hero else 2.52) - 0.94 * i, _board.position.z)
		(sign_.get_node("Letter") as Node3D).visible = false
		_signs[all[i]] = sign_


func _pick_correct() -> String:
	var bare := ""
	for id: String in _signs:   # (the one without dots last: it is what is left when they are taken away)
		if not _found.has(id):
			if _zone_of(id) != "":
				return id
			bare = id
	return bare if not bare.is_empty() else _pool[0]


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _pool}


var _first: String = ""                # the body lies as this letter's


func _start_round(question: Dictionary) -> void:
	if _first.is_empty():
		_first = str(question["correct"])
		super._start_round(question)
		return
	_still = 0.0
	_doel.call("say_next", line_more, "", 3.0)


## Nothing is asked: there is no letter to be said first.
func _say_current() -> void:
	_name_hint.visible = false


func _places(zone: String, count: int) -> Array[Vector3]:
	var now := _current
	_current = {"correct": _first}
	var out := super._places(zone, count)
	_current = now
	return out


func _settle() -> void:
	super._settle()
	if _round > 0 and _doel:
		ListenManager.speech.drop(_doel)   # ("make another one" need not be said any more: it does so already)
	_look_at = _clock + 0.75   # (time enough to add another dot before the letter is called)


func _process(delta: float) -> void:
	super._process(delta)
	if _look_at > 0.0 and _clock >= _look_at and not _round_locked and _drag < 0:
		_look_at = -1.0
		var made := _made()
		if _signs.has(made) and not _found.has(made):
			_find(made)


func _find(id: String) -> void:
	_found.append(id)
	_current["correct"] = id
	_doel.call("hush")
	_answer(id)
	var part := Letters3D.parts(_text(id))
	var first := Letters3D.parts(_text(_first))
	var full := MeshInstance3D.new()
	full.mesh = Letters3D.mesh(_text(id))
	full.material_override = Letters3D.look()
	full.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	full.scale = _body.scale
	full.position = _body.position + ((first["box"] as AABB).get_center() - (part["box"] as AABB).get_center()) * Vector3(_k, _k, 0.0)
	_whole = Node3D.new()
	_whole.add_child(full)
	_board.add_child(_whole)
	_body.visible = false
	for gem in _gems:
		(gem["node"] as Node3D).visible = str(gem["zone"]) == ""
	ListenManager.speech.drop(_doel)       # (what she still wanted to say is not needed any more; what she says now ends)
	ListenManager.play_letter_sound(id)
	place.call("sparkle", _board.position + Vector3(0.0, 0.2, 0.4), 26)
	stage.call("act", _hero, "Celebrate", 1.5)
	var sign_: Node3D = _signs[id]
	var beat := create_tween()
	beat.tween_property(_whole, "scale", Vector3.ONE * 1.10, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	beat.tween_property(_whole, "scale", Vector3.ONE, 0.25)
	beat.tween_interval(0.7)
	beat.tween_callback(func() -> void:
		(sign_.get_node("Letter") as Node3D).visible = true
		place.call("sparkle", sign_.position + Vector3(0.0, 0.0, 0.2), 14))
	beat.tween_property(sign_, "scale", sign_.scale * 1.2, 0.16)
	beat.tween_property(sign_, "scale", sign_.scale, 0.2)
	beat.tween_interval(0.6)
	beat.tween_callback(func() -> void:
		if _found.size() < _signs.size():   # the dots are the child's again
			_whole.queue_free()
			_whole = null
			_body.visible = true
			for gem in _gems:
				(gem["node"] as Node3D).visible = true
		_round_done())


var _told := false


func _finish() -> void:
	if _told:
		super._finish()
		return
	_told = true
	_doel.call("say", line_done, "", 4.4)
	var once := create_tween()
	for round_ in 2:   # the three signs, one after the other: only their dots differ
		for id: String in _signs:
			var sign_: Node3D = _signs[id]
			once.tween_property(sign_, "scale", sign_.scale * 1.16, 0.18)
			once.tween_property(sign_, "scale", sign_.scale, 0.22)
	once.tween_interval(2.4)
	once.tween_callback(_finish)


## Doel shows one that is still missing.
func _give_hint() -> void:
	if _round_locked or _gems.is_empty():
		return
	_round_hinted = true
	_hints_total += 1
	_lay(_pick_correct())
