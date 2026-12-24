extends RefCounted
## StagePresets - ready places for the learning games. The premium places have
## a script each: the maktab, the railway halt, the toy shop, the fair; the
## others share PresetStage (yard, lane, orchard, valley, riverbank, sky, maze,
## night, field, and "cave", which is an old garden with doors at sunset).
## Returns the place (a PlaceStage), or null for the maktab.

const MaktabStage = preload("res://scripts/learning/stage/maktab_stage.gd")
const PresetStage = preload("res://scripts/learning/activities/preset_stage.gd")
const TrainStage = preload("res://scripts/learning/activities/train_stage.gd")
const FairStage = preload("res://scripts/learning/activities/fair_stage.gd")
const ShopStage = preload("res://scripts/learning/activities/shop_stage.gd")


static func build(stage: Control, kind: String) -> Node3D:
	match kind:
		"maktab":
			MaktabStage.build(stage)
			stage.call("join_still")
			return null
		"maktab_near":   # as a lesson begins: the imam and the child in front
			var room := MaktabStage.build(stage, true)
			stage.call("join_still")
			room.call("settle")
			return null
		"station":
			return TrainStage.build(stage)
		"market":
			return ShopStage.build(stage)
		"fair":
			return FairStage.build(stage)
	return PresetStage.build(stage, kind if PresetStage.SETS.has(kind) else "yard")
