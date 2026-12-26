class_name AssessmentLib
extends RefCounted

# Level assessment preparation, scoring and automatic mastery grants.
#
# A pair's user difficulty score is stored as a continuous value 0..100. When
# absent, the score is "unknown" (-1) and every existing behaviour stays
# unchanged. Every finished quiz can move it slightly; a level assessment
# replaces it from its own answers and refreshes automatic mastery grants.

const ASSESSMENT_DIR: String = "user://assessment/"
const PROFILE_PATH: String = "user://assessment/profile.json"
const HISTORY_PATH: String = "user://assessment/history.jsonl"
const LEVEL_HISTORY_PATH: String = "user://assessment/level_history.jsonl"

const ASSESSMENT_QUESTION_COUNT: int = 200
const ASSESSMENT_MIN_QUESTIONS: int = 20
const LOGISTIC_WIDTH: float = 10.0
const QUIZ_LEVEL_SIGMA: float = 12.0
const QUIZ_SCORE_BASE_QUESTION_WEIGHT: float = 0.5
const QUIZ_SCORE_PRIOR_STRENGTH_MIN: float = 30.0
const QUIZ_SCORE_PRIOR_STRENGTH_MAX: float = 120.0
const QUIZ_SCORE_MAX_DELTA: float = 0.5
const QUIZ_SCORE_MAX_DELTA_PER_QUESTION: float = 0.02
const VOCABULARY_BAND_MASTERY_TARGET: float = 0.75
const UNKNOWN_LEVEL: int = -1

static var last_result: Dictionary = {};
static var _session_backup: Dictionary = {};
static var _vocab_size_cache: Dictionary = {};

# ---------------------------------------------------------------------------
# User level profile
# ---------------------------------------------------------------------------

static func _ensure_dir() -> void:
	if DirAccess.dir_exists_absolute(ASSESSMENT_DIR):
		return;
	var err: int = DirAccess.make_dir_recursive_absolute(ASSESSMENT_DIR);
	if err != OK:
		push_error("AssessmentLib: impossible de créer " + ASSESSMENT_DIR);

static func _pair_key(src: String, dst: String) -> String:
	return "%s>%s" % [src, dst];

static func _read_profile() -> Dictionary:
	if not FileAccess.file_exists(PROFILE_PATH):
		return {"schema": 1, "pairs": {}};
	var txt: String = FileAccess.get_file_as_string(PROFILE_PATH);
	if txt.strip_edges().is_empty():
		return {"schema": 1, "pairs": {}};
	var parsed: Variant = JSON.parse_string(txt);
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"schema": 1, "pairs": {}};
	var profile: Dictionary = parsed;
	if typeof(profile.get("pairs")) != TYPE_DICTIONARY:
		profile["pairs"] = {};
	return profile;

static func _write_profile(profile: Dictionary) -> void:
	_ensure_dir();
	var handle: FileAccess = FileAccess.open(PROFILE_PATH, FileAccess.WRITE);
	if handle == null:
		push_error("AssessmentLib: impossible d'écrire " + PROFILE_PATH);
		return;
	handle.store_string(JSON.stringify(profile, "\t"));
	handle.close();

static func get_user_score(src: String, dst: String) -> float:
	var profile: Dictionary = _read_profile();
	var pairs: Dictionary = profile.get("pairs", {});
	var entry: Variant = pairs.get(_pair_key(src, dst), {});
	if typeof(entry) != TYPE_DICTIONARY:
		return -1.0;
	var data: Dictionary = entry as Dictionary;
	var raw: Variant = data.get("score", null);
	if raw == null:
		raw = data.get("theta", null);
	if raw == null:
		raw = data.get("level", null);
	if typeof(raw) == TYPE_INT:
		var value: float = float(raw);
		if value >= 0.0 and value <= 100.0:
			return value;
	elif typeof(raw) == TYPE_FLOAT:
		var value: float = float(raw);
		if value >= 0.0 and value <= 100.0:
			return value;
	return -1.0;

static func get_user_level(src: String, dst: String) -> int:
	var score: float = get_user_score(src, dst);
	if score < 0.0:
		return UNKNOWN_LEVEL;
	return clampi(roundi(score), 0, 100);

static func has_user_level(src: String, dst: String) -> bool:
	return get_user_score(src, dst) >= 0.0;

static func set_user_score(src: String, dst: String, score: float) -> void:
	var profile: Dictionary = _read_profile();
	var pairs: Dictionary = profile.get("pairs", {});
	var key: String = _pair_key(src, dst);
	var entry: Dictionary = {};
	if typeof(pairs.get(key)) == TYPE_DICTIONARY:
		entry = (pairs[key] as Dictionary).duplicate(true);
	var clamped: float = clampf(score, 0.0, 100.0);
	entry["score"] = clamped;
	entry["level"] = clampi(roundi(clamped), 0, 100);
	entry["theta"] = clamped;
	entry["updated_ts"] = int(Time.get_unix_time_from_system());
	pairs[key] = entry;
	profile["pairs"] = pairs;
	_write_profile(profile);

