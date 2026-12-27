extends "res://scripts/learning/activities/dot_board.gd"
## নুকতার কারখানা (level 1.17) - a toy-like wooden workshop: on a belt a plate brings a letter with its dots. The child is told
## what is to become of it, and moves, takes away or adds dots; the lever (✓) sends the finished letter on into its
## crate. Only letters that have the very same body are turned into each other. A body with dots that no letter has is
## never spoken: only the finished letter is heard.

const Fair = preload("res://scripts/learning/activities/fair_stage.gd")
## [what comes, what it is to become] - each keeps its body.
const CHANGES := [["06_hha", "05_jim"], ["05_jim", "07_kha"], ["03_ta", "04_tha"], ["13_shin", "12_sin"], ["14_sad", "15_dad"], ["17_zaa", "16_taa"], ["18_ain", "19_ghain"], ["09_dhal", "08_dal"], ["10_ra", "11_zay"], ["02_ba", "03_ta"], ["07_kha", "06_hha"]]
const MANY := 5

var _work: Array = []                  # the changes of this time
var _gears: Array[Node3D] = []
var _lever: Node3D
var _crate: Vector3
var _home := Vector3.ZERO              # where the plate stands to be worked on
var _belt_runs: float = 0.0


func _ready() -> void:
	where = "works"
	# The weakest first, and no body twice.
	var all := CHANGES.duplicate(true)
	all.shuffle()
	all.sort_custom(func(a: Array, b: Array) -> bool: return Mastery.score(a[1]) < Mastery.score(b[1]))
	var bodies: Array[String] = []
	for change: Array in all:
		var body := str((LetterDots.SHAPES[change[1]] as Array)[0])
		if _work.size() < MANY and not bodies.has(body):
			bodies.append(body)
			_work.append(change)
	only = _work.map(func(change: Array) -> String: return str(change[1]))
	super._ready()
	game_title = "নুকতার কারখানা"
	rounds_total = _work.size()


func _place_of(_where: String) -> Array:
	Fair.bare = Rect2(-6.0, -3.0, 12.0, 10.0)
	var fair := Fair.build(stage)
	Fair.bare = Rect2()
	fair.set("view", [Vector3(0.0, 2.65, 10.9), Vector3(0.0, 1.95, 1.4), 40.0])
	return [fair, Vector3(0.35, 0.0, 2.2)]


## No easel: the plate rides on the belt, wheels turn behind it.
func _stand(at: Vector3) -> void:
	place.call("put", "toy_belt", at + Vector3(0.0, 0.0, -0.10), 1.0, 0.0, place)
	place.call("shade", place.get_child(place.get_child_count() - 1), 5.0)
	_board.position.y = 0.64 + 1.26 * SIZE
	_home = _board.position
	place.call("put", "work_plate", Vector3(0.0, 0.0, -0.05), 1.0, 0.0, _board)
	for one: Array in [[-3.0, 1.55, 1.15, "a"], [-4.05, 2.35, 0.85, "b"], [3.75, 1.45, 1.25, "a"]]:
		var gear := place.call("put", "toy_gear", at + Vector3(one[0], one[1], -1.1), one[2], 0.0, place) as Node3D
		gear.set_meta("way", 1.0 if one[3] == "a" else -1.35)
		_gears.append(gear)
	_crate = at + Vector3(3.9, 0.0, 1.35)
	place.call("put", "letter_crate", _crate, 1.05, -0.25, place)
	place.call("shade", place.get_child(place.get_child_count() - 1), 1.6)
	place.call("put", "points_post", at + Vector3(2.65, 0.0, 1.75), 1.8, 0.0, place)
	_lever = place.call("put", "points_handle", at + Vector3(2.65, 0.42, 1.75), 1.25, 0.0, place)
	_lever.rotation.z = 0.45
	_tray = place.call("put", "dot_tray", at + Vector3(-0.1, 0.0, 1.75), SIZE * 0.92, 0.0, place)
	_tray.rotation.x = 0.16
	_tray.position.y += 0.12
	place.call("shade", _tray, 2.2)


func _pick_correct() -> String:
	return str(_work[(_round - 1) % _work.size()][1])


func _make_question(_count: int) -> Dictionary:
	return {"correct": _pick_correct(), "choices": _pool}


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	var from := str(_work[(_round - 1) % _work.size()][0])
	# So many dots as either of the two needs, those of the coming letter in their places.
	var has: int = (Letters3D.parts(_text(from))["dots"] as Array).size()
	var wants: int = (Letters3D.parts(_text(str(question["correct"])))["dots"] as Array).size()
	while _gems.size() > maxi(has, wants):
		var gem: Dictionary = _gems.pop_back()
		(gem["node"] as Node3D).queue_free()
		(gem["button"] as Button).queue_free()
	for i in _gems.size():
		_gems[i]["zone"] = _zone_of(from) if i < has else ""
		(_gems[i]["node"] as Node3D).visible = false
	_settle()
	_retask("নুকতা বদলে বানাও")
	_doel.call("say", "df_make", "", 1.8)
	# It rides in from the left.
	_board.position = _home - Vector3(5.6, 0.0, 0.0)
	_belt_runs = 1.0
	var come := create_tween()
	come.tween_property(_board, "position", _home, 1.0).set_trans(Tween.TRANS_SINE)
	come.tween_callback(func() -> void:
		_belt_runs = 0.0
		for gem in _gems:
			(gem["node"] as Node3D).visible = true
		_settle())


## The lever goes over, the whole letter is heard and rides on into the crate.
func _complete() -> void:
	create_tween().tween_property(_lever, "rotation:z", -0.55, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	super._complete()


func _round_done() -> void:
	_belt_runs = 1.0
	var letter := _whole
	_whole = null
	var go := create_tween()
	if letter:
		letter.reparent(place)
		var from := letter.position
		go.tween_method(func(f: float) -> void:
			letter.position = from.lerp(_crate + Vector3(0.0, 0.4, 0.0), f) + Vector3(0.0, 1.1 * sin(PI * f), 0.0)
			letter.scale = Vector3.ONE * lerpf(1.0, 0.16, f * f), 0.0, 1.0, 0.7).set_trans(Tween.TRANS_SINE)
		go.tween_callback(func() -> void:
			AudioManager.play_coin_sound()
			place.call("sparkle", _crate + Vector3(0.0, 0.9, 0.2), 16)
			letter.queue_free())   # (it is in the crate: letters in a heap would look joined)
	go.tween_property(_board, "position:x", _home.x + 6.4, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.tween_callback(func() -> void:
		_lever.rotation.z = 0.45
		super._round_done())


func _process(delta: float) -> void:
	super._process(delta)
	for gear in _gears:
		gear.rotation.z += delta * (0.25 + 2.4 * _belt_runs) * float(gear.get_meta("way"))
