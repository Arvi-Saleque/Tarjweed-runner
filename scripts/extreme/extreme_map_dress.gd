extends RefCounted
## ExtremeMapDress - the scenery of Extreme's new maps (Extreme only: the
## letters game never builds these places). One chunk at a time, like
## VillageScenery: everything is batched into one MultiMesh per model.
##
## The models are free CC0 kits: Kenney (Nature, Fantasy Town, Racing,
## Food, Pirate kits) and Quaternius (Nature MegaKit, clouds), plus the
## world's own village models (VillageMeshes, PlaceMeshes, WaterMeshes)
## where a place already has them (mangroves, haystacks, tin houses).
##
##   mustard           yellow mustard fields, haystacks, date palms, a tin-roof farm
##   mahasthangarh     brick ruins of an old citadel: walls, arches, pillars, steps
##   padma             the river on both sides, lamp posts and the long bridge
##   karnaphuli        port lights, the river on one side, green hills on the other
##   madhupur          pineapple beds under sal forest
##   kaptai            the blue lake on one side, steep rock hills on the other
##   sundarbans_canal  a muddy tidal canal between mangroves
##   st_martin         turquoise sea, coral rocks, sand and coconut palms
##   sajek             a sea of cloud below, green ridges and peaks around
##   mela              the village fair: stalls, strings of lights, banners, a nagordola
##   sundarbans_trail  a mud trail between mangroves and tidal channels, plank walks
##   madhabkunda       a rocky gorge with tall waterfalls, pools, ferns and spray
##   firefly           a village at night: ponds, lanterns, bamboo and fireflies
##   tea_estate        tea bushes in rows up steep slopes, thin shade trees
##   paddy             flooded green paddy fields, earth bunds, haystacks, palms
##   bamboo            a dense bamboo forest, fallen poles, ferns and stumps
##   nilgiri           a hill road above the clouds: a rock wall, pines, a drop
##   bandarban         a hill road: a green slope up, a drop to the Sangu river
##   dhaka             city blocks, shops, street lights and traffic lights
##   sajek_road        a ridge road over a sea of cloud, pines, bright cottages
##   kuakata           a beach road: the sea, sand, jhau trees and palms
##   guava_market      a canal market: guava boats, jetties, stalls and orchards
##   kaptai_lake       a wide blue lake, green islands, rock hills, houseboats
##   jaflong           clear green water over stones, stony banks, far hills
##   firefly_river     a river at night: lantern boats, bamboo, fireflies

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")
const VillageScenery = preload("res://scripts/world/village_scenery.gd")
const PlaceScenery = preload("res://scripts/world/place_scenery.gd")
const PlaceMeshes = preload("res://scripts/world/place_meshes.gd")
const NatureFX = preload("res://scripts/world/nature_fx.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const KIT := "res://assets/premium/environment/kenney_maps/"
const MEGA := "res://assets/world/quaternius_nature/"
const SKY := "res://assets/premium/environment/quaternius_sky/"
const SKY_MAPS := "res://assets/premium/environment/sky_maps/"
const BRICK := Color(0.74, 0.38, 0.25)
const BRICK_DARK := Color(0.58, 0.29, 0.2)
const GORGE := Color(0.25, 0.25, 0.23)
const MOSS := Color(0.26, 0.44, 0.16)

## Model key -> [file, {material name: colour}].
const MODELS := {
	"flower_y_a": [KIT + "k_flower_yellowA.glb", {}],
	"flower_y_b": [KIT + "k_flower_yellowB.glb", {}],
	"flower_y_c": [KIT + "k_flower_yellowC.glb", {}],
	"bush_large": [KIT + "k_plant_bushLarge.glb", {}],
	"palm_tall": [KIT + "k_tree_palmTall.glb", {}],
	"palm_long": [KIT + "pk_palm_detailed_long.glb", {}],
	"fence": [KIT + "k_fence_simple.glb", {}],
	"log_stack": [KIT + "k_log_stack.glb", {}],
	"cart": [KIT + "ft_cart.glb", {}],
	"wall": [KIT + "ft_wall.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_broken": [KIT + "ft_wallBroken.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_half": [KIT + "ft_wallHalf.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"wall_arch": [KIT + "ft_wallArch.glb", {"stone": BRICK, "wood": BRICK_DARK}],
	"pillar": [KIT + "ft_pillarStone.glb", {"stone": Color(0.82, 0.6, 0.46), "stoneDark": BRICK}],
	"stairs": [KIT + "ft_stairsStone.glb", {"stone": BRICK, "stoneDark": BRICK_DARK}],
	"stall": [KIT + "ft_stall.glb", {}],
	"lantern": [KIT + "ft_lantern.glb", {}],
	"rock_wide": [KIT + "ft_rockWide.glb", {}],
	"rock_large": [KIT + "ft_rockLarge.glb", {}],
	"lamp_modern": [KIT + "rk_lightPostModern.glb", {"grey": Color(0.55, 0.58, 0.62)}],
	"lamp_large": [KIT + "rk_lightPostLarge.glb", {}],
	"rail_double": [KIT + "rk_railDouble.glb", {}],
	"barrier": [KIT + "rk_barrierWall.glb", {}],
	"overhead": [KIT + "rk_overheadLights.glb", {}],
	"pineapple": [KIT + "fk_pineapple.glb", {}],
	"cliff_rock": [KIT + "k_cliff_large_rock.glb", {}],
	"cliff_block": [KIT + "k_cliff_block_rock.glb", {}],
	"stone_a": [KIT + "k_stone_tallA.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	"stone_c": [KIT + "k_stone_tallC.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	"stone_f": [KIT + "k_stone_tallF.glb", {"_defaultMat": Color(0.5, 0.56, 0.46)}],
	# The storm's peaks: wet dark slate.
	"storm_stone_a": [KIT + "k_stone_tallA.glb", {"stone": Color(0.2, 0.21, 0.25)}],
	"storm_stone_c": [KIT + "k_stone_tallC.glb", {"stone": Color(0.2, 0.21, 0.25)}],
	"rock_b": [KIT + "k_rock_largeB.glb", {}],
	"rock_d": [KIT + "k_rock_largeD.glb", {}],
	"bamboo": [KIT + "k_crops_bambooStageB.glb", {"grass": Color(0.24, 0.38, 0.12)}],
	"bamboo_young": [KIT + "k_crops_bambooStageA.glb", {"grass": Color(0.34, 0.48, 0.16)}],
	"coral_big": [KIT + "pk_formationLarge_rock.glb", {}],
	"coral": [KIT + "pk_formation_rock.glb", {}],
	"dinghy": [KIT + "pk_boat_small.glb", {}],
	"tree_common_1": [MEGA + "trees/CommonTree_1.gltf", {}],
	"tree_common_2": [MEGA + "trees/CommonTree_2.gltf", {}],
	"bush_common": [MEGA + "plants/Bush_Common.gltf", {}],
	"bush_flowers": [MEGA + "plants/Bush_Common_Flowers.gltf", {}],
	"grass_tall": [MEGA + "plants/Grass_Common_Tall.gltf", {}],
	"fern": [MEGA + "plants/Fern_1.gltf", {}],
	"rock_mega_1": [MEGA + "rocks/Rock_Medium_1.gltf", {}],
	"rock_mega_2": [MEGA + "rocks/Rock_Medium_2.gltf", {}],
	"cloud_1": [SKY + "cloud_1.glb", {}],
	"cloud_3": [SKY + "cloud_3.glb", {}],
	"cloud_5": [SKY + "cloud_5.glb", {}],
	"cloud_8": [SKY + "cloud_8.glb", {}],
	# Phase 2 (runner and bike maps)
	"stall_red": [KIT + "ft_stallRed.glb", {}],
	"stall_green": [KIT + "ft_stallGreen.glb", {}],
	"stall_bench": [KIT + "ft_stallBench.glb", {}],
	"stool": [KIT + "ft_stallStool.glb", {}],
	"banner_red": [KIT + "ft_bannerRed.glb", {}],
	"banner_green": [KIT + "ft_bannerGreen.glb", {}],
	"string_lights": [KIT + "hp_lightsMulti.glb", {}],
	"lamp_post_old": [KIT + "hp_lightpost.glb", {}],
	"hedge_tea": [KIT + "ft_hedge.glb", {"foliage": Color(0.16, 0.38, 0.12), "stone": Color(0.4, 0.29, 0.19)}],
	"falls": [KIT + "k_cliff_waterfall_stone.glb", {"stone": GORGE}],
	"falls_top": [KIT + "k_cliff_waterfallTop_stone.glb", {"stone": GORGE, "grass": MOSS}],
	"gorge": [KIT + "k_cliff_stone.glb", {"stone": GORGE}],
	"gorge_top": [KIT + "k_cliff_top_stone.glb", {"stone": GORGE, "grass": MOSS}],
	"gorge_block": [KIT + "k_cliff_block_stone.glb", {"stone": Color(0.28, 0.28, 0.25), "grass": MOSS}],
	"gorge_half": [KIT + "k_cliff_half_stone.glb", {"stone": Color(0.21, 0.21, 0.19), "grass": MOSS}],
	"cliff_top": [KIT + "k_cliff_top_rock.glb", {}],
	"bridge_wood": [KIT + "k_bridge_wood.glb", {}],
	"pine_tall_a": [KIT + "k_tree_pineTallA_detailed.glb", {}],
	"pine_tall_b": [KIT + "k_tree_pineTallB_detailed.glb", {}],
	"pine_round": [KIT + "k_tree_pineRoundC.glb", {}],
	"pine_default": [KIT + "k_tree_pineDefaultA.glb", {}],
	"pine_small": [KIT + "k_tree_pineSmallA.glb", {}],
	"tree_tall": [KIT + "k_tree_tall.glb", {}],
	"tree_thin": [KIT + "k_tree_thin.glb", {}],
	"stump": [KIT + "k_stump_round.glb", {}],
	"stump_old": [KIT + "k_stump_old.glb", {}],
	"mushroom_red": [KIT + "k_mushroom_redGroup.glb", {}],
	"mushroom_tan": [KIT + "k_mushroom_tanGroup.glb", {}],
	"lily_large": [KIT + "k_lily_large.glb", {}],
	"lily_small": [KIT + "k_lily_small.glb", {}],
	"log": [KIT + "k_log.glb", {}],
	"log_big": [KIT + "k_log_large.glb", {}],
	"paddy": [KIT + "k_crops_wheatStageA.glb", {"grass": Color(0.36, 0.66, 0.16)}],
	"paddy_ripe": [KIT + "k_crops_wheatStageB.glb", {"woodInner": Color(0.86, 0.72, 0.3)}],
	"grass_large": [KIT + "k_grass_large.glb", {}],
	"leafs": [KIT + "k_crops_leafsStageB.glb", {}],
	"rock_tall": [KIT + "k_rock_tallA.glb", {}],
	"rock_a": [KIT + "k_rock_largeA.glb", {}],
	"mega_pine_2": [MEGA + "trees/Pine_2.gltf", {}],
	"mega_pine_4": [MEGA + "trees/Pine_4.gltf", {}],
	"tree_common_3": [MEGA + "trees/CommonTree_3.gltf", {}],
	"tree_common_5": [MEGA + "trees/CommonTree_5.gltf", {}],
	"rock_mega_3": [MEGA + "rocks/Rock_Medium_3.gltf", {}],
	# Phase 3 (car and boat maps): Quaternius buildings, bus, street lights
	# and boats; Kenney Car Kit houses, Watercraft and Food kits.
	"flat_a": [KIT + "qb_flat.glb", {}],
	"flat_b": [KIT + "qb_flat2.glb", {}],
	"shop": [KIT + "qb_shop.glb", {}],
	"block_cream": [KIT + "qb_brick.glb", {"Beige": Color(0.86, 0.78, 0.6), "LightBlue": Color(0.6, 0.74, 0.8)}],
	"block_pink": [KIT + "qb_brick.glb", {"Beige": Color(0.86, 0.6, 0.58), "LightBlue": Color(0.82, 0.82, 0.76)}],
	"block_blue": [KIT + "qb_brick.glb", {"Beige": Color(0.56, 0.68, 0.78), "LightBlue": Color(0.9, 0.88, 0.8)}],
	"tower_brick": [KIT + "qb_tall.glb", {}],
	"tower_grey": [KIT + "qb_tall.glb", {"BrickRed": Color(0.7, 0.7, 0.66)}],
	"bus_parked": [KIT + "qp_bus.glb", {"Top": Color(0.78, 0.16, 0.14), "Bottom": Color(0.62, 0.12, 0.1)}],
	"street_light": [KIT + "qs_light_double.glb", {"Green.002": Color(0.3, 0.32, 0.34)}],
	"street_light_one": [KIT + "qs_light_single.glb", {"Green.002": Color(0.3, 0.32, 0.34)}],
	"traffic_light": [KIT + "qs_traffic_light.glb", {}],
	"cottage_a": [KIT + "ck_building_a.glb", {}],
	"cottage_c": [KIT + "ck_building_c.glb", {}],
	"cottage_e": [KIT + "ck_building_e.glb", {}],
	"cottage_n": [KIT + "ck_building_n.glb", {}],
	"cottage_o": [KIT + "ck_building_o.glb", {}],
	"cottage_r": [KIT + "ck_building_r.glb", {}],
	"cottage_t": [KIT + "ck_building_t.glb", {}],
	"houseboat": [KIT + "wc_houseboat.glb", {"Green_metal": Color(0.22, 0.5, 0.38), "Wood": Color(0.6, 0.42, 0.26), "Cloth": Color(0.92, 0.88, 0.76)}],
	"houseboat_red": [KIT + "wc_houseboat_red.glb", {"Green_metal": Color(0.7, 0.2, 0.16), "Wood": Color(0.6, 0.42, 0.26), "Cloth": Color(0.95, 0.84, 0.5)}],
	"rowboat": [KIT + "wc_rowboat.glb", {"Wood": Color(0.46, 0.3, 0.18)}],
	"rowboat_blue": [KIT + "wc_rowboat.glb", {"Wood": Color(0.2, 0.42, 0.62)}],
	"sailboat": [KIT + "qsh_sailboat.glb", {"Sail": Color(0.9, 0.82, 0.62)}],
	"barge": [KIT + "wc_barge.glb", {}],
	"guava": [KIT + "fk_apple.glb", {"red": Color(0.5, 0.72, 0.22), "green": Color(0.3, 0.5, 0.18), "brown": Color(0.36, 0.26, 0.16)}],
	"banana_bunch": [KIT + "fk_banana.glb", {}],
	"coconut_nut": [KIT + "fk_coconut.glb", {"_defaultMat": Color(0.34, 0.26, 0.16)}],
	"barrel": [KIT + "fk_barrel.glb", {}],
	# Phase 4 (plane maps): Quaternius ships and birds; towers stacked from
	# the Quaternius town houses in Blender.
	"tall_ship": [SKY_MAPS + "tall_ship.glb", {}],
	"cruise_ship": [SKY_MAPS + "cruise_ship.glb", {}],
	"seagull": [SKY_MAPS + "seagull.glb", {}],
	"eagle": [SKY_MAPS + "eagle.glb", {}],
	"night_brick_8": [SKY_MAPS + "tower_brick_8.glb", {"BrickRed": Color(0.46, 0.34, 0.3), "LightGrey": Color(0.3, 0.3, 0.34)}],
	"night_brick_13": [SKY_MAPS + "tower_brick_13.glb", {"BrickRed": Color(0.42, 0.42, 0.46), "LightGrey": Color(0.3, 0.3, 0.34)}],
	"night_block_6": [SKY_MAPS + "tower_block_6.glb", {"Beige": Color(0.5, 0.46, 0.42), "White": Color(0.34, 0.35, 0.4), "LightBlue": Color(0.3, 0.34, 0.42)}],
	"night_block_14": [SKY_MAPS + "tower_block_14.glb", {"Beige": Color(0.38, 0.42, 0.5), "White": Color(0.34, 0.35, 0.4), "LightBlue": Color(0.3, 0.34, 0.42)}],
	"night_house": [KIT + "qb_brick.glb", {"LightBlue": Color(0.56, 0.44, 0.38)}],
	"storm_cloud_1": [SKY + "cloud_1.glb", {"Material.001": Color(0.2, 0.21, 0.28)}],
	"storm_cloud_3": [SKY + "cloud_3.glb", {"Material.001": Color(0.22, 0.23, 0.3)}],
	"storm_cloud_5": [SKY + "cloud_5.glb", {"Material.001": Color(0.27, 0.28, 0.35)}],
	"storm_cloud_8": [SKY + "cloud_8.glb", {"Material.001": Color(0.24, 0.25, 0.32)}],
}
## Parts that give off light (string lights, lanterns, lamp glass): model
## key -> {material name: glow colour}. They glow at every time of day and
## carry a night scene (the fair, the firefly village) without real lights.
const GLOW := {
	"string_lights": {"lightGreen": Color(1.0, 0.86, 0.35), "lightRed": Color(1.0, 0.36, 0.3)},
	"lantern": {"_defaultMat": Color(1.0, 0.72, 0.32)},
	"lamp_post_old": {"_defaultMat": Color(1.0, 0.8, 0.45)},
	"street_light": {"Light.002": Color(1.0, 0.86, 0.55)},
	"street_light_one": {"Light.002": Color(1.0, 0.86, 0.55)},
	"traffic_light": {"Red.003": Color(1.0, 0.3, 0.24), "Green.004": Color(0.4, 1.0, 0.4)},
	"bus_parked": {"Lights": Color(1.0, 0.95, 0.6)},
	"night_brick_8": {"DarkGrey": Color(1.0, 0.8, 0.45)},
	"night_brick_13": {"DarkGrey": Color(0.92, 0.94, 1.0)},
	"night_block_6": {"DarkGrey": Color(1.0, 0.86, 0.55)},
	"night_block_14": {"DarkGrey": Color(1.0, 0.8, 0.45)},
	"night_house": {"DarkGrey": Color(1.0, 0.78, 0.42)},
}
## Kenney kits ship very pale material colours (they look washed out and
## blue-white under our sun), so their materials are repainted by name.
const KENNEY_PALETTE := {
	"grass": Color(0.32, 0.55, 0.2),
	"leafsGreen": Color(0.24, 0.5, 0.18),
	"leaves": Color(0.28, 0.52, 0.22),
	"colorYellow": Color(0.98, 0.78, 0.1),
	"yellow": Color(0.8, 0.58, 0.14),
	"green": Color(0.22, 0.46, 0.16),
	"woodBark": Color(0.44, 0.3, 0.2),
	"wood": Color(0.6, 0.42, 0.26),
	"woodDark": Color(0.42, 0.28, 0.18),
	"woodInner": Color(0.84, 0.68, 0.48),
	"stone": Color(0.6, 0.6, 0.57),
	"stoneDark": Color(0.44, 0.44, 0.43),
	"dirt": Color(0.55, 0.4, 0.27),
	"sand": Color(0.9, 0.82, 0.62),
	"grey": Color(0.64, 0.66, 0.68),
	"red": Color(0.78, 0.2, 0.17),
	"roof": Color(0.42, 0.25, 0.2),
	"pylon": Color(0.86, 0.7, 0.2),
	"foliage": Color(0.22, 0.46, 0.16),
	"roofRed": Color(0.74, 0.16, 0.14),
	"roofRedLight": Color(0.86, 0.24, 0.18),
	"roofLight": Color(0.16, 0.56, 0.36),
	"leafsDark": Color(0.14, 0.34, 0.16),
	"woodBarkDark": Color(0.36, 0.24, 0.17),
	"colorRed": Color(0.82, 0.18, 0.16),
	"colorTan": Color(0.86, 0.62, 0.38),
	"dirtDark": Color(0.4, 0.29, 0.2),
	"trainGrey": Color(0.22, 0.22, 0.24),
}
const CLOUD_KEYS: Array[String] = ["cloud_1", "cloud_3", "cloud_5", "cloud_8"]
## Tall things seen from further away.
const FAR_KEYS: Array[String] = ["tree_common_1", "tree_common_2", "palm_tall", "palm_long", "cliff_rock", "stone_a", "stone_c", "stone_f", "storm_stone_a", "storm_stone_c", "lamp_modern", "lamp_large", "cloud_1", "cloud_3", "cloud_5", "cloud_8", "coral_big",
	"falls", "falls_top", "cliff_top", "gorge", "gorge_top", "gorge_block", "pine_tall_a", "pine_tall_b", "pine_round", "mega_pine_2", "mega_pine_4", "tree_tall", "tree_thin", "tree_common_3", "tree_common_5", "string_lights", "lamp_post_old", "banner_red", "banner_green",
	"flat_a", "flat_b", "block_cream", "block_pink", "block_blue", "tower_brick", "tower_grey", "street_light", "street_light_one", "houseboat", "houseboat_red", "barge", "sailboat",
	"cottage_a", "cottage_c", "cottage_e", "cottage_n", "cottage_o", "cottage_r", "cottage_t",
	"tall_ship", "cruise_ship", "storm_cloud_1", "storm_cloud_3", "storm_cloud_5", "storm_cloud_8", "night_brick_8", "night_brick_13", "night_block_6", "night_block_14"]

## Side ground colours (painted ground in NatureFX style) for land maps.
const GROUND := {
	"mustard": Color(0.78, 0.68, 0.18),
	"mahasthangarh": Color(0.52, 0.55, 0.28),
	"padma": Color(0.74, 0.68, 0.52),
	"karnaphuli": Color(0.36, 0.5, 0.26),
	"madhupur": Color(0.33, 0.47, 0.2),
	"kaptai": Color(0.34, 0.5, 0.22),
	"mela": Color(0.38, 0.3, 0.19),
	"sundarbans_trail": Color(0.21, 0.18, 0.12),
	"madhabkunda": Color(0.27, 0.4, 0.19),
	"firefly": Color(0.3, 0.45, 0.2),
	"tea_estate": Color(0.29, 0.47, 0.17),
	"paddy": Color(0.42, 0.56, 0.22),
	"bamboo": Color(0.3, 0.42, 0.17),
	"nilgiri": Color(0.44, 0.43, 0.28),
	"bandarban": Color(0.27, 0.45, 0.18),
	"dhaka": Color(0.5, 0.5, 0.48),
	"sajek_road": Color(0.32, 0.5, 0.21),
	"kuakata": Color(0.38, 0.52, 0.22),
	"guava_market": Color(0.3, 0.44, 0.17),
	"kaptai_lake": Color(0.29, 0.48, 0.19),
	"jaflong": Color(0.58, 0.55, 0.48),
	"firefly_river": Color(0.25, 0.4, 0.17),
	"sky_padma": Color(0.36, 0.52, 0.22),
	"sky_sundarbans": Color(0.17, 0.27, 0.12),
	"sky_bay": Color(0.34, 0.5, 0.22),
	"sky_dhaka": Color(0.16, 0.16, 0.18),
}
## Water colours [deep, shallow, far].
const WATER := {
	"padma": [Color(0.12, 0.3, 0.36), Color(0.3, 0.46, 0.46), Color(0.42, 0.58, 0.66)],
	"karnaphuli": [Color(0.1, 0.26, 0.32), Color(0.24, 0.4, 0.42), Color(0.36, 0.52, 0.6)],
	"kaptai": [Color(0.04, 0.3, 0.42), Color(0.12, 0.5, 0.58), Color(0.3, 0.55, 0.72)],
	"sundarbans_canal": [Color(0.06, 0.17, 0.13), Color(0.16, 0.28, 0.2), Color(0.3, 0.42, 0.4)],
	"st_martin": [Color(0.02, 0.38, 0.5), Color(0.1, 0.66, 0.68), Color(0.24, 0.6, 0.8)],
	"sundarbans_trail": [Color(0.07, 0.09, 0.05), Color(0.2, 0.2, 0.12), Color(0.26, 0.28, 0.2)],
	"madhabkunda": [Color(0.03, 0.22, 0.26), Color(0.12, 0.42, 0.44), Color(0.3, 0.52, 0.58)],
	"firefly": [Color(0.03, 0.1, 0.1), Color(0.1, 0.22, 0.2), Color(0.2, 0.3, 0.34)],
	"paddy": [Color(0.16, 0.26, 0.14), Color(0.32, 0.42, 0.24), Color(0.46, 0.56, 0.5)],
	"bandarban": [Color(0.08, 0.22, 0.2), Color(0.22, 0.38, 0.32), Color(0.4, 0.52, 0.56)],
	"kuakata": [Color(0.04, 0.27, 0.36), Color(0.18, 0.47, 0.5), Color(0.38, 0.52, 0.62)],
	"guava_market": [Color(0.07, 0.19, 0.12), Color(0.2, 0.33, 0.19), Color(0.34, 0.46, 0.4)],
	"kaptai_lake": [Color(0.02, 0.2, 0.36), Color(0.08, 0.38, 0.5), Color(0.28, 0.5, 0.66)],
	"jaflong": [Color(0.02, 0.26, 0.24), Color(0.1, 0.48, 0.4), Color(0.28, 0.52, 0.54)],
	"firefly_river": [Color(0.02, 0.08, 0.09), Color(0.08, 0.18, 0.17), Color(0.18, 0.26, 0.3)],
	"sky_padma": [Color(0.09, 0.13, 0.09), Color(0.25, 0.25, 0.14), Color(0.28, 0.31, 0.24)],
	"sky_sundarbans": [Color(0.05, 0.16, 0.13), Color(0.16, 0.28, 0.21), Color(0.3, 0.42, 0.4)],
	"sky_bay": [Color(0.01, 0.12, 0.26), Color(0.03, 0.26, 0.4), Color(0.22, 0.4, 0.58)],
}

static var _meshes: Dictionary = {}
static var _sizes: Dictionary = {}
static var _mats: Dictionary = {}


static func handles(scene: String) -> bool:
	return ExtremeMaps.is_new_scene(scene)


## A plane map (no path or ground of its own under the lanes).
static func is_sky(scene: String) -> bool:
	return ExtremeMaps.is_sky_scene(scene)


# =============================================================================
# Ground
# =============================================================================

## The ground beside the path (and the path itself for the plane).
static func ground(chunk: Node3D, scene: String, chunk_length: float, path_width: float) -> void:
	var half := path_width * 0.5
	match scene:
		"sajek":
			_cloud_sea(chunk, chunk_length)
		"sky_storm":
			PlaceScenery._add_plane(chunk, "CloudSea", -140.0, 140.0, chunk_length, -4.0, _storm_sea())
		"sky_padma", "sky_bay":
			_plane(chunk, -180.0, 180.0, chunk_length, ExtremeMaps.SKY_WATER_Y, water_material(scene))
		"sky_sundarbans":
			# A wide river channel under the lanes, the mangrove forest beyond.
			_plane(chunk, -SUNDARBANS_BANK, SUNDARBANS_BANK, chunk_length, ExtremeMaps.SKY_WATER_Y, water_material(scene))
			for side in [-1.0, 1.0]:
				_plane(chunk, side * (SUNDARBANS_BANK - 0.3), side * 160.0, chunk_length, ExtremeMaps.SKY_WATER_Y + 0.25, ground_material(scene))
		"sky_dhaka":
			_plane(chunk, -160.0, 160.0, chunk_length, ExtremeMaps.SKY_STREET_Y, _street())
		"padma":
			_plane(chunk, -120.0, -half - 3.0, chunk_length, -0.35, water_material(scene))
			_plane(chunk, half + 3.0, 120.0, chunk_length, -0.35, water_material(scene))
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 3.2), chunk_length, -0.05, ground_material(scene))
		"karnaphuli":
			_plane(chunk, half + 4.0, 120.0, chunk_length, -0.35, water_material(scene))
			_plane(chunk, half, half + 4.2, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
		"kaptai":
			_plane(chunk, -120.0, -half - 2.0, chunk_length, -0.4, water_material(scene))
			_plane(chunk, -half - 2.2, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, 60.0, chunk_length, -0.05, ground_material(scene))
		"sundarbans_canal", "st_martin":
			_plane(chunk, -120.0, -half, chunk_length, -0.12, water_material(scene))
			_plane(chunk, half, 120.0, chunk_length, -0.12, water_material(scene))
		"sundarbans_trail":
			# A mud bank by the trail, a tidal channel, then the forest floor.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 2.6), chunk_length, -0.05, ground_material(scene))
				_plane(chunk, side * (half + 2.4), side * (half + 12.0), chunk_length, -0.3, water_material(scene))
				_plane(chunk, side * (half + 11.8), side * 70.0, chunk_length, -0.05, ground_material(scene))
		"paddy":
			# An earth bund along the path, then the flooded paddy.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 1.3), chunk_length, -0.02, ground_material(scene))
				_plane(chunk, side * (half + 1.2), side * 18.5, chunk_length, -0.14, water_material(scene))
				_plane(chunk, side * 18.3, side * 70.0, chunk_length, -0.03, ground_material(scene))
		"tea_estate":
			# The tea slopes climb away from the road on both sides.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 1.2), chunk_length, -0.05, ground_material(scene))
				_slope(chunk, side, half + 1.0, 70.0, TEA_RISE, chunk_length, ground_material(scene))
		"nilgiri":
			# A rock wall rises on the left; on the right a narrow verge, then a
			# long drop to a sea of cloud in the valley.
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, half + 3.4, chunk_length, -0.05, ground_material(scene))
			_slope(chunk, 1.0, half + 3.2, half + 9.0, -1.6, chunk_length, ground_material(scene))
			PlaceScenery._add_plane(chunk, "ValleyCloud", half + 8.0, 170.0, chunk_length, -14.0, _cloud_material())
		"bandarban":
			# A green hill climbs on the left; on the right a short verge, then
			# a long drop to the Sangu river far below.
			_slope(chunk, -1.0, half + 0.8, 46.0, 0.42, chunk_length, ground_material(scene))
			_plane(chunk, half, half + 2.6, chunk_length, -0.05, ground_material(scene))
			_slope(chunk, 1.0, half + 2.4, half + 16.0, -0.62, chunk_length, ground_material(scene))
			_plane(chunk, half + 14.0, 160.0, chunk_length, BANDARBAN_RIVER_Y, water_material(scene))
		"dhaka":
			# Concrete pavements on both sides, over the kerb's grass verge.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * (half + 0.25), side * 70.0, chunk_length, 0.03, concrete())
		"sajek_road":
			# The road runs along the top of a ridge: a narrow verge, then the
			# hillside falls away to a sea of cloud on both sides.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 2.8), chunk_length, 0.02, ground_material(scene))
				_slope(chunk, side, half + 2.6, half + 15.0, -0.7, chunk_length, ground_material(scene))
				PlaceScenery._add_plane(chunk, "ValleyCloud", minf(side * (half + 12.0), side * 170.0), maxf(side * (half + 12.0), side * 170.0), chunk_length, -10.0, _cloud_material())
		"kuakata":
			# Jhau forest and fields on the left, the beach and the sea on the right.
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, half + 18.0, chunk_length, 0.01, _sand())
			_plane(chunk, half + 17.0, 160.0, chunk_length, -0.25, water_material(scene))
		"guava_market":
			# The canal is a little wider than the lanes, then low orchard banks.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + CANAL_EXTRA), chunk_length, -0.12, water_material(scene))
				_plane(chunk, side * (half + CANAL_EXTRA - 0.2), side * 70.0, chunk_length, 0.12, ground_material(scene))
		"kaptai_lake":
			_plane(chunk, -140.0, -half, chunk_length, -0.12, water_material(scene))
			_plane(chunk, half, 140.0, chunk_length, -0.12, water_material(scene))
		"jaflong":
			# Clear water a little way out, then wide stony banks.
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 9.0), chunk_length, -0.12, water_material(scene))
				_plane(chunk, side * (half + 8.8), side * 80.0, chunk_length, -0.02, ground_material(scene))
		"firefly_river":
			for side in [-1.0, 1.0]:
				_plane(chunk, side * half, side * (half + 7.0), chunk_length, -0.12, water_material(scene))
				_plane(chunk, side * (half + 6.8), side * 70.0, chunk_length, 0.08, ground_material(scene))
		_:
			_plane(chunk, -60.0, -half, chunk_length, -0.05, ground_material(scene))
			_plane(chunk, half, 60.0, chunk_length, -0.05, ground_material(scene))