static func set_user_level(src: String, dst: String, level: int, theta: float = -1.0) -> void:
	var score: float = theta if theta >= 0.0 else float(level);
	set_user_score(src, dst, score);

static func level_to_cefr(level: int) -> String:
	var value: int = clampi(level, 0, 100);
	if value <= 3:
		return "Pre-A1";
	if value <= 15:
		return "A1";
	if value <= 30:
		return "A2";
	if value <= 50:
		return "B1";
	if value <= 69:
		return "B2";
	if value <= 84:
		return "C1";
	return "C2";

static func format_level(level: int) -> String:
	if level < 0:
		return TranslationServer.translate("unknown");
	return "%d (%s)" % [level, level_to_cefr(level)];

static func format_score(score: float) -> String:
	if score < 0.0:
		return TranslationServer.translate("unknown");
	return "%.1f (%s)" % [score, level_to_cefr(roundi(score))];

static func forget_user_score(src: String, dst: String) -> bool:
	var profile: Dictionary = _read_profile();
	var pairs: Dictionary = profile.get("pairs", {});
	var key: String = _pair_key(src, dst);
	if not pairs.has(key):
		return false;
	pairs.erase(key);
	profile["pairs"] = pairs;
	_write_profile(profile);
	last_result = {};
	return true;

static func reset_assessment_data() -> void:
	if FileAccess.file_exists(PROFILE_PATH):
		DirAccess.remove_absolute(PROFILE_PATH);
	if FileAccess.file_exists(HISTORY_PATH):
		DirAccess.remove_absolute(HISTORY_PATH);
	if FileAccess.file_exists(LEVEL_HISTORY_PATH):
		DirAccess.remove_absolute(LEVEL_HISTORY_PATH);
	last_result = {};
	_session_backup = {};

# ---------------------------------------------------------------------------
# Difficulty helpers
# ---------------------------------------------------------------------------

static func _normalise_difficulty(value: Variant) -> int:
	if typeof(value) == TYPE_INT:
		var int_value: int = int(value);
		if int_value >= 0 and int_value <= 100:
			return int_value;
	elif typeof(value) == TYPE_FLOAT:
		var rounded: float = round(float(value));
		if is_equal_approx(float(value), rounded):
			var float_value: int = int(rounded);
			if float_value >= 0 and float_value <= 100:
				return float_value;
	return -1;

static func get_element_difficulty(element: Dictionary) -> int:
	return _normalise_difficulty(element.get("difficulty", null));

# ---------------------------------------------------------------------------
# Question pool and session preparation
# ---------------------------------------------------------------------------

static func _words_key(words: Array) -> String:
	var parts: PackedStringArray = PackedStringArray();
	for raw_word in words:
		parts.append(TextLib.traite_txt(str(raw_word)));
	parts.sort();
	return "|".join(parts);

static func _dedup_key(src: String, src_words: Array, dst: String, dst_words: Array) -> String:
	return "%s|%s|%s|%s" % [
		src,
		_words_key(src_words),
		dst,
		_words_key(dst_words),
	];

static func _is_dictionary_fiche(path: String) -> bool:
	var flat_path: String = FicheLib.to_flat_fiche_path(path);
	var data: Variant = Global.loaded_fiches.get(flat_path, {});
	if typeof(data) != TYPE_DICTIONARY:
		return false;
	return bool((data as Dictionary).get("is_dictionary", false));

static func build_question_pool(src: String, dst: String) -> Array[Dictionary]:
	var pool: Array[Dictionary] = [];
	var seen: Dictionary = {};
	var available: Array[String] = FicheLib.get_fiches_availables_for_theses_langs();
	available.sort();
	for raw_path in available:
		var path: String = str(raw_path);
		if DiscussionLib.is_discussion_path(path):
			continue;
		if not FicheLib.charge_fiche(path):
			continue;
		if _is_dictionary_fiche(path):
			continue;
		var flat_path: String = FicheLib.to_flat_fiche_path(path);
		var fiche_data: Variant = Global.loaded_fiches.get(flat_path, {});
		if typeof(fiche_data) == TYPE_DICTIONARY:
			if bool((fiche_data as Dictionary).get("is_discussion", false)):
				continue;
		var sheet_id: String = FicheLib.get_fiche_id(path);
		var elements: Dictionary = FicheLib.get_fiche_elements(path);
		for raw_id in elements.keys():
			var raw_element: Variant = elements[raw_id];
			if typeof(raw_element) != TYPE_DICTIONARY:
				continue;
			var element: Dictionary = raw_element;
			var src_words: Variant = element.get(src, []);
			var dst_words: Variant = element.get(dst, []);
			if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
				continue;
			if (src_words as Array).is_empty() or (dst_words as Array).is_empty():
				continue;
			var difficulty: int = get_element_difficulty(element);
			if difficulty < 0:
				continue;
			var key: String = _dedup_key(
				src,
				src_words as Array,
				dst,
				dst_words as Array
			);
			if seen.has(key):
				# Duplicate correspondence: keep the first one and ignore conflicts.
				continue;
			seen[key] = true;
			var element_key: String = FicheLib.get_element_key(sheet_id, str(raw_id));
			pool.append({
				"key": element_key,
				"sheet_id": sheet_id,
				"element_id": str(raw_id),
				"element": element,
				"difficulty": difficulty,
				"dedup_key": key,
			});
	return pool;

