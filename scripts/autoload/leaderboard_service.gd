extends Node
## LeaderboardService — Firebase Realtime Database integration.
## Submits run entries and fetches the global leaderboard via REST.
## All operations are fire-and-forget / callback-based; the game never
## blocks or crashes when the network is unavailable.
##
## Security (see firebase/database.rules.json and docs/leaderboard-security.md):
##   - Each device signs in to Firebase as an anonymous user (no name, email
##     or password; Firebase Auth REST API), and writes only its own entry
##     at /leaderboard/<uid>, with that user's ID token.
##   - The rules check every field (type, length, range), only let a score
##     go up, and stamp the time on the server.
##   - TLS certificates are checked (no "unsafe" TLS).
## Until FIREBASE_API_KEY is filled in, nothing is sent online; the local
## leaderboard keeps working as before.

const FIREBASE_BASE := "https://tajweed-runner-default-rtdb.asia-southeast1.firebasedatabase.app"
const LEADERBOARD_PATH := "/leaderboard"
const FETCH_LIMIT := 100

## The project's Web API key (Firebase console > Project settings > General >
## "Web API Key"). It is not a secret: it only names the project for sign-in;
## the database rules do the protecting. Empty = online leaderboard off.
const FIREBASE_API_KEY := ""

const SIGN_UP_URL := "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key="
const REFRESH_URL := "https://securetoken.googleapis.com/v1/token?key="

## Anonymous sign-in kept on this device only (not in the save file or its
## backup, so a shared backup never carries it).
const AUTH_FILE := "user://firebase_auth.cfg"

## Limits shared with firebase/database.rules.json.
const NAME_MAX := 16
const DISTANCE_MAX := 50000
const COINS_MAX := 10000
const ID_MAX := 32

var _id_token: String = ""
var _id_token_expires: float = 0.0
var _busy: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func is_online_ready() -> bool:
	return not FIREBASE_API_KEY.is_empty()


# ---------------------------------------------------------------------------
# submit_entry — after a run ends, send this device's best run.
# Silent on network error; the local leaderboard is already saved first.
# Only a run that beats this device's last sent best is sent (the rules
# refuse a lower score anyway).
# ---------------------------------------------------------------------------
func submit_entry(entry: Dictionary) -> void:
	if not is_online_ready():
		print("LeaderboardService: no FIREBASE_API_KEY, online leaderboard skipped")
		return
	if _busy:
		return
	var clean := clean_entry(entry)
	if clean.is_empty():
		print("LeaderboardService: entry out of range, not sent")
		return
	if int(clean["distance"]) <= _get_sent_best():
		return
	_busy = true
	var auth := await _ensure_signed_in()
	if auth.is_empty():
		_busy = false
		return
	clean["timestamp"] = {".sv": "timestamp"}   # server time (the rules require it)
	var url := "%s%s/%s.json?auth=%s" % [FIREBASE_BASE, LEADERBOARD_PATH, str(auth["uid"]).uri_encode(), str(auth["token"]).uri_encode()]
	var response := await _request(url, HTTPClient.METHOD_PUT, JSON.stringify(clean), 8.0)
	_busy = false
	var code := int(response.get("code", 0))
	if response.get("ok", false):
		_set_sent_best(int(clean["distance"]))
		print("LeaderboardService: submit_entry OK (HTTP %d)" % code)
	else:
		print("LeaderboardService: submit_entry HTTP %d (result=%d)" % [code, int(response.get("result", -1))])
		if code == 401:
			_id_token = ""   # sign in again next time


## The entry as the rules accept it, or {} when a value is out of range.
## Pure; also used by tests/script_check.gd.
static func clean_entry(entry: Dictionary) -> Dictionary:
	var name := _clean_text(str(entry.get("name", "")), NAME_MAX)
	if name.is_empty():
		name = "Explorer"
	var distance := int(entry.get("distance", 0))
	var coins := int(entry.get("coins", 0))
	if distance < 0 or distance > DISTANCE_MAX or coins < 0 or coins > COINS_MAX:
		return {}
	return {
		"name": name,
		"distance": distance,
		"coins": coins,
		"mode": _clean_id(str(entry.get("mode", "normal"))),
		"difficulty": _clean_id(str(entry.get("difficulty", "medium"))),
		"runner_id": _clean_id(str(entry.get("runner_id", ""))),
	}


static func _clean_text(text: String, max_length: int) -> String:
	var out := ""
	for i in text.length():
		var c := text.unicode_at(i)
		if c >= 32 and c != 127:
			out += text[i]
	return out.strip_edges().left(max_length)


static func _clean_id(text: String) -> String:
	var out := ""
	for c in text.to_lower():
		if (c >= "a" and c <= "z") or (c >= "0" and c <= "9") or c == "_":
			out += c
	return out.left(ID_MAX) if not out.is_empty() else "none"


