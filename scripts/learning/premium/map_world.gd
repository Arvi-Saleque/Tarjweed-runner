extends Node
## MapWorld - the living 3D road of a World's missions (JourneyMap lays the
## page over it). One reusable map for all seven Worlds: where everything is
## comes from the plan (MapLands, written by tools/blender/nature/map_plan.py).
##
## The road runs along x in sections of 14.4 m. Only the sections the eye can
## see stand in the world; the ground, water and plants of a section are three
## or four joined meshes that are made once and used again. What is far away
## (fields, woods, sea, clouds) goes along with the eye.
##
##   look_at_x / glide / drag / fling   the eye along the road
##   node_point(i), spot(p)             where the page puts its buttons
##   stand_at(i), walk_to(i), act()     the child's own hero, and Doel

signal arrived

const MapLands = preload("res://scripts/learning/premium/map_lands.gd")
const WorldIsles = preload("res://scripts/learning/premium/world_isles.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const StageLife = preload("res://scripts/learning/stage/stage_life.gd")
const StaticBatch = preload("res://scripts/world/static_batch.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const EYE := Vector3(0.0, 5.6, 20.5)
const TILT := deg_to_rad(12.2)
const FOV := 34.0
const LONG := MapLands.SECTION
const WATER_Y := -0.28
const HERO_SIZE := 1.62
const DOEL_SIZE := 2.6
const WALK := 3.4             # metres a second
const LONGEST_WALK := 2.4     # seconds
const TRACK_Z := -7.9
const NODE_RADIUS := 0.80     # of a number on the road, metres (JourneyMap.MapNode)
const TRAIN := "res://assets/premium/train/"

## What is different from World to World: the grass (dark, light), the water
## (shallow, middle, deep), how high the far land lies, the far hills.
const LOOKS := {
	"letters": {"grass": [Color("35731F"), Color("7DB438")]},
	"joined": {"grass": [Color("2C6B20"), Color("6FAC36")]},
	"muqattaat": {"grass": [Color("38792A"), Color("82BC46")]},
	"harakat": {"grass": [Color("4F8A30"), Color("A0C050")], "sea": true},
	"tanween": {"grass": [Color("296621"), Color("68A636")], "far": 2.2, "hills": true},
	"mashq_harakat": {"grass": [Color("45791F"), Color("9CBC3C")], "rails": true},
	"khari": {"grass": [Color("3F7D28"), Color("8FC046")]},
}
const RIVER := [Color("5CC9B4"), Color("1C86B8"), Color("0B5396")]
const SEA := [Color("6BDCCB"), Color("1C9AC4"), Color("0C62A8")]

var stage: Control
var hero: Node3D
var doel: Node3D
var eye_x: float = 0.0
var _data: Dictionary
var _look: Dictionary
var _low: bool = false
var _sections: Dictionary = {}     # number -> Node3D
var _kinds: Dictionary = {}        # 0..2 -> [[mesh, material, cast], ...]
var _far: Node3D
var _ground: ShaderMaterial
var _water: ShaderMaterial
var _speed: float = 0.0            # of a fling, metres a second
var _reach: float = 30.0
var _half: float = 11.0            # metres of road seen left and right of the eye
var _glide: Tween
var _walk: Array = []              # [from x, to x, seconds so far, seconds, beside the road at first]
var _fly: Array = []               # Doel: [from, to, seconds so far, seconds]
var _at: int = 0
var _bored: float = 5.0
var _train: Node3D
var _train_wait: float = 2.0
var _wheels: Array[Node3D] = []
var _t: float = 0.0


func setup(new_stage: Control, world: String) -> void:
	stage = new_stage
	_data = MapLands.WORLDS[world]
	_look = LOOKS[world]
	_low = GraphicsSettings.get_level() == "low"
	stage.call("set_mood", "clear")
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("1E86E8")
	sky.sky_horizon_color = Color("B9E6FA")
	sky.ground_horizon_color = Color("B9E6FA")
	stage.env.background_energy_multiplier = 1.15
	stage.env.fog_density = 0.0014
	stage.env.fog_light_color = Color("C4E6EE")
	stage.env.ambient_light_energy *= 1.05 if _low else 0.88
	stage.sun.light_energy *= 1.22 if _low else 1.16
	stage.sun.rotation_degrees = Vector3(-48.0, -36.0, 0.0)
	stage.sun.directional_shadow_max_distance = 62.0
	_ground = _land_material(false)
	_water = _water_material()
	_fetch()
	_build_far()
	if _look.has("rails"):
		_build_train()
	hero = stage.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], HERO_SIZE)
	doel = stage.call("add_doel", Vector3.ZERO, DOEL_SIZE, 0.0)


