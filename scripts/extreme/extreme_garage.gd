extends RefCounted
## ExtremeGarage - the rides you pick before an Extreme run, for the car,
## the bike and the boat (the plane has its own garage in PlaneRig).
##
## Extreme is for teens and adults, so nothing here is locked by the stars
## of the Letters game: every ride and paint is open from the first run. The
## choice is saved per ride (save keys below). Letters mode keeps its own
## garage (VehicleCatalog) and never sees these.
##
## Models (all CC0, see CREDITS.md):
##   car:  Kenney Car Kit 3.1, painted by the Car Kit shader in VehicleBuilder;
##   bike: Kenney Starter Kit Racing's motorcycle, painted the same way;
##   boat: Kenney Watercraft Pack, hull repainted by its material name.
## Every ride is closed: nobody rides on it (the hero only runs on foot).

const VehicleBuilder = preload("res://scripts/adventure/vehicle_builder.gd")

const DECK := Color(0.32, 0.25, 0.18)
const KEY_RIDE := "extreme_garage_%s"
const KEY_PAINT := "extreme_garage_%s_paint"

const BIKE_DIR := "res://assets/premium/vehicles/bikes/kenney_racing/"
const BOAT_DIR := "res://assets/premium/vehicles/boats/kenney_watercraft/"

## Paints shared by the three garages. "own" keeps the model's own colours.
const PAINTS := {
	"own": {"name": "নিজের রং", "color": Color("D8D8D8"), "accent": Color("6A6A72")},
	"red": {"name": "লাল", "color": Color("D7362B"), "accent": Color("2A2A30")},
	"blue": {"name": "নীল", "color": Color("1F6FD1"), "accent": Color("F2F2F2")},
	"yellow": {"name": "হলুদ", "color": Color("F2B620"), "accent": Color("2A2A30")},
	"black": {"name": "কালো", "color": Color("26262C"), "accent": Color("F0B93A")},
}
const PAINT_ORDER: Array[String] = ["own", "red", "blue", "yellow", "black"]

## car: "car_kit" is the Car Kit model. bike: "file" in BIKE_DIR, "hue" the
## paint's hue in its colour map. boat: "file" in BOAT_DIR, "hull" the
## material that takes the paint, "length" in metres before the boat scale.
const RIDES := {
	"car": [
		{"id": "race", "name": "রেস কার", "line": "নিচু, চওড়া, রেসের জন্য তৈরি", "car_kit": "race"},
		{"id": "sports", "name": "স্পোর্টস কার", "line": "মসৃণ সেডান, তীক্ষ্ণ টার্ন", "car_kit": "sedan-sports"},
		{"id": "hatch", "name": "হ্যাচব্যাক", "line": "ছোট আর চটপটে শহুরে গাড়ি", "car_kit": "hatchback-sports"},
		{"id": "sedan", "name": "সেডান", "line": "রোজকার চার দরজার গাড়ি", "car_kit": "sedan"},
		{"id": "suv", "name": "জিপ", "line": "উঁচু, পাহাড়ি রাস্তার জন্য", "car_kit": "suv"},
		{"id": "pickup", "name": "পিকআপ", "line": "পেছনে খোলা ডালা, ভারী চেহারা", "car_kit": "truck"},
	],
	"bike": [
		{"id": "motorbike", "name": "মোটরবাইক", "line": "ক্রুজার বাইক, ইঞ্জিনের গর্জন", "file": "motorcycle.glb", "hue": 0.42},
	],
	"boat": [
		{"id": "speedboat", "name": "স্পিডবোট", "line": "হালকা, দ্রুত, ঢেউয়ে লাফায়", "file": "speedboat.gltf", "hull": "Red_metal", "length": 2.8},
		{"id": "raceboat", "name": "রেসিং বোট", "line": "মাথার ওপর রোল-বার", "file": "race-boat.gltf", "hull": "Red_metal", "length": 2.9},
		{"id": "twin", "name": "দুই ইঞ্জিনের বোট", "line": "পেছনে জোড়া মোটর", "file": "twin-boat.gltf", "hull": "Red_metal", "length": 3.0},
		{"id": "cabin", "name": "কেবিন বোট", "line": "ছাদওয়ালা ছোট কেবিন", "file": "cabin-cruiser.gltf", "hull": "Red_metal", "length": 2.9},
		{"id": "tug", "name": "টাগবোট", "line": "বন্দরের শক্তিশালী টানা বোট", "file": "tugboat.gltf", "hull": "Blue_metal", "length": 3.0},
		{"id": "launch", "name": "নদীর লঞ্চ", "line": "সদরঘাটের মতো দোতলা লঞ্চ", "file": "river-launch.gltf", "hull": "Yellow_metal", "length": 3.4},
	],
}

