extends RefCounted
## InventIsle - the eighth and last island of stage 3, as a quarter of TownArea ("invent"): a round island of stone in a golden ring, in its middle a book as large as a house. It is shut until the
## last level. What the child does here: it remembers (3.29), builds the star key (3.30), reads alone (3.31), and opens the book, out of which its seven islands rise (3.32).
## Models: tools/blender/village/invent.py. The island and its book are the game's own idea, nobody ever built them.

const Journey = preload("res://scripts/learning/journey.gd")
const FallsIsle = preload("res://scripts/learning/isles/falls_isle.gd")
const SailsIsle = preload("res://scripts/learning/isles/sails_isle.gd")
const WATER := -0.75
const EYE := [Vector3(0.0, 21.5, 33.5), Vector3(0.0, -2.0, 2.0), 43.0]
const SHOP := Vector3(-10.6, 0.0, -1.6)
const SHOP_TURN := 0.55
const LIB := Vector3(10.6, 0.0, -1.6)
const LIB_TURN := -0.55
const WALL := Vector3(-8.0, 0.0, 11.4)
const WALL_TURN := 0.30
## The book on its platform: its middle, its size, the lock before it.
const BOOK := Vector3(0.0, 1.21, -4.6)
const LOCK := Vector3(0.0, 1.95, -1.72)
const DOCK := Vector3(5.6, 0.0, 14.6)
## The places for the seven parts, on the platform before the book, from the right as one reads.
const SOCKETS: Array[Vector3] = [Vector3(4.6, 1.22, -1.6), Vector3(3.7, 1.22, -0.2), Vector3(2.4, 1.22, 0.8), Vector3(0.0, 1.22, 1.3), Vector3(-2.4, 1.22, 0.8), Vector3(-3.7, 1.22, -0.2), Vector3(-4.6, 1.22, -1.6)]
const PARTS := ["isle_gear", "isle_pulley", "isle_wheel3", "isle_gear4", "isle_wing", "isle_prism", "isle_rudder"]
## The colour of the stones of the star key (3.30).
const GEM_KEY := "stage3_gem"
const GEMS := {"turquoise": Color("25B9B4"), "emerald": Color("1FA45C"), "sapphire": Color("2F66D8")}
const GOLDEN := Color("FFC65A")
const WAY: Array = [Vector3(5.6, 0.06, 15.0), Vector3(2.0, 0.06, 13.4), Vector3(0.0, 0.06, 11.0), Vector3(-1.6, 0.06, 7.6), Vector3(-5.6, 0.06, 5.0), Vector3(-8.4, 0.06, 2.6), Vector3(-5.6, 0.06, 5.0), Vector3(0.0, 0.06, 6.6), Vector3(5.6, 0.06, 5.0), Vector3(8.4, 0.06, 2.6), Vector3(5.0, 0.06, 4.6), Vector3(0.0, 0.06, 4.8), Vector3(0.0, 0.7, 1.6)]
const THINGS := [
	["village", "inv_land", 0.0, 0.0, 1.0, 0.0], ["village", "inv_gate", 0.0, 9.6, 1.0, 0.0], ["village", "inv_wall", -8.0, 11.4, 0.74, 0.30],
	["village", "inv_shop", -10.6, -1.6, 1.0, 0.55], ["village", "inv_library", 10.6, -1.6, 1.0, -0.55], ["village", "inv_arcade", 0.0, -13.2, 1.0, 0.0],
	["village", "inv_tower", -10.6, -10.4, 1.0, 0.4], ["village", "inv_tower", 10.6, -10.4, 1.0, -0.4],
	["village", "cloud_spire", -46.0, -50.0, 2.4, 0.3, -1.2], ["village", "cloud_spire", -62.0, -40.0, 1.9, 2.0, -1.2], ["village", "isle_misty", 54.0, -56.0, 1.5, -0.4, -1.0],
	["village", "town_rowboat", 5.6, 18.4, 1.0, 1.4, -0.55],
]
const SPOTS := [[Vector3(1.6, 0.0, 12.0), 1.0], [Vector3(-7.4, 0.0, 3.4), 1.0], [Vector3(7.4, 0.0, 3.4), 1.0], [Vector3(0.0, 1.25, 1.0), 1.0]]
const FOLK := [
	["butterfly", Vector3(-6.2, 1.2, -9.4), "flit", {"size": 1.5, "flowers": [Vector3(-6.2, 1.3, -9.4), Vector3(6.4, 1.3, -9.4), Vector3(-12.0, 1.3, -8.6)]}, false],
]
const CLANK := preload("res://assets/Audio/Gameplay/train/clank.ogg")
const SIGNS := preload("res://assets/premium/ui/play/T_NewSigns.webp")
const VillageMeshes = preload("res://scripts/world/village_meshes.gd")
const FAR := ["isle_misty", "cloud_spire"]
const NO_SHADOW := ["inv_land", "cloud_spire", "isle_misty"]


