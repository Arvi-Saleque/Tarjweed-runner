extends Node3D
## KidCharacter - root of a premium character model (assets/premium/characters):
## the boy, the girl and Doel.
##
## The scene file only names the model files; the model is added when the
## scene is instantiated (before anyone looks for its AnimationPlayer):
##   - `model`, or `model_low` on the "low" graphics level (2 GB phones);
##   - `clips_scene`: the kids' shared clip library (one rig for every
##     outfit), put on an AnimationPlayer of the model. Doel keeps its own.
## The kids are scaled to the old runner models' size, so visual_scale in
## ThemeRegistry stays the same. Gameplay picks the clips by name as before.
##   - set_cloth_color(): PlayerOutfits tints the "Clothes" material (and the
##     girl's "Hijab" material with a pastel of the same colour).
##   - The eyes blink now and then.
##   - Each clip shows a face that suits it (FACE_FOR_ANIM).
##   - Looping clips are set to loop (the .import files are not in git).

const LOOPING: Array[String] = [
	"Idle", "Walk", "Run", "Sprint", "Jump_Idle", "Slide_Loop", "Sit", "Driving",
	"Talk", "Swim", "Push", "Carry", "Dance", "Wave", "Clap", "Think",
	"LookAround", "Fishing", "Cycling", "Rowing", "Reading", "Celebrate", "Victory",
	"Digging", "RideDrive", "MaktabRead", "MaktabSay", "MaktabListen", "MaktabJoy",
	# Doel
	"Fly", "Hover", "HeadTilt", "HappyJump", "WingCelebrate", "Sleep",
]

## Clip -> face. Faces are blend shapes on the Face mesh (Blink, Happy, Wide,
## Talk, Smile, Oh, BrowUp, BrowSad, BrowThink), weights 0..1.
const FACES: Dictionary = {
	"calm": {},
	"smile": {"Smile": 0.55, "BrowUp": 0.25},
	"happy": {"Happy": 1.0, "Smile": 1.0, "BrowUp": 0.5},
	"think": {"BrowThink": 1.0, "Oh": 0.25},
	"surprised": {"Wide": 1.0, "Oh": 1.0, "BrowUp": 1.0},
	"ouch": {"Happy": 0.0, "Blink": 0.8, "BrowSad": 1.0, "Oh": 0.6},
	"talk": {"Talk": 0.6, "BrowUp": 0.3},
	"focus": {"BrowThink": 0.5},
	"sleep": {"Blink": 1.0},
	"sad": {"Sad": 1.0, "BrowSad": 1.0},
}
const FACE_FOR_ANIM: Dictionary = {
	"Victory": "happy", "Celebrate": "happy", "Happy": "happy", "Dance": "happy",
	"Clap": "happy", "Wave": "smile", "Jump": "smile", "Jump_Start": "smile",
	"Jump_Idle": "smile", "Run": "smile", "Sprint": "smile", "Think": "think",
	"Hit_Knockback": "ouch", "Death": "ouch", "Talk": "talk", "Reading": "focus",
	"Fishing": "focus", "Digging": "focus", "PickUp": "focus", "Point": "smile",
	"LookAround": "smile", "MaktabRead": "smile", "MaktabSay": "talk", "MaktabListen": "smile", "MaktabJoy": "happy",
	"HappyJump": "happy", "WingCelebrate": "happy", "Surprise": "surprised",
	"Sleep": "sleep",
}

## How much white goes into the hijab colour (girl).
const HIJAB_PASTEL := 0.5
const GRAPHICS_SETTINGS := "res://scripts/settings/graphics_settings.gd"

## Model files (gltf/glb): detailed, and lighter for the "low" level.
@export_file("*.gltf", "*.glb") var model: String = ""
@export_file("*.gltf", "*.glb") var model_low: String = ""
## The shared clip library (empty: the model has its own clips).
@export_file("*.glb") var clips_scene: String = ""
@export var model_scale: float = 1.0
@export var model_rotation_y: float = 0.0

## clip library per clips_scene path, loaded once for every kid
static var _clip_libraries: Dictionary = {}
## model scenes already loaded (only the outfits in use: usually one), so a
## new screen does not parse the model again
static var _model_scenes: Dictionary = {}

@export var blink_every: Vector2 = Vector2(2.2, 4.8)
## Clip to play at start, for a model that nothing else animates.
@export var autoplay: String = ""
## Doel: plays "Fly" while the node moves fast and autoplay when it rests
## (the scenes move the bird themselves).
@export var auto_fly: bool = false

