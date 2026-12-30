extends Node
## DensenProjection — autoload that reads the app's exported JSON data.
##
## The JSON files in res://data/ are generated from the React app by
## `bun run godot:export` (scripts/export-godot.ts). Do not edit them by hand.
## This script loads them once and gives Godot code the same catalog,
## content, translations and rules the SPA uses.

const DATA_DIR := "res://data"
const MANIFEST_FILE := "manifest.json"

var manifest: Dictionary = {}
var users: Array = []
var me: Dictionary = {}
var teams: Array = []
var audio: Array = []
var courses: Array = []
var posts: Array = []
var challenges: Array = []
var events: Array = []
var live_classes: Array = []
var achievements: Array = []
var hashtags: Array = []
var leaderboards: Dictionary = {}
var i18n: Dictionary = {}
var rules: Dictionary = {}
var media: Dictionary = {}
var progress: Dictionary = {}

var _users_by_id: Dictionary = {}
var _courses_by_id: Dictionary = {}
var _lessons_by_id: Dictionary = {}
var _audio_by_id: Dictionary = {}


func _ready() -> void:
	reload()


## Re-read every projection file from disk.
func reload() -> void:
	manifest = _read_dict(MANIFEST_FILE)

	# users.json holds { users: [...], me: {...} } — read the file once.
	var users_doc := _read_dict("users.json")
	users = _array_or_empty(users_doc.get("users", []))
	me = _dict_or_empty(users_doc.get("me", {}))

	teams = _read_array("teams.json")
	audio = _read_array("audio.json")
	courses = _read_array("courses.json")
	posts = _read_array("posts.json")
	challenges = _read_array("challenges.json")
	events = _read_array("events.json")
	live_classes = _read_array("live_classes.json")
	achievements = _read_array("achievements.json")
	hashtags = _read_array("hashtags.json")
	leaderboards = _read_dict("leaderboards.json")
	i18n = _read_dict("i18n.json")
	rules = _read_dict("rules.json")
	media = _read_dict("media.json")
	progress = _read_dict("progress.json")
	_index()


func _index() -> void:
	_users_by_id.clear()
	_courses_by_id.clear()
	_lessons_by_id.clear()
	_audio_by_id.clear()

	for u in users:
		if u is Dictionary:
			_users_by_id[str(u.get("id", ""))] = u
	if not me.is_empty():
		_users_by_id["me"] = me
	for a in audio:
		if a is Dictionary:
			_audio_by_id[str(a.get("id", ""))] = a
	for c in courses:
		if not (c is Dictionary):
			continue
		_courses_by_id[str(c.get("id", ""))] = c
		var lessons: Variant = c.get("lessons", [])
		if lessons is Array:
			for l in lessons:
				if l is Dictionary:
					_lessons_by_id[str(l.get("id", ""))] = l


## Read and parse one file. Returns null when the file is missing or invalid
## (an error is printed so the Godot output panel shows the cause).
func _read_json(file_name: String) -> Variant:
	var path := "%s/%s" % [DATA_DIR, file_name]
	if not FileAccess.file_exists(path):
		push_error("Densen projection file missing: %s (run: bun run godot:export)" % path)
		return null
	var text := FileAccess.get_file_as_string(path)
	var parsed = JSON.parse_string(text)
	if parsed == null:
		push_error("Densen projection file is not valid JSON: %s" % path)
	return parsed


## Read a JSON object file. Returns {} when the file is missing or not an object.
func _read_dict(file_name: String) -> Dictionary:
	var parsed: Variant = _read_json(file_name)
	if parsed is Dictionary:
		return parsed
	if parsed != null:
		push_error("Densen projection file must be a JSON object: %s" % file_name)
	return {}


## Read a JSON array file. Returns [] when the file is missing or not an array.
func _read_array(file_name: String) -> Array:
	var parsed: Variant = _read_json(file_name)
	if parsed is Array:
		return parsed
	if parsed != null:
		push_error("Densen projection file must be a JSON array: %s" % file_name)
	return []


func _array_or_empty(value: Variant) -> Array:
	return value if value is Array else []


func _dict_or_empty(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}


## Lookup helpers — mirror the app's userById / courseById / audioById.
func user_by_id(id: String) -> Dictionary:
	if _users_by_id.has(id):
		return _users_by_id[id]
	return users[0] if users.size() > 0 else {}


func course_by_id(id: String) -> Dictionary:
	return _courses_by_id.get(id, {})


func lesson_by_id(id: String) -> Dictionary:
	return _lessons_by_id.get(id, {})


func audio_by_id(id: String) -> Dictionary:
	if _audio_by_id.has(id):
		return _audio_by_id[id]
	return audio[0] if audio.size() > 0 else {}


## Total lesson minutes for a course (same as courseMinutes() in the app).
func course_minutes(course: Dictionary) -> int:
	if course.has("minutes"):
		return int(course["minutes"])
	var total := 0
	for l in course.get("lessons", []):
		if l is Dictionary:
			total += int(l.get("dur", 0))
	return total


## Translate an i18n key for a language code ("en" or "sq"). {vars} are filled
## like the React t(). Falls back to the key when it is missing.
func t(key: String, lang: String = "en", vars: Dictionary = {}) -> String:
	var dicts := _dict_or_empty(i18n.get("dictionaries", {}))
	var en_table := _dict_or_empty(dicts.get("en", {}))
	var table := _dict_or_empty(dicts.get(lang, en_table))
	var text := str(table.get(key, en_table.get(key, key)))
	for k in vars:
		text = text.replace("{%s}" % str(k), str(vars[k]))
	return text


## Pick the text for a language from a bilingual {en, sq} object.
func bi(value: Variant, lang: String = "en") -> String:
	if value is Dictionary:
		var d: Dictionary = value
		return str(d.get(lang, d.get("en", "")))
	return str(value)
