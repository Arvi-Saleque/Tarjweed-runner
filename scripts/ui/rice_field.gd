extends Control
## RiceField - the green fields of the village behind a page: rows of rice up to the far houses and
## the palms, a canal, clouds, and leaves of a mango tree over one corner. It is drawn a few times
## and then stands still, for nothing; on High the clouds and the rice go on (`alive`).

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const EYE := Vector3(0.0, 3.4, 9.0)
const LOOK := Vector3(0.0, 0.55, -2.0)
const FOV := 46.0
## [set, model, x, z, size, turn]
const PLACES: Array = [
	["village", "house_mud_a", -9.6, -15.5, 1.15, 0.45], ["village", "house_tin_b", 10.4, -17.0, 1.1, -0.35], ["village", "house_mud_b", 15.8, -19.0, 1.1, -0.5],
	["village", "haystack", 7.0, -14.6, 1.1, 0.0], ["nature", "coconut", -6.4, -16.0, 1.3, 2.6], ["nature", "coconut_b", 13.4, -15.2, 1.25, 0.2], ["nature", "taal", 4.4, -19.0, 1.3, 0.9],
	["nature", "mango", -13.8, -18.4, 1.5, 0.4], ["nature", "krishnachura", 6.4, -21.0, 1.5, 2.4], ["nature", "banana", -12.4, -14.2, 1.2, 0.3], ["nature", "bamboo", 19.0, -17.0, 1.4, 0.5],
	["nature", "jackfruit", -1.8, -21.0, 1.45, 1.0], ["nature", "coconut", -17.0, -15.0, 1.25, 1.1],
]

var stage: Control
var _wait: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	stage.call("set_mood", "clear")
	stage.env.fog_enabled = false
	stage.call("add_ground", Color("6DB23F"))
	var low := GraphicsSettings.get_level() == "low"
	for one: Array in PLACES:
		_still(stage.call("add_village" if one[0] == "village" else "add_nature", one[1], Vector3(one[2], 0.0, one[3]), one[4], one[5]))
	# The fields: rows of rice, a bank between two of them.
	for r in 13:
		if r == 7:
			continue
		var z := 5.2 - 1.45 * float(r)
		var wide := 6 + r / 2
		for k in range(-wide, wide + 1):
			if low and r > 3 and (k + r) % 2 == 0:
				continue
			_still(stage.call("add_nature", "rice_b" if r in [2, 3, 9] else "rice_a", Vector3(2.3 * float(k) + 0.6 * float(r % 2), 0.0, z), 1.25, PI * float((k + r) % 2)))
	stage.call("add_clouds", 6, 11.0, -44.0)
	stage.call("join_still")
	resized.connect(_again)
	_again()


func _still(node: MeshInstance3D) -> void:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Drawn anew (another size), then still again.
func _again() -> void:
	# On a squarer screen the eye opens wider: as much is seen from side to side as on 16:9.
	var fov := rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0))))
	stage.call("look", EYE, LOOK, fov)
	stage.call("freeze", false)
	_wait = 10


func _process(_delta: float) -> void:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			stage.call("freeze", true)