static func _done(place: Node3D, what: String, level: String) -> bool:
	return bool(place.state.get(what, Journey.is_passed(level)))


static func gem() -> String:
	var kept := str(SaveManager.get_setting(GEM_KEY, "turquoise"))
	return kept if GEMS.has(kept) else "turquoise"


## A place in the workshop (or the library), told as if it stood straight at the origin.
static func in_shop(p: Vector3) -> Vector3:
	return SHOP + p.rotated(Vector3.UP, SHOP_TURN)


static func in_lib(p: Vector3) -> Vector3:
	return LIB + p.rotated(Vector3.UP, LIB_TURN)


static func set_up(place: Node3D) -> void:
	var stage: Control = place.stage
	place.surface = WATER
	stage.sun.rotation_degrees = Vector3(-46.0, -30.0, 0.0)
	place.sea = (stage.call("add_water", Vector3(0.0, WATER, -4.0), Vector2(260.0, 180.0), false, Color("1B3F8E"), Color("2FA6C8"), false) as MeshInstance3D).material_override
	stage.call("set_mood", "evening")
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("4A4AA8")
	sky.sky_horizon_color = Color("E7A6C4")
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("4A4E8E")
	stage.sun.light_color = Color("FFDCC0")
	stage.sun.light_energy = 0.85
	var env: Environment = stage.env
	env.ambient_light_color = Color(0.80, 0.76, 0.96)
	env.ambient_light_energy = 0.86
	env.fog_light_color = Color("B79AC8")
	for one: Vector3 in [Vector3(0.0, 3.5, 9.9), Vector3(-5.2, 1.8, 10.6), Vector3(5.2, 1.8, 10.6)]:
		place.add_glow(one, Vector2(2.6, 2.6), GOLDEN, false, null, 0.75)
	# the wall of the seven memories (3.29): what is remembered shines
	place.own["memo"] = []
	var memories: Array = place.state.get("memories", range(1, 8) if Journey.is_passed("s3_l29") else [])
	for k in 7:
		var disc := place.put("inv_dish", WALL + (memo_at(k) * 0.74).rotated(Vector3.UP, WALL_TURN), 0.34, 0.0) as Node3D
		disc.rotation = Vector3(PI * 0.5, WALL_TURN, 0.0)
		disc.scale = Vector3.ONE * 0.36
		if memories.has(k + 1):
			place.add_glow(disc.position + Vector3(0.0, 0.0, 0.25), Vector2(1.1, 1.1), GOLDEN, false, null, 0.9)
	# the workshop, the library
	place.put("inv_bench", in_shop(Vector3(0.3, 0.18, 0.2)), 0.92, SHOP_TURN)
	place.put("inv_press", in_shop(Vector3(1.25, 1.10, 0.25)), 0.85, SHOP_TURN)
	place.put("inv_bench", in_lib(Vector3(0.0, 0.18, 0.4)), 0.86, LIB_TURN)
	place.put("town_star_globe", in_lib(Vector3(-0.95, 1.02, 0.3)), 0.30, LIB_TURN)
	blue_book(place)
	place.own["lamps"] = []
	if _done(place, "memories_all", "s3_l29"):
		lights(place, true)
	if _done(place, "key", "s3_l30"):
		lights(place, false)
	if _done(place, "steps", "s3_l31"):
		steps(place)
	# the giant book and the lock before it
	place.put("inv_cover", Vector3.ZERO, 0.01)
	place.own["book"] = {}
	var root := Node3D.new()
	root.position = BOOK
	root.scale = Vector3.ONE * 1.14
	place.add_child(root)
	var spine := Node3D.new()
	root.add_child(spine)
	place.put("inv_cover", Vector3.ZERO, 1.0, 0.0, spine)
	place.put("inv_half", Vector3.ZERO, 1.0, 0.0, root)
	var hinge := Node3D.new()
	root.add_child(hinge)
	place.put("inv_half", Vector3.ZERO, 1.0, PI, hinge)
	place.own["root"] = root
	place.own["hinge"] = hinge
	place.own["spine"] = spine
	place.own["lock"] = place.put("inv_lock", LOCK, 0.92)
	place.own["sockets"] = []
	for k in 7:
		place.own["sockets"].append(place.put("inv_socket", SOCKETS[k], 0.95))
	place.own["parts"] = {}
	place.own["pace"] = 0.0
	place.own["spun"] = 0.0
	place.own["night"] = 0.0
	for k in int(place.state.get("parts", 7 if _done(place, "alive", "s3_l32") else 0)):
		part(place, k)
	place.own["minis"] = []
	place.own["tray"] = Node3D.new()
	root.add_child(place.own["tray"])
	(place.own["tray"] as Node3D).position.y = 0.55
	var alive := _done(place, "alive", "s3_l32")
	book(place, 1.0 if alive else 0.0)
	for k in 7 if alive else 0:
		mini_isle(place, k, 1.0)
	if place.state.has("night"):             # (the night after the eight lights)
		night(place, 1.0)
		for k in 8:
			alight(place, k)


