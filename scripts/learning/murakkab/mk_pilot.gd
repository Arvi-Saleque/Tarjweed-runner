extends RefCounted
## MkPilot - a few steps of stage 3 asked by the eye instead of the ear, to be compared with the old ones (docs/MURAKKAB-PILOT-RESULTS.md). OFF unless the game is started with "-- --eye-pilot" (or MK_PILOT=1): the
## levels of the children are untouched. Titles, places, machines and stories stay; only the question is another.

## level -> step -> {"script": another game, ...: what it is told besides}. "run": told to the run.
const STEPS := {
	"s3_l01": {"mk_planks": {"by_eye": "join"},                                      # two letters
		"mk_make": {"script": "res://scripts/learning/murakkab/mk_shop.gd"}},        # lam-alif is among them
	"s3_l02": {"run": {"eye": true}},                                                # the run
	"s3_l03": {"mk_deep": {"script": "res://scripts/learning/murakkab/mk_cards.gd", "sizes": [4, 6]}},      # cards
	"s3_l11": {"mk_stones": {"by_eye": "rows"}},                                     # three letters, some that hold no hand
	"s3_l18": {"mk_sailing": {"by_eye": "rows"}}}                                    # long ones


static func on() -> bool:
	return OS.has_environment("MK_PILOT") or OS.get_cmdline_user_args().has("--eye-pilot")


static func told(level: String, step: String) -> Dictionary:
	return (STEPS.get(level, {}) as Dictionary).get(step, {}) if on() else {}
