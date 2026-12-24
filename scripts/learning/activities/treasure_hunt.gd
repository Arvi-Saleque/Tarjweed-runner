extends "res://scripts/learning/activities/place_activity.gd"
## গুপ্তধন খোঁজা (treasure hunt) - a forgotten garden with an old brick gate
## and a little cave (see TreasureStage). A treasure map hangs at the top: a
## dotted path with one X for each clue. Each clue is a sound. Heaps of fresh
## earth with a little flag wait in the garden, each with a letter over it.
##   1. Choose: carry the spade to the heap you think the clue means (or
##      just tap its letter). A wrong heap only puffs a little dust; nothing
##      is lost.
##   2. Dig: rub the earth away (or tap it a few times). The hero kneels and
##      digs, clods fly, the hole gets deeper and the chest pushes up.
##   3. Unlock: bring the key to the chest (or tap the chest). The key turns
##      in the lock, the lid bounces open, light pours out and a gem rises
##      with its letter; it flies to its X on the map.
## Letting the spade or the key go in the wrong place is only a hand slip.

const TreasureStage = preload("res://scripts/learning/activities/treasure_stage.gd")
const RiderHold = preload("res://scripts/adventure/rider_hold.gd")
const MapArt = preload("res://scripts/learning/activities/activity_art.gd")
const DIR := "res://assets/premium/treasure/"
const DIG_SOUNDS := "res://assets/Audio/Gameplay/impact_sounds/%s_00%d.ogg"
const GEM_COLORS: Array[Color] = [Color("E2373E"), Color("2F8FD9"), Color("3FB36B"), Color("F2B233"), Color("A657D0"), Color("FF7F50")]
const SPOTS_3: Array = [[-4.4, 0.2], [0.0, 1.6], [4.4, 0.0]]
const SPOTS_4: Array = [[-5.2, 0.4], [-1.8, 1.8], [1.8, 0.0], [5.2, 1.4]]
const SPOTS_5: Array = [[-5.6, 0.8], [-2.9, -0.6], [0.0, 1.8], [2.9, -0.4], [5.6, 1.0]]
const HERO_SIZE := 1.15
## The spade as the hero carries it and as it goes into the earth (hero space): foot, top end.
const CARRY := [Vector3(-0.34, 0.42, 0.34), Vector3(0.36, 1.18, 0.30)]
const DIG_UP := [Vector3(0.0, 0.38, 0.92), Vector3(0.0, 1.10, 0.12)]
const DIG_DOWN := [Vector3(0.0, -0.06, 0.86), Vector3(0.0, 0.92, 0.26)]
const SPADE_LONG := 1.03

var _found: Array[Color] = []
var _gem_way: Array = []                 # [from (board), colour, 0..1] a gem on its way to the map
var _map: MapPanel
var _hero: Node3D
var _reach: Node3D                      # goes where the hero goes, without its scale
var _spade: Node3D
var _hold: SkeletonModifier3D
var _digs: float = 0.0                  # 0 carried, 1 digging
var _stab: float = 0.0                  # 0 lifted .. 1 in the earth
var _dig_last: float = 0.0
var _glows: Array[MeshInstance3D] = []


class MapPanel extends Control:
	var owner_game: Object
	var t: float = 0.0
	var _wait: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		_wait -= delta
		if _wait <= 0.0 or not (owner_game.get("_gem_way") as Array).is_empty():
			_wait = 0.06
			queue_redraw()
	func _draw() -> void:
		owner_game.call("_draw_map", self, t)


## The old paper with its little pictures: drawn once, then only a picture.
class Paper extends Control:
	var owner_game: Object
	func _draw() -> void:
		owner_game.call("_draw_paper", self)


func _ready() -> void:
	if game_title.is_empty():
		game_title = "গুপ্তধন খোঁজা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	place = TreasureStage.build(stage)
	_held_top = 238.0   # below the map
	_hero = place.call("add_hero", _hero_home(3), 0.5, HERO_SIZE)
	_reach = Node3D.new()
	stage.world.add_child(_reach)
	_spade = place.call("part", "spade", TreasureStage.plain(), Vector3.ZERO, _reach, DIR)
	_spade.scale = Vector3.ONE * SPADE_LONG / 1.35
	if _hero == null:
		return
	for found: Node in _hero.find_children("*", "Skeleton3D", true, false):
		_hold = RiderHold.new()
		var hands: Array[Node3D] = []
		for along: float in [0.52, 1.12]:   # the left hand lower
			var grip := Node3D.new()
			grip.position = Vector3(0.0, along, 0.0)
			_spade.add_child(grip)
			hands.append(grip)
		_hold.set("hands", hands)
		found.add_child(_hold)
		break