## The evening becomes night, 0 .. 1: deep blue, stars, the moon and its light on the water.
static func night(place: Node3D, f: float) -> void:
	var stage: Control = place.stage
	place.own["night"] = f
	var sky: ProceduralSkyMaterial = stage.get("_sky_material")
	sky.sky_top_color = Color("4A4AA8").lerp(Color("0F1A45"), f)
	sky.sky_horizon_color = Color("E7A6C4").lerp(Color("3A4788"), f)
	sky.ground_horizon_color = sky.sky_horizon_color
	sky.ground_bottom_color = Color("4A4E8E").lerp(Color("121C44"), f)
	stage.sun.light_color = Color("FFDCC0").lerp(Color("A9BCFF"), f)
	stage.sun.light_energy = lerpf(0.85, 0.42, f)
	stage.env.ambient_light_color = Color(0.80, 0.76, 0.96).lerp(Color(0.50, 0.56, 0.88), f)
	stage.env.ambient_light_energy = lerpf(0.86, 0.90, f)
	stage.env.fog_light_color = Color("B79AC8").lerp(Color("2C3872"), f)
	var sea: ShaderMaterial = place.sea
	var deep := Color("1B3F8E").lerp(Color("0A2A62"), f)
	var pale := Color("2FA6C8").lerp(Color("25649E"), f)
	sea.set_shader_parameter("deep", deep)
	sea.set_shader_parameter("middle", deep.lerp(pale, 0.38))
	sea.set_shader_parameter("shallow", pale)
	sea.set_shader_parameter("sky", sky.sky_horizon_color)
	if not place.own.has("far"):              # (what stands far out is nearly white: at night it goes into a blue haze)
		place.own["far"] = []
		for one: Node in stage.world.find_children("*", "MeshInstance3D", true, false):
			var far := one as MeshInstance3D
			if (far.global_position * Vector3(1, 0, 1)).length() > 40.0 and far.mesh and far.mesh in FAR.map(func(kind: String) -> Mesh: return VillageMeshes.get_mesh(kind)):
				place.tint(far, Color.WHITE)
				place.own["far"].append(far.material_override)
				var haze := place.add_glow(far.global_position + Vector3(0.0, 3.0, 5.0), Vector2(62.0, 22.0), Color("5C74C8"), false, null, 0.0) as MeshInstance3D
				place.own["far"].append(haze.material_override)
	for look: Material in place.own["far"]:
		if look is BaseMaterial3D:
			(look as BaseMaterial3D).albedo_color = Color.WHITE.lerp(Color(0.24, 0.32, 0.58), f)
		else:
			(look as ShaderMaterial).set_shader_parameter("strong", 0.34 * f)
	if f > 0.0 and not place.own.has("heaven"):
		var heaven := Node3D.new()
		heaven.position = Vector3(0.0, 0.0, -34.0)
		heaven.scale = Vector3(1.9, 1.5, 1.0)
		place.add_child(heaven)
		place.add_stars(heaven)
		place.own["heaven"] = heaven.get_child(0)
		var moon := place.put("crescent", Vector3(-24.0, 27.0, -74.0), 5.0) as Node3D
		place.bright(moon, 1.0)
		place.own["moon"] = [moon, place.add_glow(Vector3(-24.0, 29.2, -74.6), Vector2(19.0, 19.0), Color("FFF2C0"), false, null, 0.5), place.add_glow(Vector3(-17.0, WATER + 0.04, -34.0), Vector2(3.0, 26.0), Color("BFD0FF"), true, null, 0.35)]
	if place.own.has("heaven"):
		(place.own["heaven"] as MeshInstance3D if place.own["heaven"] is MeshInstance3D else place.own["heaven"] as MultiMeshInstance3D).material_override.set_shader_parameter("strong", clampf(f * 1.6 - 0.6, 0.0, 1.0))
		for k in 3:
			(place.own["moon"][k] as Node3D).visible = f > 0.45


