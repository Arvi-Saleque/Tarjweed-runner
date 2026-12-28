extends "res://scripts/learning/isles/mk_check.gd"
## আলোর পথ (3.21) - over the dark walk on the lagoon to the pavilion. A right answer lights the next lamps, the fire flies fly on, the child goes after them. One stops at every question as long
## as one likes; a wrong answer only makes one look again.

const GO := 3.0
var eye_own := true
var _f := 0.0
var _guides: Array[Node3D] = []


func _ready() -> void:
	practice = true
	practice_line = "mk_path"
	game_title = "আলোর পথ"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"walk": 0, "lake": 0, "crystals": 0, "lantern": 0, "hour": 0.24}
	super._build_scene()
	for k in 5:
		_guides.append(GlowIsle.fly(place, Vector3.ZERO, 1.0))
	_go(0.0)


func _go(f: float) -> void:
	_f = f
	var here := GlowIsle.on_walk(f)
	var way := GlowIsle.on_walk(minf(1.0, f + 0.03)) - GlowIsle.on_walk(maxf(0.0, f - 0.03))
	place.hero.position = here
	place.hero.rotation.y = lerp_angle(atan2(way.x, way.z), 0.0, 0.25)
	place.doel.position = here + Vector3(1.5, 1.3 + 0.2 * sin(_clock * 2.3), 0.7)
	place.doel.rotation.y = PI * 0.5
	for k in _guides.size():
		_guides[k].position = GlowIsle.on_walk(minf(1.0, f + 0.12)) + Vector3(0.45 * k - 0.6 + 0.25 * sin(_clock * 1.3 + k * 1.9), 2.0 + 0.3 * sin(_clock * 1.9 + k * 1.1) + 0.12 * k, 0.6)
	stage.call("look", here + Vector3(-1.6, 3.7, 8.8), here + Vector3(1.0, 2.15, 0.0), 46.0)


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("lamps"):
		_go(_f)


func _start_round(question: Dictionary) -> void:
	_paper.modulate.a = 1.0
	super._start_round(question)


func _right_one(_tile: Tile) -> void:
	await wait(0.6)
	for one: Control in [_paper] + _show + _tiles:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	var on := create_tween()
	on.tween_property(self, "_f", float(_round) / rounds_total, GO)
	var till := roundi(GlowIsle.LAMPS.size() * float(_round) / rounds_total)
	while (place.own["lamps"] as Array).size() < till and is_inside_tree():
		GlowIsle.lamp(place, (place.own["lamps"] as Array).size())
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		await wait(0.7)
	if on.is_running():
		await on.finished
	if not is_inside_tree():
		return
	Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
	if _round == rounds_total:
		stage.call("act", place.hero, "Celebrate", 1.8)
		await say("mk_path_done", 2.6)