static func _plane(chunk: Node3D, x_a: float, x_b: float, chunk_length: float, y: float, mat: Material) -> void:
	PlaceScenery._add_plane(chunk, "MapGround", minf(x_a, x_b), maxf(x_a, x_b), chunk_length, y, mat)


## How steeply the tea slopes rise (metres up per metre out).
const TEA_RISE := 0.24
## Bandarban: how far below the road the river runs.
const BANDARBAN_RIVER_Y := -8.6
## The guava market's open water beside the lanes.
const CANAL_EXTRA := 4.6


## Dhaka's pavements: pale concrete slabs (a small seamless noise texture
## laid on in world space, so the chunks join without a seam).
static func concrete() -> Material:
	if _mats.has("concrete"):
		return _mats["concrete"]
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.62, 0.61, 0.58)
	mat.roughness = 0.95
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.frequency = 0.08
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.78, 0.78, 0.76))
	ramp.set_color(1, Color(1.0, 1.0, 0.98))
	var tex := NoiseTexture2D.new()
	tex.width = 128
	tex.height = 128
	tex.seamless = true
	tex.noise = noise
	tex.color_ramp = ramp
	mat.albedo_texture = tex
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.12, 0.12, 0.12)
	_mats["concrete"] = mat
	return mat


## A sloped strip of ground from x_a to x_b (measured outwards on `side`),
## rising `rise` metres per metre (negative: falling away).
static func _slope(chunk: Node3D, side: float, x_a: float, x_b: float, rise: float, chunk_length: float, mat: Material) -> void:
	var width := x_b - x_a
	var plane := PlaneMesh.new()
	var run := width * sqrt(1.0 + rise * rise)
	plane.size = Vector2(run, chunk_length)
	plane.subdivide_width = 3
	plane.subdivide_depth = 6
	var mi := MeshInstance3D.new()
	mi.name = "MapSlope"
	mi.mesh = plane
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mid := (x_a + x_b) * 0.5
	mi.position = Vector3(side * mid, -0.05 + rise * width * 0.5, -chunk_length * 0.5)
	mi.rotation.z = atan(rise) * side
	chunk.add_child(mi)


