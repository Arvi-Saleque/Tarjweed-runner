extends RefCounted
## VehicleModel - the premium vehicles (assets/premium/vehicles/learning, made
## by tools/blender/vehicles from downloaded models). Gives back the same kind
## of Node3D as VehicleBuilder (front -Z, ground or waterline y = 0) with the
## same metadata, and a little more, for a rider who really holds on:
##   "fit"     true: made to the child's size, no extra scaling
##   "grips"   [left, right] Node3D under the hands
##   "feet"    [left, right] Node3D under the feet
##   "wheel_radius", "steering" (turns round its column), "prop"
##
## One material for all of them: the village's strip atlas times the vertex
## colour; the vertex alpha says what a face is made of (paint, second colour,
## shiny, lamp, matt), so the garage colour needs no second draw call.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const DIR := "res://assets/premium/vehicles/learning/"
const ATLAS := "res://assets/premium/village/T_Village.png"
## Garage kind (or plane id) -> [riding pose, how far the steering column leans back].
const KINDS := {"jeep": ["drive", 62.0], "bicycle": ["pedal", 29.8], "dingi": ["row", 0.0], "small": ["fly", 0.0],
	"mini": ["drive", 58.0], "sports": ["drive", 62.0], "pickup": ["drive", 55.0], "cng": ["scooter", 26.0], "scooter": ["scooter", 14.0], "motorbike": ["scooter", 24.0], "rickshaw": ["pedal", 22.0],
	"painted": ["row", 0.0], "sail": ["row", 0.0], "fishing": ["row", 0.0]}
const WHEELS := {"jeep": 0.36, "mini": 0.315, "sports": 0.30, "pickup": 0.335, "cng": 0.285, "bicycle": 0.33, "rickshaw": 0.335, "scooter": 0.235, "motorbike": 0.325}
const BOATS := {"dingi": 3.5, "painted": 3.6, "sail": 3.7, "fishing": 3.8}

const SHADER := """
shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform vec3 paint : source_color = vec3(1.0);
uniform vec3 second : source_color = vec3(1.0);
void vertex() {
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	}
}
void fragment() {
	float is_paint = 1.0 - step(0.12, COLOR.a);
	float is_second = step(0.12, COLOR.a) * (1.0 - step(0.37, COLOR.a));
	float lamp = step(0.62, COLOR.a) * (1.0 - step(0.87, COLOR.a));
	float gloss = 1.0 - step(0.87, COLOR.a);
	vec3 c = texture(atlas, UV).rgb * COLOR.rgb;
	c *= mix(vec3(1.0), paint, is_paint) * mix(vec3(1.0), second, is_second);
	// Clear coat: the sky and the ground lie on the paint, most where it turns away.
	vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	float away = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float sky = smoothstep(0.05, 0.75, dot(reflect(-VIEW, NORMAL), up));
	float coat = gloss * (1.0 - lamp) * (0.05 + 0.42 * away * away * away) * sky;
	ALBEDO = mix(c, vec3(0.90, 0.96, 1.0), coat);
	EMISSION = c * lamp * 0.75;
	ROUGHNESS = mix(0.85, 0.30, gloss);
	SPECULAR = mix(0.2, 0.55, gloss);
}
"""

static var _shader: Shader
static var _materials: Dictionary = {}
static var _glass: StandardMaterial3D


static func has(kind: String) -> bool:
	return KINDS.has(kind) and ResourceLoader.exists(DIR + kind + ".glb")


static func material(paint: Color, second: Color = Color.WHITE) -> ShaderMaterial:
	var key := paint.to_html() + second.to_html()
	if not _materials.has(key):
		if _shader == null:
			_shader = Shader.new()
			_shader.code = SHADER
		var m := ShaderMaterial.new()
		m.shader = _shader
		m.set_shader_parameter("atlas", load(ATLAS))
		m.set_shader_parameter("paint", paint)
		m.set_shader_parameter("second", second)
		_materials[key] = m
	return _materials[key]


static func glass() -> StandardMaterial3D:
	if _glass == null:
		_glass = StandardMaterial3D.new()
		_glass.albedo_color = Color(0.72, 0.90, 1.0, 0.26)
		_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
		_glass.roughness = 0.08
		_glass.metallic_specular = 0.8
	return _glass


