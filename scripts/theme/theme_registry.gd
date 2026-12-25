extends RefCounted
class_name ThemeRegistry
## ThemeRegistry - Centralized visual theme profiles for gameplay presentation.
## Gameplay mode stays in GameManager.current_mode; visuals come from current_visual_theme.

const PlayerOutfitsScript = preload("res://scripts/player/player_outfits.gd")

const NATURE_PLAYER_VARIANTS: Dictionary = {
	# Bangladeshi kid outfits (see scripts/player/player_outfits.gd).
	"bd_panjabi": {
		"id": "bd_panjabi",
		"title": "PANJABI",
		"subtitle": "Panjabi, pajama and tupi",
		"color": Color(0.93, 0.92, 0.84),
		"icon_text": "PNJ",
		"base_scene_path": "res://assets/Characters/nature_variants/Kimono_Male.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/kimono_male.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_panjabi",
		"preview_scale": 1.04,
		"preview_height": -0.98,
	},
	"bd_lungi": {
		"id": "bd_lungi",
		"title": "LUNGI",
		"subtitle": "Check lungi and fotua",
		"color": Color(0.20, 0.34, 0.62),
		"icon_text": "LNG",
		"base_scene_path": "res://assets/Characters/nature_variants/Kimono_Male.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/kimono_male.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_lungi",
		"preview_scale": 1.04,
		"preview_height": -0.98,
	},
	"bd_school": {
		"id": "bd_school",
		"title": "SCHOOL",
		"subtitle": "School shirt, pants and tie",
		"color": Color(0.16, 0.22, 0.42),
		"icon_text": "SCH",
		"base_scene_path": "res://assets/Characters/nature_variants/Cowboy_Male.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/cowboy_male.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_school",
		"preview_scale": 1.04,
		"preview_height": -0.98,
	},
	"bd_salwar": {
		"id": "bd_salwar",
		"title": "SALWAR",
		"subtitle": "Salwar-kameez and hijab",
		"color": Color(0.95, 0.55, 0.70),
		"icon_text": "SLW",
		"base_scene_path": "res://assets/Characters/nature_variants/Witch.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/witch.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_salwar",
		"preview_scale": 1.06,
		"preview_height": -1.0,
	},
	"bd_frock": {
		"id": "bd_frock",
		"title": "FROCK",
		"subtitle": "Frock, leggings and orna",
		"color": Color(0.88, 0.22, 0.22),
		"icon_text": "FRK",
		"base_scene_path": "res://assets/Characters/nature_variants/Witch.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/witch.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_frock",
		"preview_scale": 1.06,
		"preview_height": -1.0,
	},
	"bd_school_girl": {
		"id": "bd_school_girl",
		"title": "SCHOOL",
		"subtitle": "School tunic and hijab",
		"color": Color(0.55, 0.75, 0.95),
		"icon_text": "SCG",
		"base_scene_path": "res://assets/Characters/nature_variants/Witch.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/witch.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "bd_outfit",
		"outfit": "bd_school_girl",
		"preview_scale": 1.06,
		"preview_height": -1.0,
	},
	"cowboy_male": {
		"id": "cowboy_male",
		"title": "COWBOY",
		"subtitle": "Trail rider",
		"color": Color(0.78, 0.66, 0.34),
		"icon_text": "COW",
		"base_scene_path": "res://assets/Characters/nature_variants/Cowboy_Male.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/cowboy_male.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "nature_passthrough",
		"preview_scale": 1.04,
		"preview_height": -0.98,
	},
	"kimono_male": {
		"id": "kimono_male",
		"title": "KIMONO",
		"subtitle": "Path traveler",
		"color": Color(0.74, 0.42, 0.40),
		"icon_text": "KIM",
		"base_scene_path": "res://assets/Characters/nature_variants/Kimono_Male.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/kimono_male.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "nature_passthrough",
		"preview_scale": 1.04,
		"preview_height": -0.98,
	},
	"witch": {
		"id": "witch",
		"title": "WITCH",
		"subtitle": "Mystic path runner",
		"color": Color(0.56, 0.30, 0.58),
		"icon_text": "WIT",
		"base_scene_path": "res://assets/Characters/nature_variants/Witch.gltf",
		"preview_image_path": "res://assets/UI/nature/runner_previews/witch.png",
		"fallback_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		],
		"extra_anim_scene_paths": [],
		"visual_scale": 0.58,
		"style": "nature_passthrough",
		"preview_scale": 1.06,
		"preview_height": -1.0,
	},
}

