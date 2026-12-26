extends Node

# Répertoires de suivi
const TRACKING_DIR: String = "user://tracking/"
const HISTORY_DIR: String = "user://tracking/history/"
const STATE_DIR: String = "user://tracking/state/"
const CONFIG_PATH: String = "user://tracking/config.json"

# Valeurs par défaut (modifiables dans user://tracking/config.json)
const DEFAULT_OLD_WEIGHT: float = 0.7
const DEFAULT_NEW_WEIGHT: float = 0.3
const DEFAULT_LAST_N: int = 5
const DEFAULT_ALPHA: float = 1.0
const DEFAULT_BETA: float = 1.0
const DEFAULT_EXPLORE: float = 0.1
const DEFAULT_FLUSH_EVERY_ANSWER: bool = false
const DEFAULT_PERFECT_BONUS: float = 0.1

# Seuils de maîtrise (modifiables dans user://tracking/config.json)
const DEFAULT_MASTERY_GREEN: float = 0.8
const DEFAULT_MASTERY_ORANGE: float = 0.4
const DEFAULT_MASTERY_COVERAGE_GREEN: float = 0.8
const DEFAULT_MASTERY_COVERAGE_ORANGE: float = 0.3

# Couleurs des points de maîtrise
const MASTERY_COLOR_GREY: Color = Color(0.55, 0.55, 0.55)
const MASTERY_COLOR_RED: Color = Color(0.86, 0.25, 0.25)
const MASTERY_COLOR_ORANGE: Color = Color(0.95, 0.64, 0.16)
const MASTERY_COLOR_GREEN: Color = Color(0.25, 0.72, 0.36)

# Caractères autorisés pour un nom de fichier
const SAFE_CHARS: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-"

var config: Dictionary = {}

# "sheet|src>dst" -> { "schema", "sheet", "src", "dst", "items": { elt_uid: {...} } }
var _states: Dictionary = {}
var _dirty: Dictionary = {}


func _ready() -> void:
	_ensure_dir(HISTORY_DIR)
	_ensure_dir(STATE_DIR)
	_load_config()


func _exit_tree() -> void:
	flush()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		flush()


# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

func _default_config() -> Dictionary:
	return {
		"schema": 1,
		"score": {
			"old_weight": DEFAULT_OLD_WEIGHT,
			"new_weight": DEFAULT_NEW_WEIGHT,
			"last_n": DEFAULT_LAST_N,
			"perfect_bonus": DEFAULT_PERFECT_BONUS,
		},
		"selection": {
			"alpha": DEFAULT_ALPHA,
			"beta": DEFAULT_BETA,
			"explore": DEFAULT_EXPLORE,
		},
		"state": {
			"flush_every_answer": DEFAULT_FLUSH_EVERY_ANSWER,
		},
		"mastery": {
			"green_threshold": DEFAULT_MASTERY_GREEN,
			"orange_threshold": DEFAULT_MASTERY_ORANGE,
			"coverage_green": DEFAULT_MASTERY_COVERAGE_GREEN,
			"coverage_orange": DEFAULT_MASTERY_COVERAGE_ORANGE,
		},
	}


func _load_config() -> void:
	var defaults: Dictionary = _default_config()
	if FileAccess.file_exists(CONFIG_PATH):
		var txt: String = FileAccess.get_file_as_string(CONFIG_PATH)
		if txt.strip_edges().is_empty():
			config = defaults
		else:
			var parsed: Variant = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY:
				config = _merge_dicts(defaults, parsed)
			else:
				config = defaults
	else:
		config = defaults
	# On réécrit le fichier fusionné pour que les nouvelles clés apparaissent.
	_save_config()


func _merge_dicts(base: Dictionary, override: Dictionary) -> Dictionary:
	var result: Dictionary = base.duplicate(true)
	for key in override.keys():
		if (
			result.has(key)
			and typeof(result[key]) == TYPE_DICTIONARY
			and typeof(override[key]) == TYPE_DICTIONARY
		):
			result[key] = _merge_dicts(result[key], override[key])
		else:
			result[key] = override[key]
	return result


func _save_config() -> void:
	_ensure_dir(TRACKING_DIR)
	var f: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Tracking: impossible d'écrire " + CONFIG_PATH)
		return
	f.store_string(JSON.stringify(config, "\t"))
	f.close()


