extends SkeletonModifier3D
## RiderHold - the premium child really holds the wheel, the handlebar or the
## paddle, and the feet stand on the pedals: after the riding clip has played,
## each arm and leg is bent so that hand and foot reach their place (two-bone
## solution, the same skeleton for all six outfits).

## The palm lies this far beyond the wrist, the ball of the foot this far before
## and below the ankle (metres of the skeleton, before the hero's own scale).
const PALM := 0.050
const BALL := Vector2(0.068, 0.056)

## Node3D (or null): where the hands and the feet belong.
var hands: Array = [null, null]
var feet: Array = [null, null]
## The back bends forward by this much (radians), and to the side.
var lean: float = 0.0
var sway: float = 0.0
## How far (metres of the skeleton) a hand or foot stayed short of its place in
## the last frame; script_check keeps an eye on it.
var short: float = 0.0
## Degrees the toes point down.
var toes: float = 0.0
## Where the left elbow points (the right one mirrors it).
## How far the knees fall apart.
var knees: float = 0.22
var elbow := Vector3(0.75, -1.0, -0.25)


func _process_modification_with_delta(_delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null or skeleton.find_bone("upperarm_l") < 0 or not skeleton.is_inside_tree():
		return
	var into := skeleton.global_transform.affine_inverse()
	short = 0.0
	if lean != 0.0 or sway != 0.0:
		for bone: String in ["spine_01", "spine_02"]:
			_turn(skeleton, skeleton.find_bone(bone), Quaternion(Vector3.RIGHT, lean * 0.5) * Quaternion(Vector3.BACK, sway * 0.5))
		# The eyes stay on the road.
		_turn(skeleton, skeleton.find_bone("neck_01"), Quaternion(Vector3.RIGHT, -lean * 1.25))
	for i in 2:
		var side := "_l" if i == 0 else "_r"
		var out := 1.0 if i == 0 else -1.0   # the skeleton looks along +Z: its left is +X
		var grip := hands[i] as Node3D
		if is_instance_valid(grip):
			_reach(skeleton, "upperarm" + side, "lowerarm" + side, "hand" + side, into * grip.global_position, Vector3(out * elbow.x, elbow.y, elbow.z), PALM)
		var rest := feet[i] as Node3D
		if is_instance_valid(rest):
			var pitch := deg_to_rad(toes)
			var ankle := into * rest.global_position + Vector3(0.0, BALL.y * cos(pitch) + BALL.x * sin(pitch), -BALL.x * cos(pitch) + BALL.y * sin(pitch))
			_reach(skeleton, "thigh" + side, "calf" + side, "foot" + side, ankle, Vector3(out * knees, 0.45, 1.0), 0.0)
			var foot := skeleton.find_bone("foot" + side)
			var pose := skeleton.get_bone_global_pose(foot)
			pose.basis = Basis(Vector3.RIGHT, pitch) * skeleton.get_bone_global_rest(foot).basis
			skeleton.set_bone_global_pose(foot, pose)


## Turns a bone, and all that hangs on it, about its own joint (skeleton space).
func _turn(skeleton: Skeleton3D, bone: int, by: Quaternion) -> void:
	var pose := skeleton.get_bone_global_pose(bone)
	pose.basis = Basis(by) * pose.basis
	skeleton.set_bone_global_pose(bone, pose)


## pole: where the elbow or the knee points. more: how far beyond the last joint the place lies.
func _reach(skeleton: Skeleton3D, upper: String, lower: String, last: String, to: Vector3, pole: Vector3, more: float) -> void:
	var a := skeleton.find_bone(upper)
	var b := skeleton.find_bone(lower)
	var c := skeleton.find_bone(last)
	var from := skeleton.get_bone_global_pose(a).origin
	var joint := skeleton.get_bone_global_pose(b).origin
	var end := skeleton.get_bone_global_pose(c).origin
	var first := from.distance_to(joint)
	var second := joint.distance_to(end) + more
	var way := to - from
	var far := clampf(way.length(), absf(first - second) + 0.01, (first + second) * 0.998)
	short = maxf(short, absf(way.length() - far))
	way = way.normalized()
	var along := (first * first - second * second + far * far) / (2.0 * far)
	var high := sqrt(maxf(0.0, first * first - along * along))
	var bend := pole - way * pole.dot(way)
	var knee := from + way * along + bend.normalized() * high
	_turn(skeleton, a, Quaternion((joint - from).normalized(), (knee - from).normalized()))
	joint = skeleton.get_bone_global_pose(b).origin
	end = skeleton.get_bone_global_pose(c).origin
	_turn(skeleton, b, Quaternion((end - joint).normalized(), (from + way * far - joint).normalized()))
