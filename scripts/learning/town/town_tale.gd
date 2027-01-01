extends "res://scripts/learning/town/book_scene.gd"
## The short tales between the games of stage 2: at the start somebody is in need, at the end it is well again and something new calls.
## A tale is a list of beats (TownTales.TALES), so a new one is written, not programmed. Nobody in them is from history.

const TownTales = preload("res://scripts/learning/town/town_tales.gd")
const WIDE := [Vector3(0.6, 4.4, 14.0), Vector3(0.0, 1.8, 0.0), 38.0]

## Told by the level: which tale.
var tale: String = ""
## The book of tales it stands in (stage 3 has its own).
var tales: Dictionary = TownTales.TALES
var _props: Dictionary = {}
var _view: Array = WIDE
var _calls_at := Vector3.INF
var _riders: Array = []                # [person, boat, place in it]


func _build() -> void:
	var told: Dictionary = tales[tale]
	area = str(told.get("area", area))
	if area.is_empty():
		area = preload("res://scripts/learning/town/town_plan.gd").area_now()
	stage = _stage()
	place = TownArea.new()
	place.hide_things = told.get("hide", [])
	place.garden = int(told.get("garden", -1))
	place.pieces = int(told.get("pieces", -1))
	place.decks = int(told.get("decks", -1))
	place.timber = int(told.get("timber", -1))
	place.mist = bool(told.get("mist", false))
	place.lift = int(told.get("lift", -1))
	place.state = told.get("state", {})
	place.setup(stage, area)
	if told.get("indoors", false):
		TownArea.CoralIsle.indoors(place)
	if told.has("mood"):
		stage.call("set_mood", told["mood"])
		if told["mood"] == "night":
			stage.env.ambient_light_color = Color(0.52, 0.58, 0.86)
			stage.env.ambient_light_energy = 0.95
			stage.sun.light_energy = 0.5
	if told.get("dark", false):              # a room without light: blue, not black
		stage.env.ambient_light_color = Color(0.36, 0.42, 0.72)
		stage.env.ambient_light_energy = 0.55
		stage.sun.light_energy = 0.12
	place.hero.position = told.get("hero", Vector3(-3.4, 0.0, 2.4))
	place.hero.rotation.y = float(told.get("hero_turn", 0.5))
	place.doel.position = told.get("doel", Vector3(-1.9, 0.0, 3.0))
	place.doel.rotation.y = float(told.get("doel_turn", 0.0))
	for one: Array in told.get("folk", []):
		preload("res://scripts/learning/stage/stage_life.gd").add(place.life, one)
	_view = told.get("view", WIDE)
	stage.call("look", _view[0], _view[1], _view[2])
	for id: String in told.get("props", {}):
		var one: Array = told["props"][id]
		var turn: float = one[3] if one.size() > 3 else 0.0
		var node: Node3D = stage.call("add_kit", one[0], one[1], one[2]) if str(one[0]).begins_with("kit_") else stage.call("add_model", one[0], one[1], one[2], turn) if str(one[0]).begins_with("res://") else place.put(one[0], one[1], one[2], turn, stage.world)
		node.visible = not (one.size() > 4 and one[4] == "hidden")
		if one.size() > 4 and one[4] == "bob":
			stage.call("bob", node, 0.05, 0.9)
		if one.size() > 4 and one[4] == "bright":
			place.add_glow(one[1] + Vector3(0.0, 2.0, -0.4), Vector2(8.0, 8.0), Color("FFF2C0"), false, null, 0.55)
		_props[id] = node


func _play() -> void:
	_doel.set("show_bird", false)
	_doel.call("set_home", Vector2(800, 330))
	_doel.set("bubble_offset", Vector2(-210, -190))
	_doel.call("set_bubble_width", 460.0)
	await _beats(tales[tale]["beats"])
	if _over or not is_inside_tree():
		return
	_hush_teller()
	_end(finished)


