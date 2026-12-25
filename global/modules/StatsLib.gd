class_name StatsLib
extends RefCounted

const AssessmentLibScript = preload("res://global/modules/AssessmentLib.gd");

# Read-only statistics aggregation from the tracking history/state files,
# course progress and settings. Nothing in this module writes tracking data.

const PAIR_CURRENT: String = "current";
const PAIR_ALL: String = "all";
const QUIZ_TYPE_ALL: String = "all";
const DIRECTION_ALL: String = "all";
const DIRECTION_RECALL: String = "src_dst";
const DIRECTION_RECOGNITION: String = "dst_src";
const SESSION_GAP_SECONDS: int = 1800;
const DEFAULT_LEADERBOARD_LIMIT: int = 5;
const SECONDS_PER_DAY: int = 86400;

static var _sheet_paths: Dictionary = {};


static func default_filters() -> Dictionary:
	return {
		"pair": StatsLib.PAIR_CURRENT,
		"period_days": 0,
		"quiz_type": StatsLib.QUIZ_TYPE_ALL,
		"direction": StatsLib.DIRECTION_ALL,
	};


static func load_history_records() -> Array[Dictionary]:
	var result: Array[Dictionary] = [];
	for path in StatsLib._list_files_recursive(Tracking.HISTORY_DIR, ".jsonl"):
		var file: FileAccess = FileAccess.open(path, FileAccess.READ);
		if file == null:
			continue;
		while not file.eof_reached():
			var line: String = file.get_line();
			if line.strip_edges().is_empty():
				continue;
			var parsed: Variant = StatsLib._parse_json(line);
			if typeof(parsed) != TYPE_DICTIONARY:
				continue;
			var record: Dictionary = parsed;
			if str(record.get("sheet", "")).is_empty():
				continue;
			if str(record.get("elt", "")).is_empty():
				continue;
			if not record.has("ts") or not record.has("score"):
				continue;
			result.append(record);
		file.close();
	result.sort_custom(func(a, b):
		var ta: int = int(a.get("ts", 0));
		var tb: int = int(b.get("ts", 0));
		if ta != tb:
			return ta < tb;
		var sa: String = str(a.get("sheet", ""));
		var sb: String = str(b.get("sheet", ""));
		if sa != sb:
			return sa < sb;
		return str(a.get("elt", "")) < str(b.get("elt", ""));
	);
	return result;


static func load_tracking_states() -> Dictionary:
	var result: Dictionary = {};
	for path in StatsLib._list_files_recursive(Tracking.STATE_DIR, ".json"):
		var parsed: Variant = StatsLib._parse_json(
			FileAccess.get_file_as_string(path)
		);
		if typeof(parsed) != TYPE_DICTIONARY:
			continue;
		var state: Dictionary = parsed;
		var sheet: String = str(state.get("sheet", ""));
		var src: String = str(state.get("src", ""));
		var dst: String = str(state.get("dst", ""));
		if sheet.is_empty() or src.is_empty() or dst.is_empty():
			continue;
		if typeof(state.get("items")) != TYPE_DICTIONARY:
			continue;
		result["%s|%s>%s" % [sheet, src, dst]] = state;
	return result;


static func filter_records(
	records: Array,
	src: String,
	dst: String,
	filters: Dictionary = {},
	now_ts: int = -1
) -> Array[Dictionary]:
	var active: Dictionary = StatsLib.default_filters();
	for key in filters.keys():
		if active.has(key):
			active[key] = filters[key];
	#
	var pair_mode: String = str(active.get("pair", StatsLib.PAIR_CURRENT));
	var quiz_type: String = str(active.get("quiz_type", StatsLib.QUIZ_TYPE_ALL));
	var direction: String = str(active.get("direction", StatsLib.DIRECTION_ALL));
	var period_days: int = int(active.get("period_days", 0));
	var cutoff: int = 0;
	if period_days > 0:
		var now: int = now_ts;
		if now < 0:
			now = int(Time.get_unix_time_from_system());
		cutoff = now - period_days * StatsLib.SECONDS_PER_DAY;
	#
	var result: Array[Dictionary] = [];
	for raw_record in records:
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = raw_record;
		var ts: int = int(record.get("ts", 0));
		if cutoff > 0 and ts < cutoff:
			continue;
		#
		var record_src: String = str(record.get("src", ""));
		var record_dst: String = str(record.get("dst", ""));
		if pair_mode == StatsLib.PAIR_CURRENT:
			var is_recall: bool = record_src == src and record_dst == dst;
			var is_recognition: bool = record_src == dst and record_dst == src;
			if not is_recall and not is_recognition:
				continue;
			if direction == StatsLib.DIRECTION_RECALL and not is_recall:
				continue;
			if direction == StatsLib.DIRECTION_RECOGNITION and not is_recognition:
				continue;
		#
		if quiz_type != StatsLib.QUIZ_TYPE_ALL:
			if str(record.get("quiz", "")) != quiz_type:
				continue;
		result.append(record);
	return result;


