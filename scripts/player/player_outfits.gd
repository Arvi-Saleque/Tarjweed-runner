extends RefCounted
## PlayerOutfits - Bangladeshi kid outfits for the runner.
##
## Every outfit is made in code from a model that is already in
## assets/Characters/nature_variants (no new art files):
##   bd_panjabi - Kimono_Male model: white panjabi + pajama, white tupi.
##   bd_lungi   - Kimono_Male model: check lungi, mustard fotua, red gamchha.
##   bd_school  - Cowboy_Male model: white shirt, navy pants, navy tie.
##   bd_salwar      - Witch model: salwar-kameez with long sleeves and a hijab.
##   bd_frock       - Witch model: frock with leggings and an orna (scarf).
##   bd_school_girl - Witch model: school tunic, white belt, salwar, hijab.
##
## Each outfit has four colours to pick from (COLOR_CHOICES). In LOOKS the
## word "main" stands for the picked colour, "main_dark" / "main_light" for a
## darker / lighter shade of it. The pick is kept in the hero profile
## (scripts/story/hero_profile.gd, setting "hero_profile").
##
## How it works:
##   1. Each surface of the model is found by its material name (Clothes,
##      Band, Pants ...) and gets a new colour.
##   2. Where only part of a surface changes (lungi below the waist, the
##      cowboy hat on the head), the shader needs to know where a pixel sits
##      on the standing body. The mesh is copied once with its standing-pose
##      position stored in UV / UV2, so the pattern moves with the body.
##   3. Small extra pieces (tupi, tie) hang on the Head / Torso bones.
##
## Heights below are in the model's own units (feet at 0, head top at ~3.1).

const DEFAULT_OUTFIT := "bd_panjabi"
const DEFAULT_GIRL_OUTFIT := "bd_salwar"
const BOY_OUTFITS: Array[String] = ["bd_panjabi", "bd_lungi", "bd_school"]
const GIRL_OUTFITS: Array[String] = ["bd_salwar", "bd_frock", "bd_school_girl"]
const OUTFIT_ORDER: Array[String] = [
	"bd_panjabi", "bd_lungi", "bd_school", "bd_salwar", "bd_frock", "bd_school_girl",
]
const OUTFIT_TITLES_BN: Dictionary = {
	"bd_panjabi": "পাঞ্জাবি",
	"bd_lungi": "লুঙ্গি",
	"bd_school": "স্কুল ড্রেস",
	"bd_salwar": "সালোয়ার-কামিজ",
	"bd_frock": "ফ্রক",
	"bd_school_girl": "স্কুল ড্রেস",
}
const HERO_PROFILE_KEY := "hero_profile"

## The witch model's own dark body colour (kept on the face and hands).
const SKIN_DARK := Color(0.12, 0.12, 0.12)
## Warm brown skin for every hero (the models ship with black skin).
const SKIN_TONE := Color(0.72, 0.47, 0.32)
## Eyes and brows (the "Face" surface): dark on the brown skin.
const EYE_DARK := Color(0.12, 0.07, 0.06)
const HAIR_BLACK := Color(0.09, 0.06, 0.05)
const SALWAR_CREAM := Color(0.97, 0.95, 0.89)
const TRIM_GOLD := Color(0.95, 0.76, 0.28)
const LEGGING_WHITE := Color(0.95, 0.95, 0.93)
const HAIR_BROWN := Color(0.16, 0.10, 0.07)
const SANDAL_BROWN := Color(0.30, 0.17, 0.09)

## Four colours per outfit: [Bangla name, colour]. The first is the default.
const COLOR_CHOICES: Dictionary = {
	"bd_panjabi": [
		["সাদা", Color(0.95, 0.92, 0.84)], ["আকাশি", Color(0.62, 0.80, 0.95)],
		["সবুজ", Color(0.56, 0.78, 0.52)], ["মেরুন", Color(0.55, 0.13, 0.19)],
	],
	"bd_lungi": [
		["হলুদ", Color(0.93, 0.66, 0.20)], ["কমলা", Color(0.95, 0.48, 0.16)],
		["সবুজ", Color(0.30, 0.64, 0.36)], ["নীল", Color(0.27, 0.46, 0.80)],
	],
	"bd_school": [
		["নেভি", Color(0.10, 0.15, 0.33)], ["খয়েরি", Color(0.36, 0.22, 0.12)],
		["সবুজ", Color(0.14, 0.35, 0.20)], ["কালো", Color(0.09, 0.09, 0.10)],
	],
	"bd_salwar": [
		["গোলাপি", Color(0.95, 0.55, 0.70)], ["নীল", Color(0.30, 0.50, 0.85)],
		["সবুজ", Color(0.35, 0.70, 0.45)], ["বেগুনি", Color(0.56, 0.36, 0.76)],
	],
	"bd_frock": [
		["লাল", Color(0.88, 0.22, 0.22)], ["গোলাপি", Color(0.96, 0.52, 0.68)],
		["হলুদ", Color(0.98, 0.80, 0.24)], ["আকাশি", Color(0.50, 0.75, 0.96)],
	],
	"bd_school_girl": [
		["আকাশি", Color(0.55, 0.75, 0.95)], ["নীল", Color(0.20, 0.35, 0.70)],
		["সবুজ", Color(0.25, 0.55, 0.35)], ["মেরুন", Color(0.52, 0.13, 0.19)],
	],
}

