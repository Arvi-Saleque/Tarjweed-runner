extends "res://scripts/learning/activities/stage_activity.gd"
## গুপ্তধন খোঁজা (treasure hunt) - a sunny village yard (premium
## prototype): a mud house, a mango tree, a haystack. An old treasure map
## hangs at the top: a dotted path with one X for each clue. Each clue is a
## sound. Mounds of fresh soil wait in the yard, each with a letter on a
## little stake.
##   1. Choose: carry the spade to the mound you think the clue means (or
##      just tap its letter). A wrong mound only puffs a little dust and a
##      sparrow hops off; nothing is lost.
##   2. Dig: rub the soil away (or tap it a few times). The hero digs, clods
##      fly, the hole gets deeper and the chest pushes up and wobbles.
##   3. Unlock: bring the key to the chest (or tap the chest). The key turns
##      in the lock, the lid bounces open, light pours out and a gem rises.
## Letting the spade or the key go in the wrong place is only a hand slip.

const StagePresets = preload("res://scripts/learning/stage/stage_presets.gd")
const MapArt = preload("res://scripts/learning/activities/activity_art.gd")
const GEM_COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50")]
const SPOTS_3: Array = [[-4.4, 0.2], [0.0, 1.6], [4.4, 0.0]]
const SPOTS_4: Array = [[-5.2, 0.4], [-1.8, 1.8], [1.8, 0.0], [5.2, 1.4]]
const SPOTS_5: Array = [[-5.6, 0.8], [-2.9, -0.6], [0.0, 1.8], [2.9, -0.4], [5.6, 1.0]]
const HERO_HOME := Vector3(0.0, 0.0, 4.4)

## The premium kid is kneeling in its digging clip (started once per dig).
var _dig_pose: bool = false
var _found: Array[Color] = []
var _map: MapPanel
var _beams: Array[MeshInstance3D] = []
var _hero: Node3D
var _lantern_light: OmniLight3D


class MapPanel extends Control:
	var owner_game: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		if owner_game:
			owner_game.call("_draw_map", self, t)


func _ready() -> void:
	if game_title.is_empty():
		game_title = "গুপ্তধন খোঁজা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	StagePresets.build(stage, "yard")
	stage.call("look", Vector3(0.0, 7.2, 13.0), Vector3(0.0, 0.6, -1.0), 44.0)
	stage.call("set_mood", "morning")
	_hero = stage.call("add_hero", HERO_HOME, PI, ["Idle"] as Array[String], 1.0)
	# A wheelbarrow-free yard: a fence, a pot and the spade's resting place.
	for k in 7:
		stage.call("add_kit", "kit_flower_red" if k % 2 == 0 else "kit_flower_yellow", Vector3(-7.5 + 2.5 * float(k), 0, -5.6), 0.7, float(k))
	stage.call("add_bush", Vector3(-8.6, 0, 1.5), 1.0, Color("4E9A3A"))
	stage.call("add_bush", Vector3(8.8, 0, 2.2), 1.1, Color("3E8E41"))
	_lantern_light = OmniLight3D.new()
	_lantern_light.light_energy = 0.0
	stage.world.add_child(_lantern_light)


func _build_scene() -> void:
	super._build_scene()
	_map = MapPanel.new()
	_map.owner_game = self
	_map.position = Vector2(470, 112)
	_map.size = Vector2(660, 120)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_map)