static func can_prepare_assessment(src: String, dst: String) -> bool:
	return build_question_pool(src, dst).size() >= ASSESSMENT_MIN_QUESTIONS;

static func _shuffle_with_rng(items: Array, rng: RandomNumberGenerator) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i);
		var tmp: Variant = items[i];
		items[i] = items[j];
		items[j] = tmp;

static func _backup_quiz_state() -> void:
	_session_backup = {
		"selected_fiches": Global.quiz_selected_fiches.duplicate(),
		"sens": Global.quiz_sens,
		"quiz_type": Global.quiz_type,
		"tot_questions": Global.quiz_tot_questions,
		"allow_repetitions": Global.current_quiz_allow_repetitions,
	};

static func finish_assessment_session() -> void:
	if not _session_backup.is_empty():
		var backup: Dictionary = _session_backup;
		Global.quiz_selected_fiches.clear();
		var raw_selected: Variant = backup.get("selected_fiches", []);
		if typeof(raw_selected) == TYPE_ARRAY:
			Global.quiz_selected_fiches.assign(raw_selected);
		Global.quiz_sens = int(backup.get("sens", Global.quiz_sens));
		Global.quiz_type = int(backup.get("quiz_type", Global.quiz_type));
		Global.quiz_tot_questions = int(
			backup.get("tot_questions", Global.quiz_tot_questions)
		);
		Global.current_quiz_allow_repetitions = bool(
			backup.get("allow_repetitions", Global.current_quiz_allow_repetitions)
		);
	_session_backup = {};
	Global.quiz_is_level_assessment = false;
	Global.quiz_assessment_questions.clear();
	Global.quiz_assessment_directions.clear();
	Global.quiz_level_assessment_seed = 0;
	Global.quiz_all_elements = {};
	Global.quiz_all_element_refs = {};
	Global.current_quiz_element = "";
	Global.quiz_nb_current_questions = 0;
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	Global.current_quiz_done_elements = {};
	Global.quiz_prior_knowledge = {};
	Global.current_quiz_availables_elements.clear();
	Global.current_quiz_question_sens = Global.QUIZ_SENS_SRC_DST;
	Global.current_quiz_question_start_ms = 0;

static func prepare_assessment(src: String, dst: String) -> bool:
	if src == dst or not (src in Global.LANGUAGES_NAMES) or not (dst in Global.LANGUAGES_NAMES):
		return false;
	var pool: Array[Dictionary] = build_question_pool(src, dst);
	if pool.size() < ASSESSMENT_MIN_QUESTIONS:
		return false;
	if not Global.quiz_is_level_assessment:
		_backup_quiz_state();
	var rng: RandomNumberGenerator = RandomNumberGenerator.new();
	rng.randomize();
	var seed_value: int = int(rng.seed);
	var bands: Array = [];
	for _i in range(10):
		bands.append([]);
	for entry in pool:
		var difficulty: int = int(entry.get("difficulty", 0));
		var band_index: int = clampi(difficulty / 10, 0, 9);
		(bands[band_index] as Array).append(entry);
	for band in bands:
		_shuffle_with_rng(band as Array, rng);
	var target: int = mini(ASSESSMENT_QUESTION_COUNT, pool.size());
	var selected: Array[Dictionary] = [];
	# Draw one question per band per round: the first 20 rounds give 20 per band
	# when available, then remaining places are spread over the non-empty bands.
	while selected.size() < target:
		var added: bool = false;
		for band_index in range(10):
			if selected.size() >= target:
				break;
			var band: Array = bands[band_index];
			if not band.is_empty():
				selected.append(band.pop_back());
				added = true;
		if not added:
			break;
	for i in range(selected.size()):
		selected[i]["sens"] = (
			Global.QUIZ_SENS_SRC_DST if i % 2 == 0 else Global.QUIZ_SENS_DST_SRC
		);
	_shuffle_with_rng(selected, rng);
	Global.quiz_all_elements = {};
	Global.quiz_all_element_refs = {};
	Global.quiz_assessment_questions.clear();
	Global.quiz_assessment_directions.clear();
	for entry in selected:
		var key: String = str(entry.get("key", ""));
		if key.is_empty():
			continue;
		Global.quiz_all_elements[key] = entry.get("element", {});
		Global.quiz_all_element_refs[key] = {
			"sheet": str(entry.get("sheet_id", "")),
			"element": str(entry.get("element_id", "")),
		};
		var sens: int = int(entry.get("sens", Global.QUIZ_SENS_SRC_DST));
		Global.quiz_assessment_questions.append({"key": key, "sens": sens});
		Global.quiz_assessment_directions[key] = sens;
	Global.quiz_level_assessment_seed = seed_value;
	Global.quiz_is_level_assessment = true;
	Global.quiz_selected_fiches = [];
	Global.quiz_sens = Global.QUIZ_SENS_BOTH;
	Global.quiz_type = Global.QUIZ_TYPE_INPUT;
	Global.quiz_tot_questions = Global.quiz_assessment_questions.size();
	Global.current_quiz_allow_repetitions = false;
	Global.current_quiz_element = "";
	Global.quiz_nb_current_questions = 0;
	Global.quiz_nb_answers = 0;
	Global.quiz_score = 0.0;
	Global.current_quiz_done_elements = {};
	return Global.quiz_tot_questions >= ASSESSMENT_MIN_QUESTIONS;

