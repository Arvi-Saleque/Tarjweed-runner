extends RefCounted
## The exercise tables of the Qaida, pages 9, 11, 13 and 14, box by box as they are printed (every row from the right to the left).
## Taken from the book's own pages and counted: pages 9, 11 and 13 have every shape of their letters once in each table, page 14 has
## 70 boxes (docs/stages/STAGE-02.md). Not to be shuffled: the child finds the same rows in its book.

const TABLES := {
	"9.1": [
		["12_sin@medial", "05_jim@medial", "04_tha@final", "07_kha@final", "13_shin@final", "03_ta@initial"],
		["07_kha@medial", "05_jim@initial", "03_ta@medial", "07_kha@initial", "06_hha@medial", "13_shin@medial"],
		["05_jim@final", "04_tha@medial", "02_ba@final", "06_hha@initial", "06_hha@final", "12_sin@initial"],
		["02_ba@initial", "03_ta@final", "13_shin@initial", "04_tha@initial", "02_ba@medial", "12_sin@final"],
	],
	"9.2": [
		["04_tha@medial", "06_hha@final", "13_shin@initial", "03_ta@final", "07_kha@medial", "06_hha@initial"],
		["12_sin@final", "03_ta@initial", "05_jim@final", "12_sin@medial", "04_tha@final", "07_kha@initial"],
		["13_shin@final", "05_jim@medial", "02_ba@initial", "13_shin@medial", "05_jim@initial", "04_tha@initial"],
		["02_ba@medial", "06_hha@medial", "03_ta@medial", "07_kha@final", "02_ba@final", "12_sin@initial"],
	],
	"11.1": [
		["17_zaa@medial", "18_ain@final", "14_sad@initial", "20_fa@medial", "20_fa@final", "15_dad@medial"],
		["14_sad@final", "21_qaf@final", "19_ghain@initial", "16_taa@final", "21_qaf@initial", "19_ghain@medial"],
		["18_ain@medial", "17_zaa@final", "16_taa@initial", "17_zaa@initial", "14_sad@medial", "19_ghain@final"],
		["18_ain@initial", "16_taa@medial", "15_dad@initial", "20_fa@initial", "15_dad@final", "21_qaf@medial"],
	],
	"11.2": [
		["16_taa@final", "19_ghain@medial", "21_qaf@initial", "15_dad@medial", "17_zaa@medial", "20_fa@final"],
		["19_ghain@final", "17_zaa@initial", "21_qaf@final", "17_zaa@final", "20_fa@initial", "14_sad@final"],
		["20_fa@medial", "18_ain@medial", "15_dad@initial", "15_dad@final", "14_sad@medial", "18_ain@initial"],
		["21_qaf@medial", "18_ain@final", "16_taa@initial", "14_sad@initial", "16_taa@medial", "19_ghain@initial"],
	],
	"13.1": [
		["24_mim@medial", "25_nun@final", "28_ya@initial", "22_kaf@final", "27_ha@medial", "29_hamza@medial"],
		["29_hamza@final", "27_ha@final", "28_ya@medial", "24_mim@initial", "23_lam@medial", "29_hamza@final_waw"],
		["27_ha@initial", "22_kaf@initial", "29_hamza@initial", "23_lam@final", "23_lam@initial", "25_nun@initial"],
		["25_nun@medial", "29_hamza@initial_alif", "28_ya@final", "22_kaf@medial", "29_hamza@final_alif", "24_mim@final"],
	],
	"13.2": [
		["27_ha@final", "22_kaf@medial", "27_ha@initial", "24_mim@final", "29_hamza@final_waw", "25_nun@medial"],
		["28_ya@medial", "23_lam@initial", "29_hamza@initial", "28_ya@initial", "24_mim@medial", "29_hamza@final_alif"],
		["29_hamza@medial", "25_nun@final", "22_kaf@final", "29_hamza@initial_alif", "23_lam@medial", "24_mim@initial"],
		["22_kaf@initial", "27_ha@medial", "28_ya@final", "29_hamza@final", "23_lam@final", "25_nun@initial"],
	],
	"14": [
		["05_jim@initial", "21_qaf@final", "23_lam@medial", "07_kha@medial", "14_sad@medial", "29_hamza@final", "07_kha@final"],
		["13_shin@final", "17_zaa@final", "28_ya@initial", "12_sin@medial", "18_ain@medial", "17_zaa@medial", "28_ya@medial"],
		["06_hha@medial", "21_qaf@initial", "27_ha@medial", "06_hha@final", "20_fa@medial", "29_hamza@initial", "23_lam@initial"],
		["13_shin@medial", "14_sad@final", "22_kaf@final", "19_ghain@medial", "24_mim@medial", "07_kha@initial", "05_jim@final"],
		["04_tha@medial", "17_zaa@initial", "05_jim@medial", "15_dad@medial", "22_kaf@medial", "25_nun@final", "14_sad@initial"],
		["13_shin@initial", "15_dad@final", "22_kaf@initial", "18_ain@final", "04_tha@final", "20_fa@initial", "29_hamza@final_waw"],
		["19_ghain@final", "23_lam@final", "12_sin@final", "29_hamza@final_alif", "12_sin@initial", "18_ain@initial", "27_ha@final"],
		["03_ta@final", "15_dad@initial", "24_mim@initial", "03_ta@medial", "19_ghain@initial", "27_ha@initial", "29_hamza@medial"],
		["04_tha@initial", "06_hha@initial", "16_taa@final", "03_ta@initial", "28_ya@final", "02_ba@final", "16_taa@initial"],
		["25_nun@initial", "16_taa@medial", "24_mim@final", "02_ba@medial", "21_qaf@medial", "20_fa@final", "25_nun@medial"],
	],
}
