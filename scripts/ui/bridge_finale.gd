extends Control
## BridgeFinale - "সাঁকো বানাও", the little game at the end of a stage, a living 3D place by the river.
##
## An elephant calf (stages 1, 3, 5) or a tiger cub (2, 4, 6) waits on one bank; the child's own hero
## is on the other. Five letters are said one by one; each right pick sends one piece of the deck
## flying from the pile into its place. A wrong pick only wiggles that card and says the letter again:
## nothing is lost, and no card is taken away (so the last one is never a free guess). With five
## pieces the hero walks across, and the two cross back together while everyone is glad. The red ✕
## and the phone's Back leave it for another time.
## Runs while the game is paused (process mode always); the run under it is not drawn meanwhile.

signal finished

const HeroProfile = preload("res://scripts/story/hero_profile.gd")
const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const Stage3D = preload("res://scripts/learning/stage/stage3d.gd")
const StarBurst = preload("res://scripts/ui/star_burst.gd")
const GraphicsSettings = preload("res://scripts/settings/graphics_settings.gd")

const ROUNDS := 5
const CHOICES := 3
const EYE := Vector3(0.0, 3.7, 11.2)
const LOOK := Vector3(0.0, 0.30, -1.2)
const FOV := 40.0
const DECK := 0.62
const BANK := 3.55              # the bridge's ends
const HERO_AT := Vector3(5.05, 0.0, 0.45)
const FRIEND_AT := Vector3(-5.0, 0.0, 0.30)
const PILE := Vector3(5.9, 0.0, -1.5)

var stage: int = 1

var _root: Control
var _right_edge: Control
var _place: Control
var _hero: Node3D
var _friend: Node3D
var _doel: Node3D
var _pile: Array[Node3D] = []
var _planks: int = 0
var _walkers: Array = []        # who walks now: [node, how it steps]
var _time: float = 0.0
var _low: bool = false
var _sleep: float = 0.0
var _say_label: Label
var _speaker: Button
var _choice_row: Control
var _done_button: Button
var _round_ids: Array[String] = []
var _pool: Array[String] = []
var _round: int = 0
var _results: Dictionary = {}
var _busy: bool = false
var _finished: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_low = GraphicsSettings.get_level() == "low"
	KidUI.hide_world(self)
	_build_river()
	_root = KidUI.make_screen(self, Color(0, 0, 0, 0))
	resized.connect(_fit)
	_pick_letters()
	_build()
	_fit()
	_next_round.call_deferred()


func _pick_letters() -> void:
	if stage >= 1 and stage <= 4:
		for letter_id in ListenManager.get_stage_info(stage).get("letters", []):
			_pool.append(str(letter_id))
	else:
		for entry: Dictionary in ListenManager.get_all_letters():
			_pool.append(str(entry.get("id", "")))
	var shuffled := _pool.duplicate()
	shuffled.shuffle()
	for i in mini(ROUNDS, shuffled.size()):
		_round_ids.append(str(shuffled[i]))
	while _round_ids.size() < ROUNDS and not _pool.is_empty():
		_round_ids.append(_pool[randi() % _pool.size()])


func _friend_name() -> String:
	return "বাঘের ছানা" if stage % 2 == 0 else "হাতির ছানা"


# =============================================================================
# The river
# =============================================================================