# ---------------------------------------------------------------------------
# Scoring
# ---------------------------------------------------------------------------

static func _log_likelihood(theta: float, entries: Array[Dictionary]) -> float:
	var total: float = 0.0;
	for entry in entries:
		var difficulty: float = float(entry.get("difficulty", 0));
		var score: float = float(entry.get("score", 0.0));
		var z: float = clampf((theta - difficulty) / LOGISTIC_WIDTH, -40.0, 40.0);
		var probability: float = 1.0 / (1.0 + exp(-z));
		probability = clampf(probability, 0.000000001, 0.999999999);
		total += score * log(probability) + (1.0 - score) * log(1.0 - probability);
	return total;

static func estimate_theta(entries: Array[Dictionary]) -> float:
	if entries.is_empty():
		return 50.0;
	var best_theta: float = 50.0;
	var best_likelihood: float = -INF;
	var best_distance: float = INF;
	for i in range(401):
		var theta: float = float(i) * 0.25;
		if theta > 100.0:
			break;
		var likelihood: float = _log_likelihood(theta, entries);
		var distance: float = absf(theta - 50.0);
		if (
			likelihood > best_likelihood + 0.000000001
			or (
				absf(likelihood - best_likelihood) <= 0.000000001
				and distance < best_distance
			)
		):
			best_likelihood = likelihood;
			best_theta = theta;
			best_distance = distance;
	return clampf(best_theta, 0.0, 100.0);

# ---------------------------------------------------------------------------
# Automatic mastery grants
# ---------------------------------------------------------------------------

static func mark_words_mastered_for_level(
	src: String,
	dst: String,
	level: int,
	restrict_paths: Array = [],
	force: bool = false
) -> int:
	var count: int = 0;
	var paths: Array = [];
	if not restrict_paths.is_empty():
		for raw_path in restrict_paths:
			paths.append(str(raw_path));
	else:
		paths = FicheLib.get_fiches_availables_for_theses_langs();
	paths.sort();
	for raw_path in paths:
		var path: String = str(raw_path);
		if DiscussionLib.is_discussion_path(path):
			continue;
		if not FicheLib.charge_fiche(path):
			continue;
		var flat_path: String = FicheLib.to_flat_fiche_path(path);
		var fiche_data: Variant = Global.loaded_fiches.get(flat_path, {});
		if typeof(fiche_data) == TYPE_DICTIONARY:
			if bool((fiche_data as Dictionary).get("is_discussion", false)):
				continue;
		var sheet_id: String = FicheLib.get_fiche_id(path);
		var elements: Dictionary = FicheLib.get_fiche_elements(path);
		for raw_id in elements.keys():
			var raw_element: Variant = elements[raw_id];
			if typeof(raw_element) != TYPE_DICTIONARY:
				continue;
			var element: Dictionary = raw_element;
			var difficulty: int = get_element_difficulty(element);
			if difficulty < 0 or difficulty > level:
				continue;
			var src_words: Variant = element.get(src, []);
			var dst_words: Variant = element.get(dst, []);
			if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
				continue;
			if (src_words as Array).is_empty() or (dst_words as Array).is_empty():
				continue;
			var element_id: String = str(raw_id);
			if force:
				Tracking.force_mastered(sheet_id, element_id, src, dst, 1.0);
				count += 1;
				continue;
			if Tracking.get_tries(sheet_id, element_id, src, dst) > 0:
				continue;
			if Tracking.mark_mastered(sheet_id, element_id, src, dst, 1.0):
				count += 1;
	return count;

static func apply_developer_level(src: String, dst: String, score: float) -> Dictionary:
	var clamped: float = clampf(score, 0.0, 100.0);
	set_user_score(src, dst, clamped);
	var level: int = clampi(int(floor(clamped)), 0, 100);
	var lessons: int = mark_lessons_mastered_for_level(src, dst, level);
	var words: int = mark_words_mastered_for_level(src, dst, level, [], true);
	Tracking.flush();
	CourseProgress.flush();
	last_result = {};
	return {
		"score": clamped,
		"level": level,
		"lessons": lessons,
		"words": words,
	};

