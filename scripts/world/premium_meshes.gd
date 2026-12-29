extends RefCounted
## PremiumMeshes - the village's real models (assets/premium/village, made by
## tools/blender/village): houses, mosque, maktab, shops, bridges, fair, boats.
##
## Every model is one mesh, and all of them share one material: a small strip
## atlas (T_Village) times the vertex colour, which carries the paint and a
## baked soft shadow. So any number of them can be joined (StaticBatch) or
## instanced (WorldBatch) without a new material.
##
## The game keeps its old names ("house_tin", "stall", "boat", ...): KINDS
## tells which model stands for them. Low graphics take the "_low" version.

const DIR := "res://assets/premium/village/"
const ATLAS := "res://assets/premium/village/T_Village.png"
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

## Name in the game -> model file.
const KINDS := {
	"house_tin": "house_tin_b", "house_mud": "house_mud_a", "haystack": "haystack", "boat": "nouka",
	"ghat_steps": "ghat", "jetty": "jetty", "tea_stall": "shop_tea", "sail_boat": "sail_boat",
	"stall": "stall", "stall_b": "stall_b", "stall_c": "stall_c", "flags": "bunting",
	"wheel_stand": "ferris_stand", "wheel": "ferris_wheel", "sanko": "sanko", "market_boat": "market_boat",
	"umbrella": "beach_umbrella", "sea_boat": "moon_boat",
}
const MODELS: Array[String] = [
	"mosque", "maktab", "minaret", "station", "house_tin_a", "house_tin_b", "house_tin_c", "house_tin_d",
	"house_mud_a", "house_mud_b", "shop_tea", "shop_grocery", "bridge_bamboo", "bridge_wood", "dock", "ghat",
	"fence", "gate", "swing_frame", "swing_seat", "slide", "seesaw", "ferris_stand", "ferris_wheel", "fair_tent",
	"pinwheel_pot", "pinwheel", "nouka", "cave_hill", "rocks_a", "rocks_b", "well", "track", "bunting",
	"rehal_stand", "bookcase", "fishing_macha", "bamboo_deck", "lift_net", "fish_trap", "fish_basket", "perch_post", "ruin_gate", "ruin_wall", "ruin_pillar", "boardwalk",
	"lantern_post", "clay_pots", "dig_mound", "dig_hole", "dig_flag",
	"car_coach_red", "car_coach_blue", "car_summer", "car_mango", "car_flowers", "car_pots", "track_switch", "signal_post", "signal_arm",
	"points_post", "points_handle", "station_clock", "luggage", "water_tower",
	"hot_balloon", "balloon_basket", "merry_top", "merry_base", "shop_frame", "shop_counter", "jute_bag", "card_stand", "toy_rack", "balloon_bunch", "gift_boxes",
	"treasure_pot", "secret_door", "secret_leaf", "light_tower", "tall_flowers", "swing_triple", "bell_frame", "bell_red", "bell_blue",
	"bell_green", "sign_pole", "sign_plate", "dot_board", "dot_tray", "dot_gem", "fair_cart", "cart_wheel", "doel_feather", "story_book", "book_rest", "pop_mound", "pop_pond", "letter_stone", "wood_stick", "big_leaf", "bamboo_stack", "lotus_leaf", "leaf_medal", "bamboo_bundle", "life_vest", "water_can", "kid_book", "paper_map", "sugar_sack", "sack_cloth", "sweet_jar", "br_posts", "br_beams", "br_deck_a", "br_deck_b", "br_deck_c", "br_rail_l", "br_rail_r", "br_trim", "cane_row", "kite_star", "kite_a", "kite_b", "kite_c", "kite_d", "kite_ribbon", "kite_spool", "kite_frame", "kite_patch", "gold_star", "kite_bare", "sky_ring", "kite_stick", "kite_paper_b", "kite_paper_c", "kite_paper_d", "kite_ribbon_b", "kite_ribbon_c",
	"throne", "glass_frame", "fountain", "toy_belt", "toy_gear", "work_plate", "letter_crate", "ferris_cabin", "lib_room", "lib_roof", "lib_window", "lib_rack", "lib_board", "lib_book", "lib_curtain", "great_basin", "great_cauldron", "old_city", "termite", "staff", "staff_wood", "invite_card",
	"sweet_stall", "sweet_dough", "rolling_pin", "sweet_mould", "sweet_disc", "sweet_pearl", "sweet_box", "sweet_lid", "hall_arcade", "hall_rug", "hall_lamp", "gift_chest", "gift_bundle", "gift_jar", "flag_board_a", "flag_board_b", "flag_board_c", "gold_book",
	"post_box", "post_stamp", "envelope", "envelope_flap", "letter_roll", "post_bag", "post_rack", "rail_main", "rail_way_a", "rail_way_b", "rail_way_c", "rail_tongue_a", "rail_tongue_b", "rail_tongue_c", "rail_bridge", "board_stand", "word_sign", "dhol_red", "dhol_blue", "little_hill", "flag_violet", "flag_gold", "flag_pole",
	"bamboo_tall", "pole_top_red", "pole_top_blue", "pole_top_green", "kite_red", "kite_gold", "kite_blue", "kite_green", "gate_board",
	"book_table", "tubewell", "bird_house", "tiger_cub", "firefly_jar", "letter_board", "flower_bed", "veg_bed", "islet",
	"tea_row", "lamp_glass",
	"bench", "nest_0", "nest_1", "nest_2", "nest_3", "nest_4", "nest_5", "nest_6", "nest_branch",
	"twigs", "straw", "cotton", "fruit_basket", "fruit_mango", "fruit_jackfruit", "fruit_lichi", "fruit_sign", "big_jar",
	"front_mud", "front_blue", "front_pink", "front_green", "leaf_blue", "leaf_red", "leaf_green", "leaf_violet", "leaf_gold",
	"leaf_teal", "maze_gate", "maze_leaf", "path_tile", "letter_jar", "step_stone", "sky_isle", "paint_tray",
	"race_flag", "ghat_board", "veranda", "hero_stand", "hero_stand_gold", "big_pot", "mora",
	"isle_1", "isle_2", "isle_3", "isle_4", "isle_5", "isle_6", "isle_7",
	"isle_rim_1", "isle_rim_2", "isle_rim_3", "isle_rim_4", "isle_rim_5", "isle_rim_6", "isle_rim_7",
	"letter_gate", "letter_gate_water", "letter_gate_sky", "letter_badge", "star_coin", "road_bridge", "bump_hay", "bump_pots", "bump_basket", "bump_branch", "bump_puddle", "bump_log", "bump_float",
	"isle_land", "isle_jetty", "isle_plank", "isle_shed", "isle_arches", "isle_reef", "isle_reef_b", "isle_wreck", "isle_bridge", "isle_misty", "isle_dolphin", "isle_star", "isle_toolbox", "isle_boards", "isle_crane", "isle_crank", "isle_net", "isle_cart", "isle_span", "isle_deck", "isle_farshore", "isle_gear",
	"wood_land", "wood_tree", "wood_arm", "wood_basket", "wood_fruit", "wood_station", "wood_wheel", "wood_hang", "wood_falls", "wood_squirrel", "wood_logs", "wood_bits", "wood_deck", "wood_cabin", "wood_mast", "wood_winch", "isle_pulley", "vale_land", "vale_mill", "vale_scoop", "vale_rim", "vale_flume", "vale_cave", "vale_curtain", "vale_gate", "vale_door", "vale_ctrl", "vale_spoke", "vale_bed", "vale_run", "vale_dry", "vale_green", "vale_stone", "vale_tunnel", "vale_arches", "vale_landing", "vale_pots", "vale_trough", "isle_wheel3", "vale_bed0", "vale_rill", "vale_steps", "gear_land", "gear_gate", "gear_leaf", "gear_shop", "gear_stand", "gear_bowl", "gear_float", "gear_water", "gear_big", "gear_mid", "gear_small", "gear_wall", "gear_box", "gear_lever", "gear_tram", "gear_arch", "gear_tower", "gear_hand_m", "gear_hand_h", "gear_glow", "gear_hall", "gear_swing", "gear_desk", "gear_ring", "gear_niche", "gear_door", "isle_gear4", "gear_jet", "sail_land", "sail_dial", "sail_arrow", "sail_sock", "sail_flag", "sail_shop", "sail_bench", "sail_rolls", "sail_mill", "sail_arm", "sail_cloth_sun", "sail_cloth_waves", "sail_cloth_stripes", "sail_folded", "sail_toy", "sail_jib_sun", "sail_jib_waves", "sail_jib_stripes", "sail_frame", "sail_lamp", "sail_room", "sail_panel", "sail_pull", "sail_steps", "isle_wing", "glow_land", "glow_walk", "glow_house", "glow_bud", "glow_lily", "glow_cave", "glow_crystal", "glow_mirror", "glow_tree", "glow_lantern", "glow_prism", "glow_fly", "glow_cavern", "glow_roots", "glow_room", "glow_desk", "glow_button", "glow_glass", "glow_boat", "isle_prism", "cloud_land", "cloud_spire", "cloud_pine", "cloud_station", "cloud_gondola", "cloud_inside", "cloud_lift", "cloud_gate", "cloud_rails", "cloud_hoist", "cloud_crate", "cloud_drum", "cloud_sign", "cloud_arrow", "cloud_panel", "cloud_hall", "cloud_stand", "cloud_dial", "cloud_ring_a", "cloud_ring_b", "cloud_ring_c", "cloud_needle", "cloud_marker", "cloud_book", "cloud_axle", "cloud_mast", "isle_rudder", "inv_land", "inv_gate", "inv_shop", "inv_library", "inv_arcade", "inv_tower", "inv_wall", "inv_half", "inv_cover", "inv_lock", "inv_dish", "inv_sea", "inv_press", "inv_key", "inv_gems", "inv_keyframe", "inv_shaft", "inv_socket", "inv_bench", "inv_bluebook", "inv_leaf",
	"library", "lighthouse", "tea_mound", "tea_fall", "windmill", "windmill_sails",
	"town_far", "town_gate", "town_stall", "town_house_a", "town_house_b", "town_arcade", "town_pier", "town_wheel", "town_boat", "town_quay", "town_square", "town_pot",
	"town_blooms", "town_climber", "town_cypress", "town_book_pile", "town_box", "town_box_open", "town_lamp", "town_flags", "town_hills", "town_hill", "town_rowboat", "town_banks",
	"word_kitab", "word_qalam", "word_daftar", "word_haqiba", "word_kursi", "word_tawila", "word_bab", "word_sabbura",
	"town_ink_stall", "town_binder_stall", "town_wood_stall", "town_seal_stall", "town_kiln", "town_potter", "town_clay", "town_vases", "town_aqueduct", "town_fountain", "town_pavilion", "town_machine",
	"town_ladder", "town_cupboard_open", "town_cupboard_way", "town_stoneroom", "town_oldmap", "town_readdesk", "town_rover_body", "town_rover_wheel", "town_tower", "town_workbench", "town_boiler", "town_pulley", "town_timber", "town_toys", "town_pot_rack", "town_house_c", "town_passage", "town_bridge", "town_gear", "town_starlamp", "town_island", "town_bluebook", "town_lightstep", "town_bluelamp", "town_planet", "town_orrery", "town_library", "town_moonfield", "town_rover", "town_moonball", "town_skytube", "town_lift", "town_workshop", "town_bloom_arch", "town_garden", "town_terrace", "town_star_desk", "town_star_globe", "town_astrolabe", "town_dome", "town_hall_in", "town_cupboard", "town_secret", "town_scrolls", "town_seal_wood", "town_seal", "town_fountain_dry", "town_garden_dry", "town_blooms_dry", "town_open_book", "town_puzzle", "town_board", "town_stage", "town_map_land",
	"garage_shed", "garage_stand", "garage_dock", "garage_hangar", "house_room", "play_table", "magnifier", "letter_easel", "bd_flag", "crescent", "alpona", "meal_mat", "pointer", "elephant_calf", "sanko_frame", "sanko_plank", "finish_arch", "feast_lantern",
	"album_table", "garden_bed", "garden_sign", "plant_seed", "plant_sprout", "plant_big", "plant_bud", "bloom_joba", "bloom_golap", "bloom_gada", "bloom_surjo", "bloom_rongon", "bloom_chondro", "bloom_shiuli",
	"big_hook", "play_ball", "tea_cup", "tea_bowl", "little_chair", "hand_umbrella", "marble_bowl", "snail", "sweet_plate", "two_eggs", "water_drop", "low_table", "thing_feather", "thing_kash", "thing_bokul", "thing_joba", "thing_leaf", "great_nest_0", "great_nest_1", "great_nest_2", "great_nest_3", "great_bough", "mango_spray",
]
## Houses that take turns, so a village does not repeat one house.
const VARIANTS := {
	"house_tin": ["house_tin_a", "house_tin_b", "house_tin_c", "house_tin_d"],
	"house_mud": ["house_mud_a", "house_mud_b"],
}
## Middle of a front window (model space), for the warm light at night.
const WINDOWS := {
	"house_tin_a": Vector3(1.33, 1.50, 1.37), "house_tin_b": Vector3(-1.55, 1.57, 1.18),
	"house_mud_a": Vector3(-1.15, 1.51, 1.12), "house_mud_b": Vector3(1.10, 1.55, 1.04),
}