static func aggregate_records(
	records: Array,
	src: String,
	dst: String,
	context: Dictionary = {}
) -> Dictionary:
	var green: float = MasteryLib.get_green_threshold();
	var orange: float = MasteryLib.get_orange_threshold();
	var replay: Dictionary = StatsLib._replay_records(records, green, orange);
	var directional: Dictionary = replay["directional"];
	var words: Dictionary = replay["words"];
	var curve: Array = replay["curve"];
	var limits: Dictionary = replay["limits"];
	#
	var limits_hit: int = 0;
	var in_progress: int = 0;
	var needs_review: int = 0;
	var seen_words: int = words.size();
	var total_mastery: float = 0.0;
	for word in words.values():
		var score: float = float(word.get("overall", 0.0));
		total_mastery += score;
		if score >= green:
			limits_hit += 1;
		elif score >= orange:
			in_progress += 1;
		else:
			needs_review += 1;
	#
	var total_words: int = int(context.get("total_words", 0));
	var coverage: float = 0.0;
	if total_words > 0:
		coverage = clampf(float(seen_words) / float(total_words), 0.0, 1.0);
	var average_mastery: float = 0.0;
	if seen_words > 0:
		average_mastery = clampf(total_mastery / float(seen_words), 0.0, 1.0);
	#
	var answers: int = int(limits.get("answers", 0));
	var success_rate: float = 0.0;
	if answers > 0:
		success_rate = clampf(
			float(limits.get("score_sum", 0.0)) / float(answers),
			0.0,
			1.0
		);
	var study_ms: int = int(limits.get("study_ms", 0));
	var average_ms: float = 0.0;
	if answers > 0:
		average_ms = float(study_ms) / float(answers);
	#
	var overview: Dictionary = {
		"mastered": limits_hit,
		"in_progress": in_progress,
		"needs_review": needs_review,
		"never_worked": maxi(total_words - seen_words, 0),
		"seen_words": seen_words,
		"total_words": total_words,
		"coverage": coverage,
		"average_mastery": average_mastery,
		"success_rate": success_rate,
		"answers": answers,
		"perfect_answers": int(limits.get("perfect", 0)),
		"study_ms": study_ms,
		"average_ms": average_ms,
		"active_days": int(limits.get("active_days", 0)),
		"current_streak": int(limits.get("current_streak", 0)),
		"best_streak": int(limits.get("best_streak", 0)),
		"last_activity_ts": int(limits.get("last_ts", 0)),
		"last_activity_date": str(limits.get("last_date", "")),
		"best_day_answers": int(limits.get("best_day_answers", 0)),
		"best_day_date": str(limits.get("best_day_date", "")),
		"sessions": int(limits.get("sessions", 0)),
		"custom_sheets": int(context.get("custom_sheets", 0)),
		"lessons_attempted": int(context.get("lessons_attempted", 0)),
		"lessons_total": int(context.get("lessons_total", 0)),
		"mastered_this_week": StatsLib._mastered_in_period(
			curve,
			context,
			7
		),
		"most_practiced_pair": str(limits.get("most_practiced_pair", "")),
		"pair_distribution": limits.get("pair_distribution", []),
	};
	#
	var direction: Dictionary = StatsLib._direction_summary(directional, src, dst);
	var limit: int = maxi(
		int(context.get("leaderboard_limit", StatsLib.DEFAULT_LEADERBOARD_LIMIT)),
		1
	);
	var labels: Dictionary = {};
	var labels_override: Variant = context.get("word_labels", {});
	if typeof(labels_override) == TYPE_DICTIONARY:
		labels = labels_override;
	var half_mastered: Array[Dictionary] = StatsLib._half_mastered(
		words,
		directional,
		src,
		dst,
		green,
		orange,
		labels,
		limit
	);
	var hardest: Array[Dictionary] = StatsLib._ranked_words(
		words,
		src,
		dst,
		labels,
		limit,
		true
	);
	var mastered_words: Array[Dictionary] = StatsLib._ranked_words(
		words,
		src,
		dst,
		labels,
		limit,
		false
	);
	return {
		"overview": overview,
		"direction": direction,
		"curve": curve,
		"hardest": hardest,
		"mastered_words": mastered_words,
		"half_mastered": half_mastered,
	};


