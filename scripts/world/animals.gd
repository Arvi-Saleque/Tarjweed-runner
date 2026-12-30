extends Node3D
## Animals - the living creatures of the countryside: ducks and ducklings, hens,
## goats, cows, a cat, birds, butterflies, fish (tools/blender/animals).
##
## Cheap on purpose: every kind is one MultiMesh, however many there are. The
## graphics chip bends the bodies itself from a picture of bone matrices
## (assets/premium/animals/<kind>.res), so there is no Skeleton3D, no
## AnimationPlayer and no work per bone on the phone's processor. This script
## only decides who does what: it writes one place and two picture rows per
## animal. It stops with the stage it stands in (hidden or paused).
##
## The people of the village (tools/blender/people) live here too: the same
## shader, one picture of bones for all grown-ups and one for all children, one
## picture of cloth and skin for everybody.
##
## add() makes an animal and gives back its Dictionary; "do" says how it lives:
##   roam   walks about in a round of its own: stands, looks, eats, walks on
##   follow keeps behind another animal (ducklings, chicks, a calf)
##   swim   paddles along a closed line of points
##   perch  a bird that rests on its spots and flies from one to the next
##   flit   a butterfly between flowers
##   leap   a fish that jumps out of the water now and then
##   stay   stands where it is and goes through its "clips"
##   route  walks a line of points, waits out of sight, and comes again
##   ride   stays on something that moves (a boat), going through its "clips"
##   sail   a boat on the water: rocks, and goes round its "path" if it has one
##   soar   a bird high up, one of a flock, round a wide "path"
## "baked": true: its shadow lies in the light map of the room already.
## "far": true for somebody at a distance: the light model, thought about on every second frame.
##
## A stage is filled once: add() ..., then ready_up(). On the road (open = true,
## see RunLife) they come and go: forget() takes away those of a chunk, nobody
## behind the runner or beyond "reach" is moved or drawn, and who is far off has
## the light model and is moved on every second or fourth frame only.

const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const NatureMeshes = preload("res://scripts/world/nature_meshes.gd")
const PremiumMeshes = preload("res://scripts/world/premium_meshes.gd")
const DIR := "res://assets/premium/animals/"
const KINDS: Array[String] = ["duck", "duckling", "hen", "rooster", "chick", "cow", "calf", "goat", "kid", "cat",
	"egret", "sparrow", "seagull", "deer", "monkey", "butterfly", "fish", "crab", "ant"]
const PEOPLE_DIR := "res://assets/premium/people/"
## Everybody in the village -> how tall (1 = the model's own size), and the skeleton.
const PEOPLE := {"farmer": 1.0, "boatman": 1.02, "fisherman": 1.0, "imam": 1.03, "mother": 0.95, "shopkeeper": 0.98, "tea_seller": 0.99, "tea_worker": 0.94,
	"fruit_seller": 0.99, "elder": 0.96, "station_master": 1.03, "visitor_man": 1.01, "visitor_woman": 0.95, "student_boy": 1.0, "student_girl": 0.98, "visitor_child": 0.88,
	"book_elder": 1.0, "craftsman": 1.0, "scribe": 0.97, "hakim": 1.0, "rayhan": 1.02,
	"maktab_imam": 1.03, "maktab_boy": 1.0, "maktab_boy_b": 0.97, "maktab_girl": 0.98, "maktab_girl_b": 0.96}
const CHILDREN: Array[String] = ["rayhan", "student_boy", "student_girl", "visitor_child", "maktab_boy", "maktab_boy_b", "maktab_girl", "maktab_girl_b"]
## Boats are moved and drawn with the rest -> how far the model must turn to look ahead (+Z).
const BOATS := {"boat": -PI * 0.5, "sail_boat": -PI * 0.5, "sea_boat": -PI * 0.5, "market_boat": 0.0}
## How wide each one's soft shadow is (Low, metres); the others leave none.
const SHADOW := {"duckling": 0.24, "hen": 0.40, "rooster": 0.46, "chick": 0.22, "cow": 1.9, "calf": 1.0, "goat": 0.85, "kid": 0.45,
	"cat": 0.50, "egret": 0.42, "sparrow": 0.24, "seagull": 0.50, "deer": 1.0, "monkey": 0.6, "crab": 0.5, "ant": 0.52}
## Seconds in which one clip melts into the next.
const BLEND := 0.22
const FPS := 15.0

