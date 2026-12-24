class_name ProgressionLib
extends RefCounted

# Read-only focused progression aggregation for a lesson, a sheet or a single
# sheet element. Unlike StatsLib global overview, this module is meant to be
# shown directly from the course/lesson, sheet and word pages.

const RECENT_HISTORY_LIMIT: int = 10;
const CONFUSION_LIMIT: int = 10;


static func build_sheet_progression(
	fiche_path: String,
	src: String,
	dst: String
) -> Dictionary:
	var empty: Dictionary = ProgressionLib._empty_result("sheet", fiche_path, src, dst);
	if fiche_path.is_empty() or not FicheLib.charge_fiche(fiche_path):
		return empty;
	var sheet_id: String = FicheLib.get_fiche_id(fiche_path);
	var elements: Dictionary = ProgressionLib._valid_elements(fiche_path, src, dst);
	var labels: Dictionary = ProgressionLib._labels_for_elements(
		sheet_id,
		elements,
		src,
		dst
	);
	var sheet_records: Array[Dictionary] = [];
	var all_records: Array[Dictionary] = StatsLib.load_history_records();
	for record in all_records:
		if str(record.get("sheet", "")) != sheet_id:
			continue;
		if not ProgressionLib._record_matches_pair(record, src, dst):
			continue;
		sheet_records.append(record);
	#
	var context: Dictionary = {
		"total_words": elements.size(),
		"custom_sheets": 0,
		"lessons_attempted": 0,
		"lessons_total": 0,
		"leaderboard_limit": maxi(elements.size(), 1),
		"word_labels": labels,
	};
	var stats: Dictionary = StatsLib.aggregate_records(
		sheet_records,
		src,
		dst,
		context
	);
	#
	var replay: Dictionary = StatsLib._replay_records(
		sheet_records,
		MasteryLib.get_green_threshold(),
		MasteryLib.get_orange_threshold()
	);
	var word_states: Dictionary = replay.get("words", {});
	var words: Array[Dictionary] = [];
	for raw_id in elements.keys():
		var element_id: String = str(raw_id);
		var element: Dictionary = elements[raw_id];
		var word_key: String = "%s|%s" % [sheet_id, element_id];
		var word_state: Variant = word_states.get(word_key, {});
		var state: Dictionary = (
			word_state if typeof(word_state) == TYPE_DICTIONARY else {}
		);
		var directions: Variant = state.get("directions", {});
		var direction_map: Dictionary = (
			directions if typeof(directions) == TYPE_DICTIONARY else {}
		);
		var recall_key: String = "%s|%s|%s>%s" % [sheet_id, element_id, src, dst];
		var recognition_key: String = "%s|%s|%s>%s" % [
			sheet_id,
			element_id,
			dst,
			src,
		];
		var tries: int = int(state.get("tries", 0));
		var ms_count: int = int(state.get("ms_count", 0));
		var average_ms: float = 0.0;
		if ms_count > 0:
			average_ms = float(state.get("ms_sum", 0)) / float(ms_count);
		words.append({
			"element_id": element_id,
			"sheet_id": sheet_id,
			"word": ProgressionLib._join_words(element, src),
			"translation": ProgressionLib._join_words(element, dst),
			"score": float(state.get("overall", 0.0)),
			"recall": float(direction_map.get(recall_key, 0.0)),
			"recognition": float(direction_map.get(recognition_key, 0.0)),
			"tries": tries,
			"low_count": int(state.get("low", 0)),
			"average_ms": average_ms,
			"last_ts": int(state.get("last_ts", 0)),
			"has_data": tries > 0,
		});
	return {
		"type": "sheet",
		"sheet_path": fiche_path,
		"sheet_id": sheet_id,
		"title": FicheLib.get_fiche_nom(fiche_path),
		"overview": stats.get("overview", ProgressionLib._empty_overview()),
		"direction": stats.get("direction", {}),
		"curve": stats.get("curve", []),
		"words": words,
		"word_count": elements.size(),
		"has_data": stats.get("overview", {}).get("answers", 0) > 0,
	};