static func build_level_curve(
	src: String,
	dst: String,
	filters: Dictionary = {}
) -> Array[Dictionary]:
	var active: Dictionary = StatsLib.default_filters();
	for key in filters.keys():
		if active.has(key):
			active[key] = filters[key];
	var pair_mode: String = str(active.get("pair", StatsLib.PAIR_CURRENT));
	var pair_key: String = "%s>%s" % [src, dst];
	var period_days: int = int(active.get("period_days", 0));
	var cutoff: int = 0;
	if period_days > 0:
		cutoff = int(Time.get_unix_time_from_system()) - period_days * StatsLib.SECONDS_PER_DAY;
	var result: Array[Dictionary] = [];
	for raw_record in AssessmentLibScript.load_level_history():
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = raw_record;
		var record_pair: String = str(record.get("pair", ""));
		if pair_mode == StatsLib.PAIR_CURRENT and record_pair != pair_key:
			continue;
		var raw_score: Variant = record.get("score", null);
		if raw_score == null:
			raw_score = record.get("theta", null);
		if raw_score == null:
			raw_score = record.get("level", -1);
		var score: float = float(raw_score);
		if score < 0.0 or score > 100.0:
			continue;
		var ts: int = int(record.get("ts", 0));
		if cutoff > 0 and ts < cutoff:
			continue;
		result.append({
			"ts": ts,
			"pair": record_pair,
			"score": score,
			"level": clampi(roundi(score), 0, 100),
			"theta": float(record.get("theta", score)),
			"previous_score": float(record.get("previous_score", -1.0)),
			"previous_level": int(record.get("previous_level", -1)),
			"delta": float(record.get("delta", 0.0)),
			"source": str(record.get("source", "")),
			"answers": int(record.get("answers", 0)),
			"success_rate": float(record.get("success_rate", 0.0)),
		});
	result.sort_custom(func(a, b):
		return int(a.get("ts", 0)) < int(b.get("ts", 0));
	);
	return result;


static func build_stats(
	src: String,
	dst: String,
	filters: Dictionary = {},
	context: Dictionary = {}
) -> Dictionary:
	var built_context: Dictionary = StatsLib._build_context(src, dst, context);
	var records: Array[Dictionary] = StatsLib.filter_records(
		StatsLib.load_history_records(),
		src,
		dst,
		filters
	);
	var stats: Dictionary = StatsLib.aggregate_records(
		records,
		src,
		dst,
		built_context
	);
	stats["lesson_stats"] = StatsLib.build_lesson_stats(src, dst, filters);
	stats["level_curve"] = StatsLib.build_level_curve(src, dst, filters);
	return stats;


