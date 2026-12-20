extends "res://scripts/learning/activities/tap_activity.gd"
## মাছ ধরা (fishing) - a pond with lotus leaves; the hero sits in a little
## boat with a rod. Fish swim slowly to and fro, each with a letter on its
## side. A letter plays; tapping that fish sends the line down and the fish
## jumps into the basket. A wrong fish only splashes and dips. The fish
## never swim away, so there is no hurry.

var _caught: int = 0
var _swim: Array[Dictionary] = []   # per fish: {"x0", "y", "amp", "speed", "phase"}
var _line_to: Vector2 = Vector2.ZERO
var _line_on: float = 0.0


func _ready() -> void:
	if game_title.is_empty():
		game_title = "মাছ ধরা"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _item_size() -> Vector2:
	return Vector2(240, 150)


func _letter_spot() -> Vector2:
	return Vector2(120, 75)


func _letter_size() -> int:
	return 58


func _item_positions(count: int) -> Array[Vector2]:
	_swim.clear()
	var out: Array[Vector2] = []
	var rows := [470.0, 600.0, 720.0, 540.0]
	for i in count:
		var x0 := 200.0 + float(i) * (1100.0 / float(maxi(1, count - 1))) * 0.9
		var entry := {"x0": x0, "y": rows[i % rows.size()], "amp": 90.0 + 30.0 * float(i % 2),
			"speed": 0.35 + 0.07 * float(i), "phase": float(i) * 1.7}
		_swim.append(entry)
		out.append(Vector2(x0, float(entry["y"])))
	return out


func _process(delta: float) -> void:
	super._process(delta)
	_line_on = move_toward(_line_on, 0.0, delta * 0.8)
	for i in _items.size():
		if i >= _swim.size() or not is_instance_valid(_items[i]):
			continue
		var entry: Dictionary = _swim[i]
		if bool(entry.get("caught", false)):
			continue
		var phase: float = _clock * float(entry["speed"]) + float(entry["phase"])
		_items[i].position = Vector2(float(entry["x0"]) + sin(phase) * float(entry["amp"]),
			float(entry["y"]) + sin(phase * 2.3) * 8.0)
		_arts[i].set_meta("facing", cos(phase))


func _draw_backdrop(ci: Control, t: float) -> void:
	var rect := Rect2(Vector2.ZERO, BASE_SIZE)
	ci.draw_rect(Rect2(0, 0, BASE_SIZE.x, 380), StoryArt.SKY_DAY_TOP)
	StoryArt.sun(ci, Vector2(1380, 120), 60)
	StoryArt.cloud(ci, Vector2(300 + 20 * sin(t * 0.2), 140), 1.0)
	ci.draw_rect(Rect2(0, 300, BASE_SIZE.x, 90), StoryArt.GRASS)
	StoryArt.tree(ci, Vector2(120, 330), 0.9)
	StoryArt.tree(ci, Vector2(1480, 330), 1.0)
	ci.draw_rect(Rect2(0, 380, BASE_SIZE.x, 520), StoryArt.WATER)
	for k in 7:
		var y := 420.0 + 64.0 * float(k)
		ci.draw_line(Vector2(0, y + 6 * sin(t + k)), Vector2(BASE_SIZE.x, y + 6 * sin(t * 1.3 + k)), StoryArt.WATER_LIGHT, 3.0)
	# Lotus leaves.
	for p in [Vector2(90, 520), Vector2(1500, 640), Vector2(1440, 460), Vector2(60, 800)]:
		StoryArt.ellipse(ci, p, 60, 22, Color("4E9A3A"))
		ci.draw_circle(p + Vector2(10, -14), 14, Color("F7A8C4"))
	# The hero's boat with a rod and the basket of fish.
	var boat_c := Vector2(800, 360)
	StoryArt.boat(ci, boat_c, 0.8, false)
	StoryArt.hero(ci, boat_c + Vector2(-20, -6), 0.42, t)
	var rod_tip := boat_c + Vector2(120, -120)
	ci.draw_line(boat_c + Vector2(10, -40), rod_tip, Color("6E4A2A"), 5.0)
	var hook := rod_tip + Vector2(0, 90)
	if _line_on > 0.0:
		hook = rod_tip.lerp(_line_to, minf(1.0, _line_on * 1.4))
	ci.draw_line(rod_tip, hook, Color(1, 1, 1, 0.8), 2.0)
	ci.draw_rect(Rect2(boat_c + Vector2(-150, -50), Vector2(70, 40)), Color("C9A867"))
	StoryArt.draw_text(ci, "%s" % KidUI.bn(_caught), boat_c + Vector2(-132, -18), 30, StoryArt.WOOD_DARK)


func _draw_item(ci: Control, index: int, _letter_id: String, open: float, t: float) -> void:
	var facing := float(ci.get_meta("facing", 1.0))
	var color: Color = ActivityArt.FISH_COLORS[(index + _round * 2) % ActivityArt.FISH_COLORS.size()]
	ActivityArt.fish(ci, Vector2(120, 75 - 40.0 * open), 1.0, color, facing, t + float(index))


func _on_right(index: int) -> void:
	_swim[index]["caught"] = true
	var item := _items[index]
	_line_to = (_root.get_global_transform().affine_inverse() * item.get_global_rect().get_center())
	_line_on = 1.0
	var tween := create_tween()
	tween.tween_interval(0.35)
	tween.tween_property(item, "position", Vector2(560, 260), 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(item, "scale", Vector2(0.4, 0.4), 0.6)
	tween.tween_callback(func() -> void: _caught += 1)
	tween.tween_interval(0.5)
	tween.tween_callback(_round_done)


func _on_wrong(index: int) -> void:
	var art := _arts[index]
	var tween := create_tween()
	tween.tween_property(art, "position:y", 26.0, 0.2)
	tween.tween_property(art, "position:y", 0.0, 0.4).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func _restart() -> void:
	_caught = 0
	super._restart()
