extends "res://scripts/learning/activities/place_activity.gd"
## আমার ছোট্ট দোকান (little shop) - the child keeps a little toy stall at the
## village fair (ShopStage) and stands behind the counter. People of the
## village come one by one and ask, by sound, for a letter card. Letter cards stand on the counter
## in bubbles. The child packs the order: drags the right card into the
## paper bag on the counter (or taps it), then hands the bag over (drag it
## to the customer, or tap the customer), who takes it, waves and goes home.
## A wrong card only wobbles and goes back on the shelf; a card dropped
## beside the bag just slides back (a hand slip). (No money changes hands:
## it is a gift shop of letters.)

const ShopStage = preload("res://scripts/learning/activities/shop_stage.gd")
## Who comes; everybody has been here before anybody comes again.
const CUSTOMERS: Array[String] = ["visitor_child", "mother", "student_boy", "elder", "student_girl", "visitor_man", "farmer", "visitor_woman"]
const HERO_AT := Vector3(1.18, 0.0, -0.40)
const CUSTOMER_AT := Vector3(4.6, 0.0, 2.0)
const BAG_AT := Vector3(2.12, 1.0, 0.72)
const BAG_SIZE := 0.86

var _customer: Dictionary = {}          # one of the place's people
var _walks: Array = []                  # [who, from, to, 0..1, seconds, then]
var _hero: Node3D
var _served: int = 0
var _bag: Node3D
var _carried: Tween


func _ready() -> void:
	if game_title.is_empty():
		game_title = "ছোট্ট দোকান"
	if not mission_mode:
		rounds_total = 6
	super._ready()


func _setup_stage() -> void:
	place = ShopStage.build(stage)
	_bag = place.call("put", "jute_bag", BAG_AT, BAG_SIZE, 0.0, stage.world)
	_hero = place.call("add_hero", HERO_AT, 0.45, 1.32)


func _process(delta: float) -> void:
	super._process(delta)
	_tick_walks(delta)
	if _dragging >= 0:
		follow_bubble(_dragging, 1.1, 70.0)


