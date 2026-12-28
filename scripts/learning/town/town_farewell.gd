extends "res://scripts/learning/town/town_done.gd"
## স্টেজ ২-এর মহা বিদায় (after 2.24) - the town says goodbye. The night harbour, where everybody has come; the boat that leaves; the town from the air, its quarters lighting
## up one after the other; a letter among the stars; what the child has done (TownDone); and far out, a light.
##
## One performance is a chain of parts (_perform). Every part waits through _after(), and every tween is made by _tw(): so » can end the show at any moment (_drop), whatever
## is running, and the last page stands there complete. The level was saved before the first picture (MissionScreen._save_early): nothing here gives or takes anything.
## Seen once, it is not forced on the child again: then the last page comes at once, with the button that plays it again. Only one 3D world lives at a time.

const Harbour = preload("res://scripts/learning/town/farewell_harbour.gd")
const StarLetter = preload("res://scripts/learning/town/star_letter.gd")
const Journey = preload("res://scripts/learning/journey.gd")
const WATER_SOUND := preload("res://assets/Audio/ambience/night_water.ogg")
const SEEN := "stage2_farewell_seen"
const LEVEL := "s2_l24"
const LETTER := "23_lam"               # the letter the child joined out of stars in 2.13

## The show again, from the map or from the last page: it ends where it was called.
var replay := false

var _show := 0                         # the number of this performance; what belongs to an older one stops
var _tweens: Array[Tween] = []
var _guests: Array[Node] = []          # what a part has put on the board for a while
var _water: AudioStreamPlayer
var _at_end := false
var _follow := Callable()              # the eye goes along with something: gives [from, at, fov]
var _eye: Array = []


func _build() -> void:
	if _comes():
		_to_harbour()
	else:
		_to_air()


## Whether the whole show plays (else only the last page, or nothing for a level that was not passed).
func _comes() -> bool:
	return replay or Journey.is_passed(LEVEL) and not bool(SaveManager.get_setting(SEEN, false))


func _more() -> void:
	_water = AudioStreamPlayer.new()
	var loop := WATER_SOUND.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	_water.stream = loop
	_water.bus = AudioManager.BUS_SFX
	_water.volume_db = -60.0
	add_child(_water)
	if AudioManager._sfx_enabled:
		_water.play()


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(1420, 700))
	var skip := _root.get_node("Skip") as Button
	skip.pivot_offset = skip.size
	for link in skip.pressed.get_connections():
		skip.pressed.disconnect(link["callable"])
	skip.pressed.connect(_skip)
	if not replay and not Journey.is_passed(LEVEL):      # (the check comes once more first: no farewell for what is not done)
		_end.call_deferred(finished)
		return
	if _comes():
		_perform()
	else:
		_finale(false)


# --- the performance ---------------------------------------------------------------

func _perform() -> void:
	_show += 1
	_at_end = false
	var me := _show
	_quiet_buttons(true)
	for part: Callable in [_harbour, _sail, _lights, _sky]:
		await part.call(me)
		if me != _show or _over:
			return
	_finale(true)


## Waits; false when this performance is over meanwhile (then nothing more may be touched).
func _after(seconds: float, me: int) -> bool:
	if _over or not is_inside_tree():
		return false
	await get_tree().create_timer(seconds, false).timeout
	return me == _show and not _over and is_inside_tree()


func _say_low(who: String, id: String, seconds: float, me: int) -> bool:
	if me != _show or _over:
		return false
	await _caption(who, id, seconds)
	return me == _show and not _over and is_inside_tree()


## The words go, and nobody speaks for a moment.
func _breath(seconds: float, me: int) -> bool:
	_hush_teller()
	return await _after(seconds, me)


func _tw() -> Tween:
	var tween := create_tween()
	_tweens.append(tween)
	return tween


## Everything of the running performance stops and goes.
func _drop() -> void:
	_show += 1
	_follow = Callable()
	_k = 1.0
	for tween in _tweens:
		if tween and tween.is_valid():
			tween.kill()
	_tweens.clear()
	for node in _guests:
		if is_instance_valid(node):
			node.queue_free()
	_guests.clear()
	_hush_teller()
	_doel.call("hush")
	VoiceLines.stop()


func _skip() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_click)
	if _at_end:
		_end(finished)
		return
	_drop()
	_finale(false)