static func build_word_progression(
	fiche_path: String,
	element_id: String,
	src: String,
	dst: String
) -> Dictionary:
	var empty: Dictionary = ProgressionLib._empty_result("word", fiche_path, src, dst);
	empty["element_id"] = element_id;
	if (
		fiche_path.is_empty()
		or element_id.is_empty()
		or not FicheLib.charge_fiche(fiche_path)
	):
		return empty;
	var sheet_id: String = FicheLib.get_fiche_id(fiche_path);
	var elements: Dictionary = FicheLib.get_fiche_elements(fiche_path);
	var raw_element: Variant = elements.get(element_id, {});
	if typeof(raw_element) != TYPE_DICTIONARY:
		return empty;
	var element: Dictionary = raw_element;
	if not StatsLib._element_has_languages(element, src, dst):
		return empty;
	#
	var word_label: String = ProgressionLib._join_words(element, src);
	var translation: String = ProgressionLib._join_words(element, dst);
	var labels: Dictionary = {
		"%s:%s" % [sheet_id, element_id]: word_label,
	};
	var all_records: Array[Dictionary] = StatsLib.load_history_records();
	var word_records: Array[Dictionary] = [];
	for record in all_records:
		if str(record.get("sheet", "")) != sheet_id:
			continue;
		if str(record.get("elt", "")) != element_id:
			continue;
		if not ProgressionLib._record_matches_pair(record, src, dst):
			continue;
		word_records.append(record);
	#
	var context: Dictionary = {
		"total_words": 1,
		"custom_sheets": 0,
		"lessons_attempted": 0,
		"lessons_total": 0,
		"leaderboard_limit": 1,
		"word_labels": labels,
	};
	var stats: Dictionary = StatsLib.aggregate_records(
		word_records,
		src,
		dst,
		context
	);
	var recent: Array[Dictionary] = [];
	var start_index: int = maxi(word_records.size() - ProgressionLib.RECENT_HISTORY_LIMIT, 0);
	for index in range(word_records.size() - 1, start_index - 1, -1):
		var record: Dictionary = word_records[index];
		var record_src: String = str(record.get("src", ""));
		var record_dst: String = str(record.get("dst", ""));
		recent.append({
			"ts": int(record.get("ts", 0)),
			"score": float(record.get("score", 0.0)),
			"ms": int(record.get("ms", 0)),
			"quiz": str(record.get("quiz", "")),
			"direction": (
				"recall" if record_src == src and record_dst == dst else "recognition"
			),
		});
	var confusions: Array[Dictionary] = ProgressionLib._collect_confusions(
		sheet_id,
		element_id,
		all_records,
		src,
		dst
	);
	return {
		"type": "word",
		"sheet_path": fiche_path,
		"sheet_id": sheet_id,
		"element_id": element_id,
		"title": word_label,
		"translation": translation,
		"word": word_label,
		"overview": stats.get("overview", ProgressionLib._empty_overview()),
		"direction": stats.get("direction", {}),
		"curve": stats.get("curve", []),
		"recent": recent,
		"confusions": confusions,
		"has_data": not word_records.is_empty(),
	};