static func build_lesson_stats(
	src: String,
	dst: String,
	filters: Dictionary = {}
) -> Dictionary:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	var lessons: Array[Dictionary] = CurriculumLib.get_curriculum_lessons(curriculum);
	var green: float = MasteryLib.get_green_threshold();
	var lessons_total: int = lessons.size();
	var lessons_attempted: int = 0;
	var lessons_mastered: int = 0;
	var lessons_in_progress: int = 0;
	var lessons_not_started: int = 0;
	var lesson_score_sum: float = 0.0;
	var exercises_total: int = 0;
	var exercises_attempted: int = 0;
	var exercise_score_sum: float = 0.0;
	var exercise_attempted_score_sum: float = 0.0;
	var sheets_total: int = 0;
	var sheets_practiced: int = 0;
	var sheets_validated: int = 0;
	#
	for raw_lesson in lessons:
		if typeof(raw_lesson) != TYPE_DICTIONARY:
			continue;
		var lesson: Dictionary = raw_lesson;
		var lesson_id: String = str(lesson.get("id", ""));
		var exercise_data: Dictionary = CurriculumLib.load_exercise_data(
			lesson,
			src,
			dst
		);
		var subtopics: Array = [];
		var raw_subtopics: Variant = exercise_data.get("subtopics", []);
		if typeof(raw_subtopics) == TYPE_ARRAY:
			subtopics = raw_subtopics;
		var exercise_mastery: Dictionary = CourseProgress.get_lesson_mastery(
			lesson_id,
			src,
			dst,
			subtopics
		);
		var ex_total: int = int(exercise_mastery.get("total", 0));
		var ex_attempted: int = int(exercise_mastery.get("attempted", 0));
		exercises_total += ex_total;
		exercises_attempted += ex_attempted;
		exercise_score_sum += float(exercise_mastery.get("score", 0.0)) * float(ex_total);
		if ex_attempted > 0:
			exercise_attempted_score_sum += float(
				exercise_mastery.get("average", 0.0)
			) * float(ex_attempted);
		var lesson_mastery: Dictionary = MasteryLib.get_curriculum_lesson_mastery(
			lesson,
			src,
			dst
		);
		var lesson_score: float = float(lesson_mastery.get("score", 0.0));
		lesson_score_sum += lesson_score;
		if bool(lesson_mastery.get("has_data", false)):
			lessons_attempted += 1;
			if lesson_score >= green:
				lessons_mastered += 1;
			else:
				lessons_in_progress += 1;
		else:
			lessons_not_started += 1;
		var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
		if sheet_path.is_empty() or not FileAccess.file_exists(
			FicheLib.resolve_fiche_path(sheet_path)
		):
			continue;
		var sheet_mastery: Dictionary = MasteryLib.get_sheet_mastery(
			sheet_path,
			src,
			dst
		);
		if int(sheet_mastery.get("total", 0)) <= 0:
			continue;
		sheets_total += 1;
		if bool(sheet_mastery.get("has_data", false)):
			sheets_practiced += 1;
		if float(sheet_mastery.get("coverage", 0.0)) >= 0.999:
			sheets_validated += 1;
	#
	var lesson_mastery_average: float = 0.0;
	if lessons_total > 0:
		lesson_mastery_average = clampf(
			lesson_score_sum / float(lessons_total),
			0.0,
			1.0
		);
	var exercise_mastery_average: float = 0.0;
	if exercises_total > 0:
		exercise_mastery_average = clampf(
			exercise_score_sum / float(exercises_total),
			0.0,
			1.0
		);
	var exercise_attempted_average: float = 0.0;
	if exercises_attempted > 0:
		exercise_attempted_average = clampf(
			exercise_attempted_score_sum / float(exercises_attempted),
			0.0,
			1.0
		);
	var exercise_coverage: float = 0.0;
	if exercises_total > 0:
		exercise_coverage = clampf(
			float(exercises_attempted) / float(exercises_total),
			0.0,
			1.0
		);
	#
	var records: Array[Dictionary] = CourseProgress.load_history_records(src, dst);
	var period_days: int = int(filters.get("period_days", 0));
	var cutoff: int = 0;
	if period_days > 0:
		cutoff = int(Time.get_unix_time_from_system()) - period_days * StatsLib.SECONDS_PER_DAY;
	var answers: int = 0;
	var perfect: int = 0;
	var score_sum: float = 0.0;
	var study_ms: int = 0;
	var last_ts: int = 0;
	var curve: Array[Dictionary] = [];
	for raw_record in records:
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = raw_record;
		var ts: int = int(record.get("ts", 0));
		if cutoff > 0 and ts < cutoff:
			continue;
		var score: float = clampf(float(record.get("score", 0.0)), 0.0, 1.0);
		var elapsed_ms: int = maxi(int(record.get("ms", 0)), 0);
		answers += 1;
		score_sum += score;
		study_ms += elapsed_ms;
		if score >= 0.999:
			perfect += 1;
		if ts > last_ts:
			last_ts = ts;
		var rate: float = clampf(score_sum / float(answers), 0.0, 1.0);
		curve.append({
			"ts": ts,
			"answers": answers,
			"mastered": 0,
			"mastery": rate,
			"success_rate": rate,
		});
	var exercise_success_rate: float = 0.0;
	if answers > 0:
		exercise_success_rate = clampf(score_sum / float(answers), 0.0, 1.0);
	var exercise_average_ms: float = 0.0;
	if answers > 0:
		exercise_average_ms = float(study_ms) / float(answers);
	var last_exercise_date: String = "";
	if last_ts > 0:
		last_exercise_date = Time.get_date_string_from_unix_time(last_ts);
	return {
		"lessons_total": lessons_total,
		"lessons_attempted": lessons_attempted,
		"lessons_mastered": lessons_mastered,
		"lessons_in_progress": lessons_in_progress,
		"lessons_not_started": lessons_not_started,
		"lesson_mastery": lesson_mastery_average,
		"sheets_total": sheets_total,
		"sheets_practiced": sheets_practiced,
		"sheets_validated": sheets_validated,
		"exercises_total": exercises_total,
		"exercises_attempted": exercises_attempted,
		"exercise_mastery": exercise_mastery_average,
		"exercise_attempted_average": exercise_attempted_average,
		"exercise_coverage": exercise_coverage,
		"exercise_answers": answers,
		"exercise_perfect_answers": perfect,
		"exercise_success_rate": exercise_success_rate,
		"exercise_study_ms": study_ms,
		"exercise_average_ms": exercise_average_ms,
		"last_exercise_date": last_exercise_date,
		"exercise_curve": curve,
	};


static func build_progression_curve(
	records: Array,
	_src: String = "",
	_dst: String = ""
) -> Array[Dictionary]:
	var green: float = MasteryLib.get_green_threshold();
	var orange: float = MasteryLib.get_orange_threshold();
	var replay: Dictionary = StatsLib._replay_records(records, green, orange);
	return replay["curve"];


static func count_available_words(src: String, dst: String) -> int:
	var total: int = 0;
	for path in FicheLib.get_fiches():
		var data: Dictionary = FileLib.load_file(FicheLib.resolve_fiche_path(path));
		if not StatsLib._has_languages(data, src, dst):
			continue;
		var raw_elements: Variant = data.get("elements", {});
		if typeof(raw_elements) != TYPE_DICTIONARY:
			continue;
		for raw_element in raw_elements.values():
			if typeof(raw_element) != TYPE_DICTIONARY:
				continue;
			var element: Dictionary = raw_element;
			if StatsLib._element_has_languages(element, src, dst):
				total += 1;
	for path in DiscussionLib.get_discussions():
		var data: Dictionary = FileLib.load_file(path);
		if not StatsLib._has_languages(data, src, dst):
			continue;
		var raw_lines: Variant = data.get("discussion", {});
		if typeof(raw_lines) != TYPE_DICTIONARY:
			continue;
		var lines: Dictionary = raw_lines;
		var src_lines: Variant = lines.get(src, []);
		var dst_lines: Variant = lines.get(dst, []);
		if typeof(src_lines) == TYPE_ARRAY and typeof(dst_lines) == TYPE_ARRAY:
			total += mini(src_lines.size(), dst_lines.size());
	return total;