## Festival gifts (scripts/family/festival.gd GIFT_COLOR_INDEX): the two Eid
## colours (4 and 5) and the Pohela Boishakh red (6).
const FESTIVE_COLORS: Array = [
	["ঈদের সোনালি", Color(0.93, 0.74, 0.25)],
	["ঈদের পান্না", Color(0.05, 0.55, 0.42)],
	["বৈশাখী লাল", Color(0.80, 0.11, 0.13)],
]

const PANJABI_WHITE := Color(0.97, 0.96, 0.91)
const PANJABI_BELT := Color(0.91, 0.90, 0.85)
const TUPI_WHITE := Color(0.99, 0.99, 0.96)
const TUPI_RIM := Color(0.86, 0.82, 0.68)
const FOTUA_MUSTARD := Color(0.93, 0.66, 0.20)
const LUNGI_BLUE := Color(0.13, 0.25, 0.55)
const LUNGI_GREEN := Color(0.12, 0.46, 0.32)
const LUNGI_LINE := Color(0.92, 0.92, 0.86)
const GAMCHHA_RED := Color(0.78, 0.14, 0.12)
const GAMCHHA_DARK := Color(0.52, 0.06, 0.08)
const SHIRT_WHITE := Color(0.96, 0.97, 0.98)
const SHIRT_FRONT := Color(0.93, 0.94, 0.95)
const SCHOOL_NAVY := Color(0.10, 0.15, 0.33)
const SHOE_BLACK := Color(0.07, 0.06, 0.06)

## Per outfit, per material name. Keys a surface can use:
##   color      - main colour (above "split" when a split is set)
##   hide       - true hides the whole surface
##   hide_above - hides the part above this height
##   split      - below this height use "low" (and "plaid" when given)
##   low        - colour below the split
##   plaid      - [wide stripe colour, thin line colour] check pattern
##   check_size - size of one check square
## A material name that is not listed keeps the model's own colour.
const LOOKS: Dictionary = {
	"bd_panjabi": {
		"Clothes": {"color": "main"},
		# Waist band stays as a belt; the red head band goes under the tupi.
		"Band": {"color": "main_dark", "hide_above": 2.5},
		"Skin": {"color": SKIN_TONE},
	},
	"bd_lungi": {
		"Clothes": {
			"color": "main",
			"split": 1.15,
			"low": LUNGI_BLUE,
			"plaid": [LUNGI_GREEN, LUNGI_LINE],
			"check_size": 0.17,
		},
		# Waist band + head band become a red check gamchha.
		"Band": {
			"color": GAMCHHA_RED,
			"plaid": [GAMCHHA_DARK, LUNGI_LINE],
			"check_size": 0.09,
		},
		"Skin": {"color": SKIN_TONE},
	},
	"bd_school": {
		"Jacket": {"color": SHIRT_WHITE},
		"Top": {"color": SHIRT_FRONT},
		"Scarf": {"color": SHIRT_WHITE},
		"Pants": {"color": "main"},
		# Brown parts: the hat on the head goes away, the belt turns black.
		"HatBrown": {"color": SHOE_BLACK, "hide_above": 2.6},
		"HatLightBrown": {"hide": true},
		# "Hair" on this model is a moustache: not for a school kid.
		"Hair": {"hide": true},
		"Skin": {"color": SKIN_TONE},
	},
	# Girls (Witch model). Clothes = the long dress, Belt = waist belt and the
	# hat band, Gold = trims, Hat = the witch hat, Hair = long hair.
	# On "Skin": legs below "leg_y" become salwar / leggings, feet below
	# "foot_y" become sandals, and arms between "sleeve_x" become sleeves.
	"bd_salwar": {
		"Clothes": {"color": "main"},
		"Belt": {"color": "main_dark", "hide_above": 2.3},
		"Gold": {"color": TRIM_GOLD},
		"Hat": {"hide": true},
		"Hair": {"hide": true},
		"Skin": {
			"color": SKIN_TONE, "leg_y": 0.74, "legs": SALWAR_CREAM,
			"foot_y": 0.13, "feet": SANDAL_BROWN, "sleeve_x": [0.6, 1.36], "sleeve": "main",
		},
	},
	"bd_frock": {
		"Clothes": {"color": "main", "split": 0.86, "low": "main_light"},
		"Belt": {"color": "main_light", "hide_above": 2.3},
		"Gold": {"color": "main_light"},
		"Hat": {"hide": true},
		"Hair": {"color": HAIR_BROWN},
		"Skin": {
			"color": SKIN_TONE, "leg_y": 0.74, "legs": LEGGING_WHITE,
			"foot_y": 0.13, "feet": SANDAL_BROWN,
		},
	},
	"bd_school_girl": {
		"Clothes": {"color": "main"},
		"Belt": {"color": SHIRT_WHITE, "hide_above": 2.3},
		"Gold": {"color": "main_dark"},
		"Hat": {"hide": true},
		"Hair": {"hide": true},
		"Skin": {
			"color": SKIN_TONE, "leg_y": 0.74, "legs": SHIRT_WHITE,
			"foot_y": 0.13, "feet": SHOE_BLACK, "sleeve_x": [0.6, 1.36], "sleeve": "main",
		},
	},
}

