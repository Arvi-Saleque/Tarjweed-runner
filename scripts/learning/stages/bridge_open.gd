extends "res://scripts/learning/stages/scene.gd"
## Level 1.8 begins at sunrise: on a table stands a small model of the bridge. The child turns it
## with a finger; then "চলো বানাই!".

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const NightOpen = preload("res://scripts/learning/stages/night_open.gd")
const Lamps = preload("res://scripts/learning/activities/lamps.gd")
const WIDE := [Vector3(-1.0, 3.0, 11.6), Vector3(0.2, 1.4, -2.0), 44.0]
const NEAR := [Vector3(0.0, 2.35, 8.3), Vector3(0.0, 1.05, 3.6), 40.0]
const TABLE := Vector3(0.0, 0.2, 4.5)

var _canal_stage: Control
var _canal: Node3D
var _hero: Node3D
var _model: Node3D
var _maker: Dictionary
var _turned: float = 0.0
var _free: bool = false


func _build() -> void:
	_canal_stage = _stage()
	_canal = Canal.build(_canal_stage)
	_canal.call("send_away", "butterfly")
	_canal.call("dusk", 0.6)
	_hero = _canal.call("add_hero", Vector3(-2.1, 0.2, 4.6), 1.2, 1.32, "Squat")
	_canal_stage.call("add_doel", Vector3(-1.2, 0.2, 5.7), 1.9, 0.6)
	_maker = _canal.call("add_maker", Vector3(2.0, 0.2, 4.2), -60.0, ["talk", "idle", "wave"])
	for at: Vector3 in [Lamps.NEAR, Lamps.FAR]:
		Lamps.burn(Lamps.lantern(_canal, at, 1.25 if at == Lamps.NEAR else 1.5), 0.5)
	var table := _canal.call("put", "low_table", TABLE, 1.15, 0.0, _canal) as Node3D
	table.scale.x = 1.5
	_model = Node3D.new()
	_model.position = TABLE + Vector3(0.0, 0.96, 0.0)
	_model.rotation.y = PI * 0.5 - 0.35
	_model.scale = Vector3.ONE * 0.155
	_canal.add_child(_model)
	BridgeSpan.build(_canal, _model)


func _more() -> void:
	_touch.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT and _free:
			var by := (event as InputEventMouseMotion).relative.x * 0.008
			_model.rotation.y += by
			_turned += absf(by))


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 430.0)
	_doel.call("set_home", Vector2(470, 520))
	_doel.set("bubble_offset", Vector2(-60, -330))
	_look(_canal_stage, WIDE, WIDE, 0.01)
	create_tween().tween_method(func(k: float) -> void: _canal.call("dusk", k), 0.6, 0.1, 6.0)
	await _wait(1.4)
	_look(_canal_stage, WIDE, NEAR, 3.0)
	await _wait(2.6)
	await _tell("মিস্ত্রি", "s18_open_1", 5.6)
	if _over:
		return
	_hush_teller()
	_free = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	_doel.call("say", "s18_open_2", "", 3.4)
	await _heard(1.6)
	if _over:
		return
	var go: Button = Kit.PillButton.new().setup("চলো বানাই!", "green", Vector2(440, 122), 56, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(580, 740)
	go.pressed.connect(func() -> void: _end(finished))
	_root.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)


func _process(delta: float) -> void:
	super._process(delta)
	if _model and _turned < 0.4:   # it turns slowly by itself until a finger takes it
		_model.rotation.y += delta * 0.22


func _draw_touch(ci: Control, t: float) -> void:
	if _free and _turned < 0.4:
		var at := _on_board(_canal_stage, _model.position)
		HandArt.draw(ci, at + Vector2(110.0 * sin(t * 1.6), 40.0), 1.0, 1.0, 0.0)