const SHADER := """
shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform sampler2D bones : filter_nearest, repeat_disable;
uniform sampler2D paint : source_color, filter_linear_mipmap, repeat_disable, hint_default_white;
varying flat float plain;
varying vec3 tint;
mat4 bone(int b, int row) {
	return mat4(texelFetch(bones, ivec2(b * 3, row), 0), texelFetch(bones, ivec2(b * 3 + 1, row), 0), texelFetch(bones, ivec2(b * 3 + 2, row), 0), vec4(0.0));
}
void vertex() {
	// UV2: the two bones and the first one's share. INSTANCE_CUSTOM: two rows of the picture and how far between them.
	int pair = int(UV2.x + 0.5);
	int a = pair % 64;
	int b = pair / 64;
	int r0 = int(INSTANCE_CUSTOM.x + 0.5);
	int r1 = int(INSTANCE_CUSTOM.y + 0.5);
	float f = INSTANCE_CUSTOM.z;
	mat4 m = (bone(a, r0) * (1.0 - f) + bone(a, r1) * f) * UV2.y;
	if (UV2.y < 0.99) {
		m += (bone(b, r0) * (1.0 - f) + bone(b, r1) * f) * (1.0 - UV2.y);
	}
	VERTEX = (vec4(VERTEX, 1.0) * m).xyz;
	NORMAL = normalize((vec4(NORMAL, 0.0) * m).xyz);
	plain = step(0.5, COLOR.a);
	// The Compatibility renderer paints in sRGB numbers already.
	tint = OUTPUT_IS_SRGB ? COLOR.rgb : pow(COLOR.rgb, vec3(2.2));
}
void fragment() {
	ALBEDO = tint * mix(texture(paint, UV).rgb, vec3(1.0), plain);
	ROUGHNESS = 0.9;
	SPECULAR = 0.15;
}
"""

static var _models: Dictionary = {}
static var _looks: Dictionary = {}
static var _shader: Shader

var list: Array[Dictionary] = []
var _herds: Dictionary = {}     # kind -> {node, buffer}
var _blobs: MultiMeshInstance3D # round soft shadows (Low has no sun shadows)
var _rng := RandomNumberGenerator.new()
var t: float = 0.0
## Low moves them 30 times a second at most, however fast the screen is.
var _pace: float = 0.030 if GraphicsSettings.get_level() == "low" else 0.0
var _owed: float = 0.0
var _turn: int = 0
var _frame: int = 0
## On the road: where the runner is (in this node's space), and how far ahead anybody is worth drawing.
var open: bool = false
## The place has no sun shadows (they are painted on its ground): soft spots on every level.
var painted_shadows: bool = false
var eye := Vector3.ZERO
var reach: float = 60.0
## Metres ahead from which the light model is enough: those are moved and sent
## to the graphics chip on every second frame, and beyond FAR on every fourth.
const NEAR := 15.0
const FAR := 32.0
var _wakes: MultiMeshInstance3D   # rings and wakes on the water (open only)
var _rings: Array = []            # [place, age] of splashes
var wake_y: float = 0.07           # they lie flat, whatever rocks on the water


