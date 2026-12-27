extends Node3D
## PlaneRig - Extreme mode's aircraft (Quaternius Airplanes, CC0), flown in
## place of the hero: it banks into a lane change, pitches up or down into a
## height change, spins its propeller, shakes in turbulence and leaves white
## wing-tip trails. Lives under the player's PlayerModel; the player
## controller moves it between the three lanes and the three heights.
##
## The garage keeps the chosen aircraft and paint (save keys below). The
## models come white, so every surface is painted here by its material name.

const VehicleModel = preload("res://scripts/adventure/vehicle_model.gd")
const VehicleRig = preload("res://scripts/adventure/vehicle_rig.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
## The plane's three flying heights (the children's plane keeps the middle one).
const PLANE_ALTS: Array[float] = [1.5, 3.9, 6.3]
const PLANE_DIR := "res://assets/premium/vehicles/planes/quaternius_airplanes/"
## A plane with the child's head above it flies this much lower, so the head
## never comes before a letter card (tests/adventure_check measures it).
const SEATED_LOWER := 0.36
const KEY_PLANE := "extreme_plane"
const KEY_PAINT := "extreme_plane_color"

## yaw: turns the model's nose to -Z (forward). span: wingspan in metres.
## roles: material name -> paint role (body, accent, glass, prop).
const PLANES := {
	"small": {
		"name": "ছোট প্রপেলার", "file": "small_plane.glb", "yaw": PI, "span": 2.9,
		"line": "হালকা, চটপটে, প্রপেলার ঘোরে",
		"roles": {"Body": "body", "Bottom": "accent", "Windows": "glass", "Material.004": "prop"},
		"prop_node": "Cube_001",
	},
	"private": {
		"name": "জেট বিমান", "file": "private_plane.glb", "yaw": 0.0, "span": 3.0,
		"line": "দ্রুত ছোট জেট, মসৃণ টার্ন",
		"roles": {"Body": "body", "Windows": "glass", "Material.013": "accent"},
		"prop_node": "",
	},
	"commercial": {
		"name": "বড় যাত্রীবাহী", "file": "commercial_airplane.glb", "yaw": -PI * 0.5, "span": 3.2,
		"line": "বড় ডানা, চার ইঞ্জিনের গর্জন",
		"roles": {"Material.010": "body", "Material.011": "glass", "Material.013": "accent", "Material.026": "accent"},
		"prop_node": "",
	},
	# Phase 4: kitbashed in Blender from the small propeller plane.
	"seaplane": {
		"name": "সি-প্লেন", "file": "seaplane.glb", "yaw": PI, "span": 2.9,
		"line": "পানিতে নামার ভাসা, নদীর ওপর মানায়",
		"roles": {"Body": "body", "Bottom": "accent", "Windows": "glass", "Material.004": "prop",
			"Strut": "keep", "Float": "accent", "FloatBottom": "keep"},
		"prop_node": "Cube_001",
	},
	"biplane": {
		"name": "পুরনো দুই-ডানা", "file": "biplane.glb", "yaw": PI, "span": 2.6,
		"line": "দুই সারি ডানা, পুরনো দিনের ভিনটেজ",
		"roles": {"Body": "body", "Bottom": "accent", "Windows": "glass", "Material.004": "prop", "Strut": "keep"},
		"prop_node": "Cube_001",
	},
	"stunt": {
		"name": "কসরতের বিমান", "file": "stunt.glb", "yaw": PI, "span": 2.5,
		"line": "লেন বদলালেই ডিগবাজি, পেছনে রঙিন ধোঁয়া",
		"roles": {"Body": "body", "Bottom": "accent", "Windows": "glass", "Material.004": "prop"},
		"prop_node": "Cube_001", "stunt": true,
	},
}
const PLANE_ORDER: Array[String] = ["small", "private", "commercial", "seaplane", "biplane", "stunt"]

const PAINTS := {
	"sky": {"name": "আকাশি", "body": Color("F4F6FA"), "accent": Color("2F7BE0")},
	"sunset": {"name": "সূর্যাস্ত", "body": Color("FF8A3D"), "accent": Color("FFE3B0")},
	"forest": {"name": "বনসবুজ", "body": Color("2E9E5B"), "accent": Color("F5C842")},
	"night": {"name": "রাতের নীল", "body": Color("1F2E5C"), "accent": Color("F0B93A")},
	"rose": {"name": "গোলাপি", "body": Color("F06C9B"), "accent": Color("FFFFFF")},
}
const PAINT_ORDER: Array[String] = ["sky", "sunset", "forest", "night", "rose"]

var plane_id: String = "small"
var paint_id: String = "sky"
var model: Node3D
## The plane when the child sits in it (as in VehicleRig, for the riding clip).
var vehicle: Node3D
var _seated: Transform3D
var _hold: SkeletonModifier3D
var preview_speed: float = 2.5
var _player: Node3D
var _hero: Node3D
var _prop: Node3D
var _time: float = 0.0
var _trails: Array[CPUParticles3D] = []
var _shake: float = 0.0
var _crashed: bool = false
var _bird: bool = false
var _stunt: bool = false
var _flip: float = 0.0
var _last_target_x: float = 0.0


static func get_plane() -> String:
	var id := str(SaveManager.get_setting(KEY_PLANE, "small"))
	return id if PLANES.has(id) else "small"


static func set_plane(id: String) -> void:
	if PLANES.has(id):
		SaveManager.set_setting(KEY_PLANE, id)


static func get_paint() -> String:
	var id := str(SaveManager.get_setting(KEY_PAINT, "sky"))
	return id if PAINTS.has(id) else "sky"


static func set_paint(id: String) -> void:
	if PAINTS.has(id):
		SaveManager.set_setting(KEY_PAINT, id)


## A painted model of the aircraft, nose to -Z, centred, wingspan `span`.
static func build_model(id: String, paint: String) -> Node3D:
	var info: Dictionary = PLANES.get(id, PLANES["small"])
	var root := Node3D.new()
	root.name = "Plane_%s" % id
	if VehicleModel.has(id):
		var look: Dictionary = PAINTS.get(paint, PAINTS["sky"])
		VehicleModel.build(root, id, look["body"], look["accent"])
		root.set_meta("half_height", 0.55)
		return root
	var ps := load(PLANE_DIR + str(info["file"])) as PackedScene
	if ps == null:
		return root
	var inst := ps.instantiate() as Node3D
	var yaw := Node3D.new()
	yaw.name = "Yaw"
	yaw.rotation.y = float(info["yaw"])
	yaw.add_child(inst)
	root.add_child(yaw)
	# Fit the wingspan and centre the body on the origin.
	var bb := _aabb(inst, Transform3D(yaw.basis, Vector3.ZERO) * inst.transform)
	var span: float = maxf(bb.size.x, 0.01)
	var s: float = float(info["span"]) / span
	yaw.scale = Vector3.ONE * s
	var c := bb.get_center() * s
	yaw.position = -c
	root.set_meta("half_height", bb.size.y * s * 0.5)
	_paint(inst, info["roles"], PAINTS.get(paint, PAINTS["sky"]))
	return root


static func _aabb(node: Node, xform: Transform3D) -> AABB:
	var out := AABB()
	var first := true
	if node is MeshInstance3D and (node as MeshInstance3D).mesh:
		out = xform * (node as MeshInstance3D).mesh.get_aabb()
		first = false
	for child in node.get_children():
		if child is Node3D:
			var b := _aabb(child, xform * (child as Node3D).transform)
			if b.size != Vector3.ZERO:
				out = b if first else out.merge(b)
				first = false
	return out


static func _paint(node: Node, roles: Dictionary, paint: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var role := str(roles.get(src.resource_name if src else "", "body"))
			var mat := StandardMaterial3D.new()
			match role:
				"glass":
					mat.albedo_color = Color("1B2B3F")
					mat.metallic = 0.4
					mat.roughness = 0.15
				"prop":
					mat.albedo_color = Color(0.2, 0.2, 0.22, 0.55)
					mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					mat.roughness = 0.6
				"keep":
					# Struts and float bottoms keep their own colour.
					if src is StandardMaterial3D:
						mat.albedo_color = (src as StandardMaterial3D).albedo_color
					mat.roughness = 0.6
				"accent":
					mat.albedo_color = paint["accent"]
					mat.roughness = 0.45
					mat.metallic = 0.15
				_:
					mat.albedo_color = paint["body"]
					mat.roughness = 0.35
					mat.metallic = 0.2
			mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_paint(child, roles, paint)


## In a run: the garage's aircraft under the player's model, the hero hidden.
func setup(player: Node3D, player_model: Node3D, id: String = "", paint: String = "") -> void:
	name = "PlaneRig"
	_player = player
	plane_id = id if PLANES.has(id) else get_plane()
	paint_id = paint if PAINTS.has(paint) else get_paint()
	_bird = bool(ListenManager.mission_run.get("bird", false))
	model = _hoopoe() if _bird else build_model(plane_id, paint_id)
	add_child(model)
	var prop_name := str(PLANES[plane_id]["prop_node"])
	if not prop_name.is_empty():
		_prop = model.find_child(prop_name, true, false) as Node3D
	if model.has_meta("prop"):
		_prop = model.get_meta("prop")
	if player_model:
		_hero = player_model.get_node_or_null("VisualRig") as Node3D if model.has_meta("fit") else null
		for child in player_model.get_children():
			if child is Node3D and child != _hero:
				(child as Node3D).visible = false
		player_model.add_child(self)
		if _hero:
			_seat_hero()
	if _player:
		var shadow := _player.get_node_or_null("RunnerShadow") as Node3D
		if shadow:
			shadow.visible = false
	if _bird:
		return
	_build_trails()
	if model.has_meta("pipes") and GraphicsSettings.get_level() != "low":
		_build_puffs()
	_stunt = bool(PLANES[plane_id].get("stunt", false))
	if _stunt:
		_build_smoke()


## In level 1.11 no aircraft: the hoopoe of the village flies ahead, nose to -Z.
func _hoopoe() -> Node3D:
	var root := Node3D.new()
	var bird := (load("res://assets/premium/characters/hudhud.tscn") as PackedScene).instantiate() as Node3D
	bird.set("auto_fly", false)   # (the world moves, not the bird)
	bird.set("autoplay", "Fly")
	bird.rotation = Vector3(0.0, PI * 0.5, 0.0)
	bird.scale = Vector3.ONE * 4.6
	bird.position = Vector3(0.0, -0.55, 0.15)
	var lie := Node3D.new()   # (seen from behind she lies in the air, not upright)
	lie.rotation.x = -0.12
	lie.add_child(bird)
	root.add_child(lie)
	root.set_meta("half_height", 0.6)
	bird.ready.connect(func() -> void:
		for bones: Skeleton3D in bird.find_children("*", "Skeleton3D", true, false):   # (her wings are broad when they are open)
			for wing in ["wing_l", "wing_r"]:
				bones.set_bone_pose_scale(bones.find_bone(wing), Vector3.ONE * 1.55))
	return root


## An open cockpit: the child flies the plane, hands on the wheel. What the
## animation and the seat need is the same as in a car (VehicleRig).
func _seat_hero() -> void:
	vehicle = model
	var skeleton := VehicleRig._find_skeleton(_hero)
	if skeleton == null:
		return
	var hip := skeleton.find_bone("pelvis")
	if hip < 0:
		_hero.visible = false   # an older hero cannot sit
		return
	var inner := skeleton.transform
	var up := skeleton.get_parent()
	while up != _hero and up is Node3D:
		inner = (up as Node3D).transform * inner
		up = up.get_parent()
	var at := _hero.transform.basis * (inner * skeleton.get_bone_global_rest(hip).origin)
	_hero.position = (model.get_meta("seat") as Vector3) - Vector3(0.0, at.y, 0.0)
	_seated = _hero.transform
	_hold = VehicleRig.hold_on(skeleton, model)
	# Everything stays inside the cockpit.
	_hold.set("elbow", Vector3(0.1, -1.0, -0.5))
	_hold.set("knees", -0.25)


## Little white puffs from the exhaust pipes.
func _build_puffs() -> void:
	for at: Vector3 in model.get_meta("pipes"):
		var p := CPUParticles3D.new()
		p.amount = 7
		p.lifetime = 0.7
		p.local_coords = false
		p.position = at
		p.direction = Vector3(0, 0, 1)
		p.spread = 8.0
		p.gravity = Vector3(0, 0.6, 0)
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 3.0
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.1
		var ball := SphereMesh.new()
		ball.radius = 0.055
		ball.height = 0.11
		ball.radial_segments = 6
		ball.rings = 3
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.vertex_color_use_as_albedo = true
		ball.material = mat
		p.mesh = ball
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.55))
		g.set_color(1, Color(1, 1, 1, 0.0))
		p.color_ramp = g
		model.add_child(p)
		_trails.append(p)


