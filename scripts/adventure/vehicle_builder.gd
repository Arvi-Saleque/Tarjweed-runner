extends RefCounted
## VehicleBuilder - builds the toy-like vehicles of the adventure modes in
## code: soft rounded bodies (rounded boxes, not plain cubes), round wheels
## with a coloured trim, a painted Bangladeshi boat hull lofted along its
## length, and small details that read from behind (spare wheel, tail
## lights, a basket, a painted eye on the bow).
##
## build(info) returns a Node3D whose front is -Z and whose ground (or
## waterline) is y = 0, with these metadata for VehicleRig:
##   "wheels": Array of Node3D, each spins around its local X
##   "steer": Array of Node3D, front wheels / handlebars that turn a little
##   "seat": Vector3, where the rider's hips go
##   "pose": String, the rider's pose ("drive", "bike", "pedal", "scooter", "row")
##   "pedals": Node3D or null, turns with the speed (bicycle, rickshaw)
##   "paddle": Node3D or null, a paddle that dips left and right (boats)
##   "sail": Node3D or null, billows in the wind
##   "lights": Array of MeshInstance3D, warm head lights
##
## If a Kenney model is in assets/Vehicles/ (CC0 Car Kit or Watercraft
## Kit), its body is used instead and only the wheels are animated.

const VehicleModel = preload("res://scripts/adventure/vehicle_model.gd")
const KENNEY_CAR_DIR := "res://assets/Vehicles/kenney_car_kit/"
const KENNEY_BOAT_DIR := "res://assets/Vehicles/kenney_watercraft_kit/"
const KIT_CAR_DIR := "res://assets/Kit/vehicles/"
## Kenney Car Kit 3.1 (CC0): the cars of Extreme Adventure, the player's and
## the traffic. Textured from one colour map; the garage colour repaints
## the body (CAR_KIT_PAINT).
const CAR_KIT_DIR := "res://assets/premium/vehicles/cars/kenney_car_kit/"
## The body paint's hue in the colour map of each Car Kit car (from the
## model's own "body" mesh), so the garage colour replaces only the paint.
const CAR_KIT_PAINT_HUE: Dictionary = {
	"sedan": 0.025, "sedan-sports": 0.025, "race": 0.025, "hatchback-sports": 0.42,
	"suv": 0.42, "truck": 0.42, "delivery": 0.42, "suv-luxury": 0.10, "taxi": 0.10, "van": 0.63,
}

const TIRE := Color("2B2B2E")
const RIM := Color("E9E4D6")
const DARK := Color("3A3A40")
const SEAT := Color("7A4A2C")
const WOOD := Color("8A5A34")
const WOOD_DARK := Color("5E3B22")
const BAMBOO := Color("C9A25A")
const GLASS := Color(0.75, 0.90, 1.0, 0.35)
const LIGHT := Color("FFE9A8")
const TAIL := Color("E04A3A")

static var _meshes: Dictionary = {}
static var _materials: Dictionary = {}


static func build(info: Dictionary) -> Node3D:
	var kind := str(info.get("kind", "jeep"))
	var root := Node3D.new()
	root.name = "Vehicle"
	root.set_meta("wheels", [])
	root.set_meta("steer", [])
	root.set_meta("lights", [])
	root.set_meta("pedals", null)
	root.set_meta("paddle", null)
	root.set_meta("sail", null)
	var color: Color = info.get("color", Color("D94B3D"))
	var trim := int(info.get("trim", 0))
	var sticker := str(info.get("sticker", "none"))
	if VehicleModel.has(kind):
		VehicleModel.build(root, kind, color)
		for wheel: Node3D in root.get_meta("wheels"):
			_hub_trim(wheel, float(root.get_meta("wheel_radius")), kind == "bicycle", trim, color)
		_sticker(root, sticker, root.get_meta("sticker_at"), color, {"jeep": 0.55, "dingi": 0.42, "bicycle": 0.4}.get(kind, 1.0), kind == "dingi")
		return root
	if _try_car_kit(root, info):
		return root
	if _try_kenney(root, info):
		return root
	match kind:
		"jeep":
			_jeep(root, color, trim, sticker)
		"mini":
			_mini(root, color, trim, sticker)
		"cng":
			_cng(root, color, trim, sticker)
		"pickup":
			_pickup(root, color, trim, sticker)
		"sports":
			_sports(root, color, trim, sticker)
		"bicycle":
			_bicycle(root, color, trim, sticker)
		"scooter":
			_scooter(root, color, trim, sticker)
		"rickshaw":
			_rickshaw(root, color, trim, sticker)
		"motorbike":
			_motorbike(root, color, trim, sticker)
		"dingi":
			_boat(root, color, trim, sticker, "dingi")
		"painted":
			_boat(root, color, trim, sticker, "painted")
		"sail":
			_boat(root, color, trim, sticker, "sail")
		"fishing":
			_boat(root, color, trim, sticker, "fishing")
		_:
			_jeep(root, color, trim, sticker)
	return root


# =============================================================================
# CARS
# =============================================================================

## A small open jeep, like a toy: big wheels, roll bar, spare wheel behind.
static func _jeep(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(1.30, 0.46, 2.15), 0.16), _paint(color), Vector3(0, 0.62, 0.0))
	_part(root, _rbox(Vector3(1.22, 0.22, 0.78), 0.10), _paint(color), Vector3(0, 0.90, -0.66))
	_part(root, _rbox(Vector3(1.36, 0.16, 0.34), 0.07), _mat("dark", DARK), Vector3(0, 0.50, -1.12))
	_part(root, _rbox(Vector3(1.36, 0.16, 0.30), 0.07), _mat("dark", DARK), Vector3(0, 0.50, 1.10))
	# Grille slots and two round head lights.
	for i in 4:
		_part(root, _rbox(Vector3(0.07, 0.18, 0.04), 0.02), _mat("dark", DARK), Vector3(-0.18 + 0.12 * i, 0.74, -1.08))
	_head_lights(root, 0.44, 0.78, -1.06, 0.10)
	_tail_lights(root, 0.52, 0.74, 1.08)
	# Windscreen in a dark frame.
	var screen := Node3D.new()
	screen.position = Vector3(0, 1.0, -0.36)
	screen.rotation.x = deg_to_rad(-14)
	root.add_child(screen)
	_part(screen, _rbox(Vector3(1.18, 0.06, 0.06), 0.025), _mat("dark", DARK), Vector3(0, 0.36, 0))
	for x in [-0.57, 0.57]:
		_part(screen, _rbox(Vector3(0.06, 0.42, 0.06), 0.025), _mat("dark", DARK), Vector3(x, 0.17, 0))
	_part(screen, _box(Vector3(1.1, 0.34, 0.02)), _glass(), Vector3(0, 0.17, 0))
	# Roll bar behind the seat.
	for x in [-0.56, 0.56]:
		_part(root, _rbox(Vector3(0.08, 0.62, 0.08), 0.035), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(x, 1.12, 0.52))
	_part(root, _rbox(Vector3(1.20, 0.08, 0.08), 0.035), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0, 1.42, 0.52))
	_seat(root, Vector3(0, 0.84, 0.18), 0.62)
	_steering_wheel(root, Vector3(0, 1.02, -0.26))
	# Spare wheel on the back: the child sees it all the time.
	var spare := _wheel(0.30, 0.18, trim, color)
	spare.rotation = Vector3(0, PI * 0.5, 0)
	spare.position = Vector3(0, 0.78, 1.22)
	root.add_child(spare)
	_four_wheels(root, 0.66, -0.70, 0.66, 0.38, 0.30, trim, color)
	_fenders(root, 0.66, [-0.70, 0.66], 0.42, color.darkened(0.15))
	_sticker(root, sticker, Vector3(0.66, 0.66, 0.15), color)
	root.set_meta("seat", Vector3(0, 0.86, 0.14))
	root.set_meta("pose", "drive")