func get_config() -> Dictionary:
	return config


# ---------------------------------------------------------------------------
# Maîtrise : couleurs et libellés
# ---------------------------------------------------------------------------

func _mastery_config() -> Dictionary:
	if typeof(config.get("mastery")) == TYPE_DICTIONARY:
		return config["mastery"]
	return {
		"green_threshold": DEFAULT_MASTERY_GREEN,
		"orange_threshold": DEFAULT_MASTERY_ORANGE,
		"coverage_green": DEFAULT_MASTERY_COVERAGE_GREEN,
		"coverage_orange": DEFAULT_MASTERY_COVERAGE_ORANGE,
	}


func get_mastery_color(score: float, has_data: bool) -> Color:
	if not has_data:
		return MASTERY_COLOR_GREY
	#
	var mastery_cfg: Dictionary = _mastery_config()
	var orange: float = float(mastery_cfg.get("orange_threshold", DEFAULT_MASTERY_ORANGE))
	var green: float = float(mastery_cfg.get("green_threshold", DEFAULT_MASTERY_GREEN))
	var clamped: float = clampf(score, 0.0, 1.0)
	if clamped < orange:
		return MASTERY_COLOR_RED
	elif clamped < green:
		return MASTERY_COLOR_ORANGE
	return MASTERY_COLOR_GREEN


func get_mastery_status(score: float, has_data: bool) -> String:
	if not has_data:
		return "Not started"
	#
	var mastery_cfg: Dictionary = _mastery_config()
	var orange: float = float(mastery_cfg.get("orange_threshold", DEFAULT_MASTERY_ORANGE))
	var green: float = float(mastery_cfg.get("green_threshold", DEFAULT_MASTERY_GREEN))
	var clamped: float = clampf(score, 0.0, 1.0)
	if clamped < orange:
		return "Needs work"
	elif clamped < green:
		return "In progress"
	return "Mastered"


# ---------------------------------------------------------------------------
# Chemins et clés
# ---------------------------------------------------------------------------

func _ensure_dir(path: String) -> void:
	if DirAccess.dir_exists_absolute(path):
		return
	var err: int = DirAccess.make_dir_recursive_absolute(path)
	if err != OK:
		push_error("Tracking: impossible de créer " + path)


func _safe_name(name: String) -> String:
	if name.is_empty():
		return "unnamed_" + name.sha256_text().substr(0, 8)
	if name.contains(".."):
		return name.sha256_text().substr(0, 16)
	for c in name:
		if not SAFE_CHARS.contains(c):
			return name.sha256_text().substr(0, 16)
	return name


func _history_path(sheet_id: String) -> String:
	return HISTORY_DIR + _safe_name(sheet_id) + ".jsonl"


func _state_path(sheet_id: String, src: String, dst: String) -> String:
	return STATE_DIR + _safe_name(sheet_id) + "/" + _safe_name(src) + "_" + _safe_name(dst) + ".json"


func _state_key(sheet_id: String, src: String, dst: String) -> String:
	return "%s|%s>%s" % [sheet_id, src, dst]


# ---------------------------------------------------------------------------
# Lecture de l'état
# ---------------------------------------------------------------------------

func _load_state(sheet_id: String, src: String, dst: String) -> Dictionary:
	var key: String = _state_key(sheet_id, src, dst)
	if _states.has(key):
		return _states[key]

	var path: String = _state_path(sheet_id, src, dst)
	var state: Dictionary = {
		"schema": 1,
		"sheet": sheet_id,
		"src": src,
		"dst": dst,
		"items": {},
	}

	if FileAccess.file_exists(path):
		var txt: String = FileAccess.get_file_as_string(path)
		if txt.strip_edges().is_empty():
			pass
		else:
			var parsed: Variant = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY:
				state = parsed
				if not state.has("items") or typeof(state["items"]) != TYPE_DICTIONARY:
					state["items"] = {}
				state["sheet"] = sheet_id
				state["src"] = src
				state["dst"] = dst
	elif FileAccess.file_exists(_history_path(sheet_id)):
		# Fichier d'état manquant (crash, première version) : on le reconstruit.
		rebuild_state(sheet_id, src, dst)
		return _states[key]

	_states[key] = state
	return state


