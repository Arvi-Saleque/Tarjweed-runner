extends Control
## FamilyScene - the pictures on the cards of পরিবারের সাথে: the child's own hero, dressed as it is
## now, with somebody of the family, in the room of the house. Each is drawn for a moment and then
## stands still, for nothing.
##   together   a race of two toy cars with আম্মু
##   teacher    the child at the board, আব্বু listens
##   hunt       the child looks for a letter's shape with a looking glass

const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Animals = preload("res://scripts/world/animals.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

var stage: Control
var _kind: String = ""
var _hero: Node3D
var _wait: int = 26
var _letter: Label
var _glass: Node3D         # it is held where the hand is
var _hand: Node3D


func setup(kind: String, box: Vector2) -> Control:
	name = "Scene"
	size = box
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	_kind = kind
	return self


func _ready() -> void:
	stage = Stage3D.new()
	stage.set("stretch_shrink", 1)
	stage.size = size * 1.5
	stage.scale = Vector2.ONE / 1.5
	add_child(stage)
	var low := GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	stage.env.fog_enabled = false
	stage.env.glow_enabled = false
	stage.env.background_mode = Environment.BG_COLOR
	stage.env.background_color = Color("9CCB6A")
	stage.env.ambient_light_color = Color(0.92, 0.84, 0.76)
	stage.env.ambient_light_energy = 1.15 if low else 0.72
	stage.sun.rotation_degrees = Vector3(-34.0, 28.0, 0.0)
	stage.sun.light_color = Color("FFEBCB")
	stage.sun.light_energy *= 0.75 if low else 0.46
	_put("house_room", Vector3(1.4, 0.0, -1.6))
	match _kind:
		"together":
			_together()
		"teacher":
			_teacher()
		"hunt":
			_hunt()


func _put(model: String, at: Vector3, s: float = 1.0, turn: float = 0.0) -> MeshInstance3D:
	var node := stage.call("add_village", model, at, s, turn) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if model == "house_room" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return node


func _child(at: Vector3, turn: float, clip: String, s: float = 1.0) -> void:
	_hero = stage.call("add_hero", at, turn, [clip, "Idle"] as Array[String], s)


func _grown(kind: String, at: Vector3, turn: float, clip: String, s: float = 1.0) -> void:
	var life: Node3D = Animals.new()
	stage.world.add_child(life)
	life.call("add", kind, at, "stay", {"yaw": turn, "clips": [clip], "first": clip, "size": s})
	life.call("ready_up")


func _together() -> void:
	_put("play_table", Vector3(0.0, 0.0, 0.75), 1.0)
	for one: Array in [["mini", 0, Vector3(-0.36, 0.645, 0.90)], ["jeep", 1, Vector3(0.12, 0.645, 0.59)]]:
		for info: Dictionary in VehicleCatalog.VEHICLES["car"]:
			if str(info["id"]) == one[0]:
				var look := info.duplicate()
				look["mode"] = "car"
				look["color"] = VehicleCatalog.COLORS[one[1]]
				var car: Node3D = VehicleBuilder.build(look)
				car.scale = Vector3.ONE * 0.125
				car.rotation.y = -PI * 0.5
				car.position = one[2]
				stage.world.add_child(car)
	_child(Vector3(-0.42, 0.0, 0.0), 0.30, "Clap", 0.92)
	_grown("mother", Vector3(0.48, 0.0, -0.36), -0.30, "look", 1.42)
	stage.call("look", Vector3(0.0, 1.75, 5.2), Vector3(0.0, 0.98, 0.0), 28.0)


func _teacher() -> void:
	_put("letter_easel", Vector3(-0.02, 0.10, -0.62), 1.12, 0.0)
	_child(Vector3(-0.64, 0.0, 0.16), 0.55, "Point", 0.92)
	_grown("visitor_man", Vector3(0.84, 0.0, -0.05), -0.80, "fold", 1.36)
	stage.call("look", Vector3(0.02, 1.75, 5.4), Vector3(0.02, 1.04, 0.0), 28.0)
	# The letter is the game's own, in its own font.
	_letter = Label.new()
	_letter.text = "ب"
	_letter.add_theme_font_override("font", UITheme.font_arabic if UITheme.font_arabic else ThemeDB.fallback_font)
	_letter.add_theme_color_override("font_color", Color(1, 1, 1, 0.94))
	_letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER


func _hunt() -> void:
	_put("play_table", Vector3(0.10, -0.05, 0.75), 1.0)
	_put("clay_pots", Vector3(0.50, 0.56, 0.72), 0.44, 0.5)
	_child(Vector3(-0.28, 0.0, 0.0), 0.50, "Point", 0.96)
	stage.call("look", Vector3(0.0, 1.62, 4.7), Vector3(0.04, 1.02, 0.0), 26.0)
	var bones := _hero.find_children("*", "Skeleton3D", true, false)
	if not bones.is_empty():
		var hand := BoneAttachment3D.new()
		hand.bone_name = "hand_r"
		(bones[0] as Node).add_child(hand)
		_glass = _put("magnifier", Vector3.ZERO, 1.05)
		_hand = hand


func _process(_delta: float) -> void:
	if _letter and _letter.get_parent() == null:
		var at: Vector2 = (stage.call("project", Vector3(-0.02, 1.24, -0.55)) as Vector2) / 1.5
		var edge: Vector2 = (stage.call("project", Vector3(-0.02, 1.66, -0.55)) as Vector2) / 1.5
		var tall := (at.y - edge.y) * 2.0
		_letter.add_theme_font_size_override("font_size", int(tall * 0.62))
		_letter.size = Vector2(tall * 1.4, tall)
		_letter.position = at - _letter.size * 0.5 - Vector2(0, tall * 0.10)
		# (Between the picture of the board and whoever stands before it there is nobody.)
		add_child(_letter)
	if _glass and _hand:
		_glass.global_position = _hand.global_position + Vector3(0.02, 0.44, 0.04)
		_glass.rotation = Vector3(-0.15, 0.35, -0.10)
	_wait -= 1
	if _wait <= 0:
		stage.call("freeze", true)
		set_process(false)