## One beat after the other; ends early when the scene is left.
func _beats(list: Array) -> void:
	for beat: Dictionary in list:
		if _over or not is_inside_tree():
			return
		if beat.has("view"):
			_look(stage, _view, beat["view"], float(beat.get("glide", 2.2)))
			_view = beat["view"]
		for act: Array in beat.get("do", []):
			_act(act)
		var seconds := float(beat.get("t", 3.0))
		if beat.has("doel"):
			_hush_teller()
			await _say(str(beat["doel"]), seconds)
		elif beat.has("says"):
			await _tell(str(beat["who"]), str(beat["says"]), seconds)
		else:
			await _wait(seconds)
		if beat.has("touch") and not _over:
			_calls_at = beat["touch"]
			await _wait_for_touch()
			_calls_at = Vector3.INF


## The child turns round the short way, in a moment, not within one picture.
func _turn_hero(to: float, seconds: float = 0.25) -> void:
	var from: float = place.hero.rotation.y
	create_tween().tween_property(place.hero, "rotation:y", from + angle_difference(from, to), seconds).set_trans(Tween.TRANS_SINE)


## ["show"|"hide", prop] ["move", prop, to, seconds, (hop)] ["turn", prop, angle, seconds] ["person", who, clip] ["hero"|"bird", clip, seconds]
## ["dash", who, to, seconds, (how it stands there)]
## ["board", prop, ["hero", "bird", a person ...]]
## ["walk", to, seconds] ["fly", to, seconds] ["spark", at] ["sound", "impact"|"open"|"sparkle"|"coin"]
func _act(act: Array) -> void:
	match act[0]:
		"show", "hide":
			(_props[act[1]] as Node3D).visible = act[0] == "show"
		"move":
			_glide_to(_props[act[1]], act[2], act[3], act[4] if act.size() > 4 else 0.0)
			if act[1] in ["boat", "ship"] and tale.begins_with("c"):      # (rings behind it on the water)
				var wake := create_tween().set_loops(maxi(1, int(float(act[3]) / 0.25)))
				wake.tween_interval(0.25)
				var hull_: Node3D = _props[act[1]]
				wake.tween_callback(func() -> void:
					if is_instance_valid(hull_) and is_instance_valid(place):
						place.ring(hull_.position - ((act[2] as Vector3) - hull_.position).normalized() * 1.7, 1.5, 1.8))
		"turn":
			create_tween().tween_property(_props[act[1]], "rotation:y", act[2], act[3])
		"rise":                        # ["rise", prop, seconds]: it unfolds upward (the sails go up)
			var up_: Node3D = _props[act[1]]
			var full := up_.scale
			create_tween().tween_method(func(f: float) -> void: up_.scale = Vector3(full.x, full.y * f, full.z), 0.30, 1.0, act[2]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"dash":                        # ["dash", who, to, seconds]: runs there on its feet
			for one: Dictionary in place.life.get("list"):
				if one["kind"] == act[1]:
					var from_: Vector3 = one["pos"]
					one["wait"] = 99.0
					one["yaw"] = atan2(act[2].x - from_.x, act[2].z - from_.z)
					place.life.call("play", one, "walk")
					create_tween().tween_method(func(f: float) -> void:
						one["pos"] = from_.lerp(act[2], f)
						one["home"] = one["pos"], 0.0, 1.0, act[3]).finished.connect(func() -> void:
							if act.size() > 4:
								one["wait"] = 0.0
								one["yaw"] = float(act[4])
								place.call("act", one["kind"], "wave"))
		"person":
			place.call("act", act[1], act[2])
		"board":                       # (they stand in the boat now and go where it goes)
			var boat: Node3D = _props[act[1]]
			for who: String in act[2]:
				if who in ["hero", "bird"]:
					(place.hero if who == "hero" else place.doel).reparent(boat)
				for one: Dictionary in place.life.get("list"):   # (people are drawn all at once: their place goes along)
					if one["kind"] == who:
						_riders.append([one, boat, (one["pos"] as Vector3) - boat.position])
		"hero":
			stage.call("act", place.hero, act[1], act[2])
		"bird":
			stage.call("act", place.doel, act[1], act[2])
		"walk":
			var way: Vector3 = act[1] - place.hero.position
			_turn_hero(atan2(way.x, way.z))
			Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
			var go := create_tween()
			go.tween_property(place.hero, "position", act[1], act[2])
			go.tween_callback(func() -> void: Stage3D.play_anim(place.hero, ["Idle"] as Array[String]))
		"face":                        # ["face", angle, seconds]: the child turns to somebody
			create_tween().tween_property(place.hero, "rotation:y", act[1], act[2])
		"fly":
			place.doel.rotation.y = 0.0 if (act[1] as Vector3).x > place.doel.position.x else PI
			_glide_to(place.doel, act[1], act[2], 1.4)
		"glyph":                       # ["glyph", text, middle on the board, how tall]: a letter lights up in the air
			var label := write(act[1], act[2], Vector2(act[3], act[3]), act[4] if act.size() > 4 else Color("FFE27A"))
			label.reparent(_root)
			label.modulate.a = 0.0
			create_tween().tween_property(label, "modulate:a", 1.0, 0.8)
		"words":                       # ["words", text, y]: a line of joy on a cream pill, it stays
			var wide: float = Kit.font().get_string_size(Lang.t(act[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 54).x + 120.0
			var pill := Control.new()
			pill.position = Vector2(800.0 - wide * 0.5, act[2])
			pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pill.add_child(Kit.patch("pill_cream", Vector2(wide, 120), Vector2.ZERO))
			var line := Kit.label(act[1], 54, Kit.GREEN)
			line.size = Vector2(wide, 86)
			line.position = Vector2(0, 16)
			line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			pill.add_child(line)
			pill.modulate.a = 0.0
			_root.add_child(pill)
			create_tween().tween_property(pill, "modulate:a", 1.0, 0.9)
		"picture":                     # ["picture", keepsake, middle on the board, size, seconds]: a thing is held up for a while
			var shown := TextureRect.new()
			shown.texture = load(act[1] if str(act[1]).begins_with("res://") else "res://assets/premium/ui/rewards/R_%s.png" % act[1])
			shown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			shown.size = act[3] if act[3] is Vector2 else Vector2(act[3], act[3])
			shown.position = (act[2] as Vector2) - shown.size * 0.5
			shown.pivot_offset = shown.size * 0.5
			shown.scale = Vector2.ONE * 0.2
			shown.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_root.add_child(shown)
			var up := create_tween()
			up.tween_property(shown, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			up.tween_property(shown, "modulate:a", 0.0, 0.5).set_delay(act[4])
		"pulse":                       # ["pulse", [places], size, colour, seconds between]: they blink one after the other, three times over
			for i in (act[1] as Array).size():
				var light: MeshInstance3D = place.add_glow(act[1][i], Vector2.ONE * float(act[2]), Color(act[3]), false, null, 1.0)
				light.visible = false
				var beat := create_tween().set_loops(3)
				beat.tween_interval(maxf(0.01, i * float(act[4])))
				beat.tween_callback(func() -> void: light.visible = true)
				beat.tween_interval(0.42)
				beat.tween_callback(func() -> void: light.visible = false)
				beat.tween_interval(maxf(0.01, ((act[1] as Array).size() - i) * float(act[4]) + 0.3))
		"card":                        # ["card", middle on the board, seconds]: an envelope comes, opens, and in it is a card the children made
			_show_card(act[1], act[2])
		"folk":                        # ["folk", [who, where, how ...]]: somebody comes
			preload("res://scripts/learning/stage/stage_life.gd").add(place.life, act[1])
		"blow":                        # ["blow", pace, seconds]: the wind mill of the island of sails goes that fast
			create_tween().tween_method(func(f: float) -> void: place.own["pace"] = f, float(place.own["pace"]), float(act[1]), act[2])
		"breeze":                      # ["breeze", middle, how strong]: one sees the wind there (SailsIsle.breeze)
			TownArea.SailsIsle.breeze(place, act[1], act[2])
		"pace":                        # ["pace", how fast, seconds]: the wheels inside it (MillIsle.works)
			create_tween().tween_method(func(f: float) -> void: TownArea.MillIsle.works(place, f), float(place.own["pace"]), float(act[1]), act[2])
		"doors":                       # ["doors", how far, seconds]: the gate of the town of machines (GearsIsle.doors)
			create_tween().tween_method(func(f: float) -> void: TownArea.GearsIsle.doors(place, f), 0.0 if float(act[1]) > 0.0 else 1.0, float(act[1]), act[2])
		"town":                        # ["town", how far, seconds]: that town wakes up (GearsIsle.town)
			create_tween().tween_method(func(f: float) -> void: TownArea.GearsIsle.town(place, f), float(place.own["town"]), float(act[1]), act[2])
		"mist":                        # ["mist", how thick, seconds]: over the path of the island of clouds (CloudIsle.mist)
			create_tween().tween_method(func(f: float) -> void:
				place.own["thick"] = f
				TownArea.CloudIsle.mist(place, f), float(place.own.get("thick", 1.0)), float(act[1]), act[2])
		"wake":                        # ["wake", how far, seconds]: the needle of the great compass makes up its mind (CloudIsle)
			create_tween().tween_method(func(f: float) -> void: place.own["awake"] = f, float(place.own["awake"]), float(act[1]), act[2])
		"mark":                        # ["mark"]: the way to the eighth island shows on its rim
			TownArea.CloudIsle.mark(place)
		"ride":                        # ["ride", how far, seconds]: the cable car goes (CloudIsle.car)
			create_tween().tween_method(func(f: float) -> void:
				place.own["ride_f"] = f
				TownArea.CloudIsle.car(place, f), float(place.own.get("ride_f", 0.0)), float(act[1]), act[2]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"book":                        # ["book", how far, seconds]: the giant book opens (InventIsle.book)
			create_tween().tween_method(func(f: float) -> void: TownArea.InventIsle.book(place, f), float(place.own["open"]), float(act[1]), act[2]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"key":                         # ["key", at, size]: the star key of the child is there (InventIsle.key)
			place.own["starkey"] = TownArea.InventIsle.key(place, act[1], act[2])
		"keyto":                       # ["keyto", at, seconds]: it goes there
			create_tween().tween_property(place.own["starkey"], "position", act[1], act[2]).set_trans(Tween.TRANS_CUBIC)
		"turnkey":                     # ["turnkey", how far, seconds]: it is turned in the lock (1: a quarter)
			create_tween().tween_property(place.own["starkey"], "rotation:z", -PI * 0.5 * float(act[1]), act[2])
		"nokey":
			(place.own["starkey"] as Node3D).visible = false
		"parts":                       # ["parts", seconds]: the blue book lies open for a while: what has been won, and what is missing
			var open_: Control = preload("res://scripts/learning/isles/isle_book.gd").new()
			open_.set("bare", true)
			add_child(open_)
			move_child(open_, _root.get_index())
			create_tween().tween_callback(open_.queue_free).set_delay(float(act[1]))
		"minis":                       # ["minis", seconds between]: the seven islands rise out of the book
			for k in 7:
				create_tween().tween_method(func(f: float) -> void: TownArea.InventIsle.mini_isle(place, k, f), 0.0, 1.0, 0.8).set_delay(0.01 + k * float(act[1])).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"machine":                     # ["machine", pace, seconds]: the seven parts before the great book turn (InventIsle.live)
			create_tween().tween_method(func(f: float) -> void: place.own["pace"] = f, float(place.own["pace"]), float(act[1]), act[2])
		"chain":                       # ["chain", seconds]: a golden light runs from part to part into the lock
			TownArea.InventIsle.chain(place, act[1])
		"night":                       # ["night", seconds]: the evening of the last island becomes night
			create_tween().tween_method(func(f: float) -> void: TownArea.InventIsle.night(place, f), 0.0, 1.0, act[1])
		"alight":                      # ["alight", first, last, seconds between]: the eight lights (InventIsle.alight)
			for k in range(int(act[1]), int(act[2]) + 1):
				create_tween().tween_callback(func() -> void:
					TownArea.InventIsle.alight(place, k)
					AudioManager.play_ui_sound(AudioManager.ui_sparkle)).set_delay(0.02 + (k - int(act[1])) * float(act[3]))
		"leaf":                        # ["leaf", from, to, seconds]: the loose leaf of the blue book
			create_tween().tween_method(func(f: float) -> void: TownArea.InventIsle.leaf(place, f), float(act[1]), float(act[2]), act[3]).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"signs":                       # ["signs", seconds]: on its new page
			TownArea.InventIsle.signs(place, act[1])
		"hush":                        # nobody speaks: the bubble and the panel go
			_doel.call("hush")
			_hush_teller()
		"memory":                      # ["memory", picture, seconds, (keepsake)]: something of long ago, over the whole picture, warm and soft at its edge
			_remember(act[1], act[2], str(act[3]) if act.size() > 3 else "")
		"noise":                       # ["noise", file under assets/Audio, loops]
			var noise := AudioStreamPlayer.new()
			var stream := load("res://assets/Audio/%s.ogg" % act[1]).duplicate() as AudioStreamOggVorbis
			stream.loop = act[2]
			noise.stream = stream
			noise.bus = AudioManager.BUS_SFX
			noise.volume_db = -13.0
			add_child(noise)
			if AudioManager.is_sfx_enabled():
				noise.play()
		"fade":                        # ["fade", colour, seconds]: the picture goes out
			_veil.color = Color(Color(act[1]), _veil.color.a)
			create_tween().tween_property(_veil, "color:a", 1.0, act[2])
		"steps":                       # the steps to the great book light up (InventIsle.steps)
			TownArea.InventIsle.steps(place)
		"cave":                        # ["cave", k]: crystal k of the cave lights up (CrystalIsle.light)
			TownArea.CrystalIsle.light(place, act[1])
		"lamps":                       # ["lamps", seconds between]: the lamps of the walk go on one after the other
			for k in TownArea.GlowIsle.LAMPS.size():
				create_tween().tween_callback(TownArea.GlowIsle.lamp.bind(place, k)).set_delay(0.05 + k * float(act[1]))
		"shine":                       # ["shine", how far, seconds]: the great lantern in its room (LanternIsle.shine)
			create_tween().tween_method(func(f: float) -> void:
				place.own["alight"] = f
				TownArea.LanternIsle.shine(place, f), float(place.own.get("alight", 0.0)), float(act[1]), act[2])
		"great":                       # ["great", how far, seconds]: the same one, seen from the lagoon (GlowIsle.great_light)
			create_tween().tween_method(func(f: float) -> void:
				place.own["alight"] = f
				TownArea.GlowIsle.great_light(place, f), float(place.own.get("alight", 0.0)), float(act[1]), act[2])
		"works":                       # ["works", pace, seconds]: the works in its tower (ClockIsle.works)
			create_tween().tween_method(func(f: float) -> void: TownArea.ClockIsle.works(place, f), float(place.own["pace"]), float(act[1]), act[2])
		"hub":                         # ["hub", turns, seconds]: the great wheel of the valley is turned by hand and runs out
			var hub := place.own["hub"] as Node3D
			create_tween().tween_property(hub, "rotation:z", hub.rotation.z + TAU * float(act[1]), act[2]).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		"water":                       # ["water", how far, seconds]: the water of the valley comes (FallsIsle.water)
			create_tween().tween_method(func(f: float) -> void: TownArea.FallsIsle.water(place, f), float(place.own["water"]), float(act[1]), act[2])
		"clear":                       # ["clear", seconds]: the mist goes
			for one in get_tree().get_nodes_in_group("isle_mist"):
				var look := (one as MeshInstance3D).material_override as ShaderMaterial
				create_tween().tween_method(func(f: float) -> void: look.set_shader_parameter("strong", f), 0.62, 0.0, act[1])
		"spin":                        # ["spin", prop, axis, speed]: it turns from now on
			stage.call("spin", _props[act[1]], act[2], act[3])
		"grow":                        # ["grow", prop, seconds]: it comes up out of nothing
			var small: Node3D = _props[act[1]]
			var whole := small.scale
			small.visible = true
			small.scale = whole * 0.02
			create_tween().tween_property(small, "scale", whole, act[2]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"glow":                        # ["glow", at, size, colour]: something shines there from now on
			place.add_glow(act[1], Vector2.ONE * float(act[2]), Color(act[3]), false, null, 0.9)
		"spark":
			place.sparkle(act[1], 18)
		"sound":
			match act[1]:
				"impact": AudioManager.play_impact()
				"coin": AudioManager.play_coin_sound()
				"clank": AudioManager.play_sfx(TownArea.InventIsle.CLANK, 0.2)
				"open": AudioManager.play_ui_sound(AudioManager.ui_open)
				_: AudioManager.play_ui_sound(AudioManager.ui_sparkle)


## A memory: a picture that fills the screen, comes softly, moves a little, and goes again. The words stay over it.
func _remember(picture: String, seconds: float, keepsake: String) -> void:
	var frame := Control.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.clip_contents = true
	add_child(frame)
	move_child(frame, _root.get_index())
	var image := TextureRect.new()
	image.texture = load(picture)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(image)
	image.pivot_offset = size * 0.5
	var edge := ColorRect.new()
	edge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var look := ShaderMaterial.new()
	look.shader = Shader.new()
	look.shader.code = """
shader_type canvas_item;
void fragment() {
	float d = length((UV - 0.5) * vec2(1.9, 1.75));
	COLOR = vec4(1.0, 0.93, 0.74, 0.10 + 0.86 * smoothstep(0.62, 1.12, d));
}
"""
	edge.material = look
	frame.add_child(edge)
	if not keepsake.is_empty():              # (the parcel that was given then)
		_act(["picture", keepsake, Vector2(470, 470), 210, seconds - 1.6])
	frame.modulate.a = 0.0
	create_tween().tween_property(image, "scale", Vector2.ONE * 1.07, seconds)
	var go := create_tween()
	go.tween_property(frame, "modulate:a", 1.0, 0.8)
	go.tween_interval(maxf(0.1, seconds - 1.7))
	go.tween_property(frame, "modulate:a", 0.0, 0.9)
	go.tween_callback(frame.queue_free)


func _show_card(at: Vector2, seconds: float) -> void:
	var post := TextureRect.new()
	post.texture = load("res://assets/premium/ui/rewards/R_letter.png")
	post.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	post.size = Vector2(260, 260)
	post.position = at - post.size * 0.5
	post.pivot_offset = post.size * 0.5
	post.scale = Vector2.ONE * 0.2
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(post)
	var card := KidsCard.new()
	card.size = Vector2(470, 340)
	card.position = at - card.size * 0.5
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.0, 1.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(card)
	var word := Kit.label("ধন্যবাদ, শিক্ষক!", 42, Color("B4235A"))
	word.position = Vector2(20, 14)
	word.size = Vector2(430, 60)
	card.add_child(word)
	var go := create_tween()
	go.tween_property(post, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_interval(0.5)
	go.tween_callback(func() -> void: AudioManager.play_ui_sound(AudioManager.ui_open))
	go.tween_property(post, "scale", Vector2(0.0, 1.1), 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	go.tween_property(card, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	go.tween_property(card, "rotation", 0.03, 0.4)
	go.tween_interval(seconds)
	go.tween_property(card, "modulate:a", 0.0, 0.4)


## A picture a small child draws with crayons: the sun, a house, two who hold hands, the bird Doel, flowers.
class KidsCard extends Control:
	func _line(points: Array, color: Color, wide: float = 5.0) -> void:
		var out := PackedVector2Array()
		for i in points.size():                  # (a small hand does not draw straight)
			out.append((points[i] as Vector2) + Vector2(2.2 * sin(i * 5.1 + wide), 2.2 * cos(i * 3.7)))
		draw_polyline(out, color, wide, true)

	func _round(at: Vector2, r: float, color: Color, wide: float = 5.0) -> void:
		_line(range(15).map(func(k: int) -> Vector2: return at + Vector2.from_angle(TAU * k / 13.0) * (r + 1.5 * sin(k * 2.0))), color, wide)

	func _person(at: Vector2, tall: float, color: Color) -> void:
		_round(at + Vector2(0, -tall), tall * 0.24, Color("5A3A28"))
		_line([at + Vector2(0, -tall * 0.76), at + Vector2(-tall * 0.26, -tall * 0.22), at + Vector2(tall * 0.26, -tall * 0.22), at + Vector2(0, -tall * 0.76)], color, 7.0)
		for s: float in [-1.0, 1.0]:
			_line([at + Vector2(s * tall * 0.10, -tall * 0.22), at + Vector2(s * tall * 0.12, 0)], Color("5A3A28"))
			draw_circle(at + Vector2(s * tall * 0.08, -tall * 1.03), 3.0, Color("5A3A28"))
		_line([at + Vector2(-tall * 0.09, -tall * 0.93), at + Vector2(0, -tall * 0.88), at + Vector2(tall * 0.09, -tall * 0.93)], Color("C2410C"), 3.5)

	func _draw() -> void:
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color("FFFDF2")
		paper.border_color = Color("F29AB8")
		paper.set_border_width_all(8)
		paper.set_corner_radius_all(18)
		paper.shadow_color = Color(0, 0, 0, 0.25)
		paper.shadow_size = 10
		draw_style_box(paper, Rect2(Vector2.ZERO, size))
		var ground := 296.0
		_line(range(12).map(func(k: int) -> Vector2: return Vector2(28 + 38 * k, ground + 5.0 * sin(k * 1.4))), Color("3E9B4F"), 7.0)
		for k in 14:
			_line([Vector2(34 + 31 * k, ground + 4), Vector2(38 + 31 * k, ground - 12)], Color("5DB85D"), 3.5)
		_round(Vector2(70, 118), 24.0, Color("F4A71D"), 8.0)
		for k in 8:
			var a := Vector2.from_angle(TAU * k / 8.0)
			_line([Vector2(70, 118) + a * 34.0, Vector2(70, 118) + a * 50.0], Color("F4A71D"), 5.0)
		_line([Vector2(338, ground), Vector2(338, 210), Vector2(430, 210), Vector2(430, ground)], Color("2F7FC2"), 6.0)
		_line([Vector2(326, 212), Vector2(384, 156), Vector2(442, 212), Vector2(326, 212)], Color("D9482B"), 7.0)
		_line([Vector2(372, ground), Vector2(372, 250), Vector2(396, 250), Vector2(396, ground)], Color("8A5A2E"), 5.0)
		_person(Vector2(176, ground), 128.0, Color("2A9D8F"))
		_person(Vector2(262, ground), 92.0, Color("8E5BD0"))
		_line([Vector2(190, ground - 70), Vector2(222, ground - 52), Vector2(252, ground - 48)], Color("5A3A28"))
		SmallShapes.circle(self, Vector2(292, 128), 15.0, Color("2B2B33"))      # Doel
		SmallShapes.circle(self, Vector2(296, 134), 8.0, Color.WHITE)
		_line([Vector2(278, 128), Vector2(256, 114)], Color("2B2B33"), 7.0)
		_line([Vector2(306, 126), Vector2(316, 129)], Color("F4A71D"), 5.0)
		for x: float in [96.0, 306.0]:
			_line([Vector2(x, ground), Vector2(x, ground - 30)], Color("3E9B4F"), 4.0)
			for k in 5:
				SmallShapes.circle(self, Vector2(x, ground - 38) + Vector2.from_angle(TAU * k / 5.0) * 9.0, 6.0, Color("E8508A"))
			SmallShapes.circle(self, Vector2(x, ground - 38), 5.0, Color("F4C21D"))


func _process(delta: float) -> void:
	super(delta)
	for one: Array in _riders:
		one[0]["pos"] = (one[1] as Node3D).position + (one[2] as Vector3)
		one[0]["home"] = one[0]["pos"]


func _glide_to(node: Node3D, to: Vector3, seconds: float, hop: float) -> void:
	stage.call("unbob", node)
	var from := node.position
	create_tween().tween_method(func(f: float) -> void:
		node.position = from.lerp(to, f) + Vector3(0.0, hop * sin(PI * f), 0.0), 0.0, 1.0, seconds).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _draw_touch(ci: Control, t: float) -> void:
	if _calls_at != Vector3.INF:
		_draw_call(ci, _on_board(stage, _calls_at), t, 50.0)
