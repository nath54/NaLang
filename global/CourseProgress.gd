extends Node

# Suivi des exercices de cours, shardé par leçon :
#   user://tracking/courses/<src>_<dst>/history/<lesson_id>.jsonl
#   user://tracking/courses/<src>_<dst>/state/<lesson_id>.json

const COURSES_DIR: String = "user://tracking/courses/"
const SAFE_CHARS: String = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-"

# "<lesson_id>|<src>><dst>" -> état
var _states: Dictionary = {}
var _dirty: Dictionary = {}


func _ready() -> void:
	_ensure_dir(COURSES_DIR)


func _exit_tree() -> void:
	flush()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		flush()


# ---------------------------------------------------------------------------
# Chemins
# ---------------------------------------------------------------------------

func _ensure_dir(path: String) -> void:
	if DirAccess.dir_exists_absolute(path):
		return
	var err: int = DirAccess.make_dir_recursive_absolute(path)
	if err != OK:
		push_error("CourseProgress: impossible de créer " + path)


func _safe_name(name: String) -> String:
	if name.is_empty():
		return "unnamed_" + name.sha256_text().substr(0, 8)
	if name.contains(".."):
		return name.sha256_text().substr(0, 16)
	for c in name:
		if not SAFE_CHARS.contains(c):
			return name.sha256_text().substr(0, 16)
	return name


func _pair_dir(src: String, dst: String) -> String:
	return COURSES_DIR + _safe_name(src) + "_" + _safe_name(dst) + "/"


func _history_dir(src: String, dst: String) -> String:
	return _pair_dir(src, dst) + "history/"


func _state_dir(src: String, dst: String) -> String:
	return _pair_dir(src, dst) + "state/"


func _history_path(lesson_id: String, src: String, dst: String) -> String:
	return _history_dir(src, dst) + _safe_name(lesson_id) + ".jsonl"


func _state_path(lesson_id: String, src: String, dst: String) -> String:
	return _state_dir(src, dst) + _safe_name(lesson_id) + ".json"


func _state_key(lesson_id: String, src: String, dst: String) -> String:
	return "%s|%s>%s" % [lesson_id, src, dst]


func has_attempts(lesson_id: String, src: String, dst: String) -> bool:
	if lesson_id.is_empty():
		return false
	var path: String = _history_path(lesson_id, src, dst)
	if not FileAccess.file_exists(path):
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	while not file.eof_reached():
		var line: String = file.get_line()
		if not line.strip_edges().is_empty():
			file.close()
			return true
	file.close()
	return false