## A round, friendly little car with an open top.
static func _mini(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(1.22, 0.56, 1.92), 0.26), _paint(color), Vector3(0, 0.58, 0.0))
	_part(root, _rbox(Vector3(1.10, 0.20, 0.66), 0.14), _paint(color), Vector3(0, 0.86, -0.56))
	_part(root, _rbox(Vector3(1.10, 0.18, 0.42), 0.12), _paint(color), Vector3(0, 0.86, 0.70))
	# A cream stripe all around.
	_part(root, _rbox(Vector3(1.25, 0.08, 1.95), 0.05), _mat("cream", Color("F6EBD2")), Vector3(0, 0.66, 0.0))
	_head_lights(root, 0.38, 0.78, -0.92, 0.12)
	_tail_lights(root, 0.44, 0.74, 0.97)
	_part(root, _rbox(Vector3(1.28, 0.14, 0.22), 0.07), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0, 0.40, -1.00))
	_part(root, _rbox(Vector3(1.28, 0.14, 0.20), 0.07), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0, 0.40, 1.00))
	var screen := Node3D.new()
	screen.position = Vector3(0, 0.98, -0.26)
	screen.rotation.x = deg_to_rad(-24)
	root.add_child(screen)
	_part(screen, _rbox(Vector3(1.04, 0.36, 0.05), 0.08), _glass(), Vector3(0, 0.16, 0))
	_seat(root, Vector3(0, 0.80, 0.22), 0.56)
	_steering_wheel(root, Vector3(0, 1.00, -0.18))
	_four_wheels(root, 0.58, -0.62, 0.62, 0.32, 0.26, trim, color)
	_sticker(root, sticker, Vector3(0.62, 0.62, 0.1), color)
	root.set_meta("seat", Vector3(0, 0.82, 0.18))
	root.set_meta("pose", "drive")


## A green CNG auto-rickshaw: one wheel in front, two behind, a canopy and
## the side bars; the back is open so the driver can be seen.
static func _cng(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	var cage := _mat("cage", Color("2F3A2E"), 0.6)
	# Nose and floor.
	_part(root, _rbox(Vector3(0.62, 0.70, 0.55), 0.18), _paint(color), Vector3(0, 0.72, -0.95))
	_part(root, _rbox(Vector3(1.24, 0.22, 2.0), 0.08), _paint(color), Vector3(0, 0.42, 0.05))
	_part(root, _rbox(Vector3(1.24, 0.40, 0.70), 0.12), _paint(color), Vector3(0, 0.62, 0.78))
	# Canopy roof on posts.
	_part(root, _rbox(Vector3(1.30, 0.12, 2.0), 0.06), _paint(color.darkened(0.12)), Vector3(0, 1.82, 0.05))
	for x in [-0.58, 0.58]:
		for z in [-0.80, 1.00]:
			_part(root, _rbox(Vector3(0.06, 1.28, 0.06), 0.02), cage, Vector3(x, 1.18, z))
		# Side bars, like the iron grill of a real CNG.
		for i in 3:
			_part(root, _rbox(Vector3(0.04, 0.04, 1.6), 0.015), cage, Vector3(x, 0.95 + 0.25 * i, 0.10))
	_head_lights(root, 0.0, 0.92, -1.22, 0.11, true)
	_tail_lights(root, 0.52, 0.66, 1.14)
	_seat(root, Vector3(0, 0.74, -0.32), 0.52)
	_seat(root, Vector3(0, 0.74, 0.62), 1.0)
	# Handlebar.
	_part(root, _cyl(0.025, 0.80), _mat("dark", DARK), Vector3(0, 1.10, -0.62), Vector3(0, 0, PI * 0.5))
	var front := _wheel(0.30, 0.18, trim, color)
	front.position = Vector3(0, 0.30, -1.02)
	root.add_child(front)
	_add_wheel(root, front, true)
	for x in [-0.58, 0.58]:
		var back := _wheel(0.30, 0.20, trim, color)
		back.position = Vector3(x, 0.30, 0.72)
		root.add_child(back)
		_add_wheel(root, back, false)
	_sticker(root, sticker, Vector3(0.63, 0.62, 0.80), color)
	root.set_meta("seat", Vector3(0, 0.78, -0.36))
	root.set_meta("pose", "scooter")


## A small pickup: cab in front with clear windows, an open bed with sacks
## and green guavas.
static func _pickup(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(1.32, 0.42, 2.5), 0.12), _paint(color), Vector3(0, 0.60, 0.05))
	_part(root, _rbox(Vector3(1.22, 0.22, 0.70), 0.10), _paint(color), Vector3(0, 0.88, -0.86))
	# Cab with clear back and side windows.
	_part(root, _rbox(Vector3(1.26, 0.10, 0.90), 0.05), _paint(color), Vector3(0, 1.58, -0.18))
	for x in [-0.60, 0.60]:
		for z in [-0.60, 0.24]:
			_part(root, _rbox(Vector3(0.07, 0.72, 0.07), 0.03), _paint(color), Vector3(x, 1.20, z))
	_part(root, _box(Vector3(1.16, 0.6, 0.02)), _glass(), Vector3(0, 1.22, 0.26))
	var screen := Node3D.new()
	screen.position = Vector3(0, 1.22, -0.62)
	screen.rotation.x = deg_to_rad(-18)
	root.add_child(screen)
	_part(screen, _box(Vector3(1.16, 0.62, 0.02)), _glass(), Vector3.ZERO)
	# Bed walls and its load.
	for x in [-0.62, 0.62]:
		_part(root, _rbox(Vector3(0.08, 0.32, 1.10), 0.03), _paint(color), Vector3(x, 0.96, 0.72))
	_part(root, _rbox(Vector3(1.32, 0.34, 0.08), 0.03), _paint(color), Vector3(0, 0.96, 1.28))
	_part(root, _rbox(Vector3(0.50, 0.34, 0.42), 0.14), _mat("jute", Color("C8A86A"), 0.95), Vector3(-0.26, 1.00, 0.62))
	_part(root, _rbox(Vector3(0.46, 0.30, 0.40), 0.13), _mat("jute", Color("C8A86A"), 0.95), Vector3(0.28, 0.98, 0.98))
	for i in 7:
		_part(root, _sphere(0.10), _mat("guava", Color("8CC152"), 0.6), Vector3(randf_range(-0.05, 0.5), 0.92 + randf() * 0.08, randf_range(0.5, 0.8)))
	_head_lights(root, 0.46, 0.80, -1.18, 0.10)
	_tail_lights(root, 0.56, 0.82, 1.32)
	_seat(root, Vector3(0, 0.86, -0.10), 0.62)
	_steering_wheel(root, Vector3(0, 1.06, -0.52))
	_four_wheels(root, 0.66, -0.80, 0.80, 0.36, 0.28, trim, color)
	_fenders(root, 0.66, [-0.80, 0.80], 0.40, color.darkened(0.15))
	_sticker(root, sticker, Vector3(0.67, 0.64, -0.20), color)
	root.set_meta("seat", Vector3(0, 0.88, -0.14))
	root.set_meta("pose", "drive")


## A low open sports car with a spoiler.
static func _sports(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(1.34, 0.38, 2.30), 0.18), _paint(color), Vector3(0, 0.48, 0.0))
	_part(root, _rbox(Vector3(1.24, 0.16, 0.90), 0.10), _paint(color), Vector3(0, 0.66, -0.66))
	_part(root, _rbox(Vector3(0.22, 0.06, 2.0), 0.03), _mat("white", Color("F7F4EC")), Vector3(-0.22, 0.75, -0.1))
	_part(root, _rbox(Vector3(0.22, 0.06, 2.0), 0.03), _mat("white", Color("F7F4EC")), Vector3(0.22, 0.75, -0.1))
	var screen := Node3D.new()
	screen.position = Vector3(0, 0.80, -0.22)
	screen.rotation.x = deg_to_rad(-34)
	root.add_child(screen)
	_part(screen, _rbox(Vector3(1.10, 0.30, 0.05), 0.08), _glass(), Vector3(0, 0.13, 0))
	# Spoiler.
	_part(root, _rbox(Vector3(1.30, 0.06, 0.30), 0.03), _mat("dark", DARK), Vector3(0, 0.98, 1.02))
	for x in [-0.45, 0.45]:
		_part(root, _rbox(Vector3(0.06, 0.28, 0.10), 0.02), _mat("dark", DARK), Vector3(x, 0.82, 1.02))
	_head_lights(root, 0.42, 0.58, -1.14, 0.09)
	_tail_lights(root, 0.50, 0.58, 1.16)
	_seat(root, Vector3(0, 0.66, 0.24), 0.60)
	_steering_wheel(root, Vector3(0, 0.88, -0.16))
	_four_wheels(root, 0.66, -0.74, 0.74, 0.32, 0.30, trim, color)
	_sticker(root, sticker, Vector3(0.68, 0.52, 0.12), color)
	root.set_meta("seat", Vector3(0, 0.70, 0.20))
	root.set_meta("pose", "drive")


