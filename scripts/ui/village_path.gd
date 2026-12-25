extends Control
## VillagePath - the land of "গ্রামের পথ" as one small 3D model seen from above: the village, the ghat on
## the river, the tea garden, the forest, the fair and the beach, each with its own houses, trees and
## people. WorldMap lays the path and the numbers over it (`anchor`). Drawn and then still on Low.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Animals = preload("res://scripts/world/animals.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const EYE := Vector3(0.0, 21.0, 27.0)
const LOOK := Vector3(0.0, 0.0, -1.0)
const FOV := 35.0
## Where a place's number stands on the ground, in the order of the stages.
const STOPS: Array[Vector3] = [Vector3(-12.6, 0.0, 5.0), Vector3(-5.6, 0.0, 2.2), Vector3(-11.2, 0.0, -5.4), Vector3(2.2, 0.0, -4.6), Vector3(10.4, 0.0, -5.2), Vector3(11.4, 0.0, 4.6)]
## The way from place to place (points on the ground between two stops).
const WAY: Array = [[Vector3(-9.4, 0.0, 5.4)], [Vector3(-5.2, 0.0, -1.6), Vector3(-7.6, 0.0, -4.0)], [Vector3(-7.0, 0.0, -6.4), Vector3(-2.1, 0.0, -5.5)], [Vector3(6.0, 0.0, -3.4)], [Vector3(13.4, 0.0, -2.0), Vector3(13.0, 0.0, 1.6)]]
## [set, model, x, z, size, turn]
const THINGS: Array = [
	# the village
	["village", "house_mud_a", -15.2, 1.6, 0.72, 0.5], ["village", "house_tin_a", -10.6, 1.4, 0.68, -0.1], ["village", "maktab", -16.6, 6.6, 0.55, 0.6], ["village", "haystack", -13.2, 1.0, 0.7, 0.0], ["village", "well", -9.6, 6.9, 0.7, 0.2], ["village", "fence", -12.4, 7.8, 0.8, 0.05], ["village", "fence", -14.6, 8.2, 0.8, 0.12],
	["nature", "mango", -17.8, 2.0, 0.85, 0.4], ["nature", "coconut", -8.4, 3.0, 0.75, 1.0], ["nature", "banana", -17.2, 4.4, 0.75, 0.3], ["nature", "banana", -12.8, -0.6, 0.7, 1.3], ["nature", "bush_pink", -10.6, 8.0, 0.8, 0.0], ["nature", "bush_hibiscus", -15.6, 9.0, 0.8, 1.0], ["nature", "krishnachura", -19.2, -1.0, 0.85, 2.0],
	# the ghat, the river's boats and bridges
	["village", "ghat", -3.9, 1.6, 0.62, 1.57], ["village", "nouka", -0.6, 3.8, 0.42, 1.2], ["village", "sail_boat", -1.4, 8.6, 0.42, 1.5], ["village", "bridge_bamboo", -1.55, -5.55, 0.80, 0.0], ["village", "house_mud_b", -5.4, 5.6, 0.62, 0.3], ["village", "fishing_macha", -3.4, 6.6, 0.55, 1.4], ["village", "dock", 0.9, 0.6, 0.55, -1.57],
	["nature", "reed", -3.3, -1.2, 0.7, 0.0], ["nature", "kash", -3.6, 3.9, 0.7, 0.0], ["nature", "kash", 0.8, 6.0, 0.7, 1.0], ["nature", "lily", -1.0, 1.0, 0.8, 0.0], ["nature", "lily", -1.9, -2.6, 0.8, 1.0], ["nature", "lily", -2.0, 6.0, 0.7, 2.0], ["nature", "coconut_b", -6.6, 7.6, 0.75, 0.4],
	# the tea garden
	["nature", "tea_terrace_a", -15.6, -8.6, 0.30, 0.2], ["nature", "tea_terrace_b", -8.0, -9.4, 0.30, -0.1], ["nature", "tea_terrace_a", -11.6, -12.0, 0.32, 0.05], ["village", "tea_mound", -18.6, -12.6, 0.60, 0.0], ["village", "tea_row", -12.4, -4.6, 0.62, 0.1], ["village", "tea_row", -12.7, -3.6, 0.62, 0.08], ["nature", "shade_tree", -6.0, -8.6, 0.55, 0.0], ["nature", "shade_tree", -16.6, -5.0, 0.55, 1.0], ["village", "shop_tea", -6.4, -11.8, 0.6, 0.1],
	# the forest
	["nature", "sundari", 0.9, -8.4, 0.72, 0.0], ["nature", "keora", 3.2, -9.8, 0.75, 1.0], ["nature", "sundari", 5.3, -8.2, 0.72, 2.0], ["nature", "garan", 0.7, -6.2, 0.75, 0.6], ["nature", "keora", 4.6, -12.4, 0.75, 1.6], ["nature", "sundari", 1.6, -12.0, 0.75, 0.4], ["nature", "golpata", 4.5, -6.0, 0.6, 0.4], ["nature", "golpata", 0.4, -3.4, 0.6, 1.4], ["nature", "fern", 4.0, -2.9, 0.8, 0.0], ["village", "tiger_cub", 4.0, -4.9, 0.95, -0.3],
	# the fair
	["village", "ferris_stand", 11.6, -11.2, 0.50, 0.0], ["village", "merry_base", 7.6, -8.6, 0.62, 0.0], ["village", "fair_tent", 14.9, -8.4, 0.55, -0.3], ["village", "stall", 8.4, -6.4, 0.55, 0.2], ["village", "stall_b", 13.4, -6.0, 0.55, -0.3], ["village", "bunting", 10.6, -8.0, 0.8, 0.0], ["village", "balloon_bunch", 12.4, -6.9, 0.8, 0.0], ["nature", "krishnachura", 17.4, -10.6, 0.85, 0.0], ["nature", "mango", 7.4, -12.4, 0.8, 1.0],
	# the beach
	["village", "umbrella", 14.2, 5.6, 0.62, 0.3], ["village", "moon_boat", 9.7, 7.6, 0.55, 0.6], ["village", "lighthouse", 17.6, 2.6, 0.52, 0.0], ["nature", "jhau", 8.2, 2.0, 0.75, 0.0], ["nature", "jhau", 9.6, 1.2, 0.8, 1.0], ["nature", "coconut", 16.0, 0.6, 0.8, 2.0], ["nature", "pandan", 8.3, 5.4, 0.8, 0.0],
	# fields between them
	["village", "house_tin_b", 5.6, 3.0, 0.62, -0.3], ["nature", "guava_tree", 3.4, 4.2, 0.8, 0.0], ["nature", "bush", 4.6, 6.2, 0.8, 0.0], ["nature", "mango", 5.0, 0.4, 0.72, 0.0], ["village", "windmill", 4.2, 8.6, 0.5, 0.2], ["nature", "bamboo", -19.6, -8.0, 0.9, 0.0], ["nature", "mango", -2.8, -11.4, 0.8, 0.0],
]
const RICE: Array = [[1.6, 2.4], [3.0, 2.4], [1.9, 3.4], [2.6, 6.6], [2.4, 7.6], [-8.8, 8.8], [-7.6, 8.8], [-20.0, 6.6], [-20.0, 5.6], [-20.2, 4.6]]
const FOLK: Array = [
	["student_boy", Vector3(-13.8, 0.0, 4.2), 30.0, ["wave"], 1.0], ["cow", Vector3(-17.8, 0.0, 8.8), 60.0, ["eat", "idle"], 0.75], ["boatman", Vector3(-0.55, 0.25, 4.0), 0.0, ["row"], 0.9], ["tea_worker", Vector3(-11.2, 0.0, -4.0), 0.0, ["pluck"], 1.0], ["deer", Vector3(5.6, 0.0, -5.0), -60.0, ["idle", "eat"], 0.8],
	["shopkeeper", Vector3(8.5, 0.0, -5.4), 0.0, ["give", "talk"], 1.0], ["visitor_child", Vector3(12.0, 0.0, -3.9), 0.0, ["wave"], 1.0], ["seagull", Vector3(12.8, 0.05, 7.2), 0.0, ["idle"], 1.1],
]