func get_score(sheet_id: String, element_id: String, src: String, dst: String) -> float:
	var state: Dictionary = _load_state(sheet_id, src, dst)
	var items: Dictionary = state["items"]
	if items.has(element_id):
		return float(items[element_id].get("score", 0.0))
	return 0.0


func get_tries(sheet_id: String, element_id: String, src: String, dst: String) -> int:
	var state: Dictionary = _load_state(sheet_id, src, dst)
	var items: Dictionary = state["items"]
	if items.has(element_id):
		return int(items[element_id].get("tries", 0))
	return 0


func mark_mastered(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String,
	score: float = 1.0
) -> bool:
	# Grant mastery without adding a synthetic quiz answer to the history.
	var state: Dictionary = _load_state(sheet_id, src, dst);
	var items: Dictionary = state["items"];
	if items.has(element_id) and int(items[element_id].get("tries", 0)) > 0:
		return false;
	var item: Dictionary = {}
	if items.has(element_id) and typeof(items[element_id]) == TYPE_DICTIONARY:
		item = (items[element_id] as Dictionary).duplicate(true);
	if item.is_empty():
		item = {"score": 0.0, "tries": 0, "last": []};
	item["score"] = clampf(score, 0.0, 1.0);
	item["tries"] = maxi(int(item.get("tries", 0)), 1);
	item["assessment_grant"] = true;
	items[element_id] = item;
	state["items"] = items;
	_states[_state_key(sheet_id, src, dst)] = state;
	_dirty[_state_key(sheet_id, src, dst)] = true;
	return true;


func force_mastered(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String,
	score: float = 1.0
) -> bool:
	# Developer override: set mastery even if the element already has tries.
	var state: Dictionary = _load_state(sheet_id, src, dst);
	var items: Dictionary = state["items"];
	var item: Dictionary = {}
	if items.has(element_id) and typeof(items[element_id]) == TYPE_DICTIONARY:
		item = (items[element_id] as Dictionary).duplicate(true);
	if item.is_empty():
		item = {"score": 0.0, "tries": 0, "last": []};
	item["score"] = clampf(score, 0.0, 1.0);
	item["tries"] = maxi(int(item.get("tries", 0)), 1);
	item["assessment_grant"] = true;
	items[element_id] = item;
	state["items"] = items;
	_states[_state_key(sheet_id, src, dst)] = state;
	_dirty[_state_key(sheet_id, src, dst)] = true;
	return true;


func get_item_state(sheet_id: String, element_id: String, src: String, dst: String) -> Dictionary:
	var state: Dictionary = _load_state(sheet_id, src, dst)
	var items: Dictionary = state["items"]
	if items.has(element_id):
		return items[element_id].duplicate(true)
	return {}


# ---------------------------------------------------------------------------
# Écriture
# ---------------------------------------------------------------------------

func record_answer(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String,
	quiz_type: String,
	score: float,
	elapsed_ms: int,
	extra: Dictionary = {}
) -> void:
	var ts: int = int(Time.get_unix_time_from_system())
	var record: Dictionary = {
		"v": 1,
		"ts": ts,
		"sheet": sheet_id,
		"elt": element_id,
		"src": src,
		"dst": dst,
		"quiz": quiz_type,
		"score": clampf(score, 0.0, 1.0),
		"ms": maxi(elapsed_ms, 0),
	}
	for raw_key in extra.keys():
		var extra_key: String = str(raw_key)
		if extra_key.is_empty() or record.has(extra_key):
			continue
		var value: Variant = extra[raw_key]
		if typeof(value) == TYPE_DICTIONARY:
			record[extra_key] = (value as Dictionary).duplicate(true)
		elif typeof(value) == TYPE_ARRAY:
			record[extra_key] = (value as Array).duplicate(true)
		else:
			record[extra_key] = value

	# Charger/créer l'état AVANT d'écrire l'historique : sinon _load_state
	# verrait le nouvel historique et rejouerait la réponse une seconde fois.
	var state: Dictionary = _load_state(sheet_id, src, dst)

	_append_history(sheet_id, record)
	_apply_record_to_items(state["items"], record)
	_dirty[_state_key(sheet_id, src, dst)] = true

	if bool(config["state"]["flush_every_answer"]):
		flush()