func _build_scene() -> void:
	super._build_scene()
	var once := SubViewport.new()
	once.size = Vector2i(660, 132)
	once.transparent_bg = true
	once.disable_3d = true
	once.render_target_update_mode = SubViewport.UPDATE_ONCE
	var paper := Paper.new()
	paper.owner_game = self
	paper.position = Vector2(0, 6)
	paper.size = Vector2(660, 120)
	once.add_child(paper)
	_root.add_child(once)
	var picture := TextureRect.new()
	picture.texture = once.get_texture()
	picture.position = Vector2(470, 764)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(picture)
	_map = MapPanel.new()
	_map.owner_game = self
	_map.position = Vector2(470, 770)
	_map.size = Vector2(660, 120)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_map)


func _spot(index: int, count: int) -> Vector2:
	var spots: Array = SPOTS_3 if count <= 3 else (SPOTS_4 if count == 4 else SPOTS_5)
	var spot: Array = spots[index % spots.size()]
	return Vector2(float(spot[0]), float(spot[1]))


## In front, between two heaps, so that no letter hangs behind the child.
func _hero_home(count: int) -> Vector3:
	return Vector3(-1.9 if count <= 3 else (0.0 if count == 4 else -1.25), 0.0, 4.5)


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var spot := _spot(index, count)
	var root := Node3D.new()
	root.position = Vector3(spot.x, 0, spot.y)
	stage.world.add_child(root)
	for one: Array in [["dig_hole", "Hole", Vector3(0.0, 0.0, 0.0), 0.01, 0.0], ["dig_mound", "Mound", Vector3.ZERO, 1.0, float(index) * 1.3], ["dig_flag", "Flag", Vector3(1.05, 0.0, -0.35), 1.1, 0.2]]:
		var node := stage.call("add_village", one[0], one[2], one[3], one[4], root) as MeshInstance3D
		node.name = one[1]
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(root.get_node("Hole") as Node3D).visible = false
	# The chest waits under the earth.
	var chest := Node3D.new()
	chest.name = "Chest"
	chest.position.y = -1.35
	chest.visible = false
	root.add_child(chest)
	place.call("part", "chest_base", TreasureStage.plain(), Vector3.ZERO, chest, DIR)
	var lid: Node3D = place.call("part", "chest_lid", TreasureStage.plain(), Vector3(0.0, 0.7425, -0.459), chest, DIR)
	lid.name = "Lid"
	root.scale = Vector3.ONE * 0.01
	create_tween().tween_property(root, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.08 * float(index))
	return root


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0.0, 1.75, 0.0)


func _bubble_root(_index: int) -> Vector3:
	return Vector3(0.0, 0.5, 0.0)


func _start_round(question: Dictionary) -> void:
	for glow in _glows:
		if is_instance_valid(glow):
			glow.queue_free()
	_glows.clear()
	super._start_round(question)
	_digs = 0.0
	if _hero:
		_hold.active = true
		_spade.visible = true
		_hero.position = _hero_home(_things.size())
		_hero.rotation.y = 0.5
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
	_arm_lantern.call_deferred()


## Step 1: carry the spade to a heap (or tap its letter).
func _arm_lantern() -> void:
	if _round_locked or not is_inside_tree():
		return
	gesture.call("start_aim", func() -> Vector2: return screen_at(_hero.position + Vector3(0.5, 1.6, 0.3)),
		_mound_goals, _on_lantern, _move_lantern, "spade", Color("C9C9C9"))


## A heap can be chosen at the earth or at its letter.
func _mound_goals() -> Array[Rect2]:
	var bubbles := bubble_rects()
	var out: Array[Rect2] = []
	for i in bubbles.size():
		if i >= _things.size() or not is_instance_valid(_things[i]) or bubbles[i].position.x < -9000.0:
			out.append(Rect2(-9999, -9999, 1, 1))
			continue
		out.append(bubbles[i].merge(rect_at(_things[i].position + Vector3(0, 0.3, 0), 190.0)))
	return out


## The child looks where the spade is going.
func _move_lantern(pos: Vector2) -> void:
	if _hero:
		var p: Vector3 = stage.call("ground_point", pos, 0.0) - _hero.position
		_hero.rotation.y = lerp_angle(_hero.rotation.y, atan2(p.x, p.z), 0.2)


