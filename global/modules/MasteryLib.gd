class_name MasteryLib
extends RefCounted

# Element importance and sheet/course mastery.

static func get_element_importance(element: Dictionary, lang: String) -> float:
	if not element.has("importance"):
		return Global.DEFAULT_IMPORTANCE;
	#
	var importance: Variant = element["importance"];
	#
	if typeof(importance) == TYPE_DICTIONARY:
		if importance.has(lang):
			return float(importance[lang]);
		if importance.has("default"):
			return float(importance["default"]);
		return Global.DEFAULT_IMPORTANCE;
	elif typeof(importance) == TYPE_INT or typeof(importance) == TYPE_FLOAT:
		return float(importance);
	#
	return Global.DEFAULT_IMPORTANCE;

static func get_sheet_mastery(fiche_path: String, src: String, dst: String) -> Dictionary:
	var sheet_id: String = FicheLib.get_fiche_id(fiche_path);
	#
	# Dictionary sheets are virtual: their total element count comes from the
	# dictionary manifest, and their attempts come from the tracking state.
	# This avoids decompressing the whole level just to display its mastery.
	if DictionarySheetLib.is_dictionary_sheet_path(fiche_path):
		return MasteryLib._dictionary_sheet_mastery(fiche_path, sheet_id, src, dst);
	#
	var elements: Dictionary = FicheLib.get_fiche_elements(fiche_path);
	#
	var total: int = 0;
	var attempted: int = 0;
	var score_sum: float = 0.0;
	var attempted_score_sum: float = 0.0;
	#
	for element_key in elements.keys():
		var element_id: String = str(element_key);
		var element: Dictionary = elements[element_key];
		var words_src: Array = element.get(src, []);
		var words_dst: Array = element.get(dst, []);
		if words_src.is_empty() or words_dst.is_empty():
			continue;
		#
		total += 1;
		var tries: int = Tracking.get_tries(sheet_id, element_id, src, dst);
		if tries > 0:
			attempted += 1;
			var item_score: float = Tracking.get_score(sheet_id, element_id, src, dst);
			score_sum += item_score;
			attempted_score_sum += item_score;
	#
	return MasteryLib._mastery_result(total, attempted, score_sum, attempted_score_sum);


static func _dictionary_sheet_mastery(
	fiche_path: String,
	sheet_id: String,
	src: String,
	dst: String
) -> Dictionary:
	var total: int = DictionarySheetLib.get_level_entry_count(fiche_path);
	if total <= 0:
		return MasteryLib._empty_mastery();
	#
	var items: Dictionary = Tracking.get_sheet_items(sheet_id, src, dst);
	var attempted: int = 0;
	var score_sum: float = 0.0;
	var attempted_score_sum: float = 0.0;
	#
	for item in items.values():
		if typeof(item) != TYPE_DICTIONARY:
			continue;
		var tries: int = int(item.get("tries", 0));
		if tries <= 0:
			continue;
		var item_score: float = float(item.get("score", 0.0));
		attempted += 1;
		score_sum += item_score;
		attempted_score_sum += item_score;
	#
	return MasteryLib._mastery_result(total, attempted, score_sum, attempted_score_sum);


static func _mastery_result(
	total: int,
	attempted: int,
	score_sum: float,
	attempted_score_sum: float
) -> Dictionary:
	var mastery: float = 0.0;
	var coverage: float = 0.0;
	var average_attempted: float = 0.0;
	if total > 0:
		mastery = score_sum / float(total);
		coverage = float(attempted) / float(total);
	if attempted > 0:
		average_attempted = attempted_score_sum / float(attempted);
	#
	return {
		"score": clampf(mastery, 0.0, 1.0),
		"coverage": clampf(coverage, 0.0, 1.0),
		"average": clampf(average_attempted, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": attempted > 0,
	};

static func _empty_mastery() -> Dictionary:
	return {
		"score": 0.0,
		"coverage": 0.0,
		"average": 0.0,
		"attempted": 0,
		"total": 0,
		"has_data": false,
	};

static func get_course_mastery(course_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	if curriculum.is_empty():
		return MasteryLib._empty_mastery();
	#
	var lesson: Dictionary = CurriculumLib.find_lesson_by_course(curriculum, course_path, src, dst);
	if lesson.is_empty():
		return MasteryLib._empty_mastery();
	#
	var exercise_data: Dictionary = CurriculumLib.load_exercise_data(lesson, src, dst);
	if exercise_data.is_empty():
		return MasteryLib._empty_mastery();
	#
	var subtopics: Variant = exercise_data.get("subtopics", []);
	if typeof(subtopics) != TYPE_ARRAY:
		return MasteryLib._empty_mastery();
	#
	var lesson_id: String = str(lesson.get("id", ""));
	if lesson_id.is_empty():
		return MasteryLib._empty_mastery();
	#
	return CourseProgress.get_lesson_mastery(lesson_id, src, dst, subtopics);

static func get_directory_mastery(dir_path: String, src: String, dst: String) -> Dictionary:
	var curriculum: Dictionary = CurriculumLib.load_curriculum(src, dst);
	if curriculum.is_empty():
		return MasteryLib._empty_mastery();
	#
	var prefix: String = "res://data/cours/%s_%s/" % [src, dst];
	var relative_dir: String = "";
	if dir_path.begins_with(prefix):
		relative_dir = dir_path.substr(prefix.length()).trim_suffix("/");
	#
	var score_sum: float = 0.0;
	var coverage_sum: float = 0.0;
	var attempted: int = 0;
	var total: int = 0;
	var count: int = 0;
	var has_data: bool = false;
	#
	for lesson in CurriculumLib.get_curriculum_lessons(curriculum):
		var course: String = str(lesson.get("course", ""));
		if not relative_dir.is_empty() and not course.begins_with(relative_dir + "/"):
			continue;
		#
		var mastery: Dictionary = MasteryLib.get_course_mastery(prefix + course, src, dst);
		if int(mastery.get("total", 0)) == 0:
			continue;
		#
		count += 1;
		score_sum += float(mastery.get("score", 0.0));
		coverage_sum += float(mastery.get("coverage", 0.0));
		attempted += int(mastery.get("attempted", 0));
		total += int(mastery.get("total", 0));
		has_data = has_data or bool(mastery.get("has_data", false));
	#
	if count == 0:
		return MasteryLib._empty_mastery();
	#
	var score: float = score_sum / float(count);
	return {
		"score": clampf(score, 0.0, 1.0),
		"coverage": clampf(coverage_sum / float(count), 0.0, 1.0),
		"average": clampf(score, 0.0, 1.0),
		"attempted": attempted,
		"total": total,
		"has_data": has_data,
	};