## Extra pieces hung on bones.
const EXTRAS: Dictionary = {
	"bd_panjabi": [{"bone": "Head", "shape": "hair"}, {"bone": "Head", "shape": "tupi"}],
	"bd_lungi": [{"bone": "Head", "shape": "hair"}],
	"bd_school": [{"bone": "Head", "shape": "hair"}, {"bone": "Torso", "shape": "tie"}],
	"bd_salwar": [{"bone": "Head", "shape": "hijab"}, {"bone": "Torso", "shape": "hijab_drape"}],
	"bd_frock": [{"bone": "Torso", "shape": "orna"}],
	"bd_school_girl": [{"bone": "Head", "shape": "hijab_white"}, {"bone": "Torso", "shape": "hijab_drape_white"}],
}

const CLOTH_SHADER_CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec4 high_color : source_color = vec4(1.0);
uniform vec4 low_color : source_color = vec4(1.0);
uniform vec4 stripe_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 line_color : source_color = vec4(1.0);
uniform float split_y = -100.0;
uniform float hide_above_y = 100.0;
uniform float use_plaid = 0.0;
uniform float check_size = 0.17;
uniform float roughness_value = 0.9;
uniform vec4 leg_color : source_color = vec4(1.0);
uniform float leg_y = -100.0;
uniform vec4 foot_color : source_color = vec4(1.0);
uniform float foot_y = -100.0;
uniform vec4 sleeve_color : source_color = vec4(1.0);
uniform vec2 sleeve_x = vec2(100.0, 100.0);

// Standing-pose position, stored in UV (x, y) and UV2 (z) by player_outfits.gd.
varying vec3 bind_pos;

void vertex() {
	bind_pos = vec3(UV.x, UV.y, UV2.x);
}

float band(float c, float width) {
	return step(fract(c), width);
}