func _build_river() -> void:
	_place = Stage3D.new()
	_place.name = "River"
	_place.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_place)
	_place.call("set_mood", "clear")
	_place.env.fog_enabled = false
	_place.sun.rotation_degrees = Vector3(-44.0, 30.0, 0.0)
	_place.call("add_ground", Color("6DB23F"))
	_place.call("add_water", Vector3(0.0, 0.05, -10.0), Vector2(6.9, 56.0), false)
	for one: Array in [["village", "house_mud_a", Vector3(-10.0, 0.0, -10.0), 1.1, 0.45], ["village", "house_tin_b", Vector3(9.6, 0.0, -12.0), 1.1, -0.35], ["village", "haystack", Vector3(-6.6, 0.0, -7.6), 1.0, 0.0], ["village", "nouka", Vector3(-0.4, 0.10, -8.6), 0.62, 0.9],
			["nature", "coconut", Vector3(-7.4, 0.0, -2.6), 1.25, 2.6], ["nature", "coconut_b", Vector3(8.6, 0.0, -4.4), 1.2, 0.2], ["nature", "mango", Vector3(-13.0, 0.0, -14.0), 1.5, 0.4], ["nature", "krishnachura", Vector3(6.0, 0.0, -17.0), 1.5, 2.4], ["nature", "banana", Vector3(-9.6, 0.0, -5.2), 1.15, 0.3], ["nature", "banana", Vector3(11.4, 0.0, -7.0), 1.15, 1.3],
			["nature", "kash", Vector3(-4.6, 0.0, -4.0), 1.0, 0.0], ["nature", "kash", Vector3(4.7, 0.0, -5.4), 1.0, 1.0], ["nature", "reed", Vector3(-3.7, 0.0, -2.6), 0.9, 0.4], ["nature", "reed", Vector3(3.8, 0.0, -2.4), 0.9, 1.4], ["nature", "lily", Vector3(1.8, 0.06, 2.9), 1.0, 0.4], ["nature", "lily", Vector3(-1.6, 0.06, -3.4), 1.0, 1.4], ["nature", "lily", Vector3(1.2, 0.06, -5.2), 0.9, 2.4],
			["nature", "bush_pink", Vector3(7.4, 0.0, -2.6), 0.9, 0.7], ["nature", "bush_hibiscus", Vector3(-6.8, 0.0, -1.6), 0.9, 1.2], ["nature", "flower_yellow", Vector3(-6.2, 0.0, 2.2), 1.4, 0.0], ["nature", "flower_red", Vector3(6.3, 0.0, 2.0), 1.4, 0.0]]:
		_still(_place.call("add_" + str(one[0]), one[1], one[2], one[3], one[4]))
	_still(_place.call("add_village", "sanko_frame", Vector3.ZERO, 1.0, 0.0))
	_place.call("add_clouds", 5, 12.0, -44.0)
	_place.call("join_still")
	for i in ROUNDS:
		var piece := _place.call("add_village", "sanko_plank", PILE + Vector3(0.04 * float(i % 2), 0.05 + 0.085 * float(i), 0.0), 0.92, 0.08 * float(i - 2)) as MeshInstance3D
		_still(piece)
		_pile.append(piece)
	_friend = _place.call("add_village", "tiger_cub" if stage % 2 == 0 else "elephant_calf", FRIEND_AT, 1.75 if stage % 2 == 0 else 1.45, PI * 0.5 - 0.35) as MeshInstance3D
	_still(_friend)
	_place.call("add_blob_shadow", _friend, 0.85)
	_hero = _place.call("add_hero", HERO_AT, -0.75, ["Wave", "Idle"] as Array[String], 1.4)
	_doel = _place.call("add_doel", Vector3(3.5, 1.44, 0.80), 2.4, -0.4)


func _still(node: MeshInstance3D) -> void:
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _low else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _fit() -> void:
	KidUI.fit_root(self, _root)
	if _root.scale.x <= 0.0:
		return
	var spare := _root.position / _root.scale.x
	_right_edge.position = Vector2(spare.x, -spare.y)
	_place.call("look", EYE, LOOK, rad_to_deg(2.0 * atan(tan(deg_to_rad(FOV * 0.5)) * maxf(1.0, 16.0 / 9.0 * size.y / maxf(size.x, 1.0)))))
	_wake(1.0)


## On Low the river is a still picture; it moves only while something happens.
func _wake(seconds: float) -> void:
	_sleep = maxf(_sleep, seconds)
	_place.call("freeze", false)


func _process(delta: float) -> void:
	_time += delta
	for one: Array in _walkers:
		(one[0] as Node3D).rotation.z = 0.05 * sin(_time * 9.0)
	if _low and _sleep > 0.0:
		_sleep -= delta
		if _sleep <= 0.0:
			_place.call("freeze", true)


## How high somebody stands at x: on the grass, or up on the deck.
static func height_at(x: float) -> float:
	return (DECK + 0.07) * (1.0 - smoothstep(BANK - 0.25, BANK + 0.55, absf(x)))


# =============================================================================
# The page
# =============================================================================

func _build() -> void:
	var ribbon := Kit.ribbon("সাঁকো বানাও", 700.0, 60)
	ribbon.name = "Ribbon"
	ribbon.position = Vector2(450, 4)
	_root.add_child(ribbon)
	_right_edge = Control.new()
	_right_edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_right_edge)
	var cross: Button = Kit.RoundButton.new().setup("red", 96.0, "s_cross", 0.72)
	cross.name = "Close"
	cross.position = Vector2(1484, 16)
	cross.pressed.connect(_finish)
	_right_edge.add_child(cross)
	_root.add_child(Kit.patch("pill_cream", Vector2(980, 78), Vector2(310, 590)))
	_say_label = Kit.label("", 34)
	_say_label.name = "Say"
	_say_label.position = Vector2(330, 589)
	_say_label.size = Vector2(940, 64)
	_root.add_child(_say_label)
	_speaker = Kit.RoundButton.new().setup("green", 140.0, "s_sound_white", 0.70)
	_speaker.name = "Speaker"
	_speaker.position = Vector2(196, 700)
	_speaker.pressed.connect(_say_current)
	_root.add_child(_speaker)
	_choice_row = Control.new()
	_choice_row.name = "Choices"
	_choice_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_choice_row)
	_done_button = Kit.PillButton.new().setup("চলো", "green", Vector2(380, 124), 60, "s_play")
	_done_button.name = "Done"
	_done_button.position = Vector2(610, 716)
	_done_button.pivot_offset = Vector2(190, 62)
	_done_button.visible = false
	_done_button.pressed.connect(_finish)
	_root.add_child(_done_button)