# =============================================================================
# BIKES
# =============================================================================

## A bicycle with a front basket; the pedals turn with the speed.
static func _bicycle(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	var frame := _paint(color)
	var r := 0.36
	var back_hub := Vector3(0, r, 0.58)
	var front_hub := Vector3(0, r, -0.62)
	var crank := Vector3(0, 0.36, 0.02)
	var seat_top := Vector3(0, 0.96, 0.22)
	var head_top := Vector3(0, 1.02, -0.46)
	var head_low := Vector3(0, 0.78, -0.52)
	_tube(root, crank, seat_top, 0.035, frame)
	_tube(root, crank, head_low, 0.04, frame)
	_tube(root, seat_top + Vector3(0, -0.08, 0), head_top + Vector3(0, -0.08, 0), 0.035, frame)
	_tube(root, crank, back_hub, 0.028, frame)
	_tube(root, seat_top + Vector3(0, -0.08, 0), back_hub, 0.026, frame)
	_tube(root, head_top, front_hub, 0.03, _mat("chrome", Color("C9CCD2"), 0.35, 0.6))
	# Seat, handlebar, basket.
	_part(root, _rbox(Vector3(0.20, 0.08, 0.30), 0.04), _mat("seat", SEAT), seat_top + Vector3(0, 0.03, 0))
	var bars := Node3D.new()
	bars.position = head_top
	root.add_child(bars)
	_part(bars, _cyl(0.022, 0.62), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0, 0.06, 0.06), Vector3(0, 0, PI * 0.5))
	for x in [-0.31, 0.31]:
		_part(bars, _cyl(0.032, 0.12), _mat("dark", DARK), Vector3(x, 0.06, 0.06), Vector3(0, 0, PI * 0.5))
	_basket(bars, Vector3(0, -0.05, -0.22))
	(root.get_meta("steer") as Array).append(bars)
	_bike_wheels(root, r, front_hub, back_hub, trim, color, 0.05)
	_pedals(root, crank, color)
	_part(root, _rbox(Vector3(0.10, 0.05, 0.05), 0.02), _mat("tail", TAIL, 0.4, 0.0, true), Vector3(0, 0.82, 0.48))
	_sticker(root, sticker, Vector3(0.05, 0.70, -0.10), color, 0.5)
	root.set_meta("seat", Vector3(0, 1.0, 0.22))
	root.set_meta("pose", "pedal")


## A round, Vespa-like scooter: the front shield hides the knees.
static func _scooter(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(0.46, 0.10, 0.90), 0.05), _mat("dark", DARK), Vector3(0, 0.36, -0.04))
	_part(root, _rbox(Vector3(0.56, 0.86, 0.18), 0.10), _paint(color), Vector3(0, 0.78, -0.52))
	_part(root, _rbox(Vector3(0.60, 0.46, 0.78), 0.22), _paint(color), Vector3(0, 0.56, 0.50))
	_part(root, _rbox(Vector3(0.40, 0.12, 0.62), 0.06), _mat("seat", SEAT), Vector3(0, 0.84, 0.36))
	var bars := Node3D.new()
	bars.position = Vector3(0, 1.20, -0.56)
	root.add_child(bars)
	_part(bars, _rbox(Vector3(0.66, 0.08, 0.10), 0.04), _paint(color), Vector3.ZERO)
	_part(bars, _sphere(0.09), _mat("lamp", LIGHT, 0.3, 0.0, true), Vector3(0, 0.0, -0.08))
	(root.get_meta("steer") as Array).append(bars)
	_part(root, _rbox(Vector3(0.32, 0.18, 0.40), 0.10), _paint(color), Vector3(0, 0.40, -0.70))
	_bike_wheels(root, 0.26, Vector3(0, 0.26, -0.68), Vector3(0, 0.26, 0.58), trim, color, 0.12)
	_part(root, _rbox(Vector3(0.16, 0.06, 0.04), 0.02), _mat("tail", TAIL, 0.4, 0.0, true), Vector3(0, 0.66, 0.90))
	_sticker(root, sticker, Vector3(0.30, 0.58, 0.48), color, 0.6)
	root.set_meta("seat", Vector3(0, 0.88, 0.30))
	root.set_meta("pose", "scooter")


## A Bangladeshi cycle rickshaw: the child pedals in front, the painted
## passenger seat with its folded hood rides behind.
static func _rickshaw(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	var frame := _mat("rick_frame", Color("3B6E8F"), 0.5, 0.2)
	var front_hub := Vector3(0, 0.34, -1.10)
	var crank := Vector3(0, 0.36, -0.45)
	var seat_top := Vector3(0, 0.98, -0.30)
	var head_top := Vector3(0, 1.04, -0.92)
	_tube(root, crank, seat_top, 0.035, frame)
	_tube(root, crank, head_top + Vector3(0, -0.2, 0), 0.04, frame)
	_tube(root, seat_top + Vector3(0, -0.1, 0), head_top + Vector3(0, -0.1, 0), 0.035, frame)
	_tube(root, head_top, front_hub, 0.03, frame)
	_tube(root, crank, Vector3(0, 0.36, 0.30), 0.04, frame)
	_part(root, _rbox(Vector3(0.20, 0.08, 0.30), 0.04), _mat("seat", SEAT), seat_top + Vector3(0, 0.03, 0))
	var bars := Node3D.new()
	bars.position = head_top
	root.add_child(bars)
	_part(bars, _cyl(0.022, 0.62), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0, 0.06, 0.06), Vector3(0, 0, PI * 0.5))
	(root.get_meta("steer") as Array).append(bars)
	var front := _wheel(0.34, 0.05, trim, color, true)
	front.position = front_hub
	root.add_child(front)
	_add_wheel(root, front, false)
	# The passenger part behind: axle, two wheels, a painted box seat,
	# a folded hood with colourful bands and the tin back plate.
	_part(root, _rbox(Vector3(1.22, 0.10, 0.10), 0.04), frame, Vector3(0, 0.36, 0.50))
	for x in [-0.56, 0.56]:
		var back := _wheel(0.36, 0.05, trim, color, true)
		back.position = Vector3(x, 0.36, 0.50)
		root.add_child(back)
		_add_wheel(root, back, false)
	_part(root, _rbox(Vector3(0.96, 0.32, 0.62), 0.08), _paint(color), Vector3(0, 0.66, 0.52))
	_part(root, _rbox(Vector3(0.92, 0.14, 0.58), 0.06), _mat("rick_cushion", Color("C23B5A"), 0.8), Vector3(0, 0.88, 0.52))
	_part(root, _rbox(Vector3(0.92, 0.46, 0.10), 0.05), _mat("rick_cushion", Color("C23B5A"), 0.8), Vector3(0, 1.10, 0.84))
	var hood_colors: Array[Color] = [Color("F2B632"), Color("D94B3D"), Color("2E86AB"), Color("4C9A3F")]
	var hood := Node3D.new()
	hood.position = Vector3(0, 0.98, 0.92)
	hood.rotation.x = deg_to_rad(38)
	root.add_child(hood)
	for i in 4:
		_arc(hood, Vector3(0, 0, -0.10 * i), 0.50 - 0.02 * i, 0.0, PI, 9, Vector3(0.20, 0.07, 0.10), _mat("hood_%d" % i, hood_colors[i], 0.7))
	# The painted tin plate on the back, the pride of every rickshaw.
	_part(root, _rbox(Vector3(0.70, 0.30, 0.03), 0.04), _mat("plate", Color("F6EBD2")), Vector3(0, 0.62, 0.86))
	for i in 3:
		_part(root, _sphere(0.05), _mat("plate_dot_%d" % i, hood_colors[i]), Vector3(-0.2 + 0.2 * i, 0.62, 0.88))
	_pedals(root, crank, color)
	_sticker(root, sticker, Vector3(0.49, 0.66, 0.52), color, 0.6)
	root.set_meta("seat", Vector3(0, 1.02, -0.30))
	root.set_meta("pose", "pedal")


