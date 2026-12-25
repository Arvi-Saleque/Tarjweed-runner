extends Control
## HouseRoom - the inside of a village home behind a page: shelves with books and toys, a
## woven rug, a wide window to the green village. The room is drawn a few times and then
## stands still, for nothing: what lives on the page lies over it.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const HOUSE := Vector3(0.0, 0.62, 9.4)
const EYE := Vector3(0.0, 3.05, 11.4)
const LOOK := Vector3(0.0, 2.72, -1.0)
const FOV := 40.0

var stage: Control
var _wait: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	PresetStage.build(stage, "yard")
	# A warm morning: the sun over the shoulder, and a light room.
	stage.sun.rotation_degrees = Vector3(-30.0, 38.0, 0.0)
	stage.sun.light_color = Color("FFE9C6")
	stage.sun.light_energy *= 1.15
	stage.env.ambient_light_color = Color(0.98, 0.90, 0.78)
	stage.env.ambient_light_energy = 1.0
	stage.env.fog_enabled = false
	var put := func(node: MeshInstance3D) -> void: node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	put.call(stage.call("add_village", "house_room", HOUSE, 1.0, 0.0))
	for one: Array in [[Vector3(-7.9, 0.0, 1.2), 1.7, "bush_pink"], [Vector3(-5.2, 0.0, -1.0), 0.9, "bush_hibiscus"]]:
		put.call(stage.call("add_village", "big_pot", HOUSE + (one[0] as Vector3), one[1], 0.3))
		put.call(stage.call("add_nature", one[2], HOUSE + (one[0] as Vector3) + Vector3(0.0, 0.60 * float(one[1]), 0.0), 0.60 * float(one[1]), 0.8))
	stage.call("join_still")
	resized.connect(_again)
	_again()


## Drawn anew (another size), then still again.
func _again() -> void:
	# On a squarer screen the eye opens wider: as much is seen from side to side as on 16:9.
	var fov := rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0))))
	stage.call("look", HOUSE + EYE, HOUSE + LOOK, fov)
	stage.call("freeze", false)
	_wait = 10


func _process(_delta: float) -> void:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			stage.call("freeze", true)