static func build_lesson_progression(
	lesson: Dictionary,
	src: String,
	dst: String
) -> Dictionary:
	var empty: Dictionary = ProgressionLib._empty_result("lesson", "", src, dst);
	if lesson.is_empty():
		return empty;
	var lesson_id: String = str(lesson.get("id", ""));
	var sheet_path: String = CurriculumLib.get_lesson_sheet_path(lesson);
	if not sheet_path.is_empty() and not FileAccess.file_exists(
		FicheLib.resolve_fiche_path(sheet_path)
	):
		sheet_path = "";
	var has_sheet: bool = not sheet_path.is_empty();
	var sheet_mastery: Dictionary = (
		MasteryLib.get_sheet_mastery(sheet_path, src, dst)
		if has_sheet
		else ProgressionLib._empty_mastery()
	);
	var exercise_mastery: Dictionary = MasteryLib.get_lesson_exercise_mastery(
		lesson,
		src,
		dst
	);
	var combined: Dictionary = MasteryLib.get_curriculum_lesson_mastery(
		lesson,
		src,
		dst
	);
	#
	var exercise_data: Dictionary = CurriculumLib.load_exercise_data(
		lesson,
		src,
		dst
	);
	var subtopics: Array[Dictionary] = [];
	var total_components: int = 0;
	var normalized: Array[Dictionary] = [];
	var raw_subtopics: Variant = exercise_data.get("subtopics", []);
	if typeof(raw_subtopics) == TYPE_ARRAY:
		for raw_subtopic in raw_subtopics:
			if typeof(raw_subtopic) != TYPE_DICTIONARY:
				continue;
			var subtopic: Dictionary = raw_subtopic;
			var subtopic_id: String = str(subtopic.get("id", ""));
			var exercise_ids: Array[String] = [];
			var raw_exercises: Variant = subtopic.get("exercises", []);
			if typeof(raw_exercises) == TYPE_ARRAY:
				for raw_exercise in raw_exercises:
					if typeof(raw_exercise) != TYPE_DICTIONARY:
						continue;
					var exercise: Dictionary = raw_exercise;
					var exercise_id: String = str(exercise.get("id", ""));
					if exercise_id.is_empty():
						continue
					exercise_ids.append(exercise_id);
			var subtopic_mastery: Dictionary = CourseProgress.get_subtopic_mastery(
				lesson_id,
				subtopic_id,
				src,
				dst,
				exercise_ids
			);
			subtopics.append({
				"id": subtopic_id,
				"title": str(subtopic.get("title", subtopic_id)),
				"score": float(subtopic_mastery.get("score", 0.0)),
				"coverage": float(subtopic_mastery.get("coverage", 0.0)),
				"attempted": int(subtopic_mastery.get("attempted", 0)),
				"total": int(subtopic_mastery.get("total", 0)),
				"has_data": bool(subtopic_mastery.get("has_data", false)),
			});
			total_components += exercise_ids.size();
	#
	var course_records: Array[Dictionary] = CourseProgress.load_history_records(
		src,
		dst
	);
	for record in course_records:
		if str(record.get("lesson", "")) != lesson_id:
			continue;
		normalized.append({
			"ts": int(record.get("ts", 0)),
			"sheet": "lesson:%s" % lesson_id,
			"elt": "exercise:%s:%s" % [
				str(record.get("subtopic", "")),
				str(record.get("exercise", "")),
			],
			"src": str(record.get("src", src)),
			"dst": str(record.get("dst", dst)),
			"quiz": "exercise",
			"score": float(record.get("score", 0.0)),
			"ms": int(record.get("ms", 0)),
		});
	#
	var sheet_element_count: int = 0;
	if has_sheet:
		var sheet_elements: Dictionary = ProgressionLib._valid_elements(
			sheet_path,
			src,
			dst
		);
		sheet_element_count = sheet_elements.size();
		total_components += sheet_element_count;
		var sheet_id: String = FicheLib.get_fiche_id(sheet_path);
		var all_records: Array[Dictionary] = StatsLib.load_history_records();
		for record in all_records:
			if str(record.get("sheet", "")) != sheet_id:
				continue;
			if not ProgressionLib._record_matches_pair(record, src, dst):
				continue;
			var normalized_record: Dictionary = {
				"ts": int(record.get("ts", 0)),
				"sheet": "lesson:%s" % lesson_id,
				"elt": "sheet:%s" % str(record.get("elt", "")),
				"src": str(record.get("src", src)),
				"dst": str(record.get("dst", dst)),
				"quiz": str(record.get("quiz", "sheet")),
				"score": float(record.get("score", 0.0)),
				"ms": int(record.get("ms", 0)),
			};
			if typeof(record.get("confusion")) == TYPE_DICTIONARY:
				normalized_record["confusion"] = (
					record.get("confusion") as Dictionary
				).duplicate(true);
			normalized.append(normalized_record);
	normalized.sort_custom(func(a, b):
		return int(a.get("ts", 0)) < int(b.get("ts", 0));
	);
	#
	var context: Dictionary = {
		"total_words": maxi(total_components, 0),
		"custom_sheets": 0,
		"lessons_attempted": 0,
		"lessons_total": 0,
		"leaderboard_limit": 1,
		"word_labels": {},
	};
	var stats: Dictionary = StatsLib.aggregate_records(
		normalized,
		src,
		dst,
		context
	);
	return {
		"type": "lesson",
		"lesson_id": lesson_id,
		"title": str(lesson.get("title", lesson_id)),
		"course_path": str(lesson.get("course", "")),
		"sheet_path": sheet_path,
		"has_sheet": has_sheet,
		"mastery": combined,
		"exercise_mastery": exercise_mastery,
		"sheet_mastery": sheet_mastery,
		"overview": stats.get("overview", ProgressionLib._empty_overview()),
		"curve": stats.get("curve", []),
		"subtopics": subtopics,
		"exercise_count": total_components - sheet_element_count,
		"sheet_element_count": sheet_element_count,
		"has_data": (
			bool(combined.get("has_data", false))
			or int(stats.get("overview", {}).get("answers", 0)) > 0
		),
	};