static func lesson_difficulty(lesson: Dictionary, src: String, dst: String) -> int:
	var raw_difficulty: Variant = lesson.get("difficulty", null);
	if typeof(raw_difficulty) == TYPE_INT:
		var int_difficulty: int = int(raw_difficulty);
		if int_difficulty >= 0 and int_difficulty <= 100:
			return int_difficulty;
	elif typeof(raw_difficulty) == TYPE_FLOAT:
		var rounded: float = round(float(raw_difficulty));
		if (
			is_equal_approx(float(raw_difficulty), rounded)
			and rounded >= 0.0
			and rounded <= 100.0
		):
			return int(rounded);
	var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
	if sheet_path.is_empty():
		return -1;
	if not FileAccess.file_exists(FicheLib.resolve_fiche_path(sheet_path)):
		return -1;
	if not FicheLib.charge_fiche(sheet_path):
		return -1;
	var elements: Dictionary = FicheLib.get_fiche_elements(sheet_path);
	var maximum: int = -1;
	var has_any: bool = false;
	for raw_id in elements.keys():
		var raw_element: Variant = elements[raw_id];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var element: Dictionary = raw_element;
		var src_words: Variant = element.get(src, []);
		var dst_words: Variant = element.get(dst, []);
		if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
			continue;
		if (src_words as Array).is_empty() or (dst_words as Array).is_empty():
			continue;
		has_any = true;
		var difficulty: int = get_element_difficulty(element);
		if difficulty < 0:
			# An unknown difficulty element keeps the lesson difficulty unknown.
			return -1;
		maximum = maxi(maximum, difficulty);
	if not has_any:
		return -1;
	return maximum;

static func mark_lessons_mastered_for_level(
	src: String,
	dst: String,
	level: int,
	restrict_curriculums: Array = []
) -> int:
	var count: int = 0;
	var curriculums: Array = [];
	if not restrict_curriculums.is_empty():
		curriculums = restrict_curriculums;
	else:
		var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
		if not curriculum.is_empty():
			curriculums.append(curriculum);
	for raw_curriculum in curriculums:
		if typeof(raw_curriculum) != TYPE_DICTIONARY:
			continue;
		var curriculum: Dictionary = raw_curriculum;
		for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
			var lesson_id: String = str(lesson.get("id", ""));
			if lesson_id.is_empty():
				continue;
			if CourseProgress.is_lesson_mastered_by_assessment(lesson_id, src, dst):
				continue;
			var difficulty: int = lesson_difficulty(lesson, src, dst);
			if difficulty < 0 or difficulty > level:
				continue;
			if CourseProgress.mark_lesson_mastered(lesson_id, src, dst):
				count += 1;
	return count;

# ---------------------------------------------------------------------------
# Assessment result analysis
# ---------------------------------------------------------------------------

static func _append_history(result: Dictionary) -> void:
	_ensure_dir();
	var handle: FileAccess = FileAccess.open(HISTORY_PATH, FileAccess.READ_WRITE);
	if handle == null:
		handle = FileAccess.open(HISTORY_PATH, FileAccess.WRITE);
	if handle == null:
		push_error("AssessmentLib: impossible d'écrire " + HISTORY_PATH);
		return;
	handle.seek_end();
	handle.store_line(JSON.stringify(result, "", false, true));
	handle.close();

static func load_level_history() -> Array[Dictionary]:
	var result: Array[Dictionary] = [];
	if not FileAccess.file_exists(LEVEL_HISTORY_PATH):
		return result;
	var file: FileAccess = FileAccess.open(LEVEL_HISTORY_PATH, FileAccess.READ);
	if file == null:
		return result;
	while not file.eof_reached():
		var line: String = file.get_line();
		if line.strip_edges().is_empty():
			continue;
		var parsed: Variant = JSON.parse_string(line);
		if typeof(parsed) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = parsed;
		if not record.has("ts") or not record.has("level"):
			continue;
		result.append(record);
	file.close();
	result.sort_custom(func(a, b):
		var ta: int = int(a.get("ts", 0));
		var tb: int = int(b.get("ts", 0));
		if ta != tb:
			return ta < tb;
		return str(a.get("pair", "")) < str(b.get("pair", ""));
	);
	return result;