## Light k of the eight: 0 .. 6 the small islands over the book, 7 the round island itself, with its lamps, its windows, a few fireflies and all of it once more on the water.
static func alight(place: Node3D, k: int) -> void:
	if k < 7:
		var isle := mini_isle(place, k, 1.0)
		place.add_glow(Vector3(0.0, 0.55, -0.1), Vector2(3.0, 2.6), GOLDEN, false, isle, 0.85)
		isle.set_meta("lively", 3.0)
		return
	place.add_glow(BOOK + Vector3(0.0, 1.1, 0.0), Vector2(11.0, 6.0), Color("FFE2A0"), false, null, 0.5)
	var lamps: Array = []
	for i in 11:                             # (in the arcade behind the book)
		var a := lerpf(-0.95, 0.95, i / 10.0)
		lamps.append(Vector3(12.4 * sin(a), 3.4, -4.0 - 9.6 * cos(a)))
	for s: float in [-1.0, 1.0]:
		lamps.append_array([Vector3(s * 10.4, 4.4, -8.6), Vector3(s * 10.4, 6.4, -8.6), Vector3(s * 5.2, 3.6, 10.6), Vector3(s * 1.4, 4.3, 10.4)])
	place.add_glows(lamps, 1.9)
	var flies: Array = []
	for i in 10 if place._low else 18:
		var a := TAU * i / 18.0 + 0.3
		flies.append(Vector3((12.0 + 3.6 * sin(i * 2.3)) * cos(a), 1.2 + 1.1 * absf(sin(i * 1.7)), (11.0 + 3.0 * sin(i * 1.9)) * sin(a)))
	place.add_glows(flies, 0.55)
	for i in 8 if place._low else 14:        # (long soft lights round the shore)
		var a := TAU * (i + 0.5) / 14.0
		place.add_glow(Vector3(21.0 * cos(a), WATER + 0.04, 20.6 * sin(a)), Vector2(1.5, 5.4), Color("FF9A2E"), true, null, 0.5)


## A golden light runs from part to part, right to left as one reads, and into the lock.
static func chain(place: Node3D, seconds: float) -> void:
	var glow := place.add_glow(SOCKETS[0], Vector2(2.2, 2.2), Color("FFE9A0"), false, null, 1.0) as MeshInstance3D
	var way := SOCKETS.duplicate()
	way.append(LOCK)
	var go := place.create_tween()
	for k in range(1, way.size()):
		go.tween_property(glow, "position", (way[k] as Vector3) + Vector3(0.0, 0.0 if k == 7 else 0.55, 0.3), seconds / 7.0)
		go.tween_callback(func() -> void:
			AudioManager.play_sfx(CLANK, 0.25)
			place.sparkle(way[k] + Vector3(0.0, 0.6, 0.3), 5))
	go.tween_callback(glow.queue_free)