## The wheel turns, its cabins (vertex alpha 0) stay upright under their axles.
const WHEEL_SHADER := """
shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
void vertex() {
	if (COLOR.a < 0.5) {
		vec2 pin = vec2(0.0);
		float best = 1e6;
		for (int i = 0; i < 8; i++) {
			float t = TAU * float(i) / 8.0;
			vec2 p = vec2(sin(t), cos(t)) * 4.8;
			float d = distance(p, VERTEX.xy);
			if (d < best) { best = d; pin = p; }
		}
		vec3 side = MODEL_MATRIX[0].xyz;
		vec3 up = MODEL_MATRIX[1].xyz;
		float k = length(up);
		float c = up.y / k;
		float s = side.y / k;
		mat2 turn = mat2(vec2(c, -s), vec2(s, c));
		VERTEX.xy = pin + turn * (VERTEX.xy - pin);
		NORMAL.xy = turn * NORMAL.xy;
	}
}
void fragment() {
	vec3 tint = mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	ALBEDO = texture(atlas, UV).rgb * tint;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
"""

## Paper flags in the wind: the vertex alpha says how loosely a corner hangs
## (1 = tied fast). Each corner of the village has its own gusts.
const BREEZE_SHADER := """
shader_type spatial;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
void vertex() {
	vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float gust = 0.65 + 0.35 * sin(TIME * 0.7 + at.x * 0.13 + at.z * 0.09);
	VERTEX += (1.0 - COLOR.a) * gust * (vec3(0.13, 0.05, 0.05) * vec3(sin(TIME * 2.3 + at.z * 1.9 + at.x * 1.7), sin(TIME * 3.1 + at.z * 2.7 + at.x), sin(TIME * 1.9 + at.x * 2.1)));
}
void fragment() {
	// The Compatibility renderer paints in sRGB numbers already.
	vec3 tint = OUTPUT_IS_SRGB ? COLOR.rgb : mix(pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), COLOR.rgb / 12.92, lessThan(COLOR.rgb, vec3(0.04045)));
	ALBEDO = texture(atlas, UV).rgb * tint;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
"""