# ---------------------------------------------------------------------------
# fetch_global — GET the top FETCH_LIMIT entries ordered by distance desc.
# Calls on_done(entries: Array, success: bool) when done.
#   success=true,  entries non-empty  → valid data
#   success=true,  entries empty      → DB is empty (no runs yet)
#   success=false, entries empty      → real network / parse error
# Reads need no sign-in (the leaderboard is public, names and scores only).
# ---------------------------------------------------------------------------
func fetch_global(on_done: Callable) -> void:
	var base_url := FIREBASE_BASE + LEADERBOARD_PATH + ".json"
	# Top scores only, sorted on the server (needs ".indexOn": ["distance"]
	# from the rules file). Before the rules are deployed Firebase answers
	# 400, so fall back to reading everything once.
	var query := "?orderBy=%s&limitToLast=%d" % ["\"distance\"".uri_encode(), FETCH_LIMIT]
	var response := await _request(base_url + query, HTTPClient.METHOD_GET, "", 12.0)
	if int(response.get("code", 0)) == 400:
		response = await _request(base_url, HTTPClient.METHOD_GET, "", 12.0)
	if not response.get("ok", false):
		print("LeaderboardService: fetch_global FAILED — HTTP %d result=%d (5=TLS,4=conn,3=dns,2=cantconnect)" % [int(response.get("code", 0)), int(response.get("result", -1))])
		on_done.call([], false)
		return

	var json := JSON.new()
	var text := str(response.get("body", ""))
	if json.parse(text) != OK:
		push_warning("LeaderboardService: fetch_global JSON parse error — body: %s" % text.left(200))
		on_done.call([], false)
		return

	var data: Variant = json.get_data()
	# Firebase returns JSON null when the /leaderboard node has no data yet — valid empty
	if data == null or data is bool:
		on_done.call([], true)
		return
	if not data is Dictionary:
		push_warning("LeaderboardService: fetch_global unexpected data type")
		on_done.call([], false)
		return

	# Convert the Firebase object (keyed by user id) to a plain Array, keeping
	# only the fields the screen shows.
	var entries: Array[Dictionary] = []
	for key in (data as Dictionary):
		var v: Variant = (data as Dictionary)[key]
		if v is Dictionary:
			var clean := clean_entry(v as Dictionary)
			if not clean.is_empty():
				entries.append(clean)

	# Sort by distance descending, tiebreak by coins, cap at FETCH_LIMIT
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: int = int(a.get("distance", 0))
		var db: int = int(b.get("distance", 0))
		if da == db:
			return int(a.get("coins", 0)) > int(b.get("coins", 0))
		return da > db
	)
	if entries.size() > FETCH_LIMIT:
		entries.resize(FETCH_LIMIT)
	on_done.call(entries, true)


# ---------------------------------------------------------------------------
# Anonymous sign-in (Firebase Auth REST API)
# ---------------------------------------------------------------------------

## {"uid", "token"} for a signed-in anonymous user, or {} on failure.
func _ensure_signed_in() -> Dictionary:
	var config := ConfigFile.new()
	config.load(AUTH_FILE)
	var uid := str(config.get_value("auth", "uid", ""))
	var refresh := str(config.get_value("auth", "refresh_token", ""))
	var now := Time.get_unix_time_from_system()
	if not _id_token.is_empty() and not uid.is_empty() and now < _id_token_expires - 60.0:
		return {"uid": uid, "token": _id_token}

	_id_token = ""
	if not refresh.is_empty():
		var response := await _request(REFRESH_URL + FIREBASE_API_KEY.uri_encode(), HTTPClient.METHOD_POST,
				"grant_type=refresh_token&refresh_token=" + refresh.uri_encode(), 10.0,
				["Content-Type: application/x-www-form-urlencoded"])
		var body := _parse_object(response)
		if not body.is_empty():
			uid = str(body.get("user_id", uid))
			_id_token = str(body.get("id_token", ""))
			refresh = str(body.get("refresh_token", refresh))
			_id_token_expires = now + float(str(body.get("expires_in", "3600")))
	if _id_token.is_empty():
		var response := await _request(SIGN_UP_URL + FIREBASE_API_KEY.uri_encode(), HTTPClient.METHOD_POST,
				JSON.stringify({"returnSecureToken": true}), 10.0)
		var body := _parse_object(response)
		if body.is_empty():
			print("LeaderboardService: anonymous sign-in failed (HTTP %d)" % int(response.get("code", 0)))
			return {}
		uid = str(body.get("localId", ""))
		_id_token = str(body.get("idToken", ""))
		refresh = str(body.get("refreshToken", ""))
		_id_token_expires = now + float(str(body.get("expiresIn", "3600")))
		config.set_value("auth", "sent_best", -1)   # a new user has no entry yet
	if uid.is_empty() or _id_token.is_empty():
		_id_token = ""
		return {}
	config.set_value("auth", "uid", uid)
	config.set_value("auth", "refresh_token", refresh)
	config.save(AUTH_FILE)
	return {"uid": uid, "token": _id_token}


func _get_sent_best() -> int:
	var config := ConfigFile.new()
	config.load(AUTH_FILE)
	return int(config.get_value("auth", "sent_best", -1))


func _set_sent_best(value: int) -> void:
	var config := ConfigFile.new()
	config.load(AUTH_FILE)
	config.set_value("auth", "sent_best", value)
	config.save(AUTH_FILE)


func _parse_object(response: Dictionary) -> Dictionary:
	if not response.get("ok", false):
		return {}
	var parsed: Variant = JSON.parse_string(str(response.get("body", "")))
	return parsed if parsed is Dictionary else {}


# ---------------------------------------------------------------------------
# One HTTPS request with certificate checks. Returns
# {"ok": bool, "code": int, "result": int, "body": String}.
# ---------------------------------------------------------------------------
func _request(url: String, method: int, body: String, timeout: float,
		headers: Array = ["Content-Type: application/json"]) -> Dictionary:
	var http := HTTPRequest.new()
	http.timeout = timeout
	http.use_threads = true
	http.set_tls_options(TLSOptions.client())
	add_child(http)
	var err := http.request(url, PackedStringArray(headers), method, body)
	if err != OK:
		http.queue_free()
		return {"ok": false, "code": 0, "result": err, "body": ""}
	var result: Array = await http.request_completed
	http.queue_free()
	var code := int(result[1])
	var ok := int(result[0]) == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300
	var raw: PackedByteArray = result[3]
	return {"ok": ok, "code": code, "result": int(result[0]), "body": raw.get_string_from_utf8()}
