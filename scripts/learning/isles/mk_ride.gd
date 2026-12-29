extends "res://scripts/learning/isles/mk_pick.gd"
## ঝুলন্ত কেবিনে যাত্রা (3.7) - the child stands in the cabin of bamboo and Doel flies beside it: over the stream, round the great tree, past the falls, up to the cliff. The
## cabin waits at every question as long as one likes; the right murakkab lets it go on.

const BambooIsle = preload("res://scripts/learning/isles/bamboo_isle.gd")
const FROM := 0.10
var _f := FROM
var _swing := 0.0
var eye_own := true                      # (its eye goes along: no fixed place)


func _ready() -> void:
	game_title = "ঝুলন্ত কেবিনে যাত্রা"
	first_line = "mk_ride"
	task_text = "শুনে ঠিকটা ছোঁও"
	super._ready()


func _build_scene() -> void:
	TownArea.next_state = {"cable": 1, "bridge": 0}
	super._build_scene()
	place.own["held"] = true
	place.hero.scale *= 0.80                   # (the whole face under the roof of straw)
	_go(FROM)


## Cabin, child, bird and eye at a part of the way.
func _go(f: float) -> void:
	_f = f
	BambooIsle.ride(place, f, _swing)
	var cabin: Node3D = place.own["cabin"]
	place.hero.position = cabin.transform * Vector3(0.24, -3.22, 0.0)
	var way := cabin.transform.basis.x.normalized()
	var in_ := Vector3(way.z, 0.0, -way.x)      # the inner side of the round the cable makes
	if in_.dot(Vector3(5.0, 0.0, -1.0) - cabin.position) < 0.0:
		in_ = -in_
	place.hero.rotation.y = lerp_angle(atan2(way.x, way.z), atan2(in_.x, in_.z), 0.62)      # (one sees its face)
	place.doel.position = cabin.position + way * 2.6 + in_ * 0.9 + Vector3(0.0, -2.6 + 0.25 * sin(_clock * 2.2), 0.0)
	place.doel.rotation.y = atan2(way.x, way.z)
	var from := cabin.position + in_ * 7.7 - way * 1.4 + Vector3(0.0, -2.3, 0.0)
	var near := Vector2(from.x - BambooIsle.STATION.x, from.z - BambooIsle.STATION.z).length()
	from.y += (1.0 - smoothstep(2.8, 4.3, near)) * maxf(0.0, 5.4 - from.y)      # (over the red roof of the station, not through it)
	stage.call("look", from, cabin.position + way * 0.8 + Vector3(0.0, -2.05, 0.0), 53.0)


func _process(delta: float) -> void:
	super._process(delta)
	if place and place.own.has("cabin"):
		_swing = 0.035 * sin(_clock * 1.5)
		_go(_f)


func _taken(id: String, _tile: Tile) -> void:
	await hear(id)
	for one in _things:
		create_tween().tween_property(one, "modulate:a", 0.0, 0.3)
	AudioManager.play_ui_sound(AudioManager.ui_open)
	Stage3D.play_anim(place.doel, ["Fly", "Flap", "Idle"] as Array[String])
	var on := create_tween()
	on.tween_property(self, "_f", lerpf(FROM, 1.0, float(_round) / rounds_total), 5.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await on.finished
	if _round == rounds_total and is_inside_tree():
		stage.call("act", place.hero, "Celebrate", 1.8)
		await say("mk_ride_done", 2.8)