func _append_history(sheet_id: String, record: Dictionary) -> void:
	_ensure_dir(HISTORY_DIR)
	var path: String = _history_path(sheet_id)
	var f: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		# READ_WRITE ne crée pas toujours le fichier : on le crée explicitement.
		f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Tracking: impossible d'écrire " + path)
		return
	f.seek_end()
	f.store_line(JSON.stringify(record, "", false, true))
	f.close()


func _apply_record_to_items(items: Dictionary, record: Dictionary) -> void:
	var element_id: String = str(record.get("elt", ""))
	if element_id.is_empty():
		return

	var score: float = clampf(float(record.get("score", 0.0)), 0.0, 1.0)
	var ts: float = float(record.get("ts", 0))
	var elapsed_ms: int = int(record.get("ms", 0))

	var item: Dictionary = items.get(element_id, {})
	if item.is_empty():
		item = {"score": 0.0, "tries": 0, "last": []}

	var tries: int = int(item.get("tries", 0))
	var old_score: float = float(item.get("score", 0.0))
	var new_score: float

	if tries == 0:
		new_score = score
	else:
		var old_weight: float = float(config["score"]["old_weight"])
		var new_weight: float = float(config["score"]["new_weight"])
		new_score = old_score * old_weight + score * new_weight

	item["score"] = new_score
	item["tries"] = tries + 1

	var last: Array = item.get("last", [])
	last.append({"ts": ts, "score": score, "ms": elapsed_ms})
	var last_n: int = int(config["score"]["last_n"])
	while last.size() > last_n:
		last.pop_front()
	item["last"] = last

	items[element_id] = item


func flush() -> void:
	for key in _dirty.keys():
		if bool(_dirty[key]):
			_save_state(str(key))
	_dirty.clear()


func _save_state(key: String) -> void:
	if not _states.has(key):
		return
	var state: Dictionary = _states[key]
	var path: String = _state_path(str(state["sheet"]), str(state["src"]), str(state["dst"]))
	_ensure_dir(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("Tracking: impossible d'écrire " + path)
		return
	f.store_string(JSON.stringify(state, "\t", false, true))
	f.close()


# ---------------------------------------------------------------------------
# Reconstruction depuis l'historique
# ---------------------------------------------------------------------------

func rebuild_state(sheet_id: String, src: String, dst: String) -> void:
	var state: Dictionary = {
		"schema": 1,
		"sheet": sheet_id,
		"src": src,
		"dst": dst,
		"items": {},
	}
	var path: String = _history_path(sheet_id)

	if FileAccess.file_exists(path):
		var f: FileAccess = FileAccess.open(path, FileAccess.READ)
		if f != null:
			while not f.eof_reached():
				var line: String = f.get_line()
				if line.strip_edges().is_empty():
					continue
				var parsed: Variant = JSON.parse_string(line)
				if typeof(parsed) != TYPE_DICTIONARY:
					continue
				if str(parsed.get("sheet", "")) != sheet_id:
					continue
				if str(parsed.get("src", "")) != src or str(parsed.get("dst", "")) != dst:
					continue
				_apply_record_to_items(state["items"], parsed)
			f.close()

	var key: String = _state_key(sheet_id, src, dst)
	_states[key] = state
	_dirty[key] = true
	flush()


# ---------------------------------------------------------------------------
# Suppression d'une fiche
# ---------------------------------------------------------------------------

func delete_sheet(sheet_id: String) -> void:
	var hist: String = _history_path(sheet_id)
	if FileAccess.file_exists(hist):
		DirAccess.remove_absolute(hist)

	_remove_dir_recursive(STATE_DIR + _safe_name(sheet_id))

	var keys: Array = _states.keys()
	for key in keys:
		if str(_states[key].get("sheet", "")) == sheet_id:
			_states.erase(key)
			_dirty.erase(key)


func _remove_dir_recursive(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while name != "":
		if dir.current_is_dir():
			_remove_dir_recursive(path.path_join(name))
		else:
			dir.remove(name)
		name = dir.get_next()
	dir.list_dir_end()

	var parent: DirAccess = DirAccess.open(path.get_base_dir())
	if parent != null:
		parent.remove(path.get_file())
