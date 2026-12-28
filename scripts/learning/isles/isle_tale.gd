extends "res://scripts/learning/town/town_tale.gd"
## The short tales of stage 3, played as the ones of the town (TownTale); what they tell stands in IsleTales.

func _init() -> void:
	tales = preload("res://scripts/learning/isles/isle_tales.gd").TALES