func _on_lantern(index: int) -> void:
	if index < 0:
		return
	_on_item_pressed(index)


func _on_right(index: int) -> void:
	var spot := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	_clear_others(index)
	# The hero walks over with the spade.
	var side := -1.0 if spot.position.x > 2.0 else 1.0
	var stand := spot.position + Vector3(1.30 * side, 0, 0.62)
	stage.call("play_anim", _hero, ["Run", "Walk"] as Array[String])
	_hero.rotation.y = atan2(stand.x - _hero.position.x, stand.z - _hero.position.z)
	var seconds := clampf(_hero.position.distance_to(stand) / 5.0, 0.5, 1.2)
	for k in int(seconds / 0.26):
		get_tree().create_timer(0.13 + 0.26 * float(k)).timeout.connect(func() -> void: AudioManager.play_sfx(load(DIG_SOUNDS % ["footstep_grass", k % 5]), 0.1))
	var walk := create_tween()
	walk.tween_property(_hero, "position", stand, seconds)
	walk.tween_callback(func() -> void: stage.call("play_anim", _hero, ["Digging"] as Array[String], 0.8))
	walk.tween_property(_hero, "rotation:y", _hero.rotation.y + angle_difference(_hero.rotation.y, atan2(spot.position.x - stand.x, spot.position.z - stand.z)), 0.2)
	walk.parallel().tween_property(self, "_digs", 1.0, 0.3).set_trans(Tween.TRANS_SINE)
	walk.tween_callback(_arm_dig.bind(spot))


## Step 2: rub the earth away (or tap it) until the chest comes up.
func _arm_dig(spot: Node3D) -> void:
	var area := rect_at(spot.position + Vector3(0, 0.3, 0), 230.0)
	gesture.call("start_rub", area, _dug.bind(spot), _digging.bind(spot), 800.0)
	_dig_last = 0.0


func _digging(f: float, spot: Node3D) -> void:
	if not is_instance_valid(spot):
		return
	var mound := spot.get_node("Mound") as Node3D
	var chest := spot.get_node("Chest") as Node3D
	var hole := spot.get_node("Hole") as Node3D
	mound.scale = Vector3(1.0 + 0.12 * f, maxf(0.02, 1.0 - 1.15 * f), 1.0 + 0.12 * f)
	mound.visible = f < 0.85
	hole.visible = f > 0.15
	hole.scale = Vector3.ONE * lerpf(0.45, 1.12, f)
	chest.visible = f > 0.25
	chest.position.y = lerpf(-1.35, -0.42, f)
	chest.rotation.z = 0.05 * sin(_clock * 18.0) * f
	(spot.get_node("Flag") as Node3D).rotation.z = -0.9 * f
	# Each bit of digging: the spade goes in and clods fly out.
	if f - _dig_last > 0.08:
		_dig_last = f
		var stab := create_tween()
		stab.tween_property(self, "_stab", 1.0, 0.09).set_ease(Tween.EASE_IN)
		stab.tween_property(self, "_stab", 0.0, 0.20).set_trans(Tween.TRANS_SINE)
		AudioManager.play_sfx(load(DIG_SOUNDS % ["impactSoft_heavy", randi() % 3]), 0.12)
		place.call("dirt", spot.position + Vector3(0.0, 0.3 * (1.0 - f), 0.35))
		if randi() % 2 == 0:   # and a little stone
			place.call("_drop", spot.position + Vector3(0.0, 0.3, 0.3), Vector3(randf_range(-2.0, 2.0), 3.6, 1.2), 1.1, 0.09, Color("C9BBA6"))


