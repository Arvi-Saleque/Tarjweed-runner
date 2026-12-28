extends "res://scripts/learning/town/book_scene.gd"
## The short tales between the games of stage 2: at the start somebody is in need, at the end it is well again and something new calls.
## A tale is a list of beats (TownTales.TALES), so a new one is written, not programmed. Nobody in them is from history.

const TownTales = preload("res://scripts/learning/town/town_tales.gd")
const WIDE := [Vector3(0.6, 4.4, 14.0), Vector3(0.0, 1.8, 0.0), 38.0]

## Told by the level: which tale.
var tale: String = ""
var _props: Dictionary = {}
var _view: Array = WIDE
var _calls_at := Vector3.INF
var _riders: Array = []                # [person, boat, place in it]


func _build() -> void:
	var told: Dictionary = TownTales.TALES[tale]
	area = str(told.get("area", area))
	if area.is_empty():
		area = preload("res://scripts/learning/town/town_plan.gd").area_now()
	stage = _stage()
	place = TownArea.new()
	place.hide_things = told.get("hide", [])
	place.garden = int(told.get("garden", -1))
	place.setup(stage, area)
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
	for beat: Dictionary in TownTales.TALES[tale]["beats"]:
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
	if _over or not is_inside_tree():
		return
	_hush_teller()
	_end(finished)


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
			place.hero.rotation.y = atan2(way.x, way.z)
			Stage3D.play_anim(place.hero, ["Walk"] as Array[String])
			var go := create_tween()
			go.tween_property(place.hero, "position", act[1], act[2])
			go.tween_callback(func() -> void: Stage3D.play_anim(place.hero, ["Idle"] as Array[String]))
		"fly":
			place.doel.rotation.y = 0.0 if (act[1] as Vector3).x > place.doel.position.x else PI
			_glide_to(place.doel, act[1], act[2], 1.4)
		"glyph":                       # ["glyph", text, middle on the board, how tall]: a letter lights up in the air
			var label := write(act[1], act[2], Vector2(act[3], act[3]), act[4] if act.size() > 4 else Color("FFE27A"))
			label.reparent(_root)
			label.modulate.a = 0.0
			create_tween().tween_property(label, "modulate:a", 1.0, 0.8)
		"words":                       # ["words", text, y]: a line of joy on a cream pill, it stays
			var wide: float = Kit.font().get_string_size(act[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 54).x + 120.0
			var pill := Kit.patch("pill_cream", Vector2(wide, 120), Vector2(800.0 - wide * 0.5, act[2]))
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
		"glow":                        # ["glow", at, size, colour]: something shines there from now on
			place.add_glow(act[1], Vector2.ONE * float(act[2]), Color(act[3]), false, null, 0.9)
		"spark":
			place.sparkle(act[1], 18)
		"sound":
			match act[1]:
				"impact": AudioManager.play_impact()
				"coin": AudioManager.play_coin_sound()
				"open": AudioManager.play_ui_sound(AudioManager.ui_open)
				_: AudioManager.play_ui_sound(AudioManager.ui_sparkle)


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
