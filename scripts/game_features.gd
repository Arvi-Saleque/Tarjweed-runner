extends RefCounted
## GameFeatures - One place to switch whole game features on or off.
##
## Right now the game ships with ONLY the Letters mode (hear an Arabic letter,
## run into the lane with the right letter, 5 levels). Every other feature is
## still in the code; it is just hidden from the player.
##
## To bring everything back, set LETTERS_ONLY to false. To bring back a single
## feature, replace its "not LETTERS_ONLY" with true.
##
## Voice (pronunciation) mode also needs, when you turn it back on:
##   - project.godot [audio] driver/enable_input=true
##   - the "listen and practice" entry in menu_flow_catalog.gd MODES
##   - Android export preset: permissions/record_audio=true

## Master switch: true = the player only sees Letters mode.
const LETTERS_ONLY := true

## Mode chooser on the Play screen (Normal / Quiz / Letters).
const SHOW_MODE_CHOOSER := not LETTERS_ONLY
## Normal endless run (obstacles, giant rocks, rivers).
const NORMAL_MODE := not LETTERS_ONLY
## Quiz mode (math, Arabic, BN->EN, EN->BN).
const QUIZ_MODE := not LETTERS_ONLY
## Voice mode: needs the microphone and the pronunciation server.
const PRONUNCIATION_MODE := false
## Difficulty buttons (Letters mode always runs at its own kid speed).
const SHOW_DIFFICULTY := not LETTERS_ONLY
## Runner preview + "Choose Runner" (main menu and Play screen).
const SHOW_CHOOSE_RUNNER := not LETTERS_ONLY
## Leaderboard button on the main menu.
const SHOW_LEADERBOARD := not LETTERS_ONLY
## Sends finished runs to the online (Firebase) leaderboard.
const ONLINE_LEADERBOARD := not LETTERS_ONLY


## The mode a run uses when nothing else was picked.
static func default_mode() -> String:
	if LETTERS_ONLY:
		return "listen"
	return "normal"


## True when the player may pick this mode id.
static func is_mode_enabled(mode_id: String) -> bool:
	match mode_id:
		"listen":
			return true
		"extreme":
			# Extreme Adventure is its own game (a grown-up can hide it).
			return true
		"normal":
			return NORMAL_MODE
		"quiz":
			return QUIZ_MODE
		"pronunciation":
			return PRONUNCIATION_MODE
	return false