## A small motorbike: tank, seat, engine and exhaust.
static func _motorbike(root: Node3D, color: Color, trim: int, sticker: String) -> void:
	_part(root, _rbox(Vector3(0.36, 0.26, 0.58), 0.12), _paint(color), Vector3(0, 0.86, -0.22))
	_part(root, _rbox(Vector3(0.32, 0.10, 0.62), 0.05), _mat("seat", Color("2A2A2E")), Vector3(0, 0.88, 0.30))
	_part(root, _rbox(Vector3(0.30, 0.30, 0.42), 0.08), _mat("engine", Color("6C6F78"), 0.5, 0.5), Vector3(0, 0.50, 0.0))
	_part(root, _rbox(Vector3(0.24, 0.14, 0.40), 0.07), _paint(color), Vector3(0, 0.70, 0.62))
	_part(root, _cyl(0.05, 0.62), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(0.20, 0.42, 0.40), Vector3(PI * 0.5 - 0.15, 0, 0))
	_tube(root, Vector3(0, 1.08, -0.58), Vector3(0, 0.34, -0.74), 0.035, _mat("chrome", Color("C9CCD2"), 0.35, 0.6))
	var bars := Node3D.new()
	bars.position = Vector3(0, 1.10, -0.56)
	root.add_child(bars)
	_part(bars, _cyl(0.022, 0.66), _mat("dark", DARK), Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	_part(bars, _sphere(0.10), _mat("lamp", LIGHT, 0.3, 0.0, true), Vector3(0, -0.08, -0.10))
	(root.get_meta("steer") as Array).append(bars)
	_bike_wheels(root, 0.34, Vector3(0, 0.34, -0.74), Vector3(0, 0.34, 0.62), trim, color, 0.12)
	_part(root, _rbox(Vector3(0.14, 0.06, 0.04), 0.02), _mat("tail", TAIL, 0.4, 0.0, true), Vector3(0, 0.80, 0.84))
	_sticker(root, sticker, Vector3(0.19, 0.86, -0.22), color, 0.5)
	root.set_meta("seat", Vector3(0, 0.94, 0.22))
	root.set_meta("pose", "scooter")


# =============================================================================
# BOATS
# =============================================================================

## A Bangladeshi river boat: long hull with raised curved ends, painted
## bands and an eye on the bow; plus what each kind carries.
static func _boat(root: Node3D, color: Color, trim: int, sticker: String, kind: String) -> void:
	var length := 3.0
	var width := 1.0
	var bands: Array = []
	match kind:
		"dingi":
			length = 2.7
			width = 0.92
			bands = [[0.22, color], [0.0, WOOD]]
		"painted":
			length = 3.0
			bands = [[0.30, color], [0.22, Color("F6EBD2")], [0.14, Color("2E86AB") if color != Color("2E86AB") else Color("D94B3D")], [0.0, WOOD_DARK]]
		"sail":
			length = 3.2
			width = 1.04
			bands = [[0.28, color], [0.18, Color("F2B632")], [0.0, WOOD_DARK]]
		"fishing":
			length = 3.2
			width = 1.06
			bands = [[0.26, color], [0.0, Color("5A4632")]]
	var hull := MeshInstance3D.new()
	hull.mesh = _hull_mesh(kind, length, width, bands)
	hull.material_override = _mat("hull_vc", Color.WHITE, 0.7, 0.0, false, true)
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(hull)
	# Floor planks and a seat plank (পাটাতন).
	for i in 4:
		_part(root, _box(Vector3(width * 0.7, 0.03, 0.22)), _mat("plank", Color("B07A48")), Vector3(0, 0.02, -0.6 + 0.4 * i))
	_part(root, _box(Vector3(width * 0.84, 0.05, 0.26)), _mat("plank_dark", Color("8A5A34")), Vector3(0, 0.16, 0.18))
	# An eye on each side of the bow, as on many river boats.
	for s in [-1.0, 1.0]:
		var eye := _part(root, _sphere(0.07), _mat("eye_white", Color("F8F4E8")), Vector3(s * width * 0.22, 0.42, -length * 0.40))
		eye.scale = Vector3(0.4, 1.0, 1.4)
		var pupil := _part(root, _sphere(0.035), _mat("eye_black", Color("1E1E22")), Vector3(s * width * 0.235, 0.42, -length * 0.405))
		pupil.scale = Vector3(0.4, 1.0, 1.0)
	match kind:
		"sail":
			_sail(root, color, trim, length)
		"fishing":
			_chhoi(root, Vector3(0, 0.12, length * 0.24))
			# A rolled net and a fishing pole.
			_part(root, _rbox(Vector3(0.40, 0.18, 0.30), 0.09), _mat("net", Color("A89A7A"), 1.0), Vector3(0.18, 0.12, -0.66))
			_tube(root, Vector3(-0.30, 0.2, -0.4), Vector3(-0.62, 1.4, -1.6), 0.018, _mat("bamboo", BAMBOO))
		"painted":
			# Marigold garland on the bow post.
			for i in 6:
				_part(root, _sphere(0.06), _mat("marigold", Color("F2A31B")), Vector3(0, 0.78 + 0.06 * i, -length * 0.47 + 0.02 * i))
		"dingi":
			_part(root, _rbox(Vector3(0.36, 0.20, 0.28), 0.10), _mat("basket", Color("C9A35C"), 0.9), Vector3(0, 0.12, -0.70))
			for i in 5:
				_part(root, _sphere(0.08), _mat("guava", Color("8CC152"), 0.6), Vector3(randf_range(-0.1, 0.1), 0.25, -0.70 + randf_range(-0.08, 0.08)))
	_paddle(root, width)
	_sticker(root, sticker, Vector3(width * 0.47, 0.30, 0.6), color, 0.6, true)
	root.set_meta("seat", Vector3(0, 0.22, 0.18))
	root.set_meta("pose", "row")


## The hull: lofted cross sections along Z, sheer rising at both ends,
## coloured in horizontal bands (vertex colours).
static func _hull_mesh(kind: String, length: float, width: float, bands: Array) -> ArrayMesh:
	var key := "hull_%s_%.2f_%s" % [kind, length, str(bands)]
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stations := 36
	var around := 18
	var rings: Array = []
	for i in stations + 1:
		var t := -1.0 + 2.0 * float(i) / float(stations)
		var z := t * length * 0.5
		var taper := pow(maxf(0.0, 1.0 - pow(absf(t), 2.6)), 0.55)
		var half_w := width * 0.5 * taper + 0.012
		var top := 0.34 + 0.55 * pow(absf(t), 3.2)
		var bottom := -0.16 * (1.0 - t * t) + 0.18 * pow(absf(t), 3.0)
		var ring: Array = []
		for k in around + 1:
			var a := PI * float(k) / float(around)
			var x := -cos(a) * half_w
			var y := top - (top - bottom) * pow(sin(a), 0.6)
			ring.append(Vector3(x, y, z))
		rings.append(ring)
	for i in stations:
		for k in around:
			var a: Vector3 = rings[i][k]
			var b: Vector3 = rings[i + 1][k]
			var c: Vector3 = rings[i + 1][k + 1]
			var d: Vector3 = rings[i][k + 1]
			var tri1: Color = _band_color(bands, (a.y + b.y + c.y) / 3.0)
			var tri2: Color = _band_color(bands, (a.y + c.y + d.y) / 3.0)
			for v in [a, b, c]:
				st.set_color(tri1)
				st.add_vertex(v)
			for v in [a, c, d]:
				st.set_color(tri2)
				st.add_vertex(v)
	# A rim along the top edge.
	for i in stations:
		for side in [0, around]:
			var p: Vector3 = rings[i][side]
			var q: Vector3 = rings[i + 1][side]
			var up := Vector3(0, 0.05, 0)
			var col: Color = (bands[0][1] as Color).darkened(0.25)
			for v in [p, q, q + up, p, q + up, p + up]:
				st.set_color(col)
				st.add_vertex(v)
	st.generate_normals()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _band_color(bands: Array, y: float) -> Color:
	for band in bands:
		if y >= float(band[0]):
			return band[1]
	return bands[bands.size() - 1][1]


## A square sail on a bamboo mast, set a little to the side so it never
## hides the letter cards ahead.
static func _sail(root: Node3D, color: Color, trim: int, length: float) -> void:
	var mast_base := Vector3(0, 0.1, -length * 0.20)
	_tube(root, mast_base, mast_base + Vector3(0, 2.3, 0), 0.035, _mat("bamboo", BAMBOO))
	var sail_root := Node3D.new()
	sail_root.position = mast_base + Vector3(0, 0.9, 0)
	sail_root.rotation.y = deg_to_rad(62)
	root.add_child(sail_root)
	_tube(sail_root, Vector3(0, 1.34, 0), Vector3(1.05, 1.34, 0), 0.025, _mat("bamboo", BAMBOO))
	var sail := MeshInstance3D.new()
	sail.mesh = _sail_mesh(trim, color)
	sail.material_override = _mat("sail_vc", Color.WHITE, 0.9, 0.0, false, true, true)
	sail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sail_root.add_child(sail)
	root.set_meta("sail", sail_root)


static func _sail_mesh(trim: int, color: Color) -> ArrayMesh:
	var key := "sail_%d_%s" % [trim, color.to_html()]
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 6
	var rows := 6
	var patches: Array[Color] = [Color("F6EBD2"), color, Color("F2B632"), Color("E9DFC8"), Color("2E86AB"), Color("D94B3D")]
	for r in rows:
		for c in cols:
			var corners: Array = []
			for corner: Vector2 in [Vector2(c, r), Vector2(c + 1, r), Vector2(c + 1, r + 1), Vector2(c, r + 1)]:
				var u: float = corner.x / float(cols)
				var v: float = corner.y / float(rows)
				var billow := sin(u * PI) * sin(v * PI) * 0.16
				corners.append(Vector3(0.05 + u * 1.0, 1.30 - v * 1.25, billow))
			var col := Color("F6EBD2")
			match trim:
				1:
					col = color if r % 2 == 0 else Color("F6EBD2")
				2:
					col = patches[(r * 3 + c * 5 + r * c) % patches.size()]
			for idx in [0, 1, 2, 0, 2, 3]:
				st.set_color(col)
				st.add_vertex(corners[idx])
	st.generate_normals()
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


## The arched bamboo roof (ছই) of a country boat.
static func _chhoi(root: Node3D, at: Vector3) -> void:
	var holder := Node3D.new()
	holder.position = at + Vector3(0, 0.1, 0.35)
	root.add_child(holder)
	for i in 5:
		var arch := _part(holder, _torus(0.46, 0.035), _mat("chhoi", Color("B8894E"), 0.95), Vector3(0, 0, -0.30 + 0.15 * i), Vector3(PI * 0.5, 0, 0))
		arch.scale = Vector3(1.0, 1.0, 1.2)
	var mat := _mat("chhoi_mat", Color("A97B43"), 1.0)
	for i in 7:
		var a := PI * (0.12 + 0.76 * float(i) / 6.0)
		_part(holder, _box(Vector3(0.18, 0.03, 0.66)), mat, Vector3(-cos(a) * 0.46, sin(a) * 0.46 * 1.2, 0.0), Vector3(0, 0, -(a - PI * 0.5)))


## The paddle (বৈঠা) the child dips on either side.
static func _paddle(root: Node3D, width: float) -> void:
	var holder := Node3D.new()
	holder.name = "Paddle"
	holder.position = Vector3(0, 0.82, -0.02)
	root.add_child(holder)
	_tube(holder, Vector3(0, 0.28, 0), Vector3(0, -0.9, 0), 0.025, _mat("bamboo", BAMBOO))
	var blade := _part(holder, _rbox(Vector3(0.05, 0.42, 0.20), 0.02), _mat("paddle", Color("B07A48")), Vector3(0, -1.02, 0))
	blade.name = "Blade"
	root.set_meta("paddle", holder)
	root.set_meta("paddle_reach", width * 0.62)


# =============================================================================
# PARTS
# =============================================================================

static func _four_wheels(root: Node3D, x: float, z_front: float, z_back: float, radius: float, width: float, trim: int, color: Color) -> void:
	for z in [z_front, z_back]:
		for side in [-1.0, 1.0]:
			var wheel := _wheel(radius, width, trim, color)
			wheel.position = Vector3(side * x, radius, z)
			if side > 0:
				wheel.rotation.y = PI
			var steer: Node3D = null
			if z == z_front:
				steer = Node3D.new()
				steer.position = wheel.position
				wheel.position = Vector3.ZERO
				root.add_child(steer)
				steer.add_child(wheel)
				(root.get_meta("steer") as Array).append(steer)
			else:
				root.add_child(wheel)
			(root.get_meta("wheels") as Array).append(wheel)


static func _add_wheel(root: Node3D, wheel: Node3D, steer: bool) -> void:
	(root.get_meta("wheels") as Array).append(wheel)
	if steer:
		(root.get_meta("steer") as Array).append(wheel)


static func _bike_wheels(root: Node3D, radius: float, front: Vector3, back: Vector3, trim: int, color: Color, width: float) -> void:
	var front_holder := Node3D.new()
	front_holder.position = front
	root.add_child(front_holder)
	var fw := _wheel(radius, width, trim, color, width < 0.08)
	front_holder.add_child(fw)
	(root.get_meta("wheels") as Array).append(fw)
	(root.get_meta("steer") as Array).append(front_holder)
	var bw := _wheel(radius, width, trim, color, width < 0.08)
	bw.position = back
	root.add_child(bw)
	(root.get_meta("wheels") as Array).append(bw)


## A wheel that spins around its local X: tyre, a light rim and a trim on
## the hub (plain, a star or a flower). Thin wheels get spokes.
static func _wheel(radius: float, width: float, trim: int, color: Color, spokes: bool = false) -> Node3D:
	var wheel := Node3D.new()
	wheel.name = "Wheel"
	var tire_mesh: Mesh = _torus(radius - 0.03, 0.035) if spokes else _cyl(radius, width, 20)
	_part(wheel, tire_mesh, _mat("tire", TIRE, 0.9), Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	if spokes:
		for i in 8:
			var spoke := _part(wheel, _box(Vector3(0.012, radius * 1.9, 0.012)), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3.ZERO)
			spoke.rotation.x = PI * float(i) / 8.0
		_part(wheel, _cyl(0.05, 0.08), _paint(color), Vector3.ZERO, Vector3(0, 0, PI * 0.5))
		return wheel
	var rim := _part(wheel, _cyl(radius * 0.58, width + 0.02, 16), _mat("rim", RIM, 0.45, 0.2), Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	rim.name = "Rim"
	var face_x := width * 0.5 + 0.015
	for s in [-1.0, 1.0]:
		match trim:
			1:
				var star := _part(wheel, _star_mesh(radius * 0.42, radius * 0.18, 0.03), _paint(color), Vector3(s * face_x, 0, 0))
				star.name = "Trim"
			2:
				for i in 6:
					var a := TAU * float(i) / 6.0
					_part(wheel, _sphere(radius * 0.14), _paint(color), Vector3(s * face_x, sin(a) * radius * 0.30, cos(a) * radius * 0.30))
				_part(wheel, _sphere(radius * 0.14), _mat("hub_yellow", Color("F2B632")), Vector3(s * face_x, 0, 0))
			_:
				_part(wheel, _cyl(radius * 0.2, 0.03), _paint(color), Vector3(s * face_x, 0, 0), Vector3(0, 0, PI * 0.5))
				# Little bolts, so the turning can be seen.
				for i in 5:
					var a := TAU * float(i) / 5.0
					_part(wheel, _sphere(radius * 0.05), _mat("dark", DARK), Vector3(s * face_x, sin(a) * radius * 0.36, cos(a) * radius * 0.36))
	return wheel


## The garage's wheels on a premium model: a star or a flower over the hub.
static func _hub_trim(wheel: Node3D, radius: float, thin: bool, trim: int, color: Color) -> void:
	if trim <= 0:
		return
	var r := radius * (0.34 if thin else 0.52)
	var face_x := 0.052 if thin else 0.135
	for s: float in [-1.0, 1.0]:
		if trim == 1:
			_part(wheel, _star_mesh(r, r * 0.45, 0.02), _mat("hub_yellow", Color("F2B632")), Vector3(s * face_x, 0, 0))
			_part(wheel, _sphere(r * 0.24), _paint(color), Vector3(s * (face_x + 0.008), 0, 0))
			continue
		for i in 6:
			var a := TAU * float(i) / 6.0
			_part(wheel, _sphere(r * 0.34), _paint(color.lightened(0.25)), Vector3(s * face_x, sin(a) * r * 0.62, cos(a) * r * 0.62)).scale.x = 0.35
		_part(wheel, _sphere(r * 0.32), _mat("hub_yellow", Color("F2B632")), Vector3(s * face_x, 0, 0)).scale.x = 0.5


static func _fenders(root: Node3D, x: float, zs: Array, radius: float, color: Color) -> void:
	for z in zs:
		for side in [-1.0, 1.0]:
			_part(root, _rbox(Vector3(0.36, 0.10, radius * 2.3), 0.05), _paint(color), Vector3(side * x, radius * 2.0 + 0.06, float(z)))


## An arc of short rounded bars (a rickshaw hood, a boat roof) in the plane
## across the vehicle (X/Y), from angle a0 to a1.
static func _arc(parent: Node3D, center: Vector3, radius: float, a0: float, a1: float, count: int, bar: Vector3, material: Material) -> void:
	for i in count:
		var a := lerpf(a0, a1, (float(i) + 0.5) / float(count))
		var piece := _part(parent, _rbox(bar, minf(bar.x, bar.y) * 0.45), material, center + Vector3(-cos(a) * radius, sin(a) * radius, 0.0))
		piece.rotation.z = -(a - PI * 0.5)


static func _head_lights(root: Node3D, x: float, y: float, z: float, r: float, single: bool = false) -> void:
	var xs: Array = [0.0] if single else [-x, x]
	for lx in xs:
		var lamp := _part(root, _sphere(r), _mat("lamp", LIGHT, 0.3, 0.0, true), Vector3(lx, y, z))
		lamp.scale = Vector3(1.0, 1.0, 0.6)
		(root.get_meta("lights") as Array).append(lamp)


static func _tail_lights(root: Node3D, x: float, y: float, z: float) -> void:
	for lx in [-x, x]:
		_part(root, _rbox(Vector3(0.16, 0.10, 0.05), 0.03), _mat("tail", TAIL, 0.4, 0.0, true), Vector3(lx, y, z))


static func _seat(root: Node3D, at: Vector3, width: float) -> void:
	_part(root, _rbox(Vector3(width, 0.14, 0.44), 0.06), _mat("seat", SEAT, 0.8), at)
	_part(root, _rbox(Vector3(width, 0.42, 0.12), 0.06), _mat("seat", SEAT, 0.8), at + Vector3(0, 0.22, 0.20))


static func _steering_wheel(root: Node3D, at: Vector3) -> void:
	var holder := Node3D.new()
	holder.position = at
	holder.rotation.x = deg_to_rad(55)
	root.add_child(holder)
	_part(holder, _torus(0.16, 0.025), _mat("dark", DARK), Vector3.ZERO)
	_part(holder, _box(Vector3(0.30, 0.025, 0.03)), _mat("dark", DARK), Vector3.ZERO)
	root.set_meta("wheel_ring", holder)


static func _basket(parent: Node3D, at: Vector3) -> void:
	_part(parent, _rbox(Vector3(0.36, 0.22, 0.26), 0.05), _mat("basket", Color("C9A35C"), 0.9), at)
	for i in 4:
		_part(parent, _sphere(0.06), _mat("flower_%d" % i, [Color("F2A31B"), Color("E5484D"), Color("F6EBD2"), Color("F2A31B")][i]), at + Vector3(-0.1 + 0.07 * i, 0.12, randf_range(-0.05, 0.05)))


static func _pedals(root: Node3D, crank: Vector3, color: Color) -> void:
	var holder := Node3D.new()
	holder.position = crank
	root.add_child(holder)
	_part(holder, _cyl(0.10, 0.03), _paint(color), Vector3.ZERO, Vector3(0, 0, PI * 0.5))
	for s in [-1.0, 1.0]:
		var arm := _part(holder, _box(Vector3(0.025, 0.30, 0.03)), _mat("chrome", Color("C9CCD2"), 0.35, 0.6), Vector3(s * 0.09, -0.11 * s, 0.0))
		arm.name = "Arm"
		_part(holder, _box(Vector3(0.10, 0.025, 0.06)), _mat("dark", DARK), Vector3(s * 0.15, -0.24 * s, 0.0))
	root.set_meta("pedals", holder)


## A tube between two points.
static func _tube(parent: Node3D, a: Vector3, b: Vector3, radius: float, material: Material) -> MeshInstance3D:
	var length := a.distance_to(b)
	var tube := MeshInstance3D.new()
	tube.mesh = _cyl(radius, 1.0, 10)
	tube.material_override = material
	tube.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(tube)
	var dir := (b - a).normalized()
	var basis := Basis()
	var up := Vector3.UP
	if absf(dir.dot(up)) < 0.999:
		var axis := up.cross(dir).normalized()
		basis = Basis(axis, up.angle_to(dir))
	elif dir.y < 0.0:
		basis = Basis(Vector3.RIGHT, PI)
	tube.transform = Transform3D(basis.scaled(Vector3(1, length, 1)), (a + b) * 0.5)
	return tube


## A sticker on the right side (and the left): a star, a moon, a flower or
## the letter alif.
static func _sticker(root: Node3D, sticker: String, at: Vector3, body: Color, scale: float = 1.0, boat: bool = false) -> void:
	if sticker == "none" or sticker.is_empty():
		return
	var ink := Color("F6EBD2") if body.get_luminance() < 0.6 else Color("C23B2F")
	for s in [-1.0, 1.0]:
		var pos := Vector3(at.x * s, at.y, at.z)
		var yaw := PI * 0.5 if s > 0 else -PI * 0.5
		if sticker == "alif":
			var label := Label3D.new()
			label.text = "ا"
			if UITheme and UITheme.font_arabic:
				label.font = UITheme.font_arabic
			label.font_size = 96
			label.pixel_size = 0.004 * scale
			label.modulate = ink
			label.outline_size = 0
			label.double_sided = false
			label.position = pos + Vector3(0.012 * s, 0, 0)
			label.rotation.y = yaw
			root.add_child(label)
			continue
		var mesh: Mesh
		match sticker:
			"star":
				mesh = _star_mesh(0.16 * scale, 0.07 * scale, 0.012)
			"moon":
				mesh = _moon_mesh(0.15 * scale, 0.012)
			_:
				mesh = _flower_mesh(0.15 * scale, 0.012)
		var part := _part(root, mesh, _mat("ink_%s" % ink.to_html(), ink, 0.6), pos + Vector3(0.008 * s, 0, 0))
		# (These flat shapes look along X already; the letter does not.)
		part.rotation.y = 0.0 if s > 0 else PI
		if boat:
			part.rotation.z = 0.0


# =============================================================================
# KENNEY MODELS (if the user adds them)
# =============================================================================

## Extreme Adventure's cars: a Kenney Car Kit model (info "car_kit") when
## Extreme is being played or info asks for it ("premium": true).
static func _try_car_kit(root: Node3D, info: Dictionary) -> bool:
	var model := str(info.get("car_kit", ""))
	if model.is_empty():
		return false
	var wanted: bool = bool(info.get("premium", false))
	if not wanted:
		return false
	var path := CAR_KIT_DIR + model + ".glb"
	if not ResourceLoader.exists(path):
		return false
	var scene := load(path) as PackedScene
	if scene == null:
		return false
	var body := scene.instantiate() as Node3D
	# The Car Kit's cars face +Z; ours face -Z.
	body.rotation.y = PI
	root.add_child(body)
	_collect_kenney_wheels(root, body)
	var paint: Variant = info.get("color", null)
	var keep_colour: bool = bool(info.get("own_colour", false)) or paint == null
	var hue: float = float(CAR_KIT_PAINT_HUE.get(model, -1.0))
	var material := _car_kit_material(paint if not keep_colour else Color.WHITE, -1.0 if keep_colour else hue)
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		mi.material_override = material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Where the lamps are: front corners, a third of the way up.
	var box := AABB(Vector3(-0.75, 0.0, -1.35), Vector3(1.5, 1.3, 2.7))
	for mi: Node in body.find_children("body", "MeshInstance3D", true, false):
		var b: AABB = (mi as MeshInstance3D).mesh.get_aabb()
		box = AABB(Vector3(-b.end.x, b.position.y, -b.end.z), b.size)
		break
	for x: float in [box.position.x + box.size.x * 0.2, box.end.x - box.size.x * 0.2]:
		var lamp := Node3D.new()
		lamp.name = "Lamp"
		lamp.position = Vector3(x, box.position.y + box.size.y * 0.33, box.position.z + 0.02)
		root.add_child(lamp)
		(root.get_meta("lights") as Array).append(lamp)
	root.set_meta("seat", Vector3(-0.3, 0.45, 0.0))
	root.set_meta("pose", "drive")
	root.set_meta("closed", true)
	root.set_meta("kenney", path)
	return true


const CAR_KIT_SHADER := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D colormap : source_color, filter_linear_mipmap;
uniform vec3 paint : source_color = vec3(1.0);
// Hue of the model's own paint in the colour map (-1: keep its colours).
uniform float paint_hue = -1.0;
vec3 rgb2hsv(vec3 c) {
	vec4 K = vec4(0.0, -1.0 / 3.0, 2.0 / 3.0, -1.0);
	vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
	vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
	float d = q.x - min(q.w, q.y);
	return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + 1e-10)), d / (q.x + 1e-10), q.x);
}
void fragment() {
	vec3 c = texture(colormap, UV).rgb;
	float rough = 0.55;
	float spec = 0.4;
	float clear = 0.0;
	vec3 hsv = rgb2hsv(c);
	if (paint_hue >= 0.0) {
		float dh = abs(hsv.x - paint_hue);
		dh = min(dh, 1.0 - dh);
		float is_paint = (1.0 - smoothstep(0.06, 0.09, dh)) * smoothstep(0.28, 0.42, hsv.y);
		vec3 painted = paint * clamp(hsv.z / 0.88, 0.45, 1.15);
		c = mix(c, painted, is_paint);
		clear = is_paint;
	} else {
		clear = smoothstep(0.35, 0.5, hsv.y) * step(0.5, hsv.z);
	}
	// Glossy car paint, shinier glass (pale blue), matte tyres.
	float glass = smoothstep(0.75, 0.9, hsv.z) * (1.0 - smoothstep(0.1, 0.3, hsv.y)) * step(c.r, c.b);
	rough = mix(rough, 0.22, clear);
	rough = mix(rough, 0.06, glass);
	rough = mix(rough, 0.85, 1.0 - smoothstep(0.15, 0.3, hsv.z));
	spec = mix(spec, 0.7, max(clear, glass));
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = spec;
	RIM = 0.25 * clear;
	RIM_TINT = 0.5;
}
"""


static func _car_kit_material(paint: Color, hue: float) -> ShaderMaterial:
	var key := "carkit_%s_%.3f" % [paint.to_html(), hue]
	if _materials.has(key):
		return _materials[key]
	if not _materials.has("carkit_shader"):
		var shader := Shader.new()
		shader.code = CAR_KIT_SHADER
		_materials["carkit_shader"] = shader
	var m := ShaderMaterial.new()
	m.shader = _materials["carkit_shader"]
	m.set_shader_parameter("colormap", load(CAR_KIT_DIR + "Textures/colormap.png"))
	m.set_shader_parameter("paint", paint)
	m.set_shader_parameter("paint_hue", hue)
	_materials[key] = m
	return m


static func _try_kenney(root: Node3D, info: Dictionary) -> bool:
	var model := str(info.get("kenney", ""))
	if model.is_empty():
		return false
	var boat_mode: bool = str(info.get("mode", "")) == "boat"
	var dir: String = KENNEY_BOAT_DIR if boat_mode else KENNEY_CAR_DIR
	# The art kit's cars (tools/blender/bake_kit.py: rounded edges, open
	# tops, a "Paint" surface for the garage colour) come first.
	var paths: Array[String] = []
	if not boat_mode:
		paths.append(KIT_CAR_DIR + "toy_" + model + ".glb")
	for sub in ["", "Models/GLB format/", "Models/GLTF format/"]:
		for ext in [".glb", ".gltf"]:
			paths.append(dir + sub + model + ext)
	for path: String in paths:
		if not ResourceLoader.exists(path):
			continue
		var scene := load(path) as PackedScene
		if scene == null:
			continue
		var body := scene.instantiate() as Node3D
		var kit: bool = path.begins_with(KIT_CAR_DIR)
		# Kenney Car Kit cars face +Z: turn them to face -Z like ours. The
		# Toy Car Kit already faces -Z.
		if not kit:
			body.rotation.y = PI
		root.add_child(body)
		_collect_kenney_wheels(root, body)
		if kit:
			_paint_kit_car(body, info.get("color", Color("D94B3D")))
		var seat: Dictionary = KIT_SEATS.get(model, {"seat": Vector3(0, 0.55, 0.1)})
		root.set_meta("seat", Vector3(0, 0.25, 0.1) if boat_mode else seat["seat"])
		root.set_meta("pose", "row" if boat_mode else "drive")
		root.set_meta("kenney", path)
		if kit:
			_add_kit_lights(root, model)
		if boat_mode:
			_paddle(root, 0.9)
		return true
	return false


## Seat for the rider in each art-kit toy car (Kenney Toy Car Kit, x3).
const KIT_SEATS: Dictionary = {
	"suv": {"seat": Vector3(0, 0.62, 0.30), "front": -1.28, "lamp_y": 0.75},
	"speedster": {"seat": Vector3(0, 0.40, 0.45), "front": -1.30, "lamp_y": 0.55},
	"truck": {"seat": Vector3(0, 0.70, 0.55), "front": -1.25, "lamp_y": 0.80},
	"racer": {"seat": Vector3(0, 0.45, 0.25), "front": -1.30, "lamp_y": 0.55},
	"vintage-racer": {"seat": Vector3(0, 0.45, 0.30), "front": -1.30, "lamp_y": 0.50},
}


## Glossy toy paint on the "Paint" surface, the baked colours elsewhere.
static func _paint_kit_car(body: Node, color: Color) -> void:
	for node: Node in body.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var surface_name: String = ""
			var src: Material = mi.mesh.surface_get_material(s)
			if src != null:
				surface_name = src.resource_name
			mi.set_surface_override_material(s, _kit_paint(color) if surface_name == "Paint" else _kit_base(str(mi.name).begins_with("wheel")))
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


static func _kit_paint(color: Color) -> StandardMaterial3D:
	var key: String = "kit_paint_" + color.to_html()
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.32
	m.metallic_specular = 0.7
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.4
	_materials[key] = m
	return m


static func _kit_base(wheel: bool) -> StandardMaterial3D:
	var key: String = "kit_base_wheel" if wheel else "kit_base"
	if _materials.has(key):
		return _materials[key]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.roughness = 0.75 if wheel else 0.45
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_materials[key] = m
	return m


## Small glowing headlights on the front corners of an art-kit car.
static func _add_kit_lights(root: Node3D, model: String) -> void:
	var info: Dictionary = KIT_SEATS.get(model, {})
	var front: float = float(info.get("front", -1.3))
	var lamp_y: float = float(info.get("lamp_y", 0.62))
	for x: float in [-0.40, 0.40]:
		var lamp := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.07
		mesh.height = 0.1
		lamp.mesh = mesh
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(1.0, 0.96, 0.8)
		m.emission_enabled = true
		m.emission = Color(1.0, 0.93, 0.7)
		m.emission_energy_multiplier = 1.4
		lamp.material_override = m
		lamp.position = Vector3(x, lamp_y, front)
		root.add_child(lamp)
		(root.get_meta("lights") as Array).append(lamp)


static func _collect_kenney_wheels(root: Node3D, node: Node) -> void:
	for child in node.get_children():
		if child is Node3D and str(child.name).to_lower().begins_with("wheel"):
			(root.get_meta("wheels") as Array).append(child)
			var wheel_name: String = str(child.name).to_lower()
			if wheel_name.contains("front") or wheel_name.ends_with("-fl") or wheel_name.ends_with("-fr"):
				(root.get_meta("steer") as Array).append(child)
		_collect_kenney_wheels(root, child)


# =============================================================================
# MESHES AND MATERIALS (cached)
# =============================================================================

static func _part(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = pos
	part.rotation = rot
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part


## A box with rounded edges and corners (a subdivided cube pushed out to a
## rounded shape), so bodies look soft and toy-like.
static func _rbox(size: Vector3, radius: float) -> ArrayMesh:
	var key := "rbox_%s_%.3f" % [str(size), radius]
	if _meshes.has(key):
		return _meshes[key]
	var half := size * 0.5
	radius = minf(radius, minf(half.x, minf(half.y, half.z)) - 0.001)
	var inner := half - Vector3.ONE * radius
	var n := 6
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
		[Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)],
		[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
		[Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)],
	]
	for face in faces:
		var normal: Vector3 = face[0]
		var u: Vector3 = face[1]
		var v: Vector3 = face[2]
		var grid: Array = []
		for i in n + 1:
			var row: Array = []
			for j in n + 1:
				var p: Vector3 = normal + u * (-1.0 + 2.0 * i / n) + v * (-1.0 + 2.0 * j / n)
				var full := p * half
				var core := Vector3(clampf(full.x, -inner.x, inner.x), clampf(full.y, -inner.y, inner.y), clampf(full.z, -inner.z, inner.z))
				var dir := full - core
				var nrm := dir.normalized() if dir.length() > 0.00001 else normal
				row.append([core + nrm * radius, nrm])
			grid.append(row)
		for i in n:
			for j in n:
				var quad := [grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]]
				for idx in [0, 2, 1, 0, 3, 2]:
					st.set_normal(quad[idx][1])
					st.add_vertex(quad[idx][0])
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _box(size: Vector3) -> BoxMesh:
	var key := "box_%s" % str(size)
	if not _meshes.has(key):
		var mesh := BoxMesh.new()
		mesh.size = size
		_meshes[key] = mesh
	return _meshes[key]


static func _cyl(radius: float, height: float, segments: int = 14) -> CylinderMesh:
	var key := "cyl_%.3f_%.3f_%d" % [radius, height, segments]
	if not _meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.top_radius = radius
		mesh.bottom_radius = radius
		mesh.height = height
		mesh.radial_segments = segments
		mesh.rings = 1
		_meshes[key] = mesh
	return _meshes[key]


static func _sphere(radius: float) -> SphereMesh:
	var key := "sph_%.3f" % radius
	if not _meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radius = radius
		mesh.height = radius * 2.0
		mesh.radial_segments = 14
		mesh.rings = 8
		_meshes[key] = mesh
	return _meshes[key]


static func _torus(radius: float, thickness: float) -> TorusMesh:
	var key := "tor_%.3f_%.3f" % [radius, thickness]
	if not _meshes.has(key):
		var mesh := TorusMesh.new()
		mesh.inner_radius = radius - thickness
		mesh.outer_radius = radius + thickness
		mesh.rings = 24
		mesh.ring_segments = 10
		_meshes[key] = mesh
	return _meshes[key]


## A flat shape extruded along +X... built in the YZ plane, facing +X.
static func _extrude(points: PackedVector2Array, depth: float, key: String) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(points)
	for i in range(0, tris.size(), 3):
		for k in [0, 1, 2]:
			var p := points[tris[i + k]]
			st.set_normal(Vector3(1, 0, 0))
			st.add_vertex(Vector3(depth * 0.5, p.y, p.x))
		for k in [2, 1, 0]:
			var p := points[tris[i + k]]
			st.set_normal(Vector3(-1, 0, 0))
			st.add_vertex(Vector3(-depth * 0.5, p.y, p.x))
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var nrm := Vector3(0, -(b.x - a.x), b.y - a.y).normalized()
		for v in [Vector3(depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, b.y, b.x),
				Vector3(depth * 0.5, a.y, a.x), Vector3(-depth * 0.5, b.y, b.x), Vector3(depth * 0.5, b.y, b.x)]:
			st.set_normal(nrm)
			st.add_vertex(v)
	var mesh := st.commit()
	_meshes[key] = mesh
	return mesh


static func _star_mesh(outer: float, inner: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 10:
		var r := outer if i % 2 == 0 else inner
		var a := PI * 0.5 + TAU * float(i) / 10.0
		points.append(Vector2(cos(a), sin(a)) * r)
	return _extrude(points, depth, "star_%.3f_%.3f" % [outer, inner])


static func _moon_mesh(radius: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 17:
		var a := -PI * 0.5 + PI * float(i) / 16.0
		points.append(Vector2(cos(a), sin(a)) * radius)
	for i in range(16, -1, -1):
		var a := -PI * 0.5 + PI * float(i) / 16.0
		points.append(Vector2(cos(a) * radius * 0.45, sin(a) * radius * 0.86))
	return _extrude(points, depth, "moon_%.3f" % radius)


static func _flower_mesh(radius: float, depth: float) -> ArrayMesh:
	var points := PackedVector2Array()
	for i in 40:
		var a := TAU * float(i) / 40.0
		var r := radius * (0.62 + 0.38 * absf(cos(a * 2.5)))
		points.append(Vector2(cos(a), sin(a)) * r)
	return _extrude(points, depth, "flower_%.3f" % radius)


static func _paint(color: Color) -> StandardMaterial3D:
	return _mat("paint_%s" % color.to_html(), color, 0.38, 0.05)


static func _glass() -> StandardMaterial3D:
	var key := "glass"
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = GLASS
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.05
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials[key] = mat
	return _materials[key]


static func _mat(key: String, color: Color, roughness: float = 0.7, metallic: float = 0.0, glow: bool = false, vertex_color: bool = false, two_sided: bool = false) -> StandardMaterial3D:
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = roughness
		mat.metallic = metallic
		if glow:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = 0.6
		if vertex_color:
			mat.vertex_color_use_as_albedo = true
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if two_sided:
			mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		_materials[key] = mat
	return _materials[key]