static func count_custom_sheets() -> int:
	return FileLib.list_files_recursive(Global.dir_custom_fiches, ".json").size();


static func resolve_word_label(
	sheet_id: String,
	element_id: String,
	src: String,
	dst: String
) -> String:
	var path: String = StatsLib._find_sheet_path(sheet_id);
	if path.is_empty():
		return element_id;
	var elements: Dictionary = FicheLib.get_fiche_elements(path);
	var raw_element: Variant = elements.get(element_id, {});
	if typeof(raw_element) != TYPE_DICTIONARY:
		return element_id;
	var element: Dictionary = raw_element;
	for lang in [src, dst]:
		var words: String = StatsLib._join_words(element, str(lang));
		if not words.is_empty():
			return words;
	for value in element.values():
		if typeof(value) == TYPE_ARRAY and not value.is_empty():
			var words: String = StatsLib._join_words(element, "");
			if not words.is_empty():
				return words;
	return element_id;


static func _build_context(
	src: String,
	dst: String,
	context: Dictionary
) -> Dictionary:
	var result: Dictionary = context.duplicate(true);
	if not result.has("total_words"):
		result["total_words"] = StatsLib.count_available_words(src, dst);
	if not result.has("custom_sheets"):
		result["custom_sheets"] = StatsLib.count_custom_sheets();
	if not result.has("lessons_attempted") or not result.has("lessons_total"):
		var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
		var lessons: Array[Dictionary] = CurriculumLib.get_curriculum_lessons(
			curriculum
		);
		var attempted: int = 0;
		for lesson in lessons:
			var lesson_id: String = str(lesson.get("id", ""));
			if not lesson_id.is_empty() and CourseProgress.has_attempts(
				lesson_id,
				src,
				dst
			):
				attempted += 1;
		result["lessons_attempted"] = attempted;
		result["lessons_total"] = lessons.size();
	return result;