func _again() -> void:
	AudioManager.play_ui_sound(AudioManager.ui_open)
	_drop()
	_clear_page()
	_to_harbour()
	_perform()


## In the show the two buttons are small and pale; on the last page as always.
func _quiet_buttons(on: bool) -> void:
	for id: String in ["Back", "Skip"]:
		var button := _root.get_node(id) as Control
		button.pivot_offset = Vector2(0.0 if id == "Back" else button.size.x, 0.0)
		button.scale = Vector2.ONE * (0.70 if on else 1.0)
		button.modulate.a = 0.62 if on else 1.0


# --- the worlds: one at a time -------------------------------------------------------

func _new_stage() -> void:
	_k = 1.0                                 # (no glide goes on in a world that is gone)
	if stage and is_instance_valid(stage):
		stage.queue_free()
	stage = _stage()
	move_child(stage, 0)


func _to_harbour() -> void:
	_new_stage()
	place = Harbour.build_night(stage)
	place.hero.position = Vector3(-4.6, 0.0, 6.2)
	place.hero.rotation.y = PI * 0.5
	place.doel.position = Vector3(-5.6, 1.1, 6.5)
	_view = [Vector3(5.6, 4.4, 17.4), Vector3(-0.4, 2.6, 0.0), 40.0]
	stage.call("look", _view[0], _view[1], _view[2])


func _to_air() -> void:
	_new_stage()
	_night_town()


## Another place behind a dark veil (never white: it is night).
func _veil_to(build: Callable, me: int) -> bool:
	_veil.color = Color(0.03, 0.05, 0.14, _veil.color.a)
	_tw().tween_property(_veil, "color:a", 1.0, 0.45)
	if not await _after(0.5, me):
		return false
	_follow = Callable()
	build.call()
	if not await _after(0.12, me):
		return false
	_tw().tween_property(_veil, "color:a", 0.0, 0.8)
	return true


func _glance(to: Array, seconds: float) -> void:
	_look(stage, _view, to, seconds)
	_view = to


# --- 4 the night harbour --------------------------------------------------------------

func _harbour(me: int) -> void:
	var port := place
	port.greet(true)
	_glance([Vector3(3.4, 3.3, 13.6), Vector3(-0.2, 1.7, 2.0), 38.0], 4.2)
	_walk(port, Vector3(3.3, 0.0, 6.0), 3.0)
	_beside(port, Vector3(4.6, 2.3, 4.6), 3.0)
	if not await _after(3.1, me):
		return
	# It stops, and turns round once more to all of them.
	_tw().tween_property(port.hero, "rotation:y", -PI * 0.62, 0.7).set_trans(Tween.TRANS_SINE)
	if not await _after(1.0, me):
		return
	Stage3D.act(port.hero, "Wave", 2.0, "Idle")
	for kind: String in ["student_girl", "visitor_child", "student_boy"]:
		port.say_hello(kind)
	if not await _say_low("ছোট বন্ধুরা", "fw_again", 2.6, me):
		return
	_glance([Vector3(1.4, 2.5, 11.6), Vector3(0.7, 1.5, 3.2), 35.0], 7.0)
	port.act("scribe", "talk")
	_show_gift()
	if not await _say_low("বই চাচা", "fw_gift", 2.8, me):
		return
	if not await _breath(0.35, me):
		return
	if not await _say_low("বই চাচা", "fw_teach", 2.8, me):
		return
	if not await _breath(0.35, me):
		return
	port.act("scribe", "wave")
	if not await _say_low("বই চাচা", "fw_bye", 1.7, me):
		return
	if not await _breath(0.3, me):
		return
	Stage3D.act(port.doel, "WingCelebrate", 1.6, "Idle")
	_glance([Vector3(9.6, 3.6, 16.4), Vector3(4.2, 1.5, 4.4), 38.0], 3.0)
	_walk(port, Vector3(6.35, 0.0, 6.35), 1.7)
	_beside(port, Vector3(8.2, 2.3, 4.0), 1.7)
	if not await _say_low("দোয়েল", "fw_go", 2.8, me):
		return
	_tweens.append(port.board(0.9))
	_hush_teller()
	await _after(1.2, me)


