extends SkeletonModifier3D
## SeatedPose - bends the hero's legs and arms into a riding pose on top of
## whatever idle clip plays (the character rig has no sitting clip):
##   drive   - sitting in a car, hands on the steering wheel
##   scooter - sitting on a scooter or motorbike, feet on the floorboard
##   pedal   - sitting on a bicycle or rickshaw, legs turn the pedals
##   row     - sitting in a boat, arms holding the paddle
## The rotations are added to the rest pose of each bone, in the bone's own
## space (degrees, Euler XYZ); the right side mirrors the left.

## Euler degrees per bone kind, per pose.
const POSES := {
	"drive": {
		"UpperLeg": Vector3(-82, 0, 6), "LowerLeg": Vector3(88, 0, 0), "Foot": Vector3(-10, 0, 0),
		"UpperArm": Vector3(-58, 0, 22), "LowerArm": Vector3(-46, 0, 0),
	},
	"scooter": {
		"UpperLeg": Vector3(-74, 0, 8), "LowerLeg": Vector3(70, 0, 0), "Foot": Vector3(0, 0, 0),
		"UpperArm": Vector3(-62, 0, 26), "LowerArm": Vector3(-30, 0, 0),
	},
	"pedal": {
		"UpperLeg": Vector3(-62, 0, 4), "LowerLeg": Vector3(60, 0, 0), "Foot": Vector3(0, 0, 0),
		"UpperArm": Vector3(-64, 0, 24), "LowerArm": Vector3(-24, 0, 0),
	},
	"row": {
		"UpperLeg": Vector3(-86, 0, 10), "LowerLeg": Vector3(96, 0, 0), "Foot": Vector3(0, 0, 0),
		"UpperArm": Vector3(-50, 0, 30), "LowerArm": Vector3(-56, 0, 0),
	},
}

var pose: String = "drive"
## 0..1: how far the pedalling legs are in their turn (pose "pedal").
var pedal_phase: float = 0.0
## -1..1: the paddle is on the left (-1) or the right (1) (pose "row").
var paddle_side: float = 0.0
## A small lean of the arms into a turn, -1..1.
var steer: float = 0.0

var _bones: Dictionary = {}


func _ready() -> void:
	_find_bones()


func _find_bones() -> void:
	_bones.clear()
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	for kind in ["UpperLeg", "LowerLeg", "Foot", "UpperArm", "LowerArm"]:
		for side in ["L", "R"]:
			var idx := skeleton.find_bone("%s.%s" % [kind, side])
			if idx >= 0:
				_bones["%s.%s" % [kind, side]] = idx


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	if _bones.is_empty():
		_find_bones()
	var angles: Dictionary = POSES.get(pose, POSES["drive"])
	for key: String in _bones.keys():
		var idx: int = _bones[key]
		var kind := key.get_slice(".", 0)
		var side := 1.0 if key.ends_with(".L") else -1.0
		var euler: Vector3 = angles.get(kind, Vector3.ZERO)
		# Pedalling: the two legs go up and down opposite each other.
		if pose == "pedal" and (kind == "UpperLeg" or kind == "LowerLeg"):
			var phase := sin((pedal_phase + (0.0 if side > 0 else 0.5)) * TAU)
			euler.x += phase * (16.0 if kind == "UpperLeg" else -20.0)
		# Rowing: the arms reach to the paddle's side.
		if pose == "row" and (kind == "UpperArm" or kind == "LowerArm"):
			var toward := paddle_side * side
			euler.x += -14.0 * toward if kind == "UpperArm" else 10.0 * toward
		if kind == "UpperArm" and pose != "row":
			euler.x += steer * side * 8.0
		var mirrored := Vector3(euler.x, euler.y * side, euler.z * side)
		var rest := skeleton.get_bone_rest(idx).basis.get_rotation_quaternion()
		var extra := Quaternion.from_euler(mirrored * (PI / 180.0))
		skeleton.set_bone_pose_rotation(idx, rest * extra)