static func _replay_records(
	records: Array,
	green: float,
	orange: float
) -> Dictionary:
	var score_cfg: Variant = Tracking.get_config().get("score", {});
	var cfg: Dictionary = score_cfg if typeof(score_cfg) == TYPE_DICTIONARY else {};
	var old_weight: float = float(
		cfg.get("old_weight", Tracking.DEFAULT_OLD_WEIGHT)
	);
	var new_weight: float = float(
		cfg.get("new_weight", Tracking.DEFAULT_NEW_WEIGHT)
	);
	var last_n: int = int(cfg.get("last_n", Tracking.DEFAULT_LAST_N));
	var directional: Dictionary = {};
	var words: Dictionary = {};
	var curve: Array[Dictionary] = [];
	var day_counts: Dictionary = {};
	var pair_counts: Dictionary = {};
	var pair_scores: Dictionary = {};
	var answers: int = 0;
	var score_sum: float = 0.0;
	var perfect: int = 0;
	var study_ms: int = 0;
	var last_ts: int = 0;
	var previous_ts: int = 0;
	var sessions: int = 0;
	var mastered: int = 0;
	var total_mastery: float = 0.0;
	var seen_words: int = 0;
	#
	for raw_record in records:
		if typeof(raw_record) != TYPE_DICTIONARY:
			continue;
		var record: Dictionary = raw_record;
		var sheet: String = str(record.get("sheet", ""));
		var elt: String = str(record.get("elt", ""));
		var rec_src: String = str(record.get("src", ""));
		var rec_dst: String = str(record.get("dst", ""));
		if sheet.is_empty() or elt.is_empty() or rec_src.is_empty():
			continue;
		if rec_dst.is_empty():
			continue;
		#
		var raw_score: float = clampf(
			float(record.get("score", 0.0)),
			0.0,
			1.0
		);
		var ts: int = int(record.get("ts", 0));
		var elapsed_ms: int = maxi(int(record.get("ms", 0)), 0);
		var dir_key: String = "%s|%s|%s>%s" % [sheet, elt, rec_src, rec_dst];
		var item: Dictionary = directional.get(dir_key, {});
		if item.is_empty():
			item = {
				"sheet": sheet,
				"elt": elt,
				"src": rec_src,
				"dst": rec_dst,
				"score": 0.0,
				"tries": 0,
				"last": [],
				"ms_sum": 0,
				"ms_count": 0,
				"perfect": 0,
				"low": 0,
				"last_ts": 0,
				"last_score": 0.0,
			};
		var tries: int = int(item.get("tries", 0));
		var new_score: float = raw_score;
		if tries > 0:
			new_score = float(item.get("score", 0.0)) * old_weight + raw_score * new_weight;
		item["score"] = clampf(new_score, 0.0, 1.0);
		item["tries"] = tries + 1;
		item["last_ts"] = ts;
		item["last_score"] = raw_score;
		item["ms_sum"] = int(item.get("ms_sum", 0)) + elapsed_ms;
		item["ms_count"] = int(item.get("ms_count", 0)) + 1;
		if raw_score >= 0.999:
			item["perfect"] = int(item.get("perfect", 0)) + 1;
		if raw_score < orange:
			item["low"] = int(item.get("low", 0)) + 1;
		var last: Array = item.get("last", []);
		last.append({"ts": ts, "score": raw_score, "ms": elapsed_ms});
		while last.size() > last_n:
			last.pop_front();
		item["last"] = last;
		directional[dir_key] = item;
		#
		var word_key: String = "%s|%s" % [sheet, elt];
		var word: Dictionary = words.get(word_key, {});
		if word.is_empty():
			word = {
				"sheet": sheet,
				"elt": elt,
				"directions": {},
				"tries": 0,
				"ms_sum": 0,
				"ms_count": 0,
				"low": 0,
				"last_ts": 0,
				"overall": 0.0,
				"mastered": false,
				"seen": false,
			};
		var was_seen: bool = bool(word.get("seen", false));
		var old_overall: float = float(word.get("overall", 0.0));
		var was_mastered: bool = bool(word.get("mastered", false));
		var directions: Dictionary = word.get("directions", {});
		directions[dir_key] = float(item["score"]);
		var sum: float = 0.0;
		for direction_score in directions.values():
			sum += float(direction_score);
		var overall: float = sum / float(maxi(directions.size(), 1));
		var is_mastered: bool = overall >= green;
		if was_seen:
			total_mastery += overall - old_overall;
		else:
			seen_words += 1;
			total_mastery += overall;
		if is_mastered != was_mastered:
			mastered += 1 if is_mastered else -1;
		word["directions"] = directions;
		word["seen"] = true;
		word["overall"] = overall;
		word["mastered"] = is_mastered;
		word["tries"] = int(word.get("tries", 0)) + 1;
		word["ms_sum"] = int(word.get("ms_sum", 0)) + elapsed_ms;
		word["ms_count"] = int(word.get("ms_count", 0)) + 1;
		if raw_score < orange:
			word["low"] = int(word.get("low", 0)) + 1;
		word["last_ts"] = ts;
		words[word_key] = word;
		#
		answers += 1;
		score_sum += raw_score;
		if raw_score >= 0.999:
			perfect += 1;
		study_ms += elapsed_ms;
		if previous_ts > 0 and ts - previous_ts > StatsLib.SESSION_GAP_SECONDS:
			sessions += 1;
		elif answers == 1:
			sessions = 1;
		previous_ts = ts;
		if ts > last_ts:
			last_ts = ts;
		#
		var day: int = int(floor(float(ts) / float(StatsLib.SECONDS_PER_DAY)));
		day_counts[day] = int(day_counts.get(day, 0)) + 1;
		var pair_key: String = "%s>%s" % [rec_src, rec_dst];
		pair_counts[pair_key] = int(pair_counts.get(pair_key, 0)) + 1;
		pair_scores[pair_key] = float(pair_scores.get(pair_key, 0.0)) + raw_score;
		#
		curve.append({
			"ts": ts,
			"answers": answers,
			"mastered": maxi(mastered, 0),
			"mastery": clampf(
				total_mastery / float(maxi(seen_words, 1)),
				0.0,
				1.0
			),
			"success_rate": clampf(score_sum / float(answers), 0.0, 1.0),
		});
	#
	var limits: Dictionary = StatsLib._compute_limits(
		day_counts,
		pair_counts,
		pair_scores,
		answers,
		score_sum,
		perfect,
		study_ms,
		last_ts,
		sessions
	);
	return {
		"directional": directional,
		"words": words,
		"curve": curve,
		"limits": limits,
	};