## Every model of this World is read now, so that nothing stops the finger later.
func _fetch() -> void:
	for thing: Array in _data["things"]:
		if str(thing[0]).begins_with("~"):
			NatureMeshes.get_mesh(str(thing[0]).substr(1))
		else:
			PremiumMeshes.get_mesh(str(thing[0]))
			# Two of them have a shader of their own: drawn once, a speck behind
			# the grass, so that it is ready when the fair comes into the picture.
			if thing[0] in ["wheel_stand", "bunting"]:
				_still(stage.call("add_village", "wheel" if thing[0] == "wheel_stand" else "bunting", Vector3(node_point(0).x + _half, 0.4, -2.0), 0.002))
	for one: Array in _data["life"]:
		for kind: String in (["duck", "duckling"] if one[0] == "ducks" else [one[0]]):
			Animals.model(kind)
	for k in 3:
		_kind(k)


## The eye sees as much of the road on every screen: wider on a squarer one.
func frame(box: Vector2) -> void:
	var fov := rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * box.y / box.x)))
	stage.camera.fov = fov
	stage.camera.rotation = Vector3(-TILT, 0, 0)
	var side := tan(deg_to_rad(fov * 0.5)) * box.x / box.y
	_half = side * EYE.z
	_reach = side * (EYE.z + 34.0) + 1.0
	look_at_x(eye_x)
	while _load_next():
		pass


# =============================================================================
# The road
# =============================================================================

func count() -> int:
	return (_data["nodes"] as Array).size()


func node_point(i: int) -> Vector3:
	return Vector3(_data["nodes"][i][0], 0.0, _data["nodes"][i][1])


## The road at x: on a bridge it goes over its back.
func way(x: float) -> Vector3:
	var line: Array = _data["way"]
	var f := clampf((x - float(_data["way_from"])) / 0.4, 0.0, line.size() - 1.001)
	var k := int(f)
	var p := Vector3(x, 0.0, lerpf(line[k], line[k + 1], f - k))
	for bridge: Array in _data["bridges"]:
		var u := absf(x - float(bridge[0])) / (3.2 * BRIDGE)
		if u < 1.0:
			p.y = (0.95 * (1.0 - u * u) + 0.13) * BRIDGE * smoothstep(1.0, 0.93, u)
	return p


const BRIDGE := 0.62


## A place in the world -> on the page's stage (screen).
func spot(p: Vector3) -> Vector2:
	return stage.call("project", p)


## How many screen pixels one metre is at that place.
func pixels(p: Vector3) -> float:
	return stage.size.y * 0.5 / tan(deg_to_rad(stage.camera.fov * 0.5)) / maxf(0.1, stage.camera.position.z - p.z)


# =============================================================================
# The eye
# =============================================================================

func _limit(x: float) -> float:
	var a := node_point(0).x + _half * 0.55
	var b := node_point(count() - 1).x - _half * 0.45
	return clampf(x, minf(a, b), maxf(a, b))


func look_at_x(x: float) -> void:
	eye_x = _limit(x)
	stage.camera.position = Vector3(eye_x, EYE.y, EYE.z)
	_far.position.x = eye_x