void fragment() {
	if (bind_pos.y > hide_above_y) {
		discard;
	}
	vec3 col = high_color.rgb;
	if (bind_pos.y < split_y) {
		col = low_color.rgb;
		if (use_plaid > 0.5) {
			float around = atan(bind_pos.x, bind_pos.z) / 6.2832 * 2.4;
			float u = around / check_size;
			float v = bind_pos.y / check_size;
			col = mix(col, stripe_color.rgb, max(band(u, 0.30), band(v, 0.30)) * 0.85);
			col = mix(col, line_color.rgb, max(band(u + 0.5, 0.07), band(v + 0.5, 0.07)));
		}
	}
	float side = abs(bind_pos.x);
	if (side > sleeve_x.x && side < sleeve_x.y && bind_pos.y > 1.5) {
		col = sleeve_color.rgb;
	}
	if (bind_pos.y < leg_y) {
		col = leg_color.rgb;
	}
	if (bind_pos.y < foot_y) {
		col = foot_color.rgb;
	}
	// Very light cloth (white panjabi, cream) is held a little below pure
	// white, so it keeps its folds in bright sun instead of glowing.
	float top = max(col.r, max(col.g, col.b));
	col *= min(1.0, 0.78 / max(top, 0.001));
	ALBEDO = col;
	ROUGHNESS = roughness_value;
	RIM = 0.12;
	RIM_TINT = 0.3;
}
"""

## Soft shell around the head (a hijab or short hair). LOCAL is the
## shell's own position: centre of the head at 0, front of the face at +z.
##   mode 0 (hijab): an oval opening for the face with a folded rim.
##   mode 1 (hair):  only the top and back stay, with a wavy fringe.
const SHELL_SHADER_CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform vec4 shell_color : source_color = vec4(1.0);
uniform float mode = 0.0;
uniform vec4 face_oval = vec4(0.0, -0.03, 0.37, 0.35);

varying vec3 local_pos;

void vertex() {
	local_pos = VERTEX;
}

void fragment() {
	vec3 col = shell_color.rgb;
	if (mode < 0.5) {
		vec2 d = (local_pos.xy - face_oval.xy) / face_oval.zw;
		float o = dot(d, d);
		if (local_pos.z > 0.12 && o < 1.0) {
			discard;
		}
		// Folded edge around the face, a little darker.
		float edge = (local_pos.z > 0.05) ? (1.0 - smoothstep(1.0, 1.55, o)) : 0.0;
		col *= 1.0 - 0.16 * edge;
	} else {
		float back = smoothstep(0.45, -0.45, local_pos.z);
		float cut = 0.25 - 0.47 * back + 0.035 * sin(local_pos.x * 22.0) * (1.0 - back);
		if (local_pos.y < cut) {
			discard;
		}
	}
	float top = max(col.r, max(col.g, col.b));
	col *= min(1.0, 0.78 / max(top, 0.001));
	ALBEDO = col;
	ROUGHNESS = (mode < 0.5) ? 0.95 : 0.55;
	RIM = 0.12;
	RIM_TINT = 0.3;
}
"""

static var _cloth_shader: Shader = null
static var _shell_shader: Shader = null
static var _smile_shader: Shader = null
static var _shell_meshes: Dictionary = {}
static var _bind_uv_meshes: Dictionary = {}


static func is_outfit(outfit_id: String) -> bool:
	return OUTFIT_ORDER.has(outfit_id)


static func is_girl_outfit(outfit_id: String) -> bool:
	return GIRL_OUTFITS.has(outfit_id)


## Bangla colour names of an outfit, in order.
## After the four colours come the festival gift colours (FESTIVE_COLORS,
## indexes 4 to 6); the hero maker shows them once the gift is given.
static func get_color_names(outfit_id: String) -> Array[String]:
	var names: Array[String] = []
	for choice in _choices(outfit_id):
		names.append(str(choice[0]))
	return names


static func get_color(outfit_id: String, color_index: int) -> Color:
	var choices := _choices(outfit_id)
	if choices.is_empty():
		return Color.WHITE
	return choices[clampi(color_index, 0, choices.size() - 1)][1]


static func _choices(outfit_id: String) -> Array:
	var choices: Array = COLOR_CHOICES.get(outfit_id, []).duplicate()
	if not choices.is_empty():
		choices.append_array(FESTIVE_COLORS)
	return choices


## The colour picked in the hero profile for this outfit (0 when the
## profile is for another outfit or not made yet).
static func get_saved_color_index(outfit_id: String) -> int:
	var profile = SaveManager.get_setting(HERO_PROFILE_KEY, {})
	if profile is Dictionary and str(profile.get("outfit", "")) == outfit_id:
		return int(profile.get("color", 0))
	return 0


## Repaints the model under visual_root and adds the outfit's extra pieces.
## color_index -1 uses the colour saved in the hero profile.
static func apply(visual_root: Node, outfit_id: String, color_index: int = -1) -> void:
	if not is_outfit(outfit_id):
		outfit_id = DEFAULT_OUTFIT
	if color_index < 0:
		color_index = get_saved_color_index(outfit_id)
	var main := get_color(outfit_id, color_index)
	# Premium kid models (scripts/player/kid_character.gd) wear their own
	# clothes; only the cloth colour changes.
	if visual_root.has_method("set_cloth_color"):
		visual_root.call("set_cloth_color", main)
		return
	var palette := {
		"main": main,
		"main_dark": main.darkened(0.18),
		"main_light": main.lerp(Color.WHITE, 0.62),
	}
	var looks := _resolve_looks(LOOKS.get(outfit_id, {}), palette)
	if not looks.has("Face"):
		looks["Face"] = {"color": EYE_DARK}
	var extras: Array = EXTRAS.get(outfit_id, []).duplicate()
	extras.append({"bone": "Head", "shape": "smile"})
	var extras_done := false
	for mesh_instance in _find_mesh_instances(visual_root):
		_paint_mesh(mesh_instance, looks)
		if not extras_done and mesh_instance.skin != null:
			_add_extras(mesh_instance, extras, palette)
			extras_done = true


