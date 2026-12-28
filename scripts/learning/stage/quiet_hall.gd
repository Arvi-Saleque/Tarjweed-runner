extends "res://scripts/learning/activities/place_stage.gd"
## QuietHall - three arches, slender columns, a rug, a low carved table, an oil lamp: a place of long ago for what is told
## of the queen of Saba (levels 1.14 to 1.17). It is nobody's portrait of a palace, and nobody is ever in it.
## Through the arches stands the same wide land as in the other true stories.
##   "letter" the closed letter on its table (1.14)        "gifts"  closed boxes (1.15)
##   "throne" the queen's hall with her empty throne (1.16) "far"    another empty hall, where the throne will stand
##   "glass"  a floor of clear glass over water (1.17)

const TABLE := Vector3(0.0, 0.0, 0.9)
const TOP := 0.54
const SEAT := Vector3(0.0, 0.02, -0.35)
## The glass: its middle, and how far under it the water lies.
const FLOOR := Vector3(0.0, 0.10, 1.6)
const DEEP := 0.55

var kind: String = "letter"
var throne: Node3D
var _fish: Array = []


static func build(into: Control, kind_: String = "letter") -> Node3D:
	var hall := new() as Node3D
	hall.set("stage", into)
	hall.set("kind", kind_)
	into.world.add_child(hall)
	hall.call("_fill")
	return hall


func ground(_x: float, _z: float) -> float:
	return 0.0


func _fill() -> void:
	stage.call("set_mood", "clear" if kind in ["far", "glass"] else "morning")
	stage.sun.rotation_degrees = Vector3(-34.0, 152.0, 0.0)
	stage.sun.light_color = Color("FFE6B8")
	stage.call("add_ground", Color("D9BE86") if kind != "glass" else Color("8FB45A"), Vector2(120, 120), 0.0 if kind != "glass" else -0.50)
	for x: float in [-11.0, 0.0, 11.0]:
		var wall := put("hall_arcade", Vector3(x, 0.0, -2.6), 1.0, 0.0, self)
		if kind in ["far", "glass"]:   # (another hall: white stone)
			tint(wall, Color(1.10, 1.14, 1.24))
	match kind:
		"glass":
			_glass_floor()
		"throne", "far":
			var rug := put("hall_rug", Vector3(0.0, 0.01, 1.5), 1.0, 0.0, self)
			if kind == "far":
				tint(rug, Color(0.62, 0.86, 1.0))
			throne = put("throne", SEAT, 1.0, 0.0, self)
			shade(throne, 3.4)
			throne.visible = kind == "throne"
		_:
			put("hall_rug", Vector3(0.0, 0.01, 0.9), 1.0, 0.0, self)
			put("book_rest", TABLE, 0.95, 0.0, self)
	var things: Array = {"glass": [], "far": [["hall_lamp", -3.6, 0.4, 1.25, 0.4], ["hall_lamp", 3.6, 0.4, 1.25, 2.7]]}.get(kind, [["hall_lamp", -2.5, -0.2, 1.05, 0.4], ["hall_lamp", 2.5, -0.2, 1.05, 2.7], ["gift_jar", -4.0, -1.7, 1.1, 0.0], ["gift_jar", 4.0, -1.7, 1.0, 1.0]])
	if kind == "gifts":
		things.append_array([["gift_chest", -1.75, 1.7, 1.0, 0.35], ["gift_chest", 1.7, 1.2, 0.85, -0.45], ["gift_bundle", -0.75, 2.1, 0.95, 0.0], ["gift_bundle", 2.55, 1.9, 0.8, 1.0], ["gift_jar", 0.95, 2.1, 0.85, 0.4]])
	for one: Array in things:
		put(one[0], Vector3(one[1], 0.0, one[2]), one[3], one[4], self)
		shade(get_child(get_child_count() - 1), 1.0)
	if kind == "letter":
		put("letter_roll", TABLE + Vector3(0.0, TOP, 0.05), 1.0, 0.2, self)
	for one: Array in [["blue_hill", -26.0, -80.0, 1.0], ["blue_hill", 8.0, -88.0, 1.2], ["blue_hill", 38.0, -78.0, 0.9]]:
		(stage.call("add_nature", one[0], Vector3(one[1], -1.0, one[2]), one[3], -PI * 0.5) as Node3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var low := -0.50 if kind == "glass" else 0.0
	for one: Array in [["coconut", -3.9, -9.0, 1.2], ["coconut_b", 3.0, -11.0, 1.3], ["taal", 0.4, -15.0, 1.1], ["bush", -0.9, -7.6, 0.9], ["bush_hibiscus", 4.4, -7.2, 0.9], ["coconut", 8.4, -12.0, 1.1]]:
		stage.call("add_nature", one[0], Vector3(one[1], low, one[2]), one[3], one[1] * 1.7)
	stage.call("add_clouds", 4, 13.0, -48.0)
	add_effects()


## Water with stones and small fish, and over it panes of clear glass between golden seams.
func _glass_floor() -> void:
	surface = FLOOR.y - DEEP
	put("glass_frame", FLOOR, 1.0, 0.0, self)
	stage.call("add_water", FLOOR - Vector3(0.0, DEEP, 0.0), Vector2(8.9, 6.9), false, Color("1B7F93"), Color("7FD6D2"), false)
	for k in 9:
		stage.call("add_nature", "rock_a" if k % 2 == 0 else "rock_b", FLOOR + Vector3(4.2 * sin(k * 2.3), -DEEP - 0.12, 2.9 * cos(k * 1.7)), 0.22 + 0.05 * (k % 3), k * 1.3, self)
	for k in (3 if _low else 6):
		var lily := stage.call("add_nature", "lily_pad", FLOOR + Vector3(3.6 * sin(k * 1.9 + 0.6), -DEEP + 0.03, 2.5 * cos(k * 2.6)), 0.55, k * 2.0, self) as Node3D
		lily.set_meta("moves", true)
	# The banks of the pool below, seen only from the side.
	for side: float in [-1.0, 1.0]:
		stage.call("add_nature", "rock_c", FLOOR + Vector3(side * 5.6, -0.6, 2.2), 0.9, side, self)
	var pane := PlaneMesh.new()
	pane.size = Vector2(9.0, 7.0)
	var glass := MeshInstance3D.new()
	glass.name = "Glass"
	glass.mesh = pane
	glass.position = FLOOR + Vector3(0.0, 0.003, 0.0)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# No real mirror (phones): the sky's light grows towards the edge of sight, and two soft bars of the windows lie on it.
	glass.material_override = made("""
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
varying vec3 at;
void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float flat_ = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 eye = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float slant = at.x * 0.55 + at.z * 0.45 + eye.x * 0.35;
	float bar = smoothstep(0.30, 0.0, abs(fract(slant * 0.22) - 0.5) - 0.10) * 0.16 + smoothstep(0.05, 0.0, abs(fract(slant * 0.22 + 0.32) - 0.5) - 0.02) * 0.14;
	ALBEDO = mix(vec3(0.86, 0.97, 1.0), vec3(1.0, 0.97, 0.88), flat_);
	ALPHA = clamp(0.06 + bar + flat_ * 0.55, 0.0, 0.72);
}
""")
	add_child(glass)


## In a blink it stands there: no smoke, no rays, nothing that makes it so is shown.
func appear() -> void:
	throne.visible = true