## A test or a screenshot can force one ride (id) or paint without saving.
static var override_ride: String = ""
static var override_paint: String = ""

static var _materials: Dictionary = {}


static func has_garage(ride: String) -> bool:
	return RIDES.has(ride)


static func get_rides(ride: String) -> Array:
	return RIDES.get(ride, [])


static func get_info(ride: String, id: String) -> Dictionary:
	for info: Dictionary in get_rides(ride):
		if str(info["id"]) == id:
			return info
	var all: Array = get_rides(ride)
	return all[0] if not all.is_empty() else {}


static func get_selected(ride: String) -> String:
	if not override_ride.is_empty():
		for info: Dictionary in get_rides(ride):
			if str(info["id"]) == override_ride:
				return override_ride
	return str(get_info(ride, str(SaveManager.get_setting(KEY_RIDE % ride, ""))).get("id", ""))


static func select(ride: String, id: String) -> void:
	if not get_info(ride, id).is_empty() and str(get_info(ride, id)["id"]) == id:
		SaveManager.set_setting(KEY_RIDE % ride, id)


static func get_paint(ride: String) -> String:
	if PAINTS.has(override_paint):
		return override_paint
	var id := str(SaveManager.get_setting(KEY_PAINT % ride, "own"))
	return id if PAINTS.has(id) else "own"


static func set_paint(ride: String, id: String) -> void:
	if PAINTS.has(id):
		SaveManager.set_setting(KEY_PAINT % ride, id)


## The ride of the run being played (or shown), ready for build().
static func current(ride: String) -> Dictionary:
	var info := get_info(ride, get_selected(ride)).duplicate()
	if info.is_empty():
		return {}
	info["mode"] = ride
	info["paint"] = get_paint(ride)
	info["extreme_garage"] = true
	return info


## The ride's model: front to -Z, wheels or keel at y = 0, with the metas
## VehicleRig reads ("wheels", "steer", "lights", "closed", ...).
static func build(info: Dictionary) -> Node3D:
	var ride := str(info.get("mode", "car"))
	var paint_id := str(info.get("paint", "own"))
	var paint: Dictionary = PAINTS.get(paint_id, PAINTS["own"])
	if ride == "car":
		var car := {"car_kit": info.get("car_kit", "race"), "premium": true, "mode": "car"}
		if paint_id == "own":
			car["own_colour"] = true
		else:
			car["color"] = paint["color"]
		var root := VehicleBuilder.build(car)
		root.set_meta("closed", true)
		root.set_meta("ride_id", str(info.get("id", "")))
		return root
	var root := Node3D.new()
	root.name = "Vehicle"
	root.set_meta("wheels", [])
	root.set_meta("steer", [])
	root.set_meta("lights", [])
	root.set_meta("pedals", null)
	root.set_meta("paddle", null)
	root.set_meta("sail", null)
	root.set_meta("closed", true)
	root.set_meta("ride_id", str(info.get("id", "")))
	root.set_meta("pose", "drive")
	if ride == "bike":
		_build_bike(root, info, paint_id, paint)
	else:
		_build_boat(root, info, paint_id, paint)
	return root


static func _build_bike(root: Node3D, info: Dictionary, paint_id: String, paint: Dictionary) -> void:
	var path := BIKE_DIR + str(info.get("file", "motorcycle.glb"))
	if not ResourceLoader.exists(path):
		return
	var body := (load(path) as PackedScene).instantiate() as Node3D
	# Kenney's models face +Z; ours face -Z.
	body.rotation.y = PI
	root.add_child(body)
	_collect_wheels(root, body)
	var hue: float = -1.0 if paint_id == "own" else float(info.get("hue", 0.42))
	var material := _map_material(BIKE_DIR + "Textures/colormap.png", paint["color"] if paint_id != "own" else Color.WHITE, hue)
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.material_override = material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# The headlamp: front of the fork, a little above the wheel.
	var lamp := Node3D.new()
	lamp.name = "Lamp"
	lamp.position = Vector3(0, 0.78, -1.02)
	root.add_child(lamp)
	(root.get_meta("lights") as Array).append(lamp)
	root.set_meta("kenney", path)


