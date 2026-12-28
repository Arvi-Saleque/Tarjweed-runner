extends RefCounted
## LanternIsle - the round room in the giant tree (3.24), as a quarter of TownArea ("lantern"): the desk with five golden buttons, on it the great lantern with its blue crystal.

const Journey = preload("res://scripts/learning/journey.gd")
const EYE := [Vector3(0.0, 3.4, 8.6), Vector3(0.0, 2.3, -2.0), 48.0]
const DESK := Vector3(0.0, 0.0, -1.9)
const STAND := Vector3(0.0, 1.04, -2.0)
const SIZE := 0.86
const KEYS: Array[float] = [1.5, 0.75, 0.0, -0.75, -1.5]      # from the right, as one reads
const THINGS := [["village", "glow_room", 0.0, 0.0, 1.0, 0.0], ["village", "glow_desk", 0.0, -1.9, 1.0, 0.0]]
const SPOTS := [[Vector3(-3.0, 0, 1.6), 1.0]]
const FOLK := []
const NO_SHADOW := ["glow_room"]
const GONE := [0.0]


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = -14.0
	stage.call("set_mood", "evening")
	(stage.get("_sky_material") as ProceduralSkyMaterial).sky_top_color = Color("4A2E22")      # (dark wood above the rafters)
	for side in ["sky_horizon_color", "ground_horizon_color", "ground_bottom_color"]:
		stage.get("_sky_material").set(side, Color("5E3C2C"))
	var env: Environment = stage.env
	env.ambient_light_color = Color(0.94, 0.82, 0.86)
	env.ambient_light_energy = 0.98
	place.put("glow_lantern", STAND, SIZE)
	place.own["prism"] = place.put("glow_prism", STAND + Vector3(0.0, 1.25 * SIZE, 0.0), 0.95 * SIZE)
	place.own["keys"] = []
	for k in KEYS.size():
		place.own["keys"].append(place.put("glow_button", DESK + Vector3(KEYS[k], 1.10, 0.10), 1.1))
	for one: Array in [[-2.8, 4.9, -0.4], [2.8, 4.9, -0.4]]:
		place.add_glow(Vector3(one[0], one[1], one[2]), Vector2(2.8, 2.8), Color("FFC65A"), false, null, 0.8)
	place.own["shine"] = []
	shine(place, 1.0 if Journey.is_passed("s3_l24") and not place.state.has("dark") else 0.0)


## Button k has its light (3.24, the game with the five keys).
static func key(place: Node3D, k: int) -> void:
	place.add_glow(DESK + Vector3(KEYS[k % KEYS.size()], 1.3, 0.3), Vector2(1.0, 1.0), Color("FFD75E"), false, null, 0.9)


## The great lantern: 0 dark .. 1 alight.
static func shine(place: Node3D, f: float) -> void:
	var lights: Array = place.own["shine"]
	if lights.is_empty() and f > 0.0:
		lights.append(place.put("glow_glass", STAND, SIZE))
		lights.append(place.add_glow(STAND + Vector3(0.0, 1.1, 0.9), Vector2(5.4, 5.4), Color("FFD36E"), false, null, 1.0))
		lights.append(place.add_glow(STAND + Vector3(0.0, 1.1, 1.0), Vector2(1.7, 1.7), Color("8FE0FF"), false, null, 1.0))
	for k in lights.size():
		if k == 0:
			(lights[0] as Node3D).visible = f > 0.55
		else:
			((lights[k] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("strong", f * (0.9 if k == 1 else 1.0))


static func live(place: Node3D, t: float) -> void:
	if place.own.has("prism"):
		(place.own["prism"] as Node3D).rotation.y = t * 0.4


static func dots(_place: Node3D, _gone: float) -> void:
	pass
