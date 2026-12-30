extends "res://scripts/learning/town/shape_game.gd"
## নিজের পাত্র গড়ি (2.8) - a lump of clay turns on the wheel, and it follows the finger: up and it grows, to the side and its belly widens, high up
## and inwards and it gets a neck. There is no right or wrong; three little wishes show what the hand can do, then the child goes on as long as it
## likes. The jar is kept ("my_pot"): it is painted next, and it stands in the child's own village one day.

const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const JAR := OwnThings.JAR
const KEY := OwnThings.POT_KEY
const AT := Vector3(0.0, 1.62, 4.2)
const WISHES := ["tall", "wide", "neck"]

var _jar: Node3D
var _skin: MeshInstance3D
var _form := {"tall": 0.0, "wide": 0.0, "neck": 0.0}
var _shown := {"tall": 0.0, "wide": 0.0, "neck": 0.0}
var _done: Button
var _fresh: Button
var _speed := 5.0
var _grip := Vector2.INF
var _hand := ""                        # what this stroke changes
var _t := 0.0
var _wet: ShaderMaterial


## The jar the child has made ({} before that): {tall, wide, neck, glaze, medals: [[item, colour], ...]}.
static func kept() -> Dictionary:
	var pot: Variant = SaveManager.get_setting(KEY, {})
	return pot if pot is Dictionary else {}


## The jar as a model with the form `pot`, in `color`.
static func jar(on: Control, at: Vector3, size: float, pot: Dictionary, color: Color, gloss: float = 0.35) -> Node3D:
	var node := on.call("add_model", JAR, at, size) as Node3D
	var skin := node.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	skin.material_override = OwnThings.clay(pot, color, gloss)
	OwnThings.form(skin, pot)
	node.set_meta("skin", skin)
	return node


func _ready() -> void:
	game_title = "নিজের পাত্র গড়ি"
	super._ready()
	rounds_total = 4


func _build_scene() -> void:
	super._build_scene()
	place.hero.position = Vector3(-3.7, 0.0, 5.0)
	_doel3d.position = Vector3(4.2, 0.0, 5.4)
	place.put("town_potter", Vector3(0.0, 0.0, 4.2), 1.75, 0.0, stage.world)
	_jar = jar(stage, AT, 1.32, _form, Color("A4552F"), 0.62)
	_skin = _jar.get_meta("skin")
	stage.call("look", Vector3(0.0, 4.1, 12.4), Vector3(0.0, 2.55, 3.0), 38.0)
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	board.gui_input.connect(_on_clay)


func _build_board() -> void:
	_done = Kit.PillButton.new().setup("হয়েছে", "green", Vector2(250, 104), 46, "s_check", true)
	_done.name = "Done"
	_done.position = Vector2(1130, 740)
	_done.pressed.connect(func() -> void:
		if _round == 4 and not _round_locked:
			_well_done())
	_done.visible = false
	board.add_child(_done)
	_fresh = Kit.PillButton.new().setup("নতুন করে", "cream", Vector2(270, 92), 40)
	_fresh.position = Vector2(1120, 632)
	_fresh.pressed.connect(func() -> void:       # (the clay is a lump again)
		if not _round_locked:
			AudioManager.play_ui_sound(AudioManager.ui_click)
			for k: String in _form:
				_form[k] = 0.0)
	_fresh.visible = false
	board.add_child(_fresh)


func _make_question(_count: int) -> Dictionary:
	return {"correct": letters[0], "choices": []}


func _start_round(_question: Dictionary) -> void:
	_busy = false
	_retask(["আঙুল উপরে টানো", "পাশে টেনে চওড়া করো", "উপরে ভেতরের দিকে টানো", "যেমন খুশি গড়ো"][_round - 1])
	_done.visible = _round == 4
	_fresh.visible = _round == 4


func _ask_again() -> void:
	ask(["sh_pot_tall", "sh_pot_wide", "sh_pot_neck", "sh_pot_free"][_round - 1], "", 3.2)


func _middle() -> Vector2:
	return stage.call("project", AT + Vector3(0.0, 1.0, 0.0))


func _on_clay(event: InputEvent) -> void:
	if _round_locked:
		return
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_grip = (event as InputEventMouseButton).position if (event as InputEventMouseButton).pressed else Vector2.INF
		_hand = ""
	elif event is InputEventMouseMotion and _grip != Vector2.INF:
		var at := (event as InputEventMouseMotion).position
		var way := at - _grip
		if _hand.is_empty():
			if way.length() < 16.0:
				return
			var high := _grip.y < _middle().y - 40.0
			_hand = "tall" if absf(way.y) > absf(way.x) else ("neck" if high and (way.x > 0.0) != (_grip.x > _middle().x) else "wide")
		var step := at - _grip         # (since the last look: no movement is lost, however few of them come)
		_grip = at
		match _hand:
			"tall": _form["tall"] = clampf(float(_form["tall"]) - step.y / 260.0, 0.0, 1.0)
			"wide": _form["wide"] = clampf(float(_form["wide"]) + step.x * signf(at.x - _middle().x) / 260.0, 0.0, 1.0)
			"neck": _form["neck"] = clampf(float(_form["neck"]) - step.x * signf(at.x - _middle().x) / 200.0, 0.0, 1.0)
		if _round <= 3 and float(_form[WISHES[_round - 1]]) > 0.62 and not _round_locked:
			_well_done()


func _well_done() -> void:
	_round_locked = true
	_doel.call("hide_help")
	_grip = Vector2.INF
	joy(_middle())
	if _round == 4:
		var pot := kept().duplicate(true)
		for k: String in _form:
			pot[k] = _form[k]
		SaveManager.set_setting(KEY, pot)
		_doel.call("say", "sh_pot_done", "", 2.8)
	var on := create_tween()
	on.tween_interval(1.4 if _round < 4 else 3.6)
	on.tween_callback(_round_done)


func _process(delta: float) -> void:
	super(delta)
	_t += delta
	if _jar == null:
		return
	# (done: the wheel runs out slowly, so that the jar shows itself from all sides)
	_speed = lerpf(_speed, 1.3 if _round == 4 and _round_locked else 5.0, minf(1.0, delta * 3.0))
	_jar.rotation.y += delta * _speed
	for k: String in _form:
		_shown[k] = lerpf(float(_shown[k]), float(_form[k]), minf(1.0, delta * 9.0))
		_skin.set("blend_shapes/" + k, float(_shown[k]) + (0.02 * sin(_t * 9.0) if _grip != Vector2.INF else 0.0))


func _choice_control(_item: String) -> Control:
	return _done if _round == 4 else null


func right_move() -> Array:
	if _round_locked or _round == 0:
		return ["", Vector2.ZERO, Vector2.ZERO]
	var c := _middle()
	match _round:
		1: return ["drag", c + Vector2(10, 90), c + Vector2(10, -170)]
		2: return ["drag", c + Vector2(60, 40), c + Vector2(330, 40)]
		3: return ["drag", c + Vector2(300, -110), c + Vector2(60, -110)]
	return ["tap", _done.position + _done.size * 0.5, Vector2.ZERO]


## The hand pulls the clay as Doel says.
func _first_stroke() -> PackedVector2Array:
	var move := right_move()
	return PackedVector2Array([move[1], move[2]]) if str(move[0]) == "drag" else PackedVector2Array()