func _spot(index: int, count: int) -> Vector2:
	var spots: Array = SPOTS_3 if count <= 3 else (SPOTS_4 if count == 4 else SPOTS_5)
	var spot: Array = spots[index % spots.size()]
	return Vector2(float(spot[0]), float(spot[1]))


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var spot := _spot(index, count)
	var root := Node3D.new()
	root.position = Vector3(spot.x, 0, spot.y)
	stage.world.add_child(root)
	# A soft sand mound with a little wooden stake.
	var mound := MeshInstance3D.new()
	var dome := SphereMesh.new()
	dome.radius = 1.0
	dome.height = 0.9
	dome.is_hemisphere = true
	mound.mesh = dome
	mound.scale = Vector3(1.2, 0.55, 1.0)
	mound.material_override = stage.call("plain", Color("8B5A2B"))
	mound.name = "Mound"
	root.add_child(mound)
	# A darker hole that shows as the soil is dug away, and a few clods.
	var hole := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.02
	disc.radial_segments = 20
	hole.mesh = disc
	hole.scale = Vector3(0.1, 1.0, 0.1)
	hole.position = Vector3(0, 0.02, 0)
	hole.material_override = stage.call("plain", Color("4A2E16"))
	hole.name = "Hole"
	root.add_child(hole)
	for k in 4:
		var clod := stage.call("add_kit", "kit_rock_small", Vector3(cos(float(k) * 1.7) * 1.2, 0.0, sin(float(k) * 1.7) * 0.9), 0.35, float(k), root) as MeshInstance3D
		if clod:
			clod.material_override = stage.call("plain", Color("7A4A22"))
	var stake := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.1, 1.0, 0.1)
	stake.mesh = box
	stake.position = Vector3(0.75, 0.5, 0.2)
	stake.material_override = stage.call("plain", Color("6E4A2A"))
	root.add_child(stake)
	# The chest waits under the sand.
	var chest := Props3D.make_chest()
	chest.name = "Chest"
	chest.position = Vector3(0, -1.3, 0)
	chest.scale = Vector3.ONE * 1.1
	for node: Node in chest.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_override = Stage3DScript.KitMeshes.plain_material()
	root.add_child(chest)
	root.scale = Vector3.ONE * 0.01
	create_tween().tween_property(root, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * float(index))
	return root


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0.75, 1.7, 0.2)


func _start_round(question: Dictionary) -> void:
	for beam in _beams:
		if is_instance_valid(beam):
			beam.queue_free()
	_beams.clear()
	super._start_round(question)
	_dig_pose = false
	if _hero:
		_hero.position = HERO_HOME
		_hero.rotation.y = PI
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
	_arm_lantern.call_deferred()


## Step 1: carry the spade to a mound (or tap its letter).
func _arm_lantern() -> void:
	if _round_locked or not is_inside_tree():
		return
	gesture.call("start_aim", func() -> Vector2: return screen_at(_hero.position + Vector3(0.5, 1.6, 0.3)),
		_mound_goals, _on_lantern, _move_lantern, "spade", Color("C9C9C9"))


## A mound can be chosen at the soil or at its letter.
func _mound_goals() -> Array[Rect2]:
	var bubbles := bubble_rects()
	var out: Array[Rect2] = []
	for i in bubbles.size():
		if i >= _things.size() or not is_instance_valid(_things[i]) or bubbles[i].position.x < -9000.0:
			out.append(Rect2(-9999, -9999, 1, 1))
			continue
		out.append(bubbles[i].merge(rect_at(_things[i].position + Vector3(0, 0.3, 0), 190.0)))
	return out


func _move_lantern(_pos: Vector2) -> void:
	pass


func _on_lantern(index: int) -> void:
	if index < 0:
		return
	_on_item_pressed(index)


func _on_right(index: int) -> void:
	var spot := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	# The hero walks over with the spade.
	var stand := spot.position + Vector3(1.3, 0, 0.6)
	stage.call("play_anim", _hero, ["Run", "Walk"] as Array[String])
	_hero.rotation.y = atan2(stand.x - _hero.position.x, stand.z - _hero.position.z)
	var walk := create_tween()
	walk.tween_property(_hero, "position", stand, 0.7).set_trans(Tween.TRANS_SINE)
	walk.tween_callback(func() -> void:
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
		_hero.rotation.y = atan2(spot.position.x - stand.x, spot.position.z - stand.z))
	walk.tween_callback(_arm_dig.bind(spot))


## Step 2: rub the sand away (or tap it) until the chest comes up.
func _arm_dig(spot: Node3D) -> void:
	var area := rect_at(spot.position + Vector3(0, 0.3, 0), 230.0)
	gesture.call("start_rub", area, _dug.bind(spot), _digging.bind(spot), 800.0)
	_dig_last = 0.0


var _dig_last: float = 0.0


