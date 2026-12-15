extends Node3D
## ExtremeHazard - one thing on the Extreme path: an obstacle, a gap, a ramp,
## a patch of mud or oil, a current, a coin or a power-up. The world moves
## it toward the player with its chunk; ExtremeDirector checks it against
## the player every frame (exact boxes, the same at any speed or frame rate,
## instead of physics areas that a fast run could skip through).
##
## How a kind is passed (ExtremeDirector does the check):
##   block   - only by being in another lane
##   low     - jump over it (top at `height`)
##   high    - slide under it (bottom at `height`)
##   gap     - be in the air over it (or fall in)
##   ramp    - drive onto it: it throws you into the air
##   slow    - mud, oil or water hyacinth: you lose speed (and the combo)
##   boost   - a fast current: a short burst of speed
##   pickup  - a power-up (kind in `pickup_kind`)
##
## A moving hazard (a truck changing lane, a boat crossing, a wave) slides
## from `move_from_x` to `x_target` while it is far away and is settled in
## its lane well before it reaches the player, with blinking lights while it
## moves, so the last decision is always fair.

signal resolved(hazard: Node3D, outcome: String)

var kind: String = "block"
var prop_kind: String = ""
var pickup_kind: String = ""
## Lane centres covered (x of each lane) and the half width of one lane box.
var lanes: Array[int] = [1]
var half_width: float = 0.8
var half_depth: float = 0.5
var height: float = 1.2
## Moving: start x and the z (metres before the player) at which it is settled.
var moving: bool = false
var move_from_x: float = 0.0
var x_target: float = 0.0
var move_start_z: float = -70.0
var move_end_z: float = -24.0
## Bend rows carry the direction (-1 left, 1 right) for the camera lean.
var bend: int = 0
## Set by the director once this hazard was hit, passed or picked up.
var done: bool = false
## Was the player in this hazard's lane while it was close (near-miss check)?
var threatened: bool = false

var _blink: Node3D
var _time: float = 0.0
var _spin: Node3D


func _ready() -> void:
	add_to_group("extreme_hazards")
	_blink = find_child("Blink", true, false) as Node3D
	_spin = find_child("Spin", true, false) as Node3D
	if moving:
		position.x = move_from_x


func covers_x(x: float, margin: float = 0.0) -> bool:
	return absf(x - global_position.x) <= half_width + margin


func lane_x() -> float:
	return global_position.x


func _process(delta: float) -> void:
	_time += delta
	var z := global_position.z
	if moving:
		var t := clampf(inverse_lerp(move_start_z, move_end_z, z), 0.0, 1.0)
		t = t * t * (3.0 - 2.0 * t)
		position.x = lerpf(move_from_x, x_target, t)
		if _blink:
			_blink.visible = t < 1.0 and int(_time * 6.0) % 2 == 0
	elif _blink:
		_blink.visible = int(_time * 3.0) % 2 == 0
	if _spin:
		_spin.rotation.y += delta * 2.4
		_spin.position.y = 1.15 + sin(_time * 3.0) * 0.12
	if kind == "pickup" and done:
		visible = false