func load_history_records(src: String, dst: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var root: String = _history_dir(src, dst)
	for path in _list_files_recursive(root, ".jsonl"):
		var file: FileAccess = FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		while not file.eof_reached():
			var line: String = file.get_line()
			if line.strip_edges().is_empty():
				continue
			var parsed: Variant = JSON.parse_string(line)
			if typeof(parsed) != TYPE_DICTIONARY:
				continue
			var record: Dictionary = parsed
			if str(record.get("lesson", "")).is_empty():
				continue
			if str(record.get("exercise", "")).is_empty():
				continue
			if not record.has("ts") or not record.has("score"):
				continue
			result.append(record)
		file.close()
	result.sort_custom(func(a, b):
		var ta: int = int(a.get("ts", 0))
		var tb: int = int(b.get("ts", 0))
		if ta != tb:
			return ta < tb
		var la: String = str(a.get("lesson", ""))
		var lb: String = str(b.get("lesson", ""))
		if la != lb:
			return la < lb
		return str(a.get("exercise", "")) < str(b.get("exercise", ""))
	)
	return result


func _list_files_recursive(root: String, suffix: String) -> Array[String]:
	var result: Array[String] = []
	var dir: DirAccess = DirAccess.open(root)
	if dir == null:
		return result
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while file_name != "":
		if file_name != "." and file_name != "..":
			var full_path: String = root.path_join(file_name)
			if dir.current_is_dir():
				result.append_array(_list_files_recursive(full_path, suffix))
			elif file_name.ends_with(suffix):
				result.append(full_path)
		file_name = dir.get_next()
	dir.list_dir_end()
	return result


# ---------------------------------------------------------------------------
# Lecture de l'état
# ---------------------------------------------------------------------------

func _new_state(lesson_id: String, src: String, dst: String) -> Dictionary:
	return {
		"schema": 1,
		"lesson": lesson_id,
		"src": src,
		"dst": dst,
		"subtopics": {},
		"assessment_mastered": false,
		"ever_mastered": false,
	}


func _load_state(lesson_id: String, src: String, dst: String) -> Dictionary:
	var key: String = _state_key(lesson_id, src, dst)
	if _states.has(key):
		return _states[key]

	var path: String = _state_path(lesson_id, src, dst)
	var state: Dictionary = _new_state(lesson_id, src, dst)

	if FileAccess.file_exists(path):
		var txt: String = FileAccess.get_file_as_string(path)
		if txt.strip_edges().is_empty():
			pass
		else:
			var parsed: Variant = JSON.parse_string(txt)
			if typeof(parsed) == TYPE_DICTIONARY:
				state = parsed
				if typeof(state.get("subtopics")) != TYPE_DICTIONARY:
					state["subtopics"] = {}
				state["lesson"] = lesson_id
				state["src"] = src
				state["dst"] = dst
	elif FileAccess.file_exists(_history_path(lesson_id, src, dst)):
		rebuild_state(lesson_id, src, dst)
		return _states[key]

	_states[key] = state
	return state


func get_exercise_state(
	lesson_id: String,
	subtopic_id: String,
	exercise_id: String,
	src: String,
	dst: String
) -> Dictionary:
	var state: Dictionary = _load_state(lesson_id, src, dst)
	var subtopics: Dictionary = state["subtopics"]
	var subtopic: Variant = subtopics.get(subtopic_id, {})
	if typeof(subtopic) != TYPE_DICTIONARY:
		return {}
	var exercises: Variant = subtopic.get("exercises", {})
	if typeof(exercises) != TYPE_DICTIONARY:
		return {}
	var item: Variant = exercises.get(exercise_id, {})
	if typeof(item) != TYPE_DICTIONARY:
		return {}
	return item.duplicate(true)


func get_subtopic_mastery(
	lesson_id: String,
	subtopic_id: String,
	src: String,
	dst: String,
	exercise_ids: Array
) -> Dictionary:
	var total: int = exercise_ids.size()
	var attempted: int = 0
	var score_sum: float = 0.0

	for raw_id in exercise_ids:
		var exercise_id: String = str(raw_id)
		var item: Dictionary = get_exercise_state(lesson_id, subtopic_id, exercise_id, src, dst)
		var tries: int = int(item.get("tries", 0))
		if tries > 0:
			attempted += 1
			score_sum += float(item.get("score", 0.0))

	var mastery: float = 0.0
	if total > 0:
		mastery = score_sum / float(total)
	var coverage: float = 0.0
	if total > 0:
		coverage = float(attempted) / float(total)
	var average: float = 0.0
	if attempted > 0:
		average = score_sum / float(attempted)

	return {
		"score": clampf(mastery, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(average, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": attempted > 0,
	}


func is_lesson_mastered_by_assessment(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	if lesson_id.is_empty():
		return false;
	var state: Dictionary = _load_state(lesson_id, src, dst);
	return bool(state.get("assessment_mastered", false));


func is_lesson_ever_mastered(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	if lesson_id.is_empty():
		return false;
	var state: Dictionary = _load_state(lesson_id, src, dst);
	return (
		bool(state.get("ever_mastered", false))
		or bool(state.get("assessment_mastered", false))
	);


func mark_lesson_ever_mastered(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	if lesson_id.is_empty():
		return false;
	var state: Dictionary = _load_state(lesson_id, src, dst);
	if bool(state.get("ever_mastered", false)):
		return false;
	state["ever_mastered"] = true;
	_states[_state_key(lesson_id, src, dst)] = state;
	_dirty[_state_key(lesson_id, src, dst)] = true;
	return true;


func mark_lesson_mastered(
	lesson_id: String,
	src: String,
	dst: String
) -> bool:
	if lesson_id.is_empty():
		return false;
	var state: Dictionary = _load_state(lesson_id, src, dst);
	if (
		bool(state.get("assessment_mastered", false))
		and bool(state.get("ever_mastered", false))
	):
		return false;
	state["assessment_mastered"] = true;
	state["ever_mastered"] = true;
	_states[_state_key(lesson_id, src, dst)] = state;
	_dirty[_state_key(lesson_id, src, dst)] = true;
	return true;


func get_lesson_mastery(
	lesson_id: String,
	src: String,
	dst: String,
	subtopics: Array
) -> Dictionary:
	var subtopic_count: int = 0
	var subtopic_score_sum: float = 0.0
	var attempted: int = 0
	var total: int = 0
	var has_data: bool = false

	for raw_subtopic in subtopics:
		if typeof(raw_subtopic) != TYPE_DICTIONARY:
			continue
		var subtopic: Dictionary = raw_subtopic
		var subtopic_id: String = str(subtopic.get("id", ""))
		var exercise_ids: Array[String] = []
		var raw_exercises: Variant = subtopic.get("exercises", [])
		if typeof(raw_exercises) == TYPE_ARRAY:
			for raw_exercise in raw_exercises:
				if typeof(raw_exercise) != TYPE_DICTIONARY:
					continue
				var exercise_id: String = str(raw_exercise.get("id", ""))
				if not exercise_id.is_empty():
					exercise_ids.append(exercise_id)

		var sub_mastery: Dictionary = get_subtopic_mastery(
			lesson_id,
			subtopic_id,
			src,
			dst,
			exercise_ids
		)
		subtopic_count += 1
		subtopic_score_sum += float(sub_mastery["score"])
		attempted += int(sub_mastery["attempted"])
		total += int(sub_mastery["total"])
		has_data = has_data or bool(sub_mastery["has_data"])

	var score: float = 0.0
	if subtopic_count > 0:
		score = subtopic_score_sum / float(subtopic_count)
	var coverage: float = 0.0
	if total > 0:
		coverage = float(attempted) / float(total)

	return {
		"score": clampf(score, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(score, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": has_data,
	}


# ---------------------------------------------------------------------------
# Écriture
# ---------------------------------------------------------------------------

func record_exercise(
	lesson_id: String,
	subtopic_id: String,
	exercise_id: String,
	src: String,
	dst: String,
	score: float,
	elapsed_ms: int
) -> void:
	var ts: int = int(Time.get_unix_time_from_system())
	var record: Dictionary = {
		"v": 1,
		"ts": ts,
		"lesson": lesson_id,
		"subtopic": subtopic_id,
		"exercise": exercise_id,
		"src": src,
		"dst": dst,
		"score": clampf(score, 0.0, 1.0),
		"ms": maxi(elapsed_ms, 0),
	}

	# Charger l'état avant d'écrire l'historique (même précaution que Tracking).
	var state: Dictionary = _load_state(lesson_id, src, dst)

	_append_history(lesson_id, src, dst, record)
	_apply_record_to_state(state, record)
	_dirty[_state_key(lesson_id, src, dst)] = true

	if bool(Tracking.get_config()["state"]["flush_every_answer"]):
		flush()


func _append_history(lesson_id: String, src: String, dst: String, record: Dictionary) -> void:
	var path: String = _history_path(lesson_id, src, dst)
	_ensure_dir(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("CourseProgress: impossible d'écrire " + path)
		return
	f.seek_end()
	f.store_line(JSON.stringify(record, "", false, true))
	f.close()


func _apply_record_to_state(state: Dictionary, record: Dictionary) -> void:
	var subtopic_id: String = str(record.get("subtopic", ""))
	var exercise_id: String = str(record.get("exercise", ""))
	if subtopic_id.is_empty() or exercise_id.is_empty():
		return

	var subtopics: Dictionary = state["subtopics"]
	var subtopic: Variant = subtopics.get(subtopic_id, {})
	if typeof(subtopic) != TYPE_DICTIONARY:
		subtopic = {}
	var exercises: Variant = subtopic.get("exercises", {})
	if typeof(exercises) != TYPE_DICTIONARY:
		exercises = {}

	var item: Variant = exercises.get(exercise_id, {})
	if typeof(item) != TYPE_DICTIONARY:
		item = {}
	if item.is_empty():
		item = {"score": 0.0, "tries": 0, "last": []}

	var score: float = clampf(float(record.get("score", 0.0)), 0.0, 1.0)
	var ts: float = float(record.get("ts", 0))
	var elapsed_ms: int = int(record.get("ms", 0))
	var tries: int = int(item.get("tries", 0))
	var old_score: float = float(item.get("score", 0.0))
	var new_score: float

	if tries == 0:
		new_score = score
	else:
		var score_cfg: Dictionary = Tracking.get_config().get("score", {})
		var old_weight: float = float(score_cfg.get("old_weight", 0.7))
		var new_weight: float = float(score_cfg.get("new_weight", 0.3))
		new_score = old_score * old_weight + score * new_weight
		if score >= 0.999:
			var perfect_bonus: float = float(score_cfg.get("perfect_bonus", Tracking.DEFAULT_PERFECT_BONUS))
			new_score = minf(new_score + perfect_bonus, 1.0)

	item["score"] = new_score
	item["tries"] = tries + 1

	var last: Array = item.get("last", [])
	last.append({"ts": ts, "score": score, "ms": elapsed_ms})
	var score_cfg: Dictionary = Tracking.get_config().get("score", {})
	var last_n: int = int(score_cfg.get("last_n", 5))
	while last.size() > last_n:
		last.pop_front()
	item["last"] = last

	exercises[exercise_id] = item
	subtopic["exercises"] = exercises
	subtopics[subtopic_id] = subtopic
	state["subtopics"] = subtopics


func flush() -> void:
	for key in _dirty.keys():
		if bool(_dirty[key]):
			_save_state(str(key))
	_dirty.clear()


func _save_state(key: String) -> void:
	if not _states.has(key):
		return
	var state: Dictionary = _states[key]
	var path: String = _state_path(
		str(state["lesson"]),
		str(state["src"]),
		str(state["dst"])
	)
	_ensure_dir(path.get_base_dir())
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("CourseProgress: impossible d'écrire " + path)
		return
	f.store_string(JSON.stringify(state, "\t", false, true))
	f.close()


# ---------------------------------------------------------------------------
# Reconstruction et suppression
# ---------------------------------------------------------------------------

func rebuild_state(lesson_id: String, src: String, dst: String) -> void:
	var state: Dictionary = _new_state(lesson_id, src, dst)
	var path: String = _history_path(lesson_id, src, dst)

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
				if str(parsed.get("lesson", "")) != lesson_id:
					continue
				if str(parsed.get("src", "")) != src or str(parsed.get("dst", "")) != dst:
					continue
				_apply_record_to_state(state, parsed)
			f.close()

	var key: String = _state_key(lesson_id, src, dst)
	_states[key] = state
	_dirty[key] = true
	flush()


func delete_lesson(lesson_id: String, src: String, dst: String) -> void:
	var hist: String = _history_path(lesson_id, src, dst)
	if FileAccess.file_exists(hist):
		DirAccess.remove_absolute(hist)
	#
	var state_path: String = _state_path(lesson_id, src, dst)
	if FileAccess.file_exists(state_path):
		DirAccess.remove_absolute(state_path)
	#
	var key: String = _state_key(lesson_id, src, dst)
	_states.erase(key)
	_dirty.erase(key)