func _digging(f: float, spot: Node3D) -> void:
	if not is_instance_valid(spot):
		return
	var mound := spot.get_node_or_null("Mound") as Node3D
	var chest := spot.get_node_or_null("Chest") as Node3D
	var hole := spot.get_node_or_null("Hole") as Node3D
	if mound:
		mound.scale = Vector3(1.2 + 0.4 * f, 0.55 * (1.0 - f) + 0.05, 1.0 + 0.3 * f)
	if hole:
		hole.scale = Vector3(0.1 + 0.9 * f, 1.0, 0.1 + 0.75 * f)
	if chest:
		chest.position.y = lerpf(-1.3, -0.15, f)
		chest.rotation.z = 0.06 * sin(_clock * 18.0) * f
	# Each bit of digging: the hero swings the spade and clods fly out.
	if f - _dig_last > 0.08:
		_dig_last = f
		if _hero and not _dig_pose:
			# premium kids kneel and dig once (a long clip); older models swing again each bit
			_dig_pose = bool(stage.call("play_anim", _hero, ["Digging"] as Array[String]))
			if not _dig_pose:
				stage.call("play_anim", _hero, ["PickUp", "Punch"] as Array[String], 1.6)
		AudioManager.play_ui_sound(AudioManager.ui_click)
		for k in 5:
			var clod := MeshInstance3D.new()
			var box := BoxMesh.new()
			box.size = Vector3(0.16, 0.12, 0.14)
			clod.mesh = box
			clod.material_override = stage.call("plain", Color("6E4320") if k % 2 == 0 else Color("8B5A2B"))
			clod.position = spot.position + Vector3(randf_range(-0.4, 0.4), 0.4, randf_range(0.0, 0.5))
			stage.world.add_child(clod)
			clod.set_meta("v", Vector3(randf_range(-2.0, 2.0), 3.0 + randf() * 2.0, randf_range(0.5, 2.0)))
			_fx.append([clod, 0.0, 0.8, "drop", 1.0])


func _dug(spot: Node3D) -> void:
	AudioManager.play_coin_sound()
	_dig_pose = false
	if _hero:
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
		stage.call("act", _hero, "Clap", 1.6)  # found it!
	var chest := spot.get_node_or_null("Chest") as Node3D
	if chest:
		var up := create_tween()
		up.tween_property(chest, "position:y", 0.25, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		up.tween_property(chest, "position:y", 0.0, 0.15)
		up.parallel().tween_property(chest, "rotation:z", 0.0, 0.15)
		sparkle(spot.position + Vector3(0, 0.8, 0), Color("FFD54A"), 10)
	_arm_key.bind(spot).call_deferred()


## Step 3: bring the key to the chest (or tap the chest).
func _arm_key(spot: Node3D) -> void:
	var chest := spot.get_node_or_null("Chest") as Node3D
	gesture.call("start_drag", screen_at(_hero.position + Vector3(-0.8, 1.2, 0.4)), rect_at(spot.position + Vector3(0, 0.6, 0), 210.0),
		_unlock.bind(chest), Callable(), "key", Color("F2C94C"))


func _unlock(chest: Node3D) -> void:
	var color: Color = GEM_COLORS[(_round + _found.size()) % GEM_COLORS.size()]
	var lid := chest.get_node_or_null("Lid") as Node3D if chest else null
	var tween := create_tween()
	# The key goes in and turns (click, click), then the lid bounces open.
	if chest:
		var key := MeshInstance3D.new()
		var bar := BoxMesh.new()
		bar.size = Vector3(0.08, 0.08, 0.5)
		key.mesh = bar
		key.material_override = stage.call("plain", Color("F2C94C"), 0.3)
		key.position = chest.global_position + Vector3(0, 0.5, 0.85)
		stage.world.add_child(key)
		var bow := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.07
		ring.outer_radius = 0.16
		bow.mesh = ring
		bow.material_override = key.material_override
		bow.rotation.x = PI * 0.5
		bow.position = Vector3(0, 0, 0.3)
		key.add_child(bow)
		tween.tween_property(key, "position:z", key.position.z - 0.2, 0.2)
		tween.tween_property(key, "rotation:z", PI * 0.5, 0.25).set_trans(Tween.TRANS_BACK)
		tween.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_click))
		tween.tween_property(chest, "scale", chest.scale * 1.08, 0.08)
		tween.tween_property(chest, "scale", chest.scale, 0.1)
		tween.tween_callback(key.queue_free)
	if lid:
		tween.tween_property(lid, "rotation:x", -2.1, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(lid, "rotation:x", -1.85, 0.2)
	tween.tween_callback(_open_light.bind(chest, color))
	tween.tween_interval(1.0)
	tween.tween_callback(_fly_gem.bind(chest, color))
	tween.tween_interval(0.7)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	# Only a puff of dust here, and a sparrow hops off.
	var spot := _things[index]
	sparkle(spot.position + Vector3(0, 0.5, 0.4), Color("B79B7A"), 8)
	var bat := stage.call("add_mesh", Props3D.doel(), spot.position + Vector3(0, 0.6, 0), 1.4, 0.0) as Node3D
	bat.material_override = stage.call("plain", Color("9A6B3F"))
	var fly := create_tween()
	fly.tween_property(bat, "position", spot.position + Vector3(2.0, 5.0, -3.0), 1.0).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(bat.queue_free)
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		var g := gesture
		if g and not (bool(g.get("active")) and str(g.get("kind")) == "aim"):
			_arm_lantern())


