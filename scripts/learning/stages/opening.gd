extends Control
## Opening - the first scene of stage 1. In the yard a grain of sugar walks by
## itself; the child touches it and the eye goes down into the ant's world.
## A finger follows the ants home, the rut of the fair's cart is found, and the
## name of the stage appears. Everything can be skipped with ».
##
## finished: the child touched "অভিযান শুরু করি" (or »). closed: ← or ✕.

signal finished
signal closed

const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const Yard = preload("res://scripts/learning/activities/yard_stage.gd")
const AntWorld = preload("res://scripts/learning/stage/ant_world.gd")
const DoelHelperScript = preload("res://scripts/learning/doel_helper.gd")
const GestureLayer = preload("res://scripts/learning/activities/gesture_layer.gd")
const VoiceLines = preload("res://scripts/learning/voice_lines.gd")
const HandArt = preload("res://scripts/ui/hand_art.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")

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
var _root: Control
var _doel: Control
var _touch: Control            # takes the tap on the grain, shows where
var _veil: ColorRect
var _gesture: Control
var _from: Array = WIDE
var _to: Array = CLOSE
var _k: float = 1.0
var _long: float = 1.0
var _eye_on: Control           # the stage whose camera moves
var _t: float = 0.0
var _walks: bool = true
var _over: bool = false
var _ready_to_touch: bool = false
signal _touched


## Rings and a hand over the grain, drawn above the picture.
class Touch extends Control:
	var scene: Object
	var t: float = 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		scene.call("_draw_touch", self, t)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_ant_stage = _stage()
	_ants = AntWorld.new()
	_ant_stage.world.add_child(_ants)
	_ants.call("fill", _ant_stage)
	_yard_stage = _stage()
	_yard = Yard.build(_yard_stage)
	_people()
	_root = Control.new()
	_root.size = KidUI.BASE_SIZE
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_touch = Touch.new()
	_touch.set("scene", self)
	_touch.size = KidUI.BASE_SIZE
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch.gui_input.connect(_on_touch)
	_root.add_child(_touch)
	_gesture = GestureLayer.new()
	_gesture.size = KidUI.BASE_SIZE
	_root.add_child(_gesture)
	_doel = Control.new()
	_doel.set_script(DoelHelperScript)
	_doel.set("show_bird", false)
	_doel.set("bubble_width", 470.0)
	_root.add_child(_doel)
	_doel.call("set_home", Vector2(1120, 470))
	_doel.set("bubble_offset", Vector2(-120, -300))
	_buttons()
	_veil = ColorRect.new()
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(AntWorld.MIST, 0.0)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veil)
	resized.connect(func() -> void: KidUI.fit_root(self, _root))
	KidUI.fit_root(self, _root)
	_look(_yard_stage, WIDE, WIDE, 0.01)
	_play()


func _stage() -> Control:
	var stage: Control = Stage3D.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	return stage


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


func _buttons() -> void:
	var back: Button = Kit.RoundButton.new().setup("cream", 100.0, "s_leave", 0.72)
	back.name = "Back"
	back.position = Vector2(22, 18)
	back.pressed.connect(func() -> void: _end(closed))
	_root.add_child(back)
	var skip: Button = Kit.RoundButton.new().setup("green", 100.0, "s_arrow", 0.62)
	skip.name = "Skip"
	skip.position = Vector2(1478, 18)
	skip.pressed.connect(func() -> void: _end(finished))
	_root.add_child(skip)


func _end(what: Signal) -> void:
	if _over:
		return
	_over = true
	AudioManager.play_ui_sound(AudioManager.ui_click)
	VoiceLines.stop()
	what.emit()
	queue_free()


# =============================================================================
# The story, beat by beat (every wait ends at once when the scene is over)
# =============================================================================

func _play() -> void:
	await _wait(0.6)
	_look(_yard_stage, WIDE, CLOSE, 3.4)
	await _wait(2.4)
	_yard_stage.call("act", _bird, "Surprise", 1.6)
	await _wait(0.9)
	await _say("s1_open_1", 4.6, func() -> void:
		_yard_stage.call("play_anim", _hero, ["SquatPoint"] as Array[String]))
	if _over:
		return
	_ready_to_touch = true
	_touch.mouse_filter = Control.MOUSE_FILTER_STOP
	await _touched
	if _over:
		return
	_ready_to_touch = false
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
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


func _wait(seconds: float) -> void:
	if not _over and is_inside_tree():
		await get_tree().create_timer(seconds).timeout


## Doel says a line; goes on when it has been heard (or read).
func _say(id: String, seconds: float, begin: Callable = Callable()) -> void:
	if _over or not is_inside_tree():
		return
	_doel.call("say", id, "", seconds)
	if begin.is_valid():
		begin.call()
	await _wait(seconds)
	while not _over and is_inside_tree() and VoiceLines.is_playing():
		await get_tree().process_frame


func _friend(clip: String) -> void:
	_ants.animals.play(_ants.friend, clip)


func _look(stage: Control, from: Array, to: Array, seconds: float) -> void:
	_eye_on = stage
	_from = from
	_to = to
	_long = seconds
	_k = 0.0


## Down to the grain, through a green mist, into the grass.
func _dive() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	_doel.call("hush")
	var at := _grain.position
	_look(_yard_stage, CLOSE, [at + Vector3(0.0, 0.16, 0.62), at + Vector3(0.0, 0.10, 0.0), 30.0], 1.25)
	await _wait(0.75)
	if _over:
		return
	var veil := create_tween()
	veil.tween_property(_veil, "color:a", 1.0, 0.45)
	await veil.finished
	_yard_stage.visible = false
	_yard_stage.call("freeze", true)
	_doel.set("show_bird", true)
	_doel.call("set_home", Vector2(130, 780))
	_doel.set("bubble_offset", Vector2(-70, -400))
	create_tween().tween_property(_veil, "color:a", 0.0, 0.7)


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


func _on_board(stage: Control, at: Vector3) -> Vector2:
	return ((stage.call("project", at) as Vector2) - _root.position) / _root.scale.x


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
	_t += delta
	if _k < 1.0:
		_k = minf(1.0, _k + delta / _long)
		var f := smoothstep(0.0, 1.0, _k)
		_eye_on.call("look", (_from[0] as Vector3).lerp(_to[0], f), (_from[1] as Vector3).lerp(_to[1], f), lerpf(_from[2], _to[2], f))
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


func _on_touch(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_try_touch((event as InputEventMouseButton).position)


func _try_touch(at: Vector2) -> void:
	if _ready_to_touch and at.distance_to(_on_board(_yard_stage, _grain.position + Vector3(0.0, 0.1, 0.0))) < 190.0:
		_touched.emit()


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
	if _ready_to_touch:
		for k in 2:
			var f := fmod(t * 0.7 + 0.5 * k, 1.0)
			ci.draw_arc(at, 40.0 + 74.0 * f, 0.0, TAU, 48, Color(1.0, 0.86, 0.32, 0.95 * (1.0 - f)), 8.0, true)
		HandArt.draw(ci, at + Vector2(10, 26 + 14.0 * absf(sin(t * 3.0))), 1.0, 1.0, 0.0)