## The height of the tea slope at distance x from the middle of the road.
static func tea_y(x: float) -> float:
	return maxf(absf(x) - 5.0, 0.0) * TEA_RISE


static func _cloud_material() -> Material:
	_cloud_sea(null, 0.0)
	return _mats["cloud_sea"]


static func ground_material(scene: String) -> Material:
	var key := "ground_" + scene
	if _mats.has(key):
		return _mats[key]
	var base: Color = GROUND.get(scene, Color(0.4, 0.55, 0.25))
	var mat: Material
	var painted := NatureFX.get_grass_material()
	if painted is ShaderMaterial:
		var sm := (painted as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("color_a", base.darkened(0.12))
		sm.set_shader_parameter("color_b", base.lightened(0.1))
		sm.set_shader_parameter("color_c", base.lerp(Color(0.62, 0.55, 0.32), 0.45))
		mat = sm
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = base
		plain.roughness = 1.0
		mat = plain
	_mats[key] = mat
	return mat


## Water of a map (the path on water maps, the river or lake beside it).
static func water_material(scene: String) -> Material:
	var key := "water_" + scene
	if _mats.has(key):
		return _mats[key]
	var cols: Array = WATER.get(scene, WATER["padma"])
	var mat: Material
	var fancy := NatureFX.get_water_material("haor")
	if fancy is ShaderMaterial:
		var sm := (fancy as ShaderMaterial).duplicate() as ShaderMaterial
		sm.set_shader_parameter("deep_color", cols[0])
		sm.set_shader_parameter("shallow_color", cols[1])
		sm.set_shader_parameter("far_color", cols[2])
		if scene == "st_martin":
			sm.set_shader_parameter("crest_amount", 0.7)
			sm.set_shader_parameter("reflect_amount", 0.25)
		elif scene == "sky_padma" or scene == "sky_bay" or scene == "sky_sundarbans":
			# Seen from the air: less mirror, so the river's own colour shows.
			sm.set_shader_parameter("crest_amount", 0.45 if scene == "sky_bay" else 0.15)
			sm.set_shader_parameter("reflect_amount", 0.08)
			# The muddy river is matt (a glossy one mirrors the white sky);
			# the open sea keeps a little shine.
			var river := scene != "sky_bay"
			sm.set_shader_parameter("gloss_roughness", 0.8 if river else 0.4)
			sm.set_shader_parameter("gloss_specular", 0.06 if river else 0.25)
			sm.set_shader_parameter("sparkle", 0.1 if river else 0.25)
			if river:
				sm.set_shader_parameter("far_color", cols[2])
				sm.set_shader_parameter("far_amount", 0.6)
		elif scene == "jaflong" or scene == "kaptai_lake":
			# Clear or calm water: little foam, less sky in it, so its own
			# green or blue shows.
			sm.set_shader_parameter("crest_amount", 0.15)
			sm.set_shader_parameter("reflect_amount", 0.1)
		elif ["sundarbans_trail", "paddy", "firefly", "madhabkunda", "guava_market", "firefly_river"].has(scene):
			# Still, muddy or shaded water: little sky in it, no white caps.
			sm.set_shader_parameter("crest_amount", 0.0)
			sm.set_shader_parameter("reflect_amount", 0.08)
			# Dull, not glassy: a mirror-like gloss turns it sky blue.
			sm.set_shader_parameter("gloss_roughness", 0.5)
			sm.set_shader_parameter("gloss_specular", 0.2)
			sm.set_shader_parameter("sparkle", 0.0)
		mat = sm
	else:
		var plain := StandardMaterial3D.new()
		plain.albedo_color = (cols[1] as Color)
		plain.roughness = 0.25
		plain.metallic = 0.1
		mat = plain
	_mats[key] = mat
	return mat


## Sajek: a soft white sea of cloud far below the plane.
static func _cloud_sea(chunk: Node3D, chunk_length: float) -> void:
	var mat: StandardMaterial3D = _mats.get("cloud_sea")
	if mat == null:
		mat = StandardMaterial3D.new()
		mat.albedo_color = Color(0.34, 0.42, 0.62)
		mat.roughness = 1.0
		# Soft patches, so the sea of cloud reads as cloud and not as a white
		# floor (one small noise texture, laid on in world space so the
		# chunks join without a seam).
		var noise := FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.frequency = 0.012
		noise.fractal_octaves = 3
		var ramp := Gradient.new()
		ramp.set_color(0, Color(0.5, 0.52, 0.6))
		ramp.set_color(1, Color(1.0, 1.0, 1.0))
		var tex := NoiseTexture2D.new()
		tex.width = 256
		tex.height = 256
		tex.seamless = true
		tex.noise = noise
		tex.color_ramp = ramp
		mat.albedo_texture = tex
		mat.uv1_triplanar = true
		mat.uv1_world_triplanar = true
		mat.uv1_scale = Vector3(0.025, 0.025, 0.025)
		_mats["cloud_sea"] = mat
	if chunk != null:
		PlaceScenery._add_plane(chunk, "CloudSea", -140.0, 140.0, chunk_length, -4.0, mat)


# =============================================================================
# Scenery
# =============================================================================

static func dress(chunk: Node3D, scene: String, chunk_length: float) -> void:
	var root := Node3D.new()
	root.name = "MapDress"
	chunk.add_child(root)
	var idx: int = int(chunk.get("chunk_index"))
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s_%d" % [scene, idx])
	var level: String = GraphicsSettings.get_level()
	var rich: float = 1.0 if level == "high" else (0.75 if level == "medium" else 0.5)
	var plan := {}
	var village := {"items": {}, "clear": [], "occupied": [], "boats": [], "animals": []}
	var L := chunk_length
	_current_root = root
	match scene:
		"mustard":
			_mustard(plan, village, rng, L, idx, rich)
		"mahasthangarh":
			_ruins(plan, village, rng, L, idx, rich)
		"padma":
			_padma(plan, village, rng, L, idx, rich)
		"karnaphuli":
			_karnaphuli(plan, village, rng, L, idx, rich)
		"madhupur":
			_madhupur(plan, village, rng, L, idx, rich)
		"kaptai":
			_kaptai(plan, village, rng, L, idx, rich)
		"sundarbans_canal":
			_mangroves(plan, village, rng, L, idx, rich)
		"st_martin":
			_st_martin(plan, village, rng, L, idx, rich)
		"sajek":
			_sajek(plan, village, rng, L, idx, rich)
		"sky_padma":
			_sky_padma(plan, village, rng, L, idx, rich)
		"sky_sundarbans":
			_sky_sundarbans(plan, village, rng, L, idx, rich)
		"sky_bay":
			_sky_bay(plan, village, rng, L, idx, rich)
		"sky_storm":
			_sky_storm(plan, village, rng, L, idx, rich)
		"sky_dhaka":
			_sky_dhaka(plan, village, rng, L, idx, rich)
		"mela":
			_mela(plan, village, rng, L, idx, rich)
		"sundarbans_trail":
			_trail(plan, village, rng, L, idx, rich)
		"madhabkunda":
			_madhabkunda(plan, village, rng, L, idx, rich)
		"firefly":
			_firefly(plan, village, rng, L, idx, rich)
		"tea_estate":
			_tea_estate(plan, village, rng, L, idx, rich)
		"paddy":
			_paddy(plan, village, rng, L, idx, rich)
		"bamboo":
			_bamboo(plan, village, rng, L, idx, rich)
		"nilgiri":
			_nilgiri(plan, village, rng, L, idx, rich)
		"bandarban":
			_bandarban(plan, village, rng, L, idx, rich)
		"dhaka":
			_dhaka(plan, village, rng, L, idx, rich)
		"sajek_road":
			_sajek_road(plan, village, rng, L, idx, rich)
		"kuakata":
			_kuakata(plan, village, rng, L, idx, rich)
		"guava_market":
			_guava_market(plan, village, rng, L, idx, rich)
		"kaptai_lake":
			_kaptai_lake(plan, village, rng, L, idx, rich)
		"jaflong":
			_jaflong(plan, village, rng, L, idx, rich)
		"firefly_river":
			_firefly_river(plan, village, rng, L, idx, rich)
	_build(root, plan, level)
	if not (village["items"] as Dictionary).is_empty():
		var profile: Dictionary = VillageScenery.PROFILES.get(level, VillageScenery.PROFILES["medium"])
		VillageScenery._build_instances(root, village, L, profile)


static func _z(rng: RandomNumberGenerator, L: float) -> float:
	return -rng.randf_range(0.0, L)


static func _v(village: Dictionary, kind: String, pos: Vector3, yaw: float, scale: float) -> void:
	PlaceScenery._add(village, kind, pos, yaw, scale)


# --- Mustard fields ------------------------------------------------------------

static func _mustard(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# A low earth bank by the path, then the field: flowers thick near
		# the path, thinner further out (the painted ground is the field).
		var n := int(46 * rich)
		for i in n:
			var x := side * (4.7 + pow(rng.randf(), 1.6) * 24.0)
			var key: String = ["flower_y_a", "flower_y_b", "flower_y_c"][rng.randi() % 3]
			_put(plan, key, Vector3(x, 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.45, 0.75))
		if rng.randf() < 0.55:
			_v(village, "haystack", Vector3(side * rng.randf_range(9.0, 18.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		if rng.randf() < 0.5:
			_v(village, "taal", Vector3(side * rng.randf_range(12.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		# A line of village trees far behind the field.
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(34.0, 46.0), 0.0, -L * (float(i) + rng.randf()) / 3.0), rng.randf() * TAU, rng.randf_range(6.0, 8.5))
		if posmod(idx + (0 if side < 0 else 3), 6) == 0:
			var hz := -L * 0.5
			_v(village, "house_tin", Vector3(side * 24.0, 0.0, hz), PI * 0.5 * -side, 1.0)
			_put(plan, "cart", Vector3(side * 20.5, 0.0, hz + 3.0), rng.randf() * TAU, 1.3)
		if rng.randf() < 0.35:
			_put(plan, "fence", Vector3(side * 5.6, 0.0, _z(rng, L)), PI * 0.5, 0.9)


# --- Mahasthangarh ruins -------------------------------------------------------

static func _ruins(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# The citadel's old brick walls run along the path, broken here and there.
		var z := 0.0
		while z > -L:
			var key: String = ["wall", "wall_broken", "wall_half", "wall_broken", "wall_arch"][rng.randi() % 5]
			_put(plan, key, Vector3(side * 7.2, 0.0, z - 1.0), PI * 0.5, rng.randf_range(2.6, 3.2))
			z -= rng.randf_range(2.1, 2.6)
		# Pillars, brick steps and fallen stones inside the walls.
		if rng.randf() < 0.7:
			_put(plan, "pillar", Vector3(side * rng.randf_range(5.0, 6.2), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.2, 3.0))
		if rng.randf() < 0.45:
			_put(plan, "stairs", Vector3(side * rng.randf_range(10.0, 14.0), 0.0, _z(rng, L)), (0.0 if side < 0 else PI) + PI * 0.5, rng.randf_range(1.6, 2.2))
		# A second, higher wall ring behind, then old trees on the mound.
		for i in 2:
			var key: String = ["wall", "wall_arch", "wall"][rng.randi() % 3]
			_put(plan, key, Vector3(side * rng.randf_range(15.0, 18.0), 0.0, -L * (float(i) + rng.randf()) * 0.5), PI * 0.5 + rng.randf_range(-0.2, 0.2), rng.randf_range(3.5, 4.5))
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(20.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 9.0))
		for i in int(8 * rich):
			_put(plan, ["grass_tall", "fern", "bush_common"][rng.randi() % 3], Vector3(side * rng.randf_range(4.4, 6.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.9))
		if rng.randf() < 0.4:
			_put(plan, "rock_wide", Vector3(side * rng.randf_range(8.5, 13.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))


# --- Padma river -------------------------------------------------------------

static func _padma(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Lamp posts every 20 m on both sides (lined up across the road).
		_put(plan, "lamp_modern", Vector3(side * 5.2, 0.0, -L * 0.5), PI * 0.5 * side, 4.6)
		# Sand bars (char) with kash grass far out in the river.
		if posmod(idx + (1 if side > 0 else 4), 5) == 0:
			var cx := side * rng.randf_range(30.0, 55.0)
			_put(plan, "rock_wide", Vector3(cx, -0.9, -L * 0.5), rng.randf() * TAU, 1.6)
			for i in int(8 * rich):
				_v(village, "kash", Vector3(cx + rng.randf_range(-6.0, 6.0), -0.3, -L * 0.5 + rng.randf_range(-7.0, 7.0)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		if rng.randf() < 0.22:
			_v(village, "sail_boat", Vector3(side * rng.randf_range(22.0, 60.0), -0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
		for i in int(5 * rich):
			_v(village, "kash", Vector3(side * rng.randf_range(4.8, 6.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.0))


# --- Karnaphuli ---------------------------------------------------------------

static func _karnaphuli(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# The river and the port on the right, the hills of Chattogram on the left.
	_put(plan, "lamp_large", Vector3(5.4, 0.0, -L * 0.5), -PI * 0.5, 5.2)
	_put(plan, "lamp_large", Vector3(-5.4, 0.0, -L * 0.5), PI * 0.5, 5.2)
	if posmod(idx, 3) == 0:
		_put(plan, "overhead", Vector3(0.0, 0.0, -L * 0.25), 0.0, 6.2)
	if rng.randf() < 0.35:
		_v(village, "sea_boat", Vector3(rng.randf_range(16.0, 50.0), -0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.2, 1.7))
	if posmod(idx, 2) == 0:
		_v(village, "tea_hill", Vector3(-rng.randf_range(36.0, 48.0), -1.5, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
	for i in 3:
		_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(-rng.randf_range(8.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
	for i in int(6 * rich):
		_put(plan, ["bush_common", "grass_tall"][rng.randi() % 2], Vector3(-rng.randf_range(5.0, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 1.0))
	_put(plan, "barrier", Vector3(5.0, 0.0, -L * 0.25), PI * 0.5, 0.9)
	_put(plan, "barrier", Vector3(5.0, 0.0, -L * 0.75), PI * 0.5, 0.9)


# --- Madhupur -----------------------------------------------------------------

static func _madhupur(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Pineapple beds in rows beside the path.
		var rows := [5.2, 6.6, 8.0, 9.4, 10.8] if rich > 0.6 else [5.4, 7.4, 9.4]
		for x: float in rows:
			var z := -rng.randf_range(0.2, 1.2)
			while z > -L:
				_put(plan, "pineapple", Vector3(side * (x + rng.randf_range(-0.15, 0.15)), 0.0, z), rng.randf() * TAU, rng.randf_range(0.7, 0.9))
				z -= rng.randf_range(1.3, 1.7)
		# The sal forest behind them: tall straight trees, ferns under them.
		for i in 5:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(14.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.5, 10.0))
		for i in int(6 * rich):
			_put(plan, ["fern", "bush_common"][rng.randi() % 2], Vector3(side * rng.randf_range(12.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.1))
		if rng.randf() < 0.3:
			_put(plan, "log_stack", Vector3(side * rng.randf_range(12.0, 13.5), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)
		if rng.randf() < 0.25:
			_v(village, "bamboo", Vector3(side * rng.randf_range(13.0, 18.0), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)


# --- Kaptai -------------------------------------------------------------------

static func _kaptai(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Left: the lake, its little islands and a boat. Right: steep rock hills.
	if posmod(idx, 4) == 1:
		var ix := -rng.randf_range(26.0, 50.0)
		_v(village, "tea_hill", Vector3(ix, -2.2, -L * 0.5), rng.randf() * TAU, rng.randf_range(0.6, 0.9))
	if rng.randf() < 0.3:
		_v(village, "boat", Vector3(-rng.randf_range(10.0, 30.0), -0.35, _z(rng, L)), rng.randf() * TAU, 1.2)
	for i in int(4 * rich):
		_put(plan, ["bush_common", "grass_tall"][rng.randi() % 2], Vector3(-rng.randf_range(4.4, 5.8), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))
	# The hill side: a rock face right by the road, then green tops.
	var z := 0.0
	while z > -L:
		var key: String = ["cliff_rock", "stone_a", "stone_c", "stone_f", "cliff_rock"][rng.randi() % 5]
		_put(plan, key, Vector3(rng.randf_range(6.2, 8.0), -0.2, z - 2.0), rng.randf() * TAU, rng.randf_range(5.0, 8.5))
		z -= rng.randf_range(3.2, 4.4)
	for i in 3:
		_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(rng.randf_range(11.0, 22.0), rng.randf_range(2.0, 5.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
	if posmod(idx, 2) == 0:
		_v(village, "tea_hill", Vector3(rng.randf_range(28.0, 40.0), -1.5, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.1, 1.5))
	if rng.randf() < 0.45:
		_put(plan, "bamboo", Vector3(rng.randf_range(4.6, 5.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.6, 3.4))


# --- Sundarbans canal ---------------------------------------------------------

static func _mangroves(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Mud banks with breathing roots, then the mangrove wall.
		_v(village, "bank_mud", Vector3(side * 6.2, -0.05, -L * 0.25), 0.0 if side < 0 else PI, 1.0)
		_v(village, "bank_mud", Vector3(side * 6.2, -0.05, -L * 0.75), 0.0 if side < 0 else PI, 1.0)
		for i in int(6 * rich):
			_v(village, "roots", Vector3(side * rng.randf_range(5.4, 8.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		for i in 4:
			var kind: String = ["sundari", "keora", "garan", "sundari"][rng.randi() % 4]
			_v(village, kind, Vector3(side * rng.randf_range(7.5, 16.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.3))
		for i in 2:
			_v(village, "golpata", Vector3(side * rng.randf_range(7.0, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 0.8))
		for i in 3:
			_put(plan, "tree_common_%d" % (1 + rng.randi() % 2), Vector3(side * rng.randf_range(18.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 8.5))


# --- St Martin ----------------------------------------------------------------

static func _st_martin(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Coral rocks in the shallow water near the lanes.
		for i in int(3 * rich) + 1:
			_put(plan, "coral", Vector3(side * rng.randf_range(5.2, 12.0), -0.4, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.6))
		if rng.randf() < 0.4:
			_put(plan, "coral_big", Vector3(side * rng.randf_range(14.0, 28.0), -0.6, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.6, 4.2))
		if rng.randf() < 0.18:
			_put(plan, "dinghy", Vector3(side * rng.randf_range(10.0, 25.0), -0.15, _z(rng, L)), rng.randf() * TAU, 0.9)
	# The island: a sand beach with coconut palms on the left every few chunks.
	if posmod(idx, 3) != 2:
		PlaceScenery._add_plane(_root_of(plan), "Sand", -42.0, -16.0, L, -0.02, _sand())
		for i in 3:
			_put(plan, ["palm_tall", "palm_long"][rng.randi() % 2], Vector3(-rng.randf_range(18.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
		_v(village, "coconut", Vector3(-rng.randf_range(20.0, 36.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
	if rng.randf() < 0.3:
		_v(village, "sea_boat", Vector3(rng.randf_range(18.0, 60.0), -0.3, _z(rng, L)), rng.randf() * TAU, 1.4)


static func _sand() -> Material:
	if not _mats.has("sand"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.93, 0.86, 0.68)
		m.roughness = 1.0
		_mats["sand"] = m
	return _mats["sand"]


## A river char: grey-tan silt (the beach's white sand glares from the air).
static func _silt() -> Material:
	if not _mats.has("silt"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.62, 0.57, 0.44)
		m.roughness = 1.0
		_mats["silt"] = m
	return _mats["silt"]


# --- Sajek sky ----------------------------------------------------------------

static func _sajek(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Puffs on the cloud sea, ridges of green hills rising out of it on both
	# sides with trees on top, and rock peaks far away.
	for i in int(3 * rich) + 1:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(4.0, 60.0)
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(x, -4.4, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.6, 3.4))
	for side: float in [-1.0, 1.0]:
		# Far green ridges rising out of the cloud sea, well clear of the
		# lanes so the plane always stays the thing in front.
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(46.0, 58.0), -8.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.25))
		if posmod(idx + (1 if side < 0 else 0), 4) == 0:
			_v(village, "blue_hill", Vector3(side * rng.randf_range(64.0, 80.0), -12.0, -L * 0.5), 0.0 if side < 0 else PI, rng.randf_range(1.6, 2.1))
		if rng.randf() < 0.35:
			_put(plan, ["stone_a", "stone_c", "stone_f"][rng.randi() % 3], Vector3(side * rng.randf_range(34.0, 64.0), -8.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(14.0, 22.0))


# --- Phase 4 sky maps ------------------------------------------------------------

const SUNDARBANS_BANK := 9.0


static func _storm_sea() -> Material:
	if not _mats.has("storm_sea"):
		var mat := (_cloud_material() as StandardMaterial3D).duplicate() as StandardMaterial3D
		mat.albedo_color = Color(0.2, 0.22, 0.3)
		_mats["storm_sea"] = mat
	return _mats["storm_sea"]


static func _street() -> Material:
	if not _mats.has("night_street"):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.13, 0.13, 0.15)
		m.roughness = 0.7
		_mats["night_street"] = m
	return _mats["night_street"]


## The Padma and the Meghna from the air: wide water, sand bars with kash,
## sailboats and barges, green banks with villages far off.
static func _sky_padma(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var w := ExtremeMaps.SKY_WATER_Y
	for side: float in [-1.0, 1.0]:
		if posmod(idx + (1 if side > 0 else 3), 4) == 0:
			var cx := side * rng.randf_range(14.0, 40.0)
			PlaceScenery._add_plane(_root_of(plan), "Char", cx - 9.0, cx + 9.0, L * 0.7, w + 0.06, _silt())
			for i in int(10 * rich):
				_v(village, "kash", Vector3(cx + rng.randf_range(-8.0, 8.0), w + 0.06, -L * 0.35 + rng.randf_range(-L * 0.3, L * 0.3)), rng.randf() * TAU, rng.randf_range(0.8, 1.3))
		if rng.randf() < 0.45:
			_put(plan, "sailboat", Vector3(side * rng.randf_range(7.0, 40.0), w - 0.1, _z(rng, L)), rng.randf_range(-0.4, 0.4), rng.randf_range(2.6, 4.0))
		if rng.randf() < 0.2:
			_put(plan, "barge", Vector3(side * rng.randf_range(12.0, 45.0), w - 0.2, _z(rng, L)), rng.randf_range(-0.2, 0.2), 1.6)
		if rng.randf() < 0.3:
			_put(plan, ["rowboat", "rowboat_blue"][rng.randi() % 2], Vector3(side * rng.randf_range(6.0, 25.0), w - 0.05, _z(rng, L)), rng.randf() * TAU, 0.7)
		# The far green bank with its trees and villages.
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			var bx := side * rng.randf_range(70.0, 90.0)
			PlaceScenery._add_plane(_root_of(plan), "Bank", minf(bx, bx + side * 60.0), maxf(bx, bx + side * 60.0), L, w + 0.3, ground_material("sky_padma"))
			for i in int(5 * rich) + 2:
				_put(plan, ["tree_common_1", "tree_common_2", "palm_tall"][rng.randi() % 3], Vector3(bx + side * rng.randf_range(1.0, 20.0), w + 0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 11.0))
	for i in int(2 * rich) + 1:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(10.0, 70.0)
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(x, rng.randf_range(9.0, 16.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.0, 4.0))


## The Sundarbans from just over the trees: a dark river channel under the
## lanes, the mangrove wall on both banks, mist lying on the water.
static func _sky_sundarbans(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var w := ExtremeMaps.SKY_WATER_Y
	var land := w + 0.25
	for side: float in [-1.0, 1.0]:
		for i in int(6 * rich):
			_v(village, "roots", Vector3(side * rng.randf_range(SUNDARBANS_BANK - 0.5, SUNDARBANS_BANK + 3.0), land, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.2))
		# The forest wall: thick near the bank, tall trees further in.
		for i in int(8 * rich) + 3:
			var kind: String = ["sundari", "keora", "garan", "sundari"][rng.randi() % 4]
			_v(village, kind, Vector3(side * rng.randf_range(SUNDARBANS_BANK + 1.0, 30.0), land, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.3, 2.0))
		for i in int(5 * rich) + 2:
			_put(plan, ["tree_common_3", "tree_common_5", "tree_common_1"][rng.randi() % 3], Vector3(side * rng.randf_range(SUNDARBANS_BANK + 2.0, 60.0), land, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 12.0))
		for i in 2:
			_v(village, "golpata", Vector3(side * rng.randf_range(SUNDARBANS_BANK, SUNDARBANS_BANK + 2.5), land, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.0))
		# Mist lying on the river and in the forest.
		if rng.randf() < 0.5 * rich + 0.2:
			_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(side * rng.randf_range(4.0, 40.0), w + rng.randf_range(-0.6, 0.6), _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.6, 2.8))
	for i in int(2 * rich):
		_put(plan, ["lily_large", "lily_small"][rng.randi() % 2], Vector3(rng.randf_range(-7.0, 7.0), w + 0.02, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.5))
	if rng.randf() < 0.18:
		_put(plan, "rowboat", Vector3(rng.randf_range(-7.0, 7.0), w - 0.05, _z(rng, L)), rng.randf_range(-0.3, 0.3), 0.7)


## The Bay of Bengal: open sea, a cruise ship and tall ships far out,
## fishing boats, palm islands now and then, gulls.
static func _sky_bay(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var w := ExtremeMaps.SKY_WATER_Y
	for side: float in [-1.0, 1.0]:
		if posmod(idx + (0 if side < 0 else 3), 6) == 0:
			_put(plan, "cruise_ship", Vector3(side * rng.randf_range(30.0, 55.0), w - 0.6, -L * 0.5), rng.randf_range(-0.15, 0.15), rng.randf_range(9.0, 12.0))
		if rng.randf() < 0.3:
			_put(plan, "tall_ship", Vector3(side * rng.randf_range(12.0, 50.0), w - 0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(4.0, 6.0))
		if rng.randf() < 0.3:
			_v(village, "sea_boat", Vector3(side * rng.randf_range(8.0, 40.0), w - 0.1, _z(rng, L)), rng.randf() * TAU, 1.3)
		# A palm island every few chunks.
		if posmod(idx + (2 if side < 0 else 0), 5) == 0:
			var ix := side * rng.randf_range(22.0, 50.0)
			PlaceScenery._add_plane(_root_of(plan), "Island", ix - 7.0, ix + 7.0, L * 0.45, w + 0.08, _sand())
			for i in 4:
				_put(plan, ["palm_tall", "palm_long"][rng.randi() % 2], Vector3(ix + rng.randf_range(-5.0, 5.0), w + 0.08, -L * 0.22 + rng.randf_range(-L * 0.18, L * 0.18)), rng.randf() * TAU, rng.randf_range(5.0, 8.0))
		if rng.randf() < 0.35:
			_put(plan, "seagull", Vector3(side * rng.randf_range(5.0, 25.0), rng.randf_range(4.0, 10.0), _z(rng, L)), rng.randf_range(-0.5, 0.5), 0.6)
	for i in int(2 * rich) + 1:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(10.0, 80.0)
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(x, rng.randf_range(10.0, 18.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.5, 4.5))


## The storm sky: a dark sea of cloud with dark puffs and rock peaks.
static func _sky_storm(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for i in int(4 * rich) + 2:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(4.0, 70.0)
		_put(plan, "storm_" + CLOUD_KEYS[rng.randi() % 4], Vector3(x, rng.randf_range(-5.0, -3.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.0, 4.5))
	for i in int(2 * rich) + 1:
		var x := (1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(12.0, 70.0)
		_put(plan, "storm_" + CLOUD_KEYS[rng.randi() % 4], Vector3(x, rng.randf_range(10.0, 18.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(4.0, 7.0))
	for side: float in [-1.0, 1.0]:
		if rng.randf() < 0.35:
			_put(plan, ["storm_stone_a", "storm_stone_c"][rng.randi() % 2], Vector3(side * rng.randf_range(30.0, 64.0), -8.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(14.0, 22.0))


## Dhaka at night from just over the roofs: a lit avenue under the lanes,
## low roofs near it, tall towers further out, street lights and buses.
static func _sky_dhaka(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var g := ExtremeMaps.SKY_STREET_Y
	for side: float in [-1.0, 1.0]:
		var face := PI * 0.5 * -side
		# Low houses along the avenue (their roofs stay under the plane).
		var z := -rng.randf_range(0.0, 1.5)
		while z > -L:
			# Mostly the light house model (5k triangles); the windowed block
			# (14k) only now and then, so the street stays light for phones.
			var key: String = "night_block_6" if rng.randf() < 0.12 else "night_house"
			var h: float = rng.randf_range(3.6, 4.8) if key == "night_house" else rng.randf_range(4.2, 5.0)
			var size := _model_size(key)
			var wide := size.x * h
			var deep := size.z * h
			_put(plan, key, Vector3(side * (4.4 + deep * 0.5), g, z - wide * 0.5), face, h)
			z -= wide + rng.randf_range(0.3, 1.2)
		# Towers further out, lit window by window.
		var tz := -rng.randf_range(0.0, 4.0)
		while tz > -L:
			# The two finest towers (28k triangles each) are the rarer ones.
			var tkey: String = ["night_brick_8", "night_block_6", "night_brick_8", "night_block_6", "night_brick_13", "night_block_14"][rng.randi() % 6]
			var th: float = rng.randf_range(14.0, 24.0)
			var tsize := _model_size(tkey)
			var twide := tsize.x * th
			_put(plan, tkey, Vector3(side * rng.randf_range(12.0, 22.0), g, tz - twide * 0.5), face + rng.randf_range(-0.2, 0.2), th)
			# Lower graphics levels leave wider gaps between the towers.
			tz -= twide + rng.randf_range(2.0, 6.0) + (1.0 - rich) * twide * 2.0
		if rng.randf() < 0.6 * rich:
			_put(plan, ["night_brick_8", "night_block_6"][rng.randi() % 2], Vector3(side * rng.randf_range(28.0, 60.0), g, _z(rng, L)), face, rng.randf_range(22.0, 34.0))
		_put(plan, "street_light", Vector3(side * 2.6, g, -L * 0.5), PI * 0.5 * side, 6.0)
		if posmod(idx + (0 if side < 0 else 1), 3) == 0:
			_put(plan, "bus_parked", Vector3(side * 1.4, g, -L * rng.randf_range(0.2, 0.8)), 0.0, 2.9)
	if posmod(idx, 4) == 2:
		_put(plan, "overhead", Vector3(0.0, g, -L * 0.6), 0.0, 6.4)


# --- Village fair (mela) -------------------------------------------------------

static func _mela(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var root := _current_root
	for side: float in [-1.0, 1.0]:
		var face := PI * 0.5 * -side
		# A row of stalls facing the path, red, green and plain in turn.
		var z := -rng.randf_range(0.5, 2.0)
		var n := 0
		while z > -L + 1.0:
			var key: String = ["stall_red", "stall_green"][posmod(idx + n + (1 if side > 0 else 0), 2)]
			_put(plan, key, Vector3(side * 7.6, 0.0, z - 1.6), face, 2.6)
			if rng.randf() < 0.4:
				_put(plan, "stool", Vector3(side * 5.6, 0.0, z - rng.randf_range(0.6, 2.6)), rng.randf() * TAU, 0.42)
			z -= rng.randf_range(4.2, 5.0)
			n += 1
		# A string of lights along the stall fronts, held up by lamp posts.
		var lz := -0.3
		while lz > -L:
			_put(plan, "string_lights", Vector3(side * 5.25, 3.05, lz - 0.95), PI * 0.5, 0.6)
			lz -= 1.9
		_put(plan, "lamp_post_old", Vector3(side * 5.1, 0.0, -1.0), 0.0, 3.4)
		_put(plan, "lamp_post_old", Vector3(side * 5.1, 0.0, -L * 0.5 - 1.0), 0.0, 3.4)
		_put(plan, "lantern", Vector3(side * 4.75, 0.0, -L * 0.25), 0.0, 1.7)
		_put(plan, "lantern", Vector3(side * 4.75, 0.0, -L * 0.75), 0.0, 1.7)
		# Banners and paper flags behind, then the village: tin houses and trees.
		_put(plan, ["banner_red", "banner_green"][posmod(idx + (1 if side > 0 else 0), 2)], Vector3(side * 9.4, 0.0, _z(rng, L)), face, 3.6)
		_v(village, "flags", Vector3(side * 10.6, 0.0, -rng.randf_range(2.0, 6.0)), 0.0, 1.0)
		if rng.randf() < float(0.45 * rich + 0.1):
			_v(village, "balloons", Vector3(side * rng.randf_range(4.9, 5.3), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)
		if posmod(idx + (0 if side < 0 else 2), 4) == 1:
			_v(village, "house_tin", Vector3(side * rng.randf_range(15.0, 19.0), 0.0, -L * 0.5), PI * 0.5 * -side, 1.0)
		for i in 2:
			_put(plan, "tree_common_%d" % [1, 2, 3][rng.randi() % 3], Vector3(side * rng.randf_range(20.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 9.0))
		if rng.randf() < 0.5:
			_v(village, "taal", Vector3(side * rng.randf_range(16.0, 30.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
	# Strings of lights across the path, high over the riders, on tall posts.
	if posmod(idx, 2) == 0:
		var cz := -L * 0.5
		for side: float in [-1.0, 1.0]:
			_put(plan, "lamp_post_old", Vector3(side * 4.7, 0.0, cz), 0.0, 5.6)
		for i in 5:
			_put(plan, "string_lights", Vector3(-3.8 + float(i) * 1.9, 5.3, cz), 0.0, 0.6)
	# The nagordola, every few chunks on one side or the other.
	if posmod(idx, 4) == 2:
		var wside := 1.0 if posmod(idx / 4, 2) == 0 else -1.0
		var wx := wside * 21.0
		_v(village, "wheel_stand", Vector3(wx, 0.0, -L * 0.5), PI * 0.5, 1.0)
		PlaceScenery._add_wheel(root, Vector3(wx, PlaceMeshes.WHEEL_HUB_Y, -L * 0.5), true, 160.0)


# --- Sundarbans trail ------------------------------------------------------------

static func _trail(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Breathing roots in the mud by the trail, a plank walk now and then.
		for i in int(7 * rich) + 2:
			_v(village, "roots", Vector3(side * rng.randf_range(4.5, 6.4), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.7, 1.1))
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			var pz := -rng.randf_range(2.0, L - 6.0)
			for k in 3:
				_put(plan, "bridge_wood", Vector3(side * (7.4 + float(k) * 1.95), -0.32, pz), PI * 0.5, 0.78)
		# Mangroves across the channel, golpata at the water's edge.
		_v(village, "bank_mud", Vector3(side * 16.6, -0.05, -L * 0.25), 0.0 if side < 0 else PI, 1.0)
		_v(village, "bank_mud", Vector3(side * 16.6, -0.05, -L * 0.75), 0.0 if side < 0 else PI, 1.0)
		for i in int(5 * rich) + 2:
			var kind: String = ["sundari", "keora", "garan", "sundari"][rng.randi() % 4]
			_v(village, kind, Vector3(side * rng.randf_range(16.5, 28.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.0, 1.4))
		for i in 2:
			_v(village, "golpata", Vector3(side * rng.randf_range(6.4, 7.0), -0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 0.85))
		for i in 2:
			_put(plan, "tree_common_%d" % [1, 2][rng.randi() % 2], Vector3(side * rng.randf_range(28.0, 40.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.5, 9.0))
		if rng.randf() < 0.4:
			_put(plan, ["log", "stump_old"][rng.randi() % 2], Vector3(side * rng.randf_range(4.8, 6.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))
		if rng.randf() < 0.35:
			_put(plan, ["mushroom_tan", "mushroom_red"][rng.randi() % 2], Vector3(side * rng.randf_range(4.6, 5.8), 0.0, _z(rng, L)), rng.randf() * TAU, 0.35)
		for i in int(3 * rich):
			_put(plan, "fern", Vector3(side * rng.randf_range(4.6, 6.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 0.9))
	if posmod(idx, 7) == 3:
		_v(village, "crocodile", Vector3((1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(9.0, 12.0), -0.25, _z(rng, L)), rng.randf() * TAU, 1.0)
	if rng.randf() < 0.25:
		_v(village, "boat", Vector3((1.0 if rng.randf() < 0.5 else -1.0) * rng.randf_range(9.0, 13.0), -0.32, _z(rng, L)), rng.randf_range(-0.3, 0.3), 1.0)


# --- Madhabkunda waterfall ---------------------------------------------------------

## The gorge walls: stone wall pieces `tiers` high with mossy tops, broken
## up by blocks and tall stones at the foot; a waterfall where falls_at is.
static func _gorge_wall(plan: Dictionary, rng: RandomNumberGenerator, L: float, side: float, x: float, size: float, tiers: int, falls_at: float) -> void:
	var yaw := PI * 0.5 * side
	var z := 0.0
	while z > -L - size * 0.5:
		var here := z - size * 0.5
		var is_falls := falls_at <= 0.0 and absf(here - falls_at) < size * 1.4
		var wx := x + (0.0 if is_falls else rng.randf_range(-0.6, 0.9))
		var high := tiers if is_falls else tiers - (1 if rng.randf() < 0.3 else 0)
		for t in high:
			var key := "gorge"
			if is_falls:
				key = "falls_top" if t == high - 1 else "falls"
			elif t == high - 1:
				key = "gorge_top"
			_put(plan, key, Vector3(side * wx, float(t) * size - 0.3, here), yaw, size)
		if not is_falls:
			if rng.randf() < 0.55:
				_put(plan, ["gorge_block", "gorge_half"][rng.randi() % 2], Vector3(side * (wx - rng.randf_range(1.2, 2.4)), -0.2, here + rng.randf_range(-1.5, 1.5)), yaw + PI * float(rng.randi() % 2) * 0.5, rng.randf_range(2.0, 3.4))
			if rng.randf() < 0.45:
				_put(plan, ["rock_tall", "rock_mega_3", "rock_tall"][rng.randi() % 3], Vector3(side * (wx - rng.randf_range(1.0, 2.0)), -0.2, here + rng.randf_range(-2.0, 2.0)), rng.randf() * TAU, rng.randf_range(2.0, 4.0))
		z -= size
	# Trees along the top of the wall and hanging green on its face.
	for i in 3:
		_put(plan, ["tree_common_1", "tree_common_3", "tree_tall"][rng.randi() % 3], Vector3(side * (x + rng.randf_range(2.0, 9.0)), float(tiers) * size - 0.6, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 8.5))
	for i in 3:
		_put(plan, ["fern", "bush_common"][rng.randi() % 2], Vector3(side * (x - 0.5), rng.randf_range(2.0, float(tiers) * size - 2.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.0, 1.6))


static func _madhabkunda(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var root := _current_root
	for side: float in [-1.0, 1.0]:
		# Every few chunks the gorge opens to a tall waterfall and its pool.
		var has_falls := posmod(idx + (0 if side < 0 else 2), 3) == 0
		var falls_z := -L * 0.5 if has_falls else 1.0
		var wall_x := 14.0 if has_falls else rng.randf_range(11.5, 13.0)
		_gorge_wall(plan, rng, L, side, wall_x, 5.0, 3, falls_z)
		if has_falls:
			PlaceScenery._add_plane(root, "FallsPool", minf(side * 6.4, side * 14.5), maxf(side * 6.4, side * 14.5), L, -0.18, water_material("madhabkunda"))
			# Spray where the water lands, rocks round the pool.
			for i in 4:
				_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(side * rng.randf_range(12.0, 14.5), rng.randf_range(0.0, 1.2), falls_z + rng.randf_range(-4.0, 4.0)), rng.randf() * TAU, rng.randf_range(1.4, 2.4))
			for i in 5:
				_put(plan, ["rock_b", "rock_d", "rock_mega_1", "rock_mega_3"][rng.randi() % 4], Vector3(side * rng.randf_range(6.6, 14.0), -0.25, falls_z + rng.randf_range(-8.0, 8.0)), rng.randf() * TAU, rng.randf_range(0.8, 1.8))
		else:
			# The forest floor between the path and the wall.
			for i in int(6 * rich) + 2:
				_put(plan, ["fern", "bush_common", "grass_tall", "fern"][rng.randi() % 4], Vector3(side * rng.randf_range(4.6, 10.5), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 1.1))
			for i in 2:
				_put(plan, ["tree_common_3", "tree_common_5", "tree_tall"][rng.randi() % 3], Vector3(side * rng.randf_range(7.0, 10.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.5, 8.0))
			if rng.randf() < 0.6:
				_put(plan, ["rock_a", "rock_tall", "rock_mega_2"][rng.randi() % 3], Vector3(side * rng.randf_range(5.2, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.8))
		if rng.randf() < 0.3:
			_put(plan, "log", Vector3(side * rng.randf_range(4.8, 6.0), 0.0, _z(rng, L)), rng.randf() * TAU, 0.6)
		if rng.randf() < 0.3:
			_put(plan, "mushroom_tan", Vector3(side * rng.randf_range(4.7, 6.0), 0.0, _z(rng, L)), rng.randf() * TAU, 0.35)


# --- Firefly village -------------------------------------------------------------

static func _firefly(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var root := _current_root
	for side: float in [-1.0, 1.0]:
		# Lantern posts along the path (a lantern hung on a fence post).
		if posmod(idx + (0 if side < 0 else 1), 2) == 0:
			var lz := _z(rng, L)
			_put(plan, "fence", Vector3(side * 4.9, 0.0, lz), PI * 0.5, 0.9)
			_put(plan, "lantern", Vector3(side * 4.75, 0.0, lz - 0.8), 0.0, 1.6)
		# A pond with lily pads and shapla, or a homestead, in turn.
		if posmod(idx + (1 if side > 0 else 0), 3) == 0:
			var px := side * rng.randf_range(9.0, 11.0)
			PlaceScenery._add_plane(root, "Pond", minf(px - side * 3.4, px + side * 7.0), maxf(px - side * 3.4, px + side * 7.0), L, -0.12, water_material("firefly"))
			for i in int(6 * rich) + 2:
				_put(plan, ["lily_large", "lily_small", "lily_small"][rng.randi() % 3], Vector3(px + side * rng.randf_range(-2.8, 6.0), -0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.55))
			for i in 2:
				_v(village, "shapla", Vector3(px + side * rng.randf_range(-2.0, 5.0), -0.1, _z(rng, L)), rng.randf() * TAU, 1.0)
			for i in 3:
				_v(village, "reeds", Vector3(px - side * rng.randf_range(2.6, 3.4), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.1))
		else:
			_v(village, "house_tin", Vector3(side * rng.randf_range(12.0, 15.0), 0.0, -L * 0.5), PI * 0.5 * -side, 1.0)
			_put(plan, "lantern", Vector3(side * rng.randf_range(9.0, 10.0), 0.0, -L * 0.5 + rng.randf_range(-3.0, 3.0)), 0.0, 1.6)
			_v(village, "haystack", Vector3(side * rng.randf_range(8.0, 10.0), 0.0, _z(rng, L)), rng.randf() * TAU, 1.0)
		_v(village, "bamboo", Vector3(side * rng.randf_range(18.0, 26.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		_v(village, "banana", Vector3(side * rng.randf_range(16.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.1))
		if rng.randf() < 0.5:
			_v(village, "taal", Vector3(side * rng.randf_range(20.0, 32.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		for i in 2:
			_put(plan, "tree_common_%d" % [1, 2, 3][rng.randi() % 3], Vector3(side * rng.randf_range(26.0, 40.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.5, 9.0))
		for i in int(4 * rich):
			_put(plan, ["grass_tall", "bush_common"][rng.randi() % 2], Vector3(side * rng.randf_range(4.7, 7.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))
	fireflies(root, rng, L, int(60 * rich) + 12, Vector2(4.4, 16.0))


# --- Tea estate (Sreemangal) -------------------------------------------------------

static func _tea_estate(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Rows of tea bushes up the slope, cut flat on top, with paths between.
		var rows := 9 if rich > 0.6 else 6
		for r in rows:
			var x := 6.6 + float(r) * 1.85
			var y := tea_y(x) - 0.1
			var z := -rng.randf_range(0.0, 1.2)
			while z > -L:
				_put(plan, "hedge_tea", Vector3(side * x, y, z - 2.0), 0.0, 1.0)
				z -= 4.0
		# Thin shade trees standing among the rows.
		for i in 4:
			var tx := rng.randf_range(7.0, 6.6 + float(rows) * 1.85)
			_put(plan, ["tree_thin", "tree_tall", "tree_thin"][rng.randi() % 3], Vector3(side * tx, tea_y(tx) - 0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 10.0))
		# Tea hills further off and a stall by the road now and then.
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(54.0, 70.0), tea_y(54.0) - 3.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.3))
		if posmod(idx + (0 if side < 0 else 3), 7) == 0:
			_v(village, "tea_stall", Vector3(side * 6.0, 0.0, -L * 0.5), PI * 0.5 * -side, 1.0)
		for i in int(3 * rich):
			_put(plan, "grass_tall", Vector3(side * rng.randf_range(4.6, 5.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))


# --- Paddy field path ----------------------------------------------------------

static func _paddy(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Young paddy standing in the water in neat lines (ripe patches now and then).
		var ripe := posmod(idx + (0 if side < 0 else 3), 5) == 0
		var step := 1.3 if rich > 0.6 else 1.7
		var x := 5.9
		while x < 17.0:
			var z := -rng.randf_range(0.1, 0.6)
			while z > -L:
				_put(plan, "paddy_ripe" if ripe else "paddy", Vector3(side * (x + rng.randf_range(-0.1, 0.1)), -0.14, z), rng.randf() * TAU, rng.randf_range(0.55, 0.7))
				z -= step
			x += step
		# Grass on the bund, a fence or a haystack beside the path.
		for i in int(4 * rich) + 1:
			_put(plan, "grass_large", Vector3(side * rng.randf_range(4.4, 5.2), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.45))
		if rng.randf() < 0.45:
			_v(village, "haystack", Vector3(side * rng.randf_range(19.0, 26.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		if rng.randf() < 0.6:
			_v(village, "taal", Vector3(side * rng.randf_range(18.0, 34.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.25))
		if posmod(idx + (0 if side < 0 else 2), 5) == 1:
			_v(village, "house_tin", Vector3(side * rng.randf_range(28.0, 34.0), 0.0, -L * 0.5), PI * 0.5 * -side, 1.0)
			_v(village, "banana", Vector3(side * rng.randf_range(24.0, 27.0), 0.0, -L * 0.5 + 4.0), rng.randf() * TAU, 1.0)
		for i in 2:
			_put(plan, "tree_common_%d" % [1, 2][rng.randi() % 2], Vector3(side * rng.randf_range(36.0, 50.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.5, 9.0))
		if rng.randf() < 0.25:
			_v(village, "egret", Vector3(side * rng.randf_range(7.0, 14.0), -0.1, _z(rng, L)), rng.randf() * TAU, 1.0)


# --- Bamboo forest ----------------------------------------------------------------

static func _bamboo(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Clumps of tall bamboo close to the trail, growing denser further in.
		var clumps := int(9 * rich) + 4
		for c in clumps:
			var cx := side * (4.9 + pow(rng.randf(), 1.4) * 20.0)
			var cz := _z(rng, L)
			for k in rng.randi_range(4, 7):
				var key := "bamboo" if rng.randf() < 0.75 else "bamboo_young"
				_put_lean(plan, key, Vector3(cx + rng.randf_range(-0.8, 0.8), 0.0, cz + rng.randf_range(-0.8, 0.8)), rng.randf() * TAU, rng.randf_range(5.5, 8.5), rng.randf_range(0.0, 0.16), 0.42)
		# Ferns and leaf litter on the ground, a stump, an old log.
		for i in int(6 * rich) + 2:
			_put(plan, ["fern", "leafs", "fern", "grass_tall"][rng.randi() % 4], Vector3(side * rng.randf_range(4.6, 12.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.9))
		if rng.randf() < 0.4:
			_put(plan, ["stump", "stump_old"][rng.randi() % 2], Vector3(side * rng.randf_range(4.8, 8.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.4, 0.7))
		if rng.randf() < 0.3:
			_put(plan, "log", Vector3(side * rng.randf_range(5.0, 9.0), 0.0, _z(rng, L)), rng.randf() * TAU, 0.6)
		if rng.randf() < 0.3:
			_put(plan, "mushroom_red", Vector3(side * rng.randf_range(4.7, 7.0), 0.0, _z(rng, L)), rng.randf() * TAU, 0.3)
		# Taller trees behind the bamboo.
		for i in 2:
			_put(plan, ["tree_common_3", "tree_common_5"][rng.randi() % 2], Vector3(side * rng.randf_range(24.0, 36.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 10.0))


# --- Nilgiri offroad ----------------------------------------------------------------

static func _nilgiri(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Left: the hill rises as a rock wall with pines on its shelves.
	_gorge_wall(plan, rng, L, -1.0, 8.2, 4.6, 2, 1.0)
	for i in 4:
		var px := -rng.randf_range(10.0, 26.0)
		_put(plan, ["pine_tall_a", "pine_tall_b", "mega_pine_2", "mega_pine_4", "pine_round"][rng.randi() % 5], Vector3(px, 9.0 + rng.randf_range(-0.5, 2.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 11.0))
	for i in int(4 * rich) + 1:
		_put(plan, ["rock_a", "rock_mega_1", "grass_tall"][rng.randi() % 3], Vector3(-rng.randf_range(4.6, 6.4), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 1.2))
	# Right: a narrow verge with a few pines at the edge of the drop.
	for i in 2:
		_put(plan, ["pine_small", "pine_default", "mega_pine_4"][rng.randi() % 3], Vector3(rng.randf_range(5.6, 7.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(3.5, 6.0))
	if rng.randf() < 0.5:
		_put(plan, "fence", Vector3(4.9, 0.0, _z(rng, L)), PI * 0.5, 0.9)
	# The valley: puffs of cloud below, blue ranges far away.
	for i in int(3 * rich) + 2:
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(rng.randf_range(16.0, 80.0), rng.randf_range(-13.0, -8.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.5, 5.0))
	if posmod(idx, 2) == 0:
		_v(village, "blue_hill", Vector3(rng.randf_range(70.0, 90.0), -16.0, -L * 0.5), PI, rng.randf_range(1.6, 2.1))
	if posmod(idx, 3) == 1:
		_v(village, "tea_hill", Vector3(rng.randf_range(40.0, 55.0), -16.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.0, 1.4))


# =============================================================================
# Phase 3: car maps
# =============================================================================

# --- Bandarban hill road ------------------------------------------------------

## Height of Bandarban's hill on the left at distance x from the road's middle.
static func bandarban_hill_y(x: float) -> float:
	return maxf(absf(x) - 4.8, 0.0) * 0.42


static func _bandarban(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Left: a rock cut by the road, then the green hill with forest and bamboo.
	var z := -rng.randf_range(0.0, 2.0)
	while z > -L:
		var key: String = ["gorge_block", "rock_mega_1", "gorge_half", "rock_mega_2", "rock_mega_3"][rng.randi() % 5]
		var x := -rng.randf_range(5.8, 6.8)
		_put(plan, key, Vector3(x, bandarban_hill_y(x) - 0.5, z), rng.randf() * TAU, rng.randf_range(1.4, 2.6))
		z -= rng.randf_range(3.5, 5.5)
	for i in int(5 * rich) + 2:
		var tx := -rng.randf_range(8.0, 34.0)
		_put(plan, ["tree_common_1", "tree_common_2", "tree_common_3", "tree_tall"][rng.randi() % 4], Vector3(tx, bandarban_hill_y(tx) - 0.2, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 9.5))
	for i in 2:
		var bx := -rng.randf_range(7.0, 16.0)
		_v(village, "bamboo", Vector3(bx, bandarban_hill_y(bx), _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
	for i in int(5 * rich):
		var gx := -rng.randf_range(4.6, 9.0)
		_put(plan, ["fern", "bush_common", "grass_tall"][rng.randi() % 3], Vector3(gx, bandarban_hill_y(gx), _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.6, 1.1))
	# A banana grove or a hill hut (a tin house) on the slope now and then.
	if posmod(idx, 5) == 2:
		_v(village, "house_tin", Vector3(-15.0, bandarban_hill_y(15.0) - 0.3, -L * 0.5), PI * 0.5, 1.0)
		_v(village, "banana", Vector3(-11.5, bandarban_hill_y(11.5), -L * 0.5 + 3.0), rng.randf() * TAU, 1.0)
	# Right: a guard rail at the edge of the drop, small trees on the verge.
	_put(plan, "rail_double", Vector3(5.6, 0.0, -L * 0.25), PI * 0.5, 0.9)
	_put(plan, "rail_double", Vector3(5.6, 0.0, -L * 0.75), PI * 0.5, 0.9)
	if rng.randf() < 0.5:
		_put(plan, ["tree_thin", "pine_small", "bush_large"][rng.randi() % 3], Vector3(rng.randf_range(6.0, 6.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.5, 4.5))
	# Down in the valley: the river with a country boat, hills beyond it.
	if rng.randf() < 0.3:
		_v(village, "boat", Vector3(rng.randf_range(24.0, 50.0), BANDARBAN_RIVER_Y + 0.1, _z(rng, L)), rng.randf() * TAU, 1.3)
	if posmod(idx, 2) == 0:
		_v(village, "tea_hill", Vector3(rng.randf_range(60.0, 80.0), BANDARBAN_RIVER_Y - 1.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.3, 1.8))
	if posmod(idx, 3) == 1:
		_v(village, "blue_hill", Vector3(rng.randf_range(95.0, 120.0), BANDARBAN_RIVER_Y - 4.0, -L * 0.5), PI, rng.randf_range(1.8, 2.3))
	if rng.randf() < 0.35:
		_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(rng.randf_range(20.0, 70.0), rng.randf_range(-4.0, -1.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.0, 4.0))


# --- Dhaka city -------------------------------------------------------------------

const DHAKA_BLOCKS: Array[String] = ["flat_a", "flat_b", "block_cream", "block_pink", "block_blue", "tower_brick", "tower_grey", "flat_a"]


static func _dhaka(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		var face := PI * 0.5 * -side
		# One unbroken row of buildings along the pavement: flats, painted
		# blocks, brick towers, with a low shop between them now and then.
		var z := -rng.randf_range(0.0, 1.5)
		while z > -L:
			if rng.randf() < 0.22:
				var shop_h := 3.4
				_put(plan, "shop", Vector3(side * 10.2, 0.03, z - 2.9), face, shop_h)
				z -= 6.4
				continue
			var key: String = DHAKA_BLOCKS[rng.randi() % DHAKA_BLOCKS.size()]
			var h := rng.randf_range(12.0, 20.0)
			if key.begins_with("tower"):
				h = rng.randf_range(20.0, 30.0)
			var size := _model_size(key)
			var wide := size.x / maxf(size.y, 0.01) * h
			var deep := size.z / maxf(size.y, 0.01) * h
			_put(plan, key, Vector3(side * (8.2 + deep * 0.5), 0.03, z - wide * 0.5), face, h)
			z -= wide + rng.randf_range(0.2, 1.2)
		# Street lights across from each other, trees in pavement beds.
		_put(plan, "street_light", Vector3(side * 4.75, 0.03, -L * 0.5), PI * 0.5, 7.0)
		if rng.randf() < 0.45:
			_put(plan, ["tree_thin", "tree_common_5"][rng.randi() % 2], Vector3(side * rng.randf_range(6.2, 7.0), 0.03, _z(rng, L)), rng.randf() * TAU, rng.randf_range(4.5, 6.5))
		if posmod(idx + (0 if side < 0 else 2), 6) == 0:
			_put(plan, "bus_parked", Vector3(side * 5.6, 0.03, -L * 0.3), PI * 0.5, 2.9)
		if rng.randf() < 0.3:
			_put(plan, "barrel", Vector3(side * rng.randf_range(5.4, 7.2), 0.03, _z(rng, L)), rng.randf() * TAU, 0.9)
	# Traffic lights at the crossings, a gantry of lights over the road.
	if posmod(idx, 4) == 1:
		_put(plan, "traffic_light", Vector3(4.6, 0.03, -L * 0.6), -PI * 0.5, 5.0)
		_put(plan, "traffic_light", Vector3(-4.6, 0.03, -L * 0.6), PI * 0.5, 5.0)
	if posmod(idx, 5) == 3:
		_put(plan, "overhead", Vector3(0.0, 0.0, -L * 0.2), 0.0, 6.4)


## The size of a model key's mesh (1 m tall, so x and z are its proportions).
static func _model_size(key: String) -> Vector3:
	var mesh := mesh_for(key)
	if mesh == null:
		return Vector3.ONE
	return mesh.get_aabb().size


# --- Sajek road -----------------------------------------------------------------

const COTTAGES: Array[String] = ["cottage_a", "cottage_c", "cottage_e", "cottage_n", "cottage_o", "cottage_r", "cottage_t"]


## Height of the Sajek ridge's falling side at x (the road's top is y = 0).
static func ridge_y(x: float) -> float:
	return -maxf(absf(x) - 6.6, 0.0) * 0.7


static func _sajek_road(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Bright wooden cottages and resorts along the ridge, now and then.
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			var cz := -L * rng.randf_range(0.3, 0.7)
			_put(plan, COTTAGES[rng.randi() % COTTAGES.size()], Vector3(side * 8.6, ridge_y(8.6) + 0.6, cz), PI * 0.5 * -side + rng.randf_range(-0.15, 0.15), rng.randf_range(4.2, 5.4))
			_put(plan, "fence", Vector3(side * 5.0, 0.02, cz + 2.0), PI * 0.5, 0.9)
		# Pines on the verge and down the slope.
		for i in int(3 * rich) + 1:
			var px := side * rng.randf_range(6.0, 13.0)
			_put(plan, ["pine_tall_a", "pine_tall_b", "pine_round", "mega_pine_2", "pine_default"][rng.randi() % 5], Vector3(px, ridge_y(px) - 0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(4.0, 8.0))
		for i in int(4 * rich):
			_put(plan, ["grass_tall", "bush_flowers", "fern"][rng.randi() % 3], Vector3(side * rng.randf_range(4.5, 6.2), 0.02, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.9))
		# Puffs of cloud lying in the valleys, green ridges rising out of them.
		for i in int(2 * rich) + 1:
			_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(side * rng.randf_range(16.0, 70.0), rng.randf_range(-9.0, -6.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(2.5, 5.0))
		if posmod(idx + (1 if side < 0 else 0), 3) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(48.0, 64.0), -12.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.1, 1.5))
		if posmod(idx + (0 if side < 0 else 2), 4) == 0:
			_v(village, "blue_hill", Vector3(side * rng.randf_range(80.0, 100.0), -14.0, -L * 0.5), 0.0 if side < 0 else PI, rng.randf_range(1.8, 2.2))


# --- Kuakata beach road -------------------------------------------------------------

static func _kuakata(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	# Left: the jhau (casuarina) forest, palms and a village house now and then.
	for i in int(4 * rich) + 2:
		_put(plan, ["pine_tall_a", "pine_tall_b", "mega_pine_4"][rng.randi() % 3], Vector3(-rng.randf_range(7.0, 22.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(7.0, 11.0))
	if rng.randf() < 0.6:
		_put(plan, ["palm_tall", "palm_long"][rng.randi() % 2], Vector3(-rng.randf_range(5.6, 7.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(5.0, 7.5))
	if posmod(idx, 4) == 2:
		_v(village, "house_tin", Vector3(-rng.randf_range(24.0, 28.0), 0.0, -L * 0.5), PI * 0.5, 1.0)
		_v(village, "coconut", Vector3(-rng.randf_range(18.0, 22.0), 0.0, -L * 0.5 + 4.0), rng.randf() * TAU, 1.0)
	for i in int(4 * rich):
		_put(plan, ["grass_tall", "bush_common"][rng.randi() % 2], Vector3(-rng.randf_range(4.6, 6.5), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.8))
	# Right: the beach. Palms leaning over the sand, fishing boats pulled up,
	# and fishing boats out at sea.
	if rng.randf() < 0.55:
		_put_lean(plan, ["palm_tall", "palm_long"][rng.randi() % 2], Vector3(rng.randf_range(6.0, 9.0), 0.0, _z(rng, L)), rng.randf_range(-0.6, 0.6) + PI * 0.5, rng.randf_range(5.0, 7.0), rng.randf_range(0.1, 0.25))
	if posmod(idx, 3) == 0:
		var bz := _z(rng, L)
		_put(plan, ["rowboat", "rowboat_blue"][rng.randi() % 2], Vector3(rng.randf_range(11.0, 16.0), 0.01, bz), rng.randf_range(-0.4, 0.4) + PI * 0.5, 0.75)
		_put(plan, "barrel", Vector3(rng.randf_range(10.0, 12.0), 0.01, bz + 2.5), rng.randf() * TAU, 0.8)
	if rng.randf() < 0.3:
		_v(village, "sea_boat", Vector3(rng.randf_range(30.0, 80.0), -0.3, _z(rng, L)), rng.randf() * TAU, rng.randf_range(1.2, 1.6))
	if rng.randf() < 0.3:
		_put(plan, "coconut_nut", Vector3(rng.randf_range(6.0, 12.0), 0.01, _z(rng, L)), rng.randf() * TAU, 0.3)
	_put(plan, "lamp_modern", Vector3(-5.0, 0.0, -L * 0.5), PI * 0.5, 4.4)


# =============================================================================
# Phase 3: boat maps
# =============================================================================

# --- Floating guava market (Barishal) ---------------------------------------------

static func _guava_tree(plan: Dictionary, rng: RandomNumberGenerator, pos: Vector3) -> void:
	var h := rng.randf_range(3.6, 5.0)
	_put(plan, ["tree_common_3", "tree_common_5", "tree_common_1"][rng.randi() % 3], pos, rng.randf() * TAU, h)
	# Green guavas hanging in the lower leaves.
	for i in 4:
		var a := rng.randf() * TAU
		_put(plan, "guava", pos + Vector3(cos(a) * h * 0.26, h * rng.randf_range(0.42, 0.62), sin(a) * h * 0.26), rng.randf() * TAU, 0.22)


static func _guava_boat(plan: Dictionary, rng: RandomNumberGenerator, pos: Vector3, yaw: float) -> void:
	_put(plan, ["rowboat", "rowboat", "rowboat_blue"][rng.randi() % 3], pos, yaw, 0.7)
	# A heap of guavas in the boat.
	for i in 9:
		var off := Vector3(rng.randf_range(-0.45, 0.45), 0.42 + rng.randf() * 0.18, rng.randf_range(-1.1, 1.1)).rotated(Vector3.UP, yaw)
		_put(plan, "guava", pos + off, rng.randf() * TAU, 0.26)


static func _guava_market(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var bank := 4.0 + CANAL_EXTRA
	for side: float in [-1.0, 1.0]:
		var face := PI * 0.5 * -side
		# Guava boats tied up along the bank, loaded high, some out on the water.
		for i in int(2 * rich) + 1:
			_guava_boat(plan, rng, Vector3(side * rng.randf_range(bank - 1.6, bank - 1.0), -0.14, _z(rng, L)), rng.randf_range(-0.2, 0.2))
		# Jetties (wooden ghats) and stalls on the bank, in turn.
		if posmod(idx + (0 if side < 0 else 1), 2) == 0:
			var jz := _z(rng, L)
			_put(plan, "bridge_wood", Vector3(side * (bank - 0.2), 0.0, jz), PI * 0.5, 0.9)
			_put(plan, ["stall", "stall_green", "stall_red"][rng.randi() % 3], Vector3(side * (bank + 3.2), 0.12, jz), face, 2.6)
			for i in 3:
				_put(plan, "guava", Vector3(side * (bank + rng.randf_range(1.6, 2.4)), 0.12, jz + rng.randf_range(-1.0, 1.0)), rng.randf() * TAU, 0.24)
			_put(plan, "barrel", Vector3(side * (bank + 1.6), 0.12, jz - 2.0), rng.randf() * TAU, 0.8)
		# The orchards: rows of guava trees on the raised beds behind.
		var rows := 3 if rich > 0.6 else 2
		for r in rows:
			var gz := -rng.randf_range(1.0, 4.0)
			while gz > -L:
				_guava_tree(plan, rng, Vector3(side * (bank + 6.0 + float(r) * 5.0 + rng.randf_range(-0.6, 0.6)), 0.12, gz))
				gz -= rng.randf_range(5.0, 7.0)
		for i in int(4 * rich):
			_put(plan, ["grass_tall", "bush_common", "fern"][rng.randi() % 3], Vector3(side * rng.randf_range(bank, bank + 3.0), 0.12, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.5, 0.9))
		if rng.randf() < 0.5:
			_v(village, "banana", Vector3(side * rng.randf_range(bank + 20.0, bank + 26.0), 0.12, _z(rng, L)), rng.randf() * TAU, 1.0)
		if posmod(idx + (0 if side < 0 else 3), 6) == 0:
			_v(village, "house_tin", Vector3(side * (bank + 24.0), 0.12, -L * 0.5), face, 1.0)


# --- Kaptai lake ------------------------------------------------------------------

static func _kaptai_lake(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Little green islands, some close, with rock and trees on them.
		if posmod(idx + (0 if side < 0 else 2), 4) == 0:
			var ix := side * rng.randf_range(16.0, 26.0)
			var iz := -L * 0.5
			_v(village, "tea_hill", Vector3(ix, -1.8, iz), rng.randf() * TAU, rng.randf_range(0.45, 0.7))
			_put(plan, ["stone_a", "stone_c", "cliff_rock"][rng.randi() % 3], Vector3(ix - side * 3.0, -0.6, iz + rng.randf_range(-3.0, 3.0)), rng.randf() * TAU, rng.randf_range(3.0, 5.0))
			for i in 3:
				_put(plan, ["tree_common_1", "tree_common_2", "tree_tall"][rng.randi() % 3], Vector3(ix + rng.randf_range(-4.0, 4.0), rng.randf_range(0.6, 1.6), iz + rng.randf_range(-4.0, 4.0)), rng.randf() * TAU, rng.randf_range(4.5, 7.0))
		# Rock hills standing out of the water further off.
		if rng.randf() < 0.3:
			_put(plan, ["stone_a", "stone_c", "stone_f"][rng.randi() % 3], Vector3(side * rng.randf_range(32.0, 60.0), -1.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(8.0, 16.0))
		# Houseboats and small boats on the lake.
		if rng.randf() < 0.28:
			_put(plan, ["houseboat", "houseboat_red"][rng.randi() % 2], Vector3(side * rng.randf_range(10.0, 30.0), -0.25, _z(rng, L)), rng.randf_range(-0.4, 0.4), 2.6)
		if rng.randf() < 0.25:
			_put(plan, ["rowboat", "rowboat_blue"][rng.randi() % 2], Vector3(side * rng.randf_range(7.0, 18.0), -0.18, _z(rng, L)), rng.randf() * TAU, 0.7)
		if posmod(idx + (1 if side < 0 else 0), 3) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(60.0, 80.0), -2.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.2, 1.6))
		if posmod(idx + (0 if side < 0 else 2), 4) == 1:
			_v(village, "blue_hill", Vector3(side * rng.randf_range(95.0, 120.0), -3.0, -L * 0.5), 0.0 if side < 0 else PI, rng.randf_range(1.8, 2.3))
		for i in int(2 * rich):
			_put(plan, ["lily_large", "lily_small"][rng.randi() % 2], Vector3(side * rng.randf_range(5.0, 9.0), -0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.5))


# --- Jaflong ----------------------------------------------------------------------

const JAFLONG_STONES: Array[String] = ["rock_mega_1", "rock_mega_2", "rock_mega_3", "rock_mega_1", "rock_b", "rock_mega_2"]


static func _jaflong(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	for side: float in [-1.0, 1.0]:
		# Round stones on the river bed showing through the clear water.
		for i in int(4 * rich) + 2:
			_put(plan, JAFLONG_STONES[rng.randi() % JAFLONG_STONES.size()], Vector3(side * rng.randf_range(5.0, 12.0), -0.38, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.7))
		# The stony bank: stones everywhere, heaps of collected stone, a stone boat.
		for i in int(8 * rich) + 3:
			_put(plan, JAFLONG_STONES[rng.randi() % JAFLONG_STONES.size()], Vector3(side * rng.randf_range(12.8, 30.0), -0.05, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.25, 0.8))
		if posmod(idx + (0 if side < 0 else 2), 3) == 0:
			var hz := _z(rng, L)
			for i in 5:
				_put(plan, JAFLONG_STONES[rng.randi() % 3], Vector3(side * rng.randf_range(15.0, 17.0), 0.0, hz + rng.randf_range(-1.2, 1.2)), rng.randf() * TAU, rng.randf_range(0.5, 1.0))
			_put(plan, "rowboat", Vector3(side * 12.0, -0.16, hz + 3.0), rng.randf_range(-0.3, 0.3), 0.7)
		if rng.randf() < 0.35:
			_put(plan, ["tree_common_1", "tree_common_2"][rng.randi() % 2], Vector3(side * rng.randf_range(26.0, 40.0), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.0, 8.5))
		# The green hills of the border rise steeply far away (no buildings).
		if posmod(idx + (0 if side < 0 else 1), 2) == 0:
			_v(village, "tea_hill", Vector3(side * rng.randf_range(50.0, 66.0), -2.0, -L * 0.5), rng.randf() * TAU, rng.randf_range(1.4, 1.9))
		if posmod(idx + (1 if side < 0 else 0), 3) == 0:
			_v(village, "blue_hill", Vector3(side * rng.randf_range(80.0, 105.0), -4.0, -L * 0.5), 0.0 if side < 0 else PI, rng.randf_range(2.0, 2.6))
		if rng.randf() < 0.3:
			_put(plan, CLOUD_KEYS[rng.randi() % 4], Vector3(side * rng.randf_range(50.0, 90.0), rng.randf_range(10.0, 16.0), _z(rng, L)), rng.randf() * TAU, rng.randf_range(4.0, 7.0))


# --- Firefly river ------------------------------------------------------------------

static func _firefly_river(plan: Dictionary, village: Dictionary, rng: RandomNumberGenerator, L: float, idx: int, rich: float) -> void:
	var root := _current_root
	for side: float in [-1.0, 1.0]:
		var bank := 11.0
		# Boats tied at the bank with a lantern on board.
		if posmod(idx + (0 if side < 0 else 1), 2) == 0:
			var bz := _z(rng, L)
			_put(plan, "rowboat", Vector3(side * (bank - 1.6), -0.16, bz), rng.randf_range(-0.25, 0.25), 0.7)
			_put(plan, "lantern", Vector3(side * (bank - 1.6), 0.25, bz - 0.8), 0.0, 0.8)
		# Lanterns on posts along the bank, reeds at the water's edge.
		if rng.randf() < 0.6:
			var lz := _z(rng, L)
			_put(plan, "fence", Vector3(side * (bank + 0.3), 0.08, lz), PI * 0.5, 0.9)
			_put(plan, "lantern", Vector3(side * (bank + 0.2), 0.08, lz - 0.8), 0.0, 1.5)
		for i in int(3 * rich) + 1:
			_v(village, "reeds", Vector3(side * rng.randf_range(bank - 0.6, bank + 0.6), 0.0, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.8, 1.1))
		for i in int(2 * rich):
			_put(plan, ["lily_large", "lily_small"][rng.randi() % 2], Vector3(side * rng.randf_range(5.0, 9.5), -0.1, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.3, 0.5))
		# The village: bamboo clumps, banana trees, a tin house with a lit lantern.
		_v(village, "bamboo", Vector3(side * rng.randf_range(bank + 3.0, bank + 9.0), 0.08, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		_v(village, "banana", Vector3(side * rng.randf_range(bank + 2.0, bank + 7.0), 0.08, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.1))
		if posmod(idx + (0 if side < 0 else 2), 4) == 0:
			_v(village, "house_tin", Vector3(side * (bank + 10.0), 0.08, -L * 0.5), PI * 0.5 * -side, 1.0)
			_put(plan, "lantern", Vector3(side * (bank + 6.5), 0.08, -L * 0.5 + 2.0), 0.0, 1.5)
		if rng.randf() < 0.5:
			_v(village, "taal", Vector3(side * rng.randf_range(bank + 12.0, bank + 24.0), 0.08, _z(rng, L)), rng.randf() * TAU, rng.randf_range(0.9, 1.2))
		for i in 2:
			_put(plan, "tree_common_%d" % [1, 2, 3][rng.randi() % 3], Vector3(side * rng.randf_range(bank + 16.0, bank + 30.0), 0.08, _z(rng, L)), rng.randf() * TAU, rng.randf_range(6.5, 9.0))
	# Fireflies over the water and the banks.
	fireflies(root, rng, L, int(50 * rich) + 12, Vector2(4.4, 18.0))


# =============================================================================
# Batching
# =============================================================================

static var _current_root: Node3D


static func _root_of(_plan: Dictionary) -> Node3D:
	return _current_root


## One model at pos, yaw, `height` metres tall (keeps its proportions).
static func _put(plan: Dictionary, key: String, pos: Vector3, yaw: float, height: float) -> void:
	if not plan.has(key):
		plan[key] = []
	(plan[key] as Array).append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * height), pos))


## The same, leaning `tilt` radians away from upright (bamboo, reeds).
## `slim` narrows it (1.0 keeps the model's own proportions).
static func _put_lean(plan: Dictionary, key: String, pos: Vector3, yaw: float, height: float, tilt: float, slim: float = 1.0) -> void:
	if not plan.has(key):
		plan[key] = []
	var basis := Basis(Vector3.UP, yaw) * Basis(Vector3(1.0, 0.0, 0.0), tilt) * Basis.from_scale(Vector3(slim, 1.0, slim) * height)
	(plan[key] as Array).append(Transform3D(basis, pos))


static func _build(root: Node3D, plan: Dictionary, level: String) -> void:
	var view := 95.0 if level == "low" else (130.0 if level == "medium" else 170.0)
	for key: String in plan:
		var xforms: Array = plan[key]
		var mesh := mesh_for(key)
		if mesh == null or xforms.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xforms.size()
		for i in xforms.size():
			mm.set_instance_transform(i, xforms[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Map_%s" % key
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if level == "high" and not OS.has_feature("mobile") and FAR_KEYS.has(key) and not CLOUD_KEYS.has(key):
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visibility_range_end = view if FAR_KEYS.has(key) else view * 0.6
		root.add_child(mmi)


## One mesh for a model key: every part merged, 1 m tall, centred on x/z,
## standing on y = 0; matte copies of its materials, recoloured by name.
static func mesh_for(key: String) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var spec: Array = MODELS.get(key, [])
	var mesh: ArrayMesh = null
	if not spec.is_empty() and ResourceLoader.exists(str(spec[0])):
		var scene := load(str(spec[0])) as PackedScene
		if scene != null:
			var node := scene.instantiate()
			var recolor: Dictionary = {}
			if str(spec[0]).begins_with(KIT):
				recolor = KENNEY_PALETTE.duplicate()
			recolor.merge(spec[1], true)
			mesh = _merge(node, recolor, GLOW.get(key, {}))
			node.free()
	_meshes[key] = mesh
	return mesh


static func _merge(node: Node, recolor: Dictionary, glow: Dictionary = {}) -> ArrayMesh:
	var parts: Array = []
	_collect(node, Transform3D.IDENTITY, parts)
	if parts.is_empty():
		return null
	var bb := AABB()
	var first := true
	for p: Array in parts:
		var b: AABB = (p[1] as Transform3D) * (p[0] as Mesh).get_aabb()
		bb = b if first else bb.merge(b)
		first = false
	var s := 1.0 / maxf(bb.size.y, 0.001)
	var fix := Transform3D(Basis().scaled(Vector3.ONE * s), Vector3(-(bb.position.x + bb.size.x * 0.5) * s, -bb.position.y * s, -(bb.position.z + bb.size.z * 0.5) * s))
	# Plain coloured parts (no texture, no glow, not see-through) go into ONE
	# surface with the colour in the vertices: on a phone every surface is a
	# draw call, and a tower with seven colours was seven calls per chunk.
	# Textured, glowing and see-through parts keep a surface of their own.
	var flat := SurfaceTool.new()
	flat.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flat_used := false
	var by_mat: Dictionary = {}
	var order: Array = []
	for p: Array in parts:
		var m: Mesh = p[0]
		var xf: Transform3D = fix * (p[1] as Transform3D)
		for i in m.get_surface_count():
			var src: Material = m.surface_get_material(i)
			if _is_flat(src, glow):
				_append_flat(flat, m, i, xf, _flat_color(src, recolor))
				flat_used = true
				continue
			var mkey: Variant = src if src != null else "none"
			if not by_mat.has(mkey):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				by_mat[mkey] = st
				order.append(mkey)
			(by_mat[mkey] as SurfaceTool).append_from(m, i, xf)
	var out := ArrayMesh.new()
	if flat_used:
		flat.index()
		flat.set_material(flat_material())
		flat.commit(out)
	for mkey: Variant in order:
		var st: SurfaceTool = by_mat[mkey]
		st.set_material(_matte(mkey as Material if mkey is Material else null, recolor, glow))
		st.commit(out)
	return out


## A plain colour: no texture, no glow, not see-through, not the waterfall.
static func _is_flat(src: Material, glow: Dictionary) -> bool:
	if not src is StandardMaterial3D:
		return false
	var m := src as StandardMaterial3D
	if glow.has(m.resource_name) or m.resource_name == "water":
		return false
	if m.albedo_texture != null or m.emission_enabled or m.vertex_color_use_as_albedo:
		return false
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.albedo_color.a < 0.99:
		return false
	return true


static func _flat_color(src: Material, recolor: Dictionary) -> Color:
	var c: Color = (src as StandardMaterial3D).albedo_color
	if recolor.has(src.resource_name):
		c = recolor[src.resource_name]
	c.a = 1.0
	return c


## Copies one surface into the shared plain-colour surface, painting every
## vertex `color`.
static func _append_flat(st: SurfaceTool, m: Mesh, surface: int, xf: Transform3D, color: Color) -> void:
	var arrays: Array = m.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: Variant = arrays[Mesh.ARRAY_NORMAL]
	var has_normals: bool = normals != null and (normals as PackedVector3Array).size() == verts.size()
	var nbasis := xf.basis.inverse().transposed()
	var index: Variant = arrays[Mesh.ARRAY_INDEX]
	var order: PackedInt32Array
	if index != null and (index as PackedInt32Array).size() > 0:
		order = index
	else:
		order = PackedInt32Array(range(verts.size()))
	for v in order:
		st.set_color(color)
		if has_normals:
			st.set_normal((nbasis * (normals as PackedVector3Array)[v]).normalized())
		st.add_vertex(xf * verts[v])


## The one material every plain-coloured map model shares.
static func flat_material() -> StandardMaterial3D:
	if _mats.has("__flat"):
		return _mats["__flat"]
	var m := StandardMaterial3D.new()
	m.resource_name = "MapFlat"
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = false
	m.roughness = 0.85
	m.metallic = 0.0
	_mats["__flat"] = m
	return m


static func _collect(node: Node, xform: Transform3D, parts: Array) -> void:
	var here := xform
	if node is Node3D:
		here = xform * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null and (node as MeshInstance3D).visible:
		parts.append([(node as MeshInstance3D).mesh, here])
	for child in node.get_children():
		_collect(child, here, parts)


static func _matte(src: Material, recolor: Dictionary, glow: Dictionary = {}) -> Material:
	if src == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.8, 0.8, 0.8)
		return m
	if not (src is StandardMaterial3D):
		return src
	# Kenney's waterfall water: falling white streaks.
	if src.resource_name == "water":
		return falls_material()
	if glow.has(src.resource_name):
		var lit := StandardMaterial3D.new()
		var c: Color = glow[src.resource_name]
		lit.albedo_color = c
		lit.emission_enabled = true
		lit.emission = c
		lit.emission_energy_multiplier = 2.2
		lit.roughness = 0.6
		return lit
	var mat := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
	if mat.metallic > 0.5:
		mat.metallic = 0.0
		mat.roughness = 0.85
	if recolor.has(src.resource_name):
		mat.albedo_color = recolor[src.resource_name]
	return mat



# =============================================================================
# Moving water and fireflies (shaders: no extra models)
# =============================================================================

const FALLS_SHADER := """
shader_type spatial;
render_mode cull_disabled;
varying vec3 v_world;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float across = (v_world.x + v_world.z) * 2.6;
	float col = floor(across);
	float speed = 0.9 + h1(col) * 0.6;
	float s = fract(v_world.y * 0.22 + TIME * speed + h1(col + 7.0));
	float streak = smoothstep(0.0, 0.3, s) * smoothstep(1.0, 0.55, s);
	float edge = abs(fract(across) - 0.5) * 2.0;
	vec3 deep = vec3(0.36, 0.62, 0.72);
	vec3 white = vec3(0.92, 0.97, 1.0);
	vec3 c = mix(deep, white, clamp(streak * (1.0 - edge * 0.5) + 0.25 * h1(col + 3.0), 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = 0.2;
	SPECULAR = 0.6;
	EMISSION = c * 0.12;
}
"""

## Falling water for the Kenney waterfall pieces.
static func falls_material() -> Material:
	if not _mats.has("falls"):
		var sh := Shader.new()
		sh.code = FALLS_SHADER
		var sm := ShaderMaterial.new()
		sm.shader = sh
		_mats["falls"] = sm
	return _mats["falls"]


const FIREFLY_SHADER := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 glow : source_color = vec4(0.78, 1.0, 0.38, 1.0);
uniform float size = 0.3;
varying float v_on;
void vertex() {
	float id = float(INSTANCE_ID) + INSTANCE_CUSTOM.x * 97.0;
	float t = TIME * (0.35 + fract(id * 0.37) * 0.35) + id * 1.7;
	vec3 drift = vec3(sin(t) * 0.7, sin(t * 1.3 + id) * 0.4, cos(t * 0.8) * 0.7);
	// Face the camera: the quad's corners laid out along the view's axes.
	vec3 world_corner = (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * size;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(world_corner, 0.0)).xyz + drift;
	v_on = 0.25 + 0.75 * pow(0.5 + 0.5 * sin(TIME * (1.4 + fract(id * 0.61)) + id * 3.1), 3.0);
}
void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float a = clamp(1.0 - d, 0.0, 1.0);
	a = a * a;
	ALBEDO = glow.rgb * a * v_on * 2.2;
	ALPHA = a * v_on;
}
"""

static var _firefly_mesh: QuadMesh


## A cloud of fireflies over a chunk: tiny glowing dots that drift and blink.
static func fireflies(root: Node3D, rng: RandomNumberGenerator, L: float, count: int, x_range: Vector2) -> void:
	if count <= 0:
		return
	if _firefly_mesh == null:
		_firefly_mesh = QuadMesh.new()
		_firefly_mesh.size = Vector2(1.0, 1.0)
		var sh := Shader.new()
		sh.code = FIREFLY_SHADER
		var sm := ShaderMaterial.new()
		sm.shader = sh
		_firefly_mesh.material = sm
		_mats["firefly"] = sm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _firefly_mesh
	mm.instance_count = count
	for i in count:
		var side := -1.0 if rng.randf() < 0.5 else 1.0
		var pos := Vector3(side * rng.randf_range(x_range.x, x_range.y), rng.randf_range(0.5, 3.2), -rng.randf_range(0.0, L))
		mm.set_instance_transform(i, Transform3D(Basis(), pos))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0.0, 0.0, 0.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Fireflies"
	mmi.multimesh = mm
	mmi.material_override = _mats["firefly"]
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 70.0
	mmi.custom_aabb = AABB(Vector3(-40.0, -2.0, -L - 4.0), Vector3(80.0, 10.0, L + 8.0))
	root.add_child(mmi)