## Replaces the words "main", "main_dark", "main_light" with real colours.
static func _resolve_looks(looks: Dictionary, palette: Dictionary) -> Dictionary:
	var out := {}
	for surface_name in looks.keys():
		var look: Dictionary = looks[surface_name]
		var resolved := {}
		for key in look.keys():
			resolved[key] = _resolve_value(look[key], palette)
		out[surface_name] = resolved
	return out


static func _resolve_value(value: Variant, palette: Dictionary) -> Variant:
	if value is String and palette.has(value):
		return palette[value]
	if value is Array:
		var items := []
		for item in value:
			items.append(_resolve_value(item, palette))
		return items
	return value


static func _find_mesh_instances(node: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	if node is MeshInstance3D:
		found.append(node as MeshInstance3D)
	for child in node.get_children():
		found.append_array(_find_mesh_instances(child))
	return found


static func _paint_mesh(mesh_instance: MeshInstance3D, looks: Dictionary) -> void:
	var source := mesh_instance.mesh as ArrayMesh
	if source == null:
		return

	var needs_bind_uv := false
	var matched := 0
	for surface_idx in source.get_surface_count():
		var look := _look_for(looks, _surface_name(source, surface_idx))
		if look.is_empty():
			continue
		matched += 1
		if _look_needs_shader(look):
			needs_bind_uv = true

	if matched == 0:
		if OS.is_debug_build():
			var names: Array[String] = []
			for surface_idx in source.get_surface_count():
				names.append(_surface_name(source, surface_idx))
			print("[PlayerOutfits] no outfit colours matched surfaces: ", names)
		return

	# Always the copy: it also carries smooth normals (softer, rounder look).
	var mesh := _get_bind_uv_mesh(source)
	mesh_instance.mesh = mesh
	for surface_idx in mesh.get_surface_count():
		var look := _look_for(looks, _surface_name(source, surface_idx))
		if look.is_empty():
			continue
		mesh_instance.set_surface_override_material(surface_idx, _make_material(look))


static func _surface_name(mesh: ArrayMesh, surface_idx: int) -> String:
	var material := mesh.surface_get_material(surface_idx)
	if material and not material.resource_name.is_empty():
		return material.resource_name
	return mesh.surface_get_name(surface_idx)


static func _look_for(looks: Dictionary, surface_name: String) -> Dictionary:
	if looks.has(surface_name):
		return looks[surface_name]
	# Godot can add a suffix to imported names ("Clothes_001"); match the start.
	for key in looks.keys():
		if surface_name.begins_with(str(key) + "_") or surface_name.begins_with(str(key) + "."):
			return looks[key]
	return {}


static func _look_needs_shader(look: Dictionary) -> bool:
	return look.has("split") or look.has("hide_above") or look.has("plaid") \
			or look.has("leg_y") or look.has("sleeve_x")


static func _make_material(look: Dictionary) -> Material:
	if look.get("hide", false):
		var hidden := StandardMaterial3D.new()
		hidden.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		hidden.albedo_color = Color(0.0, 0.0, 0.0, 0.0)
		return hidden

	var main_color: Color = look.get("color", Color.WHITE)
	if not _look_needs_shader(look):
		var plain := StandardMaterial3D.new()
		plain.albedo_color = _soften_white(main_color)
		plain.roughness = 0.9
		plain.cull_mode = BaseMaterial3D.CULL_DISABLED
		plain.rim_enabled = true
		plain.rim = 0.12
		plain.rim_tint = 0.3
		return plain

	var material := ShaderMaterial.new()
	material.shader = _get_cloth_shader()
	material.set_shader_parameter("high_color", main_color)
	material.set_shader_parameter("low_color", look.get("low", main_color))
	material.set_shader_parameter("hide_above_y", float(look.get("hide_above", 100.0)))
	var plaid: Array = look.get("plaid", [])
	if plaid.size() >= 2:
		material.set_shader_parameter("use_plaid", 1.0)
		material.set_shader_parameter("stripe_color", plaid[0])
		material.set_shader_parameter("line_color", plaid[1])
		material.set_shader_parameter("check_size", float(look.get("check_size", 0.17)))
		# Check pattern with no split covers the whole surface.
		material.set_shader_parameter("split_y", float(look.get("split", 100.0)))
	else:
		material.set_shader_parameter("split_y", float(look.get("split", -100.0)))
	if look.has("leg_y"):
		material.set_shader_parameter("leg_y", float(look.get("leg_y", -100.0)))
		material.set_shader_parameter("leg_color", look.get("legs", main_color))
	if look.has("foot_y"):
		material.set_shader_parameter("foot_y", float(look.get("foot_y", -100.0)))
		material.set_shader_parameter("foot_color", look.get("feet", main_color))
	var sleeve_range: Array = look.get("sleeve_x", [])
	if sleeve_range.size() >= 2:
		material.set_shader_parameter("sleeve_x", Vector2(float(sleeve_range[0]), float(sleeve_range[1])))
		material.set_shader_parameter("sleeve_color", look.get("sleeve", main_color))
	return material


static func _get_cloth_shader() -> Shader:
	if _cloth_shader == null:
		_cloth_shader = Shader.new()
		_cloth_shader.code = CLOTH_SHADER_CODE
	return _cloth_shader


## Copy of the mesh with each vertex's standing-pose position in UV / UV2.
## Made once per model and reused for every run.
static func _get_bind_uv_mesh(source: ArrayMesh) -> ArrayMesh:
	if _bind_uv_meshes.has(source):
		return _bind_uv_meshes[source]
	var out := ArrayMesh.new()
	for surface_idx in source.get_surface_count():
		var arrays := source.surface_get_arrays(surface_idx)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv := PackedVector2Array()
		var uv2 := PackedVector2Array()
		uv.resize(verts.size())
		uv2.resize(verts.size())
		for i in verts.size():
			var p := verts[i]
			uv[i] = Vector2(p.x, p.y)
			uv2[i] = Vector2(p.z, 0.0)
		arrays[Mesh.ARRAY_TEX_UV] = uv
		arrays[Mesh.ARRAY_TEX_UV2] = uv2
		if not _surface_name(source, surface_idx).begins_with("Face"):
			arrays[Mesh.ARRAY_NORMAL] = _smooth_normals(verts, arrays[Mesh.ARRAY_NORMAL])
		var flags := source.surface_get_format(surface_idx) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS
		out.add_surface_from_arrays(source.surface_get_primitive_type(surface_idx), arrays, [], {}, flags)
		out.surface_set_name(surface_idx, source.surface_get_name(surface_idx))
		out.surface_set_material(surface_idx, source.surface_get_material(surface_idx))
	_bind_uv_meshes[source] = out
	return out


## The models are flat-shaded (each face its own normal). Averaging the
## normals of vertices that share a spot rounds the look off without
## changing the shape.
static func _smooth_normals(verts: PackedVector3Array, normals: PackedVector3Array) -> PackedVector3Array:
	if normals.size() != verts.size():
		return normals
	var sums := {}
	for i in verts.size():
		var key := (verts[i] * 1000.0).round()
		sums[key] = sums.get(key, Vector3.ZERO) + normals[i]
	var out := PackedVector3Array()
	out.resize(verts.size())
	for i in verts.size():
		var sum: Vector3 = sums[(verts[i] * 1000.0).round()]
		out[i] = sum.normalized() if sum.length() > 0.0001 else normals[i]
	return out


static func _add_extras(mesh_instance: MeshInstance3D, extras: Array, palette: Dictionary) -> void:
	if extras.is_empty():
		return
	var skeleton := mesh_instance.get_node_or_null(mesh_instance.skeleton) as Skeleton3D
	if skeleton == null:
		skeleton = mesh_instance.get_parent() as Skeleton3D
	if skeleton == null:
		return
	for extra in extras:
		var bone_name := str(extra.get("bone", ""))
		var bone_idx := skeleton.find_bone(bone_name)
		if bone_idx < 0:
			continue
		var attachment := BoneAttachment3D.new()
		attachment.name = "Outfit_%s" % str(extra.get("shape", "piece"))
		skeleton.add_child(attachment)
		attachment.bone_name = bone_name
		var piece := _build_piece(str(extra.get("shape", "")), palette)
		if piece == null:
			continue
		# Pieces are modelled in the standing-pose space of the mesh; the bind
		# pose moves them into the bone's own space so they follow the bone.
		piece.transform = _bind_pose(mesh_instance, skeleton, bone_idx)
		attachment.add_child(piece)


static func _bind_pose(mesh_instance: MeshInstance3D, skeleton: Skeleton3D, bone_idx: int) -> Transform3D:
	var skin := mesh_instance.skin
	if skin:
		var bone_name := skeleton.get_bone_name(bone_idx)
		for bind_idx in skin.get_bind_count():
			var bind_bone := skin.get_bind_bone(bind_idx)
			if bind_bone == bone_idx or (bind_bone < 0 and str(skin.get_bind_name(bind_idx)) == bone_name):
				return skin.get_bind_pose(bind_idx)
	return skeleton.get_bone_global_rest(bone_idx).affine_inverse()


static func _build_piece(shape: String, palette: Dictionary) -> Node3D:
	var main: Color = palette.get("main", Color.WHITE)
	match shape:
		"tupi":
			return _build_tupi()
		"hair":
			return _build_hair()
		"smile":
			return _build_smile()
		"tie":
			return _build_tie(main)
		"hijab":
			return _build_hijab(main.lerp(Color.WHITE, 0.55))
		"hijab_white":
			return _build_hijab(SHIRT_WHITE)
		"hijab_drape":
			return _build_hijab_drape(main.lerp(Color.WHITE, 0.55))
		"hijab_drape_white":
			return _build_hijab_drape(SHIRT_WHITE)
		"orna":
			return _build_orna(palette.get("main_light", Color.WHITE))
	return null


## Round white cap sitting on top of the head (head top is at ~3.13).
static func _build_tupi() -> Node3D:
	var root := Node3D.new()
	root.name = "Tupi"

	var cap := CylinderMesh.new()
	cap.top_radius = 0.56
	cap.bottom_radius = 0.62
	cap.height = 0.36
	cap.radial_segments = 28
	cap.rings = 1
	cap.material = _plain_material(TUPI_WHITE)
	root.add_child(_mesh_node("Cap", cap, Vector3(0.0, 3.05, 0.0)))

	var rim := CylinderMesh.new()
	rim.top_radius = 0.635
	rim.bottom_radius = 0.635
	rim.height = 0.07
	rim.radial_segments = 28
	rim.rings = 1
	rim.material = _plain_material(TUPI_RIM)
	root.add_child(_mesh_node("Rim", rim, Vector3(0.0, 2.90, 0.0)))
	return root


## Navy school tie on the front of the shirt (chest front is at z ~0.23).
static func _build_tie(color: Color = SCHOOL_NAVY) -> Node3D:
	var root := Node3D.new()
	root.name = "Tie"
	var tie_material := _plain_material(color)

	var knot := BoxMesh.new()
	knot.size = Vector3(0.15, 0.09, 0.06)
	knot.material = tie_material
	root.add_child(_mesh_node("Knot", knot, Vector3(0.0, 1.95, 0.225)))

	var blade := BoxMesh.new()
	blade.size = Vector3(0.12, 0.42, 0.03)
	blade.material = tie_material
	root.add_child(_mesh_node("Blade", blade, Vector3(0.0, 1.69, 0.25)))

	var tip := PrismMesh.new()
	tip.size = Vector3(0.12, 0.08, 0.03)
	tip.material = tie_material
	var tip_node := _mesh_node("Tip", tip, Vector3(0.0, 1.44, 0.25))
	tip_node.rotation.z = PI
	root.add_child(tip_node)
	return root


## Head scarf on the head (a rounded cube: y 2.10-3.13, sides at +-0.49,
## eyes on the front at y ~2.47-2.76). A soft shell sits just outside the
## head; the shader opens an oval for the face.
static func _build_hijab(color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "Hijab"
	var material := _shell_material(color, 0.0)
	var shell := _mesh_node("Scarf", _get_shell_mesh(Vector3(0.585, 0.60, 0.585)), Vector3(0.0, 2.63, -0.02))
	shell.material_override = material
	root.add_child(shell)
	return root


## A small smile and rosy cheeks on the front of the head (face at z 0.49).
static func _build_smile() -> Node3D:
	var root := Node3D.new()
	root.name = "Smile"
	var mouth := TorusMesh.new()
	mouth.inner_radius = 0.085
	mouth.outer_radius = 0.115
	mouth.rings = 20
	mouth.ring_segments = 6
	var mouth_material := ShaderMaterial.new()
	mouth_material.shader = _get_smile_shader()
	mouth.material = mouth_material
	var mouth_node := _mesh_node("Mouth", mouth, Vector3(0.0, 2.38, 0.50))
	mouth_node.rotation.x = PI * 0.5
	mouth_node.scale = Vector3(1.0, 0.35, 1.0)
	root.add_child(mouth_node)
	var cheek := SphereMesh.new()
	cheek.radius = 0.075
	cheek.height = 0.15
	cheek.radial_segments = 12
	cheek.rings = 6
	var cheek_material := _plain_material(Color(0.93, 0.47, 0.45))
	cheek_material.rim_enabled = false
	cheek.material = cheek_material
	for side in [-1.0, 1.0]:
		var node := _mesh_node("Cheek", cheek, Vector3(0.30 * side, 2.43, 0.48))
		node.scale = Vector3(1.0, 0.65, 0.35)
		root.add_child(node)
	return root


static func _get_smile_shader() -> Shader:
	if _smile_shader == null:
		_smile_shader = Shader.new()
		_smile_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
varying float keep;
void vertex() {
	keep = VERTEX.z;
}
void fragment() {
	if (keep < 0.0) {
		discard;
	}
	ALBEDO = vec3(0.36, 0.10, 0.09);
}
"""
	return _smile_shader


## Short black hair for the boys: the top and back of a shell over the head.
static func _build_hair() -> Node3D:
	var root := Node3D.new()
	root.name = "Hair"
	var shell := _mesh_node("Hair", _get_shell_mesh(Vector3(0.535, 0.545, 0.535)), Vector3(0.0, 2.63, 0.0))
	shell.material_override = _shell_material(HAIR_BLACK, 1.0)
	root.add_child(shell)
	return root


static func _shell_material(color: Color, mode: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = _get_shell_shader()
	material.set_shader_parameter("shell_color", color)
	material.set_shader_parameter("mode", mode)
	return material


## A rounded cube (superellipsoid) with smooth normals, made once per size.
static func _get_shell_mesh(half: Vector3) -> ArrayMesh:
	var key := str(half)
	if _shell_meshes.has(key):
		return _shell_meshes[key]
	var sphere := SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	sphere.radial_segments = 28
	sphere.rings = 18
	var arrays := sphere.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		var n := verts[i].normalized()
		var norm := pow(pow(absf(n.x), 4.0) + pow(absf(n.y), 4.0) + pow(absf(n.z), 4.0), 0.25)
		verts[i] = (n / maxf(norm, 0.0001)) * half
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	for idx in indices:
		tool.add_vertex(verts[idx])
	tool.index()
	tool.generate_normals()
	var mesh := tool.commit()
	_shell_meshes[key] = mesh
	return mesh


## The scarf falling over the shoulders and chest (on the Torso bone).
static func _build_hijab_drape(color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "HijabDrape"
	var drape := CylinderMesh.new()
	drape.top_radius = 0.52
	drape.bottom_radius = 0.78
	drape.height = 0.50
	drape.radial_segments = 24
	drape.rings = 1
	drape.material = _plain_material(color)
	var node := _mesh_node("Drape", drape, Vector3(0.0, 1.96, -0.02))
	node.scale = Vector3(1.0, 1.0, 0.62)
	root.add_child(node)
	return root


## Orna (long scarf): a soft ring around the neck and two ends behind.
static func _build_orna(color: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "Orna"
	var material := _plain_material(color)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.30
	ring.outer_radius = 0.46
	ring.rings = 12
	ring.ring_segments = 6
	ring.material = material
	var ring_node := _mesh_node("Ring", ring, Vector3(0.0, 2.08, 0.0))
	ring_node.scale = Vector3(1.0, 0.7, 0.72)
	ring_node.rotation.x = -0.18
	root.add_child(ring_node)
	for side in [-1.0, 1.0]:
		var tail := BoxMesh.new()
		tail.size = Vector3(0.20, 0.72, 0.05)
		tail.material = material
		var tail_node := _mesh_node("Tail", tail, Vector3(0.16 * side, 1.70, -0.27))
		tail_node.rotation.z = 0.08 * side
		root.add_child(tail_node)
	return root


static func _get_shell_shader() -> Shader:
	if _shell_shader == null:
		_shell_shader = Shader.new()
		_shell_shader.code = SHELL_SHADER_CODE
	return _shell_shader


static func _mesh_node(node_name: String, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.position = pos
	return node


static func _plain_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = _soften_white(color)
	material.roughness = 0.9
	material.rim_enabled = true
	material.rim = 0.12
	material.rim_tint = 0.3
	return material


## Holds very light colours a little below pure white (same rule as the
## cloth shader), so white clothes keep their shape in the sun.
static func _soften_white(color: Color) -> Color:
	var top: float = maxf(color.r, maxf(color.g, color.b))
	if top <= 0.78:
		return color
	var k: float = 0.78 / top
	return Color(color.r * k, color.g * k, color.b * k, color.a)