static func log_level_snapshot(
	source: String,
	previous_score: float = -2.0,
	details: Dictionary = {}
) -> Dictionary:
	var src: String = Global.current_lang_src;
	var dst: String = Global.current_lang_dst;
	var pair: String = _pair_key(src, dst);
	var current_score: float = get_user_score(src, dst);
	var old_score: float = current_score if previous_score == -2.0 else previous_score;
	var delta: float = 0.0;
	if current_score >= 0.0 and old_score >= 0.0:
		delta = current_score - old_score;
	var theta: float = float(details.get("score", -1.0));
	if theta < 0.0:
		theta = current_score;
	var success_rate: float = float(details.get("success_rate", 0.0));
	if not details.has("success_rate") and int(Global.quiz_nb_answers) > 0:
		success_rate = clampf(
			float(Global.quiz_score) / float(Global.quiz_nb_answers),
			0.0,
			1.0
		);
	var record: Dictionary = {
		"schema": 1,
		"ts": int(Time.get_unix_time_from_system()),
		"pair": pair,
		"score": current_score,
		"level": (
			clampi(roundi(current_score), 0, 100) if current_score >= 0.0 else -1
		),
		"theta": theta,
		"previous_score": old_score,
		"previous_level": (
			clampi(roundi(old_score), 0, 100) if old_score >= 0.0 else -1
		),
		"delta": delta,
		"source": source,
		"questions": int(Global.quiz_tot_questions),
		"answers": int(Global.quiz_nb_answers),
		"success_rate": success_rate,
	};
	_ensure_dir();
	var handle: FileAccess = FileAccess.open(LEVEL_HISTORY_PATH, FileAccess.READ_WRITE);
	if handle == null:
		handle = FileAccess.open(LEVEL_HISTORY_PATH, FileAccess.WRITE);
	if handle == null:
		push_error("AssessmentLib: impossible d'écrire " + LEVEL_HISTORY_PATH);
		return record;
	handle.seek_end();
	handle.store_line(JSON.stringify(record, "", false, true));
	handle.close();
	return record;


static func _is_element_mastered_for_pair(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String,
	green_threshold: float
) -> bool:
	var total_score: float = 0.0;
	var directions: int = 0;
	if Tracking.get_tries(sheet_id, element_id, src, dst) > 0:
		total_score += Tracking.get_score(sheet_id, element_id, src, dst);
		directions += 1;
	if Tracking.get_tries(sheet_id, element_id, dst, src) > 0:
		total_score += Tracking.get_score(sheet_id, element_id, dst, src);
		directions += 1;
	if directions == 0:
		return false;
	return total_score / float(directions) >= green_threshold;

static func _difficulty_bands() -> Array[Dictionary]:
	return [
		{
			"name": "A1",
			"min_difficulty": 0,
			"max_difficulty": 15,
			"lower_score": 0.0,
			"upper_score": 15.0,
		},
		{
			"name": "A2",
			"min_difficulty": 16,
			"max_difficulty": 30,
			"lower_score": 15.0,
			"upper_score": 30.0,
		},
		{
			"name": "B1",
			"min_difficulty": 31,
			"max_difficulty": 50,
			"lower_score": 30.0,
			"upper_score": 50.0,
		},
		{
			"name": "B2",
			"min_difficulty": 51,
			"max_difficulty": 69,
			"lower_score": 50.0,
			"upper_score": 69.0,
		},
		{
			"name": "C1",
			"min_difficulty": 70,
			"max_difficulty": 84,
			"lower_score": 69.0,
			"upper_score": 84.0,
		},
		{
			"name": "C2",
			"min_difficulty": 85,
			"max_difficulty": 100,
			"lower_score": 84.0,
			"upper_score": 100.0,
		},
	];

static func _difficulty_band_index(difficulty: int, bands: Array[Dictionary]) -> int:
	for i in range(bands.size()):
		var band: Dictionary = bands[i];
		if (
			difficulty >= int(band.get("min_difficulty", 0))
			and difficulty <= int(band.get("max_difficulty", 100))
		):
			return i;
	return -1;

static func get_difficulty_band_mastery(src: String, dst: String) -> Array[Dictionary]:
	var green_threshold: float = MasteryLib.get_green_threshold();
	var bands: Array[Dictionary] = _difficulty_bands();
	var totals: Array[int] = [];
	var mastered_counts: Array[int] = [];
	for i in range(bands.size()):
		totals.append(0);
		mastered_counts.append(0);
	for raw_path in FicheLib.get_fiches():
		var path: String = str(raw_path);
		if DiscussionLib.is_discussion_path(path):
			continue;
		var langs: Array[String] = FicheLib.get_fiche_langs(path);
		if not src in langs or not dst in langs:
			continue;
		if not FicheLib.charge_fiche(path):
			continue;
		var sheet_id: String = FicheLib.get_fiche_id(path);
		var elements: Dictionary = FicheLib.get_fiche_elements(path);
		for raw_id in elements.keys():
			var raw_element: Variant = elements[raw_id];
			if typeof(raw_element) != TYPE_DICTIONARY:
				continue;
			var element: Dictionary = raw_element;
			var src_words: Variant = element.get(src, []);
			var dst_words: Variant = element.get(dst, []);
			if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
				continue;
			if (src_words as Array).is_empty() or (dst_words as Array).is_empty():
				continue;
			var difficulty: int = get_element_difficulty(element);
			if difficulty < 0:
				continue;
			var band_index: int = _difficulty_band_index(difficulty, bands);
			if band_index < 0:
				continue;
			totals[band_index] += 1;
			if _is_element_mastered_for_pair(
				sheet_id,
				str(raw_id),
				src,
				dst,
				green_threshold
			):
				mastered_counts[band_index] += 1;
	var result: Array[Dictionary] = [];
	for i in range(bands.size()):
		var band: Dictionary = bands[i].duplicate(true);
		var total: int = totals[i];
		var mastered: int = mastered_counts[i];
		var ratio: float = 1.0;
		if total > 0:
			ratio = float(mastered) / float(total);
		band["total"] = total;
		band["mastered"] = mastered;
		band["ratio"] = ratio;
		band["passed"] = total == 0 or ratio >= VOCABULARY_BAND_MASTERY_TARGET;
		result.append(band);
	return result;

