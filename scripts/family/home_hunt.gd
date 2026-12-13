extends RefCounted
## HomeHunt - "ঘরে খুঁজে দেখো": small things to find away from the screen.
##
## Each hunt ties a letter the child has met to something at home: a thing
## of the same shape (the album's memory pictures), the letter in their
## Qaida book, or drawing it in the air. A grown-up presses "পেয়েছি" when
## the child finds it. Nothing is photographed or recorded; only a count
## of found hunts is kept for the grown-ups' page.

const FOUND_KEY := "home_hunts_found"

## letter id -> what to look for (the letter is shown big above it).
const SHAPE_HUNTS: Dictionary = {
	"01_alif": "আলিফের মতো লম্বা সোজা কিছু খোঁজো: একটা পেন্সিল বা ঝাড়ুর কাঠি।",
	"02_ba": "ب দেখতে নৌকার মতো। ঘরে নৌকার মতো বাঁকা কিছু খোঁজো: একটা চামচ বা কলা।",
	"25_nun": "ن হলো বাটিতে একটা মার্বেল। একটা বাটিতে একটা দানা বা মার্বেল রেখে দেখাও।",
	"27_ha": "ه রসগোল্লার মতো গোল। ঘরে গোল কিছু খোঁজো: একটা থালা, চুড়ি বা বল।",
	"24_mim": "م-এর মাথা গোল, লেজ লম্বা। গোল মাথার কিছু খোঁজো: একটা চামচ বা মাছের ছবি।",
	"23_lam": "ل ছাতার বাঁকা বাঁটের মতো। ঘরে ছাতা থাকলে তার বাঁট দেখাও।",
	"22_kaf": "ك ছোট্ট চেয়ারের মতো। ঘরের একটা চেয়ার বা মোড়া দেখাও।",
	"20_fa": "ف চায়ের কাপের মতো। রান্নাঘরে একটা কাপ খুঁজে দেখাও।",
	"26_waw": "و শামুকের মতো প্যাঁচানো। প্যাঁচানো কিছু খোঁজো: একটা দড়ি বা জিলাপির ছবি।",
	"12_sin": "س নদীর ঢেউয়ের মতো। আঙুল দিয়ে টেবিলে তিনটা ছোট ঢেউ আঁকো।",
	"10_ra": "ر পার্কের স্লিপের মতো। বালিশ দিয়ে ছোট একটা স্লিপ বানিয়ে দেখাও।",
	"08_dal": "د পাহাড়ের ঢালের মতো। বই হেলিয়ে একটা ঢাল বানাও।",
}

## Hunts that work for any letter the child has met ("%s" = the letter).
const ANY_LETTER_HUNTS: Array[String] = [
	"কায়দার পাতায় %s খুঁজে আঙুল রাখো।",
	"আঙুল দিয়ে বাতাসে বড় করে %s আঁকো, বড়রা দেখুক।",
	"বড়দের হাতের তালুতে আঙুল দিয়ে %s আঁকো। বড়রা কি চিনতে পারল?",
]


## A new hunt: {"letter_id", "letter", "text"}. Picks from letters the child
## has reached, shape hunts first.
static func pick(avoid_text: String = "") -> Dictionary:
	var reached := ListenManager.get_reached_letter_ids()
	if reached.is_empty():
		for letter_id in ListenManager.get_stage_info(1).get("letters", []):
			reached.append(str(letter_id))
	var options: Array[Dictionary] = []
	for letter_id in reached:
		var glyph := str(ListenManager.get_letter(letter_id).get("letter", ""))
		if SHAPE_HUNTS.has(letter_id):
			options.append({"letter_id": letter_id, "letter": glyph, "text": str(SHAPE_HUNTS[letter_id])})
			options.append({"letter_id": letter_id, "letter": glyph, "text": str(SHAPE_HUNTS[letter_id])})
		for template in ANY_LETTER_HUNTS:
			options.append({"letter_id": letter_id, "letter": glyph, "text": template % glyph})
	options.shuffle()
	for option in options:
		if str(option.get("text", "")) != avoid_text:
			return option
	return options[0] if not options.is_empty() else {"letter_id": "01_alif", "letter": "ا", "text": ANY_LETTER_HUNTS[0] % "ا"}


static func get_found_count() -> int:
	return int(SaveManager.get_setting(FOUND_KEY, 0))


static func add_found() -> void:
	SaveManager.set_setting(FOUND_KEY, get_found_count() + 1)
	SaveManager.save_now()