## The stunt plane's coloured smoke (its paint's accent colour).
func _build_smoke() -> void:
	var p := CPUParticles3D.new()
	p.name = "Smoke"
	p.amount = 40
	p.lifetime = 0.9
	p.local_coords = false
	p.direction = Vector3(0, 0, 1)
	p.spread = 6.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0.0, 0.4, 0.0)
	p.scale_amount_min = 0.8
	p.scale_amount_max = 1.6
	var mesh := SphereMesh.new()
	mesh.radius = 0.12
	mesh.height = 0.24
	mesh.radial_segments = 6
	mesh.rings = 3
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.vertex_color_use_as_albedo = true
	var col: Color = PAINTS.get(paint_id, PAINTS["sky"])["accent"]
	if col.get_luminance() > 0.85:
		col = PAINTS.get(paint_id, PAINTS["sky"])["body"]
	mat.albedo_color = col
	mesh.material = mat
	p.mesh = mesh
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.75))
	g.set_color(1, Color(1, 1, 1, 0.0))
	p.color_ramp = g
	p.position = Vector3(0.0, -0.05, 0.9)
	model.add_child(p)
	_trails.append(p)


func _build_trails() -> void:
	var half := float(PLANES[plane_id]["span"]) * 0.48
	for side in [-1.0, 1.0]:
		var p := CPUParticles3D.new()
		p.name = "Trail"
		p.amount = 18
		p.lifetime = 0.45
		p.local_coords = false
		p.direction = Vector3(0, 0, 1)
		p.spread = 2.0
		p.initial_velocity_min = 2.0
		p.initial_velocity_max = 3.0
		p.gravity = Vector3.ZERO
		p.scale_amount_min = 0.5
		p.scale_amount_max = 0.8
		var mesh := QuadMesh.new()
		mesh.size = Vector2(0.14, 0.14)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		mat.albedo_color = Color(1, 1, 1, 0.55)
		mat.vertex_color_use_as_albedo = true
		var round := GradientTexture2D.new()   # soft puffs, not squares
		round.gradient = Gradient.new()
		round.gradient.set_color(0, Color(1, 1, 1, 1))
		round.gradient.set_color(1, Color(1, 1, 1, 0))
		round.fill = GradientTexture2D.FILL_RADIAL
		round.fill_from = Vector2(0.5, 0.5)
		round.fill_to = Vector2(1.0, 0.5)
		round.width = 32
		round.height = 32
		mat.albedo_texture = round
		mesh.material = mat
		p.mesh = mesh
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 0.8))
		g.set_color(1, Color(1, 1, 1, 0.0))
		p.color_ramp = g
		p.position = Vector3(side * half, 0.0, 0.25)
		model.add_child(p)
		_trails.append(p)


