extends Control
## HeroRoom - where the child dresses the hero: a wooden veranda by the
## river. Two pictures lie on each other, seen by the same camera:
##   back   the veranda, the river, trees, a boat (Stage3D). On Low it is
##          drawn once and then stands still, for nothing;
##   front  only the round stand, the hero and Doel, always alive and in
##          full sharpness, and only as wide as they need.
## HeroCreator puts the page over it and asks: wear(), dye(), turn(), cheer().

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const PlaceStage = preload("res://scripts/learning/activities/place_stage.gd")
const PlayerOutfits = preload("res://scripts/player/player_outfits.gd")
const KidCharacter = preload("res://scripts/player/kid_character.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const EYE := Vector3(0.0, 2.85, 9.9)
const LOOK := Vector3(0.0, 1.70, 0.0)
const FOV := 27.0
## Where the veranda's floor lies in the river place.
const HOUSE := Vector3(0.0, 0.85, 14.0)
const STAND_TOP := 0.40
const HERO_SCALE := 1.42
## Gold that shines by itself: its light depends only on how it faces us, so
## it needs no lamp and no mirror picture.
const GOLD_SHADER := """
shader_type spatial;
render_mode unshaded;
void fragment() {
	vec3 n = normalize(NORMAL);
	float up = n.y * 0.62 - n.x * 0.34 + n.z * 0.16;
	vec3 c = mix(vec3(0.50, 0.26, 0.03), vec3(0.97, 0.66, 0.14), smoothstep(-0.70, 0.02, up));
	c = mix(c, vec3(1.0, 0.90, 0.52), smoothstep(0.15, 0.62, up));
	c = mix(c, vec3(1.0, 0.98, 0.86), pow(max(dot(n, normalize(vec3(-0.35, 0.72, 0.60))), 0.0), 22.0));
	ALBEDO = pow(c, vec3(2.2));
}
"""

## Where it is, and where its floor lies there (GarageRoom has its own).
var preset: String = "riverbank"
var house := HOUSE
var back: Control
var front: Control
var hero: Node3D
var doel: Node3D
var outfit: String = ""
var _place: Node3D
var _turner: Node3D
var _spin: float = 0.0        # where the hero is turned to; _turner follows
var _low: bool = false
var _wait: int = 40
var _fov: float = FOV
var _calm: float = 5.0        # until the child does something by itself
var _busy: float = 0.0        # a gesture still goes on
var _turn_no: int = 0


## `at` is where the stand is in the picture (0..1 from the left edge).
func setup(box: Vector2, at: float) -> void:
	size = box
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_low = GraphicsSettings.get_level() == "low"
	# On a squarer screen the eye opens wider: the stand and its two arrows
	# always have the room they have on 16:9.
	_fov = rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * box.y / box.x)))
	back = Stage3D.new()
	back.size = box
	add_child(back)
	_place = PresetStage.build(back, preset)
	back.call("look", house + EYE, house + LOOK, _fov)
	back.sun.rotation_degrees = Vector3(-34.0, 46.0, 0.0)
	var stand_at := _on_floor(at)
	_furnish(stand_at)

	front = Stage3D.new()
	front.set("stretch_shrink", 1)
	front.viewport.transparent_bg = true
	front.env.background_mode = Environment.BG_CLEAR_COLOR
	front.env.glow_enabled = false
	front.env.fog_enabled = false
	var mix := CanvasItemMaterial.new()
	mix.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	front.material = mix
	front.call("set_mood", "clear")
	front.env.ambient_light_color = Color(0.80, 0.77, 0.74)
	# (Low has the lighter models with plainer cloth: a little more light.)
	front.env.ambient_light_energy = 1.0 if _low else 0.68
	front.sun.rotation_degrees = Vector3(-32.0, 24.0, 0.0)
	front.sun.light_color = Color("FFF1DE")
	front.sun.light_energy *= 0.62 if _low else 0.38
	front.sun.shadow_opacity = 0.5
	add_child(front)
	_frame_front(at, stand_at.x)
	_build_stand(stand_at)


## The point of the floor under the picture's column `at`.
func _on_floor(at: float) -> Vector3:
	var half := tan(deg_to_rad(_fov * 0.5)) * size.x / size.y
	return Vector3(EYE.x + (at * 2.0 - 1.0) * half * (EYE.z + 0.1), 0.0, -0.1)


## The front picture: the same height and tilt of the eye, but straight in
## front of the stand, so that the round stand is not drawn askew.
func _frame_front(at: float, stand_x: float) -> void:
	var wide := minf(size.x, size.y * 0.98)
	front.size = Vector2(wide, size.y)
	front.position = Vector2(at * size.x - wide * 0.5, 0.0)
	var beside := Vector3(stand_x, 0.0, 0.0)
	front.call("look", EYE + beside, LOOK + beside, _fov)


func _furnish(stand_at: Vector3) -> void:
	var put := func(kind: String, at: Vector3, s: float, turn: float) -> Node3D:
		var node := back.call("add_village", kind, house + at, s, turn) as MeshInstance3D
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return node
	var left := stand_at.x
	put.call("veranda", Vector3(left + 1.05, 0.0, 0.0), 1.0, 0.0)
	for spot: Array in [[Vector3(left - 2.0, 0.0, 1.35), 1.15, "bush_hibiscus"], [Vector3(left + 7.2, 0.0, 0.8), 1.15, "bush_hibiscus"], [Vector3(left - 1.45, 0.0, -1.55), 0.8, "bush_pink"]]:
		put.call("big_pot", spot[0], spot[1], 0.3)
		var plant := back.call("add_nature", spot[2], house + (spot[0] as Vector3) + Vector3(0.0, 0.60 * float(spot[1]), 0.0), 0.62 * float(spot[1]), 0.8) as MeshInstance3D
		plant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A boat goes by on the water, where the page leaves the river open.
	var boat := back.call("add_village", "boat", Vector3(left - 0.3, 0.16, -2.7), 0.62, 0.12) as Node3D
	back.call("bob", boat, 0.05, 1.3)
	back.call("add_blob_shadow", put.call("mora", Vector3(left + 2.3, 0.0, -1.1), 0.9, 0.4), 0.42, true)