## Mesh, material and clips of a kind, loaded once. far: the light model on every level.
static func model(kind: String, far: bool = false) -> Dictionary:
	var low: bool = far or GraphicsSettings.get_level() == "low"
	var key := kind + ("_low" if low else "")
	if _models.has(key):
		return _models[key]
	if BOATS.has(kind):
		_models[key] = {"mesh": PremiumMeshes.get_mesh(kind), "clips": {"idle": [0.0, 1.0]}}
		return _models[key]
	var person := PEOPLE.has(kind)
	var root := (load((PEOPLE_DIR if person else DIR) + key + ".glb") as PackedScene).instantiate()
	var mesh := (root.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh as ArrayMesh
	root.free()
	var look := _look(kind if not person else ("rig_child" if CHILDREN.has(kind) else "rig_grown"), person)
	mesh.surface_set_material(0, look["material"])
	_models[key] = {"mesh": mesh, "clips": look["clips"]}
	return _models[key]


## The material and the clips that go with a picture of bones.
static func _look(bones: String, person: bool) -> Dictionary:
	if _looks.has(bones):
		return _looks[bones]
	var dir := PEOPLE_DIR if person else DIR
	var paint := dir + ("T_People.png" if person else "T_%s.png" % bones)
	var picture := load(dir + bones + ".res") as Image
	var material := ShaderMaterial.new()
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	material.shader = _shader
	material.set_shader_parameter("bones", ImageTexture.create_from_image(picture))
	if ResourceLoader.exists(paint):
		material.set_shader_parameter("paint", load(paint))
	_looks[bones] = {"material": material, "clips": picture.get_meta("clips")}
	return _looks[bones]


## Puts an animal in the world. more: whatever its way of life needs (see below).
func add(kind: String, at: Vector3, life: String, more: Dictionary = {}) -> Dictionary:
	var one := {"kind": kind, "pos": at, "home": at, "yaw": _rng.randf() * TAU, "size": 1.0, "do": life, "clip": "", "time": 0.0,
		"from": -1, "melt": 1.0, "tempo": _rng.randf_range(0.88, 1.10), "near": float(SHADOW.get(kind, 0.62 if PEOPLE.has(kind) else 0.0)) * 0.42, "wait": _rng.randf_range(0.5, 4.0), "going": false, "pitch": 0.0, "roll": 0.0, "speed": 1.0, "index": 0}
	one.merge(more, true)
	one["size"] = float(one["size"]) * float(PEOPLE.get(kind, 1.0))
	one["near"] = float(one["near"]) * float(one["size"])
	one["turn"] = float(BOATS.get(kind, 0.0))
	one["all"] = model(kind, one.get("far", false))["clips"]
	one["live"] = Callable(self, "_" + life)
	one["owed"] = 0.0
	one["grown"] = 1.0
	var cell := PackedFloat32Array()
	cell.resize(20)
	var tint: Color = one.get("tint", Color.WHITE)
	for c in 4:
		cell[12 + c] = tint[c]
	one["cell"] = cell
	var herd := _herd(kind, one.get("far", false))
	one["herds"] = [herd, _herd(kind, true) if open else herd]
	list.append(one)
	# Nobody moves in step with anybody else.
	play(one, str(one.get("first", _rest_clip(one))))
	one["time"] = _rng.randf() * 3.0
	one["melt"] = 1.0
	return one


## One draw call for all of a kind; the far ones have a light model of their own.
func _herd(kind: String, far: bool) -> Dictionary:
	var light := far
	far = far and not BOATS.has(kind) and GraphicsSettings.get_level() != "low"
	var key := kind + ("_far" if light else "")
	if not _herds.has(key):
		var node := _multi(model(kind, far)["mesh"])
		node.name = key.capitalize()
		node.multimesh.use_custom_data = true
		node.multimesh.use_colors = true
		if open and (far or not _casts()):
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Half of the far lists take turns with the other half.
		_herds[key] = {"node": node, "buffer": PackedFloat32Array(), "far": light, "phase": _herds.size(), "due": true}
	return _herds[key]


func _multi(mesh: Mesh) -> MultiMeshInstance3D:
	var node := MultiMeshInstance3D.new()
	node.multimesh = MultiMesh.new()
	node.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	node.multimesh.mesh = mesh
	# Without one the engine measures every instance again on every refill.
	node.multimesh.custom_aabb = AABB(Vector3(-130, -5, -80), Vector3(260, 50, 120))
	node.custom_aabb = AABB(Vector3(-130, -5, -80), Vector3(260, 50, 120))
	node.set_meta("moves", true)
	add_child(node)
	return node


## Real shadows: in the stages on Medium and High, on the road on High only (as the houses there).
func _casts() -> bool:
	if painted_shadows:
		return false
	return GraphicsSettings.get_level() == "high" and not OS.has_feature("mobile") if open else GraphicsSettings.get_level() != "low"


## Call once, after the last add() (on the road: before the first).
func ready_up() -> void:
	if not _casts():
		if _blobs:   # (called again when more have come)
			_blobs.queue_free()
		_blobs = _multi(NatureMeshes.shadow_mesh())
		_blobs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if open:
		_wakes = NatureMeshes.ripples(0)
		_wakes.custom_aabb = AABB(Vector3(-130, -5, -80), Vector3(260, 50, 120))
		add_child(_wakes)
	_step(0.0)


## Takes away everybody who belongs to a piece of the road (null: everybody).
func forget(chunk: Node3D = null) -> void:
	list = list.filter(func(one: Dictionary) -> bool: return chunk != null and one.get("chunk") != chunk)


## A ring on the water where something went in or out.
func ring(at: Vector3) -> void:
	_rings.append([at, 0.0])


func has_clip(one: Dictionary, clip: String) -> bool:
	return (one["all"] as Dictionary).has(clip)


## Starts a clip; the old pose melts into it.
func play(one: Dictionary, clip: String) -> void:
	if one["clip"] == clip or not has_clip(one, clip):
		return
	if one["clip"] != "":
		one["from"] = _row(one)
		one["melt"] = 0.0
	one["clip"] = clip
	one["time"] = 0.0
	one["row"] = one["all"][clip][0]
	one["rows"] = one["all"][clip][1]


func clip_length(one: Dictionary) -> float:
	return float(one["rows"]) / FPS


func _row(one: Dictionary) -> int:
	return int(one["row"]) + int(float(one["time"]) * FPS) % int(one["rows"])


func _rest_clip(one: Dictionary) -> String:
	return {"swim": "swim", "leap": "leap", "flit": "fly", "soar": "fly"}.get(one["do"], "idle")


func _process(delta: float) -> void:
	# A stage that is put away keeps a picture of 2 x 2 dots: nobody looks.
	_owed += delta
	if _owed < _pace or not is_visible_in_tree() or get_viewport().get_visible_rect().size.x <= 8.0:
		return
	_step(minf(_owed, 0.1))
	_owed = 0.0


func _step(delta: float) -> void:
	t += delta
	_frame += 1
	for herd: Dictionary in _herds.values():
		herd["due"] = not herd["far"] or (_frame + int(herd["phase"])) % 2 == 0 or delta == 0.0
		if herd["due"]:
			herd["buffer"] = PackedFloat32Array()
	var blobs := PackedFloat32Array()
	var wakes := PackedFloat32Array()
	if not open:
		_make_room(delta)
	for i in list.size():
		var one := list[i]
		var light := 0
		var rest := false
		if open:
			var ahead := eye.z - (one["pos"] as Vector3).z
			if ahead < -6.0 or ahead > float(one.get("reach", reach)):
				continue
			light = int(ahead > NEAR)
			rest = ahead > FAR and (_frame / 2 + i) % 2 == 0
			# Far away they grow out of the haze instead of popping up.
			one["grown"] = clampf((float(one.get("reach", reach)) - ahead) * 0.16, 0.05, 1.0)
		var herd: Dictionary = one["herds"][light]
		one["owed"] = float(one["owed"]) + delta
		if herd["due"]:
			var cell: PackedFloat32Array = one["cell"]
			if not rest or cell[0] == 0.0 and cell[2] == 0.0:
				(one["live"] as Callable).call(one, one["owed"])
				_write(one, cell, one["owed"])
				one["owed"] = 0.0
			# (A cast with "as" would fill a copy.)
			var into: PackedFloat32Array = herd["buffer"]
			into.append_array(cell)
		if _blobs:
			_add_blob(one, blobs)
		if _wakes and one.has("wake"):
			_add_wake(wakes, one["pos"], float(one["yaw"]) - PI * 0.5, one["wake"], float(i), 1.0 if one.has("path") else 0.0)
	for herd: Dictionary in _herds.values():
		if herd["due"]:
			_send(herd["node"], herd["buffer"], 20)
	if _blobs:
		_send(_blobs, blobs, 12)
	if _wakes:
		for i in range(_rings.size() - 1, -1, -1):
			_rings[i][1] += delta
			if _rings[i][1] > 1.1:
				_rings.remove_at(i)
			else:
				_add_wake(wakes, _rings[i][0], 0.0, 0.5 + 1.6 * float(_rings[i][1]), 0.0, 0.0)
		_send(_wakes, wakes, 16)


## Hands a list over; the MultiMesh grows when it must, and never shrinks.
func _send(node: MultiMeshInstance3D, buffer: PackedFloat32Array, stride: int) -> void:
	var count := buffer.size() / stride
	node.visible = count > 0
	if count == 0:
		return
	var mm := node.multimesh
	if count > mm.instance_count:
		mm.instance_count = count + (count / 2 if open else 0)
	if open:
		node.custom_aabb.position.z = eye.z - 100.0
	buffer.resize(mm.instance_count * stride)
	mm.buffer = buffer
	mm.visible_instance_count = count


func _add_blob(one: Dictionary, blobs: PackedFloat32Array) -> void:
	if one["going"] and one["do"] == "perch" or one.get("wet", false) or one.get("baked", false) or one["do"] in ["swim", "leap", "flit", "ride", "sail", "soar"]:
		return
	var wide := float(SHADOW.get(one["kind"], 0.62)) * float(one["size"])
	var pos: Vector3 = one["pos"]
	var c := cos(float(one["yaw"])) * wide
	var s := sin(float(one["yaw"])) * wide
	blobs.append_array(PackedFloat32Array([c, 0.0, s * 1.2, pos.x, 0.0, 1.0, 0.0, pos.y + 0.02, -s, 0.0, c * 1.2, pos.z]))


func _add_wake(wakes: PackedFloat32Array, pos: Vector3, yaw: float, size: float, phase: float, behind: float) -> void:
	var c := cos(yaw) * size
	var s := sin(yaw) * size
	wakes.append_array(PackedFloat32Array([c, 0.0, s, pos.x, 0.0, 1.0, 0.0, wake_y, -s, 0.0, c, pos.z, 0.37 * phase, behind, 0.0, 0.0]))


## 12 numbers of place, 4 of tint (they stay), 4 for the picture rows.
func _write(one: Dictionary, buffer: PackedFloat32Array, delta: float) -> void:
	var time: float = one["time"] + delta * float(one["speed"]) * float(one["tempo"])
	one["time"] = time
	var first: float = one["row"]
	var rows: float = one["rows"]
	var at := fposmod(time * FPS, rows)
	var whole := floorf(at)
	var row := first + whole
	var next := first + (whole + 1.0 if whole + 1.0 < rows else 0.0)
	var mix := at - whole
	var melt: float = one["melt"]
	if melt < 1.0:
		melt = minf(1.0, melt + delta / BLEND)
		one["melt"] = melt
		next = row
		row = one["from"]
		mix = smoothstep(0.0, 1.0, melt)
	var size: float = float(one["size"]) * float(one["grown"])
	var pos: Vector3 = one["pos"]
	var turn := Basis(Vector3.UP, one["yaw"])
	if one["pitch"] != 0.0 or one["roll"] != 0.0:
		turn = turn * Basis.from_euler(Vector3(one["pitch"], 0.0, one["roll"]))
	if one["turn"] != 0.0:
		turn = turn * Basis(Vector3.UP, one["turn"])
	var x := turn.x * size
	var y := turn.y * size
	var z := turn.z * size
	buffer[0] = x.x
	buffer[1] = y.x
	buffer[2] = z.x
	buffer[3] = pos.x
	buffer[4] = x.y
	buffer[5] = y.y
	buffer[6] = z.y
	buffer[7] = pos.y
	buffer[8] = x.z
	buffer[9] = y.z
	buffer[10] = z.z
	buffer[11] = pos.z
	buffer[16] = row
	buffer[17] = next
	buffer[18] = mix


# =============================================================================
# Ways of life
# =============================================================================

func _turn_to(one: Dictionary, to: Vector3, delta: float, quick: float = 4.0) -> void:
	var way := to - (one["pos"] as Vector3)
	if Vector2(way.x, way.z).length() > 0.001:
		one["yaw"] = lerp_angle(float(one["yaw"]), atan2(way.x, way.z), 1.0 - exp(-quick * delta))


## Metres a second at which the feet of a clip move (a crab has no such number).
func _pace_of(one: Dictionary, clip: String) -> float:
	var clips: Array = one["all"][clip]
	return float(clips[2]) if clips.size() > 2 else 0.35


## One step on foot, at the speed the clip's feet move. True when it has arrived.
func _walk(one: Dictionary, to: Vector3, delta: float, hurry: float = 1.0) -> bool:
	var pos: Vector3 = one["pos"]
	var way := Vector3(to.x - pos.x, 0.0, to.z - pos.z)
	if way.length() < 0.06:
		one["speed"] = 1.0
		return true
	play(one, "walk")
	one["speed"] = hurry
	_turn_to(one, to, delta, 5.0)
	var step := _pace_of(one, "walk") * float(one["size"]) * float(one["tempo"]) * hurry * delta
	# Forward, not sideways: it curves round as it turns.
	var ahead := Vector3(sin(one["yaw"]), 0.0, cos(one["yaw"]))
	one["pos"] = pos + (ahead.lerp(way.normalized(), 0.35)).normalized() * minf(step, way.length())
	return false


func _stay(one: Dictionary, delta: float) -> void:
	one["wait"] = float(one["wait"]) - delta
	if float(one["wait"]) > 0.0:
		return
	var clips: Array = one.get("clips", ["idle"])
	play(one, clips[_rng.randi() % clips.size()])
	one["wait"] = clip_length(one) * float(_rng.randi_range(1, 2))


## path: points to walk along (their heights count). walk: the clip. pause: [shortest, longest] seconds out of
## sight before it starts again (back: a clip = it stays in sight, does that, and walks the same way back). lag: seconds it sets out after the others.
func _route(one: Dictionary, delta: float) -> void:
	var path: Array = one["path"]
	if not one["going"]:
		one["left"] = float(one.get("left", one.get("lag", 0.0))) - delta
		if not one.has("back"):
			one["pos"] = (path[0] as Vector3) + Vector3(0, -50, 0)
		if float(one["left"]) <= 0.0:
			one["going"] = true
			one["index"] = 1
			one["pos"] = path[0]
			if not one.has("back"):
				_turn_to(one, path[1], 1.0, 100.0)
				one["clip"] = ""
			play(one, str(one.get("walk", "walk")))
		return
	var to: Vector3 = path[one["index"]]
	var pos: Vector3 = one["pos"]
	var way := to - pos
	var step := _pace_of(one, one["clip"]) * float(one["size"]) * float(one["tempo"]) * delta
	_turn_to(one, to, delta, 3.5)
	if way.length() <= step + 0.02:
		one["index"] = int(one["index"]) + 1
		if int(one["index"]) >= path.size():
			one["going"] = false
			var pause: Array = one.get("pause", [8.0, 16.0])
			one["left"] = _rng.randf_range(pause[0], pause[1])
			if one.has("back"):
				path.reverse()
				play(one, one["back"])
		return
	one["pos"] = pos + way.normalized() * step


## on: the node it stands on, or a boat of ours. at: where on it. face: which way (degrees round, seen from the node).
func _ride(one: Dictionary, delta: float) -> void:
	if one["on"] is Dictionary:
		var boat: Dictionary = one["on"]
		var round: float = float(boat["yaw"]) + float(boat["turn"])
		one["pos"] = (boat["pos"] as Vector3) + Basis(Vector3.UP, round) * ((one["at"] as Vector3) * float(boat["size"]))
		one["yaw"] = round + deg_to_rad(float(one.get("face", 0.0)))
		_stay(one, delta)
		return
	var on: Node3D = one["on"]
	var where := on.global_transform if on.is_inside_tree() else on.transform
	one["pos"] = global_transform.affine_inverse() * (where * (one["at"] as Vector3)) if is_inside_tree() else where * (one["at"] as Vector3)
	one["yaw"] = on.rotation.y + deg_to_rad(float(one.get("face", 0.0)))
	_stay(one, delta)


## path: a closed line on the water (none: it lies at anchor). pace: metres a second.
## steady: pushed to and fro with a pole, it never turns. It rocks, each in its own time.
func _sail(one: Dictionary, delta: float) -> void:
	var own: float = float(one["home"].x) + float(one["home"].z)
	if one.has("path"):
		one["along"] = fposmod(float(one.get("along", 0.0)) + float(one.get("pace", 0.7)) * delta, _length(one))
		var here := _on_path(one["path"], float(one["along"]))
		one["pos"] = here[0]
		if not one.has("steady"):
			one["yaw"] = lerp_angle(float(one["yaw"]), atan2(here[1].x, here[1].z), 1.0 - exp(-0.9 * delta) if delta > 0.0 else 1.0)
	one["pos"].y = float(one["home"].y) + 0.03 * sin(t * 1.5 + own)
	one["roll"] = 0.030 * sin(t * 1.15 + own * 1.7)
	one["pitch"] = 0.016 * sin(t * 0.9 + own * 0.6)


## path: a wide closed line in the air. along: where on it. aside: its place in the flock.
func _soar(one: Dictionary, delta: float) -> void:
	one["along"] = fposmod(float(one["along"]) + float(one.get("pace", 4.0)) * delta, _length(one))
	var here := _on_path(one["path"], float(one["along"]))
	var yaw := atan2(here[1].x, here[1].z)
	one["roll"] = lerpf(float(one["roll"]), clampf(-angle_difference(float(one["yaw"]), yaw) * 5.0, -0.4, 0.4), 1.0 - exp(-3.0 * delta))
	one["yaw"] = yaw
	one["pos"] = here[0] + Basis(Vector3.UP, yaw) * (one.get("aside", Vector3.ZERO) as Vector3) + Vector3(0, 0.25 * sin(t * 0.8 + float(one["along"])), 0)
	one["wait"] = float(one["wait"]) - delta
	if float(one["wait"]) <= 0.0:
		play(one, "glide" if one["clip"] == "fly" else "fly")
		one["wait"] = _rng.randf_range(1.5, 4.0)


## round: how far from home it goes. spots: where it may stand (else anywhere in the round).
func _roam(one: Dictionary, delta: float) -> void:
	if one["going"]:
		# It halts on the way now and then, as if it had heard something.
		if _rng.randf() < 0.05 * delta:
			one["going"] = false
			one["speed"] = 1.0
			play(one, "idle")
			one["wait"] = _rng.randf_range(1.0, 2.5)
			return
		if _walk(one, one["to"], delta):
			one["going"] = false
			play(one, "eat" if _rng.randf() < float(one.get("hungry", 0.6)) else "idle")
			one["wait"] = clip_length(one) * float(_rng.randi_range(1, 2))
		return
	one["wait"] = float(one["wait"]) - delta
	if one.has("friend"):
		_turn_to(one, one["friend"]["pos"], delta, 1.6)
	if float(one["wait"]) > 0.0:
		return
	one.erase("friend")
	if _rng.randf() < 0.3 and _greet(one):
		return
	var other: Array = one.get("clips", [])
	if not other.is_empty() and _rng.randf() < 0.35:
		play(one, other[_rng.randi() % other.size()])
		one["wait"] = clip_length(one)
		return
	var reach: float = one.get("round", 1.5)
	var a := _rng.randf() * TAU
	one["to"] = (one["spots"] as Array).pick_random() if one.has("spots") else (one["home"] as Vector3) + Vector3(cos(a), 0, sin(a)) * reach * sqrt(_rng.randf())
	one["going"] = _is_free(one, one["to"])


## Whoever leaves while two are looking at each other: each stands in the book of the other, so neither would ever be let go.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		for one in list:
			one.erase("friend")


## Two that stand near each other turn, look at each other for a while, and go on.
func _greet(one: Dictionary) -> bool:
	for other in list:
		if other != one and other["do"] in ["roam", "stay"] and PEOPLE.has(other["kind"]) == PEOPLE.has(one["kind"]) and not other["going"] and (other["pos"] as Vector3).distance_to(one["pos"]) < 4.0:
			for pair: Array in [[one, other], [other, one]]:
				if pair[0]["do"] == "roam":
					pair[0]["friend"] = pair[1]
					play(pair[0], "idle")
					pair[0]["wait"] = _rng.randf_range(2.5, 4.5)
			return true
	return false


func _is_free(one: Dictionary, spot: Vector3) -> bool:
	for other in list:
		if other != one and float(other["near"]) > 0.0 and (other["pos"] as Vector3).distance_to(spot) < float(one["near"]) + float(other["near"]):
			return false
	return true


## Nobody stands in anybody: each frame one of them looks round and steps aside.
func _make_room(delta: float) -> void:
	if list.is_empty():
		return
	_turn = (_turn + 1) % list.size()
	var one := list[_turn]
	if float(one["near"]) <= 0.0 or one["do"] in ["stay", "route", "ride"] or one.get("wet", false) or (one["do"] == "perch" and one["going"]):
		return
	var pos: Vector3 = one["pos"]
	for other in list:
		if other == one or float(other["near"]) <= 0.0 or absf((other["pos"] as Vector3).y - pos.y) > 0.5:
			continue
		var gap := pos - (other["pos"] as Vector3)
		gap.y = 0.0
		var short := float(one["near"]) + float(other["near"]) - gap.length()
		if short > 0.0:
			pos += (gap.normalized() if gap.length() > 0.01 else Vector3.RIGHT) * minf(short, delta * float(list.size()) * 0.5)
	one["pos"] = pos


## who: the animal in front. gap: how far behind. On the water it swims, on land it runs after.
func _follow(one: Dictionary, delta: float) -> void:
	var who: Dictionary = one["who"]
	var gap: float = one["gap"]
	var trail: Array = who.get_or_add("trail", [])
	if one.get("leads", false) and (trail.is_empty() or (trail[-1] as Vector3).distance_to(who["pos"]) > 0.08):
		trail.append(who["pos"])
		if trail.size() > 60:
			trail.pop_front()
	# Walk back along the mother's way until the gap is reached.
	var to: Vector3 = who["pos"]
	var left := gap
	for i in range(trail.size() - 1, -1, -1):
		var d := to.distance_to(trail[i])
		to = trail[i]
		left -= d
		if left <= 0.0:
			break
	if left > 0.0:   # no way behind it yet: straight behind its back
		to -= Vector3(sin(who["yaw"]), 0, cos(who["yaw"])) * left
	to += Vector3(cos(one["yaw"]), 0, -sin(one["yaw"])) * float(one.get("aside", 0.0))
	var pos: Vector3 = one["pos"]
	var far := Vector2(to.x - pos.x, to.z - pos.z).length()
	if has_clip(one, "swim") and one.get("wet", false):
		_turn_to(one, to if far > 0.1 else who["pos"], delta, 5.0)
		one["pos"] = pos.lerp(Vector3(to.x, float(one["home"].y) + 0.012 * sin(t * 2.6 + gap * 5.0), to.z), 1.0 - exp(-2.2 * delta))
		one["speed"] = clampf(0.8 + far * 1.4, 0.8, 1.8)
		return
	if far > float(one.get("slack", 0.35)) or (one["going"] and far > 0.12):
		one["going"] = true
		_walk(one, to, delta, clampf(0.9 + far * 0.9, 0.9, 2.2))
		return
	if one["going"]:
		one["going"] = false
		one["speed"] = 1.0
		one["wait"] = 0.0
	one["wait"] = float(one["wait"]) - delta
	if float(one["wait"]) <= 0.0:
		var clips: Array = one.get("clips", ["idle", "eat", "eat"])
		play(one, clips[_rng.randi() % clips.size()])
		one["wait"] = clip_length(one)


## path: a closed line on the water. pace: metres a second. Now and then it stops to dabble.
func _swim(one: Dictionary, delta: float) -> void:
	var path: Array = one["path"]
	one["wait"] = float(one["wait"]) - delta
	var still: bool = one["clip"] == "dabble"
	if float(one["wait"]) <= 0.0:
		if still or not has_clip(one, "dabble"):
			play(one, "swim")
			one["wait"] = _rng.randf_range(7.0, 13.0)
		else:
			play(one, "dabble")
			one["wait"] = clip_length(one)
	one["pace_now"] = lerpf(float(one.get("pace_now", 0.0)), 0.0 if still else float(one.get("pace", 0.35)), 1.0 - exp(-2.0 * delta))
	one["along"] = fposmod(float(one.get("along", 0.0)) + float(one["pace_now"]) * delta, _length(one))
	var here := _on_path(path, float(one["along"]))
	one["yaw"] = lerp_angle(float(one["yaw"]), atan2(here[1].x, here[1].z), 1.0 - exp(-3.0 * delta) if delta > 0.0 else 1.0)
	one["pos"] = here[0] + Vector3(0, 0.012 * sin(t * 2.2 + float(one["home"].x)), 0)


func _length(one: Dictionary) -> float:
	if not one.has("length"):
		var path: Array = one["path"]
		var sum := 0.0
		for i in path.size():
			sum += (path[i] as Vector3).distance_to(path[(i + 1) % path.size()])
		one["length"] = sum
	return one["length"]


## [place, way] at so many metres along a closed line, softly round its corners.
static func _on_path(path: Array, along: float) -> Array:
	var n := path.size()
	for i in n:
		var a: Vector3 = path[i]
		var b: Vector3 = path[(i + 1) % n]
		var d := a.distance_to(b)
		if along <= d:
			var f := along / maxf(d, 0.001)
			var p: Vector3 = path[(i + n - 1) % n]
			var q: Vector3 = path[(i + 2) % n]
			var at := a.cubic_interpolate(b, p, q, f)
			return [at, a.cubic_interpolate(b, p, q, minf(f + 0.05, 1.05)) - at]
		along -= d
	return [path[0], (path[1] as Vector3) - (path[0] as Vector3)]


## spots: where it sits. rest: [shortest, longest] seconds. glides: 0..1 of the way with still wings.
## bend 0: it flies straight.
func _perch(one: Dictionary, delta: float) -> void:
	var spots: Array = one["spots"]
	if one["going"]:
		var from: Vector3 = one["home"]
		var to: Vector3 = one["to"]
		one["f"] = minf(1.0, float(one["f"]) + delta / float(one["trip"]))
		var f := float(one["f"])
		var s := f * f * (3.0 - 2.0 * f)
		var before: Vector3 = one["pos"]
		var way := to - from
		var side := Vector3(way.z, 0.0, -way.x).normalized() * float(one["bow"])
		one["pos"] = from.lerp(to, s) + side * sin(PI * s) + Vector3(0, float(one["rise"]) * sin(PI * pow(s, 0.8)), 0)
		var move: Vector3 = (one["pos"] as Vector3) - before
		if move.length() > 0.0005:
			var yaw := atan2(move.x, move.z)
			one["roll"] = lerpf(float(one["roll"]), clampf(-angle_difference(float(one["yaw"]), yaw) * 6.0, -0.5, 0.5), 1.0 - exp(-4.0 * delta))
			one["yaw"] = lerp_angle(float(one["yaw"]), yaw, 1.0 - exp(-7.0 * delta))
			one["pitch"] = lerpf(float(one["pitch"]), clampf(-atan2(move.y, Vector2(move.x, move.z).length()) * 0.6, -0.5, 0.5), 1.0 - exp(-5.0 * delta))
		var gliding: float = one.get("glides", 0.0)
		play(one, "glide" if f > 0.35 and f < 0.35 + 0.6 * gliding else "fly")
		one["speed"] = float(one.get("beat", 1.0))
		if f >= 1.0:
			one["going"] = false
			one["home"] = to
			one["pos"] = to
			one["speed"] = 1.0
			play(one, "idle")
			var rest: Array = one.get("rest", [4.0, 9.0])
			one["left"] = _rng.randf_range(rest[0], rest[1])
			one["wait"] = 1.0
		return
	one["pitch"] = move_toward(float(one["pitch"]), 0.0, delta * 2.0)
	one["roll"] = move_toward(float(one["roll"]), 0.0, delta * 2.0)
	one["left"] = float(one.get("left", _rng.randf_range(1.0, 8.0))) - delta
	one["wait"] = float(one["wait"]) - delta
	if float(one["wait"]) <= 0.0:
		var clips: Array = one.get("clips", ["idle", "eat"])
		play(one, clips[_rng.randi() % clips.size()])
		one["wait"] = clip_length(one)
	if float(one["left"]) <= 0.0:
		fly(one, spots[_rng.randi() % spots.size()])


## Sends a perching bird off to a place (nothing happens if it is there already).
func fly(one: Dictionary, to: Vector3) -> void:
	if one["going"] or to.distance_to(one["pos"]) < 0.4:
		one["left"] = 1.0
		return
	var far := to.distance_to(one["pos"])
	one["home"] = one["pos"]
	one["to"] = to
	one["f"] = 0.0
	one["trip"] = clampf(far / float(one.get("pace", 3.4)), 0.8, 9.0)
	one["rise"] = float(one.get("lift", 0.16)) * far + 0.35
	one["bow"] = _rng.randf_range(-0.18, 0.18) * far * float(one.get("bend", 1.0))
	one["going"] = true


## flowers: where it lands. It wavers through the air, sits, opens and shuts its wings.
func _flit(one: Dictionary, delta: float) -> void:
	if not one.has("to"):
		one["to"] = one["pos"]
		one["left"] = 0.0
	if one["going"]:
		one["f"] = minf(1.0, float(one["f"]) + delta / float(one["trip"]))
		var f := float(one["f"])
		var air := sin(PI * f)
		var before: Vector3 = one["pos"]
		one["pos"] = (one["home"] as Vector3).lerp(one["to"], f * f * (3.0 - 2.0 * f)) + Vector3(0.45 * float(one.get("bend", 1.0)) * sin(t * 2.1 + float(one["trip"])), 0.55 + 0.22 * sin(t * 3.7), 0.40 * cos(t * 1.7)) * air
		var move: Vector3 = (one["pos"] as Vector3) - before
		one["yaw"] = lerp_angle(float(one["yaw"]), atan2(move.x, move.z), 1.0 - exp(-4.0 * delta))
		one["pitch"] = -0.35 * air
		if f >= 1.0:
			one["going"] = false
			one["home"] = one["to"]
			one["left"] = _rng.randf_range(2.0, 6.0)
			play(one, "rest")
		return
	one["left"] = float(one["left"]) - delta
	if float(one["left"]) <= 0.0:
		var flowers: Array = one["flowers"]
		one["to"] = flowers[_rng.randi() % flowers.size()]
		one["f"] = 0.0
		one["trip"] = clampf((one["to"] as Vector3).distance_to(one["pos"]) / 0.9, 1.6, 7.0)
		one["going"] = true
		play(one, "fly")


## spots: [from, to] pairs on the water. every: [shortest, longest] seconds. splash: called with the place.
func _leap(one: Dictionary, delta: float) -> void:
	if one["going"]:
		one["f"] = minf(1.0, float(one["f"]) + delta / 0.95)
		var f := float(one["f"])
		var from: Vector3 = one["home"]
		var to: Vector3 = one["to"]
		var high: float = one.get("high", 1.0)
		one["pos"] = from.lerp(to, f) + Vector3(0, 4.0 * high * f * (1.0 - f) - 0.25, 0)
		one["yaw"] = atan2(to.x - from.x, to.z - from.z)
		one["pitch"] = -atan2(4.0 * high * (1.0 - 2.0 * f), maxf(0.1, from.distance_to(to)))
		if f >= 1.0:
			one["going"] = false
			one["pos"] = to + Vector3(0, -3.0, 0)
			_splash(one, to)
			var every: Array = one.get("every", [5.0, 11.0])
			one["wait"] = _rng.randf_range(every[0], every[1])
		return
	one["pos"] = (one["home"] as Vector3) + Vector3(0, -3.0, 0)
	one["wait"] = float(one["wait"]) - delta
	if float(one["wait"]) <= 0.0:
		jump(one)


func jump(one: Dictionary) -> void:
	if one["going"]:
		return
	var spot: Array = (one["spots"] as Array).pick_random()
	one["home"] = spot[0]
	one["to"] = spot[1]
	one["f"] = 0.0
	one["going"] = true
	_splash(one, spot[0])


func _splash(one: Dictionary, at: Vector3) -> void:
	if one.has("splash"):
		(one["splash"] as Callable).call(at)
	elif open:
		ring(at)