static func _compute_limits(
	day_counts: Dictionary,
	pair_counts: Dictionary,
	pair_scores: Dictionary,
	answers: int,
	score_sum: float,
	perfect: int,
	study_ms: int,
	last_ts: int,
	sessions: int
) -> Dictionary:
	var days: Array = day_counts.keys();
	days.sort();
	var active_days: int = days.size();
	var best_streak: int = 0;
	var current_streak: int = 0;
	if active_days > 0:
		var run: int = 1;
		best_streak = 1;
		current_streak = 1;
		for i in range(1, active_days):
			if int(days[i]) == int(days[i - 1]) + 1:
				run += 1;
				current_streak = run;
			else:
				run = 1;
				current_streak = 1;
			if run > best_streak:
				best_streak = run;
	#
	var best_day: int = -1;
	var best_day_answers: int = 0;
	for day in days:
		var count: int = int(day_counts[day]);
		if count > best_day_answers:
			best_day_answers = count;
			best_day = int(day);
	#
	var pair_distribution: Array[Dictionary] = [];
	for pair_key in pair_counts.keys():
		var count: int = int(pair_counts[pair_key]);
		var pair_score: float = float(pair_scores.get(pair_key, 0.0));
		var parts: PackedStringArray = str(pair_key).split(">");
		var pair_label: String = str(pair_key);
		if parts.size() == 2:
			pair_label = "%s → %s" % [parts[0], parts[1]];
		pair_distribution.append({
			"pair": str(pair_key),
			"label": pair_label,
			"answers": count,
			"success_rate": clampf(
				pair_score / float(maxi(count, 1)),
				0.0,
				1.0
			),
		});
	pair_distribution.sort_custom(func(a, b):
		return int(a.get("answers", 0)) > int(b.get("answers", 0));
	);
	var most_practiced: String = "";
	if not pair_distribution.is_empty():
		most_practiced = str(pair_distribution[0].get("label", ""));
	#
	var last_date: String = "";
	if last_ts > 0:
		last_date = Time.get_date_string_from_unix_time(last_ts);
	var best_day_date: String = "";
	if best_day >= 0:
		best_day_date = Time.get_date_string_from_unix_time(
			best_day * StatsLib.SECONDS_PER_DAY
		);
	return {
		"answers": answers,
		"score_sum": score_sum,
		"perfect": perfect,
		"study_ms": study_ms,
		"active_days": active_days,
		"current_streak": current_streak,
		"best_streak": best_streak,
		"last_ts": last_ts,
		"last_date": last_date,
		"best_day_answers": best_day_answers,
		"best_day_date": best_day_date,
		"sessions": sessions,
		"most_practiced_pair": most_practiced,
		"pair_distribution": pair_distribution,
	};


