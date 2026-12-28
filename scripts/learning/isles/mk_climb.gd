extends "res://scripts/learning/isles/mk_pick.gd"
## প্যাঁচানো সিঁড়ি (3.6) - up the winding stair round the great tree. At each landing a lantern asks for one murakkab from the levels before; the right one lights it and
## one climbs on. The eye goes up with the child: over the bamboo, the stream, the falls. Nobody can fall.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
var _f := 0.0
var eye_own := true                      # (its eye goes along: no fixed place)


func _ready() -> void:
	game_title = "প্যাঁচানো সিঁড়ি"
	first_line = "mk_climb"
	task_text = "শুনে ঠিকটা ছোঁও"
	hides = ["bamboo", "banana"]
	eye = _eye(0.0)
	hero_at = BambooIsle.stair(0.0)
	hero_turn = _face(0.0)
	doel_at = BambooIsle.stair(0.06) + Vector3(0.5, 0.9, 0.3)
	super._ready()


## The eye stays before the child, a little higher, always outside the stair (the bamboo behind the tree stands aside for it).
func _eye(f: float) -> Array:
	var p := BambooIsle.stair(f)
	var out := (p - BambooIsle.TREE) * Vector3(1, 0, 1)
	var from := BambooIsle.TREE + out.normalized() * 8.6 + Vector3(0.0, p.y + 3.6 + 2.4 * smoothstep(0.62, 0.8, f) * smoothstep(1.0, 0.92, f), 0.0)
	return [from, p + Vector3(0.0, 2.25, 0.0), 50.0]


func _face(f: float) -> float:
	var way := BambooIsle.stair(f + 0.02) - BambooIsle.stair(f)
	return atan2(way.x, way.z)


func _taken(id: String, tile: Tile) -> void:
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	var to := float(_round) / rounds_total
	var lamp := BambooIsle.stair(minf(1.0, to)) + Vector3(0.0, 2.2, 0.0)
	Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
	var go := create_tween()
	go.tween_method(func(f: float) -> void:
		_f = f
		place.hero.position = BambooIsle.stair(f)
		place.hero.rotation.y = _face(minf(f, 0.98))
		_doel3d.position = BambooIsle.stair(minf(1.0, f + 0.07)) + Vector3(0.0, 1.1 + 0.15 * sin(f * 60.0), 0.0)
		var look := _eye(f)
		stage.call("look", look[0], look[1], look[2]), _f, to, 3.4)
	await go.finished
	if not is_inside_tree():
		return
	Stage3D.play_anim(place.hero, ["Idle"] as Array[String])
	place.add_glow(lamp, Vector2(2.2, 2.2), Color("FFC65A"), false, null, 0.9)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	await wait(0.6)
