extends "res://scripts/learning/stages/story_who.gd"
## StoryBirds - Sulaiman (alaihis salam) understood the speech of birds (level 1.3): Surah an-Naml, ayat
## 16-17. The same quiet land, now with many birds in its sky. Of his host only the words speak.

const TAUGHT := [["ask13_1", [-1, "আল্লাহ", true, "who_allah"], [-1, "একজন রাজা", false, "who_king"]]]


func _build() -> void:
	questions = TAUGHT
	tale = [["bird_1", 5.6], ["bird_2", 7.0, "palms", "sky"]]
	begins = "bird_go"
	flocks = 3
	super._build()