## A bump of turbulence (the storm event, a near miss): the plane shakes.
func shake(amount: float = 1.0) -> void:
	_shake = maxf(_shake, amount)


## The crash: a spin and a dive out of the sky.
func crash() -> void:
	_crashed = true
	for t in _trails:
		t.emitting = false
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(model, "rotation:z", model.rotation.z + TAU * 1.5, 0.9)
	tween.parallel().tween_property(model, "rotation:x", -0.9, 0.9)
	tween.parallel().tween_property(model, "position:y", -6.0, 0.9)


func _process(delta: float) -> void:
	if model == null:
		return
	_time += delta
	if _crashed:
		if _hold:
			_hero.transform = model.transform * _seated
		return
	var playing := GameManager.is_playing()
	var speed: float = GameManager.current_speed if playing else preview_speed
	if _prop:
		_prop.rotation.z += delta * (30.0 + speed * 1.2)
	var lane_diff := 0.0
	var alt_diff := 0.0
	if _player and "target_x" in _player:
		lane_diff = float(_player.get("target_x")) - _player.position.x
	if _player and _player.has_method("plane_target_y"):
		alt_diff = float(_player.call("plane_target_y")) - _player.position.y
	var storm := 0.0
	if playing and ListenManager.run_weather == "rain":
		storm = 0.35
	_shake = maxf(0.0, _shake - delta * 1.6)
	var wob: float = storm + _shake
	var k := 1.0 - exp(-9.0 * delta)
	var roll := clampf(-lane_diff * 0.42, -0.7, 0.7) + sin(_time * 1.7) * 0.03 + sin(_time * 23.0) * 0.05 * wob
	var pitch := clampf(alt_diff * 0.22, -0.4, 0.4) + sin(_time * 1.3) * 0.015 + sin(_time * 19.0 + 1.0) * 0.04 * wob
	var yaw := clampf(-lane_diff * 0.12, -0.25, 0.25)
	if _stunt and _player and "target_x" in _player:
		# A full roll each time the lane changes.
		var tx := float(_player.get("target_x"))
		if playing and absf(tx - _last_target_x) > 0.5 and _flip <= 0.0:
			_flip = TAU * signf(_last_target_x - tx)
		_last_target_x = tx
	if absf(_flip) > 0.0:
		var step := signf(_flip) * minf(absf(_flip), delta * 11.0)
		_flip -= step
		model.rotation.z += step
		if absf(_flip) < 0.001:
			_flip = 0.0
			model.rotation.z = wrapf(model.rotation.z, -PI, PI)
	else:
		model.rotation.z = lerpf(model.rotation.z, roll, k)
	model.rotation.x = lerpf(model.rotation.x, pitch, k)
	model.rotation.y = lerpf(model.rotation.y, yaw, k)
	model.position.y = sin(_time * 2.1) * 0.06 + sin(_time * 29.0) * 0.05 * wob - (SEATED_LOWER if _hold else 0.0)
	if _hold:
		_hero.transform = model.transform * _seated
		_hold.set("lean", 0.05)
		_hold.set("sway", clampf(lane_diff * 0.12, -0.2, 0.2))
	for t in _trails:
		t.emitting = playing and speed > 8.0