static func get_mastery_supported_score(src: String, dst: String) -> float:
	var bands: Array[Dictionary] = get_difficulty_band_mastery(src, dst);
	for band in bands:
		var ratio: float = float(band.get("ratio", 1.0));
		if ratio >= VOCABULARY_BAND_MASTERY_TARGET:
			continue;
		var lower: float = float(band.get("lower_score", 0.0));
		var upper: float = float(band.get("upper_score", 100.0));
		var scaled: float = clampf(ratio / VOCABULARY_BAND_MASTERY_TARGET, 0.0, 1.0);
		return lower + (upper - lower) * scaled;
	return 100.0;

static func _annotated_vocabulary_size(src: String, dst: String) -> int:
	var cache_key: String = _pair_key(src, dst);
	if _vocab_size_cache.has(cache_key):
		return int(_vocab_size_cache[cache_key]);
	var count: int = 0;
	var available: Array[String] = FicheLib.get_fiches_availables_for_theses_langs();
	for raw_path in available:
		var path: String = str(raw_path);
		if DiscussionLib.is_discussion_path(path):
			continue;
		if not FicheLib.charge_fiche(path):
			continue;
		var elements: Dictionary = FicheLib.get_fiche_elements(path);
		for raw_id in elements.keys():
			var raw_element: Variant = elements[raw_id];
			if typeof(raw_element) != TYPE_DICTIONARY:
				continue;
			var element: Dictionary = raw_element;
			if get_element_difficulty(element) < 0:
				continue;
			var src_words: Variant = element.get(src, []);
			var dst_words: Variant = element.get(dst, []);
			if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
				continue;
			if (src_words as Array).is_empty() or (dst_words as Array).is_empty():
				continue;
			count += 1;
	_vocab_size_cache[cache_key] = count;
	return count;


static func _estimate_quiz_theta(
	answer_scores: Dictionary,
	elements_by_key: Dictionary
) -> float:
	var entries: Array[Dictionary] = [];
	for raw_key in answer_scores.keys():
		var key: String = str(raw_key);
		if not elements_by_key.has(key):
			continue;
		var raw_element: Variant = elements_by_key[key];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var difficulty: int = get_element_difficulty(raw_element as Dictionary);
		if difficulty < 0:
			continue;
		entries.append({
			"difficulty": difficulty,
			"score": clampf(float(answer_scores[raw_key]), 0.0, 1.0),
		});
	if entries.is_empty():
		return -1.0;
	return estimate_theta(entries);


static func update_user_score_from_quiz(
	answer_scores: Dictionary,
	elements_by_key: Dictionary,
	src: String,
	dst: String,
	_source: String = "quiz",
	prior_knowledge: Dictionary = {}
) -> float:
	var entries: Array[Dictionary] = [];
	var effective_questions: float = 0.0;
	var prior_map: Dictionary = (
		prior_knowledge if not prior_knowledge.is_empty()
		else Global.quiz_prior_knowledge
	);
	for raw_key in answer_scores.keys():
		var key: String = str(raw_key);
		if not elements_by_key.has(key):
			continue;
		var raw_element: Variant = elements_by_key[key];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var difficulty: int = get_element_difficulty(raw_element as Dictionary);
		if difficulty < 0:
			continue;
		var score: float = clampf(float(answer_scores[raw_key]), 0.0, 1.0);
		entries.append({"difficulty": difficulty, "score": score});
		var question_weight: float = QUIZ_SCORE_BASE_QUESTION_WEIGHT;
		if prior_map.has(key) and typeof(prior_map[key]) == TYPE_DICTIONARY:
			var prior: Dictionary = prior_map[key];
			var sheet_id: String = str(prior.get("sheet", ""));
			var element_id: String = str(prior.get("element", ""));
			var pair_src: String = str(prior.get("src", src));
			var pair_dst: String = str(prior.get("dst", dst));
			if not sheet_id.is_empty() and not element_id.is_empty():
				var prior_score: float = float(prior.get("score", 0.0));
				var current_score: float = Tracking.get_score(
					sheet_id,
					element_id,
					pair_src,
					pair_dst
				);
				question_weight += absf(current_score - prior_score);
		effective_questions += question_weight;
	if entries.is_empty():
		return get_user_score(src, dst);
	var estimate: float = estimate_theta(entries);
	var mastery_supported: float = get_mastery_supported_score(src, dst);
	var target_score: float = minf(estimate, mastery_supported);
	var previous: float = get_user_score(src, dst);
	if previous < 0.0:
		set_user_score(src, dst, target_score);
		return target_score;
	var vocab_size: int = _annotated_vocabulary_size(src, dst);
	var prior_strength: float = clampf(
		sqrt(float(maxi(vocab_size, 1))) * 2.0,
		QUIZ_SCORE_PRIOR_STRENGTH_MIN,
		QUIZ_SCORE_PRIOR_STRENGTH_MAX
	);
	var alpha: float = effective_questions / (effective_questions + prior_strength);
	var delta: float = alpha * (target_score - previous);
	var max_delta: float = minf(
		QUIZ_SCORE_MAX_DELTA,
		QUIZ_SCORE_MAX_DELTA_PER_QUESTION * float(maxi(entries.size(), 1))
	);
	delta = clampf(delta, -max_delta, max_delta);
	var next_score: float = clampf(previous + delta, 0.0, 100.0);
	set_user_score(src, dst, next_score);
	return next_score;

