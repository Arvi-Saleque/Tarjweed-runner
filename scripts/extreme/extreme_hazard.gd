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

const ExtremeMaps = preload("res://scripts/extreme/extreme_maps.gd")

## Night, storm and thick fog: a glowing danger line in front of every
## obstacle (set by the director).
static var glow_on: bool = false
static var _glow_mat: StandardMaterial3D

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
## The plane: the heights (0 low, 1 middle, 2 high) this covers; empty =
## every height (a ground thing on the other rides).
var alts: Array[int] = []
## Bend rows carry the direction (-1 left, 1 right) for the camera lean.
var bend: int = 0
## A falling rock: its look starts this high and drops into place while
## still far away (the hit box is on the road from the start, under a red
## warning mark).
var drop_height: float = 0.0
## A giant wave grows up out of the water as it comes closer.
var rise: bool = false
## Set by the director once this hazard was hit, passed or picked up.
var done: bool = false
## Was the player in this hazard's lane while it was close (near-miss check)?
var threatened: bool = false

var _blink: Node3D
var _time: float = 0.0
var _spin: Node3D
var _look: Node3D
var _landed: bool = false
var _look_scale: Vector3 = Vector3.ONE
var _glow: MeshInstance3D


func _ready() -> void:
	add_to_group("extreme_hazards")
	_blink = find_child("Blink", true, false) as Node3D
	_spin = find_child("Spin", true, false) as Node3D
	if moving:
		position.x = move_from_x
	if kind == "block" or kind == "low" or kind == "high" or kind == "gap":
		_add_glow()
	if drop_height > 0.0 or rise:
		for child in get_children():
			if child is Node3D and str(child.name).begins_with("Prop_") and str(child.name) != "Prop_warn_ring":
				_look = child
				break
		if _look and drop_height > 0.0:
			_look.position.y = drop_height
		elif _look and rise:
			_look_scale = _look.scale
			_look.scale = _look_scale * Vector3(1.0, 0.25, 1.0)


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
	if _look and drop_height > 0.0 and not _landed:
		# Falls between 90 and 55 m ahead: down long before the last call.
		var f := clampf(inverse_lerp(-90.0, -55.0, z), 0.0, 1.0)
		_look.position.y = drop_height * (1.0 - f * f)
		_look.rotation.x = f * 2.4
		if f >= 1.0:
			_landed = true
			_look.position.y = 0.0
	if _look and rise:
		var r := clampf(inverse_lerp(-80.0, -35.0, z), 0.0, 1.0)
		_look.scale = _look_scale * Vector3(1.0, lerpf(0.25, 1.0, r * r * (3.0 - 2.0 * r)), 1.0)
	if _glow:
		_glow.visible = glow_on and not done
	if _spin:
		_spin.rotation.y += delta * 2.4
		_spin.position.y = 1.15 + sin(_time * 3.0) * 0.12
	if kind == "pickup" and done:
		visible = false


func _add_glow() -> void:
	if _glow_mat == null:
		_glow_mat = StandardMaterial3D.new()
		_glow_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow_mat.albedo_color = Color(1.0, 0.42, 0.12)
		_glow_mat.emission_enabled = true
		_glow_mat.emission = Color(1.0, 0.42, 0.12)
		_glow_mat.emission_energy_multiplier = 3.0
	_glow = MeshInstance3D.new()
	_glow.name = "DangerGlow"
	var box := BoxMesh.new()
	box.size = Vector3(maxf(half_width * 2.0 - 0.2, 0.8), 0.05, 0.22)
	_glow.mesh = box
	_glow.material_override = _glow_mat
	_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.position = Vector3(0.0, 0.06 if alts.is_empty() else -1.0, half_depth + 0.25)
	_glow.visible = false
	add_child(_glow)
	if (kind == "block" or kind == "low") and alts.is_empty():
		# And a light bar on top, seen from far away.
		var top := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(maxf(half_width * 1.2, 0.6), 0.08, 0.08)
		top.mesh = bar
		top.material_override = _glow_mat
		top.position = Vector3(0.0, (1.0 if kind == "low" else 1.9), half_depth * 0.5)
		top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_glow.add_child(top)
		top.position -= _glow.position


## The plane: is a plane at height y inside this (any of its heights)?
func covers_y(y: float, margin: float = 0.0) -> bool:
	if alts.is_empty():
		return true
	for a in alts:
		if absf(y - ExtremeMaps.PLANE_ALTS[a]) < 1.05 + margin:
			return true
	return false
