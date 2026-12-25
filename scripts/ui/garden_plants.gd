extends RefCounted
## GardenPlants - the 28 plants of অক্ষরের বাগান (tools/blender/village/keepsakes.py): how far each
## has grown, its model, and its own flower. Seven kinds of flowers in four sets of colours, so no
## two of the 28 are alike. A plant only ever grows.
##
##   right answers   0 seed in the soil · 1 seedling · 3 big plant · 5 bud · 6 open flower

const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const SEEN_KEY := "garden_seen"
const BLOOM := 4
const STEPS: Array[int] = [1, 3, 5, 6]
const YOUNG: Array[String] = ["plant_seed", "plant_sprout", "plant_big", "plant_bud"]
const KINDS: Array[String] = ["bloom_joba", "bloom_gada", "bloom_golap", "bloom_surjo", "bloom_rongon", "bloom_shiuli", "bloom_chondro"]
const NAMES := {"bloom_joba": "জবা", "bloom_gada": "গাঁদা", "bloom_golap": "গোলাপ", "bloom_surjo": "সূর্যমুখী", "bloom_rongon": "রঙ্গন", "bloom_shiuli": "শিউলি", "bloom_chondro": "চন্দ্রমল্লিকা"}
const COLOURS := {
	"bloom_joba": [Color("E8232B"), Color("FF7FB0"), Color("FFB52E"), Color("FF6A3D")],
	"bloom_gada": [Color("FF8A1E"), Color("FFC926"), Color("E85A1A"), Color("FFE14D")],
	"bloom_golap": [Color("F0457E"), Color("D81F36"), Color("FFD27A"), Color("FFB9CF")],
	"bloom_surjo": [Color("FFC21F"), Color("FF9E2C"), Color("FFDB4A"), Color("F5802A")],
	"bloom_rongon": [Color("F2433A"), Color("FF7E4F"), Color("FF6FA3"), Color("FFC247")],
	"bloom_shiuli": [Color("FFFFFF"), Color("FFF1DC"), Color("FFE6EE"), Color("F2F0FF")],
	"bloom_chondro": [Color("A05BE0"), Color("FFD94A"), Color("FFFFFF"), Color("F58AC4")],
}
## The petals are painted in pure greys: they take `flower`; what has a colour keeps it. All of it
## sways in a light wind, more the higher it is; `push` 0..1 shakes it.
const SHADER := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 flower : source_color = vec3(1.0);
uniform float push = 0.0;
varying vec3 paint;
void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float up = VERTEX.y * VERTEX.y;
	VERTEX.x += up * (0.022 * sin(TIME * 1.5 + at.x * 1.3 + at.z) + push * 0.15 * sin(TIME * 17.0));
	VERTEX.z += up * 0.012 * sin(TIME * 1.1 + at.x * 0.7);
	paint = COLOR.rgb;
	if (NORMAL.y < 0.0) { NORMAL.y *= 0.4; }
}
void fragment() {
	float most = max(paint.r, max(paint.g, paint.b));
	// (The baked shade is a little warmer than grey.)
	float grey = 1.0 - step(0.10, 1.0 - min(paint.r, min(paint.g, paint.b)) / max(most, 0.01));
	vec3 own = OUTPUT_IS_SRGB ? paint : pow(paint, vec3(2.2));
	ALBEDO = mix(own, own * flower, grey);
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	EMISSION = ALBEDO * 0.10;
	ROUGHNESS = 0.8;
	SPECULAR = 0.2;
}
"""

static var _shader: Shader


static func growth(letter_id: String) -> int:
	var entry: Variant = ListenManager.get_letter_stats().get(letter_id, {})
	return growth_of(int((entry as Dictionary).get("right", 0)) if entry is Dictionary else 0)


static func growth_of(right: int) -> int:
	return STEPS.filter(func(need: int) -> bool: return right >= need).size()


## How many more right answers until the flower opens.
static func left_to_bloom(letter_id: String) -> int:
	var entry: Variant = ListenManager.get_letter_stats().get(letter_id, {})
	return maxi(0, STEPS[-1] - (int((entry as Dictionary).get("right", 0)) if entry is Dictionary else 0))


## index: the letter's place in the alphabet, 0..27.
static func kind_of(index: int) -> String:
	return KINDS[index % KINDS.size()]


static func model(index: int, grown: int) -> String:
	return kind_of(index) if grown >= BLOOM else YOUNG[grown]


static func colour_of(index: int) -> Color:
	return COLOURS[kind_of(index)][index / KINDS.size() % 4]


static func look(index: int) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	var out := ShaderMaterial.new()
	out.shader = _shader
	out.set_shader_parameter("flower", colour_of(index))
	return out


## How far each plant had grown when the garden was last looked at.
static func seen() -> Dictionary:
	var saved: Variant = SaveManager.get_setting(SEEN_KEY, null)
	return saved if saved is Dictionary else {}


static func mark_seen() -> void:
	var out := {}
	for entry: Dictionary in ListenManager.get_all_letters():
		var grown := growth(str(entry["id"]))
		if grown > 0:
			out[str(entry["id"])] = grown
	SaveManager.set_setting(SEEN_KEY, out)
	SaveManager.save_now()
