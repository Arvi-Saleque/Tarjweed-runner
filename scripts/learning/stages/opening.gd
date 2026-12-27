extends "res://scripts/learning/stages/scene.gd"
## Opening - the first scene of stage 1. In the yard a grain of sugar walks by
## itself; the child touches it and the eye goes down into the ant's world.
## A finger follows the ants home, the rut of the fair's cart is found, and the
## name of the stage appears. Everything can be skipped with ».
##
## finished: the child touched "অভিযান শুরু করি" (or »). closed: ← or ✕.

const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")

const SUGAR := Vector3(0.35, 0.0, 5.75)
const WIDE := [Vector3(0.4, 3.0, 11.6), Vector3(0.2, 1.7, 0.0), 42.0]
const CLOSE := [Vector3(0.25, 1.25, 9.1), Vector3(0.1, 0.78, 5.0), 36.0]
const ANTS := {"top": [Vector3(0.8, 8.4, 9.2), Vector3(0.1, 0.1, -1.0), 43.0], "friend": [Vector3(-0.7, 0.95, 4.8), Vector3(-0.8, 0.95, 0.0), 36.0],
	"way": [Vector3(-0.2, 3.3, 7.9), Vector3(0.6, 0.85, -1.4), 42.0], "home": [Vector3(3.2, 1.35, 1.4), Vector3(5.6, 0.95, -3.4), 42.0], "rut": [Vector3(1.2, 1.7, 5.4), Vector3(2.6, 1.9, -8.0), 44.0]}

var _yard_stage: Control
var _yard: Node3D
var _ant_stage: Control
var _ants: Node3D
var _hero: Node3D
var _bird: Node3D
var _grain: Node3D
var _gesture: Control
var _walks: bool = true


func _build() -> void:
	_ant_stage = _stage()
	_ants = AntWorld.new()
	_ant_stage.world.add_child(_ants)
	_ants.call("fill", _ant_stage)
	_yard_stage = _stage()
	_yard = Yard.build(_yard_stage)
	_people()


func _more() -> void:
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)


## The child's hero down on the heels, Doel beside, the grain between them.
func _people() -> void:
	_hero = _yard.call("add_hero", Vector3(-1.15, 0.0, 5.15), 1.05, 1.32, "Squat")
	_bird = _yard_stage.call("add_doel", Vector3(1.75, 0.0, 5.35), 2.5, 2.75)
	_yard.call("shade", _bird, 0.5)
	_grain = Node3D.new()
	_grain.position = SUGAR
	_yard.add_child(_grain)
	var sugar := MeshInstance3D.new()
	sugar.mesh = AntWorld._grain_of_sugar()
	sugar.material_override = AntWorld.sugar_look(Vector3(0.5, -0.75, -0.3).normalized())
	sugar.scale = Vector3.ONE * 0.27
	sugar.position.y = 0.105
	sugar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_grain.add_child(sugar)
	_yard.call("shade", _grain, 0.42)


# =============================================================================
# The story, beat by beat (every wait ends at once when the scene is over)
# =============================================================================

func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_bubble_width", 470.0)
	_doel.call("set_home", Vector2(1120, 470))
	_doel.set("bubble_offset", Vector2(-120, -300))
	_look(_yard_stage, WIDE, WIDE, 0.01)
	await _wait(0.6)
	_look(_yard_stage, WIDE, CLOSE, 3.4)
	await _wait(2.4)
	_yard_stage.call("act", _bird, "Surprise", 1.6)
	await _wait(0.9)
	await _say("s1_open_1", 4.6, func() -> void:
		_yard_stage.call("play_anim", _hero, ["SquatPoint"] as Array[String]))
	if _over:
		return
	await _wait_for_touch()
	if _over:
		return
	await _dive()
	if _over:
		return
	_look(_ant_stage, ANTS["top"], ANTS["friend"], 3.8)
	await _wait(3.0)
	_friend("cheer")
	await _say("s1_open_2", 4.0)
	_friend("hold")
	_look(_ant_stage, ANTS["friend"], ANTS["way"], 2.2)
	await _wait(2.3)
	if _over:
		return
	_doel.call("say", "s1_open_3", "", 4.0)
	await _follow()
	if _over:
		return
	_look(_ant_stage, ANTS["way"], ANTS["home"], 2.2)
	await _wait(1.6)
	await _say("s1_open_4", 2.6)
	_look(_ant_stage, ANTS["home"], ANTS["rut"], 2.6)
	await _wait(2.0)
	await _say("s1_open_5", 4.6)
	await _say("s1_open_6", 4.0)
	if not _over:
		_title()