func _drag_returned(index: int) -> void:
	if index < _things.size() and _things[index] and is_instance_valid(_things[index]):
		var card := _things[index]
		create_tween().tween_property(card, "position", card.get_meta("home", card.position), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw_backdrop(ci: Control, t: float) -> void:
	if _round_locked or _bag == null:
		return
	var c := screen_at(_bag.position + Vector3(0, 0.45, 0))
	ci.draw_arc(c, 64.0 + 6.0 * sin(t * 4.0), 0.0, TAU, 32, Color(1, 0.95, 0.5, 0.8), 6.0)


func _start_round(question: Dictionary) -> void:
	drag_target = rect_at(BAG_AT + Vector3(0, 0.4, 0), 190.0)
	if _carried:
		_carried.kill()   # last round's bag has gone home
	if _bag:
		_bag.position = BAG_AT
		_bag.visible = true
		_bag.scale = Vector3.ONE * BAG_SIZE
	super._start_round(question)
	_new_customer()


## The next customer comes along the lane and greets.
func _new_customer() -> void:
	if not _customer.is_empty():
		_customer["pos"] = Vector3(0, -50, 0)
	var kind := CUSTOMERS[(_round + _first) % CUSTOMERS.size()]
	if not _people.has(kind):
		_people[kind] = (place.get("life") as Node3D).call("add", kind, CUSTOMER_AT, "stay", {"size": 1.2, "first": "walk", "clips": ["look", "talk", "idle"]})
	_customer = _people[kind]
	_customer["pos"] = CUSTOMER_AT + Vector3(6.0, 0, 0.6)
	_walk(_customer, CUSTOMER_AT, 1.1, func() -> void: _do("salam" if _served % 2 == 0 else "wave", -0.75))


var _first: int = randi() % 8
var _people: Dictionary = {}


## A clip of the customer, turned so (0 looks at us).
func _do(clip: String, yaw: float) -> void:
	if _customer.is_empty():
		return
	var life: Node3D = place.get("life")
	_customer["yaw"] = yaw
	if life.call("has_clip", _customer, clip):
		life.call("play", _customer, clip)
		_customer["wait"] = life.call("clip_length", _customer)


func _walk(who: Dictionary, to: Vector3, seconds: float, then: Callable) -> void:
	var from: Vector3 = who["pos"]
	who["yaw"] = atan2(to.x - from.x, to.z - from.z)
	who["wait"] = 99.0
	(place.get("life") as Node3D).call("play", who, "walk")
	_walks.append([who, from, to, 0.0, seconds, then])


func _tick_walks(delta: float) -> void:
	for i in range(_walks.size() - 1, -1, -1):
		var one: Array = _walks[i]
		one[3] = minf(1.0, float(one[3]) + delta / float(one[4]))
		one[0]["pos"] = (one[1] as Vector3).lerp(one[2], one[3])
		if one[3] >= 1.0:
			_walks.remove_at(i)
			(one[5] as Callable).call()


func _spawn_thing(index: int, count: int, _letter_id: String) -> Node3D:
	var x := -4.8 + (float(index) * 4.8 / float(maxi(1, count - 1)) if count > 1 else 2.4)
	var card: Node3D = place.call("put", "card_stand", Vector3(x, 1.0, 0.72), 1.0, 0.0, stage.world)
	card.set_meta("home", card.position)
	card.scale = Vector3.ONE * 0.05
	create_tween().tween_property(card, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.07 * float(index))
	return card


func _bubble_lift(_index: int) -> Vector3:
	return Vector3(0, 1.22, 0.0)


func _bubble_root(_index: int) -> Vector3:
	return Vector3(0.0, 0.45, 0.0)


func _on_right(index: int) -> void:
	var card := _things[index]
	_release_bubble(index, _items[index].position + Vector2(0, -60), 0.35)
	if _hero:
		stage.call("act", _hero, "Point", 0.9)
	# Into the bag, in a little arc.
	var from := card.position
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		if is_instance_valid(card):
			card.position = from.lerp(BAG_AT + Vector3(0, 0.55, 0), f) + Vector3(0, 0.9 * sin(PI * f), 0)
			card.scale = Vector3.ONE * lerpf(1.0, 0.7, f), 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	tween.tween_property(card, "position", BAG_AT + Vector3(0, 0.12, 0), 0.15)
	tween.tween_callback(func() -> void:
		card.visible = false
		_pop(_bag)
		_show_letter(index, func() -> Vector3: return _bag.position + Vector3(0.0, 1.0, 0.0))
		sparkle(_bag.position + Vector3(0, 0.8, 0), Color("FFE27A"), 14))
	tween.tween_callback(_arm_hand_over)


## A soft squash of joy.
func _pop(what: Node3D) -> void:
	var hop := create_tween()
	hop.tween_property(what, "scale", Vector3(1.12, 0.88, 1.12) * BAG_SIZE, 0.08)
	hop.tween_property(what, "scale", Vector3.ONE * BAG_SIZE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Hand the bag over: drag it to the customer (or tap the customer).
func _arm_hand_over() -> void:
	gesture.call("start_drag", func() -> Vector2: return screen_at(_bag.position + Vector3(0, 0.4, 0)), rect_at(CUSTOMER_AT + Vector3(0, 1.0, 0), 220.0),
		_handed, func(pos: Vector2) -> void: _bag.position = _bag.position.lerp((stage.call("ground_point", pos, 1.4) as Vector3) - Vector3(0, 0.4, 0), 0.6), "grab", Color("FFC94A"))


func _handed() -> void:
	_served += 1
	_hide_letter()
	sparkle(CUSTOMER_AT + Vector3(0, 1.2, 0))
	AudioManager.play_coin_sound()
	_do("give", -0.9)
	if _hero:
		stage.call("act", _hero, "Wave", 1.6)
	place.call("rejoice", HERO_AT)
	# The bag goes over into the customer's hands; a wave, and home with it.
	var who := _customer
	var from := _bag.position
	var hand := CUSTOMER_AT + Vector3(-0.12, 0.45, 0.42)
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void:
		_bag.position = from.lerp(hand, f) + Vector3(0, 0.5 * sin(PI * f), 0)
		_bag.scale = Vector3.ONE * lerpf(BAG_SIZE, 0.6, f), 0.0, 1.0, 0.35).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(_do.bind("wave", -0.35))
	tween.tween_interval(0.65)
	tween.tween_callback(func() -> void:
		_walk(who, CUSTOMER_AT + Vector3(7.0, 0, 0.6), 1.3, func() -> void: pass)
		_carried = create_tween()
		_carried.tween_property(_bag, "position", hand + Vector3(7.0, 0, 0.6), 1.3))
	tween.tween_interval(0.75)
	tween.tween_callback(_round_done)


func _restart() -> void:
	_served = 0
	super._restart()