var stage: Control
var hero: Node3D
var doel: Node3D
var _low: bool = false
var _sleep: float = 0.0
var _go: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low = GraphicsSettings.get_level() == "low"
	stage = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	stage.call("set_mood", "clear")
	stage.env.fog_enabled = false
	stage.sun.rotation_degrees = Vector3(-52.0, 28.0, 0.0)
	stage.call("add_ground", Color("6DB23F"))
	stage.call("add_water", Vector3(-1.5, 0.05, 0.0), Vector2(3.3, 60.0), false)
	stage.call("add_water", Vector3(16.0, 0.06, 13.0), Vector2(26.0, 13.0), true, Color("1F7FA6"), Color("8FD8D2"))
	for one: Array in [[Vector3(-13.2, 0, 4.4), Vector2(6.4, 5.0)], [Vector3(10.6, 0, -6.6), Vector2(9.6, 6.4)], [Vector3(12.2, 0, 4.4), Vector2(9.0, 5.6)], [Vector3(-6.0, 0, 1.4), Vector2(4.0, 3.4)]]:
		stage.call("add_patch", one[0], one[1], true)
	for one: Array in THINGS:
		var node := stage.call("add_" + str(one[0]), one[1], Vector3(one[2], 0.0, one[3]), one[4], one[5]) as MeshInstance3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for k in RICE.size():
		(stage.call("add_nature", "rice_a" if k % 3 else "rice_b", Vector3(RICE[k][0], 0.0, RICE[k][1]), 0.62, PI * float(k % 2)) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.call("join_still")
	stage.call("spin", stage.call("add_village", "ferris_wheel", Vector3(11.6, 6.55 * 0.50, -11.2), 0.50, 0.0), Vector3.FORWARD, 0.25)
	stage.call("spin", stage.call("add_village", "windmill_sails", Vector3(4.2, 0.0, 8.6) + (Vector3(0, 4.75, 1.62) * 0.5).rotated(Vector3.UP, 0.2), 0.5, 0.2), Vector3.BACK, 0.55)
	stage.call("spin", stage.call("add_village", "merry_top", Vector3(7.6, 0.0, -8.6), 0.62, 0.0), Vector3.UP, 0.5)
	var life: Node3D = Animals.new()
	stage.world.add_child(life)
	for one: Array in FOLK:
		if not _low or one[0] in ["student_boy", "boatman", "tea_worker"]:
			life.call("add", one[0], one[1], "stay", {"yaw": deg_to_rad(float(one[2])), "clips": one[3], "first": one[3][0], "size": one[4]})
	life.call("ready_up")
	hero = stage.call("add_hero", STOPS[0], 0.3, ["Idle"] as Array[String], 1.75)
	doel = stage.call("add_doel", STOPS[0], 4.8, -0.4)
	resized.connect(_aim)
	_aim()


func _aim() -> void:
	# On a squarer screen the eye opens wider: every place stays in sight.
	var wide := maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)) if size.x > 1.0 else 1.0
	stage.call("look", EYE, LOOK, rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * wide)))
	wake(1.2)