## The little parcel that is opened only out on the water (_hint).
func _show_gift() -> void:
	var gift := Kit.pic("i_book", Vector2(170, 170), Vector2(420, 300))
	gift.texture = load("res://assets/premium/ui/rewards/R_letter.png")
	gift.pivot_offset = gift.size * 0.5
	gift.scale = Vector2.ONE * 0.2
	_root.add_child(gift)
	_root.move_child(gift, _doel.get_index())
	_guests.append(gift)
	var go := _tw()
	go.tween_property(gift, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_interval(1.7)
	go.tween_property(gift, "modulate:a", 0.0, 0.4)


func _walk(port: Node3D, to: Vector3, seconds: float) -> void:
	var hero: Node3D = port.hero
	var way := to - hero.position
	_tw().tween_property(hero, "rotation:y", atan2(way.x, way.z), 0.25)
	Stage3D.play_anim(hero, ["Walk"] as Array[String])
	var go := _tw()
	go.tween_property(hero, "position", to, seconds)
	go.tween_callback(func() -> void: Stage3D.play_anim(hero, ["Idle"] as Array[String]))
	for k in int(seconds / 0.42):
		var step := _tw()
		step.tween_interval(0.42 * k + 0.2)
		step.tween_callback(AudioManager.play_footstep)


func _beside(port: Node3D, to: Vector3, seconds: float) -> void:
	Stage3D.play_anim(port.doel, ["Fly"] as Array[String])
	port.doel.rotation.y = 0.0
	_tw().tween_property(port.doel, "position", to, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --- 6 the boat leaves -----------------------------------------------------------------

func _sail(me: int) -> void:
	var port := place
	port.sailing = true
	port.bird = 1
	AudioManager.play_sfx(load("res://assets/Audio/Gameplay/pond/splash_small.ogg"), 0.1)
	# A: from behind the child, over the water: all the lights, and everybody waving.
	_from_boat(port, Vector3(4.4, 3.7, 4.6), Vector3(0.6, 1.0, 3.6), 44.0)
	Stage3D.act(port.hero, "Wave", 3.4, "Sit")
	if not await _after(4.0, me):
		return
	# B: from the quay, between those who stay.
	_cut([Vector3(-6.4, 2.5, 3.4), Vector3(9.0, 1.0, 7.2), 34.0], [Vector3(-5.6, 2.7, 3.5), Vector3(14.0, 1.0, 7.2), 31.0], 3.6)
	Stage3D.act(port.hero, "Wave", 3.0, "Sit")
	if not await _after(3.6, me):
		return
	# C: along with it over the still water, the bird ahead and round.
	port.bird = 2
	var side := func() -> Array:
		var at: Vector3 = port.boat.position
		return [at + Vector3(2.0, 1.9, 8.6), at + Vector3(0.4, 1.15, 0.0), 36.0]
	_eye = side.call()
	_follow = side
	if not await _after(3.6, me):
		return
	port.bird = 1
	# D: up and back, until the whole harbour lies there.
	_follow = Callable()
	_view = [stage.camera.position, port.boat.position + Vector3(0.4, 1.15, 0.0), 36.0]
	_glance([Vector3(34.0, 21.0, 32.0), Vector3(8.0, 0.0, -5.0), 44.0], 4.2)
	await _after(3.2, me)


## The eye hangs over the boat, on the far side, and looks back at `at`.
func _from_boat(port: Node3D, over: Vector3, at: Vector3, fov: float) -> void:
	var go := func() -> Array:
		return [port.boat.position + over, at, fov]
	_follow = go


func _cut(from: Array, to: Array, seconds: float) -> void:
	_follow = Callable()
	_eye = []
	_view = from
	stage.call("look", from[0], from[1], from[2])
	_glance(to, seconds)


# --- 7 the town of lights -----------------------------------------------------------------

func _lights(me: int) -> void:
	if not await _veil_to(func() -> void:
			_to_air()
			_view = [Vector3(-9.0, 17.0, 27.0), Vector3(-6.0, 0.0, 2.0), 39.0]
			stage.call("look", _view[0], _view[1], _view[2]), me):
		return
	_glance(Map.EYE, 5.4)
	if not await _after(0.4, me):
		return
	for i in 6:
		if _lit(i):
			_light(i)
			if i < 5:
				_road_light(i)
		if not await _after(0.62, me):
			return
	_crown()
	await _after(1.7, me)


# --- 8 the sky remembers ---------------------------------------------------------------------

func _sky(me: int) -> void:
	_glance([Vector3(0.8, 7.0, 24.0), Vector3(0.8, 20.0, -42.0), 46.0], 1.5)
	if not await _after(0.7, me):
		return
	var letter: Control = StarLetter.new().setup(LETTER, Vector2(300, 330))
	letter.position = Vector2(650, 150)
	letter.modulate.a = 0.0
	_root.add_child(letter)
	_root.move_child(letter, 0)
	_guests.append(letter)
	var draw := _tw()                        # (Doel begins to speak, and then the stars come and are joined)
	draw.tween_interval(0.9)
	draw.tween_property(letter, "modulate:a", 1.0, 0.6)
	draw.tween_property(letter, "joined", 1.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_bird_over()
	if not await _say_low("দোয়েল", "fw_sky1", 4.4, me):
		return
	if not await _breath(0.3, me):
		return
	var glow := _tw()                        # (and with "today" the whole letter shines)
	glow.tween_interval(0.3)
	glow.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_sparkle))
	glow.tween_property(letter, "lit", 1.0, 1.0).set_trans(Tween.TRANS_SINE)
	if not await _say_low("দোয়েল", "fw_sky2", 3.6, me):
		return
	if not await _breath(1.3, me):           # quiet: only the letter and the water
		return
	_tw().tween_property(letter, "modulate:a", 0.0, 0.6)
	_glance(Map.EYE, 1.8)
	await _after(1.5, me)


## Doel, low across the sky.
func _bird_over() -> void:
	var bird: Node3D = stage.call("add_doel", Vector3(-16.0, 9.5, -12.0), 5.0)
	Stage3D.play_anim(bird, ["Fly"] as Array[String])
	_guests.append(bird)
	_tw().tween_method(func(f: float) -> void:
		if is_instance_valid(bird):
			bird.position = Vector3(lerpf(-17.0, 19.0, f), 9.0 + 1.6 * sin(PI * f) + 0.3 * sin(f * 30.0), -12.0), 0.0, 1.0, 4.6)


# --- 9 the last page, and the light far out ------------------------------------------------------

func _finale(played: bool) -> void:
	_at_end = true
	_quiet_buttons(false)
	if not replay:
		SaveManager.set_setting(SEEN, true)
	_follow = Callable()
	_veil.color.a = 0.0
	if not played:                           # (skipped, or seen before: the town stands there, lit)
		if not (place is TownAir):
			_to_air()
		for i in 6:
			if _lit(i) and not _is_lit.has(i):
				_light(i, true)
				if i < 5:
					_road_light(i, true)
		_crown()
		_view = Map.EYE
		_k = 1.0
		stage.call("look", Map.EYE[0], Map.EYE[1], Map.EYE[2])
	_celebrate()


func _go_on() -> void:
	if replay:
		_end(finished)
		return
	_drop()
	_at_end = true                           # (» ends it from here too)
	_clear_page()
	_hint(_show)


## Out on the water, away from the town: the parcel of the harbour is another book, blue; and far off a small warm light. What it is, nobody says.
func _hint(me: int) -> void:
	var out := Vector3(-31.0, -0.35, 27.0)
	var boat := Node3D.new()
	boat.position = out
	boat.rotation.y = PI * 0.5
	place.add_child(boat)
	place.put("town_rowboat", Vector3.ZERO, 1.2, 0.0, boat)
	place.put("town_starlamp", Vector3(0.0, 0.62, -1.75), 0.24, 0.0, boat)
	place.add_glow(Vector3(0.0, 0.85, -1.7), Vector2(1.9, 1.9), Color("FFC65A"), false, boat, 0.9)
	var hero: Node3D = stage.call("add_hero", Vector3(0.0, 0.30, 0.75), PI, ["Sit", "Idle"] as Array[String], 1.45, "", 0)
	hero.reparent(boat, false)
	var bird: Node3D = stage.call("add_doel", out + Vector3(1.0, 2.2, 1.4), 2.6)
	Stage3D.play_anim(bird, ["Fly"] as Array[String])
	var ahead := Vector3.LEFT
	_far_island(out + ahead * 66.0)
	var far: MeshInstance3D = place.add_glow(out + ahead * 62.0 + Vector3(0.0, 1.7, -9.5), Vector2(7.0, 7.0), Color("FFC266"), false, null, 0.0)
	far.rotation.y = PI * 0.5                # (these lights are flat: it turns its face to the boat)
	_cut([out - ahead * 9.0 + Vector3(3.4, 3.4, 1.6), out + ahead * 14.0 + Vector3(0, 2.0, 0), 40.0], [out - ahead * 7.4 + Vector3(2.4, 3.0, 1.0), out + ahead * 20.0 + Vector3(0, 2.6, 0), 34.0], 7.0)
	_tw().tween_property(boat, "position", out + ahead * 5.0, 9.0)
	_tw().tween_property(bird, "position", out + ahead * 6.5 + Vector3(0.6, 2.3, 0.9), 7.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bird.rotation.y = atan2(-ahead.z, ahead.x)
	var book := Kit.pic("i_book", Vector2(270, 270), Vector2(250, 300))
	book.texture = load("res://assets/premium/ui/rewards/R_town_bluebook.png")
	book.pivot_offset = book.size * 0.5
	book.scale = Vector2.ONE * 0.2
	_root.add_child(book)
	_root.move_child(book, 0)
	_guests.append(book)
	var show_ := _tw()
	show_.tween_property(book, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	show_.tween_interval(2.8)
	show_.tween_property(book, "modulate:a", 0.0, 0.5)
	AudioManager.play_ui_sound(AudioManager.ui_sparkle)
	if not await _say_low("দোয়েল", "t24_new", 3.6, me):
		return
	var to_us: Vector3 = stage.camera.position - far.position      # its light on the water, towards whoever looks
	var path: MeshInstance3D = place.add_glow(Vector3(far.position.x + to_us.x * 0.24, out.y + 0.04, far.position.z + to_us.z * 0.24), Vector2(1.7, 30.0), Color("FFB054"), true, null, 0.0)
	path.rotation = Vector3(-PI * 0.5, atan2(to_us.x, to_us.z), 0.0)
	_tw().tween_method(func(f: float) -> void:
		(far.material_override as ShaderMaterial).set_shader_parameter("strong", f)
		(path.material_override as ShaderMaterial).set_shader_parameter("strong", 0.55 * f), 0.0, 1.0, 1.8)
	if not await _say_low("দোয়েল", "fw_hint", 4.0, me):
		return
	_end(finished)


## Far out, more guessed than seen: the island is one soft shape without a single edge of its own, mist lies before its foot, and the sea goes on behind it.
func _far_island(at: Vector3) -> void:
	stage.call("add_water", Vector3(-150.0, -0.56, at.z), Vector2(200.0, 260.0), false, Color("0C1638"), Color("16234E"), false)
	var island: Node3D = place.put("town_island", at + Vector3(0.0, -1.2, -4.0), 0.60, PI * 0.5)
	var haze := StandardMaterial3D.new()
	haze.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	haze.albedo_color = Color("26365F")
	for part_: Node in island.find_children("*", "MeshInstance3D", true, false) + [island]:
		if part_ is MeshInstance3D:
			(part_ as MeshInstance3D).material_override = haze
	for one: Array in [[17.0, 0.2, 150.0, 3.4, 0.30], [6.0, 0.4, 110.0, 5.0, 0.42], [3.0, 1.6, 78.0, 7.0, 0.30], [-6.0, 2.6, 140.0, 13.0, 0.26]]:     # [before it, height, wide, tall, strong]
		var mist: MeshInstance3D = place.add_glow(at + Vector3(one[0], one[1], -2.0), Vector2(one[2], one[3]), Color("6E86C4"), false, null, one[4])
		mist.rotation.y = PI * 0.5


# --- every frame ----------------------------------------------------------------------------------

func _process(delta: float) -> void:
	super(delta)
	if _follow.is_valid() and stage and is_instance_valid(stage):
		var to: Array = _follow.call()
		if _eye.is_empty():
			_eye = [stage.camera.position, _view[1], _view[2]]
		var f := 1.0 - exp(-2.6 * delta)       # (soft: the eye is never jerked along)
		_eye = [(_eye[0] as Vector3).lerp(to[0], f), (_eye[1] as Vector3).lerp(to[1], f), lerpf(_eye[2], to[2], f)]
		stage.call("look", _eye[0], _eye[1], _eye[2])
	if _water:                                 # the water is quieter while somebody speaks
		var loud := -60.0 if _over else (-19.0 if VoiceLines.is_playing() else (-11.0 if not _at_end else -17.0))
		_water.volume_db = move_toward(_water.volume_db, loud, delta * (40.0 if _over else 22.0))
