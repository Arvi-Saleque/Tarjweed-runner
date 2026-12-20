extends "res://scripts/learning/activities/stage_activity.gd"
## রংধনু তৈরি (build a rainbow) - after the rain the sky is still grey. Rain
## clouds hang low, each with a letter bubble. A letter plays; the right
## cloud lets out its colour, which flies up and becomes the next band of a
## rainbow over the hills. With every band the sky grows brighter; when the
## rainbow is whole the sun comes out. A wrong cloud only puffs.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const BANDS: Array[Color] = [Color("E2373E"), Color("FF8C2A"), Color("F2D12E"), Color("3FB36B"), Color("2F8FD9"), Color("3A4BB5"), Color("8E5BB5")]

var _bands: int = 0
var _arc: RainbowArc


class RainbowArc extends Control:
	var bands: int = 0
	var total: int = 7
	var grow: float = 1.0
	func _process(_d: float) -> void:
		queue_redraw()
	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.78)
		var shown := mini(bands, 7)
		for i in shown:
			var amount := 1.0 if i < shown - 1 else grow
			var r := 560.0 - 26.0 * float(i)
			var col: Color = BANDS[i]
			col.a = 0.82
			draw_arc(c, r, PI, PI + PI * amount, 64, col, 26.0)


func _ready() -> void:
	if game_title.is_empty():
		game_title = "রংধনু তৈরি"
	if not mission_mode:
		rounds_total = 7
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "sky")
	stage.call("set_mood", "rain")
	stage.call("look", Vector3(0.0, 4.0, 12.0), Vector3(0.0, 3.6, -4.0), 52.0)


func _build_scene() -> void:
	super._build_scene()
	_arc = RainbowArc.new()
	_arc.size = BASE_SIZE
	_arc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_arc)
	_root.move_child(_arc, 1)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := (float(index) - float(count - 1) * 0.5) * 3.6
	var cloud := stage.call("add_mesh", Props3D.puff(Color("CFD6DE")), Vector3(x, 1.8 + 0.4 * float(index % 2), 1.5), 1.2) as Node3D
	stage.call("bob", cloud, 0.12, 0.9, float(index))
	return cloud


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, -0.2, 1.4)


func _on_right(index: int) -> void:
	var cloud := _things[index]
	_release_bubble(index, Vector2(BASE_SIZE.x * 0.5 - 75, 180), 0.6)
	sparkle(cloud.position + Vector3(0, 0.5, 0), BANDS[mini(_bands, 6)], 16)
	var tween := create_tween()
	tween.tween_property(cloud, "scale", Vector3.ONE * 1.4, 0.2)
	tween.tween_property(cloud, "scale", Vector3.ONE * 0.01, 0.3)
	tween.tween_callback(func() -> void:
		_bands += 1
		_arc.bands = _bands
		_arc.grow = 0.0
		AudioManager.play_coin_sound())
	tween.tween_property(_arc, "grow", 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_brighten)
	tween.tween_interval(0.5)
	tween.tween_callback(_round_done)


## The sky clears band by band; at the end the sun is out.
func _brighten() -> void:
	var f := float(_bands) / float(maxi(1, rounds_total))
	if f >= 0.99:
		stage.call("set_mood", "day")
	elif f >= 0.5:
		stage.call("set_mood", "morning", 0.6)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	var cloud := _things[index]
	var puff := create_tween()
	puff.tween_property(cloud, "scale", Vector3.ONE * 1.3, 0.12)
	puff.tween_property(cloud, "scale", Vector3.ONE * 1.2, 0.2)


func _restart() -> void:
	_bands = 0
	_arc.bands = 0
	stage.call("set_mood", "rain")
	super._restart()