static func _build_boat(root: Node3D, info: Dictionary, paint_id: String, paint: Dictionary) -> void:
	var path := BOAT_DIR + str(info.get("file", "speedboat.gltf"))
	if not ResourceLoader.exists(path):
		return
	var body := (load(path) as PackedScene).instantiate() as Node3D
	body.rotation.y = PI
	var holder := Node3D.new()
	holder.name = "Hull"
	holder.add_child(body)
	root.add_child(holder)
	# Fit the boat to the lane: its length, never wider than a lane.
	var box := _box(holder)
	var length: float = float(info.get("length", 3.0))
	var s := minf(length / maxf(box.size.z, 0.01), 1.55 / maxf(box.size.x, 0.01))
	holder.scale = Vector3.ONE * s
	# Centre it on the rig and let the hull sit a little in the water.
	var centre := box.get_center() * s
	holder.position = Vector3(-centre.x, -box.position.y * s - 0.09, -centre.z)
	var hull := str(info.get("hull", ""))
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var src: Material = mi.mesh.surface_get_material(i)
			if src == null:
				continue
			if src.resource_name == hull and paint_id != "own" and not hull.is_empty():
				mi.set_surface_override_material(i, _hull_paint(src, paint["color"]))
			elif src.resource_name == "Grey_metal_1":
				# The light grey deck glares white in the sun from the chase
				# camera; a warm teak-grey keeps the boat's shape readable.
				mi.set_surface_override_material(i, _hull_paint(src, DECK))
			else:
				# Kenney's watercraft colours are pale pastels (value ~0.9):
				# over bright water in the midday sun they read as plain white.
				mi.set_surface_override_material(i, _boat_tone(src))
	root.set_meta("seat", Vector3(0, 0.3, 0.2))
	root.set_meta("kenney", path)
	root.set_meta("boat_length", box.size.z * s)


## The model's AABB in the holder's space (before the holder's own scale).
static func _box(node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for child: Node in node.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != null and n != node:
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var b: AABB = xf * mi.get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


static func _collect_wheels(root: Node3D, node: Node) -> void:
	for child in node.get_children():
		var n := str(child.name).to_lower()
		if child is Node3D and n.begins_with("wheel"):
			(root.get_meta("wheels") as Array).append(child)
		if child is Node3D and n == "fork":
			(root.get_meta("steer") as Array).append(child)
		_collect_wheels(root, child)


static func _map_material(colormap: String, paint: Color, hue: float) -> ShaderMaterial:
	var key := "%s_%s_%.3f" % [colormap, paint.to_html(), hue]
	if _materials.has(key):
		return _materials[key]
	if not _materials.has("shader"):
		var shader := Shader.new()
		shader.code = VehicleBuilder.CAR_KIT_SHADER
		_materials["shader"] = shader
	var m := ShaderMaterial.new()
	m.shader = _materials["shader"]
	m.set_shader_parameter("colormap", load(colormap))
	m.set_shader_parameter("paint", paint)
	m.set_shader_parameter("paint_hue", hue)
	_materials[key] = m
	return m


static func _hull_paint(src: Material, color: Color) -> StandardMaterial3D:
	var key := "hull_%s" % color.to_html()
	if _materials.has(key):
		return _materials[key]
	var m := (src.duplicate() as StandardMaterial3D) if src is StandardMaterial3D else StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.55
	m.metallic = 0.0
	m.rim_enabled = false
	_materials[key] = m
	return m


## A deeper, richer copy of one of the watercraft kit's pale colours, so the
## boat keeps its colours in the sun instead of washing out white.
static func _boat_tone(src: Material) -> Material:
	if not src is StandardMaterial3D:
		return src
	var key := "boat_tone_%s" % src.resource_name
	if _materials.has(key):
		return _materials[key]
	var m := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
	var c: Color = m.albedo_color
	if src.resource_name == "Glass":
		m.albedo_color = Color(0.22, 0.32, 0.4)
		m.roughness = 0.15
		m.metallic = 0.2
	else:
		var sat := c.s if c.s < 0.08 else minf(1.0, c.s * 1.9 + 0.15)
		m.albedo_color = Color.from_hsv(c.h, sat, minf(c.v, 0.62) * (0.55 if c.s < 0.08 else 0.9))
		m.roughness = 0.7
		m.metallic = 0.0
	_materials[key] = m
	return m