var _player: AnimationPlayer = null
var _face: MeshInstance3D = null
var _shape_idx: Dictionary = {}
var _target: Dictionary = {}
var _act_no: int = 0            # the gesture that goes on now (see act)
var _act_clip: String = ""
var _act_back: String = ""
var _blink_wait: float = 2.0
var _blink_t: float = -1.0
var _forced_face: String = ""
var _last_pos: Vector3 = Vector3.INF
var _speed: float = 0.0
var _idle_time: float = 0.0
var _smile_wait: float = 1.5   # a child that only stands there smiles now and then


func _notification(what: int) -> void:
	if what == NOTIFICATION_SCENE_INSTANTIATED:
		_add_model()


func _add_model() -> void:
	if model == "" or get_node_or_null("Model") != null:
		return
	var path := model
	if model_low != "" and _low_graphics() and ResourceLoader.exists(model_low):
		path = model_low
	var packed: PackedScene = _model_scenes.get(path)
	if packed == null:
		packed = load(path) as PackedScene
		if packed == null:
			return
		_model_scenes[path] = packed
	var node := packed.instantiate() as Node3D
	node.name = "Model"
	node.scale = Vector3.ONE * model_scale
	node.rotation.y = model_rotation_y
	add_child(node)
	if clips_scene == "":
		return
	var library := _clip_library(clips_scene)
	if library == null:
		return
	var anim_player := AnimationPlayer.new()
	anim_player.name = "AnimationPlayer"
	node.add_child(anim_player)
	anim_player.root_node = NodePath("..")
	anim_player.add_animation_library("", library)


## Gives back the models that were only tried on: all but `outfit_file`
## ("kid_lungi") are let go once nobody on the screen wears them.
static func forget_others(outfit_file: String) -> void:
	for path: String in _model_scenes.keys():
		if not path.get_file().begins_with(outfit_file + ".") and not path.get_file().begins_with(outfit_file + "_low"):
			_model_scenes.erase(path)


## The "low" graphics level (2 GB phones). Without the game's autoloads
## (a bare test) the detailed model is used.
static func _low_graphics() -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root.get_node_or_null("SaveManager") == null:
		return false
	return str(load(GRAPHICS_SETTINGS).call("get_level")) == "low"


static func _clip_library(path: String) -> AnimationLibrary:
	if _clip_libraries.has(path):
		return _clip_libraries[path]
	var library: AnimationLibrary = null
	var packed := load(path) as PackedScene if ResourceLoader.exists(path) else null
	if packed != null:
		var holder := packed.instantiate()
		for found in holder.find_children("*", "AnimationPlayer", true, false):
			library = (found as AnimationPlayer).get_animation_library("")
			break
		holder.free()
	_clip_libraries[path] = library
	return library


func _ready() -> void:
	for found in find_children("*", "AnimationPlayer", true, false):
		_player = found as AnimationPlayer
		break
	for found in find_children("*", "MeshInstance3D", true, false):
		var mi := found as MeshInstance3D
		if mi.mesh != null and mi.mesh.get_blend_shape_count() > 0:
			_face = mi
			for i in mi.mesh.get_blend_shape_count():
				_shape_idx[str(mi.mesh.get_blend_shape_name(i))] = i
			break
	if _player != null:
		for anim_name in LOOPING:
			if _player.has_animation(anim_name):
				_player.get_animation(anim_name).loop_mode = Animation.LOOP_LINEAR
		_player.current_animation_changed.connect(_on_animation_changed)
		if autoplay != "" and _player.has_animation(autoplay):
			_player.play(autoplay)
	_blink_wait = randf_range(blink_every.x, blink_every.y)


## Tints the cloth (the picked outfit colour). Each kid gets its own copy of
## the material so two kids on screen can wear different colours.
func set_cloth_color(color: Color) -> void:
	for found in find_children("*", "MeshInstance3D", true, false):
		var mi := found as MeshInstance3D
		if mi.mesh == null:
			continue
		for s in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(s)
			if mat == null:
				continue
			var tint: Color
			if mat.resource_name.begins_with("Clothes"):
				tint = color
			elif mat.resource_name.begins_with("Hijab"):  # hijab, orna (not the white "Veil")
				tint = color.lerp(Color.WHITE, HIJAB_PASTEL)  # a soft pastel of the dress colour
			else:
				continue
			var own := mi.get_surface_override_material(s) as StandardMaterial3D
			if own == null:
				own = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
				mi.set_surface_override_material(s, own)
			own.albedo_color = tint


