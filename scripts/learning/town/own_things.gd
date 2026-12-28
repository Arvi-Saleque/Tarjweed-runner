extends RefCounted
## OwnThings - what a child has made with its own hands in the town of books, wherever it is shown again: on the reward page, on
## the bicycle, in "আমার গ্রাম". Kept by the games themselves (my_pot by shape_potter and shape_paint).

const JAR := "res://assets/premium/village/pot_clay.glb"
const POT_KEY := "my_pot"
## The glazes a jar can have (shape_paint), and its patterns: 0 none, 1 stars, 2 flowers, 3 leaves, 4 zigzag.
const COLOURS: Array[Color] = [Color("1FA8A0"), Color("F2B63C"), Color("3FA34D"), Color("3D74C9"), Color("D8483E")]
const CLAY := Color("C77648")
const PATTERNS := 5
## Clay or glaze, with two painted bands round the shoulder and the foot; the belly stays free for the letters.
const GLAZE := """
shader_type spatial;
uniform vec3 color : source_color = vec3(0.78, 0.46, 0.28);
uniform vec3 paint : source_color = vec3(1.0, 0.95, 0.80);
uniform float roughness = 0.7;
uniform float tall = 0.0;
uniform int pattern = 0;
varying vec3 at;
void vertex() { at = VERTEX; }
float shape(vec2 uv) {                      // uv: -1..1 in one cell
	float r = length(uv);
	float a = atan(uv.y, uv.x);
	if (pattern == 1) { return step(r, 0.58 * (0.72 + 0.28 * cos(8.0 * a))); }
	if (pattern == 2) { return step(r, 0.66 * (0.35 + 0.65 * abs(cos(2.5 * a + 0.8)))) * step(0.17, r); }
	if (pattern == 3) { vec2 q = mat2(vec2(0.76, 0.64), vec2(-0.64, 0.76)) * uv; return step(abs(q.x), 0.30 * (1.0 - q.y * q.y * 1.6)) * step(0.05, abs(q.x)); }
	return step(abs(uv.y - (abs(uv.x) * 2.0 - 1.0) * 0.55), 0.24);
}
float band(float h, float middle, float half_, float many) {
	float v = (h - middle) / half_;
	if (abs(v) > 1.35) { return 0.0; }
	if (abs(v) > 1.12) { return 1.0; }
	if (abs(v) > 1.0) { return 0.0; }
	return shape(vec2(fract((atan(at.x, at.z) / 6.2831853 + 0.5) * many) * 2.0 - 1.0, v));
}
void fragment() {
	float h = at.y / (1.015 + 0.75 * tall);
	float p = pattern == 0 ? 0.0 : max(band(h, 0.755, 0.075, 12.0), band(h, 0.135, 0.065, 12.0));
	ALBEDO = mix(color, paint, p);
	ROUGHNESS = roughness;
	SPECULAR = 0.45;
}
"""
static var _shader: Shader


static func pot() -> Dictionary:
	var kept: Variant = SaveManager.get_setting(POT_KEY, {})
	return kept if kept is Dictionary else {}


static func glaze_of(of: Dictionary) -> Color:
	return COLOURS[int(of["glaze"])].darkened(0.12) if of.has("glaze") else CLAY


## The clay of a jar: set its shader parameters to change it.
static func clay(of: Dictionary, color: Color, gloss: float) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = GLAZE
	var made := ShaderMaterial.new()
	made.shader = _shader
	made.set_shader_parameter("color", color)
	made.set_shader_parameter("roughness", 1.0 - gloss)
	made.set_shader_parameter("tall", float(of.get("tall", 0.0)))
	made.set_shader_parameter("pattern", int(of.get("pattern", 0)))
	return made


static func form(skin: MeshInstance3D, of: Dictionary) -> void:
	for k: String in ["tall", "wide", "neck"]:
		skin.set("blend_shapes/" + k, float(of.get(k, 0.0)))


## The child's jar as it was painted, its letters in white fields round the belly; it stands on its foot.
static func pot_node(size: float = 1.0) -> Node3D:
	var of := pot()
	var node := (load(JAR) as PackedScene).instantiate() as Node3D
	node.scale = Vector3.ONE * size
	var skin := node.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	skin.material_override = clay(of, glaze_of(of), 0.78 if of.has("glaze") else 0.3)
	form(skin, of)
	var belly := 0.54 + 0.21 * float(of.get("wide", 0.0))
	var medals: Array = of.get("medals", [])
	for i in medals.size():
		var turn := (float(i) - (medals.size() - 1) * 0.5) * 0.95
		var out := Vector3(sin(turn), 0.0, cos(turn))
		var at := out * (belly + 0.02) + Vector3(0.0, 0.42 + 0.30 * float(of.get("tall", 0.0)), 0.0)
		var chip := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.top_radius = 0.20
		disc.bottom_radius = 0.20
		disc.height = 0.04
		disc.radial_segments = 24
		disc.rings = 1
		chip.mesh = disc
		var face := StandardMaterial3D.new()
		face.albedo_color = Color("FFFBEA").lerp(COLOURS[int(medals[i][1])], 0.45)
		chip.material_override = face
		chip.position = at
		chip.basis = Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, PI * 0.5)
		node.add_child(chip)
		var word := Label3D.new()
		word.text = str(ListenManager.get_letter(str(medals[i][0])).get("letter", ""))
		word.font = UITheme.font_arabic
		word.font_size = 96
		word.pixel_size = 0.0022
		word.modulate = Color("14392B")
		word.outline_size = 0
		word.position = at + out * 0.03
		word.rotation.y = turn
		node.add_child(word)
	return node