## The blue book of the child on the table of the library, open, with one leaf that lies loose: `leaf` turns it.
static func blue_book(place: Node3D) -> Node3D:
	var book_ := Node3D.new()
	place.add_child(book_)
	book_.position = in_lib(Vector3(0.35, 1.02, 0.3))
	book_.rotation.y = LIB_TURN
	book_.scale = Vector3.ONE * 0.40
	place.put("inv_bluebook", Vector3.ZERO, 1.0, 0.0, book_)
	var spine := Node3D.new()
	spine.position = Vector3(0.0, 0.80, 0.22)
	spine.rotation.x = 0.95
	book_.add_child(spine)
	place.own["leaf"] = place.put("inv_leaf", Vector3.ZERO, 1.0, 0.0, spine)
	place.own["page"] = spine
	return book_


## The loose leaf: 0 it lies on the right, 1 on the left. Half way it is flat, then it bows to the other side.
static func leaf(place: Node3D, f: float) -> void:
	var one := place.own["leaf"] as Node3D
	one.rotation.z = PI * f
	one.position.y = 0.075 * f               # (it comes to lie on what is there)
	one.scale = Vector3(1.0, 1.0 - 1.98 * f if absf(1.0 - 1.98 * f) > 0.06 else 0.06, 1.0)


## Signs nobody knows yet, on the new page: they come one after the other and go again. (Pictures, no letters.)
static func signs(place: Node3D, seconds: float) -> void:
	for k in 5:
		var card := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2.ONE * (0.34 if k else 0.44)
		card.mesh = quad
		var look := StandardMaterial3D.new()
		look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		look.albedo_texture = SIGNS
		look.uv1_scale = Vector3(0.2, 1.0, 1.0)
		look.uv1_offset = Vector3(0.2 * k, 0.0, 0.0)
		look.albedo_color = Color(0.93, 0.60, 0.10, 0.0)
		look.render_priority = 4
		card.material_override = look
		card.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(place.own["page"] as Node3D).add_child(card)
		card.position = [Vector3(0.56, 0.26, -0.76), Vector3(0.28, 0.24, -1.12), Vector3(0.86, 0.22, -1.10), Vector3(0.28, 0.24, -0.36), Vector3(0.86, 0.22, -0.38)][k]
		card.rotation.x = -PI * 0.5
		var go := place.create_tween()
		go.tween_interval(0.05 + 0.45 * k)
		go.tween_property(look, "albedo_color:a", 1.0, 0.6)
		go.tween_interval(maxf(0.1, seconds - 2.6))
		go.tween_property(look, "albedo_color:a", 0.0, 0.8)
		go.tween_callback(card.queue_free)


## Where medallion k (0 .. 6) hangs on the wall, told from the foot of its middle: two above, three in the middle, two below.
static func memo_at(k: int) -> Vector3:
	var p: Vector2 = [Vector2(0.75, 3.75), Vector2(-0.75, 3.75), Vector2(1.45, 2.45), Vector2(0.0, 2.45), Vector2(-1.45, 2.45), Vector2(0.75, 1.15), Vector2(-0.75, 1.15)][k]
	return Vector3(p.x, p.y, 0.12)


## The lamps of the workshop (or of the library) go on.
static func lights(place: Node3D, shop: bool) -> void:
	for p: Vector3 in [Vector3(0.0, 3.5, 0.6), Vector3(-2.0, 3.0, 1.9), Vector3(2.0, 3.0, 1.9)]:
		place.own["lamps"].append(place.add_glow(in_shop(p) if shop else in_lib(p), Vector2(3.2, 3.2), GOLDEN, false, null, 0.8))


## The steps to the great book and the windows under it shine.
static func steps(place: Node3D) -> void:
	for k in 4:
		place.add_glow(Vector3(0.0, 0.95 - 0.23 * k, 2.6 + 0.42 * k), Vector2(3.6, 1.1), GOLDEN, false, null, 0.5)
	for x: float in [-4.4, -2.9, 2.9, 4.4]:
		place.add_glow(Vector3(x, 0.7, 4.0 + sqrt(maxf(0.0, 41.0 - x * x)) - 7.7), Vector2(1.6, 1.6), GOLDEN, false, null, 0.6)


