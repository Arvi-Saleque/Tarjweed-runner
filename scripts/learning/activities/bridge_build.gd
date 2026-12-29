extends "res://scripts/learning/activities/medals.gd"
## সাঁকো বানাই (level 1.8) - the bridge grows over the canal before the child's eyes: posts, beams, three
## pieces of deck, the rails, the garlands. For every piece one letter is heard and found; a golden
## shadow shows where the piece goes, never which letter is right. The child stands on the bank.

const Canal = preload("res://scripts/learning/activities/canal_stage.gd")
const BridgeSpan = preload("res://scripts/learning/stage/bridge_span.gd")
const Lamps = preload("res://scripts/learning/activities/lamps.gd")
const VIEW := [Vector3(-12.2, 4.3, 0.6), Vector3(-1.4, 1.15, -1.6), 40.0]

var _span: Node3D
var _parts: Array[Node3D] = []
var _ghost: Node3D
var _maker: Dictionary
var _shown: bool = false


func _ready() -> void:
	game_title = "সাঁকো বানাই"
	many = BridgeSpan.PARTS.size()
	choices = 3
	super._ready()


func _make_place() -> void:
	place = Canal.build(stage)
	place.call("dusk", 0.12)
	place.call("send_away", "butterfly")
	place.call("bend")
	place.set("view", VIEW)
	stage.callv("look", VIEW)
	place.call("_still", 0.0)
	_span = Node3D.new()
	_span.position = BridgeSpan.AT
	place.add_child(_span)
	_parts = BridgeSpan.build(place, _span, 0)
	_hero = place.call("add_hero", Vector3(-6.7, 0.2, 3.9), 1.9, 1.25)
	_maker = place.call("add_maker", Vector3(-2.9, 0.3, 3.9), -120.0, ["idle", "talk", "look"])


func _seat() -> void:
	_doel3d = stage.call("add_doel", Vector3(-7.4, 0.2, 2.9), 1.9, 0.6)
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1310, 560))
	_doel.set("bubble_offset", Vector2(-60, -220))


func _start_round(question: Dictionary) -> void:
	super._start_round(question)
	_retask(Lang.f("%s: শুনে হরফ ছোঁও", BridgeSpan.NAMES[_round - 1]))
	if _ghost:
		_ghost.queue_free()
	_ghost = BridgeSpan.ghost(place, _span, _round - 1)


func _medal_size() -> float:
	return 0.84


## Close to the eye, along the lower edge.
func _spot(i: int, n: int) -> Transform3D:
	var eye: Vector3 = VIEW[0]
	var ahead := ((VIEW[1] as Vector3) - eye).normalized()
	var side := ahead.cross(Vector3.UP).normalized()
	var up := side.cross(ahead)
	var at := eye + ahead * 5.2 - up * 1.20 + side * (0.5 * (n - 1) - i) * 1.62
	return Transform3D(Basis(side, up, -ahead), at)


func _good(i: int) -> void:
	var node: Node3D = _marks[i]["node"]
	var piece := _parts[_round - 1]
	stage.call("act", _hero, "Celebrate", 1.5)
	stage.call("act", _doel3d, "WingCelebrate", 1.0)
	place.get("life").call("play", _maker, "wave")
	var build := create_tween()
	build.tween_interval(0.5)
	build.tween_property(node, "scale", Vector3.ONE * 0.05, 0.25)
	build.tween_callback(func() -> void:
		if _ghost:
			_ghost.queue_free()
			_ghost = null
		piece.visible = true
		piece.position.y = 2.4
		piece.scale = Vector3.ONE)
	build.tween_property(piece, "position:y", 0.0, 0.75).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	build.tween_callback(func() -> void:
		AudioManager.play_sfx(load("res://assets/Audio/Gameplay/impact_sounds/impactWood_medium_00%d.ogg" % (_round % 2)), 0.0)
		for k in 5:
			var z := BridgeSpan.AT.z + lerpf(-4.6, 4.6, k / 4.0)
			place.call("puff", Vector3(BridgeSpan.AT.x, BridgeSpan.height(z), z), Vector3(0.0, 0.5, 0.0), 0.5, 1.0, Color(0.95, 0.88, 0.70, 0.5))
			place.call("sparkle", Vector3(BridgeSpan.AT.x, BridgeSpan.height(z) + 0.4, z), 5)
		if _round == 1:
			place.call("splash", BridgeSpan.AT + Vector3(0.0, 0.0, 2.4), 1.0)
			place.call("splash", BridgeSpan.AT + Vector3(0.0, 0.0, -2.4), 1.0))
	build.tween_interval(1.0)
	build.tween_callback(_round_done)


## All of it stands: once round it with the eye.
func _finish() -> void:
	if _shown or not mission_mode:
		super._finish()
		return
	_shown = true
	_set_marks([])
	_doel.call("say", "build_done", "", 3.6)
	var from: Array = VIEW
	var to := [Vector3(-10.4, 2.0, 5.6), Vector3(-1.8, 1.2, -1.8), 42.0]
	var see := create_tween()
	see.tween_method(func(f: float) -> void: stage.call("look", (from[0] as Vector3).lerp(to[0], f), (from[1] as Vector3).lerp(to[1], f), lerpf(from[2], to[2], f)), 0.0, 1.0, 3.0).set_trans(Tween.TRANS_SINE)
	see.tween_interval(1.2)
	see.tween_callback(_finish)
