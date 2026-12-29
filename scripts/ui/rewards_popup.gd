extends "res://scripts/ui/kit/popup.gd"
## RewardsPopup - "আমার পুরস্কার", opened by the stars on Home: how many stars
## the child has and how many the next vehicle needs, the newest three things
## from missions and the next one to win. Everything is what the game already
## gives (VehicleCatalog, Rewards); nothing new is earned here. The cabinet
## with all of it is one tap away.

signal all_wanted

const VehicleCatalog = preload("res://scripts/adventure/vehicle_catalog.gd")
const AdventureMode = preload("res://scripts/adventure/adventure_mode.gd")
const Rewards = preload("res://scripts/learning/rewards.gd")
const Curriculum = preload("res://scripts/learning/curriculum.gd")
const CollectibleArt = preload("res://scripts/learning/collectible_art.gd")
const MEDAL := Vector2(210, 249)


## A little thing from a mission, on the medal's green middle.
class Thing extends Control:
	var look: String = ""
	var letter: String = ""
	func _draw() -> void:
		CollectibleArt.draw(self, look, size * 0.5, size.x * 0.40, 0.0, letter)


func _init() -> void:
	box = Vector2(1120, 716)
	title = "আমার পুরস্কার"
	name = "RewardsPopup"


## The vehicle that opens next: {"name", "stars"}, or {} when all are open.
static func next_vehicle() -> Dictionary:
	var stars := VehicleCatalog.total_stars()
	var best := {}
	for mode: String in [AdventureMode.CAR, AdventureMode.BIKE, AdventureMode.BOAT]:
		for info: Dictionary in VehicleCatalog.get_vehicles(mode):
			var need := int(info.get("stars", 0))
			if need > stars and (best.is_empty() or need < int(best["stars"])):
				best = {"name": str(info["name"]), "stars": need}
	return best


## The newest three mission things the child has, then the next to win.
static func medals() -> Array:
	var out: Array = []
	var got := Rewards.got().filter(func(id: Variant) -> bool: return Rewards.kind_of(str(id)) == "collect")
	for id in got.slice(-3):
		out.append({"id": str(id), "got": true})
	for id in Rewards.collection_ids():
		if out.size() >= 4:
			break
		if not Rewards.has(id):
			out.append({"id": id, "got": false})
	return out


func _fill() -> void:
	var stars := VehicleCatalog.total_stars()
	var next := next_vehicle()
	var pill := Kit.patch("pill_cream", Vector2(440, 122), Vector2((box.x - 440.0) * 0.5, 54))
	panel.add_child(pill)
	panel.add_child(Kit.pic("star", Vector2(130, 130), Vector2((box.x - 440.0) * 0.5 + 18.0, 38)))
	var count := Kit.label(KidUI.bn(stars) if next.is_empty() else "%s / %s" % [KidUI.bn(stars), KidUI.bn(int(next["stars"]))], 66)
	count.name = "Count"
	count.position = Vector2((box.x - 440.0) * 0.5 + 140.0, 48)
	count.size = Vector2(280, 112)
	panel.add_child(count)
	var part := 1.0 if next.is_empty() else clampf(float(stars) / float(next["stars"]), 0.0, 1.0)
	panel.add_child(Kit.patch("groove", Vector2(940, 54), Vector2(90, 182)))
	if part > 0.0:
		var fill := Kit.patch("fill", Vector2(50, 40), Vector2(97, 189))
		panel.add_child(fill)
		fill.create_tween().tween_property(fill, "size:x", maxf(50.0, 926.0 * part) * Kit.R.SCALE, 0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_delay(0.2)
	var goal := Kit.label("সব বাহন খোলা!" if next.is_empty() else Lang.f("আর %sটা তারা পেলে খুলবে: %s", [KidUI.bn(int(next["stars"]) - stars), next["name"]]), 34, Color("8A5A10"))
	goal.name = "Goal"
	goal.position = Vector2(90, 238)
	goal.size = Vector2(940, 52)
	panel.add_child(goal)

	var list := medals()
	for i in list.size():
		var item: Dictionary = list[i]
		var id := str(item["id"])
		var spot := Control.new()
		spot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spot.size = MEDAL
		spot.position = Vector2(box.x * 0.5 + 246.0 * (float(i) - float(list.size() - 1) * 0.5) - MEDAL.x * 0.5, 292)
		panel.add_child(spot)
		spot.add_child(Kit.pic("medal" if item["got"] else "medal_off", MEDAL))
		if item["got"]:
			var thing := Thing.new()
			thing.look = Rewards.look_of(id)
			if id.begins_with(Rewards.STAR_PREFIX):
				thing.letter = str(ListenManager.get_letter(id.substr(Rewards.STAR_PREFIX.length())).get("letter", ""))
			thing.mouse_filter = Control.MOUSE_FILTER_IGNORE
			thing.size = Vector2(116, 116)
			thing.position = Vector2((MEDAL.x - 116.0) * 0.5, 40)
			spot.add_child(thing)
		else:
			spot.add_child(Kit.pic("s_lock", Vector2(104, 104), Vector2((MEDAL.x - 104.0) * 0.5, 44)))
		var what := Kit.label(Rewards.name_of(id) if item["got"] else Lang.f("মিশন %s", KidUI.bn(Curriculum.mission_index(Rewards.mission_of(id)) + 1)), 32, Kit.INK if item["got"] else Color("6A6E69"))
		what.position = Vector2(-18, 232)
		what.size = Vector2(MEDAL.x + 36, 50)
		spot.add_child(what)
		spot.pivot_offset = MEDAL * 0.5
		spot.scale = Vector2(0.4, 0.4)
		spot.create_tween().tween_property(spot, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.12 + 0.09 * float(i))
	var all: Button = Kit.PillButton.new().setup("সব পুরস্কার দেখো", "green", Vector2(440, 100), 42)
	all.name = "All"
	all.position = Vector2((box.x - 440.0) * 0.5, 584)
	all.pressed.connect(func() -> void:
		if not _closing:
			_closing = true
			AudioManager.play_ui_sound(AudioManager.ui_open)
			all_wanted.emit()
			closed.emit()
			queue_free())
	panel.add_child(all)