func _build_stand(at: Vector3) -> void:
	var green := front.call("add_village", "hero_stand", at, 0.92, 0.0) as MeshInstance3D
	green.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gold := front.call("add_village", "hero_stand_gold", at, 0.92, 0.0) as MeshInstance3D
	gold.material_override = PlaceStage.made(GOLD_SHADER)
	gold.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The stand's soft shadow on the planks, in both pictures' floor.
	var spot := Node3D.new()
	spot.position = house + at
	back.world.add_child(spot)
	back.call("add_blob_shadow", spot, 1.5, true)
	_turner = Node3D.new()
	_turner.position = at + Vector3(0.0, STAND_TOP, 0.0)
	front.world.add_child(_turner)
	doel = front.call("add_doel", at + Vector3(-0.84, STAND_TOP + 0.01, 0.42), 1.75, 0.35)


# =============================================================================
# The hero
# =============================================================================

## Puts another outfit on (or the first one).
func wear(id: String, color: int) -> void:
	if hero:
		hero.queue_free()
	var first := outfit.is_empty()
	outfit = id
	hero = front.call("add_hero", Vector3.ZERO, 0.0, ["Idle"] as Array[String], HERO_SCALE, id, color)
	if hero == null:
		return
	hero.reparent(_turner, false)
	if _low:
		# 2 GB phones: what was tried on before is let go at once.
		KidCharacter.forget_others(id.replace("bd_", "kid_"))
	front.call("add_blob_shadow", hero, 0.42 * HERO_SCALE, true)
	Stage3D.act(hero, "Wave" if first else "Happy", 2.4 if first else 1.0, "Idle")
	_busy = 2.6 if first else 1.2
	_calm = 8.0
	if not first:
		_pop()


func dye(color: int) -> void:
	if hero:
		PlayerOutfits.apply(hero, outfit, color)
		_pop(1.03)


func _pop(big: float = 1.07) -> void:
	var s := hero.scale
	hero.scale = s * Vector3(big, 2.0 - big, big)
	hero.create_tween().tween_property(hero, "scale", s, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## What the two do while nobody touches anything: [the child's clip, how long, Doel's clip].
const GESTURES := [["Wave", 2.2, ""], ["LookAround", 2.6, "HeadTilt"], ["Clap", 1.8, "HappyJump"], ["Point", 1.8, "WingCelebrate"], ["Happy", 1.1, "HappyJump"]]


## The next small gesture; the child and Doel answer each other.
func gesture() -> void:
	if _busy > 0.0 or hero == null:
		return
	var one: Array = GESTURES[_turn_no % GESTURES.size()]
	_turn_no += 1
	_busy = float(one[1]) + 0.3
	_calm = randf_range(6.0, 9.0) + _busy
	Stage3D.act(hero, one[0], one[1], "Idle")
	if doel and not str(one[2]).is_empty():
		get_tree().create_timer(0.35).timeout.connect(func() -> void:
			if is_instance_valid(doel):
				Stage3D.act(doel, one[2], 1.3, "Idle"))


## A finger that only taps: on Doel she beats her wings, on the child it waves, claps or jumps for joy.
func touch(at: Vector2) -> void:
	if doel and (front.position + (front.call("project", doel.position + Vector3(0.0, 0.3, 0.0)) as Vector2)).distance_to(at) < size.y * 0.11:
		AudioManager.play_ui_sound(AudioManager.ui_sparkle)
		Stage3D.act(doel, "WingCelebrate", 1.6, "Idle")
	elif hero and absf(front.position.x + (front.call("project", _front_place(hero) + Vector3(0.0, 0.9, 0.0)) as Vector2).x - at.x) < size.y * 0.17:
		AudioManager.play_ui_sound(AudioManager.ui_click)
		_busy = 0.0
		gesture()


func _front_place(node: Node3D) -> Vector3:
	return front.world.global_transform.affine_inverse() * node.global_position


## Turns the hero by `angle` (a finger's way, or a step of a button).
func turn(angle: float) -> void:
	_spin += angle


## Saved: the hero is glad, Doel beats her wings.
func cheer() -> void:
	_spin = roundf(_spin / TAU) * TAU
	if hero:
		Stage3D.act(hero, "Victory", 3.0, "Idle")
		_busy = 3.2
		_calm = 9.0
	if doel:
		Stage3D.act(doel, "WingCelebrate", 3.0, "Idle")


## A point `up` metres over the stand's middle and `side` metres beside it, in
## this control's own coordinates.
func spot(side: float, up: float) -> Vector2:
	return front.position + (front.call("project", _turner.position + Vector3(side, up, 0.0)) as Vector2)


func _process(delta: float) -> void:
	_busy = maxf(0.0, _busy - delta)
	_calm -= delta
	if _calm <= 0.0:
		gesture()
	if _turner:
		_turner.rotation.y = lerp(_turner.rotation.y, _spin, 1.0 - exp(-delta * 12.0))
	if _low and _wait > 0:
		_wait -= 1
		if _wait == 0:
			back.call("freeze", true)