func glide(x: float, seconds: float) -> void:
	_speed = 0.0
	stop_glide()
	if seconds <= 0.0:
		look_at_x(x)
		return
	_glide = create_tween()
	_glide.tween_method(look_at_x, eye_x, _limit(x), seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func stop_glide() -> void:
	if _glide and _glide.is_valid():
		_glide.kill()


## A finger moved by so many pixels: the road under it goes along.
func drag(pixels_x: float) -> void:
	_speed = 0.0
	stop_glide()
	look_at_x(eye_x - pixels_x * _half * 2.0 / stage.size.x)


func fling(pixels_per_second: float) -> void:
	_speed = clampf(-pixels_per_second * _half * 2.0 / stage.size.x, -34.0, 34.0)


## Metres of road between the eye and the edge of the picture.
func half_view() -> float:
	return _half


## The hero on the screen.
func hero_rect() -> Rect2:
	var foot := spot(hero.position)
	var head := spot(hero.position + Vector3(0, 1.95, 0))
	var wide := pixels(hero.position) * 0.42
	return Rect2(foot.x - wide, head.y, wide * 2.0, foot.y - head.y)


## Is the mission's place well inside the picture?
func sees(i: int) -> bool:
	return absf(node_point(i).x - eye_x) < _half * 0.80


# =============================================================================
# The hero and Doel
# =============================================================================

## Where they stand by mission i: on the side, and as far from the number, that
## leaves both of them free of every number (seen by the eye that looks at i).
func _stand(i: int) -> Array:
	if _stands.has(i):
		return _stands[i]
	var best: Array = []
	var least := INF
	var foot := node_point(i)
	for side: float in [1.0, -1.0]:
		var x := foot.x + 1.36 * side
		for bridge: Array in _data["bridges"]:
			if absf(float(bridge[0]) - x) < 3.2 * BRIDGE + 0.2:
				x = INF
		if x == INF:
			continue
		for far: float in [0.0, 0.10, 0.20, 0.30]:
			for near: float in [0.0, 0.5, 0.9]:
				var h := way(x + far * side) + Vector3(0, 0, near)
				for beside: Vector3 in [Vector3(0.66 * side, 0.02, 0.95), Vector3(0.35 * side, 0.02, 1.35), Vector3(-0.55 * side, 0.02, 1.55), Vector3(0.0, 0.02, 1.7)]:
					var d := Vector3(h.x, 0.0, h.z) + beside
					var cost := covered(h, i) * 3.0 + covered(d, i, true) * 2.0 + far * 0.02 + near * 0.02 + (0.004 if side < 0.0 else 0.0) + absf(beside.x - 0.66 * side) * 0.01
					if cost < least:
						least = cost
						best = [h, d, side]
	_stands[i] = best
	return best


var _stands: Dictionary = {}


## How much of the hero (or Doel) at p the numbers hide while the eye looks at
## mission i: 0 nothing .. 1 all.
func covered(p: Vector3, i: int, bird: bool = false) -> float:
	var eye := Vector3(_limit(node_point(i).x), EYE.y, EYE.z)
	var look := Basis(Vector3.RIGHT, -TILT).transposed()
	var see := func(q: Vector3) -> Vector2:
		var v: Vector3 = look * (q - eye)
		return Vector2(v.x, v.y) / -v.z
	var tall := 0.56 if bird else 1.95
	var half := 0.30 if bird else 0.42
	var low: Vector2 = see.call(p)
	var high: Vector2 = see.call(p + Vector3(0, tall, 0))
	var wide: float = (see.call(p + Vector3(half, 0, 0)) as Vector2).x - low.x
	var body := Rect2(low.x - wide, low.y, wide * 2.0, high.y - low.y)
	var hidden := 0.0
	for j in range(maxi(0, i - 2), mini(count(), i + 3)):
		var foot := node_point(j)
		var mid: Vector2 = see.call(foot + Vector3(0, 0.95, 0))
		var r := NODE_RADIUS / (EYE.z - foot.z)
		# The round button, and its plate of stars below.
		for box in [Rect2(mid - Vector2(r, r) * 0.94, Vector2(r, r) * 1.88), Rect2(mid + Vector2(-0.86 * r, -1.45 * r), Vector2(1.72 * r, 0.55 * r))]:
			hidden += body.intersection(box).get_area()
	return minf(1.0, hidden / body.get_area())


func _hero_x(i: int) -> float:
	return (_stand(i)[0] as Vector3).x


func _side(i: int) -> float:
	return _stand(i)[2]


func _doel_place(i: int) -> Vector3:
	return _stand(i)[1]


func stand_at(i: int) -> void:
	_at = i
	_walk.clear()
	_fly.clear()
	hero.position = _stand(i)[0]
	hero.rotation.y = -0.30 * _side(i)
	doel.position = _doel_place(i)
	doel.rotation.y = PI + 0.5 if _side(i) > 0.0 else -0.5
	Stage3D.play_anim(hero, ["Idle"] as Array[String])


## Along the road to mission i; from far away only the last steps.
func walk_to(i: int) -> void:
	var to := _hero_x(i)
	var from := hero.position.x
	if absf(to - from) < 0.05:
		arrived.emit()
		return
	_at = i
	var far := absf(to - from)
	if far > WALK * LONGEST_WALK * 1.6:
		from = to + signf(from - to) * WALK * LONGEST_WALK * 1.6
	var seconds := clampf(absf(to - from) / WALK, 0.5, LONGEST_WALK)
	var quick := absf(to - from) / seconds > WALK * 1.15
	var steps: Array[String] = ["Run" if quick else "Walk"]
	Stage3D.play_anim(hero, steps)
	_walk = [from, to, 0.0, seconds, hero.position.z - way(hero.position.x).z]
	var start := doel.position
	if far > WALK * LONGEST_WALK * 1.6:
		start = way(from) + Vector3(0, 1.6, 0.4)
	_fly = [start, _doel_place(i), 0.0, maxf(0.8, seconds * 0.92)]
	_bored = 6.0


func is_walking() -> bool:
	return not _walk.is_empty()


func act(clip: String, seconds: float) -> void:
	Stage3D.act(hero, clip, seconds, "Idle")
	Stage3D.act(doel, "WingCelebrate", seconds, "Idle")
	_bored = seconds + 5.0


func _tick_friends(delta: float) -> void:
	if not _walk.is_empty():
		_walk[2] = float(_walk[2]) + delta
		var u := clampf(float(_walk[2]) / float(_walk[3]), 0.0, 1.0)
		var x := lerpf(_walk[0], _walk[1], u)
		var ahead := signf(float(_walk[1]) - float(_walk[0]))
		# From where he stood beside the road, along it, to his new place.
		var p := way(x)
		p.z += float(_walk[4]) * smoothstep(0.3, 0.0, u) + ((_stand(_at)[0] as Vector3).z - way(_walk[1]).z) * smoothstep(0.7, 1.0, u)
		var to := way(x + 0.35 * ahead) - way(x)
		hero.position = p
		hero.rotation.y = lerp_angle(hero.rotation.y, atan2(to.x, to.z), minf(1.0, delta * 12.0))
		if u >= 1.0:
			_walk.clear()
			Stage3D.play_anim(hero, ["Idle"] as Array[String])
			create_tween().tween_property(hero, "rotation:y", -0.30 * _side(_at), 0.3)
			arrived.emit()
	if not _fly.is_empty():
		_fly[2] = float(_fly[2]) + delta
		var u := clampf(float(_fly[2]) / float(_fly[3]), 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u)
		var from: Vector3 = _fly[0]
		var to: Vector3 = _fly[1]
		doel.position = from.lerp(to, e) + Vector3(0, sin(PI * e) * (1.1 + from.distance_to(to) * 0.10), 0)
		var end := PI + 0.5 if _side(_at) > 0.0 else -0.5
		doel.rotation.y = lerp_angle(0.0 if to.x > from.x else PI, end, smoothstep(0.8, 1.0, u))
		if u >= 1.0:
			_fly.clear()
	elif _walk.is_empty():
		_bored -= delta
		if _bored <= 0.0:
			_bored = randf_range(7.0, 11.0)
			if randf() < 0.5:
				Stage3D.act(hero, "LookAround", 2.6, "Idle")
			else:
				Stage3D.act(hero, "Wave", 2.0, "Idle")


# =============================================================================
# Far away: goes along with the eye
# =============================================================================

## The painted ground of the Home village, told by the corners' colours
## (R earth, G sand, B light, A depth of the water over it) instead of a map.
func _land_material(far: bool) -> ShaderMaterial:
	var code := NatureMeshes.GROUND_SHADER.replace("uniform vec3 box;", "uniform float far = 0.0;")
	code = code.replace("vec2 uv = (wp.xz - box.xy) / box.z;", "").replace("vec2 rim = smoothstep(vec2(0.0), vec2(0.03), uv) * smoothstep(vec2(0.0), vec2(0.03), 1.0 - uv);", "").replace("float inside = rim.x * rim.y;", "")
	code = code.replace("mix(vec4(0.0, 0.0, 1.0, 0.0), texture(map, uv), inside)", "mix(COLOR, vec4(0.0, 0.0, 1.0, 0.0), far)").replace("+ COLOR.g * 0.2 - 0.15", "- 0.03").replace("c = mix(c, vec3(0.34, 0.53, 0.34), COLOR.r * 0.65);", "")
	var material := PlaceStage.made(code) as ShaderMaterial
	material.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	material.set_shader_parameter("grass_dark", _look["grass"][0])
	material.set_shader_parameter("grass_light", _look["grass"][1])
	material.set_shader_parameter("earth_light", Color("DDAE6C"))
	material.set_shader_parameter("earth_dark", Color("A87640"))
	material.set_shader_parameter("sand", Color("F0D9A4") if _look.has("sea") else Color("DBBE84"))
	material.set_shader_parameter("far", 1.0 if far else 0.0)
	return material


func _water_material() -> ShaderMaterial:
	var code := NatureMeshes.WATER_SHADER.replace("mix(COLOR.r, texture(map, uv + vec2(wave) * 0.0016).a, rim.x * rim.y)", "COLOR.r")
	var material := PlaceStage.made(code) as ShaderMaterial
	var colors: Array = SEA if _look.has("sea") else RIVER
	material.set_shader_parameter("detail", load(NatureMeshes.DIR + "T_Ground.png"))
	material.set_shader_parameter("box", Vector3(0, 0, 1))
	material.set_shader_parameter("bed", Color("C9C08A") if not _look.has("sea") else Color("EAD9A8"))
	material.set_shader_parameter("shallow", colors[0])
	material.set_shader_parameter("middle", colors[1])
	material.set_shader_parameter("deep", colors[2])
	material.set_shader_parameter("sky", Color("8CC8F0"))
	material.set_shader_parameter("rich", 0.0 if _low else 1.0)
	return material


func _still(node: MeshInstance3D) -> MeshInstance3D:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


func _build_far() -> void:
	_far = Node3D.new()
	_far.name = "Far"
	stage.world.add_child(_far)
	var sea := _look.has("sea")
	var plane := PlaneMesh.new()
	plane.size = Vector2(420, 190)
	var ground := MeshInstance3D.new()
	ground.mesh = plane
	ground.position = Vector3(0, WATER_Y if sea else float(_look.get("far", 0.0)), -34.0 - 95.0)
	ground.material_override = _water if sea else _land_material(true)
	_far.add_child(_still(ground))
	var land := Node3D.new()
	_far.add_child(land)
	var base := ground.position.y
	if sea:
		for k in 5:
			var at := Vector3(-150.0 + 72.0 * k, base - 0.3, -150.0 - 22.0 * (k % 2))
			_still(stage.call("add_nature", "kanda", at, 2.6, k, land))
			for j in 3:
				_still(stage.call("add_nature", ["coconut", "taal", "coconut_b"][j], at + Vector3(-9.0 + 9.0 * j, 2.2, 2.0), 1.7, k + j, land))
	else:
		if _look.has("hills"):
			for k in 5:
				_still(stage.call("add_nature", "tea_hill" if k % 2 else "forest_hill", Vector3(-112.0 + 56.0 * k, base - 1.0, -88.0 - 10.0 * (k % 2)), 1.25, 0.0, land))
		for k in 30:
			_still(stage.call("add_nature", "treeline", Vector3(-174.0 + 12.0 * k, base - 0.3, -112.0 - 13.0 * (k % 2)), 1.7 + 0.45 * (k % 3), 0.0, land))
		# Fields and single trees between here and the woods.
		for k in (8 if _low else 16):
			var at := Vector3(-120.0 + 240.0 * fmod(k * 0.618, 1.0), base, -46.0 - 44.0 * fmod(k * 0.37, 1.0))
			_still(stage.call("add_nature", ["mango", "coconut", "taal", "tree_round"][k % 4], at, 1.25, k, land))
	StaticBatch.bake(land)
	stage.call("add_clouds", 4 if _low else 6, 21.0, -92.0)
	for entry: Array in stage.get("_drifters"):
		(entry[0] as Node3D).reparent(_far, false)
		(entry[0] as Node3D).scale *= 1.35
	if not _low:
		var birds := Animals.new()
		_far.add_child(birds)
		StageLife.flock(birds, Vector3(4.0, 15.0, -58.0), 3)


# =============================================================================
# Sections: only the near ones stand
# =============================================================================

## Puts one missing section in and takes away those out of sight. True while
## one is missing.
func _load_next() -> bool:
	var from := floori((eye_x - _reach) / LONG)
	var to := floori((eye_x + _reach) / LONG)
	for j: int in _sections.keys():
		if j < from - 1 or j > to + 1:
			(_sections[j] as Node3D).queue_free()
			_sections.erase(j)
	for j in range(from, to + 1):
		if not _sections.has(j):
			_sections[j] = _section(j)
			return true
	return false


func _section(j: int) -> Node3D:
	var node := Node3D.new()
	node.name = "Section_%d" % j
	node.position.x = LONG * j
	stage.world.add_child(node)
	for part: Array in _kind(posmod(j, 3)):
		var mesh := MeshInstance3D.new()
		mesh.mesh = part[0]
		mesh.material_override = part[1]
		mesh.cast_shadow = part[2]
		node.add_child(mesh)
	var mine := func(x: float) -> bool: return x >= LONG * j and x < LONG * (j + 1)
	for bridge: Array in _data["bridges"]:
		if mine.call(bridge[0]):
			stage.call("add_village", "bridge_bamboo", Vector3(float(bridge[0]) - node.position.x, 0.0, bridge[1]), BRIDGE, bridge[2], node)
	for thing: Array in _data["things"]:
		if mine.call(thing[1]):
			_thing(thing, node)
	_rice(node, mine)
	if _look.has("rails"):
		_rails(node)
	_folk(node, mine)
	return node


## Ground, water and plants of a kind of section, joined, made once.
func _kind(k: int) -> Array:
	if _kinds.has(k):
		return _kinds[k]
	var letter: String = ["a", "b", "c"][k]
	var world: int = MapLands.WORLDS.values().find(_data) + 1
	var parts: Array = [[NatureMeshes.get_mesh("map_land_%d%s" % [world, letter]), _ground, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF]]
	var wet := "map_water_%d%s" % [world, letter]
	if ResourceLoader.exists(NatureMeshes.DIR + wet + ".glb"):
		parts.append([NatureMeshes.get_mesh(wet), _water, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF])
	var bed := Node3D.new()
	for plant: Array in _data["plants"][k]:
		var node := stage.call("add_nature", plant[0], Vector3(plant[1], plant[2], plant[3]), plant[4], plant[5], bed) as MeshInstance3D
		# Small things leave no shadow: nobody misses it, the phone does not draw it twice.
		if node.mesh.get_aabb().size.y * float(plant[4]) < 1.1:
			_still(node)
	StaticBatch.bake(bed)
	for node in bed.get_children():
		if node is MeshInstance3D and not node.is_queued_for_deletion():
			parts.append([(node as MeshInstance3D).mesh, (node as MeshInstance3D).material_override, (node as MeshInstance3D).cast_shadow])
	bed.free()
	_kinds[k] = parts
	return parts


func _thing(thing: Array, section: Node3D) -> void:
	var kind := str(thing[0])
	var at := Vector3(float(thing[1]) - section.position.x, thing[2], thing[3])
	var s := float(thing[4])
	var turn := float(thing[5])
	if kind.begins_with("~"):
		var plant := stage.call("add_nature", kind.substr(1), at, s, turn, section) as MeshInstance3D
		if kind == "~blue_hill":
			_still(plant)
		return
	var node := stage.call("add_village", kind, at, s, turn, section) as MeshInstance3D
	match kind:
		"tea_fall":
			_still(node).material_override = WorldIsles.fall_material()
		"windmill":
			var hub := at + (Vector3(0, 4.75, 1.62) * s).rotated(Vector3.UP, turn)
			stage.call("spin", stage.call("add_village", "windmill_sails", hub, s, turn, section), Vector3.BACK, 0.55)
		"wheel_stand":
			stage.call("spin", stage.call("add_village", "wheel", at + Vector3(0, 6.0 * s, 0), s, turn, section), Vector3.BACK, 0.18)
		"sea_boat":
			stage.call("bob", node, 0.03, 1.0)
		"kite_red", "kite_gold", "kite_blue", "kite_green":
			_still(node)
			stage.call("bob", node, 0.35, 0.8, at.x)
			node.rotation.z = 0.2
			var sway := node.create_tween().set_loops()
			sway.tween_property(node, "rotation:z", 0.52, 1.9).set_trans(Tween.TRANS_SINE)
			sway.tween_property(node, "rotation:z", 0.2, 1.9).set_trans(Tween.TRANS_SINE)


func _rice(section: Node3D, mine: Callable) -> void:
	var spots := {0: [], 1: []}
	for clump: Array in _data["rice"]:
		if mine.call(clump[0]):
			(spots[int(clump[3])] as Array).append(Transform3D(Basis.from_scale(Vector3(1.05, 1.35, 1.0)), Vector3(float(clump[0]) - section.position.x, clump[1], clump[2])))
	for ripe: int in spots:
		var places: Array = spots[ripe]
		if places.is_empty():
			continue
		_many(WorldIsles.ripe_rice() if ripe else NatureMeshes.get_mesh("rice_a"), NatureMeshes.plant_material(), places, section)


func _many(mesh: Mesh, material: Material, places: Array, parent: Node3D) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = places.size()
	for i in places.size():
		mm.set_instance_transform(i, places[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)


func _rails(section: Node3D) -> void:
	var places: Array = []
	for i in 5:
		places.append(Transform3D(Basis.from_scale(Vector3(1.44, 1.42, 1.0)), Vector3(1.44 + 2.88 * i, 0.03, TRACK_Z)))
	_many(PremiumMeshes.get_mesh("track"), PremiumMeshes.get_material(), places, section)


## People, animals and boats of this piece of the road.
func _folk(section: Node3D, mine: Callable) -> void:
	var life: Node3D = null
	for one: Array in _data["life"]:
		if not mine.call(one[1]):
			continue
		var kind := str(one[0])
		var at := Vector3(float(one[1]) - section.position.x, one[2], one[3])
		if kind in ["sail_boat", "boat", "sea_boat"]:
			var boat := stage.call("add_village", kind, at + Vector3(0, 0.10, 0), one[4], 0.15, section) as Node3D
			stage.call("bob", boat, 0.05, 1.1, at.x)
			var way_there := boat.create_tween().set_loops()
			way_there.tween_property(boat, "position:x", at.x + 1.6, 9.0).set_trans(Tween.TRANS_SINE)
			way_there.tween_property(boat, "position:x", at.x - 1.6, 9.0).set_trans(Tween.TRANS_SINE)
			continue
		if _low and int(one[one.size() - 1] if typeof(one[one.size() - 1]) != TYPE_STRING else 0) == 0:
			continue
		if life == null:
			life = Animals.new()
			section.add_child(life)
		if kind == "ducks":
			StageLife.ducks(life, at, 2.6, 0.7, 1 if _low else 3, 1.15)
			continue
		if kind == "butterfly":
			var flowers: Array = []
			for k in 4:
				flowers.append(at + Vector3(cos(k * 1.9) * 1.3, 0.7 + 0.2 * (k % 2), sin(k * 1.9) * 0.9))
			life.add("butterfly", flowers[0], "flit", {"flowers": flowers, "bend": 0.4, "size": 1.8})
			continue
		var clips: Array = []
		if one.size() > 6:
			var known: Dictionary = Animals.model(kind)["clips"]
			clips = (one[6] as Array).filter(func(clip: String) -> bool: return known.has(clip))
		if clips.is_empty():
			clips = ["idle"]
		var more := {"clips": clips, "first": clips[0], "size": 1.35 if Animals.PEOPLE.has(kind) else (1.05 if kind == "cow" else 1.4), "yaw": deg_to_rad(float(one[5]) if one.size() > 5 else 0.0)}
		if str(one[4]) == "roam":
			more["round"] = 0.6
			more["hungry"] = 0.85
			life.add(kind, at, "roam", more)
		else:
			life.add(kind, at, "stay", more)
	if life:
		life.call("ready_up")


# =============================================================================
# The train of the word fields
# =============================================================================

func _build_train() -> void:
	_train = Node3D.new()
	_train.name = "Train"
	_train.scale = Vector3.ONE * 1.42
	stage.world.add_child(_train)
	var part := func(part_name: String, at: Vector3) -> Node3D:
		var node := MeshInstance3D.new()
		node.mesh = PlaceStage.model(part_name, TRAIN)
		node.material_override = PlaceStage.plain()
		node.position = at
		_train.add_child(node)
		return node
	part.call("engine", Vector3.ZERO)
	for x: float in [-0.051, -0.467, -0.883]:
		_wheels.append(part.call("wheel_big", Vector3(x, 0.194, 0)))
	for x: float in [0.716, 0.294]:
		_wheels.append(part.call("wheel_small", Vector3(x, 0.134, 0)))
	var cars := ["car_coach_red", "car_coach_blue", "car_summer", "car_mango"]
	for i in (3 if _low else 4):
		stage.call("add_village", cars[i], Vector3(-2.16 - 1.57 * i, 0, 0), 1.0, 0.0, _train)
	_train.position = Vector3(-999, 0.30, TRACK_Z)


func _tick_train(delta: float) -> void:
	var from := eye_x - _reach
	if _train.position.x < from - 14.0 or _train.position.x > eye_x + _reach + 14.0:
		_train_wait -= delta
		_train.visible = false
		if _train_wait <= 0.0:
			_train_wait = 9.0
			_train.position.x = from - 1.0
			_train.visible = true
		return
	_train.position.x += delta * 3.0
	for wheel in _wheels:
		wheel.rotation.z -= delta * 3.0 / 1.42 / 0.17


func _process(delta: float) -> void:
	_t += delta
	if absf(_speed) > 0.05:
		look_at_x(eye_x + _speed * delta)
		_speed *= exp(-delta * 3.2)
	_load_next()
	_tick_friends(delta)
	if _train:
		_tick_train(delta)