func _open_light(chest: Node3D, color: Color) -> void:
	if not is_instance_valid(chest):
		return
	var beam := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.9
	cyl.bottom_radius = 0.35
	cyl.height = 2.6
	cyl.radial_segments = 12
	beam.mesh = cyl
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.92, 0.55, 0.35)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	beam.material_override = material
	beam.position = chest.global_position + Vector3(0, 0.75 + 1.3 * chest.scale.y, 0)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stage.world.add_child(beam)
	_beams.append(beam)
	sparkle(chest.global_position + Vector3(0, 1.0, 0), Color("FFD54A"), 16)
	var gem := MeshInstance3D.new()
	var prism := PrismMesh.new()
	prism.size = Vector3(0.5, 0.6, 0.5)
	gem.mesh = prism
	gem.material_override = stage.call("plain", color, 0.8)
	gem.position = chest.global_position + Vector3(0, 1.0, 0)
	gem.name = "Gem"
	stage.world.add_child(gem)
	chest.set_meta("gem", gem)
	var rise := create_tween()
	rise.tween_property(gem, "position:y", gem.position.y + 1.5, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	stage.call("spin", gem, Vector3.UP, 3.0)
	AudioManager.play_coin_sound()


func _fly_gem(chest: Node3D, color: Color) -> void:
	if not is_instance_valid(chest):
		return
	var gem: Node3D = chest.get_meta("gem", null)
	if gem and is_instance_valid(gem):
		gem.queue_free()
	_found.append(color)


## The treasure map: parchment, a dotted path, an X for each clue; found
## gems sit on their X's.
func _draw_map(ci: Control, t: float) -> void:
	var r := Rect2(Vector2.ZERO, ci.size)
	var paper := Color("F3E2B6")
	ci.draw_rect(r.grow(-6), paper)
	ci.draw_rect(Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, 10)), paper.darkened(0.08))
	for x: float in [0.0, r.size.x - 14.0]:
		ci.draw_rect(Rect2(Vector2(x, 0), Vector2(14, r.size.y)), Color("C9A867"))
		ci.draw_circle(Vector2(x + 7, 4), 9.0, Color("A9844A"))
		ci.draw_circle(Vector2(x + 7, r.size.y - 4), 9.0, Color("A9844A"))
	var count := maxi(1, rounds_total)
	var points: Array[Vector2] = []
	for i in count:
		var fx := 60.0 + (r.size.x - 120.0) * float(i) / float(maxi(1, count - 1))
		points.append(Vector2(fx, r.size.y * 0.55 + 22.0 * sin(float(i) * 1.7)))
	for i in points.size() - 1:
		var a := points[i]
		var b := points[i + 1]
		var steps := 9
		for k in steps:
			if k % 2 == 0:
				ci.draw_line(a.lerp(b, float(k) / steps), a.lerp(b, float(k + 1) / steps), Color("8A5E36"), 3.0)
	for i in points.size():
		var c := points[i]
		if i < _found.size():
			ci.draw_circle(c, 22.0, Color(1, 0.95, 0.6, 0.5 + 0.2 * sin(t * 3.0 + float(i))))
			MapArt.gem_shape(ci, c, 17.0, _found[i], t + float(i))
		elif i == _found.size():
			var pulse := 1.0 + 0.15 * sin(t * 4.0)
			ci.draw_line(c + Vector2(-13, -13) * pulse, c + Vector2(13, 13) * pulse, Color("C0392B"), 6.0)
			ci.draw_line(c + Vector2(13, -13) * pulse, c + Vector2(-13, 13) * pulse, Color("C0392B"), 6.0)
		else:
			ci.draw_line(c + Vector2(-9, -9), c + Vector2(9, 9), Color("A9844A"), 4.0)
			ci.draw_line(c + Vector2(9, -9), c + Vector2(-9, 9), Color("A9844A"), 4.0)
	# A little compass.
	var cc := Vector2(r.size.x - 50, 34)
	ci.draw_circle(cc, 18, Color("E8D29A"))
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("C0392B"))
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, 16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("5E3B1A"))


func _restart() -> void:
	_found.clear()
	super._restart()