## The giant book: 0 shut .. 1 open. Its left half swings over from the right one.
static func book(place: Node3D, f: float) -> void:
	place.own["open"] = f
	var hinge := place.own["hinge"] as Node3D
	hinge.rotation.z = -PI * (1.0 - f)
	hinge.position.y = 1.08 * (1.0 - f)
	(place.own["spine"] as Node3D).position = Vector3(-0.10 * (1.0 - f), 0.40 * (1.0 - f), 0.0)
	(place.own["spine"] as Node3D).scale = Vector3(1.0 + 1.0 * (1.0 - f), 1.0 + 1.2 * (1.0 - f), 1.0)
	(place.own["root"] as Node3D).position = BOOK + Vector3(-2.1 * (1.0 - f), 0.0, 0.0)
	var lock := place.own["lock"] as Node3D
	lock.position.y = LOCK.y - 1.7 * clampf(f * 4.0, 0.0, 1.0)
	lock.visible = f < 0.24


## Part k of the great machine stands in its place and turns slowly.
static func part(place: Node3D, k: int) -> Node3D:
	var one := place.put(PARTS[k], SOCKETS[k] + Vector3(0.0, 0.10, 0.0), 0.62) as Node3D
	place.own["parts"][k] = one
	place.add_glow(SOCKETS[k] + Vector3(0.0, 0.5, 0.1), Vector2(1.4, 1.4), GOLDEN, false, null, 0.55)
	return one


## The star key with the stones the child chose, as one node.
static func key(place: Node3D, at: Vector3, size: float, parent: Node3D = null) -> Node3D:
	var one := Node3D.new()
	one.position = at
	one.scale = Vector3.ONE * size
	(parent if parent else place).add_child(one)
	place.put("inv_key", Vector3.ZERO, 1.0, 0.0, one)
	var stones := place.put("inv_gems", Vector3.ZERO, 1.0, 0.0, one) as MeshInstance3D
	stones.material_override = place.stage.call("plain", GEMS[gem()])
	return one


## One of the seven small islands over the open book, `f` 0 folded away .. 1 risen. All they are made of are the models of the islands themselves, made small.
static func mini_isle(place: Node3D, k: int, f: float) -> Node3D:
	var minis: Array = place.own["minis"]
	while minis.size() <= k:
		minis.append(null)
	if minis[k] == null:
		var isle := Node3D.new()
		(place.own["tray"] as Node3D).add_child(isle)
		var a := -PI * 0.5 + TAU * k / 7.0
		isle.position = Vector3(2.62 * cos(a), 0.0, 1.62 * sin(a))
		isle.set_meta("k", k)
		isle.set_meta("lively", 1.0)
		isle.set_meta("moves", _fill(place, k, isle))
		minis[k] = isle
	var node := minis[k] as Node3D
	node.scale = Vector3.ONE * maxf(0.02, 1.12 * f)
	node.position.y = lerpf(-0.5, 0.10, f)
	node.visible = f > 0.02
	return node