## A short gesture (Wave, Clap, Think...): plays `clip` for `seconds`, then
## goes back to `back` (default: the clip that was playing).
func act(clip: String, seconds: float, back: String = "") -> void:
	if _player == null or not _player.has_animation(clip) or not is_inside_tree():
		return
	var now := _current_anim()
	if back == "":                             # (a gesture in the middle of another: afterwards back to what was before both, never to the first one for ever)
		back = _act_back if now != "" and now == _act_clip else now
	_act_no += 1
	_act_clip = clip
	_act_back = back
	_player.play(clip, 0.2)
	get_tree().create_timer(seconds).timeout.connect(_end_act.bind(_act_no))


func _end_act(no: int) -> void:
	if no != _act_no or not is_instance_valid(_player):      # (another gesture has begun since: that one ends by itself)
		return
	if _current_anim() == _act_clip and _act_back != "" and _player.has_animation(_act_back):
		_player.play(_act_back, 0.25)
	_act_clip = ""


## Doel speaks: its beak moves ("Talk") while it rests; back to the rest
## clip when the voice ends. Kids have a talking clip too.
func set_talking(on: bool) -> void:
	if _player == null or not _player.has_animation("Talk"):
		return
	var now := _current_anim()
	var rest := autoplay if autoplay != "" else "Idle"
	if on and now == rest:
		_player.play("Talk", 0.15)
	elif not on and now == "Talk":
		_player.play(rest, 0.2)


## Shows a face for a while ("" = back to the clip's own face).
func set_face(face: String) -> void:
	_forced_face = face
	_apply_face(face if face != "" else _face_for(_current_anim()))


func _current_anim() -> String:
	return str(_player.current_animation) if _player != null else ""


func _face_for(anim_name: String) -> String:
	return str(FACE_FOR_ANIM.get(anim_name, "calm"))


func _on_animation_changed(anim_name: String) -> void:
	if _forced_face == "":
		_apply_face(_face_for(anim_name))


func _apply_face(face: String) -> void:
	_target = (FACES.get(face, {}) as Dictionary).duplicate()


func _process(delta: float) -> void:
	if auto_fly:
		_auto_fly(delta)
	if _face == null:
		return
	if _forced_face == "" and _current_anim() == "Idle":
		_smile_wait -= delta
		if _smile_wait <= 0.0:
			var smiling := _target.is_empty()
			_apply_face("smile" if smiling else "calm")
			_smile_wait = randf_range(1.8, 3.6) if smiling else randf_range(2.5, 6.0)
	# blink: close and open in ~0.16 s
	_blink_wait -= delta
	if _blink_wait <= 0.0 and _blink_t < 0.0:
		_blink_t = 0.0
		_blink_wait = randf_range(blink_every.x, blink_every.y)
	var blink := 0.0
	if _blink_t >= 0.0:
		_blink_t += delta
		blink = clampf(1.0 - absf(_blink_t - 0.08) / 0.08, 0.0, 1.0)
		if _blink_t > 0.16:
			_blink_t = -1.0
	for shape_name in _shape_idx.keys():
		var idx: int = _shape_idx[shape_name]
		var want: float = float(_target.get(shape_name, 0.0))
		if shape_name == "Blink":
			want = maxf(want, blink * (1.0 - float(_target.get("Happy", 0.0))))
			_face.set_blend_shape_value(idx, want)
			continue
		var now := _face.get_blend_shape_value(idx)
		_face.set_blend_shape_value(idx, lerpf(now, want, clampf(delta * 12.0, 0.0, 1.0)))


func _auto_fly(delta: float) -> void:
	if _player == null or delta <= 0.0:
		return
	var p := global_position
	if _last_pos != Vector3.INF:
		var scale_now := maxf(0.01, global_transform.basis.get_scale().x)
		_speed = lerpf(_speed, p.distance_to(_last_pos) / delta / scale_now, clampf(delta * 8.0, 0.0, 1.0))
	_last_pos = p
	var now := _current_anim()
	if now != "" and now != "Fly" and now != autoplay:
		return  # another clip was asked for: leave it
	var want := "Fly" if _speed > 1.2 else autoplay
	if want != "" and want != now and _player.has_animation(want):
		if now == "Fly" and _player.has_animation("Land"):
			act("Land", 0.6, autoplay)  # wings spread, then folds them
		else:
			_player.play(want, 0.2)
	# resting: now and then a curious head tilt
	if now == autoplay and _speed < 0.3:
		_idle_time += delta
		if _idle_time > 7.0 and _player.has_animation("HeadTilt"):
			_idle_time = -randf_range(0.0, 5.0)
			act("HeadTilt", 1.3, autoplay)
	else:
		_idle_time = 0.0