## A picture of a keepsake that is the child's own work (null: it has none, or never made it). `on` keeps the little stage alive.
static func picture(on: Node, look: String) -> Texture2D:
	if look == "c_s2_l09":
		return _seal(on)
	if look == "c_s2_l14":
		return sky(on, Vector2i(384, 160), Vector2i(384, 384)) if has_sky() else null
	if look != "c_s2_l08" or not pot().has("glaze"):
		return null
	var view := SubViewport.new()
	view.size = Vector2i(384, 384)
	view.transparent_bg = true
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	on.add_child(view)
	var eye := Camera3D.new()
	view.add_child(eye)
	eye.fov = 30.0
	eye.look_at_from_position(Vector3(0.0, 1.5, 3.9), Vector3(0.0, 0.66, 0.0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_energy = 1.1
	view.add_child(sun)
	var air := WorldEnvironment.new()
	air.environment = Environment.new()
	air.environment.background_mode = Environment.BG_CLEAR_COLOR
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color = Color(0.86, 0.88, 0.95)
	air.environment.ambient_light_energy = 0.75
	view.add_child(air)
	view.add_child(pot_node(1.0 - 0.28 * float(pot().get("tall", 0.0))))
	return view.get_texture()


## The child's own seal: its wax, its letter.
static func _seal(on: Node) -> Texture2D:
	var mine: Variant = SaveManager.get_setting("my_seal", {})
	if not mine is Dictionary or not (mine as Dictionary).has("item"):
		return null
	var view := SubViewport.new()
	view.size = Vector2i(384, 384)
	view.transparent_bg = true
	on.add_child(view)
	var wax := TextureRect.new()
	wax.texture = load("res://assets/premium/ui/play/T_TownWax%s.webp" % ["", "B", "C"][clampi(int(mine.get("wax", 0)), 0, 2)])
	wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wax.size = Vector2(384, 384)
	view.add_child(wax)
	var text := str(ListenManager.get_letter(str(mine["item"])).get("letter", ""))
	var ink: Rect2 = preload("res://scripts/learning/premium/lesson_card.gd").ink_of(UITheme.font_arabic, text, 100)
	var big := floorf(100.0 * minf(176.0 / maxf(1.0, ink.size.x), 154.0 / maxf(1.0, ink.size.y)))
	var word := Label.new()
	word.text = text
	word.text_direction = Control.TEXT_DIRECTION_RTL
	word.add_theme_font_override("font", UITheme.font_arabic)
	word.add_theme_font_size_override("font_size", int(big))
	word.add_theme_color_override("font_color", Color("14392B"))
	word.position = Vector2(192, 192) - ink.get_center() * big / 100.0
	view.add_child(word)
	return view.get_texture()


static func has_sky() -> bool:
	var mine: Variant = SaveManager.get_setting("my_sky", {})
	return mine is Dictionary and not (mine as Dictionary).is_empty()


## The night the child has painted (2.14), `size` large, in the middle of a picture `room` large, with a golden rim if there is room for one.
static func sky(on: Node, size: Vector2i, room: Vector2i) -> Texture2D:
	var view := SubViewport.new()
	view.size = room
	view.transparent_bg = true
	on.add_child(view)
	var at := Vector2(room - size) * 0.5
	if room.y > size.y:
		var rim := Panel.new()
		rim.add_theme_stylebox_override("panel", preload("res://scripts/ui/kid_ui.gd").make_style(Color("F2B63C"), Color("8A5A14"), 4, 14, 0))
		rim.position = at + Vector2(0, -8)
		rim.size = Vector2(size) + Vector2(0, 16)
		view.add_child(rim)
	var pic: Control = (load("res://scripts/learning/town/shape_sky.gd") as GDScript).call("picture", Vector2(size) - (Vector2(16, 0) if room.y > size.y else Vector2.ZERO), room.y == size.y)
	pic.position = at + (Vector2(8, 0) if room.y > size.y else Vector2.ZERO)
	view.add_child(pic)
	return view.get_texture()