func _tell(text: String) -> void:
	_say_label.text = text
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
	_say_label.add_theme_font_size_override("font_size", int(minf(34.0, 34.0 * 930.0 / maxf(wide, 1.0))))


func _clear_choices() -> void:
	for child in _choice_row.get_children():
		_choice_row.remove_child(child)
		child.queue_free()


func _next_round() -> void:
	if _round >= _round_ids.size():
		_complete()
		return
	_busy = false
	_clear_choices()
	var answer := _round_ids[_round]
	var options: Array[String] = [answer]
	var others := _pool.duplicate()
	others.shuffle()
	var answer_glyph := str(ListenManager.get_letter(answer).get("letter", ""))
	for other in others:
		if options.size() >= CHOICES:
			break
		var glyph := str(ListenManager.get_letter(str(other)).get("letter", ""))
		if str(other) != answer and glyph != answer_glyph and not options.has(str(other)):
			options.append(str(other))
	if options.size() < CHOICES:
		for entry: Dictionary in ListenManager.get_all_letters():
			var id := str(entry.get("id", ""))
			if options.size() >= CHOICES:
				break
			if not options.has(id) and str(entry.get("letter", "")) != answer_glyph:
				options.append(id)
	options.shuffle()
	var box := Vector2(270, 196)
	for i in options.size():
		var letter_id := options[i]
		var card: Button = Kit.PressButton.new()
		card.name = "Pick_%s" % letter_id
		card.size = box
		card.pivot_offset = box * 0.5
		# From right to left.
		card.position = Vector2(400.0 + (box.x + 34.0) * float(options.size() - 1 - i), 672)
		var face := card.get("face") as Control
		card.add_child(face)
		face.add_child(Kit.patch("card", box + Vector2(28, 28), Vector2(-14, -10)))
		var letter := KidUI.make_arabic_label(str(ListenManager.get_letter(letter_id).get("letter", "")), 118, Color("12392B"))
		letter.name = "Letter"
		letter.position = Vector2(10, -16)
		letter.size = box - Vector2(20, -8)
		face.add_child(letter)
		card.pressed.connect(_on_pick.bind(letter_id, card))
		_choice_row.add_child(card)
		card.scale = Vector2.ONE * 0.6
		card.create_tween().tween_property(card, "scale", Vector2.ONE, 0.28).set_delay(0.05 * float(i)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_say_current()


func _say_current() -> void:
	if _round >= _round_ids.size():
		return
	var answer := _round_ids[_round]
	var letter: Dictionary = ListenManager.get_letter(answer)
	var start := Lang.f("%s নদী পার হতে চায়। ", _friend_name()) if _round == 0 else ""
	if ListenManager.play_letter_sound(answer):
		_tell(Lang.f("%sসাঁকো %s / %s · শোনো, কোন অক্ষর?", [start, KidUI.bn(_round + 1), KidUI.bn(ROUNDS)]))
	else:
		_tell(Lang.f("%sসাঁকো %s / %s · খোঁজো: %s", [start, KidUI.bn(_round + 1), KidUI.bn(ROUNDS), str(letter.get("bangla", ""))]))


func _on_pick(letter_id: String, card: Button) -> void:
	if _busy or _round >= _round_ids.size():
		return
	var answer := _round_ids[_round]
	if letter_id == answer:
		_busy = true
		_add_result(answer, true)
		_tell(Lang.t(HeroProfile.get_praise()) + Lang.t(" একটা কাঠ বসল!"))
		(card.get("face") as Control).modulate = Color(1.0, 0.94, 0.66)
		_lay_plank()
		var tween := create_tween()
		tween.tween_interval(1.3)
		tween.tween_callback(func() -> void:
			_round += 1
			_next_round())
	else:
		_add_result(answer, false)
		var wiggle := create_tween()
		wiggle.tween_property(card, "rotation", 0.08, 0.07)
		wiggle.tween_property(card, "rotation", -0.08, 0.1)
		wiggle.tween_property(card, "rotation", 0.0, 0.07)
		_tell("আবার শোনো...")
		_say_current.call_deferred()


func _add_result(letter_id: String, right: bool) -> void:
	var entry: Dictionary = _results.get(letter_id, {"right": 0, "wrong": 0})
	entry["right" if right else "wrong"] = int(entry.get("right" if right else "wrong", 0)) + 1
	_results[letter_id] = entry


## The top piece of the pile flies over and lies down, the first one at the friend's bank.
func _lay_plank() -> void:
	_wake(2.0)
	AudioManager.play_bridge_build()
	var piece: Node3D = _pile.pop_back()
	var from := piece.position
	var to := Vector3(-2.8 + 1.4 * float(_planks), DECK, 0.0)
	_planks += 1
	var turned := piece.rotation.y
	var fly := create_tween()
	fly.tween_method(func(f: float) -> void:
		piece.position = from.lerp(to, f) + Vector3(0.0, sin(f * PI) * 2.0, 0.0)
		piece.rotation = Vector3(0.0, lerp_angle(turned, 0.0, f), TAU * f)
		piece.scale = Vector3.ONE * lerpf(0.92, 1.0, f), 0.0, 1.0, 0.62).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fly.tween_callback(func() -> void:
		piece.rotation = Vector3.ZERO
		_sparkle(to + Vector3(0.0, 0.2, 0.6), 8)
		_place.call("play_anim", _doel, ["HappyJump", "Idle"] as Array[String])
		Stage3D.act(_hero, "Clap", 0.9, "Idle"))
	fly.tween_property(piece, "position:y", DECK - 0.05, 0.07)
	fly.tween_property(piece, "position:y", DECK, 0.12)


func _sparkle(at: Vector3, count: int) -> void:
	var stars := StarBurst.new()
	_root.add_child(stars)
	stars.burst(((_place.call("project", at) as Vector2) - _root.position) / _root.scale.x, count)


## The hero goes over, and the two friends come back together.
func _complete() -> void:
	ListenManager.record_letter_results(_results)
	_results.clear()
	_clear_choices()
	_speaker.visible = false
	_tell(Lang.f("সাঁকো তৈরি! %s আর %s নদী পার হলো!", [HeroProfile.get_call_name(), _friend_name()]))
	AudioManager.play_coin_sound()
	_wake(12.0)
	var go := func(who: Node3D, x: float, z: float) -> void: who.position = Vector3(x, height_at(x), z)
	var walk := create_tween()
	walk.tween_callback(func() -> void:
		_place.call("play_anim", _hero, ["Walk"] as Array[String])
		_hero.rotation.y = -PI * 0.5)
	walk.tween_method(func(x: float) -> void: go.call(_hero, x, 0.25), HERO_AT.x, -3.7, 2.4).set_trans(Tween.TRANS_SINE)
	walk.tween_callback(func() -> void:
		_hero.rotation.y = PI * 0.5
		_walkers.append([_friend]))
	walk.tween_method(func(x: float) -> void: go.call(_hero, x, 0.35), -3.7, 5.35, 3.0).set_trans(Tween.TRANS_SINE)
	walk.parallel().tween_method(func(x: float) -> void: go.call(_friend, x, -0.05), FRIEND_AT.x, 3.95, 3.0).set_trans(Tween.TRANS_SINE)
	walk.tween_callback(func() -> void:
		_walkers.clear()
		_friend.rotation = Vector3(0.0, 0.25, 0.0)
		_friend.position = Vector3(4.15, 0.0, 0.05)
		_hero.position = Vector3(5.7, 0.0, 0.55)
		_hero.rotation.y = -0.15
		_place.call("play_anim", _hero, ["Celebrate", "Idle"] as Array[String])
		_place.call("play_anim", _doel, ["WingCelebrate", "Idle"] as Array[String])
		KidUI.add_confetti(_root, 110)
		AudioManager.play_ui_sound(AudioManager.ui_cheer)
		_done_button.visible = true
		KidUI.pop_in(_done_button)
		_wake(6.0))
	walk.tween_method(func(f: float) -> void: _friend.position.y = 0.22 * absf(sin(f * PI * 3.0)), 0.0, 1.0, 1.4)


func _finish() -> void:
	if _finished:
		return
	_finished = true
	if not _results.is_empty():
		ListenManager.record_letter_results(_results)
	ListenManager.hush_letter()
	AudioManager.play_ui_sound(AudioManager.ui_click)
	finished.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()
