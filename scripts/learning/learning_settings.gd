extends "res://scripts/ui/choice_popup.gd"
## LearningSettings - "শেখার সেটিংস" in অভিভাবক কর্নার: how much help the
## LEARNING gives, apart from the ride's speed (খেলার গতি): the child's age
## (answers to pick from, when Doel offers help, how fast letters are called)
## and how much Arabic the child knows already.

const AgePreset = preload("res://scripts/learning/age_preset.gd")

const AGE_NOTES := {
	"4-5": "দুটো থেকে বাছাই, দোয়েল তাড়াতাড়ি সাহায্য করে, হরফ দুবার বলে, রান একটু ধীরে",
	"6-7": "তিনটে থেকে বাছাই, পরে চারটে; দোয়েল একটু অপেক্ষা করে সাহায্য করে",
	"8-10": "চারটে থেকে বাছাই, সাহায্য আসে দেরিতে, যাচাইয়ে প্রশ্ন একটু বেশি",
}
const LEVEL_NOTES := {
	"new": "প্রতিটা নতুন হরফের পুরো পরিচয়",
	"some": "পরিচয় ছোট, তাড়াতাড়ি খেলায় যায়",
	"reads": "বাছাইয়ে একটা উত্তর বেশি",
}


func _init() -> void:
	super._init("শেখার সেটিংস", [
		{"title": "শিশুর বয়স", "ids": AgePreset.AGES, "names": AgePreset.AGES.map(func(id: String) -> String: return str(AgePreset.AGE_NAMES[id])),
			"notes": AGE_NOTES, "chosen": AgePreset.get_age(), "set": AgePreset.set_age},
		{"title": "আরবি কতটা জানে", "ids": AgePreset.LEVELS, "names": AgePreset.LEVELS.map(func(id: String) -> String: return str(AgePreset.LEVEL_NAMES[id])),
			"notes": LEVEL_NOTES, "chosen": AgePreset.get_level(), "set": AgePreset.set_level},
	], "এটা শেখার সাহায্য ঠিক করে। দৌড়ের গতি আলাদা, \"খেলার গতি\" থেকে।")
	name = "LearningSettings"
