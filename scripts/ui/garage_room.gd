extends "res://scripts/ui/hero_room.gd"
## GarageRoom - where the rides stand: an open wooden shed for cars and bikes, a landing stage on the river for
## boats, a little hangar for the plane, always with the green village behind. As in HeroRoom two pictures lie on
## each other: the place at the back (on Low it is drawn once and then costs nothing), and in front only the
## turning floor with the ride, the child's hero and Doel, always alive and sharp.

const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")
const PlaneRig = preload("res://scripts/adventure/plane_rig.gd")
## Garage page -> [village behind, its floor there, the shed, top of the turning floor (0: water)].
const PLACES := {
	"car": ["yard", Vector3(0.0, 0.10, 9.4), "garage_shed", 0.245], "bike": ["yard", Vector3(0.0, 0.10, 9.4), "garage_shed", 0.245],
	"boat": ["riverbank", Vector3(0.4, 0.36, -0.9), "garage_dock", 0.0], "plane": ["field", Vector3(0.0, 0.10, 8.6), "garage_hangar", 0.245],
}
const SIZES := {"car": 0.92, "bike": 1.10, "boat": 0.80, "plane": 0.88}

var mode: String = "car"
var ride: Node3D
var _drift: float = 0.0     # how long it still stands still after a finger
var _time: float = 0.0
var _foot: float = 0.0
var _shadow: Node3D


func setup_for(kind: String, box: Vector2, at: float) -> void:
	mode = kind
	preset = PLACES[kind][0]
	house = PLACES[kind][1]
	setup(box, at)
	if _low:   # (the lighter models have plainer paint)
		front.env.ambient_light_energy = 1.35
		front.sun.light_energy *= 1.25


## From the left edge of the screen to as far on the right of the ride.
func _frame_front(at: float, stand_x: float) -> void:
	front.size = Vector2(minf(at, 1.0 - at) * 2.0 * size.x, size.y)
	front.position = Vector2(at * size.x - front.size.x * 0.5, 0.0)
	var beside := Vector3(stand_x, 0.0, 0.0)
	front.call("look", EYE + beside, LOOK + beside, _fov)


func _furnish(stand_at: Vector3) -> void:
	var room := back.call("add_village", PLACES[mode][2], house + Vector3(stand_at.x + 1.15, 0.0, 0.0), 1.0, 0.0) as MeshInstance3D
	room.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode == "boat":
		return
	# Flowers where the floor ends.
	for spot: Array in [[Vector3(stand_at.x + 2.5, 0.0, -2.2), 0.95, "bush_hibiscus"], [Vector3(stand_at.x + 7.0, 0.0, -1.2), 1.1, "bush_pink"]]:
		(back.call("add_village", "big_pot", house + (spot[0] as Vector3), spot[1], 0.3) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(back.call("add_nature", spot[2], house + (spot[0] as Vector3) + Vector3(0.0, 0.60 * float(spot[1]), 0.0), 0.62 * float(spot[1]), 0.8) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_stand(at: Vector3) -> void:
	_foot = float(PLACES[mode][3])
	if _foot > 0.0:
		(front.call("add_village", "garage_stand", at, 1.0, 0.0) as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var spot := Node3D.new()
		spot.position = house + at
		back.world.add_child(spot)
		back.call("add_blob_shadow", spot, 1.85, true)
	else:
		var rings := NatureMeshes.ripples(1)
		rings.multimesh.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3(3.6, 1.0, 3.6)), house + at + Vector3(0.0, -0.30, 0.0)))
		back.world.add_child(rings)
	_turner = Node3D.new()
	_turner.position = at + Vector3(0.0, _foot if _foot > 0.0 else -0.30, 0.0)
	front.world.add_child(_turner)
	# The child, a little nearer to the eye, shows the ride; Doel looks on.
	hero = front.call("add_hero", at + Vector3(-1.80, 0.0, 1.15), 0.42, ["Idle"] as Array[String], 1.28)
	doel = front.call("add_doel", at + Vector3(-1.02, 0.01, 1.80), 1.6, 0.35)
	Stage3D.act(hero, "Wave", 2.2, "Idle")


## Puts a ride on the turning floor. look: as VehicleBuilder.build takes it, or {"plane", "paint"}. closed: not yet won.
func show_ride(look: Dictionary, closed: bool, change: bool = true) -> void:
	if ride:
		# The one before leaves quickly, small, to the side it stands on.
		var old := ride
		var go := old.create_tween().set_parallel()
		go.tween_property(old, "scale", old.scale * 0.05, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN) if change else go.tween_interval(0.0)
		go.chain().tween_callback(old.queue_free)
	ride = PlaneRig.build_model(look["plane"], look["paint"]) if look.has("plane") else VehicleBuilder.build(look)
	if ride.has_meta("disc"):   # (the blur of a fast propeller; here it turns slowly)
		(ride.get_meta("disc") as Node3D).visible = false
	var s: float = SIZES[mode]
	ride.rotation.y = PI
	_turner.add_child(ride)
	ride.position.y = 0.0
	if mode == "plane":
		var low := 0.0
		for part: MeshInstance3D in ride.find_children("*", "MeshInstance3D", true, false):
			low = minf(low, (part.transform * part.get_aabb()).position.y)
		ride.position.y = -low * s
	if closed:
		_ghost(ride)
	if not change:
		ride.scale = Vector3.ONE * s
		return
	ride.scale = Vector3.ONE * s * 0.2
	var come := ride.create_tween()
	come.tween_interval(0.10)
	come.tween_property(ride, "scale", Vector3.ONE * s, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if hero and not closed:
		Stage3D.act(hero, "Happy", 1.0, "Idle")
		_busy = 1.2
		_calm = 8.0


## One that is not open yet is a soft blue-grey shape.
func _ghost(node: Node) -> void:
	var look := StandardMaterial3D.new()
	look.albedo_color = Color(0.55, 0.62, 0.72)
	look.roughness = 0.6
	for part: GeometryInstance3D in node.find_children("*", "GeometryInstance3D", true, false):
		part.material_override = look


func turn(angle: float) -> void:
	super.turn(angle)
	_drift = 2.2


## Chosen: the hero is glad, Doel beats her wings, the ride hops.
func cheer() -> void:
	if hero:
		Stage3D.act(hero, "Victory", 2.4, "Idle")
		_busy = 2.6
		_calm = 9.0
	if doel:
		Stage3D.act(doel, "WingCelebrate", 2.4, "Idle")
	if ride:
		var y := ride.position.y
		var hop := ride.create_tween()
		hop.tween_property(ride, "position:y", y + 0.16, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		hop.tween_property(ride, "position:y", y, 0.20).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	super._process(delta)
	_time += delta
	_drift = maxf(0.0, _drift - delta)
	if _drift <= 0.0:
		_spin += delta * 0.42
	if mode == "boat" and _turner:
		_turner.rotation.z = 0.030 * sin(_time * 1.5)
		_turner.rotation.x = 0.020 * sin(_time * 1.1 + 0.6)
		_turner.position.y = -0.30 + 0.025 * sin(_time * 1.7)
	if ride and ride.has_meta("prop") and is_instance_valid(ride.get_meta("prop")):
		(ride.get_meta("prop") as Node3D).rotation.z += delta * 7.0