## What stands on dish k; back come the things in it that move: {name: node}.
static func _fill(place: Node3D, k: int, isle: Node3D) -> Dictionary:
	var stage: Control = place.stage
	place.put("inv_dish", Vector3.ZERO, 0.95, 0.0, isle)
	var out := {}
	var y := 0.15
	var pivot := func(at: Vector3) -> Node3D:
		var one := Node3D.new()
		one.position = at
		isle.add_child(one)
		return one
	match k:
		0:
			place.put("isle_bridge", Vector3(-0.60, y + 0.10, 0.0), 0.138, 0.0, isle)
			out["boat"] = pivot.call(Vector3(0.0, y + 0.02, 0.0))
			place.put("sail_toy", Vector3(0.0, -0.02, 0.0), 0.17, PI * 0.5, out["boat"])
			place.put("sail_jib_" + SailsIsle.design(), Vector3(0.0, -0.02, 0.0), 0.17, PI * 0.5, out["boat"])
		1:
			place.put("wood_tree", Vector3(0.05, y, 0.0), 0.078, 0.0, isle)
			out["cane"] = pivot.call(Vector3(-0.46, y, 0.24))
			for one: Array in [[0.0, 0.0, 0.16], [0.10, 0.12, 0.13], [-0.06, 0.16, 0.12], [0.92, -0.04, 0.15], [0.84, 0.16, 0.12]]:
				stage.call("add_nature", "bamboo", Vector3(one[0], 0.0, one[1]), one[2], one[0] * 9.0, out["cane"])
			out["basket"] = pivot.call(Vector3(0.12, y + 0.2, 0.42))
			place.put("wood_basket", Vector3.ZERO, 0.13, 0.0, out["basket"])
			out["rope"] = _thread(place, isle)
		2:
			place.put("wood_falls", Vector3(0.06, y - 0.02, -0.18), 0.072, 0.0, isle)
			out["wheel"] = pivot.call(Vector3(-0.30, y + 0.26, 0.30))
			place.put("vale_rim", Vector3.ZERO, 0.092, 0.0, out["wheel"])
			for one: float in [-0.10, 0.02, 0.24]:
				var drop: MeshInstance3D = place.add_glow(Vector3(one, y + 0.10, 0.14), Vector2(0.30, 0.22), Color("DFF8FF"), false, isle, 0.9)
				out["foam%d" % int(one * 100.0)] = drop
		3:
			place.put("gear_tower", Vector3(0.0, y, -0.06), 0.074, 0.0, isle)
			var face: Vector3 = Vector3(FACE_OF_TOWER) * 0.074 + Vector3(0.0, y, -0.06)
			out["hour"] = pivot.call(face + Vector3(0.0, 0.0, 0.010))
			out["minute"] = pivot.call(face + Vector3(0.0, 0.0, 0.014))
			place.put("gear_hand_h", Vector3.ZERO, 0.074, 0.0, out["hour"])
			place.put("gear_hand_m", Vector3.ZERO, 0.074, 0.0, out["minute"])
			for one: Array in [["cog", "gear_big", Vector3(-0.56, y + 0.26, 0.10), 0.095], ["cog2", "gear_mid", Vector3(-0.60, y + 0.10, 0.26), 0.085]]:
				out[one[0]] = pivot.call(one[2])
				place.put(one[1], Vector3.ZERO, one[3], 0.0, out[one[0]])
			out["tram"] = pivot.call(Vector3(0.0, y, 0.52))
			place.put("gear_tram", Vector3.ZERO, 0.075, 0.0, out["tram"])
		4:
			place.put("sail_mill", Vector3(0.0, y, -0.08), 0.080, 0.0, isle)
			out["arms"] = pivot.call(Vector3(0.0, y + 7.3 * 0.080, -0.08 + 2.12 * 0.080))
			for n in 4:
				var arm := Node3D.new()
				arm.rotation.z = TAU * n / 4.0 + 0.4
				out["arms"].add_child(arm)
				place.put("sail_arm", Vector3.ZERO, 0.080, 0.0, arm)
				place.put("sail_cloth_" + SailsIsle.design(), Vector3.ZERO, 0.080, 0.0, arm)
		5:
			place.put("glow_tree", Vector3(0.0, y, -0.06), 0.062, 0.0, isle)
			place.put("glow_lantern", Vector3(0.0, y + 0.322, 0.10), 0.075, 0.0, isle)
			out["shine"] = place.add_glow(Vector3(0.0, y + 0.42, 0.16), Vector2(0.75, 0.75), Color("FFD36E"), false, isle, 1.0)
			for n in 5:
				out["fly%d" % n] = place.add_glow(Vector3(0.0, y + 0.5, 0.2), Vector2(0.14, 0.14), Color("FFF0A0"), false, isle, 1.0)
		6:
			place.put("cloud_spire", Vector3(-0.16, y - 0.04, -0.12), 0.066, 0.0, isle)
			out["car"] = pivot.call(Vector3(0.0, y + 0.92, 0.10))
			place.put("cloud_gondola", Vector3.ZERO, 0.088, 0.4, out["car"])
			place.CoralIsle.stretch(_thread(place, isle), Vector3(-0.62, y + 0.72, 0.10), Vector3(0.62, y + 0.98, 0.10))
			for n in 3:
				out["cloud%d" % n] = place.CloudIsle.puff(place, Vector3.ZERO, Vector2(0.52, 0.30))
				(out["cloud%d" % n] as Node3D).reparent(isle, false)
				(out["cloud%d" % n] as Node3D).position = Vector3(-0.4 + 0.4 * n, y + 0.12 + 0.05 * (n % 2), 0.34)
	return out


