extends RefCounted

const DEFAULT_PLAYER_NAME := "Explorer"
const DEFAULT_DIFFICULTY := "medium"
const DEFAULT_QUIZ_STYLE := "math"
const LEADERBOARD_LIMIT := 15

const QUIZ_STYLES: Array[Dictionary] = [
	{
		"id": "math",
		"title": "MATH",
		"subtitle": "Arithmetic equations",
	},
	{
		"id": "arabic_huroof",
		"title": "ARABIC",
		"subtitle": "Letters & sounds",
	},
	{
		"id": "bangla_english",
		"title": "BN→EN",
		"subtitle": "Bangla to English",
	},
	{
		"id": "english_bangla",
		"title": "EN→BN",
		"subtitle": "English to Bangla",
	},
]

const DIFFICULTIES: Array[Dictionary] = [
	{
		"id": "easy",
		"title": "EASY",
		"subtitle": "Relaxed trail",
	},
	{
		"id": "medium",
		"title": "MEDIUM",
		"subtitle": "Balanced journey",
	},
	{
		"id": "hard",
		"title": "HARD",
		"subtitle": "Fast forest chase",
	},
]

const MODES: Array[Dictionary] = [
	{
		"id": "normal",
		"title": "NORMAL",
		"subtitle": "Classic endless run",
	},
	{
		"id": "quiz",
		"title": "QUIZ",
		"subtitle": "Answer and learn",
	},
	{
		"id": "listen",
		"title": "LETTERS",
		"subtitle": "Listen and pick the letter",
	},
	# Pronunciation mode UI hidden — backend & code kept for future use.
	# {
	# 	"id": "pronunciation",
	# 	"title": "PRONUNCIATION",
	# 	"subtitle": "Listen and practice",
	# },
]

const DEFAULT_UNLOCKED_RUNNERS: Array[String] = [
	"elf",
]

const RUNNER_PRICES: Dictionary = {
	"elf": 0,
	"goblin_male": 5000,
	"soldier_male": 7000,
	"cowboy_male": 10000,
	"kimono_male": 13500,
	"knight_male": 15000,
	"ninja_male": 18000,
	"pirate_male": 20000,
	"witch": 22000,
	"wizard": 25000,
}


static func get_runner_price(runner_id: String) -> int:
	return int(RUNNER_PRICES.get(runner_id, 0))