static var _breeze_material: ShaderMaterial
static var _meshes: Dictionary = {}   # path -> mesh
static var _material: StandardMaterial3D
static var _wheel_material: ShaderMaterial


## (A "..._low" name asks for the light version on every level: far things.)
static func has_kind(kind: String) -> bool:
	return KINDS.has(kind) or MODELS.has(kind.trim_suffix("_low"))


static func get_mesh(kind: String) -> ArrayMesh:
	var file := str(KINDS.get(kind, kind))
	var path := DIR + file + ".glb"
	if GraphicsSettings.get_level() == "low" and ResourceLoader.exists(DIR + file + "_low.glb"):
		path = DIR + file + "_low.glb"
	if _meshes.has(path):
		return _meshes[path]
	var mesh: ArrayMesh = null
	var packed := load(path) as PackedScene
	var root := packed.instantiate() if packed else null
	if root:
		for node: Node in root.find_children("*", "MeshInstance3D", true, false):
			mesh = (node as MeshInstance3D).mesh as ArrayMesh
		root.free()
	if mesh and file == "bunting":
		mesh = _loosened(mesh)
	if mesh:
		mesh.surface_set_material(0, get_material(kind))
	else:
		push_warning("PremiumMeshes: no model for '%s'" % kind)
	_meshes[path] = mesh
	return mesh