## A thin rope of a small island (CoralIsle.stretch lays it).
static func _thread(place: Node3D, isle: Node3D) -> MeshInstance3D:
	var line := MeshInstance3D.new()
	var rod := CylinderMesh.new()
	rod.top_radius = 0.006
	rod.bottom_radius = 0.006
	rod.height = 1.0
	rod.radial_segments = 5
	line.mesh = rod
	line.material_override = place.stage.call("plain", Color("5C5660"))
	isle.add_child(line)
	return line


const FACE_OF_TOWER := Vector3(0.0, 8.3, 1.65)


## The small islands live: each does what it is known for, quicker for a while when it was touched ("lively").
static func live(place: Node3D, t: float) -> void:
	if not place.own.has("minis"):
		return
	var last := float(place.own.get("last", t))
	place.own["last"] = t
	place.own["spun"] = float(place.own["spun"]) + (t - last) * float(place.own["pace"])
	for k: int in place.own["parts"]:
		(place.own["parts"][k] as Node3D).rotation.y = sin(t * 0.7 + k) * 0.6 + float(place.own["spun"]) * (1.0 if k % 2 else -1.0)
	for one: Variant in place.own["minis"]:
		if one == null or not (one as Node3D).visible:
			continue
		var isle := one as Node3D
		var lively := move_toward(float(isle.get_meta("lively")), 1.0, (t - last) * 0.5)
		isle.set_meta("lively", lively)
		var s := float(isle.get_meta("t", 0.0)) + (t - last) * lively
		isle.set_meta("t", s)
		var m: Dictionary = isle.get_meta("moves")
		match int(isle.get_meta("k")):
			0:
				var boat := m["boat"] as Node3D
				boat.position = Vector3(0.04, 0.165 + 0.006 * sin(s * 3.0), 0.62 * sin(s * 0.5))
				boat.rotation.y = 0.0 if cos(s * 0.5) < 0.0 else PI
			1:
				(m["cane"] as Node3D).rotation.z = 0.05 * sin(s * 1.6)
				(m["cane"] as Node3D).rotation.x = 0.03 * sin(s * 1.1)
				var up := 0.24 + 0.34 * (0.5 - 0.5 * cos(s * 0.8))
				(m["basket"] as Node3D).position.y = up
				place.CoralIsle.stretch(m["rope"], Vector3(0.12, up + 0.10, 0.42), Vector3(0.12, 0.98, 0.30))
			2:
				(m["wheel"] as Node3D).rotation.z = s * 0.8
				for name_: String in m:
					if name_.begins_with("foam"):
						(m[name_] as Node3D).position.y = 0.24 + 0.05 * sin(s * 5.0 + name_.hash() % 7)
			3:
				(m["minute"] as Node3D).rotation.z = -s * 0.6
				(m["hour"] as Node3D).rotation.z = -s * 0.05 - 1.0
				(m["cog"] as Node3D).rotation.z = s * 0.7
				(m["cog2"] as Node3D).rotation.z = -s * 1.2
				(m["tram"] as Node3D).position.x = 0.46 * sin(s * 0.6)
			4:
				(m["arms"] as Node3D).rotation.z = -s * 0.9
			5:
				(m["shine"] as Node3D).scale = Vector3.ONE * (1.0 + 0.16 * sin(s * 2.0) * lively)
				for n in 5:
					var a := s * (0.7 + 0.1 * n) + TAU * n / 5.0
					(m["fly%d" % n] as Node3D).position = Vector3(0.56 * cos(a), 0.62 + 0.20 * sin(a * 1.7), 0.42 * sin(a) + 0.1)
			6:
				var f := 0.5 + 0.46 * sin(s * 0.45)
				(m["car"] as Node3D).position = Vector3(-0.62, 0.87, 0.10).lerp(Vector3(0.62, 1.13, 0.10), f)


const GONE := [0.10, 0.42, 0.76, 1.0, 1.0]        # how much of the way is gold after so many levels
static func dots(place: Node3D, gone: float) -> void:
	place.CoralIsle.lay_dots(place, WAY, gone)