func _dug(spot: Node3D) -> void:
	AudioManager.play_coin_sound()
	create_tween().tween_property(self, "_digs", 0.0, 0.3)
	if _hero:
		stage.call("play_anim", _hero, ["Idle"] as Array[String])
		_face_us()
	if is_instance_valid(spot):
		_digging(1.0, spot)
		var chest := spot.get_node("Chest") as Node3D
		var up := create_tween()
		up.tween_property(chest, "position:y", 0.22, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		up.tween_property(chest, "position:y", -0.04, 0.15)
		up.parallel().tween_property(chest, "rotation:z", 0.0, 0.15)
		up.tween_callback(func() -> void:
			AudioManager.play_sfx(load(DIG_SOUNDS % ["impactWood_medium", 0]), 0.05)
			for k in 5:
				place.call("puff", spot.position + Vector3(cos(float(k) * 1.26), 0.15, 0.4 + 0.6 * sin(float(k) * 1.26)), Vector3(cos(float(k) * 1.26) * 0.8, 0.35, 0.3), 0.42, 0.9, Color(0.82, 0.70, 0.52, 0.5)))
		sparkle(spot.position + Vector3(0, 0.8, 0), Color("FFD54A"), 10)
	_arm_key.bind(spot).call_deferred()


## The hero turns half round to the child, the chest still at the side.
func _face_us() -> void:
	create_tween().tween_property(_hero, "rotation:y", 0.55 * signf(sin(_hero.rotation.y)), 0.3)


## Step 3: bring the key to the chest (or tap the chest).
func _arm_key(spot: Node3D) -> void:
	var chest := spot.get_node_or_null("Chest") as Node3D
	gesture.call("start_drag", screen_at(_hero.position + Vector3(1.0 * signf(_hero.position.x - spot.position.x), 1.1, 0.4)), rect_at(spot.position + Vector3(0, 0.6, 0), 210.0),
		_unlock.bind(chest), Callable(), "key", Color("F2C94C"))


func _unlock(chest: Node3D) -> void:
	var color: Color = GEM_COLORS[(_round + _found.size()) % GEM_COLORS.size()]
	var tween := create_tween()
	if not is_instance_valid(chest):
		tween.tween_interval(0.1)
		tween.tween_callback(_round_done)
		return
	var index := _things.find(chest.get_parent())
	# The key goes in and turns (click, click), then the lid bounces open.
	var key: Node3D = place.call("part", "key", TreasureStage.plain(), Vector3(0.0, 0.52, 1.05), chest, DIR)
	key.rotation.x = -PI * 0.5
	key.scale = Vector3.ONE * 0.6
	tween.tween_property(key, "position:z", 0.80, 0.2)
	tween.tween_property(key, "rotation:z", PI * 0.5, 0.25).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_click))
	tween.tween_property(chest, "scale", Vector3(1.08, 0.94, 1.08), 0.08)
	tween.tween_property(chest, "scale", Vector3.ONE, 0.1)
	tween.tween_callback(key.queue_free)
	tween.tween_callback(_open_light.bind(chest, color, index))
	tween.tween_property(chest.get_node("Lid"), "rotation:x", -2.05, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(chest.get_node("Lid"), "rotation:x", -1.85, 0.2)
	tween.tween_interval(1.25)
	tween.tween_callback(_fly_gem.bind(chest, color))
	tween.tween_interval(0.75)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	super._on_wrong(index)
	# Only a few puffs of dust here.
	var spot := _things[index]
	for k in 3:
		place.call("puff", spot.position + Vector3(0.7 * float(k - 1), 0.45, 0.4), Vector3(0.4 * float(k - 1), 0.5, 0.2), 0.5, 1.0, Color(0.84, 0.72, 0.55, 0.6))
	get_tree().create_timer(0.8).timeout.connect(func() -> void:
		var g := gesture
		if g and not (bool(g.get("active")) and str(g.get("kind")) == "aim"):
			_arm_lantern())


## Light pours out, a gem rises with the letter; joy all round.
func _open_light(chest: Node3D, color: Color, index: int) -> void:
	if not is_instance_valid(chest):
		return
	var look: ShaderMaterial = TreasureStage.made("""
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
uniform float strong = 0.0;
varying float side;
void vertex() { side = atan(VERTEX.z, VERTEX.x); }
void fragment() {
	ALBEDO = vec3(1.0, 0.80, 0.36);
	ALPHA = COLOR.a * strong * (0.34 + 0.14 * sin(side * 9.0 + TIME * 1.4) + 0.08 * sin(side * 17.0 - TIME * 2.1));
}
""")
	var glow: MeshInstance3D = place.call("part", "glow", look, Vector3(0.0, 0.05, 0.0), chest, DIR)
	_glows.append(glow)
	create_tween().tween_method(func(k: float) -> void: look.set_shader_parameter("strong", k), 0.0, 1.0, 0.5)
	for k in 4:   # what else lies in the chest
		var small := _gem(chest, k, GEM_COLORS[(k * 2 + 1) % GEM_COLORS.size()], Vector3(-0.42 + 0.28 * float(k), 0.66, 0.06 * float(k % 2)), 0.42)
		small.rotation = Vector3(0.5, float(k), 0.6)
	var gem := _gem(stage.world, _found.size(), color, chest.global_position + Vector3(0, 0.8, 0), 0.9)
	chest.set_meta("gem", gem)
	var rise := create_tween()
	rise.tween_property(gem, "position:y", gem.position.y + 0.62, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	stage.call("spin", gem, Vector3.UP, 2.4)
	_show_letter(index, func() -> Vector3: return chest.global_position + Vector3(0.0, 2.30, 0.0))
	place.call("sparkle", chest.global_position + Vector3(0, 1.0, 0), 30)
	AudioManager.play_coin_sound()
	if _hero:
		_hold.active = false
		_spade.visible = false
		stage.call("play_anim", _hero, ["Celebrate", "Idle"] as Array[String])
		place.call("rejoice", _hero.position)
	_lean_in(chest.global_position, 0.7)


func _gem(parent: Node3D, kind: int, color: Color, at: Vector3, size: float) -> MeshInstance3D:
	var look := StandardMaterial3D.new()
	look.vertex_color_use_as_albedo = true
	look.albedo_color = color.lightened(0.12)
	look.emission_enabled = true
	look.emission = color
	look.emission_energy_multiplier = 0.35
	look.roughness = 0.15
	var gem: MeshInstance3D = place.call("part", ["jewel_a", "jewel_b", "jewel_c"][kind % 3], look, at, parent, DIR)
	gem.scale = Vector3.ONE * size
	return gem


func _fly_gem(chest: Node3D, color: Color) -> void:
	_hide_letter()
	if not is_instance_valid(chest):
		_found.append(color)
		return
	var gem: Node3D = chest.get_meta("gem", null)
	var from := screen_at(chest.global_position + Vector3(0.0, 1.7, 0.0)) - _map.position
	if gem and is_instance_valid(gem):
		from = screen_at(gem.global_position) - _map.position
		gem.queue_free()
	_gem_way = [from, color, 0.0]
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void: _gem_way[2] = f, 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	fly.tween_callback(func() -> void:
		_gem_way = []
		_found.append(color)
		AudioManager.play_ui_sound(AudioManager.ui_click))


func _process(delta: float) -> void:
	super._process(delta)
	if _hero == null:
		return
	_reach.position = _hero.position
	_reach.rotation.y = _hero.rotation.y
	var foot: Vector3 = (CARRY[0] as Vector3).lerp((DIG_UP[0] as Vector3).lerp(DIG_DOWN[0], _stab), _digs)
	var top: Vector3 = (CARRY[1] as Vector3).lerp((DIG_UP[1] as Vector3).lerp(DIG_DOWN[1], _stab), _digs)
	var up := (top - foot).normalized()
	var side := Vector3.RIGHT.slide(up).normalized() if absf(up.x) < 0.9 else Vector3.BACK
	_spade.transform = Transform3D(Basis(side, up, side.cross(up)) * (SPADE_LONG / 1.35), foot)


const PAPER := Color("F6E6BC")
const INK := Color("8A5E36")


## The treasure map: parchment and the sights of the garden ...
func _draw_paper(ci: Control) -> void:
	var r := Rect2(Vector2.ZERO, ci.size)
	ci.draw_rect(Rect2(8, 12, r.size.x - 16, r.size.y - 14), Color(0, 0, 0, 0.18))
	ci.draw_rect(Rect2(8, 6, r.size.x - 16, r.size.y - 12), PAPER)
	for k in 9:   # old paper: spots and a worn edge
		ci.draw_circle(Vector2(50.0 + 71.0 * float(k), 18.0 + float((k * 37) % 84)), 9.0 + float(k % 4) * 4.0, Color(PAPER.darkened(0.10), 0.35))
		ci.draw_colored_polygon(PackedVector2Array([Vector2(28.0 + 72.0 * float(k), 5), Vector2(42.0 + 72.0 * float(k), 5), Vector2(35.0 + 72.0 * float(k), 11)]), PAPER.darkened(0.22))
	ci.draw_rect(Rect2(20, 14, r.size.x - 40, r.size.y - 28), Color(INK, 0.45), false, 2.0)
	for x: float in [0.0, r.size.x - 16.0]:
		ci.draw_rect(Rect2(x, 2, 16, r.size.y - 4), Color("C99B55"))
		ci.draw_rect(Rect2(x + 3, 2, 4, r.size.y - 4), Color("E4C083"))
		for y: float in [2.0, r.size.y - 2.0]:
			ci.draw_circle(Vector2(x + 8, y), 10.0, Color("A6702F"))
			ci.draw_circle(Vector2(x + 6, y - 2), 4.0, Color("D7A763"))
	_draw_sights(ci, r)


## ... a dotted path and an X for each clue; found gems sit on their X's.
func _draw_map(ci: Control, t: float) -> void:
	var r := Rect2(Vector2.ZERO, ci.size)
	var count := maxi(1, rounds_total)
	var points: Array[Vector2] = []
	for i in count:
		points.append(Vector2(60.0 + (r.size.x - 120.0) * float(i) / float(maxi(1, count - 1)), r.size.y * 0.55 + 22.0 * sin(float(i) * 1.7)))
	for i in points.size() - 1:
		for k in 9:
			if k % 2 == 0:
				ci.draw_line(points[i].lerp(points[i + 1], float(k) / 9.0), points[i].lerp(points[i + 1], float(k + 1) / 9.0), Color("C0392B") if i < _found.size() else INK, 3.5, true)
	for i in points.size():
		var c := points[i]
		if i < _found.size():
			ci.draw_circle(c, 22.0, Color(1, 0.95, 0.6, 0.5 + 0.2 * sin(t * 3.0 + float(i))))
			MapArt.gem_shape(ci, c, 17.0, _found[i], t + float(i))
		else:
			var now := i == _found.size()
			var arm := 13.0 * (1.0 + 0.15 * sin(t * 4.0)) if now else 9.0
			for turn: float in [-1.0, 1.0]:
				ci.draw_line(c + Vector2(-arm, -arm * turn), c + Vector2(arm, arm * turn), Color("C0392B") if now else Color("A9844A"), 6.0 if now else 4.0, true)
	if not _gem_way.is_empty() and _found.size() < points.size():
		var f: float = _gem_way[2]
		var p := (_gem_way[0] as Vector2).lerp(points[_found.size()], f) + Vector2(0.0, -70.0 * sin(PI * f))
		for k in 5:
			ci.draw_circle(p + Vector2(cos(t * 6.0 + float(k) * 1.26), sin(t * 6.0 + float(k) * 1.26)) * 30.0, 4.0, Color(1.0, 0.86, 0.35, 0.8))
		MapArt.gem_shape(ci, p, lerpf(38.0, 17.0, f), _gem_way[1], t)


## Little pictures on the map: gate, palm, cave, well, compass.
func _draw_sights(ci: Control, r: Rect2) -> void:
	var soft := Color(INK, 0.55)
	var gate := Vector2(r.size.x * 0.21, 48)
	ci.draw_rect(Rect2(gate + Vector2(-17, -22), Vector2(34, 24)), Color("D08A5E"))
	ci.draw_circle(gate + Vector2(0, -7), 9.0, PAPER)
	ci.draw_rect(Rect2(gate + Vector2(-9, -7), Vector2(18, 9)), PAPER)
	var palm := Vector2(r.size.x * 0.32, r.size.y - 18)
	ci.draw_line(palm, palm + Vector2(5, -24), Color("A6702F"), 4.0, true)
	for k in 5:
		var a := -PI + PI * float(k) / 4.0
		ci.draw_line(palm + Vector2(5, -24), palm + Vector2(5, -24) + Vector2(cos(a) * 15.0, sin(a) * 8.0 + 4.0), Color("6FA052"), 4.0, true)
	var cave := Vector2(r.size.x * 0.60, 46)
	ci.draw_colored_polygon(PackedVector2Array([cave + Vector2(-26, 0), cave + Vector2(-15, -18), cave + Vector2(2, -25), cave + Vector2(18, -14), cave + Vector2(27, 0)]), Color("9DB06A"))
	ci.draw_circle(cave + Vector2(0, -6), 7.0, Color("6A4A30"))
	ci.draw_rect(Rect2(cave + Vector2(-7, -6), Vector2(14, 6)), Color("6A4A30"))
	var wave := Vector2(r.size.x * 0.78, r.size.y - 26)
	for k in 3:
		ci.draw_arc(wave + Vector2(14.0 * float(k), 0), 7.0, PI, TAU, 8, Color("6FAFC4"), 3.0, true)
	var cc := Vector2(r.size.x - 48, 36)
	ci.draw_circle(cc, 18, Color("E8D29A"))
	ci.draw_arc(cc, 18, 0, TAU, 24, soft, 2.0, true)
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, -16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("C0392B"))
	ci.draw_colored_polygon(PackedVector2Array([cc + Vector2(0, 16), cc + Vector2(5, 0), cc + Vector2(-5, 0)]), Color("5E3B1A"))


func _restart() -> void:
	_found.clear()
	super._restart()