## A finished vehicle; root is filled in and given back.
static func build(root: Node3D, kind: String, paint: Color, second: Color = Color.WHITE) -> Node3D:
	var low := GraphicsSettings.get_level() == "low"
	var model := (load(DIR + kind + ("_low" if low else "") + ".glb") as PackedScene).instantiate() as Node3D
	root.add_child(model)
	for node: Node in model.find_children("*", "", true, true):
		node.owner = null   # parts move to their hinges below
	var look := material(paint, second)
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		var part := node as MeshInstance3D
		var clear := String(part.name).begins_with("glass")
		part.material_override = glass() if clear else look
		if clear:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.set_meta("fit", true)
	root.set_meta("pose", KINDS[kind][0])
	root.set_meta("seat", _at(model, "seat"))
	var spots := {}
	for spot: String in ["grip_l", "grip_r", "foot_l", "foot_r"]:
		spots[spot] = model.get_node_or_null("at_" + spot)
	var lean := deg_to_rad(float(KINDS[kind][1]))
	root.set_meta("wheel_radius", float(WHEELS.get(kind, 0.34)))
	match kind:
		"jeep", "mini", "sports", "pickup":
			var wheels: Array = []
			for wheel: String in ["fl", "fr", "bl", "br"]:
				var node := model.get_node("wheel_" + wheel) as Node3D
				wheels.append(node)
				if wheel.begins_with("f"):
					(root.get_meta("steer") as Array).append(_hinge(node, 0.0))
			root.set_meta("wheels", wheels)
			var column := _hinge(model.get_node("steering") as Node3D, lean)
			root.set_meta("steering", column)
			for spot: String in ["grip_l", "grip_r"]:
				_move_to(spots[spot], column)
		"bicycle", "rickshaw", "cng", "scooter", "motorbike":
			var fork := _hinge(model.get_node("fork") as Node3D, lean)
			(root.get_meta("steer") as Array).append(fork)
			for node: Node in [model.get_node("wheel_f"), spots["grip_l"], spots["grip_r"]]:
				_move_to(node, fork)
			var turning: Array = [fork.get_node("wheel_f")]
			for wheel: String in ["wheel_r", "wheel_bl", "wheel_br"]:
				if model.has_node(wheel):
					turning.append(model.get_node(wheel))
			root.set_meta("wheels", turning)
			if model.has_node("crank"):
				_pedals(root, model, spots)
		"dingi", "painted", "sail", "fishing":
			var paddle := model.get_node("paddle") as Node3D
			root.set_meta("paddle", paddle)
			root.set_meta("boat_length", float(BOATS[kind]))
			root.set_meta("mast", _at(model, "mast"))
			# Nobody rows yet: it lies over the two seats.
			paddle.transform = Transform3D(Basis(Vector3.UP, 0.10) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0.24, 0.335, -0.12))
			for spot: String in ["grip_top", "grip_low", "blade"]:
				_move_to(model.get_node("at_" + spot), paddle, false)
		"small":
			var prop := model.get_node("prop") as Node3D
			root.set_meta("prop", prop)
			root.set_meta("disc", model.get_node("glass_disc"))
			root.set_meta("pipes", [_at(model, "pipe_l"), _at(model, "pipe_r")])
	root.set_meta("sticker_at", _at(model, "sticker"))
	root.set_meta("grips", [spots["grip_l"], spots["grip_r"]])
	root.set_meta("feet", [spots["foot_l"], spots["foot_r"]])
	return root


static func _pedals(root: Node3D, model: Node3D, spots: Dictionary) -> void:
	var crank := model.get_node("crank") as Node3D
	root.set_meta("pedals", crank)
	var level: Array = []
	for side: String in ["l", "r"]:
		var pedal := model.get_node("pedal_" + side) as Node3D
		_move_to(pedal, crank)
		level.append(pedal)
		var foot := Node3D.new()
		# The ball of the foot rests on the pedal.
		foot.position = Vector3(0.0, 0.015, 0.0)
		pedal.add_child(foot)
		spots["foot_" + side] = foot
	root.set_meta("level", level)


static func _at(model: Node3D, spot: String) -> Vector3:
	var node := model.get_node_or_null("at_" + spot) as Node3D
	return node.position if node else Vector3.ZERO


## Puts a part on a hinge: turning the given node round its Y turns the part
## round an axis that leans back by `lean`.
static func _hinge(part: Node3D, lean: float) -> Node3D:
	var tilt := Node3D.new()
	tilt.position = part.position
	tilt.rotation.x = lean
	part.get_parent().add_child(tilt)
	var hinge := Node3D.new()
	tilt.add_child(hinge)
	part.get_parent().remove_child(part)
	part.position = Vector3.ZERO
	part.rotation.x = -lean
	hinge.add_child(part)
	return hinge


## Hangs a node under another one, keeping its place (both still at rest).
## stay false: its place is already written in the new parent's space.
static func _move_to(node: Node, parent: Node3D, stay: bool = true) -> void:
	var here := _to_top(node as Node3D)
	var there := _to_top(parent)
	node.get_parent().remove_child(node)
	parent.add_child(node)
	if stay:
		(node as Node3D).transform = there.affine_inverse() * here


static func _to_top(node: Node3D) -> Transform3D:
	var at := node.transform
	var up := node.get_parent()
	while up is Node3D:
		at = (up as Node3D).transform * at
		up = up.get_parent()
	return at
