extends "res://scripts/learning/activities/ink_trace.gd"
## কলমে রূপ লিখি (stage 2) - the shapes written with a reed pen on old paper, in the quarter of the town where the level is: from the right to
## the left, first the body, then the dots. The pen goes along under the finger. (How fair the writing is, nobody judges.)

const TownArea = preload("res://scripts/learning/town/town_area.gd")


## The reed pen: its nib is at the finger.
class Pen extends Control:
	func _draw() -> void:
		var way := Vector2(0.52, -0.854)
		var side := Vector2(-way.y, way.x)
		draw_line(way * 26.0 + Vector2(9, 9), way * 268.0 + Vector2(9, 9), Color(0, 0, 0, 0.14), 26.0, true)
		draw_colored_polygon(PackedVector2Array([side * 4.0, -side * 4.0, way * 44.0 - side * 12.0, way * 44.0 + side * 12.0]), Color("2A1A12"))
		draw_line(way * 40.0, way * 262.0, Color("9A5A24"), 27.0, true)
		draw_line(way * 40.0 - side * 4.0, way * 262.0 - side * 4.0, Color("DB9548"), 15.0, true)
		draw_line(way * 40.0 - side * 7.0, way * 262.0 - side * 7.0, Color("F3C07C"), 4.0, true)
		draw_line(way * 150.0, way * 166.0, Color("C0302A"), 29.0, true)
		draw_line(way * 252.0, way * 266.0, Color("F2B63C"), 30.0, true)


var _pen: Pen
var _starry := false
var _pot: TextureRect


func _ready() -> void:
	if area == "stars" or area.is_empty() and preload("res://scripts/learning/town/town_plan.gd").area_now() == "stars":
		_starry = true
		if colours == COLOURS:
			colours = [Color("1B2A6B"), Color("A8700A"), Color("0B4F6B"), Color("5B2A86")] as Array[Color]      # (night blue and gold)
	super._ready()
	if _starry:                            # small golden stars along the edge of the sheet
		var rim := Control.new()
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rim.draw.connect(func() -> void:
			var box := Rect2(Vector2.ZERO, _slate.size).grow(-26.0)
			for i in 34:
				var g := i / 34.0 * 4.0
				var k := int(g)
				var at: Vector2 = [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)][k]
				var to: Vector2 = [Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y), box.position][k]
				var points := PackedVector2Array()
				for n in 10:
					points.append(at.lerp(to, g - k) + Vector2.from_angle(-PI * 0.5 + PI * n / 5.0) * ((9.0 if i % 2 else 14.0) * (1.0 if n % 2 == 0 else 0.48)))
				rim.draw_colored_polygon(points, Color("D9A53A") if i % 2 == 0 else Color("3C4E9E")))
		_slate.add_child(rim)
		_slate.move_child(rim, 0)
	game_title = "কলমে লিখি"
	_pen = Pen.new()
	_pen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slate.add_child(_pen)
	_pot = TextureRect.new()
	_pot.texture = preload("res://assets/premium/ui/play/T_TownInkpot.webp")
	_pot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_pot.size = Vector2(130, 150)
	_pot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pot.position = _slate.size - Vector2(104, 166)
	_slate.add_child(_pot)
	_rest()


## Nobody writes: the pen stands in the pot of ink.
func _rest() -> void:
	_pen.position = _pot.position + Vector2(62, 74)
	_pen.visible = true
	_pot.move_to_front()


func _place_stage_of_pond() -> Control:
	var stage: Control = load("res://scripts/learning/stage/stage3d.gd").new()
	stage.size = BASE_SIZE
	_root.add_child(stage)
	_root.move_child(stage, 0)
	var town: Node3D = TownArea.new()
	town.call("setup", stage, preload("res://scripts/learning/town/town_plan.gd").area_now())
	stage.call("look", Vector3(0.0, 4.4, 14.2), Vector3(0.0, 1.35, 0.0), 40.0)
	_child3d = town.get("hero")
	_child3d.position = Vector3(-4.5, 0.0, 5.0)
	_child3d.rotation.y = 0.6
	_doel3d = town.get("doel")
	_doel3d.position = Vector3(4.7, 0.0, 5.6)
	_doel3d.rotation.y = PI
	return stage


func _seat_doel(_stage: Control, _at: Vector2 = Vector2.ZERO, _size: float = 0.0) -> Node3D:
	_doel.call("set_home", Vector2(1400, 600))
	_doel.set("bubble_offset", Vector2(-130, -230))
	return _doel3d


func _on_canvas_input(event: InputEvent) -> void:
	super._on_canvas_input(event)
	if event is InputEventMouse and _showing < 0.0:
		_pen.position = (event as InputEventMouse).position
		var writes: bool = event is InputEventMouseButton and (event as InputEventMouseButton).pressed or event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT
		if writes:
			_pen.visible = true
			_pen.move_to_front()
		else:
			_rest()