static func get_material(kind: String = "") -> Material:
	if _material == null:
		var atlas := load(ATLAS) as Texture2D
		_material = StandardMaterial3D.new()
		_material.albedo_texture = atlas
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 0.85
		_material.metallic_specular = 0.2
		var shader := Shader.new()
		shader.code = WHEEL_SHADER
		_wheel_material = ShaderMaterial.new()
		_wheel_material.shader = shader
		_wheel_material.set_shader_parameter("atlas", atlas)
		var wind := Shader.new()
		wind.code = BREEZE_SHADER
		_breeze_material = ShaderMaterial.new()
		_breeze_material.shader = wind
		_breeze_material.set_shader_parameter("atlas", atlas)
	return {"wheel": _wheel_material, "flags": _breeze_material, "bunting": _breeze_material}.get(kind, _material)


## The flags between the two poles (at z 0 and -8) hang loose, most in the middle.
static func _loosened(mesh: ArrayMesh) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(0)
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		var along := clampf(-verts[i].z / 8.0, 0.0, 1.0)
		colors[i].a = 1.0 - smoothstep(0.02, 0.35, sin(PI * along))
	arrays[Mesh.ARRAY_COLOR] = colors
	var loose := ArrayMesh.new()
	loose.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return loose


## Which house stands at `pos`: the same one every time, no dice (the runs'
## random order stays as it was). Low draws two kinds of each, not four.
static func variant(kind: String, pos: Vector3) -> String:
	if not VARIANTS.has(kind):
		return kind
	var all: Array = VARIANTS[kind]
	var count: int = mini(2, all.size()) if GraphicsSettings.get_level() == "low" else all.size()
	return all[posmod(floori(pos.x * 0.7) + 3 * floori(pos.z * 0.5), count)]
