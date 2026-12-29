extends "res://scripts/learning/premium/celebration_place.gd"
## TownParty - the celebration of a level of stage 2 stands in the quarter of the town where the level was.

const TownArea = preload("res://scripts/learning/town/town_area.gd")

var area: String = "port"


static func polished() -> bool:
	return preload("res://scripts/learning/isles/isle_plan.gd").polished()


## Doel's round of joy goes over the child, never before its face.
func rejoice(around: Vector3) -> void:
	super(around + Vector3(-0.3, 1.25, -0.5) if polished() else around)


static func build_town(into: Control, in_area: String) -> Node3D:
	var here := new() as Node3D
	here.name = "Place"
	here.set("stage", into)
	here.set("area", in_area)
	into.world.add_child(here)
	here.call("_fill")
	return here


func _fill() -> void:
	_low = GraphicsSettings.get_level() == "low"
	view = VIEW
	view_in = [CLOSE[0], CLOSE[1], 42.0]
	var town := TownArea.new()
	if area == "invent" and preload("res://scripts/learning/premium/game_frame.gd").level == 32:
		town.state = {"night": 1}     # (the great ending of 3.32 is over: it stays night)
	town.setup(stage, area)
	if polished():
		town.own["held"] = true       # (no cabin and no tram goes through the picture)
	town.hero.visible = false
	town.doel.visible = false
	town.doel.position.y = -60.0      # (one Doel at a party)
	town.hero.position.y = -60.0
	stage.call("look", VIEW[0], VIEW[1], VIEW[2])
	add_effects()
	life = Animals.new()
	life.name = "Life"
	add_child(life)
	life.call("ready_up")
	hero = stage.call("add_hero", HERO_AT, 0.30, ["Idle"] as Array[String], HERO_SIZE)
	if hero:
		hero.name = "PartyHero"
	doel_home = DOEL_AT
	doel_turn = -0.55
	doel_size = 2.7
	seat_doel(null)
	doel.name = "PartyDoel"