static func _direction_summary(
	directional: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	var recall_sum: float = 0.0;
	var recall_items: int = 0;
	var recall_answers: int = 0;
	var recognition_sum: float = 0.0;
	var recognition_items: int = 0;
	var recognition_answers: int = 0;
	for item in directional.values():
		var item_src: String = str(item.get("src", ""));
		var item_dst: String = str(item.get("dst", ""));
		var score: float = float(item.get("score", 0.0));
		var tries: int = int(item.get("tries", 0));
		if item_src == src and item_dst == dst:
			recall_sum += score;
			recall_items += 1;
			recall_answers += tries;
		elif item_src == dst and item_dst == src:
			recognition_sum += score;
			recognition_items += 1;
			recognition_answers += tries;
	var recall_score: float = 0.0;
	if recall_items > 0:
		recall_score = recall_sum / float(recall_items);
	var recognition_score: float = 0.0;
	if recognition_items > 0:
		recognition_score = recognition_sum / float(recognition_items);
	return {
		"recall": {
			"score": clampf(recall_score, 0.0, 1.0),
			"items": recall_items,
			"answers": recall_answers,
		},
		"recognition": {
			"score": clampf(recognition_score, 0.0, 1.0),
			"items": recognition_items,
			"answers": recognition_answers,
		},
	};


static func _half_mastered(
	words: Dictionary,
	directional: Dictionary,
	src: String,
	dst: String,
	green: float,
	orange: float,
	labels: Dictionary,
	limit: int
) -> Array[Dictionary]:
	var result: Array[Dictionary] = [];
	for word in words.values():
		var sheet: String = str(word.get("sheet", ""));
		var elt: String = str(word.get("elt", ""));
		var recall_key: String = "%s|%s|%s>%s" % [sheet, elt, src, dst];
		var recognition_key: String = "%s|%s|%s>%s" % [
			sheet,
			elt,
			dst,
			src,
		];
		var recall: Dictionary = directional.get(recall_key, {});
		var recognition: Dictionary = directional.get(recognition_key, {});
		if recall.is_empty() or recognition.is_empty():
			continue;
		var recall_score: float = float(recall.get("score", 0.0));
		var recognition_score: float = float(recognition.get("score", 0.0));
		if recognition_score >= green and recall_score < orange:
			result.append({
				"sheet": sheet,
				"elt": elt,
				"word": StatsLib._label_for(
					sheet,
					elt,
					src,
					dst,
					labels
				),
				"recall": recall_score,
				"recognition": recognition_score,
				"score": (recall_score + recognition_score) * 0.5,
				"tries": int(word.get("tries", 0)),
			});
	result.sort_custom(func(a, b):
		return float(a.get("recall", 0.0)) < float(b.get("recall", 0.0));
	);
	if result.size() > limit:
		result.resize(limit);
	return result;


static func _ranked_words(
	words: Dictionary,
	src: String,
	dst: String,
	labels: Dictionary,
	limit: int,
	hardest: bool
) -> Array[Dictionary]:
	var result: Array[Dictionary] = [];
	for word in words.values():
		var sheet: String = str(word.get("sheet", ""));
		var elt: String = str(word.get("elt", ""));
		var ms_count: int = int(word.get("ms_count", 0));
		var average_ms: float = 0.0;
		if ms_count > 0:
			average_ms = float(word.get("ms_sum", 0)) / float(ms_count);
		var low_count: int = int(word.get("low", 0));
		result.append({
			"sheet": sheet,
			"elt": elt,
			"word": StatsLib._label_for(sheet, elt, src, dst, labels),
			"score": float(word.get("overall", 0.0)),
			"tries": int(word.get("tries", 0)),
			"low_count": low_count,
			"average_ms": average_ms,
			"last_ts": int(word.get("last_ts", 0)),
		});
	if hardest:
		result.sort_custom(func(a, b):
			var sa: float = float(a.get("score", 0.0));
			var sb: float = float(b.get("score", 0.0));
			if not is_equal_approx(sa, sb):
				return sa < sb;
			var la: int = int(a.get("low_count", 0));
			var lb: int = int(b.get("low_count", 0));
			if la != lb:
				return la > lb;
			return int(a.get("tries", 0)) > int(b.get("tries", 0));
		);
	else:
		result.sort_custom(func(a, b):
			var sa: float = float(a.get("score", 0.0));
			var sb: float = float(b.get("score", 0.0));
			if not is_equal_approx(sa, sb):
				return sa > sb;
			return int(a.get("tries", 0)) > int(b.get("tries", 0));
		);
	if result.size() > limit:
		result.resize(limit);
	return result;


static func _label_for(
	sheet: String,
	elt: String,
	src: String,
	dst: String,
	labels: Dictionary
) -> String:
	var key: String = "%s:%s" % [sheet, elt];
	if labels.has(key):
		return str(labels[key]);
	return StatsLib.resolve_word_label(sheet, elt, src, dst);


static func _mastered_in_period(
	curve: Array,
	context: Dictionary,
	days: int
) -> int:
	if curve.is_empty():
		return 0;
	var now_ts: int = int(context.get("now_ts", 0));
	if now_ts <= 0:
		now_ts = int(Time.get_unix_time_from_system());
	var cutoff: int = now_ts - days * StatsLib.SECONDS_PER_DAY;
	var last_mastered: int = int(curve[curve.size() - 1].get("mastered", 0));
	var previous: int = 0;
	for point in curve:
		if int(point.get("ts", 0)) < cutoff:
			previous = int(point.get("mastered", 0));
		else:
			break;
	return maxi(last_mastered - previous, 0);


static func _find_sheet_path(sheet_id: String) -> String:
	if StatsLib._sheet_paths.has(sheet_id):
		return str(StatsLib._sheet_paths[sheet_id]);
	var paths: Array[String] = FicheLib.get_fiches();
	var found: String = "";
	for path in paths:
		if path.get_file().get_basename() == sheet_id:
			found = path;
			break;
	if found.is_empty() and sheet_id.begins_with("discussion_"):
		for path in DiscussionLib.get_discussions():
			var candidate: String = "discussion_" + path.get_file().get_basename();
			if candidate == sheet_id:
				found = path;
				break;
	if found.is_empty():
		for path in paths:
			if FicheLib.get_fiche_id(path) == sheet_id:
				found = path;
				break;
	StatsLib._sheet_paths[sheet_id] = found;
	return found;


static func _join_words(element: Dictionary, lang: String) -> String:
	var raw_words: Variant = element.get(lang, []);
	if typeof(raw_words) != TYPE_ARRAY:
		return "";
	var words: PackedStringArray = [];
	for raw_word in raw_words:
		var word: String = str(raw_word);
		if not word.is_empty():
			words.append(word);
	return "; ".join(words);


static func _has_languages(data: Dictionary, src: String, dst: String) -> bool:
	var raw_langs: Variant = data.get("langs", []);
	if typeof(raw_langs) != TYPE_ARRAY:
		return false;
	var langs: Array[String] = [];
	for lang in raw_langs:
		langs.append(str(lang));
	return src in langs and dst in langs;


static func _element_has_languages(
	element: Dictionary,
	src: String,
	dst: String
) -> bool:
	var src_words: Variant = element.get(src, []);
	var dst_words: Variant = element.get(dst, []);
	if typeof(src_words) != TYPE_ARRAY or typeof(dst_words) != TYPE_ARRAY:
		return false;
	return not src_words.is_empty() and not dst_words.is_empty();


static func _list_files_recursive(root: String, suffix: String) -> Array[String]:
	var result: Array[String] = [];
	var dir: DirAccess = DirAccess.open(root);
	if dir == null:
		return result;
	dir.list_dir_begin();
	var file_name: String = dir.get_next();
	while file_name != "":
		if file_name != "." and file_name != "..":
			var full_path: String = root.path_join(file_name);
			if dir.current_is_dir():
				result.append_array(
					StatsLib._list_files_recursive(full_path, suffix)
				);
			elif file_name.ends_with(suffix):
				result.append(full_path);
		file_name = dir.get_next();
	dir.list_dir_end();
	return result;


static func _parse_json(text: String) -> Variant:
	if text.strip_edges().is_empty():
		return null;
	var parser: JSON = JSON.new();
	if parser.parse(text) != OK:
		return null;
	return parser.data;
