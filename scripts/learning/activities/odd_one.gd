extends "res://scripts/learning/activities/medals.gd"
## কোনটা আলাদা? (levels 1.6 to 1.14) - four baskets, three with the same letter and one with another that looks much
## like it: د د ر د. No name is said: the child must look at the body itself. When it is found, the two come
## close, side by side, and both are heard.

## The letters that are taken for each other: [[one, the other], ...]; each stands alone once.
var pairs: Array = [["10_ra", "08_dal"], ["11_zay", "09_dhal"]]
var where: String = "canal"
var dusk: float = 0.0
var night: float = 0.0
var carrier: String = "bump_basket"
var _rows: Array = []
var _base := Vector3.ZERO


func _ready() -> void:
	game_title = "কোনটা আলাদা?"
	for pair: Array in pairs:
		_rows.append(pair)
		_rows.append([pair[1], pair[0]])
		for id: String in pair:
			asks[id] = "odd_ask"
	_rows.shuffle()
	many = mini(_rows.size(), 4)
	task_find = "কোনটা আলাদা?"
	line_find = ""
	super._ready()


func _make_place() -> void:
	if where == "garden":
		var Garden := preload("res://scripts/learning/activities/garden_stage.gd")
		Garden.bare = Rect2(-5.0, 9.6, 10.4, 5.4)
		place = Garden.build(stage, false, true)
		Garden.bare = Rect2()
		_base = Vector3(0.0, 0.0, 11.4)
	elif where == "yard":
		place = preload("res://scripts/learning/activities/yard_stage.gd").build(stage)
		_base = Vector3(0.0, 0.0, 1.4)
	else:
		var Pond := preload("res://scripts/learning/activities/pond_stage.gd")
		Pond.bare = Rect2(-4.8, 3.5, 10.0, 5.0)
		place = preload("res://scripts/learning/activities/canal_stage.gd").build(stage)
		Pond.bare = Rect2()
		if dusk > 0.0:
			place.call("dusk", dusk)
		if night > 0.0:
			place.call("night", night)
			place.call("send_away", "butterfly")
			lit = true
		_base = Vector3(0.0, 0.20, 5.2)
	place.set("view", [_base + Vector3(0.0, 2.75, 8.2), _base + Vector3(0.0, 1.45, -1.0), 39.0])
	stage.callv("look", place.get("view"))
	_hero = place.call("add_hero", _base + Vector3(-3.75, 0.0, 0.3), 0.70, 1.36)


func _seat() -> void:
	_doel3d = stage.call("add_doel", _base + Vector3(2.75, 0.0, 2.6), 2.2, 2.1)
	place.call("shade", _doel3d, 0.5)
	_doel.call("set_home", Vector2(1370, 600))
	_doel.set("bubble_offset", Vector2(-120, -260))


func _make_question(_count: int) -> Dictionary:
	var row: Array = _rows[(_round - 1) % _rows.size()]
	var all := [row[1], row[1], row[1]]
	all.insert(randi() % 4, row[0])
	return {"correct": row[0], "choices": all}


func _spot(i: int, n: int) -> Transform3D:
	return Transform3D(Basis(), _base + Vector3((0.5 * (n - 1) - i) * 1.62 + 0.05, 0.0, 0.8 - 0.25 * (i % 2)))


func _carry(node: Node3D, i: int, _id: String) -> Node3D:
	place.call("put", carrier, Vector3.ZERO, 1.0, 0.7 * i, node)
	place.call("shade", node, 1.2)
	var on := Node3D.new()
	on.position = Vector3(0.0, 1.30, 0.10)
	on.rotation.x = -0.10
	node.add_child(on)
	return on


func _medal_size() -> float:
	return 1.12


## The odd one and one of the others come forward, right and left, and are heard one after the other.
func _good(i: int) -> void:
	stage.call("act", _hero, "Clap", 1.4)
	var twin := -1
	for k in _marks.size():
		(_marks[k]["button"] as Button).visible = false
		if k != i and twin < 0:
			twin = k
	for k in _marks.size():
		var node: Node3D = _marks[k]["node"]
		if k == i or k == twin:
			var to := _base + Vector3(0.95 if k == i else -0.95, 0.20, 1.9)
			var near := create_tween().set_parallel(true)
			near.tween_property(node, "position", to, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			near.tween_property(node, "scale", Vector3.ONE * 1.0, 0.6)
		else:
			create_tween().tween_property(node, "scale", Vector3.ONE * 0.02, 0.35)
	for k: int in [i, twin]:
		await get_tree().create_timer(1.5).timeout
		if not is_inside_tree():
			return
		ListenManager.play_letter_sound(str(_marks[k]["id"]))
		var node: Node3D = _marks[k]["node"]
		var beat := create_tween()
		beat.tween_property(node, "scale", Vector3.ONE * 1.16, 0.18)
		beat.tween_property(node, "scale", Vector3.ONE * 1.0, 0.25)
	await get_tree().create_timer(1.7).timeout
	if is_inside_tree():
		_round_done()


func _heard_of(_i: int) -> String:
	return ""   # (their names come when both stand side by side)


func _process(delta: float) -> void:
	super._process(delta)
	if _marks.size() == 4 and _still < 0.05:
		for one in _marks:
			(one["button"] as Button).visible = true