## The place's number, on the screen.
func anchor(number: int) -> Vector2:
	return stage.call("project", STOPS[number - 1])


## The way from place `number` to the next one, on the screen.
func way(number: int) -> PackedVector2Array:
	var points: Array = [STOPS[number - 1]] + (WAY[number - 1] as Array) + [STOPS[number]]
	var curve := Curve3D.new()
	for i in points.size():
		var before: Vector3 = points[maxi(i - 1, 0)]
		var after: Vector3 = points[mini(i + 1, points.size() - 1)]
		var bend := (after - before) * 0.18
		curve.add_point(points[i], -bend, bend)
	var out := PackedVector2Array()
	for p in curve.tessellate_even_length(4, 0.4):
		out.append(stage.call("project", p))
	return out


## The hero stands beside a place's number, Doel on its other side; `run`: they go there now.
func stand_at(number: int, run: bool = false) -> void:
	var to := STOPS[number - 1] + Vector3(-3.0, 0.0, 1.0)
	var bird := STOPS[number - 1] + Vector3(2.7, 0.02, 1.2)
	if _go:
		_go.kill()
	if not run:
		hero.position = to
		doel.position = bird
		return
	wake(3.4)
	var from := hero.position
	var bird_from := doel.position
	hero.rotation.y = atan2(to.x - from.x, to.z - from.z)
	stage.call("play_anim", hero, ["Run", "Walk"] as Array[String])
	stage.call("play_anim", doel, ["Fly"] as Array[String])
	_go = create_tween()
	_go.tween_method(func(f: float) -> void:
		hero.position = from.lerp(to, f)
		doel.position = bird_from.lerp(bird, f) + Vector3(0.0, sin(f * PI) * 2.4, 0.0), 0.0, 1.0, 1.7).set_trans(Tween.TRANS_SINE)
	_go.tween_callback(func() -> void:
		hero.rotation.y = 0.3
		stage.call("play_anim", hero, ["Wave", "Idle"] as Array[String])
		stage.call("play_anim", doel, ["HappyJump", "Idle"] as Array[String]))


## On Low the land is a still picture; it moves only while something happens on it.
func wake(seconds: float) -> void:
	_sleep = maxf(_sleep, seconds)
	stage.call("freeze", false)


func _process(delta: float) -> void:
	if _low and _sleep > 0.0:
		_sleep -= delta
		if _sleep <= 0.0:
			stage.call("freeze", true)
