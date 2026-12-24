extends MultiMeshInstance3D
## Critter - one of the village's animals or people as a node of its own, for
## whoever a script carries about, drags or lets a child put down (Animals
## draws the rest, many at once). The same models, shader and clips; it faces
## +Z. With `round` above 0 it potters about in that circle round its parent.

const Animals = preload("res://scripts/world/animals.gd")

var clips: Array = ["idle"]
var round: float = 0.0
var _all: Dictionary
var _clip: String = ""
var _time: float = 0.0
var _from: int = 0
var _melt: float = 1.0
var _wait: float = 0.0
var _to: Vector3
var _going: bool = false


func setup(kind: String, what: Array, size: float = 1.0, potters: float = 0.0) -> MultiMeshInstance3D:
	var model := Animals.model(kind)
	_all = model["clips"]
	clips = what
	round = potters
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.use_colors = true
	multimesh.mesh = model["mesh"]
	multimesh.instance_count = 1
	multimesh.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * float(Animals.PEOPLE.get(kind, 1.0))), Vector3.ZERO))
	multimesh.set_instance_color(0, Color.WHITE)
	scale = Vector3.ONE * size
	set_meta("moves", true)
	play(str(clips[0]))
	_time = randf() * 3.0
	_melt = 1.0
	_wait = randf_range(0.5, 3.0)
	_show()
	return self


func play(clip: String) -> void:
	if clip == _clip or not _all.has(clip):
		return
	_from = _row()
	_melt = 0.0
	_clip = clip
	_time = 0.0
	_wait = _length() * float(randi_range(1, 2))


func _length() -> float:
	return float(_all[_clip][1]) / Animals.FPS


func _row() -> int:
	return int(_all[_clip][0]) + int(_time * Animals.FPS) % int(_all[_clip][1]) if _clip != "" else 0


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	_melt = minf(1.0, _melt + delta / Animals.BLEND)
	_wait -= delta
	if _going:
		var way := _to - position
		way.y = 0.0
		if way.length() < 0.05:
			_going = false
			play(str(clips.pick_random()))
		else:
			rotation.y = lerp_angle(rotation.y, atan2(way.x, way.z), 1.0 - exp(-5.0 * delta))
			position += way.normalized() * minf(way.length(), float((_all["walk"] as Array)[2]) * scale.x * delta)
	elif _wait <= 0.0:
		if round > 0.0 and randf() < 0.5:
			var a := randf() * TAU
			_to = Vector3(cos(a), 0.0, sin(a)) * round * sqrt(randf())
			_going = true
			play("walk")
		else:
			play(str(clips.pick_random()))
			_wait = _length()
	_show()


func _show() -> void:
	var first := float(_all[_clip][0])
	var rows := float(_all[_clip][1])
	var at := fposmod(_time * Animals.FPS, rows)
	var row := first + floorf(at)
	if _melt < 1.0:
		multimesh.set_instance_custom_data(0, Color(float(_from), row, smoothstep(0.0, 1.0, _melt)))
	else:
		multimesh.set_instance_custom_data(0, Color(row, first + fposmod(floorf(at) + 1.0, rows), at - floorf(at)))
