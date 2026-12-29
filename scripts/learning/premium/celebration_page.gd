extends Control
## CelebrationPage - the end of a mission: what changed in the village (behind it,
## CelebrationPlace), the stars, what was won, and where to go now.
##
## When the mission brought something new to the village the camera first stands before
## it while it is built; then it goes back to the hero and Doel, the panel opens, the
## stars come flying one after the other and the prize turns up. A tap skips all of it.
## Nothing is counted or saved here: Journey.complete() has done that before.

signal next
signal village
signal map

const KidUI = preload("res://scripts/ui/kid_ui.gd")
const Kit = preload("res://scripts/ui/kit/kit.gd")
const SunRays = preload("res://scripts/ui/kit/sun_rays.gd")
const OwnThings = preload("res://scripts/learning/town/own_things.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const Place = preload("res://scripts/learning/premium/celebration_place.gd")

## What is new in the village, in three words (Doel says the rest).
const NEWS := {
	"m_bridge": "সাঁকো তৈরি হয়েছে!", "m_nest": "দোয়েলের নতুন বাসা!", "m_pond": "পুকুরে হাঁস এসেছে!", "m_treasure": "গ্রামে গুপ্তধনের কলস!", "m_house": "তোমার নিজের বাড়ি!",
	"m_shop": "নতুন দোকান খুলেছে!", "m_ghat": "নদীর ঘাট হয়েছে!", "m_orchard": "ফলের বাগান হয়েছে!", "m_station": "রেলস্টেশন চালু হলো!", "m_playground": "খেলার মাঠ হয়েছে!",
	"m_repair": "গ্রাম মেরামত হয়েছে!", "m_lamps": "পথে আলো জ্বলেছে!", "m_island": "গ্রামে ছোট্ট দ্বীপ!", "m_garden": "ফুলের বাগান হয়েছে!", "m_fair": "মেলা বসছে!",
	"m_lights": "রঙিন আলো জ্বলেছে!", "m_festival": "মহাউৎসব শুরু!",
	"m2_boats": "দুই নৌকা হাত ধরেছে!", "m2_kites": "ঘুড়ির সারি উড়ছে!", "m2_maktab": "গ্রামে মক্তব হয়েছে!", "m2_lanterns": "আলোর মালা জ্বলেছে!", "m2_boatrace": "নৌকাবাইচ শুরু!", "m2_gate": "বন্ধুত্বের তোরণ!",
	"m3_stars": "তারার মালা ঝুলেছে!", "m3_door": "রহস্যের দরজা খুলেছে!", "m3_tower": "আলোর মিনার জ্বলেছে!",
	"m4_flowers": "নতুন ফুলবাগান!", "m4_swings": "তিন দোলনা এসেছে!", "m4_bells": "তিন ঘণ্টা বাজে!", "m4_school": "পাঠশালা হয়েছে!",
	"m5_flags": "জোড়া পতাকা উড়ছে!", "m5_drums": "জোড়া ঢোল এসেছে!", "m5_hill": "সবুজ পাহাড় হয়েছে!",
	"m6_sign": "শব্দের ফলক হয়েছে!", "m6_stall": "বইয়ের দোকান খুলেছে!", "m6_field": "শব্দের মাঠ হয়েছে!",
	"m7_poles": "খাড়া বাঁশ দাঁড়িয়েছে!", "m7_kite": "ঘুড়ি উঠেছে উঁচুতে!", "m7_minaret": "উঁচু মিনার হয়েছে!",
	"flower_garden": "ফুলের বাগান পেলে!", "jackfruit_tree": "কাঁঠাল গাছ পেলে!", "lotus_pond": "শাপলা পুকুর পেলে!", "swing": "দোলনা পেলে!", "palm_tree": "তালগাছ পেলে!",
	"bamboo_bridge": "বাঁশের সাঁকো পেলে!", "village_house": "টিনের ঘর পেলে!", "bunting": "রঙিন পতাকা পেলে!", "lantern_post": "হারিকেন খুঁটি পেলে!", "bird_house": "পাখির বাসা পেলে!", "firefly_jar": "জোনাকির বয়াম পেলে!",
}
const WIDE := 516.0
## Green things lie on a golden medal, or nobody would see them.
const ON_GOLD: Array[String] = ["gem_green", "stick", "leaf", "sprout"]

var state: String = ""
var place: Node3D
var focus: String = ""
var prizes: Array[String] = []     # what the medal shows, one after the other
var over: bool = false             # everything has come
var next_button: Button
var _stars: int = 0
var _seated: int = 0               # stars that were there before
var _panel: Control
var _buttons: Control
var _medal: Control
var _disc: TextureRect
var _thing: TextureRect
var _letter: Control
var _plate: Control
var _dots: HBoxContainer
var _at: int = -1
var _wait: float = -1.0            # until the next prize turns up by itself
var _show: Array[Tween] = []       # what a tap hurries on


# =============================================================================
# What is to be shown
# =============================================================================

## "retry", "unlock" (something new stands in the village), "first", "better" (more stars than
## ever before), "all" (three stars once more) or "again".
static func state_of(passed: bool, was_passed: bool, best_before: int, stars: int, won: Array) -> String:
	if not passed:
		return "retry"
	if not focus_in(won).is_empty():
		return "unlock"
	if not was_passed:
		return "first"
	if stars > best_before:
		return "better"
	return "all" if stars >= 3 else "again"


## The new thing that the picture is about: the newest step of the village story, or else a piece.
static func focus_in(won: Array) -> String:
	var found := ""
	for id: String in won:
		if Rewards.kind_of(id) == "milestone":
			found = id
	if found.is_empty():
		for id: String in won:
			if Rewards.kind_of(id) == "village":
				return id
	return found


static func headline(what: String, stars: int, revision: bool, new_thing: String) -> String:
	match what:
		"unlock":
			return str(NEWS.get(new_thing, Rewards.name_of(new_thing)))
		"retry":
			return "দারুণ চেষ্টা!"
		"better":
			return "আগের চেয়ে ভালো!"
		"all":
			return "আবার তিন তারা!"
		"again":
			return "আবার পারলে!"
	if revision:
		return "রিভিশন শেষ!"
	return "তিন তারা পেলে!" if stars >= 3 else "মিশন শেষ!"


## What the panel says must be what its medal shows: when a piece has come to the village (it stands in the picture behind)
## and the medal holds something else, the medal's thing is named.
static func told(text: String, what: String, new_thing: String, medal: Array) -> String:
	if what == "unlock" and Rewards.kind_of(new_thing) == "village" and not medal.is_empty():
		return Lang.t(Rewards.name_of(str(medal[-1]))) + Lang.t(" পেলে!")
	return text


## report: passed, was_passed, best_before, stars, won, revision, mission.
func setup(stage: Control, report: Dictionary) -> Control:
	name = "Celebration"
	size = KidUI.BASE_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stars = report["stars"]
	var won: Array = report["won"]
	state = state_of(report["passed"], report["was_passed"], report["best_before"], _stars, won)
	_seated = int(report["best_before"]) if state == "better" else 0
	focus = focus_in(won)
	var level := str((report["mission"] as Dictionary).get("id", ""))
	if level.begins_with("s2_l"):
		place = preload("res://scripts/learning/town/town_party.gd").build_town(stage, "threshold" if level == "s2_l16" else preload("res://scripts/learning/town/town_plan.gd").area_of(int(level.trim_prefix("s2_l"))))      # (2.16 ends at dawn before the library: no way back into the night)
	elif level.begins_with("s3_"):
		place = preload("res://scripts/learning/town/town_party.gd").build_town(stage, preload("res://scripts/learning/isles/isle_plan.gd").area_of(int(level.get_slice("_l", 1))))
	else:
		place = Place.build(stage, focus if not focus.is_empty() else Place.last_of(report["mission"]))
	for id: String in won:
		if id != focus:
			prizes.append(id)
	# (The mission's own thing comes last and stays.)
	prizes.sort_custom(func(a: String, b: String) -> bool: return int(Rewards.kind_of(a) == "collect") < int(Rewards.kind_of(b) == "collect"))
	var owned := Rewards.keepsake(str((report["mission"] as Dictionary).get("id", "")))
	if prizes.is_empty() and state in ["better", "all", "again"] and Rewards.has(owned):
		prizes.append(owned)
	_build_panel(told(headline(state, _stars, report["revision"], focus), state, focus, prizes))
	_build_buttons(report["passed"], report["village"])
	return self


# =============================================================================
# The panel
# =============================================================================

func _build_panel(text: String) -> void:
	var box := Vector2(WIDE, 462.0 if not prizes.is_empty() else 262.0)
	_panel = Control.new()
	_panel.name = "Panel"
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.position = Vector2(800.0 - WIDE * 0.5, 200.0 if not prizes.is_empty() else 236.0)
	_panel.size = box
	_panel.pivot_offset = box * 0.5
	add_child(_panel)
	_panel.add_child(Kit.patch("panel", box + Vector2(30, 34), Vector2(-15, -12)))
	if _stars >= 3 and state != "retry":
		var rays := SunRays.new()
		rays.name = "Rays"
		rays.set("color", Color(1.0, 0.74, 0.16, 0.95))
		rays.position = Vector2(WIDE * 0.5 - 190.0, 92.0 - 190.0)
		rays.size = Vector2(380, 380)
		var frame := Control.new()   # the rays stay on the panel
		frame.clip_contents = true
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.position = Vector2(14, 14)
		frame.size = box - Vector2(28, 30)
		_panel.add_child(frame)
		rays.position -= frame.position
		frame.add_child(rays)
	var row := Control.new()
	row.name = "Stars"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(row)
	for i in 3:
		for filled in [false, true]:
			var star := KidUI.make_star(_star_wide(i), filled)
			star.name = "%s%d" % ["Star" if filled else "Socket", i]
			star.position = _star_at(i) - Vector2.ONE * _star_wide(i) * 0.5
			star.pivot_offset = Vector2.ONE * _star_wide(i) * 0.5
			star.visible = not filled or i < _seated
			row.add_child(star)
	var line := Kit.label(text, 50)
	line.name = "Headline"
	var room := WIDE - 44.0
	var wide := Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x
	if wide > room:
		line.add_theme_font_size_override("font_size", int(50.0 * room / wide))
	line.position = Vector2(22, 150)
	line.size = Vector2(room, 74)
	_panel.add_child(line)
	if not prizes.is_empty():
		_build_medal()


static func _star_wide(i: int) -> float:
	return 128.0 if i == 1 else 108.0


static func _star_at(i: int) -> Vector2:
	return Vector2(WIDE * 0.5 + 132.0 * float(i - 1), 84.0 if i == 1 else 98.0)


## The prize stands a little out of its green medal; its name is on a plate below. Touched, the next one comes.
func _build_medal() -> void:
	_medal = Kit.PressButton.new()
	_medal.name = "Medal"
	_medal.size = Vector2(300, 214)
	_medal.position = Vector2(WIDE * 0.5 - 150.0, 234)
	_medal.pivot_offset = Vector2(150, 100)
	_medal.connect("pressed", func() -> void:
		if over and prizes.size() > 1:
			_turn_up((_at + 1) % prizes.size()))
	var face := _medal.get("face") as Control
	_medal.add_child(face)
	_disc = Kit.pic("disc_green", Vector2(212, 212), Vector2(44, -18))
	face.add_child(_disc)
	_thing = TextureRect.new()
	_thing.name = "Prize"
	_thing.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_thing.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_thing.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_thing.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_thing.size = Vector2(192, 192)
	_thing.position = Vector2(54, -20)
	_thing.pivot_offset = _thing.size * 0.5
	face.add_child(_thing)
	_plate = Control.new()
	_plate.name = "Plate"
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.position = Vector2(150, 150)
	face.add_child(_plate)
	if prizes.size() > 1:
		_dots = HBoxContainer.new()
		_dots.name = "Dots"
		_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_dots.add_theme_constant_override("separation", 8)
		for k in prizes.size():
			var dot := Kit.pic("dot_off", Vector2(20, 20))
			dot.custom_minimum_size = Vector2(20, 20)
			_dots.add_child(dot)
		_panel.add_child(_dots)
		_dots.position = Vector2(WIDE * 0.5 - (28.0 * float(prizes.size()) - 8.0) * 0.5, 440)
	_panel.add_child(_medal)
	_medal.modulate.a = 0.0


## Prize number k turns round to the child.
func _turn_up(k: int) -> void:
	_at = k
	var id := prizes[k]
	var look := id if CollectibleArt.has(id) else Rewards.look_of(id)
	_thing.texture = OwnThings.picture(self, id)      # (the child's own work, if it has made one)
	if _thing.texture == null:
		_thing.texture = CollectibleArt.picture(look)
	_disc.texture = Kit.piece("disc_gold" if look in ON_GOLD else "disc_green")
	if _letter:
		_letter.queue_free()
		_letter = null
	if id.begins_with(Rewards.STAR_PREFIX):
		_letter = Letter.new()
		_letter.set("text", str(ListenManager.get_letter(id.substr(Rewards.STAR_PREFIX.length())).get("letter", "")))
		_letter.size = _thing.size
		_letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_thing.add_child(_letter)
		_thing.texture = null
	for child in _plate.get_children():
		child.queue_free()
	var text := Rewards.name_of(id)
	var big := 34
	while big > 20 and Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x > 380.0:
		big -= 1
	var wide := maxf(210.0, Kit.font().get_string_size(Lang.t(text), HORIZONTAL_ALIGNMENT_LEFT, -1, big).x + 64.0)
	var plate := Kit.patch("pill_cream", Vector2(wide + 16.0, 66), Vector2(-wide * 0.5 - 8.0, -5))
	plate.self_modulate = Color(1.0, 0.90, 0.62)
	_plate.add_child(plate)
	var word := Kit.label(text, big)
	word.name = "PrizeName"
	word.position = Vector2(-wide * 0.5, -5)
	word.size = Vector2(wide, 56)
	_plate.add_child(word)
	if _dots:
		for i in _dots.get_child_count():
			(_dots.get_child(i) as TextureRect).texture = Kit.piece("dot_on" if i == k else "dot_off")
	_medal.modulate.a = 1.0
	_thing.scale = Vector2(0.05, 1.0)
	var turn := _track(_thing.create_tween())
	turn.tween_property(_thing, "scale", Vector2(1.14, 1.14), 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	turn.tween_property(_thing, "scale", Vector2.ONE, 0.18)
	AudioManager.play_coin_sound()
	if state in ["first", "unlock"]:
		_sparks(_panel.position + _medal.position + Vector2(150, 90), 8, 150.0)
	_wait = 1.9 if not over and k + 1 < prizes.size() else -1.0


# =============================================================================
# The buttons
# =============================================================================

func _build_buttons(passed: bool, has_village: bool) -> void:
	_buttons = Control.new()
	_buttons.name = "Buttons"
	_buttons.size = size
	_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_buttons)
	next_button = Kit.PillButton.new().setup("চলো" if passed else "আবার খেলি", "green", Vector2(380, 124), 64 if passed else 54, "s_arrow" if passed else "s_play", true)
	next_button.name = "Next"
	next_button.position = Vector2(610, 742)
	next_button.pressed.connect(func() -> void: next.emit())
	_buttons.add_child(next_button)
	if has_village:
		var home: Button = Kit.RoundButton.new().setup("cream", 124.0, "i_home", 0.70)
		home.name = "Village"
		home.position = Vector2(446, 742)
		home.pressed.connect(func() -> void: village.emit())
		_buttons.add_child(home)
	var way: Button = Kit.RoundButton.new().setup("cream", 124.0, "i_map", 0.70)
	way.name = "Map"
	way.position = Vector2(1030, 742)
	way.pressed.connect(func() -> void: map.emit())
	way.visible = not passed   # ("চলো" goes there itself)
	_buttons.add_child(way)
	KidUI.breathe(next_button, 0.03, 1.6)


# =============================================================================
# The show
# =============================================================================

func play() -> void:
	_panel.scale = Vector2(0.7, 0.7)
	_panel.modulate.a = 0.0
	_buttons.modulate.a = 0.0
	_let_through(false)
	mouse_filter = Control.MOUSE_FILTER_STOP   # a tap anywhere hurries it on
	if state == "unlock":
		place.call("hide_new")
		place.call("_glide", 0.0)
		var up: Tween = _track(create_tween())
		up.tween_interval(0.9)   # how it was before
		up.tween_callback(func() -> void:
			var grown := _track(place.call("grow"))
			grown.finished.connect(_stands))
	else:
		place.call("wake")
		place.call("_glide", 1.0)
		var on := _track(create_tween())
		on.tween_interval(0.35)
		on.tween_callback(_open)


## The new thing stands: golden stars over it, a moment to look, and back to the hero.
func _stands() -> void:
	place.call("sparkle", place.call("middle"), 26)
	AudioManager.play_coin_sound()
	var back := _track(create_tween())
	back.tween_interval(1.5)
	back.tween_method(func(k: float) -> void: place.call("_glide", k), 0.0, 1.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	back.tween_callback(_open)


## The panel springs open; the hero and Doel are glad; the stars come.
func _open() -> void:
	place.call("cheer", state, _stars)
	if state != "retry":
		KidUI.add_confetti(self, {"again": 24, "better": 40}.get(state, 56))
	var on := _track(create_tween().set_parallel())
	on.tween_property(_panel, "modulate:a", 1.0, 0.20)
	on.tween_property(_panel, "scale", Vector2.ONE, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	on.tween_property(_buttons, "modulate:a", 1.0, 0.30).set_delay(0.25)
	on.chain().tween_callback(func() -> void: _let_through(true))
	for i in range(_seated, _stars):
		on.chain().tween_callback(_fly_star.bind(i))
		on.chain().tween_interval(0.42)
	on.chain().tween_interval(0.35)
	on.chain().tween_callback(func() -> void:
		if prizes.is_empty():
			_done()
		else:
			_turn_up(0)
			if prizes.size() == 1:
				_done())


## A star comes from below in a bow and sits down in its place.
func _fly_star(i: int) -> void:
	var star := _panel.get_node("Stars/Star%d" % i) as Control
	var to := star.position
	var from := Vector2(to.x + (float(i) - 1.0) * 260.0, 620.0)
	star.visible = true
	star.scale = Vector2.ONE * 0.4
	var fly := _track(star.create_tween().set_parallel())
	fly.tween_method(func(f: float) -> void: star.position = from.lerp(to, f) + Vector2(0.0, -190.0 * sin(PI * f)), 0.0, 1.0, 0.50).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	fly.tween_property(star, "rotation", TAU, 0.50).from(0.0)
	fly.tween_property(star, "scale", Vector2.ONE * 1.25, 0.50)
	fly.chain().tween_property(star, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	fly.tween_callback(func() -> void:
		AudioManager.play_coin_sound()
		_sparks(_panel.position + to + star.size * 0.5, 9 if state != "better" else 14, 120.0))


## Small golden stars fly apart from there.
func _sparks(at: Vector2, count: int, far: float) -> void:
	for k in count:
		var bit := Kit.pic("star", Vector2(28, 28), at - Vector2(14, 14))
		bit.pivot_offset = Vector2(14, 14)
		add_child(bit)
		var a := TAU * (float(k) + randf() * 0.5) / float(count)
		var fly := bit.create_tween().set_parallel()
		fly.tween_property(bit, "position", bit.position + Vector2(cos(a), sin(a)) * far * randf_range(0.7, 1.1), 0.60).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		fly.tween_property(bit, "scale", Vector2.ONE * 0.4, 0.60)
		fly.tween_property(bit, "modulate:a", 0.0, 0.25).set_delay(0.38)
		fly.chain().tween_callback(bit.queue_free)


func _done() -> void:
	over = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Everything at once: the thing stands, the stars sit, the prize is there.
func skip() -> void:
	# (Each finished piece may start the next one.)
	var guard := 0
	while not over and guard < 40:
		guard += 1
		var running := false
		for tween in _show.duplicate():
			if tween.is_valid() and tween.is_running():
				running = true
				tween.custom_step(60.0)
		if not running and _wait >= 0.0:
			_wait = -1.0
			_done()
		elif not running:
			break


func _track(tween: Tween) -> Tween:
	_show = _show.filter(func(one: Tween) -> bool: return one.is_valid())
	_show.append(tween)
	return tween


## The buttons may be touched (before that a tap on them hurries on, like everywhere).
func _let_through(on: bool) -> void:
	for button in _buttons.get_children():
		(button as Control).mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed and not over:
		accept_event()
		skip()


func _process(delta: float) -> void:
	if _wait < 0.0:
		return
	_wait -= delta
	if _wait < 0.0:
		_turn_up(_at + 1)
		if _at + 1 >= prizes.size():
			_done()


## A letter's golden star, the letter on it.
class Letter extends Control:
	var text: String = ""
	func _draw() -> void:
		CollectibleArt.draw(self, "star", size * 0.5, size.x * 0.46, 0.0, text)
