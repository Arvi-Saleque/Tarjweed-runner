extends Node3D
## RowBoat - the child in the dingi of the rides (VehicleRig: the hands really hold the
## paddle, the blade dips left and right), here in a place of the learning games: with a
## life vest, Doel on the bow and room for bamboo. The boat looks along its own -z.

const VehicleRig = preload("res://scripts/adventure/vehicle_rig.gd")
const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const BOW := Vector3(0.0, 0.52, -1.32)
## Where the loaded bundles lie: behind the child, one upon the other.
const HOLD: Array[Vector3] = [Vector3(-0.22, 0.24, 0.98), Vector3(0.22, 0.24, 0.98), Vector3(0.0, 0.52, 0.98), Vector3(0.0, 0.78, 0.98)]

var stage: Control
var place: Node3D
var hero: Node3D
var doel: Node3D
var bundles: Array[Node3D] = []
var _rig: Node3D
var _speed: float = 0.0
var _want: float = 0.0
var _free: Tween
var _wave: float = 0.0
var _last := Vector3.ZERO


## into: the place (its water at `surface`). The boat is a child of the place.
static func build(on_stage: Control, into: Node3D, at: Vector3, turn: float, size: float = 1.0) -> Node3D:
	var boat: Node3D = new()
	boat.name = "RowBoat"
	boat.set("stage", on_stage)
	boat.set("place", into)
	into.add_child(boat)
	boat.position = at
	boat.rotation.y = turn
	boat.scale = Vector3.ONE * size
	boat.call("_fill")
	return boat


func _fill() -> void:
	var holder := Node3D.new()
	holder.name = "PlayerModel"
	add_child(holder)
	hero = stage.call("add_hero", Vector3.ZERO, 0.0, ["Rowing"] as Array[String], 1.0)
	if hero:
		hero.reparent(holder, false)
		hero.position = Vector3.ZERO
		hero.rotation = Vector3(0.0, PI, 0.0)
		hero.scale = Vector3.ONE * 0.44
	var info: Dictionary = VehicleCatalog.get_info(AdventureMode.BOAT, "dingi").duplicate()
	info["mode"] = AdventureMode.BOAT
	info["paint"] = Color("C98A4B")
	info["second"] = Color("8A5328")
	_rig = VehicleRig.new()
	_rig.set("preview_speed", 0.0)
	_rig.call("setup", null, holder, info)
	for found: Node in find_children("*", "GeometryInstance3D", true, false):
		(found as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_vest()
	doel = stage.call("add_doel", BOW, 1.9, PI * 0.5 + 0.5)
	doel.reparent(self, false)
	doel.position = BOW
	_last = position


func _vest() -> void:
	var skeleton: Skeleton3D = VehicleRig._find_skeleton(hero) if hero else null
	if skeleton == null or skeleton.find_bone("spine_03") < 0:
		return
	var on := BoneAttachment3D.new()
	skeleton.add_child(on)
	on.bone_name = "spine_03"
	var vest := place.call("put", "life_vest", Vector3.ZERO, 1.0, 0.0, on) as Node3D
	# The bone's own turn is taken out: the vest stands as the skeleton does.
	var rest := skeleton.get_bone_global_rest(on.bone_idx)
	vest.transform = Transform3D(rest.basis.inverse() * Basis(Vector3.UP, PI).scaled(VEST), rest.basis.inverse() * VEST_AT)


const VEST := Vector3(0.98, 0.98, 1.02)
const VEST_AT := Vector3(0.0, 0.02, 0.0)


## 0 the paddle rests .. 9 fast strokes.
func row(speed: float) -> void:
	_want = speed


## Along `points` (the first is where it goes next), the bow always ahead.
func go(points: Array, seconds: float, then: Callable = Callable()) -> Tween:
	if _free and _free.is_running():
		_free.kill()
	var curve := Curve3D.new()
	curve.add_point(position)
	for i in points.size():
		var before: Vector3 = position if i == 0 else points[i - 1]
		var after: Vector3 = points[mini(i + 1, points.size() - 1)]
		var way := (after - before) * 0.22 if i < points.size() - 1 else Vector3.ZERO
		curve.add_point(points[i], -way, way)
	var long := curve.get_baked_length()
	row(clampf(long / maxf(0.1, seconds) * 3.0, 2.0, 9.0))
	_free = create_tween()
	_free.tween_method(func(f: float) -> void:
		var at := curve.sample_baked(f * long, true)
		var way := curve.sample_baked(minf(long, f * long + 0.25), true) - at
		position.x = at.x
		position.z = at.z
		if Vector2(way.x, way.z).length() > 0.02:
			rotation.y = lerp_angle(rotation.y, atan2(-way.x, -way.z), 0.10), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_free.tween_callback(func() -> void: row(0.0))
	if then.is_valid():
		_free.tween_callback(then)
	return _free


## A bundle flies in a bow into the boat; the boat gives a little under it.
func load_up(bundle: Node3D, seconds: float = 0.8) -> void:
	var slot := HOLD[mini(bundles.size(), HOLD.size() - 1)]
	bundles.append(bundle)
	bundle.reparent(self)
	var from := bundle.transform
	var to := Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.04 * bundles.size()).scaled(Vector3.ONE * 0.62), slot)
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		bundle.transform = from.interpolate_with(to, f)
		bundle.position.y += 0.9 * sin(PI * f), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		place.call("ring", position, 2.2, 1.6)
		_wave = 1.0)


func _process(delta: float) -> void:
	_speed = move_toward(_speed, _want, delta * 7.0)
	if _rig:
		_rig.set("preview_speed", _speed)
	_wave = maxf(0.0, _wave - delta * 1.2)
	position.y = float(place.get("surface")) + 0.02 - 0.06 * sin(_wave * PI)
	if doel:
		doel.position.y = BOW.y + 0.012 * sin(stage.t * 2.0)
	# Rings where the boat goes.
	if position.distance_to(_last) > 0.75:
		_last = position
		place.call("ring", position + global_basis.z.normalized() * 1.1, 1.3, 1.6)