const NATURE_PROFILE: Dictionary = {
	"id": "nature",
	"road": {
		"ground": Color(0.60, 0.48, 0.31, 1.0),
		"ground_roughness": 0.96,
		"detail": Color(0.68, 0.55, 0.36, 1.0),
		"detail_roughness": 0.98,
		"patch": Color(0.42, 0.34, 0.24, 1.0),
		"patch_roughness": 1.0,
		"side": Color(0.34, 0.55, 0.22, 1.0),
		"side_roughness": 0.95,
		"edge": Color(0.42, 0.31, 0.19, 1.0),
		"edge_roughness": 0.90,
		"lane_marker": Color(0.73, 0.67, 0.50, 0.58),
		"lane_marker_emission": Color(0.0, 0.0, 0.0, 1.0),
		"lane_marker_emission_energy": 0.0,
		"patch_emission": Color(0.0, 0.0, 0.0, 1.0),
		"patch_emission_energy": 0.0,
		# Bangladesh village look: warm earthy road, green land beside it.
		"texture_tint": Color(0.80, 0.68, 0.55, 1.0),   # a warmer, less glaring mud road
		"side_texture_tint": Color(0.68, 0.84, 0.50, 1.0),
	},
	"atmosphere": {
		# Golden hour: warm low sun from the right, peach horizon, warm haze.
		# The sky colours and sun direction are set by EnvironmentEffects.
		"background_mode": "sky",
		"background_color": Color(0.58, 0.68, 0.80, 1.0),
		"ambient_source": "sky",
		"ambient_color": Color(0.86, 0.82, 0.74, 1.0),
		"ambient_energy": 0.82,
		"exposure": 1.02,
		"white": 6.0,
		"glow_base": 0.45,
		"glow_max": 0.70,
		"glow_strength": 0.9,
		"glow_bloom": 0.2,
		"fog_color": Color(0.97, 0.84, 0.70, 1.0),
		"fog_density_base": 0.0036,
		"fog_density_max": 0.007,
		"fog_light_energy": 0.85,
		"fog_aerial": 0.65,
		"fog_sky_affect": 0.5,
		"adjustment_brightness": 1.03,
		"adjustment_contrast": 1.08,
		"adjustment_saturation": 1.24,
		"sun_color": Color(1.0, 0.84, 0.64, 1.0),
		"sun_energy": 1.5,
		"sun_indirect_energy": 0.6,
		"shadow_max_distance": 100.0,
		"golden_hour": true,
	},
	"ambient_motion": {
		"enabled": false,
	},
	"decorations": {
		# Big trees and the tree line are Bangladeshi trees built in code by
		# VillageScenery (mango, jackfruit, bamboo, taal, coconut, krishnachura),
		# so the generic round trees, twisted background trees and big rocks are
		# left out here. Empty lists simply place nothing.
		"trees_large": [],
		"trees_pine": [],
		"bushes": [
			"res://assets/world/quaternius_nature/plants/Bush_Common.gltf",
			"res://assets/world/quaternius_nature/plants/Fern_1.gltf",
		],
		"flowers": [
			"res://assets/world/quaternius_nature/plants/Flower_4_Group.gltf",
		],
		"rocks": [],
		"rocks_small": [
			"res://assets/world/quaternius_nature/rocks/RockPath_Round_Small_2.gltf",
			"res://assets/world/quaternius_nature/rocks/RockPath_Round_Wide.gltf",
		],
		"grass": [
			"res://assets/world/quaternius_nature/plants/Grass_Common_Short.gltf",
			"res://assets/world/quaternius_nature/plants/Grass_Common_Tall.gltf",
		],
		"background": [],
	},
	"player": {
		"base_scene_path": "res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementBasic.glb",
		"extra_anim_scene_paths": [
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_MovementAdvanced.glb",
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_General.glb",
			"res://assets/Characters/Animations_GLTF/Rig_Medium/Rig_Medium_CombatMelee.glb",
		],
		"fallback_scene_paths": [],
		"visual_scale": 0.58,
		"style": "nature_gradient",
	},
	"ui": {
		"skin": "nature",
	},
}

static func get_profile(_theme_id: String = "") -> Dictionary:
	# One look: the Bangladeshi village (the cyberprank theme was removed).
	var nature_profile: Dictionary = NATURE_PROFILE.duplicate(true)
	nature_profile["player"] = get_player_profile()
	return nature_profile


## The runner always wears one of the children's Bangladeshi outfits.
static func get_player_profile(_theme_id: String = "", variant_id: String = "") -> Dictionary:
	var resolved: String = variant_id if not variant_id.is_empty() else GameManager.current_player_variant
	if not PlayerOutfitsScript.is_outfit(resolved) or not NATURE_PLAYER_VARIANTS.has(resolved):
		resolved = PlayerOutfitsScript.DEFAULT_OUTFIT
	return NATURE_PLAYER_VARIANTS[resolved].duplicate(true)