static func analyze_answers(
	answer_scores: Dictionary,
	elements_by_key: Dictionary,
	src: String,
	dst: String,
	apply_mastery: bool = true
) -> Dictionary:
	var entries: Array[Dictionary] = [];
	var recall_sum: float = 0.0;
	var recall_count: int = 0;
	var recognition_sum: float = 0.0;
	var recognition_count: int = 0;
	var score_sum: float = 0.0;
	for raw_key in answer_scores.keys():
		var key: String = str(raw_key);
		if not elements_by_key.has(key):
			continue;
		var raw_element: Variant = elements_by_key[key];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var difficulty: int = get_element_difficulty(raw_element as Dictionary);
		if difficulty < 0:
			continue;
		var score: float = clampf(float(answer_scores[raw_key]), 0.0, 1.0);
		var sens: int = int(
			Global.quiz_assessment_directions.get(key, Global.QUIZ_SENS_SRC_DST)
		);
		entries.append({
			"key": key,
			"difficulty": difficulty,
			"score": score,
			"sens": sens,
		});
		score_sum += score;
		if sens == Global.QUIZ_SENS_SRC_DST:
			recall_sum += score;
			recall_count += 1;
		else:
			recognition_sum += score;
			recognition_count += 1;
	if entries.is_empty():
		return {"ok": false, "reason": "no_answers"};
	var theta: float = estimate_theta(entries);
	var level: int = clampi(roundi(theta), 0, 100);
	var mastery_level: int = clampi(int(floor(theta)), 0, 100);
	var words_mastered: int = 0;
	var lessons_mastered: int = 0;
	var previous_score: float = get_user_score(src, dst);
	var previous_level: int = (
		clampi(roundi(previous_score), 0, 100) if previous_score >= 0.0 else -1
	);
	if apply_mastery:
		# Mark lessons first: granting their sheet words would otherwise make the
		# lesson look as if the user had already worked on it.
		lessons_mastered = mark_lessons_mastered_for_level(src, dst, mastery_level);
		words_mastered = mark_words_mastered_for_level(src, dst, mastery_level);
		theta = minf(theta, get_mastery_supported_score(src, dst));
		level = clampi(roundi(theta), 0, 100);
		set_user_score(src, dst, theta);
		Tracking.flush();
		CourseProgress.flush();
	var success_rate: float = score_sum / float(entries.size());
	var recall_score: float = (
		recall_sum / float(recall_count) if recall_count > 0 else 0.0
	);
	var recognition_score: float = (
		recognition_sum / float(recognition_count) if recognition_count > 0 else 0.0
	);
	var result: Dictionary = {
		"ok": true,
		"pair": _pair_key(src, dst),
		"score": theta,
		"level": level,
		"cefr": level_to_cefr(level),
		"questions": int(Global.quiz_tot_questions),
		"answers": entries.size(),
		"success_rate": success_rate,
		"recall_score": recall_score,
		"recognition_score": recognition_score,
		"mastery_threshold": mastery_level,
		"previous_level": previous_level,
		"previous_score": previous_score,
		"level_change": (
			level - previous_level if previous_level >= 0 else 0
		),
		"score_change": (
			theta - previous_score if previous_score >= 0.0 else 0.0
		),
		"mastered_words": words_mastered,
		"mastered_lessons": lessons_mastered,
		"seed": Global.quiz_level_assessment_seed,
		"ts": int(Time.get_unix_time_from_system()),
	};
	if apply_mastery:
		_append_history(result);
	last_result = result.duplicate(true);
	return result;

static func analyze_score_level() -> Dictionary:
	return analyze_answers(
		Global.current_quiz_done_elements,
		Global.quiz_all_elements,
		Global.current_lang_src,
		Global.current_lang_dst,
		true
	);