static func _collect_confusions(
	sheet_id: String,
	element_id: String,
	all_records: Array[Dictionary],
	src: String,
	dst: String
) -> Array[Dictionary]:
	var counts: Dictionary = {};
	for record in all_records:
		var raw_confusion: Variant = record.get("confusion", {});
		if typeof(raw_confusion) != TYPE_DICTIONARY:
			continue;
		var confusion: Dictionary = raw_confusion;
		var source_sheet: String = str(confusion.get("source_sheet", ""));
		var source_element: String = str(confusion.get("source_element", ""));
		if source_sheet.is_empty() or source_element.is_empty():
			continue;
		var target_sheet: String = str(record.get("sheet", ""));
		var target_element: String = str(record.get("elt", ""));
		if target_sheet.is_empty() or target_element.is_empty():
			continue;
		var other_sheet: String = "";
		var other_element: String = "";
		if source_sheet == sheet_id and source_element == element_id:
			other_sheet = target_sheet;
			other_element = target_element;
		elif target_sheet == sheet_id and target_element == element_id:
			other_sheet = source_sheet;
			other_element = source_element;
		else:
			continue;
		if other_sheet == sheet_id and other_element == element_id:
			continue;
		var key: String = "%s|%s" % [other_sheet, other_element];
		var entry: Dictionary = counts.get(key, {});
		if entry.is_empty():
			entry = {
				"sheet": other_sheet,
				"element_id": other_element,
				"word": StatsLib.resolve_word_label(
					other_sheet,
					other_element,
					src,
					dst
				),
				"count": 0,
				"last_ts": 0,
			};
		entry["count"] = int(entry.get("count", 0)) + 1;
		entry["last_ts"] = maxi(
			int(entry.get("last_ts", 0)),
			int(record.get("ts", 0))
		);
		counts[key] = entry;
	var result: Array[Dictionary] = [];
	for entry in counts.values():
		result.append(entry);
	result.sort_custom(func(a, b):
		var ca: int = int(a.get("count", 0));
		var cb: int = int(b.get("count", 0));
		if ca != cb:
			return ca > cb;
		return str(a.get("word", "")) < str(b.get("word", ""));
	);
	if result.size() > ProgressionLib.CONFUSION_LIMIT:
		result.resize(ProgressionLib.CONFUSION_LIMIT);
	return result;


static func _valid_elements(
	fiche_path: String,
	src: String,
	dst: String
) -> Dictionary:
	var result: Dictionary = {};
	var elements: Dictionary = FicheLib.get_fiche_elements(fiche_path);
	for raw_id in elements.keys():
		var raw_element: Variant = elements[raw_id];
		if typeof(raw_element) != TYPE_DICTIONARY:
			continue;
		var element: Dictionary = raw_element;
		if not StatsLib._element_has_languages(element, src, dst):
			continue;
		result[str(raw_id)] = element;
	return result;


static func _labels_for_elements(
	sheet_id: String,
	elements: Dictionary,
	src: String,
	_dst: String
) -> Dictionary:
	var labels: Dictionary = {};
	for raw_id in elements.keys():
		var element_id: String = str(raw_id);
		var element: Dictionary = elements[raw_id];
		labels["%s:%s" % [sheet_id, element_id]] = ProgressionLib._join_words(
			element,
			src
		);
	return labels;


static func _record_matches_pair(record: Dictionary, src: String, dst: String) -> bool:
	var record_src: String = str(record.get("src", ""));
	var record_dst: String = str(record.get("dst", ""));
	return (
		(record_src == src and record_dst == dst)
		or (record_src == dst and record_dst == src)
	);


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


static func _empty_mastery() -> Dictionary:
	return {
		"score": 0.0,
		"coverage": 0.0,
		"average": 0.0,
		"attempted": 0,
		"total": 0,
		"has_data": false,
	};


static func _empty_overview() -> Dictionary:
	return {
		"mastered": 0,
		"in_progress": 0,
		"needs_review": 0,
		"never_worked": 0,
		"seen_words": 0,
		"total_words": 0,
		"coverage": 0.0,
		"average_mastery": 0.0,
		"success_rate": 0.0,
		"answers": 0,
		"perfect_answers": 0,
		"study_ms": 0,
		"average_ms": 0.0,
		"active_days": 0,
		"current_streak": 0,
		"best_streak": 0,
		"last_activity_ts": 0,
		"last_activity_date": "",
		"sessions": 0,
	};


static func _empty_result(
	target_type: String,
	sheet_path: String,
	_src: String,
	_dst: String
) -> Dictionary:
	return {
		"type": target_type,
		"sheet_path": sheet_path,
		"title": "",
		"overview": ProgressionLib._empty_overview(),
		"curve": [],
		"has_data": false,
	};
