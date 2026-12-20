extends Node
## ExtremeAutoScale - on phones, draws the 3D picture at a slightly lower
## resolution while a heavy scene (the plane's storm) cannot hold 50 FPS,
## and back up once it can. The HUD and text stay sharp; only the 3D view is
## scaled. PCs (any graphics level) keep the full resolution.

const MIN_SCALE := 0.6
const STEP := 0.05
const SLOW_FPS := 50.0
const FAST_FPS := 58.0
const SLOW_SECONDS := 1.5
const FAST_SECONDS := 5.0

## Tests: true runs it on a PC too; fps_override feeds a frame rate.
var force: bool = false
var fps_override: float = -1.0

var _base: float = 1.0
var _scale: float = 1.0
var _slow: float = 0.0
var _fast: float = 0.0


func _ready() -> void:
	name = "ExtremeAutoScale"
	if not force and not OS.has_feature("mobile"):
		set_process(false)
		return
	_base = get_viewport().scaling_3d_scale
	_scale = _base


func current_scale() -> float:
	return _scale


func _process(delta: float) -> void:
	var fps := fps_override if fps_override >= 0.0 else float(Engine.get_frames_per_second())
	if fps < SLOW_FPS:
		_slow += delta
		_fast = 0.0
	elif fps > FAST_FPS:
		_fast += delta
		_slow = 0.0
	else:
		_slow = 0.0
		_fast = 0.0
	var floor_scale := minf(MIN_SCALE, _base)
	if _slow >= SLOW_SECONDS and _scale > floor_scale + 0.001:
		_scale = maxf(floor_scale, _scale - STEP)
		get_viewport().scaling_3d_scale = _scale
		_slow = 0.0
	elif _fast >= FAST_SECONDS and _scale < _base - 0.001:
		_scale = minf(_base, _scale + STEP)
		get_viewport().scaling_3d_scale = _scale
		_fast = 0.0


func _exit_tree() -> void:
	# Back to the graphics level's own scale for the menus and the next run.
	if is_processing() and get_viewport():
		get_viewport().scaling_3d_scale = _base
