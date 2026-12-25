extends Control
## FamilyRoom - the room of the house as a small stage for a child and a grown-up: the child's own
## hero as it is dressed now, somebody of the family, and Doel. The pages lay their cards over it.
##   teacher   the hero stands with a teacher's stick, the grown-up sits on a mora and listens
##   hunt      the hero and আম্মু look for something in the room
## `play` lets them do something ("teach", "listen", "glad", "feast", "look"). On Low they stand still
## in between.

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Animals = preload("res://scripts/world/animals.gd")
const FamilyPlay = preload("res://scripts/family/family_play.gd")
const FamilyPictures = preload("res://scripts/ui/family_pictures.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")
const ROOM := 0.56
## place, turn, size of the hero; of the grown-up; of Doel
const WHERE := {
	"teacher": {"hero": [Vector3(-2.42, 0.0, 1.25), 0.62, 1.42], "grown": [Vector3(2.55, 0.0, 0.85), -0.50, 2.10], "doel": [Vector3(-3.55, 0.02, 1.15), 0.6, 2.6]},
	"hunt": {"hero": [Vector3(0.95, 0.0, 1.35), 0.10, 1.42], "grown": [Vector3(2.35, 0.0, 0.55), -0.25, 2.10], "doel": [Vector3(3.95, 0.86, 1.25), -0.7, 2.4]},
}
const HERO_DOES := {"teach": "Point", "listen": "Think", "glad": "Clap", "feast": "Celebrate", "look": "LookAround"}
const GROWN_DOES := {"teacher": {"teach": "sit", "listen": "sit_talk", "glad": "sit_talk", "feast": "sit_talk"}, "hunt": {"look": "look", "glad": "wave"}}
const DOEL_DOES := {"teach": "Idle", "listen": "HeadTilt", "glad": "HappyJump", "feast": "WingCelebrate", "look": "HeadTilt"}

var stage: Control
var hero: Node3D
var doel: Node3D
var _kind: String = "teacher"
var _life: Node3D
var _grown: Dictionary = {}
var _stick: Node3D
var _hand: Node3D
var _low: bool = false
var _sleep: float = 0.0


func setup(kind: String) -> Control:
	name = "Room"
	_kind = kind
	return self


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low = GraphicsSettings.get_level() == "low"
	stage = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	stage.call("set_mood", "clear")
	stage.env.fog_enabled = false
	stage.env.glow_enabled = false
	stage.env.background_mode = Environment.BG_COLOR
	stage.env.background_color = Color("AEDDF2")
	stage.env.ambient_light_color = Color(0.95, 0.88, 0.78)
	stage.env.ambient_light_energy = 0.92 if _low else 0.62
	stage.sun.rotation_degrees = Vector3(-36.0, 26.0, 0.0)
	stage.sun.light_color = Color("FFE9C6")
	stage.sun.light_energy *= 0.55 if _low else 0.42
	_put("village", "house_room", Vector3.ZERO, ROOM)
	# What is seen through the window.
	for one: Array in [["mango", Vector3(6.4, -0.4, -9.0), 1.1, 0.3], ["banana", Vector3(3.4, -0.4, -6.0), 1.0, 0.2], ["bush_hibiscus", Vector3(5.6, 0.2, -4.6), 0.9, 0.8]]:
		_put("nature", one[0], one[1], one[2], one[3])
	for k in 3:
		_put("nature", "treeline", Vector3(-4.0 + 8.0 * float(k), -1.0, -22.0), 1.2)
	var where: Dictionary = WHERE[_kind]
	var at: Array = where["hero"]
	hero = stage.call("add_hero", at[0], at[1], ["Idle"] as Array[String], at[2])
	at = where["doel"]
	doel = stage.call("add_doel", at[0], at[2], at[1])
	_life = Animals.new()
	stage.world.add_child(_life)
	at = where["grown"]
	var who := "visitor_man" if _kind == "teacher" else "mother"
	if FamilyPlay.is_together():
		who = str(FamilyPictures.FACES.get(FamilyPlay.partner, who))
	var first: String = GROWN_DOES[_kind].values()[0]
	_grown = _life.call("add", who, at[0], "stay", {"yaw": at[1], "clips": [first], "first": first, "size": at[2]})
	_life.call("ready_up")
	if _kind == "teacher":
		_put("village", "mora", (at[0] as Vector3) + Vector3(0.12, 0.0, -0.22), 1.95)
		_stick = _put("village", "pointer", Vector3.ZERO, 1.25)
		var bones := hero.find_children("*", "Skeleton3D", true, false) if hero else []
		if not bones.is_empty():
			_hand = BoneAttachment3D.new()
			_hand.set("bone_name", "hand_r")
			(bones[0] as Node).add_child(_hand)
	else:
		_put("village", "low_table", Vector3(3.85, 0.0, 1.0), 1.05, -0.35)
		_put("village", "clay_pots", Vector3(3.45, 0.84, 0.85), 0.50, 0.5)
	resized.connect(_aim)
	_aim()
	_wake(1.2)


func _put(kit: String, model: String, at: Vector3, s: float = 1.0, turn: float = 0.0) -> Node3D:
	var node := stage.call("add_" + kit, model, at, s, turn) as MeshInstance3D
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if model == "house_room" or kit == "nature" else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return node


func _aim() -> void:
	# On a squarer screen the eye opens wider: as much is seen from side to side as on 16:9.
	var wide := maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)) if size.x > 1.0 else 1.0
	stage.call("look", Vector3(0.0, 2.15, 8.0), Vector3(0.0, 1.22, 0.0), rad_to_deg(2.0 * atan(tan(deg_to_rad(19.0)) * wide)))
	_wake(0.6)


func _wake(seconds: float) -> void:
	_sleep = maxf(_sleep, seconds)
	stage.call("freeze", false)


## Something happens: the hero, the grown-up and Doel each in their own way, then calm again.
func play(what: String) -> void:
	var stays := what in ["feast"]
	_wake(8.0 if stays else 3.2)
	var clip := str(HERO_DOES.get(what, "Idle"))
	if stays:
		stage.call("play_anim", hero, [clip, "Idle"] as Array[String])
	else:
		Stage3D.act(hero, clip, 2.0, "Idle")
	stage.call("play_anim", doel, [str(DOEL_DOES.get(what, "Idle")), "Idle"] as Array[String])
	var does := str((GROWN_DOES[_kind] as Dictionary).get(what, "idle"))
	_grown["clips"] = [does]
	_life.call("play", _grown, does)


func _process(delta: float) -> void:
	if _stick and _hand:
		_stick.global_position = _hand.global_position
		_stick.rotation = Vector3(0.15, 0.0, -1.10)
	if _low and _sleep > 0.0:
		_sleep -= delta
		if _sleep <= 0.0:
			stage.call("freeze", true)