func _friend(clip: String) -> void:
	_ants.animals.play(_ants.friend, clip)


## Down to the grain, through a green mist, into the grass.
func _dive() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_doel.call("hush")
	var at := _grain.position
	_look(_yard_stage, CLOSE, [at + Vector3(0.0, 0.16, 0.62), at + Vector3(0.0, 0.10, 0.0), 30.0], 1.25)
	await _wait(0.75)
	if _over:
		return
	await _change(_yard_stage, _ant_stage, AntWorld.MIST, func() -> void:
		_doel.set("show_bird", true)
		_doel.call("set_home", Vector2(130, 780))
		_doel.set("bubble_offset", Vector2(-70, -400)))


## The finger goes along the ants' way; any slip only waits.
func _follow() -> void:
	var points := PackedVector2Array()
	for p: Vector3 in _ants.way:
		var at := _on_board(_ant_stage, p + Vector3(0.0, 0.12, 0.0))
		if at.x > 130.0 and at.x < 1500.0:
			points.append(at)
	var fine := PackedVector2Array()
	for i in points.size() - 1:
		for k in 3:
			fine.append(points[i].lerp(points[i + 1], k / 3.0))
	fine.append(points[-1])
	var done := [false]
	_gesture.call("start_trace", fine, Color("F2B63C"), func() -> void: done[0] = true)
	while not _over and not done[0] and is_inside_tree():
		await get_tree().process_frame
	if not _over:
		AudioManager.play_coin_sound()


## The name of the stage, and the way on.
func _title() -> void:
	var card := Control.new()
	card.size = KidUI.BASE_SIZE
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(card)
	_root.move_child(card, _doel.get_index())
	card.add_child(Kit.patch("panel", Vector2(920, 430), Vector2(340, 236)))
	var ribbon := Kit.ribbon("ছোট্ট পায়ের পথ", 860, 74)
	ribbon.position = Vector2(370, 190)
	card.add_child(ribbon)
	var line := Kit.label("চলো, ছোট্ট বন্ধুদের সাহায্য করি!", 46, Color("4A5B4E"))
	line.position = Vector2(360, 356)
	line.size = Vector2(880, 80)
	card.add_child(line)
	var go: Button = Kit.PillButton.new().setup("অভিযান শুরু করি", "green", Vector2(560, 124), 54, "s_arrow", true)
	go.name = "Go"
	go.position = Vector2(520, 474)
	go.pressed.connect(func() -> void: _end(finished))
	card.add_child(go)
	KidUI.breathe(go, 0.03, 1.6)
	KidUI.pop_in(card)
	_friend("cheer")


# =============================================================================
# Every frame
# =============================================================================

func _process(delta: float) -> void:
	super._process(delta)
	if _grain and _yard_stage.visible:
		# Nobody carries it, as it seems: small steps, a little rocking.
		var step := fmod(_t, 1.7)
		if _walks and step < 1.1:
			_grain.position.x += delta * 0.055
			if _grain.position.x > SUGAR.x + 0.42:
				_grain.position.x = SUGAR.x + 0.42
		_grain.rotation = Vector3(0.10 * sin(_t * 13.0), 0.25 * sin(_t * 0.9), 0.12 * sin(_t * 11.0)) * (1.0 if step < 1.1 else 0.0)
	if _yard_stage.visible and _bird:
		_bird.call("set_talking", VoiceLines.is_playing())


func _try_touch(at: Vector2) -> void:
	if at.distance_to(_on_board(_yard_stage, _grain.position + Vector3(0.0, 0.1, 0.0))) < 190.0:
		_touched.emit(at)


func _draw_touch(ci: Control, t: float) -> void:
	if not _yard_stage.visible:
		return
	var at := _on_board(_yard_stage, _grain.position + Vector3(0.0, 0.16, 0.0))
	# The sun plays on it: a star with four long rays.
	var shine := 0.55 + 0.45 * sin(t * 2.6)
	var star := at + Vector2(16, -22)
	for k in 4:
		var way := Vector2.from_angle(PI * 0.5 * k + 0.2)
		var side := way.orthogonal() * 5.0
		var long := (58.0 if k % 2 == 0 else 38.0) * (0.55 + 0.45 * shine)
		ci.draw_colored_polygon(PackedVector2Array([star + side, star + way * long, star - side, star - way * 6.0]), Color(1.0, 0.98, 0.86, 0.55 + 0.4 * shine))
	ci.draw_circle(star, 8.0, Color(1, 1, 1, 0.9))
	if _can_touch:
		_draw_call(ci, at, t)
